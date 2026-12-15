extends SceneTree
## El salto de las 02:05 a las 03:12 y el clímax sin ayudas: la pava y la mano envejecen una hora,
## no hay objetivos en pantalla ni en Tab, la radio sigue a la historia, el vidrio no miente y
## el reloj no se clava en 02:04 cuando falta la lista.
var fallos := 0
var j
var h
const Escenas = preload("res://escenas_dev.gd")
const Copy = preload("res://copy.gd")


func _initialize():
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle, "  etapa=", h.etapa if h else "")


func cuadros(n: int):
	for i in n:
		await physics_frame


func escena(id: String) -> int:
	for i in Escenas.ESCENAS.size():
		if Escenas.ESCENAS[i][0] == id:
			return i
	return -1


func aviso() -> String:
	return j.hud.texto.text


## Corre el director `segundos` de juego y junta todo lo que salió en pantalla.
func correr(segundos: float) -> Array:
	var vistos := []
	var t := 0.0
	while t < segundos:
		h.avanzar(.5)
		t += .5
		if j.hud.texto.text != "" and not vistos.has(j.hud.texto.text):
			vistos.append(j.hud.texto.text)
	return vistos


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	h = j.historia
	var m = j.mate
	var o = j.objetos
	var radio = j.sonido.radio

	# --- La hora se atrasa sin las obligatorias, pero no se clava ni llega a las 03:12.
	Escenas.iniciar(j, escena("tareas"), true, false)
	await cuadros(2)
	verificar(h.etapa == "tareas" and not j.tareas.obligatorias(), "arranca la lista sin hacer")
	var avisos := correr(900.0)
	verificar(h.etapa == "tareas", "sin la lista no hay cierre")
	verificar(
		j.hud.reloj.text > "02:20" and j.hud.reloj.text < "03:00", "el reloj sigue corriendo lento: " + j.hud.reloj.text
	)
	verificar(
		avisos.any(func(a): return "Dos y cuarto" in a or "dos y cuarto" in a), "Nico nota el atraso: " + str(avisos)
	)
	for t in ["basura", "trapear", "reponer"]:
		j.tareas.resolver(t)
	# En 900 s sin tocar nada vinieron el camionero y la llamada de Sergio: se despachan.
	print("  pendiente: cliente=%s llama=%s" % [h.cliente, h.llama])
	j.gente.ocultar("cliente")
	h.cliente = "listo"
	if h.llama != "":
		j.sonido.descolgar()
	h.llama = ""
	correr(600.0)
	if h.llama != "":
		j.sonido.descolgar()
	h.llama = ""
	verificar(h.etapa == "tareas", "sin los tanques no hay cierre, aunque pase mucho tiempo")
	verificar(h.llamadas.get("sergio", 0) >= 1, "Sergio llama si la lista no avanza")
	j.tareas.resolver("tanques")
	var antes: String = j.hud.reloj.text
	correr(160.0)
	verificar(h.etapa == "cierre", "con la lista hecha llega el cierre")
	verificar(j.hud.reloj.text >= antes, "el cierre no atrasa la hora: %s → %s" % [antes, j.hud.reloj.text])
	h.ronda()
	verificar(j.lectura == "lista", "Tab en el cierre es la lista de Sergio")
	j.cerrar()

	# --- El salto: anafe prendido, pava hirviendo y el trapeador en la mano.
	Escenas.iniciar(j, escena("cierre"), true, false)
	await cuadros(2)
	radio.prendida(true)
	radio.estacion(0)
	m.pava_agua = 1.0
	m.pava_temp = 100.0
	m.anafe = true
	# El mate cebado a medio tomar cruza la hora con sus cebadas, pero seco.
	m.termo_temp = 80.0
	m.cebadas = 6
	m._cebar("termo")
	m.usar(m.mate)
	var trapeador: RigidBody3D
	for b in o.lista:
		if b.get_meta("id") == "trapeador":
			trapeador = b
	o.agarrar(trapeador)
	await cuadros(3)
	verificar(o.mano == trapeador, "Nico agarra el trapeador")
	h.guardar()
	h.tarde()
	await cuadros(2)
	verificar(h.etapa == "partida", "salta a las 03:12")
	verificar(not m.anafe, "el anafe quedó apagado")
	verificar(
		m.pava_agua <= .5 and m.pava_agua > 0.0 and m.pava_temp < 50.0,
		"la pava tibia y por la mitad: %.2f %.0f °C" % [m.pava_agua, m.pava_temp]
	)
	verificar(o.mano == null, "Nico no cruza la hora con nada en la mano")
	verificar(
		m.cargado and m.cebadas == 7 and not m.cebado and m.sorbos == 0 and m.seco,
		"el mate se secó en la hora: " + m.resumen()
	)
	verificar(trapeador.position.distance_to(o._inicio[trapeador].origin) < .05, "el trapeador volvió a su lugar")
	verificar(radio._ruido_meta > 0.0 and not radio.corte, "la radio empieza a ensuciarse a las 03:12")

	# --- Clímax sin objetivos: ni avisos por reloj, ni la alarma soplada, ni Tab con instrucciones.
	avisos = correr(5.0)
	await create_timer(6.5).timeout
	verificar("anafe" in aviso(), "Nico recuerda el anafe: " + aviso())
	await cuadros(10)
	verificar(not m.secada and m._vacia_avisada == false, "la pava no se seca en el clímax")
	for id in ["monitor", "visita", "agua", "termo", "llamada", "duda"]:
		h.cambio(id)
		h.tramo = 5
		var vistos := correr(100.0)
		for a in vistos:
			verificar(not a.begins_with(h.OBJETIVOS.get(id, "·")), "%s sin objetivo en pantalla: %s" % [id, a])
			verificar(not ("Con C" in a or "Podés" in a), "%s sin pistas: %s" % [id, a])
		h.ronda()
		verificar(j.lectura == "lista", "Tab en %s es la lista" % id)
		j.cerrar()
		if id in ["visita", "agua", "termo", "duda"]:
			verificar(radio._ruido_meta >= 1.0, "la radio se pierde con el hombre")
	h.cambio("golpes")
	h.ronda()
	verificar(j.lectura == "lista" and not ("atender" in j.hud.parrafo.text), "Tab no revela quién golpea")
	j.cerrar()
	verificar(radio.corte, "a las 03:29 la radio se corta")
	h.cambio("planilla")
	verificar(
		not radio.corte and radio._ruido_meta == 0.0 and radio._meta == radio.ESTACIONES[0].pos,
		"con la retirada vuelve Radio Ruta"
	)
	h.cambio("arqueo")
	verificar(radio.corte, "si él sigue en el vidrio la radio queda muda")

	# --- El vidrio: el reflejo sólo cuando no hay nadie del otro lado.
	j.gente.ubicar("hombre", h.VIDRIO, 0.0)
	for id in ["agua", "llamada", "espera", "golpes"]:
		h.cambio(id)
		h.accion("ventana")
		verificar(not ("reflejo" in aviso()), "con el hombre en el vidrio (%s): %s" % [id, aviso()])
	j.gente.ocultar("hombre")
	h.cambio("llamada")
	h.accion("ventana")
	verificar("reflejo" in aviso(), "sin nadie afuera, el reflejo")

	# --- Sin basura y piso Mariana no llega: ni por tiempo, ni con el resto de la lista hecha.
	j.tareas.reiniciar()
	j.playa.estacionar("ruta")
	h.cambio("turno", "00:51")
	for t in ["reponer", "tanques"]:
		j.tareas.resolver(t)
	h.calma = 0.0
	correr(1500.0)
	if h.llama != "":
		j.sonido.descolgar()
	h.llama = ""
	verificar(
		h.etapa == "turno" and j.hud.reloj.text == "01:12",
		"sin basura ni piso, Mariana no llega y la hora espera en 01:12: " + j.hud.reloj.text
	)
	j.tareas.resolver("trapear")
	correr(600.0)
	if h.llama != "":
		j.sonido.descolgar()
	h.llama = ""
	verificar(h.etapa == "turno" and j.hud.reloj.text == "01:12", "sin la basura tampoco: " + j.hud.reloj.text)
	j.tareas.resolver("basura")
	# Después de una espera tan larga el director achica el respiro (episodio.pulso).
	var respiro: float = h.calma
	verificar(respiro < h.RESPIRO and respiro >= h.RESPIRO * h.PULSO_TOPE, "respiro comprimido: %.1f s" % respiro)
	correr(respiro - 1.0)
	verificar(h.etapa == "turno", "la calma después de la última tarea")
	for k in 12:
		if h.etapa != "turno":
			break
		correr(.5)
	verificar(h.etapa == "llega", "con las tres tareas del local llega Mariana")

	# --- Con el local limpio pero los estantes vacíos, tampoco alcanza con esperar.
	j.tareas.reiniciar()
	j.playa.estacionar("ruta")
	j.tareas.dar_por_hechas(["basura", "trapear"])
	h.cambio("turno", "00:51")
	h.calma = 0.0
	correr(900.0)
	if h.llama != "":
		j.sonido.descolgar()
	h.llama = ""
	verificar(j.tareas.faltan("turno") == ["reponer"], "sólo falta reponer antes de la visita")
	verificar(h.etapa == "turno" and j.hud.reloj.text == "01:12", "Mariana espera la reposición aunque pase el tiempo")

	# --- Al reponer, ni la herramienta ni los tanques pendientes frenan la visita.
	j.tareas.resolver("reponer")
	h.cambio("turno", "01:16")
	h.reloj = 540.0
	h.calma = 0.0
	h.sin_avance = 0.0
	o.agarrar(trapeador)
	correr(89.0)
	verificar(h.etapa == "turno" and o.mano == trapeador, "Mariana espera si Nico está ocupado")
	correr(1.5)
	verificar(h.etapa == "llega" and o.mano == trapeador, "Mariana llega sin quitarle la herramienta")
	for t in ["basura", "trapear", "reponer", "tanques"]:
		j.tareas.resolver(t)
	h.cambio("tareas", "02:09")
	h.cliente = "listo"
	h.llamadas["sergio"] = 1
	h.reloj = 600.0
	h.calma = 5.0
	correr(63.0)
	verificar(h.etapa == "tareas", "el margen del cierre empieza después de la calma")
	correr(2.0)
	verificar(h.etapa == "cierre" and o.mano == trapeador, "el cierre no se traba con la herramienta")
	verificar(j.hud.reloj.text == "02:09", "el reloj no vuelve a las 02:05")

	await probar_descanso()
	await probar_chapa_abierta()
	await probar_director()
	await probar_climax()
	probar_cartas()
	probar_consecuencias()
	await probar_gracia()
	await j.apagar_audio_de_prueba()
	print("SALTO | fallos=", fallos)
	quit(fallos)


## Programa 03:30 en el celular, como lo haría el jugador.
func programar():
	h.celular()
	for t in ["0", "3", "3", "0", "OK"]:
		h.teclear(t)


## Del favor de Mariana a la lista de Rubén: la confirmación de la alarma se lee, el objetivo
## no llega tarde y la hora corre de 01:21 a 01:52 sin clavarse ni saltar.
func probar_descanso():
	Escenas.iniciar(j, escena("favor"), false, false)
	await cuadros(2)
	h.programada = false
	programar()
	verificar(h.programada and h.pendiente == "despedida", "programar en el favor lleva a la despedida")
	h.responder(0)
	verificar(
		h.etapa == "descanso" and "Alarma guardada" in aviso() and j.hud.tiempo > 3.0,
		"la confirmación de la alarma se ve después de la despedida: «%s» %.1f s" % [aviso(), j.hud.tiempo]
	)
	# Mariana cruza el playón, llega al auto y el Renault se acomoda sin esperar los cuadros.
	var horas: Array[String] = [j.hud.reloj.text]
	var vistos := []
	for k in 30:
		vistos.append_array(correr(.5))
		horas.append(j.hud.reloj.text)
	j.gente.ubicar("mariana", h.CONDUCTOR, 0.0)
	h.avanzar(.5)
	j.playa.estacionar("descanso")
	for k in 440:
		if h.etapa != "descanso":
			break
		vistos.append_array(correr(.5))
		horas.append(j.hud.reloj.text)
	verificar(h.etapa == "ruben", "Rubén llega después del descanso")
	verificar(
		not vistos.any(func(v): return "estacionar" in v), "sin objetivo de Mariana ya estacionada: " + str(vistos)
	)
	verificar(j.hud.reloj.text >= "01:45", "Rubén golpea pasadas las 01:45: " + j.hud.reloj.text)
	h.accion("servicio")
	verificar(h.etapa == "envases", "abrir la chapa a Rubén")
	correr(8.0)
	horas.append(j.hud.reloj.text)
	h.accion("ruben")
	h.responder(0)
	verificar(h.etapa == "tareas", "Rubén se va")
	horas.append(j.hud.reloj.text)
	var salto := 0
	for k in range(1, horas.size()):
		var antes := int(horas[k - 1].left(2)) * 60 + int(horas[k - 1].right(2))
		var ahora := int(horas[k].left(2)) * 60 + int(horas[k].right(2))
		verificar(ahora >= antes, "la hora no retrocede: %s → %s" % [horas[k - 1], horas[k]])
		salto = maxi(salto, ahora - antes)
	verificar(salto <= 2, "la hora corre sin saltos (máximo %d min): %s" % [salto, str(horas)])
	verificar(horas.count("01:21") < 20, "la hora no se clava en 01:21: " + str(horas))


## La chapa que Nico dejó abierta antes del descanso: el viento la cierra; con Nico parado en el vano no
## se le cierra encima y Rubén golpea la hoja corrida.
func probar_chapa_abierta():
	var puerta: Dictionary = j.edificio.puertas.servicio
	var vano: Vector3 = puerta.base.global_transform * Vector3(puerta.ancho * .5, 0, 0)
	vano.y = .02
	for parado in [false, true]:
		Escenas.iniciar(j, escena("favor"), false, false)
		await cuadros(2)
		h.programada = false
		programar()
		h.responder(0)
		j.gente.ubicar("mariana", h.CONDUCTOR, 0.0)
		h.avanzar(.5)
		j.playa.estacionar("descanso")
		h.avanzar(.5)
		verificar(h.etapa == "descanso" and h.tramo == 2, "Mariana se acomoda en el descanso")
		puerta.abierta = true
		puerta.moviendo = false
		puerta.hoja.position.x = puerta.destino
		j.nico.position = vano if parado else Vector3(-.16, .02, 3.72)
		j.nico.velocity = Vector3.ZERO
		h.marcas_ritmo.clear()
		var vistos := []
		var cerrada_encima := false
		for k in 900:
			if h.etapa != "descanso":
				break
			h.avanzar(.5)
			await process_frame
			if parado and not puerta.abierta:
				cerrada_encima = true
			if j.hud.texto.text != "" and not vistos.has(j.hud.texto.text):
				vistos.append(j.hud.texto.text)
		var marcas := []
		for fila in h.marcas_ritmo:
			marcas.append(fila[3])
		if parado:
			verificar(not cerrada_encima and puerta.abierta, "la chapa no se cierra sobre Nico parado en el vano")
			verificar(not marcas.has("chapa:viento"), "con Nico en el vano el viento no la cierra")
			verificar(
				h.etapa == "envases" and vistos.has(Copy.t("ruben.golpes_abierta")),
				"Rubén golpea la hoja abierta: %s %s" % [h.etapa, str(vistos)]
			)
		else:
			verificar(not puerta.abierta and marcas.has("chapa:viento"), "el viento cierra la chapa: " + str(marcas))
			verificar(h.etapa == "ruben", "con la chapa cerrada, Rubén golpea y espera: " + h.etapa)
		verificar(marcas.has("ruben:golpes"), "telemetría de los golpes de Rubén: " + str(marcas))
	j.nico.position = Vector3(-.16, .02, 3.72)


## El director de ritmo: estira un poco al apurado y comprime al que lleva mucho o está quieto.
func probar_director():
	Escenas.iniciar(j, escena("tareas"), false, false)
	await cuadros(2)
	j.tareas.dar_por_hechas(["reponer", "tanques"])
	h.cambio("tareas", "01:52")
	# Con la lista hecha al entrar, el tramo llega sobrado: el piso se estira hasta PULSO_APURADO.
	verificar(is_equal_approx(h.pulso(), h.PULSO_APURADO), "apurado: pulso %.2f" % h.pulso())
	verificar(h.piso("tareas") > h.MINIMO_TAREAS, "apurado: el piso de las tareas se estira")
	verificar(is_equal_approx(h.respiro(), h.RESPIRO * h.PULSO_APURADO), "apurado: respiro más largo")
	# Muy pasado del piso: compresión al tope.
	h.reloj = h.MINIMO_TAREAS * 3.0
	verificar(is_equal_approx(h.pulso(), h.PULSO_TOPE), "pasado del piso: pulso %.2f" % h.pulso())
	# Quieto con la lista a medias: comprime aunque el tramo recién empiece.
	j.tareas.reiniciar()
	h.cambio("tareas", "01:52")
	verificar(is_equal_approx(h.pulso(), 1.0), "tramo nuevo con la lista a medias: pulso 1")
	j.nico.velocity = Vector3.ZERO
	for k in 200:
		h.contar_quieto(1.0)
	verificar(is_equal_approx(h.pulso(), h.PULSO_TOPE), "quieto con la lista a medias: pulso %.2f" % h.pulso())
	verificar(h.piso("tareas") < h.MINIMO_TAREAS, "quieto: el piso de las tareas se achica")
	# El margen de las manos nunca se acorta.
	h.manos_desde = -1.0
	j.objetos.agarrar(j.objetos.lista[0])
	verificar(not h.puede_avanzar(true, 60.0), "con algo en la mano, espera")
	h.reloj += 59.0
	verificar(not h.puede_avanzar(true, 60.0), "el margen de las manos no se comprime")
	j.objetos.soltar(false)
	# El descanso hereda la compresión del turno, nunca lo estira.
	h.pulso_turno = h.PULSO_APURADO
	verificar(is_equal_approx(h.piso("descanso"), h.DESCANSO), "el descanso no se estira")
	h.pulso_turno = .8
	verificar(is_equal_approx(h.piso("descanso"), h.DESCANSO * .8), "el descanso se comprime con el turno")
	h.pulso_turno = 1.0
	j.tareas.reiniciar()


## El clímax no se congela: la voz del costado, la chapa y Mariana insisten, la ayuda pedida
## llega aunque Nico no abra, la alarma de 03:30 se puede programar a las 03:27 y silenciarla
## enseguida no borra que sonó.
func probar_climax():
	Escenas.iniciar(j, escena("perdida"), false, false)
	await cuadros(2)
	verificar(not h.programada, "a las 03:27 sin alarma")
	programar()
	verificar(h.programada, "a las 03:27 todavía se puede programar las 03:30: " + j.ui.indicacion.text)
	h.jugar()
	var vistos := correr(60.0)
	verificar(h.etapa == "perdida" and vistos.has("—Nico…"), "la voz del costado insiste: " + str(vistos))

	Escenas.iniciar(j, escena("golpes"), false, false)
	await cuadros(2)
	correr(30.0)
	j.hud.texto.text = ""
	correr(15.0)
	verificar(h.etapa == "golpes" and "Dos golpes" in aviso(), "la chapa vuelve a sonar: " + aviso())
	# Pedir ayuda y no ir a la chapa: después de un rato, la luz de la ruta.
	Escenas.iniciar(j, escena("golpes"), false, false)
	await cuadros(2)
	correr(30.0)
	h.accion("fijo")
	verificar(h.pendiente == "marcar", "el fijo en los golpes")
	h.responder(0)
	h.responder(0)
	h.responder(0)
	verificar(h.pidio == "comisaria" and "esperar" in aviso(), "llamar a la comisaría en los golpes")
	correr(20.0)
	verificar(h.etapa == "golpes", "la ayuda no llega en el acto")
	correr(15.0)
	verificar(h.etapa == "retirada", "la ayuda llega aunque Nico no abra")

	# Mariana adentro y la chapa abierta: ella pide que cierre.
	Escenas.iniciar(j, escena("golpes"), false, false)
	await cuadros(2)
	h.cambio("entrada")
	vistos = correr(45.0)
	verificar(vistos.has("—Cerrá, por favor."), "Mariana insiste con la chapa abierta: " + str(vistos))

	# La alarma silenciada apenas suena: el hombre la escuchó y se queda en la ventanilla.
	Escenas.iniciar(j, escena("espera"), true, false)
	await cuadros(2)
	correr(h.SILENCIO_0329 + 1.0)
	verificar(h.etapa == "alarma" and h.tocando, "suena el despertador")
	h.celular()
	verificar(not h.tocando and h.sono, "silenciada enseguida")
	j.gente.ubicar("mariana", h.CHAPA, -PI / 2)
	vistos = correr(h.DEMORA_GOLPES + 1.0)
	verificar(h.etapa == "golpes", "los golpes después de la alarma")
	verificar(not j.gente.en_camino("hombre"), "el hombre se queda en la ventanilla")
	verificar(vistos.has("—¿Vas a atender eso?"), "el hombre pregunta por la alarma: " + str(vistos))


## Todos los desenlaces posibles según la llamada, la puerta y la charla del vidrio.
func probar_cartas():
	var casos := 0
	for llamada in ["", "mariana", "comisaria", "sergio"]:
		for abierta in [false, true]:
			if llamada == "mariana" and not abierta:
				continue
			if llamada == "" and abierta:
				continue
			for respuesta in ["nada", "alarma", "silencio", "señora"]:
				for f100 in [false, true]:
					h.pidio = llamada
					h.abrio = abierta
					h.encaro = f100
					h.conto = respuesta == "alarma"
					h.callado = respuesta in ["silencio", "señora"]
					h.revelo_el = respuesta == "señora"
					var ayuda: bool = llamada != ""
					h.armar_cartas("amanecer" if ayuda else "seguir")
					var detalle := "%s / puerta %s / %s / F-100 %s" % [llamada, abierta, respuesta, f100]
					var texto := str(h.cartas)
					verificar(h.cartas.has(["diario"]) == (not ayuda), "diario: " + detalle)
					verificar(("F-100" in texto) == f100, "libro: " + detalle)
					verificar(("señora" in texto) == (ayuda and h.revelo_el and not f100), "señora: " + detalle)
					verificar(("03:52" in texto) == (ayuda and not abierta), "puerta: " + detalle)
					verificar(("Llamó ella" in texto) == (llamada == "mariana"), "llamada de Mariana: " + detalle)
					verificar(("linterna" in texto) == (llamada == "sergio"), "llamada a Sergio: " + detalle)
					var hora := ""
					for carta in h.cartas:
						if carta[0] == "diario":
							continue
						verificar(carta[0] > hora, "orden de las horas: " + detalle)
						hora = carta[0]
					verificar(hora == "06:00", "última hora: " + detalle)
					casos += 1
	print("  carteles de final: ", casos, " combinaciones")


## Lo que Nico dijo en la ventanilla y lo que habló con Mariana vuelve en las cartas: el duplicado
## (carpeta o encargado), la ronda, el relevo anunciado, la consulta a Sergio, la hermana y el arqueo.
func probar_consecuencias():
	var casos := 0
	var vendidos: Array[int] = j.mostrador.vendidos.duplicate()
	j.mostrador.vendidos.clear()
	for ruta in ["amanecer", "seguir"]:
		for vale in [false, true]:
			for ronda in [false, true]:
				for relevo in [false, true]:
					for consulta in [false, true]:
						for hermana in [false, true]:
							h.pidio = "comisaria" if ruta == "amanecer" else ""
							h.abrio = ruta == "amanecer"
							h.encaro = false
							h.conto = false
							h.callado = false
							h.revelo_el = false
							h.charla_viaje = false
							h.protegi_vale = vale
							h.le_pregunte = ronda
							h.anuncie_relevo = relevo
							h.consulte_vale = consulta
							h.charla_hermana = hermana
							h.armar_cartas(ruta)
							var texto := str(h.cartas)
							var detalle := (
								"%s / encargado %s / ronda %s / relevo %s / consulta %s / hermana %s"
								% [ruta, vale, ronda, relevo, consulta, hermana]
							)
							var amanecer: bool = ruta == "amanecer"
							var duplicado := (
								("final.amanecer.oficial." if amanecer else "final.seguir.0546_")
								+ ("encargado" if vale else "carpeta")
							)
							verificar(Copy.t(duplicado) in texto, "duplicado: " + detalle)
							verificar(("carpeta azul" in texto) == (not vale), "carpeta azul: " + detalle)
							if amanecer:
								verificar(
									(
										Copy.t(
											(
												"final.amanecer.oficial.ronda"
												if ronda
												else "final.amanecer.oficial.sin_ronda"
											)
										)
										in texto
									),
									"ronda: " + detalle
								)
								verificar(
									(Copy.t("final.amanecer.0600_relevo") in texto) == relevo, "relevo: " + detalle
								)
								verificar((Copy.t("final.amanecer.hermana") in texto) == hermana, "hermana: " + detalle)
								verificar(
									(Copy.t("final.amanecer.0430_sergio") in texto) == consulta, "Sergio: " + detalle
								)
							else:
								verificar((Copy.t("final.seguir.0600_ronda") in texto) == ronda, "ronda: " + detalle)
								verificar(
									(Copy.t("final.seguir.0600_relevo") in texto) == (relevo and not ronda),
									"relevo: " + detalle
								)
								verificar(
									(Copy.t("final.seguir.0552_sergio") in texto) == consulta, "Sergio: " + detalle
								)
								verificar(not ("Vero" in texto), "la hermana no vuelve sin abrir: " + detalle)
							verificar(
								not ("señora" in texto or "F-100" in texto), "sin cartas de otras ramas: " + detalle
							)
							var hora := ""
							for carta in h.cartas:
								if carta[0] == "diario":
									continue
								verificar(carta[0] > hora, "orden de las horas: " + detalle)
								hora = carta[0]
							verificar(hora == "06:00", "última hora: " + detalle)
							casos += 1
	# El arqueo cuenta la plata que entró de verdad: nada, la venta del camionero o el vuelto que no esperó.
	h.le_pregunte = false
	h.anuncie_relevo = false
	h.consulte_vale = false
	h.armar_cartas("seguir")
	verificar("cerraba en cero" in str(h.cartas[0]), "arqueo sin el camionero: " + str(h.cartas[0]))
	for i in j.local.lugares.size():
		if j.local.lugares[i].marca == "derbi":
			j.mostrador.vendidos.append(i)
	h.armar_cartas("seguir")
	verificar(
		"$ 6,70" in str(h.cartas[0]) and "al centavo" in str(h.cartas[0]),
		"arqueo con el camionero: " + str(h.cartas[0])
	)
	h.marcas_ritmo.append([0.0, "02:00", "tareas", "cliente:sin_vuelto"])
	h.armar_cartas("seguir")
	verificar(
		"$ 10,00" in str(h.cartas[0]) and "$ 3,30" in str(h.cartas[0]),
		"arqueo con el vuelto que no esperó: " + str(h.cartas[0])
	)
	h.marcas_ritmo.pop_back()
	j.mostrador.vendidos.assign(vendidos)
	print("  consecuencias en las cartas: ", casos, " combinaciones")


## Quien venía pasando carteles con la E no se saltea el cierre ni arranca otra partida en la portada.
func probar_gracia():
	var e := InputEventKey.new()
	e.keycode = KEY_E
	e.pressed = true
	j.ui.final("Amanecer", "—", ["Volver al título", "Salir"])
	j._input(e)
	verificar(j.ui.modo == "final" and j.is_processing_input(), "la E apenas aparece el cierre lo saltea")
	set_meta(&"tn_gracia_portada", true)
	j.ui.portada(false)
	j._input(e)
	verificar(j.ui.modo == "inicio", "la E en la portada que sigue al final arranca otra partida")
	await create_timer(j.ui.GRACIA + .3).timeout
	verificar(j.ui.gracia == 0.0, "la gracia de la pantalla final no se termina")
	j.ui.limpiar()
