extends SceneTree
## Diagnóstico de tirones: dónde se va el peor cuadro de cada momento. Con ventana y sin vsync:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy \
##     --script res://medicion/medir_tirones.gd -- [--calidad Baja] [--pasadas 2] [--csv <ruta>] [--sin-empezar]
## --sin-presentar dibuja en GPU aunque la ventana esté tapada, sin medir la presentación al escritorio.
## Para cada momento anota el peor cuadro y lo parte con las señales del servidor: «juego» va de
## process_frame a frame_pre_draw (scripts, animaciones, partículas de CPU), «dibujo» de frame_pre_draw a
## frame_post_draw (ahí Compatibility compila los sombreadores que faltan y sube mallas y texturas) y
## «resto» de frame_post_draw al cuadro siguiente (física, presentar, eventos). Cuenta también los nodos
## que aparecieron. (Los monitores de Performance llegan con un segundo de atraso y Compatibility no
## informa las compilaciones: por eso las señales.)
## Momentos: los saltos del panel F1 (dos pasadas: la segunda muestra lo que ya quedó compilado; antes de
## los de cada día se recorren sus ánimos de luz, como detrás de su placa), la
## noche en bici con el faro desde el playón hasta la cabina, la tormenta que se arma y el relámpago.
## Los cuadros que pasan detrás de la placa de un día (la marca `carga_dia` del árbol, ver
## medir_rendimiento.gd) no son tirones: los de más de 50 ms se suman en la columna `carga` y el momento
## se mira desde que la placa se va. Sin marca la columna queda en cero.
const Ruta = preload("res://medicion/dias_dev.gd")
## Recorrido nocturno en bici: [punto donde está Nico, hacia dónde mira].
const PASEO := [
	[Vector3(4.6, 0, -8.5), Vector3(4.6, 1.2, -20)],
	[Vector3(8.2, 0, -16), Vector3(30, 1.2, -19)],
	[Vector3(26, 0, -19), Vector3(52, 1.2, 20)],
	[Vector3(40, 0, 10), Vector3(52, 1.2, 40)],
	[Vector3(52, 0, 31), Vector3(80, 1.2, 33)],
	[Vector3(48, 0, 55), Vector3(44.85, 1.2, 62)],
	[Vector3(80, 0, 33), Vector3(112, 1.2, 33)],
	[Vector3(108, 0, 33), Vector3(113, 1.2, 35)],
	[Vector3(60, 0, 80), Vector3(52, 1.2, 84)],
]

var j
var filas := []
var csv := ""
var _ajustes := "user://medir_tirones_%d.cfg" % OS.get_process_id()
## Ningún momento puede congelar más que esto. Sale con 1 si alguno lo pasa.
const TIRON_MAX := 60.0
var sin_dibujar := []
## Marcas del cuadro en curso (µs): inicio del proceso, antes y después de dibujar.
var _proceso := 0
var _pre := 0
var _post := 0
var _dibujados := 0


func _initialize():
	set_meta(&"tn_archivo_ajustes", _ajustes)
	set_meta(&"tn_partida", _ajustes + ".partida")
	set_meta(&"tn_ritmo", _ajustes + ".ritmo")
	if DisplayServer.get_name() == "headless":
		printerr("Se necesita una ventana con renderizado.")
		quit(1)
		return
	csv = _arg("--csv", "")
	if "--sin-presentar" in OS.get_cmdline_user_args():
		RenderingServer.render_loop_enabled = false
		process_frame.connect(func(): RenderingServer.force_draw(false))
		print("Medición de GPU sin presentar cuadros al escritorio.")
	RenderingServer.frame_pre_draw.connect(func(): _pre = Time.get_ticks_usec())
	RenderingServer.frame_post_draw.connect(_tras_dibujar)
	call_deferred("ejecutar")


func _tras_dibujar():
	_post = Time.get_ticks_usec()
	_dibujados += 1


func _arg(nombre: String, defecto: String) -> String:
	var args := OS.get_cmdline_user_args()
	var i := args.find(nombre)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else defecto


## Mira `segundos` de cuadros después de `accion` y devuelve el peor partido en sus componentes.
func momento(nombre: String, accion: Callable, segundos := 1.2) -> Dictionary:
	await process_frame
	var inicio_dibujo := _dibujados
	var nodos := Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	var t0 := Time.get_ticks_usec()
	accion.call()
	var antes := Time.get_ticks_usec()
	var llamada := (antes - t0) / 1000.0
	# La acción ya figura en «llamada». Los componentes del cuadro se
	# miden desde el mismo instante que el intervalo total.
	_proceso = antes
	var peor := {"ms": 0.0}
	var lentos := 0
	var carga := 0.0
	var placa := 0.0
	var fin := t0 + int(segundos * 1e6)
	while Time.get_ticks_usec() < fin:
		await process_frame
		var ahora := Time.get_ticks_usec()
		if j.pausa:
			j.poner_pausa(false)
		var ms := (ahora - antes) / 1000.0
		antes = ahora
		if _carga_dia() and placa < 8000.0:
			placa += ms
			if ms >= 50.0:
				carga += ms
			fin = ahora + int(segundos * 1e6)
			_proceso = ahora
			continue
		if ms >= 50.0:
			lentos += 1
		# Lo que se dibujó en este intervalo: el proceso que empezó en _proceso, el dibujo y lo que siguió.
		if ms > peor.ms and _pre >= _proceso and _post >= _pre:
			peor = {
				"ms": ms,
				"juego": (_pre - _proceso) / 1000.0,
				"dibujo": (_post - _pre) / 1000.0,
				"resto": (ahora - _post) / 1000.0
			}
		elif ms > peor.ms:
			peor = {"ms": ms, "resto": ms}
		_proceso = ahora
	var fila := {
		"momento": nombre,
		"llamada": llamada,
		"peor": peor.ms,
		"juego": peor.get("juego", 0.0),
		"dibujo": peor.get("dibujo", 0.0),
		"resto": peor.get("resto", 0.0),
		"lentos": lentos,
		"nodos": Performance.get_monitor(Performance.OBJECT_NODE_COUNT) - nodos,
		"carga": carga,
	}
	filas.append(fila)
	if _dibujados - inicio_dibujo < 10:
		sin_dibujar.append("%s: sólo se dibujaron %d cuadros" % [nombre, _dibujados - inicio_dibujo])
	if j.vista.get_camera_3d() != j.nico.cam and j.ui.modo != "plano" and sin_dibujar.size() < 4:
		sin_dibujar.append("%s: no dibuja la cámara de Nico" % nombre)
	print(
		(
			"  %-26s llamada %6.1f  peor %6.1f ms = juego %6.1f + dibujo %6.1f + resto %6.1f  ≥50ms %d  nodos %+5d"
			% [nombre, fila.llamada, fila.peor, fila.juego, fila.dibujo, fila.resto, fila.lentos, fila.nodos]
		)
	)
	return fila


## Si el cuadro que termina pasó detrás de la placa de un día (misma marca que medir_rendimiento.gd).
func _carga_dia() -> bool:
	if not has_meta(&"carga_dia"):
		return false
	if not get_meta(&"carga_dia"):
		remove_meta(&"carga_dia")
	return true


func ejecutar():
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var calidad := _arg("--calidad", "")
	if calidad != "":
		var cfg := ConfigFile.new()
		cfg.set_value("ajustes", "calidad", calidad)
		cfg.save(_ajustes)
	var t0 := Time.get_ticks_usec()
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	j = current_scene
	print("  carga %.0f ms · calidad %s" % [(Time.get_ticks_usec() - t0) / 1000.0, j.ajustes.valores.calidad])
	for i in 60:
		await process_frame
	# Como el jugador: Empezar con su pantalla de carga (arma el desvío y precalienta). --sin-empezar salta
	# directo desde la portada, como medían las versiones hasta la 2.9.0.
	if not "--sin-empezar" in OS.get_cmdline_user_args():
		var t1 := Time.get_ticks_usec()
		j.historia.elegir_modo(preload("res://copy.gd").t("menu.inicio"))
		while j.carga:
			await process_frame
		print(
			(
				"  empezar %.0f ms (recorrido %d ms, su peor cuadro %d ms)"
				% [(Time.get_ticks_usec() - t1) / 1000.0, j.cercania.ultimo_recorrido, j.cercania.peor_recorrido]
			)
		)
		for i in 10:
			await process_frame
		await _pasar_apertura()
	j.historia.jugar()
	for i in 10:
		await process_frame
	var pasadas := int(_arg("--pasadas", "2"))
	for p in pasadas:
		print("  pasada %d" % (p + 1))
		var dia_en_curso := 0
		for i in Ruta.ESCENAS.size():
			var dia: int = preload("res://tramos.gd").dia(Ruta.ESCENAS[i][0])
			if dia != dia_en_curso:
				# En una partida el día se abre detrás de su placa y ahí cercanía recorre sus ánimos de
				# luz. El salto del panel no pasa por la placa, así que se hace acá.
				dia_en_curso = dia
				var antes_dia := Time.get_ticks_msec()
				if await j.cercania.recorrer_dia(dia):
					print("  ánimos del día %d recorridos en %d ms" % [dia, Time.get_ticks_msec() - antes_dia])
			await momento("%d %s/%s" % [p + 1, Ruta.ESCENAS[i][0], Ruta.ESCENAS[i][1]], Ruta.iniciar.bind(j, i))
	await noche()
	if csv != "":
		_guardar()
	await j.apagar_audio_de_prueba()
	for sufijo in ["", ".partida", ".partida.dias", ".partida.dias.tmp", ".ritmo"]:
		if FileAccess.file_exists(_ajustes + sufijo):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(_ajustes + sufijo))
	var peor := 0.0
	var pasados := PackedStringArray()
	for f in filas:
		peor = maxf(peor, f.peor)
		if f.peor > TIRON_MAX:
			pasados.append("%s %.1f ms" % [f.momento, f.peor])
	for e in sin_dibujar:
		printerr("MEDICION INVALIDA ", e)
	if not pasados.is_empty() or not sin_dibujar.is_empty():
		printerr("TIRONES SOBRE %.0f ms: %s" % [TIRON_MAX, ", ".join(pasados)])
		quit(1)
		return
	print("TIRONES OK · peor %.1f ms" % peor)
	quit(0)


## La apertura del martes (la placa, el relato y el plano de la casa) se pasa como la pasa quien juega, con
## la tecla. Si quedara puesta, su cámara seguiría siendo la que dibuja y los saltos medirían un decorado
## de treinta llamadas en vez del mundo (ver medir_rendimiento.gd).
func _pasar_apertura():
	var tope := Time.get_ticks_msec() + 40000
	var proxima := 0
	var martes = j.desvio._dias[0]
	while (
		Time.get_ticks_msec() < tope
		and (
			j.ui.modo != ""
			or j.vista.get_camera_3d() != j.nico.cam
			or martes.get("_abrir") == true
			or str(martes.get("_apertura")) != ""
		)
	):
		if j.pausa:
			j.poner_pausa(false)
		if Time.get_ticks_msec() >= proxima:
			proxima = Time.get_ticks_msec() + 400
			var e := InputEventKey.new()
			e.keycode = KEY_E
			e.physical_keycode = KEY_E
			e.pressed = true
			j._input(e)
		await process_frame
	if j.vista.get_camera_3d() != j.nico.cam:
		sin_dibujar.append("la apertura no terminó: la cámara de Nico no es la que dibuja")


## La búsqueda de noche: la tormenta que llega, el relámpago y la bici con el faro por el campo y el pueblo.
func noche():
	print("  noche")
	await momento("salto buscar", Ruta.iniciar.bind(j, _escena("mie_perro")))
	j.clima.rayos_automaticos = false
	j.clima.forzar("calma", 600.0)
	j.clima.intensidad = .06
	await momento("calma", func(): pass, 1.0)
	var arma := func():
		j.clima.forzar("tormenta", 600.0)
		j.clima.intensidad = 1.0
	await momento("tormenta de golpe", arma, 1.5)
	await momento("relámpago 1", j.clima.relampago.bind(true), 1.5)
	await momento("relámpago 2", j.clima.relampago.bind(true), 1.5)
	var bici = j.paseo.bici
	var n = j.nico
	n.position = Vector3(4.0, .02, -6.0)
	bici.position = Vector3(4.85, 0, -6.0)
	bici.rotation.y = 0.0
	for i in 10:
		await process_frame
	await momento("subir de noche", bici.subir, 1.4)
	if not bici.montado:
		sin_dibujar.append("Nico no se pudo subir a la bici")
		return
	if not bici.luz.visible:
		bici._faro(true)
	for i in PASEO.size():
		var punto: Array = PASEO[i]
		var lleva := func():
			n.position = punto[0]
			n.velocity = Vector3.ZERO
			var rumbo: Vector3 = punto[1] - (punto[0] + Vector3.UP * 1.5)
			n.rotation.y = atan2(-rumbo.x, -rumbo.z)
			n.cam.rotation.x = atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length())
			bici._antes = n.position
		await momento("bici %d" % i, lleva, 1.0)
	await momento("relámpago en el pueblo", j.clima.relampago.bind(true), 1.5)
	bici.bajar()


func _escena(id: String) -> int:
	for i in Ruta.ESCENAS.size():
		if Ruta.ESCENAS[i][0] == id:
			return i
	return -1


func _guardar():
	var f := FileAccess.open(csv, FileAccess.WRITE)
	var claves := ["momento", "llamada", "peor", "juego", "dibujo", "resto", "lentos", "nodos", "carga"]
	f.store_line(",".join(claves))
	for fila in filas:
		var valores := []
		for k in claves:
			valores.append(str(fila.get(k, "")))
		f.store_line(",".join(valores))
