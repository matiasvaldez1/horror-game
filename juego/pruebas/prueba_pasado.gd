extends "res://pruebas/prueba_desvio.gd"
## El pasado de Nico. Una vuelta que atiende todo y una de alguien que no sabe qué hacer:
## deja sonar el celular, anda en bici, tiene una visita encima o está sin señal. Nada traba el turno.


## Con el jugador libre y el HUD callado, como si pasara el tiempo sin tocar nada.
func esperar(s: float):
	for n in ceili(s / DT):
		j.hud.tiempo = 0.
		h.avanzar(DT)


func textos_libreta() -> String:
	var todo := ""
	for nota in preload("res://libreta.gd").apuntes(d):
		todo += nota[1] + "\n"
	return todo


func atendiendo(id: String) -> bool:
	return d.pasado.sonando == id


func probar():
	await escena()
	empezar(false)
	d.seguir()
	var p = d.pasado
	var c = j.celular
	ver(p != null and p.sonando == "", "el pasado está montado y callado")

	# 12:00 · Un número privado. Atiende y nadie habla.
	d.ir("regreso", "libro", true)
	esperar(20)
	ver(not atendiendo("privado"), "todavía no suena al llegar")
	esperar(12)
	ver(atendiendo("privado"), "suena el privado al mediodía")
	tecla(KEY_C)
	ver(
		j.ui.modo == "dialogo" and j.ui.cabecera.text == Copy.t("pasado.privado"),
		"atender abre la llamada, no la bandeja"
	)
	ver(p._callado, "el ambiente se aleja al atender")
	resp(1)
	ver(j.ui.modo == "" and d.datos.get("pasado_privado", "") == "atendida", "cortan y vuelve el control")
	ver(not p._callado, "el ambiente vuelve al cortar")
	ver(textos_libreta().contains(Copy.t("pasado.nota_privado")), "Nico lo anota")
	tecla(KEY_C)
	ver(j.lectura == "sms" and c.visible, "sin llamada, C abre el celular")
	j.cerrar()

	# 16:20 · Sergio pregunta por el taller, mamá escribe y llama Rocío.
	d.ir("turno", "limpiar", true)
	usar("sergio")
	ver(j.ui.texto.text == Copy.t("pasado.sergio_pregunta"), "Sergio pregunta por el taller")
	resp(0)
	ver(j.ui.texto.text == Copy.t("pasado.sergio_valora"), "valora la verdad")
	resp(0)
	ver(j.ui.texto.text == Copy.t("pasado.sergio_osvaldo"), "habla de Osvaldo")
	resp(1)
	ver(j.ui.modo == "" and d.datos.get("sergio_historial", "") == "verdad", "la charla queda guardada")
	usar("sergio")
	ver(j.ui.modo == "", "la charla no se repite")
	esperar(65)
	ver(d.datos.has("pasado_sms_madre"), "llega el mensaje de mamá")
	var lista: Array = c.mensajes()
	var madre := -1
	var hermana := -1
	for i in lista.size():
		if lista[i][2] == Copy.t("pasado.sms_madre_senor"):
			madre = i
		if lista[i][2] == Copy.t("movi.hermana_micro"):
			hermana = i
	ver(madre > hermana and hermana >= 0 and madre == lista.size() - 1, "el mensaje de mamá llega después del de Vero")
	esperar(60)
	ver(atendiendo("rocio"), "llama Rocío")
	tecla(KEY_C)
	ver(j.ui.cabecera.text == Copy.t("movi.rocio"), "es Rocío")
	resp(1)
	resp(0)
	ver(j.ui.texto.text == Copy.t("pasado.rocio_hombre"), "un hombre preguntó por él")
	resp(0)
	ver(j.ui.texto.text == Copy.t("pasado.rocio_numero"), "Rocío le pide que cambie el número")
	resp(0)
	ver(j.ui.modo == "" and d.datos.get("rocio_dijo", "") == "mentira", "fin de la llamada de Rocío")
	ver(textos_libreta().contains(Copy.t("pasado.nota_rocio")), "anota lo de Rocío")
	ver(textos_libreta().contains(Copy.t("pasado.nota_sergio_verdad")), "anota la charla con Sergio")

	# Sentado: la billetera.
	# La cámara de la charla tarda en soltar a Nico: un jugador espera ese segundo antes de sentarse.
	for n in 60:
		if not j.conversacion.activo:
			break
		j.conversacion._process(.1)
	j.nico.position = j.descanso.ASIENTOS.silla_caja + Vector3(0, 0, -1.)
	j.descanso.accion("silla_caja")
	ver(j.descanso.silla == "silla_caja", "Nico se sienta en la silla de la caja")
	j.descanso._t = 1.
	ver(j.descanso.pista("").contains(Copy.t("pasado.billetera_ayuda")), "la ayuda ofrece la billetera")
	var clic := InputEventMouseButton.new()
	clic.button_index = MOUSE_BUTTON_RIGHT
	clic.pressed = true
	j._input(clic)
	ver(j.lectura == "billetera" and j.hud.video.visible and j.hud.video.texture != null, "la foto se ve")
	ver(
		j.hud.video.texture != null and j.hud.video.texture.get_size() == Vector2(560, 420),
		"la foto ocupa el cuadro del papel"
	)
	j.cerrar()
	esperar(.1)
	ver(j.hud.texto.text == Copy.t("pasado.billetera_nota"), "Nico piensa al guardarla")
	ver(textos_libreta().contains(Copy.t("pasado.nota_billetera")), "anota la foto")
	j.descanso.reiniciar()

	# 19:46 · Un 011 pregunta por Nicolás. Sergio se despide según la charla.
	d.ir("relevo", "tanques", true)
	esperar(52)
	ver(atendiendo("capital"), "llama un 011 de Buenos Aires")
	tecla(KEY_C)
	ver(j.ui.texto.text == Copy.t("pasado.capital_pregunta"), "pregunta por Nicolás")
	resp(1)
	resp(0)
	ver(d.datos.get("capital_dijo", "") == "no" and j.ui.modo == "", "dice que está equivocado")
	j.tareas.resolver("tanques")
	tiempo(.3)
	usar("planilla_relevo")
	usar("sergio")
	resp(0)
	resp()
	ver(j.ui.texto.text == Copy.t("pasado.sergio_cierre_verdad"), "Sergio se acuerda de la charla")
	resp()
	ver(d.fase == "familia", "el relevo sigue a la familia")
	ver(p.perdidas().is_empty(), "atendió todo: no hay perdidas")

	# 06:14 · Vuelve la señal: te buscaron a las 03:14.
	d.ir("amanecer", "umbral", true)
	# El reloj del tramo arranca después de la entrada al amanecer: hasta medio minuto de juego.
	for n in 40:
		if d.datos.has("pasado_sms_avisos"):
			break
		esperar(1)
	ver(d.datos.has("pasado_sms_avisos"), "llega el aviso de la compañía")
	lista = c.mensajes()
	ver(lista.back()[2] == Copy.t("movi.amanecer"), "el último sigue siendo el de mamá")
	ver(lista[lista.size() - 2][2] == Copy.t("pasado.sms_buscaron"), "el aviso llega justo antes")
	ver(c.remitente(lista[lista.size() - 2][0]) == Copy.t("pasado.remitente_avisos"), "lo firma la compañía")
	tecla(KEY_C)
	c.actual = lista.size() - 2
	c._cambiar("leer")
	ver(c.tecla == "", "el aviso no se contesta")
	j.cerrar()
	ver(textos_libreta().contains(Copy.t("pasado.nota_buscaron")), "Nico anota la hora")
	ver(d.leer().datos.get("pasado_capital", "") == "atendida", "todo queda en la partida")
	await j.apagar_audio_de_prueba()

	# Un jugador que no atiende nada.
	await escena()
	empezar(false)
	d.seguir()
	p = d.pasado
	c = j.celular
	d.ir("regreso", "libro", true)
	esperar(31)
	ver(atendiendo("privado"), "suena")
	esperar(15)
	ver(p.sonando == "" and d.datos.get("pasado_privado", "") == "perdida", "deja de sonar sola y queda perdida")
	ver(textos_libreta().contains(Copy.t("pasado.nota_privado_perdida")), "la perdida también se anota")
	tecla(KEY_C)
	ver(j.lectura == "sms", "después de perderla, C abre el celular")
	c._cambiar("historial")
	ver(c.lineas.size() == 1 and c.lineas[0][1] == "privado", "la perdida está en el historial")
	c._aceptar()
	ver(c.aviso == Copy.t("pasado.devolver_privado"), "un privado no se puede devolver")
	j.cerrar()

	# En bici no empieza a sonar. Al bajarse, sí.
	d.ir("turno", "limpiar", true)
	j.paseo.bici.montado = true
	esperar(125)
	ver(p.sonando == "", "no suena mientras pedalea")
	j.paseo.bici.montado = false
	esperar(1)
	ver(atendiendo("rocio"), "suena al bajarse")
	# Una visita que llega con el teléfono sonando se lleva la llamada.
	d.aviso_pendiente = true
	esperar(.2)
	ver(p.sonando == "" and d.datos.get("pasado_rocio", "") == "perdida", "la visita corta el timbre")
	d.aviso_pendiente = false
	usar("sergio")
	resp(2)
	resp()
	ver(d.datos.get("sergio_historial", "") == "corto" and j.ui.modo == "", "contestarle mal a Sergio")

	# Sin señal no entra nada, por más que espere.
	for f in ["comprobar", "buscar", "amenaza"]:
		d.ir(f, "revisar" if f == "comprobar" else "cliente", true)
		d.aviso_pendiente = false
		esperar(60)
		ver(p.sonando == "", "sin llamadas sin señal en " + f)
	ver(not d.leer().datos.has("pasado_capital"), "el 011 no llamó: se perdió el relevo entero")
	ver(not textos_libreta().contains(Copy.t("pasado.nota_capital_si")), "no anota lo que no pasó")
	d.datos.sergio_cierre = false
	ver(p.cierre_sergio() and j.ui.texto.text == Copy.t("pasado.sergio_cierre_corto"), "Sergio desconfía")
	print("Pasado de Nico · ", fallos, " fallos")
	await j.apagar_audio_de_prueba()
	quit(int(fallos > 0))
