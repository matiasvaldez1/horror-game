extends SceneTree
## Recorrido de El Tala y del pasajero del micro. Con ventana deja imágenes en /tmp/vecinos_*.
var j
var v
var fallos := 0


func _initialize():
	for k in [&"tn_partida", &"tn_ritmo", &"tn_archivo_ajustes"]:
		set_meta(k, "user://vecinos_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("probar")


func verificar(ok: bool, mensaje: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", mensaje)


func vista(desde: Vector3, hacia: Vector3):
	j.nico.position = desde
	j.nico.velocity = Vector3.ZERO
	j.nico.cam.position.y = 1.7
	var d: Vector3 = hacia - j.nico.cam.global_position
	j.nico.rotation.y = atan2(-d.x, -d.z)
	j.nico.cam.rotation = Vector3(atan2(d.y, Vector2(d.x, d.z).length()), 0, 0)
	await physics_frame
	await physics_frame
	await process_frame
	await process_frame


func foto(nombre: String):
	if DisplayServer.get_name() == "headless":
		return
	for i in 3:
		await process_frame
		RenderingServer.force_draw(false)
	root.get_texture().get_image().save_png("/tmp/vecinos_" + nombre + ".png")


func usar(id: String):
	var blanco = j.nico.apuntar()
	var elegido: String = str(blanco.get_meta("id", "")) if blanco else ""
	verificar(elegido == id, "mirando " + id + " apuntó a " + elegido)
	if elegido == id:
		j.usar(blanco)


func continuar():
	if j.ui.modo == "dialogo":
		j.ui.completar()
		j.ui.aceptada.emit(0)
	await process_frame
	await process_frame


func dialogo(id: String):
	var etapa: String = j.historia.etapa
	usar(id)
	verificar(j.ui.modo == "dialogo" and j.conversacion.actor == id, "sin diálogo con " + id)
	await create_timer(1.4).timeout
	await foto(id + "_dialogo")
	await continuar()
	verificar(j.ui.modo == "" and etapa == j.historia.etapa, "cambió la etapa después de hablar con " + id)


func probar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	j.prueba = true
	j.historia.jugar()
	j.poner_pausa(false)
	v = j.vecinos
	await vista(Vector3(46.5, 0, 60.8), v.KIOSCO + Vector3.UP * 1.44)
	await create_timer(1.4).timeout
	await foto("almacen")
	await dialogo("vec_kiosquera")
	v.entregar()
	verificar(v._foto, "Elvira no recibe el sobre")
	v.accion("vec_kiosquera")
	verificar(not v._foto, "no cuenta la historia del rollo")
	await continuar()
	await create_timer(.55).timeout
	await vista(Vector3(47.35, 0, 63.25), v.GATO + Vector3.UP * .26)
	usar("vec_gato")
	await create_timer(.6).timeout
	verificar(v._mimos > 0, "el gato no recibió caricias")
	await foto("gato")
	await vista(Vector3(50.63, 0, 83.5), v.REMIS + Vector3(.0, 1.22, .28))
	await create_timer(1.3).timeout
	await foto("motor")
	await dialogo("vec_mecanico")
	await create_timer(.55).timeout
	await vista(Vector3(.58, 0, -5.8), v.VENTANA + Vector3.UP * 1.46)
	verificar(not v._remisero.raiz.visible and not v._gato.visible, "vecinos activos lejos del pueblo")
	v._espera = 0.0
	await process_frame
	verificar(v._estado == "viene", "el pasajero no salió de la garita")
	# Simular todo el recorrido a pie, sin saltear las curvas ni el frenado.
	var espacio: PhysicsDirectSpaceState3D = j.gente.get_world_3d().direct_space_state
	var cuerpo := PhysicsShapeQueryParameters3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.radius = .2
	capsula.height = 1.5
	cuerpo.shape = capsula
	cuerpo.collision_mask = 1
	var libre := true
	for i in 1300:
		j.gente._mover(v._pasajero, .05)
		v._paso_pasajero(.05, j.nico.position)
		if libre:
			cuerpo.transform.origin = v._pasajero.raiz.global_position + Vector3.UP * .87
			var choque := espacio.intersect_shape(cuerpo, 1)
			if choque:
				libre = false
				verificar(
					false, "pasajero atraviesa %s en %s" % [choque[0].collider.get_path(), cuerpo.transform.origin]
				)
		if v._estado == "esperando":
			break
	verificar(v._estado == "esperando" and v._pasajero.raiz.position.distance_to(v.VENTANA) < .02, "no llegó al shop")
	await create_timer(.8).timeout
	await foto("pasajero")
	var punto: Vector3 = j.nico.position
	await vista(Vector3(.3, 0, -8.4), Vector3(2.87, 1.08, -4.5))
	await foto("bici")
	await vista(punto, v.VENTANA + Vector3.UP * 1.46)
	await dialogo("vec_cliente")
	v.accion("vec_cliente")
	await continuar()
	verificar(j.ui.modo == "dialogo", "no aclara a quién vio")
	await continuar()
	verificar(j.ui.modo == "", "diálogo de pasajero trabado")
	# A mitad de la vuelta puede atendernos sin volver a cruzar la estación.
	for i in 210:
		j.gente._mover(v._pasajero, .05)
		v._paso_pasajero(.05, j.nico.position)
	verificar(v._estado == "vuelve", "no emprende el regreso")
	var pasos: Array = v._pasajero.camino.duplicate()
	v.accion("vec_cliente")
	verificar(v._pasajero.camino.is_empty(), "no frena para hablar")
	await continuar()
	verificar(v._pasajero.camino == pasos, "perdió la ruta al hablar")
	for i in 1500:
		j.gente._mover(v._pasajero, .05)
		v._paso_pasajero(.05, j.nico.position)
		if v._estado == "fin":
			break
	verificar(not v._pasajero.raiz.visible and v._estado == "fin", "no volvió a la garita")
	await j.apagar_audio_de_prueba()
	for k in [&"tn_partida", &"tn_ritmo", &"tn_archivo_ajustes"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(get_meta(k)))
	print("VECINOS | fallos ", fallos)
	quit(int(fallos > 0))
