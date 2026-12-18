extends "res://pruebas/prueba_desvio.gd"
## La respuesta depende de qué vio Nico, no de haber abierto una conversación.


func foto_tecla(k: Key):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	root.push_input(e)


func probar():
	await escena()
	empezar(false)
	usar("sergio")
	resp()
	resp()
	ver(d.meta() == Copy.t("encargo.pista_sobre"), "consigna corta")
	d.tiempo_paso = 33.
	ver(d.meta() == Copy.t("encargo.pista_junto_al_fijo"), "referencia visual")
	d.tiempo_paso = 65.
	ver(d.meta() == Copy.t("encargo.objetivo_buscar_sobre"), "detalle completo")
	usar("sobre_fotos")
	usar("vec_kiosquera")
	var foto = j.ui.base.get_node("FotoElvira")
	ver(foto.imagen.get_size() == Vector2(960, 640), "impresión del club")
	ver(not d._opciones_vial().has(Copy.t("preguntas_beto.nico_foto")), "no alcanza con recibirla")
	foto_tecla(KEY_X)
	ver(foto.dorso and not d.datos.has("foto_chata"), "dorso no da la patente")
	foto_tecla(KEY_X)
	foto_tecla(KEY_F)
	ver(foto.cerca and d.leer().datos.get("foto_chata", false), "recuerda el detalle")
	foto_tecla(KEY_F)
	ver(not foto.cerca and h.pendiente == "d/fotos", "mirar no salta la conversación")
	resp()
	resp()
	ver(not foto.is_visible_in_tree(), "se guarda la copia")
	resp()
	usar("vec_mecanico")
	ver(j.ui.opciones[1] == Copy.t("remis.nico_pregunta_por_radio"), "todavía no conoce a Lito")
	resp()
	resp()
	d.vida.barrio("vec_lito")
	resp(1)
	resp()
	ver(not d._opciones_vial().has(Copy.t("visita_beto.nico_pregunta_por_remis")), "la tos no da datos del viaje")
	d.vida.barrio("vec_lito")
	ver(j.ui.opciones[1] == Copy.t("lito.pregunta_voz"), "puede repreguntar por la tos")
	resp()
	resp()
	ver(d._opciones_vial().has(Copy.t("visita_beto.nico_pregunta_por_remis")), "Lito habló de la cantera")
	d.datos.temas_vec_ciclista = 2
	ver(d._opciones_vial().has(Copy.t("preguntas_beto.nico_ciclista")), "camioneta en la huella")
	d.datos.temas_vec_peaton = 2
	d.ir("vial", "vial", true)
	d.atender()
	ver(
		j.ui.opciones.size() <= 5 and j.ui.opciones.has(Copy.t("preguntas_beto.nico_horario")), "advertencia del cierre"
	)
	resp(j.ui.opciones.find(Copy.t("preguntas_beto.nico_foto")))
	ver(j.ui.texto.text == Copy.t("preguntas_beto.beto_foto"), "Beto recuerda el cumpleaños")
	resp()
	resp()
	ver(d.texto("fijo") == Copy.t("verificar_corte.accion_llamar"), "se puede contrastar el corte")
	usar("fijo")
	ver(j.ui.texto.text == Copy.t("verificar_corte.elvira_confirma_sodas"), "testigo del paso por la curva")
	resp()
	ver(d.leer().datos.get("verifico", false) and not d._puede_verificar(), "no se repite la llamada")
	d.ir("familia", "indicar", true)
	ver(d._por_kiosco() == Copy.t("familia.nico_confirma_con_sodero"), "la llamada cambia lo que puede decir")
	d.datos.erase("verifico")
	d.datos.desconfio = false
	ver(
		not d._puede_verificar() and d._por_kiosco() == Copy.t("familia.nico_sugiere_kiosco"), "sin adelantar la trampa"
	)
	await j.apagar_audio_de_prueba()
	print("CONOCIMIENTO | fallos ", fallos)
	quit(int(fallos > 0))
