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
	preload("res://escenas_dev.gd").iniciar(j, 7, false, false)
	await segundos(1.0)
	print("QA etapa ", j.historia.etapa, " faltan ", t.faltan())
	# Revoleo con fuerza casi plena desde el playón, mirando arriba hacia el frente del shop.
	var desde := Vector3(3.0, .02, -7.0)
	await revolear(objeto("varilla"), desde, desde + Vector3(0, tan(deg_to_rad(65.0)) * 3.0 + 1.6, 3.0), 0.9)
	await revolear(t.cajas["caja_gaseosas"], Vector3(6.8, .02, 6.9), Vector3(6.8, tan(deg_to_rad(55.0)) * 3.0 + 1.6, 3.9), 0.9)
	await segundos(30.0)
	var v := objeto("varilla")
	var c: RigidBody3D = t.cajas["caja_gaseosas"]
	print("QA tras 30 s varilla ", v.global_position, " caja ", c.global_position)
	# ¿Alguna posición del piso alcanza a apuntarlos?
	var alcanzo := []
	for b in [v, c]:
		for x in range(-12, 13):
			for z in range(-12, 13):
				var pie: Vector3 = b.global_position + Vector3(x * .25, 0, z * .25)
				pie.y = .02
				await mirar(pie, b.global_position)
				if j.blanco == b:
					alcanzo.append([b.get_meta("id"), pie])
	print("QA posiciones desde donde se alcanza: ", alcanzo)
	# Lo que queda: resolver lo demás y ver que la lista no se puede cerrar.
	print("QA obligatorias=", t.obligatorias(), " faltan ", t.faltan(), " etapa ", j.historia.etapa)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(j.historia.partida))
	quit(0)
