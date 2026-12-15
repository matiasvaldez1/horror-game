extends RefCounted
var j
var h
var a := {}
var errores := 0
var grafica := false
var arbol: SceneTree
var leyendo := false
var sin_monitor := false
var sin_atender := false
var desorden := false
var quedarse := false


func revisar(ok: bool, detalle: String):
	if not ok:
		printerr("FALLÓ  ", detalle, "  etapa=", h.etapa, "  menú=", j.ui.modo)
		errores += 1


func paso(esperada: String):
	print("ETAPA ", h.etapa)
	revisar(h.etapa == esperada, "se esperaba " + esperada)


func tecla(k):
	if leyendo and j.ui.modo == "dialogo" and k in [KEY_E, KEY_1, KEY_2, KEY_3]:
		h.avanzar(1.5 + j.ui.texto.text.length() * .05)
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j._input(e)


func mostrar(n: String):
	if not grafica:
		return
	await arbol.process_frame
	await RenderingServer.frame_post_draw
	j.get_viewport().get_texture().get_image().save_png("/tmp/tn02_" + n + ".png")


func usar(id: String, x: float, z: float):
	# Leyendo, también camina: lo que tarda Nico en llegar a paso normal, con la noche corriendo.
	if leyendo and j.ui.modo == "":
		h.avanzar(Vector2(x - j.nico.position.x, z - j.nico.position.z).length() / 2.04)
	j.nico.position = Vector3(x, 0, z)
	j.nico.cam.look_at(a[id].global_position)
	var blanco = j.nico.apuntar()
	revisar(blanco == a[id], "al mirar " + id + " vi " + str(blanco))
	if blanco != null:
		j.blanco = blanco
		tecla(KEY_E)


## Mira algo desde un lugar y aprieta E, con lo que haya en la mano.
func tocar(desde: Vector3, hacia: Vector3, detalle: String):
	j.nico.position = desde
	j.nico.cam.look_at(hacia)
	j.blanco = j.nico.apuntar(j.objetos.mano)
	revisar(j.blanco != null, "al mirar " + detalle)
	if j.blanco:
		tecla(KEY_E)


## Saca un producto del estante y lo deja en la bandeja de la ventanilla.
func a_la_bandeja(zona: String, marca: String):
	var m = j.mostrador
	var i := -1
	for k in j.local.lugares.size():
		if j.local.lugares[k].zona == zona and j.local.lugares[k].marca == marca and j.local.lugares[k].lleno:
			i = k
	var p: Vector3 = j.local.lugares[i].pos
	var desde := Vector3(p.x, 0, 3.95) if zona == "cigarrera" else Vector3(p.x, 0, -2.15)
	if zona != "cigarrera" and not m.abierta(int(zona.trim_prefix("heladera"))):
		tocar(desde, p, "la heladera cerrada")
	tocar(desde, p, marca)
	revisar(j.objetos.mano != null and j.objetos.mano.get_meta("marca", "") == marca, "en la mano " + marca)
	tocar(Vector3(-1.44, 0, -2.95), m.BANDEJA, "la bandeja")
	revisar(j.objetos.mano == null, "dejar " + marca + " en la bandeja")


func reloj(segundos: float):
	h.avanzar(segundos)
	await arbol.physics_frame


func animar():
	for i in 1600:
		h.avanzar(1.0 / 30.0)
		await arbol.process_frame
		if not quietos():
			continue
		h.avanzar(.02)
		if quietos():
			break
	await arbol.physics_frame
	await arbol.physics_frame


func quietos() -> bool:
	if j.playa.moviendo:
		return false
	for id in ["mariana", "hombre", "ruben", "sergio", "cliente"]:
		if j.gente.en_camino(id):
			return false
	return true


## Pasa los carteles del final hasta la pantalla de cierre.
func final(nombre: String):
	paso("fin")
	for k in 12:
		if j.ui.modo == "final":
			break
		if j.ui.modo == "corte" and k == 1:
			await mostrar("carta_" + nombre)
		if h.tramo >= 0 and h.tramo < h.cartas.size() and h.cartas[h.tramo][0] == "diario":
			await mostrar("diario")
		await reloj(6.1)
	revisar(j.ui.modo == "final", "pantalla de cierre " + nombre)
	revisar(j.ui.opciones.size() == 2 and j.ui.opciones[0] == "Volver al título", "volver al título desde el final")
	await mostrar("final_" + nombre)


func esperar_puerta():
	await arbol.create_timer(.63).timeout
	await arbol.physics_frame


func ejecutar(juego) -> bool:
	j = juego
	h = j.historia
	arbol = j.get_tree()
	grafica = DisplayServer.get_name() != "headless"
	Engine.time_scale = 3.0
	for zona in arbol.get_nodes_in_group("interactivos"):
		a[zona.get_meta("id")] = zona
	h.partida = "user://prueba_" + str(OS.get_process_id()) + ".cfg"
	h.ritmo = "user://prueba_ritmo_" + str(OS.get_process_id()) + ".csv"
	h.portada()
	await mostrar("portada")
	var alternativa := "--alternativa" in OS.get_cmdline_user_args()
	var intermedia := "--intermedia" in OS.get_cmdline_user_args()
	# Rutas de QA: no atender el fijo nunca (y silenciar la alarma apenas suena), hacer la lista fuera del
	# orden del papel, y quedarse escondido en el depósito desde que el hombre golpea la ventanilla.
	sin_monitor = "--sin_monitor" in OS.get_cmdline_user_args()
	sin_atender = "--sin_atender" in OS.get_cmdline_user_args()
	desorden = "--desorden" in OS.get_cmdline_user_args()
	quedarse = "--quedarse" in OS.get_cmdline_user_args()
	h.responder(j.ui.opciones.find("Empezar la historia"))
	for k in 3:
		await reloj(6.1)
	paso("relevo")
	revisar(j.hud.reloj.text == "00:48", "hora del relevo")
	# A las 00:48 todavía no se vendió nada: la caja y el surtidor no adelantan la venta de Mariana.
	usar("caja", -.16, 3.45)
	revisar("cero" in j.hud.texto.text, "la caja del relevo está en cero: " + j.hud.texto.text)
	usar("surtidor2", 3.18, -8.29)
	revisar("cero" in j.hud.texto.text, "el surtidor del relevo está en cero: " + j.hud.texto.text)
	usar("sergio", .1, 2.9)
	await mostrar("sergio")
	revisar(h.pendiente == "rel_caja", "Sergio empieza el relevo")
	for k in 4:
		tecla(KEY_E)
	revisar(h.pendiente == "rel_mate", "recorrido de Sergio")
	if alternativa:
		tecla(KEY_E)
	else:
		tecla(KEY_2)
		revisar(h.pendiente == "rel_fijo", "pregunta por el fijo")
		tecla(KEY_E)
	revisar(j.gente.en_camino("sergio"), "Sergio se va")
	# Mientras sale no se le cierra el vidrio en la cara.
	await esperar_puerta()
	usar("frente", 0, -2.8)
	revisar(h.abierta("frente") and "saliendo" in j.hud.texto.text, "no se cierra el frente con Sergio saliendo")
	# Con Nico en el umbral, Sergio no cierra ni le pide nada: espera a que se corra.
	j.nico.position = Vector3(0, 0, -3.75)
	for k in 1200:
		h.avanzar(1.0 / 30.0)
		await arbol.process_frame
		if j.gente.posicion("sergio").z < -5.0:
			break
	for k in 3:
		h.avanzar(1.0 / 30.0)
		await arbol.process_frame
	revisar(
		h.abierta("frente") and not ("paso atrás" in j.hud.texto.text),
		"Sergio no cierra con Nico en el umbral: " + j.hud.texto.text
	)
	j.nico.position = Vector3(.1, 0, 2.9)
	await animar()
	await reloj(.1)
	paso("turno")
	revisar(not j.gente._actores["sergio"].raiz.visible, "Sergio fuera de vista")
	revisar(not h.abierta("frente"), "Sergio cerró el frente")
	var antes: String = j.hud.reloj.text
	await reloj(30.0)
	revisar(h.etapa == "turno" and not j.playa.moviendo, "tiempo libre antes de Mariana")
	revisar(j.hud.reloj.text >= antes and j.hud.reloj.text < "01:00", "la hora avanza despacio")
	# Sin basura y piso Mariana no llega, por más que pase la noche: la hora se arrastra hasta las 01:12.
	if desorden:
		# Lo de la madrugada primero: los tanques y la góndola antes que el piso.
		for t in ["tanques", "reponer"]:
			j.tareas.resolver(t)
		revisar(h.etapa == "turno" and not j.tareas.obligatorias("turno"), "la lista al revés no trae a Mariana")
	j.tareas.resolver("trapear")
	if not desorden:
		j.tareas.resolver("reponer")
	for k in 40:
		if h.llama != "":
			break
		await reloj(10.0)
	# Sergio llama si la lista no avanza y recuerda lo que falta para que venga gente.
	revisar(h.llama == "sergio", "Sergio llama en el turno si la lista no avanza")
	if sin_atender:
		await no_atender("sergio")
	else:
		usar("fijo", 1.11, 3.7)
		revisar(h.pendiente == "ser_hola", "atender a Sergio en el turno")
		tecla(KEY_2)
		revisar(
			"contenedor" in j.ui.texto.text and "Que no caiga nadie" in j.ui.texto.text,
			"Sergio recuerda la basura antes de que venga gente: " + j.ui.texto.text
		)
		tecla(KEY_E)
		tecla(KEY_E)
	revisar(h.llama == "" and j.ui.modo == "", "colgar con Sergio")
	for k in 30:
		await reloj(30.0)
	revisar(h.etapa == "turno" and not j.playa.moviendo, "sin la basura Mariana no llega (%.0f s de turno)" % h.reloj)
	revisar(j.hud.reloj.text == "01:12", "la hora espera en las 01:12: " + j.hud.reloj.text)
	j.objetos.mano = j.objetos.lista[0]
	j.tareas.resolver("basura")
	await reloj(41.0)
	revisar(h.etapa == "turno", "la calma después de la última tarea")
	await reloj(89.0)
	revisar(h.etapa == "turno", "Mariana espera a que Nico tenga las manos libres")
	j.objetos.mano = null
	revisar(j.hud.reloj.text == "01:16", "la hora llega a las 01:16 antes de Mariana")
	await reloj(1.0)
	await animar()
	paso("saludo")
	usar("frente", 0, -2.8)
	await esperar_puerta()
	usar("mariana", 3.63, -5.66)
	await mostrar("mariana")
	tecla(KEY_E)
	tecla(KEY_E)
	paso("importe")
	usar("surtidor2", 3.18, -8.29)
	tecla(KEY_1)
	paso("importe")
	usar("surtidor2", 3.18, -8.29)
	tecla(KEY_2)
	await reloj(2.3)
	await mostrar("carga")
	await reloj(2)
	paso("pico")
	usar("surtidor2", 3.18, -8.29)
	await animar()
	usar("auto", 4.95, -6.27)
	paso("caja")
	usar("caja", -.16, 3.45)
	tecla(KEY_2)
	paso("caja")
	usar("caja", -.16, 3.45)
	tecla(KEY_3)
	paso("ticket")
	usar("ticket", -.16, 3.45)

	await mostrar("favor")
	tecla(KEY_E)
	tecla(KEY_2 if intermedia else KEY_E)
	if intermedia:
		revisar(h.pendiente == "viaje", "Mariana cuenta adónde va")
		tecla(KEY_1)
		tecla(KEY_E)
	paso("favor")
	tecla(KEY_C)
	tecla(KEY_1)
	tecla(KEY_ENTER)
	revisar(not h.programada, "rechazar hora inválida")
	for k in [KEY_0, KEY_3, KEY_3, KEY_0]:
		tecla(k)
	await mostrar("celu")
	tecla(KEY_ENTER)
	revisar(h.programada, "alarma activa")
	tecla(KEY_E)
	await animar()
	await reloj(26.0)
	paso("descanso")
	if intermedia:
		revisar(j.playa._dormida.visible, "Mariana en el asiento de atrás")
		revisar(not ("Sergio" in j.hud.texto.text), "nada anuncia la consulta del vale: " + j.hud.texto.text)
		revisar(h.texto_accion("fijo") == "", "el fijo no dice para qué sirve")
		h.accion("numeros")
		revisar(
			j.lectura == "numeros" and "carpeta azul" in j.hud.parrafo.text, "el papelito de Sergio al lado del fijo"
		)
		j.cerrar()
		h.accion("fijo")
		revisar(h.pendiente == "consulta", "el fijo da tono")
		tecla(KEY_1)
		revisar(h.pendiente == "ser_vale" and h.consulte_vale, "se puede consultar lo del vale")
		tecla(KEY_1)
		tecla(KEY_E)
		h.accion("auto")
		revisar(h.mirado_renault and "libritos" in j.hud.texto.text, "el auto recuerda la charla")
	await reloj(h.DESCANSO)
	paso("ruben")
	usar("servicio", 7.3, 2.13)
	await esperar_puerta()
	usar("ruben", 7.79, 1.93)
	await mostrar("ruben")
	tecla(KEY_E)
	paso("tareas")
	tecla(KEY_TAB)
	revisar(j.lectura == "lista", "Tab abre la lista de Sergio")
	revisar(
		("tanques" in j.hud.parrafo.text.to_lower()) == (not j.tareas.hecho.tanques),
		"Tab muestra solo tanques pendientes"
	)
	tecla(KEY_E)
	# La intermedia deja los tanques sin medir: la lista se traba y llama Sergio.
	if not intermedia:
		j.tareas.resolver("tanques")
	await reloj(21.0)
	await reloj(21.0)
	revisar(h.etapa == "tareas", "mínimo de juego antes del cierre")
	revisar(j.hud.reloj.text > "01:52" and j.hud.reloj.text < "02:05", "la hora corre hacia el cierre")
	if alternativa:
		j.gomeria.accion("gom_libro")
		revisar(j.gomeria.pista, "pista de la gomería")
		j.cerrar()
	# El camionero de la hora muerta: llega caminando, pide por ventanilla, paga y se va.
	await reloj(35.0)
	revisar(h.cliente == "camina" and j.gente._actores["cliente"].raiz.visible, "llega el camionero")
	await animar()
	await reloj(.1)
	revisar(h.cliente == "espera", "el camionero golpea la ventanilla")
	revisar(h.texto_accion("ventana") == "Atender por ventanilla", "prompt de la ventanilla")
	usar("ventana", -1.44, -2.46)
	revisar(h.pendiente == "cli_pedido", "el camionero pide")
	tecla(KEY_E)
	revisar(h.cliente == "busca", "busca el pedido")
	# Con las manos: el atado de la cigarrera y la cola de la heladera a la bandeja.
	await a_la_bandeja("cigarrera", "derbi")
	await a_la_bandeja("heladera1", "cola_coca")
	for k in 8:
		await reloj(.2)
	revisar(h.cliente == "cobrar" and j.mostrador.billete.visible, "se lleva el pedido y deja la plata")
	h.atender("ventana")
	revisar("bandeja" in j.hud.texto.text, "con el billete en la bandeja lo recuerda: " + j.hud.texto.text)
	tocar(Vector3(-1.44, 0, -2.95), j.mostrador.billete.global_position, "el billete")
	revisar(j.objetos.mano == j.mostrador.billete, "agarrar el billete")
	j.nico.position = Vector3(-1.44, 0, -2.46)
	h.atender("ventana")
	revisar(not ("bandeja" in j.hud.texto.text), "con el billete en la mano pide el vuelto: " + j.hud.texto.text)
	tocar(Vector3(-.16, 0, 3.45), a["caja"].global_position, "la caja")
	for k in 40:
		await arbol.physics_frame
	revisar(j.local.visor.text == "6,70" and j.mostrador.cajon_abierto, "marcar el importe abre el cajón")
	tocar(Vector3(-.3, 0, 3.4), j.mostrador.cajon_area.global_position, "el cajón")
	revisar(j.mostrador.guardado, "la plata en el cajón")
	tocar(Vector3(-.3, 0, 3.4), j.mostrador.cajon_area.global_position, "el cajón")
	revisar(j.objetos.mano == j.mostrador.cambio, "sacar el vuelto")
	tocar(Vector3(-1.44, 0, -2.95), j.mostrador.BANDEJA, "la bandeja")
	for k in 8:
		await reloj(.2)
	revisar(h.pendiente == "cli_paga" and "camioneta" in j.ui.texto.text, "comenta la camioneta de la banquina")
	tecla(KEY_E)
	tecla(KEY_E)
	revisar(h.cliente == "se_va", "el camionero se va")
	await animar()
	await reloj(.1)
	revisar(h.cliente == "listo" and not j.gente._actores["cliente"].raiz.visible, "el camionero se fue")
	revisar(h.etapa == "tareas", "el cierre espera el mínimo de la hora muerta")
	# Con la lista al día suena un número equivocado; con la lista trabada, Sergio.
	for k in 12:
		if h.llama != "":
			break
		await reloj(10.0)
	revisar(h.llama == ("sergio" if intermedia else "equivocado"), "suena el fijo en la hora muerta")
	revisar(h.texto_accion("fijo") == "Atender el teléfono", "prompt del fijo")
	if sin_atender:
		await no_atender("equivocado")
	else:
		usar("fijo", 1.11, 3.7)
	if sin_atender:
		pass
	elif intermedia:
		revisar(h.pendiente == "ser_hola", "llama Sergio")
		tecla(KEY_2)
		revisar(
			"varilla" in j.ui.texto.text and "No me cerrés" in j.ui.texto.text,
			"Sergio recuerda lo que falta para cerrar: " + j.ui.texto.text
		)
		tecla(KEY_E)
		tecla(KEY_E)
		# Sin los tanques no hay cierre, aunque pase el tiempo.
		for k in 6:
			await reloj(30.0)
		revisar(h.etapa == "tareas", "sin los tanques no hay cierre")
		j.tareas.resolver("tanques")
	else:
		revisar(h.pendiente == "eq_hola", "número equivocado")
		tecla(KEY_E)
		tecla(KEY_E)
	revisar(h.llama == "" and j.ui.modo == "", "colgar el fijo")
	# Mariana en la hora muerta: baja del Renault, golpea la ventanilla, va al baño y vuelve a dormir.
	for k in 90:
		if h.vida in ["ventanilla", "listo"]:
			break
		await reloj(1.0)
		await animar()
	revisar(
		h.vida == "ventanilla" and j.gente._actores["mariana"].raiz.visible, "Mariana golpea la ventanilla: " + h.vida
	)
	revisar(not j.playa._dormida.visible, "el asiento de atrás vacío mientras ella anda afuera")
	revisar(h.texto_accion("ventana") == "Atender por ventanilla", "prompt de Mariana en la ventanilla")
	revisar(h.etapa == "tareas", "mientras ella anda afuera no llega el cierre")
	if alternativa:
		# Nadie la atiende: no insiste y se va sola para el baño.
		await reloj(h.VIDA_VENTANILLA + 1.0)
		revisar(h.vida == "bano" and not h.charla_hermana, "sin charla se va sola al baño")
	else:
		usar("ventana", -1.44, -2.46)
		await mostrar("mariana_ventanilla")
		revisar(h.pendiente == "noche" and "baño" in j.ui.texto.text, "Mariana pregunta por el baño de afuera")
		tecla(KEY_E)
		revisar(h.pendiente == "senal", "pregunta si agarra el celular")
		tecla(KEY_1)
		revisar(h.pendiente == "hermana" and "Vero" in j.ui.texto.text, "habla de la hermana")
		if intermedia:
			tecla(KEY_1)
			revisar(h.pendiente == "trabajo" and "Vasco" in j.ui.texto.text, "habla del trabajo en el taller")
		else:
			tecla(KEY_2)
			revisar(h.pendiente == "fijo_gracias" and h.ofreci_fijo, "Nico le ofrece el fijo")
		tecla(KEY_E)
		revisar(h.vida == "bano" and h.charla_hermana, "después de la charla va al baño")
	for k in 60:
		if h.vida == "listo":
			break
		await reloj(2.0)
		await animar()
	revisar(
		h.vida == "listo" and not j.gente._actores["mariana"].raiz.visible and j.playa._dormida.visible,
		"Mariana vuelve a dormir al Renault"
	)
	if not alternativa and not intermedia:
		# Lo del vale también se puede consultar en la hora muerta, y colgar sin llamar.
		h.accion("fijo")
		revisar(h.pendiente == "consulta", "el fijo da tono en la hora muerta")
		tecla(KEY_2)
		revisar(not h.consulte_vale and j.ui.modo == "", "colgar sin consultar")
	for k in 20:
		if h.etapa != "tareas":
			break
		await reloj(20.0)
	paso("cierre")
	revisar(h.reloj >= 0.0 and h.jugado > 0.0, "la telemetría cuenta el tiempo jugado")
	usar("servicio", 7.62, 1.96)
	await esperar_puerta()
	usar("frente", .03, -2.61)
	await esperar_puerta()
	usar("cafe", -3.2, 3.65)
	paso("salto")
	revisar(FileAccess.file_exists(h.partida), "guardar punto de control")
	h.programada = false
	var hechas: int = j.tareas.cuantas()
	if alternativa:
		# Como una instancia nueva: la lista y la gomería sólo pueden volver desde el archivo.
		j.tareas.reiniciar()
		j.gomeria.reiniciar()
		h.portada()
		revisar(j.ui.opciones.has("Retomar a las 03:12"), "botón de reanudación")
		h.responder(j.ui.opciones.find(h.ui.retomar))
	else:
		await reloj(7.0)
	paso("partida")
	revisar(h.programada, "restaurar alarma")
	revisar(
		j.tareas.cuantas() == hechas and hechas >= 4,
		"las tareas sobreviven al guardado (%d de %d)" % [j.tareas.cuantas(), hechas]
	)
	revisar(j.gomeria.pista == alternativa, "la pista de la gomería sobrevive al guardado")
	revisar(j.gomeria._tarde, "gomería de madrugada")
	revisar(j.tareas._espejo.visible and j.tareas._espejo.material_override.albedo_texture != null, "vaho en el espejo")
	revisar(j.objetos.mano == null and not j.mate.anafe, "manos libres y anafe apagado al retomar")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(h.partida))
	if alternativa:
		revisar(h.jugado > 200.0, "la telemetría retoma el tiempo guardado")
	revisar(not j.playa._dormida.visible, "Mariana ya no está al volver a las 03:12")
	var desde_0312: float = h.jugado
	leyendo = true
	# Las 03:10 se escuchan: pasos, la camioneta del acceso, una puerta y recién ahí el Renault.
	var tramos := []
	for k in 30:
		if h.etapa != "partida":
			break
		await reloj(2.0)
		if not tramos.has(h.tramo):
			tramos.append(h.tramo)
		if j.playa.moviendo:
			await animar()
	revisar(tramos.has(2) and tramos.has(3), "la camioneta para en el acceso antes de que arranque el Renault")
	paso("monitor")
	if alternativa:
		tecla(KEY_C)
		tecla(KEY_E)
		revisar(not h.programada, "cancelación")
	if sin_monitor:
		j.nico.position = Vector3(-1.0, 0, 3.6)
		j.nico.cam.look_at(Vector3(-1.0, 1.0, 6.0))
		for k in 40:
			await reloj(4.0)
			if h.etapa != "monitor":
				break
		revisar(h.etapa == "regresa", "sin mirar el monitor la noche sigue")
		revisar(h.monitor_avisos == 2, "dos insistencias del monitor, no más: %d" % h.monitor_avisos)
		revisar(h.marcas_ritmo.any(func(m): return m[3] == "monitor:tiempo"), "telemetría de la salida sin monitor")
	else:
		usar("monitor", -1.1, 3.72)
		if j.lectura != "":
			tecla(KEY_E)
	await reloj(h.REGRESO - 1.0)
	revisar(not j.playa.moviendo and h.etapa == "regresa", "el Renault espera al monitor")
	await reloj(1.1)
	await animar()
	revisar(h.etapa == "regresa" and h.tramo == 3, "el hombre mira primero por el costado")
	for i in 40:
		if h.tramo != 3:
			break
		await reloj(.25)
	await animar()
	paso("visita")
	if quedarse:
		await escondido()
		cerrar_prueba(alternativa, intermedia)
		return errores == 0
	revisar(j.gente._actores["hombre"].vigila != null, "el hombre vigila a Nico")
	usar("ventana", -1.44, -2.46)
	await mostrar("hombre")
	tecla(KEY_3 if alternativa else (KEY_1 if intermedia else KEY_2))
	tecla(KEY_E)
	revisar(
		("una y media" in j.hud.texto.text) == intermedia,
		"quien miró el Renault reconoce la campera: " + j.hud.texto.text
	)
	revisar(h.conto == (not alternativa and not intermedia), "conocimiento del visitante")
	revisar(h.callado == alternativa, "respuesta neutral")
	if alternativa:
		await reloj(4.5)
		revisar(h.revelo_el, "el hombre nombra a la señora sin que nadie la mencione")
	usar("cafe", -3.2, 3.65)
	usar("ventana", -1.44, -2.46)
	tecla(KEY_E)
	await reloj(7.0)
	await animar()
	paso("termo")
	if intermedia:
		usar("ventana", -1.44, -2.46)
		revisar(h.pendiente == "ronda", "charla opcional frente al vidrio")
		tecla(KEY_1)
		tecla(KEY_E)
	# Medir hasta que suene el fijo. Sumar RONDA entera acá contaba dos veces el paseo.
	for i in 140:
		if h.etapa != "termo":
			break
		if j.gente.en_camino("hombre"):
			await animar()
		else:
			await reloj(.5)
	paso("llamada")
	if alternativa or sin_atender:
		await reloj(25)
		paso("perdida")
		usar("servicio", 7.3, 2.13)
		tecla(KEY_E)
	else:
		usar("fijo", 1.11, 3.7)
		revisar(("rayita" in j.ui.texto.text) == (not intermedia), "la batería que cuidaba: " + j.ui.texto.text)
		tecla(KEY_E)
		revisar("Vero" in j.ui.texto.text, "no pudo ubicar a la hermana: " + j.ui.texto.text)
		for i in 2:
			tecla(KEY_E)
	paso("duda")
	if alternativa:
		await reloj(11.0)
		await animar()
		if grafica:
			# Encuadre de la captura: desde el shop, mirando el paño donde se pegó.
			j.nico.position = Vector3(1.3, 0, -1.2)
			j.nico.cam.look_at(h.PANO + Vector3(0, 1.5, 0))
			await mostrar("vidrio")
		revisar(j.gente._actores["hombre"].pegado, "el hombre se pega al vidrio")
	usar("ventana", -1.44, -2.46)
	if alternativa:
		revisar(j.ui.opciones.size() == 3, "opción de la F-100")
		tecla(KEY_3)
		revisar(h.encaro and h.pendiente == "f100", "preguntarle por la F-100")
		tecla(KEY_E)
	else:
		revisar(j.ui.opciones.size() == 2, "sin pista no hay F-100")
		# La intermedia le anuncia el relevo: «El encargado. Está por llegar».
		tecla(KEY_2 if intermedia else KEY_E)
		revisar(h.anuncie_relevo == intermedia, "anunciar el relevo")
	revisar(h.pendiente == "duplicado", "quiere una copia del vale con la hora")
	tecla(KEY_2 if intermedia else KEY_1)
	revisar(h.protegi_vale == intermedia and h.pendiente == "insiste", "insiste según la respuesta")
	tecla(KEY_2 if alternativa else KEY_1)
	revisar(h.pendiente == "soltar_vale", "Nico gana tiempo para Mariana")
	tecla(KEY_E)
	await reloj(h.SILENCIO_0329 - 1.0)
	revisar(h.etapa == "espera" and not h.tocando, "silencio a las 03:29 antes de la alarma")
	await reloj(1.2)
	revisar(h.tocando != alternativa, "sonido del despertador")
	if sin_atender:
		# La escucha de las 03:29 termina con la alarma; silenciarla apenas suena no la borra.
		revisar(j.sonido.get("_espera") == false, "la escucha se apaga cuando suena la alarma")
		tecla(KEY_C)
		revisar(not h.tocando and h.sono, "silenciar la alarma apenas suena")
	await animar()
	await reloj(h.DEMORA_GOLPES + .1)
	paso("golpes")
	if sin_atender:
		revisar("despertar" in j.hud.texto.text, "él la escuchó aunque se silenció: " + j.hud.texto.text)
	elif not alternativa:
		tecla(KEY_C)
	revisar(h.texto_accion("servicio") == "Escuchar detrás de la chapa", "la chapa no dice quién golpea")
	usar("servicio", 7.3, 2.13)
	revisar(j.ui.cabecera.text.begins_with("Una voz"), "cabecera sin nombre")
	if alternativa:
		tecla(KEY_2)
		usar("servicio", 7.3, 2.13)
		tecla(KEY_2)
		tecla(KEY_2)
		revisar(h.pendiente == "quieto", "Nico se queda quieto")
		tecla(KEY_E)
		paso("arqueo")
		usar("caja", -.16, 3.45)
		revisar(h.pendiente == "arqueo", "arqueo en la caja")
		revisar("$ 6,70" in j.ui.texto.text, "el arqueo cuenta la venta del camionero: " + j.ui.texto.text)
		tecla(KEY_2)
		paso("arqueo")
		usar("caja", -.16, 3.45)
		tecla(KEY_1)
		revisar(h.cartas.has(["diario"]), "el diario días después")
		var cartas := str(h.cartas)
		revisar("$ 6,70" in cartas and "al centavo" in cartas, "el arqueo cierra con la plata del camionero: " + cartas)
		revisar("carpeta azul" in cartas, "el duplicado en la carpeta: " + cartas)
		revisar(not ("si yo estaba solo" in cartas) and not h.le_pregunte, "sin preguntar en la ronda: " + cartas)
		var climax: float = h.jugado - desde_0312
		print("CLÍMAX  03:12 → arqueo  %.0f s (%.1f min)" % [climax, climax / 60.0])
		leyendo = false
		await final("seguir")
	else:
		tecla(KEY_1)
		await esperar_puerta()
		await animar()
		usar("servicio", 7.19, 1.97)
		await esperar_puerta()
		await reloj(.1)
		paso("refugio")
		usar("mariana", 7.92, 2.68)
		await mostrar("refugio")
		revisar(h.pendiente == "protegida", "Mariana en el depósito")
		revisar(("Por qué" in j.ui.texto.text) == (not intermedia), "Mariana pregunta por la alarma")
		tecla(KEY_E)
		revisar(h.pendiente == "dos_golpes", "dos golpes en el vidrio")
		tecla(KEY_E)
		paso("ayuda")
		if intermedia:
			# Nico no llama: Mariana insiste y termina llamando ella.
			for k in 65:
				if h.tramo >= 3:
					break
				await reloj(1.0)
			await animar()
			await reloj(7.0)
			revisar(h.pidio == "mariana", "Mariana llama ella")
		else:
			usar("fijo", 1.11, 3.7)
			revisar(h.pendiente == "marcar", "marcar desde el fijo")
			tecla(KEY_1)
			tecla(KEY_E)
			tecla(KEY_E)
			revisar(h.pidio == "comisaria", "llamar a la comisaría")
		paso("retirada")
		# Con Mariana adentro, él rodea el local, prueba la chapa y la nombra antes de irse.
		var vistos := []
		for k in 160:
			if h.etapa != "retirada":
				break
			await reloj(1.0)
			if j.hud.texto.text != "" and not vistos.has(j.hud.texto.text):
				vistos.append(j.hud.texto.text)
			if j.gente.en_camino("hombre") or j.playa.moviendo:
				await animar()
		var dicho := str(vistos)
		revisar("picaporte" in dicho and "Ya sé que estás" in dicho, "el hombre prueba la chapa: " + dicho)
		revisar(("carpeta azul" in dicho) == (not intermedia), "señala la carpeta del vale: " + dicho)
		revisar(("encargado que mañana" in dicho) == intermedia, "el vale se lo pide al encargado: " + dicho)
		revisar(("Miró el reloj" in dicho) == intermedia, "el relevo anunciado: " + dicho)
		paso("planilla")
		var climax: float = h.jugado - desde_0312
		print("CLÍMAX  03:12 → planilla  %.0f s (%.1f min)" % [climax, climax / 60.0])
		revisar(climax >= 210.0 and climax <= 300.0, "clímax fuera del rango de 3:30 a 5:00: %.0f s" % climax)
		leyendo = false
		revisar(not j.gente._actores["hombre"].raiz.visible and j.playa._estado == "ruta", "el hombre se fue")
		if grafica:
			j.nico.position = Vector3(.8, 0, 3.5)
			j.nico.cam.look_at(h.planilla.global_position)
			await mostrar("planilla")
		usar("planilla_relevo", .8, 3.5)
		revisar(h.pendiente == "firma", "firmar la planilla")
		tecla(KEY_E)
		revisar(not h.cartas.has(["diario"]), "amanecer sin diario")
		var cartas := str(h.cartas)
		revisar(("panadería" in cartas) == intermedia, "la charla vuelve en el final")
		revisar("Vero" in cartas, "la hermana vuelve en el final: " + cartas)
		revisar(("carpeta azul" in cartas) == (not intermedia), "el duplicado en la carpeta: " + cartas)
		revisar(("lo daba el encargado" in cartas) == intermedia, "el duplicado con el encargado: " + cartas)
		revisar(("si yo estaba solo" in cartas) == intermedia, "lo que preguntó en la ronda: " + cartas)
		revisar(("casi nada" in cartas) == (not intermedia), "sin preguntar en la ronda: " + cartas)
		revisar(("me estabas esperando" in cartas) == intermedia, "el relevo anunciado: " + cartas)
		revisar(("a la casa" in cartas) == intermedia, "la consulta del vale vuelve en el final: " + cartas)
		await final("amanecer")
	cerrar_prueba(alternativa, intermedia)
	return errores == 0


## Telemetría: una fila por etapa, tareas y visitas, con el final al pie.
func cerrar_prueba(alternativa: bool, intermedia: bool):
	var csv := FileAccess.get_file_as_string(h.ritmo)
	revisar(csv.begins_with("sesion,segundos,hora,etapa,evento"), "cabecera del CSV de ritmo")
	for evento in [
		",tareas,etapa",
		",cierre,etapa",
		"tarea:",
		"lista:turno",
		"lista:tareas",
		"cliente:entrega",
		"cliente:cobro",
		"cliente:pago",
		"final:"
	]:
		revisar(evento in csv, "telemetría registra " + evento)
	print(h.resumen_ritmo())
	DirAccess.remove_absolute(ProjectSettings.globalize_path(h.ritmo))
	Engine.time_scale = 1.0
	if sin_monitor:
		print("HISTORIA | ruta sin monitor")
	print("HISTORIA | alternativa=", alternativa, " | intermedia=", intermedia, " | errores=", errores)
	return errores == 0


func no_atender(quien: String):
	revisar(h.llama == quien, "suena " + quien)
	await reloj(h.TIMBRE + 1.0)
	revisar(h.llama == "", "el fijo deja de sonar solo")
	if quien == "sergio":
		# Insiste una vez más un rato después, y tampoco se atiende.
		for k in 12:
			if h.llama != "":
				break
			await reloj(10.0)
		revisar(h.llama == "sergio", "Sergio insiste")
		await reloj(h.TIMBRE + 1.0)
		revisar(int(h.llamadas.get("sergio", 0)) == 2 and h.llama == "", "Sergio llamó dos veces y nadie atendió")


## Escondido en el depósito desde que el hombre golpea la ventanilla, sin atender nada: la noche sigue
## sola (el hombre se cansa, suena el fijo, Mariana llama, se aleja) y termina en el arqueo.
func escondido():
	j.nico.position = Vector3(6.2, 0, 3.6)
	var vistas: Array[String] = [h.etapa]
	for k in 400:
		await reloj(2.0)
		if h.etapa != vistas[-1]:
			vistas.append(h.etapa)
			print("ETAPA ", h.etapa)
		if h.etapa == "fin" or j.ui.modo == "dialogo":
			break
	revisar(j.ui.modo != "dialogo", "nadie le habla a Nico escondido: " + h.pendiente)
	for e in ["llamada", "perdida", "duda", "espera", "alarma", "golpes", "arqueo", "fin"]:
		revisar(e in vistas, "escondido, la noche pasa por " + e + ": " + str(vistas))
	revisar(not h.conto and not h.callado and not h.abrio and h.pidio == "", "nadie supo nada de Nico")
	revisar(h.cartas.has(["diario"]), "termina en el diario")
	await final("seguir")
