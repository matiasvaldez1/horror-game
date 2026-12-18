extends Node
## El pasado de Nico: llamadas al celular, mensajes, la foto de la billetera y la charla con Sergio.
## Nada de esto cambia la misión principal. Ver docs/diseno/NICO.md y docs/diseno/GUION-3.0.md.
const Copy = preload("res://copy.gd")
## Una llamada por tramo, nunca sin señal ni con una visita en camino. [fase, segundos de tramo, quien]
const LLAMADAS := {
	"privado": ["regreso", 30.0, "privado"],
	"rocio": ["turno", 120.0, "rocio"],
	"capital": ["relevo", 50.0, "capital"],
	## La de la noche no tiene hora: la pide desvio_espontaneos.gd con llamar().
	"muda": ["", -1.0, "privado"],
}
const SMS_MADRE := 60.0
const SMS_AVISOS := 20.0
const TIMBRE := 14.0
const CADENCIA := 1.6
## Voz de quien habla del otro lado (la usa episodio.gd).
const VOCES := {
	"d/pasado_rocio": "mariana",
	"d/pasado_rocio2": "mariana",
	"d/pasado_rocio3": "mariana",
	"d/pasado_rocio4": "mariana",
	"d/pasado_capital": "ruben",
	"d/pasado_capital2": "ruben",
}
## Los avisos de la compañía van después de los cuatro contactos de la agenda.
const REMITENTE_AVISOS := 4
## Lo que baja el ambiente al atender. El silencio es la pieza central de las llamadas.
const SILENCIO_DB := -10.0
var j
var d
var sonando := ""
## El tramo en que empezó a sonar: si cambia, se pierde.
var _fase_sonando := ""
var _timbre := 0.0
var _toque := 0.0
var _ambiente := 0.0
var _callado := false
var _silencio: Tween
var _foto: Texture2D
var _pensar := false


func montar(juego):
	j = juego
	d = j.desvio


func _llamada(id: String) -> String:
	return str(d.datos.get("pasado_" + id, ""))


func quien(id: String) -> String:
	match id:
		"rocio":
			return Copy.t("movi.rocio")
		"capital":
			return Copy.t("pasado.capital_numero")
	return Copy.t("pasado.privado")


## Con el jugador libre. Programa las llamadas y los mensajes del tramo.
func avanzar(dt: float):
	if _pensar and j.lectura == "":
		_pensar = false
		j.hud.aviso(Copy.t("pasado.billetera_nota"), 7.0)
	if sonando != "":
		_sonar(dt)
		return
	# Sin rayitas no entra nada: ni de noche ni, de día, en el pozo de la cantera.
	if d.aviso_pendiente or d.despedida != "" or d.fase in d.NOCHE or j.celular.senal() == 0:
		return
	if d.fase == "turno" and d.segundos >= SMS_MADRE and not d.datos.has("pasado_sms_madre"):
		_avisar_sms("pasado_sms_madre", Copy.t("movi.mama"))
		return
	if d.fase == "amanecer" and d.segundos >= SMS_AVISOS and not d.datos.has("pasado_sms_avisos"):
		_avisar_sms("pasado_sms_avisos", Copy.t("pasado.remitente_avisos"))
		return
	if j.hud.tiempo > .3 or j.paseo.bici.montado:
		return
	for id in LLAMADAS:
		var l: Array = LLAMADAS[id]
		if l[1] >= 0.0 and d.fase == l[0] and d.segundos >= l[1] and _llamada(id) == "":
			if id == "rocio" and d.paso not in ["limpiar", "terminado"]:
				continue
			_empezar(id)
			return


func _avisar_sms(clave: String, nombre: String):
	d.datos[clave] = true
	j.sonido.play_fx("sms", j.nico.cam.global_position)
	j.hud.aviso(Copy.t("movi.avisar", {"nombre": nombre}), 6.)
	d.guardar()


## Para otros sistemas: hace sonar `id` ahora, si hay señal y nada más en curso. Una sola vez por partida.
func llamar(id: String) -> bool:
	if sonando != "" or _llamada(id) != "" or not LLAMADAS.has(id):
		return false
	if d.aviso_pendiente or d.despedida != "" or j.celular.senal() == 0:
		return false
	_empezar(id)
	return true


func _empezar(id: String):
	sonando = id
	_fase_sonando = d.fase
	_timbre = TIMBRE
	_toque = 0.0
	j.hud.aviso("")
	j.hud.aviso(Copy.t("pasado.sonando", {"quien": quien(id)}), TIMBRE, 2)


func _sonar(dt: float):
	# Cambió el tramo, o empezó otra cosa: la llamada se pierde sin sonar más.
	if d.fase != _fase_sonando or d.aviso_pendiente:
		_perder()
		return
	_toque -= dt
	if _toque <= 0.0:
		_toque = CADENCIA
		j.celular.timbre()
	_timbre -= dt
	if _timbre <= 0.0:
		_perder()


func _perder():
	d.datos["pasado_" + sonando] = "perdida"
	d.datos["pasado_hora_" + sonando] = j.hud.reloj.text
	sonando = ""
	j.hud.aviso("")
	d.guardar()


## C con el teléfono sonando. desvio.celular() pregunta antes de abrir la bandeja.
func atender() -> bool:
	if sonando == "":
		return false
	var id := sonando
	sonando = ""
	j.hud.aviso("")
	d.datos["pasado_" + id] = "atendida"
	d.datos["pasado_hora_" + id] = j.hud.reloj.text
	d.guardar()
	j.sonido.cuerpo("clic")
	_callar(true)
	match id:
		"muda":
			_decir(
				"muda", quien(id), Copy.t("noche.muda_linea"), [Copy.t("pasado.nico_hola"), Copy.t("pasado.nico_quien")]
			)
		"privado":
			_decir(
				"privado",
				quien(id),
				Copy.t("pasado.privado_silencio"),
				[Copy.t("pasado.nico_hola"), Copy.t("pasado.nico_quien")]
			)
			# Del otro lado se oye una ruta. De este lado, a veces, pasa un camión al mismo tiempo.
			get_tree().create_timer(1.4).timeout.connect(func(): j.sonido.pasar("camion"))
		"rocio":
			_decir(
				"rocio",
				quien(id),
				Copy.t("pasado.rocio_hola"),
				[Copy.t("pasado.nico_rocio_apurado"), Copy.t("pasado.nico_rocio_paso")]
			)
		"capital":
			_decir(
				"capital",
				quien(id),
				Copy.t("pasado.capital_pregunta"),
				[Copy.t("pasado.nico_capital_si"), Copy.t("pasado.nico_capital_no")]
			)
	return true


func _decir(nodo: String, nombre: String, linea: String, opciones: Array, actor := ""):
	j.historia.hablar("d/pasado_" + nodo, nombre, linea, opciones, actor)


## El ambiente se aleja mientras dura la llamada y vuelve despacio al cortar.
func _callar(si: bool):
	var bus := AudioServer.get_bus_index("Ambiente")
	if bus < 0 or si == _callado:
		return
	if _silencio and _silencio.is_valid():
		_silencio.kill()
	if si:
		_ambiente = AudioServer.get_bus_volume_db(bus)
	_callado = si
	var desde := AudioServer.get_bus_volume_db(bus)
	var hasta := _ambiente + (SILENCIO_DB if si else 0.0)
	_silencio = create_tween()
	_silencio.tween_method(func(db: float): AudioServer.set_bus_volume_db(bus, db), desde, hasta, .35 if si else 1.6)


func _colgar(nota := ""):
	_callar(false)
	j.sonido.cuerpo("clic")
	if nota != "":
		d.aviso(nota)
	else:
		d.aviso(d.meta())


func responder(nodo: String, i: int):
	match nodo:
		"pasado_privado":
			_colgar(Copy.t("pasado.privado_ruta"))
		"pasado_muda":
			_colgar(Copy.t("noche.muda_corta"))
		"pasado_rocio4":
			_colgar()
		"pasado_rocio":
			_decir(
				"rocio2",
				quien("rocio"),
				Copy.t("pasado.rocio_caja"),
				[Copy.t("pasado.nico_rocio_quien"), Copy.t("pasado.nico_rocio_nadie")]
			)
		"pasado_rocio2":
			d.datos.rocio_pregunto = "quien" if i == 0 else "nadie"
			_decir(
				"rocio3",
				quien("rocio"),
				Copy.t("pasado.rocio_hombre") if i == 0 else Copy.t("pasado.rocio_donde"),
				[Copy.t("pasado.nico_rocio_mentira"), Copy.t("pasado.nico_rocio_corta")]
			)
		"pasado_rocio3":
			d.datos.rocio_dijo = "mentira" if i == 0 else "corto"
			_decir(
				"rocio4",
				quien("rocio"),
				Copy.t("pasado.rocio_numero") if i == 0 else Copy.t("pasado.rocio_chau"),
				[Copy.t("pasado.colgar")]
			)
		"pasado_capital":
			d.datos.capital_dijo = "si" if i == 0 else "no"
			if i == 0:
				_decir("capital2", quien("capital"), Copy.t("pasado.capital_bueno"), [Copy.t("pasado.colgar")])
			else:
				_decir("capital2", quien("capital"), Copy.t("pasado.capital_silencio"), [Copy.t("pasado.colgar")])
		"pasado_capital2":
			_colgar(
				(
					Copy.t("pasado.capital_corto")
					if d.datos.get("capital_dijo", "") == "si"
					else Copy.t("pasado.capital_escucha")
				)
			)
		"pasado_sergio":
			d.datos.sergio_historial = ["verdad", "excusa", "corto"][i]
			if i == 2:
				d.hablar("pasado_fin", "sergio", Copy.t("pasado.sergio_corta"), [Copy.t("pasado.nico_sigo")])
			else:
				d.hablar(
					"pasado_sergio2",
					"sergio",
					Copy.t("pasado.sergio_valora") if i == 0 else Copy.t("pasado.sergio_duda"),
					[Copy.t("pasado.nico_cliente"), Copy.t("pasado.nico_nadie")]
				)
		"pasado_sergio2":
			d.datos.sergio_recomienda = i == 0
			d.hablar(
				"pasado_fin",
				"sergio",
				Copy.t("pasado.sergio_osvaldo"),
				[Copy.t("pasado.nico_promete"), Copy.t("pasado.nico_sabe")]
			)
		"pasado_fin":
			d.aviso(d.meta())
		"pasado_cierre":
			d.ir("familia", "cliente")
	d.guardar()


## Sergio, mientras queda algo de la lista de las 16:20. Una sola vez.
func charla_sergio() -> bool:
	if d.fase != "turno" or d.paso != "limpiar" or d.datos.has("sergio_historial"):
		return false
	d.hablar(
		"pasado_sergio",
		"sergio",
		Copy.t("pasado.sergio_pregunta"),
		[Copy.t("pasado.nico_verdad"), Copy.t("pasado.nico_excusa"), Copy.t("pasado.nico_corto")]
	)
	return true


## Después del «Hasta mañana» del relevo. Devuelve false si no hubo charla a la tarde.
func cierre_sergio() -> bool:
	var dijo := str(d.datos.get("sergio_historial", ""))
	if dijo == "" or d.datos.get("sergio_cierre", false):
		return false
	d.datos.sergio_cierre = true
	var linea: String = (
		{
			"verdad": Copy.t("pasado.sergio_cierre_verdad"),
			"excusa": Copy.t("pasado.sergio_cierre_excusa"),
		}
		. get(dijo, Copy.t("pasado.sergio_cierre_corto"))
	)
	d.hablar("pasado_cierre", "sergio", linea, [Copy.t("pasado.nico_cierre")])
	return true


## La bandeja del celular con los mensajes del pasado, en el orden en que llegan.
## Mismo formato que celular.mensajes(): [remitente, hora, texto, respuestas].
func mensajes(lista: Array) -> Array:
	var etapa: int = d.HORAS.keys().find(d.fase)
	if d.datos.has("pasado_sms_madre") or etapa > d.HORAS.keys().find("turno"):
		var madre := [
			0,
			"16:31",
			Copy.t("pasado.sms_madre_senor"),
			[Copy.t("pasado.sms_madre_como"), Copy.t("pasado.sms_madre_no_abras")]
		]
		var antes := lista.size()
		for i in lista.size():
			if lista[i][1] > "16:31":
				antes = i
				break
		lista.insert(antes, madre)
	if d.fase == "amanecer" and d.datos.has("pasado_sms_avisos"):
		var avisos := [REMITENTE_AVISOS, "06:13", Copy.t("pasado.sms_buscaron"), []]
		lista.insert(maxi(lista.size() - 1, 0), avisos)
	return lista


## Remitentes que no están en la agenda. Su índice sigue a los cuatro contactos del celular.
func remitentes() -> Array:
	return [Copy.t("pasado.remitente_avisos")]


func remitente(i: int) -> String:
	var r := remitentes()
	return r[clampi(i - REMITENTE_AVISOS, 0, r.size() - 1)]


## Llamadas que no atendió. [texto, id], de la más nueva a la más vieja.
func perdidas() -> Array:
	var r := []
	for id in ["muda", "capital", "rocio", "privado"]:
		if _llamada(id) == "perdida":
			r.append([quien(id) + "  " + str(d.datos.get("pasado_hora_" + id, LLAMADAS[id][0])), id])
	return r


## Lo que dice el celular al devolver una llamada perdida.
func devolver(id: String) -> String:
	match id:
		"rocio":
			return Copy.t("movi.llamar_rocio")
		"capital":
			return Copy.t("pasado.devolver_capital")
	return Copy.t("pasado.devolver_privado")


## Anotaciones personales ganadas. [hora, texto] para la libreta.
func notas() -> Array:
	var x: Dictionary = d.datos
	var h: Dictionary = d.HORAS
	var r := []
	match _llamada("privado"):
		"atendida":
			r.append([h.regreso, Copy.t("pasado.nota_privado")])
		"perdida":
			r.append([h.regreso, Copy.t("pasado.nota_privado_perdida")])
	if x.has("pasado_sms_madre"):
		r.append(["16:31", Copy.t("pasado.nota_madre")])
	match _llamada("rocio"):
		"atendida":
			r.append([h.turno, Copy.t("pasado.nota_rocio")])
		"perdida":
			r.append([h.turno, Copy.t("pasado.nota_rocio_perdida")])
	if x.has("sergio_historial"):
		var nota: String = (
			{
				"verdad": Copy.t("pasado.nota_sergio_verdad"),
				"excusa": Copy.t("pasado.nota_sergio_excusa"),
			}
			. get(x.sergio_historial, Copy.t("pasado.nota_sergio_corto"))
		)
		r.append([h.turno, nota])
	match _llamada("capital"):
		"atendida":
			r.append(
				[
					h.relevo,
					(
						Copy.t("pasado.nota_capital_si")
						if x.get("capital_dijo", "") == "si"
						else Copy.t("pasado.nota_capital_no")
					)
				]
			)
		"perdida":
			r.append([h.relevo, Copy.t("pasado.nota_capital_perdida")])
	match _llamada("muda"):
		"atendida":
			r.append([str(x.get("pasado_hora_muda", h.ruben)), Copy.t("noche.nota_muda")])
		"perdida":
			r.append([str(x.get("pasado_hora_muda", h.ruben)), Copy.t("noche.nota_muda_perdida")])
	if x.get("billetera", false):
		r.append(["*", Copy.t("pasado.nota_billetera")])
	if x.has("pasado_sms_avisos"):
		r.append([h.amanecer, Copy.t("pasado.nota_buscaron")])
	return r


## La foto doblada de la billetera. Sentado, con la tecla de inspeccionar.
func billetera():
	if not _foto:
		var img := Image.new()
		if img.load_svg_from_string(FileAccess.get_file_as_string("res://afiches/billetera.svg"), .875) == OK:
			_foto = ImageTexture.create_from_image(img)
	j.sonido.play_fx("papel", j.nico.position + Vector3.UP)
	j.ver("billetera", Copy.t("pasado.billetera_titulo"), "", _foto)
	if not d.datos.get("billetera", false):
		d.datos.billetera = true
		d.guardar()
		# Lo que piensa Nico aparece cuando guarda la foto.
		_pensar = true


## Al salir de la partida, reiniciar o saltar con el panel: nada queda sonando ni callado.
func detener():
	sonando = ""
	_pensar = false
	_callar(false)
