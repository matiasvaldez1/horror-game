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

func tecla(k: Key, apretada := true):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = apretada
	j._input(e)


func area(id: String) -> Area3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id") == id and a.visible:
			return a
	return null


func ayuda() -> String:
	j.pista()
	return j.hud.prompt.text


func idb() -> String:
	return str(j.blanco.get_meta("id")) if j.blanco else "nada"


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
	preload("res://escenas_dev.gd").iniciar(j, 7, false, false)
	await segundos(1.0)
	print("QAH etapa ", j.historia.etapa)
	for caso in ["sin medir", "anotado"]:
		if caso == "anotado":
			t.resolver("tanques")
		j.hud.aviso("-", 1.0)
		await mirar(Vector3(6.2, .02, 3.0), t.PLANILLA)
		var antes := ayuda()
		tecla(KEY_E)
		tecla(KEY_E, false)
		await cuadros(3)
		print("QAH planilla ", caso, ": ayuda=", antes, " | tras E aviso=", j.hud.texto.text, " lectura=", j.lectura, " modo=", j.ui.modo)
	# Tacho del playón ya con bolsa nueva (resuelto por el salto).
	j.hud.aviso("-", 1.0)
	await mirar(t.TACHO_PLAYON + Vector3(0, .02, 1.0), t.TACHO_PLAYON + Vector3.UP * .5)
	var a2 := ayuda()
	tecla(KEY_E)
	tecla(KEY_E, false)
	await cuadros(3)
	print("QAH tacho_playon ", t.tachos.tacho_playon.estado, ": ayuda=", a2, " | tras E aviso=", j.hud.texto.text, " lectura=", j.lectura)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(j.historia.partida))
	quit(0)
