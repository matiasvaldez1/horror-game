extends "res://pruebas/arnes_dias.gd"
## El primer turno completo, el cobro desde ambos lados de la caja, reanudaciones y las ramas del teléfono.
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
	parar(Vector3(-.2, 0, -.9), Vector3(.3, 1.4, 1.45))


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
	await explorar()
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
	ver(not j.hud.objetivo.visible, "sin objetivo sobre la película")
	var visto := []
	var t := 0.0
	while j.ui.modo == "plano" and t < 40.0:
		j.tick(PASO)
		t += PASO
		if aviso() != "" and not aviso() in visto:
			visto.append(aviso())
	ver(absf(t - Entrada.FIN) < 1.0, "la apertura dura lo previsto: %.1f" % t)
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
	var h = j.hud
	ver(h.objetivo.visible and h.objetivo.text == Copy.t("martes.obj.llegada"), "objetivo al recuperar el control")
	ver(
		h.objetivo.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT and h.objetivo.position.y < 40,
		"arriba a la derecha"
	)
	ver(h.objetivo.position.y < h.atajo.position.y, "el atajo queda abajo")
	ver(aviso() != h.objetivo.text and h.cola.is_empty(), "sin duplicarlo en los subtítulos")
	h.subtitulos = false
	h.aviso("Un ruido afuera.", 4.0)
	correr(7.)
	ver(
		h.objetivo.visible and h.objetivo.text == d.indicador() and aviso() != h.objetivo.text,
		"persiste al vencer el aviso y sin subtítulos"
	)
	h.subtitulos = true
	d.ronda()
	j.tick(PASO)
	ver(not h.objetivo.visible and Copy.t("martes.obj.llegada_detalle") in h.parrafo.text, "Tab conserva el detalle")
	j.cerrar()
	j.tick(PASO)
	ver(h.objetivo.visible and h.objetivo.text == d.indicador(), "vuelve al cerrar la libreta")
	ver(not j.celular.prendido(), "el Nokio arranca apagado")
	j.tareas.leer()
	ver(j.hud.parrafo.text == Copy.t("lista.primer_turno"), "el papel coincide con el turno")
	j.cerrar()
	# El único que da instrucciones es Sergio. El surtidor espera al cliente.
	con_sergio()
	correr(.5)
	ver(not en_dialogo() and d.texto("sergio") == Copy.t("accion.hablar"), "pasar cerca no toma la cámara")
	usar("sergio")
	await charla("martes.sergio_inicio")
	ver(d.paso == "cargar", "del saludo al cliente sin recados")
	usar("surtidor2")
	ver(not dia._hecho.has("cargando"), "no se puede cargar antes de que estacione")
	parar(Vector3(3.18, 0, -8.29), Vector3(3, 1.21, -10))
	await charla("martes.anibal_saluda", 0, 1, 50.0)
	ver(d.texto("surtidor2") == Copy.t("martes.accion.cargar"), "monto y combustible en el surtidor")
	usar("surtidor2")
	correr(2)
	ver(h.objetivo.text == Copy.t("martes.obj.cargando") and aviso() != h.objetivo.text, "cambia durante la carga")
	ver(dia._pesos > 0 and dia._pesos < Dia.CARGA and j.playa._en_uso.visible, "despacha")
	usar("surtidor2")
	ver(await hasta(func(): return d.paso == "cobrar", 5.0), "una carga con corte automático")
	ver(dia._pesos == Dia.CARGA and not j.playa._en_uso.visible, "corta en veinte y cuelga")
	ver(j.objetos.mano == null and m.importe == 0, "no aparece plata afuera")
	ver(d.elenco.estado == "camina", "el cliente entra a pagar")
	usar("caja")
	ver(not m.marcado, "la caja no cobra antes de que llegue")
	parar(Vector3(-.16, 0, 3.72), Vector3(-.5, 1.27, 2.5))
	ver(await hasta(func(): return m.pago_en_caja, 15.0), "llega hasta la caja")
	ver(j.gente.posicion(Dia.ANIBAL).distance_to(d.elenco.CAJA) < .2, "Aníbal del lado del público")
	ver(j.edificio.puertas.frente.abierta, "abrió la puerta")
	ver(m.importe == Dia.VENTA and m.pago == Dia.BILLETE and m.vuelto == 3000, "veinte, cincuenta y treinta")
	ver(m.billete.visible and m.billete.freeze and m.billete.position.z > 1.93, "billete en el mostrador")
	ver(m.en_bandeja().is_empty() and j.objetos.mano == null, "sin objetos en la mano ni en la bandeja")
	ver(d.texto("caja") == Copy.t("martes.accion.cobrar"), "la caja avisa el vuelto")
	usar("caja")
	usar("cajon")
	ver(m.cobrado() and not m.billete.visible and m.vuelto_dado, "el cobro es único y completo")
	ver(await hasta(func(): return d.paso == "sergio_se_va", 4.0), "sin otro cliente")
	ver(d.elenco.estado == "vuelve" and m.importe == 0 and not m.cajon_abierto, "el cliente vuelve al auto")
	await charla("martes.sergio_fijo")
	ver(d.elenco._sergio_sale and not j.tele.encendida(), "sale por el frente y apaga la tele")
	ver(j.celular.prendido() and "sergio" in j.celular.contactos(), "el teléfono queda listo")
	await create_timer(.7).timeout
	ver(await hasta(func(): return d.paso == "madre", 30.0), "y Nico queda solo")
	ver(not dia._sergio(), "sin Sergio")
	ver(d.bandeja.sin_leer() == 5 and d.bandeja.cami_visible(), "cinco mensajes y la fila de Cami")
	await create_timer(.7).timeout
	ver(not j.edificio.puertas.frente.abierta, "la puerta queda cerrada")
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
	parar(Vector3(1.11, 0, 3.7), Vector3(1.18, 1.15, 2.54))
	usar("fijo")
	ver(d.llamadas.callado(), "al atender baja el ambiente")
	await charla("martes.fijo_atiende", 0, 1)
	ver(aviso() == Copy.t("martes.fijo_silencio"), "una respiración: " + aviso())
	usar("fijo")
	ver(j.rotulo(j.blanco) == "" and j.hud.prompt.text == "", "el tubo ya descolgado no se ofrece otra vez")
	ver(aviso() == Copy.t("martes.fijo_silencio"), "usar otra vez el fijo no interrumpe la llamada")
	ver(not d.sustos.hecho("fijo_corta"), "todavía no cortaron")
	correr(3)
	ver(j.ui.modo == "", "nadie contesta")
	await charla("martes.fijo_hola", 0, 1, 4.0)
	ver(aviso() == Copy.t("martes.fijo_corta"), "cortaron: " + aviso())
	ver(d.sustos.hecho("fijo_corta") and d.datos.sustos.fijo_corta[2] == "real", "queda como susto real")
	ver(d.llamadas.estado("fijo_martes") == "atendida" and d.datos.mar_fijo == "atendio", "atendido")
	ver(not d.llamadas.callado(), "y vuelve el ambiente")
	ver(d.llamadas.linea_atendida == "", "la línea queda libre al cortar")
	ver(is_equal_approx(j.musica.sonando().tension, .25), "la música sube después: %s" % j.musica.sonando().tension)
	for id in d.datos.sustos:
		ver(d.datos.sustos[id][2] != "culpa", "ningún susto de culpa el martes: " + id)
	# El cierre: contar y subir al auto.
	ver(await hasta(func(): return d.paso == "cerrar", Dia.FIJO_SILENCIO + 5.0), "pasa al cierre")
	ver(j.hud.reloj.text == "23:30" and j.tareas.en_cierre, "23:30, con la lista de cierre abierta")
	ver(j.tareas.faltan_cierre() == ["contar"], "la lista de hoy no pide otros trámites")
	ver(d.meta() == Copy.t("martes.obj.cerrar"), "objetivo del cierre: " + d.meta())
	parar(Vector3(11.0, 0, 5.2))
	var subidas := [0]
	c.subio.connect(func(): subidas[0] += 1)
	usar("auto_nico")
	ver(subidas[0] == 0 and d.dia == 0, "con la lista sin hacer no se va")
	parar(Vector3(-.16, 0, 3.72), Vector3(-.5, 1.27, 2.5))
	usar("cajon")
	correr(.5)
	ver(j.tareas.cierre_listo() and d.meta() == Copy.t("martes.obj.auto"), "contar alcanza para cerrar")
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
	var lineas := PackedStringArray()
	for clave in ["cierre.martes_madre_medias", "cierre.martes_mensajes", "cierre.martes_fijo"]:
		lineas.append(Copy.t(clave))
	ver(relato == "\n\n".join(lineas), "el cierre termina en la llamada sin recapitular el turno")
	ver(not Copy.t("cierre.martes_madre_ignoro") in relato, "y no lo que no pasó")
	d.seguir()
	ver(d.dia == 1 and d.fase == "mie_turno", "abre el miércoles: " + d.fase)
	var guardado = d.leer()
	ver(guardado != null and guardado.fase == "mie_turno" and guardado.dia == 1, "el día cierra y guarda")
	ver(guardado.datos.decisiones.get("madre") == "medias", "con la decisión")
	ver(guardado.datos.sustos.has("fijo_corta") and guardado.datos.get("mar_fijo") == "atendio", "y el fijo")
	ver(j.perro._modo != "pegado", "el miércoles Chiquito ya no es del martes")
	ver("bano" in j.tareas.faltan_cierre(), "el miércoles vuelve la lista habitual")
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
	ver(d.llamadas.sonando == "", "pausa entre llamadas")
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
	# Dejar una charla abierta hasta que venza tampoco deja el ambiente bajo por el resto del turno.
	a_paso("mar_fijo", "suena")
	await hasta(func(): return d.llamadas.sonando == "fijo_martes", Dia.FIJO_SUENA + 3.0)
	usar("fijo")
	correr(d.CHARLA_TOPE + 1.0)
	ver(not d.llamadas.callado() and d.llamadas.linea_atendida == "", "cuelga aunque Nico no responda")
	a_paso("mar_ventanilla", "madre")
	await hasta(func(): return d.llamadas.sonando == "madre_martes", Dia.MADRE_LLAMA + 3.0)
	j.celular.abrir()
	correr(d.CHARLA_TOPE + Dia.MADRE_SMS + 2.0)
	ver(not d.llamadas.callado() and d.bandeja.estado("mama_martes") != "", "si la charla vence, queda el SMS")


# --- 4. Qué espera mientras Nico explora y qué se resuelve solo ----------------


func explorar():
	await empezar_martes(false)
	parar(Entrada.PIE)
	correr(300.0)
	ver(d.paso == "llegada" and d.elenco.auto_actual == null, "sin saludar no llega la camioneta")
	d.guardar()
	await retomar()
	con_sergio()
	usar("sergio")
	await charla("martes.sergio_inicio")
	parar(Entrada.PIE)
	correr(300.0)
	ver(d.paso == "cargar" and dia._hay(Dia.ANIBAL) and dia._pesos == 0.0, "sin despachar el cliente espera")
	parar(Vector3(3.18, 0, -8.29))
	await charla("martes.anibal_saluda")
	usar("surtidor2")
	ver(await hasta(func(): return m.pago_en_caja, 30.0), "al volver todavía se puede despachar")
	correr(300.0)
	ver(d.paso == "cobrar" and m.billete.visible and not m.cobrado(), "sin cobrar el billete sigue ahí")
	d.ir("mar_fijo", true, {"paso": "cerrar"})
	parar(Entrada.PIE)
	correr(300.0)
	ver(d.paso == "cerrar" and not j.tareas.cierre.contar and j.ui.modo == "", "no se cuenta al esperar")
	usar("caja")
	correr(.5)
	await retomar()
	correr(300.0)
	ver(d.paso == "cerrar" and j.tareas.cierre.contar and j.ui.modo == "", "al retomar falta subir al auto")
	usar("auto_nico")
	ver(d._cierre == "relato", "subir al auto cierra el martes")
	d.detener()


func solo():
	a_paso("mar_caja", "cobrar")
	ver(m.pago_en_caja and dia._hay(Dia.ANIBAL), "al saltar Aníbal espera adentro")
	ver(not j.objetos.es_objeto(m.billete), "el billete no se puede tirar")
	j.usar(m.billete)
	ver(m.cobrado(), "también se puede apuntar a la plata")
	a_paso("mar_caja", "cobrar")
	usar("cajon")
	ver(m.cobrado(), "también se cobra desde el cajón")
	correr(2.0)
	ver(d.paso == "sergio_se_va", "el cobro termina")
	await empezar_martes(false)
	d.ir("mar_caja", true)
	d.guardar()
	await retomar()
	ver(d.paso == "cobrar" and m.pago_en_caja and m.billete.visible, "retoma con la plata en el mostrador")
	usar(Dia.ANIBAL)
	ver(m.cobrado() and j.objetos.mano == null, "mirar al cliente también permite cobrar")
	correr(2)
	await retomar()
	ver(d.paso == "sergio_se_va" and m.importe == 0, "al retomar no se cobra dos veces")
	parar(Entrada.PIE)
	correr(Dia.TOPES.sergio_se_va[1] + 1.0)
	ver(j.celular.prendido() and d.paso == "madre", "aunque Nico se aleje el teléfono queda listo")
	# Una partida vieja que ya cobró no debe volver a cobrar por el mismo auto.
	var vieja: Dictionary = d.leer()
	vieja.fase = "mar_caja"
	vieja.paso = "vuelto"
	var cfg := ConfigFile.new()
	cfg.set_value("campana", "partida", vieja)
	ver(cfg.save(d.archivo()) == OK, "partida del paso anterior")
	await retomar()
	ver(d.paso == "sergio_se_va" and m.importe == 0, "el vuelto viejo ya está saldado")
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
	ver(revisados > 45, "se revisaron los textos del martes: %d" % revisados)
