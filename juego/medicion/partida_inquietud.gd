extends SceneTree
## Partida de revisión a ritmo real: la hora muerta con tareas, un Nico que camina por el local, el baño, el
## depósito, el playón y la gomería mirando alrededor, con la inquietud prendida. Anota cada microevento, cada
## aviso de Nico y los cambios de estado (luz, canilla, puerta, F-100, camión) con el segundo en que pasaron.
## --duracion N (segundos, 600 por defecto). Sin --fixed-fps va al ritmo del reloj.
const Escenas = preload("res://escenas_dev.gd")
var j
var h
var q
var u
var t := 0.0
var duracion := 600.0
var _aviso := ""
var _estado := {}
var _hechos := 0
var _vistos := 0
var _dichos := 0
var barrer := true


func _initialize():
	var args := OS.get_cmdline_user_args()
	var i := args.find("--duracion")
	if i >= 0:
		duracion = float(args[i + 1])
	call_deferred("ejecutar")


func anotar(texto: String):
	print("[%3d:%02d] %s" % [int(t) / 60, int(t) % 60, texto])


func escena(id: String) -> int:
	for k in Escenas.ESCENAS.size():
		if Escenas.ESCENAS[k][0] == id:
			return k
	return -1


func tic():
	await physics_frame
	var dt := 1.0 / Engine.physics_ticks_per_second
	t += dt
	if j.pausa:
		j.poner_pausa(false)
	if barrer:
		j.nico.rotation.y += dt * .35
	vigilar()


func esperar(s: float):
	var hasta := t + s
	while t < hasta and t < duracion:
		await tic()


## Camina en línea recta por los puntos, a paso de Nico, mirando hacia adelante.
func caminar(puntos: Array):
	barrer = false
	var n = j.nico
	for p in puntos:
		var meta := Vector3(p.x, .02, p.y)
		var mejor := INF
		var quieto := 0.0
		while t < duracion:
			var falta: Vector3 = meta - n.position
			falta.y = 0
			if falta.length() < .1:
				break
			# Trabado contra algo más de dos segundos: se anota y se lo pone en el punto.
			if falta.length() < mejor - .05:
				mejor = falta.length()
				quieto = 0.0
			else:
				quieto += 1.0 / Engine.physics_ticks_per_second
				if quieto > 2.0:
					anotar("atascado en %.1f, %.1f yendo a %.1f, %.1f" % [n.position.x, n.position.z, p.x, p.y])
					n.position = meta
					break
			n.rotation.y = atan2(-falta.x, -falta.z)
			n.cam.rotation.x = -.05
			n.position += falta.limit_length(2.6 / Engine.physics_ticks_per_second)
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


func area(id: String) -> Area3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == id:
			return a
	return null


func usar(id: String):
	var a := area(id)
	if a:
		mirar(a.global_position)
		await tic()
		j.usar(a)
		anotar("Nico usa " + id + "  →  " + j.rotulo(a))


func vigilar():
	var txt: String = j.hud.texto.text
	if j.hud.tiempo > 0.0 and txt != _aviso:
		_aviso = txt
		anotar("AVISO  «" + txt.replace("\n", " ") + "»")
	if q.hechos.size() != _hechos:
		_hechos = q.hechos.size()
		var n = j.nico.position
		anotar(
			(
				"EVENTO %s  (intensidad %d, quietud %.0f, etapa %s, Nico en %.1f, %.1f%s)"
				% [q.ultimo, q.intensidad(), q.quietud, h.etapa, n.x, n.z, ", adentro" if j.interior(n) else ""]
			)
		)
	if q.vistos.size() != _vistos:
		_vistos = q.vistos.size()
		anotar("VISTO  " + ", ".join(q.vistos.keys()))
	if q.dichos.size() != _dichos:
		_dichos = q.dichos.size()
	var estado := {
		"etapa": h.etapa,
		"f100": q.f100_estado,
		"aplique": "apagado" if q.luz_apagada else "prendido",
		"tecla_bano": "prendida" if u.luces.bano.prendida else "apagada",
		"canilla": u.canilla,
		"agua_inq": q._agua != null and q._agua.playing,
		"puerta_bano": "abierta" if j.edificio.puertas.bano.abierta else "cerrada",
		"camion": j.sonido._truck.playing,
		"camioneta_parada": j.tareas.camioneta.visible,
		"dos_f100": q.f100.visible and j.tareas.camioneta.visible,
		"hora": j.hud.reloj.text,
	}
	for k in estado:
		if _estado.get(k) != estado[k]:
			if _estado.has(k):
				anotar("estado %s: %s → %s" % [k, _estado[k], estado[k]])
			_estado[k] = estado[k]


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	h = j.historia
	q = j.inquietud
	u = j.utileria
	j.set_process_input(false)
	# El turno recién empieza: Sergio ya se fue, la lista entera por hacer.
	Escenas.iniciar(j, escena("intro"), true, false)
	h.jugar()
	j.gente.ocultar("sergio")
	Escenas.abrir(j, "frente")
	h.cambio("turno", "00:48", h.OBJETIVOS.turno)
	h.llamadas = {"sergio": 2, "equivocado": 1}
	q.activo = true
	q.reiniciar()
	Escenas.mover(j, "Caja")
	anotar("arranca en %s, %s; inquietud prendida" % [h.etapa, j.hud.reloj.text])
	vigilar()
	await turno()
	# Llegó Mariana: la charla, el cobro y Rubén se saltean, y sigue la hora muerta.
	while t < duracion and h.etapa == "turno":
		await tic()
	anotar("llega Mariana (%s): salto a la hora muerta" % h.etapa)
	Escenas.iniciar(j, escena("tareas"), true, false)
	await tic()
	h.cliente = "listo"
	h.llamadas = {"sergio": 2, "equivocado": 1}
	await hora_muerta()
	await esperar(duracion)
	anotar("fin: pasaron %s; vistos %s; dichos %s" % [q.hechos.keys(), q.vistos.keys(), q.dichos.keys()])
	await j.apagar_audio_de_prueba()
	quit(0)


func turno():
	await esperar(40)
	await usar("lista")
	await esperar(6)
	j.cerrar()
	await esperar(20)
	# Una vuelta por el playón y la ruta, mirando.
	await caminar([Vector2(2.6, 3.7), Vector2(2.6, 1.0), Vector2(.0, -3.2), Vector2(.0, -5.2), Vector2(3.0, -9.0)])
	mirar(Vector3(-10, 1, -21))
	await esperar(30)
	await caminar([Vector2(.0, -5.2), Vector2(.0, -2.0), Vector2(2.6, 1.0), Vector2(2.6, 3.7), Vector2(-.16, 3.72)])
	await esperar(30)
	j.tareas.resolver("basura")
	anotar("tarea basura")
	await caminar([Vector2(2.6, 3.7), Vector2(2.6, 1.0), Vector2(3.5, -1.0)])
	await esperar(25)
	j.tareas.resolver("trapear")
	anotar("tarea trapear")
	await caminar([Vector2(2.6, 1.0), Vector2(2.6, 3.7), Vector2(-.16, 3.72)])


func hora_muerta():
	await esperar(30)
	await usar("lista")
	await esperar(6)
	j.cerrar()
	await caminar([Vector2(2.6, 3.7), Vector2(3.5, 2.6), Vector2(6.8, 2.6)])
	await esperar(30)
	j.tareas.resolver("reponer")
	anotar("tarea reponer")
	await caminar([Vector2(3.5, 2.6), Vector2(2.6, 3.7), Vector2(-.16, 3.72)])
	await esperar(30)
	await caminar([Vector2(2.6, 3.7), Vector2(2.6, 1.0), Vector2(.0, -3.2), Vector2(.0, -5.2), Vector2(3.0, -8.0)])
	mirar(Vector3(10, 1, -21))
	await esperar(30)
	# Al baño por afuera: cierra la gotera, se moja la cara y al salir apaga la luz.
	await caminar([Vector2(13.0, -5.5), Vector2(13.0, .3), Vector2(11.2, .3)])
	if not j.edificio.puertas.bano.abierta:
		await usar("bano")
	elif absf(j.edificio.puertas.bano.hoja.position.x) < .9:
		await usar("bano")
		await esperar(1)
		await usar("bano")
	await esperar(1)
	await caminar([Vector2(11.2, -2.3)])
	await usar("lavabo")
	await esperar(3)
	await usar("lavabo")
	await esperar(4)
	await usar("lavabo")
	await esperar(10)
	await usar("ut_luz_bano")
	await caminar([Vector2(11.2, .3)])
	await usar("bano")
	await esperar(2)
	await caminar([Vector2(13.0, -5.5), Vector2(6.7, -6.0)])
	await esperar(40)
	j.tareas.resolver("tanques")
	anotar("tarea tanques")
	await caminar([Vector2(.0, -5.2), Vector2(-14.3, -5.2), Vector2(-14.3, -.5)])
	await esperar(40)
	await caminar([Vector2(-14.3, -5.2), Vector2(.0, -5.2), Vector2(.0, -2.0), Vector2(2.4, -1.5)])
	barrer = false
	mirar(q.PANO)
	await esperar(30)
	barrer = true
	await caminar([Vector2(2.6, 1.0), Vector2(2.6, 3.7), Vector2(-.16, 3.72)])
