extends Node3D
## Gente de El Tala. Los diálogos usan el mismo encuadre y la misma actuación que la historia.
## El pasajero camina por la banquina desde la garita, espera a reparo y vuelve por donde vino.
const Copy = preload("res://copy.gd")
const Personas = preload("res://personas.gd")
const KIOSCO := Vector3(44.85, 0, 60.8)
const REMIS := Vector3(52.1, 0, 83.35)
const GATO := Vector3(46.2, 0, 63.4)
const GARITA := Vector3(59, 0, -15.46)
const VENTANA := Vector3(-1.94, 0, -4.67)
const CAMINO := [
	Vector3(59, 0, -18.97),
	Vector3(26, 0, -18.97),
	Vector3(10, 0, -18.97),
	# Rodear la trompa incluso si en el surtidor 2 está el camión.
	Vector3(8.95, 0, -14.3),
	Vector3(8.95, 0, -6.2),
	Vector3(6.3, 0, -5.68),
	Vector3(2.14, 0, -5.61)
]

var j
var _gente
var _elvira: Personas.Actor
var _remisero: Personas.Actor
var _pasajero: Personas.Actor
var _gato: Node3D
var _cabeza: Node3D
var _cola: Node3D
var _ojos: Node3D
var _pecho: Node3D
var _bulto: StaticBody3D
var _t := 0.0
var _mimos := 0.0
var _ronroneo := false
var _foto := false
var pueblo
var vida
var _papel: Node3D
var _avisada := false
var _remis_charlas := 0
var _ajustando := 0.0
var _golpe := 2.0
var _espera := 36.0
var _vuelta := 0.0
var _estado := "espera"
var _charlas := 0
var _seguir := false
var _trayecto: Array[Vector3] = []
var _rumbo := 0.0


func montar(juego):
	j = juego
	_gente = j.gente
	_elvira = _gente.vecino(
		j.g, "vec_kiosquera", Copy.t("vecinos.elvira"), .91, "#c59173", "#938678", "#813f4c", "#363940"
	)
	_remisero = _gente.vecino(
		j.g, "vec_mecanico", Copy.t("vecinos.remisero"), 1.0, "#ae795d", "#443632", "#35546a", "#293e53"
	)
	_pasajero = _gente.vecino(
		j.g, "vec_cliente", Copy.t("vecinos.pasajero"), .975, "#c49273", "#312826", "#ad6827", "#303a3d"
	)
	_delantal()
	_papel = Node3D.new()
	_elvira.cuerpo.add_child(_papel)
	# Copia de laboratorio de 10 × 15, con la cara impresa hacia Elvira.
	j.g.box(_papel, Vector3.ZERO, Vector3(.16, .108, .002), "#f6deb0")
	# Sello de fecha en el dorso, para distinguir la copia del delantal blanco.
	j.g.box(_papel, Vector3(.018, .025, .0016), Vector3(.053, .007, .001), "#947961")
	j.local._hoja(_papel, "cumple", .149, .098, -.0015).rotation.y = PI
	_papel.hide()
	_mameluco()
	_piloto()
	_armar_gato()
	# La columna de uso también cubre la cabeza cuando se inclina sobre el motor.
	_remisero.area.position.z = .14
	_remisero.area.get_child(0).shape.size = Vector3(.58, 1.05, .82)
	_bulto = StaticBody3D.new()
	_bulto.position = REMIS + Vector3.UP * .72
	add_child(_bulto)
	j.g.shape(_bulto, Vector3(.4, 1.44, .34))
	j.ui.aceptada.connect(_respuesta)
	pueblo = preload("res://desvio_pueblo.gd").new()
	add_child(pueblo)
	pueblo.montar(self)
	_alrededor(j.nico.position)


func _delantal():
	var a := _elvira
	var p := Personas.Pieza.new()
	# Anteojos de lectura de carey, bajos sobre la nariz. Aritos con dije.
	for lado in [-1, 1]:
		var x: float = lado * .038
		for y in [.092, .121]:
			p.frente(x, y, .124, .062, .0045, "#593628")
		for d in [-1, 1]:
			p.frente(x + d * .029, .106, .124, .004, .03, "#583124")
		p.frente(x, .12, .125, .052, .0016, "#dfb372")
		p.frente(.099 * lado, .061, .024, .009, .016, "#f8c879")
	p.frente(0, .109, .127, .018, .003, "#805236")
	p.terminar(a.cabeza, _gente._material)
	p = Personas.Pieza.new()
	p.forma([[-.2, .237, .165], [.09, .228, .176], [.19, .219, .162]], "#c8b292", 10)
	p.frente(0, .29, .177, .232, .34, "#e1ccac")
	p.frente(0, .11, .181, .192, .135, "#987972")
	p.frente(0, .171, .183, .192, .013, "#693c44")
	for d in [-1, 1]:
		p.frente(.093 * d, .477, .141, .038, .113, "#d5c1a6")
		for i in 3:
			p.frente(.046 * d, .227 + i * .057, .179, .022, .024, "#aa8d7f")
	p.terminar(a.cuerpo, _gente._material)


func _mameluco():
	var a := _remisero
	var p := Personas.Pieza.new()
	p.forma([[.153, .114, .127], [.212, .114, .117], [.264, .075, .078]], "#23394a", 10)
	p.forma([[.148, .105, .105, .088], [.159, .107, .108, .091]], "#192634", 10)
	p.frente(0, .196, .122, .118, .029, "#bf742e")
	p.frente(0, .063, .112, .09, .015, "#473730")
	p.terminar(a.cabeza, _gente._material)
	p = Personas.Pieza.new()
	p.frente(.1, .38, .16, .103, .087, "#253d4a")
	p.frente(.091, .414, .164, .014, .081, "#bea979")
	p.frente(-.104, .394, .164, .097, .035, "#d2ba86")
	p.frente(-.104, .393, .165, .079, .012, "#854638")
	p.terminar(a.cuerpo, _gente._material)
	# Llave fija de boca abierta que gira con la muñeca.
	p = Personas.Pieza.new()
	p.forma([[-.106, .016, .013], [.091, .015, .011]], "#a6a69d", 6)
	for d in [-1, 1]:
		p.forma([[.078, .014, .011], [.103, .013, .011, 0, d * .024], [.13, .009, .009, 0, d * .027]], "#b5b4a7", 6)
	var llave := p.terminar(a.munecas[1], _gente._material)
	llave.position = Vector3(-.024, -.107, 0)
	llave.rotation.x = PI / 2


func _piloto():
	var a := _pasajero
	var p := Personas.Pieza.new()
	# Capucha mojada, cinta reflectiva del piloto y bolso de cuerina cruzado.
	p.forma([[.015, .116, .112, -.057], [.174, .136, .146, -.036], [.271, .075, .108, -.008]], "#754620", 10)
	p.forma([[.155, .119, .132, .029], [.233, .118, .125], [.277, .059, .074]], "#b77536", 10)
	p.terminar(a.cabeza, _gente._material)
	p = Personas.Pieza.new()
	p.forma([[-.14, .245, .161], [.08, .236, .172]], a.ropa, 10)
	p.forma([[.32, .235, .184], [.353, .235, .184]], "#d2c7a5", 10)
	p.panel(
		Vector3(-.21, .044, .162),
		Vector3(.143, .54, .15),
		Vector3(.184, .54, .15),
		Vector3(-.166, .044, .162),
		"#392820"
	)
	p.forma([[-.11, .127, .073, .105, -.19], [.128, .137, .075, .109, -.19]], "#47302c", 6)
	p.frente(-.19, .068, .186, .23, .092, "#684736")
	p.frente(-.19, .025, .189, .032, .034, "#caac7f")
	p.terminar(a.cuerpo, _gente._material)


func _armar_gato():
	_gato = Node3D.new()
	add_child(_gato)
	_gato.position = GATO
	_gato.rotation.y = PI / 2
	_pecho = Node3D.new()
	_gato.add_child(_pecho)
	var p := Personas.Pieza.new()
	p.forma(
		[[.014, .125, .145, -.065], [.105, .143, .166, -.083], [.24, .101, .128], [.315, .078, .084, .063]],
		"#bd6b39",
		10
	)
	p.forma([[.147, .058, .047, .079], [.269, .07, .056, .087], [.316, .05, .051, .083]], "#e8d8bd", 8)
	for lado in [-1, 1]:
		var x: float = lado * .053
		p.forma([[.006, .035, .045, .127, x], [.055, .03, .034, .108, x], [.22, .037, .037, .08, x]], "#c67644", 7)
		p.forma([[.002, .039, .05, .134, x], [.046, .035, .04, .13, x]], "#f1dfc6", 7)
	p.terminar(_pecho, _gente._material)
	_cabeza = Node3D.new()
	_cabeza.position = Vector3(0, .338, .092)
	_pecho.add_child(_cabeza)
	p = Personas.Pieza.new()
	p.forma(
		[[-.058, .053, .049, .032], [-.011, .098, .082, .006], [.04, .088, .077], [.074, .042, .044]], "#c27642", 10
	)
	p.forma([[-.048, .042, .027, .07], [-.014, .054, .036, .066], [.003, .028, .014, .077]], "#efdbbc", 8)
	for lado in [-1, 1]:
		p.forma([[.037, .045, .034, 0, .061 * lado], [.122, .004, .004, -.017, .088 * lado]], "#ab5d32", 5)
		p.tri(
			Vector3(.043 * lado, .05, .029),
			Vector3(.088 * lado, .114, -.007),
			Vector3(.087 * lado, .048, .017),
			"#e59d82"
		)
		p.frente(lado * .018, .05, .065, .009, .025, "#7c4124", lado * .01)
		for k in 3:
			p.frente(.066 * lado, -.017 - .008 * k, .102, .09, .0017, "#ecd9b8", lado * (.01 - .009 * k))
	p.frente(0, -.009, .105, .019, .012, "#54332d")
	p.terminar(_cabeza, _gente._material)
	_ojos = Node3D.new()
	_cabeza.add_child(_ojos)
	_ojos.position = Vector3(0, .016, .08)
	p = Personas.Pieza.new()
	for lado in [-1, 1]:
		p.frente(.036 * lado, 0, .003, .027, .017, "#c2c466", .003 * lado)
		p.frente(.036 * lado, 0, .005, .009, .018, "#281f1a")
		p.frente(.034 * lado, .004, .006, .004, .004, "#fffade")
	p.terminar(_ojos, _gente._material)
	_cola = Node3D.new()
	_gato.add_child(_cola)
	_cola.position = Vector3(.065, .054, -.155)
	p = Personas.Pieza.new()
	for k in 7:
		p.forma([[k * .043, .026, .025], [k * .043 + .044, .025, .025]], "#9f552d" if k % 2 else "#cd7943", 7)
	p.terminar(_cola, _gente._material)
	j.g.action(_gato, Vector3(0, .23, 0), Vector3(.47, .48, .58), "vec_gato", Copy.t("vecinos.gato_prompt"))


func _alrededor(pos: Vector3):
	# Apagar también la animación de los vecinos cuando el pueblo queda lejos.
	for a: Personas.Actor in [_elvira, _remisero]:
		if a == _remisero and not pueblo.remis:
			continue
		var sitio := KIOSCO if a == _elvira else REMIS
		var distancia := pos.distance_squared_to(sitio)
		if not a.raiz.visible and distancia < 52 * 52:
			_gente.ubicar(a.id, sitio, PI / 2 if a == _elvira else 0.0)
			if a == _remisero:
				_gente.reposo(a.id, "motor", 3600)
		elif a.raiz.visible and distancia > 58 * 58:
			_gente.ocultar(a.id)
	_gato.visible = pos.distance_squared_to(GATO) < 26 * 26


func _process(dt: float):
	if not j or j.ui.modo in ["inicio", "final"]:
		return
	var pos: Vector3 = j.nico.position
	_t += dt
	_alrededor(pos)
	_papel.visible = _elvira.raiz.visible and _elvira.gesto == "leer_foto" and _elvira.gesto_w > .76
	if _papel.visible:
		_papel.position = Vector3(0, .49, .345)
		_papel.rotation = Vector3(.52, 0, .21 * sin(3.0 * _elvira.gesto_t))
	if _gato.visible:
		_mimos = maxf(_mimos - dt, 0.0)
		var mimo := sin(_mimos * PI / 1.65)
		var mira := _gato.to_local(j.nico.cam.global_position) - _cabeza.position
		var cerca := 1.0 - smoothstep(1.7, 4.5, mira.length())
		var giro := clampf(atan2(mira.x, mira.z), -.95, .95) * cerca
		_cabeza.rotation.y = lerp_angle(_cabeza.rotation.y, giro + .11 * sin(_t * 1.8), minf(1.0, dt * 6))
		_cabeza.rotation.x = -.56 * cerca - .32 * mimo
		_cabeza.rotation.z = .28 * mimo
		_ojos.scale.y = .11 if _mimos > .36 or fmod(_t, 4.1) < .13 else 1.0
		_pecho.scale.y = 1.0 + .011 * sin(4.7 * _t)
		_cola.rotation = Vector3(-.12 + .29 * sin(_t * 1.95), 0, -1.57 + .067 * sin(_t * 3.2))
	if _remisero.raiz.visible and not _remisero.habla:
		_ajustando = maxf(0.0, _ajustando - dt)
		if _ajustando <= 0.0 and _remisero.quieto != "motor":
			_remisero.rumbo = 0.0
			_gente.reposo(_remisero.id, "motor", 3600)
		if _remisero.quieto == "motor" and pos.distance_squared_to(REMIS) < 11 * 11:
			_golpe -= dt
			if _golpe <= 0.0:
				_golpe = _remisero.azar.randf_range(4.0, 7.5)
				j.sonido.play_fx("varilla", REMIS + Vector3(0, .91, .68))
	if j.ui.modo == "" and j.lectura == "":
		_paso_pasajero(dt, pos)


func llega_pasajero() -> bool:
	return _estado in ["viene", "esperando"]


func _paso_pasajero(dt: float, pos: Vector3):
	if not _trayecto.is_empty():
		# Tras hablar en la banquina, retomar el tramo exacto sin cortar camino.
		_pasajero.camino.assign(_trayecto)
		_trayecto.clear()
		_pasajero.rumbo = _rumbo
	var tarde: bool = vida != null and vida.turno
	var libre: bool = tarde or not j.historia.activo
	match _estado:
		"espera":
			if not libre or pos.length_squared() > 18 * 18:
				return
			_espera -= dt
			if _espera > 0:
				return
			_gente.ubicar(_pasajero.id, GARITA, PI)
			var ida := CAMINO.duplicate()
			if tarde:
				ida.append(Vector3(1.52, 0, -5.68))
			ida.append(vida.VIDRIO if tarde else VENTANA)
			_gente.andar(_pasajero.id, ida, 1.46, .0 if tarde else -.35)
			_estado = "viene"
		"viene":
			if not _gente.en_camino(_pasajero.id):
				_estado = "esperando"
				_vuelta = 55.0
				_gente.gesto(_pasajero.id, "manos")
				if libre and _charlas == 0:
					j.sonido.play_fx("aplausos" if tarde else "chiflado", _pasajero.raiz.position + Vector3.UP * 1.62)
		"esperando":
			_vuelta -= dt
			if _vuelta <= 0.0 or not libre:
				var vuelta := CAMINO.duplicate()
				vuelta.reverse()
				if tarde:
					vuelta.push_front(Vector3(1.52, 0, -5.68))
				_gente.mirar(_pasajero.id, null)
				_gente.andar(_pasajero.id, vuelta + [GARITA], 1.46, PI)
				_estado = "vuelve"
			elif _pasajero.mira == null and pos.distance_squared_to(_pasajero.raiz.position) < 6 * 6:
				_gente.mirar(_pasajero.id, j.nico.cam)
		"vuelve":
			if not _gente.en_camino(_pasajero.id):
				_estado = "garita"
		"garita":
			if pos.distance_squared_to(GARITA) > 55 * 55:
				_gente.ocultar(_pasajero.id)
				_estado = "fin"


## La entrega y sus consecuencias narrativas las lleva el encargo.
func entregar():
	_foto = true
	_gente.gesto(_elvira.id, "manos")
	j.sonido.play_fx("papel", KIOSCO + Vector3(.47, 1.04, 0))


func _decir(a: Personas.Actor, nombre: String, linea: String, respuesta: String):
	j.historia.hablar(a.id, nombre, linea, [respuesta], a.id)


func _respuesta(_i: int):
	if _seguir:
		_seguir = false
		# Esperar a que el director haya cerrado la frase anterior, sin cambiar de etapa.
		_aclarar.call_deferred()


func _aclarar():
	if j.ui.modo == "" and _pasajero.raiz.visible:
		_decir(
			_pasajero,
			Copy.t("vecinos.pasajero"),
			Copy.t("vecinos.pasajero_vidrio"),
			Copy.t("vecinos.pasajero_vidrio.respuesta")
		)
		_gente.gesto(_pasajero.id, "negar")
		_vuelta = 1.0


func accion(id: String) -> bool:
	if vida and id == vida.LUIS:
		return vida.saludar()
	if pueblo.accion(id):
		return true
	match id:
		"vec_kiosquera":
			# Si ya saludó y oyó algo en el pueblo, Elvira tiene de qué hablar (rutinas.gd).
			if j.desvio.activo and not pueblo.noche and _avisada and vida and vida.rutinas.hablar(id):
				return true
			var nombre := Copy.t("vecinos.elvira")
			# En la campaña ya conoce a Nico y el rollo pertenece al cumpleaños.
			if _foto and not j.desvio.activo:
				_foto = false
				_decir(_elvira, nombre, Copy.t("vecinos.elvira_foto"), Copy.t("vecinos.elvira_foto.respuesta"))
			elif pueblo.noche:
				_decir(_elvira, nombre, Copy.t("elvira.persiana"), Copy.t("elvira.nico_ofrece_ayuda"))
			elif j.desvio.activo or _avisada:
				_decir(_elvira, nombre, Copy.t("vecinos.elvira_gato"), Copy.t("vecinos.elvira_gato.respuesta"))
			else:
				_decir(_elvira, nombre, Copy.t("vecinos.elvira_turno"), Copy.t("vecinos.elvira_turno.respuesta"))
			_avisada = true
			_gente.gesto(id, "asentir")
		"vec_mecanico":
			_ajustando = 3.2
			_remisero.quieto_dur = minf(_remisero.quieto_dur, _remisero.quieto_t + .55)
			var v: Vector3 = j.nico.position - REMIS
			_remisero.rumbo = atan2(v.x, v.z)
			if j.desvio.activo and _remis_charlas > 0 and vida and vida.rutinas.hablar(id):
				return true
			var nombre := Copy.t("vecinos.remisero")
			if _remis_charlas == 0:
				_decir(_remisero, nombre, Copy.t("vecinos.remisero_motor"), Copy.t("vecinos.remisero_motor.respuesta"))
			elif _ronroneo and _remis_charlas > 1:
				_decir(_remisero, nombre, Copy.t("vecinos.remisero_gato"), Copy.t("vecinos.remisero_gato.respuesta"))
			else:
				_decir(_remisero, nombre, Copy.t("vecinos.remisero_viaje"), Copy.t("vecinos.remisero_viaje.respuesta"))
			_remis_charlas += 1
		"vec_cliente":
			if not _pasajero.camino.is_empty():
				_trayecto.assign(_pasajero.camino)
				_rumbo = _pasajero.rumbo
				_pasajero.camino.clear()
			var v: Vector3 = j.nico.position - _pasajero.raiz.position
			_pasajero.rumbo = atan2(v.x, v.z)
			if _charlas == 0 or _estado != "esperando":
				_decir(
					_pasajero,
					Copy.t("vecinos.pasajero"),
					Copy.t("vecinos.pasajero_micro"),
					Copy.t("vecinos.pasajero_micro.respuesta")
				)
			else:
				_seguir = true
				_gente.gesto(id, "senalar", j.nico.cam.global_position + j.nico.cam.global_basis.z * 1.5)
				_decir(
					_pasajero,
					Copy.t("vecinos.pasajero"),
					Copy.t("vecinos.pasajero_susto"),
					Copy.t("vecinos.pasajero_susto.respuesta")
				)
			_charlas += 1
		"vec_gato":
			if _mimos <= 0:
				_mimos = 1.65
				var voz: AudioStreamPlayer3D = j.sonido.play_fx("gato", _cabeza.global_position)
				if voz:
					voz.volume_db -= 5.0
					voz.pitch_scale = 1.16
				j.hud.aviso(Copy.t("vecinos.gato_mimos") if _ronroneo else Copy.t("vecinos.gato_llegada"))
				_ronroneo = true
		_:
			return false
	return true
