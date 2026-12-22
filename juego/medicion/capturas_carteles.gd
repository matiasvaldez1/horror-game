extends SceneTree
## Capturas de los carteles de afuera y de los locales chicos (gomería, depósito, baño, playón, ruta),
## para comparar el antes y el después de herramientas/carteles.py. También cuenta llamadas de dibujo.
## Con ventana: --windowed --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --script res://medicion/capturas_carteles.gd -- --salida <carpeta> [--prefijo antes_]
var j
var salida := "/tmp"
var prefijo := ""

const VISTAS := [
	["gomeria_frente", Vector3(-12.5, 1.7, -2.6), Vector3(-12.5, 2.3, 3.6), 46.0],
	["gomeria_cartel", Vector3(-13.1, 1.6, 2.2), Vector3(-12.3, 1.9, 3.6), 44.0],
	["gomeria_costado", Vector3(-5.8, 1.7, 2.4), Vector3(-9.1, 2.0, 6.1), 48.0],
	["gomeria_pizarra", Vector3(-13.4, 1.7, 6.6), Vector3(-13.7, 2.1, 8.5), 40.0],
	["gomeria_balanceadora", Vector3(-12.65, 1.6, 6.4), Vector3(-11.99, 1.7, 4.3), 44.0],
	["gomeria_almanaque", Vector3(-10.4, 1.62, 6.1), Vector3(-9.3, 1.62, 6.4), 40.0],
	["gomeria_mundial", Vector3(-14.4, 1.75, 7.3), Vector3(-15.7, 1.85, 7.55), 40.0],
	["servicio", Vector3(12.2, 1.7, 2.4), Vector3(8.6, 2.2, 2.2), 50.0],
	["banos", Vector3(10.6, 1.7, 2.6), Vector3(10.5, 2.4, -.9), 46.0],
	["deposito_cartel", Vector3(1.4, 1.7, 2.6), Vector3(4.9, 2.4, 2.6), 40.0],
	["deposito_adentro", Vector3(5.7, 1.7, 3.9), Vector3(8.4, 2.1, .6), 56.0],
	["planilla_tanques", Vector3(6.4, 1.6, 4.02), Vector3(5.1, 1.55, 4.02), 36.0],
	["bano_papeles", Vector3(10.6, 1.55, -2.4), Vector3(11.85, 1.42, -2.4), 44.0],
	["descanso", Vector3(-10.4, 1.7, -3.2), Vector3(-10.7, 1.8, 1.3), 42.0],
	["descanso_atras", Vector3(-10.6, 1.7, 4.6), Vector3(-10.7, 1.9, 1.3), 42.0],
	["ruta_km", Vector3(-6.6, 1.6, -13.6), Vector3(-7, 1.4, -17), 36.0],
	["contenedor", Vector3(14.1, 1.6, -8.15), Vector3(14.6, .7, -5.25), 44.0],
	["bocas_tanques", Vector3(6.8, 1.7, -4.4), Vector3(6.8, 0, -6.5), 44.0],
]


func _initialize():
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--salida" and i + 1 < args.size():
			salida = args[i + 1]
		if args[i] == "--prefijo" and i + 1 < args.size():
			prefijo = args[i + 1]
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
	n.altura = desde.y
	n.cam.position = Vector3.UP * desde.y
	var rumbo: Vector3 = hacia - desde
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	n.cam.fov = campo
	j.adentro = j.interior(n.position)
	j.sonido.set_inside(j.adentro)


func foto(nombre: String, desde: Vector3, hacia: Vector3, campo: float):
	camara(desde, hacia, campo)
	await cuadros(6)
	var img: Image = j.vista.get_texture().get_image()
	img.resize(img.get_width() * 2, img.get_height() * 2, Image.INTERPOLATE_BILINEAR)
	var ruta := salida.path_join(prefijo + nombre + ".png")
	img.save_png(ruta)
	print("  captura ", ruta)


## Promedio de llamadas de dibujo en una vista quieta.
func llamadas(nombre: String, desde: Vector3, hacia: Vector3) -> void:
	camara(desde, hacia, 70.0)
	await cuadros(20)
	var suma := 0.0
	for i in 30:
		await process_frame
		suma += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	print("  llamadas %-10s %6.0f" % [nombre, suma / 30.0])


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await process_frame
	j = current_scene
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	while j.carga:
		await process_frame
	await create_timer(1.0).timeout
	j.prueba = true
	j.poner_pausa(false)
	j.hud.hide()
	# Las mismas vistas que medir_rendimiento.gd.
	await llamadas("playon", Vector3(.3, 1.7, -5.6), Vector3(2.0, 1.0, -12))
	await llamadas("gomeria", Vector3(-14.34, 1.7, 1.9), Vector3(-13.6, 1.2, 7.6))
	await llamadas("deposito", Vector3(7.28, 1.7, 2.12), Vector3(8.55, 1.24, 2.05))
	await llamadas("bano", Vector3(11.26, 1.7, -2.36), Vector3(9.55, .96, -1.43))
	j.gomeria._interruptor(true, false)
	for v in VISTAS:
		await foto(v[0], v[1], v[2], v[3])
	j.sonido.apagar()
	await create_timer(.2).timeout
	quit(0)
