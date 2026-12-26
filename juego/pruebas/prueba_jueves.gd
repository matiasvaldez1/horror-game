extends "res://pruebas/arnes_dias.gd"
## El jueves 16 de «Ahora no» (dia_jueves.gd), jugado como lo juega alguien: mirando la zona y apretando
## la tecla, contestando el Nokio y caminando hasta el paredón.
## El turno (los mensajes de la madre, doña Irma con Sergio oyendo, Sergio se va); el corte, el borrador
## (el cursor se mueve una sola vez), las pilas, la casilla y el generador con sus tres empujones y el
## último recurso, y ningún empujón por el fijo; los tres resultados de la noticia, con el contador que no
## arranca con Nico en el depósito; las tres salidas del celular de ella y la omisión; el teléfono tirado
## sigue en el tajamar después de guardar y retomar; el cierre exige subir la llave del pilar; y el día
## resuelto solo deja en los datos lo mismo que el salto del panel.
const Generador = preload("res://generador.gd")
const Tajamar = preload("res://tajamar.gd")
const DatosJueves = preload("res://dia_jueves_datos.gd")
const Bandeja = preload("res://bandeja_datos.gd")
## Todo lo que pasó por el aviso de abajo desde la última vez que se limpió.
var dichos := {}
## Por qué línea sonó cada llamada mientras corría el reloj.
var lineas := {}


func fila(tramo: String, paso: String) -> int:
	for i in DiasDev.ESCENAS.size():
		if DiasDev.ESCENAS[i][0] == tramo and DiasDev.ESCENAS[i][1] == paso:
			return i
	ver(false, "no hay fila %s / %s en el panel" % [tramo, paso])
	return 0


func ir_a(tramo: String, paso: String, perfil := "mixto"):
	saltar(fila(tramo, paso), perfil)
	dichos.clear()
	ver(d.fase == tramo and d.paso == paso, "salto a %s / %s" % [tramo, paso])


## El reloj del juego, mirando lo que se dice y por dónde suena cada llamada.
func pasar(s: float):
	for n in ceili(s / PASO):
		j.tick(PASO)
		_mirar()


func _mirar():
	if j.hud.texto.text != "":
		dichos[j.hud.texto.text] = true
	for a in j.hud.cola:
		dichos[a.get("texto", "")] = true
	if d.llamadas.sonando != "":
		lineas[d.llamadas.sonando] = d.llamadas.sonando_en()


func dijo(clave: String) -> bool:
	_mirar()
	return dichos.has(Copy.t(clave))


## Corre hasta que se cumpla la condición. Devuelve los segundos que tardó (o el tope).
func hasta(condicion: Callable, tope := 60.0) -> float:
	var t := 0.0
	while t < tope and not condicion.call():
		pasar(PASO)
		t += PASO
	return t


func zona(id: String) -> Area3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == id and a.is_inside_tree():
			return a
	return null


func en(sitio: String):
	DiasDev.mover(j, sitio)


## El reloj marca la hora de guion del beat (o el minuto siguiente: el reloj del tramo sigue andando).
func son(hora: String) -> bool:
	var m := Tramos.reloj(hora)
	return int(h.minutos) in [m, m + 1]


func poner(pos: Vector3):
	j.nico.position = pos
	j.nico.velocity = Vector3.ZERO
	j.adentro = j.interior(pos)


## La linterna prendida en la mano, apuntando a una huella del sendero a dos pasos.
func alumbrar_pisada():
	var pie: Vector3 = j.acecho._pisadas_puntos[8]
	poner(pie + Vector3(0, .02, 2.2))
	j.objetos.agarrar(j.linterna.cuerpo)
	if not j.linterna.prendida():
		j.linterna.usar(j.linterna.cuerpo)
	var hacia: Vector3 = pie - j.nico.cam.global_position
	j.nico.rotation.y = atan2(-hacia.x, -hacia.z)
	j.nico.cam.rotation = Vector3(atan2(hacia.y, Vector2(hacia.x, hacia.z).length()), 0, 0)
	# Lo que se lleva en la mano lo mueve la física, que acá no corre: el foco sale por el eje del cuerpo.
	var eje := Basis(Quaternion(Vector3.UP, hacia.normalized()))
	j.linterna.cuerpo.global_transform = Transform3D(eje, j.nico.cam.global_position)


## Atiende el Nokio con la tecla del celular y devuelve la línea que se oye.
func atender() -> String:
	tecla(KEY_C)
	ver(j.ui.modo == "dialogo", "al atender habla Sergio")
	return j.ui.texto.text if j.ui.modo == "dialogo" else ""


func probar():
	await escena()
	await campana(j, false, true)
	soltar_pantallas()
	for parte in [turno, corte, ultimo_recurso, pilar_antes, noticia, mochila, cierre, cierres, resuelto_solo]:
		parte.call()
		# Las charlas que se cerraron terminan de soltarse con la escena todavía viva.
		await process_frame
		await process_frame
	await guardado()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("JUEVES | sustos=", d._dias[2].SUSTOS.size(), " llamadas=", lineas.size(), " errores=", fallos)
	quit(1 if fallos else 0)


# --- 18:00 ------------------------------------------------------------------------


func turno():
	# El que el martes dijo «quedamos bien» recibe los tres mensajes; el que no, dos.
	ir_a("jue_turno", "sms", "enfrenta")
	ver(j.linterna.estado == "tiene" and j.linterna.pilas() == 0.0, "la linterna grande llega sin pilas")
	ver(j.celular.prendido(), "el Nokio está prendido desde el martes")
	ver(j.tele.encendida(), "la tele del salón está prendida")
	ver(not d.datos.get("jue_surtidor", false), "no hay foto en la isla al arrancar")
	j.nico.position = Vector3(4.72, .02, -10.36)
	pasar(.2)
	ver(d.datos.get("jue_surtidor", false), "Julián lo vio junto al surtidor dos")
	pasar(30)
	ver(
		d.bandeja.estado("mama_jueves") == "nuevo" and d.bandeja.estado("mama_jueves_dos") == "nuevo",
		"los de las 18:05"
	)
	ver(d.bandeja.estado("mama_jueves_dos_bien") == "", "sin el del medio si el martes no mintió")
	ir_a("jue_turno", "sms")
	en("Caja")
	pasar(9)
	ver(j.rotulo(j.gente._actores.sergio.area) == "", "Sergio no ofrece una charla inexistente")
	ver(d.indicador() == Copy.t("miercoles.pista.sms"), "el aviso sigue al SMS pendiente")
	ver(d._dia.indicacion() == Copy.t("sabado.objetivo.sms_detalle"), "Tab también remite al celular")
	ver(d.bandeja.estado("mama_jueves") == "nuevo" and son("18:05"), "a las 18:05 escribe la madre")
	pasar(12)
	ver(d.bandeja.estado("mama_jueves_dos_bien") == "nuevo", "el martes mintió: «Vos me dijiste…»")
	ver(d.bandeja.estado("mama_jueves_dos") == "nuevo", "y para todos, «Les dije que estas en Cordoba»")
	ver(d.bandeja.respuestas("mama_jueves").size() == 2, "dos respuestas, ninguna tachada")
	var puntos: int = d.conciencia.enfrenta()
	ver(d.bandeja.responder("mama_jueves", 0), "le contesta que cortaron")
	ver(d.datos.jue_madre == "cortamos" and d.conciencia.enfrenta() == puntos, "queda en datos y no puntúa")
	pasar(16)
	ver(d.bandeja.estado("mama_jueves_cortamos") == "nuevo", "a las 18:15 contesta la madre")
	ver(d.bandeja.estado("mama_jueves_no_la_veo") == "", "sólo la respuesta que corresponde")
	for id in ["mama_jueves", "mama_jueves_dos", "mama_jueves_cortamos", "mama_jueves_silencio", "mama_jueves_foto"]:
		ver(Copy.t(str(d.bandeja.fila(id)[4])).length() <= 160, "%s entra en un SMS" % id)
	# 18:45: doña Irma entra al salón y habla; Sergio oye y pregunta.
	hasta(func(): return d.paso == "irma", 60.0)
	ver(d.paso == "irma" and d.vida.rutinas.irma_ocupada, "doña Irma viene para el shop")
	var actor = j.gente._actores["vec_peaton"]
	ver(actor.raiz.visible and j.gente.en_camino("vec_peaton"), "cruza el playón caminando")
	var espera := hasta(func(): return j.ui.modo == "dialogo", 70.0)
	ver(j.ui.modo == "dialogo" and h.pendiente == "d/jue_irma_pregunto", "llega y habla (%.0f s)" % espera)
	ver(actor.raiz.position.distance_to(d._dias[2].IRMA_SALON) < .5, "parada al lado de la caja")
	ver(j.gente._pisable(Vector3(.1, 0, -2.3), d._dias[2].IRMA_SALON), "donde se para hay piso libre")
	ver(son("18:45"), "son las 18:45: " + j.hud.reloj.text)
	ver(j.ui.texto.text == Copy.t("jueves.irma_pregunto"), "«si andabas solo o con una chica»")
	ver(
		d.datos.sustos.pregunto == [2, 1125, "real"] and j.acecho.rastro("pregunto"), "susto real: lo cuenta un tercero"
	)
	resp()
	ver(h.pendiente == "d/jue_irma_solo", "«Yo le dije que solo»")
	resp()
	ver(h.pendiente == "d/jue_sergio_quien" and h.quien == "sergio", "Sergio oyó: «¿Quién te anda buscando?»")
	ver(
		j.ui.opciones == [Copy.t("jueves.sergio_op_uno"), Copy.t("jueves.sergio_op_ni_idea")],
		"dos respuestas: " + str(j.ui.opciones)
	)
	resp(1)
	ver(j.ui.texto.text == Copy.t("jueves.sergio_resp_ni_idea"), "«Si es por plata, acá no quiero quilombo»")
	resp()
	ver(d.paso == "sergio_se_va" and d.datos.jue_irma and d.datos.jue_sergio == "ni_idea", "queda en datos.jue_sergio")
	ver(d.conciencia.enfrenta() == puntos, "tampoco puntúa")
	ver(j.gente.en_camino("vec_peaton"), "doña Irma se vuelve")
	# 20:40: Sergio se va por la niebla.
	hasta(func(): return j.ui.modo == "dialogo", 40.0)
	ver(h.pendiente == "d/jue_sergio_se_va" and son("20:40"), "20:40, Sergio se despide")
	ver(d.bandeja.estado("mama_jueves_silencio") == "", "contestó: la madre no insiste")
	resp()
	hasta(func(): return d.fase == "jue_corte", 30.0)
	ver(d.fase == "jue_corte" and j.hud.reloj.text == "20:50", "y Nico queda solo: " + d.fase)
	# El que no contesta: la madre insiste a las 20:30. El que no está en el salón se pierde a doña Irma.
	ir_a("jue_turno", "sergio_se_va")
	pasar(6)
	ver(d.bandeja.estado("mama_jueves_silencio") == "nuevo", "sin respuesta, «Nico contestame»")
	ir_a("jue_turno", "irma")
	en("Auto")
	hasta(func(): return d.paso != "irma", 160.0)
	ver(d.paso == "sergio_se_va" and not d.datos.get("jue_irma", false), "afuera, lo de doña Irma se pierde")
	ver(not d.datos.get("sustos", {}).has("pregunto"), "y no queda anotado")


# --- 21:00 ------------------------------------------------------------------------


func corte():
	ir_a("jue_turno", "sergio_se_va")
	en("Caja")
	d._dia.resolver()
	ver(d.fase == "jue_corte" and d.paso == "corte" and j.corriente.estado == "red", "20:50: todavía hay luz")
	lineas.clear()
	pasar(10)
	ver(j.corriente.estado == "corte" and d.paso == "borrador", "21:00: se apaga todo a la vez")
	ver(
		not j.corriente.hay("shop") and not j.corriente.hay("aparatos") and j.corriente.hay("pueblo"),
		"el pueblo sigue con luz"
	)
	ver(j.corriente.emergencia(), "queda la luz de emergencia de la caja")
	ver(not j.tele.encendida(), "la tele se apagó")
	ver(j.generador.pilar_baja and j.generador.candado_abierto, "la llave del pilar baja y el candado abierto")
	ver(not d.datos.get("sustos", {}).has("pilar"), "lo del pilar todavía no lo sabe nadie")
	pasar(1.5)
	ver(son("21:00"), "son las 21:00: " + j.hud.reloj.text)
	# La linterna grande no prende.
	j.linterna.usar(j.linterna.cuerpo)
	ver(not j.linterna.prendida() and dijo("linterna.sin_pilas"), "la linterna grande no prende")
	# Al sacar el Nokio no está en el menú: está en Borradores, y el cursor sigue solo.
	var gen: Dictionary = d.datos.generador.duplicate()
	tecla(KEY_C)
	ver(j.lectura == "sms" and j.celular.modo == "borradores", "el Nokio sale en Borradores: " + j.celular.modo)
	ver(j.celular.animando() and d.datos.nokio_cursor, "el cursor arranca")
	ver(d.datos.sustos.jue_borrador == [2, 1260, "culpa"], "susto de culpa: sólo el cursor")
	var base: String = Copy.t("hilo.borrador")
	var largo := 0
	for n in 200:
		j.celular._process(.05)
		largo = maxi(largo, j.celular.borrador.length())
		if not j.celular.animando():
			break
	ver(largo == Copy.t("hilo.borrador_sigue").length(), "escribe hasta «Yo no quise»")
	ver(not j.celular.animando() and j.celular.borrador == base, "y lo borra hasta «Yo no q»")
	ver(d.datos.generador == gen and j.corriente.estado == "corte", "no toca nada del mundo")
	j.cerrar()
	pasar(.3)
	ver(
		dijo("jueves.nico_bolsillo") and dijo("jueves.nico_borrador"),
		"«Se desbloqueó en el bolsillo» y «Eso lo escribí yo»"
	)
	# La segunda vez el aparato sale en reposo y el borrador ya no se mueve.
	tecla(KEY_C)
	ver(j.lectura == "sms" and j.celular.modo == "reposo", "después sale en reposo: " + j.celular.modo)
	j.celular.presentar("", "borradores")
	ver(j.celular.borrador == base and not j.celular.animar_borrador(), "el cursor se mueve una sola vez")
	for n in 60:
		j.celular._process(.05)
	ver(j.celular.borrador == base and not j.celular.animando(), "abierto de nuevo, dice «Yo no q» y nada se mueve")
	j.cerrar()
	# A los veinte segundos Sergio llama al Nokio.
	var t := hasta(func(): return d.llamadas.sonando == "jue_sergio_corte", 30.0)
	ver(
		d.llamadas.sonando == "jue_sergio_corte" and d.llamadas.sonando_en() == "nokio",
		"Sergio llama al Nokio (%.0f s)" % t
	)
	ver(atender() == Copy.t("jueves.sergio_llama"), "«Arrancá el generador»")
	ver(j.ui.cabecera.text == Copy.t("personas.nombre.sergio") and h.quien == "", "habla Sergio, y no se lo ve")
	resp()
	ver(d.paso == "pilas" and not d.llamadas.callado(), "cortó: toca cambiar las pilas")
	# 1. Pilas: a los 100 s piensa Nico; a los 240, Sergio vuelve a llamar al Nokio.
	pasar(99)
	ver(not dijo("jueves.nico_pilas"), "antes de los 100 s no dice nada")
	pasar(2)
	ver(dijo("jueves.nico_pilas"), "a los 100 s: «Pilas. En el mostrador»")
	pasar(137)
	ver(d.llamadas.sonando == "", "antes de los 240 s no llama")
	pasar(3)
	ver(d.llamadas.sonando == "jue_sergio_pilas", "a los 240 s llama Sergio")
	ver(atender() == Copy.t("jueves.sergio_empuja_pilas"), "«Pilas hay en el mostrador»")
	resp()
	ver(d.paso == "pilas", "el empujón no resuelve el paso")
	ver(d.texto("pilas") == Copy.t("mundo.pilas.accion"), "el exhibidor ofrece las pilas")
	usar("pilas")
	ver(j.linterna.pilas() == 1.0 and d.datos.jue_pilas and d.paso == "casilla", "pilas nuevas: a la casilla")
	j.linterna.usar(j.linterna.cuerpo)
	ver(j.linterna.prendida(), "y la linterna prende")
	j.linterna.usar(j.linterna.cuerpo)
	# 2. Casilla: los mismos escalones; esta vez nadie atiende.
	pasar(101)
	ver(dijo("jueves.nico_casilla"), "a los 100 s: «Atrás, pasando la leña»")
	pasar(140)
	ver(d.llamadas.sonando == "jue_sergio_casilla", "a los 240 s llama Sergio")
	pasar(22)
	ver(d.llamadas.estado("jue_sergio_casilla") == "perdida" and d.paso == "casilla", "perdida, y el paso sigue")
	dichos.clear()
	usar("generador_puerta")
	ver(j.generador.puerta and dijo("generador.candado_abierto"), "«El candado está abierto. Sergio lo deja puesto.»")
	pasar(.3)
	ver(d.paso == "arrancar" and d.datos.sustos.jue_candado == [2, 1270, "real"], "susto real: el candado")
	ver(
		is_equal_approx(j.musica.sonando().tension, .75),
		"con el candado abierto la música sube: %s" % j.musica.sonando().tension
	)
	# 3. Arrancar.
	pasar(101)
	ver(dijo("generador.orden"), "a los 100 s: «Canilla. Cebador. Tirar.»")
	pasar(140)
	ver(d.llamadas.sonando == "jue_sergio_arrancar", "a los 240 s llama Sergio")
	ver(atender() == Copy.t("jueves.sergio_empuja_arrancar"), "«Cebador afuera y tirá con ganas»")
	resp()
	usar("generador_canilla")
	usar("generador_cebador")
	for n in 3:
		usar("generador_piola")
		pasar(Generador.ENTRE_TIRONES + .1)
	ver(j.corriente.estado == "generador" and d.datos.jue_generador == "tercer", "al tercer tirón vuelve la luz")
	ver(dijo("generador.arranca") and j.tele.encendida(), "«Ahí está», y la tele se prende sola")
	pasar(7)
	ver(d.fase == "jue_noticia" and d.paso == "tele", "y entra la noticia: " + d.fase)
	# Ningún empujón llegó por el fijo.
	ver(lineas.size() == 4, "sonaron las cuatro llamadas de Sergio: " + str(lineas))
	ver(lineas.values().all(func(l): return l == "nokio"), "todas al Nokio: " + str(lineas))
	for f in Bandeja.LLAMADAS:
		if str(f[0]).begins_with("jue_"):
			ver(f[4] == "nokio" and f[3] == "sergio", "%s es de Sergio y va al Nokio" % f[0])
	ver(d.apuntes().any(func(r): return r[1] == Copy.t("jueves.libreta_generador")), "anota los pasos del generador")
	# Dejar vencer tanto la primera llamada como el recordatorio.
	ir_a("jue_corte", "borrador")
	en("Caja")
	pasar(21)
	ver(atender() == Copy.t("jueves.sergio_llama"), "atiende el aviso del corte")
	pasar(d.CHARLA_TOPE + 1.0)
	ver(d.paso == "pilas" and not d.llamadas.callado(), "al vencer la charla, sigue la misión y vuelve el ambiente")
	ver(d.llamadas.linea_atendida == "", "Nokio libre tras el aviso del corte")
	pasar(241)
	ver(atender() == Copy.t("jueves.sergio_empuja_pilas"), "atiende el recordatorio")
	pasar(d.CHARLA_TOPE + 1.0)
	ver(d.paso == "pilas" and not d.datos.get("jue_pilas", false), "el recordatorio vencido no cambia las pilas")
	ver(d.llamadas.linea_atendida == "" and not d.llamadas.callado(), "también cuelga tras el recordatorio")


func ultimo_recurso():
	# Nadie hace nada: los empujones pasan, las llamadas se pierden y a los 420 s el motor ya anda.
	ir_a("jue_corte", "pilas")
	en("Caja")
	lineas.clear()
	pasar(419)
	ver(d.fase == "jue_corte" and d.paso == "pilas" and j.corriente.estado == "corte", "a los 419 s sigue a oscuras")
	ver(d.llamadas.estado("jue_sergio_pilas") == "perdida", "la llamada de los 240 s se perdió")
	pasar(2)
	ver(d.fase == "jue_noticia" and j.corriente.estado == "generador", "a los 420 s, el último recurso")
	ver(j.generador.estado == "andando" and d.datos.jue_generador == "tarde", "el motor ya anda")
	ver(j.nico.position.distance_to(d._dias[2].JUNTO_CASILLA) < .3 and sobre_piso(), "Nico quedó frente a la casilla")
	ver(not j.interior(j.nico.position), "afuera")
	ver(dijo("jueves.nico_arranca_tarde"), "«Arrancó al sexto tirón»")
	ver(j.linterna.pilas() == 1.0, "y la linterna quedó con pilas")
	ver(lineas.values().all(func(l): return l == "nokio"), "nada por el fijo: " + str(lineas))
	# Desde la casilla y desde arrancar, lo mismo.
	for paso in ["casilla", "arrancar"]:
		ir_a("jue_corte", paso)
		ver(j.corriente.estado == "corte" and j.linterna.pilas() == 1.0, "en %s ya cambió las pilas" % paso)
		ver(
			j.generador.puerta == (paso == "arrancar"),
			"la casilla, %s" % ("abierta" if paso == "arrancar" else "cerrada")
		)
		pasar(421)
		ver(d.fase == "jue_noticia" and j.corriente.estado == "generador", "el último recurso desde " + paso)


func pilar_antes():
	# El que encuentra la llave del pilar antes de arrancar el generador: vuelve la red y la noticia entra igual.
	ir_a("jue_corte", "pilas")
	usar("pilar_llave")
	ver(j.corriente.estado == "red" and d.datos.jue_generador == "sin" and d.datos.jue_pilar, "subió la llave primero")
	ver(dijo("generador.pilar.cuchilla"), "«La llave del pilar estaba baja.»")
	pasar(7)
	ver(d.fase == "jue_noticia", "la noticia entra igual")
	ver(d._dia.cierre()[0] == "cierre.jueves_pilar_antes", "y el cierre no dice que arrancó el generador")


# --- 21:50 ------------------------------------------------------------------------


func noticia():
	# El contador no arranca con Nico en el depósito.
	ir_a("jue_noticia", "tele")
	en("Depósito")
	ver(j.tele.boletin_en_curso() == "jueves" and j.tele.encendida(), "la tele quedó prendida, en la tanda")
	pasar(60)
	ver(not j.tele.en_ventana() and d.decision("noticia") == "", "con Nico en el depósito la placa no entra")
	ver(not dijo("jueves.tele_placa"), "ni se lee")
	en("Monitor")
	pasar(.5)
	ver(j.tele.en_ventana() and j.tele.placa_puesta() == "buscan", "entra al salón y entra la placa")
	ver(dijo("jueves.tele_placa"), "«BUSCAN A UNA JOVEN DE 24 AÑOS»")
	ver(d.texto("tele") == Copy.t("tele.accion.volumen"), "sobre la pantalla, subir el volumen")
	# Escucho.
	var puntos: int = d.conciencia.enfrenta()
	usar("tele")
	ver(d.decision("noticia") == "escucho" and d.conciencia.enfrenta() == puntos + 1, "subir el volumen es enfrentar")
	ver(
		h.pendiente == "d/jue_tele_locutor" and j.tele.placa_puesta() == "paredon",
		"el locutor, sobre la foto del paredón"
	)
	ver("no volvió" in j.ui.texto.text and "mochila bordó" in j.ui.texto.text, "dice adónde iba y lo de la mochila")
	resp()
	ver(
		h.pendiente == "d/jue_tele_madre" and j.tele.placa_puesta() == "portarretrato", "la madre, con el portarretrato"
	)
	ver("Mi hijo la salió a buscar." in j.ui.texto.text, "«Mi hijo la salió a buscar.»")
	resp()
	ver(j.ui.texto.text == Copy.t("jueves.tele_cierre"), "«a la comisaría de Wilde»")
	resp()
	ver(d.paso == "sms_foto" and dijo("jueves.nico_foto"), "«Esa foto se la saqué yo.»")
	ver(d.datos.jue_tele and not j.tele.alto, "y baja el volumen")
	# 22:20: la madre reconoció el paredón.
	pasar(8)
	ver(d.bandeja.estado("mama_jueves_foto") == "nuevo" and son("22:20"), "22:20, la foto del tajamar")
	ver(d.bandeja.responder("mama_jueves_foto", 0) and d.datos.jue_madre_foto == "si", "«Si. En enero.»")
	hasta(func(): return d.fase == "jue_mochila", 45.0)
	ver(d.fase == "jue_mochila" and d.paso == "alarma", "22:50: " + d.fase)
	# Cambio.
	ir_a("jue_noticia", "tele")
	pasar(2)
	usar("tele_canal")
	ver(d.decision("noticia") == "cambio" and d.paso == "sms_foto", "cambiar de canal")
	ver(d.conciencia.enfrenta() == puntos, "es evadir")
	ver(dijo("jueves.tele_otro_canal") and j.tele.canal == 1, "otro canal: (música)")
	ver(d._dia.cierre().has("cierre.jueves_noticia_cambio"), "el cierre dice lo que hizo")
	# Mudo: cuarenta segundos con la placa adelante.
	ir_a("jue_noticia", "tele")
	pasar(39)
	ver(d.decision("noticia") == "" and j.tele.en_ventana(), "a los 39 s todavía puede elegir")
	pasar(2)
	ver(d.decision("noticia") == "mudo" and d.paso == "sms_foto", "no tocar nada")
	ver(d.conciencia.enfrenta() == puntos, "es evadir")
	ver(dijo("jueves.nico_tele_mudo") and d.datos.jue_tele, "«No subí el volumen.»")
	ver(d._dia.cierre().has("cierre.jueves_noticia_mudo"), "y lo dice el cierre")
	# El que no entra al salón: a los 240 s se oye desde lejos y la placa entra igual.
	ir_a("jue_noticia", "tele")
	en("Depósito")
	pasar(239)
	ver(not j.tele.en_ventana(), "a los 239 s sigue esperando")
	pasar(2)
	ver(j.tele.en_ventana() and dijo("jueves.tele_de_lejos"), "a los 240 s se oye: «…de veinticuatro años…»")
	pasar(41)
	ver(d.decision("noticia") == "mudo" and not d.datos.jue_tele, "mudo, sin haber visto la foto")
	ver(not dijo("jueves.nico_tele_mudo"), "y Nico no dice que no subió el volumen")
	var claves: Array = d._dia.cierre()
	ver(not claves.has("cierre.jueves_noticia_mudo"), "el cierre no nombra una foto que no vio")


# --- 22:50 ------------------------------------------------------------------------


## Deja a Nico con el teléfono de ella encima, en el borde del paredón.
func al_borde(perfil := "mixto"):
	ir_a("jue_mochila", "alarma", perfil)
	pasar(6)
	usar("armario_nico")
	usar("mochila")
	pasar(.2)
	usar("mochila")
	pasar(.2)
	pasar(.2)
	en("Paredón")
	pasar(.3)


func mochila():
	# La omisión: suena cuatro veces, una por minuto, y calla.
	ir_a("jue_mochila", "alarma")
	var puntos: int = d.conciencia.enfrenta()
	ver(not j.cosas_nico.alarma_sonando(), "a las 22:50 todavía no suena")
	pasar(6)
	ver(j.cosas_nico.alarma_sonando() and d.datos.jue_alarma, "suena la alarma del armario")
	ver(d.datos.sustos.jue_alarma == [2, 1370, "mundo"], "es del mundo: la oye cualquiera")
	ver(
		j.hud.texto_sonido("alarma") == Copy.t("jueves.rotulo_alarma"),
		"rótulo: (una alarma de celular, en el depósito)"
	)
	ver(d._dia.pista() == Copy.t("jueves.objetivo.alarma"), "y el objetivo la nombra")
	var t := hasta(func(): return d.paso != "alarma", 200.0)
	ver(d.paso == "cerrar" and d.decision("celular_cami") == "sin_mirar", "nadie abrió: sin_mirar (%.0f s)" % t)
	ver(j.cosas_nico.alarma_veces() == 4 and not j.cosas_nico.alarma_sonando(), "sonó cuatro veces y calló")
	ver(d.conciencia.enfrenta() == puntos and d._dia.cierre().has("cierre.jueves_sin_mirar"), "no mirar es evadir")
	ver(not j.acecho.rastro("pisadas_sendero"), "y no bajó: sin pisadas")
	# Abre el armario y la mochila: el teléfono rojo arriba del pañuelo.
	ir_a("jue_mochila", "alarma", "enfrenta")
	puntos = d.conciencia.enfrenta()
	pasar(6)
	usar("armario_nico")
	ver(d.paso == "mochila" and d.datos.jue_abrio, "abrió el armario: ya no es sin_mirar")
	ver(d.texto("mochila") == Copy.t("cosas.mochila.accion"), "la mochila se ofrece")
	dichos.clear()
	usar("mochila")
	pasar(.2)
	ver(j.cosas_nico.mochila_abierta() and j.cosas_nico.alarma_sonando(), "abre el cierre y la alarma sigue")
	ver(j.hud.texto.text != Copy.t("cosas.mochila.cerrada"), "hoy la mochila se abre: " + j.hud.texto.text)
	ver(j.cosas_nico.celular.visible and j.cosas_nico.celular.collision_layer != 0, "el teléfono, a la vista")
	j.blanco = zona("mochila")
	pasar(.2)
	ver(
		dijo("jueves.celular_cami_mirar") and dijo("jueves.celular_cami_pantalla"),
		"lo que se ve y lo que dice la pantalla"
	)
	# La zona de la mochila tapa la mirada: «Agarrarlo» va en ella (y en el teléfono, si se lo apunta).
	ver(d.texto("mochila") == Copy.t("jueves.prompt_agarrar"), "«Agarrarlo», sobre la mochila abierta")
	ver(zona("mochila").get_meta("prompt") == Copy.t("jueves.prompt_agarrar"), "también con algo en la mano")
	ver(d.texto("celular_cami") == Copy.t("jueves.prompt_agarrar"), "y sobre el teléfono")
	dichos.clear()
	usar("mochila")
	pasar(.2)
	ver(not j.cosas_nico.mochila_abierta(), "se lo lleva y la mochila queda cerrada")
	ver(d.paso == "paredon" and j.cosas_nico.celular_cami() == "encima", "se lo lleva encima")
	ver(not j.cosas_nico.alarma_sonando() and j.objetos.mano == null, "la alarma se corta y las manos quedan libres")
	ver(
		dijo("jueves.nico_apagado") and dijo("jueves.nico_lleva"),
		"«Está apagado…» y «Acá no puede quedar. Diez minutos.»"
	)
	ver(
		j.acecho.rastro("pisadas_sendero") and d.datos.sustos.pisadas_sendero[2] == "real",
		"pisadas en el sendero: rastro real"
	)
	# El sendero: las pisadas que no son suyas.
	poner(Vector3(2, 0, 18))
	if j.linterna.prendida():
		j.linterna.usar(j.linterna.cuerpo)
	pasar(.3)
	ver(not dijo("jueves.nico_pisadas"), "a oscuras no ve las huellas")
	alumbrar_pisada()
	pasar(.3)
	ver(dijo("jueves.nico_pisadas") and d.datos.jue_pisadas, "«Huellas de zapatilla. No son mías.»")
	ver(j.celular.senal() == 0, "en el fondo no hay señal")
	ver(
		zona("tajamar_agua").collision_layer == 0 or not Tajamar.en_borde(j.nico.position),
		"lejos del borde no ofrece nada"
	)
	# El borde: los dos prompts juntos.
	en("Paredón")
	pasar(.3)
	ver(Tajamar.en_borde(j.nico.position) and d.datos.jue_bajo and sobre_piso(), "llegó al borde del paredón")
	ver(dijo("jueves.nico_paredon"), "escuchó la noticia: «Acá se sentó.»")
	var prompt: String = d.texto("tajamar_agua")
	ver(
		Copy.t("jueves.prompt_tirar") in prompt and Copy.t("jueves.prompt_guardar") in prompt,
		"los dos prompts: " + prompt
	)
	ver(j.hud.tecla("celular") in prompt, "guardárselo va con la tecla del celular")
	# Tirarlo.
	dichos.clear()
	usar("tajamar_agua")
	ver(d.decision("celular_cami") == "tiro" and d.paso == "cerrar", "tirarlo es evadir")
	ver(j.cosas_nico.celular_cami() == "tajamar" and j.tajamar.celular_visible(), "queda al pie del paredón")
	ver(dijo("jueves.nico_tiro") and d.conciencia.enfrenta() == puntos, "«Hizo menos ruido del que pensaba.»")
	ver(
		d._dia.cierre().has("cierre.jueves_tiro") and zona("tajamar_agua").collision_layer == 0,
		"y el agua ya no ofrece nada"
	)
	# Guardárselo, eligiendo.
	al_borde("evade")
	puntos = d.conciencia.enfrenta()
	ver(not dijo("jueves.nico_paredon"), "el que no escuchó la noticia no dice dónde se sentó")
	var orilla: Vector3 = j.nico.position
	j.blanco = zona("tajamar_agua")
	poner(Vector3(-47.4, 0, 48.6))
	pasar(.3)
	ver(d.texto("tajamar_agua") == "" and j.rotulo(zona("tajamar_agua")) == "", "en el agua no ofrece tirar")
	ver(d.indicador() == Copy.t("jueves.objetivo.paredon"), "si se aleja, vuelve la indicación")
	poner(orilla)
	pasar(.3)
	j.blanco = null
	j.objetos.agarrar(j.linterna.cuerpo)
	j.pista()
	var pista: String = j.hud.prompt.text
	ver(
		d.indicador() == "" and Copy.t("cosas.celular_cami.nombre").to_upper() in pista,
		"el borde identifica el celular"
	)
	ver(pista.count("[") == 2 and prompt in pista, "sólo las dos opciones del teléfono: " + pista)
	tecla(KEY_Q)
	ver(j.objetos.mano == j.linterna.cuerpo, "la decisión no suelta la linterna")
	dichos.clear()
	tecla(KEY_C)
	ver(d.decision("celular_cami") == "guardo" and d.paso == "cerrar", "guardárselo")
	ver(d.conciencia.enfrenta() == puntos + 1, "es enfrentar")
	ver(j.lectura == "" and j.cosas_nico.celular_cami() == "mochila", "vuelve a la mochila (y el Nokio no se abre)")
	ver(dijo("jueves.nico_guarda") and not j.tajamar.celular_visible(), "«No.»")
	ver(d._dia.cierre().has("cierre.jueves_guardo"), "«Lo tuve en la mano, en el paredón. No lo tiré.»")
	ver(j.objetos.mano == j.linterna.cuerpo, "guardar el celular conserva la linterna")
	tecla(KEY_Q)
	ver(not j.objetos.mano, "al decidir vuelven los controles habituales")
	# Darse vuelta sin elegir.
	al_borde("mixto")
	dichos.clear()
	poner(Vector3(-30, 0, 44))
	pasar(.3)
	ver(d.decision("celular_cami") == "guardo" and d.paso == "cerrar", "darse vuelta es guardárselo")
	ver(not dijo("jueves.nico_guarda") and not dijo("jueves.nico_tiro"), "y no dice nada")
	ver(j.cosas_nico.celular_cami() == "mochila", "vuelve a la mochila")
	# Cuatro minutos en el borde sin elegir, lo mismo.
	al_borde("mixto")
	pasar(239)
	ver(d.decision("celular_cami") == "", "a los 239 s todavía puede elegir")
	pasar(2)
	ver(d.decision("celular_cami") == "guardo", "a los 240 s se lo guarda")
	# El que abre el armario y no hace nada más lo tiene encima igual; si no baja, no se gana el punto.
	ir_a("jue_mochila", "alarma")
	pasar(6)
	usar("armario_nico")
	hasta(func(): return d.paso != "mochila", 245.0)
	ver(d.paso == "paredon" and j.cosas_nico.celular_cami() == "encima", "el que no agarra, lo agarra igual")
	hasta(func(): return d.paso != "paredon", 425.0)
	ver(
		d.decision("celular_cami") == "sin_mirar" and not d.datos.get("jue_bajo", false),
		"sin bajar no hay punto por omisión: " + d.decision("celular_cami")
	)
	ver(j.cosas_nico.celular_cami() == "mochila", "el teléfono vuelve a la mochila")
	var claves: Array = d._dia.cierre()
	ver(claves.has("cierre.jueves_guardo_sin_bajar"), "el cierre dice que lo tuvo en la mano")
	ver(not claves.has("cierre.jueves_sin_mirar"), "y no dice «No abrí.»")


# --- 23:30 ------------------------------------------------------------------------


func cierre():
	al_borde("mixto")
	usar("tajamar_agua")
	ver(d.paso == "cerrar", "al cierre")
	pasar(1.5)
	ver(son("23:30"), "son las 23:30: " + j.hud.reloj.text)
	ver(d._dia.pista() == Copy.t("jueves.objetivo.volver"), "primero, volver")
	en("Caja")
	ver(j.tareas.en_cierre and j.tareas.faltan_cierre().has("generador"), "la lista suma «apagar el generador»")
	ver(j.tareas.cierre_extras[0][1] == Copy.t("jueves.lista_generador"), "con su renglón")
	ver(d._dia.pista() == Copy.t("lista.breve.contar"), "después, el primer pendiente de la lista")
	dichos.clear()
	usar("auto_nico")
	ver(d.dia == 2 and dijo("cosas.auto.falta_cerrar"), "con la lista a medias no se va")
	for id in j.tareas.faltan_cierre():
		if id != "generador":
			j.tareas.tachar(id)
	# Apagar el generador: la luz de la calle no vuelve.
	usar("generador_apagar")
	ver(j.generador.estado != "andando" and j.corriente.estado == "corte", "generador apagado y la red no vuelve")
	ver(j.tareas.cierre_listo(), "la lista quedó completa")
	ver(dijo("jueves.nico_no_vuelve"), "«La luz de la calle no volvió.»")
	ver(d.datos.sustos.pilar == [2, 1410, "real"] and j.acecho.rastro("pilar"), "susto real: la llave del pilar")
	ver(d._dia.pista() == Copy.t("jueves.objetivo.pilar"), "el objetivo pasa al pilar")
	# El cierre exige subir la llave.
	dichos.clear()
	usar("auto_nico")
	pasar(.2)
	ver(d.dia == 2 and j.ui.modo == "" and dijo("jueves.nico_falta_pilar"), "con la llave baja no se va")
	usar("pilar_llave")
	ver(
		j.corriente.estado == "red" and not j.generador.pilar_baja and d.datos.jue_pilar,
		"sube la llave y vuelve la red"
	)
	ver(
		dijo("generador.pilar.cuchilla") and not j.acecho.rastro("pilar"),
		"«La llave del pilar estaba baja.»"
	)
	ver(d._dia.pista() == Copy.t("jueves.objetivo.auto"), "ahora sí, el auto")
	usar("auto_nico")
	ver(j.ui.modo == "corte" and j.cosas_nico.mochila_lugar() == "hombro", "sube al auto: el día cierra")
	ver(
		d._dias[2].cierre()[0] == DatosJueves.CIERRE.tarde and d._dias[2].cierre().has("cierre.jueves_tiro"),
		"con su relato"
	)
	soltar_pantallas()
	ver(d.dia == 3 and d.fase == "vie_turno", "y abre el viernes: " + d.fase)
	ver(j.corriente.estado == "red" and not j.generador.pilar_baja, "con la red y la llave arriba")
	# El que no cierra: a los 420 s el día se cierra solo, con la llave arriba.
	ir_a("jue_mochila", "cerrar")
	ver(j.corriente.estado == "generador" and j.generador.pilar_baja, "con el generador andando y la llave baja")
	hasta(func(): return d.dia != 2 or j.ui.modo == "corte", 425.0)
	ver(j.ui.modo == "corte", "el cierre que nadie hizo")
	ver(
		not j.generador.pilar_baja and j.corriente.estado == "red" and d.datos.sustos.has("pilar"),
		"con la llave arriba"
	)
	soltar_pantallas()
	ver(d.dia == 3, "y el viernes empieza")


## El pensamiento de cierre, por lo que hizo quien juega. Sin «alguien», sin «un tipo».
func cierres():
	ir_a("jue_mochila", "cerrar", "enfrenta")
	var dia = d._dias[2]
	for como in ["tercer", "varios", "tarde", "sin"]:
		d.datos.jue_generador = como
		ver(dia.cierre()[0] == DatosJueves.CIERRE[como], "el generador «%s»: %s" % [como, dia.cierre()[0]])
	d.datos.jue_generador = "tercer"
	ver(dia.cierre().has("cierre.jueves_noticia_oyo") and dia.cierre().has("cierre.jueves_guardo"), "el que enfrentó")
	ver(not dia.cierre().has("cierre.jueves_policia"), "sin leer el mensaje no habla de la policía")
	d.datos.sms.mama_jueves_dos = "leido"
	ver(dia.cierre().has("cierre.jueves_policia"), "leído, sí")
	ver(not dia.cierre().has("cierre.jueves_pregunta"), "sin doña Irma no hay «Preguntaron»")
	d.datos.jue_irma = true
	ver(
		dia.cierre()[-2] == "cierre.jueves_pregunta" and dia.cierre()[-1] == "cierre.jueves_fin",
		"termina en «No dormí.»"
	)
	ver(dia.nota_de_charla("jue_irma_pregunto") == "cierre.jueves_pregunta", "y es lo que anota de la charla")
	var prohibido := RegEx.create_from_string("(?i)\\b(alguien|un tipo|no sé|ojalá|una mujer|una clienta)\\b")
	for clave in DatosJueves.CIERRE.values():
		ver(prohibido.search(Copy.t(clave)) == null, "%s no finge ni inventa un sujeto" % clave)
	for clave in Copy.textos:
		if clave.begins_with("jueves.") and ".nico_" in clave:
			ver(prohibido.search(Copy.textos[clave]) == null, "%s, en la voz de Nico" % clave)
		if clave.begins_with("jueves.") or clave.begins_with("cierre.jueves"):
			ver(not "Ahora no" in Copy.textos[clave], "%s no gasta «Ahora no»" % clave)


# --- Resuelto solo y guardado ---------------------------------------------------------


## El jueves que se resuelve solo deja en los datos lo mismo que el salto del panel al viernes, con los
## tres perfiles: es lo que comparan el guardado y la retoma.
func resuelto_solo():
	for perfil in DiasDev.PERFILES:
		saltar(fila("jue_turno", "sms"), perfil)
		ver(jugar_hasta(func(): return d.dia == 3, DiasDev.PERFILES[perfil]), "el jueves cierra solo (%s)" % perfil)
		soltar_pantallas()
		var jugado: Dictionary = d.datos.duplicate(true)
		for id in ["noticia", "celular_cami"]:
			ver(d.decision(id) == DiasDev.PERFILES[perfil][id], "%s quedó en %s (%s)" % [id, d.decision(id), perfil])
		ver(j.corriente.estado == "red" and not j.generador.pilar_baja, "el viernes empieza con la red (%s)" % perfil)
		var tirado: bool = DiasDev.PERFILES[perfil].celular_cami == "tiro"
		ver(j.tajamar.celular_visible() == tirado, "el teléfono en el tajamar sólo si lo tiró (%s)" % perfil)
		saltar(fila("vie_turno", "sergio"), perfil)
		var saltado: Dictionary = d.datos
		for clave in jugado:
			if not saltado.has(clave) or var_to_str(jugado[clave]) != var_to_str(saltado[clave]):
				ver(false, "%s jugado %s / saltado %s (%s)" % [clave, jugado[clave], saltado.get(clave, "—"), perfil])
		for clave in saltado:
			ver(jugado.has(clave), "el salto deja %s y el día no (%s)" % [clave, perfil])
		ver(j.tajamar.celular_visible() == tirado, "y al saltar, igual (%s)" % perfil)


## El teléfono tirado queda en el tajamar después de guardar y retomar.
func guardado():
	await escena()
	await campana(j)
	soltar_pantallas()
	# Hasta el jueves, con el día resuelto solo; el jueves se juega la bajada.
	var perfil: Dictionary = DiasDev.PERFILES.evade
	ver(
		jugar_hasta(func(): return d.fase == "jue_mochila" and d.paso == "alarma", perfil), "llega al jueves a la noche"
	)
	ver(d.decision("celular_cami") == "", "todavía no eligió")
	pasar(6)
	usar("armario_nico")
	usar("mochila")
	pasar(.2)
	usar("mochila")
	pasar(.2)
	en("Paredón")
	pasar(.3)
	usar("tajamar_agua")
	ver(d.decision("celular_cami") == "tiro" and j.tajamar.celular_visible(), "lo tiró")
	var antes: Dictionary = d.volcado()
	await escena()
	ver(d.guardada(), "hay partida para continuar")
	await campana(j, true)
	soltar_pantallas()
	ver(d.fase == "jue_mochila" and d.paso == "cerrar", "retoma en el cierre: " + d.paso)
	ver(j.cosas_nico.celular_cami() == "tajamar" and j.tajamar.celular_visible(), "el teléfono sigue en el tajamar")
	ver(not j.cosas_nico.celular.visible, "y no en la mochila")
	ver(var_to_str(antes.datos) == var_to_str(d.volcado().datos), "los mismos datos al retomar")
	ver(j.acecho.rastro("pisadas_sendero"), "y las pisadas siguen en el sendero")
	ver(
		j.tareas.en_cierre and j.corriente.estado == "generador" and j.generador.pilar_baja,
		"el cierre sigue pidiendo el pilar"
	)
	# Y sigue ahí el viernes.
	ver(jugar_hasta(func(): return d.dia == 3, perfil), "cierra el jueves")
	soltar_pantallas()
	ver(j.tajamar.celular_visible() and d.datos.celular_cami_donde == "tajamar", "el viernes sigue en el tajamar")
