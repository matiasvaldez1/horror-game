extends Node3D
const Copy = preload("res://copy.gd")
## Rodado 26 con cuadro de acero y dínamo. La misma bici se ve al pedalear y al bajarse.
const ORIGEN := Vector3(3.43, -.003, -4.68)
const ROJO := "#8e372e"
const METAL := "#a2a19b"
const NEGRO := "#211f21"
var j
var g
var area: Area3D
var luz := SpotLight3D.new()
var ruedas: Array[Node3D] = []
var pedales := Node3D.new()
var optica: MeshInstance3D
var montado := false
var _cadena := 0.0
var _antes := Vector3.ZERO


func tubo(a: Vector3, b: Vector3, r: float, color: String, padre: Node3D = self):
	var t: MeshInstance3D = g.cyl(padre, (a + b) * .5, r, a.distance_to(b), color, 7)
	t.quaternion = Quaternion(Vector3.UP, (b - a).normalized())


func montar(juego):
	j = juego
	g = j.g
	position = ORIGEN
	rotation.y = -PI / 2
	for z in [-.53, .53]:
		var rueda := Node3D.new()
		add_child(rueda)
		rueda.position = Vector3(0, .33, z)
		ruedas.append(rueda)
		for metal in [false, true]:
			var aro := TorusMesh.new()
			aro.rings = 20
			aro.ring_segments = 8
			aro.inner_radius = .277 if metal else .303
			aro.outer_radius = .303 if metal else .331
			var m := MeshInstance3D.new()
			m.mesh = aro
			m.material_override = g.material(METAL if metal else NEGRO)
			m.rotation.z = PI / 2
			rueda.add_child(m)
		for i in 6:
			var radio := Vector3(0, .293, 0).rotated(Vector3.RIGHT, i * PI / 6)
			tubo(-radio, radio, .003, "#7b7773", rueda)
		tubo(Vector3(-.075, 0, 0), Vector3(.075, 0, 0), .034, METAL, rueda)
	var asiento := Vector3(0, .86, .19)
	var caja := Vector3(0, .32, .065)
	var frente := Vector3(0, .85, -.39)
	tubo(caja, asiento, .021, ROJO)
	tubo(caja, frente, .026, ROJO)
	tubo(asiento, frente, .019, ROJO)
	tubo(frente, Vector3(0, 1.1, -.34), .018, METAL)
	tubo(asiento, Vector3(0, .96, .21), .018, METAL)
	g.box(self, Vector3(0, .96, .213), Vector3(.186, .06, .24), "#402e26")
	tubo(Vector3(-.27, 1.12, -.36), Vector3(.27, 1.12, -.36), .017, METAL)
	g.box(self, Vector3(0, 1.095, -.35), Vector3(.06, .074, .08), METAL)
	add_child(pedales)
	pedales.position = caja
	for d in [-1, 1]:
		var eje := Vector3(d * .055, .33, .53)
		tubo(eje, asiento, .011, ROJO)
		tubo(eje, caja, .014, ROJO)
		tubo(Vector3(d * .055, .33, -.53), frente, .015, ROJO)
		tubo(Vector3(d * .31, 1.12, -.36), Vector3(d * .18, 1.12, -.36), .026, NEGRO)
		tubo(Vector3(d * .285, 1.115, -.39), Vector3(d * .17, 1.08, -.46), .009, METAL)
		tubo(Vector3.ZERO, Vector3(d * .08, d * .15, 0), .015, METAL, pedales)
		g.box(pedales, Vector3(d * .12, d * .15, 0), Vector3(.12, .03, .066), NEGRO)
	g.cyl(self, Vector3(.068, .32, .065), .093, .014, NEGRO, 12).rotation.z = PI / 2
	tubo(Vector3(.067, .31, .53), Vector3(.067, .39, .065), .018, "#443936")
	g.box(self, Vector3(0, .75, .47), Vector3(.16, .025, .38), METAL)
	tubo(Vector3(0, .75, .59), Vector3(0, .33, .53), .014, METAL)
	g.box(self, Vector3(0, .719, .666), Vector3(.095, .048, .02), "#b11e1e", false, .55)
	g.cyl(self, Vector3(.131, 1.163, -.36), .041, .046, METAL)
	g.cyl(self, Vector3(0, .91, -.46), .071, .14, NEGRO).rotation.x = PI / 2
	optica = g.cyl(self, Vector3(0, .91, -.533), .064, .012, "#efe6ba")
	optica.rotation.x = PI / 2
	add_child(luz)
	luz.position = Vector3(0, .91, -.57)
	luz.rotation.x = -.155
	luz.spot_range = 15.0
	luz.spot_angle = 27.0
	luz.light_color = Color("#ffdfac")
	luz.light_energy = 4.2
	luz.light_specular = .06
	luz.hide()
	area = g.action(self, Vector3(0, .63, 0), Vector3(.58, 1.15, 1.61), "bici", Copy.t("paseo.subir"))


func subir():
	j.descanso.reiniciar()
	montado = true
	j.nico.velocidad_bici = 5.6
	j.nico.enfocar = false
	j.nico.cam.rotation.x = -.24
	area.collision_layer = 0
	optica.material_override = g.material("#ffedc6", 1.8)
	luz.show()
	_antes = j.nico.position
	_seguir()


func _seguir():
	global_transform = j.nico.global_transform
	global_position -= global_basis.z * .2
	global_position.y -= .012
	rotation.z = clampf(-j.nico.direccion_marcha().x * j.nico.velocity.length() * .014, -.08, .08)


func bajar():
	if not montado:
		return
	montado = false
	j.nico.velocidad_bici = 0.0
	j.nico.velocity = Vector3.ZERO
	luz.hide()
	optica.material_override = g.material("#efe6ba")
	rotation.z = 0.0
	# Buscar un hueco al costado, sin estacionar en una pared ni delante de Nico.
	var shape := BoxShape3D.new()
	shape.size = Vector3(.48, 1.1, 1.75)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = shape
	q.collision_mask = 1
	for offset in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK * 1.45, Vector3.FORWARD * 1.45]:
		var punto: Vector3 = global_position + global_basis * offset * .86
		q.transform = Transform3D(global_basis, punto + Vector3.UP * .62)
		if get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty():
			global_position = punto
			break
	area.collision_layer = 2


func paso(dt: float):
	if not montado:
		return
	var p: Vector3 = j.nico.position
	if j.interior(p) or p.distance_to(_antes) > 3.5 or (j.afueras and j.afueras.climax()):
		if j.interior(p) and p.distance_to(_antes) < 3.5:
			j.nico.position = _antes
		bajar()
		return
	var avance: float = (p - _antes).dot(-j.nico.basis.z)
	_antes = p
	_seguir()
	for rueda in ruedas:
		rueda.rotate_x(-avance / .33)
	pedales.rotate_x(-avance / .78)
	_cadena -= absf(avance)
	if _cadena < 0 and absf(avance) > dt * .4:
		_cadena = 3.4
		j.sonido.play_fx("clic", global_position + Vector3.UP * .32)
