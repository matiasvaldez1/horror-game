extends Control
## El Nokio de prepago de Nico: el aparato. Pantalla monocroma con mensajes, enviados, borradores, agenda,
## perdidas, linterna, tono y la viborita. Arranca apagado. Los mensajes salen de bandeja.gd (el modelo) y
## las llamadas de llamadas.gd (el motor): este archivo los monta, los deja en d.bandeja y d.llamadas, y
## sólo dibuja y atiende teclas. El hilo de Cami y el mensaje de voz no se leen acá: van a la hoja de
## lectura (hud.leer).
## Para los días: prender(), agendar(), ensenar(), presentar(fila, modo), animar_borrador(), llamar(quien)
## y las señales «prendio» y «cerrado». «quieto» son los segundos que lleva abierto sin que nadie lo toque.
const Copy = preload("res://copy.gd")
const Bandeja = preload("res://bandeja.gd")
const Llamadas = preload("res://llamadas.gd")
const Datos = preload("res://bandeja_datos.gd")
const Tramos = preload("res://tramos.gd")
const Campo = preload("res://campo_sonoro.gd")
const LETRA = preload("res://fuentes/Cousine-Bold.ttf")
const TINTA := Color("182923")
const LCD := Color("bad093")
const APAGADO := Color("899b77")
## La pantalla sin prender: el vidrio verde oscuro y lo poco que se adivina.
const NEGRO := Color("161c14")
const TONOS := ["nokio_tono", "nokio_tono2", "nokio_vibra"]
## Pantalla de la viborita: celdas de 10 px dentro del LCD.
const GRILLA := Vector2(452, 128)
const COLUMNAS := 25
const FILAS := 20
const CELDA := 10
const LISTA_Y := 126
const LISTA_ALTO := 208
## Renglones del cuerpo de un mensaje que entran en la pantalla, y su alto.
const RENGLONES := 9
const RENGLON := 18
## Donde no hay señal: el fondo. Valen las zonas que publique fondo.gd (ZONAS); mientras no las tenga, las
## del croquis de docs/diseno/CINCO-DIAS-TECNICO.md §3.9.
const FONDO := [Rect2(-4, 10.1, 14, 12), Rect2(-36, 18, 38, 30), Rect2(-70, 36, 40, 26)]
## El sábado, desde las 21:25, el teléfono de Julián está prendido: si Nico lo llama, suena en el mundo.
const JULIAN_PRENDE := 21 * 60 + 25
## Dónde suena si todavía nadie puso a Julián en el mundo: la banquina de enfrente.
const JULIAN_ESPERA := Vector3(-9, 1.0, -26.78)
## La pantalla prendida alumbra apenas; la linterna, como siempre. [alcance, ángulo, energía, color]
const LUZ_PANTALLA := [3.4, 58.0, .42, Color("#d5e8b4")]
const LUZ_FOCO := [8.0, 22.0, 1.7, Color("#eef3ff")]
## El cursor del borrador: segundos entre letra y letra al escribir, quieto y al borrar.
const CURSOR := {"antes": .9, "escribe": .34, "quieto": 1.0, "borra": .15}
## Milisegundos en que «¿Borrar…?» no acepta: la tecla que eligió «Borrar todos» no confirma sola.
const CONFIRMA_MS := 500
signal prendio(por: String)
signal cerrado
var j
var d
var bandeja
var llamadas
var modo := "menu"
var seleccion := 0
var primera := 0
## El id del mensaje abierto.
var actual := ""
var aviso := ""
var volver_a := "menu"
var lineas := []
var tecla := ""
## El rótulo de arriba de una lista (el submenú de Cami).
var cabeza := ""
## El cuerpo del mensaje abierto, renglón por renglón: [texto, "" | "numero"].
var cuerpo := []
## Lo que se escribe en el borrador mientras el cursor anda solo.
var borrador := ""
var luz: SpotLight3D
var abierto := false
var quieto := 0.0
var sin_senal: Array = FONDO
var _parpadeo := 0.
var _luz_modo := ""
var _desde := 0
var _cursor := ""
var _cursor_t := 0.0
var _partida: Dictionary
# Viborita
var vibora: Array[Vector2i] = []
var rumbo := Vector2i.RIGHT
var _proximo := Vector2i.RIGHT
var comida := Vector2i.ZERO
var puntos := 0
var perdio := false
var _paso := 0.
var _azar := RandomNumberGenerator.new()


func montar(juego):
	j = juego
	d = j.desvio
	j.hud.panel.add_child(self)
	size = Vector2(1152, 648)
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()
	# Una sola luz chica, sin sombra, pegada a la cámara y en el árbol desde la carga: es la linterna del
	# Nokio y también el resplandor de la pantalla abierta a oscuras, que no se pierde nunca. Es el mismo
	# nodo en los dos usos: no suma una luz ni una combinación nueva a las que ya pedía la linterna.
	luz = SpotLight3D.new()
	luz.name = "linterna_nokio"
	luz.position = Vector3(.14, -.12, 0)
	luz.rotation.x = .05
	luz.spot_attenuation = 1.3
	luz.light_specular = .1
	luz.visible = false
	j.nico.cam.add_child(luz)
	_poner_luz("foco")
	bandeja = Bandeja.new()
	bandeja.montar(d, j)
	bandeja.llego.connect(_llego)
	d.bandeja = bandeja
	llamadas = Llamadas.new()
	llamadas.name = "llamadas"
	j.mundo.add_child(llamadas)
	llamadas.montar(j, d)
	d.llamadas = llamadas
	j.registrar(llamadas, 6)
	var del_fondo = j.fondo.get_script().get_script_constant_map().get("ZONAS") if j.get("fondo") else null
	if del_fondo is Array and not del_fondo.is_empty():
		sin_senal = del_fondo


func _poner_luz(cual: String):
	if _luz_modo == cual:
		return
	_luz_modo = cual
	var v: Array = LUZ_FOCO if cual == "foco" else LUZ_PANTALLA
	luz.spot_range = v[0]
	luz.spot_angle = v[1]
	luz.light_energy = v[2]
	luz.light_color = v[3]


# --- Estado del aparato ------------------------------------------------------------------------


func prendido() -> bool:
	return d != null and d.datos.get("nokio_prendido", false)


## Prende el aparato. «por» queda en datos.nokio_prendio: "solo" si lo prendió quien juega, "sergio" si
## hubo que pedírselo. Lo que la red tenía guardado entra de a uno, con un timbre cada vez.
func prender(por := "solo"):
	if prendido():
		return
	d.datos.nokio_prendido = true
	d.datos.nokio_prendio = por
	bandeja.prender()
	j.sonido.cuerpo("clic")
	j.hud.refrescar_atajo()
	d.guardar()
	if abierto:
		_cambiar("menu")
	prendio.emit(por)


## El guion trae el teléfono a cuento (Sergio pide el número): desde acá el atajo enseña su tecla.
func ensenar():
	d.datos.nokio_atajo = true
	j.hud.refrescar_atajo()


## El atajo de arriba nombra la tecla recién cuando el teléfono está prendido o alguien lo trajo.
func a_la_vista() -> bool:
	return d != null and d.activo and (prendido() or d.datos.get("nokio_atajo", false))


## Los contactos, por id, en el orden de la agenda.
func contactos() -> Array:
	var extra: Array = d.datos.get("nokio_agenda", [])
	var lista := []
	for c in Datos.AGENDA:
		if c[0] in Datos.AGENDA_INICIAL or c[0] in extra:
			lista.append(c[0])
	return lista


## Los mensajes de la bandeja como los lista el aparato, lo más nuevo arriba: [id, remitente, cuándo,
## texto]. La fila de Cami no es un mensaje: de ella habla bandeja.cami_estado().
func mensajes() -> Array:
	var lista := []
	for id in bandeja.visibles():
		if id != Bandeja.CAMI:
			lista.append([id, bandeja.remitente(id), bandeja.cuando(id), bandeja.texto(id)])
	return lista


## Suma un contacto de la agenda que todavía no estaba (Sergio, el martes).
func agendar(quien: String):
	if quien in contactos():
		return
	if not d.datos.get("nokio_agenda") is Array:
		d.datos.nokio_agenda = []
	d.datos.nokio_agenda.append(quien)
	d.guardar()


## Rayitas de señal, de 0 a 4, según dónde está Nico: dos en la estación y en la ruta, cuatro en el pueblo
## y ninguna en el fondo.
func senal() -> int:
	if not d or not d.activo:
		return 0
	var p := Vector2(j.nico.global_position.x, j.nico.global_position.z)
	for zona in sin_senal:
		if zona.has_point(p):
			return 0
	return 4 if Campo.PUEBLO.has_point(p) else 2


## Carga de 0 a 1. Cada día arranca con la carga llena y baja con las horas del turno; la linterna y la
## viborita la gastan más. Nunca se apaga.
func bateria() -> float:
	var desde := maxi(0, int(d.h.minutos) - Tramos.minutos(Tramos.primero(d.dia)))
	return clampf(.96 - desde / 1440. * .9 - float(d.datos.get("nokio_gasto", 0.)) * .0006, .05, 1.)


## Lo que suena al entrar una llamada, según el tono elegido.
func timbre():
	j.sonido.cuerpo(TONOS[clampi(int(d.datos.get("nokio_tono", 0)), 0, TONOS.size() - 1)])
	j.hud.rotular("celular")


## Entró un mensaje. En la tanda que entra al prender suena el tono; uno suelto, el pitido de mensaje (o
## la vibración, si el tono elegido es sólo vibrar). Con el aparato guardado, además, avisa abajo.
func sonar_mensaje(id: String, en_tanda := false):
	if en_tanda:
		timbre()
	else:
		j.sonido.cuerpo("nokio_vibra" if int(d.datos.get("nokio_tono", 0)) == 2 else "sms")
		j.hud.rotular("sms")
	if not abierto:
		j.hud.aviso(Copy.t("movi.avisar", {"nombre": bandeja.remitente(id)}), 6.)


func _llego(_id: String):
	if abierto and modo == "inicio":
		var elegido = lineas[seleccion][1] if seleccion < lineas.size() else ""
		_cambiar("inicio")
		_elegir_fila(elegido)
	elif abierto:
		queue_redraw()


## Hay una luz de Nico prendida: la linterna del Nokio o su pantalla abierta (linterna.luz_propia la lee).
## Vale aunque la pantalla no esté alumbrando el mundo: de lejos se ve igual.
func foco_prendido() -> bool:
	return d != null and d.activo and (linterna() or (abierto and prendido()))


## La pantalla alumbra el mundo sólo donde hace falta: de noche, afuera o con la estación sin corriente.
## De día o bajo los tubos no se notaría, y prender una luz ahí sería pedirle al motor una combinación de
## luces que nadie precalentó.
func a_oscuras() -> bool:
	if not d.de_noche():
		return false
	return not j.adentro or str(j.corriente.get("estado")) in ["corte", "apagon"]


func linterna() -> bool:
	return d.activo and prendido() and d.datos.get("nokio_luz", false)


func _process(dt: float):
	if not d:
		return
	# Otra partida (empezar, continuar, un salto): el atajo vuelve a mirar si el teléfono ya está prendido.
	if not is_same(_partida, d.datos):
		_partida = d.datos
		j.hud.refrescar_atajo()
	var foco: bool = linterna() and not j.pausa
	var pantalla: bool = abierto and prendido() and d.activo and not j.pausa and a_oscuras()
	if foco or pantalla:
		_poner_luz("foco" if foco else "pantalla")
	if luz.visible != (foco or pantalla):
		luz.visible = foco or pantalla
	if foco:
		d.datos.nokio_gasto = float(d.datos.get("nokio_gasto", 0.)) + dt
	if not abierto or j.pausa:
		return
	quieto += dt
	if not visible:
		return
	_parpadeo += dt
	if _cursor != "":
		_mover_cursor(dt)
	if modo == "viborita":
		d.datos.nokio_gasto = float(d.datos.get("nokio_gasto", 0.)) + dt * .3
		_vibora(dt)
	elif modo == "borradores" and int(_parpadeo * 2.) != int((_parpadeo - dt) * 2.):
		queue_redraw()
	elif prendido() and bateria() < .25 and int(_parpadeo * 2.) != int((_parpadeo - dt) * 2.):
		queue_redraw()


# --- Abrir, cerrar y presentar -----------------------------------------------------------------


## La tecla del celular. Si está sonando, atiende; si no, saca el aparato: apagado, o en el menú. Nunca
## salta solo a un mensaje ni lo da por leído.
func abrir():
	if llamadas.atender("nokio"):
		return
	_sacar("")


func _sacar(pagina: String):
	j.ver("sms", "", "")
	j.hud.volver.hide()
	j.historia.cursor(true)
	abierto = true
	quieto = 0.0
	show()
	_cambiar(pagina if pagina != "" else ("menu" if prendido() else "apagado"))
	position.y = 45.
	create_tween().tween_property(self, "position:y", 0., .15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func cerrar():
	if not abierto:
		return
	if modo == "viborita":
		_cambiar("menu")
	_cortar_cursor()
	abierto = false
	hide()
	j.hud.volver.show()
	j.historia.cursor(false)
	cerrado.emit()


## Para un día: saca el aparato con una fila marcada y un modo ya puesto, sin que nadie lo busque.
##   presentar("cami", "opciones")     la fila de Cami con Abrir / Borrar todos / Atrás abierto. Desde
##                                     acá la fila se abre: antes contestaba «Ahora no».
##   presentar("", "borradores")       el borrador en pantalla (después, animar_borrador()).
##   presentar(id, "leer")             un mensaje abierto, esté o no en la bandeja.
##   presentar(id, "inicio")           la bandeja con esa fila marcada.
func presentar(fila: String, pagina := "inicio"):
	if not prendido():
		prender("guion")
	if fila == Bandeja.CAMI:
		d.datos.cami_abre = true
	if not abierto:
		_sacar("inicio")
	else:
		show()
		_cambiar("inicio")
	match pagina:
		"opciones":
			_elegir_fila(fila)
			if fila == Bandeja.CAMI and bandeja.cami_visible():
				_cambiar("opciones")
		"leer":
			if not bandeja.fila(fila).is_empty():
				actual = fila
				_cambiar("leer")
		"borradores":
			_cambiar("borradores")
		_:
			_elegir_fila(fila)
	quieto = 0.0


## La hoja de lectura tapa el aparato mientras dura; al salir, vuelve al submenú de Cami.
func a_la_hoja():
	hide()


## Está leyendo el hilo o escuchando el mensaje de voz (el aparato sigue en la mano, tapado por la hoja).
func leyendo() -> bool:
	return abierto and j.hud.lector.abierta


func de_la_hoja():
	if not abierto:
		return
	show()
	quieto = 0.0
	_cambiar("inicio")
	_elegir_fila(Bandeja.CAMI)
	if bandeja.cami_abre():
		_cambiar("opciones")


func _elegir_fila(id):
	for i in lineas.size():
		if lineas[i] is Array and lineas[i].size() > 1 and str(lineas[i][1]) == str(id):
			seleccion = i
			_seguir_seleccion()
			queue_redraw()
			return


# --- Páginas -----------------------------------------------------------------------------------


func _menu() -> Array:
	return [
		[Copy.t("movi.inicio"), "inicio"],
		[Copy.t("movi.salida"), "salida"],
		[Copy.t("movi.borradores"), "borradores"],
		[Copy.t("movi.agenda"), "agenda"],
		[Copy.t("movi.historial"), "historial"],
		[Copy.t("movi.linterna_apagar") if linterna() else Copy.t("movi.linterna_prender"), "linterna"],
		[Copy.t("movi.tono"), "tono"],
		[Copy.t("movi.viborita"), "viborita"],
	]


func _cambiar(pagina: String):
	_cortar_cursor()
	modo = pagina
	seleccion = 0
	primera = 0
	lineas.clear()
	cuerpo.clear()
	cabeza = ""
	tecla = Copy.t("movi.abrir")
	match modo:
		"apagado":
			tecla = Copy.t("movi.prender")
		"menu":
			lineas = _menu()
		"inicio":
			for id in bandeja.visibles():
				if id == Bandeja.CAMI:
					var leido: bool = bandeja.cami_estado() == "abrio" or d.datos.get("cami_hilo", "") == "leido"
					lineas.append([("  " + bandeja.nombre(id)) if leido else ("* " + Copy.t("movi.cami_fila")), id])
				else:
					var marca := "* " if bandeja.estado(id) == "nuevo" else "  "
					lineas.append([marca + bandeja.remitente(id) + "  " + bandeja.cuando(id, true), id])
			tecla = Copy.t("movi.leer")
		"salida":
			for e in bandeja.enviados():
				lineas.append(["  " + bandeja.remitente(e[0]) + "  " + e[2].get_slice(" ", 1), e[0]])
			if bandeja.cami_visible():
				lineas.append(["  " + Copy.t("movi.cami_enviados"), Bandeja.CAMI])
			tecla = Copy.t("movi.leer")
		"agenda":
			for quien in contactos():
				lineas.append([bandeja.nombre(quien), quien])
			tecla = Copy.t("movi.llamar")
		"historial":
			lineas = llamadas.perdidas()
			tecla = Copy.t("movi.llamar")
		"tono":
			var elegido := int(d.datos.get("nokio_tono", 0))
			var nombres := [Copy.t("movi.tono_clasico"), Copy.t("movi.tono_campanita"), Copy.t("movi.tono_vibrar")]
			for i in nombres.size():
				lineas.append([("* " if i == elegido else "  ") + nombres[i], i])
			seleccion = elegido
			tecla = Copy.t("movi.elegir")
		"viborita":
			_empezar_vibora()
			tecla = ""
		"leer":
			# Abrirlo es leerlo: recién acá deja de ser nuevo.
			if bandeja.estado(actual) == "nuevo":
				bandeja.marcar(actual, "leido")
			_armar_cuerpo()
			tecla = _tecla_de_leer()
		"responder":
			for r in bandeja.respuestas(actual):
				lineas.append([r[0], lineas.size(), r[2]])
			tecla = Copy.t("movi.enviar")
			seleccion = _libre(0, 1)
		"numeros":
			for n in bandeja.numeros(actual):
				lineas.append([Copy.t("movi.usar_numero", {"nombre": bandeja.nombre(n[1])}), n[1]])
			tecla = Copy.t("movi.llamar")
		"opciones":
			cabeza = Copy.t("movi.cami_fila")
			lineas = [
				[Copy.t("movi.cami_abrir"), "abrir"],
				[Copy.t("movi.cami_borrar"), "borrar"],
				[Copy.t("movi.cami_atras"), "atras"],
			]
			tecla = Copy.t("movi.elegir")
		"confirmar":
			_desde = Time.get_ticks_msec()
			tecla = Copy.t("movi.borrar")
		"borradores":
			borrador = Bandeja.texto_de(bandeja.hilo.borrador)
			tecla = Copy.t("movi.borrar") if borrador != "" else ""
		_:
			tecla = ""
	if lineas.is_empty() and modo not in ["leer", "viborita", "apagado", "confirmar", "borradores"]:
		tecla = ""
	_seguir_seleccion()
	queue_redraw()


## La tecla izquierda de un mensaje abierto. Uno sin respuestas, sin números y que no es de la casilla la
## deja vacía: no hay nada que hacer con él.
func _tecla_de_leer() -> String:
	if not bandeja.respuestas(actual).is_empty() and bandeja.respondido(actual) < 0:
		return Copy.t("movi.responder")
	var f: Array = bandeja.fila(actual)
	if not f.is_empty() and f[3] == "casilla":
		return Copy.t("movi.llamar_casilla")
	if not bandeja.numeros(actual).is_empty():
		return Copy.t("movi.numeros")
	return ""


## Parte el texto del mensaje en renglones de pantalla. Debajo de cada renglón de la red que trae un
## número de la agenda va, resuelto, de quién es: «Usar número → Mamá».
func _armar_cuerpo():
	cuerpo.clear()
	var numeros: Array = bandeja.numeros(actual)
	for parrafo in bandeja.texto(actual).split("\n"):
		for renglon in _partir(parrafo, 240., 15):
			cuerpo.append([renglon, ""])
		for n in numeros:
			if n[0] in parrafo:
				cuerpo.append([Copy.t("movi.usar_numero", {"nombre": bandeja.nombre(n[1])}), "numero"])


## Corta por palabras a un ancho, con la letra del aparato. Un párrafo vacío es un renglón en blanco.
static func _partir(texto: String, ancho: float, tam: int) -> PackedStringArray:
	var salida := PackedStringArray()
	var renglon := ""
	for palabra in texto.split(" ", false):
		var candidato := palabra if renglon == "" else renglon + " " + palabra
		if LETRA.get_string_size(candidato, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x <= ancho:
			renglon = candidato
			continue
		if renglon != "":
			salida.append(renglon)
		renglon = ""
		for c in palabra:
			if LETRA.get_string_size(renglon + c, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x > ancho:
				salida.append(renglon)
				renglon = ""
			renglon += c
	salida.append(renglon)
	return salida


func _atras():
	match modo:
		"menu", "apagado":
			j.cerrar()
		"leer":
			_cambiar(volver_a if volver_a in ["inicio", "salida"] else "inicio")
			_elegir_fila(actual)
		"responder", "numeros":
			_cambiar("leer")
		"aviso":
			_cambiar(volver_a)
		"opciones":
			_cambiar("inicio")
			_elegir_fila(Bandeja.CAMI)
		"confirmar":
			_cambiar("opciones")
			seleccion = 1
		_:
			_cambiar("menu")


func _avisar(texto: String, vuelve := ""):
	volver_a = vuelve if vuelve != "" else modo
	aviso = texto
	_cambiar("aviso")


func _aceptar():
	if modo == "viborita":
		if perdio:
			_empezar_vibora()
		return
	if tecla.is_empty():
		# Una tecla sin rótulo no hace nada con un mensaje abierto; en una lista vacía, vuelve.
		if modo not in ["leer", "borradores"]:
			_atras()
		return
	match modo:
		"apagado":
			prender("solo")
		"menu":
			var id: String = lineas[seleccion][1]
			if id == "linterna":
				d.datos.nokio_luz = not linterna()
				j.sonido.cuerpo("clic")
				lineas = _menu()
				queue_redraw()
				return
			_cambiar(id)
		"inicio", "salida":
			var id: String = lineas[seleccion][1]
			if id == Bandeja.CAMI:
				_fila_de_cami()
			elif modo == "salida":
				_avisar(bandeja.respuestas(id)[bandeja.respondido(id)][0])
			else:
				actual = id
				volver_a = "inicio"
				_cambiar("leer")
		"leer":
			if tecla == Copy.t("movi.responder"):
				_cambiar("responder")
			elif tecla == Copy.t("movi.llamar_casilla"):
				llamar("casilla")
			else:
				_cambiar("numeros")
		"responder":
			if seleccion < 0 or seleccion >= lineas.size() or lineas[seleccion][2]:
				return
			if senal() == 0:
				_avisar(Copy.t("movi.fallo"), "leer")
			elif bandeja.responder(actual, seleccion):
				j.sonido.cuerpo("clic")
				_avisar(Copy.t("movi.enviado"), "salida")
		"numeros", "agenda", "historial":
			llamar(str(lineas[seleccion][1]))
		"tono":
			d.datos.nokio_tono = lineas[seleccion][1]
			var cual := seleccion
			_cambiar("tono")
			seleccion = cual
			timbre()
		"opciones":
			match lineas[seleccion][1]:
				"abrir":
					bandeja.cami_abrir()
				"borrar":
					_cambiar("confirmar")
				_:
					_atras()
		"confirmar":
			if Time.get_ticks_msec() - _desde < CONFIRMA_MS and not j.prueba:
				return
			bandeja.cami_borrar()
			j.sonido.cuerpo("clic")
			_avisar(Copy.t("movi.cami_borrados"), "inicio")
		"borradores":
			# «Borrar» no borra nada: Nico vuelve al menú sin decir una palabra.
			_cambiar("menu")


## De martes a jueves la fila de Cami no entra: Nico guarda el teléfono. Es, con «Llamar *555», el único
## lugar del juego donde se dice esa frase.
func _fila_de_cami():
	if bandeja.cami_abre():
		_cambiar("opciones")
		return
	j.cerrar()
	j.hud.aviso(Copy.t("nico.ahora_no"), 3.0)


## Llama a alguien de la agenda (o a la casilla). El día puede quedarse con la llamada contestando true a
## responder("llamar:" + quien, 0); si no, pasa lo de siempre.
func llamar(quien: String):
	if senal() == 0:
		_avisar(Copy.t("movi.fallo"))
		return
	j.sonido.cuerpo("clic")
	if d._dia and d._dia.responder("llamar:" + quien, 0):
		return
	match quien:
		"casilla":
			j.cerrar()
			j.hud.aviso(Copy.t("nico.ahora_no"), 3.0)
		"cami":
			_avisar(Copy.t("movi.llamar_cami"))
		"sergio":
			_avisar(Copy.t("movi.llamar_sergio"))
		"julian":
			if d.dia < 3:
				# No marca y no dice nada: guarda el teléfono.
				j.cerrar()
			elif d.dia == 4 and int(d.h.minutos) >= JULIAN_PRENDE:
				_sonar_julian()
			else:
				_avisar(Copy.t("movi.llamar_julian"))
		"":
			_avisar(Copy.t("movi.privado_no"))
		_:
			# A la madre no la llama: guarda el teléfono sin decir nada.
			j.cerrar()


## El sábado, el teléfono de Julián suena donde esté él: un tono polifónico en lo oscuro, que lo delata.
func _sonar_julian():
	var donde := JULIAN_ESPERA
	var actores: Dictionary = j.gente.get("_actores") if j.gente.get("_actores") is Dictionary else {}
	if actores.has("julian") and actores.julian.raiz.visible:
		donde = actores.julian.raiz.global_position + Vector3.UP * 1.0
	d.datos.sab_llamo_julian = true
	j.sonido.play_fx("tono_julian", donde)
	j.hud.rotular("celular", donde)
	if j.persecucion.has_method("ruido"):
		j.persecucion.ruido(donde, 1.0)
	_avisar(Copy.t("movi.llamando", {"nombre": bandeja.nombre("julian")}))


# --- El borrador que se escribe solo -----------------------------------------------------------


## El cursor escribe lo que falta de hilo.borrador_sigue, se queda quieto y lo borra. Una sola vez por
## partida, con el borrador en pantalla (presentar("", "borradores")). Devuelve si arrancó.
func animar_borrador() -> bool:
	var sigue: String = Bandeja.texto_de(bandeja.hilo.borrador_sigue)
	var base: String = Bandeja.texto_de(bandeja.hilo.borrador)
	if d.datos.get("nokio_cursor", false) or modo != "borradores" or base == "":
		return false
	if sigue.length() <= base.length() or not sigue.begins_with(base):
		return false
	d.datos.nokio_cursor = true
	d.guardar()
	_cursor = "antes"
	_cursor_t = CURSOR.antes
	# Es lo que Nico no puede dejar de ver: mientras dura no suena nada de música.
	if j.get("musica"):
		j.musica.vedar(true)
	return true


func animando() -> bool:
	return _cursor != ""


func _mover_cursor(dt: float):
	_cursor_t -= dt
	if _cursor_t > 0.0:
		return
	var sigue: String = Bandeja.texto_de(bandeja.hilo.borrador_sigue)
	var base: String = Bandeja.texto_de(bandeja.hilo.borrador)
	match _cursor:
		"antes":
			_cursor = "escribe"
		"escribe":
			if borrador.length() < sigue.length():
				borrador = sigue.left(borrador.length() + 1)
				j.sonido.cuerpo("nokio_tecla")
				_cursor_t = CURSOR.escribe
			else:
				_cursor = "borra"
				_cursor_t = CURSOR.quieto
		"borra":
			if borrador.length() > base.length():
				borrador = borrador.left(borrador.length() - 1)
				j.sonido.cuerpo("nokio_tecla")
				_cursor_t = CURSOR.borra
			else:
				_cortar_cursor()
	queue_redraw()


## Con cualquier tecla, o al terminar, el borrador vuelve a decir lo que dice.
func _cortar_cursor():
	if _cursor == "":
		return
	_cursor = ""
	borrador = Bandeja.texto_de(bandeja.hilo.borrador)
	if j.get("musica"):
		j.musica.vedar(false)
	queue_redraw()


# --- Entrada -----------------------------------------------------------------------------------


func entrada(e):
	var toque: bool = (e is InputEventKey or e is InputEventMouseButton) and e.pressed and not e.is_echo()
	if toque:
		quieto = 0.0
	# Con la hoja de lectura abierta las teclas son de ella.
	if j.hud.lector.abierta:
		j.hud.lector.entrada(e)
		return
	if toque and _cursor != "":
		_cortar_cursor()
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if modo == "viborita" and _girar(e.keycode):
			return
		match e.keycode:
			KEY_C, KEY_TAB:
				j.cerrar()
			KEY_LEFT, KEY_BACKSPACE:
				_atras()
			KEY_RIGHT, KEY_E, KEY_ENTER, KEY_SPACE:
				_aceptar()
			KEY_UP, KEY_DOWN:
				_mover(-1 if e.keycode == KEY_UP else 1)
	elif e is InputEventMouseButton and e.pressed:
		var p: Vector2 = get_global_transform_with_canvas().affine_inverse() * e.position
		match e.button_index:
			MOUSE_BUTTON_RIGHT:
				_atras()
			MOUSE_BUTTON_WHEEL_UP:
				_mover(-1)
			MOUSE_BUTTON_WHEEL_DOWN:
				_mover(1)
			MOUSE_BUTTON_LEFT:
				for zona in filas_a_la_vista():
					if zona[0].has_point(p):
						# Una respuesta tachada tampoco se elige con un clic.
						if lineas[zona[1]].size() > 2 and lineas[zona[1]][2]:
							return
						seleccion = zona[1]
						_aceptar()
						return
				if p.y > 335 and p.y < 445 and absf(p.x - 576) < 140:
					if p.y < 375:
						if p.x < 576:
							_aceptar()
						else:
							_atras()
					elif absf(p.x - 576) < 42:
						if modo == "viborita":
							_girar(KEY_UP if p.y < 400 else KEY_DOWN)
						else:
							_mover(-1 if p.y < 400 else 1)
					elif p.x < 576:
						_aceptar()
					else:
						_atras()
				elif absf(p.x - 576) > 165:
					j.cerrar()


## En una lista con tachadas, la primera fila que se puede elegir desde i en ese sentido. -1 si no hay.
func _libre(i: int, sentido: int) -> int:
	for n in lineas.size():
		var k := posmod(i + n * sentido, lineas.size())
		if lineas[k].size() < 3 or not lineas[k][2]:
			return k
	return -1


func _mover(salto: int):
	if modo == "leer":
		var tope := maxi(0, cuerpo.size() - RENGLONES)
		var nueva := clampi(primera + salto, 0, tope)
		if nueva != primera:
			primera = nueva
			j.sonido.cuerpo("nokio_tecla")
			queue_redraw()
		return
	if lineas.is_empty():
		return
	var sigue := posmod(seleccion + salto, lineas.size())
	if modo == "responder":
		sigue = _libre(sigue, salto)
		if sigue < 0:
			return
	seleccion = sigue
	j.sonido.cuerpo("nokio_tecla")
	_seguir_seleccion()
	queue_redraw()


func _alto() -> int:
	if modo == "responder":
		return 66
	return 34 if modo in ["inicio", "salida", "historial"] else 41


func _lista_y() -> int:
	return LISTA_Y + (30 if cabeza != "" else 0)


func _entran() -> int:
	return maxi(1, (LISTA_ALTO - (_lista_y() - LISTA_Y)) / _alto())


## Las filas de la lista que están en pantalla: [rectángulo, índice]. Las usa el dibujo y el clic.
func filas_a_la_vista() -> Array:
	var filas := []
	if modo in ["leer", "aviso", "confirmar", "borradores", "apagado", "viborita"]:
		return filas
	var alto := _alto()
	for i in range(primera, mini(lineas.size(), primera + _entran())):
		filas.append([Rect2(451, _lista_y() + (i - primera) * alto, 250, alto - 2), i])
	return filas


## La lista se corre para que lo elegido quede siempre en la pantalla.
func _seguir_seleccion():
	if modo == "leer":
		return
	var entran := _entran()
	if seleccion < primera:
		primera = seleccion
	elif seleccion >= primera + entran:
		primera = seleccion - entran + 1


# --- Viborita -----------------------------------------------------------------------------------


func _empezar_vibora():
	_azar.randomize()
	vibora = [Vector2i(7, 10), Vector2i(6, 10), Vector2i(5, 10), Vector2i(4, 10)]
	rumbo = Vector2i.RIGHT
	_proximo = rumbo
	puntos = 0
	perdio = false
	_paso = 0.
	_nueva_comida()


func _nueva_comida():
	var libres := []
	for x in COLUMNAS:
		for y in FILAS:
			if Vector2i(x, y) not in vibora:
				libres.append(Vector2i(x, y))
	comida = libres[_azar.randi_range(0, libres.size() - 1)] if not libres.is_empty() else Vector2i(-1, -1)


## Flechas, o 2 4 6 8 del teclado como en el teléfono. No se puede dar media vuelta sobre sí misma.
func _girar(k: Key) -> bool:
	var hacia := Vector2i.ZERO
	match k:
		KEY_UP, KEY_2, KEY_KP_8:
			hacia = Vector2i.UP
		KEY_DOWN, KEY_8, KEY_KP_2:
			hacia = Vector2i.DOWN
		KEY_LEFT, KEY_4, KEY_KP_4:
			hacia = Vector2i.LEFT
		KEY_RIGHT, KEY_6, KEY_KP_6:
			hacia = Vector2i.RIGHT
		_:
			return false
	if not perdio and hacia != -rumbo:
		_proximo = hacia
	return true


## Un paso cada tanto; más rápido a medida que come.
func _vibora(dt: float):
	if perdio:
		return
	_paso += dt
	var cadencia := maxf(.075, .17 - puntos * .004)
	if _paso < cadencia:
		return
	_paso = 0.
	avanzar_vibora()


func avanzar_vibora():
	rumbo = _proximo
	var cabeza_nueva: Vector2i = vibora[0] + rumbo
	var afuera := cabeza_nueva.x < 0 or cabeza_nueva.y < 0 or cabeza_nueva.x >= COLUMNAS or cabeza_nueva.y >= FILAS
	if afuera or cabeza_nueva in vibora.slice(0, vibora.size() - 1):
		perdio = true
		if puntos > int(d.datos.get("viborita_record", 0)):
			d.datos.viborita_record = puntos
			d.guardar()
		j.sonido.cuerpo("nokio_choque")
		queue_redraw()
		return
	vibora.push_front(cabeza_nueva)
	if cabeza_nueva == comida:
		puntos += 1
		j.sonido.cuerpo("nokio_come")
		_nueva_comida()
	else:
		vibora.pop_back()
	queue_redraw()


# --- Dibujo -------------------------------------------------------------------------------------


func _pieza(x, y, w, h, color, radio = 5):
	var caja := StyleBoxFlat.new()
	caja.bg_color = Color(color)
	caja.set_corner_radius_all(radio)
	draw_style_box(caja, Rect2(x, y, w, h))


func _texto(x, y, ancho, s, tam = 16, color = TINTA, alineacion = HORIZONTAL_ALIGNMENT_CENTER):
	draw_string(LETRA, Vector2(x, y), s, alineacion, ancho, tam, color)


func _bloque(y, s, tam = 16):
	draw_multiline_string(
		LETRA,
		Vector2(455, y),
		s,
		HORIZONTAL_ALIGNMENT_LEFT,
		242,
		tam,
		-1,
		TINTA,
		TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	)


func _estado():
	var rayas := senal()
	for i in 4:
		draw_rect(Rect2(457 + 5 * i, 111 - i * 3, 3, 4 + i * 3), TINTA if i < rayas else APAGADO)
	var carga := bateria()
	var baja := carga < .25
	var arriba: String = Copy.t("movi.red") if rayas == 0 else j.hud.reloj.text
	if modo == "viborita":
		arriba = Copy.t("movi.viborita_marcador", {"puntos": puntos, "record": d.datos.get("viborita_record", 0)})
	elif baja and int(_parpadeo * 2.) % 2 == 1:
		arriba = Copy.t("movi.bateria_baja")
	_texto(482, 115, 182, arriba, 15)
	draw_rect(Rect2(666, 103, 25, 12), TINTA, false, 2.)
	draw_rect(Rect2(692, 106, 3, 6), TINTA)
	if not baja or int(_parpadeo * 2.) % 2 == 0:
		for i in ceili(carga * 4.):
			draw_rect(Rect2(668.5 + i * 5.5, 106, 4, 6), TINTA)
	draw_line(Vector2(451, 121), Vector2(701, 121), TINTA)


func _pantalla_vibora():
	var marco := Rect2(GRILLA - Vector2(2, 2), Vector2(COLUMNAS, FILAS) * CELDA + Vector2(4, 4))
	draw_rect(marco, TINTA, false, 1.)
	for parte in vibora:
		draw_rect(Rect2(GRILLA + Vector2(parte) * CELDA + Vector2(1, 1), Vector2(CELDA - 2, CELDA - 2)), TINTA)
	if comida.x >= 0:
		var c := GRILLA + Vector2(comida) * CELDA + Vector2(CELDA, CELDA) * .5
		draw_rect(Rect2(c - Vector2(2, 4), Vector2(4, 2)), TINTA)
		draw_rect(Rect2(c - Vector2(4, 2), Vector2(2, 4)), TINTA)
		draw_rect(Rect2(c + Vector2(2, -2), Vector2(2, 4)), TINTA)
		draw_rect(Rect2(c + Vector2(-2, 2), Vector2(4, 2)), TINTA)
	if perdio:
		draw_rect(Rect2(470, 196, 212, 66), LCD)
		draw_rect(Rect2(470, 196, 212, 66), TINTA, false, 2.)
		_texto(470, 222, 212, Copy.t("movi.viborita_fin"), 17)
		_texto(470, 248, 212, Copy.t("movi.viborita_puntos", {"puntos": puntos}), 15)


## El mensaje abierto: quién y cuándo arriba, y el cuerpo que se corre con las flechas.
func _pantalla_leer():
	_texto(
		455, 143, 242, bandeja.remitente(actual) + "  " + bandeja.cuando(actual), 15, TINTA, HORIZONTAL_ALIGNMENT_LEFT
	)
	draw_line(Vector2(455, 150), Vector2(697, 150), APAGADO)
	for i in range(primera, mini(cuerpo.size(), primera + RENGLONES)):
		var y := 168 + (i - primera) * RENGLON
		if cuerpo[i][1] == "numero":
			var largo := LETRA.get_string_size(cuerpo[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
			draw_rect(Rect2(455, y - 13, largo + 8, RENGLON - 1), TINTA)
			_texto(459, y, 236, cuerpo[i][0], 14, LCD, HORIZONTAL_ALIGNMENT_LEFT)
		else:
			_texto(455, y, 242, cuerpo[i][0], 15, TINTA, HORIZONTAL_ALIGNMENT_LEFT)
	_barra(cuerpo.size(), RENGLONES, 156, 172)


## Barra de desplazamiento fina, como en la pantalla de un teléfono, sólo si no entra todo.
func _barra(total: int, entran: int, y: float, alto: float):
	if total <= entran:
		return
	var largo := alto * float(entran) / total
	var desde := y + (alto - largo) * float(primera) / (total - entran)
	draw_line(Vector2(699, y), Vector2(699, y + alto), APAGADO, 1.)
	draw_rect(Rect2(697, desde, 4, largo), TINTA)


func _pantalla_borrador():
	var arriba: String = Bandeja.texto_de(bandeja.hilo.borrador_cabeza)
	if borrador == "":
		_texto(454, 228, 244, Copy.t("movi.vacio"))
		return
	var y := 143
	for renglon in arriba.split("\n"):
		_texto(455, y, 242, renglon, 14, TINTA, HORIZONTAL_ALIGNMENT_LEFT)
		y += 17
	draw_line(Vector2(455, y - 8), Vector2(697, y - 8), APAGADO)
	y += 14
	var renglones := _partir(borrador, 232., 16)
	for i in renglones.size():
		_texto(455, y + i * 20, 242, renglones[i], 16, TINTA, HORIZONTAL_ALIGNMENT_LEFT)
	# El cursor: una barra al final de lo escrito, que parpadea cuando nadie escribe.
	if _cursor in ["escribe", "borra"] or int(_parpadeo * 2.) % 2 == 0:
		var ultimo: String = renglones[renglones.size() - 1]
		var x := 455 + LETRA.get_string_size(ultimo, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 2
		draw_rect(Rect2(x, y + (renglones.size() - 1) * 20 - 14, 8, 16), TINTA)


func _pantalla_lista():
	var alto := _alto()
	var arriba := _lista_y()
	var zona := LISTA_ALTO - (arriba - LISTA_Y)
	var entran := _entran()
	if cabeza != "":
		_texto(455, 144, 242, cabeza, 17)
		draw_line(Vector2(455, 152), Vector2(697, 152), APAGADO)
	for fila in filas_a_la_vista():
		var r: Rect2 = fila[0]
		var i: int = fila[1]
		var y := int(r.position.y)
		var tachada: bool = lineas[i] is Array and lineas[i].size() > 2 and lineas[i][2]
		if i == seleccion and not tachada:
			draw_rect(r, TINTA)
		var contenido: String = lineas[i][0] if lineas[i] is Array else lineas[i]
		var color: Color = LCD if i == seleccion and not tachada else TINTA
		if modo != "responder":
			_texto(459, y + (23 if alto < 40 else 26), 228, contenido, 17, color, HORIZONTAL_ALIGNMENT_LEFT)
			continue
		if tachada:
			color = Color(TINTA, .5)
		var renglones := _partir(contenido, 228., 15)
		for k in mini(renglones.size(), 3):
			var base := y + 21 + k * 19
			_texto(459, base, 228, renglones[k], 15, color, HORIZONTAL_ALIGNMENT_LEFT)
			if tachada:
				# La que Nico no puede mandar: se ve, con una raya encima.
				var largo := LETRA.get_string_size(renglones[k], HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
				draw_line(Vector2(457, base - 5), Vector2(461 + largo, base - 5), TINTA, 2.)
	_barra(lineas.size(), entran, arriba, zona)


func _draw():
	if not visible:
		return
	var encendido := modo != "apagado"
	# Carcasa bicolor, guarda de goma y teclado de membrana.
	_pieza(429, 36, 317, 559, "08090a99", 57)
	_pieza(418, 20, 316, 558, "14171b", 56)
	_pieza(422, 19, 308, 552, "88949a", 53)
	_pieza(425, 24, 302, 540, "343e50", 51)
	_pieza(431, 28, 290, 367, "1a1f29", 43)
	_pieza(535, 39, 82, 9, "0a0d14")
	for i in 15:
		draw_circle(Vector2(541 + 5 * i, 43), 1.2, Color("65707d"))
	_texto(437, 72, 278, Copy.t("movi.marca"), 13, Color("c2c5bb"))
	_pieza(439, 83, 274, 291, "626a6d", 12)
	_pieza(442, 86, 268, 285, "101719", 10)
	_pieza(446, 90, 260, 277, LCD if encendido else NEGRO, 7)
	if encendido:
		_pieza(448, 92, 256, 4, "9ab47c", 2)
		_estado()
	if modo == "apagado":
		_texto(454, 228, 244, Copy.t("movi.apagado"), 16, Color(APAGADO, .45))
	elif modo == "viborita":
		_pantalla_vibora()
	elif modo == "leer":
		_pantalla_leer()
	elif modo == "aviso":
		_bloque(160, aviso)
	elif modo == "confirmar":
		_bloque(
			160, Copy.t("movi.cami_confirmar", {"recibidos": bandeja.hilo.recibidos, "enviados": bandeja.hilo.enviados})
		)
	elif modo == "borradores":
		_pantalla_borrador()
	elif lineas.is_empty():
		_texto(454, 228, 244, Copy.t("movi.vacio"))
	else:
		_pantalla_lista()
	var tinta := TINTA if encendido else Color(APAGADO, .7)
	draw_line(Vector2(451, 334), Vector2(701, 334), tinta)
	var izquierda := tecla
	if modo == "viborita":
		izquierda = Copy.t("movi.viborita_otra") if perdio else ""
	_texto(455, 355, 122, izquierda, 16, tinta)
	_texto(586, 355, 109, Copy.t("movi.cerrar") if modo in ["menu", "apagado"] else Copy.t("movi.atras"), 16, tinta)
	for x in [447, 625]:
		_pieza(x, 386, 80, 35, "121820", 16)
		_pieza(x, 383, 80, 32, "adb3b4", 15)
		draw_line(Vector2(x + 24, 398), Vector2(x + 56, 398), TINTA, 3)
	draw_circle(Vector2(576, 405), 36, Color("121820"))
	draw_circle(Vector2(576, 403), 32, Color("a4aeb9"))
	for sg in [-1, 1]:
		for i in [-1, 1]:
			draw_line(Vector2(576, 403 + sg * 23), Vector2(576 + i * 9, 403 + sg * 15), TINTA, 3)
	draw_circle(Vector2(576, 403), 10, Color("3e4651"))
	for i in 12:
		var x := 452 + (i % 3) * 86
		var y := 444 + (i / 3) * 28
		_pieza(x, y + 3, 76, 23, "161a22", 10)
		_pieza(x, y, 76, 23, "697583", 10)
		_texto(
			x,
			y + 17,
			76,
			["1  .", "2 ABC", "3 DEF", "4 GHI", "5 JKL", "6 MNO", "7 PQRS", "8 TUV", "9 WXYZ", "*", "0  +", "#"][i],
			13,
			Color("eef3e8")
		)
	_texto(
		0, 619, 1152, Copy.t("movi.ayuda_viborita") if modo == "viborita" else Copy.t("movi.ayuda"), 16, Color("e3e5d9")
	)
