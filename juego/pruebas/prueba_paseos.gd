extends "res://pruebas/arnes_dias.gd"
## Los paseos de la 4.1 (paseos.gd). Lo que tiene que valer:
## nada de lo que se puso corta una visual, la fuga del auto gris, su pasillo ni el cruce de doña Irma;
## el portillo arranca cerrado, se abre con la tecla y cede solo al que lo empuja caminando;
## se llega al mirador por la huella y se vuelve por la vuelta con el motor de Nico, sin trabarse;
## los dos asientos sientan, y desde el banco se ve el auto gris de la banquina sin espantarlo;
## cada hallazgo se alcanza apuntando, dice su línea, cuenta una sola vez, queda anotado en «Cosas mías»
## y viaja con la partida; los límites nuevos tienen su línea;
## y con Nico sentado en el mirador el director sigue: cada tramo termina solo, las pistas llegan y el
## fijo del martes suena, se anuncia y se pierde sin que nadie baje.
const Relieve = preload("res://relieve.gd")
const Paseos = preload("res://paseos.gd")
const Acecho = preload("res://acecho.gd")
const Afueras = preload("res://afueras.gd")
const Datos = preload("res://paseos_datos.gd")
## Dónde se para Nico a mirar cada cosa: (x, z).
const PARADAS := {
	"herradura": Vector2(-16.9, .5),
	"nido": Vector2(-28.6, 1.3),
	"mojon": Vector2(-64.9, 4.3),
	"bebedero": Vector2(-80.8, 3.0),
	"marca": Vector2(-78.7, 9.6),
	"arado": Vector2(-67.6, -53.6),
	"tranquera": Vector2(-85.7, -73.6),
	"banco": Vector2(-64.9, 3.6),
	"piedra": Vector2(-83.4, -4.6),
}
## Los tramos que se dejan correr con Nico sentado en el mirador.
const TRAMOS_MIRADOR := ["mar_surtidor", "mar_fijo", "mie_noche", "jue_corte", "vie_sola"]
const SIN_PISTA := 100.0
var p
var r


func pararse(q: Vector2):
	j.nico.position = p.pie(q.x, q.y) + Vector3.UP * .05
	j.nico.velocity = Vector3.ZERO
	j.cercania.barrer()
	await physics_frame
	await physics_frame


## Para Nico en `desde`, lo hace mirar a `hacia` y devuelve lo que toca su mirada.
func apuntar(desde: Vector2, hacia: Vector3):
	await pararse(desde)
	var n = j.nico
	var rumbo: Vector3 = hacia - (n.position + Vector3.UP * n.altura)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	for k in 3:
		await physics_frame
	j.blanco = n.apuntar(j.objetos.mano)
	j.pista()
	return j.blanco


## Nico camina hacia `meta` con su propio motor. Devuelve si llegó y en cuántos segundos.
func andar(meta: Vector2, tope := 30.0, velocidad := 2.04) -> Array:
	var n = j.nico
	var paso := 1.0 / Engine.physics_ticks_per_second
	var s := 0.0
	for i in int(tope / paso):
		var falta := Vector2(meta.x - n.position.x, meta.y - n.position.z)
		if falta.length() < .3:
			return [true, s]
		n.rotation.y = atan2(-falta.x, -falta.y)
		n._desplazar(paso, Vector3(0, 0, -1), velocidad)
		await physics_frame
		s += paso
	return [false, s]


func recorrer(nodos: Array, al_reves := false) -> Array:
	var lista := nodos.duplicate()
	if al_reves:
		lista.reverse()
	var total := 0.0
	for nodo: Vector3 in lista:
		var paso: Array = await andar(Vector2(nodo.x, nodo.y))
		total += paso[1]
		if not paso[0]:
			return [false, total, nodo]
	return [true, total, Vector3.ZERO]


func aviso() -> String:
	return j.hud.texto.text


func sentarse(id: String) -> bool:
	var zona: Area3D = p.zonas[id]
	var visto = await apuntar(PARADAS[id], zona.global_position)
	ver(visto == zona, "el asiento «%s» se alcanza apuntando (%s)" % [id, visto])
	j.usar(zona)
	await create_timer(.9).timeout
	return j.descanso.silla == "pa_" + id and j.nico.sentado


func levantarse():
	j.descanso._levantar()
	await create_timer(.9).timeout


## Deja correr un tramo entero con Nico sentado en el banco del mirador. Devuelve una línea de informe.
func tramo_en_el_mirador(tramo: String) -> String:
	var i: int = DiasDev.fila(tramo)
	saltar(i)
	ver(d.fase == tramo, "salto a " + tramo)
	ver(await sentarse("banco"), "en %s Nico se sienta en el mirador" % tramo)
	var dia: int = Tramos.dia(tramo)
	var tope_total := tiempo_del_tramo(tramo)
	var t := 0.0
	var mudo := 0.0
	var peor := 0.0
	var visto := ""
	var visto_t := 0.0
	var habladas: int = d.habladas
	var pistas := {}
	var sono_fijo := false
	var anuncio_fijo := false
	var perdida := false
	var pasos := {d.paso: true}
	var auto_espantado := false
	var auto_parado := false
	while t < tope_total and d.activo and d.fase == tramo and d.dia == dia and d.final == "":
		j.tick(PASO)
		t += PASO
		var texto := aviso()
		var nueva: bool = texto != "" and (texto != visto or j.hud.tiempo > visto_t + .5)
		if j.hud.objetivo.visible and j.hud.objetivo.text != "":
			pistas[j.hud.objetivo.text] = true
			nueva = true
		if d.habladas != habladas:
			nueva = true
		habladas = d.habladas
		visto = texto
		visto_t = j.hud.tiempo
		if texto != "":
			pistas[texto] = true
		mudo = 0.0 if nueva else mudo + PASO
		peor = maxf(peor, mudo)
		pasos[d.paso] = true
		if d.llamadas.sonando_en() == "fijo":
			sono_fijo = true
			if j.hud.objetivo.text == Copy.t("martes.obj.suena_fijo") and texto != j.hud.objetivo.text:
				anuncio_fijo = true
		if d.llamadas.estado("fijo_martes") == "perdida":
			perdida = true
		if j.acecho.estado == "banquina":
			auto_parado = true
			if j.nico.position.distance_to(Acecho.ENFRENTE) < Acecho.HUYE:
				auto_espantado = true
		if j.ui.modo in ["dialogo", "corte"]:
			soltar_pantallas()
		if int(t / 5.0) != int((t - PASO) / 5.0) and d.fase == tramo:
			ver(d.meta() != "", "objetivo vacío en %s / %s con Nico en el mirador" % [tramo, d.paso])
	var termino: bool = d.fase != tramo or d.dia != dia or d.final != ""
	if tramo == "mar_surtidor":
		ver(not termino and d.paso == "llegada", "Sergio espera a Nico mientras está en el mirador")
	elif tramo == "mar_fijo":
		ver(not termino and d.paso == "cerrar" and not j.tareas.cierre.contar, "desde el mirador no se cierra la caja")
	else:
		ver(termino, "%s termina solo con Nico en el mirador (%.0f s; quedó en %s)" % [tramo, tope_total, d.paso])
	ver(peor <= SIN_PISTA, "%s: con Nico en el mirador pasan %.0f s sin una pista" % [tramo, peor])
	ver(pistas.size() >= 1, "%s: al mirador no llegó ninguna pista" % tramo)
	ver(not auto_espantado, "%s: sentarse en el mirador espantó al auto gris" % tramo)
	if tramo == "mar_fijo":
		ver(sono_fijo, "el fijo del martes suena con Nico en el mirador")
		ver(anuncio_fijo, "y al mirador llega el aviso de que suena")
		ver(perdida, "y se pierde sin que nadie baje")
	if tramo == "mie_noche":
		ver(auto_parado, "el miércoles a la noche el auto gris para enfrente con Nico en el mirador")
	soltar_pantallas()
	j.dejar_asiento()
	return "%s %.0f s, %d pasos, %d pistas, peor silencio %.0f s" % [tramo, t, pasos.size(), pistas.size(), peor]


func probar():
	await escena()
	# Es una prueba de la campaña: los días corren con su puesta.
	d.set_meta(&"puesta", true)
	await campana(j)
	soltar_pantallas()
	p = j.afueras.get("paseos")
	r = j.afueras.relieve
	if not Paseos.pedidos():
		# Sin relieve (o con --sin-paseos) no hay nada armado y el portillo es el del relieve.
		ver(p == null, "apagados, no hay paseos armados")
		var hay := false
		for a in get_nodes_in_group("interactivos"):
			if str(a.get_meta("id", "")).begins_with("pa_"):
				hay = true
		ver(not hay, "ni zonas de los paseos")
		ver(not j.descanso.extras.has("pa_banco"), "ni sus asientos")
		d.detener()
		await j.apagar_audio_de_prueba()
		borrar_temporales()
		print("PASEOS | apagados | errores=", fallos)
		quit(1 if fallos else 0)
		return
	ver(p != null and r != null, "los paseos están armados")
	if p == null:
		quit(1)
		return

	# Desde las dos orillas de la curva la flecha debe señalar el camino que vuelve al portillo.
	var caras := 0
	for cartel in p.find_children("*", "Label3D", true, false):
		if cartel.text != Copy.t("paseos.cartel.estacion"):
			continue
		var hacia: Vector3 = cartel.global_basis.x
		if cartel.global_basis.z.z < 0:
			hacia = -hacia
		var siguiente := Vector2(Relieve.VUELTA[1].x, Relieve.VUELTA[1].y)
		ver(
			Vector2(hacia.x, hacia.z).dot(Paseos.POSTE_VUELTA.direction_to(siguiente)) > .99,
			"la flecha sigue la vuelta"
		)
		caras += 1
	ver(caras == 2, "la vuelta se lee desde la playita y desde la vega")

	# 1. Lo que se puso: nada corta una visual ni cae donde no debe, y todo queda lejos del auto gris.
	ver(p.vedadas.is_empty(), "nada quedó afuera por cortar una visual: %s" % [p.vedadas])
	var malas := []
	for pieza in p.piezas:
		var q := Vector2(pieza[1].x, pieza[1].z)
		# Los postes del portillo son los que dejó el relieve.
		if pieza[0] == "poste del portillo":
			continue
		if r.tapa(q, pieza[2], pieza[3]) != "" or Relieve.PASILLO_AUTO.has_point(q) or Relieve.CRUCE_IRMA.has_point(q):
			malas.append(pieza[0])
		# Por la vidriera de la caja nada pasa de 2,9°.
		var desde_caja := Vector2(q.x + .16, q.y - 3.72)
		var rumbo := rad_to_deg(atan2(desde_caja.x, -desde_caja.y))
		var angulo := rad_to_deg(atan2(pieza[1].y + pieza[2] - 1.6, desde_caja.length()))
		if rumbo > -16.0 and rumbo < 34.0 and angulo > 2.9:
			malas.append(pieza[0] + " (vidriera)")
	ver(
		malas.is_empty(),
		"ninguna pieza corta una visual, la fuga, el pasillo del auto ni el cruce de Irma: %s" % [malas]
	)
	ver(p.piezas.size() > 60, "hay piezas puestas: %d" % p.piezas.size())
	for id in ["portillo", "herradura", "nido", "mojon", "bebedero", "marca", "arado", "tranquera", "banco", "piedra"]:
		ver(p.zonas.has(id), "está la zona «%s»" % id)
		if not p.zonas.has(id):
			quit(1)
			return
		ver(j.rotulo(p.zonas[id]) != "", "«%s» tiene su prompt" % id)
	var cerca_del_auto := INF
	for id in PARADAS:
		var q: Vector2 = PARADAS[id]
		cerca_del_auto = minf(cerca_del_auto, Vector2(q.x - Acecho.ENFRENTE.x, q.y - Acecho.ENFRENTE.z).length())
		ver(j.afueras.dentro(Vector3(q.x, 0, q.y)), "la parada de «%s» es lugar que se pisa" % id)
	ver(cerca_del_auto > Acecho.HUYE + 2.0, "mirar un hallazgo no espanta al auto gris (%.1f m)" % cerca_del_auto)
	ver(p.cinta != null and p.cinta.mesh.get_surface_count() == 1, "el piso de las huellas es una sola malla")
	ver(
		p.cinta.material_override == j.afueras._material_pueblo(),
		"con el material del terreno (ningún sombreador nuevo)"
	)
	var mallas_propias := 0
	for m in p.find_children("*", "MeshInstance3D", true, false):
		mallas_propias += 1
	ver(mallas_propias <= 4, "los paseos suman pocas mallas propias: %d" % mallas_propias)
	var luces: int = p.find_children("*", "Light3D", true, false).size()
	ver(luces == 0, "ni una luz")

	# 2. El portillo: cerrado, se abre y se cierra con la tecla, y cede al que lo empuja.
	await physics_frame
	ver(not p.abierto and absf(p.hoja.rotation.y) < .01, "el portillo arranca cerrado")
	var hoja = await apuntar(Vector2(-16.6, -.6), p.zonas.portillo.global_position)
	ver(hoja == p.zonas.portillo, "el portillo se alcanza apuntando desde el playón (%s)" % hoja)
	ver(j.rotulo(p.zonas.portillo) == Copy.t("paseos.accion.portillo_abrir"), "ofrece abrirlo")
	j.usar(p.zonas.portillo)
	await create_timer(1.6).timeout
	ver(
		p.abierto and absf(p.hoja.rotation.y - Paseos.APERTURA) < .02,
		"se abre hacia el campo: %.2f" % p.hoja.rotation.y
	)
	ver(j.rotulo(p.zonas.portillo) == Copy.t("paseos.accion.portillo_cerrar"), "y ofrece cerrarlo")
	ver(d.datos.get("paseos", {}).get("portillo", false), "queda anotado en la partida")
	# Lo de los paseos viaja con la partida: el portillo abierto y un hallazgo, en el archivo guardado.
	var herradura = await apuntar(PARADAS.herradura, p.zonas.herradura.global_position)
	ver(herradura == p.zonas.herradura, "la herradura se alcanza apuntando desde el playón (%s)" % herradura)
	j.usar(p.zonas.herradura)
	ver(p.cuenta() == "1/6", "la herradura cuenta: " + p.cuenta())
	var guardado = d.leer()
	var en_disco: Dictionary = guardado.datos.get("paseos", {}) if guardado != null else {}
	ver(en_disco.get("portillo", false), "el portillo abierto está en la partida guardada")
	ver(en_disco.get("hallazgos", {}).has("herradura"), "y la herradura también: %s" % [en_disco])
	j.usar(p.zonas.portillo)
	await create_timer(1.6).timeout
	ver(not p.abierto and absf(p.hoja.rotation.y) < .02, "se cierra")
	await pararse(Vector2(-15.5, -.5))
	var cruce: Array = await andar(Vector2(-22.5, .5), 12.0)
	ver(cruce[0], "caminando contra la hoja cerrada, cede y se pasa (%.1f s)" % cruce[1])
	ver(p.abierto, "y queda abierto")
	await create_timer(1.4).timeout
	ver(p.hoja.rotation.y > 1.5, "abrió para el lado del campo, lejos del que empuja")
	j.usar(p.zonas.portillo)
	await create_timer(1.6).timeout
	await pararse(Vector2(-21.5, -.3))
	cruce = await andar(Vector2(-15.5, -.5), 12.0)
	ver(cruce[0] and p.abierto, "de vuelta también cede (%.1f s)" % cruce[1])
	await create_timer(1.4).timeout
	ver(p.hoja.rotation.y < -1.5, "y abre para el lado del playón")

	# 3. Se llega y se vuelve: la subida, el banco, la bajada, la vega, la piedra y la vuelta.
	await pararse(Vector2(Relieve.PORTILLO.x + 1.5, Relieve.PORTILLO.y))
	var ida: Array = await recorrer(Relieve.SUBIDA)
	ver(ida[0], "se llega al mirador por la huella (%.0f s; se trabó yendo a %s)" % [ida[1], ida[2]])
	ver(ida[1] < 40.0, "en menos de cuarenta segundos: %.0f" % ida[1])
	ver(absf(j.nico.position.y - Relieve.MIRADOR.z) < .4, "y Nico está arriba: %.2f m" % j.nico.position.y)
	j.acecho.banquina(false)
	j.acecho.banquina(true)
	j.acecho.estado = ""
	await physics_frame
	ver(await sentarse("banco"), "se sienta en el banco del mirador")
	ver(aviso() == Copy.t("paseos.mirador") or await hasta_aviso(Copy.t("paseos.mirador"), 2.0), "y dice su línea")
	ver(d.datos.get("paseos", {}).get("mirador", false), "una sola vez por partida")
	var auto: Vector3 = j.acecho.auto().position + Vector3.UP
	var n = j.nico
	var rumbo: Vector3 = auto - n.cam.global_position
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	n.cam.force_update_transform()
	ver(j.inquietud.a_la_vista(auto, 120.0, 2.5), "sentado en el banco se ve el auto gris de la banquina")
	ver(n.position.distance_to(Acecho.ENFRENTE) > Acecho.HUYE + 10.0, "y queda lejos de espantarlo")
	var ojos: Vector3 = n.cam.global_position
	for mira in [
		["la vidriera del shop", Vector3(0, 2.0, -4)],
		["los surtidores", Vector3(0, 1.0, -10)],
		["la ruta al este", Vector3(60, .5, -23)],
		["el auto gris", Relieve.AUTO_GRIS]
	]:
		var luz := Relieve.despeje(ojos, mira[1])
		ver(luz > .25, "sentado, el terreno deja ver %s (%.2f m de luz)" % [mira[0], luz])
	j.acecho.banquina(false)
	await levantarse()
	ver(j.descanso.silla == "" and not n.sentado, "se levanta")
	await pararse(Vector2(Relieve.MIRADOR.x - 1.9, Relieve.MIRADOR.y + .4))
	var baja: Array = await recorrer(Relieve.BAJADA)
	ver(baja[0], "se baja a la vega (%.0f s; se trabó yendo a %s)" % [baja[1], baja[2]])
	ver(await sentarse("piedra"), "se sienta en la piedra de la playita")
	await levantarse()
	await pararse(Vector2(-80.6, -8.6))
	var vuelve: Array = await recorrer(Relieve.VUELTA)
	ver(vuelve[0], "se vuelve por la vuelta (%.0f s; se trabó yendo a %s)" % [vuelve[1], vuelve[2]])
	var sale: Array = await andar(Vector2(-15.0, -.5), 20.0)
	ver(
		sale[0] and Afueras.PLAYON.has_point(Vector2(n.position.x, n.position.z)), "y se sale al playón por el portillo"
	)
	print("  paseo: subida %.0f s, bajada %.0f s, vuelta %.0f s" % [ida[1], baja[1], vuelve[1] + sale[1]])

	# 4. Los hallazgos: se alcanzan apuntando, dicen su línea, cuentan una vez y se anotan.
	saltar(DiasDev.fila("mar_tormenta"))
	await physics_frame
	await create_timer(.6).timeout
	ver(p.cuenta() == "0/6", "en otra partida no hay hallazgos: " + p.cuenta())
	ver(not p.abierto and absf(p.hoja.rotation.y) < .01, "y el portillo vuelve a estar cerrado")
	var antes_notas: int = d.apuntes().size()
	var k := 0
	for id in Paseos.HALLAZGOS:
		var zona: Area3D = p.zonas[id]
		var visto = await apuntar(PARADAS[id], zona.global_position)
		ver(visto == zona, "«%s» se alcanza apuntando desde %s (%s)" % [id, PARADAS[id], visto])
		j.hud.aviso("")
		j.usar(zona)
		k += 1
		ver(aviso() == p.TEXTOS[id][1], "«%s» dice su línea: %s" % [id, aviso()])
		ver(p.cuenta() == "%d/6" % k, "«%s» cuenta: %s" % [id, p.cuenta()])
		j.hud.aviso("")
		j.usar(zona)
		ver(aviso() == p.TEXTOS[id][1], "«%s» se puede volver a mirar" % id)
		ver(p.cuenta() == "%d/6" % k, "«%s» no cuenta dos veces: %s" % [id, p.cuenta()])
		ver(j.ui.modo == "" and j.lectura == "", "«%s» no abre nada ni saca el control" % id)
	ver(await hasta_aviso(Copy.t("paseos.todos"), 12.0), "con los seis, Nico lo dice una vez")
	var apuntes: Array = d.apuntes()
	ver(
		apuntes.size() == antes_notas + 6,
		"los seis quedan en «Cosas mías»: %d renglones más" % (apuntes.size() - antes_notas)
	)
	var textos := apuntes.map(func(renglon): return renglon[1])
	for id in Paseos.HALLAZGOS:
		ver(Copy.t(Datos.NOTAS[id]) in textos, "«%s» está anotado" % id)
	# La tranquera de alambre: no cuenta, dice dónde termina el paseo.
	var tranquera = await apuntar(PARADAS.tranquera, p.zonas.tranquera.global_position)
	ver(tranquera == p.zonas.tranquera, "la tranquera de alambre se alcanza (%s)" % tranquera)
	j.hud.aviso("")
	j.usar(p.zonas.tranquera)
	ver(aviso() == Copy.t("paseos.tranquera") and p.cuenta() == "6/6", "y dice que está cerrada")

	# 5. Los límites nuevos tienen su línea.
	for limite in [
		["la barranca", Vector2(-46, 5.3), Copy.t("paseos.borde_barranca")],
		["la pirca del mirador", Vector2(-64.5, 5.0), Copy.t("paseos.borde_pirca")],
		["el alambrado de la vega", Vector2(-82, 10.2), Copy.t("paseos.borde_alambrado")],
		["la peña", Vector2(-92.6, 3.2), Copy.t("paseos.borde_pena")],
	]:
		j.hud.aviso("")
		p._avisos.clear()
		await pararse(limite[1])
		for cuadro in 20:
			await physics_frame
		ver(aviso() == limite[2], "contra %s Nico dice «%s»: «%s»" % [limite[0], limite[2], aviso()])

	# 6. El director sigue con Nico sentado en el mirador.
	for tramo in TRAMOS_MIRADOR:
		print("  mirador: ", await tramo_en_el_mirador(tramo))

	d.detener()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("PASEOS | piezas=", p.piezas.size(), " hallazgos=", Paseos.HALLAZGOS.size(), " errores=", fallos)
	quit(1 if fallos else 0)


## Deja pasar cuadros de física hasta que el aviso sea ese. Devuelve si llegó.
func hasta_aviso(texto: String, segundos: float) -> bool:
	for cuadro in int(segundos * Engine.physics_ticks_per_second):
		if aviso() == texto:
			return true
		await physics_frame
	return aviso() == texto
