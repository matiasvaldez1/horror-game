extends SceneTree
## Las siete vistas fijas de la revisión de aspecto: misma cámara, misma hora y mismo clima en cada corrida,
## para comparar el «antes» (sin la capa) con cada look. Con ventana corta:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy
##     --fixed-fps 30 --script res://medicion/capturas_aspecto.gd -- --salida <carpeta>
##     [--aspecto Sobrio|Cinta|Consola] [--sin-aspecto] [--calidad Alta|Media|Baja] [--solo shop] [--menu]
##     [--sin-presentar]  (dibuja aunque la ventana quede tapada)
##     [--solo-velo]  (lo que el velo le saca a la imagen, en gris: oclusión, mugre, bruma y fondo)
## Guarda <salida>/<vista>.png con la ventana del juego (1152x648) tal como sale, sin el HUD: el filtro
## final trabaja a la resolución de la ventana, así que no alcanza con la vista 3D.
const Ruta = preload("res://medicion/dias_dev.gd")

## Las horas son filas del panel de «Ahora no» ([tramo, paso]): la noche del martes en la caja, el
## atardecer del miércoles y la tarde del martes. Vistas [nombre, desde, hacia] de cada tanda.
const HORAS := {
	"noche": ["mar_fijo", "suena"], "atardecer": ["mie_vuelta", "irma"], "tarde": ["mar_surtidor", "llegada"]
}
const NOCHE := [
	["1_shop_noche", Vector3(-.2, 1.7, 4.2), Vector3(0, 1.0, -4)],
	["2_playon_lluvia", Vector3(-3.4, 1.65, -5.4), Vector3(2.6, 1.5, -11.5)],
	["5_campo_noche", Vector3(-9, 1.65, -27), Vector3(-30, 2.4, -60)],
]
const ATARDECER := [["3_playon_atardecer", Vector3(-6.2, 1.65, -15.5), Vector3(1.5, 2.2, -7)]]
const TARDE := [
	["4_calle_tarde", Vector3(50, 1.65, 95), Vector3(51, 1.8, 60)],
	["8_shop_tarde", Vector3(-4.2, 1.7, 3.4), Vector3(1.5, 1.1, -1.5)],
	["9_shop_fondo_tarde", Vector3(4.3, 1.6, 2.2), Vector3(-4, 1.15, 1.6)],
]
## Mariana parada bajo la marquesina y Nico a dos metros.
const PERSONA := Vector3(-1.6, 0, -8.2)

var j
var salida := "/tmp/aspecto"
var calidad := "Alta"
var solo := ""


func _initialize():
	salida = _arg("--salida", salida)
	calidad = _arg("--calidad", calidad)
	solo = _arg("--solo", "")
	if not salida.is_absolute_path():
		salida = ProjectSettings.globalize_path("res://").path_join(salida).simplify_path()
	DirAccess.make_dir_recursive_absolute(salida)
	# Con la ventana tapada macOS no deja dibujar: --sin-presentar dibuja igual, sin mostrarlo.
	if "--sin-presentar" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		RenderingServer.render_loop_enabled = false
		process_frame.connect(func(): RenderingServer.force_draw(false))
	# Las preferencias del jugador no se mezclan con las capturas.
	set_meta(&"tn_archivo_ajustes", "user://capturas_aspecto_%d.cfg" % OS.get_process_id())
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
	if j.vecinos:
		j.vecinos._alrededor(n.position)


func quiere(nombre: String) -> bool:
	return solo == "" or nombre.contains(solo)


func guardar(nombre: String):
	var img: Image = root.get_texture().get_image()
	if img.get_size() != Vector2i(1152, 648):
		img.resize(1152, 648, Image.INTERPOLATE_BILINEAR)
	var ruta := salida.path_join(nombre + ".png")
	img.save_png(ruta)
	print("  captura ", ruta)


func foto(z: Array, espera := 24):
	if not quiere(z[0]):
		return
	camara(z[1], z[2])
	await cuadros(espera)
	# Para afinar: --filtro revelado=1,vineta=.18 pisa parámetros del revelado en esta corrida.
	for par in _arg("--filtro", "").split(",", false):
		var kv := par.split("=")
		get_nodes_in_group(&"aspecto").map(func(a): a.filtro.poner({kv[0]: float(kv[1])}))
	await cuadros(3)
	guardar(z[0])


## Salta a una hora de la campaña y deja el mundo quieto: sin HUD, sin relámpagos, sin la gente del tramo
## y con la lluvia clavada.
func hora(id: String, lluvia: float):
	Ruta.iniciar(j, _escena(id))
	await create_timer(1.0).timeout
	j.prueba = true
	j.poner_pausa(false)
	j.hud.hide()
	j.ui.limpiar()
	for actor in j.gente._actores:
		j.gente.ocultar(actor)
	# El mouse de quien esté usando la máquina no mueve la cámara de las capturas.
	j.set_process_input(false)
	j.set_process_unhandled_input(false)
	j.clima.rayos_automaticos = false
	j.clima._pulsos.clear()
	j.clima._pendientes.clear()
	j.clima.destello = 0.
	j.clima.intensidad = lluvia
	j.clima.meta = lluvia


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await process_frame
	j = current_scene
	j.ajustes.calidad(calidad)
	var look := _arg("--aspecto", "")
	if look != "":
		get_nodes_in_group(&"aspecto").map(func(a): a.elegir(look))
	if "--solo-velo" in OS.get_cmdline_user_args():
		get_nodes_in_group(&"aspecto").map(func(a): a.aire.mat_velo.set_shader_parameter("ver", 1.))
	# Para afinar: --aire fuerza_mugre=0 cambia una propiedad del aire en esta corrida.
	var ajuste := _arg("--aire", "").split("=")
	if ajuste.size() == 2:
		get_nodes_in_group(&"aspecto").map(func(a): a.aire.set(ajuste[0], float(ajuste[1])))
	await create_timer(1.5).timeout
	await hora("noche", .9)
	for z in NOCHE:
		await foto(z)
	if quiere("6_personaje_noche"):
		await persona()
	if quiere("7_objeto_cerca"):
		await objeto()
	await hora("atardecer", 0.)
	for z in ATARDECER:
		await foto(z)
	await hora("tarde", 0.)
	for z in TARDE:
		await foto(z)
	if "--menu" in OS.get_cmdline_user_args():
		# La ficha Imagen de Ajustes, con el selector de aspecto y la barra de intensidad.
		j.ajustes.abrir()
		j.ajustes.mostrar_ficha("imagen")
		await cuadros(6)
		guardar("ajustes_imagen")
		j.ajustes.cerrar()
	await create_timer(.5).timeout
	await j.apagar_audio_de_prueba()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(get_meta(&"tn_archivo_ajustes")))
	print("CAPTURAS OK · ", salida)
	quit(0)


## Mariana quieta bajo la marquesina, de noche, mirando a Nico desde dos metros.
func persona():
	j.gente.ubicar("mariana", PERSONA, -2.2)
	camara(PERSONA + Vector3(-1.62, 1.6, -1.18), PERSONA + Vector3(0, 1.42, 0))
	j.gente.mirar("mariana", j.nico.cam)
	await create_timer(2.5).timeout
	await cuadros(4)
	guardar("6_personaje_noche")
	j.gente.ocultar("mariana")


## El mate en la mano, mirado de cerca en la caja con los tubos prendidos.
func objeto():
	camara(Vector3(-.2, 1.6, 1.6), Vector3(1.6, 1.25, -3.6))
	await cuadros(6)
	var b: RigidBody3D = j.mate.mate
	b.global_position = j.nico.cam.global_position + j.nico.cam.global_basis * Vector3(0, -.1, -.6)
	j.objetos.agarrar(b)
	await create_timer(.6).timeout
	j.objetos.inspeccionar(true)
	await create_timer(1.4).timeout
	await cuadros(4)
	for a in get_nodes_in_group(&"aspecto"):
		if a.armada:
			var con := b.find_children("*", "MeshInstance3D", true, false).filter(
				func(n): return n.material_overlay == a.aire.mat_borde
			)
			print("  recorte: %d mallas, fuerza %.2f" % [con.size(), a.aire.mat_borde.get_shader_parameter("fuerza")])
	guardar("7_objeto_cerca")
	j.objetos.inspeccionar(false)
	j.objetos.soltar()
	await create_timer(.3).timeout


func _arg(nombre: String, defecto: String) -> String:
	var args := OS.get_cmdline_user_args()
	var i := args.find(nombre)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else defecto


func _escena(id: String) -> int:
	var fila: Array = HORAS[id]
	for i in Ruta.ESCENAS.size():
		if Ruta.ESCENAS[i][0] == fila[0] and Ruta.ESCENAS[i][1] == fila[1]:
			return i
	return -1
