extends Node3D
## El pasajero del micro usa la banquina también a la tarde. Puede irse
## sin ser atendido. La visita no ocupa el turno de un cliente de la trama.
const Copy = preload("res://copy.gd")
const Personas = preload("res://personas.gd")
const Tramos = preload("res://tramos.gd")
const LUIS := "vec_barrendero"
const VEREDA := Vector3(45.75, 0., 77.1)
var _canto := 3.5
var _trino := false
var _fm: AudioStreamPlayer3D
var _luis: Personas.Actor
var _hojas := Node3D.new()
var _charla := false
const ID := "vec_cliente"
const VIDRIO := Vector3(1.51, 0., -4.62)
var j
var v
var turno := false
var _pregunta := false
var _saludo := false
var _viento := 0.
var _tender := Node3D.new()
var _silueta := Node3D.new()
var _sombra := 0.
var _espera := 0.
var _azar := RandomNumberGenerator.new()


func montar(juego):
	j = juego
	v = j.vecinos
	v.vida = self
	j.historia.cambio_etapa.connect(_etapa)
	j.ui.aceptada.connect(_elegir)
	_lito = j.gente.vecino(j.g, "vec_lito", Copy.t("lito.nombre"), .97, "#b88a61", "#a19b89", "#7a4936", "#393833")
	j.gente.ocultar("vec_lito")
	add_child(picadito)
	picadito.montar(j)
	add_child(calle)
	calle.montar(j)
	add_child(rutinas)
	rutinas.montar(j)
	_fm = j.sonido.bucle("radio_chamame", self, -18., 1.8)
	_fm.position = Vector3(70., 1.6, 50.22)
	_patio()
	add_child(_hojas)
	_hojas.hide()
	fase("")


func _etapa(etapa: String):
	fase(etapa if Tramos.existe(etapa) and j.desvio.activo else "")


func fase(id: String):
	visible = id != ""
	_fm.stop()
	# Si es de día lo dice el aspecto de luz del tramo.
	var de_dia: bool = Tramos.existe(id) and Tramos.rasgo(id, "luz") in ["tarde", "atardecer"]
	calle.club(id != "" and not de_dia)
	_tender.visible = de_dia
	if not _tender.visible:
		_retirar()
	_silueta.hide()
	_sombra = 0.
	_espera = _azar.randf_range(3., 8.)
	set_process(visible)
	# El pasajero del micro y el que espera en la garita los trae el día: un cambio de tramo los retira.
	pasajero(false)
	en_garita(false)
	if not _tender.visible:
		j.gente.ocultar("vec_lito")
	picadito.dia(_tender.visible)
	calle.dia(de_dia)
	rutinas.fase(id)


## El pasajero que baja del micro y viene a pedir cambio a la ventanilla. Lo trae el día en su paso.
func pasajero(si: bool):
	if turno or si:
		j.gente.ocultar(ID)
		v._estado = "espera"
		v._trayecto.clear()
		v._seguir = false
		v._charlas = 0
		v._espera = 36.
	turno = si
	_pregunta = false
	_saludo = false
	if turno:
		v._espera = _azar.randf_range(1., 10.)
		if j.desvio.datos.has("monedas"):
			v._estado = "fin"


## El mismo vecino esperando el micro en la garita. Lo trae el día en su paso.
func en_garita(si: bool):
	if garita:
		j.gente.ocultar(ID)
	garita = si
	if garita:
		j.gente.ubicar(ID, v.GARITA, PI)


func atiende(id: String) -> bool:
	if not turno or not v._pasajero.raiz.visible:
		return false
	return id == ID or (id == "ventana" and v._estado == "esperando")


func prompt() -> String:
	return Copy.t("pasajero.accion_atender") if v._estado == "esperando" else v._pasajero.area.get_meta("prompt")


func accion() -> bool:
	var a = v._pasajero
	if not a.camino.is_empty():
		v._trayecto.assign(a.camino)
		v._rumbo = a.rumbo
		a.camino.clear()
	var rumbo: Vector3 = j.nico.position - a.raiz.position
	a.rumbo = atan2(rumbo.x, rumbo.z)
	if v._estado == "esperando" and not j.desvio.datos.has("monedas"):
		_pregunta = true
		j.historia.hablar(
			ID,
			Copy.t("vecinos.pasajero"),
			Copy.t("parada.pide_cambio") if j.desvio.datos.get("garita", false) else Copy.t("pasajero.pide_monedas"),
			[Copy.t("pasajero.nico_acepta"), Copy.t("pasajero.nico_rechaza")],
			ID
		)
		j.gente.gesto(ID, "pedir")
	elif v._estado == "viene":
		v._decir(a, Copy.t("vecinos.pasajero"), Copy.t("pasajero.saludo"), Copy.t("pasajero.nico_invita_ventanilla"))
		j.gente.gesto(ID, "saludo_corto")
	else:
		v._decir(a, Copy.t("vecinos.pasajero"), Copy.t("pasajero.espera_micro"), Copy.t("pasajero.nico_tranquiliza"))
		j.gente.gesto(ID, "visera")
	return true


func _elegir(i: int):
	if not _pregunta:
		return
	_pregunta = false
	j.desvio.datos.monedas = i == 0
	j.desvio.guardar()
	v._vuelta = 1.55
	if i == 0:
		j.sonido.play_fx("caja", j.historia.FIJO)
	_agradecer.call_deferred(i == 0)


func _agradecer(cambio: bool):
	if not turno or j.ui.modo != "":
		return
	v._decir(
		v._pasajero,
		Copy.t("vecinos.pasajero"),
		Copy.t("pasajero.agradece") if cambio else Copy.t("pasajero.sin_cambio"),
		Copy.t("pasajero.despedida")
	)
	j.gente.gesto(ID, "asentir" if cambio else "hombros")


func _process(dt: float):
	if j.pausa:
		return
	_vecindario(dt)
	var cerca_fm: bool = _tender.visible and j.nico.position.distance_squared_to(_fm.position) < 144.
	if cerca_fm != _fm.playing:
		if cerca_fm:
			_fm.play()
		else:
			_fm.stop()
	if _tender.visible:
		_canto -= dt
		if _canto <= 0. and j.ui.modo == "" and not j.interior(j.nico.position) and not j.sonido.campo.callado():
			_canto = _azar.randf_range(8., 21.)
			_trino = not _trino
			var p: Vector3 = (
				j.nico.position
				+ Vector3(_azar.randf_range(7., 15.) * (1 if _trino else -1), 4., _azar.randf_range(-9., 9.))
			)
			j.sonido.play_fx("campo_trino" if _trino else "campo_llamado", p)
	if turno and not _saludo and v._estado == "esperando" and v._vuelta < 47.:
		_saludo = true
		if not j.desvio.datos.has("monedas"):
			j.gente.gesto(ID, "reloj")
	if j.nico.position.distance_squared_to(Vector3(44, 0, 75)) > 26 * 26:
		_silueta.hide()
		_retirar()
		return
	if _tender.visible:
		if not _luis or not _luis.raiz.visible:
			_barrer()
		_viento += dt
		for prenda in _tender.get_children():
			var t: float = _viento + prenda.position.z * .65
			prenda.rotation.z = sin(t * 2.6) * .082 + .068 * sin(t * 5.1) + .07
	# Un vecino cruza por detrás de la cortina de la única ventana encendida.
	_espera -= dt
	if _espera <= 0.:
		_sombra += dt
		_silueta.visible = true
		_silueta.position.z = lerpf(73.49, 73.99, smoothstep(0., 2.5, _sombra))
		_silueta.scale.x = .8 + .1 * sin(_sombra * 4.)
		_silueta.scale.z = maxf(.01, sin(PI * minf(1., _sombra / 2.5)))
		if _sombra >= 2.5:
			_silueta.hide()
			_sombra = 0.
			_espera = _azar.randf_range(35., 74.)


func _patio():
	var g = j.g
	add_child(_silueta)
	_silueta.position = Vector3(45.04, 1.04, 73.74)
	# Se ve entre la cortina y la luz de la ventana, detrás de la carpintería.
	for tramo in [
		[.14, .28, .39],
		[.306, .052, .33],
		[.35, .036, .225],
		[.39, .044, .13],
		[.428, .032, .16],
		[.532, .176, .20],
		[.637, .034, .16],
		[.663, .018, .091]
	]:
		g.box(_silueta, Vector3(0, tramo[0], 0), Vector3(.003, tramo[1], tramo[2]), "#413730")
	g.box(_silueta, Vector3(0, .51, .116), Vector3(.003, .044, .033), "#413730")
	g.fundir(_silueta)
	add_child(_tender)
	for i in 4:
		var tela := Node3D.new()
		_tender.add_child(tela)
		tela.position = Vector3(45.16, 2., 67.94 + i * .87)
		var tono: String = ["#d8c8a0", "#315e81", "#b59477", "#809e94"][i]
		var alto := .75 - .12 * (i % 3)
		var ancho := .62 if i != 2 else .43
		g.box(tela, Vector3(0, -alto * .5, 0), Vector3(.019, alto, ancho), tono)
		for lado in [-1, 1]:
			g.box(tela, Vector3(0, 0, lado * (ancho * .5 - .055)), Vector3(.036, .102, .023), "#c49d65")
		for k in 2:
			g.box(
				tela, Vector3(.011, .06 - alto + k * .048, 0), Vector3(.01, .026, ancho), "#e9d8a6" if i else "#aa6a4a"
			)
		g.fundir(tela)


# La casa del fondo queda fuera de la vista desde el shop. El rig y la escoba
# se arman una vez, recién al llegar a la cuadra, y duermen al salir.
func _retirar():
	if _luis and _luis.raiz.visible:
		j.gente.ocultar(LUIS)
		_hojas.hide()


func _barrer():
	if not _luis:
		var g = j.g
		_luis = j.gente.vecino(g, LUIS, Copy.t("don_luis.nombre"), .96, "#c59173", "#938678", "#246a62", "#514537")
		_luis.mopa = Node3D.new()
		_luis.pelvis.get_parent().add_child(_luis.mopa)
		_luis.mopa.position.y = .871
		var a := Personas.MANGO_ARRIBA
		var b := Personas.MANGO_ABAJO
		var palo = g.cyl(_luis.mopa, (a + b) * .5, .014, a.distance_to(b), "#b08654", 7)
		palo.quaternion = Quaternion(Vector3.UP, (a - b).normalized())
		g.box(_luis.mopa, b + Vector3.UP * .046, Vector3(.42, .042, .077), "#913c27")
		g.box(_luis.mopa, b, Vector3(.43, .06, .085), "#645330")
		_hojas.position = VEREDA
		for i in 28:
			var ang := i * 2.4
			var r := .08 + .42 * pow(i / 28., 2.)
			var pos := Vector3(.95 + r * cos(ang), .013 - r * .016, .38 + r * sin(ang))
			g.box(_hojas, pos, Vector3(.093, .008, .049), ["#a77c34", "#80532f", "#8d833e"][i % 3], false, 0., ang)
		g.fundir(_hojas)
	_hojas.show()
	j.gente.ubicar(LUIS, VEREDA, PI * .5)
	j.gente.reposo(LUIS, "trapear", 3600.)
	_luis.quieto_t = 2.


func saludar() -> bool:
	if not _luis or not _luis.raiz.visible:
		return false
	var frase := Copy.t("don_luis.pasa_colectivo") if _charla else Copy.t("don_luis.barre_vereda")
	var respuesta := Copy.t("don_luis.nico_pide_permiso") if _charla else Copy.t("don_luis.ruido_de_ruta")
	v._decir(_luis, Copy.t("don_luis.nombre"), frase, respuesta)
	_charla = true
	return true


const CASA = preload("res://casa_lito.gd")
var calle := preload("res://calle.gd").new()
var garita := false
var _lito: Personas.Actor
var picadito := preload("res://picadito.gd").new()
## Agenda de Cacho, corrillos y lo que sabe cada vecino.
var rutinas := preload("res://rutinas.gd").new()
var _reloj := 4.


func _vecindario(dt: float):
	var p: Vector3 = j.nico.position
	if garita:
		var dir: Vector3 = p - v.GARITA
		v._pasajero.rumbo = atan2(dir.x, dir.z) if dir.length_squared() < 12. else PI
		_reloj -= dt
		if _reloj <= 0. and dir.length_squared() > 12.:
			j.gente.gesto(ID, "reloj")
			_reloj = _azar.randf_range(14., 24.)
	var delta := p - CASA.LITO
	if _tender.visible and delta.length_squared() < 400.:
		if not _lito.raiz.visible:
			j.gente.ubicar("vec_lito", CASA.LITO, 1.1)
		var hacia: Vector3 = p - _lito.raiz.position
		_lito.rumbo = atan2(hacia.x, hacia.z) if hacia.length_squared() < 17. else 1.1
	elif _lito.raiz.visible:
		j.gente.ocultar("vec_lito")


func barrio(id: String) -> bool:
	var d = j.desvio
	if id == rutinas.CACHO:
		return rutinas.hablar(id)
	if calle.charlas.has(id):
		calle.hablar(id)
		return true
	if id == "af_viajes" and not d.datos.get("cuaderno_lito", false):
		d.datos.cuaderno_lito = true
		d.guardar()
	if id == ID and garita:
		var temas := int(d.datos.get("temas_garita", 0))
		d.hablar(
			"barrio_micro",
			ID,
			(
				Copy.t("parada.pasajero_sigue_esperando")
				if d.datos.get("garita", false)
				else Copy.t("parada.pasajero_pregunta")
			),
			[
				Copy.t("parada.nico_pregunta_por_viaje") if temas & 1 else Copy.t("parada.nico_pregunta_espera"),
				Copy.t("parada.nico_sugiere_llamar") if temas & 2 else Copy.t("parada.nico_sugiere_remis"),
				Copy.t("parada.despedida")
			]
		)
		return true
	if id == "vec_lito":
		var temas := int(d.datos.get("temas_lito", 0))
		d.hablar(
			"barrio_casa",
			id,
			Copy.t("lito.reencuentro") if d.datos.get("charla_lito", false) else Copy.t("lito.saludo"),
			[
				Copy.t("lito.pregunta_pasajeros") if temas & 1 else Copy.t("lito.pregunta_viajes_nocturnos"),
				Copy.t("lito.pregunta_voz") if temas & 2 else Copy.t("lito.pregunta_telefono"),
				Copy.t("parada.despedida")
			]
		)
		return true
	return false


func responder_barrio(nodo: String, i: int):
	if nodo.begins_with("barrio_vec_"):
		calle.responder(nodo.trim_prefix("barrio_"), i)
		return
	if nodo == "barrio_fin" or i == 2:
		return
	var d = j.desvio
	var micro := nodo == "barrio_micro"
	var clave := "temas_garita" if micro else "temas_lito"
	var temas := int(d.datos.get(clave, 0))
	d.datos[clave] = temas | (1 << i)
	d.datos["garita" if micro else "charla_lito"] = true
	d.guardar()
	var respuestas := (
		[Copy.t("parada.pasajero_cuenta_espera"), Copy.t("parada.pasajero_menciona_lito")]
		if micro
		else [Copy.t("lito.respuesta_cantera"), Copy.t("lito.respuesta_telefono")]
	)
	if temas & (1 << i):
		respuestas = (
			[Copy.t("parada.pasajero_vio_camioneta"), Copy.t("parada.pasajero_sin_respuesta")]
			if micro
			else [Copy.t("lito.respuesta_pasajeros"), Copy.t("lito.respuesta_partido")]
		)
	d.hablar("barrio_fin", ID if micro else "vec_lito", respuestas[i], [Copy.t("parada.despedida")])
