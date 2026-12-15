extends SceneTree
var j
var o
var m

func _initialize():
	call_deferred("ejecutar")

func tecla(k: Key, apretada := true):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = apretada
	j._input(e)

func boton(b: MouseButton, apretado: bool):
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = apretado
	j._input(e)

func cuadros(n: int):
	for i in n:
		await physics_frame

func segundos(t: float):
	await create_timer(t).timeout

func mirar(desde: Vector3, hacia: Vector3):
	var n = j.nico
	n.position = desde
	n.velocity = Vector3.ZERO
	var rumbo: Vector3 = hacia - (desde + Vector3.UP * n.altura)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	await cuadros(2)
	j.blanco = n.apuntar(o.mano)

func obj(id: String) -> RigidBody3D:
	return o.lista.filter(func(b): return b.get_meta("id") == id)[0]

func area(id: String) -> Area3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id") == id:
			return a
	return null

func arrancar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	o = j.objetos
	m = j.mate
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await segundos(2.2)

func ejecutar():
	await arrancar()
	await prueba()
	print("FIN QA")
	quit(0)

func prueba():
	pass
