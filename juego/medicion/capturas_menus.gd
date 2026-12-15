extends SceneTree
## Revisión visual de menús. Desde la raíz, con Godot y sin usar la partida real:
## "./Jugar Turno Noche.command" --windowed --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --script res://medicion/capturas_menus.gd
## Cambiar el destino con -- --salida /tmp/menus-ancho
const Copy = preload("res://copy.gd")
var salida := "/tmp/bmenus"
var fallos := 0
var fotos := 0
var j


func _initialize():
	if DisplayServer.get_name() == "headless":
		printerr("Las capturas requieren un dispositivo gráfico")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	var i := args.find("--salida")
	if i >= 0 and i + 1 < args.size():
		salida = args[i + 1]
	if DirAccess.make_dir_recursive_absolute(salida) != OK:
		printerr("No pude crear ", salida)
		quit(1)
		return
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		var ruta := "user://capturas_menus_%d_%s.tmp" % [OS.get_process_id(), clave]
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
		set_meta(clave, ruta)
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle)


func foto(nombre: String):
	# La ventana puede quedar tapada por el editor. Actualizar el SubViewport y luego la composición.
	for i in 3:
		await process_frame
		RenderingServer.force_draw(false)
	var imagen := root.get_texture().get_image()
	if imagen == null or imagen.is_empty():
		verificar(false, "sin imagen de " + nombre)
		return
	var ruta := salida.path_join(nombre + ".png")
	verificar(imagen.save_png(ruta) == OK, "escribir " + ruta)
	print("  ", imagen.get_size(), "  ", ruta)
	fotos += 1


func ejecutar():
	# Si un cambio de API corta la corrutina, evitar una ventana abierta indefinidamente.
	create_timer(45.0).timeout.connect(func(): terminar(1))
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await create_timer(3.0).timeout
	j = current_scene
	var ui = j.ui
	var h = j.hud
	var a = j.ajustes
	verificar(ui.modo == "inicio" and not ui.reanudable, "portada sin partida")
	await foto("01_portada")
	ui.retomar = Copy.t("portada.retomar", {"hora": "03:12"})
	ui.portada(true)
	verificar(ui.opciones.has(ui.retomar), "opción de retomar")
	ui.apuntar(ui.opciones.find(ui.retomar))
	await foto("02_retomar")
	ui.creditos()
	verificar(ui.ficha == "creditos", "créditos")
	await foto("03_creditos")
	ui.licencias()
	verificar(ui.ficha == "licencias", "licencias")
	await foto("04_licencias")
	ui.calibrar()
	verificar(ui.ficha == "brillo", "calibración")
	await foto("05_calibrar")
	ui.volver_portada()
	a.abrir()
	for ficha in a.FICHAS:
		a.mostrar_ficha(ficha)
		verificar(a.ficha == ficha and a.visible, "ficha de " + ficha)
		await foto("06_ajustes_" + ficha)
	a.mostrar_ficha("controles")
	a.abrir_teclas()
	verificar(a.panel_teclas.is_visible_in_tree(), "editor de teclas")
	await foto("07_teclas")
	a.cerrar_teclas()
	a.cerrar()
	j.historia.jugar()
	j.poner_pausa(false)
	await create_timer(1.3).timeout
	j.poner_pausa(true)
	verificar(h.menu.is_visible_in_tree(), "menú de pausa")
	await foto("08_pausa")
	h.boton_creditos.pressed.emit()
	verificar(is_instance_valid(h.creditos_pausa) and h.creditos_pausa.is_visible_in_tree(), "créditos desde la pausa")
	await foto("09_creditos_pausa")
	h.cerrar_creditos()
	h.boton_ajustes.pressed.emit()
	verificar(a.visible and not h.menu.visible, "ajustes desde la pausa")
	await foto("10_ajustes_pausa")
	a.cerrar()
	h.confirmar(func(): verificar(false, "confirmación accidental"))
	verificar(h.confirma.is_visible_in_tree(), "confirmar salida")
	await foto("11_confirmar")
	h.responder_confirma(false)
	verificar(j.pausa and h.menu.visible and not h.confirma.visible, "cancelar conserva la pausa")
	j.poner_pausa(false)
	await j.apagar_audio_de_prueba()
	terminar()


func terminar(expirado := 0):
	verificar(expirado == 0, "tiempo agotado")
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(get_meta(clave)))
	print("MENÚS | capturas ", fotos, " · fallos ", fallos)
	quit(int(fallos > 0))
