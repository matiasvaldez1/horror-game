extends SceneTree
## Base de QA del menú: aísla ajustes, partida y ritmo.
var j
var pid := OS.get_process_id()
var ajustes_archivo := "user://tmp_qa_menu_aj_%d.cfg" % pid


func _initialize():
	set_meta(&"tn_archivo_ajustes", ajustes_archivo)
	call_deferred("_correr")


func _correr():
	await escena()
	await ejecutar()
	limpiar_archivos()
	quit(0)


func limpiar_archivos():
	for f in [ajustes_archivo, "user://tmp_qa_menu_%d.cfg" % pid, "user://tmp_qa_menu_ritmo_%d.csv" % pid]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))


func ejecutar():
	pass


func escena():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	aislar()


func aislar():
	j.historia.partida = "user://tmp_qa_menu_%d.cfg" % pid
	j.historia.ritmo = "user://tmp_qa_menu_ritmo_%d.csv" % pid


func tecla(k: int, presionar := true, eco := false):
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = presionar
	e.echo = eco
	j._input(e)


func toque(k: int):
	tecla(k, true)
	tecla(k, false)


## Por el árbol real (GUI incluida), como prueba_ajustes.
func tecla_real(k: int, presionar := true):
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = presionar
	root.push_input(e, true)


func toque_real(k: int):
	tecla_real(k, true)
	tecla_real(k, false)


func boton_mouse(b: int, presionar: bool, pos := Vector2(576, 324)):
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = presionar
	e.position = pos
	j._input(e)


func clic_real(control: Control, fraccion := .5):
	var evento := InputEventMouseButton.new()
	evento.position = control.global_position + control.size * Vector2(fraccion, .5)
	var mover := InputEventMouseMotion.new()
	mover.position = evento.position
	root.push_input(mover, true)
	evento.button_index = MOUSE_BUTTON_LEFT
	evento.pressed = true
	root.push_input(evento, true)
	evento.pressed = false
	root.push_input(evento, true)


func mouse_mover(d: Vector2):
	var e := InputEventMouseMotion.new()
	e.relative = d
	e.screen_relative = d
	j._input(e)


func frames(n: int):
	for i in n:
		await physics_frame
		await process_frame


func foco_fuera():
	j._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)


func estado(etiqueta: String):
	var f = root.gui_get_focus_owner()
	print("QA[", etiqueta, "] modo=", j.ui.modo, " pausa=", j.pausa, " menu=", j.hud.menu.visible, " confirma=", j.hud.confirma.visible,
		" ajustes=", j.ajustes.visible, " lectura=", j.lectura, " ui.vis=", j.ui.visible, " hud.vis=", j.hud.visible,
		" etapa=", j.historia.etapa, " activo=", j.historia.activo, " mouse=", Input.mouse_mode, " foco=", (f.name + ":" + (f.text if f is Button else "") if f else "null"),
		" sel=", j.ui.seleccion, " ops=", j.ui.opciones)


func opcion(txt: String) -> int:
	return j.ui.opciones.find(txt)
