extends "res://tmp_qa_mostrador_lib.gd"

func entregar():
	await sacar("cigarrera", "derbi")
	qlog("dejar derbi: " + await a_la_bandeja())
	await sacar("heladera1", "cola_coca")
	qlog("dejar cola: " + await a_la_bandeja())
	await correr(2.0)
	qlog("tras entregar cliente=" + h.cliente + " pago=" + str(m.pago) + " vuelto=" + str(m.vuelto) + " " + estado_bandeja())

func caso():
	# --- B1: se cansa en el cobro sin que se guarde la plata
	await con_camionero()
	await pedir()
	await entregar()
	h.cliente_t = 119.9
	await correr(.5)
	qlog("timeout cobro: cliente=" + h.cliente + " aviso=" + j.hud.texto.text + " importe=" + str(m.importe))
	for k in 900:
		if h.cliente == "listo":
			break
		h.avanzar(1.0 / 30.0)
		await process_frame
	qlog("se fue: cliente=" + h.cliente + " " + estado_bandeja())
	var t := await mirar(CAJA_DESDE, j.local.visor.global_position + Vector3(0, -.11, .1))
	qlog("caja tras irse prompt=[" + t + "]")
	await mirar(BANDEJA_DESDE, m.billete.global_position)
	tecla(KEY_E)
	qlog("agarro billete mano=" + (str(o.mano.get_meta("nombre")) if o.mano else "null"))
	t = await mirar(CAJA_DESDE, m.cajon_area.global_position)
	qlog("cajon (cerrado) con billete tras irse prompt=[" + t + "] abierto=" + str(m.cajon_abierto))
	# lo abro a mano como si hubiera quedado abierto
	m.abrir_cajon()
	await cuadros(20)
	t = await mirar(CAJA_DESDE, m.cajon_area.global_position)
	qlog("cajon abierto con billete tras irse prompt=[" + t + "]")
	tecla(KEY_E)
	t = await mirar(CAJA_DESDE, m.cajon_area.global_position)
	qlog("cajon abierto sin nada tras irse prompt=[" + t + "]")
	tecla(KEY_E)
	qlog("mano=" + (str(o.mano.get_meta("nombre")) if o.mano else "null"))

	# --- B1b: cajón abierto durante el cobro y cliente se va por timeout -> ¿cajón queda ofreciendo vuelto?
	await con_camionero()
	await pedir()
	await entregar()
	t = await mirar(CAJA_DESDE, j.local.visor.global_position + Vector3(0, -.11, .1))
	tecla(KEY_E)
	await cuadros(60)
	qlog("marcado, cajon abierto=" + str(m.cajon_abierto))
	h.cliente_t = 119.9
	await correr(.5)
	qlog("timeout: " + h.cliente + " aviso=" + j.hud.texto.text)
	t = await mirar(CAJA_DESDE, m.cajon_area.global_position)
	qlog("cajon abierto, cliente yendose, mano vacia prompt=[" + t + "]")
	if t.begins_with("Sacar"):
		tecla(KEY_E)
		qlog("saque vuelto mano=" + (str(o.mano.get_meta("nombre")) if o.mano else "null"))
		qlog("dejar vuelto: " + await a_la_bandeja())
		for k in 900:
			if h.cliente == "listo":
				break
			h.avanzar(1.0 / 30.0)
			await process_frame
		await correr(3.0)
		qlog("cliente=" + h.cliente + " vuelto_dado=" + str(m.vuelto_dado) + " " + estado_bandeja())

	# --- B4: dar el vuelto antes de guardar la plata
	await con_camionero()
	await pedir()
	await entregar()
	await mirar(CAJA_DESDE, j.local.visor.global_position + Vector3(0, -.11, .1))
	tecla(KEY_E)
	await cuadros(60)
	t = await mirar(CAJA_DESDE, m.cajon_area.global_position)
	qlog("B4 cajon sin billete prompt=[" + t + "]")
	tecla(KEY_E)
	qlog("B4 mano=" + (str(o.mano.get_meta("nombre")) if o.mano else "null"))
	qlog("B4 dejar vuelto: " + await a_la_bandeja())
	await correr(2.0)
	qlog("B4 cliente=" + h.cliente + " vuelto_dado=" + str(m.vuelto_dado) + " guardado=" + str(m.guardado) + " " + estado_bandeja())
	h.accion("ventana")
	qlog("B4 hablarle: " + j.hud.texto.text)
	# billete sigue en bandeja: agarrar y guardar
	await mirar(BANDEJA_DESDE, m.billete.global_position)
	tecla(KEY_E)
	t = await mirar(CAJA_DESDE, m.cajon_area.global_position)
	qlog("B4 cajon con billete prompt=[" + t + "]")
	tecla(KEY_E)
	await correr(1.0)
	qlog("B4 cliente=" + h.cliente + " pendiente=" + str(h.pendiente))
