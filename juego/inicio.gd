extends Node
## El nodo inicial sólo necesita la tipografía y el texto. La ventana puede responder
## mientras Godot lee los scripts y recursos de la estación en segundo plano.
const Copy = preload("res://copy.gd")
const TURNO = "res://turno.tscn"


func _ready() -> void:
	if DisplayServer.get_name() == "headless" or (OS.is_debug_build() and "--prueba" in OS.get_cmdline_user_args()):
		get_tree().change_scene_to_file.call_deferred(TURNO)
		return
	if "--rendimiento" in OS.get_cmdline_user_args():
		get_tree().root.add_child.call_deferred(preload("res://diagnostico.gd").new())
	get_window().title = Copy.t("portada.ventana")
	var carga := preload("res://carga.gd").new()
	add_child(carga)
	# La lectura arranca antes del primer cuadro y la espera no dibuja más de lo que se ve: sin vsync que
	# los frene, miles de cuadros de una línea quieta le sacaban casi medio segundo al hilo que lee.
	var estado := ResourceLoader.load_threaded_request(TURNO, "PackedScene")
	var tope := Engine.max_fps
	Engine.max_fps = 60
	await carga.tramo(Copy.t("carga.estacion"), .01)
	if estado == OK:
		var progreso := []
		while ResourceLoader.load_threaded_get_status(TURNO, progreso) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			carga.avance(.01 + .05 * float(progreso[0]))
			await get_tree().process_frame
		Engine.max_fps = tope
		var escena := ResourceLoader.load_threaded_get(TURNO) as PackedScene
		if escena:
			estado = get_tree().change_scene_to_packed(escena)
			if estado == OK:
				return
	# No esconder un paquete incompleto tras una barra detenida.
	push_error("No se pudo abrir " + TURNO)
	carga.fallo()
