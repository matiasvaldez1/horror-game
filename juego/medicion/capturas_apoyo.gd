extends SceneTree
## Capturas con la cámara al ras del mostrador, la mesada y el piso: el mate, el termo, la yerba y la
## bombilla suelta tienen que quedar apoyados, no hundidos en la fórmica.
## Con ventana: --windowed --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --script res://medicion/capturas_apoyo.gd -- --salida <carpeta> [--antes]
## --antes vuelve a la penetración de contacto de la 0.7 (1 cm) para comparar.
var j
var m
var salida := "/tmp"
var etiqueta := ""


func _initialize():
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--salida" and i + 1 < args.size():
			salida = args[i + 1]
	if "--antes" in args:
		etiqueta = "antes_"
	DirAccess.make_dir_recursive_absolute(salida)
	call_deferred("ejecutar")


func cuadros(n: int):
	for i in n:
		await process_frame
	await RenderingServer.frame_post_draw


func camara(desde: Vector3, hacia: Vector3, campo: float):
	var n = j.nico
	n.position = Vector3(desde.x, 0, desde.z)
	n.velocity = Vector3.ZERO
	# Sin esto la cámara vuelve sola a la altura de los ojos de Nico entre un cuadro y otro.
	n.altura = desde.y
	n.cam.position = Vector3.UP * desde.y
	var rumbo: Vector3 = hacia - desde
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	n.cam.fov = campo


func foto(nombre: String, desde: Vector3, hacia: Vector3, campo := 24.0):
	camara(desde, hacia, campo)
	await cuadros(5)
	var img: Image = j.vista.get_texture().get_image()
	img.resize(img.get_width() * 2, img.get_height() * 2, Image.INTERPOLATE_NEAREST)
	var ruta := salida.path_join(etiqueta + nombre + ".png")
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
	if etiqueta != "":
		PhysicsServer3D.space_set_param(
			j.objetos.get_world_3d().space, PhysicsServer3D.SPACE_PARAM_CONTACT_MAX_ALLOWED_PENETRATION, .01
		)
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	while j.carga:
		await process_frame
	await create_timer(1.0).timeout
	j.hud.prompt.hide()
	j.prueba = true
	j.hud.texto.hide()
	# La bombilla suelta sobre el mostrador, al lado del mate, y otra vuelta en la mesada.
	m._vaciar(m.BOMBILLA_MESADA)
	m.sucio = false
	m._echar_yerba()
	m.montana = true
	m._mostrar()
	m.bombilla.global_transform = Transform3D(Basis(Vector3.UP, 1.2), Vector3(.24, 1.03, 2.5))
	m.bombilla.sleeping = false
	j.objetos.reponer(m.mate)
	await create_timer(3.0).timeout
	await foto("mostrador_mate_termo_yerba", Vector3(.5, 1.028, 3.4), Vector3(.5, 1.02, 2.2))
	await foto("mostrador_mate_cerca", Vector3(.33, 1.022, 2.95), Vector3(.36, 1.03, 2.28), 14.0)
	await foto("mostrador_bombilla", Vector3(.62, 1.022, 2.95), Vector3(.24, 1.02, 2.5), 16.0)
	await foto("mostrador_termo_yerba_costado", Vector3(-.06, 1.026, 2.17), Vector3(.66, 1.04, 2.2), 24.0)
	m._vaciar(m.BOMBILLA_MESADA)
	m.puesta = false
	m.bombilla.global_transform = Transform3D(Basis.IDENTITY, m.BOMBILLA_MESADA + Vector3.UP * .01)
	m.bombilla.sleeping = false
	await create_timer(1.5).timeout
	await foto("mesada_bombilla", Vector3(2.29, .955, 3.95), Vector3(2.29, .95, 4.62), 12.0)
	await foto("piso_balde_cajon", Vector3(6.0, .04, 2.3), Vector3(6.0, .04, 1.1), 26.0)
	j.sonido.apagar()
	await create_timer(.2).timeout
	quit(0)
