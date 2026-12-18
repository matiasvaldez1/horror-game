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
var _direccion := Node3D.new()
var _balance := 0.
var _cadencia := 0.
var _antes := Vector3.ZERO
var _timbre := AudioStreamPlayer3D.new()
var _palanca := Node3D.new()
var _golpe := 0.0
# Luz de posición del dínamo. Sólo queda carga al estacionar junto a la casilla.
var reserva := 0.0
const DURACION_SUBIDA := .63
var _subida := 1.0
var _inicio: Transform3D
var _lado := 1.0
var _pie := Vector3.ZERO
var _asiento := Vector3.ZERO
var _rumbo := 0.0
var _mirada := Vector2.ZERO
var _rodeo := Vector3.ZERO
var _optica_encendida: StandardMaterial3D
var _optica_apagada: StandardMaterial3D
var _faro_manual := false
static var _campana: AudioStreamWAV
static var _mallas := {}


func tubo(a: Vector3, b: Vector3, r: float, color: String, padre: Node3D = self):
	var t: MeshInstance3D = g.cyl(padre, (a + b) * .5, r, a.distance_to(b), color, 7)
	t.quaternion = Quaternion(Vector3.UP, (b - a).normalized())


func montar(juego, de_vecino := false):
	j = juego
	g = j.g
	position = ORIGEN
	rotation.y = -PI / 2 + .49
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
	# Timbre cromado con palanca de pulgar al lado del puño derecho.
	g.cyl(self, Vector3(.131, 1.144, -.36), .039, .022, NEGRO)
	g.cyl(self, Vector3(.131, 1.165, -.36), .044, .024, "#c9c7b6", 12)
	g.cyl(self, Vector3(.131, 1.181, -.36), .034, .011, METAL, 12)
	g.cyl(self, Vector3(.131, 1.189, -.36), .008, .007, NEGRO)
	add_child(_palanca)
	_palanca.position = Vector3(.131, 1.143, -.36)
	g.box(_palanca, Vector3(.022, 0, .038), Vector3(.018, .009, .08), METAL).rotation.y = .52
	g.box(_palanca, Vector3(.048, .001, .074), Vector3(.035, .017, .029), NEGRO)
	add_child(_timbre)
	_timbre.position = _palanca.position
	_timbre.bus = "Efectos"
	_timbre.volume_db = -12.0
	_timbre.unit_size = 1.5
	_timbre.stream = _clip_timbre()
	g.cyl(self, Vector3(0, .91, -.46), .071, .14, NEGRO).rotation.x = PI / 2
	optica = g.cyl(self, Vector3(0, .91, -.533), .064, .012, "#efe6ba")
	optica.rotation.x = PI / 2
	_optica_apagada = optica.material_override
	_optica_encendida = g.material("#ffedc6", 1.8)
	g.precalentar(_optica_encendida, optica.mesh)
	# La rueda delantera, horquilla, luz y puños giran sobre la misma columna.
	add_child(_direccion)
	_direccion.position = frente
	ruedas[0].reparent(_direccion, false)
	ruedas[0].position -= frente
	for pieza in get_children():
		if pieza == _palanca or pieza == _timbre or (pieza is MeshInstance3D and pieza.position.z < -.29):
			pieza.reparent(_direccion, false)
			pieza.position -= frente
	if not "--sin-fundir" in OS.get_cmdline_user_args():
		_fundir(self, "cuadro")
		_fundir(_direccion, "manubrio")
		for rueda in ruedas:
			_fundir(rueda, "rueda")
		_fundir(pedales, "pedales")
	_direccion.add_child(luz)
	luz.position = Vector3(0, .91, -.57) - frente
	luz.rotation.x = -.155
	luz.spot_range = 15.0
	luz.spot_angle = 27.0
	luz.light_color = Color("#ffdfac")
	luz.light_energy = 4.2
	luz.light_specular = .06
	luz.hide()
	if de_vecino:
		return
	area = g.action(self, Vector3(0, .63, 0), Vector3(.58, 1.15, 1.61), "bici", Copy.t("paseo.subir"))


## El cuadro, cada rueda y los pedales se mueven por separado. Compartir las
## mallas con el ciclista del pueblo y conservar aparte el faro y el reflector.
func _fundir(padre: Node3D, pieza: String):
	var grupos := {}
	for m in padre.get_children():
		if not m is MeshInstance3D or m == optica or m.material_override.emission_enabled:
			continue
		if not grupos.has(m.cast_shadow):
			grupos[m.cast_shadow] = []
		grupos[m.cast_shadow].append(m)
	for sombra in grupos:
		var clave := pieza + str(sombra)
		if not _mallas.has(clave):
			_mallas[clave] = _armar_malla(grupos[sombra])
		var junta := MeshInstance3D.new()
		junta.mesh = _mallas[clave]
		junta.cast_shadow = sombra
		padre.add_child(junta)
		for n in grupos[sombra]:
			n.free()


func _armar_malla(piezas: Array) -> ArrayMesh:
	var vertices := PackedVector3Array()
	var normales := PackedVector3Array()
	var colores := PackedColorArray()
	var indices := PackedInt32Array()
	for m: MeshInstance3D in piezas:
		var arrays: Array = m.mesh.get_mesh_arrays()
		var desplazamiento := vertices.size()
		vertices.append_array(m.transform * arrays[Mesh.ARRAY_VERTEX])
		var giro := m.basis.inverse().transposed()
		var color: Color = m.material_override.albedo_color
		for normal: Vector3 in arrays[Mesh.ARRAY_NORMAL]:
			normales.append((giro * normal).normalized())
			colores.append(color)
		for i in arrays[Mesh.ARRAY_INDEX]:
			indices.append(i + desplazamiento)
	var datos := []
	datos.resize(Mesh.ARRAY_MAX)
	datos[Mesh.ARRAY_VERTEX] = vertices
	datos[Mesh.ARRAY_NORMAL] = normales
	datos[Mesh.ARRAY_COLOR] = colores
	datos[Mesh.ARRAY_INDEX] = indices
	var unida := ArrayMesh.new()
	unida.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, datos)
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = .92
	unida.surface_set_material(0, material)
	return unida


## Dos golpes de un timbre de acero. Los parciales inarmónicos y el batido se
## apagan a distintas velocidades. El golpe del resorte es más débil al volver.
func _clip_timbre() -> AudioStreamWAV:
	if _campana:
		return _campana
	const HZ := 22050
	var datos := PackedByteArray()
	datos.resize(HZ * 2)
	for i in HZ:
		var t := float(i) / HZ
		var v := 0.0
		for golpe in [0.0, .117]:
			var tiempo: float = t - golpe
			if tiempo < 0:
				continue
			var fase := TAU * tiempo
			var cuerpo := .28 * sin(fase * 1579.0) + .17 * sin(fase * 1587.0)
			var agudo := .18 * sin(fase * 3194.0) + .082 * sin(fase * 4874.0)
			var ataque := smoothstep(0.0, .001, tiempo) * (.73 if golpe > 0 else 1.0)
			v += ataque * (cuerpo * exp(-6.9 * tiempo) + agudo * exp(-14.0 * tiempo))
		datos.encode_s16(i * 2, clampi(roundi(v * 32767), -32767, 32767))
	var clip := AudioStreamWAV.new()
	clip.mix_rate = HZ
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.data = datos
	_campana = clip
	return clip


func tocar_timbre():
	if not montado or _golpe > 0 or j.pausa:
		return
	_sonar(1.5)


func _sonar(alcance: float):
	_golpe = .27
	_timbre.unit_size = alcance
	_timbre.play()


func campanita_sola():
	if montado or j.pausa:
		return
	_sonar(7.)
	j.hud.rotular("campanita", _timbre.global_position)


func alternar_faro():
	_faro_manual = true
	_faro(not luz.visible)


func _faro(encender: bool):
	if luz.visible != encender:
		luz.visible = encender
		optica.material_override = _optica_encendida if encender else _optica_apagada


## Igual que el alumbrado del pueblo. Espacio toma el control hasta que Nico se baja.
func _faro_automatico():
	if not _faro_manual:
		_faro(not j.desvio.activo or j.desvio.luz._alumbrado >= .5)


func apagar_reserva():
	if reserva <= 0.:
		return
	reserva = 0.
	if not montado:
		_faro(false)


func subir() -> bool:
	var n: CharacterBody3D = j.nico
	if montado or j.pausa:
		return false
	_inicio = global_transform
	_pie = n.global_position
	_asiento = _inicio.origin + _inicio.basis.z * .2
	_asiento.y = _pie.y
	# La cápsula del jugador debe poder pasar. No mover la bici de atrás de una
	# pared ni meter a Nico dentro de una vidriera para alcanzar el asiento.
	if j.interior(_asiento) or n.test_move(n.global_transform, _asiento - _pie):
		return false
	var lado := to_local(_pie)
	_lado = 1.0 if lado.x < 0 else -1.0
	# Si llega de frente, rodea el manubrio por el costado más próximo.
	_rodeo = -_inicio.basis.x * _lado * .42 * smoothstep(.0, .55, -lado.z)
	var medio := n.global_transform
	medio.origin = _pie.lerp(_asiento, .5) + _rodeo
	if n.test_move(n.global_transform, medio.origin - _pie) or n.test_move(medio, _asiento - medio.origin):
		_rodeo = Vector3.ZERO
	apagar_reserva()
	j.descanso.reiniciar()
	montado = true
	n.velocity = Vector3.ZERO
	j.nico.centrar_bici()
	j.nico.velocidad_bici = 6.5
	j.nico.subiendo_bici = true
	j.nico.enfocar = false
	_subida = 0.0
	_rumbo = n.global_rotation.y
	_mirada = Vector2(j.nico.cam.rotation.x, j.nico.cam.position.y)
	area.collision_layer = 0
	_faro_manual = false
	_faro_automatico()
	_antes = _pie
	return true


func _seguir(dt: float):
	var pose: Transform3D = j.nico.global_transform
	pose.origin -= pose.basis.z * .2
	pose.origin.y += .009
	var avance: float = -j.nico.velocity.dot(pose.basis.z)
	var direccion: float = j.nico.manubrio
	var peso := smoothstep(.4, 6.5, absf(avance))
	_direccion.rotation.y = -direccion * lerpf(.45, .17, peso)
	_balance = lerpf(_balance, -direccion * .105 * peso, 1. - exp(-8. * dt))
	pose.basis = pose.basis.rotated(pose.basis.z, _balance)
	var intensidad: float = j.nico.intensidad_balanceo if j.nico.balanceo and not j.nico.enfocar else 0.
	var vaiven := .011 * sin(_cadencia) if j.nico.direccion_marcha().z < 0. else 0.
	j.nico.cam.position.x = lerpf(j.nico.cam.position.x, (vaiven - _balance * .52) * intensidad, 1. - exp(-10. * dt))
	if global_transform != pose:
		global_transform = pose


## La rueda delantera marca la dirección. Nico se acerca, pasa la pierna y
## se acomoda en el asiento. Si algo cruza el recorrido, se queda de pie.
func _montar(dt: float):
	_subida = minf(1.0, _subida + dt / DURACION_SUBIDA)
	var fase := smoothstep(0.0, 1.0, _subida)
	var arco := sin(PI * fase)
	var n: CharacterBody3D = j.nico
	var destino := _pie.lerp(_asiento, fase) + _rodeo * arco
	if n.move_and_collide(destino - n.global_position) and n.global_position.distance_to(destino) > .015:
		bajar()
		return
	_antes = n.global_position
	n.global_rotation.y = lerp_angle(_rumbo, _inicio.basis.get_euler().y, fase)
	rotation.z = .14 * _lado * arco
	var cam: Camera3D = j.nico.cam
	cam.rotation.x = (
		lerpf(_mirada.x, -.18, fase) - .105 * arco * (j.nico.intensidad_balanceo if j.nico.balanceo else 0.)
	)
	var balanceo: float = j.nico.intensidad_balanceo if j.nico.balanceo else 0.0
	cam.position.x = _lado * .069 * arco * balanceo
	cam.position.y = lerpf(_mirada.y, j.nico.altura - .14, fase) - .085 * arco * balanceo
	if _subida >= 1.0:
		j.nico.subiendo_bici = false
		global_transform = _inicio


func bajar():
	if not montado:
		return
	montado = false
	j.nico.centrar_bici()
	_direccion.rotation.y = 0.
	_balance = 0.
	j.nico.cam.position.x = 0.0
	_golpe = 0.0
	_palanca.rotation.y = 0.0
	j.nico.velocidad_bici = 0.0
	j.nico.velocity = Vector3.ZERO
	var conservar: bool = (
		not j.nico.subiendo_bici
		and luz.visible
		and j.heredada
		and j.desvio.activo
		and j.desvio.fase == "buscar"
		and j.desvio.ruta.casilla.admite_bici(global_position)
	)
	if conservar:
		reserva = 90.
	else:
		_faro(false)
	area.collision_layer = 2
	if j.nico.subiendo_bici:
		global_transform = _inicio
		_subida = 1.0
		j.nico.subiendo_bici = false
		j.nico.cam.position.y = j.nico.altura
		return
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


func paso(dt: float):
	if _golpe > 0.0:
		_golpe = maxf(0.0, _golpe - dt)
		_palanca.rotation.y = .62 * sin(PI * _golpe / .27)
	if not montado:
		if reserva > 0.:
			if dt >= reserva:
				apagar_reserva()
			else:
				reserva -= dt
		return
	_faro_automatico()
	var p: Vector3 = j.nico.position
	if j.interior(p) or p.distance_to(_antes) > 3.5 or (j.afueras and j.afueras.climax()):
		if j.interior(p) and p.distance_to(_antes) < 3.5:
			j.nico.position = _antes
		bajar()
		return
	if j.nico.subiendo_bici:
		_montar(dt)
		return
	var avance: float = (p - _antes).dot(-j.nico.basis.z)
	_antes = p
	_seguir(dt)
	if is_zero_approx(avance):
		return
	for rueda in ruedas:
		rueda.rotate_x(-avance / .33)
	if avance <= 0. or j.nico.direccion_marcha().z >= 0.:
		return
	_cadencia = fposmod(_cadencia + avance / .78, TAU)
	pedales.rotation.x = -_cadencia
	_cadena -= absf(avance)
	if _cadena < 0 and absf(avance) > dt * .4:
		_cadena = 3.4
		j.sonido.play_fx("clic", global_position + Vector3.UP * .32)
