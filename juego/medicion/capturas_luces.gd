extends SceneTree
## Capturas de cada zona para revisar la luz: glow, tono, neón, charcos y reflejos (luces.gd).
## Con ventana: --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --fixed-fps 30
##   --script res://medicion/capturas_luces.gd -- --salida <carpeta> [--calidad Alta|Media|Baja] [--prefijo antes_]
## Con `-- --sin-luces` el juego arranca sin luces.gd: sirve de «antes» para comparar.
const Ruta = preload("res://medicion/desvio_dev.gd")
const Escenas = preload("res://escenas_dev.gd")

var j
var salida := "/tmp/luces"
var prefijo := ""
var calidad := ""


func _initialize():
	var args := OS.get_cmdline_user_args()
	for i in args.size() - 1:
		if args[i] == "--salida":
			salida = args[i + 1]
		if args[i] == "--prefijo":
			prefijo = args[i + 1]
		if args[i] == "--calidad":
			calidad = args[i + 1]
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
	n.altura = desde.y
	n.cam.position = Vector3.UP * desde.y
	var rumbo: Vector3 = hacia - desde
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	j.adentro = j.interior(n.position)


func guardar(nombre: String):
	var img: Image = j.vista.get_texture().get_image()
	img.resize(img.get_width() * 2, img.get_height() * 2, Image.INTERPOLATE_NEAREST)
	var ruta := salida.path_join(prefijo + nombre + ".png")
	img.save_png(ruta)
	print("  captura ", ruta)
	if "--espejo" in OS.get_cmdline_user_args() and j.get("luces") != null and j.luces.reflejo_activo:
		j.luces.espejo.get_texture().get_image().save_png(salida.path_join(prefijo + nombre + "_espejo.png"))


func foto(nombre: String, desde: Vector3, hacia: Vector3, espera := 12):
	camara(desde, hacia)
	await cuadros(espera)
	guardar(nombre)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await process_frame
	j = current_scene
	# Por Ajustes, como el selector: así también cambian multimuestreo, escala, sombras y lluvia.
	var nombres := {"alto": "Alta", "medio": "Media", "bajo": "Baja"}
	if calidad != "":
		j.ajustes.calidad(nombres.get(calidad.to_lower(), calidad))
	# Para afinar el tono sin recompilar: --exp 1.2 --tono aces|agx|filmic --blanco 6 --glow .5
	if j.get("luces") != null:
		var e: Environment = j.luces.env
		var tonos := {
			"aces": Environment.TONE_MAPPER_ACES,
			"agx": Environment.TONE_MAPPER_AGX,
			"filmic": Environment.TONE_MAPPER_FILMIC
		}
		e.tonemap_mode = tonos.get(_arg("--tono", ""), e.tonemap_mode)
		e.tonemap_exposure = float(_arg("--exp", str(e.tonemap_exposure)))
		e.tonemap_white = float(_arg("--blanco", str(e.tonemap_white)))
		e.glow_intensity = float(_arg("--glow", str(e.glow_intensity)))
	# La portada con su primer plano, ya asentada.
	await create_timer(3.0).timeout
	await cuadros(2)
	guardar("portada")
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	while j.carga:
		await process_frame
	await create_timer(1.0).timeout
	j.prueba = true
	j.poner_pausa(false)
	j.hud.hide()
	j.clima.forzar("lluvia", 600.0)
	j.clima.intensidad = .5
	await foto("shop", Vector3(-.2, 1.7, 4.2), Vector3(0, 1.0, -4))
	await foto("vidriera", Vector3(2.6, 1.65, -8.6), Vector3(2.2, 1.0, -4))
	await foto("playon", Vector3(.3, 1.7, -5.6), Vector3(2.0, 1.0, -12))
	await foto("playon_charcos", Vector3(-2.4, 1.6, -4.9), Vector3(1.5, .2, -9.5))
	await foto("marquesina", Vector3(1.5, 1.6, -16.5), Vector3(0, 2.6, -9))
	await foto("totem", Vector3(-6.5, 1.6, -10.5), Vector3(-12, 4.0, -15))
	await foto("deposito", Vector3(6.0, 1.7, 4.0), Vector3(8.4, 1.6, 2.0))
	await foto("bano", Vector3(10.0, 1.7, -1.6), Vector3(11.5, 1.0, -3.5))
	await foto("bano_cartel", Vector3(10.2, 1.6, 2.2), Vector3(10.5, 2.5, -.8))
	await foto("gomeria", Vector3(-9.5, 1.7, -3.5), Vector3(-13.5, 1.6, 3.0))
	await foto("afueras", Vector3(-2, 1.7, -17), Vector3(10, 1.2, -30))
	# El clímax: tormenta entera y un relámpago cercano en su pico.
	Ruta.iniciar(j, _escena("amenaza"), true, false)
	await create_timer(1.0).timeout
	j.prueba = true
	j.hud.hide()
	j.clima.forzar("tormenta", 600.0)
	j.clima.intensidad = 1.0
	await foto("climax_caja", Vector3(-.2, 1.7, 4.2), Vector3(0, 1.0, -4))
	await foto("climax_playon", Vector3(.3, 1.7, -5.6), Vector3(2.0, 1.0, -12))
	j.clima.relampago(true)
	await cuadros(3)
	guardar("climax_relampago")
	await create_timer(1.0).timeout
	await j.apagar_audio_de_prueba()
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
