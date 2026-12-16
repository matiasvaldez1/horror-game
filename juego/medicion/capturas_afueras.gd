extends SceneTree
## Capturas de los carteles de las afueras (ruta, campo, paraje El Tala), para comparar el antes y el
## después de pasarlos a herramientas/carteles.py.
## Con ventana: --windowed --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --script res://medicion/capturas_afueras.gd -- --salida <carpeta> [--prefijo carteles_antes_]
var j
var salida := "/tmp"
var prefijo := ""

## [nombre, desde (con la altura del ojo), hacia, campo visual]
const VISTAS := [
	["obras_oeste", Vector3(-89.5, 1.7, -19.5), Vector3(-93, 1.7, -17.4), 50.0],
	["obras_este", Vector3(144.5, 1.7, -19.5), Vector3(148, 1.7, -17.4), 50.0],
	["velocidad_80", Vector3(-44.5, 1.7, -19.6), Vector3(-40, 2.2, -17.6), 40.0],
	["velocidad_60", Vector3(122.5, 1.7, -26.6), Vector3(118, 2.2, -28.6), 40.0],
	["destinos", Vector3(-64.5, 1.7, -25.5), Vector3(-70, 2.4, -28.8), 46.0],
	["cola_coca", Vector3(28, 1.7, -23), Vector3(28, 4.2, -36), 56.0],
	["semillas", Vector3(-62, 1.7, -23.5), Vector3(-62, 4.2, -36.5), 56.0],
	["se_vende", Vector3(24.5, 1.7, -21.2), Vector3(24.5, 2.2, -17.1), 46.0],
	["pueblo", Vector3(44.2, 1.7, -21.6), Vector3(44.2, 2.0, -17.7), 46.0],
	["loteo", Vector3(39, 1.7, -21.6), Vector3(40, 2.2, -15.8), 46.0],
	["basura", Vector3(68, 1.7, -20), Vector3(68, 1.4, -15.2), 46.0],
	["garita", Vector3(59, 1.6, -17.4), Vector3(59, 1.35, -14.4), 56.0],
	["horario", Vector3(58.3, 1.6, -15.9), Vector3(58, 1.57, -14.4), 40.0],
	["bienvenidos", Vector3(50.2, 1.7, -6.5), Vector3(46, 1.6, -4), 46.0],
	["molino", Vector3(105, 1.7, -50.5), Vector3(100, 9.8, -53.5), 34.0],
	["almacen", Vector3(50.5, 1.7, 62), Vector3(45, 2.2, 62), 62.0],
	["afiche", Vector3(47.6, 1.6, 58.9), Vector3(45, 1.5, 58.9), 44.0],
	["remis_auto", Vector3(52.1, 2.1, 90.2), Vector3(52.1, 1.5, 86.3), 40.0],
	["remis_chapa", Vector3(52.4, 1.7, 83.2), Vector3(55.5, 1.75, 84.5), 44.0],
	["capilla", Vector3(77.8, 1.6, 71.2), Vector3(82.5, 1.6, 71.6), 44.0],
	["club", Vector3(78, 1.7, 98.5), Vector3(78, 2.2, 104), 56.0],
	["fin_asfalto", Vector3(52.4, 1.7, 106.5), Vector3(53.9, 1.8, 111), 44.0],
	["tranquera", Vector3(50.0, 1.6, 133.2), Vector3(50.6, 1.2, 135.2), 40.0],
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


func foto(nombre: String, desde: Vector3, hacia: Vector3, campo: float):
	camara(desde, hacia, campo)
	await cuadros(12)
	var img: Image = j.vista.get_texture().get_image()
	img.resize(img.get_width() * 2, img.get_height() * 2, Image.INTERPOLATE_BILINEAR)
	var ruta := salida.path_join(prefijo + nombre + ".png")
	img.save_png(ruta)
	print("  captura ", ruta)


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
	process_frame.connect(
		func():
			if j.pausa:
				j.poner_pausa(false)
	)
	j.hud.hide()
	for v in VISTAS:
		await foto(v[0], v[1], v[2], v[3])
	j.sonido.apagar()
	await create_timer(.2).timeout
	quit(0)
