extends SceneTree
## Capturas de revisión de la portada, la presentación, la pausa, Ajustes y las pantallas de carga y de aviso,
## en tres proporciones (16:9, 16:10 y 21:9). Desde la raíz, con ventana y sin usar la partida real:
## "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --script res://medicion/capturas_menu30.gd -- --salida capturas/3.0/menu/despues
const Copy = preload("res://copy.gd")
## Relato de relleno: los textos de la campaña los trae cada paquete.
const RELATO := "Llegué con la última luz. El surtidor ya estaba prendido.\n\nSergio me dio las llaves sin mirarme las manos.\n\nAhora no."
const PROPORCIONES := {"16x9": Vector2i(1152, 648), "16x10": Vector2i(1152, 720), "21x9": Vector2i(1512, 648)}
var salida := "/tmp/menu30"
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
		if salida.is_relative_path():
			salida = ProjectSettings.globalize_path("res://").path_join("..").path_join(salida).simplify_path()
	if DirAccess.make_dir_recursive_absolute(salida) != OK:
		printerr("No pude crear ", salida)
		quit(1)
		return
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		var ruta := "user://capturas_menu30_%d_%s.tmp" % [OS.get_process_id(), clave]
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
		set_meta(clave, ruta)
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle)


func esperar(segundos: float):
	await create_timer(segundos).timeout


func foto(nombre: String):
	for prop in PROPORCIONES:
		root.size = PROPORCIONES[prop]
		for k in 6:
			await process_frame
		RenderingServer.force_draw(false)
		await process_frame
		var cuadro := root.get_texture().get_image()
		if cuadro == null or cuadro.is_empty():
			verificar(false, "sin imagen de " + nombre)
			continue
		# El proyecto estira con aspect = keep: la imagen de 16:9 queda centrada y el resto de la ventana,
		# negro. La textura de la raíz trae sólo el cuadro; las bandas se arman acá.
		var ventana: Vector2i = PROPORCIONES[prop]
		var escala := minf(ventana.x / 1152.0, ventana.y / 648.0)
		var dentro := Vector2i(roundi(1152 * escala), roundi(648 * escala))
		if cuadro.get_size() != dentro:
			cuadro.resize(dentro.x, dentro.y, Image.INTERPOLATE_BILINEAR)
		var imagen := Image.create(ventana.x, ventana.y, false, cuadro.get_format())
		imagen.fill(Color.BLACK)
		imagen.blit_rect(cuadro, Rect2i(Vector2i.ZERO, dentro), (ventana - dentro) / 2)
		var ruta := salida.path_join("%s_%s.png" % [nombre, prop])
		verificar(imagen.save_png(ruta) == OK, "escribir " + ruta)
		fotos += 1
	root.size = PROPORCIONES["16x9"]
	await process_frame


func ejecutar():
	create_timer(200.0).timeout.connect(func(): terminar(1))
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await esperar(3.0)
	j = current_scene
	var ui = j.ui
	var h = j.hud
	var a = j.ajustes
	verificar(ui.modo == "inicio", "portada sin partida")
	# Con ventana la portada arma sus tres voces: la entrada, el toque y la llave.
	verificar(j.titulo.sintonia != null and j.titulo.sintonia.stream == j.sonido._clip("portada_entrada"), "entrada")
	verificar(j.titulo._perilla.stream == j.sonido._clip("menu_mover"), "toque de menú")
	verificar(j.titulo._aceptar_fx.stream == j.sonido._clip("menu_elegir"), "llave de menú")
	await foto("01_portada")
	# Un rato después: la portada respira (el plano cambia, el menú se queda).
	await esperar(4.0)
	await foto("02_portada_luego")
	# Con la letra más grande de Ajustes nada se pisa.
	a.cambiar("letra", "Muy grande")
	ui.portada()
	await esperar(.3)
	await foto("19_portada_letra_grande")
	ui.relato(Copy.t("dia.martes"), RELATO)
	ui._cerrar_relato()
	await esperar(.3)
	await foto("20_presentacion_letra_grande")
	a.cambiar("letra", "Normal")
	ui.portada()
	ui.creditos()
	await esperar(.6)
	await foto("03_creditos")
	ui.licencias()
	await esperar(.4)
	await foto("17_licencias")
	ui.calibrar()
	await esperar(.6)
	await foto("04_aviso")
	ui.volver_portada()
	a.abrir()
	for ficha in a.FICHAS:
		a.mostrar_ficha(ficha)
		await esperar(.2)
		await foto("05_ajustes_" + ficha)
	a.abrir_teclas()
	await foto("18_ajustes_teclas")
	a.cerrar_teclas()
	a.cerrar()
	h.confirmar(func(): verificar(false, "confirmación accidental"))
	await foto("06_confirmar_salir")
	h.responder_confirma(false)
	# La carga, tal como se ve al entrar a una partida.
	var carga = preload("res://carga.gd").new()
	root.add_child(carga)
	await carga.tramo(Copy.t("carga.pueblo"), .43)
	await foto("07_carga")
	carga.queue_free()
	# La presentación del episodio: la placa y después el relato de Nico, entero.
	ui.relato(Copy.t("dia.martes"), RELATO)
	await esperar(2.0)
	await foto("08_presentacion_entrando")
	ui._cerrar_relato()
	await esperar(.8)
	await foto("09_presentacion")
	# Un cartel de hora y la pantalla de cierre de un final.
	ui.corte("00:13", RELATO)
	await esperar(1.0)
	await foto("12_cartel_hora")
	ui.final(Copy.t("dia.sabado"), RELATO, [Copy.t("final.volver_titulo"), Copy.t("final.salir")])
	await esperar(.4)
	await foto("13_final")
	ui.limpiar()
	j.historia.jugar()
	j.poner_pausa(false)
	await esperar(1.3)
	j.poner_pausa(true)
	verificar(h.menu.is_visible_in_tree(), "menú de pausa")
	await esperar(.4)
	await foto("10_pausa")
	h.boton_ajustes.pressed.emit()
	await foto("11_ajustes_pausa")
	a.cerrar()
	h.boton_ayuda.pressed.emit()
	await foto("14_pausa_controles")
	h.cerrar_creditos()
	h.boton_opciones.pressed.emit()
	await foto("15_pausa_opciones")
	h.boton_creditos.pressed.emit()
	await foto("16_pausa_creditos")
	h.cerrar_creditos()
	j.poner_pausa(false)
	await j.apagar_audio_de_prueba()
	terminar()


func terminar(expirado := 0):
	verificar(expirado == 0, "tiempo agotado")
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(get_meta(clave)))
	print("MENÚ 3.0 | capturas ", fotos, " · fallos ", fallos)
	quit(int(fallos > 0))
