extends "res://pruebas/arnes.gd"
## El Nokio como lo usa quien juega, con las teclas: apagado al empezar, prenderlo, leer sin que nada se
## marque solo, los números del aviso de la red, la casilla que contesta «Ahora no», responder, la agenda,
## llamar a cada uno según el día, la señal por lugar y el celular en la persecución (se abre y alumbra).
## Los mensajes son los de la muestra de prueba_bandeja: los de la campaña los trae cada día.
const Muestra = preload("res://pruebas/prueba_bandeja.gd")
var cerradas := 0


func menu(id: String):
	var c = j.celular
	ver(c.modo == "menu", "en el menú para ir a " + id)
	for n in c.lineas.size():
		if c.lineas[c.seleccion][1] == id:
			break
		tecla(KEY_DOWN)
	ver(c.lineas[c.seleccion][1] == id, "el menú tiene " + id)
	tecla(KEY_E)


func fila(id: String):
	var c = j.celular
	for n in c.lineas.size():
		if str(c.lineas[c.seleccion][1]) == id:
			return
		tecla(KEY_DOWN)
	ver(false, "no está la fila " + id)


func probar():
	await escena()
	empezar(false)
	Muestra.sembrar(j)
	var c = j.celular
	var b = d.bandeja
	c.cerrado.connect(func(): cerradas += 1)
	var atajo := Copy.t("ayuda.atajo.celular")

	# Apagado en la mochila: el atajo no enseña la tecla hasta que alguien lo trae o se prende.
	ver(not c.prendido() and atajo not in j.hud.atajo.text, "apagado, el atajo no nombra el celular")
	c.ensenar()
	ver(atajo in j.hud.atajo.text, "cuando el guion lo trae, sí: " + j.hud.atajo.text)
	d.datos.erase("nokio_atajo")
	tecla(KEY_C)
	ver(j.lectura == "sms" and c.modo == "apagado" and c.abierto, "la tecla lo saca apagado")
	c._process(.02)
	ver(not c.foco_prendido(), "apagado no alumbra")
	for k in [KEY_UP, KEY_DOWN]:
		tecla(k)
	ver(c.modo == "apagado", "las flechas no hacen nada con la pantalla negra")
	tecla(KEY_LEFT)
	ver(not c.abierto and j.lectura == "" and cerradas == 1, "Atrás lo guarda")
	tecla(KEY_C)
	tecla(KEY_E)
	ver(c.prendido() and c.modo == "menu" and d.datos.nokio_prendio == "solo", "prenderlo lo deja en el menú")
	ver(atajo in j.hud.atajo.text or j.hud.conoce("celular", 1), "prendido, el atajo ya lo puede nombrar")
	c._process(.02)
	ver(c.foco_prendido(), "la pantalla prendida cuenta como luz de Nico")
	ver(not c.luz.visible, "de día no prende ninguna luz en el mundo")
	for n in 8:
		tiempo(1.25)
	ver(b.sin_leer() == 4, "entran los cuatro acumulados")
	ver(c.mensajes().size() == 4 and c.mensajes()[0][0] == "p_lunes", "mensajes() los lista, lo más nuevo arriba")
	ver(c.mensajes()[0][1] == Copy.t("movi.mama") and c.mensajes()[0][3] == Copy.t("sms.p_lunes"), "con quién y qué")

	# El aviso de la red: números, y debajo de cada uno de quién es.
	menu("inicio")
	ver(c.modo == "inicio" and c.lineas.size() == 5, "la bandeja")
	fila("p_buscaron")
	tecla(KEY_E)
	ver(c.modo == "leer" and b.estado("p_buscaron") == "leido" and b.sin_leer() == 3, "leer marca sólo ese")
	var resueltos := []
	for renglon in c.cuerpo:
		if renglon[1] == "numero":
			resueltos.append(renglon[0])
	ver(
		(
			resueltos
			== [
				Copy.t("movi.usar_numero", {"nombre": Copy.t("movi.mama")}),
				Copy.t("movi.usar_numero", {"nombre": Copy.t("movi.julian")})
			]
		),
		"cada número con su dueño: %s" % [resueltos]
	)
	for renglon in c.cuerpo:
		var ancho: float = c.LETRA.get_string_size(renglon[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		ver(ancho <= 244.0, "el renglón entra en la pantalla: «%s» (%.0f)" % [renglon[0], ancho])
	ver(c.cuerpo.size() <= c.RENGLONES, "el aviso entra entero en la pantalla (%d renglones)" % c.cuerpo.size())
	# Uno más largo que la pantalla se corre con las flechas, sin pasarse.
	var entero: Array = c.cuerpo.duplicate()
	for n in 6:
		c.cuerpo.append(["renglón de más", ""])
	for n in 30:
		tecla(KEY_DOWN)
	ver(c.primera == c.cuerpo.size() - c.RENGLONES, "un mensaje largo se corre hasta el final (%d)" % c.primera)
	for n in 30:
		tecla(KEY_UP)
	ver(c.primera == 0, "y vuelve al principio")
	c.cuerpo = entero
	ver(c.tecla == Copy.t("movi.numeros"), "ofrece usar un número")
	tecla(KEY_E)
	ver(c.modo == "numeros" and c.lineas.size() == 2, "los dos números")
	j.hud.aviso("")
	tecla(KEY_E)
	ver(not c.abierto and j.hud.texto.text == "", "a la madre no la llama: guarda el teléfono sin decir nada")

	# La casilla: «Llamar *555» contesta la frase de Nico.
	tecla(KEY_C)
	menu("inicio")
	fila("p_casilla")
	tecla(KEY_E)
	ver(c.tecla == Copy.t("movi.llamar_casilla"), "el mensaje de la casilla ofrece llamar")
	tecla(KEY_E)
	ver(not c.abierto and j.hud.texto.text == Copy.t("nico.ahora_no"), "y Nico guarda el teléfono: ahora no")
	ver(not j.hud.lector.abierta and b.cami_estado() == "cerrados", "sin escuchar nada")
	j.hud.aviso("")

	# Responder con las teclas, y Enviados.
	b.llegar("p_martes")
	tecla(KEY_C)
	menu("inicio")
	ver(c.lineas[0][1] == "p_martes" and c.lineas[0][0].begins_with("* "), "el nuevo, arriba y sin leer")
	tecla(KEY_E)
	tecla(KEY_E)
	ver(c.modo == "responder" and c.lineas.size() == 2, "dos respuestas")
	tecla(KEY_DOWN)
	tecla(KEY_E)
	ver(c.modo == "aviso" and c.aviso == Copy.t("movi.enviado"), "mensaje enviado")
	ver(d.leer().datos.sms_envio.p_martes[0] == 1, "la respuesta queda guardada")
	tecla(KEY_LEFT)
	ver(c.modo == "salida" and c.lineas.size() == 2, "Enviados: la respuesta y la fila de Cami")
	tecla(KEY_E)
	ver(c.modo == "aviso" and c.aviso == Copy.t("sms.p_r_mentira"), "se puede releer lo enviado")
	tecla(KEY_LEFT)
	fila(b.CAMI)
	tecla(KEY_E)
	ver(not c.abierto and j.hud.texto.text == Copy.t("nico.ahora_no"), "la fila de Cami en Enviados tampoco abre")
	j.hud.aviso("")
	tecla(KEY_C)
	menu("inicio")
	tecla(KEY_E)
	ver(c.modo == "leer" and c.tecla == "", "ya contestado, no ofrece responder otra vez")
	j.cerrar()

	# La agenda y a quién se puede llamar.
	ver(c.contactos() == ["mama", "cami", "julian"], "la agenda del principio")
	c.agendar("sergio")
	c.agendar("sergio")
	ver(c.contactos() == ["mama", "cami", "julian", "sergio"], "Sergio entra cuando pide el número")
	tecla(KEY_C)
	menu("agenda")
	fila("cami")
	tecla(KEY_E)
	ver(c.modo == "aviso" and c.aviso == Copy.t("movi.llamar_cami"), "Cami: la operadora")
	tecla(KEY_LEFT)
	fila("sergio")
	tecla(KEY_E)
	ver(c.aviso == Copy.t("movi.llamar_sergio"), "Sergio: el contestador")
	tecla(KEY_LEFT)
	fila("julian")
	tecla(KEY_E)
	ver(not c.abierto and j.hud.texto.text == "", "Julián, el martes: cierra sin marcar y sin texto")
	momento(j, "visita")
	c.llamar("julian")
	ver(c.modo == "aviso" and c.aviso == Copy.t("movi.llamar_julian"), "Julián, el viernes: apagado")
	d.ir("sab_turno", true)
	c.llamar("julian")
	ver(c.aviso == Copy.t("movi.llamar_julian") and not d.datos.has("sab_llamo_julian"), "el sábado temprano, igual")
	d.ir("sab_estacion", true)
	j.sin_congelar = true
	c.presentar("", "inicio")
	c.llamar("julian")
	ver(d.datos.get("sab_llamo_julian", false), "el sábado después del fijo, suena en el mundo")
	ver(c.aviso == Copy.t("movi.llamando", {"nombre": Copy.t("movi.julian")}), "y el aparato dice que llama")

	# En la persecución el mundo no se detiene: el Nokio se abre igual y su pantalla es luz.
	j.adentro = false
	c._process(.02)
	ver(c.abierto and c.foco_prendido(), "abierto con el mundo andando, es una luz")
	ver(c.luz.visible and c.luz.spot_range < 5.0 and not c.luz.shadow_enabled, "de noche y afuera alumbra apenas")
	var corriente: String = j.corriente.estado
	j.adentro = true
	j.corriente.estado = "red"
	c._process(.02)
	ver(not c.luz.visible and c.foco_prendido(), "adentro y con corriente no hace falta: sólo se ve la pantalla")
	j.corriente.estado = "apagon"
	c._process(.02)
	ver(c.luz.visible, "en el apagón, adentro también alumbra")
	j.corriente.estado = corriente
	var antes: float = d.segundos
	tiempo(1.0)
	ver(d.segundos == antes, "el director espera con el celular abierto")
	j.cerrar()
	c._process(.02)
	ver(not c.foco_prendido() and not c.luz.visible, "guardado, no alumbra")
	j.sin_congelar = false

	# Sin señal no se llama ni se contesta; lo guardado se sigue leyendo.
	momento(j, PRIMERO)
	b.llegar("p_viernes")
	j.nico.global_position = Vector3(-10, 0, 40)
	ver(c.senal() == 0, "sin señal en el fondo")
	c.presentar("p_viernes", "leer")
	tecla(KEY_E)
	tecla(KEY_E)
	ver(c.modo == "aviso" and c.aviso == Copy.t("movi.fallo") and b.respondido("p_viernes") < 0, "no manda sin señal")
	tecla(KEY_LEFT)
	ver(c.modo == "leer", "y vuelve al mensaje")
	c.llamar("cami")
	ver(c.aviso == Copy.t("movi.fallo"), "tampoco llama")
	j.nico.global_position = Vector3(0.5, 0, 2.5)

	# Otro papel baja el celular.
	j.ver("ticket", "Ticket", "1")
	ver(not c.abierto and j.lectura == "ticket", "abrir otro papel guarda el celular")
	j.cerrar()
	ver(cerradas >= 8, "cada vez que se guarda, avisa (%d)" % cerradas)
	print("CELULAR | errores=", fallos)
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	quit(1 if fallos else 0)
