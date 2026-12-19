extends SceneTree
## Cuánto cuesta prender y apagar las linternas (linterna.gd, persecucion.gd), con ventana y sin vsync:
##   "./Jugar El Desvío.command" --windowed --always-on-top --position 60,120 --resolution 1152x648
##     --audio-driver Dummy --script res://medicion/medir_linterna.gd -- [--calidad Baja] [--csv <ruta>]
##     [--capturas <carpeta>]
## Entra como el jugador (Empezar, con su carga y el recorrido de miradores), salta a la noche del martes
## y al apagón del sábado, y en cada lugar prende y apaga seis veces cada foco. Anota el peor cuadro de los
## doce que siguen a la primera vez (lo que sobra ahí es compilación) y a las demás. El tope es 30 ms.
## Después arranca la persecución y pasa por las cuatro arenas: el peor cuadro del segundo que sigue a cada
## entrada (el tope de una entrada de etapa, 50 ms). Sale con código 1 si algo se pasa.
## Con --capturas guarda la vista del juego con cada foco prendido, para revisar el cono y el haz.
const Ruta = preload("res://medicion/dias_dev.gd")
const Linterna = preload("res://linterna.gd")
const Arenas = preload("res://persecucion_arenas.gd")
const TOPE := 30.0
const ETAPA := 50.0
## [caso, tramo del panel, dónde mira Nico (pie y punto), foco ("nico", "julian" o "los_dos"), dónde va el
## de Julián (origen y punto) y si proyecta sombra ahí]
const CASOS := [
	["noche_salon_nico", "mar_ventanilla", [Vector3(-.2, .04, 4.2), Vector3(0, 1.0, -4)], "nico", [], false],
	["noche_playon_nico", "mar_ventanilla", [Vector3(.3, .04, -5.6), Vector3(2.0, 1.0, -12)], "nico", [], false],
	["apagon_salon_nico", "sab_estacion", [Vector3(-.2, .04, 4.2), Vector3(0, 1.0, -4)], "nico", [], false],
	[
		"apagon_salon_julian",
		"sab_estacion",
		[Vector3(-.2, .04, 4.2), Vector3(0, 1.0, -4)],
		"julian",
		[Vector3(-.9, 1.08, -2.4), Vector3(-.9, .8, 3.0)],
		false
	],
	[
		"apagon_salon_los_dos",
		"sab_estacion",
		[Vector3(-.2, .04, 4.2), Vector3(0, 1.0, -4)],
		"los_dos",
		[Vector3(2.7, 1.08, -2.4), Vector3(-3.5, .8, 1.0)],
		false
	],
	[
		"apagon_deposito_julian_sombra",
		"sab_estacion",
		[Vector3(6.0, .05, 1.2), Vector3(8.0, 1.0, 3.6)],
		"julian",
		[Vector3(5.6, 1.08, 2.6), Vector3(8.2, 1.0, 3.6)],
		true
	],
	[
		"apagon_patio_julian_sombra",
		"sab_estacion",
		[Vector3(9.6, .05, 7.5), Vector3(9.3, 1.0, 2.0)],
		"julian",
		[Vector3(9.3, 1.08, 2.4), Vector3(9.4, .6, 8.0)],
		true
	],
]
var j
var filas: Array = []
var excedidos := 0
var csv := ""
var capturas := ""
var _ajustes := "user://medir_linterna_%d.cfg" % OS.get_process_id()
var _mira := []
var _foco_en := []
## Mientras se recorren los ánimos de un día detrás de su placa, la placa no se pasa.
var _abriendo := false


func _initialize():
	set_meta(&"tn_archivo_ajustes", _ajustes)
	set_meta(&"tn_partida", _ajustes + ".partida")
	set_meta(&"tn_ritmo", _ajustes + ".ritmo")
	if DisplayServer.get_name() == "headless":
		printerr("Se necesita una ventana con renderizado.")
		quit(1)
		return
	csv = _arg("--csv", "")
	capturas = _arg("--capturas", "")
	if capturas != "" and not capturas.is_absolute_path():
		capturas = ProjectSettings.globalize_path("res://").path_join(capturas).simplify_path()
	if capturas != "":
		DirAccess.make_dir_recursive_absolute(capturas)
	call_deferred("ejecutar")


func _arg(nombre: String, defecto: String) -> String:
	var args := OS.get_cmdline_user_args()
	var i := args.find(nombre)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else defecto


func cuadros(n: int):
	for i in n:
		await process_frame


func ejecutar():
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var calidad := _arg("--calidad", "")
	if calidad != "":
		var cfg := ConfigFile.new()
		cfg.set_value("ajustes", "calidad", calidad)
		cfg.save(_ajustes)
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	j = current_scene
	if calidad != "":
		j.ajustes.calidad(calidad)
	await cuadros(60)
	j.historia.elegir_modo(preload("res://copy.gd").t("menu.inicio"))
	await process_frame
	while j.carga:
		await process_frame
	await cuadros(10)
	process_frame.connect(_sostener)
	print("  calidad ", j.ajustes.valores.calidad, " · sombras ", j.persecucion._sombras())
	var tramo := ""
	for caso in CASOS:
		if caso[1] != tramo:
			tramo = caso[1]
			await saltar(tramo)
		await medir(caso)
	await persecucion()
	_mira = []
	_foco_en = []
	if csv != "":
		var f := FileAccess.open(csv, FileAccess.WRITE)
		f.store_line("caso,primera_ms,resto_ms,tope_ms")
		for fila in filas:
			f.store_line("%s,%.1f,%.1f,%.0f" % fila)
	print("MEDICION %s · %d excedidos" % ["OK" if excedidos == 0 else "EXCEDIDA", excedidos])
	# Que la música y el resto del audio suelten lo que sonaba antes de salir.
	j.musica.callar()
	await cuadros(30)
	await j.apagar_audio_de_prueba()
	for sufijo in ["", ".partida", ".partida.dias", ".ritmo"]:
		if FileAccess.file_exists(_ajustes + sufijo):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(_ajustes + sufijo))
	quit(1 if excedidos else 0)


## Sin foco la ventana pausa el juego: acá no. Y Nico y el foco de Julián se quedan donde el caso los puso.
func _sostener():
	if j == null:
		return
	if j.pausa:
		j.poner_pausa(false)
	if j.ui.modo == "corte" and not _abriendo:
		j.desvio.seguir()
	if _mira.size() == 2:
		var n = j.nico
		n.position = _mira[0]
		n.velocity = Vector3.ZERO
		var rumbo: Vector3 = _mira[1] - (_mira[0] + Vector3.UP * n.altura)
		n.rotation.y = atan2(-rumbo.x, -rumbo.z)
		n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	if _foco_en.size() == 2:
		j.persecucion._mano.look_at_from_position(_foco_en[0], _foco_en[1])


func saltar(tramo: String):
	# Como en el juego (el cambio de día o Continuar): los ánimos del día se recorren detrás de su placa. Sin
	# esto, la primera vez de cada combinación de luces compilaba en la medición (200 ms en el depósito).
	var dia: int = preload("res://tramos.gd").dia(tramo)
	if not j.cercania.dias_hechos.has(dia) and not j.cercania.animos(dia, true).is_empty():
		_abriendo = true
		j.desvio._abrir_dia(dia)
		var tope := Time.get_ticks_msec() + 30000
		while not j.cercania.dias_hechos.has(dia) and Time.get_ticks_msec() < tope:
			await process_frame
		_abriendo = false
		if j.ui.modo == "corte":
			j.desvio.seguir()
	for i in Ruta.ESCENAS.size():
		if Ruta.ESCENAS[i][0] == tramo:
			Ruta.iniciar(j, i)
			break
	await cuadros(30)
	j.hud.aviso("")
	# La linterna grande: Nico la tiene, con pilas.
	j.desvio.datos.linterna = "tiene"
	j.desvio.datos.linterna_pilas = 1.0
	j.linterna.reponer(j.desvio.datos)
	# Que el salto termine de acomodarse (la placa, el elenco, la resolución dinámica) antes de medir.
	await create_timer(3.0).timeout


func prender(cual: String, valor: bool):
	if cual in ["nico", "los_dos"]:
		j.linterna.prender(valor)
	if cual in ["julian", "los_dos"]:
		j.persecucion.foco.visible = valor


## El peor de los cuadros que siguen a un cambio, en milisegundos.
func peor(n := 12) -> float:
	var mal := 0.0
	var antes := Time.get_ticks_usec()
	for i in n:
		await process_frame
		var ahora := Time.get_ticks_usec()
		mal = maxf(mal, (ahora - antes) / 1000.0)
		antes = ahora
	return mal


func medir(caso: Array):
	_mira = caso[2]
	_foco_en = caso[4]
	Linterna.sombrear(j.persecucion.foco, caso[5], j.persecucion._sombras())
	if caso[3] in ["nico", "los_dos"] and j.objetos.mano != j.linterna.cuerpo:
		j.objetos.agarrar(j.linterna.cuerpo)
	await create_timer(1.0).timeout
	var primera := 0.0
	var resto := 0.0
	for vez in 6:
		prender(caso[3], true)
		var ms: float = await peor()
		if vez == 0 and capturas != "":
			await RenderingServer.frame_post_draw
			var img: Image = j.vista.get_texture().get_image()
			img.resize(1152, 648, Image.INTERPOLATE_NEAREST)
			img.save_png(capturas.path_join(caso[0] + ".png"))
		prender(caso[3], false)
		ms = maxf(ms, await peor())
		if vez == 0:
			primera = ms
		else:
			resto = maxf(resto, ms)
	anotar(caso[0], primera, resto, TOPE)
	if j.objetos.mano:
		j.objetos.soltar(false)
	_foco_en = []
	Linterna.sombrear(j.persecucion.foco, false)


## Arrancar la persecución y pasar por las cuatro arenas: cada entrada es una entrada de etapa.
func persecucion():
	_mira = []
	var p = j.persecucion
	p.empezar(0)
	var entrada: float = await peor(30)
	var resto := 0.0
	for i in range(1, Arenas.ARENAS.size()):
		# Unos segundos de arena, con Julián ya a la vista, y a la que sigue.
		for k in 90:
			j.tick(1.0 / 30.0)
		await cuadros(20)
		if capturas != "" and p._presente:
			await RenderingServer.frame_post_draw
			var img: Image = j.vista.get_texture().get_image()
			img.resize(1152, 648, Image.INTERPOLATE_NEAREST)
			img.save_png(capturas.path_join("arena_%s.png" % Arenas.ARENAS[p.arena].id))
		if capturas != "" and p._presente and i == 1:
			# Y de cerca, desde el pasillo de la puerta: el vidrio de la linterna y el cono.
			_mira = [Vector3(1.8, .04, -1.2), p._pie() + Vector3.UP * 1.2]
			await cuadros(6)
			await RenderingServer.frame_post_draw
			var cerca: Image = j.vista.get_texture().get_image()
			cerca.resize(1152, 648, Image.INTERPOLATE_NEAREST)
			cerca.save_png(capturas.path_join("julian_en_el_vidrio.png"))
			_mira = []
		p.forzar("arena")
		resto = maxf(resto, await peor(45))
	anotar("persecucion_entradas", entrada, resto, ETAPA)
	p.limpiar()


func anotar(caso: String, primera: float, resto: float, tope: float):
	filas.append([caso, primera, resto, tope])
	var mal := primera > tope or resto > tope
	if mal:
		excedidos += 1
	print(
		(
			"  %-32s primera %6.1f ms · resto %6.1f ms · tope %.0f%s"
			% [caso, primera, resto, tope, "  EXCEDE" if mal else ""]
		)
	)
