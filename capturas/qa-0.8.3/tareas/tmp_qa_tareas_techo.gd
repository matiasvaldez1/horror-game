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
	j.ui.instantaneo = true
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await segundos(2.2)
	var v := objeto("varilla")
	v.global_position = Vector3(0, 3.7, -3.5)
	var cj: RigidBody3D = t.cajas["caja_alfajores"]
	cj.global_position = Vector3(6.8, 3.7, 4.5)
	await segundos(6.0)
	print("QA puesta en el techo: varilla ", v.global_position, " caja ", cj.global_position)
	for k in 8:
		for ang in [35.0, 45.0, 55.0, 65.0]:
			var desde := Vector3(3.0, .02, -4.6 - k * .4)
			var hacia := desde + Vector3(0, tan(deg_to_rad(ang)) * 3.0 + 1.6, 3.0)
			o.reiniciar()
			await cuadros(5)
			await revolear(objeto("varilla"), desde, hacia, 0.9)
			if objeto("varilla").global_position.y > 3.3:
				print("QA VARILLA EN EL TECHO desde ", desde, " ang ", ang)
	for k in 6:
		for ang in [45.0, 55.0, 65.0]:
			var desde := Vector3(6.8, .02, 5.3 + k * .4)
			var hacia := desde + Vector3(0, tan(deg_to_rad(ang)) * 3.0 + 1.6, -3.0)
			o.reiniciar()
			await cuadros(5)
			await revolear(t.cajas["caja_alfajores"], desde, hacia, 0.9)
			if t.cajas["caja_alfajores"].global_position.y > 3.3:
				print("QA CAJA EN EL TECHO desde ", desde, " ang ", ang)
	quit(0)
