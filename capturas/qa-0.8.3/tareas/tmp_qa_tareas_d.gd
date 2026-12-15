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
	j.ui.instantaneo = true
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await segundos(2.2)
	# D1. Tacho del playón con bolsa nueva y otra bolsa en la mano.
	t.ejecutar(null, area("tacho_playon"))
	var bp: RigidBody3D = o.mano
	t.ejecutar(bp, area("tacho_playon"))
	o.soltar(false)
	bp.global_position = Vector3(-1.0, .3, -7.0)
	await segundos(1.0)
	t.ejecutar(null, area("tacho_bano"))
	var bb: RigidBody3D = o.mano
	await mirar(t.TACHO_PLAYON + Vector3(0, 0, 1.0), t.TACHO_PLAYON + Vector3.UP * .5)
	print("QAD1 estado playon ", t.tachos.tacho_playon.estado, " blanco ", idb(), " ayuda=", ayuda())
	o.soltar(false)
	# D2. Mate con yerba al tacho del shop sin bolsa.
	var tacho_shop
	for x in get_nodes_in_group("interactivos"):
		if x.get_meta("id") == "tacho":
			tacho_shop = x
	t.ejecutar(null, tacho_shop)
	var bk: RigidBody3D = o.mano
	o.soltar(false)
	bk.global_position = Vector3(2.0, .3, 1.5)
	j.mate.cargado = true
	o.agarrar(j.mate.mate)
	await mirar(Vector3(2.62, .02, 3.75), j.mate.TACHO + Vector3.UP * .5)
	print("QAD2 estado tacho shop ", t.tachos.tacho.estado, " blanco ", idb(), " ayuda=", ayuda())
	tecla(KEY_E)
	print("QAD2 tras E cargado=", j.mate.cargado, " aviso=", j.hud.texto.text, " estado ", t.tachos.tacho.estado)
	quit(0)
