extends SceneTree
## Ensayo aislado. Se ejecuta con --script res://pruebas/prueba_dev.gd
var fallos := 0
var j
var d
var imagen := false
var juego := preload("res://turno.tscn")


func _initialize():
	set_meta(&"tn_partida", "user://qa_dev_%d.cfg" % OS.get_process_id())
	imagen = DisplayServer.get_name() != "headless"
	call_deferred("ejecutar")


func validar(b: bool, mensaje: String):
	if not b:
		fallos += 1
		printerr("FALLÓ ", mensaje)


func tecla(k):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	root.push_input(e, true)
	e.pressed = false
	root.push_input(e, true)


func captura(nombre: String):
	if not imagen:
		return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/turno_dev_" + nombre + ".png")


func boton(b: Button):
	var e := InputEventMouseButton.new()
	e.position = b.get_global_rect().get_center()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	root.push_input(e, true)
	e.pressed = false
	root.push_input(e, true)


func esperar_escena():
	await scene_changed
	j = current_scene
	d = j.dev
	await process_frame
	await physics_frame


func ejecutar():
	change_scene_to_packed(juego)
	await esperar_escena()
	tecla(KEY_F1)
	validar(paused and d.panel.visible, "F1 desde el título")
	if not paused:
		quit(1)
		return
	tecla(KEY_ESCAPE)
	validar(not paused and j.ui.modo == "inicio", "volver al título")
	j.historia.ritmo = ""
	j.ui.instantaneo = true
	j.historia.elegir_modo(preload("res://copy.gd").t("portada.explorar_estacion"))
	tecla(KEY_F1)
	var tiempo: float = j.historia.reloj
	await process_frame
	await process_frame
	validar(j.historia.reloj == tiempo, "pausar reloj")
	boton(d.velocidades[2])
	validar(Engine.time_scale == 2, "velocidad")
	boton(d.velocidades[1])
	boton(d.ver)
	validar(d.visor.visible, "visor")
	tecla(KEY_F1)
	await j.apagar_audio_de_prueba()
	print("DEV | fallos ", fallos)
	quit(int(fallos > 0))
