extends SceneTree
## Medición de rendimiento por vista y presupuesto vigilado.
## Con ventana y sin vsync (la lluvia no se arma en headless):
##   "./Jugar El Desvío.command" --windowed --resolution 1152x648 --audio-driver Dummy --script res://medicion/medir_rendimiento.gd
## Opciones (después de --): --segundos 4  --vsync  --csv <ruta>  --presupuesto  --calidad Alta|Media|Baja
##   --msaa 0|2|4|8  --escala 0.5..1  --sin-etapas  --desglose
##   --sin-presentar  dibuja cada cuadro en GPU aunque macOS tape la ventana, sin presentarlo al escritorio
##   --sin-luces (el mundo sin luces.gd, para comparar; la calidad también llega a luces.gd)
##   --larga [--minutos 45] [--velocidad 4]  sesión larga en la hora muerta (ver larga()); sirve también sin
##     ventana: --headless --fixed-fps 30 corre más rápido que el reloj y mide lo mismo de memoria y nodos.
## GPU: en Compatibility viewport_get_measured_render_time_gpu da 0 y Performance no tiene tiempo de GPU. Con
## vsync apagado y presentación real (sin --sin-presentar) el cuadro espera a la placa: la columna `espera`
## (cuadro menos proceso, física y render de CPU) es la cota de lo que tarda la GPU más la presentación.
## Memoria: `memoria_mb` (estática de Godot), `objetos`, `huerfanos` (nodos fuera del árbol), `reproductores`
## (fuentes de audio) y `rigidos` (RigidBody3D) por vista.
## Con --presupuesto sale con código 1 si alguna vista pasa los topes de PRESUPUESTO, si un tirón pasa
## TIRON_MAX, si el peor cuadro de un cambio de etapa pasa ETAPA_MAX o si una carga de día pasa
## CARGA_DIA_MAX (ver _carga_dia()).
## Orden: carga y portada; Empezar como lo elige el jugador (con su pantalla de carga y el precalentado de
## preparar_entrada); barrido de las 23 etapas (como las salta el panel F1, con la historia corriendo: lo
## que compila en pleno juego aparece acá); se recarga la escena y se miden las vistas en modo Explorar;
## Empezar otra vez, el salto de las 03:12 y el relámpago. Hasta la 2.9.0 las etapas y el salto de las
## 03:12 arrancaban sin Empezar (desde la portada o desde Explorar): medían el armado del desvío y la
## compilación que en el juego pasan detrás de la carga, no los tirones que ve el jugador.
const Ruta = preload("res://medicion/desvio_dev.gd")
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
	"campo": [10.0, 600, 40.0],
	"pueblo": [10.0, 600, 40.0],
	# La caja mirando el CRT con la señal diferida grabando: lectura del cuadro y cinta de 3 s.
	"monitor": [10.0, 900, 40.0],
	"climax_espera": [10.0, 900, 40.0],
}
## Peor cuadro admitido en el segundo que sigue a la entrada a una etapa, con la historia andando. La
## llamada del salto (rearmar el turno como el panel F1, ~30 ms a las 03:12) se anota aparte: en el juego
## las etapas no se saltan.
const ETAPA_MAX := 50.0
## Segundos que se mira cada etapa después de entrar.
const ETAPA_SEGUNDOS := 1.2
## Segundos que el juego puede quedar congelado en una carga de día, detrás de la placa del día (rearmar
## la estación y recorrer miradores y ánimos): la llamada que la arranca más cada cuadro de más de
## ETAPA_MAX. No es una entrada de etapa: ETAPA_MAX rige desde que la placa se va.
const CARGA_DIA_MAX := 1.5
## Una marca de carga de día que sigue puesta pasado este tiempo se da por colgada.
const PLACA_MAX := 8.0
## Ningún cambio de etapa puede congelar más que esto, sumando la llamada y los dos cuadros que siguen
## (el salto de las 03:12 llegaba a ~185 ms: 70 de armado y 115 de compilar un sombreador).
const TIRON_MAX := 60.0
## Sesión larga: la memoria estática puede crecer a lo sumo esto entre la primera muestra (después de
## LARGA_CALENTAR minutos de juego) y la última; los nodos, LARGA_NODOS; los huérfanos no pueden crecer.
const LARGA_MEMORIA := .10
const LARGA_NODOS := 40
const LARGA_CALENTAR := 3.0
## Por dónde anda Nico en la sesión larga: un lugar cada 20 segundos de juego, mirando alrededor.
const LARGA_SITIOS := ["Caja", "Depósito", "Baño", "Surtidor 2", "Servicio", "Ventanilla", "Gomería", "Cafetera"]

var j
var segundos := 4.0
var csv := ""
var presupuesto := false
var filas := []
var excedidos := []
var sin_dibujar := []
var _vista_rid: RID
var dibujados_gpu := 0
var _ajustes := "user://medir_rendimiento_%d.cfg" % OS.get_process_id()


func _initialize():
	# Las preferencias del jugador (calidad, pantalla completa) no se mezclan con la medición.
	set_meta(&"tn_archivo_ajustes", _ajustes)
	set_meta(&"tn_partida", _ajustes + ".partida")
	set_meta(&"tn_ritmo", _ajustes + ".ritmo")
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--segundos" and i + 1 < args.size():
			segundos = float(args[i + 1])
		if args[i] == "--csv" and i + 1 < args.size():
			csv = args[i + 1]
	if "--sin-presentar" in args and DisplayServer.get_name() != "headless":
		RenderingServer.render_loop_enabled = false
		RenderingServer.frame_post_draw.connect(func(): dibujados_gpu += 1)
		process_frame.connect(func(): RenderingServer.force_draw(false))
		print("Medición de GPU sin presentar cuadros al escritorio.")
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
	var llamadas_vista := 0.0
	var objetos := 0.0
	var primitivas := 0.0
	var proceso := 0.0
	var fisica := 0.0
	var cpu := 0.0
	var gpu := 0.0
	var antes := Time.get_ticks_usec()
	var fin := antes + int(segundos * 1e6)
	var n := 0
	var dibujados := Engine.get_frames_drawn() if RenderingServer.render_loop_enabled else dibujados_gpu
	while Time.get_ticks_usec() < fin:
		await process_frame
		var ahora := Time.get_ticks_usec()
		tiempos.append((ahora - antes) / 1000.0)
		antes = ahora
		n += 1
		llamadas += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		llamadas_vista += RenderingServer.viewport_get_render_info(
			_vista_rid,
			RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE,
			RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME
		)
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
	dibujados = (Engine.get_frames_drawn() if RenderingServer.render_loop_enabled else dibujados_gpu) - dibujados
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
		"llamadas_vista": llamadas_vista / n,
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
		"espera": maxf(0.0, suma / n - (proceso + fisica + cpu) / n),
	}
	fila.merge(_memoria())
	filas.append(fila)
	if j.get("luces") != null:
		nombre += " (espejo)" if j.luces.reflejo_activo else ""
	print(
		(
			"  %-14s %6.2f ms  p95 %6.2f  peor %6.2f  (%4.0f fps)  llamadas %5.0f (vista %4.0f)  objetos %5.0f  prim %7.0f  proc %5.2f  fís %5.2f  rcpu %5.2f  espera %5.2f  nodos %5d  vram %5.1f MB  tex %5.1f MB  ram %5.1f MB  huérfanos %3d  sonando %2d  activos %3d"
			% [
				nombre,
				fila.ms,
				fila.p95,
				fila.peor,
				fila.fps,
				fila.llamadas,
				fila.llamadas_vista,
				fila.objetos,
				fila.primitivas,
				fila.proceso,
				fila.fisica,
				fila.render_cpu,
				fila.espera,
				fila.nodos,
				fila.vram_mb,
				fila.tex_mb,
				fila.memoria_mb,
				fila.huerfanos,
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
	# La calidad va en el ajustes.cfg de la medición, como la guarda el jugador: se aplica antes del precalentado.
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
	var armado := (Time.get_ticks_usec() - t0) / 1000.0
	await process_frame
	# Sin ventana no se dibuja: frame_post_draw no llega nunca (la sesión larga corre así).
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
	var primero := (Time.get_ticks_usec() - t0) / 1000.0
	j = current_scene
	print(
		(
			"  carga: escena armada %.0f ms · cuadro tras la carga %.0f ms · %d nodos · %d reproductores de audio"
			% [armado, primero, Performance.get_monitor(Performance.OBJECT_NODE_COUNT), _reproductores()]
		)
	)
	filas.append({"vista": "carga", "ms": armado, "peor": primero})
	_preparar_vista()
	_luces()
	if "--larga" in OS.get_cmdline_user_args():
		await larga()
		return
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
	if not "--sin-etapas" in OS.get_cmdline_user_args():
		await empezar()
		await etapas()
		# Las vistas se miden en modo Explorar, sobre un turno recién cargado.
		await j.apagar_audio_de_prueba()
		change_scene_to_file("res://turno.tscn")
		await scene_changed
		while current_scene.carga:
			await process_frame
		await process_frame
		j = current_scene
		_preparar_vista()
		await cuadros(60)
	await j.historia.elegir_modo(preload("res://copy.gd").t("portada.explorar_estacion"))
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
	camara(Vector3(11.26, 1.7, -2.36), Vector3(9.55, .96, -1.43))
	await medir("bano")
	camara(Vector3(-14.34, 1.7, 1.9), Vector3(-13.6, 1.2, 7.6))
	await medir("gomeria")
	# Afuera, antes de las 03:12: en el clímax el playón queda cerrado y Nico no sale.
	if j.afueras:
		camara(Vector3(2, 1.7, -15), Vector3(10, 1.2, -50))
		await medir("campo")
		camara(Vector3(50, 1.7, 40), Vector3(62, 1.5, 80))
		await medir("pueblo")
	# El salto a las 03:12: lo que cambia de golpe, primero por partes y después todo junto.
	await cronometrar("de_madrugada", func(): j.tareas.de_madrugada())
	j.tareas.reiniciar()
	await empezar()
	j.prueba = true
	j.hud.hide()
	await cronometrar("salto 03:12 (tarde)", func(): Ruta.iniciar(j, _escena("amenaza"), true, false))
	j.prueba = true
	j.hud.hide()
	j.clima.forzar("tormenta", 600.0)
	j.clima.intensidad = 1.0
	camara(Vector3(-.2, 1.7, 4.2), Vector3(0, 1.0, -4))
	await medir("climax_caja")
	camara(Vector3(.3, 1.7, -5.6), Vector3(2.0, 1.0, -12))
	await cronometrar("relámpago cerca", func(): j.clima.relampago(true))
	await medir("climax_playon")
	camara(Vector3(-1.1, 1.7, 3.72), Vector3(-1.51, 1.36, 2.24))
	await medir("monitor")
	Ruta.iniciar(j, _escena("decision"), true, false)
	j.prueba = true
	j.hud.hide()
	camara(Vector3(-.2, 1.7, 4.2), Vector3(0, 1.0, -4))
	await medir("climax_espera")
	print("  audio: %d reproductores, %d sonando al final" % [_reproductores(), _sonando()])
	if csv != "":
		_guardar()
	# Con quit() en el mismo cuadro que apagar() quedaban vivos los playbacks del trueno.
	await j.apagar_audio_de_prueba()
	_limpiar_archivos()
	for e in excedidos:
		printerr("PRESUPUESTO EXCEDIDO ", e)
	for e in sin_dibujar:
		printerr("MEDICION INVALIDA (la ventana no dibujó) ", e)
	if presupuesto and (excedidos.size() > 0 or sin_dibujar.size() > 0):
		quit(1)
		return
	print("MEDICION OK · ", excedidos.size(), " excedidos")
	quit(0)


## Calidad, multimuestreo y escala pedidos por línea de comandos, y la medición de tiempos de la vista.
func _preparar_vista():
	var calidad := _arg("--calidad", "")
	if calidad != "" and j.ajustes.has_method("calidad"):
		j.ajustes.calidad(calidad)
	_vista_rid = j.vista.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(_vista_rid, true)
	var msaa := _arg("--msaa", "")
	if msaa != "":
		j.vista.msaa_3d = {
			"0": Viewport.MSAA_DISABLED, "2": Viewport.MSAA_2X, "4": Viewport.MSAA_4X, "8": Viewport.MSAA_8X
		}[msaa]
	var escala := float(_arg("--escala", "1"))
	if escala < 1.0:
		j.vista.size = Vector2i(Vector2(576, 324) * escala)
	print(
		(
			"  vista %s · msaa %d · calidad %s · %s"
			% [
				j.vista.size,
				j.vista.msaa_3d,
				j.ajustes.valores.get("calidad", "-"),
				RenderingServer.get_video_adapter_name()
			]
		)
	)


## Empezar desde el menú, como el jugador: la pantalla de carga arma el desvío y precalienta. Se anota el
## total y el peor cuadro (fuera del presupuesto: es la carga).
func empezar():
	var t0 := Time.get_ticks_usec()
	j.historia.elegir_modo(preload("res://copy.gd").t("menu.inicio"))
	var peor := 0.0
	var antes := Time.get_ticks_usec()
	while j.carga:
		await process_frame
		var ahora := Time.get_ticks_usec()
		peor = maxf(peor, (ahora - antes) / 1000.0)
		antes = ahora
		if j.pausa:
			j.poner_pausa(false)
	var total := (Time.get_ticks_usec() - t0) / 1000.0
	print("  empezar: %.0f ms · peor cuadro de la carga %.1f ms" % [total, peor])
	filas.append({"vista": "empezar", "ms": total, "peor": peor})
	await cuadros(10)


## Entra a cada etapa como el panel F1, con la historia corriendo, y anota el peor cuadro del segundo
## siguiente. Va antes que las vistas: lo que compila un sombreador nuevo en pleno juego se ve acá.
func etapas():
	j.historia.jugar()
	await cuadros(10)
	# Sin foco la ventana pausa el juego: acá no.
	var despausar := func():
		if j.pausa:
			j.poner_pausa(false)
	process_frame.connect(despausar)
	var peor_total := 0.0
	for i in Ruta.ESCENAS.size():
		var id: String = Ruta.ESCENAS[i][0]
		await process_frame
		# Una marca de carga de día que quedó de antes no es de esta entrada.
		_carga_dia()
		var t0 := Time.get_ticks_usec()
		Ruta.iniciar(j, i, true, false)
		var antes := Time.get_ticks_usec()
		var llamada := (antes - t0) / 1000.0
		var peor := 0.0
		var fin := t0 + int(ETAPA_SEGUNDOS * 1e6)
		# Lo que pasa detrás de la placa del día se mide aparte: la llamada, si la carga arrancó ahí, y
		# cada cuadro hasta que la placa se va. El segundo de la etapa se cuenta desde ese momento.
		var hubo_carga := _carga_dia()
		var carga := llamada if hubo_carga else 0.0
		var placa := carga
		var peor_carga := 0.0
		while Time.get_ticks_usec() < fin:
			await process_frame
			var ahora := Time.get_ticks_usec()
			var ms := (ahora - antes) / 1000.0
			antes = ahora
			if _carga_dia() and placa < PLACA_MAX * 1000.0:
				hubo_carga = true
				placa += ms
				if ms > ETAPA_MAX:
					carga += ms
				peor_carga = maxf(peor_carga, ms)
				fin = ahora + int(ETAPA_SEGUNDOS * 1e6)
			else:
				peor = maxf(peor, ms)
		peor_total = maxf(peor_total, peor)
		print("  etapa %-12s llamada %6.1f ms   peor cuadro %6.1f ms" % [id, llamada, peor])
		filas.append({"vista": "etapa " + id, "ms": llamada, "peor": peor})
		if peor > ETAPA_MAX:
			excedidos.append("etapa %s: peor cuadro %.1f ms > %.0f" % [id, peor, ETAPA_MAX])
		if hubo_carga:
			print(
				(
					"  carga de día %-12s congelado %6.0f ms   peor cuadro %6.1f ms   placa %6.0f ms"
					% [id, carga, peor_carga, placa]
				)
			)
			filas.append({"vista": "carga_dia " + id, "ms": carga, "peor": peor_carga})
			if carga > CARGA_DIA_MAX * 1000.0:
				excedidos.append("carga de día %s: %.0f ms > %.0f" % [id, carga, CARGA_DIA_MAX * 1000.0])
			if placa >= PLACA_MAX * 1000.0:
				excedidos.append("carga de día %s: la marca sigue puesta a los %.0f s" % [id, PLACA_MAX])
	process_frame.disconnect(despausar)
	print("  etapas: peor cuadro de todas %.1f ms" % peor_total)


## Carga de día: detrás de la placa del día el director rearma la estación y puede recorrer miradores y
## ánimos. El director la marca en el árbol, como las rutas de guardado de las pruebas:
##   get_tree().set_meta(&"carga_dia", true)    al empezar a rearmar, con la placa ya puesta
##   get_tree().set_meta(&"carga_dia", false)   cuando la placa se va
## Devuelve si el cuadro que termina pasó detrás de la placa: la carga sigue, o empezó y terminó desde la
## última consulta (una carga que entra entera en una llamada también cuenta). etapas() no compara esos
## cuadros con ETAPA_MAX: anota `carga_dia <etapa>` con lo que el juego estuvo congelado (la llamada más
## los cuadros de más de ETAPA_MAX; el rato que la placa queda quieta para leerla no es carga) y lo
## compara con CARGA_DIA_MAX. Sin marca, etapas() mide como siempre.
func _carga_dia() -> bool:
	if not has_meta(&"carga_dia"):
		return false
	if not get_meta(&"carga_dia"):
		remove_meta(&"carga_dia")
	return true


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
	for i in Ruta.ESCENAS.size():
		if Ruta.ESCENAS[i][0] == id:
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
		"llamadas_vista",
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
		"cuerpos",
		"espera",
		"memoria_mb",
		"objetos_total",
		"huerfanos",
		"reproductores",
		"rigidos",
		"minuto",
	]
	f.store_line(",".join(claves))
	for fila in filas:
		var valores := []
		for k in claves:
			valores.append(str(fila.get(k, "")))
		f.store_line(",".join(valores))


## Lo que pesa en memoria y lo que puede quedar suelto: memoria estática, objetos, nodos fuera del árbol,
## fuentes de audio y cuerpos rígidos.
func _memoria() -> Dictionary:
	return {
		"memoria_mb": Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		"objetos_total": Performance.get_monitor(Performance.OBJECT_COUNT),
		"huerfanos": Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),
		"nodos": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"reproductores": _reproductores(),
		"rigidos": root.find_children("*", "RigidBody3D", true, false).size(),
		"sonando": _sonando(),
	}


## Sesión larga: la hora muerta con la lista entera hecha, la inquietud prendida y Nico que da vueltas por
## LARGA_SITIOS, a --velocidad (4 por defecto) durante --minutos de juego (45). Cada minuto de juego anota
## memoria, nodos, huérfanos, audio y cuerpos. Si la historia sale de la hora muerta (el camionero, el
## cierre), se la vuelve a poner. Falla si la memoria estática crece más de LARGA_MEMORIA, si los nodos
## crecen más de LARGA_NODOS o si los huérfanos crecen, entre el minuto LARGA_CALENTAR y el último.
func larga():
	var minutos := float(_arg("--minutos", "45"))
	var velocidad := float(_arg("--velocidad", "4"))
	j.historia.jugar()
	await cuadros(10)
	var despausar := func():
		if j.pausa:
			j.poner_pausa(false)
	process_frame.connect(despausar)
	var entrar := func(): Ruta.iniciar(j, _escena("turno"), true, false)
	entrar.call()
	Engine.time_scale = velocidad
	var t := 0.0
	var proximo_sitio := 0.0
	var proximo_minuto := 0.0
	var sitio := 0
	var reentradas := 0
	var muestras := []
	var t_real := Time.get_ticks_msec()
	print("  sesión larga: %.0f min de juego a x%.0f" % [minutos, velocidad])
	while t < minutos * 60.0:
		await process_frame
		var dt := root.get_process_delta_time()
		t += dt
		j.nico.rotation.y += dt * .4
		if t >= proximo_sitio:
			Escenas.mover(j, LARGA_SITIOS[sitio % LARGA_SITIOS.size()])
			sitio += 1
			proximo_sitio += 20.0
		if j.desvio.fase != "turno":
			reentradas += 1
			entrar.call()
		if t >= proximo_minuto:
			var m := _memoria()
			m["vista"] = "larga"
			m["minuto"] = int(round(t / 60.0))
			m["ms"] = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
			muestras.append(m)
			filas.append(m)
			print(
				(
					"  min %3d  ram %6.1f MB  objetos %6d  nodos %5d  huérfanos %3d  reproductores %3d  sonando %2d  rígidos %3d  eventos %d"
					% [
						m.minuto,
						m.memoria_mb,
						m.objetos_total,
						m.nodos,
						m.huerfanos,
						m.reproductores,
						m.sonando,
						m.rigidos,
						j.inquietud.hechos.size()
					]
				)
			)
			proximo_minuto += 60.0
	Engine.time_scale = 1.0
	process_frame.disconnect(despausar)
	var base: Dictionary = muestras[0]
	for m in muestras:
		if m.minuto >= LARGA_CALENTAR:
			base = m
			break
	var fin: Dictionary = muestras[-1]
	var crece: float = fin.memoria_mb / base.memoria_mb - 1.0
	print(
		(
			"  larga: %.0f s reales · reentradas a la hora muerta %d · ram %+.1f %% · nodos %+d · huérfanos %+d · objetos %+d"
			% [
				(Time.get_ticks_msec() - t_real) / 1000.0,
				reentradas,
				crece * 100.0,
				fin.nodos - base.nodos,
				fin.huerfanos - base.huerfanos,
				fin.objetos_total - base.objetos_total
			]
		)
	)
	if crece > LARGA_MEMORIA:
		excedidos.append("larga: memoria estática %+.1f %% > %.0f %%" % [crece * 100.0, LARGA_MEMORIA * 100.0])
	if fin.nodos - base.nodos > LARGA_NODOS:
		excedidos.append("larga: nodos %+d > %d" % [fin.nodos - base.nodos, LARGA_NODOS])
	if fin.huerfanos > base.huerfanos:
		excedidos.append("larga: huérfanos %d → %d" % [base.huerfanos, fin.huerfanos])
	if csv != "":
		_guardar()
	await j.apagar_audio_de_prueba()
	_limpiar_archivos()
	for e in excedidos:
		printerr("PRESUPUESTO EXCEDIDO ", e)
	if excedidos.size() > 0:
		quit(1)
		return
	print("MEDICION OK · 0 excedidos · sin fuga")
	quit(0)


func _limpiar_archivos():
	for sufijo in ["", ".partida", ".partida.desvio", ".partida.desvio.tmp", ".ritmo"]:
		var ruta: String = _ajustes + sufijo
		if FileAccess.file_exists(ruta):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
