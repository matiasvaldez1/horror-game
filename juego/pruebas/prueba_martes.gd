extends "res://pruebas/arnes_dias.gd"
## El martes de «Ahora no», de punta a punta y con sus ramas.
##   1. El recorrido feliz: el relato y el plano de la casa, Chiquito y la mochila, doña Irma, el armario,
##      los veinte de gasoil, la caja y el vuelto, el parabrisas, el número (el Nokio se prende y entran
##      los mensajes), la tormenta, el parpadeo, el mate, la ventanilla, Sergio se va, la madre, el fijo
##      que corta, la lista de cierre, la mochila y el auto. A mitad del día se cierra el juego y se retoma.
##   2. Las tres salidas de «madre» y la omisión (por teléfono y por mensaje): el valor en datos.decisiones
##      y la línea del pensamiento de cierre.
##   3. El fijo sin atender: suena, para, vuelve a sonar y queda para el miércoles.
##   4. Lo que se resuelve solo y lo que se pierde: el número a la fuerza, el vidrio otro día.
##   5. En ningún texto ni objeto del martes aparece el baúl ni la pala.
const Dia = preload("res://dia_martes.gd")
const Entrada = preload("res://desvio_entrada.gd")
var dia
var m
var c


func nuevo_juego():
	await escena()
	# Es la prueba del día: corre con su puesta.
	d.set_meta(&"puesta", true)
	dia = null
	m = j.mostrador
	c = j.cosas_nico


## Nico parado en un punto, mirando a otro.
func parar(pie: Vector3, hacia := Vector3.INF):
	var n = j.nico
	n.position = Vector3(pie.x, .02, pie.z)
	n.velocity = Vector3.ZERO
	if hacia != Vector3.INF:
		var rumbo: Vector3 = hacia - (n.position + Vector3.UP * n.altura)
		n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	j.adentro = j.interior(n.position)
	j.sonido.set_inside(j.adentro)
	j.blanco = null


func con_sergio():
	parar(Vector3(-.2, 0, -.9), Vector3(.3, 1.4, 1.15))


## Corre el reloj hasta que se cumpla algo. Devuelve si se cumplió.
func hasta(que: Callable, segundos := 60.0) -> bool:
	var t := 0.0
	while t < segundos and not que.call():
		j.tick(PASO)
		t += PASO
	return que.call()


func en_dialogo() -> bool:
	return j.ui.modo == "dialogo"


## Espera el diálogo, comprueba lo que dice y contesta.
func charla(clave: String, opcion := 0, opciones := -1, segundos := 20.0):
	ver(await hasta(en_dialogo, segundos), "se abre «%s»" % clave)
	if not en_dialogo():
		return
	ver(j.ui.texto.text == Copy.t(clave), "dice «%s»: %s" % [clave, j.ui.texto.text])
	if opciones >= 0:
		ver(j.ui.opciones.size() == opciones, "«%s» ofrece %d respuestas: %s" % [clave, opciones, j.ui.opciones])
	resp(opcion)
	# La cámara de la charla termina de soltar en el cuadro que sigue.
	await process_frame


func aviso() -> String:
	return j.hud.texto.text


func zona(id: String) -> Area3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == id and a.is_inside_tree() and a.collision_layer != 0:
			return a
	return null


## Ni baúl ni pala a la vista ni al alcance: el martes no apunta a lo que trajo.
func sin_baul(cuando: String):
	ver(c.baul_estado() == "cerrado" and c._area_baul.collision_layer == 0, "el baúl no se ofrece " + cuando)
	ver(not c.pala_cuerpo.visible and c.pala_cuerpo.collision_layer == 0, "la pala no se ve " + cuando)
	ver(c.pala() == "baul" and j.objetos.mano != c.pala_cuerpo, "ni está en la mano " + cuando)


func empezar_martes(con_apertura: bool):
	await nuevo_juego()
	await d.empezar(false, false)
	dia = d._dias[0]
	ver(j.ui.modo == "corte" and d.fase == "mar_surtidor" and d.paso == "llegada", "abre con la placa del martes")
	if con_apertura:
		dia.apertura()
	d.seguir()


func retomar():
	await nuevo_juego()
	ver(d.guardada(), "hay partida para continuar")
	await d.empezar(true, false)
	dia = d._dias[0]
	soltar_pantallas()


## Un ensayo parado en un paso del martes, con el Nokio ya prendido si el paso es de después.
func a_paso(tramo: String, paso: String, perfil := "mixto"):
	for i in DiasDev.ESCENAS.size():
		if DiasDev.ESCENAS[i][0] == tramo and DiasDev.ESCENAS[i][1] == paso:
			saltar(i, perfil)
			dia = d._dias[0]
			return
	ver(false, "no hay fila del panel para %s / %s" % [tramo, paso])


func probar():
	await feliz()
	await madre()
	await fijo_sin_atender()
	await solo()
	textos_sin_baul()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("MARTES | errores=", fallos)
	quit(1 if fallos else 0)


# --- 1. El recorrido feliz ---------------------------------------------------


func feliz():
	await empezar_martes(true)
	# El relato de Nico y el plano de la casa.
	j.tick(PASO)
	ver(j.ui.modo == "corte" and j.ui._relato.text == Copy.t("prologo.relato_nico"), "el relato del prólogo")
	ver(d.tiempo_paso < 1.0, "con el relato en pantalla el paso no corre")
	d.seguir()
	j.tick(PASO)
	ver(j.ui.modo == "plano" and dia.casa.campo.current, "después del relato, el plano de la casa")
	var visto := []
	var t := 0.0
	while j.ui.modo == "plano" and t < 40.0:
		j.tick(PASO)
		t += PASO
		if aviso() != "" and not aviso() in visto:
			visto.append(aviso())
	ver(absf(t - Entrada.FIN) < 1.0, "el plano dura unos veinte segundos: %.1f" % t)
	ver(
		visto.slice(0, 2) == [Copy.t("martes.casa_cama"), Copy.t("martes.casa_mochila")], "sus dos textos: %s" % [visto]
	)
	ver(j.ui.modo == "" and j.nico.cam.current, "y el control queda en Nico")
	ver(j.nico.position.distance_to(Entrada.PIE) < .2 and not j.adentro, "junto al auto")
	ver(d.datos.get("mar_abrio", false) and d.leer().datos.get("mar_abrio", false), "la apertura no se repite")
	ver(d.tiempo_paso < 1.0, "el paso empieza recién ahora")
	# La llegada: la mochila al hombro, Chiquito pegado, ni baúl ni pala.
	ver(c.mochila_lugar() == "hombro" and not c.mochila.visible, "la mochila va al hombro")
	ver(j.perro._modo == "pegado" and j.perro._pegado == j.nico, "Chiquito no se le despega")
	sin_baul("al llegar")
	ver(d.meta() == Copy.t("martes.obj.llegada"), "objetivo de la llegada: " + d.meta())
	ver(not j.celular.prendido(), "el Nokio arranca apagado")
	# Doña Irma cruza a buscar al perro.
	correr(3)
	ver(j.gente._actores[Dia.IRMA].raiz.visible and j.gente.en_camino(Dia.IRMA), "doña Irma viene caminando")
	ver(aviso() == Copy.t("martes.irma_perro"), "llama al perro de lejos: " + aviso())
	ver(j.ui.modo == "", "de lejos no frena a Nico")
	parar(Dia.IRMA_CAMINO[1] + Vector3(1.6, 0, .4))
	await charla("martes.irma_reconoce", 0, 2, 30.0)
	await charla("martes.irma_resp_cortamos")
	ver(d.datos.get("mar_irma") == "cortamos", "queda lo que le contestó")
	correr(1)
	ver(j.gente.en_camino(Dia.IRMA) and d.paso == "llegada", "doña Irma se vuelve")
	# Sergio, desde la caja.
	con_sergio()
	await charla("martes.sergio_perro")
	j.tick(PASO)
	ver(d.paso == "armario", "pasa al armario: " + d.paso)
	await charla("martes.sergio_armario")
	ver(d.meta() == Copy.t("martes.obj.armario"), "objetivo del armario")
	# El armario: la mochila queda adentro y Chiquito, afuera.
	parar(Vector3(7.28, 0, 2.12))
	ver(d.texto("armario_nico") == Copy.t("martes.accion.mochila_guardar"), "el armario ofrece guardar la mochila")
	usar("armario_nico")
	ver(c.mochila_lugar() == "armario" and c.mochila.visible, "la mochila queda en el armario")
	ver(j.local.armarios[2].abierto, "con la puerta abierta")
	ver(j.perro._pegado == c.mochila, "Chiquito la espera del lado de afuera")
	await charla("martes.sergio_mochila")
	ver(j.ui.modo == "" and d.paso == "cargar", "pasa al surtidor: " + d.paso)
	# El surtidor: Aníbal y los veinte de gasoil.
	con_sergio()
	await charla("martes.sergio_surtidor")
	ver(await hasta(func(): return d.elenco.listo() and d.elenco.interlocutor() == Dia.ANIBAL, 60.0), "llega Aníbal")
	ver(d.elenco.auto_actual.visible and j.gente._actores[Dia.ANIBAL].raiz.visible, "con la chata, y baja")
	parar(Vector3(3.18, 0, -8.29), Vector3(3, 1.21, -10))
	await charla("martes.anibal_saluda")
	ver(d.texto("surtidor2") == Copy.t("martes.accion.descolgar"), "el surtidor ofrece descolgar")
	usar("surtidor2")
	ver(j.playa._en_uso.visible and d.texto("surtidor2") == Copy.t("martes.accion.gatillo"), "pico afuera")
	usar("surtidor2")
	ver(d.texto("surtidor2") == Copy.t("martes.accion.soltar"), "con el gatillo apretado ofrece soltar")
	ver(d.meta() == Copy.t("martes.obj.gatillo"), "el objetivo dice cuánto: " + d.meta())
	ver(await hasta(func(): return dia._pesos >= 19.8, 40.0), "los números suben hasta veinte")
	usar("surtidor2")
	ver(absf(dia._pesos - 20.0) < Dia.TOLERA, "soltó en veinte: %.2f" % dia._pesos)
	ver(j.playa._importe.text.ends_with("%.2f" % dia._pesos), "el visor marca la carga: " + j.playa._importe.text)
	ver(not d.datos.get("mar_pasado", false), "sin pasarse")
	ver(d.texto("surtidor2") == Copy.t("martes.accion.colgar"), "ofrece colgar")
	usar("surtidor2")
	ver(not j.playa._en_uso.visible, "pico colgado")
	# La caja: Aníbal paga con uno de cincuenta.
	ver(d.fase == "mar_caja" and d.paso == "cobrar" and j.hud.reloj.text == "18:40", "entra a la caja a las 18:40")
	ver(m.importe == Dia.VENTA and m.pago == Dia.BILLETE, "la venta es de veinte y le dan cincuenta")
	ver(j.objetos.mano == m.billete and m.billete.get_meta("nombre").ends_with("50"), "con el billete en la mano")
	j.tick(PASO)
	ver(aviso() == Copy.t("martes.anibal_paga"), "Aníbal lo dice: " + aviso())
	parar(Vector3(-.16, 0, 3.72), Vector3(-.5, 1.27, 2.2))
	await charla("martes.sergio_caja")
	ver(d.texto("caja") == m.marcar_texto(), "la caja ofrece marcar los veinte: " + d.texto("caja"))
	usar("caja")
	correr(2)
	ver(m.marcado, "marcado")
	usar("cajon")
	correr(1)
	ver(m.cajon_abierto, "se abre el cajón")
	usar("cajon")
	j.tick(PASO)
	ver(m.guardado and d.paso == "vuelto", "con el de cincuenta guardado, el vuelto: " + d.paso)
	usar("cajon")
	ver(j.objetos.mano == m.cambio and m.vuelto == 3000, "treinta de vuelto en la mano")
	await charla("martes.sergio_padre")
	parar(Vector3(3.6, 0, -7.4), Vector3(4.4, 1.3, -7.05))
	ver(zona(Dia.ANIBAL).get_meta("prompt") == Copy.t("martes.accion.dar_vuelto"), "Aníbal ofrece recibir el vuelto")
	usar(Dia.ANIBAL)
	j.tick(PASO)
	ver(m.vuelto_dado and m.importe == 0, "vuelto dado y venta cerrada")
	ver(d.paso == "parabrisas" and d.elenco.estado in ["vuelve", "sube", "sale"], "Aníbal se va: " + d.elenco.estado)
	# El parabrisas de don Oscar (opcional).
	ver(await hasta(func(): return dia._hecho.has("pide"), 90.0), "llega don Oscar y pide el vidrio")
	ver(aviso() == Copy.t("martes.oscar_vidrio"), "lo pide: " + aviso())
	ver(d.vidrio.activo and d.texto("desvio_secador") == Copy.t("parabrisas.sacar"), "el balde con el secador")
	parar(d.elenco.auto_actual.position + Vector3(-1.4, 0, -1.2), d.elenco.auto_actual.position + Vector3.UP)
	usar("desvio_secador")
	for i in 3:
		usar("desvio_vidrio_%d" % i)
		correr(1.2)
	j.tick(PASO)
	ver(d.datos.get("mar_parabrisas", false) and d.paso == "numero", "vidrio limpio: " + d.paso)
	# El número: Sergio hace prender el Nokio y entran los mensajes.
	ver(j.hud.reloj.text == "19:10", "son las 19:10: " + j.hud.reloj.text)
	con_sergio()
	await charla("martes.sergio_celular")
	ver(d.meta() == Copy.t("martes.obj.prender") and j.celular.a_la_vista(), "pide prenderlo: " + d.meta())
	j.celular.prender()
	var timbres := [0]
	d.bandeja.llego.connect(func(_id): timbres[0] += 1)
	ver(await hasta(func(): return timbres[0] == 5, 12.0), "entran los cinco mensajes, de a uno: %d" % timbres[0])
	ver(d.bandeja.sin_leer() == 5 and d.bandeja.cami_visible(), "sin leer, con la fila de Cami")
	ver(d.bandeja.texto("mama_lunes13") == Copy.t("sms.mama_lunes13"), "el del lunes es el del guion")
	await charla("martes.sergio_celular_suena")
	ver(d.datos.get("nokio_prendio") == "sergio", "queda que lo prendió por Sergio")
	ver("sergio" in j.celular.contactos(), "Sergio queda en la agenda")
	correr(Dia.NOKIO_RESPIRO - 5.0)
	ver(d.paso == "numero", "el día deja un rato para mirar los mensajes")
	ver(await hasta(func(): return d.fase == "mar_tormenta", 10.0), "y después se viene la tormenta")
	# La tormenta: la lista, el rayo y el mate.
	ver(d.fase == "mar_tormenta" and d.paso == "lista" and j.hud.reloj.text == "19:45", "la tormenta, 19:45")
	ver(j.tareas.en_tormenta and j.tele.encendida() and j.tele.placa_puesta() == "pronostico", "lista y pronóstico")
	ver(await hasta(func(): return aviso() == Copy.t("martes.tele_pronostico"), 20.0), "la placa del pronóstico")
	ver(d.texto("lista") != "", "la lista de Sergio se lee")
	for id in j.tareas.TORMENTA:
		j.tareas.resolver(id)
	j.tick(PASO)
	ver(d.paso == "parpadeo", "con la lista hecha cae el rayo: " + d.paso)
	var rayos: int = j.clima.relampagos
	correr(2)
	ver(j.clima.relampagos == rayos + 1 and not j.corriente._parpadeos.is_empty(), "rayo y parpadeo de luz")
	ver(d.sustos.hecho("mar_parpadeo") and d.datos.sustos.mar_parpadeo[2] == "mundo", "queda como hecho del mundo")
	ver(j.corriente.estado == "red", "la corriente no se corta")
	correr(4)
	ver(j.corriente._parpadeos.is_empty() and j.corriente.hay("shop"), "y vuelve sola")
	con_sergio()
	await charla("martes.sergio_luz")
	await charla("martes.sergio_se_queda")
	j.tick(PASO)
	ver(d.paso == "mate" and d.texto("anafe") != "", "el mate: " + d.paso)
	# A mitad del día se cierra el juego y se retoma.
	var antes := {"dicho": d.datos.mar_dicho.duplicate(), "hora": j.hud.reloj.text}
	await retomar()
	c = j.cosas_nico
	m = j.mostrador
	ver(d.fase == "mar_tormenta" and d.paso == "mate", "retoma en el mate: %s / %s" % [d.fase, d.paso])
	ver(c.mochila_lugar() == "armario" and c.mochila.visible, "la mochila sigue en el armario")
	ver(j.perro._modo == "pegado" and j.perro._pegado == c.mochila, "y Chiquito, con ella")
	ver(j.tareas.en_tormenta and j.tareas.tormenta_lista(), "la lista de la tormenta sigue hecha")
	ver(j.tele.encendida() and j.tele.placa_puesta() == "pronostico", "la tele sigue con el pronóstico")
	ver(j.celular.prendido() and d.bandeja.sin_leer() == 5, "el Nokio sigue prendido con sus mensajes")
	ver(d.datos.mar_dicho == antes.dicho, "lo dicho quedó dicho")
	con_sergio()
	correr(3)
	ver(j.ui.modo == "", "Sergio no repite lo que ya dijo")
	sin_baul("al retomar")
	# El mate con Sergio, y la charla opcional.
	usar("sergio")
	await charla("martes.mate_sergio", 0, 3)
	await charla("martes.mate_resp_tajamar")
	usar("sergio")
	await charla("martes.mate_sergio", 0, 2)
	await charla("martes.mate_resp_monte")
	ver(d.datos.mar_charla.has_all(["tajamar", "monte"]), "preguntó por el tajamar y por el monte")
	j.mate.anafe = true
	correr(1)
	j.mate.cebadas += 1
	ver(
		await hasta(func(): return d.fase == "mar_ventanilla", Dia.MATE_CEBADO + 5.0), "después del mate, la ventanilla"
	)
	# La ventanilla: Sergio la enseña con el camionero.
	ver(d.paso == "bandeja" and j.hud.reloj.text == "21:15", "21:15: " + j.hud.reloj.text)
	ver(dia._sergio() and not d.elenco._sergio_sale, "Sergio sigue en el shop")
	await create_timer(.7).timeout
	correr(2)
	await create_timer(.7).timeout
	ver(not j.edificio.puertas.frente.abierta, "y cierra la puerta del frente")
	parar(Vector3(1.44, 0, -2.46), Vector3(1.46, 1.46, -4.61))
	await charla("martes.sergio_ventanilla")
	ver(await hasta(func(): return dia._pedido == "espera" or en_dialogo(), 60.0), "llega el camionero")
	await charla("martes.camionero_pide")
	ver(m.importe == Dia.PEDIDO_CENTAVOS and dia._pedido == "busca", "se abre la venta de nueve con sesenta")
	# Algo que no pidió vuelve; lo pedido se lo lleva y paga justo.
	var lata: RigidBody3D = j.tareas._objeto("lata_vacia")
	var puestos := {"derbi": 0, "cola_coca": 0, "otro": 0}
	for i in j.local.lugares.size():
		var marca: String = j.local.lugares[i].marca
		var quiero: int = {"derbi": 2, "cola_coca": 1}.get(marca, 0)
		if marca == "marlbro" and puestos.otro == 0:
			puestos.otro = 1
			m.sacar(i)
			m.dejar(j.objetos.mano)
			correr(1.5)
			ver(aviso() == Copy.t("martes.camionero_no"), "lo que no pidió, lo devuelve: " + aviso())
		elif quiero > puestos.get(marca, 0):
			puestos[marca] += 1
			m.sacar(i)
			m.dejar(j.objetos.mano)
	ver(puestos.derbi == 2 and puestos.cola_coca == 1, "había dos Derbi y una Cola-Coca: %s" % [puestos])
	ver(lata != null, "hay con qué probar")
	ver(await hasta(func(): return dia._pedido == "cobrar", 6.0), "se lleva el pedido y paga")
	ver(m.pago == Dia.PEDIDO_CENTAVOS and m.vuelto == 0 and m.billete in m.en_bandeja(), "justo, en la bandeja")
	j.objetos.agarrar(m.billete)
	parar(Vector3(-.16, 0, 3.72), Vector3(-.5, 1.27, 2.2))
	usar("caja")
	correr(2)
	usar("cajon")
	correr(1)
	usar("cajon")
	j.tick(PASO)
	ver(m.importe == 0 and d.paso == "sergio_se_va", "cobrado: " + d.paso)
	ver(j.hud.reloj.text == "21:40", "21:40: " + j.hud.reloj.text)
	# Sergio se va.
	parar(Vector3(1.44, 0, -2.0), Vector3(2.55, 1.4, -2.5))
	await charla("martes.sergio_fijo")
	ver(d.elenco._sergio_sale and not j.tele.encendida(), "sale por el frente y apaga la tele")
	await create_timer(.7).timeout
	ver(await hasta(func(): return d.paso == "madre", 30.0), "y Nico queda solo")
	ver(not dia._sergio(), "sin Sergio")
	await create_timer(.7).timeout
	ver(not j.edificio.puertas.frente.abierta, "y con la puerta del frente cerrada")
	# La madre: atiende y dice la verdad a medias.
	ver(j.hud.reloj.text == "22:00", "22:00: " + j.hud.reloj.text)
	ver(await hasta(func(): return d.llamadas.sonando == "madre_martes", Dia.MADRE_LLAMA + 5.0), "llama la madre")
	ver(d.meta() == Copy.t("martes.obj.madre_suena"), "el objetivo dice que suena")
	j.celular.abrir()
	await charla("martes.mama_atiende", 0, 1)
	await charla("martes.mama_pregunta", 0, 3)
	await charla("martes.mama_resp_medias")
	ver(d.decision("madre") == "medias" and d.conciencia.enfrenta() == 1, "madre: medias, y enfrenta")
	ver(not d.llamadas.callado(), "al cortar vuelve el ambiente")
	ver(await hasta(func(): return d.fase == "mar_fijo", 15.0), "pasa al fijo")
	ver(d.bandeja.estado("mama_martes") == "", "si atendió, no hay mensaje")
	# El fijo: atiende, respiran y cortan.
	ver(d.paso == "suena" and j.hud.reloj.text == "22:50", "22:50: " + j.hud.reloj.text)
	ver(not j.tele.encendida(), "la tele quedó apagada")
	correr(Dia.FIJO_SUENA - 2.0)
	ver(d.llamadas.sonando == "", "todavía no suena")
	ver(await hasta(func(): return d.llamadas.sonando == "fijo_martes", 5.0), "suena el fijo")
	ver(d.texto("fijo") == Copy.t("martes.accion.atender_fijo"), "el fijo ofrece atender")
	parar(Vector3(1.11, 0, 3.7), Vector3(1.18, 1.15, 2.24))
	usar("fijo")
	ver(d.llamadas.callado(), "al atender baja el ambiente")
	await charla("martes.fijo_atiende", 0, 1)
	ver(aviso() == Copy.t("martes.fijo_silencio"), "una respiración: " + aviso())
	ver(not d.sustos.hecho("fijo_corta"), "todavía no cortaron")
	correr(3)
	ver(j.ui.modo == "", "nadie contesta")
	await charla("martes.fijo_hola", 0, 1, 4.0)
	ver(aviso() == Copy.t("martes.fijo_corta"), "cortaron: " + aviso())
	ver(d.sustos.hecho("fijo_corta") and d.datos.sustos.fijo_corta[2] == "real", "queda como susto real")
	ver(d.llamadas.estado("fijo_martes") == "atendida" and d.datos.mar_fijo == "atendio", "atendido")
	ver(not d.llamadas.callado(), "y vuelve el ambiente")
	ver(is_equal_approx(j.musica.sonando().tension, .25), "la música sube después: %s" % j.musica.sonando().tension)
	for id in d.datos.sustos:
		ver(d.datos.sustos[id][2] != "culpa", "ningún susto de culpa el martes: " + id)
	# El cierre: la lista, la mochila y el auto.
	ver(await hasta(func(): return d.paso == "cerrar", Dia.FIJO_SILENCIO + 5.0), "pasa al cierre")
	ver(j.hud.reloj.text == "23:30" and j.tareas.en_cierre, "23:30, con la lista de cierre abierta")
	ver(d.meta() == Copy.t("martes.obj.cerrar"), "objetivo del cierre: " + d.meta())
	parar(Vector3(11.0, 0, 5.2))
	var subidas := [0]
	c.subio.connect(func(): subidas[0] += 1)
	usar("auto_nico")
	ver(subidas[0] == 0 and d.dia == 0, "con la lista sin hacer no se va")
	for id in j.tareas.faltan_cierre():
		j.tareas.resolver(id)
	ver(j.tareas.cierre_listo() and d.meta() == Copy.t("martes.obj.irse"), "lista hecha, falta la mochila: " + d.meta())
	usar("auto_nico")
	ver(
		aviso() == Copy.t("martes.casa_mochila") and d.dia == 0 and j.ui.modo == "",
		"sin la mochila no se va: " + aviso()
	)
	parar(Vector3(7.28, 0, 2.12))
	j.local.abrir_armario(2, true)
	ver(d.texto("mochila") == Copy.t("martes.accion.mochila_llevar"), "la mochila ofrece colgársela")
	usar("mochila")
	await process_frame
	ver(c.mochila_lugar() == "hombro" and j.perro._pegado == j.nico, "mochila al hombro y Chiquito atrás")
	ver(aviso() == Copy.t("martes.obj.auto"), "y sólo queda el auto: " + aviso())
	sin_baul("al cerrar")
	# Con mensajes de otros sin leer, el cierre no dice «tres»; leídos, lo único cerrado son los de Cami.
	ver(not "cierre.martes_mensajes" in dia.cierre(), "con cinco sin leer no dice que son tres")
	for id in d.bandeja.visibles():
		if d.bandeja.estado(id) == "nuevo":
			d.bandeja.marcar(id, "leido")
	ver(d.bandeja.sin_leer() == 0 and d.bandeja.cami_estado() == "cerrados", "leyó todo menos lo de Cami")
	parar(Vector3(11.0, 0, 5.2))
	usar("auto_nico")
	ver(j.ui.modo == "corte" and d._cierre == "relato", "al subir, el pensamiento del día")
	var relato: String = j.ui._relato.text
	for clave in [
		"cierre.martes",
		"cierre.martes_madre_medias",
		"cierre.martes_celular_sergio",
		"cierre.martes_mensajes",
		"cierre.martes_fijo",
		"cierre.martes_perro"
	]:
		ver(Copy.t(clave) in relato, "el cierre dice «%s»" % clave)
	ver(not Copy.t("cierre.martes_madre_ignoro") in relato, "y no lo que no pasó")
	d.seguir()
	ver(d.dia == 1 and d.fase == "mie_turno", "abre el miércoles: " + d.fase)
	var guardado = d.leer()
	ver(guardado != null and guardado.fase == "mie_turno" and guardado.dia == 1, "el día cierra y guarda")
	ver(guardado.datos.decisiones.get("madre") == "medias", "con la decisión")
	ver(guardado.datos.sustos.has("fijo_corta") and guardado.datos.get("mar_fijo") == "atendio", "y el fijo")
	ver(j.perro._modo != "pegado", "el miércoles Chiquito ya no es del martes")
	d.detener()


# --- 2. La madre -------------------------------------------------------------

## [cómo, opción del teléfono o del mensaje, valor esperado, línea del cierre]
const MADRE := [
	["atiende", 0, "medias", "cierre.martes_madre_medias"],
	["atiende", 1, "mentira", "cierre.martes_madre_mentira"],
	["atiende", 2, "ignoro", "cierre.martes_madre_ignoro"],
	["mensaje", 0, "medias", "cierre.martes_madre_medias"],
	["mensaje", 1, "mentira", "cierre.martes_madre_mentira"],
	["nada", -1, "ignoro", "cierre.martes_madre_ignoro"],
]


func madre():
	await nuevo_juego()
	for caso in MADRE:
		a_paso("mar_ventanilla", "madre")
		var rotulo: String = "madre %s/%d" % [caso[0], caso[1]]
		ver(d.decision("madre") == "" and j.celular.prendido(), rotulo + ": llega sin decidir y con el Nokio prendido")
		ver(await hasta(func(): return d.llamadas.sonando == "madre_martes", Dia.MADRE_LLAMA + 5.0), rotulo + ": suena")
		if caso[0] == "atiende":
			j.celular.abrir()
			await charla("martes.mama_atiende")
			await charla("martes.mama_pregunta", caso[1], 3)
			match caso[1]:
				0:
					await charla("martes.mama_resp_medias")
				1:
					await charla("martes.mama_resp_mentira", 0, 1)
				_:
					await charla("martes.mama_resp_cortar")
			ver(d.llamadas.estado("madre_martes") == "atendida", rotulo + ": atendida")
		else:
			ver(await hasta(func(): return d.llamadas.sonando == "", 25.0), rotulo + ": deja de sonar")
			ver(d.llamadas.estado("madre_martes") == "perdida" and d.decision("madre") == "", rotulo + ": perdida")
			ver(
				await hasta(func(): return d.bandeja.estado("mama_martes") == "nuevo", 15.0),
				rotulo + ": entra el mensaje"
			)
			ver(j.hud.reloj.text == "22:04", rotulo + ": a las 22:04, " + j.hud.reloj.text)
			ver(d.bandeja.respuestas("mama_martes").size() == 2, rotulo + ": con dos respuestas")
			if caso[0] == "mensaje":
				ver(d.bandeja.responder("mama_martes", caso[1]), rotulo + ": contesta")
				var vuelta: String = "mama_martes_" + caso[2]
				ver(d.bandeja.estado(vuelta) == "", rotulo + ": ella tarda en contestar")
				ver(await hasta(func(): return d.bandeja.estado(vuelta) == "nuevo", 30.0), rotulo + ": y contesta")
				ver(d.bandeja.texto(vuelta) == Copy.t("sms." + vuelta), rotulo + ": lo del guion")
		if caso[0] != "nada":
			ver(d.decision("madre") == caso[2], rotulo + ": queda %s (%s)" % [caso[2], d.decision("madre")])
		ver(await hasta(func(): return d.fase == "mar_fijo", 60.0), rotulo + ": el tramo sigue solo")
		if caso[0] == "nada":
			ver(d.decision("madre") == "", rotulo + ": la decisión sigue abierta hasta el cierre")
		# Hasta el cierre, sin tocar nada más.
		ver(await jugar_hasta(func(): return j.ui.modo == "corte" or d.dia == 1, {}), rotulo + ": llega al cierre")
		ver(d.decision("madre") == caso[2], rotulo + ": al cierre vale %s (%s)" % [caso[2], d.decision("madre")])
		ver(d.conciencia.enfrenta() == (1 if caso[2] == "medias" else 0), rotulo + ": enfrenta sólo con la verdad")
		var claves: Array = d._dias[0].cierre()
		ver(caso[3] in claves, rotulo + ": el cierre lleva %s: %s" % [caso[3], claves])
		for otra in ["cierre.martes_madre_medias", "cierre.martes_madre_mentira", "cierre.martes_madre_ignoro"]:
			ver(otra == caso[3] or not otra in claves, rotulo + ": y no " + otra)
		ver(j.ui.modo == "corte" and Copy.t(caso[3]) in j.ui._relato.text, rotulo + ": y se lee en el relato")
		soltar_pantallas()
		ver(d.dia == 1, rotulo + ": el día cierra")


# --- 3. El fijo sin atender --------------------------------------------------


func fijo_sin_atender():
	a_paso("mar_fijo", "suena")
	ver(await hasta(func(): return d.llamadas.sonando == "fijo_martes", Dia.FIJO_SUENA + 3.0), "sin atender: suena")
	ver(await hasta(func(): return d.llamadas.sonando == "", 20.0), "para solo, a los ocho timbres")
	ver(d.llamadas.estado("fijo_martes") == "perdida" and d.paso == "suena", "perdida, y el paso sigue")
	ver(aviso() == Copy.t("martes.fijo_paro"), "Nico lo dice: " + aviso())
	correr(Dia.FIJO_INSISTE - 5.0)
	ver(d.llamadas.sonando == "", "noventa segundos de silencio")
	ver(await hasta(func(): return d.llamadas.sonando == "fijo_martes", 10.0), "vuelve a sonar")
	ver(await hasta(func(): return d.paso == "cerrar", 30.0), "si tampoco atiende, el tramo sigue")
	ver(d.datos.get("mar_fijo") == "perdido" and not d.sustos.hecho("fijo_corta"), "queda para el miércoles")
	ver(not "cierre.martes_fijo" in d._dias[0].cierre(), "y el cierre no lo cuenta")
	# La segunda vez sí atiende.
	a_paso("mar_fijo", "suena")
	await hasta(func(): return d.llamadas.sonando == "fijo_martes", Dia.FIJO_SUENA + 3.0)
	await hasta(func(): return d.llamadas.sonando == "", 20.0)
	ver(await hasta(func(): return d.llamadas.sonando == "fijo_martes", Dia.FIJO_INSISTE + 5.0), "segundo llamado")
	usar("fijo")
	await charla("martes.fijo_atiende")
	await charla("martes.fijo_hola", 0, 1, 8.0)
	ver(d.datos.get("mar_fijo") == "atendio" and d.sustos.hecho("fijo_corta"), "atendido a la segunda")
	ver("cierre.martes_fijo" in d._dias[0].cierre(), "y el cierre lo cuenta")


# --- 4. Lo que se resuelve solo ----------------------------------------------


func solo():
	# El número: sin hablar con Sergio, a los 420 s el Nokio queda prendido igual.
	a_paso("mar_caja", "numero")
	parar(Entrada.PIE)
	ver(not j.celular.prendido(), "número: llega apagado")
	correr(Dia.TOPES.numero[1] + 2.0)
	ver(j.celular.prendido() and d.datos.get("nokio_prendio") == "sergio", "se prende a la fuerza")
	ver(d.fase == "mar_tormenta", "y el día sigue: " + d.fase)
	ver("cierre.martes_celular_sergio" in d._dias[0].cierre(), "el cierre dice por qué lo prendió")
	# Si ya lo había prendido él, Sergio sólo pide el número.
	a_paso("mar_caja", "numero")
	j.celular.prender()
	con_sergio()
	await charla("martes.sergio_numero", 0, 1)
	ver(d.fase == "mar_tormenta" and d.datos.get("nokio_prendio") == "solo", "prendido por su cuenta")
	ver(not "cierre.martes_celular_sergio" in d._dias[0].cierre(), "y el cierre no lo dice")
	# El vidrio, otro día.
	a_paso("mar_caja", "parabrisas")
	ver(await hasta(func(): return d._dias[0]._hecho.has("pide"), 60.0), "vidrio: llega don Oscar")
	ver(await hasta(func(): return d.paso == "numero", Dia.TOPES.parabrisas[1]), "si no lo hace, sigue")
	parar(Entrada.PIE)
	correr(.3)
	ver(aviso() == Copy.t("martes.sergio_vidrio"), "Sergio: " + aviso())
	ver(not d.datos.get("mar_parabrisas", false) and not d.vidrio.activo, "sin vidrio limpio")
	# El armario: si no la guarda, la mochila sigue al hombro y Chiquito con él.
	a_paso("mar_surtidor", "armario")
	parar(Entrada.PIE)
	correr(Dia.EMPUJON + 1.0)
	ver(aviso() == Copy.t("martes.empuja.armario"), "armario: a los 240 s Sergio empuja: " + aviso())
	correr(Dia.TOPES.armario[1] - Dia.EMPUJON)
	ver(d.paso == "cargar" and c.mochila_lugar() == "hombro", "a los 420 s sigue, con la mochila al hombro")
	ver(j.perro._pegado == j.nico, "y Chiquito pegado")
	# Pasarse con el gatillo.
	d.datos.mar_dicho = {"anibal_saluda": true, "sergio_surtidor": true}
	parar(Vector3(3.18, 0, -8.29), Vector3(3, 1.21, -10))
	usar("surtidor2")
	usar("surtidor2")
	await hasta(func(): return d._dias[0]._pesos >= 21.5, 40.0)
	usar("surtidor2")
	ver(d.datos.get("mar_pasado", false) and aviso() == Copy.t("martes.nico_pasado"), "se pasó: " + aviso())
	ver(d.texto("surtidor2") == Copy.t("martes.accion.colgar"), "y sólo queda colgar")
	d.detener()


# --- 5. Ni baúl ni pala ------------------------------------------------------


func textos_sin_baul():
	var prohibidas := RegEx.create_from_string("(?i)\\b(ba[uú]l(es)?|palas?)\\b")
	var revisados := 0
	for clave in Copy.textos:
		var del_martes: bool = (
			clave.begins_with("martes.")
			or clave.begins_with("prologo.")
			or clave.begins_with("cierre.martes")
			or clave.begins_with("sms.mama_")
			or clave.begins_with("sms.red_")
			or clave == "sms.sergio_martes"
		)
		if not del_martes:
			continue
		revisados += 1
		var texto: String = Copy.textos[clave]
		ver(prohibidas.search(texto) == null, "«%s» nombra lo que el martes no nombra: %s" % [clave, texto])
		if clave.begins_with("sms.mama_"):
			# Sin tildes ni signos de apertura, a propósito. La firma es lo único que lleva.
			var cuerpo: String = texto.trim_suffix("Mamá")
			ver(not RegEx.create_from_string("[áéíóú¿¡]").search(cuerpo), "«%s» va sin tildes" % clave)
	ver(revisados > 100, "se revisaron los textos del martes: %d" % revisados)
