extends SceneTree
## Lo que cuesta el arroyo (arroyo.gd) y si tironea la primera vez que se lo mira. Con ventana:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy
##     --script res://medicion/medir_arroyo.gd -- [--sin-presentar] [--calidad Baja] [--csv <ruta>]
## Entra a la campaña como quien juega (con la carga y su precalentado) y, de tarde y de noche, se para en
## cada vista del arroyo: anota el peor de los primeros cuadros (el tirón de la primera mirada: lo que
## compilaría un sombreador sin precalentar), el p95 de los que siguen y las llamadas de dibujo; después
## repite con el arroyo oculto, para saber cuánto pone. Sale con 1 si un tirón pasa TIRON_MAX o si el arroyo
## pone más de CUESTA_MAX ms o de LLAMADAS_MAX llamadas en una vista.
const Ruta = preload("res://medicion/dias_dev.gd")
const Relieve = preload("res://relieve.gd")
const TIRON_MAX := 50.0
const CUESTA_MAX := 1.5
const LLAMADAS_MAX := 8
const HORAS := {"tarde": ["mie_turno", "sms"], "noche": ["vie_sola", "sergio_se_va"]}
const M := Relieve.MIRADOR
## [nombre, desde, hacia]. La altura de `desde` va sobre el terreno.
const VISTAS := [
	["vega", Vector3(-80.6, 1.6, 5.4), Vector3(-90.2, .4, -4.2)],
	["vado", Vector3(-85.2, 1.6, -1.6), Vector3(-89.4, .1, 2.6)],
	["agua_a_los_pies", Vector3(-87.0, 1.6, .2), Vector3(-87.8, 0, 1.2)],
	["alcantarilla", Vector3(-82.2, 1.6, -11.4), Vector3(-84, .4, -17)],
	["mirador", Vector3(M.x, 1.6, M.y), Vector3(-88, 0, -2)],
	["enfrente", Vector3(-66.4, 1.6, -51), Vector3(-76, .2, -62)],
	["ruta", Vector3(-74, 1.6, -21.2), Vector3(-86, .4, -30.5)],
]

var j
var filas: Array = []
var fallos := 0


func _initialize():
	if "--sin-presentar" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		RenderingServer.render_loop_enabled = false
		process_frame.connect(func(): RenderingServer.force_draw(false))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://medir_arroyo_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("ejecutar")


func _arg(nombre: String, defecto: String) -> String:
	var args := OS.get_cmdline_user_args()
	var i := args.find(nombre)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else defecto


func camara(desde: Vector3, hacia: Vector3):
	var n = j.nico
	var r = j.afueras.relieve
	var base: float = r.suelo(desde.x, desde.z) - Relieve.HUNDIDO if Relieve.a_lo_llano(desde.x, desde.z) > 0.0 else 0.0
	n.position = Vector3(desde.x, base, desde.z)
	n.velocity = Vector3.ZERO
	n.altura = desde.y
	n.cam.position = Vector3.UP * desde.y
	var rumbo: Vector3 = hacia - Vector3(desde.x, base + desde.y, desde.z)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	j.adentro = false
	j.cercania.barrer()


## Los milisegundos de cada uno de los `n` cuadros que siguen, y las llamadas de dibujo del último.
func cuadros(n: int) -> Array:
	var tiempos := PackedFloat32Array()
	var antes := Time.get_ticks_usec()
	for i in n:
		await process_frame
		await RenderingServer.frame_post_draw
		var ahora := Time.get_ticks_usec()
		tiempos.append((ahora - antes) / 1000.0)
		antes = ahora
	var llamadas := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	return [tiempos, llamadas]


func p95(tiempos: PackedFloat32Array) -> float:
	var orden := Array(tiempos)
	orden.sort()
	return orden[mini(orden.size() - 1, int(orden.size() * .95))]


func mostrar(valor: bool):
	var a = j.afueras.relieve.arroyo
	for n in a.aguas.values():
		n.visible = valor
	for raiz in [j.afueras.relieve, j.cercania.sectores.bajo.raiz]:
		for n in raiz.find_children("*", "MeshInstance3D", true, false):
			if n.name in ["arroyo_lecho", "ribera_enfrente"]:
				n.visible = valor


func _sin_pausa():
	if j and j.pausa:
		j.poner_pausa(false)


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
		if Time.get_ticks_msec() >= proxima:
			proxima = Time.get_ticks_msec() + 400
			var e := InputEventKey.new()
			e.keycode = KEY_E
			e.physical_keycode = KEY_E
			e.pressed = true
			j._input(e)
		await process_frame


func hora(id: String):
	var tramo: Array = HORAS[id]
	var fila := Ruta.fila(tramo[0])
	for i in Ruta.ESCENAS.size():
		if Ruta.ESCENAS[i][0] == tramo[0] and Ruta.ESCENAS[i][1] == tramo[1]:
			fila = i
	Ruta.iniciar(j, fila)
	await create_timer(1.5).timeout
	j.prueba = true
	j.poner_pausa(false)
	j.hud.hide()
	j.ui.limpiar()
	j.clima.rayos_automaticos = false
	# El ánimo de luz del tramo termina de asentarse antes de medir nada.
	await create_timer(8.0).timeout


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await process_frame
	j = current_scene
	var calidad := _arg("--calidad", "")
	if calidad != "":
		j.ajustes.calidad(calidad)
	if j.afueras.relieve == null or j.afueras.relieve.arroyo == null:
		print("MEDIR ARROYO | sin relieve no hay arroyo")
		quit(0)
		return
	# La campaña, por Empezar: con la carga y el precalentado de quien juega. Y la apertura del martes, con
	# la tecla, hasta que la cámara que dibuja sea la de Nico (como medir_rendimiento.gd).
	process_frame.connect(_sin_pausa)
	j.historia.elegir_modo(preload("res://copy.gd").t("menu.inicio"))
	while j.carga:
		await process_frame
	await _pasar_apertura()
	if j.vista.get_camera_3d() != j.nico.cam:
		print("MEDIR ARROYO | inválida: la cámara de Nico no es la que dibuja")
		quit(1)
		return
	for id in HORAS:
		await hora(id)
		for z in VISTAS:
			# La primera mirada: la cámara llega de golpe, como al doblar el lomo.
			camara(Vector3(0, 1.6, -8), Vector3(0, 1.4, -30))
			await cuadros(8)
			camara(z[1], z[2])
			var primeros: Array = await cuadros(6)
			var tiron := 0.0
			for t in primeros[0]:
				tiron = maxf(tiron, t)
			# Con y sin el arroyo, de a tandas alternadas: lo que cambia la máquina entre una y otra no cuenta.
			await cuadros(40)
			var con := [PackedFloat32Array(), 0]
			var sin := [PackedFloat32Array(), 0]
			for tanda in 4:
				var esta: Array = await cuadros(60)
				con[0].append_array(esta[0])
				con[1] = esta[1]
				mostrar(false)
				await cuadros(4)
				esta = await cuadros(60)
				sin[0].append_array(esta[0])
				sin[1] = esta[1]
				mostrar(true)
				await cuadros(4)
			var cuesta := p95(con[0]) - p95(sin[0])
			var llamadas: int = con[1] - sin[1]
			filas.append([id, z[0], tiron, p95(con[0]), p95(sin[0]), con[1], sin[1]])
			var mal := tiron > TIRON_MAX or cuesta > CUESTA_MAX or llamadas > LLAMADAS_MAX
			if mal:
				fallos += 1
			print(
				(
					"  %-6s %-16s tirón %5.1f ms · p95 %5.2f ms (sin el arroyo %5.2f) · llamadas %4d (sin %4d)%s"
					% [id, z[0], tiron, p95(con[0]), p95(sin[0]), con[1], sin[1], "  <-- PASA" if mal else ""]
				)
			)
	var csv := _arg("--csv", "")
	if csv != "":
		var archivo := FileAccess.open(csv, FileAccess.WRITE)
		archivo.store_line("hora,vista,tiron_ms,p95_ms,p95_sin_arroyo_ms,llamadas,llamadas_sin_arroyo")
		for f in filas:
			archivo.store_line("%s,%s,%.2f,%.3f,%.3f,%d,%d" % f)
		archivo.close()
	process_frame.disconnect(_sin_pausa)
	await j.apagar_audio_de_prueba()
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		var ruta: String = get_meta(k)
		for sufijo in ["", ".dias", ".dias.tmp"]:
			if FileAccess.file_exists(ruta + sufijo):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta + sufijo))
	print("MEDIR ARROYO | %s | %d fuera de tope" % ["OK" if fallos == 0 else "PASA", fallos])
	quit(1 if fallos else 0)
