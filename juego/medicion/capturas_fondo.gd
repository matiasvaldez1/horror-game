extends SceneTree
## Capturas del fondo y del tajamar para mirarlos sin jugar. Con ventana corta:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy
##     --fixed-fps 30 --script res://medicion/capturas_fondo.gd -- [--calidad Alta|Baja] [--salida <carpeta>]
##     [--tramo mie_turno] [--solo claro] [--linterna] [--planta]
##     [--sin-presentar]  (dibuja aunque la ventana quede tapada)
## Guarda <salida>/<calidad>/<tramo>_<vista>.png con la vista 3D agrandada al doble, sin el HUD.
## --linterna cuelga de la cámara un foco de mano (14 m, 20°, sin sombra) y deja el rastro de Chiquito.
## --planta suma una vista desde arriba de todo el fondo (cámara aparte, ortogonal).
const Ruta = preload("res://medicion/dias_dev.gd")
const Fondo = preload("res://fondo.gd")
const Tajamar = preload("res://tajamar.gd")

## [nombre, desde, hacia]
const VISTAS := [
	["boca", Vector3(6.6, 1.6, 8.6), Vector3(2.0, 1.2, 18.0)],
	["boca_playon", Vector3(4.5, 1.6, 5.8), Vector3(6.0, 1.0, 10.0)],
	["tranquerita", Vector3(6.4, 1.6, 8.4), Vector3(6.0, .9, 10.0)],
	["entrada", Vector3(5.2, 1.6, 11.6), Vector3(1.0, 1.2, 20.0)],
	["sendero_9", Vector3(2.0, 1.6, 18.0), Vector3(-8.0, 1.2, 26.0)],
	["bifurcacion", Vector3(-6.0, 1.6, 24.4), Vector3(-10.0, 1.2, 29.0)],
	["bif_hacia_claro", Vector3(-8.0, 1.6, 26.0), Vector3(-6.0, 1.0, 44.0)],
	["huella_vieja", Vector3(-7.6, 1.6, 29.5), Vector3(-7.0, 1.0, 34.0)],
	["tala", Vector3(-7.2, 1.6, 31.8), Vector3(-7.0, .9, 34.0)],
	["tala_agachado", Vector3(-7.0, .88, 32.6), Vector3(-6.8, .7, 36.0)],
	["claro", Vector3(-6.6, 1.6, 40.5), Vector3(-3.6, .2, 45.2)],
	["claro_tierra", Vector3(-5.2, 1.6, 43.6), Vector3(-3.6, 0, 45.2)],
	["claro_a_estacion", Vector3(-6.0, 1.6, 45.5), Vector3(0.0, 3.0, 0.0)],
	["troncos", Vector3(-14.0, 1.6, 30.8), Vector3(-19.0, 1.2, 35.0)],
	["bajo", Vector3(-25.0, 1.6, 39.8), Vector3(-31.0, 1.0, 45.0)],
	["llegada", Vector3(-39.0, 1.6, 50.0), Vector3(-48.0, 1.0, 51.5)],
	["tajamar", Vector3(-43.0, 1.6, 52.4), Vector3(-54.0, .4, 46.0)],
	["paredon", Vector3(-48.4, 1.6, 53.2), Vector3(-45.6, .9, 43.0)],
	["cadena", Vector3(-46.4, 1.6, 53.0), Vector3(-45.4, .8, 51.2)],
	["pie", Vector3(-47.8, 1.6, 50.6), Vector3(-46.5, 0, 46.9)],
	["pajonal", Vector3(-47.0, 1.6, 53.0), Vector3(-43.0, .6, 57.0)],
	["desde_el_agua", Vector3(-51.4, 1.6, 54.0), Vector3(-45.4, 1.2, 44.0)],
	["rastro", Vector3(2.7, 1.6, 16.8), Vector3(1.4, 0, 19.2)],
	["rastro_orilla", Vector3(-46.6, 1.6, 52.2), Vector3(-49.2, 0, 53.2)],
	["rastro_claro", Vector3(-6.4, 1.6, 40.6), Vector3(-5.6, 0, 43.2)],
	["desde_el_deposito", Vector3(9.4, 1.6, 6.6), Vector3(0.0, 1.5, 22.0)],
	["desde_el_playon", Vector3(-10.0, 1.6, 4.0), Vector3(-14.0, 2.0, 30.0)],
]

var j
var salida := "../capturas/4.0/fondo"
var calidad := "Alta"
var tramo := "mie_turno"
var solo := ""


func _initialize():
	var args := OS.get_cmdline_user_args()
	for i in args.size() - 1:
		if args[i] == "--salida":
			salida = args[i + 1]
		if args[i] == "--calidad":
			calidad = args[i + 1]
		if args[i] == "--tramo":
			tramo = args[i + 1]
		if args[i] == "--solo":
			solo = args[i + 1]
	salida = salida.path_join(calidad)
	if not salida.is_absolute_path():
		salida = ProjectSettings.globalize_path("res://").path_join(salida).simplify_path()
	DirAccess.make_dir_recursive_absolute(salida)
	# Con la ventana tapada macOS no deja dibujar: --sin-presentar dibuja igual, sin mostrarlo.
	if "--sin-presentar" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		RenderingServer.render_loop_enabled = false
		process_frame.connect(func(): RenderingServer.force_draw(false))
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://capturas_fondo_%d_%s.tmp" % [OS.get_process_id(), k])
	# Con la ventana tapada macOS no deja dibujar: --sin-presentar dibuja igual, sin mostrarlo.
	if "--sin-presentar" in args and DisplayServer.get_name() != "headless":
		RenderingServer.render_loop_enabled = false
		process_frame.connect(func(): RenderingServer.force_draw(false))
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


func foto(z: Array, espera := 8):
	if solo != "" and not (z[0] as String).contains(solo):
		return
	camara(z[1], z[2])
	await cuadros(espera)
	guardar(z[0])


func guardar(nombre: String):
	var img: Image = j.vista.get_texture().get_image()
	img.resize(1152, 648, Image.INTERPOLATE_NEAREST)
	var ruta := salida.path_join("%s_%s.png" % [tramo, nombre])
	img.save_png(ruta)
	print("  captura ", ruta)


func _sin_pausa():
	if j.pausa:
		j.poner_pausa(false)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await process_frame
	j = current_scene
	j.ajustes.calidad(calidad)
	# Sin foco la ventana pausa el juego: acá no.
	process_frame.connect(_sin_pausa)
	await cuadros(30)
	var copy = preload("res://copy.gd")
	j.historia.elegir_modo(copy.t("menu.inicio"))
	await process_frame
	while j.carga:
		await process_frame
	j.historia.jugar()
	await cuadros(5)
	Ruta.iniciar(j, Ruta.fila(tramo))
	await create_timer(1.0).timeout
	j.prueba = true
	j.poner_pausa(false)
	j.hud.hide()
	var args := OS.get_cmdline_user_args()
	if "--linterna" in args:
		var foco := SpotLight3D.new()
		foco.spot_range = 14.0
		foco.spot_angle = 20.0
		foco.light_energy = 3.4
		foco.light_color = Color("#fff1d6")
		foco.shadow_enabled = false
		j.nico.cam.add_child(foco)
		foco.position = Vector3(.2, -.25, -.1)
		j.fondo.rastro(true)
	if "--escarbada" in args:
		j.fondo.escarbar()
	if "--abierta" in args:
		j.fondo.tranquera(true)
	if "--celular" in args:
		j.desvio.datos["celular_cami_donde"] = "tajamar"
		j.tajamar.reponer(j.desvio.datos)
	for z in VISTAS:
		await foto(z)
	if "--planta" in args:
		var cam := Camera3D.new()
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = 64.0
		cam.far = 200.0
		j.mundo.add_child(cam)
		cam.position = Vector3(-30, 60, 36)
		cam.rotation = Vector3(-PI / 2, 0, 0)
		var env: Environment = j.clima._env
		var niebla := env.fog_enabled if env else false
		if env:
			env.fog_enabled = false
		cam.make_current()
		await cuadros(6)
		guardar("planta")
		if env:
			env.fog_enabled = niebla
		j.nico.cam.make_current()
		cam.queue_free()
	process_frame.disconnect(_sin_pausa)
	await j.apagar_audio_de_prueba()
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		var ruta: String = get_meta(k)
		for sufijo in ["", ".dias", ".dias.tmp"]:
			if FileAccess.file_exists(ruta + sufijo):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta + sufijo))
	print("CAPTURAS OK · ", salida)
	quit(0)
