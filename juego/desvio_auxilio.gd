extends Node3D
## Cabina sobre el ingreso a la cantera. El tono y la locución sintética de la central
## forman una sola pista (eSpeak NG, español latino, banda telefónica de 330–2900 Hz).
const Copy = preload("res://copy.gd")
const LOCUCION = preload("res://sonidos/desvio_auxilio.wav")
const POS := Vector3(114, -.067, 35.48)
const SOPORTE := Vector3(-.142, 1.438, .19)
const COLGANDO := Vector3(-.145, .766, .46)
const ESCUCHA := Vector3(-.196, 1.565, .476)
const JACK := Vector3(-.113, 1.204, .136)
const AMARILLO := "#e9ad21"
const OSCURO := "#292d2d"
const CABLE := "#191c20"
const NOCHE := ["llamada", "buscar"]

var j
var g
var descolgado := false
var zona: Area3D
var tubo := Node3D.new()
var grabacion := AudioStreamPlayer3D.new()
var _cabina := StaticBody3D.new()
var _cable: Array[MeshInstance3D] = []
var _movimiento: Tween
var _prueba: Tween
var _balanceo := 0.0
var _etapa := ""


func montar(juego):
	j = juego
	g = j.g
	position = POS
	rotation.y = -.77 * PI
	_aparato()
	_auricular()
	g.fundir(self, [], 4)
	for n in find_children("*", "GeometryInstance3D", true, false):
		n.visibility_range_end = 31 if n is Label3D else 73
	add_child(_cabina)
	_cabina.position = Vector3(0, 1.0, .044)
	g.shape(_cabina, Vector3(.75, 2.1, .57))
	zona = g.action(self, Vector3(0, 1.3, .144), Vector3(.93, 1.74, .82), "desvio_auxilio", texto("desvio_auxilio"))
	grabacion.bus = "Voz"
	grabacion.stream = LOCUCION
	grabacion.unit_size = 1.75
	grabacion.max_distance = 7.5
	grabacion.volume_db = -6.5
	tubo.add_child(grabacion)
	fase("")


func _aparato():
	# Poste de chapa, zócalo de cemento y pintura saltada en los cantos.
	g.box(self, Vector3(0, .096, 0), Vector3(.8, .192, .59), "#7c796d")
	g.box(self, Vector3(0, .61, 0), Vector3(.348, .86, .26), "#545347")
	g.box(self, Vector3(0, .62, .136), Vector3(.304, .77, .017), "#918457")
	g.box(self, Vector3(0, 1.47, -.064), Vector3(.685, 1.026, .26), AMARILLO)
	for lado in [-1, 1]:
		var x: float = .32 * lado
		g.box(self, Vector3(x, 1.49, .13), Vector3(.038, .94, .48), AMARILLO)
		g.box(self, Vector3(x, 1.49, .376), Vector3(.043, .94, .021), "#a5731e")
		g.box(self, Vector3(x, 1.227 + lado * .12, .39), Vector3(.026, .14, .008), "#945932")
		g.box(self, Vector3(lado * .195, .117, .2), Vector3(.048, .19, .042), OSCURO)
	g.box(self, Vector3(0, 2, .105), Vector3(.75, .129, .7), AMARILLO)
	g.box(self, Vector3(0, 1.94, .36), Vector3(.49, .024, .075), "#f4e3ae", false, .83)
	g.box(self, Vector3(0, 1.816, .07), Vector3(.61, .158, .058), OSCURO)
	g.label(self, Copy.t("auxilio.cabina"), Vector3(0, 1.816, .104), .39, "#fff4c9")
	g.box(self, Vector3(0, 1.436, .108), Vector3(.48, .544, .081), "#5b6262")
	g.box(self, Vector3(.094, 1.456, .158), Vector3(.208, .236, .027), "#22232a")
	for k in 12:
		g.box(
			self,
			Vector3(.035 + k % 3 * .059, 1.537 - floorf(k / 3.0) * .053, .182),
			Vector3(.049, .039, .027),
			"#b54026" if k == 10 else "#a2a398"
		)
	g.box(self, Vector3(.094, 1.639, .154), Vector3(.21, .071, .02), "#b6ba90")
	g.label(self, Copy.t("auxilio.cartel"), Vector3(.094, 1.64, .168), .198, OSCURO)
	for h in [1.291, 1.582]:
		g.box(self, Vector3(-.14, h, .16), Vector3(.13, .094, .056), "#1a1f23")
	g.box(self, Vector3(0, 1.046, .153), Vector3(.63, .038, .364), "#966221")
	g.light(self, Vector3(.13, 1.64, .74), "#dfe6eb", .72, 2.5)
	# El rótulo se alcanza a leer al acercarse por la huella, antes de llegar a la puerta del auto.
	g.box(self, Vector3(0, 2.277, 0), Vector3(.098, .496, .098), "#454842")
	g.box(self, Vector3(0, 2.551, .077), Vector3(1.925, .68, .077), "#d8d2ab")
	g.box(self, Vector3(0, 2.551, .121), Vector3(1.88, .635, .018), "#294241")
	g.label(self, Copy.t("auxilio.rotulo"), Vector3(0, 2.676, .137), 1.61, "#f0e6c2")
	g.label(self, Copy.t("auxilio.acceso"), Vector3(0, 2.39, .137), .925, "#efca75")
	for lado in [-1, 1]:
		g.box(self, Vector3(lado * .864, 2.561, .141), Vector3(.028, .028, .012), "#a6a28c")


func _auricular():
	add_child(tubo)
	g.box(tubo, Vector3.ZERO, Vector3(.053, .314, .047), CABLE)
	for s in [-1, 1]:
		var y: float = s * .133
		g.box(tubo, Vector3(0, y, .023), Vector3(.076, .079, .072), CABLE)
		g.cyl(tubo, Vector3(0, y, .068), .047, .027, OSCURO, 10).rotation.x = PI / 2
		for k in [-1, 0, 1]:
			g.box(tubo, Vector3(k * .014, y, .083), Vector3(.006, .039, .003), "#090d0f")
	g.fundir(tubo)
	for k in 9:
		_cable.append(g.box(self, Vector3.ZERO, Vector3(.014, .014, .1), CABLE))


func _tender():
	# La ficha del cable sale por la punta inferior. La comba se estira al caer el tubo.
	var extremo := tubo.transform * Vector3(0, -.172, .009)
	var caida := lerpf(.31, .04, clampf((JACK.distance_to(extremo) - .12) / .53, 0, 1))
	var a := JACK
	for k in _cable.size():
		var t := float(k + 1) / _cable.size()
		var b := JACK.lerp(extremo, t) + Vector3(-.055, -caida, .31) * sin(t * PI)
		var m := _cable[k]
		m.position = (a + b) * .5
		m.quaternion = Quaternion(Vector3.BACK, (b - a).normalized())
		m.scale.z = a.distance_to(b) + .003
		a = b


func fase(id: String):
	# Probar la línea termina la visita al pueblo, pero la locución debe oírse entera.
	var termina_prueba := _etapa == "pueblo" and id == "regreso"
	var cambio := id != _etapa
	_etapa = id
	visible = id != ""
	_cabina.collision_layer = 1 if visible else 0
	zona.collision_layer = 2 if visible else 0
	if (cambio and not termina_prueba) or not visible:
		_detener()
		_colocar(id in NOCHE, false)


func _detener():
	if _prueba and _prueba.is_valid():
		_prueba.kill()
	if _movimiento and _movimiento.is_valid():
		_movimiento.kill()
	grabacion.stop()


func _mover(destino: Vector3, giro: Vector3, animar: bool):
	if _movimiento and _movimiento.is_valid():
		_movimiento.kill()
	if animar:
		_movimiento = create_tween().set_parallel()
		_movimiento.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
		_movimiento.tween_property(tubo, "position", destino, .37)
		_movimiento.tween_property(tubo, "rotation", giro, .37)
		_movimiento.finished.connect(_tender)
	else:
		tubo.position = destino
		tubo.rotation = giro
		_tender()
	set_process(visible and (animar or descolgado))


func _colocar(suelto: bool, animar: bool):
	descolgado = suelto
	zona.set_meta("prompt", texto("desvio_auxilio"))
	_mover(COLGANDO if suelto else SOPORTE, Vector3(0, -.26, PI) if suelto else Vector3.ZERO, animar)


func descolgar(suelto: bool):
	_detener()
	if suelto:
		descolgado = true
		zona.set_meta("prompt", texto("desvio_auxilio"))
		_mover(ESCUCHA, Vector3(.23, -.63, -.46), true)
	else:
		_colocar(false, true)
	if visible:
		j.sonido.play_fx("clic", POS + Vector3.UP * 1.5)


func _process(dt: float):
	if _movimiento and _movimiento.is_running():
		_tender()
	elif descolgado and is_equal_approx(tubo.position.y, COLGANDO.y):
		_balanceo += dt * 4.3
		tubo.rotation.z = PI + .115 * sin(_balanceo)
		tubo.position.x = COLGANDO.x - .037 * sin(_balanceo)
		_tender()
	else:
		set_process(false)


func texto(id: String) -> String:
	if id != "desvio_auxilio":
		return ""
	return Copy.t("auxilio.tubo") if descolgado else Copy.t("auxilio.probar")


func accion(id: String) -> bool:
	if id != "desvio_auxilio" or not visible:
		return false
	if _prueba and _prueba.is_running():
		return true
	j.sonido.play_fx("clic", POS + Vector3.UP * 1.5)
	_mover(ESCUCHA, Vector3(.23, -.63, -.46), true)
	_prueba = create_tween()
	_prueba.tween_interval(.36)
	_prueba.tween_callback(grabacion.play)
	_prueba.tween_interval(.73)
	_prueba.tween_callback(func(): j.hud.aviso(Copy.t("auxilio.grabacion"), 4.0))
	_prueba.tween_interval(LOCUCION.get_length() - .73)
	# Si lo levantamos del cable antes de ver el Clio, al soltarlo debe seguir colgando.
	# Levantarlo para pedir auxilio interrumpe esta prueba mediante _detener().
	var volver_al_cable := descolgado
	_prueba.tween_callback(
		func():
			grabacion.stop()
			_colocar(volver_al_cable, true)
			j.sonido.play_fx("clic", POS + Vector3.UP * 1.5)
	)
	return true
