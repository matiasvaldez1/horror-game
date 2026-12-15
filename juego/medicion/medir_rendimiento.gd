extends SceneTree
## Medición de rendimiento por vista y presupuesto vigilado. Ver docs/auditorias/RENDIMIENTO-0.7.md.
## Con ventana y sin vsync (la lluvia no se arma en headless):
##   "./Jugar Turno Noche.command" --windowed --resolution 1152x648 --audio-driver Dummy --script res://medicion/medir_rendimiento.gd
## Opciones (después de --): --segundos 4  --vsync  --csv <ruta>  --presupuesto  --msaa 0|2|4|8  --escala 0.5..1
##   --calidad alto|medio|bajo (luces.gd)  --sin-luces (el mundo sin luces.gd, para comparar)
## Con --presupuesto sale con código 1 si alguna vista pasa los topes de PRESUPUESTO.
const Escenas = preload("res://escenas_dev.gd")

## Topes por vista medidos en la Mac de desarrollo sin vsync. Holgados a propósito: atrapan regresiones
## grandes (una luz con sombra de más, geometría sin fundir), no ruido. [ms p95, llamadas de dibujo, peor cuadro ms]
const PRESUPUESTO := {
	"portada": [12.0, 1100, 40.0],
	"shop": [10.0, 900, 40.0],
	"gondolas": [10.0, 900, 40.0],
	"playon": [10.0, 600, 40.0],
	"deposito": [10.0, 600, 40.0],
	"bano": [10.0, 900, 40.0],
	"gomeria": [10.0, 600, 40.0],
	"climax_caja": [10.0, 900, 40.0],
	"climax_playon": [10.0, 600, 40.0],
}
## Ningún cambio de etapa puede congelar más que esto, sumando la llamada y los dos cuadros que siguen
## (el salto de las 03:12 llegaba a ~185 ms: 70 de armado y 115 de compilar un sombreador).
const TIRON_MAX := 60.0

var j
var segundos := 4.0
var csv := ""
var presupuesto := false
var filas := []
var excedidos := []
var sin_dibujar := []
var _vista_rid: RID


func _initialize():
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--segundos" and i + 1 < args.size():
			segundos = float(args[i + 1])
		if args[i] == "--csv" and i + 1 < args.size():
			csv = args[i + 1]
	presupuesto = "--presupuesto" in args
	call_deferred("ejecutar")


func _arg(nombre: String, defecto: String) -> String:
	var args := OS.get_cmdline_user_args()
	var i := args.find(nombre)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else defecto


func cuadros(n: int):
	for i in n:
		await process_frame


func camara(desde: Vector3, hacia: Vector3):
	var n = j.nico
	n.position = Vector3(desde.x, 0, desde.z)
	n.velocity = Vector3.ZERO
	n.cam.position = Vector3.UP * desde.y
	var rumbo: Vector3 = hacia - desde
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	j.adentro = j.interior(n.position)
	j.sonido.set_inside(j.adentro)


func _sonando() -> int:
	var k := 0
	for n in root.find_children("*", "AudioStreamPlayer3D", true, false):
		if n.playing:
			k += 1
	for n in root.find_children("*", "AudioStreamPlayer", true, false):
		if n.playing:
			k += 1
	return k


func _reproductores() -> int:
	return (
		root.find_children("*", "AudioStreamPlayer3D", true, false).size()
		+ root.find_children("*", "AudioStreamPlayer", true, false).size()
	)


## Mide `segundos` de cuadros seguidos. El tiempo de cuadro es el intervalo entre process_frame.
func medir(nombre: String):
	await cuadros(30)
	var tiempos := PackedFloat64Array()
	var llamadas := 0.0
	var objetos := 0.0
	var primitivas := 0.0
	var proceso := 0.0
	var fisica := 0.0
	var cpu := 0.0
	var gpu := 0.0
	var antes := Time.get_ticks_usec()
	var fin := antes + int(segundos * 1e6)
	var n := 0
	var dibujados := Engine.get_frames_drawn()
	while Time.get_ticks_usec() < fin:
		await process_frame
		var ahora := Time.get_ticks_usec()
		tiempos.append((ahora - antes) / 1000.0)
		antes = ahora
		n += 1
		llamadas += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		objetos += Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
		primitivas += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		proceso += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		fisica += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
		cpu += (
			RenderingServer.viewport_get_measured_render_time_cpu(_vista_rid)
			+ RenderingServer.get_frame_setup_time_cpu()
		)
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(_vista_rid)
	# Con la ventana tapada o minimizada el motor sigue procesando pero no dibuja, y los monitores de
	# render repiten las cifras del último cuadro: esa vista no se compara con el presupuesto.
	dibujados = Engine.get_frames_drawn() - dibujados
	var orden := tiempos.duplicate()
	orden.sort()
	var suma := 0.0
	for t in tiempos:
		suma += t
	var fila := {
		"vista": nombre,
		"ms": suma / n,
		"p95": orden[int(n * .95)],
		"peor": orden[n - 1],
		"fps": 1000.0 * n / suma,
		"llamadas": llamadas / n,
		"objetos": objetos / n,
		"primitivas": primitivas / n,
		"proceso": proceso / n,
		"fisica": fisica / n,
		"render_cpu": cpu / n,
		"render_gpu": gpu / n,
		"nodos": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"vram_mb": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
		"tex_mb": Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0,
		"sonando": _sonando(),
		"cuerpos": Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS),
	}
	filas.append(fila)
	if j.get("luces") != null:
		nombre += " (espejo)" if j.luces.reflejo_activo else ""
	print(
		(
			"  %-14s %6.2f ms  p95 %6.2f  peor %6.2f  (%4.0f fps)  llamadas %5.0f  objetos %5.0f  prim %7.0f  proc %5.2f  fís %5.2f  rcpu %5.2f  rgpu %5.2f  nodos %5d  vram %5.1f MB  tex %5.1f MB  sonando %2d  activos %3d"
			% [
				nombre,
				fila.ms,
				fila.p95,
				fila.peor,
				fila.fps,
				fila.llamadas,
				fila.objetos,
				fila.primitivas,
				fila.proceso,
				fila.fisica,
				fila.render_cpu,
				fila.render_gpu,
				fila.nodos,
				fila.vram_mb,
				fila.tex_mb,
				fila.sonando,
				fila.cuerpos
			]
		)
	)
	if dibujados < n * .9:
		sin_dibujar.append("%s: %d de %d cuadros dibujados" % [nombre, dibujados, n])
	elif PRESUPUESTO.has(nombre):
		var tope: Array = PRESUPUESTO[nombre]
		if fila.p95 > tope[0]:
			excedidos.append("%s: p95 %.2f ms > %.1f" % [nombre, fila.p95, tope[0]])
		if fila.llamadas > tope[1]:
			excedidos.append("%s: %.0f llamadas > %d" % [nombre, fila.llamadas, tope[1]])
		if fila.peor > tope[2]:
			excedidos.append("%s: peor cuadro %.1f ms > %.0f" % [nombre, fila.peor, tope[2]])


## Tiempo de pared de una llamada síncrona, más el cuadro que viene detrás (subir texturas, compilar).
func cronometrar(nombre: String, f: Callable) -> float:
	await process_frame
	var t0 := Time.get_ticks_usec()
	f.call()
	var t1 := Time.get_ticks_usec()
	await process_frame
	await process_frame
	var t2 := Time.get_ticks_usec()
	var llamada := (t1 - t0) / 1000.0
	print("  tirón %-28s llamada %7.1f ms   + dos cuadros %6.1f ms" % [nombre, llamada, (t2 - t1) / 1000.0])
	filas.append({"vista": "tirón " + nombre, "ms": llamada, "peor": (t2 - t1) / 1000.0})
	var total := (t2 - t0) / 1000.0
	if total > TIRON_MAX:
		excedidos.append("tirón %s: %.1f ms > %.0f" % [nombre, total, TIRON_MAX])
	return llamada


func ejecutar():
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if "--vsync" in OS.get_cmdline_user_args() else DisplayServer.VSYNC_DISABLED
	)
	var t0 := Time.get_ticks_usec()
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	var armado := (Time.get_ticks_usec() - t0) / 1000.0
	await process_frame
	await RenderingServer.frame_post_draw
	var primero := (Time.get_ticks_usec() - t0) / 1000.0
	j = current_scene
	print(
		(
			"  carga: escena armada %.0f ms · primer cuadro dibujado %.0f ms · %d nodos · %d reproductores de audio"
			% [armado, primero, Performance.get_monitor(Performance.OBJECT_NODE_COUNT), _reproductores()]
		)
	)
	filas.append({"vista": "carga", "ms": armado, "peor": primero})
	_luces()
	_vista_rid = j.vista.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(_vista_rid, true)
	var msaa := _arg("--msaa", "")
	if msaa != "":
		j.vista.msaa_3d = {
			"0": Viewport.MSAA_DISABLED, "2": Viewport.MSAA_2X, "4": Viewport.MSAA_4X, "8": Viewport.MSAA_8X
		}[msaa]
	if j.get("luces") != null:
		j.luces.calidad(_arg("--calidad", "alto"))
	var escala := float(_arg("--escala", "1"))
	if escala < 1.0:
		j.vista.size = Vector2i(Vector2(576, 324) * escala)
	print(
		(
			"  vista %s · msaa %d · %s · luces %s"
			% [
				j.vista.size,
				j.vista.msaa_3d,
				RenderingServer.get_video_adapter_name(),
				j.luces.nivel if j.get("luces") != null else "no"
			]
		)
	)
	# Los primeros cuadros compilan sombreadores: se miden aparte como tirón de arranque.
	var peor := 0.0
	var antes := Time.get_ticks_usec()
	for i in 90:
		await process_frame
		var ahora := Time.get_ticks_usec()
		peor = maxf(peor, (ahora - antes) / 1000.0)
		antes = ahora
	print("  arranque: peor de los primeros 90 cuadros %.1f ms" % peor)
	filas.append({"vista": "arranque", "ms": 0.0, "peor": peor})
	await medir("portada")
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await create_timer(1.0).timeout
	j.prueba = true
	j.poner_pausa(false)
	j.hud.hide()
	camara(Vector3(-.2, 1.7, 4.2), Vector3(0, 1.0, -4))
	await medir("shop")
	if "--desglose" in OS.get_cmdline_user_args():
		await desglose()
	camara(Vector3(-.2, 1.7, -.4), Vector3(-1.32, .9, -2.6))
	await medir("gondolas")
	camara(Vector3(.3, 1.7, -5.6), Vector3(2.0, 1.0, -12))
	await medir("playon")
	camara(Vector3(7.28, 1.7, 2.12), Vector3(8.55, 1.24, 2.05))
	await medir("deposito")
	camara(Vector3(11.26, 1.7, -2.36), Vector3(9.55, .96, -1.76))
	await medir("bano")
	camara(Vector3(-14.34, 1.7, 1.9), Vector3(-13.6, 1.2, 7.6))
	await medir("gomeria")
	# El salto a las 03:12: lo que cambia de golpe, primero por partes y después todo junto.
	await cronometrar("de_madrugada", func(): j.tareas.de_madrugada())
	j.tareas.reiniciar()
	await cronometrar("salto 03:12 (tarde)", func(): Escenas.iniciar(j, _escena("partida"), true, false))
	j.prueba = true
	j.hud.hide()
	j.clima.forzar("tormenta", 600.0)
	j.clima.intensidad = 1.0
	camara(Vector3(-.2, 1.7, 4.2), Vector3(0, 1.0, -4))
	await medir("climax_caja")
	camara(Vector3(.3, 1.7, -5.6), Vector3(2.0, 1.0, -12))
	await cronometrar("relámpago cerca", func(): j.clima.relampago(true))
	await medir("climax_playon")
	print("  audio: %d reproductores, %d sonando al final" % [_reproductores(), _sonando()])
	if csv != "":
		_guardar()
	# Con quit() en el mismo cuadro que apagar() quedaban vivos los playbacks del trueno.
	await j.apagar_audio_de_prueba()
	for e in excedidos:
		printerr("PRESUPUESTO EXCEDIDO ", e)
	for e in sin_dibujar:
		printerr("MEDICION INVALIDA (la ventana no dibujó) ", e)
	if presupuesto and (excedidos.size() > 0 or sin_dibujar.size() > 0):
		quit(1)
		return
	print("MEDICION OK · ", excedidos.size(), " excedidos")
	quit(0)


## Cuántas luces hay prendidas y cuántas proyectan sombra: en Compatibility cada luz que toca una malla
## es una pasada más de esa malla, y cada sombra omni son seis caras de mapa.
func _luces():
	var luces := {"omni": 0, "spot": 0, "dir": 0}
	var sombras := 0
	for l in root.find_children("*", "Light3D", true, false):
		if not l.is_visible_in_tree():
			continue
		luces["omni" if l is OmniLight3D else ("spot" if l is SpotLight3D else "dir")] += 1
		if l.shadow_enabled:
			sombras += 1
	print(
		(
			"  luces visibles: %s · con sombra %d · partículas %d · multimesh %d"
			% [
				luces,
				sombras,
				root.find_children("*", "CPUParticles3D", true, false).size(),
				root.find_children("*", "MultiMeshInstance3D", true, false).size()
			]
		)
	)


## Costo aproximado de cada sistema: apaga su proceso un rato y compara el cuadro medio en la vista del shop.
func desglose():
	var base := await _media(2.0)
	print("  desglose (shop, cuadro medio %.2f ms):" % base)
	for nombre in [
		"objetos",
		"perro",
		"gente",
		"mate",
		"tareas",
		"clima",
		"sonido",
		"mostrador",
		"gomeria",
		"titulo",
		"hud",
		"radio_dummy"
	]:
		var n = j.get(nombre) if nombre in j else null
		if n == null or not (n is Node):
			continue
		n.process_mode = Node.PROCESS_MODE_DISABLED
		var sin := await _media(2.0)
		n.process_mode = Node.PROCESS_MODE_INHERIT
		print("    sin %-10s %6.2f ms  (ahorra %+.2f)" % [nombre, sin, base - sin])


func _media(seg: float) -> float:
	await cuadros(10)
	var t0 := Time.get_ticks_usec()
	var n := 0
	while Time.get_ticks_usec() - t0 < seg * 1e6:
		await process_frame
		n += 1
	return (Time.get_ticks_usec() - t0) / 1000.0 / n


func _escena(id: String) -> int:
	for i in Escenas.ESCENAS.size():
		if Escenas.ESCENAS[i][0] == id:
			return i
	return -1


func _guardar():
	var f := FileAccess.open(csv, FileAccess.WRITE)
	var claves := [
		"vista",
		"ms",
		"p95",
		"peor",
		"fps",
		"llamadas",
		"objetos",
		"primitivas",
		"proceso",
		"fisica",
		"render_cpu",
		"render_gpu",
		"nodos",
		"vram_mb",
		"tex_mb",
		"sonando",
		"cuerpos"
	]
	f.store_line(",".join(claves))
	for fila in filas:
		var valores := []
		for k in claves:
			valores.append(str(fila.get(k, "")))
		f.store_line(",".join(valores))
