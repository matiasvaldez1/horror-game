extends SceneTree
## Lista del turno completa con la escena real: basura, piso, reposición y tanques.
## El playón y el baño son decorado: sin prompts de tarea ni cuenta.
## Con ventana guarda /tmp/tn04_<nombre>.png.
const Copy = preload("res://copy.gd")
const DiasDev = preload("res://medicion/dias_dev.gd")
const Tramos = preload("res://tramos.gd")
var fallos := 0
## Lo que avisa la señal `hecha` de las dos listas del guion.
var avisadas: Array = []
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
		p.x = lugares[h].x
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


## El área con ese id que está puesta (la primera con colisión).
func zona(id: String) -> Area3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == id and a.is_inside_tree() and a.collision_layer != 0:
			return a
	return null


## Para a Nico en `desde`, mira el área `id` y aprieta la tecla de usar. Falla si la mirada no le llega.
func usar_desde(desde: Vector3, id: String, que: String):
	var a := zona(id)
	verificar(a != null, que + ": no está la zona " + id)
	if a == null:
		return
	var centro: Vector3 = a.global_position
	if a.get_child_count() > 0 and a.get_child(0) is CollisionShape3D:
		centro = a.get_child(0).global_position
	await mirar(desde, centro)
	verificar(j.blanco == a, "%s: desde %s se llega a «%s» y vi %s" % [que, desde, id, id_blanco()])
	if j.blanco == a:
		tecla(KEY_E)


## «Ahora no»: la lista de la tormenta del martes y la de cierre, hechas con las manos. La de cierre, en
## los cinco días del esqueleto, con el renglón que suma el jueves y el que suma el viernes.
func listas_del_guion():
	var e = j.edificio
	var u = j.utileria
	t.reiniciar()
	o.reiniciar()
	t.hecha.connect(func(id: String): avisadas.append(id))
	await cuadros(3)
	# 1. El papel de cierre está junto a la caja y se lee; cerrado, lo que se haga no tilda.
	await mirar(Vector3(-1.1, .02, 3.45), t.LISTA_CIERRE)
	verificar(id_blanco() == "lista_cierre", "mirar la lista de cierre, vi " + id_blanco())
	verificar(Copy.t("tareas.accion.leer_lista_cierre") in ayuda(), "ofrece leerla: " + ayuda())
	tecla(KEY_E)
	verificar(j.lectura == "lista_cierre", "leer la lista de cierre")
	for id in t.CIERRE:
		verificar(t._renglon(id, false) in j.hud.parrafo.text, "la hoja de cierre nombra " + id)
	j.cerrar()
	verificar(t._papel_cierre.text.count("□") == 5 and not "x  " in t._papel_cierre.text, "cinco renglones sin tildar")
	u.luz("shop", false)
	verificar(not e.tubos_shop[0].foco.visible, "la tecla del salón apaga los tubos")
	verificar(not t.cierre.tubos and avisadas.is_empty(), "con el cierre sin abrir, apagar los tubos no tilda nada")
	u.luz("shop", true)
	verificar(e.tubos_shop[0].foco.visible, "y los vuelve a prender")
	# 2. La lista de la tormenta: el papel de Sergio cambia, la lona se suelta y el baño gotea.
	verificar(
		e.lona.atada.visible and not e.gotera.hilo.visible and zona("gotera") == null,
		"sin tormenta: lona atada y sin gotera"
	)
	t.abrir_tormenta()
	verificar(
		t.en_tormenta and e.lona.suelta.visible and e.gotera.hilo.visible, "la tormenta suelta la lona y abre la gotera"
	)
	for id in t.TORMENTA:
		verificar(t._renglon(id, true) in t._papel_lista.text, "el papel de Sergio pide " + id)
	verificar(not Copy.t("lista.corto.basura") in t._papel_lista.text, "y ya no la basura")
	await mirar(Vector3(-1.0, .02, 3.4), t.LISTA)
	tecla(KEY_E)
	verificar(
		j.lectura == "lista" and Copy.t("lista.tormenta.balde") in j.hud.parrafo.text, "la hoja de la tormenta se lee"
	)
	j.cerrar()
	# El cartel caballete, de la vereda para adentro.
	verificar(not e.caballete_adentro(), "el cartel arranca en la vereda")
	await usar_desde(Vector3(e.CABALLETE.x, .02, e.CABALLETE.z - 1.25), "caballete", "entrar el cartel")
	verificar(e.caballete_adentro() and t.tormenta.cartel, "el cartel queda adentro y se tilda")
	verificar(avisadas == ["tormenta_cartel"], "avisa el renglón: %s" % [avisadas])
	# El balde bajo la gotera del baño: sin balde, Nico dice dónde está.
	j.hud.aviso("")
	await usar_desde(Vector3(11.26, .02, -2.15), "gotera", "mirar la gotera")
	verificar(aviso() == Copy.t("lista.tormenta.gotera_sin_balde"), "sin balde: " + aviso())
	var balde := objeto("balde")
	o.agarrar(balde)
	await mirar(Vector3(11.26, .02, -2.15), e.GOTERA + Vector3.UP * .2)
	verificar(id_blanco() == "gotera", "con el balde en la mano miro la gotera, vi " + id_blanco())
	verificar(Copy.t("lista.tormenta.balde_dejar") in ayuda(), "ofrece dejar el balde: " + ayuda())
	tecla(KEY_E)
	await cuadros(4)
	verificar(o.mano == null and t.tormenta.balde, "el balde queda puesto y se tilda")
	verificar(balde.global_position.distance_to(e.GOTERA) < .3, "debajo de la gotera: %s" % balde.global_position)
	verificar(zona("gotera") == null and e.gotera.hilo.visible, "sigue goteando, adentro del balde")
	# La lona de la leña, atrás del depósito.
	await usar_desde(Vector3(e.LENA.x, .02, e.LENA.z + 1.7), "lona", "atar la lona")
	verificar(e.lona.atada.visible and t.tormenta.lona, "la lona queda atada y se tilda")
	verificar(t.tormenta_lista() and avisadas.has("tormenta"), "la lista de la tormenta se completa: %s" % [avisadas])
	verificar(aviso() == Copy.t("lista.tormenta.completa"), "y Nico lo dice: " + aviso())
	verificar(t._papel_lista.text.count("x  ") == 3, "tres tildes en el papel")
	# Guardar y retomar con la tormenta hecha.
	var foto_tormenta: Dictionary = t.estado()
	t.reiniciar()
	verificar(
		not t.en_tormenta and not e.caballete_adentro() and not t.tormenta.balde, "reiniciar deja todo como al empezar"
	)
	t.restaurar(foto_tormenta)
	verificar(
		t.en_tormenta and t.tormenta_lista() and e.caballete_adentro() and e.lona.atada.visible,
		"restaurar trae la tormenta hecha"
	)
	verificar(objeto("balde").global_position.distance_to(e.GOTERA) < .3, "con el balde en su lugar")
	verificar(igual(t.estado(), foto_tormenta), "y el mismo estado guardado")
	# El empujón: Sergio lo hace él (resolver) y queda igual que hecho a mano.
	t.reiniciar()
	o.reiniciar()
	t.abrir_tormenta()
	for id in t.TORMENTA:
		t.resolver(id)
	verificar(t.tormenta_lista() and e.caballete_adentro() and e.lona.atada.visible, "resolver deja la tormenta hecha")
	# 3. La lista de cierre en los cinco días del esqueleto.
	t.reiniciar()
	o.reiniciar()
	await j.desvio.empezar(false, true)
	j.desvio.seguir()
	for dia in 5:
		var tramo: String = Tramos.ultimo(dia) if dia < 4 else Tramos.primero(dia)
		o.reiniciar()
		j.mate.reiniciar()
		t.reiniciar()
		DiasDev.iniciar(j, DiasDev.fila(tramo))
		if j.lectura != "":
			j.cerrar()
		for n in 6:
			if j.ui.modo == "dialogo":
				j.ui.aceptada.emit(0)
		if j.ui.modo == "corte":
			j.desvio.seguir()
		await cuadros(3)
		var hoy: String = Tramos.DIAS[dia]
		verificar(j.desvio.dia == dia and j.ui.modo == "", "el %s deja a Nico con el control" % hoy)
		avisadas.clear()
		if dia == 0:
			j.desvio.objetivo("cerrar")
			verificar(t.faltan_cierre() == ["contar"], "el martes sólo pide contar la caja")
			verificar(t._papel_cierre.text.count("□") == 1, "un renglón en el papel del martes")
			await usar_desde(Vector3(-.16, .02, 3.72), "caja", hoy + ", contar la caja")
			verificar(t.cierre_listo() and avisadas.count("cierre") == 1, "primer cierre completo")
			continue
		# Probar los cinco gestos con el baño abierto. La variante ya cerrada va al final.
		u.trabar_bano(false)
		t.abrir_cierre()
		# El día puede haber sumado ya el suyo (el viernes, «Los mensajes.»).
		verificar(
			t.en_cierre and t.faltan_cierre().size() == 5 + t.cierre_extras.size(),
			"%s: la lista de cierre abre con cinco renglones" % hoy
		)
		if dia == 2:
			t.cierre_extra("generador", "Apagar el generador")
			verificar("Apagar el generador" in t._papel_cierre.text, "el jueves suma el renglón de Sergio")
		elif dia == 3:
			t.cierre_extra("mensajes", "Los mensajes.", "nico")
			verificar(t._papel_extra.visible and "Los mensajes." in t._papel_extra.text, "el viernes suma el de Nico")
			verificar(
				not "Los mensajes." in t._papel_cierre.text and t._papel_extra.font != t._papel_cierre.font,
				"con otra letra"
			)
		var extras: int = t.cierre_extras.size()
		verificar(t.faltan_cierre().size() == 5 + extras, "%s: faltan %d" % [hoy, 5 + extras])
		# Contar la caja.
		await usar_desde(Vector3(-.16, .02, 3.72), "caja", hoy + ", contar la caja")
		verificar(t.cierre.contar, hoy + ": la caja queda contada")
		# Apagar los tubos del salón.
		await usar_desde(Vector3(.6, .02, 3.9), "ut_luz_shop", hoy + ", apagar los tubos")
		verificar(t.cierre.tubos and not u.luces.shop.prendida, hoy + ": tubos apagados")
		# La llave del gancho, el baño con llave, el candado de servicio y la llave de vuelta.
		await usar_desde(Vector3(.4, .02, 3.9), "gancho", hoy + ", agarrar la llave")
		verificar(
			u.llave == "nico" and not j.local.llave_vis.visible and not t.cierre.llave, hoy + ": la llave en la mano"
		)
		if e.puertas.bano.trabada:
			# El miércoles lo cerró Sergio antes de irse: probar la puerta alcanza (con la llave se abriría).
			await usar_desde(Vector3(11.5, .02, -.12), "bano", hoy + ", probar el baño")
		else:
			await usar_desde(Vector3(11.5, .02, -.12), "bano_llave", hoy + ", cerrar el baño")
		verificar(e.puertas.bano.trabada and t.cierre.bano, hoy + ": el baño queda con llave")
		await usar_desde(Vector3(7.6, .02, 2.45), "servicio_pasador", hoy + ", poner el candado")
		verificar(
			u.trancada("servicio_pasador") and e.puertas.servicio.trabada and t.cierre.candado, hoy + ": candado puesto"
		)
		verificar(not t.cierre.llave, hoy + ": falta colgar la llave")
		await usar_desde(Vector3(.4, .02, 3.9), "gancho", hoy + ", colgar la llave")
		verificar(u.llave == "gancho" and t.cierre.llave, hoy + ": la llave en el gancho")
		for extra in t.cierre_extras:
			verificar(not t.cierre_listo(), hoy + ": con el renglón extra sin hacer no está lista")
			t.tachar(extra[0])
		verificar(
			t.cierre_listo() and avisadas.count("cierre") == 1,
			"%s: la lista de cierre se completa (%s)" % [hoy, avisadas]
		)
		verificar(avisadas.size() == 6 + extras, "%s: un aviso por renglón y uno al final: %s" % [hoy, avisadas])
		# El baño con llave no abre, y la puerta de servicio tampoco.
		j.hud.aviso("")
		j.usar(e.puertas.bano.area)
		verificar(
			not e.puertas.bano.abierta and aviso() == Copy.t("mundo.puerta.bano_con_llave"), hoy + ": el baño no abre"
		)
		j.usar(e.puertas.servicio.area)
		verificar(not e.puertas.servicio.abierta, hoy + ": la de servicio no abre")
	# Guardar y retomar a mitad del cierre: lo tildado, la llave y las trabas vuelven.
	t.reiniciar()
	t.abrir_cierre()
	t.cierre_extra("generador", "Apagar el generador")
	for id in ["contar", "tubos", "bano"]:
		t.resolver(id)
	u.llave_en("nico", false)
	var foto_cierre: Dictionary = t.estado()
	t.reiniciar()
	verificar(
		not t.en_cierre and not e.puertas.bano.trabada and u.luces.shop.prendida and t.cierre_extras.is_empty(),
		"reiniciar abre todo"
	)
	t.restaurar(foto_cierre)
	verificar(
		t.en_cierre and t.cierre.contar and t.cierre.tubos and t.cierre.bano and not t.cierre.candado,
		"restaurar trae lo tildado"
	)
	verificar(
		e.puertas.bano.trabada and not u.luces.shop.prendida and u.llave == "nico",
		"con el baño cerrado, los tubos apagados y la llave en la mano"
	)
	verificar(t.cierre_extras.size() == 1 and igual(t.estado(), foto_cierre), "y el renglón extra")
	# El baño que ya estaba con llave (miércoles): no obliga a caminar hasta la puerta.
	t.reiniciar()
	u.trabar_bano(true)
	t.abrir_cierre()
	verificar(t.cierre.bano and t.cierre.llave, "el baño con llave y la llave colgada ya cuentan")
	j.usar(e.puertas.bano.area)
	verificar(t.cierre.bano and t.cierre.llave, "probar la puerta mantiene ambas tildes")
	t.reiniciar()
	j.desvio.detener()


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
		"al frente, junto al baño" in j.hud.parrafo.text and "atrás del mostrador" in j.hud.parrafo.text,
		"la lista dice dónde están el contenedor y la pileta"
	)
	verificar(
		(
			Copy.t("lista.orden") in j.hud.parrafo.text
			and (
				j.hud.parrafo.text.find(Copy.t("lista.reponer"))
				< j.hud.parrafo.text.find(Copy.t("lista.papel.despues"))
			)
			and (
				j.hud.parrafo.text.find(Copy.t("lista.tanques"))
				> j.hud.parrafo.text.find(Copy.t("lista.papel.despues"))
			)
		),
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
	verificar(
		(
			t._papel_lista.text.find(t._corto("reponer")) < t._papel_lista.text.find(Copy.t("lista.papel.despues"))
			and t._papel_lista.text.find(t._corto("tanques")) > t._papel_lista.text.find(Copy.t("lista.papel.despues"))
		),
		"el papel separa lo de después"
	)
	tecla(KEY_E)
	verificar(j.lectura == "", "cerrar la lista")

	# En exploración el ticket sigue la visibilidad física del papel.
	var leidas_antes: Dictionary = j.leidas.duplicate()
	j.local.venta(false, false)
	verificar(j.local.ticket.collision_layer == 0, "sin vale impreso no hay área de ticket")
	await mirar(Vector3(-.16, .02, 3.45), j.local.ticket.global_position)
	verificar(j.blanco != j.local.ticket, "la mira no toma el ticket oculto")
	j.playa.carga(1.0)
	verificar(j.playa._importe.text.ends_with("30.00"), "importe de la carga en pesos")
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
	j.local.venta(true, false)
	verificar(j.local.ticket.collision_layer == 2, "el vale impreso se puede leer")
	j.usar(area("caja"))
	verificar("cuenta del taller" in aviso(), "la caja recuerda la venta ya hecha")
	j.local.venta(false, false)
	j.usar(area("caja"))
	verificar(aviso() == Copy.t("mundo.caja.sin_venta"), "la caja vacía no inventa una venta")
	j.local.venta(true, false)
	j.usar(area("auto"))
	verificar(Copy.t("mundo.auto.renault_9_blanco") in aviso(), "descripción del Renault")
	j.leidas = leidas_antes
	j.usar(j.local.ticket)
	verificar(
		j.lectura == "ticket" and "01:17" in j.hud.parrafo.text and "03:30" not in j.hud.parrafo.text,
		"vale sin alarma en exploración"
	)
	j.cerrar()

	# Basura: sacar la bolsa del shop con E y tirarla al contenedor del frente.
	await mirar(Vector3(2.62, .02, 3.75), j.mate.TACHO + Vector3.UP * .5)
	verificar(t.accion(null, j.blanco) == "Sacar la bolsa", "ofrecer sacar la bolsa, vi " + id_blanco())
	tecla(KEY_E)
	verificar(o.mano != null and str(o.mano.get_meta("id")).begins_with("bolsa_"), "bolsa en la mano")
	verificar(t.accion(null, j.blanco) == "Poner una bolsa nueva", "ofrecer bolsa nueva")
	await mirar(t.CONTENEDOR + Vector3(0, .02, -1.55), t.CONTENEDOR + Vector3.UP * 1.22)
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
	await mirar(t.CONTENEDOR + Vector3(0, .02, -1.55), t.CONTENEDOR + Vector3.UP * 1.22)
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
		not t.obligatorias(true) and not t.obligatorias() and t.faltan(true) == ["trapear", "reponer"],
		"sin trapear falta lo de antes de que venga gente"
	)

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
	var balde := objeto("balde")
	verificar(t.accion(trapo, balde) != "", "probar el balde vacío no deja caer la herramienta")
	t.ejecutar(trapo, balde)
	verificar(t.humedo == 0 and t._seco_avisado > 0.0 and not t._agua_balde.visible, "error de balde vacío")
	var anterior: float = t._seco_avisado
	t.ejecutar(trapo, balde)
	verificar(t._seco_avisado == anterior, "la reacción en seco no se repite por cuadro")
	j.ajustes.valores.guias = false
	verificar(t.instruccion(trapo, j.blanco).is_empty() and t.indicio(balde, null).is_empty(), "sin consejos")
	verificar(t.accion(balde, area("pileta")) == "Llenar el balde", "sin guías sigue la interacción")
	j.ajustes.valores.guias = true
	o.soltar()
	# Sin nada en la mano, la mancha explica con qué se limpia.
	await mirar(t.manchas[0].global_position + Vector3(0, 0, 1.3), t.manchas[0].global_position)
	verificar(
		not ayuda().begins_with("[E]") and "trapeador" in ayuda(), "la mancha sin herramienta no ofrece [E]: " + ayuda()
	)
	# Piso: llenar el balde, mojar el trapeador y trapear con el clic sostenido.
	verificar(not t.indicio(balde, null).is_empty(), "el balde indica adónde llevarlo")
	o.agarrar(balde)
	await cuadros(2)
	var trapeador := objeto("trapeador")
	verificar(t.accion(balde, area("pileta")) == "Llenar el balde", "ofrecer llenar el balde")
	t.ejecutar(balde, area("pileta"))
	verificar(t.balde_agua and t._agua_balde.visible, "balde lleno")
	verificar(t.bloquea(balde, area("pileta")), "un segundo toque no tira el balde lleno")
	var inicio: float = t._agua_balde.position.y
	await cuadros(6)
	verificar(inicio < t._agua_balde.position.y and inicio < 0, "el agua sube desde el fondo")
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
	verificar(not t.obligatorias(true) and t.faltan(true) == ["reponer"], "la visita espera la reposición")
	o.soltar()

	# Reposición: levantar una sola caja y llenar cada sector de un clic o con E.
	var lugares := {
		"hueco_alfajores": Vector3(-1.766, .02, -.78),
		"hueco_galletitas": Vector3(-1.766, .02, -.2),
		"hueco_gaseosas": Vector3(-2.774, .02, -1.95)
	}
	verificar(o.lista.filter(func(b): return b.has_meta("reposicion")).size() == 1, "una sola caja de reposición")
	await mirar(Vector3(6.81, .02, 2.56), t.caja.global_position)
	verificar(j.blanco == t.caja, "apuntar a la caja, vi " + id_blanco())
	boton(MOUSE_BUTTON_LEFT, true)
	boton(MOUSE_BUTTON_LEFT, false)
	verificar(o.mano == t.caja, "levantar la caja con clic")
	await mirar(Vector3(6.81, .02, 2.56), Vector3(6.81, 1.95, 3.88))
	boton(MOUSE_BUTTON_LEFT, true)
	await segundos(.6)
	boton(MOUSE_BUTTON_LEFT, false)
	verificar(o.mano == t.caja and t.avance("reponer") == "0/3", "errar el clic no tira la caja ni repone")
	var hechos := 0
	for h in lugares:
		await mirar(lugares[h], frente_hueco(h, lugares))
		await cuadros(10)
		j.blanco = j.nico.apuntar(o.mano)
		verificar(id_blanco() == h, "mirar " + h + ", vi " + id_blanco())
		verificar(t.accion(o.mano, j.blanco) == Copy.t("tareas.accion.reponer"), "ofrecer reponer " + h)
		if h == "hueco_galletitas":
			tecla(KEY_E)
			soltar_tecla(KEY_E)
		else:
			boton(MOUSE_BUTTON_LEFT, true)
			boton(MOUSE_BUTTON_LEFT, false)
		hechos += 1
		var sector: Dictionary = t.huecos[h]
		verificar(sector.filas == t.cupos(h) and sector.nodos.size() == t.cupos(h), "un clic llena " + h)
		verificar(t.avance("reponer") == "%d/3" % hechos, "avance " + h + " " + t.avance("reponer"))
		verificar(
			sector.area.collision_layer == 0 and not sector.cartel.visible and t.accion(o.mano, sector.area) == "",
			"sin repetir " + h
		)
		verificar(o.mano == t.caja and t.hecho.reponer == (hechos == 3), "conservar la caja " + h)
		await segundos(.95)
		verificar(
			sector.nodos.all(func(n): return n.visible and n.position.is_zero_approx()), "mercadería asentada " + h
		)
		if h == "hueco_alfajores":
			await foto("reponer")
	verificar(j.mostrador.puertas[1].abierta, "la heladera se abre al reponer")
	verificar(t.obligatorias(true) and t.faltan() == ["tanques"], "la visita puede llegar antes de los tanques")
	verificar(t.caja.get_meta("nombre") == Copy.t("objeto.caja_vacia"), "caja vacía al final")
	o.soltar()
	verificar(t.hecho.reponer, "reposición completa")
	# Cada lugar repuesto lleva sus cajitas en una malla: sueltas pasaban el tope de llamadas del clímax.
	var sueltas := 0
	for h in ["hueco_alfajores", "hueco_galletitas"]:
		for n in t.huecos[h].nodos:
			sueltas += n.get_children().filter(func(m): return m is MeshInstance3D and m.mesh == j.g._cube).size()
	verificar(sueltas == 0, "la mercadería repuesta va fundida: %d cajas sueltas" % sueltas)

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
		ayuda() == "[E]  " + Copy.t("tareas.accion.mirarse_espejo"), "sin nada en la mano Nico se mira: " + ayuda()
	)

	# Bug: sin nada medido la planilla ofrecía [E] y la E no hacía nada.
	await mirar(Vector3(6.2, .02, 3.0), t.PLANILLA)
	verificar(
		id_blanco() == "planilla" and not ayuda().begins_with("[E]") and "medidores" in ayuda(),
		"sin medir, la planilla manda a los medidores sin [E]: " + ayuda()
	)
	# Tanques: leer ambos medidores y anotarlos en el depósito.
	await mirar(t.BOCAS.boca_super + Vector3(0, .02, 1.25), t.BOCAS.boca_super)
	verificar(t.accion(o.mano, j.blanco) == "Medir el tanque", "ofrecer medir, vi " + id_blanco())
	tecla(KEY_E)
	await segundos(.2)
	verificar(t.medidas.has("boca_super") and o.mano == null, "medir súper con las manos libres")
	# Midiendo de verdad (sin acelerar): no se puede iniciar una segunda lectura.
	j.ui.instantaneo = false
	await mirar(t.BOCAS.boca_gasoil + Vector3(0, .02, 1.25), t.BOCAS.boca_gasoil)
	tecla(KEY_E)
	verificar(t._medicion != null and o.mano == null, "medición sin ocupar la mano")
	verificar(
		t.accion(null, j.blanco) == "" and t.indicio(null, j.blanco) == "Midiendo…", "la boca avisa que está midiendo"
	)
	var cono := objeto("piedra0")
	o.agarrar(cono)
	await segundos(2.0)
	verificar(
		t.medidas.size() == 2 and o.mano == cono and is_zero_approx(t._bocas_vis.boca_gasoil.tapa.rotation.x),
		"se cierra la tapa sin quitar lo que tengo en la mano"
	)
	o.soltar()
	j.ui.instantaneo = true
	await mirar(Vector3(6.2, .02, 3.0), t.PLANILLA)
	verificar(t.accion(null, j.blanco) == "Anotar en la planilla", "ofrecer anotar, vi " + id_blanco())
	tecla(KEY_E)
	verificar(j.ui.modo == "" and t.anotadas.size() == 2, "una acción transcribe ambas lecturas")
	verificar(
		t._renglones.boca_super.visible and t._renglones.boca_gasoil.visible, "quedan escritas en el portapapeles"
	)
	t._anotar()
	verificar(t.anotadas.size() == 2, "no duplica lecturas")
	await segundos(.5)
	verificar(t.hecho.tanques, "tanques completos: " + t.avance("tanques"))
	await mirar(Vector3(6.2, .02, 3.0), t.PLANILLA)
	verificar(ayuda() == "Planilla de tanques", "con todo anotado la planilla no ofrece [E]: " + ayuda())
	verificar(t.obligatorias() and t.cuantas() == 4, "obligatorias hechas")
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
			and t.caja.get_meta("nombre") == Copy.t("objeto.caja_vacia")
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
	verificar(t.medidas.has("boca_super"), "lectura restaurada")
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
	# Se puede comenzar por la heladera y retomar un estante a medias.
	j.blanco = null
	t.ejecutar(t.caja, t.huecos.hueco_gaseosas.area)
	verificar(Copy.t("tareas.ayuda.gondolas") in t.guia_caja(), "si empieza por la heladera la guía pide las góndolas")
	t._reponer("hueco_alfajores")
	var parcial: Dictionary = t.estado()
	t.reiniciar()
	t.restaurar(parcial)
	t.ejecutar(t.caja, t.huecos.hueco_alfajores.area)
	verificar(
		(
			t.huecos.hueco_alfajores.nodos.size() == 15
			and t.avance("reponer") == "2/3"
			and Copy.t("tareas.ayuda.ultimo") in t.guia_caja()
		),
		"al retomar completa sólo los espacios libres"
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
			and t.accion(null, t._espejo_area) == Copy.t("tareas.accion.mirar_espejo_empanado")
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

	await listas_del_guion()
	print("TAREAS | fallos ", fallos)
	await j.apagar_audio_de_prueba()
	await segundos(.2)
	quit(0 if fallos == 0 else 1)
