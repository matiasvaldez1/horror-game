extends SceneTree
## Comparar la tormenta desde la caja con y sin luz direccional. Ejecutar con ventana,
## --audio-driver Dummy --script res://medicion/medir_tormenta.gd
## -- --comparar para incluir el rayo anterior (cuatro cascadas) en la misma sesión.
var j
var muestras := 90
var cuadros_render := 0


func _initialize():
	if DisplayServer.get_name() == "headless":
		printerr("La medición necesita una GPU.")
		quit(1)
		return
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://tormenta_%s_%s.cfg" % [OS.get_process_id(), k])
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	RenderingServer.render_loop_enabled = false
	RenderingServer.frame_post_draw.connect(func(): cuadros_render += 1)
	process_frame.connect(func(): RenderingServer.force_draw(false))
	call_deferred("ejecutar")


func medir(nombre: String):
	for i in 15:
		await process_frame
	var tiempos := PackedFloat64Array()
	var llamadas := 0.
	var inicio := cuadros_render
	var ultimo := Time.get_ticks_usec()
	for i in muestras:
		await process_frame
		var ahora := Time.get_ticks_usec()
		tiempos.append((ahora - ultimo) * .001)
		ultimo = ahora
		llamadas += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	assert(cuadros_render - inicio == muestras)
	tiempos.sort()
	print(
		(
			"%s | %d cuadros, p50 %.2f p95 %.2f peor %.2f ms, %.1f llamadas"
			% [
				nombre,
				cuadros_render - inicio,
				tiempos[muestras / 2],
				tiempos[int(muestras * .95)],
				tiempos[-1],
				llamadas / muestras
			]
		)
	)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	j = current_scene
	while j.carga or not j.ui.is_inside_tree():
		await process_frame
	j.ajustes.calidad("Alta")
	j.historia.jugar()
	j.prueba = true
	j.poner_pausa(false)
	j.nico.position = Vector3(-.2, 0, 4.2)
	j.nico.cam.position = Vector3.UP * 1.7
	j.nico.cam.look_at(Vector3(0, 1, -4))
	j.clima.set_process(false)
	j.clima.intensidad = 1.
	j.clima._calentar = 0
	j.clima._pintar()
	for i in 60:
		await process_frame
	var luz: DirectionalLight3D = j.clima._rayo
	luz.rotation = Vector3(-.85, .55, 0.)
	print(RenderingServer.get_video_adapter_name(), " · ", j.clima._copas.size(), " copas")
	await medir("tormenta")
	j.clima.destello = 1.
	j.clima._pintar()
	await medir("destello")
	if "--comparar" in OS.get_cmdline_user_args():
		luz.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
		luz.directional_shadow_max_distance = 45.
		await medir("4 cascadas 45 m")
		luz.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		luz.directional_shadow_max_distance = 26.
		await medir("1 cascada 26 m")
		luz.shadow_enabled = false
		await medir("sin sombra")
	await j.apagar_audio_de_prueba()
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		if FileAccess.file_exists(get_meta(k)):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(get_meta(k)))
	quit()
