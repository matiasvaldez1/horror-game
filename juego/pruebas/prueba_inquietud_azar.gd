extends SceneTree
## Prueba estadística de la inquietud: 20 partidas aceleradas, cada una con su semilla, desde el turno hasta
## el cierre de las 02:05 (turno, descanso de Mariana y hora muerta). Un Nico que recorre la estación al azar
## (caja, depósito, vidriera, playón, baño, gomería y ventanilla), se queda mirando y hace la lista a su ritmo.
## El camionero, los llamados y el respiro corren como en el juego; Mariana, el cobro y Rubén se saltean.
## Criterios: en todas sale uno de nivel 3; la mediana de perceptibles queda entre 5 y 8 y ninguna partida
## tiene menos de 4; ningún microevento sale en más del 90 % de las partidas. Informa la frecuencia del
## reflejo y de la F-100 de vuelta (los que vuelven en la gomería y a las 03:12).
## Correr con --fixed-fps 30: sin eso va al ritmo del reloj y tarda media hora.
##   --partidas N (20)   --semilla S (la primera; las demás le siguen)
const Escenas = preload("res://escenas_dev.gd")
const ESCALA := 4.0
const TOPE_PARTIDA := 2400.0
## Lugares que recorre desde la caja: camino de ida y adónde mira al llegar.
const CAJA := Vector2(-.16, 3.72)
const PLAYON := [Vector2(2.6, 3.7), Vector2(2.6, 1.0), Vector2(.0, -3.2), Vector2(.0, -5.2), Vector2(3.0, -9.0)]
var LUGARES := {
	"deposito": [[Vector2(2.6, 3.7), Vector2(3.5, 2.6), Vector2(6.8, 2.6)], Vector3(7.5, 1.0, 4.4)],
	"vidriera": [[Vector2(2.6, 3.7), Vector2(2.6, 1.0), Vector2(2.2, -1.6)], Vector3(2.45, 1.45, -4.0)],
	"ventanilla": [[Vector2(-.9, 1.0), Vector2(-1.44, -2.46)], Vector3(-1.46, 1.46, -4.61)],
	"playon": [PLAYON, Vector3(-10.0, 1.0, -21.0)],
	"ruta": [PLAYON + [Vector2(1.0, -13.0)], Vector3(12.0, 1.0, -21.0)],
	"bano": [PLAYON + [Vector2(13.0, -5.5), Vector2(13.0, .3), Vector2(11.2, .3)], Vector3(11.23, 1.2, -1.0)],
	"gomeria": [PLAYON + [Vector2(.0, -5.2), Vector2(-14.3, -5.2), Vector2(-14.3, -.5)], Vector3(-14.0, 1.0, 3.0)],
}
var j
var h
var q
var t := 0.0
var fallos := 0
var azar := RandomNumberGenerator.new()
var barrer := true
var partidas := 20
var semilla := 4120
var detalle := false


func _initialize():
	set_meta(&"tn_partida", "user://azar_%d.cfg" % OS.get_process_id())
	set_meta(&"tn_archivo_ajustes", "user://azar_ajustes_%d.cfg" % OS.get_process_id())
	var args := OS.get_cmdline_user_args()
	var i := args.find("--partidas")
	if i >= 0:
		partidas = int(args[i + 1])
	detalle = "--detalle" in args
	i = args.find("--semilla")
	if i >= 0:
		semilla = int(args[i + 1])
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle)


func escena(id: String) -> int:
	for k in Escenas.ESCENAS.size():
		if Escenas.ESCENAS[k][0] == id:
			return k
	return -1


func tic():
	await physics_frame
	var dt := get_root().get_physics_process_delta_time()
	t += dt
	if j.pausa:
		j.poner_pausa(false)
	# Un diálogo o un papel que haya quedado abierto se cierra como lo cerraría el jugador.
	if j.lectura != "":
		j.cerrar()
	if barrer:
		j.nico.rotation.y += dt * .35


func esperar(s: float, etapa: String):
	var hasta := t + s
	while t < hasta and h.etapa == etapa:
		await tic()


## Camina por los puntos a paso de Nico, mirando hacia adelante.
func caminar(puntos: Array, etapa: String):
	barrer = false
	var n = j.nico
	for p in puntos:
		var meta := Vector3(p.x, .02, p.y)
		# Este muestreo no navega obstáculos. Si choca, sigue con el próximo punto.
		var limite: float = t + n.position.distance_to(meta) / 2.6 + 1.5
		while h.etapa == etapa and t < limite:
			var falta: Vector3 = meta - n.position
			falta.y = 0
			if falta.length() < .1:
				break
			n.rotation.y = atan2(-falta.x, -falta.z)
			n.cam.rotation.x = -.05
			n.position += falta.limit_length(2.6 * get_root().get_physics_process_delta_time())
			n.velocity = Vector3.ZERO
			j.adentro = j.interior(n.position)
			j.sonido.set_inside(j.adentro)
			await tic()
	barrer = true


func mirar(hacia: Vector3):
	var n = j.nico
	var rumbo: Vector3 = hacia - n.cam.global_position
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)


func poner(p: Vector2):
	j.nico.position = Vector3(p.x, .02, p.y)
	j.nico.velocity = Vector3.ZERO


## Recorre la estación mientras dure la etapa: un lugar al azar, un rato ahí, la vuelta a la caja y otro
## rato en la caja. Las tareas de `pendientes` se hacen cuando llega su segundo.
func recorrer(etapa: String, pendientes: Dictionary):
	var desde := t
	var real := Time.get_ticks_msec()
	while h.etapa == etapa and t - desde < TOPE_PARTIDA:
		for id in pendientes.keys():
			if t - desde >= pendientes[id]:
				j.tareas.resolver(id)
				pendientes.erase(id)
		var nombres: Array = LUGARES.keys()
		var lugar: String = nombres[azar.randi_range(0, nombres.size() - 1)]
		var camino: Array = LUGARES[lugar][0]
		await caminar(camino, etapa)
		if azar.randf() < .5:
			barrer = false
			mirar(LUGARES[lugar][1])
		await esperar(azar.randf_range(8.0, 35.0), etapa)
		barrer = true
		var vuelta: Array = camino.duplicate()
		vuelta.reverse()
		await caminar(vuelta + [CAJA], etapa)
		if azar.randf() < .5:
			barrer = false
			mirar(Vector3(-.5, 1.27, 2.2))
		await esperar(azar.randf_range(5.0, 30.0), etapa)
		barrer = true
	for id in pendientes:
		j.tareas.resolver(id)
	if detalle:
		print(
			(
				"    %s: %.0f s de juego en %.1f s reales, sigue %s (ui %s, llama %s, cliente %s)"
				% [etapa, t - desde, (Time.get_ticks_msec() - real) / 1000.0, h.etapa, j.ui.modo, h.llama, h.cliente]
			)
		)


func partida(numero: int) -> Dictionary:
	var s := semilla + numero * 7919
	azar.seed = s
	Escenas.iniciar(j, escena("intro"), true, false)
	h.jugar()
	j.gente.ocultar("sergio")
	Escenas.abrir(j, "frente")
	h.cambio("turno", "00:48", h.OBJETIVOS.turno)
	q.activo = true
	q.reiniciar()
	q.azar.seed = s
	# Alternar entre quienes escuchan AM y quienes dejan la radio apagada.
	j.sonido.radio.prendida(numero % 2 == 0)
	if j.sonido.radio.encendida:
		j.sonido.radio.estacion(0)
		j.sonido.radio.dial = j.sonido.radio._meta
	poner(CAJA)
	var inicio := t
	# Turno: basura y piso cuando le toca a cada jugador.
	await recorrer("turno", {"basura": azar.randf_range(40.0, 150.0), "trapear": azar.randf_range(90.0, 240.0)})
	# Mariana: el cobro y la despedida se saltean; el descanso corre entero, con el Renault al costado.
	Escenas.iniciar(j, escena("favor"), false, false)
	h.programada = true
	h.cambio("descanso")
	j.gente.ubicar("mariana", h.CONDUCTOR, 0.0)
	poner(CAJA)
	await recorrer("descanso", {})
	# Rubén y los envases se saltean: la hora muerta arranca con el camionero y el fijo como en el juego.
	Escenas.iniciar(j, escena("tareas"), false, false)
	h.cambio("tareas", "01:52")
	poner(CAJA)
	await recorrer("tareas", {"reponer": azar.randf_range(30.0, 160.0), "tanques": azar.randf_range(60.0, 220.0)})
	var r := {
		"hechos": q.hechos.keys(),
		"perceptibles": q.vistos.keys(),
		"vistos": q.mirados.keys(),
		"nivel3": not q.falta_remate(),
		"minutos": (t - inicio) / 60.0,
		"etapa": h.etapa,
	}
	return r


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	h = j.historia
	q = j.inquietud
	j.set_process_input(false)
	Engine.time_scale = ESCALA
	h.ritmo = ""
	var cuenta := {}
	var perceptibles: Array[int] = []
	for id in q.EVENTOS:
		cuenta[id] = 0
	for k in partidas:
		var r := await partida(k)
		perceptibles.append(r.perceptibles.size())
		for id in r.hechos:
			cuenta[id] += 1
		print(
			(
				"  partida %2d  %4.1f min  %-6s presentes %d  perceptibles %d  vistos %d  nivel 3 %s  ·  %s"
				% [
					k + 1,
					r.minutos,
					r.etapa,
					r.hechos.size(),
					r.perceptibles.size(),
					r.vistos.size(),
					r.nivel3,
					", ".join(r.hechos)
				]
			)
		)
		verificar(r.etapa == "cierre", "partida %d: llega al cierre (%s)" % [k + 1, r.etapa])
		verificar(r.nivel3, "partida %d: al menos uno de nivel 3: %s" % [k + 1, r.hechos])
		verificar(r.perceptibles.size() >= 4, "partida %d: menos de 4 perceptibles: %s" % [k + 1, r.perceptibles])
	perceptibles.sort()
	var mediana: float = (perceptibles[(partidas - 1) / 2] + perceptibles[partidas / 2]) / 2.0
	print("  perceptibles por partida: %s  ·  mediana %.1f" % [perceptibles, mediana])
	verificar(mediana >= 5.0 and mediana <= 8.0, "la mediana de perceptibles va de 5 a 8: %.1f" % mediana)
	for id in cuenta:
		print("  %-12s %2d de %d" % [id, cuenta[id], partidas])
		verificar(cuenta[id] <= partidas * .9, "%s sale en más del 90 %% de las partidas" % id)
	print("  reflejo en %d de %d · f100_vuelta en %d de %d" % [cuenta.reflejo, partidas, cuenta.f100_vuelta, partidas])
	Engine.time_scale = 1.0
	await j.apagar_audio_de_prueba()
	print("INQUIETUD AZAR | fallos ", fallos)
	quit(int(fallos > 0))
