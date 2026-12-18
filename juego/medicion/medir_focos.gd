extends SceneTree
## Guion descartable de la 4.0: cuánto cuesta una linterna con sombra que se mueve y qué combinaciones de
## luz compilan la primera vez. Con ventana y sin vsync:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy \
##     --script res://medicion/medir_focos.gd -- [--parte barrido|combos] [--calidad Baja] [--csv <ruta>]
##     [--segundos 20] [--orden red|apagon] [--explorar] [--casos salon,salon_apagon] [--capturas <carpeta>]
## Entra como el jugador (Empezar con su carga y el recorrido de miradores), salta a las 03:12 y congela la
## historia. Con --explorar mide la estación de noche sin la trama (el modo Explorar): el salón pelado.
## Las dos partes van en procesos separados: `combos` necesita los sombreadores como los deja la carga,
## sin que el barrido haya compilado nada antes.
## `barrido`: un SpotLight3D de 11 m y 16° con sombra (meta `sombra`, la que respeta turno.aplicar_calidad)
## colgado de un nodo que recorre el lugar. Casos: el salón iluminado, el salón con las luces de red ocultas
## (el apagón simulado), el salón con las luces de red en energía cero, el salón iluminado sin la sombra
## del foco de la caja, el playón con niebla espesa con y sin luces, y el depósito a oscuras. Variantes de
## cada caso: sin foco, foco sin sombra, foco con sombra y los dos focos (el de Nico en la cámara, sin
## sombra, más el que barre). Cada variante da primero una vuelta rápida (lo que tira ahí es compilación:
## el haz toca materiales con una combinación de luces nueva) y después mide la vuelta entera: llamadas de
## dibujo (media y máximo, del cuadro y de la vista) y p95. Compatibility no informa aparte las llamadas
## de los mapas de sombra: van sumadas a las de la vista.
## `combos`: los dos focos ocultos se hacen visibles en el playón, el shop y el depósito, con alumbrado,
## con la emergencia del corte (sólo el salón) y en el apagón. Cada combinación se muestra dos veces: lo
## que tarda de más la primera es compilación. --orden apagon empieza por el apagón.
const Ruta = preload("res://medicion/desvio_dev.gd")
## El foco de la mano de Julián y el de Nico (§3.6 del plan técnico): alcance, medio ángulo, energía.
const FOCO_JULIAN := [11.0, 16.0, 4.2]
const FOCO_NICO := [14.0, 20.0, 3.4]
## Densidad de niebla efectiva para el playón (la de siempre anda entre .011 y .017).
const NIEBLA := .08
## Un cuadro de más de esto la primera vez es un tirón que hay que precalentar.
const TIRON := 50.0
## Segundos de la vuelta rápida que va antes de cada medición.
const VUELTA_PREVIA := 3.0
## Por dónde va la mano que lleva el foco (a 1,15 m del piso) y desde dónde mira Nico.
const LUGARES := {
	"salon":
	{
		"camara": [Vector3(-.2, 1.7, 4.2), Vector3(0, 1.0, -4)],
		"ronda":
		[
			Vector3(1.4, 1.15, -3.2),
			Vector3(-.6, 1.15, -2.6),
			Vector3(-.6, 1.15, 1.4),
			Vector3(2.5, 1.15, 1.4),
			Vector3(2.5, 1.15, -2.6)
		],
	},
	"playon":
	{
		"camara": [Vector3(.3, 1.7, -5.6), Vector3(2.0, 1.0, -12)],
		"ronda": [Vector3(-4, 1.15, -7), Vector3(6, 1.15, -7), Vector3(6, 1.15, -11.5), Vector3(-4, 1.15, -11.5)],
	},
	"deposito":
	{
		"camara": [Vector3(5.5, 1.7, 2.5), Vector3(8.3, 1.2, 2.4)],
		"ronda": [Vector3(5.6, 1.15, 1.6), Vector3(7.6, 1.15, 1.6), Vector3(7.6, 1.15, 3.6), Vector3(5.6, 1.15, 3.6)],
	},
}
## [caso, lugar, luces de red ("red", "ocultas", "cero" o "planas"), niebla espesa]
const CASOS := [
	["salon", "salon", "red", false],
	["salon_apagon", "salon", "ocultas", false],
	["salon_cero", "salon", "cero", false],
	["salon_planas", "salon", "planas", false],
	["playon_niebla", "playon", "red", true],
	["playon_apagon", "playon", "ocultas", true],
	["deposito_apagon", "deposito", "ocultas", false],
]
## [variante, foco de Julián, con sombra, foco de Nico, parte de `segundos` que se mide]
const VARIANTES := [
	["sin_foco", false, false, false, .5],
	["foco", true, false, false, .5],
	["foco_sombra", true, true, false, 1.0],
	["dos_focos", true, true, true, .5],
]
## Las combinaciones de la parte `combos`: [rótulo, foco de Julián, con sombra, foco de Nico, relámpago].
## Las del relámpago sólo se prueban con alumbrado (el sábado no hay rayos).
const COMBOS := [
	["sin foco", false, false, false, false],
	["un foco", false, false, true, false],
	["rayo", false, false, false, true],
	["un foco y rayo", false, false, true, true],
	["foco con sombra", true, true, false, false],
	["dos focos", true, true, true, false],
]
## Estados de la red en `combos`: con alumbrado, la emergencia del corte (sólo queda el foco con sombra de
## la caja, y sólo se mira en el salón) y el apagón.
const ESTADOS := {"red": "con", "emergencia": "emergencia", "ocultas": "sin"}

var j
var segundos := 20.0
var csv := ""
var filas := []
var mano: Node3D
var julian: SpotLight3D
var nico: SpotLight3D
## Todos los focos fijos del mundo (omni y spot). Se anotan en cada red(): la trama vieja crea luces al
## entrar a una etapa (la de emergencia de la caja, las de los autos).
var _fijas: Array[Light3D] = []
## "red", "ocultas" o "cero": lo que el caso en curso hizo con las luces de red.
var _modo := "red"
## Las luces de red que tocó el caso en curso: [luz, energía de antes]; -1 si se ocultó y -2 si sólo
## perdió la sombra.
var _red := []
## Las que volvieron a prenderse solas durante la medición (alguien que no pasa por un dueño único).
var _rebeldes := {}
var _niebla := false
var _explorar := false
## Desde dónde mira Nico en el caso en curso: se sostiene en cada cuadro (la trama vieja puede moverlo).
var _mira := []
var _vista_rid: RID
var _ajustes := "user://medir_focos_%d.cfg" % OS.get_process_id()
var _proceso := 0
var _pre := 0
var _post := 0


func _initialize():
	set_meta(&"tn_archivo_ajustes", _ajustes)
	set_meta(&"tn_partida", _ajustes + ".partida")
	set_meta(&"tn_ritmo", _ajustes + ".ritmo")
	if DisplayServer.get_name() == "headless":
		printerr("Se necesita una ventana con renderizado.")
		quit(1)
		return
	segundos = float(_arg("--segundos", "20"))
	csv = _arg("--csv", "")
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
	var copy = preload("res://copy.gd")
	_explorar = "--explorar" in OS.get_cmdline_user_args()
	var t0 := Time.get_ticks_usec()
	j.historia.elegir_modo(copy.t("portada.explorar_estacion") if _explorar else copy.t("menu.inicio"))
	await process_frame
	while j.carga:
		await process_frame
	print(
		(
			"  %s %.0f ms · calidad %s"
			% ["explorar" if _explorar else "empezar", (Time.get_ticks_usec() - t0) / 1000.0, j.ajustes.valores.calidad]
		)
	)
	await cuadros(10)
	# Sin foco la ventana pausa el juego: acá no. Y lo que el caso fijó se sostiene en cada cuadro.
	process_frame.connect(_sostener)
	if _explorar:
		await create_timer(1.0).timeout
	else:
		j.historia.jugar()
		await cuadros(10)
	_vista_rid = j.vista.get_viewport_rid()
	_colgar()
	await entrar()
	await cuadros(60)
	if _arg("--parte", "barrido") == "combos":
		await combos()
	else:
		await barrido()
	if csv != "":
		_guardar()
	process_frame.disconnect(_sostener)
	await j.apagar_audio_de_prueba()
	for sufijo in ["", ".partida", ".partida.desvio", ".partida.desvio.tmp", ".ritmo"]:
		if FileAccess.file_exists(_ajustes + sufijo):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(_ajustes + sufijo))
	print("FOCOS OK")
	quit(0)


## Vuelve a las 03:12 con la historia congelada, la tormenta entera y sin relámpagos. Se repite antes de
## cada caso: la trama vieja sigue andando por sus actores y a veces se lleva la cámara.
func entrar():
	red("red")
	if not _explorar:
		Ruta.iniciar(j, _escena("amenaza"), true, false)
	j.prueba = true
	j.hud.hide()
	j.clima.rayos_automaticos = false
	j.clima.forzar("tormenta", 600.0)
	j.clima.intensidad = 1.0
	await cuadros(30)


## Si la historia dejó la fase que se medía.
func _corrida() -> bool:
	return not _explorar and j.desvio.fase != "amenaza"


## Los dos focos, ocultos desde antes de medir, como van a existir en el juego (§4.3 del plan técnico).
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


func _sostener():
	if j.pausa:
		j.poner_pausa(false)
	if _mira.size() == 2:
		_apuntar()
	if _modo in ["ocultas", "emergencia"]:
		for l in _fijas:
			if _modo == "emergencia" and l.get_meta("sombra", false):
				continue
			if is_instance_valid(l) and l.visible and l.is_visible_in_tree():
				if not _red.any(func(par): return par[0] == l):
					_red.append([l, -1.0])
				l.visible = false
				_rebeldes[str(l.name) + " de " + str(l.get_parent().name)] = true
	elif _modo == "cero":
		for l in _fijas:
			if is_instance_valid(l) and l.light_energy > 0.0 and l.is_visible_in_tree():
				if not _red.any(func(par): return par[0] == l):
					_red.append([l, l.light_energy])
				l.light_energy = 0.0
				_rebeldes[str(l.name) + " de " + str(l.get_parent().name)] = true
	if _niebla:
		# clima._pintar() la recalcula desde su base en cada cuadro.
		var clima = j.clima
		clima._base.densidad = NIEBLA / (.7 + .6 * clima.intensidad)


## Las luces de red: todo foco fijo prendido. Quedan afuera el sol y el rayo (direccionales) y los dos
## focos de mano. `modo`: "red" las deja, "ocultas" es el apagón simulado, "cero" les baja la energía,
## "emergencia" oculta todas menos la que proyecta sombra (el foco de la caja) y "planas" las deja
## prendidas pero sin sombra.
func red(modo: String):
	for par in _red:
		if is_instance_valid(par[0]):
			if par[1] < -1.5:
				par[0].shadow_enabled = true
			elif par[1] < 0.0:
				par[0].visible = true
			else:
				par[0].light_energy = par[1]
	_red.clear()
	_modo = modo
	_fijas.clear()
	for l in root.find_children("*", "Light3D", true, false):
		if not (l is DirectionalLight3D or l == julian or l == nico):
			_fijas.append(l)
	if modo == "red":
		return
	for l in _fijas:
		if not is_instance_valid(l) or not l.is_visible_in_tree():
			continue
		if modo == "emergencia" and l.get_meta("sombra", false):
			continue
		if modo == "planas":
			if l.shadow_enabled:
				_red.append([l, -2.0])
				l.shadow_enabled = false
		elif modo in ["ocultas", "emergencia"]:
			_red.append([l, -1.0])
			l.visible = false
		elif l.light_energy > 0.0:
			_red.append([l, l.light_energy])
			l.light_energy = 0.0


func niebla(valor: bool):
	if valor == _niebla:
		return
	_niebla = valor
	if valor:
		set_meta(&"densidad", j.clima._base.densidad)
	else:
		j.clima._base.densidad = get_meta(&"densidad")


func camara(desde: Vector3, hacia: Vector3):
	_mira = [desde, hacia]
	_apuntar()
	j.adentro = j.interior(j.nico.position)
	j.sonido.set_inside(j.adentro)


func _apuntar():
	var n = j.nico
	var desde: Vector3 = _mira[0]
	n.position = Vector3(desde.x, 0, desde.z)
	n.velocity = Vector3.ZERO
	n.cam.position = Vector3.UP * desde.y
	var rumbo: Vector3 = _mira[1] - desde
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)


## La mano en la fracción `f` (0 a 1) de la ronda: camina el polígono y barre el haz a los costados.
func llevar(ronda: Array, f: float):
	var n := ronda.size()
	var tramo := fposmod(f, 1.0) * n
	var a: Vector3 = ronda[int(tramo) % n]
	var b: Vector3 = ronda[(int(tramo) + 1) % n]
	mano.position = a.lerp(b, tramo - floorf(tramo))
	var rumbo := (b - a).normalized()
	var giro := sin(f * TAU * 9.0) * 1.1
	mano.look_at(mano.position + rumbo.rotated(Vector3.UP, giro) + Vector3.DOWN * .12)


func _luces() -> Dictionary:
	var r := {"omni": 0, "spot": 0, "dir": 0, "sombras": 0}
	for l in root.find_children("*", "Light3D", true, false):
		if not l.is_visible_in_tree():
			continue
		r["omni" if l is OmniLight3D else ("spot" if l is SpotLight3D else "dir")] += 1
		if l.shadow_enabled:
			r.sombras += 1
	return r


func barrido():
	print("  barrido · %.0f s con sombra · niebla %.3f" % [segundos, NIEBLA])
	var elegidos := _arg("--casos", "")
	var capturas := _arg("--capturas", "")
	for caso: Array in CASOS:
		if elegidos != "" and not caso[0] in elegidos.split(","):
			continue
		var lugar: Dictionary = LUGARES[caso[1]]
		var base := 0.0
		for v: Array in VARIANTES:
			for intento in 2:
				if v == VARIANTES[0] or intento > 0:
					await entrar()
					camara(lugar.camara[0], lugar.camara[1])
					red(caso[2])
					niebla(caso[3])
				julian.visible = v[1]
				julian.shadow_enabled = v[2] and j.ajustes.CALIDADES[j.ajustes.valores.calidad][2]
				nico.visible = v[3]
				_rebeldes.clear()
				var fila: Dictionary = await medir(caso[0], v[0], lugar.ronda, segundos * v[4])
				if v == VARIANTES[0]:
					base = fila.llamadas_vista
				# La vista casi vacía o la historia en otra fase: algo de la trama se llevó la escena.
				if not _corrida() and fila.llamadas_vista > base * .7:
					if capturas != "":
						# Con el haz cruzando lo que mira Nico, para ver que alumbra y que proyecta.
						_al_costado(lugar)
						await cuadros(4)
						j.vista.get_texture().get_image().save_png("%s/%s_%s.png" % [capturas, caso[0], v[0]])
					break
				print("    la escena cambió durante la medición: se repite")
				filas.erase(fila)
		julian.visible = false
		nico.visible = false
	red("red")
	niebla(false)


## Da una vuelta rápida a la ronda (lo que tira ahí es compilación) y después mide `dura` segundos con la
## mano dando otra vuelta entera.
func medir(caso: String, variante: String, ronda: Array, dura: float) -> Dictionary:
	llevar(ronda, 0.0)
	await cuadros(30)
	var antes := Time.get_ticks_usec()
	var t0 := antes
	var previo := 0.0
	var tirones := 0
	while Time.get_ticks_usec() - t0 < VUELTA_PREVIA * 1e6:
		llevar(ronda, (Time.get_ticks_usec() - t0) / (VUELTA_PREVIA * 1e6))
		await process_frame
		var ahora := Time.get_ticks_usec()
		previo = maxf(previo, (ahora - antes) / 1000.0)
		if (ahora - antes) / 1000.0 > TIRON:
			tirones += 1
		antes = ahora
	var tiempos := PackedFloat64Array()
	var llamadas := 0.0
	var tope := 0.0
	var vista := 0.0
	var tope_vista := 0.0
	var objetos := 0.0
	var primitivas := 0.0
	antes = Time.get_ticks_usec()
	t0 = antes
	var dibujados := Engine.get_frames_drawn()
	while Time.get_ticks_usec() - t0 < dura * 1e6:
		llevar(ronda, (Time.get_ticks_usec() - t0) / (dura * 1e6))
		await process_frame
		var ahora := Time.get_ticks_usec()
		tiempos.append((ahora - antes) / 1000.0)
		antes = ahora
		var k := Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		llamadas += k
		tope = maxf(tope, k)
		var v := RenderingServer.viewport_get_render_info(
			_vista_rid,
			RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE,
			RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME
		)
		vista += v
		tope_vista = maxf(tope_vista, v)
		objetos += Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
		primitivas += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
	var n := tiempos.size()
	dibujados = Engine.get_frames_drawn() - dibujados
	var orden := tiempos.duplicate()
	orden.sort()
	var suma := 0.0
	for t in tiempos:
		suma += t
	var luces := _luces()
	if _modo == "ocultas":
		for l in root.find_children("*", "Light3D", true, false):
			if l.is_visible_in_tree() and not (l is DirectionalLight3D or l == julian or l == nico):
				_rebeldes[str(l.name) + " de " + str(l.get_parent().name)] = true
	var fila := {
		"caso": caso,
		"variante": variante,
		"calidad": j.ajustes.valores.calidad,
		"segundos": dura,
		"ms": suma / n,
		"p95": orden[int(n * .95)],
		"peor": orden[n - 1],
		"llamadas": llamadas / n,
		"llamadas_max": tope,
		"llamadas_vista": vista / n,
		"llamadas_vista_max": tope_vista,
		"objetos": objetos / n,
		"primitivas": primitivas / n,
		"omni": luces.omni,
		"spot": luces.spot,
		"sombras": luces.sombras,
		"niebla": j.clima._env.fog_density,
		"previa_peor": previo,
		"previa_tirones": tirones,
		"rebeldes": " | ".join(_rebeldes.keys()),
		"valida": dibujados >= n * .9,
	}
	filas.append(fila)
	print(
		(
			"  %-14s %-12s %6.2f ms  p95 %6.2f  peor %6.2f  llamadas %5.0f (máx %5.0f)  vista %4.0f (máx %4.0f)  objetos %5.0f  prim %7.0f  luces %2d omni %d spot · sombras %d · niebla %.3f · vuelta previa: peor %6.1f ms, %d sobre %.0f%s"
			% [
				caso,
				variante,
				fila.ms,
				fila.p95,
				fila.peor,
				fila.llamadas,
				fila.llamadas_max,
				fila.llamadas_vista,
				fila.llamadas_vista_max,
				fila.objetos,
				fila.primitivas,
				fila.omni,
				fila.spot,
				fila.sombras,
				fila.niebla,
				previo,
				tirones,
				TIRON,
				"" if fila.valida else "  INVALIDA (la ventana no dibujó)"
			]
		)
	)
	if not _rebeldes.is_empty():
		print("    se prendieron solas: ", ", ".join(_rebeldes.keys()))
	return fila


## Peor cuadro del medio segundo que sigue a `accion`, partido como en medir_tirones.gd.
func momento(accion: Callable, dura := .5) -> Dictionary:
	await process_frame
	var t0 := Time.get_ticks_usec()
	accion.call()
	var antes := Time.get_ticks_usec()
	_proceso = t0
	var peor := {"ms": 0.0, "juego": 0.0, "dibujo": 0.0, "resto": 0.0}
	var fin := t0 + int(dura * 1e6)
	while Time.get_ticks_usec() < fin:
		await process_frame
		var ahora := Time.get_ticks_usec()
		var ms := (ahora - antes) / 1000.0
		antes = ahora
		if ms > peor.ms and _pre >= _proceso and _post >= _pre:
			peor = {
				"ms": ms,
				"juego": (_pre - _proceso) / 1000.0,
				"dibujo": (_post - _pre) / 1000.0,
				"resto": (ahora - _post) / 1000.0
			}
		elif ms > peor.ms:
			peor = {"ms": ms, "juego": 0.0, "dibujo": 0.0, "resto": ms}
		_proceso = ahora
	return peor


## La mano a un costado de Nico, con el haz cruzando lo que él mira.
func _al_costado(lugar: Dictionary):
	var mira: Vector3 = lugar.camara[0].lerp(lugar.camara[1], .6)
	var lado: Vector3 = (lugar.camara[1] - lugar.camara[0]).normalized().rotated(Vector3.UP, PI * .5)
	mano.position = lugar.camara[0] + lado * 1.6 + Vector3.DOWN * .55
	mano.look_at(mira)


## Los dos focos ocultos que aparecen. El de Julián queda a un costado, alumbrando lo que mira Nico.
func combos():
	var orden := ["red", "emergencia", "ocultas"]
	if _arg("--orden", "red") == "apagon":
		orden.reverse()
	print("  combos · primero %s" % orden[0])
	for estado: String in orden:
		for lugar: String in ["playon", "salon", "deposito"]:
			if estado == "emergencia" and lugar != "salon":
				continue
			var l: Dictionary = LUGARES[lugar]
			await entrar()
			camara(l.camara[0], l.camara[1])
			_al_costado(l)
			julian.visible = false
			nico.visible = false
			var llegar := await momento(red.bind(estado), .8)
			_anotar(lugar, estado, "llegar", 1, llegar)
			for c: Array in COMBOS:
				if c[4] and estado != "red":
					continue
				for vez in 2:
					var poner := func():
						julian.visible = c[1]
						julian.shadow_enabled = c[2] and j.ajustes.CALIDADES[j.ajustes.valores.calidad][2]
						nico.visible = c[3]
						if c[4]:
							j.clima.relampago(true)
					var quitar := func():
						julian.visible = false
						nico.visible = false
					var fila := await momento(poner, 1.2 if c[4] else .5)
					_anotar(lugar, estado, c[0], vez + 1, fila)
					await momento(quitar, .25)
	red("red")


func _anotar(lugar: String, estado: String, focos: String, vez: int, peor: Dictionary):
	var fila := {
		"lugar": lugar,
		"alumbrado": ESTADOS[estado],
		"focos": focos,
		"vez": vez,
		"calidad": j.ajustes.valores.calidad,
		"peor": peor.ms,
		"juego": peor.juego,
		"dibujo": peor.dibujo,
		"resto": peor.resto,
		"tiron": peor.ms > TIRON,
	}
	filas.append(fila)
	print(
		(
			"  %-9s %-10s alumbrado  %-16s vez %d  peor %6.1f ms = juego %5.1f + dibujo %6.1f + resto %5.1f%s"
			% [
				lugar,
				fila.alumbrado,
				focos,
				vez,
				fila.peor,
				fila.juego,
				fila.dibujo,
				fila.resto,
				"   TIRÓN" if fila.tiron else ""
			]
		)
	)


func _escena(id: String) -> int:
	for i in Ruta.ESCENAS.size():
		if Ruta.ESCENAS[i][0] == id:
			return i
	return -1


func _guardar():
	var f := FileAccess.open(csv, FileAccess.WRITE)
	var claves: Array = filas[0].keys()
	f.store_line(",".join(claves))
	for fila in filas:
		var valores := []
		for k in claves:
			valores.append(str(fila.get(k, "")))
		f.store_line(",".join(valores))
