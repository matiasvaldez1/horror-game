extends SceneTree
## Dirección de cámara con imagen: los seis planos de la portada, el plano de entrada a la noche (abre,
## medio, cierre y la caja), el plano de cada final y el primer cartel. Arma además una hoja de contacto.
## Sirve también en un export release (sin «Panel de desarrollo»):
## <juego> --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy
## --script res://medicion/capturas_camara.gd -- --salida <carpeta>
## Además cuenta, por tramo, cuántos segundos seguidos la vista estuvo negra sin fundido (tope 1,5 s).
const Copy = preload("res://copy.gd")
const Escenas = preload("res://escenas_dev.gd")
var j
var salida := "/tmp/turno_camara"
var fotos: Array[String] = []
var negro_seguido := 0.0
var peor_negro := 0.0
var fallos := 0


func _initialize():
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--salida" and i + 1 < args.size():
			salida = args[i + 1]
	DirAccess.make_dir_recursive_absolute(salida)
	set_meta(&"tn_archivo_ajustes", "user://capturas_camara_%d.cfg" % OS.get_process_id())
	call_deferred("ejecutar")


func guardar(nombre: String):
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	var ruta := salida.path_join(nombre + ".png")
	img.save_png(ruta)
	fotos.append(ruta)
	print("  captura ", ruta)


## Espera mirando la pantalla: un cuadro casi negro entero (sin fundido en curso) suma al tramo negro.
func mirar(segundos: float):
	var fin := Time.get_ticks_msec() + int(segundos * 1000.0)
	var antes := Time.get_ticks_msec()
	while Time.get_ticks_msec() < fin:
		await RenderingServer.frame_post_draw
		if j.pausa:
			j.poner_pausa(false)
		var ahora := Time.get_ticks_msec()
		var paso := (ahora - antes) / 1000.0
		antes = ahora
		var img: Image = root.get_texture().get_image()
		img.resize(48, 27, Image.INTERPOLATE_BILINEAR)
		var luz := 0.0
		for y in 27:
			for x in 48:
				luz = maxf(luz, img.get_pixel(x, y).get_luminance())
		if luz < .035:
			negro_seguido += paso
		else:
			negro_seguido = 0.0
		peor_negro = maxf(peor_negro, negro_seguido)
		await process_frame


func tramo(nombre: String):
	print("NEGRO | ", nombre, " | peor tramo negro sin imagen %.2f s" % peor_negro)
	if peor_negro > 1.5:
		printerr("FALLÓ ", nombre, ": más de 1,5 s de negro")
		fallos += 1
	peor_negro = 0.0
	negro_seguido = 0.0


func hoja():
	var columnas := 4
	var ancho := 288
	var alto := 162
	var filas := ceili(fotos.size() / float(columnas))
	var lamina := Image.create(ancho * columnas, alto * filas, false, Image.FORMAT_RGB8)
	for i in fotos.size():
		var img := Image.load_from_file(fotos[i])
		img.convert(Image.FORMAT_RGB8)
		img.resize(ancho, alto, Image.INTERPOLATE_LANCZOS)
		lamina.blit_rect(img, Rect2i(0, 0, ancho, alto), Vector2i((i % columnas) * ancho, (i / columnas) * alto))
	lamina.save_png(salida.path_join("hoja.png"))
	print("  hoja ", salida.path_join("hoja.png"))


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	j.historia.ritmo = ""
	j.historia.partida = "user://capturas_camara_%d.cfg" % OS.get_process_id()
	print("VERSIÓN ", ProjectSettings.get_setting("application/config/version"), "  debug=", OS.is_debug_build())
	await create_timer(1.5).timeout
	var t = j.titulo
	for i in t.PLANOS.size():
		t.indice = i - 1
		t._siguiente()
		t.t = t.PLANOS[i].dur * .55
		await create_timer(.4).timeout
		await guardar("portada_%d_%s" % [i + 1, t.PLANOS[i].id])
	# Del relato a la caja: el plano de Nico llegando.
	var h = j.historia
	h.ensayo = true
	h.elegir_modo(Copy.t("portada.empezar_historia"))
	await create_timer(1.0).timeout
	await guardar("intro_relato")
	j.ui._cerrar_relato()
	j.ui.relato_fin.emit()
	await mirar(.2)
	await guardar("intro_0_fundido")
	await mirar(1.3)
	await guardar("intro_1_abre")
	await mirar(3.2)
	await guardar("intro_2_medio")
	await mirar(4.2)
	await guardar("intro_3_cierra")
	await mirar(2.4)
	await guardar("intro_4_caja")
	tramo("intro")
	for caso in [["seguir", "", 20], ["amanecer", "comisaria", 19], ["amanecer", "mariana", 19]]:
		Escenas.iniciar(j, caso[2], true, false)
		await mirar(1.0)
		h.pidio = caso[1]
		h.terminar(caso[0])
		var id: String = j.plano_final.id
		await mirar(2.6)
		await guardar("final_%s_1" % id)
		await mirar(3.4)
		await guardar("final_%s_2" % id)
		while j.ui.modo != "corte":
			await mirar(.1)
		await mirar(1.2)
		await guardar("final_%s_cartel" % id)
		tramo("final " + id)
	hoja()
	print("CÁMARA CAPTURAS | fallos=", fallos)
	j.sonido.apagar()
	quit(fallos)
