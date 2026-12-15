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
	# 1. Tacho del shop: sacar, poner nueva, y E con las manos vacías.
	await mirar(Vector3(2.62, .02, 3.75), j.mate.TACHO + Vector3.UP * .5)
	print("QA1 blanco ", idb(), " ayuda=", ayuda())
	tecla(KEY_E)
	var bolsa: RigidBody3D = o.mano
	print("QA1 mano ", o.mano.get_meta("id") if o.mano else "nada", " estado ", t.tachos.tacho.estado)
	await mirar(Vector3(2.62, .02, 3.75), j.mate.TACHO + Vector3.UP * .5)
	print("QA1 con bolsa en mano, ayuda=", ayuda())
	tecla(KEY_E)
	print("QA1 estado tras E ", t.tachos.tacho.estado)
	# 2. Soltar la bolsa en el piso y volver a agarrarla.
	o.soltar(false)
	bolsa.global_position = Vector3(3.0, .3, -1.5)
	await segundos(1.5)
	print("QA2 bolsa en ", bolsa.global_position)
	await mirar(Vector3(3.0, .02, -.4), bolsa.global_position)
	print("QA2 blanco ", idb(), " ayuda=", ayuda())
	tecla(KEY_E)
	print("QA2 mano tras E ", o.mano.get_meta("id") if o.mano else "nada")
	o.soltar(false)
	await segundos(.5)
	# Tacho ya con bolsa nueva, manos vacías.
	await mirar(Vector3(2.62, .02, 3.75), j.mate.TACHO + Vector3.UP * .5)
	print("QA1b tacho nuevo blanco ", idb(), " ayuda=", ayuda())
	tecla(KEY_E)
	print("QA1b aviso=", j.hud.texto.text)
	# 3. Heladera cerrada y caja de gaseosas.
	print("QA3 heladera1 abierta=", j.mostrador.abierta(1), " heladera0=", j.mostrador.abierta(0))
	o.agarrar(t.cajas["caja_gaseosas"])
	await mirar(Vector3(-2.774, .02, -1.95), t.HUECOS.hueco_gaseosas.area)
	print("QA3 blanco ", idb(), " ayuda=", ayuda())
	for k in 3:
		tecla(KEY_E)
		tecla(KEY_E, false)
	print("QA3 filas gaseosas ", t.huecos.hueco_gaseosas.filas, " heladera1 abierta=", j.mostrador.abierta(1))
	o.soltar(false)
	await segundos(.5)
	# 4. Planilla sin medir.
	await mirar(Vector3(6.2, .02, 3.0), t.PLANILLA)
	print("QA4 blanco ", idb(), " ayuda=", ayuda())
	j.hud.aviso("-", 1.0)
	tecla(KEY_E)
	print("QA4 lectura=", j.lectura, " modo=", j.ui.modo, " aviso=", j.hud.texto.text, " parrafo=", j.hud.parrafo.text.substr(0, 120))
	if j.lectura != "":
		j.cerrar()
	# 6. Mate cargado al tacho sin bolsa.
	# 5. Tacho del baño con bolsa nueva, manos vacías.
	t.ejecutar(null, area("tacho_bano"))
	var bb: RigidBody3D = o.mano
	t.ejecutar(bb, area("tacho_bano"))
	print("QA5 estado bano ", t.tachos.tacho_bano.estado)
	o.soltar(false)
	bb.global_position = Vector3(10.5, .3, -3.2)
	await segundos(1.0)
	j.hud.aviso("-", 1.0)
	await mirar(Vector3(11.26, .02, -2.36), t.TACHO_BANO + Vector3.UP * .5)
	print("QA5 blanco ", idb(), " ayuda=", ayuda())
	tecla(KEY_E)
	print("QA5 tras E aviso=", j.hud.texto.text, " lectura=", j.lectura, " mano=", o.mano)
	# 7. Tanques anotados: planilla otra vez.
	t.resolver("tanques")
	j.hud.aviso("-", 1.0)
	await mirar(Vector3(6.2, .02, 3.0), t.PLANILLA)
	print("QA7 blanco ", idb(), " ayuda=", ayuda())
	tecla(KEY_E)
	print("QA7 tras E aviso=", j.hud.texto.text, " lectura=", j.lectura, " modo=", j.ui.modo)
	print("QA6 fin")
	quit(0)
