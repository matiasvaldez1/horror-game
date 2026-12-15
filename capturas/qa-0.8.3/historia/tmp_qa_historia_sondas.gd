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
	var sonda := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--sonda="):
			sonda = arg.trim_prefix("--sonda=")
	await cuadros(10)
	await call(sonda)
	nota("FIN sonda=%s fallos=%d" % [sonda, fallos])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(h.partida))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(h.ritmo))
	quit(fallos)


func iniciar(id: String, alarma := true, revelo := false):
	var E = preload("res://escenas_dev.gd")
	for i in E.ESCENAS.size():
		if E.ESCENAS[i][0] == id:
			E.iniciar(j, i, alarma, revelo)
	await cuadros(3)


func relevo():
	tecla(KEY_1)
	await esperar_etapa("relevo", 200.0)
	await segundos(1.0)
	nota("visor caja=" + j.local.visor.text)
	await usar("caja", Vector3(-.16, 0, 3.45))
	await segundos(1.0)
	await usar("surtidor2", Vector3(3.18, 0, -8.29))
	await segundos(1.0)
	await usar("auto", Vector3(3.18, 0, -8.29))
	await segundos(1.0)
	await usar("cafe", Vector3(-3.2, 0, 3.65))
	await segundos(1.0)


func descanso():
	await iniciar("favor")
	await usar("mariana", Vector3(-.16, 0, 3.45))
	await cuadros(3)
	for k in [KEY_0, KEY_3, KEY_3, KEY_0, KEY_ENTER]:
		tecla(k)
		await cuadros(2)
	await responder(1)
	var antes := ""
	while h.etapa in ["descanso", "favor"]:
		await cuadros(1)
		var e := "tramo=%d mariana_vis=%s camino=%s coche=%s moviendo=%s" % [h.tramo, j.gente._actores["mariana"].raiz.visible, j.gente.en_camino("mariana"), j.playa._estado, j.playa.moviendo]
		if e != antes:
			antes = e
			nota(e + " reloj=%.1f" % h.reloj)
	await segundos(2.0)


func quieto(etapa: String, s: float):
	await iniciar(etapa)
	mirar(Vector3(0, 0, 1.5), Vector3(0, 1.5, -3))
	await segundos(s)
	nota("sigue en " + h.etapa + " reloj=%.1f" % h.reloj)


func perdida():
	await quieto("perdida", 300.0)


func golpes():
	await quieto("golpes", 300.0)


func duda():
	await quieto("duda", 300.0)


func llamada():
	await quieto("llamada", 300.0)


func captura(nombre: String):
	if DisplayServer.get_name() == "headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	var ruta := "/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/qa/historia/" + nombre + ".png"
	j.vista.get_texture().get_image().save_png(ruta)
	nota("captura " + ruta)


func relevo_puerta():
	await iniciar("relevo")
	await usar("sergio", Vector3(.1, 0, 2.9))
	for k in 4:
		await responder(1)
	await responder(1)
	await cuadros(30)
	nota("frente abierta=" + str(h.abierta("frente")))
	await usar("frente", Vector3(-.6, 0, -2.6))
	await cuadros(30)
	nota("frente abierta tras cerrar=" + str(h.abierta("frente")))
	var cruzo := false
	var lim := t + 60.0
	while t < lim and h.etapa == "relevo":
		await cuadros(1)
		var p: Vector3 = j.gente.posicion("sergio")
		if not cruzo and p.z < -3.95:
			cruzo = true
			nota("Sergio cruza z=%.2f con frente abierta=%s" % [p.z, h.abierta("frente")])
			mirar(Vector3(0.3, 0, -1.2), p + Vector3(0, 1.2, 0))
			await captura("sergio_puerta_cerrada")
		if cruzo and p.z < -4.7 and p.z > -5.0:
			nota("Sergio del otro lado z=%.2f frente abierta=%s" % [p.z, h.abierta("frente")])
			mirar(Vector3(0.3, 0, -1.2), p + Vector3(0, 1.2, 0))
			await captura("sergio_afuera_puerta_cerrada")
			cruzo = false
			lim = 0.0
	nota("etapa=" + h.etapa + " frente=" + str(h.abierta("frente")))


func alarma_rapida():
	await iniciar("espera", true, false)
	nota("programada=%s" % h.programada)
	var lim := t + 60.0
	while h.etapa != "alarma" and t < lim:
		await cuadros(1)
	nota("tocando=%s" % h.tocando)
	await segundos(1.0)
	tecla(KEY_C)
	await cuadros(2)
	nota("tras C tocando=%s sono=%s" % [h.tocando, h.sono])
	await esperar_etapa("golpes", 30.0)
	nota("hombre vigila=%s pos=%s" % [j.gente._actores["hombre"].vigila, j.gente.posicion("hombre")])
	await segundos(10.0)
	nota("hombre pos=%s afuera=%s" % [j.gente.posicion("hombre"), h.hombre_afuera()])
	await usar("ventana", Vector3(-1.44, 0, -2.46))
	await segundos(1.0)


func alarma_normal():
	await iniciar("espera", true, false)
	await esperar_etapa("golpes", 60.0)
	await segundos(10.0)
	nota("hombre pos=%s afuera=%s" % [j.gente.posicion("hombre"), h.hombre_afuera()])


func relevo_umbral():
	await iniciar("relevo")
	await usar("sergio", Vector3(.1, 0, 2.9))
	for k in 5:
		await responder(1)
	# Nico se queda parado en la entrada, mirando cómo se va Sergio.
	mirar(Vector3(0, 0, -3.75), Vector3(0, 1.5, -8))
	await esperar_etapa("turno", 90.0)
	nota("frente abierta=%s" % h.abierta("frente"))
	await segundos(2.0)


func fotos():
	# Mariana en el refugio, vista desde la puerta del depósito.
	await iniciar("refugio")
	await segundos(1.0)
	mirar(Vector3(4.6, 0, 2.6), j.gente.posicion("mariana") + Vector3(0, 1.3, 0))
	await cuadros(3)
	await captura("refugio_mariana")
	# Ayuda: Mariana termina llamando ella. Nico la espera junto al fijo.
	await iniciar("ayuda")
	mirar(Vector3(-0.5, 0, 3.6), Vector3(1.2, 1.2, 2.6))
	var lim := t + 200.0
	while h.etapa == "ayuda" and h.tramo < 4 and t < lim:
		await cuadros(1)
	await segundos(1.0)
	nota("mariana en %s" % j.gente.posicion("mariana"))
	await captura("ayuda_mariana_fijo")
	await esperar_etapa("planilla", 200.0)
	await segundos(1.0)
	mirar(Vector3(.8, 0, 3.5), h.planilla.global_position)
	var b = j.nico.apuntar(null)
	nota("planilla apunta a %s" % (b.get_meta("id", "?") if b else "nada"))
	await captura("planilla_con_mariana")
	mirar(Vector3(-0.5, 0, 3.6), j.gente.posicion("mariana") + Vector3(0, 1.3, 0))
	await captura("planilla_mariana")


func captura_ventana(nombre: String):
	await process_frame
	await RenderingServer.frame_post_draw
	var ruta := "/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/qa/historia/" + nombre + ".png"
	j.get_viewport().get_texture().get_image().save_png(ruta)
	nota("captura " + ruta)


func favor_dialogo():
	await iniciar("favor")
	await usar("mariana", Vector3(-.16, 0, 3.45))
	await cuadros(3)
	for k in [KEY_0, KEY_3, KEY_3, KEY_0, KEY_ENTER]:
		tecla(k)
		await cuadros(2)
	while j.ui.escribiendo:
		await cuadros(1)
	await cuadros(5)
	await captura_ventana("favor_despedida_aviso")


func ruben_sale():
	await iniciar("ruben")
	await usar("servicio", Vector3(7.3, 0, 2.13))
	await esperar_etapa("envases", 5.0)
	await quietos(["ruben"])
	await segundos(1.5)
	await usar("ruben", Vector3(7.79, 0, 1.93))
	await responder(1)
	mirar(Vector3(8.0, 0, 2.0), Vector3(11, 1.2, 4.5))
	var visto := true
	var lim := t + 30.0
	while t < lim:
		await cuadros(1)
		var r = j.gente._actores["ruben"]
		if visto and not r.raiz.visible:
			visto = false
			nota("Rubén desaparece en %s en_camino=%s reloj=%.2f" % [j.gente.posicion("ruben"), j.gente.en_camino("ruben"), h.reloj])
		elif visto and int(h.reloj * 10) % 10 == 0:
			pass
	await captura("ruben_sale")


func pide_temprano():
	await iniciar("duda")
	await usar("fijo", Vector3(1.11, 0, 3.7))
	await responder(1)
	await responder(1)
	await responder(1)
	nota("pidio=" + h.pidio)
	await usar("ventana", Vector3(-1.44, 0, -2.46))
	await responder(1)
	await esperar_etapa("golpes", 60.0)
	await usar("servicio", Vector3(7.3, 0, 2.13))
	await responder(1)
	await esperar_etapa("entrada", 5.0)
	var lim := t + 40.0
	while h.tramo < 2 and t < lim:
		await cuadros(1)
	await usar("servicio", Vector3(7.19, 0, 1.97))
	await esperar_etapa("refugio", 10.0)
	await usar("mariana", Vector3(7.92, 0, 2.68))
	await responder(1)
	await responder(1)
	await esperar_etapa("planilla", 120.0)
	await usar("planilla_relevo", Vector3(.8, 0, 3.5))
	await responder(1)
	await esperar_etapa("fin", 5.0)
	lim = t + 120.0
	var visto := ""
	while j.ui.modo != "final" and t < lim:
		await cuadros(1)
		if j.ui.modo == "corte" and h.tramo < h.cartas.size() and str(h.cartas[h.tramo]) != visto:
			visto = str(h.cartas[h.tramo])
			nota("CARTA " + visto)
	nota("final modo=" + j.ui.modo)


func alarma_confirmacion():
	await iniciar("favor")
	await usar("mariana", Vector3(-.16, 0, 3.45))
	await cuadros(3)
	for k in [KEY_0, KEY_3, KEY_3, KEY_0, KEY_ENTER]:
		tecla(k)
		await cuadros(1)
	var visible_cuadros := 0
	var lim := t + 30.0
	var respondido := false
	while t < lim:
		await cuadros(1)
		if j.hud.texto.text == Copy.t("celular.alarma_guardada_para") and j.hud.texto.visible and j.hud.texto.modulate.a > 0.05:
			visible_cuadros += 1
		if not respondido and j.ui.modo == "dialogo" and not j.ui.escribiendo:
			# El jugador lee la línea un par de segundos y responde.
			await segundos(2.0)
			tecla(KEY_1)
			respondido = true
	nota("cuadros con «Alarma guardada» visible: %d  (programada=%s, texto ahora=«%s» a=%.2f)" % [visible_cuadros, h.programada, j.hud.texto.text, j.hud.texto.modulate.a])
