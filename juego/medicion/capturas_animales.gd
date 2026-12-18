extends SceneTree
## Capturas de los animales (animales.gd) para revisar los rigs y las poses: caballos a soga, vacas contra el
## alambrado y mirando el mismo punto, gallinas, gatos, cotorras en vuelo y un conejo cruzando.
## Con ventana: --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --script res://medicion/capturas_animales.gd -- --salida <carpeta>
const Copy = preload("res://copy.gd")
var j
var a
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


## Mueve a Nico y deja correr a los animales `segundos` antes de mirar.
func simular(desde: Vector3, segundos: float):
	j.nico.position = Vector3(desde.x, 0, desde.z)
	j.nico.velocity = Vector3.ZERO
	for k in ceili(segundos * 30.0):
		if k % 6 == 0:
			j.cercania.barrer()
		a._process(1.0 / 30.0)


func foto(nombre: String, desde: Vector3, hacia: Vector3, campo := 50.0):
	var n = j.nico
	n.position = Vector3(desde.x, 0, desde.z)
	n.altura = desde.y
	n.cam.position = Vector3.UP * desde.y
	var rumbo: Vector3 = hacia - desde
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	n.cam.fov = campo
	j.cercania.barrer()
	await cuadros(10)
	var img: Image = j.vista.get_texture().get_image()
	img.resize(img.get_width() * 2, img.get_height() * 2, Image.INTERPOLATE_BILINEAR)
	var ruta := salida.path_join("animales_" + nombre + ".png")
	img.save_png(ruta)
	print("  captura ", ruta)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await process_frame
	j = current_scene
	j.ui.aceptada.emit(j.ui.opciones.find(Copy.t("menu.inicio")))
	while j.carga:
		await process_frame
	if j.ui.modo == "corte":
		j.desvio.seguir()
	await create_timer(1.0).timeout
	j.prueba = true
	j.poner_pausa(false)
	j.hud.hide()
	a = j.animales
	a.set_process(false)
	j.cercania.armar_pendientes()
	j.nico.cam.make_current()
	simular(Vector3(31, 0, -47), 6)
	await foto("caballos", Vector3(31, 1.6, -49), Vector3(32, 1.0, -60))
	var b = a.grupos.caballos.bichos[0]
	await foto("caballo_cerca", b.n.position + Vector3(2.5, 1.5, 2.5), b.n.position + Vector3(0, 1.1, 0), 55.0)
	simular(Vector3(100, 0, -25), 70)
	await foto("vacas_alambrado", Vector3(100, 1.6, -25), Vector3(100, 1.0, -34), 60.0)
	j.clima.intensidad = .95
	simular(Vector3(80, 0, -45), 70)
	a.vacas_mirar(Vector3(92, 0, -68), 60)
	simular(Vector3(80, 0, -45), 9)
	j.clima.intensidad = .3
	await foto("vacas_mirando", Vector3(103, 1.6, -38), Vector3(96, 1.0, -46), 60.0)
	a.vacas_soltar()
	simular(Vector3(52, 0, 9), 2)
	await foto("gallinas_gato", Vector3(52.5, 1.6, 9.5), Vector3(59, .4, 15), 60.0)
	simular(Vector3(12, 0, -10), 2)
	await foto("gato_contenedor", Vector3(12, 1.6, -10), Vector3(14.6, 1.0, -5.3), 50.0)
	var gato = a.grupos.gatos.bichos[0]
	await foto("gato_cerca", gato.n.position + Vector3(-.9, .5, -1.1), gato.n.position + Vector3(0, .2, 0), 50.0)
	var gallina = a.grupos.gallinas.bichos[0]
	await foto(
		"gallina_cerca", gallina.n.position + Vector3(-1.2, .7, -1.2), gallina.n.position + Vector3(0, .2, 0), 50.0
	)
	var vaca = a.grupos.vacas.bichos[3]
	await foto("vaca_cerca", vaca.n.position + Vector3(3.5, 1.5, 2.5), vaca.n.position + Vector3(0, .9, 0), 55.0)
	var centro: Vector3 = a.arboledas[a.bandada.arboleda].centro
	simular(centro + Vector3(6, 0, 4), 1.2)
	await foto("cotorras", centro + Vector3(10, 1.6, 8), centro + Vector3(0, 8, 0), 70.0)
	j.nico.position = Vector3(50, 0, 0)
	j.nico.rotation.y = PI
	j.nico.cam.rotation = Vector3.ZERO
	j.cercania.barrer()
	a.soltar_conejo()
	for k in 30:
		a._process(1.0 / 30.0)
	await foto("conejo", Vector3(50, 1.6, 0), Vector3(50, .3, 12), 50.0)
	j.sonido.apagar()
	await create_timer(.2).timeout
	quit(0)
