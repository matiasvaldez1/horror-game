extends SceneTree
## Cuánto cuestan el fondo y el tajamar de noche, con las linternas encima. Con ventana y sin vsync:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy \
##     --script res://medicion/medir_fondo.gd -- [--calidad Baja] [--csv <ruta>] [--segundos 6] [--capturas <carpeta>]
## Entra como el jugador (Empezar con su carga y el recorrido de miradores) y salta al tramo de cada vista.
## Vistas: `sendero` (de la cota 9 hacia la bifurcación, con el perro y las matas), `claro` (del tala a la
## tierra) y `tajamar` (el paredón y el agua con la neblina). Cada una se mide sin focos, con el de Nico
## (14 m, 20°, sin sombra) y con los dos: el de Nico más el de Julián (11 m, 16°, con sombra, meta `sombra`),
## que recorre el lugar barriendo. Las coberturas son las únicas mallas del monte que proyectan: las
## llamadas de más entre «foco» y «dos_focos» son sus sombras. Compatibility no informa aparte las
## llamadas de los mapas de sombra: van sumadas a las de la vista.
## Al final mide la entrada a los sectores: Nico lejos (el fondo y el tajamar apagados) y de golpe en la
## tranquerita, dos veces. El peor cuadro de la primera es lo que costaría entrar sin haberlos visto nunca.
## Sale con código 1 si una vista pasa su tope (TOPES) o si entrar al sector deja un cuadro sobre ENTRADA_MAX.
const Ruta = preload("res://medicion/dias_dev.gd")
const Fondo = preload("res://fondo.gd")
const FOCO_JULIAN := [11.0, 16.0, 4.2]
const FOCO_NICO := [14.0, 20.0, 3.4]
## [p95 ms, llamadas de dibujo, peor cuadro ms] con los dos focos (técnico §4.1).
const TOPES := [10.0, 600, 40.0]
const ENTRADA_MAX := 50.0
## [vista, tramo, desde, hacia, por dónde va la mano de Julián (a 1,15 m del piso)]
const VISTAS := [
	[
		"sendero",
		"mie_perro",
		Vector3(1.4, 1.6, 18.6),
		Vector3(-9.0, 1.1, 27.0),
		[Vector3(-3.0, 1.15, 22.0), Vector3(-8.0, 1.15, 26.0), Vector3(-13.0, 1.15, 30.0), Vector3(-8.0, 1.15, 26.0)]
	],
	[
		"claro",
		"mie_perro",
		Vector3(-6.6, 1.6, 40.2),
		Vector3(-3.6, .2, 45.2),
		[Vector3(-7.0, 1.15, 35.6), Vector3(-6.6, 1.15, 38.4), Vector3(-7.4, 1.15, 37.0)]
	],
	[
		"tajamar",
		"jue_mochila",
		Vector3(-43.0, 1.6, 52.4),
		Vector3(-54.0, .4, 46.0),
		[Vector3(-39.0, 1.15, 50.4), Vector3(-41.6, 1.15, 52.0), Vector3(-40.0, 1.15, 53.6)]
	],
]
## [variante, foco de Nico, foco de Julián con sombra]
const VARIANTES := [["sin_foco", false, false], ["foco", true, false], ["dos_focos", true, true]]

var j
var segundos := 6.0
var csv := ""
var capturas := ""
var filas := []
var excedidos := []
var mano: Node3D
var julian: SpotLight3D
var nico: SpotLight3D
var _mira := []
var _vista_rid: RID
var _ajustes := "user://medir_fondo_%d.cfg" % OS.get_process_id()


func _initialize():
	set_meta(&"tn_archivo_ajustes", _ajustes)
	set_meta(&"tn_partida", _ajustes + ".partida")
	set_meta(&"tn_ritmo", _ajustes + ".ritmo")
	if DisplayServer.get_name() == "headless":
		printerr("Se necesita una ventana con renderizado.")
		quit(1)
		return
	segundos = float(_arg("--segundos", "6"))
	csv = _arg("--csv", "")
	capturas = _arg("--capturas", "")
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
	# Sin foco la ventana pausa el juego: acá no. Y la cámara se sostiene en cada cuadro.
	process_frame.connect(_sostener)
	await cuadros(60)
	var t0 := Time.get_ticks_usec()
	j.historia.elegir_modo(preload("res://copy.gd").t("menu.inicio"))
	await process_frame
	while j.carga:
		await process_frame
	print("  empezar %.0f ms · calidad %s" % [(Time.get_ticks_usec() - t0) / 1000.0, j.ajustes.valores.calidad])
	j.historia.jugar()
	await cuadros(10)
	_vista_rid = j.vista.get_viewport_rid()
	_colgar()
	for v: Array in VISTAS:
		await vista(v)
	await entrada()
	if csv != "":
		_guardar()
	process_frame.disconnect(_sostener)
	await j.apagar_audio_de_prueba()
	for sufijo in ["", ".partida", ".partida.dias", ".partida.dias.tmp", ".ritmo"]:
		if FileAccess.file_exists(_ajustes + sufijo):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(_ajustes + sufijo))
	if excedidos.is_empty():
		print("FONDO OK")
	else:
		print("FONDO EXCEDIDO: ", ", ".join(excedidos))
	quit(0 if excedidos.is_empty() else 1)


func _sostener():
	if j.pausa:
		j.poner_pausa(false)
	if _mira.size() == 2:
		_apuntar()


func _apuntar():
	var n = j.nico
	var desde: Vector3 = _mira[0]
	n.position = Vector3(desde.x, 0, desde.z)
	n.velocity = Vector3.ZERO
	n.cam.position = Vector3.UP * desde.y
	var rumbo: Vector3 = _mira[1] - desde
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)


## Los dos focos, como van a existir en el juego (§4.3 del plan técnico): ocultos hasta que se miden.
func _colgar():
	mano = Node3D.new()
	mano.name = "mano_de_medicion"
	j.mundo.add_child(mano)
	julian = _foco(mano, FOCO_JULIAN, "#fff1d0")
	julian.set_meta("sombra", true)
	julian.shadow_enabled = true
	nico = _foco(j.nico.cam, FOCO_NICO, "#eef3ff")
	nico.position = Vector3(.2, -.25, -.1)
	nico.set_meta("sombra", false)
	# La calidad decide si la sombra pedida se dibuja: en Baja no hay sombras.
	j.aplicar_calidad(j.ajustes.CALIDADES[j.ajustes.valores.calidad])


func _foco(padre: Node3D, datos: Array, color: String) -> SpotLight3D:
	var l := SpotLight3D.new()
	l.spot_range = datos[0]
	l.spot_angle = datos[1]
	l.light_energy = datos[2]
	l.light_color = Color(color)
	l.light_specular = .1
	l.visible = false
	padre.add_child(l)
	return l


## La mano en la fracción `f` (0 a 1) de la ronda, barriendo el haz a los costados y hacia Nico.
func llevar(ronda: Array, f: float):
	var n := ronda.size()
	var tramo := fposmod(f, 1.0) * n
	var a: Vector3 = ronda[int(tramo) % n]
	var b: Vector3 = ronda[(int(tramo) + 1) % n]
	mano.position = a.lerp(b, tramo - floorf(tramo))
	var hacia: Vector3 = (_mira[1] if int(f * 4.0) % 2 == 0 else _mira[0]) - mano.position
	hacia.y = 0
	var giro := sin(f * TAU * 5.0) * .7
	mano.look_at(mano.position + hacia.normalized().rotated(Vector3.UP, giro) + Vector3.DOWN * .14)


func vista(v: Array):
	Ruta.iniciar(j, Ruta.fila(v[1]))
	j.prueba = true
	j.hud.hide()
	j.fondo.tranquera(true)
	j.fondo.rastro(true)
	# El perro, donde lo encuentra la vista del sendero.
	j.perro.atar(Vector3(-4.6, 0, 23.2), 2.4, "sentado")
	_mira = [v[2], v[3]]
	_apuntar()
	await cuadros(40)
	for variante: Array in VARIANTES:
		nico.visible = variante[1]
		julian.visible = variante[2]
		julian.shadow_enabled = variante[2] and j.ajustes.CALIDADES[j.ajustes.valores.calidad][2]
		var fila: Dictionary = await medir(v[0], variante[0], v[4])
		if variante[0] == "dos_focos":
			if fila.p95 > TOPES[0] or fila.llamadas_vista_max > TOPES[1] or fila.peor > TOPES[2]:
				excedidos.append(v[0])
			if capturas != "":
				llevar(v[4], .1)
				await cuadros(4)
				await RenderingServer.frame_post_draw
				j.vista.get_texture().get_image().save_png(
					"%s/fondo_%s_%s.png" % [capturas, v[0], str(j.ajustes.valores.calidad).to_lower()]
				)
	nico.visible = false
	julian.visible = false


## Una vuelta rápida (lo que tira ahí es compilación) y después `segundos` con la mano dando otra vuelta.
func medir(nombre: String, variante: String, ronda: Array) -> Dictionary:
	llevar(ronda, 0.0)
	await cuadros(20)
	var antes := Time.get_ticks_usec()
	var t0 := antes
	var previo := 0.0
	while Time.get_ticks_usec() - t0 < 2e6:
		llevar(ronda, (Time.get_ticks_usec() - t0) / 2e6)
		await process_frame
		var ahora := Time.get_ticks_usec()
		previo = maxf(previo, (ahora - antes) / 1000.0)
		antes = ahora
	var tiempos := PackedFloat64Array()
	var llamadas := 0.0
	var tope := 0.0
	var primitivas := 0.0
	antes = Time.get_ticks_usec()
	t0 = antes
	while Time.get_ticks_usec() - t0 < segundos * 1e6:
		llevar(ronda, (Time.get_ticks_usec() - t0) / (segundos * 1e6))
		await process_frame
		var ahora := Time.get_ticks_usec()
		tiempos.append((ahora - antes) / 1000.0)
		antes = ahora
		var k := RenderingServer.viewport_get_render_info(
			_vista_rid,
			RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE,
			RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME
		)
		llamadas += k
		tope = maxf(tope, k)
		primitivas += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
	var n := tiempos.size()
	var orden := tiempos.duplicate()
	orden.sort()
	var suma := 0.0
	for t in tiempos:
		suma += t
	var sombras := 0
	var focos := 0
	for l in root.find_children("*", "Light3D", true, false):
		if l.is_visible_in_tree():
			focos += 1
			if l.shadow_enabled:
				sombras += 1
	var fila := {
		"vista": nombre,
		"variante": variante,
		"calidad": j.ajustes.valores.calidad,
		"tramo": j.desvio.fase,
		"segundos": segundos,
		"ms": snappedf(suma / n, .001),
		"p95": snappedf(orden[int(n * .95)], .001),
		"peor": snappedf(orden[n - 1], .001),
		"llamadas_vista": snappedf(llamadas / n, .1),
		"llamadas_vista_max": tope,
		"primitivas": snappedf(primitivas / n, 1.0),
		"luces": focos,
		"sombras": sombras,
		"previa_peor": snappedf(previo, .001),
	}
	filas.append(fila)
	print(
		(
			"  %-8s %-10s  %.2f ms · p95 %.2f · peor %.1f · llamadas %.0f (máx %.0f) · sombras %d · previa %.1f"
			% [nombre, variante, fila.ms, fila.p95, fila.peor, fila.llamadas_vista, tope, sombras, previo]
		)
	)
	return fila


## Entrar a los sectores: de lejos (apagados) a la tranquerita, mirando el sendero. Dos veces.
func entrada():
	for pasada in 2:
		_mira = [Vector3(110, 1.6, 100), Vector3(100, 1.2, 90)]
		_apuntar()
		j.cercania.barrer()
		await cuadros(30)
		var apagados: bool = not j.cercania.activo("fondo") and not j.cercania.activo("tajamar")
		_mira = [Vector3(6.6, 1.6, 8.6), Vector3(2.0, 1.2, 18.0)]
		_apuntar()
		var antes := Time.get_ticks_usec()
		var peor := 0.0
		# Un segundo largo: la cercanía barre cinco veces por segundo y el sector prende en uno de esos barridos.
		var t0 := antes
		while Time.get_ticks_usec() - t0 < 1.2e6:
			await process_frame
			var ahora := Time.get_ticks_usec()
			peor = maxf(peor, (ahora - antes) / 1000.0)
			antes = ahora
		var prendidos: bool = j.cercania.activo("fondo") and j.cercania.activo("tajamar")
		print(
			(
				"  entrada al sector %d: peor cuadro %.1f ms%s"
				% [pasada + 1, peor, "" if apagados and prendidos else " (no cambió)"]
			)
		)
		(
			filas
			. append(
				{
					"vista": "entrada_sector",
					"variante": "pasada_%d" % (pasada + 1),
					"calidad": j.ajustes.valores.calidad,
					"tramo": j.desvio.fase,
					"peor": snappedf(peor, .001),
				}
			)
		)
		if peor > ENTRADA_MAX or not apagados or not prendidos:
			excedidos.append("entrada_sector")


func _guardar():
	var f := FileAccess.open(csv, FileAccess.WRITE)
	var claves: Array = filas[0].keys()
	f.store_line(",".join(claves))
	for fila in filas:
		var valores := []
		for k in claves:
			valores.append(str(fila.get(k, "")))
		f.store_line(",".join(valores))
	print("  csv ", csv)
