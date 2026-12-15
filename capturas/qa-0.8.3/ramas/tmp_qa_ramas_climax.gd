extends SceneTree
## QA ramas: recorridos raros del clímax desde el cierre real (guardado de verdad) hasta el final,
## y vuelta al título con partida nueva. Variante por argumento: -- v1|v2|v3|v4
const Escenas = preload("res://escenas_dev.gd")
var j
var h
var a := {}
var pid := OS.get_process_id()
var vistos := []


func _initialize():
	call_deferred("ejecutar")


func log_(s):
	print("QA| ", s)


func cuadros(n: int):
	for i in n:
		await physics_frame
		mirar_aviso()


func mirar_aviso():
	if is_instance_valid(j) and j.hud.texto.visible and j.hud.texto.text != "" and (vistos.is_empty() or vistos[-1] != j.hud.texto.text):
		vistos.append(j.hud.texto.text)
		log_("   aviso[%s %s]: %s" % [h.etapa, j.hud.reloj.text, j.hud.texto.text.replace("\n", " ")])


func esperar(s: float):
	var t0: float = h.jugado
	var n := 0
	while h.jugado < t0 + s and n < 20000:
		await physics_frame
		mirar_aviso()
		n += 1


func animar():
	for i in 3000:
		await physics_frame
		mirar_aviso()
		if quietos():
			break
	await cuadros(3)


func quietos() -> bool:
	if j.playa.moviendo:
		return false
	for id in ["mariana", "hombre", "ruben", "sergio", "cliente"]:
		if j.gente.en_camino(id):
			return false
	return true


func tecla(k):
	if j.ui.modo == "dialogo" and j.ui.escribiendo:
		j.ui.completar()
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j._input(e)
	var u := InputEventKey.new()
	u.keycode = k
	u.pressed = false
	j._input(u)


func idx(id: String) -> int:
	for i in Escenas.ESCENAS.size():
		if Escenas.ESCENAS[i][0] == id:
			return i
	return -1


func enlazar():
	j = current_scene
	h = j.historia
	a.clear()
	for zona in get_nodes_in_group("interactivos"):
		a[zona.get_meta("id")] = zona
	h.partida = "user://tmp_qa_ramas_%d.cfg" % pid
	h.ritmo = "user://tmp_qa_ramas_ritmo_%d.csv" % pid


func cargar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	enlazar()


func usar(id: String, x: float, z: float):
	j.nico.position = Vector3(x, 0.02, z)
	j.nico.velocity = Vector3.ZERO
	j.nico.cam.look_at(a[id].global_position)
	j.blanco = a[id]
	tecla(KEY_E)


func estado(t: String):
	log_(
		(
			"%s etapa=%s hora=%s modo=%s pend=%s programada=%s tocando=%s sono=%s conto=%s callado=%s revelo=%s encaro=%s pidio=%s abrio=%s"
			% [
				t,
				h.etapa,
				j.hud.reloj.text,
				j.ui.modo,
				h.pendiente,
				h.programada,
				h.tocando,
				h.sono,
				h.conto,
				h.callado,
				h.revelo_el,
				h.encaro,
				h.pidio,
				h.abrio
			]
		)
	)
	if j.ui.modo == "dialogo":
		log_("   dialogo: [%s] %s %s" % [j.ui.cabecera.text, j.ui.texto.text.replace("\n", " "), str(j.ui.opciones)])


func hasta_partida(alarma: bool, pista: bool):
	Escenas.iniciar(j, idx("cierre"), alarma, false)
	h.ensayo = false
	h.sesion = "qa"
	j.gomeria.pista = pista
	await cuadros(3)
	usar("servicio", 7.62, 1.96)
	await esperar(1.0)
	usar("frente", .03, -2.61)
	await esperar(1.0)
	usar("cafe", -3.2, 3.65)
	await esperar(8.0)
	estado("post salto")
	await hasta("monitor", 30.0)
	estado("monitor?")


func hasta(e: String, maximo: float):
	var t0: float = h.jugado
	var n := 0
	while h.etapa != e and h.jugado < t0 + maximo and n < 20000:
		await physics_frame
		mirar_aviso()
		n += 1
	await cuadros(2)


func final_y_titulo():
	for k in 40:
		if j.ui.modo == "final":
			break
		if h.etapa != "fin":
			break
		if j.ui.modo == "corte" or j.ui.modo == "diario":
			log_("   carta: modo=%s tramo=%d %s" % [j.ui.modo, h.tramo, str(h.cartas[h.tramo]) if h.tramo >= 0 and h.tramo < h.cartas.size() else ""])
		await esperar(3.0)
	estado("pantalla final")
	if j.ui.modo != "final":
		log_("NO LLEGO AL FINAL")
		return
	log_("   final: %s / %s opciones=%s" % [h.final_nombre, h.final_frase, str(j.ui.opciones)])
	log_("   cartas=" + str(h.cartas))
	# Esc en la pantalla final
	tecla(KEY_ESCAPE)
	await cuadros(3)
	log_("   tras Esc en final: pausa=%s modo=%s menu=%s ui.visible=%s" % [j.pausa, j.ui.modo, j.hud.menu.visible, j.ui.visible])
	if j.pausa:
		tecla(KEY_ESCAPE)
		await cuadros(3)
		log_("   tras 2do Esc: pausa=%s modo=%s ui.visible=%s" % [j.pausa, j.ui.modo, j.ui.visible])
	var viejo = current_scene
	tecla(KEY_1)
	for i in 200:
		await process_frame
		if current_scene != viejo and current_scene != null and current_scene.is_node_ready():
			break
	await process_frame
	await physics_frame
	enlazar()
	log_(
		(
			"TITULO modo=%s opciones=%s hud=%s mouse=%d timescale=%s paused=%s etapa=%s activo=%s"
			% [j.ui.modo, str(j.ui.opciones), j.hud.visible, Input.mouse_mode, Engine.time_scale, paused, h.etapa, h.activo]
		)
	)
	tecla(KEY_1)
	await cuadros(5)
	estado("nueva partida")
	log_("   minutos=%s jugado=%s tension=%s" % [h.minutos, h.jugado, str(j.sonido._capa_meta)])


func ejecutar():
	Engine.time_scale = 3.0
	var v: String = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "v1"
	log_("VARIANTE " + v)
	await cargar()
	Engine.time_scale = 3.0
	match v:
		"v1":
			# Alarma puesta, sin pista. Responde neutral en la ventanilla, atiende tarde el fijo,
			# deja al hombre pegarse al vidrio, no abre, se queda quieto, arqueo "no" y después pide ayuda.
			await hasta_partida(true, false)
			usar("monitor", -1.1, 3.72)
			if j.lectura != "":
				tecla(KEY_E)
			await hasta("visita", 40.0)
			estado("visita?")
			usar("ventana", -1.44, -2.46)
			estado("agua dlg")
			tecla(KEY_1)
			tecla(KEY_E)
			await esperar(5.0)
			usar("cafe", -3.2, 3.65)
			usar("ventana", -1.44, -2.46)
			tecla(KEY_E)
			estado("llamada?")
			await esperar(20.0)
			usar("fijo", 1.11, 3.7)
			estado("fijo tarde")
			for i in 3:
				tecla(KEY_E)
			estado("duda?")
			await esperar(20.0)
			await animar()
			usar("ventana", -1.44, -2.46)
			estado("duda dlg")
			tecla(KEY_2)
			await esperar(9.5)
			estado("alarma?")
			await hasta("golpes", 30.0)
			estado("golpes?")
			usar("servicio", 7.3, 2.13)
			tecla(KEY_2)
			usar("servicio", 7.3, 2.13)
			tecla(KEY_2)
			estado("negativa?")
			tecla(KEY_2)
			estado("quieto?")
			tecla(KEY_E)
			estado("arqueo?")
			usar("caja", -.16, 3.45)
			tecla(KEY_2)
			usar("fijo", 1.11, 3.7)
			estado("marcar en arqueo")
			tecla(KEY_1)
			tecla(KEY_E)
			tecla(KEY_E)
			estado("tras comisaria")
			await hasta("planilla", 80.0)
			estado("planilla?")
			usar("planilla_relevo", .8, 3.5)
			tecla(KEY_E)
			estado("fin?")
		"v2":
			# Sin alarma, con pista. Cuenta lo de Mariana, pide ayuda (Sergio) en la duda, encara por la F-100,
			# abre la chapa, no cierra la puerta de servicio un rato, y en el refugio vuelve a probar el fijo.
			await hasta_partida(false, true)
			usar("monitor", -1.1, 3.72)
			if j.lectura != "":
				tecla(KEY_E)
			await hasta("visita", 40.0)
			usar("ventana", -1.44, -2.46)
			tecla(KEY_2)
			tecla(KEY_E)
			usar("cafe", -3.2, 3.65)
			usar("ventana", -1.44, -2.46)
			tecla(KEY_E)
			usar("fijo", 1.11, 3.7)
			for i in 3:
				tecla(KEY_E)
			estado("duda?")
			usar("fijo", 1.11, 3.7)
			estado("marcar en duda")
			tecla(KEY_2)
			tecla(KEY_E)
			tecla(KEY_E)
			estado("tras sergio")
			usar("ventana", -1.44, -2.46)
			estado("duda dlg")
			tecla(KEY_3)
			tecla(KEY_E)
			await esperar(9.5)
			await hasta("golpes", 30.0)
			estado("golpes?")
			usar("servicio", 7.3, 2.13)
			tecla(KEY_1)
			await esperar(1.0)
			await animar()
			estado("entrada")
			await esperar(30.0)
			estado("entrada 30s sin cerrar")
			usar("servicio", 7.19, 1.97)
			await esperar(1.0)
			estado("refugio?")
			usar("fijo", 1.11, 3.7)
			estado("fijo en refugio")
			usar("mariana", 7.92, 2.68)
			estado("protegida")
			tecla(KEY_E)
			estado("dos_golpes")
			tecla(KEY_E)
			estado("tras dos_golpes")
			await hasta("planilla", 80.0)
			estado("planilla?")
			usar("planilla_relevo", .8, 3.5)
			tecla(KEY_E)
		"v4":
			# Alarma puesta. Pide ayuda (comisaría) en cuanto suenan los golpes y no va a la chapa.
			await hasta_partida(true, false)
			usar("monitor", -1.1, 3.72)
			if j.lectura != "":
				tecla(KEY_E)
			await hasta("visita", 40.0)
			usar("ventana", -1.44, -2.46)
			tecla(KEY_3)
			tecla(KEY_E)
			usar("cafe", -3.2, 3.65)
			usar("ventana", -1.44, -2.46)
			tecla(KEY_E)
			usar("fijo", 1.11, 3.7)
			for i in 3:
				tecla(KEY_E)
			usar("ventana", -1.44, -2.46)
			tecla(KEY_2)
			await hasta("golpes", 30.0)
			estado("golpes")
			usar("fijo", 1.11, 3.7)
			tecla(KEY_1)
			tecla(KEY_E)
			tecla(KEY_E)
			estado("pidio comisaria en golpes")
			for k in 6:
				await esperar(60.0)
				estado("espera %d s junto a la caja" % ((k + 1) * 60))
			log_("NO VA A LA CHAPA: fin de la prueba")
			quit(0)
			return
		"v3":
			# Celular en cada etapa del clímax: programar la alarma (0330) y ver qué dice.
			await hasta_partida(false, false)
			for paso in ["monitor"]:
				pass
			await probar_celular()
			usar("monitor", -1.1, 3.72)
			if j.lectura != "":
				tecla(KEY_E)
			await hasta("visita", 40.0)
			await probar_celular()
			usar("ventana", -1.44, -2.46)
			tecla(KEY_3)
			tecla(KEY_E)
			await probar_celular()
			usar("cafe", -3.2, 3.65)
			await probar_celular()
			usar("ventana", -1.44, -2.46)
			tecla(KEY_E)
			await probar_celular()
			await esperar(25.0)
			estado("perdida?")
			await probar_celular()
			usar("servicio", 7.3, 2.13)
			tecla(KEY_E)
			await probar_celular()
			usar("ventana", -1.44, -2.46)
			tecla(KEY_1)
			await probar_celular()
			await esperar(9.5)
			estado("alarma? (programada en el celu)")
			await hasta("golpes", 30.0)
			estado("golpes")
			await esperar(60.0)
			estado("golpes 60s sin ir")
			usar("servicio", 7.3, 2.13)
			tecla(KEY_1)
			await esperar(1.0)
			await animar()
			usar("servicio", 7.19, 1.97)
			await esperar(1.0)
			estado("refugio?")
			usar("mariana", 7.92, 2.68)
			estado("protegida")
			tecla(KEY_E)
			tecla(KEY_E)
			estado("ayuda")
			await esperar(70.0)
			await animar()
			await esperar(8.0)
			estado("mariana llamó?")
			await hasta("planilla", 80.0)
			usar("planilla_relevo", .8, 3.5)
			tecla(KEY_E)
	estado("fin")
	await final_y_titulo()
	if FileAccess.file_exists(h.partida):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(h.partida))
	for f in ["user://tmp_qa_ramas_ritmo_%d.csv" % pid]:
		if FileAccess.file_exists(f):
			log_("RITMO:\n" + FileAccess.get_file_as_string(f))
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	Engine.time_scale = 1.0
	quit(0)


func probar_celular():
	var antes: bool = h.programada
	tecla(KEY_C)
	await cuadros(2)
	if j.ui.modo != "celular":
		log_("   celular no abrió en %s modo=%s" % [h.etapa, j.ui.modo])
		return
	if not h.programada:
		for k in [KEY_0, KEY_3, KEY_3, KEY_0]:
			tecla(k)
		tecla(KEY_E)
		log_("   celular[%s] programar 0330 -> indicacion='%s' programada=%s modo=%s" % [h.etapa, j.ui.indicacion.text if is_instance_valid(j.ui.indicacion) else "-", h.programada, j.ui.modo])
		if j.ui.modo == "celular":
			tecla(KEY_ESCAPE)
		if h.etapa != "duda":
			h.programada = antes
	else:
		log_("   celular[%s] ya programada" % h.etapa)
		tecla(KEY_ESCAPE)
	await cuadros(2)
