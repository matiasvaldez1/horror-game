extends SceneTree
## Capturas del shop para revisar el reparto de muebles (antes y después de un cambio). Con ventana corta:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy
##     --fixed-fps 30 --script res://medicion/capturas_interior.gd -- --salida ../capturas/3.0/interior/despues
##     [--solo gondolas]
## Guarda <salida>/<vista>.png con la vista 3D a 1152x648, sin el HUD. La planta se saca desde arriba, sin el
## techo, con una cámara ortogonal.
const Escenas = preload("res://escenas_dev.gd")

## [nombre, desde, hacia]. De día, sin lluvia.
const VISTAS := [
	["shop_desde_caja", Vector3(-.2, 1.7, 4.2), Vector3(0, 1.0, -4)],
	["shop_desde_puerta", Vector3(0, 1.7, -3.4), Vector3(-.4, 1.0, 4.5)],
	["pared_oeste", Vector3(2.2, 1.7, -.6), Vector3(-5, 1.1, .6)],
	["rincon_oeste_fondo", Vector3(-1.0, 1.7, .9), Vector3(-4.9, .8, 4.6)],
	["rincon_oeste_frente", Vector3(-1.6, 1.7, 1.2), Vector3(-4.9, .8, -3.9)],
	["pared_este", Vector3(-2.0, 1.7, -.6), Vector3(5, 1.1, -.6)],
	["gondolas", Vector3(-.2, 1.7, -.4), Vector3(-3, .8, -1.4)],
	["gondolas_pasillo", Vector3(-.9, 1.6, -.5), Vector3(-4.5, .7, -.5)],
	["gondolas_cerca", Vector3(-2.4, 1.5, -.35), Vector3(-2.9, .6, .4)],
	["heladeras", Vector3(-3.6, 1.65, -1.9), Vector3(-3.6, 1.0, -3.4)],
	["mostrador_cliente", Vector3(-.6, 1.65, .4), Vector3(-.6, 1.0, 2.6)],
	["escritorio_sobre", Vector3(.6, 1.65, 1.0), Vector3(.85, 1.0, 2.65)],
	["caja_empleado", Vector3(-.4, 1.65, 3.7), Vector3(-.4, 1.0, 1.7)],
	["detras_caja", Vector3(-.4, 1.65, 3.2), Vector3(.6, 1.6, 4.9)],
	["ventanilla_adentro", Vector3(.0, 1.6, -2.4), Vector3(.0, 1.1, -4)],
	["ventanilla_adentro_der", Vector3(2.2, 1.6, -2.4), Vector3(2.2, 1.1, -4)],
	["ventanilla_afuera", Vector3(-1.9, 1.6, -5.6), Vector3(-1.2, 1.25, -4)],
	["ventanilla_afuera_der", Vector3(1.6, 1.6, -5.6), Vector3(2.2, 1.25, -4)],
	["frigorifico", Vector3(2.4, 1.65, -1.2), Vector3(4.3, .8, -2.2)],
	["cafe", Vector3(2.4, 1.65, .4), Vector3(4.6, 1.0, .36)],
	["frente_afuera", Vector3(.3, 1.7, -9), Vector3(0, 1.4, -4)],
	["esquina_oeste_afuera", Vector3(-7.5, 1.7, -7), Vector3(-5, 1.4, -2)],
	["costado_oeste_afuera", Vector3(-8, 1.7, .5), Vector3(-5, 1.4, .5)],
	["techo_oeste", Vector3(-4.6, 3.1, -3.6), Vector3(3, 0, 4)],
	["techo_este", Vector3(4.6, 3.1, 4.6), Vector3(-3, 0, -3)],
]

var j
var salida := "../capturas/3.0/interior/antes"
var solo := ""


func _initialize():
	var args := OS.get_cmdline_user_args()
	for i in args.size() - 1:
		if args[i] == "--salida":
			salida = args[i + 1]
		if args[i] == "--solo":
			solo = args[i + 1]
	if not salida.is_absolute_path():
		salida = ProjectSettings.globalize_path("res://").path_join(salida).simplify_path()
	DirAccess.make_dir_recursive_absolute(salida)
	set_meta(&"tn_archivo_ajustes", "user://capturas_interior_%d.cfg" % OS.get_process_id())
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


func guardar(nombre: String):
	var img: Image = j.vista.get_texture().get_image()
	img.resize(1152, 648, Image.INTERPOLATE_NEAREST)
	var ruta := salida.path_join(nombre + ".png")
	img.save_png(ruta)
	print("  captura ", ruta)


func foto(v: Array):
	if solo != "" and not (v[0] as String).contains(solo):
		return
	camara(v[1], v[2])
	await cuadros(10)
	guardar(v[0])


## Planta del shop: cámara ortogonal sobre el techo, con las losas de arriba ocultas.
func planta():
	if solo != "" and not "planta".contains(solo):
		return
	var ocultos: Array[Node3D] = []
	for n in j.edificio.find_children("*", "MeshInstance3D", true, false):
		var m := n as MeshInstance3D
		if m.global_position.y > 3.0 and m.visible:
			m.visible = false
			ocultos.append(m)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 11.0
	cam.near = .5
	cam.far = 40.0
	j.vista.add_child(cam)
	cam.global_position = Vector3(0, 12, .5)
	cam.rotation = Vector3(-PI / 2, 0, 0)
	cam.current = true
	await cuadros(10)
	guardar("planta")
	cam.current = false
	cam.queue_free()
	j.nico.cam.current = true
	for m in ocultos:
		m.visible = true


## Busca huecos en la envolvente: deja el edificio y los muebles, pinta el fondo de magenta y mira desde
## varios puntos del shop. Cada píxel magenta es un lugar por donde se ve el vacío.
func huecos():
	var quedan := [j.edificio, j.local, j.objetos, j.mate, j.tareas, j.mostrador, j.nico]
	j.clima.process_mode = Node.PROCESS_MODE_DISABLED
	# Los vidrios del frente se tapan: lo que se ve a través de ellos no es un hueco.
	j.edificio.vidrio.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
	j.edificio.vidrio.albedo_color = Color.BLACK
	if j.edificio.puertas.frente.abierta:
		j.edificio.mover("frente", Vector3(0, 0, -9))
		await create_timer(1.0).timeout
	for n in j.mundo.get_children():
		if n is Node3D and n not in quedan and not n is WorldEnvironment:
			n.visible = false
		if n is WorldEnvironment:
			n.environment.background_color = Color(1, 0, 1)
			n.environment.fog_enabled = false
	var total := 0
	for px in [-4.3, -2.2, 0.0, 2.2, 4.3]:
		for pz in [-3.3, -.5, 1.0, 3.6]:
			for k in 8:
				for cab in [-.5, 0.0, .55]:
					var a := TAU * k / 8.0
					var desde := Vector3(px, 1.6, pz)
					camara(desde, desde + Vector3(cos(a), cab, sin(a)))
					await cuadros(3)
					var img: Image = j.vista.get_texture().get_image()
					var n := 0
					for y in range(0, img.get_height(), 2):
						for x in range(0, img.get_width(), 2):
							var c := img.get_pixel(x, y)
							if c.r > .75 and c.b > .75 and c.g < minf(c.r, c.b) - .06:
								n += 1
					if n > 3:
						total += 1
						var nombre := "hueco_%.1f_%.1f_%d_%.1f" % [px, pz, k, cab]
						print("HUECO ", nombre, " ", n)
						img.save_png(salida.path_join(nombre + ".png"))
	print("HUECOS ", total)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await process_frame
	j = current_scene
	j.ajustes.calidad("Alta")
	await create_timer(2.5).timeout
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	while j.carga:
		await process_frame
	await create_timer(1.0).timeout
	j.prueba = true
	j.poner_pausa(false)
	j.hud.hide()
	Escenas.abrir(j, "frente")
	for v in VISTAS:
		await foto(v)
	await planta()
	if "--huecos" in OS.get_cmdline_user_args():
		await huecos()
	await create_timer(.5).timeout
	await j.apagar_audio_de_prueba()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(get_meta(&"tn_archivo_ajustes")))
	print("CAPTURAS OK · ", salida)
	quit(0)
