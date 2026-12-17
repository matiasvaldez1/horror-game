extends SceneTree
## Recorrido con render real y guardados aislados. Mide el peor intervalo, no el delta limitado del motor.
const Copy = preload("res://copy.gd")
var j
var inicio: int
var anterior: int
var tiempos := PackedFloat64Array()
var prefijo := "user://fluidez_%d" % OS.get_process_id()
var fallos := 0


func _initialize():
	if DisplayServer.get_name() == "headless":
		printerr("Se necesita una ventana con renderizado.")
		quit(1)
		return
	for k in ["tn_partida", "tn_archivo_ajustes", "tn_ritmo"]:
		set_meta(k, prefijo + k)
	var cfg := ConfigFile.new()
	var args := OS.get_cmdline_user_args()
	cfg.set_value("ajustes", "calidad", "Baja" if "--baja" in args else ("Media" if "--media" in args else "Alta"))
	cfg.save(get_meta("tn_archivo_ajustes"))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	if "--sin-presentar" in OS.get_cmdline_user_args():
		RenderingServer.render_loop_enabled = false
		process_frame.connect(func(): RenderingServer.force_draw(false))
	call_deferred("ejecutar")


func iniciar():
	tiempos.clear()
	inicio = Time.get_ticks_usec()
	anterior = inicio


func cuadro():
	await process_frame
	var ahora := Time.get_ticks_usec()
	tiempos.append((ahora - anterior) / 1000.)
	anterior = ahora
	if j and j.pausa:
		j.poner_pausa(false)


func informar(etapa: String):
	tiempos.sort()
	var lentos := tiempos.size() - tiempos.bsearch(50.)
	print(
		(
			"FLUIDEZ %s total=%.1f ms cuadros=%d p95=%.2f max=%.2f desde_50ms=%d"
			% [
				etapa,
				(anterior - inicio) / 1000.,
				tiempos.size(),
				tiempos[ceili(.95 * tiempos.size()) - 1],
				tiempos[-1],
				lentos
			]
		)
	)


func medir(etapa: String, accion: Callable, duracion: float):
	iniciar()
	accion.call()
	var cpu := (Time.get_ticks_usec() - inicio) / 1000.
	if cpu >= 1.:
		print("  llamada ", etapa, " %.2f ms" % cpu)
	while anterior - inicio < duracion * 1e6 or tiempos.size() < 20:
		await cuadro()
	informar(etapa)


func ejecutar():
	iniciar()
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	while not current_scene or not current_scene.has_method("abrir_carga") or current_scene.carga:
		await cuadro()
		if anterior - inicio > 120000000:
			printerr("No se llegó a la portada")
			quit(1)
			return
	j = current_scene
	informar("portada")
	print("GPU ", RenderingServer.get_video_adapter_name(), " · ", j.ajustes.valores.calidad)
	await medir("menu", func(): pass, 1.)
	iniciar()
	j.historia.elegir_modo(Copy.t("menu.inicio"))
	while j.carga:
		await cuadro()
	await cuadro()
	informar("empezar")
	if not j.desvio.activo:
		printerr("No comenzó la historia")
		quit(1)
		return
	# El precalentado nocturno debe terminar antes de revelar el prólogo.
	var mariana = j.gente._actores.mariana
	if mariana.raiz.visible or mariana.rebote.visible or j.clima._rayo.visible or not j.desvio.luz.sol.visible:
		printerr("Quedaron luces o personajes de la tormenta en la mañana")
		fallos += 1
	await medir("cinematica", j.desvio.seguir, 1.)
	if j.desvio.entrada:
		j.ui.saltar_plano.emit()
	if j.desvio.entrada or j.vista.get_camera_3d() != j.nico.cam:
		printerr("La cámara no volvió al jugador")
		fallos += 1
	await medir("exterior", func(): pass, 1.)
	var bici = j.paseo.bici
	for i in 2:
		j.nico.position = Vector3(4., .02, -6.)
		bici.position = Vector3(4.85, 0, -6.)
		bici.rotation.y = 0.
		for f in 10:
			await cuadro()
		await medir("subir_%d" % i, bici.subir, 1.2)
		if not bici.montado:
			printerr("No se pudo subir a la bici")
			fallos += 1
		await medir("faro_dia_%d" % i, bici.alternar_faro, .45)
		if not bici.luz.visible:
			fallos += 1
		await medir("apagar_dia_%d" % i, bici.alternar_faro, .35)
		if bici.luz.visible:
			fallos += 1
		await medir("bajar_%d" % i, bici.bajar, .4)
	j.nico.position = Vector3(-.16, .02, 3.72)
	j.nico.rotation.y = 0.
	j.nico.cam.rotation.x = -.36
	await medir("caja", func(): pass, 1.)
	for i in 2:
		await medir("mate_%d" % i, j.objetos.agarrar.bind(j.mate.mate), .6)
		if j.objetos.mano != j.mate.mate:
			fallos += 1
		await medir("soltar_%d" % i, j.objetos.soltar.bind(false), .4)

	j.nico.position = Vector3(-.16, .02, 3.72)
	await medir("noche", j.desvio.ir.bind("clio", "cliente", true), 1.)
	j.clima.azar.seed = 141106
	j.clima.rayos_automaticos = false
	j.clima.forzar("tormenta", 600.)
	j.clima.intensidad = 1.
	for i in 2:
		await medir("rayo_%d" % i, j.clima.relampago.bind(true), 2.)
	j.nico.position = Vector3(4., .02, -6.)
	bici.position = Vector3(4.85, 0, -6.)
	bici.rotation.y = 0.
	await medir("playa_noche", func(): pass, .5)
	await medir("subir_noche", bici.subir, 1.2)
	if not bici.montado or not bici.luz.visible:
		printerr("Falló la prueba del faro nocturno")
		fallos += 1
	bici.bajar()
	await j.apagar_audio_de_prueba()
	for k in ["tn_partida", "tn_archivo_ajustes", "tn_ritmo"]:
		for ext in ["", ".desvio", ".desvio.tmp"]:
			var ruta: String = get_meta(k) + ext
			if FileAccess.file_exists(ruta):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
	quit(int(fallos > 0))
