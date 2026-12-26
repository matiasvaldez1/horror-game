extends SceneTree
## La ayuda de pantalla, los avisos y el atajo: legibles en cualquier tamaño de letra, sin pisarse y
## callando lo que quien juega ya aprendió. Sin ventana; usa un ajustes.cfg propio.
const Copy = preload("res://copy.gd")
var fallos := 0
var j
var archivo := "user://prueba_hud_%s.cfg" % OS.get_process_id()


func _initialize():
	set_meta(&"tn_archivo_ajustes", archivo)
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle)


func px(c: Control) -> int:
	return c.get_theme_font_size("font_size")


## Con ventana guarda la captura en /tmp (sin ventana no hace nada).
func foto(nombre: String):
	if DisplayServer.get_name() == "headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/turno_hud_" + nombre + ".png")


## La peor ayuda con algo en la mano: reponer, mantener la tecla, tomar y dejar.
func peor() -> String:
	var h = j.hud
	return (
		"    "
		. join(
			[
				h.tecla("usar") + Copy.t("tareas.accion.reponer") + "  ·  " + j.tareas.guia_caja(),
				h.tecla("tomar") + Copy.t("mate.accion.acomodar_bombilla"),
				Copy.t("ayuda.dejar"),
			]
		)
	)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	var h = j.hud
	j.ui.aceptada.emit(j.ui.opciones.find(Copy.t("portada.explorar_estacion")))
	await create_timer(.5).timeout
	# Legibilidad: la ayuda, el aviso y el atajo no bajan de 13 px en 1152x648 y siguen legibles en 1024x576.
	for letra in h.ESCALAS:
		h.reescalar(j, h.ESCALAS[letra])
		for c in [h.prompt, h.texto, h.atajo]:
			verificar(px(c) >= h.MINIMO, "%s: %s mide %d px" % [letra, c.name, px(c)])
			verificar(px(c) * 1024.0 / 1152.0 >= 11.5, "%s: %s ilegible en 1024x576" % [letra, c.name])
		h.ayuda(peor(), true)
		var fuente: Font = h.prompt.get_theme_font("font")
		var renglon: float = fuente.get_height(px(h.prompt))
		var alto: float = h.alto_ayuda()
		var renglones := roundi(alto / renglon)
		var abajo: float = h.prompt.position.y + alto
		verificar(renglones <= 2, "%s: la peor ayuda ocupa %d renglones" % [letra, renglones])
		verificar(abajo <= h.AVISO - 4, "%s: la ayuda (%.0f) pisa el aviso (%.0f)" % [letra, abajo, h.AVISO])
		verificar(h.prompt.size.x <= 972 and h.prompt.position.x >= 90, "%s: la ayuda entra en el ancho" % letra)
		var una: float = fuente.get_string_size(peor(), HORIZONTAL_ALIGNMENT_LEFT, -1, px(h.prompt)).x
		verificar(renglones == 1 or una > 972, "%s: corta sin necesidad" % letra)
		verificar(h.texto.position.y == h.AVISO, "%s: el aviso sigue en su lugar" % letra)
		if letra in ["Chico", "Muy grande"]:
			h.aviso("Me quedé solo. La lista estaba al lado de la caja.", 5.0)
			await foto("ayuda_" + letra.replace(" ", "_").to_lower())
		print(
			(
				"HUD | %s  ayuda %d px  aviso %d px  atajo %d px  peor %.0f px en %d renglón(es), termina en %.0f"
				% [letra, px(h.prompt), px(h.texto), px(h.atajo), una, renglones, abajo]
			)
		)
		# Los papeles: con «Muy grande» la hoja crece y la letra entra.
		var largo := ""
		for i in 22:
			largo += "[    ]    Renglón %d de la lista de Sergio con algo para hacer antes de las tres.\n" % i
		h.leer("Lista", largo)
		var caja := fuente.get_multiline_string_size(
			largo,
			HORIZONTAL_ALIGNMENT_LEFT,
			h.parrafo.size.x,
			px(h.parrafo),
			-1,
			TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND
		)
		verificar(
			caja.y <= h.parrafo.size.y + 1, "%s: el papel no entra (%.0f de %.0f)" % [letra, caja.y, h.parrafo.size.y]
		)
		verificar(px(h.parrafo) >= 13, "%s: la letra del papel baja de 13" % letra)
		if letra == "Muy grande":
			verificar(px(h.parrafo) > 16 or caja.y > h.parrafo.size.y * .9, "Muy grande agranda el papel")
		j.cerrar()
	h.reescalar(j, 1.0)
	h.ayuda("", false)
	j.poner_pausa(true)
	await foto("pausa")
	verificar("CON ALGO EN LA MANO" in h.controles_pausa.text and "ATAJOS" in h.controles_atajos.text, "pausa agrupada")
	j.poner_pausa(false)
	# Los avisos hacen cola: el nuevo se ve ya y el cortado vuelve después; lo que espera no pisa.
	# Una etapa nueva corta el aviso de la portada (tiempo a cero) y vacía la cola.
	h.tiempo = 0.0
	h._process(.01)
	verificar(h.cola.is_empty(), "cortar el aviso vacía la cola")
	h.aviso("Primero.", 3.0)
	h._process(.2)
	h.aviso("Segundo, que llega enseguida.", 3.0)
	verificar(
		h.texto.text == "Segundo, que llega enseguida." and h.cola.size() == 1, "el nuevo se ve y el cortado espera"
	)
	h.aviso("Algo que puede esperar.", 3.0, 0)
	verificar(h.texto.text == "Segundo, que llega enseguida." and h.cola.size() == 2, "lo de prioridad baja espera")
	for i in 80:
		h._process(.1)
		if h.texto.text != "Segundo, que llega enseguida." and h.tiempo > 0.0:
			break
	verificar(h.texto.text == "Primero.", "el cortado vuelve: " + h.texto.text)
	for i in 60:
		h._process(.1)
	verificar(h.texto.text == "Algo que puede esperar." and h.cola.is_empty(), "y después el que esperaba")
	h.aviso("A", 3.0, 1, "baul")
	h.aviso("B", 3.0, 1, "baul")
	verificar(h.texto.text == "B" and h.cola.is_empty(), "el siguiente pensamiento reemplaza al anterior")
	h.aviso("Interrupción", 3.0)
	h.aviso("C", 3.0, 1, "baul")
	verificar(h.cola.size() == 1 and h.cola.front().texto == "Interrupción", "descarta también las pistas pendientes")
	h.aviso("")
	var largo := "Un aviso largo que tiene que quedarse en pantalla el tiempo suficiente para leerlo sin apuro."
	h.aviso(largo, 2.0)
	verificar(h.tiempo > 6.0, "el tiempo sigue al largo: %.1f s" % h.tiempo)
	h.aviso("Otro.", 3.0)
	h.texto.text = "-"
	h._process(.1)
	verificar(h.cola.is_empty() and h.texto.text == "-", "un texto puesto a mano descarta la cola")
	h.tiempo = 0.0
	# Subtítulos apagados y con fondo.
	j.ajustes.cambiar("fondo", 60)
	h.aviso("Con fondo.", 3.0)
	h._process(.05)
	verificar(h.fondo_aviso.visible and h.fondo_aviso.size.x < 900, "el fondo sigue al texto")
	j.ajustes.cambiar("subtitulos", false)
	h._process(.05)
	verificar(h.texto.self_modulate.a == 0.0 and not h.fondo_aviso.visible, "subtítulos apagados")
	j.ajustes.cambiar("subtitulos", true)
	j.ajustes.cambiar("fondo", 0)
	# El atajo de arriba: tenue, y cada tecla se va con su primer uso. El celular arranca apagado en la
	# mochila: su tecla no se nombra hasta que se prende o el guion lo trae.
	h.atajos(true)
	verificar(
		not "Celular" in h.atajo.text and "Pendientes" in h.atajo.text and "Mapa" in h.atajo.text,
		"el celular apagado no se anuncia"
	)
	j.desvio.activo = true
	j.celular.ensenar()
	verificar(
		(
			"Celular" in h.atajo.text
			and "Pendientes" in h.atajo.text
			and "Mapa" in h.atajo.text
			and h.atajo.modulate.a < 1.0
		),
		"atajo tenue"
	)
	h.usado("celular")
	verificar(
		not "Celular" in h.atajo.text and "Pendientes" in h.atajo.text and "Mapa" in h.atajo.text,
		"el celular se va al usarlo"
	)
	h.usado("ronda")
	verificar(h.atajo.text == "", "la ronda también")
	j.desvio.datos.erase("nokio_atajo")
	j.desvio.activo = false
	# La hoja de lectura del Nokio comparte el panel de los papeles: abre, tapa lo demás y cierra con él.
	h.leer(
		"Cami", "Lunes 6/11\n\nYo  23:48\nSe a que hora salis y se por donde volves", null, {"como": "hilo", "yo": "Yo"}
	)
	verificar(h.lector.abierta and h.panel.visible and h.parrafo.text == "", "la hoja de lectura ocupa el panel")
	verificar(h.lector.paso("6/11 23:48"), "y lleva la cuenta de lo que pasó por la pantalla")
	verificar(not h.texto.visible and not h.prompt.visible, "sin avisos ni ayuda encima")
	h.leer("Ticket", "Un papel cualquiera.")
	verificar(not h.lector.abierta and h.parrafo.text == "Un papel cualquiera.", "otro papel la cierra")
	h.leer("Cami", "Yo  23:48\nPensalo", null, {"como": "hilo", "yo": "Yo"})
	h.cerrar()
	verificar(not h.lector.abierta and not h.panel.visible and h.texto.visible, "cerrar el panel cierra la hoja")
	# La línea de ayuda de fuera de la ficción, en la pausa y en sus créditos.
	j.poner_pausa(true)
	verificar(h.linea_ayuda.is_visible_in_tree() and h.linea_ayuda.text == Copy.t("ayuda.linea"), "la línea de ayuda")
	verificar("144" in h.linea_ayuda.text, "con el número")
	var caja: Rect2 = h.linea_ayuda.get_global_rect()
	verificar(caja.position.x >= 40 and caja.end.x <= 1112 and caja.end.y <= 624, "dentro de los márgenes")
	verificar(caja.position.y >= h.boton_opciones.get_global_rect().end.y, "debajo de las opciones")
	h.abrir_creditos()
	var en_creditos := 0
	for l in h.creditos_pausa.find_children("*", "Label", true, false):
		en_creditos += int(l.text == Copy.t("ayuda.linea"))
	verificar(en_creditos == 1, "también en los créditos de la pausa")
	h.cerrar_creditos()
	j.poner_pausa(false)
	# La ayuda con algo en la mano se acorta después de tres usos.
	verificar(not h.conoce("tirar"), "tirar sin aprender")
	for i in 3:
		h.usado("tirar")
	verificar(h.conoce("tirar"), "tirar aprendido")
	# Rótulos de sonido: un ladrido a la derecha de Nico.
	j.ajustes.cambiar("rotulos", true)
	h.rotular("trueno_cerca")
	verificar(Copy.t("ayuda.sonido.trueno_cerca") in h.sonidos.text, "rótulo a pedido: " + h.sonidos.text)
	var cam: Camera3D = j.nico.cam
	j.sonido.play_fx("perro_ladrido0", cam.global_position + cam.global_basis.x * 3.0)
	h._process(.05)
	verificar(Copy.t("ayuda.sonido.ladrido") + "  →" in h.sonidos.text, "el ladrido con su lado: " + h.sonidos.text)
	for i in 50:
		h._process(.1)
	verificar(h.sonidos.text == "", "los rótulos se van")
	j.ajustes.cambiar("rotulos", false)
	h.rotular("trueno_cerca")
	verificar(h.sonidos.text == "", "sin rótulos no se escribe nada")
	await j.apagar_audio_de_prueba()
	await create_timer(.15).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(archivo))
	print("HUD · fallos ", fallos)
	quit(1 if fallos else 0)
