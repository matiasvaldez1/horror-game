extends SceneTree
## Medición del arranque de equipo.gd: cuánto suma a la carga la prueba del equipo y qué decide.
## Con ventana, a la vista y sin taparla:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --script res://medicion/medir_equipo.gd
## Opciones (después de --): --placa "Intel(R) UHD Graphics 620"  simula otra placa (cambia por dónde arranca)
##   --holgura 4  milisegundos que tiene que cumplir un perfil (12 de fábrica): con un número chico este
##     equipo se porta como uno lento y la medición baja de perfil en perfil
##   --vsync-forzado  mide con el cuadro clavado en 60 por segundo, como con un controlador que fuerza la
##     sincronización vertical: la medición da 16,7 ms con cualquier perfil y tiene que contar como que pasa
## Carga la estación cuatro veces con un ajustes.cfg propio: sin medir, midiendo (instalación nueva), otra
## vez con lo medido guardado (no tiene que medir) y sin medir de nuevo, para ver cuánto se mueve la carga
## sola. Después aprieta «Detectar» con Ajustes abierto. Sale con código 1 si la medición pasa de TOPE_S
## o si algo no queda como estaba.
const TOPE_S := 2.0

var j
var fallos := 0
var _ajustes := "user://medir_equipo_%d.cfg" % OS.get_process_id()
var _simulado := {}


func _initialize():
	set_meta(&"tn_archivo_ajustes", _ajustes)
	set_meta(&"tn_partida", _ajustes + ".partida")
	set_meta(&"tn_ritmo", _ajustes + ".ritmo")
	var args := OS.get_cmdline_user_args()
	var i := args.find("--placa")
	if i >= 0 and i + 1 < args.size():
		_simulado = {"placa": args[i + 1], "fabricante": ""}
	if "--vsync-forzado" in args:
		_simulado["vsync_forzado"] = true
	i = args.find("--holgura")
	if i >= 0 and i + 1 < args.size():
		_simulado["holgura"] = float(args[i + 1])
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle)


## Carga la estación y devuelve los milisegundos hasta que se va la pantalla de carga.
func cargar(medir: bool) -> float:
	set_meta(&"tn_equipo", _simulado.merged({"medir": medir}))
	if j:
		await j.apagar_audio_de_prueba()
	var t0 := Time.get_ticks_usec()
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	j = current_scene
	return (Time.get_ticks_usec() - t0) / 1000.0


func informe(e) -> String:
	var ms := PackedStringArray()
	for nombre in e.datos.get("ms", {}):
		ms.append("%s %.2f" % [nombre, e.datos.ms[nombre]])
	return (
		"perfil %s · tope %d · medido [%s] · %.2f s"
		% [e.datos.perfil, e.datos.fps, ", ".join(ms), e.datos.get("segundos", 0.0)]
	)


func ejecutar():
	if DisplayServer.get_name() == "headless":
		printerr("medir_equipo necesita ventana")
		quit(1)
		return
	var forzado: bool = _simulado.get("vsync_forzado", false)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var sin := await cargar(false)
	var e = j.ajustes.equipo
	print(
		(
			"  equipo: %s · %s · %d núcleos · %d MB"
			% [e.datos.placa, e.datos.procesador, e.datos.nucleos, e.datos.memoria_mb]
		)
	)
	print(
		"  por el nombre: clase %s · perfil %s · tope %s" % [e.clase(e.datos), e.por_nombre(e.datos), e.tope(e.datos)]
	)
	print("  carga sin medir        %7.0f ms" % sin)
	verificar(not e.medido(), "sin medir no queda nada medido")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(_ajustes))
	var con := await cargar(true)
	e = j.ajustes.equipo
	var medicion: float = e.datos.get("segundos", 0.0)
	print("  carga midiendo         %7.0f ms · %s" % [con, informe(e)])
	verificar(e.medido(), "la instalación nueva queda medida")
	verificar(medicion <= TOPE_S, "la medición tarda %.2f s (tope %.1f)" % [medicion, TOPE_S])
	verificar(
		j.ajustes.valores.automatica and j.ajustes.valores.calidad == e.PERFILES[e.datos.perfil].calidad, "calidad"
	)
	verificar(j.vista.render_target_update_mode == SubViewport.UPDATE_ALWAYS, "la vista del juego vuelve a dibujar")
	verificar(e._banco == null and e.find_children("*", "SubViewport", true, false).is_empty(), "no queda el banco")
	verificar(DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_DISABLED, "el vsync queda como estaba")
	if forzado:
		print("  cuadro clavado en %.2f ms" % e._periodo)
		verificar(e._periodo > 0.0 and e.datos.perfil == e.por_nombre(e.datos), "clavado al refresco cuenta como pasar")
	verificar(Engine.max_fps == 0, "el tope de cuadros queda como estaba")
	var esperada := Vector2i((e.RESOLUCION * e.fraccion()).round())
	verificar(j.vista.size == esperada, "la vista queda con el perfil elegido: %s" % j.vista.size)
	var cfg := ConfigFile.new()
	verificar(cfg.load(_ajustes) == OK and cfg.has_section_key("equipo", "ms"), "lo medido se guarda")
	var guardada := await cargar(true)
	e = j.ajustes.equipo
	print("  carga con lo guardado  %7.0f ms · %s" % [guardada, informe(e)])
	verificar(
		e.medido() and is_equal_approx(e.datos.get("segundos", 0.0), medicion), "con lo guardado no vuelve a medir"
	)
	var otra := await cargar(false)
	print("  carga sin medir (bis)  %7.0f ms" % otra)
	print(
		(
			"  la medición suma %.2f s (la carga sola se mueve %.2f s entre corridas)"
			% [medicion, absf(otra - guardada) / 1000.0]
		)
	)
	# Detectar con Ajustes abierto: la vista del juego queda quieta y vuelve.
	e = j.ajustes.equipo
	j.ajustes.abrir()
	j.ajustes.mostrar_ficha("equipo")
	await process_frame
	var camara: Camera3D = j.vista.get_camera_3d()
	var t0 := Time.get_ticks_usec()
	set_meta(&"tn_equipo", _simulado.merged({"medir": true}))
	e._simulado = get_meta(&"tn_equipo")
	await e.detectar()
	var detectar := (Time.get_ticks_usec() - t0) / 1e6
	print("  Detectar               %7.0f ms · %s" % [detectar * 1000.0, informe(e)])
	verificar(detectar <= TOPE_S + .3, "Detectar tarda %.2f s" % detectar)
	verificar(e.medido() and not e.midiendo and not e.boton_detectar.disabled, "Detectar termina")
	verificar(j.vista.get_camera_3d() == camara, "la cámara del juego no se tocó")
	verificar(j.vista.render_target_update_mode == SubViewport.UPDATE_ALWAYS, "la vista vuelve a dibujar")
	print("  resumen en pantalla:\n    " + e.resumen.text.replace("\n", "\n    "))
	if "--foto" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(
			OS.get_cmdline_user_args()[OS.get_cmdline_user_args().find("--foto") + 1]
		)
	j.ajustes.cerrar()
	await j.apagar_audio_de_prueba()
	for sufijo in ["", ".partida", ".ritmo"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_ajustes + sufijo))
	print("MEDICION %s · fallos %d" % ["OK" if fallos == 0 else "CON FALLOS", fallos])
	quit(1 if fallos else 0)
