extends SceneTree
## QA: objetos de la lista revoleados al techo del shop.
var j
var o
var t


func _initialize():
	call_deferred("ejecutar")


func boton(b: MouseButton, apretado: bool):
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = apretado
	j._input(e)


func cuadros(n: int):
	for i in n:
		await physics_frame


func segundos(s: float):
	await create_timer(s).timeout


func mirar(desde: Vector3, hacia: Vector3):
	if j.pausa:
		j.poner_pausa(false)
	var n = j.nico
	n.position = desde
	n.velocity = Vector3.ZERO
	var rumbo: Vector3 = hacia - (desde + Vector3.UP * n.altura)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	await cuadros(3)
	j.blanco = n.apuntar(o.mano)


func objeto(id: String) -> RigidBody3D:
	for b in o.lista:
		if b.get_meta("id") == id:
			return b
	return null


func revolear(b: RigidBody3D, desde: Vector3, hacia: Vector3, carga: float):
	await mirar(desde, desde)
	o.agarrar(b)
	await mirar(desde, hacia)
	await cuadros(10)
	boton(MOUSE_BUTTON_LEFT, true)
	await segundos(carga)
	boton(MOUSE_BUTTON_LEFT, false)
	await segundos(3.0)
	print("QA revoleo ", b.get_meta("id"), " desde ", desde, " termina en ", b.global_position, " visible=", b.visible, " dormido=", b.sleeping)

func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	o = j.objetos
	t = j.tareas
	j.historia.partida = "user://tmp_qa_tareas_%d.cfg" % OS.get_process_id()
	j.ui.instantaneo = true
	preload("res://escenas_dev.gd").iniciar(j, 1, false, false)
	await segundos(1.0)
	print("QA etapa ", j.historia.etapa, " faltan ", t.faltan())
	var tb
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id") == "tacho_bano":
			tb = a
	t.reiniciar()
	t.ejecutar(null, tb)
	var bolsa: RigidBody3D = o.mano
	o.soltar(false)
	for ang in [50.0, 55.0, 60.0, 65.0]:
		for d in [6.5, 6.9, 7.3]:
			for b in [bolsa, objeto("balde")]:
				if b.global_position.y > 3.3:
					continue
				var desde := Vector3(6.8, .02, d)
				await revolear(b, desde, Vector3(6.8, tan(deg_to_rad(ang)) * 3.0 + 1.6, d - 3.0), 0.9)
	await segundos(10.0)
	print("QA bolsa ", bolsa.global_position, " balde ", objeto("balde").global_position)
	print("QA basura avance ", t.avance("basura"), " balde_agua ", t.balde_agua)
	quit(0)
