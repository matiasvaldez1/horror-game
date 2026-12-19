extends Node3D
## El secador vuelve al balde al terminar. Cada paño conserva las pasadas al soltar el clic.
signal cambio

const Copy = preload("res://copy.gd")
const Pieza = preload("res://personas.gd").Pieza
const BALDE := "desvio_secador"
const ZONAS := ["desvio_vidrio_0", "desvio_vidrio_1", "desvio_vidrio_2"]
const PASADA := .75
const DISTANCIA := .505
var j
var g
var listo := false
var activo := false
var en_mano := false
var _auto: Node3D
var _vidrio := Node3D.new()
var _soporte := Node3D.new()
var _secador := Node3D.new()
var _escobilla := Node3D.new()
var _balde: Area3D
var _zonas: Array[Area3D] = []
var _suciedad: Array[Node3D] = []
var _progreso := [0., 0., 0.]
var _automatica := -1
var _sonando := -1


func montar(juego):
	j = juego
	g = juego.g
	add_child(_soporte)
	add_child(_vidrio)
	add_child(_escobilla)
	_soporte.add_child(_secador)
	g.cyl(_soporte, Vector3(0, .195, 0), .176, .39, "#274973", 12)
	g.cyl(_soporte, Vector3(0, .39, 0), .189, .045, "#e0d9be", 12)
	g.cyl(_soporte, Vector3(0, .416, 0), .166, .012, "#586152", 12)
	g.cyl(_soporte, Vector3(0, .211, 0), .179, .046, "#e38823", 12)
	_balde = g.action(_soporte, Vector3(0, .57, 0), Vector3(.63, 1.14, .63), BALDE, Copy.t("parabrisas.sacar"))
	for palo in [_secador, _escobilla]:
		g.cyl(palo, Vector3(0, -.404, 0), .013, .79, "#c2b994")
		g.cyl(palo, Vector3(0, -.753, 0), .019, .16, "#23383f")
		g.box(palo, Vector3(0, -.034, 0), Vector3(.082, .094, .038), "#28494e")
		g.box(palo, Vector3.ZERO, Vector3(.39, .034, .041), "#38686c")
		g.box(palo, Vector3(0, .027, .013), Vector3(.405, .025, .016), "#131619")
	_secador.position = Vector3(.11, 1.103, 0)
	_secador.rotation.z = -.17
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = .96
	var azar := RandomNumberGenerator.new()
	azar.seed = 412
	for i in 3:
		var pos := Vector3((i - 1) * DISTANCIA, 0, 0)
		var zona: Area3D = g.action(_vidrio, pos, Vector3(DISTANCIA, .83, .156), ZONAS[i], Copy.t("parabrisas.buscar"))
		_zonas.append(zona)
		var polvo := Node3D.new()
		_vidrio.add_child(polvo)
		polvo.position = pos
		_suciedad.append(polvo)
		for fila in 6:
			var p := Pieza.new()
			for k in 3:
				var tam := azar.randf_range(.008, .025)
				var centro := Vector3(azar.randf_range(-.2, .2), -.25 + fila * .1 + azar.randf_range(-.03, .03), -.008)
				_mancha(p, centro, tam, .76 * tam, "#453625")
				_mancha(p, centro + Vector3(0, .004, -.001), .5 * tam, .44 * tam, "#b8a363")
				for salpica in 4:
					var gota := centro + Vector3(azar.randf_range(-.037, .037), azar.randf_range(-.025, .044), -.0015)
					_mancha(p, gota, .19 * tam, .39 * tam, "#a79c66")
			p.terminar(polvo, mat)
	limpiar()


func _mancha(p, centro: Vector3, x: float, y: float, color: String):
	for i in 6:
		var a := i * TAU / 6
		var b := (i + 1) * TAU / 6
		p.tri(centro, centro + Vector3(x * cos(a), y * sin(a), 0), centro + Vector3(x * cos(b), y * sin(b), 0), color)


func preparar(auto: Node3D):
	if activo and auto == _auto:
		return
	limpiar()
	if not is_instance_valid(auto) or not auto.is_inside_tree():
		listo = true
		return
	_auto = auto
	activo = true
	# El parabrisas del compacto es más bajo.
	var alto := .475 if auto.get_meta("modelo", "") == "compacto" else .58
	global_transform = auto.global_transform
	_vidrio.position = Vector3(0, .93 + alto / 2, -.825)
	_vidrio.rotation.x = atan2(.45, alto)
	_soporte.position = Vector3(-1.68, 0, -1.66)
	_balde.collision_layer = 2
	for zona in _zonas:
		zona.collision_layer = 2
	for polvo in _suciedad:
		for fila in polvo.get_children():
			fila.show()
	_secador.show()
	show()
	set_process(true)


func estado() -> Dictionary:
	if not activo:
		return {}
	return {"panos": _progreso.duplicate(), "en_mano": en_mano}


func restaurar(datos: Dictionary):
	# Ya se preparó el vehículo correspondiente. Nunca reactivar un clic que quedó a medias.
	if not activo:
		return
	var panos = datos.get("panos")
	if not panos is Array or panos.size() != ZONAS.size():
		return
	for i in ZONAS.size():
		if (panos[i] is float or panos[i] is int) and is_finite(panos[i]):
			_pintar(i, clampf(panos[i], 0., 1.))
	en_mano = datos.get("en_mano", false) == true
	_secador.visible = not en_mano
	if _progreso.count(1.) == ZONAS.size():
		_terminar()


func _pintar(i: int, p: float):
	_progreso[i] = p
	var fila := 0
	for parte in _suciedad[i].get_children():
		fila += 1
		parte.visible = p * 6. < fila


func limpiar():
	activo = false
	listo = false
	en_mano = false
	_auto = null
	_progreso.fill(0.)
	_automatica = -1
	_sonando = -1
	if _balde:
		_balde.collision_layer = 0
	for zona in _zonas:
		zona.collision_layer = 0
	_escobilla.hide()
	hide()
	set_process(false)


func texto(id: String) -> String:
	if not activo or listo or (id != BALDE and not id in ZONAS):
		return ""
	if not en_mano:
		return Copy.t("parabrisas.sacar") if id == BALDE else Copy.t("parabrisas.buscar")
	var cant := _progreso.count(1.)
	if id == BALDE or _progreso[ZONAS.find(id)] == 1.:
		return Copy.t("parabrisas.siguiente", {"cuantos": cant})
	return Copy.t("parabrisas.vidrio", {"cuantos": cant})


func accion(id: String) -> bool:
	if texto(id) == "":
		return false
	if j.objetos.mano:
		j.hud.aviso(Copy.t("parabrisas.mano"))
		return true
	if not en_mano:
		if id == BALDE:
			en_mano = true
			_secador.hide()
			cambio.emit()
			j.sonido.play_fx("frotar", _balde.global_position)
			j.hud.aviso(Copy.t("parabrisas.uso"), 4.)
		else:
			j.hud.aviso(Copy.t("parabrisas.agarre"), 3.)
		return true
	# La E completa una pasada. El balde también sirve para alcanzar el extremo opuesto del vidrio.
	if id == BALDE or not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var i := ZONAS.find(id)
		if i < 0 or _progreso[i] == 1.:
			i = _progreso.find_custom(func(p): return p < 1.)
		_automatica = i
	return true


func _process(dt: float):
	if not is_instance_valid(_auto) or not _auto.visible:
		limpiar()
		listo = true
		return
	if not en_mano or j.pausa:
		return
	if j.ui.modo != "" or j.lectura != "" or j.objetos.mano or j.nico.position.distance_to(_auto.position) > 4.6:
		_escobilla.hide()
		return
	var id := str(j.blanco.get_meta("id", "")) if is_instance_valid(j.blanco) else ""
	_frotar(dt, id, Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))


func _frotar(dt: float, id: String, clic: bool):
	var i := _automatica
	if i < 0 and clic:
		i = ZONAS.find(id)
	if i < 0 or _progreso[i] >= 1.:
		if _sonando >= 0 and _progreso[_sonando] < 1.:
			cambio.emit()
		_sonando = -1
		_escobilla.global_transform = (
			j.nico.cam.global_transform * Transform3D(Basis(Vector3.FORWARD, -.29), Vector3(.36, -.125, -.574))
		)
		_escobilla.show()
		return
	if _sonando != i:
		_sonando = i
		j.sonido.play_fx("frotar", _zonas[i].global_position)
	var p := minf(1., _progreso[i] + dt / PASADA)
	_pintar(i, p)
	var pos := _zonas[i].position + Vector3(0, lerpf(-.31, .31, p), -.054)
	_escobilla.global_transform = _vidrio.global_transform * Transform3D(Basis(Vector3.RIGHT, .32), pos)
	_escobilla.show()
	if p < 1.:
		return
	_automatica = -1
	if _progreso.count(1.) == ZONAS.size():
		_terminar()
		j.hud.aviso(Copy.t("parabrisas.delfin") if _auto.has_node("Delfin") else Copy.t("parabrisas.fin"), 3.5)
	cambio.emit()


func _terminar():
	_escobilla.hide()
	_secador.show()
	_balde.collision_layer = 0
	for zona in _zonas:
		zona.collision_layer = 0
	listo = true
	en_mano = false
	set_process(false)
