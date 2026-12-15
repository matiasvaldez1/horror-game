extends SceneTree
## La caja de diálogo con cada persona: línea corta, línea larga de tres renglones, dos o tres
## respuestas, la letra Grande y una charla en el clímax. Captura la ventana entera (HUD incluido).
## Con ventana: --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --fixed-fps 30
## --script res://medicion/capturas_dialogos.gd -- --salida <carpeta> [--prefijo antes_]
const Copy = preload("res://copy.gd")
const Escenas = preload("res://escenas_dev.gd")
var j
var salida := "/tmp"
var prefijo := ""


func _initialize():
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--salida" and i + 1 < args.size():
			salida = args[i + 1]
		if args[i] == "--prefijo" and i + 1 < args.size():
			prefijo = args[i + 1]
	DirAccess.make_dir_recursive_absolute(salida)
	set_meta(&"tn_archivo_ajustes", "user://capturas_dialogos_%d.cfg" % OS.get_process_id())
	call_deferred("ejecutar")


func cuadros(n: int):
	for i in n:
		await process_frame
	await RenderingServer.frame_post_draw


func guardar(nombre: String):
	var img: Image = root.get_texture().get_image()
	var tam := DisplayServer.window_get_size()
	var ruta := salida.path_join("%s%dx%d_%s.png" % [prefijo, tam.x, tam.y, nombre])
	img.save_png(ruta)
	print("  captura ", ruta)


func t(clave: String) -> String:
	return Copy.t(clave)


## Abre la línea, deja que la cámara encuadre, completa el texto y saca la foto.
func charla(nombre: String, accion: String, quien: String, linea: String, opciones: Array, actor: String):
	j.historia.hablar(accion, quien, linea, opciones, actor)
	await create_timer(1.3).timeout
	j.ui.completar()
	await create_timer(.3).timeout
	if j.pausa:
		j.poner_pausa(false)
	await cuadros(2)
	guardar(nombre)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	# Sin pausa al perder el foco y sin que el mouse incline la cámara.
	j.prueba = true
	await create_timer(.5).timeout
	var h = j.historia
	# Sergio en el relevo, del otro lado del mostrador.
	Escenas.iniciar(j, 1, true, false)
	j.nico.position = Vector3(.1, .02, 2.9)
	await create_timer(.6).timeout
	await charla(
		"sergio_corta", "rel_x", t("quien.sergio"), t("relevo.cualquier_cosa_fijo"), [t("relevo.rel_fijo.r1")], "sergio"
	)
	var larga: String = t("relevo.rel_caja") + " " + t("relevo.rel_lista")
	var dos := [t("relevo.rel_mate.r1"), t("relevo.rel_mate.r2")]
	await charla("sergio_larga", "rel_x", t("quien.sergio"), larga, dos, "sergio")
	j.hud.reescalar(j, j.hud.ESCALAS["Grande"])
	await charla("sergio_larga_grande", "rel_x", t("quien.sergio"), larga, dos, "sergio")
	j.hud.reescalar(j, j.hud.ESCALAS["Normal"])
	h.jugar()
	j.gente.ocultar("sergio")
	# Mariana en el mostrador, con el favor del despertador.
	Escenas.iniciar(j, 5, true, false)
	await create_timer(1.0).timeout
	await charla("mariana_corta", "favor_x", t("quien.mariana"), t("mariana.favor"), [t("mariana.favor.r1")], "mariana")
	var tres := [t("mariana.chapa.r1"), t("mariana.chapa.r2"), t("mariana.chapa.r3")]
	await charla("mariana_tres", "chapa_x", t("quien.mariana"), t("mariana.taller"), tres, "mariana")
	h.jugar()
	# Rubén en la puerta de servicio, con los envases.
	Escenas.iniciar(j, 6, true, false)
	Escenas.abrir(j, "servicio")
	await create_timer(1.0).timeout
	var envases := [t("ruben.envases.r1")]
	await charla("ruben", "envases_x", t("quien.ruben"), t("ruben.envases"), envases, "ruben")
	h.jugar()
	# El hombre en la ventanilla, a las 03:17.
	Escenas.iniciar(j, 11, true, false)
	await create_timer(1.0).timeout
	var agua := [t("madrugada.agua.r1"), t("madrugada.agua.r2"), t("madrugada.agua.r3")]
	await charla("hombre_tres", "agua_x", t("quien.hombre"), t("madrugada.agua"), agua, "hombre")
	var termo: String = t("madrugada.termo.callado") + " " + t("madrugada.buscar")
	await charla("hombre_larga", "termo_x", t("quien.hombre"), termo, [t("madrugada.termo.r1")], "hombre")
	# El caso más alto: la línea larga, tres respuestas y letra Grande. La cara tiene que quedar libre.
	j.hud.reescalar(j, j.hud.ESCALAS["Grande"])
	await charla("hombre_larga_grande", "termo_x", t("quien.hombre"), termo, agua, "hombre")
	j.hud.reescalar(j, j.hud.ESCALAS["Chico"])
	await charla("hombre_larga_chica", "termo_x", t("quien.hombre"), termo, agua, "hombre")
	j.hud.reescalar(j, j.hud.ESCALAS["Normal"])
	# Con la pausa encima: la caja se esconde y quedan las barras detrás del menú.
	j.poner_pausa(true)
	await cuadros(3)
	guardar("hombre_pausa")
	j.poner_pausa(false)
	h.jugar()
	# El camionero del otro lado de la ventanilla, en la hora muerta.
	Escenas.iniciar(j, 7, true, false)
	j.gente.ubicar("cliente", h.VIDRIO, 0)
	Escenas.mover(j, "Ventanilla")
	await create_timer(1.0).timeout
	var pedido := [t("camionero.cli_pedido.r1")]
	await charla("camionero", "cli_x", t("quien.camionero"), t("camionero.cli_pedido"), pedido, "cliente")
	h.jugar()
	j.gente.ocultar("cliente")
	# El clímax: dos golpes en la chapa y el fijo con tres números.
	Escenas.iniciar(j, 16, true, false)
	await create_timer(1.0).timeout
	var golpes := [t("madrugada.dos_golpes.r1")]
	await charla("climax_golpes", "golpes_x", t("quien.voz_otro_lado_chapa"), t("madrugada.dos_golpes"), golpes, "")
	var marcar := [t("madrugada.marcar.r1"), t("madrugada.marcar.r2"), t("madrugada.marcar.r3")]
	await charla("climax_fijo", "marcar_x", t("quien.fijo"), t("madrugada.marcar"), marcar, "")
	# A mitad de escritura.
	h.hablar("termo_x", t("quien.mariana_telefono"), t("madrugada.llave"), [t("madrugada.llave.r1")], "")
	await create_timer(1.1).timeout
	await cuadros(1)
	guardar("climax_escribiendo")
	h.jugar()
	await j.apagar_audio_de_prueba()
	quit(0)
