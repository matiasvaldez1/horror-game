extends Node3D
## Los dos finales, ejecutados por quien juega (docs/diseno/CINCO-DIAS.md §10 «La captura» y §11;
## CINCO-DIAS-TECNICO.md §3.12). La captura es un lugar, no un fallo: el pie del paredón. Ahí Julián
## pregunta y hay dos caminos reales con cualquier puntaje:
##   ENTREGARSE  una frase («En el monte. Yo te llevo.»). Los puntos gradúan qué puede decir después
##               (conciencia.opciones_confesion): «Perdoname.» está siempre tachada.
##   HUIR        la mano en la linterna de Julián y tres pulsaciones de «Pegar». No hay vuelta después de
##               la primera, no hay fundido y el golpe no se ve: se mueve el haz.
## Ninguna de las dos se tacha nunca. Negar se puede una vez. Sin entrada no hay final: Julián habla cada
## 40 s y espera. La elección y cada golpe esperan hasta que el jugador actúe.
## Todo lo demás sigue solo: una línea que nadie pasa sigue a los 14 s y «¿Qué le hiciste?», sin
## respuesta, es «…».
##
## API: capturar(), opciones(), elegir(id), confesar(frase), golpe(), rodar(cual), entrar(paso),
## saltar_paso(), hablar(…), responder(nodo, i), limpiar(), reponer(datos).
## Estado: "" | "captura" | "eleccion" | "entrega" | "huida" | "epilogo" | "fin".
## Rendimiento: sin final en curso, avanzar() vuelve en la primera línea. No hay luces nuevas: la que
## queda en el piso (y después en la mano de Nico) es la de Julián, que sale de su mano. Las balizas y el
## resplandor son material que brilla. La utilería está armada desde la carga (plano_final.gd).
const Copy = preload("res://copy.gd")
const Arenas = preload("res://persecucion_arenas.gd")
const Fondo = preload("res://fondo.gd")
const Rutinas = preload("res://rutinas.gd")
const ACTOR := "hombre"
## Sin elegir, Julián habla cada tanto. Entre golpe y golpe, lo mismo: su mano en el tobillo.
## (Un segundo antes de los cuarenta: quien lo mide no tolera uno de más.)
const ESPERA := 39.0
## Una línea de Julián que nadie pasa sigue sola; la pregunta de la confesión, sin respuesta, es callar.
const LINEA := 14.0
const CONFESION := 39.0
const SILENCIO_ENTREGA := 5.0
const SILENCIO_HUIDA := 10.0
const GOLPES := 3
## Lo que dura el barrido del haz en cada golpe: mientras tanto no entra otro.
const BARRIDO := .75
## El prompt «Arrancar» sigue solo a los tantos segundos: lo que había que decidir ya se decidió.
const ARRANCAR := 30.0
const TARJETA := 7.5
## Cuánto queda en pantalla cada mensaje de la madre si nadie lo pasa.
const SMS := [14.0, 10.0]
## Dónde cae la linterna de Julián (a dos palmos de la mano derecha de Nico) y hacia dónde queda
## alumbrando: el pie del paredón, donde quedó el teléfono si lo tiró.
const LINTERNA := Vector3(-47.22, .07, 49.08)
const LINTERNA_MIRA := Vector3(-46.6, .12, 46.6)
## Camila en la pasarela (la misma del tajamar) y en el claro, por última vez.
const PASARELA := [Vector3(-45.4, 1.31, 46.4), Vector3(-45.4, 1.3, 40.0)]
const CLARO_CAMILA := Vector3(-5.55, 0, 45.7)
## Julián de rodillas junto a la tierra y su linterna en el pasto.
const CLARO_JULIAN := Vector3(-3.0, 0, 44.1)
const CLARO_LINTERNA := [Vector3(-5.2, .09, 46.9), Vector3(-3.5, .25, 44.6)]
## Hacia dónde queda mirando Nico en cada golpe [rumbo, cabeceo] y, al final, el agua.
const HAZ := [[.35, -.12], [1.52, -.34], [1.1, .92], [1.45, -.42]]
## El amanecer de ENTREGARSE: quién está en el playón.
## En coordenadas del patrullero: unos metros adelante, a la vista entre los dos asientos.
const SERGIO := Vector3(-.55, 0, -7.6)
const GOMEZ := Vector3(.5, 0, -8.9)
const IRMA_PUERTA := Vector3(-55.2, 0, -35.2)
## Lo que suena en la ruta de noche: los segundos del plano en que vibra el Nokio (tres veces) y los dos
## que siguen sobre el negro.
const LLAMA := [8.0, 12.5, 17.0]
const LLAMA_DURA := 2.8
const LLAMA_NEGRO := [1.6, 5.2]
var j
var d
var p
var estado := ""
var etapa := ""
var golpes := 0
## Las tarjetas que ya salieron, por clave y en orden (lo leen las pruebas).
var tarjetas: Array = []
## El mensaje de la madre que se mostró en ENTREGARSE.
var sms_final := ""
## Lo que se le ofreció a Nico en la última pregunta: ids alineados con las respuestas.
var ofrecidas: Array = []
var _t := 0.0
var _nodo := ""
var _linea_t := 0.0
var _espera_i := 0
var _pendiente := ""
var _cola: Array = []
var _luego := ""
var _barrido := 0.0
var _dura := BARRIDO
var _de := Vector2.ZERO
var _a := Vector2.ZERO
var _mudo := 0.0
var _dicho := {}
var _vibra := 0
var _conectado := false
var _puesta := false


func montar(juego):
	j = juego
	name = "Finales"


func _conectar():
	d = j.desvio
	p = j.persecucion
	if _conectado:
		return
	_conectado = true
	j.plano_final.empezo.connect(_plano_empezo)
	j.plano_final.terminado.connect(_plano_termino)
	j.plano_final.pulsado.connect(_plano_pulsado)
	j.ui.saltar_corte.connect(_tarjeta_pasada, CONNECT_DEFERRED)


## Deja su parte del mundo como dicen los datos de la partida, y de nada más: lo usan el cierre de día,
## la retoma y el salto del panel. Un final a medias no se guarda: se vuelve a la pregunta (o al paso).
func reponer(datos: Dictionary):
	limpiar()
	_conectar()
	if datos.get("sab_telefono", "") == "julian":
		# Lo levantó Julián del agua: ya no está al pie del paredón.
		j.tajamar.reponer({"celular_cami_donde": "mochila"})


## El prompt de [E] de una zona suya. "" si no es suya.
func texto(_id: String) -> String:
	return ""


## true si se quedó con la acción.
func accion(_id: String) -> bool:
	return false


func limpiar():
	if estado == "" and _pendiente == "" and not _puesta:
		return
	if d and estado != "" and j.ui.modo == "dialogo" and j.historia.pendiente == "d/" + _nodo:
		j.historia.jugar()
	estado = ""
	etapa = ""
	_pendiente = ""
	_nodo = ""
	_cola = []
	_luego = ""
	golpes = 0
	_barrido = 0.0
	_espera_i = 0
	_dicho = {}
	_vibra = 0
	j.plano_final.cortar()
	_desvestir()
	if p and p.foco_suelto():
		p.recoger_foco()


# --- Hablar -----------------------------------------------------------------------


## Una línea de alguien con sus respuestas. El director sólo sabe nombrar a Sergio y a Nico: acá va el
## nombre que se ve. Las tachadas se ven y no se pueden elegir.
func hablar(nodo: String, actor: String, nombre: String, linea: String, opciones: Array = [], tachadas: Array = []):
	_conectar()
	d.habladas += 1
	d._dicho = [nodo, actor, linea, opciones, tachadas]
	_nodo = nodo
	_linea_t = 0.0
	j.historia.hablar("d/" + nodo, nombre, linea, opciones, "" if actor in ["nico", "voz", "telefono"] else actor)


func _julian(nodo: String, linea: String, opciones: Array = [], tachadas: Array = []):
	if opciones.is_empty():
		opciones = [Copy.t("sabado.nico_calla")]
	hablar(nodo, ACTOR, Copy.t("movi.julian"), linea, opciones, tachadas)


## Algo dicho sin abrir una charla: el renglón de abajo (o el del plano, si hay uno en pantalla) y la voz.
func _decir(quien: String, linea: String, segundos := 3.2):
	d.habladas += 1
	if j.ui.modo == "plano":
		j.plano_final.subtitulo(linea, segundos)
	else:
		j.hud.aviso("")
		j.hud.aviso(linea, segundos, 2)
	j.sonido.voz(j.historia.VOCES.get(quien, quien))


func _ir(nueva: String):
	etapa = nueva
	_t = 0.0


# --- El reloj ---------------------------------------------------------------------


func avanzar(dt: float):
	if estado == "" or estado == "fin":
		return
	if not _vale():
		limpiar()
		return
	_t += dt
	if j.ui.modo == "dialogo":
		_en_charla(dt)
		return
	if j.ui.modo == "corte":
		return
	if etapa == "tarjetas":
		_tarjetas()
		return
	match estado:
		"captura":
			if etapa == "cae" and _t >= 1.6:
				_ir("foto")
				_julian(
					"captura",
					Copy.t("sabado.julian_quieto") if d.datos.get("sab_quieto", false) else Copy.t("sabado.julian_foto")
				)
			elif etapa == "foto" and _t >= 1.0:
				a_la_eleccion()
		"eleccion":
			if _t >= .8:
				_preguntar(Copy.t("sabado.julian_pregunta"))
		"entrega":
			_entrega(dt)
		"huida":
			_huida(dt)


## El final en curso sigue teniendo sentido: la campaña está en la captura o en el final y los dos siguen
## al pie del paredón (la persecución no volvió a empezar).
func _vale() -> bool:
	if d == null or not d.activo or d.dia != 4 or d.final != "":
		return false
	if not p.terminada:
		return false
	return d.fase == "sab_final" or (d.fase == "sab_tajamar" and d.paso == "captura")


## Con una charla abierta: la elección no vence, pero no queda muda; lo demás sigue solo.
func _en_charla(dt: float):
	if _nodo == "" or j.historia.pendiente != "d/" + _nodo:
		return
	_linea_t += dt
	match _nodo:
		"eleccion":
			if _linea_t >= ESPERA:
				var lineas := [
					Copy.t("sabado.julian_espera"),
					Copy.t("sabado.julian_espera_dos"),
					Copy.t("sabado.julian_espera_tres")
				]
				_preguntar(lineas[_espera_i % lineas.size()])
				_espera_i += 1
		"e_que":
			if _linea_t >= CONFESION:
				j.ui.aceptada.emit(ofrecidas.find("callar"))
		_:
			if _linea_t >= LINEA:
				j.ui.aceptada.emit(0)


## Los pasos del día cuando hay algo abierto o no: el reloj de los finales es avanzar().
func dia(_dt: float):
	pass


func esperar(_dt: float):
	pass


# --- La captura -------------------------------------------------------------------


## Lo llama la persecución en el medio del negro: los dos ya están al pie del paredón. La linterna de
## Julián cae a dos palmos de la mano derecha de Nico y queda prendida.
func capturar():
	_conectar()
	if not d.activo or d.dia != 4:
		return
	var pendiente := _pendiente
	limpiar()
	estado = "captura"
	_ir("cae")
	tarjetas = []
	sms_final = ""
	p.soltar_foco(Transform3D(Basis.looking_at((LINTERNA_MIRA - LINTERNA).normalized()), LINTERNA))
	j.sonido.play_fx("linterna_rueda", LINTERNA)
	# Desde acá las charlas frenan la vista de Nico, como siempre.
	j.sin_congelar = false
	# El cerco de la arena ya no hace falta (está agarrado) y los planos de después lo llevan lejos.
	if j.afueras:
		j.afueras.cerco([])
	if j.culpa.activa() == "":
		j.culpa.aparecer("pasarela_espaldas", PASARELA[0], PASARELA[1])
	# Ella sigue en la pasarela, pero lo que pasó acá ya pasó: la pieza de la captura entra después.
	if j.get("musica"):
		j.musica.vedar(false)
	if d.datos.get("sab_telefono", "") == "julian":
		j.tajamar.reponer({"celular_cami_donde": "mochila"})
	if pendiente != "":
		_desde(pendiente)


## Retomar o saltar a un paso del final: primero los dos al pie del paredón, después el paso.
func entrar(paso: String):
	_conectar()
	if estado == paso or (estado == "captura" and paso == "eleccion") or estado == "fin":
		return
	limpiar()
	_pendiente = paso
	if p.terminada:
		capturar()
		return
	if not p.activa:
		p.empezar(Arenas.ARENAS.size() - 1)
	p.forzar("captura")


func _desde(paso: String):
	match paso:
		"eleccion":
			estado = "eleccion"
			_ir("pregunta")
		"entrega":
			estado = "entrega"
			_ir("viva")
		"huida":
			estado = "huida"
			_ir("mano")
		"epilogo":
			_tarjetas_finales(str(d.datos.get("sab_final", "entrega")))


## De la captura a la pregunta: el tramo del final, que guarda.
func a_la_eleccion():
	if estado != "captura":
		return
	estado = "eleccion"
	_ir("pregunta")
	if d.fase != "sab_final":
		d.ir("sab_final")
	j.hud.aviso("")


# --- La elección ------------------------------------------------------------------


## Entregarse, negar (una vez) y la linterna: [[id, texto, habilitada]].
func opciones() -> Array:
	var textos := {
		"entrega": Copy.t("sabado.op_entregarse"),
		"negar": Copy.t("sabado.op_negar"),
		"huida": Copy.t("sabado.op_huir"),
	}
	var lista := []
	for fila in d.conciencia.opciones_final():
		lista.append([fila[0], textos[fila[0]], fila[2]])
	return lista


## La pregunta, en modo final: nada apuntado de entrada y dos segundos de gracia.
func _preguntar(linea: String):
	var respuestas := []
	var tachadas := []
	ofrecidas = []
	for fila in opciones():
		if not fila[2]:
			tachadas.append(respuestas.size())
		respuestas.append(fila[1])
		ofrecidas.append(fila[0])
	_ir("pregunta")
	_julian("eleccion", linea, respuestas, tachadas)
	j.ui.decisivo()


## La decisión, ejecutada por quien juega: "entrega", "negar" o "huida".
func elegir(id: String):
	if estado != "eleccion":
		return
	match id:
		"negar":
			if d.datos.get("sab_nego", false):
				_ir("pregunta")
				return
			d.datos.sab_nego = true
			d.guardar()
			_ir("negar")
			_julian("negar", Copy.t("sabado.julian_negar"))
		"entrega":
			d.datos.sab_final = "entrega"
			estado = "entrega"
			_ir("viva")
			d.objetivo("entrega", false)
		"huida":
			d.datos.sab_final = "huida"
			estado = "huida"
			_ir("mano")
			d.objetivo("huida", false)


## Lo que contestó quien juega en una charla de los finales. false si el nodo no es de acá.
func responder(nodo: String, i: int) -> bool:
	if not (
		nodo
		in ["captura", "eleccion", "negar", "negar_telefono", "e_viva", "e_que", "e_telefono", "e_julian", "e_caminar"]
	):
		return false
	if estado == "" or nodo != _nodo:
		return true
	_nodo = ""
	match nodo:
		"captura":
			a_la_eleccion()
		"eleccion":
			if i >= 0 and i < ofrecidas.size():
				elegir(ofrecidas[i])
		"negar":
			if d.decision("celular_cami") == "tiro" and d.datos.get("sab_telefono", "") == "":
				# El haz de la linterna caída lo alumbra, en dos palmos de agua. Julián lo levanta.
				d.datos.sab_telefono = "julian"
				j.tajamar.chapoteo(j.tajamar.CELULAR)
				j.tajamar.reponer({"celular_cami_donde": "mochila"})
				d.guardar()
				_julian("negar_telefono", Copy.t("sabado.julian_telefono_agua"))
			else:
				_ir("pregunta")
		"negar_telefono":
			_ir("pregunta")
		"e_viva":
			_ir("silencio")
		"e_que":
			if i >= 0 and i < ofrecidas.size():
				_contestar(ofrecidas[i])
		"e_telefono":
			_ir("que")
		"e_julian":
			_julian("e_caminar", Copy.t("final.e_caminar"))
		"e_caminar":
			rodar("entrega")
	return true


# --- ENTREGARSE -------------------------------------------------------------------


## La prueba que Nico puede poner: "telefono" (está en la mochila y lo miró), "telefono_agua" (lo tiró y
## Julián todavía no lo encontró) o "".
func extra() -> String:
	if d.datos.get("sab_telefono", "") != "":
		return ""
	match d.decision("celular_cami"):
		"guardo":
			return "telefono"
		"tiro":
			return "telefono_agua"
	return ""


## «¿Qué le hiciste?»: lo que Nico puede decir, con sus tachadas. [[id, texto, habilitada]].
func confesion() -> Array:
	var textos := {
		"mate": Copy.t("final.e_op_mate"),
		"irse": Copy.t("final.e_op_irse"),
		"perdon": Copy.t("final.e_op_perdon"),
		"callar": Copy.t("final.e_op_callar"),
	}
	var lista := []
	for fila in d.conciencia.opciones_confesion():
		lista.append([fila[0], textos[fila[0]], fila[2]])
	match extra():
		"telefono":
			lista.append(["telefono", Copy.t("final.e_telefono"), true])
		"telefono_agua":
			lista.append(["telefono_agua", Copy.t("final.e_telefono_agua"), true])
	return lista


func _preguntar_que():
	var respuestas := []
	var tachadas := []
	ofrecidas = []
	for fila in confesion():
		if not fila[2]:
			tachadas.append(respuestas.size())
		respuestas.append(fila[1])
		ofrecidas.append(fila[0])
	_ir("que")
	_julian("e_que", Copy.t("final.e_que"), respuestas, tachadas)


func _contestar(id: String):
	if id in ["telefono", "telefono_agua"]:
		# Decir dónde está es entregar la prueba.
		d.datos.sab_telefono = "nico"
		_julian("e_telefono", Copy.t("final.e_julian_telefono"))
		return
	confesar(id)


## Lo que Nico dice cuando se entrega: "callar" | "irse" | "mate". Una tachada no se dice.
func confesar(frase: String):
	if estado != "entrega" or not d.conciencia.puede_decir(frase):
		return
	d.datos.sab_confesion = frase
	d.h.medir("c:%d" % ["callar", "irse", "mate"].find(frase))
	_ir("dijo")
	var respuesta := Copy.t("final.e_julian_minuto")
	if frase == "callar":
		respuesta = Copy.t("final.e_julian_callar")
	elif d.datos.get("sab_oyo_minuto", false):
		respuesta = Copy.t("final.e_julian_sola")
	_julian("e_julian", respuesta)


func _entrega(dt: float):
	match etapa:
		"viva":
			if _t >= .7:
				_julian("e_viva", Copy.t("final.e_viva"), [Copy.t("final.e_no")])
		"silencio":
			if _t >= SILENCIO_ENTREGA:
				# Lo suelta. Se sienta en las piedras.
				j.manos.agarrada = false
				j.gente.reposo(ACTOR, "sentada")
				_preguntar_que()
		"que":
			if _t >= .6:
				_preguntar_que()
		"dijo":
			if _t >= 1.0:
				_julian("e_caminar", Copy.t("final.e_caminar"))
		"plano:sendero_arriba":
			# Sin «izquierda» ni «derecha»: vale viniendo de cualquier lado.
			if _una_vez("tronco", 2.4):
				_decir("nico", Copy.t("final.e_tronco"), 4.2)
		"plano:claro":
			_claro(dt)
		"plano:entrega":
			_amanecer()


## Los planos y el cierre de un final: "entrega" o "huida". Lo llama la charla (o los tres golpes).
func rodar(cual: String):
	if cual == "entrega":
		if estado != "entrega":
			return
		_plano("sendero_arriba")
	elif estado == "huida":
		_plano("claro_vacio")


func _plano(id: String):
	_ir("plano:" + id)
	_vestir(id)
	j.plano_final.rodar(id)


## Lo que hay en cada plano. Nada se crea: se muestra, se ubica.
func _vestir(id: String):
	_puesta = true
	var n = j.nico
	match id:
		"sendero_arriba", "tala":
			# El haz de Julián en la espalda.
			var plano: Dictionary = j.plano_final.PLANOS[id]
			var ojos: Vector3 = plano.desde[0]
			var hacia: Vector3 = (plano.desde[1] - ojos).normalized()
			# De atrás y a un costado: se ve el haz pasar, no el cono por dentro.
			var adelante: Vector3 = Vector3(hacia.x, 0, hacia.z).normalized()
			var atras: Vector3 = ojos - adelante * 1.4 + adelante.cross(Vector3.UP) * -1.0
			atras.y = 1.08
			p.soltar_foco(Transform3D(Basis.looking_at((plano.desde[1] + Vector3.UP * .3 - atras).normalized()), atras))
			j.gente.ocultar(ACTOR)
			j.culpa.desaparecer()
		"claro":
			var hacia: Vector3 = Fondo.TIERRA - CLARO_JULIAN
			j.gente.ubicar(ACTOR, CLARO_JULIAN, atan2(hacia.x, hacia.z))
			j.gente._actores[ACTOR].area.collision_layer = 0
			j.gente.reposo(ACTOR, "agachada")
			p.soltar_foco(
				Transform3D(Basis.looking_at((CLARO_LINTERNA[1] - CLARO_LINTERNA[0]).normalized()), CLARO_LINTERNA[0])
			)
			# Parada en el borde, de espaldas. Es la última vez, y no es un alivio.
			n.position = Vector3(-6.5, 0, 47.3)
			j.culpa.aparecer("claro_ultima", CLARO_CAMILA, Fondo.TIERRA)
		"claro_vacio":
			# Nadie. Lo que alumbra es la linterna de Julián, en la mano de Nico.
			j.gente.ocultar(ACTOR)
			_alumbrar(j.plano_final.PLANOS[id], Transform3D.IDENTITY, j.plano_final.PLANOS[id].desde[1])
		"auto_gris":
			_al_auto(true)
			_alumbrar(j.plano_final.PLANOS[id], j.acecho.auto().global_transform, Vector3(.4, .9, -.4))
		"huida":
			_al_auto(false)
			j.plano_final.nokio_llama(true, false)
			j.clima.forzar("llovizna", 90.0)
			_vibra = 0
		"entrega":
			# Amanece y volvió la luz. Nadie mira al auto.
			p.foco.hide()
			j.gente.ocultar(ACTOR)
			j.corriente.volver()
			d.luz.aspecto("atardecer", 0.0)
			j.clima.forzar("calma", 120.0)
			d.h.fijar_hora("07:52")
			j.plano_final.poner_movil(true)
			n.position = j.plano_final.MOVIL
			var hacia: Vector3 = j.plano_final.MOVIL_MIRA - j.plano_final.MOVIL
			var marco: Transform3D = j.plano_final.movil.global_transform
			var sergio: Vector3 = marco * SERGIO
			var gomez: Vector3 = marco * GOMEZ
			j.gente.ubicar("sergio", sergio, atan2(hacia.x, hacia.z) + .45)
			j.gente.mirar("sergio", null)
			var a_sergio: Vector3 = sergio - gomez
			j.gente.ubicar("don_oscar", gomez, atan2(a_sergio.x, a_sergio.z))
			for id_actor in ["sergio", "don_oscar"]:
				j.gente._actores[id_actor].area.collision_layer = 0
			var rutinas = d.vida.rutinas if d.vida else null
			if rutinas:
				rutinas.ocupar_irma(true)
				var a_la_estacion: Vector3 = Vector3(0, 0, -4) - IRMA_PUERTA
				j.gente.ubicar(Rutinas.IRMA, IRMA_PUERTA, atan2(a_la_estacion.x, a_la_estacion.z))
			j.perro.atado(Rutinas.IRMA_ATADERO)
			_vibra = 0


## La linterna en la mano de quien mira el plano: un poco abajo y al costado de los ojos, hacia `mira`
## (las coordenadas del plano van en `marco`).
func _alumbrar(plano: Dictionary, marco: Transform3D, mira: Vector3):
	var ojos: Vector3 = marco * plano.desde[0]
	var punto: Vector3 = marco * mira
	var hacia: Vector3 = (punto - ojos).normalized()
	var costado: Vector3 = hacia.cross(Vector3.UP).normalized()
	var mano: Vector3 = ojos + costado * .26 + Vector3.DOWN * .32 + hacia * .2
	p.soltar_foco(Transform3D(Basis.looking_at((punto - mano).normalized()), mano))


## El auto gris, del otro lado de la ruta: con la puerta abierta y a oscuras, o ya en marcha.
func _al_auto(puerta: bool):
	var auto: Node3D = j.acecho.auto()
	auto.position = j.acecho.ENFRENTE if puerta else j.plano_final.RUTA[0]
	auto.rotation = Vector3(0, j.acecho.RUMBO, 0)
	auto.show()
	auto.get_node("Casco").collision_layer = 0
	auto.get_node("Conductor").hide()
	auto.get_node("Faros").visible = not puerta
	j.plano_final.cosas_del_auto(true, puerta)
	j.nico.position = auto.position
	p.foco.hide()


## Guarda la utilería de los planos (al limpiar).
func _desvestir():
	if not _puesta:
		return
	_puesta = false
	j.plano_final.poner_movil(false)
	j.plano_final.resplandor.hide()
	j.plano_final.cosas_del_auto(false)
	j.gente.ocultar("don_oscar")
	var auto: Node3D = j.acecho.auto()
	auto.hide()
	auto.get_node("Faros").hide()


func _plano_empezo(id: String):
	if estado == "" or etapa != "plano:" + id:
		return
	_dicho = {}
	_t = 0.0


func _una_vez(clave: String, cuando: float) -> bool:
	if _dicho.has(clave) or j.plano_final.t < cuando or not j.plano_final.rodando:
		return false
	_dicho[clave] = true
	return true


## El claro: «Acá.», el resplandor azul entre los troncos, Gómez, Sergio. Funde antes de que se vea nada.
func _claro(_dt: float):
	if _una_vez("aca", 1.8):
		_decir("nico", Copy.t("final.e_aca"), 2.4)
	if _una_vez("azul", 8.6):
		j.plano_final.resplandor.show()
	if j.plano_final.resplandor.visible:
		j.plano_final.latir(j.plano_final.t - 8.6)
	if _una_vez("gomez", 10.0):
		_decir("ruben", Copy.t("final.e_gomez"), 2.6)
	if _una_vez("sergio", 12.4):
		_decir("sergio", Copy.t("final.e_sergio"), 2.0)


## El patrullero al amanecer: vibra el Nokio y se abre en el último mensaje, con la tecla de responder vacía.
func _amanecer():
	if _una_vez("vibra", 5.0):
		j.sonido.cuerpo("nokio_vibra")
	if _vibra == 0 and _una_vez("sms", 7.0):
		_sms(0)
	elif _vibra > 0 and _vibra < 99 and _t >= SMS[_vibra - 1]:
		_sms(_vibra)


## El último mensaje de la madre según lo que Nico le contestó el viernes, y el que le sigue.
func mensaje_final() -> String:
	match str(d.datos.get("vie_madre", "callo")):
		"mintio":
			return "mama_final_mintio"
		"hijo":
			return "mama_final_hijo"
	return "mama_final_callo"


func _sms(paso: int):
	_t = 0.0
	if paso >= SMS.size():
		_vibra = 99
		if j.lectura == "sms":
			j.cerrar()
		j.plano_final.soltar()
		return
	_vibra = paso + 1
	var id := mensaje_final() if paso == 0 else "mama_final_dos"
	if paso == 0:
		sms_final = id
	else:
		j.sonido.cuerpo("nokio_vibra")
	j.celular.presentar(id, "leer")


func _plano_pulsado(id: String):
	if estado == "huida" and id == "":
		golpe()
		return
	if etapa != "plano:" + id:
		return
	match id:
		"claro":
			# El único prompt. Julián ya está de rodillas, cavando con las manos.
			j.plano_final.sin_prompt()
			_decir(ACTOR, Copy.t("final.e_no_toques"), 2.6)
		"auto_gris":
			_arrancar()
		"entrega":
			if _vibra > 0 and _vibra < 99:
				_sms(_vibra)


func _plano_termino(id: String):
	if estado == "" or etapa != "plano:" + id:
		return
	match id:
		"sendero_arriba":
			_plano("tala")
		"tala":
			_plano("claro")
		"claro":
			j.plano_final.resplandor.hide()
			# Ella queda atrás, en lo negro. Recién ahí puede sonar algo.
			j.nico.rotation.y += PI
			j.culpa.desaparecer()
			if j.get("musica"):
				j.musica.pieza("final_entregarse")
			sms_final = mensaje_final()
			_encolar(
				[
					[Copy.t("final.e_tarjeta_sergio_hora"), Copy.t("final.e_tarjeta_sergio"), "final.e_tarjeta_sergio"],
					[
						Copy.t("final.e_tarjeta_domingo_hora"),
						Copy.t("final.e_tarjeta_domingo"),
						"final.e_tarjeta_domingo"
					],
				],
				"amanecer"
			)
		"entrega":
			if j.lectura == "sms":
				j.cerrar()
			_tarjetas_finales("entrega")
		"claro_vacio":
			_plano("auto_gris")
		"auto_gris":
			_plano("huida")
		"huida":
			_ir("negro")


# --- HUIR -------------------------------------------------------------------------


func _mano_de_nico() -> Transform3D:
	var cam: Camera3D = j.nico.cam
	return Transform3D(cam.global_basis, cam.global_position + cam.global_basis * Vector3(.26, -.3, -.42))


func _huida(dt: float):
	match etapa:
		"mano":
			# La mano se cierra sobre la linterna. No hay cinemática que lo haga por nadie.
			if _t >= .5:
				p.soltar_foco(_mano_de_nico())
				j.sonido.cuerpo("agarrar")
				j.manos.agarrada = false
				_ir("golpes")
				_mudo = 0.0
				j.plano_final.pedir(Copy.t("final.h_prompt_pegar"))
		"golpes":
			_barrer(dt)
			if _barrido <= 0.0 and golpes < GOLPES:
				if not j.plano_final.pidiendo:
					# Algo cerró el prompt (la pausa, un cartel): vuelve.
					j.plano_final.pedir(Copy.t("final.h_prompt_pegar"))
				_mudo += dt
				if _mudo >= ESPERA:
					# No queda mudo: la respiración de Julián y su mano en el tobillo.
					_mudo = 0.0
					d.habladas += 1
					j.sonido.cuerpo("forcejeo")
					j.hud.rotular("amb_respiracion", j.nico.global_position + Vector3.DOWN)
					j.nico.cam.rotation.x -= .05
			elif _barrido <= 0.0:
				# Después del tercero: la linterna queda alumbrando el agua. Silencio completo.
				_ir("silencio")
				j.plano_final.pedir("")
				if j.get("musica"):
					j.musica.callar()
				j.sonido.campo.silencio(SILENCIO_HUIDA, "")
				# Ella no está en la pasarela. No vuelve a aparecer.
				j.culpa.desaparecer()
		"silencio":
			if _t >= SILENCIO_HUIDA:
				j.plano_final.soltar()
				rodar("huida")
		"plano:auto_gris":
			if j.plano_final.rodando and j.plano_final.t >= ARRANCAR:
				_arrancar()
		"plano:huida":
			_ruta()
		"negro":
			# La vibración sigue sobre el negro. Después, nada.
			for k in LLAMA_NEGRO.size():
				if _una_vez_negro(k):
					j.sonido.cuerpo("nokio_vibra")
			if _t >= LLAMA_NEGRO[-1] + 3.6:
				_tarjetas_finales("huida")


func _una_vez_negro(k: int) -> bool:
	var clave := "negro%d" % k
	if _dicho.has(clave) or _t < LLAMA_NEGRO[k]:
		return false
	_dicho[clave] = true
	return true


## Una pulsación de «Pegar». A la tercera, termina. No se ve el golpe: se mueve el haz, y se oye.
func golpe():
	if estado != "huida" or etapa != "golpes" or _barrido > 0.0 or golpes >= GOLPES:
		return
	golpes += 1
	_mudo = 0.0
	d.h.medir("golpe:%d" % golpes)
	var n = j.nico
	_de = Vector2(n.rotation.y, n.cam.rotation.x)
	_a = Vector2(HAZ[golpes - 1][0], HAZ[golpes - 1][1])
	_barrido = BARRIDO
	_dura = BARRIDO
	j.sonido.cuerpo("golpe_seco")
	j.hud.rotular("golpes", n.global_position)
	if golpes == 1:
		# Entero: no se corta.
		_decir(ACTOR, Copy.t("final.h_julian_no"), 2.0)
	j.plano_final.sin_prompt()


## El haz barre el paredón, el agua, el cielo. La vista lo sigue.
func _barrer(dt: float):
	if _barrido <= 0.0:
		return
	_barrido -= dt
	var u := 1.0 - clampf(_barrido / _dura, 0.0, 1.0)
	var e := 1.0 - pow(1.0 - u, 3.0)
	var n = j.nico
	n.rotation.y = lerp_angle(_de.x, _a.x, e)
	n.cam.rotation.x = lerpf(_de.y, _a.y, e)
	p.soltar_foco(_mano_de_nico())
	if golpes == 1 and u > .45 and j.gente._actores[ACTOR].raiz.visible:
		# Cayó fuera del haz.
		j.gente.ocultar(ACTOR)
	if _barrido <= 0.0:
		if golpes >= GOLPES and not _dicho.has("agua"):
			# Queda alumbrando el agua: el brazo baja despacio.
			_dicho["agua"] = true
			_de = Vector2(n.rotation.y, n.cam.rotation.x)
			_a = Vector2(HAZ[GOLPES][0], HAZ[GOLPES][1])
			_barrido = BARRIDO * 2.4
			_dura = _barrido
		elif golpes < GOLPES:
			j.plano_final.pedir(Copy.t("final.h_prompt_pegar"))


func _arrancar():
	if _dicho.has("arranca"):
		return
	_dicho["arranca"] = true
	j.plano_final.sin_prompt()
	var auto: Node3D = j.acecho.auto()
	j.sonido.play_fx("portazo", auto.global_position + Vector3.UP)
	j.sonido.play_fx("auto", auto.global_position + Vector3.UP * .6)
	# La música llega después de lo que pasó.
	if j.get("musica"):
		j.musica.pieza("final_huir")
	j.plano_final.soltar()


## La ruta de noche desde adentro del auto: el auto avanza con el plano y el Nokio vibra sobre los volantes.
func _ruta():
	var pf = j.plano_final
	if not pf.rodando:
		return
	var auto: Node3D = j.acecho.auto()
	var u := clampf(pf.t / (pf.plano.dur + 6.0), 0.0, 1.0)
	auto.position = pf.RUTA[0].lerp(pf.RUTA[1], u)
	j.nico.position = auto.position
	var prendido := false
	for k in LLAMA.size():
		if pf.t >= LLAMA[k] and pf.t < LLAMA[k] + LLAMA_DURA:
			prendido = true
			if not _dicho.has("llama%d" % k):
				_dicho["llama%d" % k] = true
				j.sonido.cuerpo("nokio_vibra")
				j.hud.rotular("sms", auto.global_position)
	pf.nokio_llama(true, prendido)
	if pf.t >= LLAMA[-1] + LLAMA_DURA + 1.2:
		pf.soltar()


# --- Tarjetas, epílogo y pantalla de cierre ---------------------------------------


## Pone tarjetas en cola: [[hora, texto, clave]]. Al terminar sigue `luego`.
func _encolar(lista: Array, luego: String):
	_cola = lista
	_luego = luego
	_ir("tarjetas")
	j.direccion.parar_fundidos()
	j.direccion.oscurecer(1.0)


func _tarjeta_pasada():
	if estado != "" and estado != "fin" and etapa == "tarjetas" and j.ui.modo == "":
		_tarjetas()


func _tarjetas():
	j.hud.aviso("")
	if _cola.is_empty():
		var sigue := _luego
		_luego = ""
		match sigue:
			"amanecer":
				_plano("entrega")
			_:
				_cerrar()
		return
	var c: Array = _cola.pop_front()
	tarjetas.append(c[2])
	j.ui.corte(c[0], c[1])
	# El texto de una tarjeta no entra en un renglón: se parte. Primero el corte: sin él, el ancho mínimo del
	# renglón entero no deja achicar el rótulo y la tarjeta queda corrida a la derecha.
	var frase: Label = j.ui.base.get_child(j.ui.base.get_child_count() - 1)
	frase.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	frase.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	frase.update_minimum_size()
	frase.position = Vector2(196, 314)
	frase.size = Vector2(760, 140)
	d.cartel = TARJETA


## El último plano es el teléfono. Los hechos posteriores se leen a voluntad desde el cierre,
## también si se retomó un guardado hecho en el paso «epílogo» de la versión anterior.
func _tarjetas_finales(cual: String):
	estado = "epilogo"
	d.datos.sab_final = cual
	if d.paso != "epilogo":
		d.objetivo("epilogo", false)
	j.hud.aviso("")
	j.plano_final.cortar()
	_cerrar()


func leer_diario():
	if estado != "fin" or d.final == "":
		return
	var hechos := PackedStringArray()
	for fila in epilogo(d.final):
		hechos.append(fila[1])
	j.ui.regional(hechos)


## Las tarjetas de un final, en orden: [[hora, texto, clave]]. Una sola condena: lo que cambia es quién
## tuvo que cargar con la prueba. Las de HUIR dicen víctimas y ausencia.
func epilogo(cual: String) -> Array:
	if cual == "huida":
		return [
			["", Copy.t("final.h_tarjeta_julian"), "final.h_tarjeta_julian"],
			["", Copy.t("final.h_tarjeta_madre"), "final.h_tarjeta_madre"],
			["", Copy.t("final.h_tarjeta_auto"), "final.h_tarjeta_auto"],
			["", Copy.t("final.h_tarjeta_monte"), "final.h_tarjeta_monte"],
			["", Copy.t("final.h_tarjeta_perro"), "final.h_tarjeta_perro"],
			["", Copy.t("final.h_tarjeta_camila"), "final.h_tarjeta_camila"],
		]
	var lista := [
		["", Copy.t("final.e_epilogo_edad"), "final.e_epilogo_edad"],
		["", Copy.t("final.e_epilogo_condena"), "final.e_epilogo_condena"],
	]
	if mensajes_en_la_causa():
		lista.append(["", Copy.t("final.e_epilogo_mensajes_juicio"), "final.e_epilogo_mensajes_juicio"])
	else:
		lista.append(["", Copy.t("final.e_epilogo_mensajes_memoria"), "final.e_epilogo_mensajes_memoria"])
	if not d.datos.get("vie_casilla", false):
		lista.append(["", Copy.t("final.e_epilogo_voz"), "final.e_epilogo_voz"])
	lista.append(["", Copy.t("final.e_epilogo_ley"), "final.e_epilogo_ley"])
	return lista


## Los mensajes llegaron a la causa: el teléfono de ella apareció (estaba en la mochila, o Nico dijo
## dónde, o lo levantó Julián), o Nico no borró el hilo de su Nokio.
func mensajes_en_la_causa() -> bool:
	if d.decision("celular_cami") != "tiro" or d.datos.get("sab_telefono", "") != "":
		return true
	return d.decision("mensajes_cami") != "borro"


## La pantalla de cierre: el nombre del final y su frase. Sin agradecimiento. Borra la partida.
func _cerrar():
	var cual: String = str(d.datos.get("sab_final", "entrega"))
	if not cual in ["entrega", "huida"]:
		cual = "entrega"
	estado = "fin"
	etapa = ""
	j.plano_final.cortar()
	_desvestir()
	p.foco.hide()
	p.recoger_foco()
	d.terminar(cual)
	pantalla(cual)
	d.cartel = 0.0
	j.historia.cursor(true)


## La pantalla del final `cual`, con la línea de ayuda fuera de la ficción, chica, al pie.
func pantalla(cual: String):
	var opciones := [Copy.t("final.volver_titulo"), Copy.t("afueras.diario.accion"), Copy.t("final.salir")]
	if cual == "huida":
		j.ui.final(Copy.t("final.h_nombre"), Copy.t("final.h_frase"), opciones)
	else:
		j.ui.final(Copy.t("final.e_nombre"), Copy.t("final.e_frase"), opciones)
	j.ui.despejar_pie(j.hud.pie_de_ayuda(j.ui.base, 76.0, 600.0, 1000.0))


## El panel y las pruebas: pasa lo que queda del paso en curso sin esperar. La elección no se pasa.
func saltar_paso():
	_conectar()
	match estado:
		"":
			if d.fase == "sab_final" and d.paso == "epilogo":
				estado = "epilogo"
				_cerrar()
		"captura":
			a_la_eleccion()
		"entrega", "huida":
			if j.ui.modo == "dialogo":
				j.historia.jugar()
			_tarjetas_finales(estado)
		"epilogo":
			if j.ui.modo == "corte":
				j.ui.limpiar()
			_cerrar()
