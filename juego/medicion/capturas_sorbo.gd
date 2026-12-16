extends SceneTree
## Tira del sorbo de mate: doce cuadros de un sorbo del medio, doce del último, con su tirón, y doce
## de un sorbo soltado a mitad de la subida (el mate cae desde donde se veía, sin saltar).
## Con ventana: --windowed --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --script res://medicion/capturas_sorbo.gd -- --salida <carpeta>
## La lámina la arma herramientas/tira_sorbo.py.
var j
var o
var m
var salida := "/tmp/tn_sorbo"


func _initialize():
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--salida" and i + 1 < args.size():
			salida = args[i + 1]
	DirAccess.make_dir_recursive_absolute(salida)
	call_deferred("ejecutar")


func tecla(k: Key):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j._input(e)


func cuadro(nombre: String):
	await RenderingServer.frame_post_draw
	var img: Image = j.vista.get_texture().get_image()
	var ruta := salida.path_join(nombre + ".png")
	img.save_png(ruta)
	print("  captura ", ruta, "  fase ", o.fase, "  sorbo %.2f" % o.sorbo, "  agua %.4f" % m._agua_y)


## Doce cuadros repartidos a lo largo de un sorbo entero, desde la R hasta que vuelve a la mano.
func tira(prefijo: String, total: float):
	tecla(KEY_R)
	var paso := maxi(1, roundi(total * 30.0 / 11.0))
	for i in 12:
		await cuadro("%s_%02d" % [prefijo, i])
		if i < 11:
			for k in paso:
				await process_frame
	while o.sorbiendo():
		await process_frame


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await process_frame
	j = current_scene
	o = j.objetos
	m = j.mate
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	while j.carga:
		await process_frame
	await create_timer(2.2).timeout
	# Sin el paso de Nico la ventana sin foco no pausa; el resto anda igual.
	j.prueba = true
	j.poner_pausa(false)
	j.hud.prompt.hide()
	j.hud.texto.hide()
	var n = j.nico
	n.position = Vector3(.37, .02, 3.25)
	n.velocity = Vector3.ZERO
	n.rotation.y = 0.0
	n.cam.rotation = Vector3(-.12, 0, 0)
	o.agarrar(m.mate)
	m.termo_temp = 82.0
	m._cebar("termo")
	m.sorbos = 4
	m.sorbos_cebada = 4
	m._mostrar()
	for i in 60:
		await process_frame
	await cuadro("00_en_la_mano")
	var sorbo: float = .4 + (j.sonido._clip("mate_sorbo%d" % m._sorbo_n).get_length() - .2) + .36
	await tira("sorbo", sorbo)
	m.sorbos = 1
	for i in 60:
		await process_frame
	var ultimo: float = .4 + (j.sonido._clip("mate_vacio").get_length() - .2) + .36
	await tira("ultimo", ultimo)
	for i in 10:
		await process_frame
	await cuadro("99_vuelta")
	# Soltado a mitad de camino: cuadro a cuadro alrededor de la Q.
	m._cebar("termo")
	m.sorbos = 3
	m._mostrar()
	for i in 30:
		await process_frame
	tecla(KEY_R)
	for k in 6:
		await cuadro("suelta_%02d" % k)
		await process_frame
	# Antes de que la bombilla toque los labios: no se tomó.
	print("  suelta en sorbo %.2f, fase %s, sorbos %d" % [o.sorbo, o.fase, m.sorbos])
	o.soltar()
	for k in range(6, 12):
		await cuadro("suelta_%02d" % k)
		await process_frame
	print("  suelta: sorbos %d, cebado %s" % [m.sorbos, m.cebado])
	print("Sorbo · capturas en ", salida)
	quit(0)
