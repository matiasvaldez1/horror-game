extends SceneTree
## La portada en movimiento: un cuadro cada medio segundo de toda la vuelta de planos, con el menú
## encima, tal como la ve quien arranca el juego. Con ventana:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy
##     --fixed-fps 30 --script res://medicion/capturas_portada.gd -- --salida <carpeta> [--sin-presentar]
##     [--segundos 100] [--cada .5]
## Guarda <salida>/p_<segundo>.png y escribe en el registro PLANO|<segundo>|<id>|<t>.

var j
var salida := "/tmp/portada"
var _vista := Vector2i.ZERO


func _initialize():
	salida = _arg("--salida", salida)
	DirAccess.make_dir_recursive_absolute(salida)
	if "--sin-presentar" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		RenderingServer.render_loop_enabled = false
		process_frame.connect(func(): RenderingServer.force_draw(false))
	set_meta(&"tn_archivo_ajustes", "user://capturas_portada_%d.cfg" % OS.get_process_id())
	call_deferred("ejecutar")


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	j = current_scene
	var total := float(_arg("--segundos", "100"))
	var cada := float(_arg("--cada", ".5"))
	var reloj := 0.0
	var proxima := 0.0
	# --planos: cada plano quieto al principio, al medio y al final, sin el menú ni el negro de los cortes.
	if "--planos" in OS.get_cmdline_user_args():
		while j.carga != null or not j.titulo.activo:
			await process_frame
		var tit = j.titulo
		j.ui.base.modulate.a = 0.0
		for i in tit.PLANOS.size():
			tit.indice = i - 1
			tit._siguiente()
			for u in [.05, .5, .95]:
				tit.t = u * tit.PLANOS[i].dur
				for k in 4:
					tit._process(0.0)
					tit.negro.albedo_color.a = 0.0
					j.ui.base.modulate.a = 0.0
					await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(
					salida.path_join("%d_%s_%02d.png" % [i, tit.PLANOS[i].id, int(u * 100)])
				)
		quit()
		return
	# --tirones: sin capturas, a tiempo real; anota cada cuadro de más de 25 ms con su plano.
	if "--tirones" in OS.get_cmdline_user_args():
		var antes := Time.get_ticks_usec()
		var luces := {}
		node_added.connect(_nuevo)
		while reloj < total:
			await process_frame
			var ahora := Time.get_ticks_usec()
			var ms := (ahora - antes) / 1000.0
			antes = ahora
			reloj += ms / 1000.0
			var tit = j.titulo
			var ahora_luces := {}
			for l in root.find_children("*", "Light3D", true, false):
				if l.is_visible_in_tree() and l.light_energy > 0.0:
					ahora_luces[l.get_path()] = true
			for k in ahora_luces:
				if not luces.has(k):
					print("LUZ+|%.2f|%s" % [reloj, k])
			for k in luces:
				if not ahora_luces.has(k):
					print("LUZ-|%.2f|%s" % [reloj, k])
			luces = ahora_luces
			if j.vista.size != _vista:
				print("VISTA|%.2f|%s" % [reloj, str(j.vista.size)])
				_vista = j.vista.size
			if ms > 25.0 and j.carga == null:
				var id: String = tit.PLANOS[tit.indice].id if tit.activo and tit.indice >= 0 else "-"
				print(
					(
						"TIRON|%.2f|%s|%.2f|%.1f|proceso %.1f|fisica %.1f|objetos %d"
						% [
							reloj,
							id,
							tit.t,
							ms,
							Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
							Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
							Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
						]
					)
				)
		quit()
		return
	while reloj < total:
		await process_frame
		reloj += 1.0 / 30.0
		if reloj >= proxima:
			proxima += cada
			await RenderingServer.frame_post_draw
			var img: Image = root.get_texture().get_image()
			img.resize(576, 324, Image.INTERPOLATE_BILINEAR)
			var nombre := "p_%06.1f" % reloj
			img.save_png(salida.path_join(nombre + ".png"))
			var tit = j.titulo
			var id: String = tit.PLANOS[tit.indice].id if tit.activo and tit.indice >= 0 else "-"
			print("PLANO|%.1f|%s|%.2f|carga=%s|modo=%s" % [reloj, id, tit.t, str(j.carga != null), j.ui.modo])
	quit()


func _nuevo(n: Node) -> void:
	if j.carga == null and n is VisualInstance3D:
		print("NUEVO|%s" % n.get_path())


func _arg(nombre: String, defecto: String) -> String:
	var args := OS.get_cmdline_user_args()
	var i := args.find(nombre)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else defecto
