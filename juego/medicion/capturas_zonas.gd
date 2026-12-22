extends SceneTree
## Capturas por zona para la revisión de arte y QA visual. Una
## corrida por calidad, con ventana corta:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy
##     --fixed-fps 30 --script res://medicion/capturas_zonas.gd -- --calidad Alta|Media|Baja
##     [--salida ../capturas/1.0.1/zonas] [--estetica ps2|suave|limpia] [--solo contenedor]
## Guarda <salida>/<calidad>/<zona>.png con la vista 3D agrandada al doble (1152x648), sin el HUD.
## El contenedor se mira desde el camino real: saliendo por la chapa del depósito.
const Ruta = preload("res://medicion/dias_dev.gd")
const Escenas = preload("res://escenas_dev.gd")

## [nombre, desde, hacia]. Antes de las 03:12, con lluvia media.
const ZONAS := [
	["shop", Vector3(-.2, 1.7, 4.2), Vector3(0, 1.0, -4)],
	["gondolas", Vector3(-.2, 1.7, -.4), Vector3(-1.32, .9, -2.6)],
	["caja", Vector3(.3, 1.65, .7), Vector3(-.3, 1.1, 3.2)],
	["vidriera", Vector3(2.6, 1.65, -8.6), Vector3(2.2, 1.0, -4)],
	["vidriera_cerca", Vector3(-1.9, 1.6, -5.3), Vector3(-1.2, 1.25, -4)],
	["deposito", Vector3(6.0, 1.7, 4.0), Vector3(8.4, 1.2, 2.0)],
	["deposito_piso", Vector3(5.7, 1.7, .9), Vector3(7.6, 0, 3.4)],
	["deposito_humedad", Vector3(7.0, 1.5, 2.3), Vector3(5.07, .35, 1.0)],
	["deposito_cajas", Vector3(7.7, 1.6, 2.2), Vector3(8.45, .45, 4.6)],
	["bano", Vector3(10.0, 1.7, -1.6), Vector3(11.5, 1.0, -3.5)],
	["bano_espejo", Vector3(10.3, 1.62, -2.7), Vector3(9.55, 1.45, -1.1)],
	["bano_sarro", Vector3(10.4, 1.2, -2.2), Vector3(11.93, .45, -2.9)],
	["bano_aplique", Vector3(10.4, 1.6, 1.6), Vector3(10.2, 2.2, -.8)],
	["playon", Vector3(.3, 1.7, -5.6), Vector3(2.0, 1.0, -12)],
	["gomeria", Vector3(-9.5, 1.7, -3.5), Vector3(-13.5, 1.6, 3.0)],
	["gomeria_adentro", Vector3(-10.0, 1.65, 4.4), Vector3(-14.5, 1.0, 7.2)],
	["afueras", Vector3(-2, 1.7, -17), Vector3(10, 1.2, -30)],
	["ruta", Vector3(-6, 1.7, -21.5), Vector3(20, 1.4, -23.5)],
	["ruta_acceso", Vector3(-2.5, 1.7, -13.5), Vector3(-10, 2.5, -20)],
	["contenedor_salida", Vector3(9.15, 1.7, 2.0), Vector3(14.0, 1.2, 3.4)],
	["retornables", Vector3(10.2, 1.7, 6.1), Vector3(12.32, .6, 9.34)],
	["medidores", Vector3(-6.32, 1.6, -8.65), Vector3(-6.32, .1, -10.55)],
	["contenedor", Vector3(10., 1.7, -9.95), Vector3(14.6, .8, -5.25)],
	["contenedor_cerca", Vector3(13.9, 1.7, -7.75), Vector3(14.6, .8, -5.25)],
]
## En el clímax: tormenta, la caja, el playón, el baño y la luz del contenedor desde la chapa.
const CLIMAX := [
	["climax_caja", Vector3(-.2, 1.7, 4.2), Vector3(0, 1.0, -4)],
	["climax_vidrio", Vector3(.4, 1.7, -1.2), Vector3(1.3, 1.3, -4.5)],
	["climax_playon", Vector3(.3, 1.7, -5.6), Vector3(2.0, 1.0, -12)],
	["climax_bano", Vector3(10.0, 1.7, -1.6), Vector3(11.5, 1.0, -3.5)],
	["climax_deposito", Vector3(6.0, 1.7, 4.0), Vector3(8.4, 1.2, 2.0)],
	["climax_contenedor", Vector3(10., 1.7, -9.95), Vector3(14.6, .8, -5.25)],
]

var j
var salida := "../capturas/1.0.1/zonas"
var calidad := "Alta"
var solo := ""


func _initialize():
	var args := OS.get_cmdline_user_args()
	for i in args.size() - 1:
		if args[i] == "--salida":
			salida = args[i + 1]
		if args[i] == "--calidad":
			calidad = args[i + 1]
		if args[i] == "--solo":
			solo = args[i + 1]
	salida = salida.path_join(calidad)
	if not salida.is_absolute_path():
		salida = ProjectSettings.globalize_path("res://").path_join(salida).simplify_path()
	DirAccess.make_dir_recursive_absolute(salida)
	# Las preferencias del jugador no se mezclan con las capturas.
	set_meta(&"tn_archivo_ajustes", "user://capturas_zonas_%d.cfg" % OS.get_process_id())
	call_deferred("ejecutar")


func cuadros(n: int):
	for i in n:
		await process_frame
	await RenderingServer.frame_post_draw


func camara(desde: Vector3, hacia: Vector3):
	var n = j.nico
	n.position = Vector3(desde.x, 0, desde.z)
	n.velocity = Vector3.ZERO
	n.altura = desde.y
	n.cam.position = Vector3.UP * desde.y
	var rumbo: Vector3 = hacia - desde
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	j.adentro = j.interior(n.position)


func foto(z: Array, espera := 10):
	if solo != "" and not (z[0] as String).contains(solo):
		return
	camara(z[1], z[2])
	await cuadros(espera)
	var img: Image = j.vista.get_texture().get_image()
	img.resize(1152, 648, Image.INTERPOLATE_NEAREST)
	var ruta := salida.path_join(z[0] + ".png")
	img.save_png(ruta)
	print("  captura ", ruta)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await process_frame
	j = current_scene
	j.ajustes.calidad(calidad)
	var estetica := _arg("--estetica", "")
	if estetica != "" and j.get("luces") != null:
		j.luces.estetica(estetica)
	await create_timer(2.5).timeout
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	while j.carga:
		await process_frame
	await create_timer(1.0).timeout
	j.prueba = true
	j.poner_pausa(false)
	j.hud.hide()
	j.clima.forzar("lluvia", 600.0)
	j.clima.intensidad = .5
	Escenas.abrir(j, "servicio")
	for z in ZONAS:
		await foto(z)
	Ruta.iniciar(j, _escena("vie_fotos"))
	await create_timer(1.0).timeout
	j.prueba = true
	j.hud.hide()
	j.clima.forzar("tormenta", 600.0)
	j.clima.intensidad = 1.0
	Escenas.abrir(j, "servicio")
	for z in CLIMAX:
		await foto(z)
	await create_timer(.5).timeout
	await j.apagar_audio_de_prueba()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(get_meta(&"tn_archivo_ajustes")))
	print("CAPTURAS OK · ", salida)
	quit(0)


func _arg(nombre: String, defecto: String) -> String:
	var args := OS.get_cmdline_user_args()
	var i := args.find(nombre)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else defecto


func _escena(id: String) -> int:
	for i in Ruta.ESCENAS.size():
		if Ruta.ESCENAS[i][0] == id:
			return i
	return -1
