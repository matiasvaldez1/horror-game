extends SceneTree
## Capturas del mate de cerca: vacío, con yerba, recién cebado, tomado y lavado.
## Con ventana: --windowed --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --script res://medicion/capturas_mate.gd -- --salida <carpeta>
var j
var m
var salida := "/tmp"


func _initialize():
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--salida" and i + 1 < args.size():
			salida = args[i + 1]
	DirAccess.make_dir_recursive_absolute(salida)
	call_deferred("ejecutar")


func cuadros(n: int):
	for i in n:
		await process_frame
	await RenderingServer.frame_post_draw


func camara(desde: Vector3, hacia: Vector3):
	var n = j.nico
	n.position = Vector3(desde.x, 0, desde.z)
	n.velocity = Vector3.ZERO
	n.cam.position = Vector3.UP * desde.y
	var rumbo: Vector3 = hacia - desde
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)


func foto(nombre: String, lado := false):
	# De más lejos y con el lente cerrado: Nico no puede meterse en el mostrador.
	var boca: Vector3 = m.mate.global_position + Vector3.UP * .03
	# De costado, la montañita sube contra la pared del fondo y el pocito queda adelante.
	var desde := boca + Vector3(.08, .42, .55)
	if lado:
		desde = boca + m.mate.global_basis.x * .6 + Vector3(0, .3, .08)
	camara(desde, boca)
	j.nico.cam.fov = 9.0
	await cuadros(4)
	var img: Image = j.vista.get_texture().get_image()
	img.resize(img.get_width() * 2, img.get_height() * 2, Image.INTERPOLATE_NEAREST)
	var ruta := salida.path_join(nombre + ".png")
	img.save_png(ruta)
	print("  captura ", ruta)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await process_frame
	j = current_scene
	m = j.mate
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	while j.carga:
		await process_frame
	await create_timer(2.2).timeout
	j.hud.prompt.hide()
	# Sin el paso de Nico, el lente cerrado no vuelve a abrirse.
	j.prueba = true
	j.hud.texto.hide()
	m._vaciar(m.BOMBILLA_MESADA)
	m.sucio = false
	m._guardar_bombilla()
	m._mostrar()
	await foto("1_vacio")
	m._echar_yerba()
	m._mostrar()
	await foto("2_yerba_echada")
	m.montana = true
	m.puesta = true
	m._mostrar()
	await foto("3_montanita")
	await foto("3_montanita_costado", true)
	m.termo_temp = 80.0
	m._cebar("termo")
	m._mostrar()
	await foto("4_recien_cebado")
	await create_timer(2.0).timeout
	m._mostrar()
	await foto("5_cebado")
	m.cebado = false
	m.sorbos = 0
	m._mostrar()
	await foto("6_tomado")
	m.cebadas = m.LAVADO
	m._mostrar()
	await foto("7_lavado")
	m.envejecer()
	await foto("8_lavado_seco")
	j.sonido.apagar()
	await create_timer(.2).timeout
	quit(0)
