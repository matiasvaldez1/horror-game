extends SceneTree
## Mide cuánto cuestan las afueras: ms por cuadro (CPU de la ventana y GPU de la vista) y llamadas de
## dibujo de la vista de 576x324, sin vsync, desde el playón y desde afuera.
## Con ventana:
##   "./Jugar El Desvío.command" --windowed --always-on-top --audio-driver Dummy --script res://medicion/medir_afueras.gd
##   ... -- --sin-afueras     (el mundo de antes, para comparar)
const PUNTOS := [
	["playón → campo", Vector3(2, 0, -15), Vector3(10, 1.2, -50)],
	["playón → este", Vector3(14, 0, -8), Vector3(45, 1.0, 10)],
	["playón → shop", Vector3(3, 0, -14), Vector3(0, 1.4, 0)],
	["ruta → este", Vector3(30, 0, -21), Vector3(90, 1.5, -22)],
	["calle → pueblo", Vector3(50, 0, 40), Vector3(62, 1.5, 80)],
	["plaza", Vector3(55, 0, 62), Vector3(75, 1.5, 75)],
	["pueblo → estación", Vector3(50, 0, 96), Vector3(0, 3, -8)],
	["campo → molino", Vector3(70, 0, -40), Vector3(103, 4, -58)],
]
var j


func _initialize():
	set_meta(&"tn_archivo_ajustes", "user://medir_afueras_%d.cfg" % OS.get_process_id())
	call_deferred("medir")


func medir():
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await process_frame
	j = current_scene
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	while j.carga:
		await process_frame
	await create_timer(1.0).timeout
	j.poner_pausa(false)
	process_frame.connect(
		func():
			if j.pausa:
				j.poner_pausa(false)
	)
	j.clima.forzar("lluvia", 600)
	# Para aislar costos: sin el pasto o sin los procesos de las afueras.
	if j.afueras and "--sin-pasto" in OS.get_cmdline_user_args():
		for n in j.afueras.get_children():
			if n is MultiMeshInstance3D:
				n.visible = false
	if j.afueras and "--quieto" in OS.get_cmdline_user_args():
		j.afueras.set_process(false)
		j.afueras.set_physics_process(false)
	var rid: RID = j.vista.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	var sin: bool = "--sin-afueras" in OS.get_cmdline_user_args()
	print("MEDICIÓN ", ("sin afueras" if sin else "con afueras") + "  " + " ".join(OS.get_cmdline_user_args()))
	print("punto                  ms/cuadro   p95    GPU vista   llamadas   objetos   primitivas")
	for p in PUNTOS:
		if sin and not str(p[0]).begins_with("playón"):
			continue
		j.nico.position = p[1] + Vector3.UP * .002
		j.nico.velocity = Vector3.ZERO
		var rumbo: Vector3 = p[2] - (p[1] + Vector3.UP * 1.7)
		j.nico.rotation.y = atan2(-rumbo.x, -rumbo.z)
		j.nico.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
		for i in 90:
			await process_frame
		var tiempos: Array[float] = []
		var gpu := 0.0
		var llamadas := 0
		var objetos := 0
		var primitivas := 0
		var antes := Time.get_ticks_usec()
		for i in 400:
			await process_frame
			var ahora := Time.get_ticks_usec()
			tiempos.append((ahora - antes) / 1000.0)
			antes = ahora
			gpu += RenderingServer.viewport_get_measured_render_time_gpu(rid)
			llamadas = maxi(
				llamadas,
				j.vista.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
			)
			objetos = maxi(
				objetos,
				j.vista.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_OBJECTS_IN_FRAME)
			)
			primitivas = maxi(
				primitivas,
				j.vista.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
			)
		var suma := 0.0
		for t in tiempos:
			suma += t
		tiempos.sort()
		print(
			(
				"%-22s %7.2f   %6.2f   %7.2f      %5d     %5d     %7d"
				% [
					p[0],
					suma / tiempos.size(),
					tiempos[int(tiempos.size() * .95)],
					gpu / 400.0,
					llamadas,
					objetos,
					primitivas
				]
			)
		)
	print("memoria de texturas %.1f MB" % (Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0))
	await j.apagar_audio_de_prueba()
	quit()
