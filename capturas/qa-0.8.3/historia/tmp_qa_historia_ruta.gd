extends SceneTree
## QA: ruta principal con el bucle real del juego (sin --prueba): frames reales, texto letra por letra.
const Copy = preload("res://copy.gd")
var j
var h
var a := {}
var t := 0.0
var ultimo_aviso := ""
var ultimo_dialogo := ""
var ultima_etapa := ""
var fallos := 0
var log_avisos: Array = []


func _initialize():
	call_deferred("ejecutar")


func nota(s: String):
	print("[%7.1f] %-9s %s  %s" % [t, h.etapa if h else "-", j.hud.reloj.text if j else "", s])


func falla(ok: bool, s: String):
	if not ok:
		fallos += 1
		printerr("QA-FALLA ", s, " | etapa=", h.etapa, " hora=", j.hud.reloj.text, " modo=", j.ui.modo, " pend=", h.pendiente)


func vigilar():
	if h.etapa != ultima_etapa:
		ultima_etapa = h.etapa
		var vis := []
		for id in ["sergio", "mariana", "ruben", "hombre", "cliente"]:
			if j.gente._actores[id].raiz.visible:
				vis.append(id + "@" + str(j.gente.posicion(id).snapped(Vector3(.1, .1, .1))))
		nota("== ETAPA " + h.etapa + "  visibles=" + str(vis))
	var av: String = j.hud.texto.text
	if av != ultimo_aviso and j.hud.texto.modulate.a > 0.0:
		ultimo_aviso = av
		if av != "":
			nota("AVISO «" + av.replace("\n", " / ") + "»")
			log_avisos.append([h.etapa, av])
	if j.ui.modo == "dialogo" and is_instance_valid(j.ui.texto):
		var d: String = j.ui.cabecera.text + ": " + j.ui.texto.text
		if d != ultimo_dialogo:
			ultimo_dialogo = d
			nota("DIALOGO [" + h.pendiente + "] " + d.replace("\n", " ") + "  ops=" + str(j.ui.opciones))
	elif j.ui.modo != "dialogo":
		ultimo_dialogo = ""


func cuadros(n: int):
	for i in n:
		await physics_frame
		t += 1.0 / 30.0 * Engine.time_scale
		vigilar()


func segundos(s: float):
	await cuadros(int(s * 30.0 / Engine.time_scale))


func esperar_etapa(e: String, maximo: float) -> bool:
	var limite := t + maximo
	while h.etapa != e and t < limite:
		await cuadros(1)
	falla(h.etapa == e, "esperaba etapa " + e + " (timeout %.0f s)" % maximo)
	return h.etapa == e


func tecla(k):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j._input(e)


## Responde un diálogo: espera que termine de escribirse y aprieta el número.
func responder(n: int = 1):
	var limite := t + 30.0
	while j.ui.modo != "dialogo" and t < limite:
		await cuadros(1)
	falla(j.ui.modo == "dialogo", "no hay diálogo para responder")
	while j.ui.escribiendo and t < limite:
		await cuadros(1)
	await cuadros(3)
	tecla(KEY_0 + n)
	await cuadros(2)


func mirar(desde: Vector3, hacia: Vector3):
	j.nico.position = desde
	j.nico.velocity = Vector3.ZERO
	var rumbo: Vector3 = hacia - (desde + Vector3(0, 1.6, 0))
	j.nico.rotation.y = atan2(-rumbo.x, -rumbo.z)
	j.nico.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	j.nico.cam.look_at(hacia)


func usar(id: String, desde: Vector3) -> bool:
	mirar(desde, a[id].global_position)
	var b = j.nico.apuntar(j.objetos.mano)
	falla(b == a[id], "al mirar " + id + " vi " + str(b.get_meta("id", "?") if b else null))
	if b:
		j.blanco = b
		tecla(KEY_E)
	await cuadros(2)
	return b == a[id]


func tocar(desde: Vector3, hacia: Vector3, detalle: String):
	mirar(desde, hacia)
	j.blanco = j.nico.apuntar(j.objetos.mano)
	falla(j.blanco != null, "al mirar " + detalle)
	if j.blanco:
		tecla(KEY_E)
	await cuadros(2)


func a_la_bandeja(zona: String, marca: String):
	var m = j.mostrador
	var i := -1
	for k in j.local.lugares.size():
		if j.local.lugares[k].zona == zona and j.local.lugares[k].marca == marca and j.local.lugares[k].lleno:
			i = k
	var p: Vector3 = j.local.lugares[i].pos
	var desde := Vector3(p.x, 0, 3.95) if zona == "cigarrera" else Vector3(p.x, 0, -2.15)
	if zona != "cigarrera" and not m.abierta(int(zona.trim_prefix("heladera"))):
		await tocar(desde, p, "la heladera cerrada")
	await tocar(desde, p, marca)
	falla(j.objetos.mano != null and j.objetos.mano.get_meta("marca", "") == marca, "en la mano " + marca)
	await tocar(Vector3(-1.44, 0, -2.95), m.BANDEJA, "la bandeja")
	falla(j.objetos.mano == null, "dejar " + marca + " en la bandeja")


func quietos(ids: Array):
	var lim := t + 60.0
	while t < lim and ids.any(func(i): return j.gente.en_camino(i)):
		await cuadros(1)
	await cuadros(5)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	h = j.historia
	h.partida = "user://tmp_qa_historia_%d.cfg" % OS.get_process_id()
	h.ritmo = "user://tmp_qa_historia_ritmo_%d.csv" % OS.get_process_id()
	for zona in get_nodes_in_group("interactivos"):
		a[zona.get_meta("id")] = zona
	var escala := 1.0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--escala="):
			escala = float(arg.trim_prefix("--escala="))
	Engine.time_scale = escala
	await cuadros(10)
	nota("portada: " + str(j.ui.opciones))
	tecla(KEY_1)
	await cuadros(5)
	# Relato: E cuando termina, o solo a los 12 s.
	await esperar_etapa("relevo", 200.0)
	await segundos(1.0)
	await usar("sergio", Vector3(.1, 0, 2.9))
	await responder(1)
	await responder(1)
	await responder(1)
	await responder(1)
	await responder(2)  # rel_mate -> pregunta por el fijo
	await responder(1)
	await esperar_etapa("turno", 60.0)
	falla(not j.gente._actores["sergio"].raiz.visible, "Sergio oculto en el turno")
	await segundos(5.0)
	j.tareas.resolver("basura")
	await segundos(3.0)
	j.tareas.resolver("trapear")
	await esperar_etapa("llega", 200.0)
	await esperar_etapa("saludo", 60.0)
	await quietos(["mariana"])
	await usar("frente", Vector3(0, 0, -2.8))
	await segundos(1.0)
	await usar("mariana", Vector3(3.63, 0, -5.66))
	await responder(1)
	await responder(1)
	await esperar_etapa("importe", 5.0)
	await usar("surtidor2", Vector3(3.18, 0, -8.29))
	await responder(2)
	await esperar_etapa("pico", 20.0)
	await usar("surtidor2", Vector3(3.18, 0, -8.29))
	await esperar_etapa("patente", 5.0)
	await usar("auto", Vector3(4.95, 0, -6.27))
	await esperar_etapa("caja", 5.0)
	await usar("caja", Vector3(-.16, 0, 3.45))
	await responder(3)
	await esperar_etapa("ticket", 5.0)
	# Esperar que Mariana llegue al mostrador.
	var lim := t + 40.0
	while j.gente.en_camino("mariana") and t < lim:
		await cuadros(1)
	await usar("ticket", Vector3(-.16, 0, 3.45))
	await responder(1)
	await responder(1)
	await esperar_etapa("favor", 5.0)
	tecla(KEY_C)
	await cuadros(3)
	for k in [KEY_0, KEY_3, KEY_3, KEY_0, KEY_ENTER]:
		tecla(k)
		await cuadros(2)
	falla(h.programada, "alarma programada")
	await responder(1)
	await esperar_etapa("descanso", 5.0)
	await esperar_etapa("ruben", 120.0)
	await usar("servicio", Vector3(7.3, 0, 2.13))
	await segundos(1.0)
	await esperar_etapa("envases", 5.0)
	await quietos(["ruben"])
	await usar("ruben", Vector3(7.79, 0, 1.93))
	await responder(1)
	await esperar_etapa("tareas", 5.0)
	await segundos(2.0)
	j.tareas.resolver("reponer")
	await segundos(3.0)
	j.tareas.resolver("tanques")
	# Camionero.
	lim = t + 300.0
	while h.cliente != "espera" and t < lim:
		await cuadros(1)
	falla(h.cliente == "espera", "camionero en la ventanilla")
	await usar("ventana", Vector3(-1.44, 0, -2.46))
	await responder(1)
	await a_la_bandeja("cigarrera", "derbi")
	await a_la_bandeja("heladera1", "cola_coca")
	await segundos(2.0)
	falla(h.cliente == "cobrar", "cobrar")
	await tocar(Vector3(-1.44, 0, -2.95), j.mostrador.billete.global_position, "el billete")
	await tocar(Vector3(-.16, 0, 3.45), a["caja"].global_position, "la caja")
	await segundos(1.5)
	await tocar(Vector3(-.3, 0, 3.4), j.mostrador.cajon_area.global_position, "el cajón")
	await tocar(Vector3(-.3, 0, 3.4), j.mostrador.cajon_area.global_position, "el cajón")
	await tocar(Vector3(-1.44, 0, -2.95), j.mostrador.BANDEJA, "la bandeja")
	await segundos(2.0)
	mirar(Vector3(-1.44, 0, -2.46), Vector3(-1.46, 1.46, -4.61))
	await responder(2)
	await responder(1)
	lim = t + 120.0
	while h.cliente != "listo" and t < lim:
		await cuadros(1)
	falla(h.cliente == "listo", "camionero se fue")
	# Fijo equivocado.
	lim = t + 200.0
	while h.llama == "" and h.etapa == "tareas" and t < lim:
		await cuadros(1)
	nota("llama=" + h.llama)
	if h.llama != "":
		await usar("fijo", Vector3(1.11, 0, 3.7))
		await responder(1)
		await responder(1)
	await esperar_etapa("cierre", 200.0)
	await usar("servicio", Vector3(7.62, 0, 1.96))
	await segundos(1.0)
	await usar("frente", Vector3(.03, 0, -2.61))
	await segundos(1.0)
	await usar("cafe", Vector3(-3.2, 0, 3.65))
	await esperar_etapa("salto", 3.0)
	await esperar_etapa("partida", 20.0)
	await esperar_etapa("monitor", 40.0)
	await usar("monitor", Vector3(-1.1, 0, 3.72))
	if j.lectura != "":
		await segundos(1.0)
		tecla(KEY_E)
	await esperar_etapa("visita", 60.0)
	await usar("ventana", Vector3(-1.44, 0, -2.46))
	await responder(2)
	await responder(1)
	await esperar_etapa("agua", 5.0)
	await usar("cafe", Vector3(-3.2, 0, 3.65))
	await esperar_etapa("termo", 5.0)
	await usar("ventana", Vector3(-1.44, 0, -2.46))
	await responder(1)
	await esperar_etapa("llamada", 5.0)
	await usar("fijo", Vector3(1.11, 0, 3.7))
	await responder(1)
	await responder(1)
	await responder(1)
	await esperar_etapa("duda", 5.0)
	await usar("ventana", Vector3(-1.44, 0, -2.46))
	await responder(1)
	await esperar_etapa("espera", 5.0)
	await esperar_etapa("alarma", 20.0)
	await esperar_etapa("golpes", 30.0)
	tecla(KEY_C)
	await cuadros(3)
	await usar("servicio", Vector3(7.3, 0, 2.13))
	await responder(1)
	await esperar_etapa("entrada", 5.0)
	lim = t + 40.0
	while h.tramo < 2 and t < lim:
		await cuadros(1)
	await usar("servicio", Vector3(7.19, 0, 1.97))
	await esperar_etapa("refugio", 10.0)
	await usar("mariana", Vector3(7.92, 0, 2.68))
	await responder(1)
	await responder(1)
	await esperar_etapa("ayuda", 5.0)
	await usar("fijo", Vector3(1.11, 0, 3.7))
	await responder(1)
	await responder(1)
	await responder(1)
	await esperar_etapa("retirada", 5.0)
	await esperar_etapa("planilla", 120.0)
	falla(not j.gente._actores["hombre"].raiz.visible, "hombre oculto en planilla")
	await usar("planilla_relevo", Vector3(.8, 0, 3.5))
	await responder(1)
	await esperar_etapa("fin", 5.0)
	lim = t + 90.0
	while j.ui.modo != "final" and t < lim:
		await cuadros(1)
	falla(j.ui.modo == "final", "pantalla final")
	nota("FIN fallos=%d" % fallos)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(h.partida))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(h.ritmo))
	quit(fallos)
