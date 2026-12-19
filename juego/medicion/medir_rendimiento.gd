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
## preparar_entrada); barrido de los 24 tramos (como las salta el panel F1, con la historia corriendo: lo
## que compila en pleno juego aparece acá); se recarga la escena y se miden las vistas en modo Explorar;
## Empezar otra vez, el salto de la tarde a la noche, el relámpago y las vistas de la campaña sobre sus
## tramos (vistas_de_la_campana). Las etapas arrancan siempre después de Empezar: lo que el juego arma y
## compila detrás de la carga no es un tirón que vea el jugador.
const Ruta = preload("res://medicion/dias_dev.gd")
const Escenas = preload("res://escenas_dev.gd")

## Topes por vista medidos en la Mac de desarrollo sin vsync. Holgados a propósito: atrapan regresiones
## grandes (una luz con sombra de más, geometría sin fundir), no ruido. [ms p95, llamadas de dibujo, peor cuadro ms]
## Los topes de llamadas bajaron con el fundido de piezas quietas (docs/auditorias/4.0/RENDIMIENTO.md):
## quedan entre un 12 y un 20 % por encima de lo medido en Alta, que es donde más se dibuja.
const PRESUPUESTO := {
	# Medido: 788. Antes del fundido, 1.101 contra 1.105.
	"portada": [12.0, 900, 40.0],
	"shop": [10.0, 700, 40.0],
	"gondolas": [10.0, 450, 40.0],
	"playon": [10.0, 400, 40.0],
	"deposito": [10.0, 400, 40.0],
	"bano": [10.0, 650, 40.0],
	"gomeria": [10.0, 300, 40.0],
	"campo": [10.0, 300, 40.0],
	"pueblo": [10.0, 300, 40.0],
	# La caja mirando el CRT con la señal diferida grabando: lectura del cuadro y cinta de 3 s.
	"monitor": [10.0, 800, 40.0],
	# La tarde, con el sol y sus sombras: todos los días empiezan así y es lo más caro de la campaña (dos
	# luces con sombra en Alta: el sol y el foco de la caja). Medido en Alta: 1.306 y 1.593; en Media, con
	# una sola sombra a la vez, 921 y 1.199. El tope es el de Alta.
	"tarde_shop": [12.0, 1500, 40.0],
	"tarde_llegada": [12.0, 1800, 40.0],
	# El relieve de la 4.1 (RELIEVE-4.1.md §6), de tarde: desde el mirador del lomo se ven la estación de
	# costado, la ruta y el campo de enfrente; desde la vega, la olla del arroyo, la peña y el morro.
	"loma_mirador": [12.0, 900, 40.0],
	"arroyo": [10.0, 400, 40.0],
	# «Ahora no» (CINCO-DIAS-TECNICO.md §4.1): cada vista sobre su tramo, con el mundo quieto y las
	# linternas que le tocan. El apagón tiene que restar llamadas respecto del salón iluminado.
	"niebla_playon": [10.0, 400, 40.0],
	"corte_shop": [10.0, 650, 40.0],
	"generador": [10.0, 300, 40.0],
	"sendero": [10.0, 300, 40.0],
	"claro": [10.0, 600, 40.0],
	"apagon_shop": [10.0, 650, 40.0],
	"apagon_playon": [10.0, 500, 40.0],
	"apagon_deposito": [10.0, 450, 40.0],
	"tajamar": [10.0, 300, 40.0],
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
## La cámara clavada de la vista en curso ([desde, hacia]) y, si la hay, dónde está parado Julián.
var _fija := []
var _luces_del_mundo := []
## Marcas del cuadro en curso (µs): cuándo empezó, y antes y después de dibujar.
var _proceso := 0
var _pre := 0
var _post := 0
var _barre := []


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
	process_frame.connect(_sostener)
	RenderingServer.frame_pre_draw.connect(func(): _pre = Time.get_ticks_usec())
	RenderingServer.frame_post_draw.connect(func(): _post = Time.get_ticks_usec())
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
	_luces_del_mundo = root.find_children("*", "Light3D", true, false)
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
	var nodos_antes := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var peor_ms := 0.0
	var peor_nota := ""
	var firma_antes := _firma()
	var inicio := antes
	while Time.get_ticks_usec() < fin:
		await process_frame
		var ahora := Time.get_ticks_usec()
		var ms_cuadro := (ahora - antes) / 1000.0
		tiempos.append(ms_cuadro)
		var nodos_ahora := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
		var firma := _firma()
		if ms_cuadro > peor_ms:
			# Para rastrear un tirón suelto: cuándo fue, si en ese cuadro se armó algo y qué luz cambió.
			peor_ms = ms_cuadro
			peor_nota = (
				"a los %.1f s, %+d nodos, %s → %s"
				% [(ahora - inicio) / 1e6, nodos_ahora - nodos_antes, firma_antes, firma]
			)
		firma_antes = firma
		nodos_antes = nodos_ahora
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
	if peor_ms > 25.0:
		print("    peor cuadro de %s: %.1f ms %s" % [nombre, peor_ms, peor_nota])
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


## Lo que puede hacer compilar una combinación de luces en pleno cuadro: relámpagos, destellos del cielo,
## el rayo prendido y cuántas luces hay a la vista.
func _firma() -> String:
	var c = j.clima
	var prendidas := 0
	for l in _luces_del_mundo:
		if is_instance_valid(l) and l.is_visible_in_tree():
			prendidas += 1
	return (
		"[rel %d · cielo %d · rayo %s · luces %d · %s]"
		% [c.relampagos, c.destellos_cielo, c._rayo != null and c._rayo.visible, prendidas, j.hud.reloj.text]
	)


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
		# El primer relámpago del paseo: Explorar lo precalienta al entrar (cercania.recorrer_rayo).
		await cuadros(20)
		await cronometrar("primer relámpago (explorar)", func(): j.clima.relampago(true))
		await medir("campo")
		camara(Vector3(50, 1.7, 40), Vector3(62, 1.5, 80))
		await medir("pueblo")
	# El salto de un tramo de tarde a uno de noche: lo que cambia de golpe.
	await empezar()
	j.prueba = true
	j.hud.hide()
	await cronometrar("salto de noche (tarde)", func(): Ruta.iniciar(j, _fila("vie_fotos", "cubiertas")))
	j.prueba = true
	j.hud.hide()
	camara(Vector3(.3, 1.7, -5.6), Vector3(2.0, 1.0, -12))
	await cronometrar("relámpago cerca", func(): j.clima.relampago(true))
	camara(Vector3(-1.1, 1.7, 3.72), Vector3(-1.51, 1.36, 2.24))
	await medir("monitor")
	await vistas_de_la_campana()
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
	await _pasar_apertura()


## La apertura del martes (la placa, el relato y el plano de la casa) se pasa como la pasa quien juega, con
## la tecla. Si quedara puesta, su cámara seguiría siendo la que dibuja y todo lo que viene después mediría
## un decorado de treinta llamadas en vez del mundo: así midieron las etapas mientras nadie lo notó.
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
	var dia_en_curso := 0
	for i in Ruta.ESCENAS.size():
		var id: String = Ruta.ESCENAS[i][0] + "/" + Ruta.ESCENAS[i][1]
		var dia: int = preload("res://tramos.gd").dia(Ruta.ESCENAS[i][0])
		if dia != dia_en_curso:
			dia_en_curso = dia
			await _abrir(dia)
		await process_frame
		# Una marca de carga de día que quedó de antes no es de esta entrada.
		_carga_dia()
		var t0 := Time.get_ticks_usec()
		Ruta.iniciar(j, i)
		var antes := Time.get_ticks_usec()
		var llamada := (antes - t0) / 1000.0
		var peor := 0.0
		var fin := t0 + int(ETAPA_SEGUNDOS * 1e6)
		# Lo que pasa detrás de la placa del día se mide aparte: la llamada, si la carga arrancó ahí, y
		# cada cuadro hasta que la placa se va. El segundo de la etapa se cuenta desde ese momento.
		var hubo_carga := _carga_dia()
		_luces_del_mundo = root.find_children("*", "Light3D", true, false)
		var nodos_etapa := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
		var dibujados := Engine.get_frames_drawn()
		_proceso = antes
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
				if ms > peor and ms > 20.0:
					# Dónde se fue el cuadro: «juego» hasta frame_pre_draw (scripts), «dibujo» hasta
					# frame_post_draw (ahí se compila y se suben mallas y texturas) y el resto.
					print(
						(
							"    %s: cuadro de %.1f ms a los %.2f s · juego %.1f · dibujo %.1f · %+d nodos · %s"
							% [
								id,
								ms,
								(ahora - t0) / 1e6,
								(_pre - _proceso) / 1000.0,
								(_post - _pre) / 1000.0,
								int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)) - nodos_etapa,
								_firma()
							]
						)
					)
				peor = maxf(peor, ms)
			nodos_etapa = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
			_proceso = ahora
		peor_total = maxf(peor_total, peor)
		if j.vista.get_camera_3d() != j.nico.cam and j.ui.modo != "plano":
			sin_dibujar.append("etapa %s: no dibuja la cámara de Nico" % id)
		# Una ventana tapada o sin foco deja de dibujar y los cuadros salen iguales y vacíos: no vale.
		if Engine.get_frames_drawn() - dibujados < 10:
			sin_dibujar.append(
				"etapa %s: la ventana no dibujó (%d cuadros)" % [id, Engine.get_frames_drawn() - dibujados]
			)
		print(
			(
				"  etapa %-28s llamada %6.1f ms   peor cuadro %6.1f ms   dibujos %4d%s"
				% [
					id,
					llamada,
					peor,
					int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
					"  (espejo)" if j.get("luces") != null and j.luces.reflejo_activo else ""
				]
			)
		)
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


## El cambio de día como en una partida, desde el último tramo del día anterior: el director rearma la
## estación con la placa puesta y cercanía recorre detrás los ánimos de luz propios del día (hoy, los del
## apagón del sábado). Cuenta lo que el juego queda congelado (la llamada y cada cuadro de más de
## ETAPA_MAX) y lo compara con CARGA_DIA_MAX. Un salto del panel no pasa por acá: por eso se hace aparte.
func _abrir(dia: int):
	var d = j.desvio
	_carga_dia()
	var t0 := Time.get_ticks_usec()
	d._abrir_dia(dia)
	var antes := Time.get_ticks_usec()
	var llamada := (antes - t0) / 1000.0
	var congelado := llamada
	var peor := 0.0
	var propios: bool = not j.cercania.animos(dia, true).is_empty()
	var cuadros_vistos := 0
	var fin := antes + int(PLACA_MAX * 1e6)
	while Time.get_ticks_usec() < fin:
		await process_frame
		var ahora := Time.get_ticks_usec()
		var ms := (ahora - antes) / 1000.0
		antes = ahora
		peor = maxf(peor, ms)
		if ms > ETAPA_MAX:
			congelado += ms
		cuadros_vistos += 1
		if cuadros_vistos > 30 and (not propios or j.cercania.dias_hechos.has(dia)):
			break
	var recorridos: bool = not propios or j.cercania.dias_hechos.has(dia)
	if j.ui.modo == "corte":
		d.seguir()
	await process_frame
	_carga_dia()
	print(
		(
			"  carga de día %d: llamada %6.1f ms   congelado %6.0f ms   peor cuadro %6.1f ms%s"
			% [dia, llamada, congelado, peor, "   (con sus ánimos de luz)" if propios else ""]
		)
	)
	filas.append({"vista": "carga_dia %d" % dia, "ms": congelado, "peor": peor})
	if congelado > CARGA_DIA_MAX * 1000.0:
		excedidos.append("carga de día %d: %.0f ms > %.0f" % [dia, congelado, CARGA_DIA_MAX * 1000.0])
	if not recorridos:
		excedidos.append("carga de día %d: los ánimos del día no terminaron detrás de la placa" % dia)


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


## Las vistas de «Ahora no». Cada una salta a su tramo como el panel, deja pasar un momento de juego para
## que el día vista la escena y después mide con el mundo quieto (j.prueba): la cámara fija y, donde toca,
## la linterna de Julián barriendo hacia Nico.
func vistas_de_la_campana():
	var arenas: Array = preload("res://persecucion_arenas.gd").ARENAS
	var caja := [Vector3(-.2, 1.7, 4.2), Vector3(0, 1.0, -4)]
	# La tarde, con el sol y sus sombras: todos los días empiezan así.
	await trama("mar_caja", "cobrar")
	fijar(caja[0], caja[1])
	await medir("tarde_shop")
	await foto("tarde_shop")
	fijar(Vector3(10.6, 1.7, 6.4), Vector3(8.6, 1.2, 2.7))
	await medir("tarde_llegada")
	await foto("tarde_llegada")
	if j.afueras and j.afueras.relieve:
		var mirador: Vector3 = j.afueras.relieve.MIRADOR
		fijar(Vector3(mirador.x, mirador.z + 1.6, mirador.y), Vector3(0, 2, -6))
		await medir("loma_mirador")
		await foto("loma_mirador")
		var vega: Vector3 = j.afueras.relieve.SITIOS.vega
		fijar(Vector3(vega.x, vega.z + 1.6, vega.y), Vector3(-90.2, .4, -4.2))
		await medir("arroyo")
		await foto("arroyo")
	# Viernes: el playón con ella junto al surtidor, desde la puerta del shop.
	await trama("vie_fotos", "surtidor")
	fijar(Vector3(.3, 1.7, -5.6), Vector3(2.0, 1.0, -12))
	j.culpa.aparecer("surtidor_empapada", Vector3(3, 0, -9.6), j.nico.global_position, "empapada")
	await medir("niebla_playon")
	await foto("niebla_playon")
	# Jueves: el corte, con la linterna grande. La caja y la casilla del generador.
	await trama("jue_corte", "casilla", true)
	fijar(caja[0], caja[1])
	await medir("corte_shop")
	await foto("corte_shop")
	var casilla: Array = Ruta.PUNTOS["Casilla"]
	fijar(casilla[0] + Vector3.UP * 1.68, casilla[1])
	await medir("generador")
	await foto("generador")
	# Miércoles: el sendero con la linterna y el perro, y el claro con la figura.
	await trama("mie_perro", "huellas", true)
	var sendero: Array = Ruta.PUNTOS["Sendero"]
	fijar(sendero[0] + Vector3.UP * 1.58, sendero[1])
	await medir("sendero")
	await foto("sendero")
	await trama("mie_perro", "figura", true)
	var claro: Array = Ruta.PUNTOS["Agarre"]
	var figura := Vector3(-9.2, 0, 37.0)
	fijar(claro[0] + Vector3.UP * 1.0, figura + Vector3.UP * 1.3)
	if j.culpa.activa() == "":
		j.culpa.aparecer("entre_arboles", figura, j.nico.global_position)
	await medir("claro")
	await foto("claro")
	# Sábado: el apagón. Las dos linternas adentro, el playón sin una luz, el depósito y el tajamar.
	await trama("sab_estacion", "arena", true)
	fijar(caja[0], caja[1])
	barrer_desde(Vector3(1.4, 0, -2.6))
	await medir("apagon_shop")
	await foto("apagon_shop")
	await trama("sab_apagon", "cruza")
	fijar(Vector3(1.44, 1.7, -2.46), Vector3(-3.0, 1.1, -16.0))
	barrer_desde(Vector3(-1.0, 0, -11.0))
	await medir("apagon_playon")
	await foto("apagon_playon")
	await trama("sab_deposito", "puerta", true)
	fijar(Vector3(6.4, 1.7, 1.9), Vector3(7.9, 1.1, 3.6))
	barrer_desde(arenas[1].nodos["vano"])
	await medir("apagon_deposito")
	await foto("apagon_deposito")
	await trama("sab_tajamar", "arena", true)
	fijar(Vector3(-43.0, 1.6, 52.4), Vector3(-54.0, .4, 46.0))
	barrer_desde(arenas[3].nodos["entrada"])
	await medir("tajamar")
	await foto("tajamar")
	soltar()


## Salta a una fila del panel y deja la vista lista para medir: sin HUD, con el mundo quieto y, si se pide,
## con la linterna grande de Nico prendida en la mano.
func trama(tramo: String, paso: String, linterna := false):
	soltar()
	Ruta.iniciar(j, _fila(tramo, paso))
	j.prueba = true
	j.hud.hide()
	if linterna:
		var d = j.desvio
		d.datos.linterna = "tiene"
		d.datos.linterna_pilas = 1.0
		j.linterna.reponer(d.datos)
		j.objetos.agarrar(j.linterna.cuerpo)
		j.linterna.prender(true)
	# Un momento de juego: el día pone a su gente, la corriente y las luces del tramo.
	for n in 45:
		j.tick(1.0 / 30.0)
	if j.ui.modo == "dialogo":
		j.ui.aceptada.emit(0)
	await cuadros(10)


## Con --csv, un cuadro de la vista medida al lado del CSV (vista_<nombre>_<calidad>.png): es la ventana del
## juego, nunca el escritorio. Sirve para ver que se midió lo que dice el nombre.
func foto(nombre: String):
	if csv == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var calidad: String = str(j.ajustes.valores.get("calidad", "")).to_lower()
	j.vista.get_texture().get_image().save_png("%s/vista_%s_%s.png" % [csv.get_base_dir(), nombre, calidad])


## La cámara queda clavada mientras se mide: lo que lleve Nico en la mano llega con él.
func fijar(desde: Vector3, hacia: Vector3):
	_fija = [desde, hacia]
	camara(desde, hacia)


## Julián parado en `pie`, alumbrando hacia Nico y barriendo a los costados.
func barrer_desde(pie: Vector3):
	_barre = [pie]


func soltar():
	_fija = []
	_barre = []


func _sostener():
	if _fija.is_empty():
		return
	camara(_fija[0], _fija[1])
	if _barre.is_empty() or not j.persecucion.activa:
		return
	var pie: Vector3 = _barre[0]
	var actor = j.gente._actores[j.persecucion.ID]
	actor.raiz.show()
	actor.raiz.position = pie
	var hacia: Vector3 = _fija[0] - pie
	hacia.y = 0
	actor.raiz.rotation.y = atan2(hacia.x, hacia.z)
	var origen: Vector3 = pie + Vector3.UP * 1.08
	var giro := sin(Time.get_ticks_msec() / 1000.0 * TAU * .8) * .8
	var objetivo: Vector3 = origen + hacia.normalized().rotated(Vector3.UP, giro) * 5.0 + Vector3.DOWN * .4
	j.persecucion._mano.look_at_from_position(origen, objetivo)
	j.persecucion.foco.show()


func _fila(tramo: String, paso: String) -> int:
	for i in Ruta.ESCENAS.size():
		if Ruta.ESCENAS[i][0] == tramo and Ruta.ESCENAS[i][1] == paso:
			return i
	return _escena(tramo)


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
	var entrar := func(): Ruta.iniciar(j, _escena("mar_surtidor"))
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
		if j.desvio.fase != "mar_surtidor":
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
	for sufijo in ["", ".partida", ".partida.dias", ".partida.dias.tmp", ".ritmo"]:
		var ruta: String = _ajustes + sufijo
		if FileAccess.file_exists(ruta):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
