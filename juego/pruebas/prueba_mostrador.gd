extends SceneTree
## El mostrador con las manos: cigarrera, heladera, bandeja de la ventanilla, caja y cajón,
## y el camionero que pide, devuelve lo que no es, paga, espera el vuelto o se cansa y se va.
## Con ventana guarda /tmp/tn07_<nombre>.png.
var fallos := 0
var j
var h
var m
var o
const Escenas = preload("res://escenas_dev.gd")
const BANDEJA_DESDE := Vector3(-1.44, 0, -2.95)
const CAJA_DESDE := Vector3(-.3, 0, 3.4)


func _initialize():
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle, "  cliente=", h.cliente if h else "")


func tecla(k: Key):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j._input(e)


func cuadros(n: int):
	for i in n:
		await physics_frame


func escena(id: String) -> int:
	for i in Escenas.ESCENAS.size():
		if Escenas.ESCENAS[i][0] == id:
			return i
	return -1


func foto(nombre: String):
	if DisplayServer.get_name() == "headless":
		return
	if j.pausa:
		j.poner_pausa(false)
	j.pista()
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/tn07_" + nombre + ".png")


## Mira algo desde un lugar. Devuelve lo que ofrece [E] el mostrador con lo que hay en la mano.
func mirar(desde: Vector3, hacia: Vector3) -> String:
	if j.pausa:
		j.poner_pausa(false)
	var n = j.nico
	n.position = desde
	n.velocity = Vector3.ZERO
	var rumbo: Vector3 = hacia - (desde + Vector3.UP * n.altura)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	await cuadros(2)
	j.blanco = n.apuntar(o.mano)
	return m.accion(o.mano, j.blanco)


func lugar(zona: String, marca: String) -> int:
	for i in j.local.lugares.size():
		var l: Dictionary = j.local.lugares[i]
		if l.zona == zona and l.marca == marca and l.lleno:
			return i
	return -1


func desde_lugar(i: int) -> Vector3:
	var p: Vector3 = j.local.lugares[i].pos
	return Vector3(p.x, 0, 3.95) if j.local.lugares[i].zona == "cigarrera" else Vector3(p.x, 0, -2.15)


## Saca un producto: abre la heladera si hace falta. Devuelve el índice del lugar.
func sacar(zona: String, marca: String) -> int:
	var i := lugar(zona, marca)
	verificar(i >= 0, "hay " + marca + " en " + zona)
	if i < 0:
		return -1
	var p: Vector3 = j.local.lugares[i].pos
	if zona.begins_with("heladera") and not m.abierta(int(zona.trim_prefix("heladera"))):
		verificar(await mirar(desde_lugar(i), p) == "Abrir la heladera", "la heladera cerrada se abre")
		tecla(KEY_E)
		await cuadros(40)
		verificar(absf(m.puertas[int(zona.trim_prefix("heladera"))].pivote.rotation.y) > .9, "la puerta gira al abrir")
	var texto := await mirar(desde_lugar(i), p)
	verificar(texto == "Agarrar  " + m.nombre_marca(marca), "prompt de " + marca + ": " + texto)
	tecla(KEY_E)
	verificar(o.mano != null and o.mano.get_meta("marca", "") == marca, "en la mano " + marca)
	# De una pila de latas sale la de arriba: el hueco es el de lo que quedó en la mano.
	if o.mano and o.mano.has_meta("lugar"):
		i = o.mano.get_meta("lugar")
	verificar(not j.local.lugares[i].lleno, "queda el hueco de " + marca)
	return i


func a_la_bandeja(offset := Vector3.ZERO):
	var producto: RigidBody3D = o.mano
	var texto := await mirar(BANDEJA_DESDE, m.BANDEJA + offset)
	verificar(texto == "Dejar en la bandeja", "prompt de la bandeja: " + texto)
	# La tecla real llega entre pasos de física. Comprobar el cuerpo, no solo la mano vacía.
	await process_frame
	tecla(KEY_E)
	verificar(o.mano == null and producto in m.en_bandeja(), "queda en la bandeja")
	await cuadros(26)
	verificar(
		m._en_bandeja(producto.global_position),
		"cayó fuera de la bandeja: %s en %s" % [producto.name, producto.global_position]
	)


## Corre el director un rato, como si pasara el tiempo de juego.
func correr(segundos: float):
	var t := 0.0
	while t < segundos:
		h.avanzar(.1)
		t += .1
		await physics_frame


## Escena de las tareas con la lista hecha y el camionero golpeando la ventanilla.
func con_camionero():
	Escenas.iniciar(j, escena("tareas"), true, false)
	await cuadros(2)
	# Si el equivocado sonó entre tramos (pasa con --fixed-fps), el salto lo tiene que haber cortado.
	verificar(h.llama == "" and not j.sonido._timbre.playing, "el tramo arranca sin el fijo sonando")
	for t in ["basura", "trapear", "reponer", "tanques"]:
		j.tareas.resolver(t)
	h.calma = 0.0
	h.reloj = h.CLIENTE_DESDE + 1.0
	h.avanzar(.1)
	verificar(h.cliente == "camina", "llega el camionero")
	for k in 900:
		if h.cliente == "espera":
			break
		h.avanzar(1.0 / 30.0)
		await process_frame
	verificar(h.cliente == "espera", "golpea la ventanilla")


func pedir():
	j.nico.position = Vector3(-1.44, 0, -2.46)
	j.nico.cam.look_at(h.VIDRIO + Vector3.UP * 1.4)
	h.accion("ventana")
	verificar(h.pendiente == "cli_pedido" and "Derbi" in j.ui.texto.text, "pide un Derbi y una cola grande")
	tecla(KEY_E)
	verificar(h.cliente == "busca" and m.importe == h.PRECIO, "abre la venta")


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	h = j.historia
	m = j.mostrador
	o = j.objetos
	Engine.time_scale = 3.0
	j.ui.instantaneo = true
	h.ritmo = ""
	h.partida = "user://prueba_mostrador_" + str(OS.get_process_id()) + ".cfg"

	# --- Bug: saltar de tramo con el fijo sonando lo dejaba sonando y el camionero no llegaba.
	Escenas.iniciar(j, escena("tareas"), true, false)
	h.llamar("equivocado")
	verificar(h.llama == "equivocado" and j.sonido._timbre.playing, "suena el fijo")
	Escenas.iniciar(j, escena("cierre"), true, false)
	verificar(h.llama == "" and not j.sonido._timbre.playing, "saltar de tramo corta el fijo")

	# --- Productos: se sacan, dejan el hueco y vuelven al estante.
	await con_camionero()
	await pedir()
	var i := await sacar("cigarrera", "derbi")
	await foto("cigarrera")
	verificar(await mirar(desde_lugar(i), j.local.lugares[i].pos) == "Devolver a la cigarrera", "prompt para devolver")
	tecla(KEY_E)
	verificar(o.mano == null and j.local.lugares[i].lleno, "el atado vuelve a la cigarrera")
	var cola := lugar("heladera1", "cola_coca")
	await sacar("heladera1", "cola_coca")
	await foto("heladera")
	# Bug: mirando la otra heladera se ofrecía devolver y la botella aparecía en la cerrada.
	var otra: Area3D
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id") == "heladera0":
			otra = a
	var cerrada: bool = not m.abierta(0)
	if cerrada:
		m.alternar(0)
	verificar(m.accion(o.mano, otra) == "", "la otra heladera no ofrece devolver lo de esta")
	var en_mano: RigidBody3D = o.mano
	m.ejecutar(o.mano, otra)
	verificar(o.mano == en_mano and not j.local.lugares[cola].lleno, "la botella no vuelve a la otra heladera")
	if cerrada:
		m.alternar(0)
	verificar(
		await mirar(desde_lugar(cola), j.local.lugares[cola].pos) == "Devolver a la heladera", "devolver a la heladera"
	)
	tecla(KEY_E)
	verificar(o.mano == null and j.local.lugares[cola].lleno, "la botella vuelve a su hueco")

	# --- El equivocado: la lata. El camionero la devuelve y lo dice.
	var lata := await sacar("heladera1", "lata_cola")
	verificar(o.mano.get_meta("nombre") == "lata de Cola-Coca", "la lata dice qué es")
	await a_la_bandeja(Vector3(.26, .08, .19))
	await foto("bandeja_lata")
	await correr(1.5)
	verificar("la grande" in j.hud.texto.text, "«Esa no, la grande, pibe»: " + j.hud.texto.text)
	var devuelta: RigidBody3D = m.cuerpos[lata]
	verificar(
		devuelta.visible and devuelta.get_meta("devuelto", false) and h.cliente == "busca",
		"la lata queda del lado de Nico"
	)
	verificar(devuelta.global_position.z > m.BANDEJA.z, "la empuja para adentro")
	# Se agarra de la bandeja y se devuelve a la heladera.
	await mirar(BANDEJA_DESDE, devuelta.global_position)
	verificar(j.blanco == devuelta, "la lata se mira en la bandeja")
	tecla(KEY_E)
	verificar(o.mano == devuelta, "agarrar la lata de la bandeja")
	verificar(
		await mirar(desde_lugar(lata), j.local.lugares[lata].pos) == "Devolver a la heladera",
		"prompt para devolver la lata"
	)
	tecla(KEY_E)
	verificar(j.local.lugares[lata].lleno, "la lata vuelve a la heladera")

	# --- La entrega: el atado y la cola grande. Se los lleva y deja diez pesos.
	var atado := await sacar("cigarrera", "derbi")
	await a_la_bandeja()
	await correr(1.5)
	verificar(
		h.cliente == "busca" and m.cuerpos[atado].get_meta("aceptado", false), "el atado le sirve y espera la cola"
	)
	cola = await sacar("heladera1", "cola_coca")
	await a_la_bandeja(m.cuerpos[atado].global_position - m.BANDEJA)
	await correr(1.5)
	verificar(h.cliente == "cobrar", "entregado: pasa al cobro")
	verificar(not m.cuerpos[atado].visible and not m.cuerpos[cola].visible, "se llevó el atado y la cola")
	verificar(m.vendidos.has(atado) and m.vendidos.has(cola), "los huecos quedan vendidos")
	verificar(m.billete.visible and m.en_bandeja().has(m.billete), "deja el billete en la bandeja")
	verificar(m.pago == 1000 and m.vuelto == 330, "paga diez y recibe tres con treinta")
	await foto("bandeja_plata")

	# --- El cobro: marcar el importe, guardar la plata y dar el vuelto.
	await mirar(BANDEJA_DESDE, m.billete.global_position)
	tecla(KEY_E)
	verificar(o.mano == m.billete, "agarrar el billete")
	var texto := await mirar(CAJA_DESDE, j.local.visor.global_position + Vector3(0, -.11, .1))
	verificar(texto == "Marcar $ 6,70 y abrir el cajón", "prompt para marcar: " + texto)
	tecla(KEY_E)
	await cuadros(3)
	verificar(j.local.visor.text.length() in [1, 2, 3], "el visor se escribe tecla por tecla: " + j.local.visor.text)
	await cuadros(40)
	verificar(j.local.visor.text == "6,70", "el visor marca 6,70: " + j.local.visor.text)
	verificar(m.cajon_abierto and m.cajon.position.z > m.CAJON.z + .2, "se abre el cajón")
	texto = await mirar(CAJA_DESDE, m.cajon_area.global_position)
	verificar(texto == "Guardar la plata en el cajón", "prompt para guardar: " + texto)
	# Como lo mira un jugador: desde arriba, adentro del cajón o sobre la máquina, también ofrece guardar.
	texto = await mirar(CAJA_DESDE, m.cajon.to_global(Vector3(0, -.02, -.2)))
	verificar(texto == "Guardar la plata en el cajón", "mirando adentro del cajón: " + texto)
	texto = await mirar(CAJA_DESDE, j.local.visor.global_position + Vector3(0, -.11, .1))
	verificar(texto == "Guardar la plata en el cajón", "mirando la máquina con el cajón abierto: " + texto)
	texto = await mirar(CAJA_DESDE, m.cajon_area.global_position)
	await foto("cajon")
	tecla(KEY_E)
	verificar(m.guardado and not m.billete.visible and o.mano == null, "la plata queda en el cajón")
	verificar(h.cliente == "cobrar", "sin vuelto todavía no termina")
	texto = await mirar(CAJA_DESDE, m.cajon_area.global_position)
	verificar(texto == "Sacar el vuelto  ·  $ 3,30", "prompt del vuelto: " + texto)
	tecla(KEY_E)
	verificar(o.mano == m.cambio, "el vuelto en la mano")
	# Bug: el vuelto soltado en el cajón abierto lo atravesaba y quedaba debajo de la máquina.
	o.soltar(false)
	m.cambio.global_position = m.cajon.to_global(Vector3(0, .05, -.2))
	await cuadros(30)
	verificar(not m.cambio.visible and not m.vuelto_sacado, "el vuelto soltado en el cajón vuelve adentro")
	texto = await mirar(CAJA_DESDE, m.cajon_area.global_position)
	verificar(texto == "Sacar el vuelto  ·  $ 3,30", "se puede volver a sacar: " + texto)
	tecla(KEY_E)
	verificar(o.mano == m.cambio, "el vuelto otra vez en la mano")
	texto = await mirar(CAJA_DESDE, m.cajon_area.global_position)
	verificar(texto == "Cerrar el cajón", "con el vuelto en la mano se cierra el cajón")
	tecla(KEY_E)
	await cuadros(20)
	verificar(not m.cajon_abierto and m.cajon.position.z < m.CAJON.z + .01, "cajón cerrado")
	await a_la_bandeja()
	await correr(1.5)
	verificar(m.vuelto_dado and not m.cambio.visible, "se lleva el vuelto")
	verificar(h.pendiente == "cli_paga" and "camioneta" in j.ui.texto.text, "recién ahí la charla de la camioneta")
	tecla(KEY_E)
	tecla(KEY_E)
	verificar(h.cliente == "se_va" and m.importe == 0, "se va con la venta cerrada")
	var eventos := []
	for fila in h.marcas_ritmo:
		eventos.append(fila[3])
	for e in ["cliente:pedido", "cliente:devuelve:lata_cola", "cliente:entrega", "cliente:cobro", "cliente:pago"]:
		verificar(eventos.has(e), "telemetría " + e)

	# --- Guardado y retomado: lo vendido sigue faltando, todo cerrado y sin camionero.
	m.alternar(0)
	m.abrir_cajon()
	h.guardar()
	verificar(h.mostrador_ensayo.get("vendidos", []).has(atado), "el ensayo guarda lo vendido")
	h.ensayo = false
	h.guardar()
	h.ensayo = true
	h.mostrador_ensayo = {}
	m.reiniciar()
	verificar(j.local.lugares[atado].lleno, "una instancia nueva arranca llena")
	h.ensayo = false
	m.alternar(1)
	h.tarde()
	await cuadros(2)
	verificar(not j.local.lugares[atado].lleno and not j.local.lugares[cola].lleno, "al retomar falta lo vendido")
	verificar(not m.abierta(0) and not m.abierta(1) and not m.cajon_abierto, "heladeras y cajón cerrados al retomar")
	verificar(h.cliente == "listo" and not j.gente._actores["cliente"].raiz.visible, "el camionero no está al retomar")
	verificar(m.importe == 0 and m.en_bandeja().is_empty(), "bandeja vacía al retomar")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(h.partida))
	h.ensayo = true

	# --- Timeout en el pedido: se cansa y se va sin pagar; lo de la bandeja queda.
	await con_camionero()
	await pedir()
	verificar(j.local.lugares[atado].lleno, "el panel repone la cigarrera")
	await sacar("cigarrera", "derbi")
	await a_la_bandeja()
	await correr(2.0)
	h.cliente_t = 119.0
	await correr(1.5)
	verificar(h.cliente == "se_va", "se va si nadie le termina el pedido")
	verificar("Tres Arroyos" in j.hud.texto.text, "avisa que para en Tres Arroyos")
	verificar(m.importe == 0 and m.en_bandeja().size() == 1, "la venta se cierra y el atado queda en la bandeja")
	var marcas := []
	for fila in h.marcas_ritmo:
		marcas.append(fila[3])
	verificar(marcas.has("cliente:sin_atender"), "telemetría del cliente sin atender")
	# El cierre de las 02:05 espera que se vaya.
	h.reloj = h.MINIMO_TAREAS + 1.0
	h.minutos = 124.5
	h.avanzar(.1)
	verificar(h.etapa == "tareas", "el cierre espera a que se vaya")
	for k in 900:
		if h.cliente == "listo":
			break
		h.avanzar(1.0 / 30.0)
		await process_frame
	verificar(h.cliente == "listo", "se fue")

	# --- Timeout en el cobro: ya pagó, el vuelto se pierde.
	await con_camionero()
	await pedir()
	await sacar("cigarrera", "derbi")
	await a_la_bandeja()
	await sacar("heladera1", "cola_coca")
	await a_la_bandeja()
	await correr(1.5)
	verificar(h.cliente == "cobrar", "de nuevo al cobro")
	h.cliente_t = 39.9
	await correr(.3)
	verificar("vuelto" in j.hud.texto.text, "golpea y pide el vuelto")
	h.cliente_t = 119.9
	await correr(.3)
	verificar(h.cliente == "se_va" and m.importe == 0, "se va sin el vuelto")
	marcas = []
	for fila in h.marcas_ritmo:
		marcas.append(fila[3])
	verificar(marcas.has("cliente:sin_vuelto"), "telemetría sin vuelto")
	# Bug: la venta quedaba colgada: el cajón no abría para guardar su billete y después ofrecía el vuelto.
	await mirar(BANDEJA_DESDE, m.billete.global_position)
	tecla(KEY_E)
	verificar(o.mano == m.billete, "el billete que dejó se agarra")
	texto = await mirar(CAJA_DESDE, m.cajon_area.global_position)
	verificar(texto == "Abrir el cajón", "con su billete el cajón se abre: " + texto)
	tecla(KEY_E)
	texto = await mirar(CAJA_DESDE, m.cajon_area.global_position)
	verificar(m.cajon_abierto and texto == "Guardar la plata en el cajón", "y se guarda: " + texto)
	tecla(KEY_E)
	texto = await mirar(CAJA_DESDE, m.cajon_area.global_position)
	verificar(m.guardado and texto == "Cerrar el cajón", "ya no ofrece el vuelto: " + texto)

	# --- Bug: lo que devolvía se apilaba en el mismo hueco. Cada cosa empujada va a un lugar libre.
	m.reiniciar()
	var rechazos: Array[RigidBody3D] = []
	for marca in ["esprait", "fanti", "manaus"]:
		var k := lugar("heladera1", marca)
		if k < 0:
			k = lugar("heladera0", marca)
		m.sacar(k)
		var b: RigidBody3D = o.mano
		m.dejar(b)
		m.empujar(b)
		rechazos.append(b)
	for a in rechazos.size():
		for c in range(a + 1, rechazos.size()):
			var d: Vector3 = rechazos[a].global_position - rechazos[c].global_position
			verificar(
				Vector2(d.x, d.z).length() > .08, "los rechazos no se encastran (%.2f m)" % Vector2(d.x, d.z).length()
			)

	# --- Fuera de la venta el cajón no abre y en el clímax la bandeja no ofrece nada.
	m.reiniciar()
	await mirar(CAJA_DESDE, m.cajon_area.global_position)
	tecla(KEY_E)
	verificar(not m.cajon_abierto, "sin venta el cajón no abre")
	await sacar("cigarrera", "marlbro")
	h.etapa = "visita"
	verificar(await mirar(BANDEJA_DESDE, m.BANDEJA) == "", "en el clímax no hay ayuda de la bandeja")
	h.etapa = "tareas"
	o.reiniciar()
	verificar(
		o.mano == null and lugar("cigarrera", "marlbro") >= 0 and m.vendidos.is_empty(),
		"reiniciar objetos repone el mostrador"
	)

	Engine.time_scale = 1.0
	print("MOSTRADOR | fallos: ", fallos)
	await j.apagar_audio_de_prueba()
	quit(0 if fallos == 0 else 1)
