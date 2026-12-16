extends SceneTree
## Los cinco personajes en reposo y en charla, una tira de cuadros de una charla y el costo de animarlos.
## Con ventana y sin vsync:
##   --windowed --resolution 1152x648 --audio-driver Dummy --script res://medicion/capturas_personajes.gd -- --salida <carpeta> [--prefijo antes_] [--solo-medir]
var j
var salida := "/tmp/turno_personajes"
var prefijo := ""
var solo_medir := false
const GENTE := ["sergio", "mariana", "hombre", "ruben", "cliente"]
const NOMBRES := {"cliente": "camionero"}
const LINEA := "Mirá, pibe, no te hagas problema. Si pasa algo… llamás al fijo, ¿sí? Yo estoy acá atrás."
const LUGAR := Vector3(1.0, 0, -1.2)
const YAW := -.21


func _initialize():
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--salida" and i + 1 < args.size():
			salida = args[i + 1]
		if args[i] == "--prefijo" and i + 1 < args.size():
			prefijo = args[i + 1]
	solo_medir = "--solo-medir" in args
	DirAccess.make_dir_recursive_absolute(salida)
	call_deferred("ejecutar")


func cuadros(n: int):
	for i in n:
		await process_frame
	await RenderingServer.frame_post_draw


func imagen() -> Image:
	var img: Image = j.vista.get_texture().get_image()
	img.resize(img.get_width() * 2, img.get_height() * 2, Image.INTERPOLATE_NEAREST)
	return img


func guardar(nombre: String, img: Image = null):
	if img == null:
		img = imagen()
	var ruta := salida.path_join(prefijo + nombre + ".png")
	img.save_png(ruta)
	print("  captura ", ruta)


func mirar_a(punto: Vector3, fov: float):
	var hacia: Vector3 = punto - j.nico.cam.global_position
	j.nico.rotation.y = atan2(-hacia.x, -hacia.z)
	j.nico.cam.rotation = Vector3(atan2(hacia.y, Vector2(hacia.x, hacia.z).length()), 0, 0)
	j.nico.cam.fov = fov


func decir(id: String):
	j.historia.quien = id
	j.gente.hablando(id, true)
	j.ui.dialogo(NOMBRES.get(id, id), LINEA, ["…"], "ruben")


func callar(id: String):
	j.gente.hablando(id, false)
	j.historia.quien = ""
	j.ui.limpiar()
	j.hud.visible = false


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
	j.hud.visible = false
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var g = j.gente
	if not solo_medir:
		for id in GENTE:
			await personaje(id)
		await tira("sergio")
	await medir()
	j.sonido.apagar()
	await create_timer(.2).timeout
	quit(0)


func personaje(id: String):
	var g = j.gente
	for k in GENTE:
		g.ocultar(k)
	var nombre: String = NOMBRES.get(id, id)
	# Reposo: cuerpo entero, sin mirarlo, después de unos segundos de estar ahí parado.
	g.ubicar(id, LUGAR, YAW)
	j.nico.position = LUGAR + Vector3(sin(YAW), 0, cos(YAW)) * 2.7 + Vector3(.5, .02, 0)
	j.nico.velocity = Vector3.ZERO
	mirar_a(LUGAR + Vector3(0, .95, 0), 50)
	await create_timer(6.0).timeout
	await cuadros(2)
	guardar(nombre + "_reposo")
	# De cuerpo entero hablándole a Nico: los gestos de cada uno.
	g.mirar(id, j.nico.cam)
	decir(id)
	await create_timer(1.6).timeout
	await cuadros(1)
	guardar(nombre + "_gestos")
	callar(id)
	g.mirar(id, null)
	# Charla: Nico enfrente, la cámara de conversación y una línea que se escribe.
	j.nico.position = Vector3(.82, .02, -.35)
	j.nico.cam.fov = j.nico.campo_visual
	j.conversacion.empezar(id)
	await create_timer(2.0).timeout
	await cuadros(2)
	guardar(nombre + "_escucha")
	decir(id)
	await create_timer(1.1).timeout
	await cuadros(1)
	guardar(nombre + "_habla")
	await create_timer(3.0).timeout
	callar(id)
	j.conversacion.cortar()


## Doce cuadros cada 0,2 s de una charla, en una sola imagen de 4×3.
func tira(id: String):
	var g = j.gente
	for k in GENTE:
		g.ocultar(k)
	g.ubicar(id, LUGAR, YAW)
	j.nico.position = Vector3(.82, .02, -.35)
	j.conversacion.empezar(id)
	await create_timer(1.6).timeout
	decir(id)
	var hoja: Image
	for i in 12:
		await create_timer(.2).timeout
		await cuadros(1)
		var img: Image = j.vista.get_texture().get_image()
		# Recorte alrededor de la cara, al doble.
		var centro: Vector2 = j.nico.cam.unproject_position(g.cabeza_global(id))
		var w := 200
		var h := 150
		var esquina := Vector2i(
			clampi(int(centro.x) - w / 2, 0, img.get_width() - w),
			clampi(int(centro.y) - h / 2, 0, img.get_height() - h)
		)
		var corte := img.get_region(Rect2i(esquina, Vector2i(w, h)))
		corte.resize(w * 2, h * 2, Image.INTERPOLATE_NEAREST)
		w *= 2
		h *= 2
		if hoja == null:
			hoja = Image.create(w * 4, h * 3, false, corte.get_format())
		hoja.blit_rect(corte, Rect2i(Vector2i.ZERO, corte.get_size()), Vector2i((i % 4) * w, (i / 4) * h))
	guardar(NOMBRES.get(id, id) + "_tira", hoja)
	callar(id)
	j.conversacion.cortar()


## Dos personajes en cuadro, uno hablando: ms por cuadro y lo que se lleva personas.gd.
func medir():
	var g = j.gente
	for k in GENTE:
		g.ocultar(k)
	g.ubicar("sergio", LUGAR + Vector3(-.45, 0, 0), YAW)
	g.ubicar("mariana", LUGAR + Vector3(.45, 0, 0), YAW)
	j.nico.position = LUGAR + Vector3(0, .02, 2.4)
	mirar_a(LUGAR + Vector3(0, 1.2, 0), 60)
	g.mirar("mariana", j.nico.cam)
	g.set_process(false)
	var tiempos := []
	var propios := []
	var antes := Time.get_ticks_usec()
	var t := 0.0
	var hablando := false
	while t < 10.0:
		await process_frame
		var ahora := Time.get_ticks_usec()
		var dt := (ahora - antes) / 1e6
		antes = ahora
		t += dt
		# Ciclo de charla: 2,5 s hablando, 1,5 escuchando.
		var toca := fmod(t, 4.0) < 2.5
		if toca != hablando:
			hablando = toca
			if hablando:
				decir("mariana")
			else:
				callar("mariana")
		var ini := Time.get_ticks_usec()
		g._process(dt)
		var fin := Time.get_ticks_usec()
		if t > 1.0:
			tiempos.append(dt * 1000.0)
			propios.append((fin - ini) / 1000.0)
	g.set_process(true)
	callar("mariana")
	tiempos.sort()
	propios.sort()
	var media := 0.0
	for x in tiempos:
		media += x
	media /= tiempos.size()
	var media_p := 0.0
	for x in propios:
		media_p += x
	media_p /= propios.size()
	print(
		(
			"MEDICIÓN personajes | cuadros=%d  ms medio=%.3f  p50=%.3f  p95=%.3f  personas.gd medio=%.4f ms  p95=%.4f ms"
			% [
				tiempos.size(),
				media,
				tiempos[tiempos.size() / 2],
				tiempos[int(tiempos.size() * .95)],
				media_p,
				propios[int(propios.size() * .95)]
			]
		)
	)
