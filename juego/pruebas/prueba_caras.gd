extends SceneTree
## Primeros planos de los personajes que tienen cara de foto, para revisarlas.
## Con ventana guarda /tmp/turno_cara_<id>.png. Sin ventana solo verifica que carguen.
var fallos := 0


func _initialize():
	call_deferred("ejecutar")


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	var j = current_scene
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await create_timer(1.0).timeout
	j.hud.visible = false
	var g = j.gente
	# Todos los que tienen cara de foto, sean quienes sean en la campaña.
	var con_cara: Array = g._actores.keys().filter(func(k): return FileAccess.file_exists("res://caras/" + k + ".png"))
	if con_cara.is_empty():
		fallos += 1
		printerr("FALLÓ  ningún personaje tiene cara de foto")
	for id in con_cara:
		var foto := FileAccess.file_exists("res://caras/" + id + ".png")
		var cara = g._actores[id].cabeza.get_node_or_null("Cara")
		if foto and cara == null:
			fallos += 1
			printerr("FALLÓ  falta la máscara de ", id)
		for k in con_cara:
			g.ocultar(k)
		g.ubicar(id, Vector3(1.0, 0, -1.2), -.21)
		j.nico.position = Vector3(.82, .02, -.35)
		g.mirar(id, j.nico.cam)
		await create_timer(1.2).timeout
		var hacia: Vector3 = g.cabeza_global(id) - j.nico.cam.global_position
		j.nico.rotation.y = atan2(-hacia.x, -hacia.z)
		j.nico.cam.rotation = Vector3(atan2(hacia.y, Vector2(hacia.x, hacia.z).length()), 0, 0)
		j.nico.cam.fov = 30
		await process_frame
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("/tmp/turno_cara_" + id + ".png")
		print(id, "  foto ", "sí" if foto else "no")
	print("CARAS | fallos ", fallos)
	await j.apagar_audio_de_prueba()
	await create_timer(.2).timeout
	quit(0 if fallos == 0 else 1)
