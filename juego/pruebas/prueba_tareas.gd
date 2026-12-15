extends SceneTree
## Lista del turno completa con la escena real: basura, piso, reposición y tanques.
## El playón y el baño son decorado: sin prompts de tarea ni cuenta.
## Con ventana guarda /tmp/tn04_<nombre>.png.
const Copy = preload("res://copy.gd")
var fallos := 0
var j
var o
var t


func _initialize():
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle)


func tecla(k: Key):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j._input(e)


func boton(b: MouseButton, apretado: bool):
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = apretado
	j._input(e)


func cuadros(n: int):
	for i in n:
		await physics_frame


func segundos(s: float):
	await create_timer(s).timeout


func mirar(desde: Vector3, hacia: Vector3):
	# Con ventana el juego se pausa solo si pierde el foco.
	if j.pausa:
		j.poner_pausa(false)
	var n = j.nico
	n.position = desde
	n.velocity = Vector3.ZERO
	var rumbo: Vector3 = hacia - (desde + Vector3.UP * n.altura)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	await cuadros(3)
	j.blanco = n.apuntar(o.mano)


func foto(nombre: String):
	if DisplayServer.get_name() == "headless":
		return
	if j.pausa:
		j.poner_pausa(false)
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/tn04_" + nombre + ".png")


func area(id: String) -> Area3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id") == id and a.visible:
			return a
	return null


func objeto(id: String) -> RigidBody3D:
	for b in o.lista:
		if b.get_meta("id") == id:
			return b
	return null


func id_blanco() -> String:
	return str(j.blanco.get_meta("id")) if j.blanco else "nada"


## Los estantes son anchos: se apunta al tramo que queda enfrente de donde se para Nico.
func frente_hueco(h: String, lugares: Dictionary) -> Vector3:
	var p: Vector3 = t.HUECOS[h].area
	if t.HUECOS[h].get("estante", false):
		p.x = lugares[h][0].x
	return p


## Cuánta tierra tiene pintada el piso en el centro de una mancha (alfa de la máscara).
func suciedad(m) -> float:
	var px: Vector2 = (Vector2(m.pos.x, m.pos.z) - m.piso.zona.position) * m.piso.px
	return m.piso.color.get_pixel(int(px.x), int(px.y)).a


func frotar_hasta(a: Area3D, segundos_de_uso: float):
	for i in int(segundos_de_uso / .1) + 1:
		t.frotar(a, .1)


func soltar_tecla(k: Key):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = false
	j._input(e)


func ayuda() -> String:
	j.pista()
	return j.hud.prompt.text


func aviso() -> String:
	return j.hud.texto.text


## Compara dos estados guardados; los números con un margen chico.
func igual(a, b) -> bool:
	if a is Dictionary and b is Dictionary:
		if a.size() != b.size():
			return false
		for k in a:
			if not b.has(k) or not igual(a[k], b[k]):
				return false
		return true
	if a is Array and b is Array:
		if a.size() != b.size():
			return false
		for i in a.size():
			if not igual(a[i], b[i]):
				return false
		return true
	if (a is float or a is int) and (b is float or b is int):
		return absf(float(a) - float(b)) < .0001
	return a == b


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	o = j.objetos
	t = j.tareas
	j.ui.instantaneo = true
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await segundos(2.2)

	# La lista es un papel en el mostrador.
	await mirar(Vector3(-1.0, .02, 3.4), t.LISTA)
	verificar(id_blanco() == "lista", "mirar la lista, vi " + id_blanco())
	tecla(KEY_E)
	verificar(j.lectura == "lista", "leer la lista")
	await foto("lista")
	verificar(
		"atrás del depósito" in j.hud.parrafo.text and "atrás del mostrador" in j.hud.parrafo.text,
		"la lista dice dónde están el contenedor y la pileta"
	)
	verificar(
		"Antes de que venga gente: basura y trapear. Después: reponer y tanques." in j.hud.parrafo.text,
		"la lista dice el orden: " + j.hud.parrafo.text
	)
	verificar(
		(
			j.hud.parrafo.text.count("[    ]") == 4
			and not "Playón" in j.hud.parrafo.text
			and not "Baño:" in j.hud.parrafo.text
		),
		"cuatro renglones, sin playón ni baño"
	)
	verificar(
		t.TAREAS.map(func(x): return x[0]) == ["basura", "trapear", "reponer", "tanques"] and t.MANCHAS.size() == 3,
		"lista de cuatro y tres manchas"
	)
	for m in t.MANCHAS:
		verificar(m.z < -1.5 and absf(m.x) < 1.0, "mancha en el frente, no en las góndolas: " + str(m))
	verificar("después:" in t._papel_lista.text, "el papel separa lo de después")
	tecla(KEY_E)
	verificar(j.lectura == "", "cerrar la lista")

	# Con la historia en curso a las 00:48, nada adelanta la venta ni el ticket de Mariana.
	var hist = j.historia
	var leidas_antes: Dictionary = j.leidas.duplicate()
	hist.activo = true
	hist.etapa = "turno"
	hist.calma = 999.0
	j.local.venta(false, false)
	j.usar(area("caja"))
	verificar("en cero" in aviso() and not "cuenta del taller" in aviso(), "la caja no anticipa la venta: " + aviso())
	verificar(j.local.ticket.collision_layer == 0, "sin vale impreso no hay área de ticket")
	await mirar(Vector3(-.16, .02, 3.45), j.local.ticket.global_position)
	verificar(j.blanco != j.local.ticket, "la mira no toma el ticket oculto")
	j.usar(j.local.ticket)
	verificar(j.lectura == "" and "Todavía no" in aviso(), "el ticket no se lee antes de imprimirlo")
	j.usar(area("surtidor2"))
	verificar(not "15,88" in aviso(), "el surtidor 2 no anticipa la carga: " + aviso())
	j.playa.carga(1.0)
	verificar(j.playa._importe.text.ends_with("30.00"), "importe de Mariana en pesos")
	verificar(j.playa._litros.text.ends_with("15.88"), "litros a $ 1,889")
	j.playa.carga(0.0)
	j.usar(area("cafe"))
	verificar("más de cinco horas" in aviso() or "casi" in aviso(), "el café cuenta las horas que faltan: " + aviso())
	j.usar(area("radio"))
	verificar(aviso().begins_with("AM 740"), "la radio dice AM 740: " + aviso())
	j.usar(area("radio"))
	var dial := false
	for n in j.local.find_children("*", "Label3D", true, false):
		if "740" in n.text:
			dial = true
	verificar(dial, "el dial impreso también dice 740")
	# Después de cobrar: vale con la hora de la impresión y la hora pedida recién desde el favor.
	hist.etapa = "favor"
	j.local.venta(true, false)
	verificar(j.local.ticket.collision_layer == 2, "el vale impreso se puede leer")
	j.usar(j.local.ticket)
	verificar(
		j.lectura == "ticket" and "01:21" in j.hud.parrafo.text and "03:30" in j.hud.parrafo.text,
		"vale de la historia: " + j.hud.parrafo.text
	)
	j.cerrar()
	j.usar(area("caja"))
	verificar("cuenta del taller" in aviso(), "la caja recuerda la venta ya hecha")
	hist.etapa = "tareas"
	j.usar(area("auto"))
	verificar(not Copy.t("mundo.auto.bxr_406_era") in aviso(), "el Renault no está de vuelta todavía: " + aviso())
	hist.etapa = "visita"
	j.usar(area("auto"))
	verificar(Copy.t("mundo.auto.bxr_406_era") in aviso(), "a las 03:17 el Renault sí volvió")
	hist.activo = false
	hist.etapa = "inicio"
	j.leidas = leidas_antes
	j.usar(j.local.ticket)
	verificar("01:17" in j.hud.parrafo.text and "03:30" in j.hud.parrafo.text, "la ronda libre conserva su ticket")
	j.cerrar()

	# Basura: sacar la bolsa del shop con E y tirarla al contenedor de atrás.
	await mirar(Vector3(2.62, .02, 3.75), j.mate.TACHO + Vector3.UP * .5)
	verificar(t.accion(null, j.blanco) == "Sacar la bolsa", "ofrecer sacar la bolsa, vi " + id_blanco())
	tecla(KEY_E)
	verificar(o.mano != null and str(o.mano.get_meta("id")).begins_with("bolsa_"), "bolsa en la mano")
	verificar(t.accion(null, j.blanco) == "Poner una bolsa nueva", "ofrecer bolsa nueva")
	await mirar(Vector3(10.9, .02, 5.75), t.CONTENEDOR + Vector3.UP * 1.22)
	verificar(t.accion(o.mano, j.blanco) == "Tirar la bolsa", "ofrecer tirar la bolsa, vi " + id_blanco())
	await foto("contenedor")
	tecla(KEY_E)
	verificar(o.mano == null and t.en_contenedor == 1, "bolsa al contenedor")
	await segundos(t.SUSTO_BASURA_DEMORA + .4)
	verificar(
		not t._asustado.has("basura") and t._basura_pendiente < 0.0, "el susto de la basura no sale en el primer viaje"
	)
	# La del baño se revolea arriba del contenedor: con la tapa cerrada queda encima y
	# cuenta cuando se abre.
	var tb: Area3D = area("tacho_bano")
	t.ejecutar(null, tb)
	var bolsa: RigidBody3D = o.mano
	verificar(t.accion(bolsa, tb) == "Poner una bolsa nueva", "con la bolsa vieja en la mano se ofrece la nueva")
	verificar(
		t.bloquea(bolsa, area("tacho_playon")) and "primero tirá" in t.indicio(bolsa, area("tacho_playon")),
		"otro tacho lleno no ofrece [E] con la bolsa en la mano"
	)
	t.ejecutar(null, area("contenedor"))
	if t._tapa_abierta:
		t.ejecutar(null, area("contenedor"))
	await segundos(.4)
	o.soltar(false)
	bolsa.global_position = t.CONTENEDOR + Vector3(0, 1.5, 0)
	bolsa.linear_velocity = Vector3.ZERO
	await segundos(.8)
	verificar(
		t.en_contenedor == 1 and bolsa.visible and bolsa.global_position.y > 1.0,
		"con la tapa cerrada la bolsa queda arriba (%d)" % t.en_contenedor
	)
	await mirar(Vector3(10.9, .02, 5.75), t.CONTENEDOR + Vector3.UP * 1.22)
	verificar(
		ayuda().begins_with("[E]  Abrir la tapa") or j.blanco == bolsa, "la tapa cerrada se ofrece abrir: " + ayuda()
	)
	t.ejecutar(null, area("contenedor"))
	await cuadros(3)
	verificar(t.en_contenedor == 2, "al abrir la tapa la bolsa cae adentro (%d)" % t.en_contenedor)
	# Desde el segundo viaje: no encima del ruido de la bolsa, un rato después y con Nico cerca.
	verificar(not t._asustado.has("basura") and t._basura_pendiente > 0.0, "el susto espera que pase el ruido")
	await segundos(t.SUSTO_BASURA_DEMORA + .4)
	verificar(t._asustado.has("basura"), "el susto de la basura sale en el segundo viaje")
	if not t._tapa_abierta:
		t.ejecutar(null, area("contenedor"))
		await segundos(.4)
	# Una bolsa soltada arriba de un tacho queda encima, al alcance, y una caída del mapa vuelve.
	t.ejecutar(null, area("tacho_playon"))
	var suelta: RigidBody3D = o.mano
	o.soltar(false)
	suelta.global_position = t.TACHO_BANO + Vector3.UP * .9
	await segundos(1.0)
	verificar(suelta.global_position.y > .5, "la bolsa no se mete adentro del tacho (%.2f)" % suelta.global_position.y)
	suelta.global_position = Vector3(0, -3, 0)
	suelta.linear_velocity = Vector3.DOWN * 4
	await cuadros(3)
	verificar(
		suelta.global_position.y > .3 and suelta.global_position.distance_to(t.TACHO_PLAYON) < 1.2,
		"la bolsa caída del mapa vuelve a su tacho"
	)
	# Revoleada al techo del shop queda dormida donde ninguna mira llega: también vuelve a su tacho.
	suelta.global_position = Vector3(1.9, 3.75, -.77)
	suelta.linear_velocity = Vector3.ZERO
	await segundos(3.0)
	verificar(
		suelta.global_position.y < 3.3 and suelta.global_position.distance_to(t.TACHO_PLAYON) < 1.2,
		"la bolsa del techo del shop vuelve a su tacho (%s)" % str(suelta.global_position)
	)
	o.agarrar(suelta)
	t.ejecutar(o.mano, area("contenedor"))
	for id in ["tacho", "tacho_bano", "tacho_playon"]:
		var a: Area3D = area(id)
		if id == "tacho":
			for x in get_nodes_in_group("interactivos"):
				if x.get_meta("id") == "tacho":
					a = x
		t.ejecutar(null, a)
	verificar(t.hecho.basura, "basura completa: " + t.avance("basura"))
	# Bug: con la bolsa nueva puesta la ayuda ofrecía [E] y la E no hacía nada, o repetía lo de la bolsa vieja.
	var tacho_shop: Area3D
	for x in get_nodes_in_group("interactivos"):
		if x.get_meta("id") == "tacho":
			tacho_shop = x
	await mirar(Vector3(2.62, .02, 3.75), j.mate.TACHO + Vector3.UP * .5)
	verificar(
		id_blanco() == "tacho" and ayuda() == "Tacho de basura", "el tacho con bolsa nueva no ofrece [E]: " + ayuda()
	)
	j.hud.aviso("-", 1.0)
	tecla(KEY_E)
	verificar(aviso() == "-", "E en el tacho con bolsa nueva no habla de la yerba de Sergio: " + aviso())
	await mirar(t.TACHO_PLAYON + Vector3(0, .02, 1.0), t.TACHO_PLAYON + Vector3.UP * .5)
	verificar(
		id_blanco() == "tacho_playon" and ayuda() == "Tacho de basura", "el del playón tampoco ofrece [E]: " + ayuda()
	)
	# Bug: con una bolsa en la mano, un tacho con bolsa nueva pedía «primero tirá esta bolsa».
	verificar(
		t.indicio(t.tachos.tacho.bolsa, area("tacho_playon")) == "", "un tacho con bolsa nueva no pide tirar la bolsa"
	)
	# Bug: sin bolsa en el tacho del shop se podía vaciar el mate adentro.
	t.tachos.tacho.estado = "vacio"
	verificar(j.mate.accion(j.mate.mate, tacho_shop) == "", "sin bolsa el tacho no ofrece vaciar la yerba")
	verificar("primero poné una bolsa" in t.indicio(j.mate.mate, tacho_shop), "sin bolsa pide ponerla primero")
	var con_yerba: bool = j.mate.cargado
	j.mate.ejecutar(j.mate.mate, tacho_shop)
	verificar(j.mate.cargado == con_yerba, "sin bolsa no se vacía el mate en el tacho")
	t.tachos.tacho.estado = "nuevo"
	verificar(
		not t.obligatorias("turno") and not t.obligatorias() and t.faltan("turno") == ["trapear"],
		"sin trapear falta lo de antes de que venga gente"
	)
	# Los avisos de la lista nombran solo lo que falta.
	var hl = j.historia
	verificar(
		hl.objetivo("turno") == Copy.t("objetivo.turno.trapear"),
		"el aviso del turno pide solo el piso: " + hl.objetivo("turno")
	)
	var etapa_antes: String = hl.etapa
	hl.etapa = "turno"
	verificar(
		hl.recordatorio().begins_with(Copy.t("telefono.recordatorio.antes_gente.trapear")),
		"Sergio recuerda solo el piso: " + hl.recordatorio()
	)
	hl.etapa = etapa_antes

	# Piso: con el trapeador seco y el balde vacío, la ayuda dice el próximo paso y no ofrece [E].
	var trapo := objeto("trapeador")
	o.agarrar(trapo)
	await mirar(t.manchas[0].global_position + Vector3(0, 0, 1.3), t.manchas[0].global_position)
	verificar(j.blanco == t.manchas[0], "mirar la mancha con el trapeador")
	verificar(ayuda() == "Balde vacío: llenalo en la pileta de atrás del mostrador", "balde vacío: " + ayuda())
	tecla(KEY_E)
	verificar(o.mano == trapo, "E sobre la mancha no suelta el trapeador")
	await cuadros(12)
	var en_camara: Vector3 = j.nico.cam.global_transform.affine_inverse() * trapo.global_position
	verificar(en_camara.x > .08, "el trapeador va corrido a la derecha (%.2f)" % en_camara.x)
	o.soltar()
	# Sin nada en la mano, la mancha explica con qué se limpia.
	await mirar(t.manchas[0].global_position + Vector3(0, 0, 1.3), t.manchas[0].global_position)
	verificar(
		not ayuda().begins_with("[E]") and "trapeador" in ayuda(), "la mancha sin herramienta no ofrece [E]: " + ayuda()
	)
	# Piso: llenar el balde, mojar el trapeador y trapear con el clic sostenido.
	var balde := objeto("balde")
	o.agarrar(balde)
	await cuadros(2)
	var trapeador := objeto("trapeador")
	verificar(t.accion(balde, area("pileta")) == "Llenar el balde", "ofrecer llenar el balde")
	t.ejecutar(balde, area("pileta"))
	verificar(t.balde_agua, "balde lleno")
	o.soltar()
	balde.global_position = Vector3(-.5, .2, -1.6)
	o.agarrar(trapeador)
	await cuadros(10)
	verificar(t.clic(o.mano).begins_with("Trapear"), "el trapeador se usa con clic")
	verificar(trapeador.collision_mask == 0, "el trapeador no choca en la mano")
	var mancha: Area3D = t.manchas[0]
	var barro = mancha.get_meta("vis")
	verificar(
		barro.piso != null and barro.nodo == null and suciedad(barro) > .4,
		"el barro está pintado en el piso del shop, no es un plano encima"
	)
	await mirar(mancha.global_position + Vector3(0, 0, 1.3), mancha.global_position)
	verificar(not t.frotar(j.blanco, .1), "seco no limpia")
	verificar(ayuda() == "Seco: mojalo en el balde", "seco con agua en el balde: " + ayuda())
	verificar(t.accion(trapeador, balde) == "Mojar el trapeador", "ofrecer mojar")
	t.ejecutar(trapeador, balde)
	verificar(t.humedo == 3, "trapeador mojado")
	await mirar(mancha.global_position + Vector3(0, 0, 1.3), mancha.global_position)
	verificar(j.blanco == mancha, "mirar la mancha, vi " + id_blanco())
	verificar(ayuda() == "Mantené clic para trapear  ·  quedan 3 manchas", "una sola instrucción: " + ayuda())
	await foto("herramienta")
	boton(MOUSE_BUTTON_LEFT, true)
	verificar(t.frotando, "clic sostenido")
	await cuadros(14)
	var avance: float = mancha.get_meta("p")
	verificar(avance > 0 and avance < 1, "avance parcial al mantener clic")
	verificar(
		(
			absf(barro.fuerza - t._resto_barro(avance)) < .01
			and barro.fuerza < 1.0
			and suciedad(barro) < barro.fuerza + .05
		),
		"el trapeador borra la tierra del piso de a poco (%.2f)" % suciedad(barro)
	)
	tecla(KEY_TAB)
	boton(MOUSE_BUTTON_LEFT, false)
	await cuadros(5)
	tecla(KEY_TAB)
	await cuadros(5)
	verificar(not t.frotando and mancha.get_meta("p") == avance, "Tab corta el frote aunque se suelte el clic leyendo")
	boton(MOUSE_BUTTON_LEFT, true)
	tecla(KEY_ESCAPE)
	boton(MOUSE_BUTTON_LEFT, false)
	tecla(KEY_ESCAPE)
	await cuadros(5)
	verificar(not t.frotando and mancha.get_meta("p") == avance, "la pausa corta el frote")
	boton(MOUSE_BUTTON_LEFT, true)
	await cuadros(5)
	await foto("trapear")
	await segundos(2.2)
	boton(MOUSE_BUTTON_LEFT, false)
	verificar(not mancha.visible, "mancha limpia con el clic (%.2f)" % float(mancha.get_meta("p")))
	verificar(suciedad(barro) < .01, "el piso quedó limpio donde estaba el barro (%.2f)" % suciedad(barro))
	verificar(o.mano == trapeador, "el clic no revolea la herramienta")
	for m in t.manchas:
		if m.visible:
			if t.humedo <= 0:
				t.ejecutar(trapeador, balde)
			frotar_hasta(m, 1.7)
	verificar(t.hecho.trapear, "piso completo: " + t.avance("trapear"))
	verificar(
		t.obligatorias("turno") and not t.obligatorias() and t.faltan() == ["reponer", "tanques"],
		"basura y piso: Mariana puede llegar, el cierre no"
	)
	verificar(j.historia.objetivo("turno") == "", "con basura y piso el aviso del turno calla")
	verificar(j.historia.objetivo("tareas") == Copy.t("objetivo.tareas"), "después de Rubén faltan reponer y tanques")
	o.soltar()

	# Reposición: tres lugares por hueco con la caja que corresponde.
	var lugares := {
		"hueco_alfajores": [Vector3(-2.146, .02, -.78), "caja_alfajores"],
		"hueco_galletitas": [Vector3(-2.146, .02, -.2), "caja_galletitas"],
		"hueco_gaseosas": [Vector3(-2.774, .02, -1.95), "caja_gaseosas"]
	}
	# Con la caja equivocada el hueco dice qué va y E no hace nada.
	o.agarrar(t.cajas["caja_gaseosas"])
	await mirar(lugares.hueco_alfajores[0], frente_hueco("hueco_alfajores", lugares))
	verificar("Acá van alfajores" in ayuda() and not "[E]" in ayuda(), "caja equivocada: " + ayuda())
	tecla(KEY_E)
	soltar_tecla(KEY_E)
	verificar(
		t.huecos.hueco_alfajores.filas == 0 and o.mano == t.cajas.caja_gaseosas,
		"la caja equivocada no repone ni se suelta"
	)
	o.soltar()
	for h in lugares:
		o.agarrar(t.cajas[lugares[h][1]])
		await mirar(lugares[h][0], frente_hueco(h, lugares))
		verificar(id_blanco() == h, "mirar " + h + ", vi " + id_blanco())
		verificar(t.accion(o.mano, j.blanco) == "Reponer", "ofrecer reponer " + h)
		match h:
			"hueco_alfajores":
				# Un toque pone el primero; mantener E sigue de a uno.
				tecla(KEY_E)
				verificar(t.huecos[h].filas == 1, "el primero sale con E")
				await segundos(.2)
				verificar(t.huecos[h].filas == 1, "no repone de golpe")
				await segundos(.75)
				verificar(t.huecos[h].filas >= 3, "mantener E sigue reponiendo (%d)" % t.huecos[h].filas)
				await segundos(.35 * t.cupos(h) + .3)
				verificar(t.huecos[h].filas == t.cupos(h), "mantener E completa el estante (%d)" % t.huecos[h].filas)
				soltar_tecla(KEY_E)
				await foto("reponer")
			"hueco_galletitas":
				# Irse con E apretada corta, igual que abrir la lista o pausar.
				tecla(KEY_E)
				await mirar(lugares[h][0], lugares[h][0] + Vector3(0, 1.0, 3.0))
				await segundos(.5)
				verificar(t.huecos[h].filas == 1, "irse con E apretada no sigue reponiendo (%d)" % t.huecos[h].filas)
				soltar_tecla(KEY_E)
				await mirar(lugares[h][0], frente_hueco(h, lugares))
				tecla(KEY_E)
				tecla(KEY_TAB)
				await segundos(.5)
				verificar(t.huecos[h].filas == 2, "la lista corta la reposición (%d)" % t.huecos[h].filas)
				tecla(KEY_TAB)
				soltar_tecla(KEY_E)
				await mirar(lugares[h][0], frente_hueco(h, lugares))
				tecla(KEY_E)
				j.poner_pausa(true)
				verificar(
					(
						"Mantené el clic"
						in str(j.hud.menu.get_children().map(func(n): return n.text if n is Label else ""))
					),
					"la pausa explica el clic sostenido"
				)
				if DisplayServer.get_name() != "headless":
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png("/tmp/tn04_pausa.png")
				await segundos(.5)
				j.poner_pausa(false)
				await segundos(.5)
				verificar(
					t.huecos[h].filas == 3 and t._reponiendo == "",
					"la pausa corta la reposición (%d)" % t.huecos[h].filas
				)
				soltar_tecla(KEY_E)
				while t.huecos[h].filas < t.cupos(h) and id_blanco() == h:
					tecla(KEY_E)
					soltar_tecla(KEY_E)
			_:
				for k in 3:
					tecla(KEY_E)
					soltar_tecla(KEY_E)
		verificar(t.huecos[h].filas == t.cupos(h), "lleno " + h)
		verificar(
			t.huecos[h].area.collision_layer == 0 and o.mano.get_meta("prompt") == "Agarrar  caja vacía",
			"hueco lleno sin área y caja vacía " + h
		)
		o.soltar()
	verificar(
		t.accion(t.cajas["caja_alfajores"], area("hueco_galletitas")) == "", "no se repone con la caja equivocada"
	)
	verificar(t.hecho.reponer, "reposición completa")
	verificar(
		j.historia.objetivo("tareas") == Copy.t("objetivo.tareas.tanques"),
		"con la reposición hecha el aviso pide solo los tanques"
	)
	var etapa_r: String = j.historia.etapa
	j.historia.etapa = "tareas"
	verificar(
		j.historia.recordatorio().begins_with(Copy.t("telefono.recordatorio.antes_cerrar.tanques")),
		"Sergio recuerda solo los tanques: " + j.historia.recordatorio()
	)
	verificar(
		(
			not Copy.t("objetivo.tareas.reponer") in j.historia.recordatorio()
			and not "reponer" in j.historia.recordatorio()
		),
		"Sergio ya no nombra la reposición: " + j.historia.recordatorio()
	)
	j.historia.etapa = etapa_r
	verificar(
		j.historia.aviso_atraso(165) == Copy.t("tareas.atraso.0245.aviso.tanques"),
		"a las tres menos cuarto Nico nombra solo los tanques: " + j.historia.aviso_atraso(165)
	)

	# Playón y baño: decorado. Ni papeles, ni toalleros, ni portarrollo, ni jabonera ofrecen nada.
	for id in ["papel_suelo", "toallero1", "toallero2", "portarrollo", "jabonera"]:
		verificar(area(id) == null, "sin área de tarea: " + id)
	verificar(
		t.papeles.size() == 6 and t.papeles.all(func(p): return not p is CollisionObject3D),
		"los papeles del playón son decorado"
	)
	var escoba := objeto("escoba")
	o.agarrar(escoba)
	await cuadros(3)
	verificar(
		t.clic(escoba) == "" and escoba.has_meta("pose"), "la escoba se lleva como herramienta pero no barre nada"
	)
	o.soltar()
	await cuadros(3)
	o.agarrar(objeto("rejilla"))
	await mirar(Vector3(9.55, .02, -2.35), Vector3(9.55, 1.55, -1.2))
	verificar(id_blanco() == "espejo", "mirar el espejo, vi " + id_blanco())
	verificar(
		t.clic(o.mano) == "" and not "[E]" in ayuda() and t.bloquea(o.mano, j.blanco),
		"el espejo no se limpia: " + ayuda()
	)
	verificar(not t._espejo.visible, "antes de las 03:12 el espejo está limpio")
	await foto("espejo")
	o.soltar()
	await mirar(Vector3(9.55, .02, -2.35), Vector3(9.55, 1.55, -1.2))
	# Con las manos libres el espejo se usa: Nico se mira (utilería de la 0.9).
	verificar(
		ayuda() == "[E]  " + Copy.t("tareas.prompt.mirarse_espejo"), "sin nada en la mano Nico se mira: " + ayuda()
	)

	# Bug: sin nada medido la planilla ofrecía [E] y la E no hacía nada.
	await mirar(Vector3(6.2, .02, 3.0), t.PLANILLA)
	verificar(
		id_blanco() == "planilla" and not ayuda().begins_with("[E]") and "varilla" in ayuda(),
		"sin medir, la planilla manda a la varilla sin [E]: " + ayuda()
	)
	# Tanques: medir con la varilla y anotarlo en la planilla del depósito.
	var varilla := objeto("varilla")
	o.agarrar(varilla)
	await mirar(Vector3(6.3, .02, -5.2), t.BOCAS.boca_super)
	verificar(t.accion(o.mano, j.blanco) == "Medir el tanque", "ofrecer medir, vi " + id_blanco())
	tecla(KEY_E)
	await segundos(.2)
	verificar(t.medidas.has("boca_super") and o.mano == varilla, "medir súper y recuperar la varilla")
	# Midiendo de verdad (sin acelerar): la varilla no se puede agarrar y, si en el medio
	# se agarró otra cosa, queda al lado de la boca.
	j.ui.instantaneo = false
	await mirar(Vector3(7.25, .02, -5.2), t.BOCAS.boca_gasoil)
	tecla(KEY_E)
	verificar(
		t._medicion != null and varilla.collision_layer == 0 and o.mano == null,
		"midiendo, la varilla no está al alcance"
	)
	verificar(
		t.accion(null, j.blanco) == "" and t.indicio(null, j.blanco) == "Midiendo…", "la boca avisa que está midiendo"
	)
	var cono := objeto("piedra0")
	o.agarrar(cono)
	await segundos(2.0)
	verificar(
		t.medidas.size() == 2 and o.mano == cono and varilla.visible and varilla.collision_layer == o.CAPA,
		"la varilla vuelve sin quitar lo que tengo en la mano"
	)
	o.soltar()
	j.ui.instantaneo = true
	await mirar(Vector3(6.2, .02, 3.0), t.PLANILLA)
	verificar(t.accion(null, j.blanco) == "Anotar en la planilla", "ofrecer anotar, vi " + id_blanco())
	tecla(KEY_E)
	verificar(j.ui.modo == "dialogo", "abrir la planilla")
	j.ui.aceptada.emit(0)
	verificar(t.anotadas.is_empty(), "un número equivocado no se anota")
	t._anotar()
	j.ui.aceptada.emit(1)
	await process_frame
	verificar(t.anotadas.has("boca_super") and j.ui.modo == "dialogo", "anotar súper y seguir con gasoil")
	j.ui.aceptada.emit(2)
	await segundos(.5)
	verificar(t.hecho.tanques, "tanques completos: " + t.avance("tanques"))
	await mirar(Vector3(6.2, .02, 3.0), t.PLANILLA)
	verificar(ayuda() == "Planilla de tanques", "con todo anotado la planilla no ofrece [E]: " + ayuda())
	verificar(t.obligatorias() and t.cuantas() == 4, "obligatorias hechas")
	verificar(
		j.historia.objetivo("tareas") == Copy.t("objetivo.tareas.listo"),
		"con la lista entera el aviso no manda a revisar nada: " + j.historia.objetivo("tareas")
	)
	var hc = j.historia
	var et_c: String = hc.etapa
	var cli_c: String = hc.cliente
	hc.etapa = "tareas"
	for falta in ["Faltaba", "reponer", "tanques"]:
		verificar(not falta in hc.objetivo("tareas"), "con la lista entera el aviso no dice que falta " + falta)
	verificar(
		hc.recordatorio() == Copy.t("telefono.recordatorio.listo"),
		"con la lista entera Sergio no pide nada: " + hc.recordatorio()
	)
	hc.cliente = "cobrar"
	verificar(hc.objetivo("tareas") == "", "con la lista entera y el camionero en la ventanilla el aviso calla")
	hc.cliente = cli_c
	hc.etapa = et_c
	verificar("x  Tanques" in t._papel_lista.text, "la lista se tacha")

	# Guardar y retomar: avance parcial, sin sustos, avisos, tildes nuevos ni reloj.
	var hechas := 0
	t.hecha.connect(func(_id): hechas += 1)
	t.reiniciar()
	o.reiniciar()
	t.resolver("reponer")
	t.ejecutar(null, area("tacho_bano"))
	t.ejecutar(o.mano, area("contenedor"))
	t.ejecutar(null, area("tacho_playon"))
	o.soltar(false)
	t.balde_agua = true
	t.humedo = 2
	t.manchas[1].set_meta("p", .4)
	t._limpiar(t.manchas[2])
	t.medidas["boca_super"] = true
	t._reponer("hueco_alfajores")  # ya lleno: no hace nada
	var guardado: Dictionary = t.estado()
	var archivo := ConfigFile.new()
	archivo.set_value("noche", "tareas", guardado)
	verificar(archivo.save("user://prueba_tareas.cfg") == OK, "guardar el estado en ConfigFile")
	var leido := ConfigFile.new()
	leido.load("user://prueba_tareas.cfg")
	var recuperado: Dictionary = leido.get_value("noche", "tareas", {})
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://prueba_tareas.cfg"))
	# Para ver que no dispara sustos, se restaura como si ninguno hubiera pasado.
	recuperado["asustado"] = []
	t.reiniciar()
	o.reiniciar()
	verificar(t.cuantas() == 0 and t.manchas[2].visible, "reiniciar antes de restaurar")
	var reloj_antes: String = j.hud.reloj.text
	var minutos_antes: float = j.historia.reloj
	var aviso_antes: String = aviso()
	hechas = 0
	t.restaurar(recuperado)
	recuperado["asustado"] = guardado["asustado"]
	var vuelto: Dictionary = t.estado()
	vuelto["asustado"] = guardado["asustado"]
	verificar(igual(guardado, vuelto), "restaurar deja el mismo estado\n" + str(guardado) + "\n" + str(vuelto))
	verificar(
		(
			t._asustado.is_empty()
			and hechas == 0
			and aviso() == aviso_antes
			and j.hud.reloj.text == reloj_antes
			and j.historia.reloj == minutos_antes
		),
		"restaurar no dispara sustos, avisos, tildes ni reloj"
	)
	verificar(
		(
			t.hecho.reponer
			and not t.hecho.basura
			and t.huecos.hueco_gaseosas.filas == 3
			and t.cajas.caja_gaseosas.get_meta("nombre") == "caja vacía"
		),
		"góndolas y caja vacía restauradas"
	)
	verificar(
		(
			not t.tachos.tacho_bano.bolsa.visible
			and t.tachos.tacho_playon.bolsa.visible
			and t.tachos.tacho.estado == "lleno"
			and t.en_contenedor == 1
		),
		"bolsas restauradas"
	)
	verificar(
		(
			not t.manchas[2].visible
			and absf(t.manchas[1].get_meta("vis").fuerza - t._resto_barro(.4)) < .01
			and t.humedo == 1
			and t._agua_balde.visible
		),
		"piso y balde restaurados"
	)
	verificar(t.medidas.has("boca_super"), "varilla restaurada")
	await cuadros(30)
	verificar(t._asustado.is_empty() and t.en_contenedor == 1, "después de restaurar no pasa nada solo")
	# Un guardado viejo, sin tareas, deja la lista como al empezar.
	t.restaurar({})
	verificar(t.cuantas() == 0 and t.huecos.hueco_gaseosas.filas == 0 and objeto("toallas0").visible, "guardado viejo")
	# Un guardado de la 0.8.1: playón, baño, toallas gastadas y seis manchas. No rompe y lo que ya no está se ignora.
	var viejo := {
		"hecho": {"basura": true, "trapear": false, "reponer": false, "playon": true, "bano": true, "tanques": false},
		"sustos": {"basura": 1, "trapear": 0, "reponer": 1, "playon": 0, "bano": 1, "tanques": 1},
		"asustado": ["playon", "bano", "basura"],
		"tachos": {"tacho": "nuevo", "tacho_bano": "nuevo", "tacho_playon": "nuevo"},
		"tiradas": {"tacho": true, "tacho_bano": true, "tacho_playon": true},
		"en_contenedor": 3,
		"tapa": false,
		"manchas": [1.0, .5, 0.0, 1.0, 1.0, 0.0],
		"balde_agua": true,
		"humedo": 1,
		"huecos": {"hueco_alfajores": 15, "hueco_galletitas": 0, "hueco_gaseosas": 0},
		"papeles": [1.0, 1.0, 1.0, 1.0, 1.0, 1.0],
		"toalleros": {"toallero1": true, "toallero2": true},
		"bano": {"rollo": true, "jabon": true, "espejo": 1.0},
		"medidas": ["boca_super"],
		"anotadas": [],
		"gastados": ["toallas0", "toallas1", "rollo_bano"],
		"camioneta": true,
		"madrugada": false
	}
	t.restaurar(viejo)
	verificar(
		t.hecho.size() == 4 and t.sustos.size() == 4 and not t._asustado.has("playon") and t._asustado.has("basura"),
		"guardado viejo: la lista queda de cuatro"
	)
	verificar(
		(
			t.hecho.basura
			and not t.hecho.trapear
			and not t.manchas[0].visible
			and t.manchas[1].visible
			and t.manchas[2].visible
		),
		"guardado viejo: las primeras tres manchas"
	)
	verificar(
		objeto("toallas0").visible and objeto("rollo_bano").visible and not t._espejo.visible,
		"guardado viejo: toallas, rollo y espejo como decorado"
	)
	verificar(
		not t.estado().has("papeles") and not t.estado().has("bano") and not t.estado().has("gastados"),
		"el estado nuevo no guarda playón ni baño"
	)
	t.reiniciar()
	# Todo hecho y ya de madrugada: se restaura igual y las huellas no se duplican.
	for id in t.hecho:
		t.resolver(id)
	t.de_madrugada()
	var completo: Dictionary = t.estado()
	var huellas: int = t._rastro.size()
	t.reiniciar()
	t.restaurar(completo)
	t.de_madrugada()
	verificar(
		t.cuantas() == 4 and igual(completo, t.estado()) and t._rastro.size() == huellas and t._espejo.visible,
		"restaurar todo hecho y de madrugada\n" + str(completo) + "\n" + str(t.estado())
	)

	# A las 03:12 aparecen las pistas. Reiniciar vuelve todo atrás.
	t.de_madrugada()
	verificar(
		(
			t.camioneta.visible
			and t._rastro.size() > 20
			and t._espejo.visible
			and t._espejo.material_override.albedo_texture == t._vaho
		),
		"pistas de madrugada"
	)
	verificar(
		(
			t._espejo_area.get_meta("prompt") == "Espejo empañado"
			and t.accion(null, t._espejo_area) == Copy.t("tareas.prompt.mirar_espejo_empanado")
		),
		"el espejo empañado se mira a las 03:12"
	)
	verificar(
		t._rastro.all(func(m): return m.piso != null and m.nodo == null),
		"las pisadas de las 03:12 quedan pintadas en el piso"
	)
	verificar(suciedad(t._rastro[t._rastro.size() - 1]) > .2, "se ven las pisadas en el piso del playón")
	await mirar(Vector3(7.6, .02, -5.2), Vector3(9.4, 0, -.8))
	await foto("huellas")
	t.reiniciar()
	await cuadros(2)
	verificar(
		(
			not t.hecho.basura and t.manchas[0].visible and t.en_contenedor == 0 and not t.camioneta.visible
			or t.camioneta.visible
		),
		"reiniciar tareas"
	)
	verificar(
		t.huecos.hueco_gaseosas.filas == 0 and t._huellas == null and t._rastro.is_empty(), "reiniciar huecos y huellas"
	)
	verificar(not t._espejo.visible and t._espejo_area.get_meta("prompt") == "Espejo", "reiniciar limpia el espejo")

	print("TAREAS | fallos ", fallos)
	await j.apagar_audio_de_prueba()
	await segundos(.2)
	quit(0 if fallos == 0 else 1)
