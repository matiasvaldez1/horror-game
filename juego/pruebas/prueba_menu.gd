extends SceneTree
## Portada, presentación, pausa, carga y sonidos de menú de la 3.0 (docs/diseno/UI-3.0.md).
## Mide las reglas de estilo (pocas opciones, texto sin cajas, dos familias de letra, un solo color, la imagen
## libre) y después hace lo que haría alguien que no sabe qué tocar: flechas de más, Esc en cualquier lado,
## teclas a ciegas con el menú apagado, la presentación sin tocar nada. Nada de eso puede trabar ni elegir
## por error. Se ejecuta con --script res://pruebas/prueba_menu.gd.
const Copy = preload("res://copy.gd")
## Un relato de relleno, con párrafos, para probar la placa y la pantalla de lectura sin depender del guion.
const RELATO := "Llegué con la última luz. El surtidor ya estaba prendido.\n\nSergio me dio las llaves sin mirarme las manos.\n\nAhora no."
const Estilo = preload("res://menu_estilo.gd")
const Carga = preload("res://carga.gd")
var fallos := 0
var j
var archivo := "user://prueba_menu_%s.cfg" % OS.get_process_id()
var aceptadas: Array[int] = []
var relatos_cerrados := 0


func _initialize():
	set_meta(&"tn_archivo_ajustes", archivo)
	set_meta(&"tn_partida", archivo + ".partida")
	set_meta(&"tn_ritmo", "")
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle)


func tecla(k: Key):
	var evento := InputEventKey.new()
	evento.keycode = k
	evento.pressed = true
	root.push_input(evento, true)
	evento = evento.duplicate()
	evento.pressed = false
	root.push_input(evento, true)


func cuadros(n: int):
	for i in n:
		await process_frame


func esperar(segundos: float):
	await create_timer(segundos).timeout


## Lo que se ve dentro de `raiz`, de la clase pedida.
func visibles(raiz: Node, clase: String) -> Array:
	var lista := []
	for n in raiz.find_children("*", clase, true, false):
		var visto: bool = n.visible
		var p := n.get_parent()
		while visto and p and p != raiz:
			visto = not p is CanvasItem or p.visible
			p = p.get_parent()
		if visto:
			lista.append(n)
	return lista


func familia(f: Font) -> String:
	if f is FontVariation:
		f = f.base_font
	# La cursiva es la misma familia.
	return f.resource_path.get_file().get_slice("-", 0) if f else ""


## Un solo color: el hueso, más o menos apagado. Nada de naranja, verde ni celeste.
func es_hueso(c: Color) -> bool:
	return absf(c.r - Estilo.HUESO.r) < .02 and absf(c.g - Estilo.HUESO.g) < .02 and absf(c.b - Estilo.HUESO.b) < .02


## Dónde cae el texto de un rótulo, según su alineación (los que parten renglones ocupan su caja entera).
func caja(l: Label) -> Rect2:
	var r: Rect2 = l.get_global_rect()
	if l.autowrap_mode != TextServer.AUTOWRAP_OFF:
		return r
	var ancho: float = minf(r.size.x, l.get_minimum_size().x)
	if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER:
		r.position.x += (r.size.x - ancho) * .5
	elif l.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT:
		r.position.x += r.size.x - ancho
	r.size.x = ancho
	return r


func sin_caja(b: Button) -> bool:
	for estado in ["normal", "hover", "pressed", "focus"]:
		var e := b.get_theme_stylebox(estado)
		if e is StyleBoxFlat and e.draw_center and e.bg_color.a > 0.0:
			return false
	return true


## Las reglas que valen para cualquier pantalla de menú: letra, color, cajas y márgenes.
func revisar_estilo(raiz: Control, nombre: String, serif_obligatoria := true):
	var familias := {}
	for l in visibles(raiz, "Label"):
		if l.text.strip_edges() == "":
			continue
		familias[familia(l.get_theme_font("font"))] = true
		verificar(es_hueso(l.get_theme_color("font_color")), "%s: «%s» fuera del hueso" % [nombre, l.text.left(24)])
		var r := caja(l)
		verificar(r.position.x >= 40 and r.position.y >= 24, "%s: «%s» pegado al borde" % [nombre, l.text.left(24)])
		verificar(r.end.x <= 1152 - 40, "%s: «%s» se sale a la derecha" % [nombre, l.text.left(24)])
	for b in visibles(raiz, "Button"):
		familias[familia(b.get_theme_font("font"))] = true
		verificar(sin_caja(b), "%s: «%s» con caja" % [nombre, b.text])
		verificar(es_hueso(b.get_theme_color("font_color")), "%s: botón «%s» fuera del hueso" % [nombre, b.text])
		verificar(b.text != b.text.to_upper() or b.text.length() < 5, "%s: «%s» en mayúsculas" % [nombre, b.text])
	verificar(visibles(raiz, "Panel").is_empty() and visibles(raiz, "PanelContainer").is_empty(), nombre + ": paneles")
	verificar(familias.size() <= 2, "%s: %d familias de letra (%s)" % [nombre, familias.size(), familias.keys()])
	if serif_obligatoria:
		verificar(familias.has(familia(Estilo.SERIF)), nombre + ": sin la serif")


func revisar_portada():
	var ui = j.ui
	verificar(ui.modo == "inicio" and ui.ficha == "", "arranca en la portada")
	verificar(ui.botones.size() >= 3 and ui.botones.size() <= 6, "portada: %d opciones" % ui.botones.size())
	revisar_estilo(ui.base, "portada")
	var marca := ui.base.find_child("LogoMadrugada", true, false) as Label
	verificar(marca != null and marca.text == Copy.t("portada.marca"), "portada: el nombre")
	var dichos := PackedStringArray()
	for l in visibles(ui.base, "Label"):
		dichos.append(l.text)
	verificar(Copy.t("menu.episodio") in dichos, "portada: el episodio")
	verificar(Copy.t("portada.lugar") in dichos and "Córdoba" in Copy.t("portada.lugar"), "portada: el lugar")
	verificar(dichos.size() <= 4, "portada: %d rótulos además de las opciones" % dichos.size())
	# La imagen respira: el nombre y la lista ocupan la esquina de abajo a la izquierda y nada más.
	var bloque: Rect2 = marca.get_global_rect()
	bloque.size = marca.get_minimum_size()
	for b in ui.botones:
		bloque = bloque.merge(Rect2(b.global_position, b.get_minimum_size()))
	verificar(bloque.end.x < 576, "portada: el texto pasa de la mitad (%d)" % bloque.end.x)
	verificar(bloque.position.y > 216, "portada: el texto sube al tercio de arriba (%d)" % bloque.position.y)
	verificar(visibles(ui.base, "ColorRect").is_empty(), "portada: rectángulos sobre la imagen")
	# La elegida se enciende; las demás quedan apagadas, sin otro color.
	verificar(ui.botones[0].get_theme_color("font_color").a > .95, "portada: la elegida encendida")
	verificar(ui.botones[1].get_theme_color("font_color").a < .7, "portada: el resto apagado")


## Flechas de más, teclas que no son de nada y Esc: la portada sigue en su lugar y no arranca sola.
func tantear_portada():
	var ui = j.ui
	var n: int = ui.botones.size()
	for i in n + 2:
		tecla(KEY_DOWN)
	verificar(ui.seleccion == 2 % n, "portada: bajar da la vuelta (%d)" % ui.seleccion)
	for i in n + 2:
		tecla(KEY_UP)
	verificar(ui.seleccion == 0, "portada: subir da la vuelta")
	for k in [KEY_LEFT, KEY_RIGHT, KEY_TAB, KEY_Q, KEY_M, KEY_F, KEY_SHIFT, KEY_BACKSPACE, KEY_9]:
		tecla(k)
	verificar(ui.modo == "inicio" and ui.ficha == "" and aceptadas.is_empty(), "portada: teclas sueltas no hacen nada")
	tecla(KEY_ESCAPE)
	verificar(ui.seleccion == n - 1 and ui.opciones[n - 1] == Copy.t("portada.salir"), "portada: Esc apunta a Salir")
	verificar(not j.hud.confirma.visible and aceptadas.is_empty(), "portada: Esc no cierra el juego")
	tecla(KEY_ENTER)
	verificar(j.hud.confirma.visible, "portada: Salir pregunta antes")
	revisar_estilo(j.hud.confirma, "¿seguro?")
	verificar(j.hud.confirma_no.has_focus(), "¿seguro?: arranca en No")
	# Enter apurado sobre la pregunta contesta que no.
	tecla(KEY_ENTER)
	verificar(not j.hud.confirma.visible and ui.modo == "inicio", "¿seguro?: Enter apurado no sale")
	tecla(KEY_ENTER)
	tecla(KEY_ESCAPE)
	verificar(not j.hud.confirma.visible and ui.visible, "¿seguro?: Esc vuelve a la portada")
	aceptadas.clear()
	ui.apuntar(0)


## Un rato sin tocar nada: el texto se apaga y queda la imagen. La primera tecla sólo lo trae de vuelta.
func revisar_reposo():
	var ui = j.ui
	ui._quieto = ui.QUIETO - .2
	await esperar(3.6)
	verificar(ui.base.modulate.a < .05 and ui.dormida(), "reposo: el texto se apaga (%.2f)" % ui.base.modulate.a)
	tecla(KEY_ENTER)
	verificar(aceptadas.is_empty() and ui.ficha == "", "reposo: Enter a ciegas no empieza")
	await esperar(.5)
	verificar(ui.base.modulate.a > .95, "reposo: una tecla trae el menú")
	# Dormida otra vez: un clic sobre donde estaba «Empezar» tampoco arranca.
	ui._quieto = ui.QUIETO - .2
	await esperar(3.6)
	var pos: Vector2 = ui.botones[0].get_global_rect().get_center()
	for presionado in [true, false]:
		var clic := InputEventMouseButton.new()
		clic.position = pos
		clic.button_index = MOUSE_BUTTON_LEFT
		clic.pressed = presionado
		root.push_input(clic, true)
	await cuadros(2)
	verificar(aceptadas.is_empty() and ui.ficha == "", "reposo: clic a ciegas no empieza")
	await esperar(.5)
	verificar(ui.base.modulate.a > .95 and not ui.dormida(), "reposo: el clic trae el menú")
	# Mover el mouse también alcanza.
	ui._quieto = ui.QUIETO - .2
	await esperar(3.6)
	var movimiento := InputEventMouseMotion.new()
	movimiento.position = Vector2(900, 200)
	movimiento.relative = Vector2(4, 0)
	root.push_input(movimiento, true)
	await esperar(.5)
	verificar(ui.base.modulate.a > .95, "reposo: el mouse trae el menú")
	# Despierta, Enter sobre «Empezar» sí responde: sin calibrar va al aviso.
	ui.apuntar(0)
	tecla(KEY_ENTER)
	verificar(ui.ficha == "brillo", "portada: Empezar lleva al aviso la primera vez")


func revisar_aviso():
	var ui = j.ui
	revisar_estilo(ui.base, "aviso")
	verificar(ui.botones.size() == 2, "aviso: dos opciones")
	var antes: float = ui.brillo.value
	for i in 4:
		tecla(KEY_RIGHT)
	verificar(ui.brillo.value == antes + 8, "aviso: las flechas mueven el brillo")
	# Quien no entiende la pantalla y aprieta Esc vuelve a la portada con el brillo que tenía.
	tecla(KEY_ESCAPE)
	verificar(ui.ficha == "" and ui.modo == "inicio", "aviso: Esc vuelve a la portada")
	verificar(j.ajustes.valores.brillo == roundi(antes), "aviso: Esc no deja el brillo cambiado")
	verificar(not j.ajustes.valores.calibrado and aceptadas.is_empty(), "aviso: Esc no da por visto el aviso")
	# Créditos, licencias y vuelta, todo con el teclado.
	ui.apuntar(ui.opciones.find(Copy.t("portada.creditos")))
	tecla(KEY_ENTER)
	verificar(ui.ficha == "creditos", "créditos con Enter")
	revisar_estilo(ui.base, "créditos")
	tecla(KEY_DOWN)
	tecla(KEY_ENTER)
	verificar(ui.ficha == "licencias", "licencias con Enter")
	verificar("EB Garamond" in ui.avisos_legales.text, "licencias: EB Garamond con su licencia")
	for i in 6:
		tecla(KEY_DOWN)
	verificar(ui.ficha == "licencias", "licencias: las flechas desplazan, no salen")
	tecla(KEY_ESCAPE)
	verificar(ui.ficha == "creditos", "licencias: Esc vuelve a créditos")
	tecla(KEY_ESCAPE)
	verificar(ui.ficha == "" and ui.opciones[ui.seleccion] == Copy.t("portada.creditos"), "créditos: Esc vuelve")


## La placa del episodio y el relato de Nico. Sin tocar nada tiene que llegar sola hasta «Continuar».
func revisar_presentacion():
	var ui = j.ui
	# El prólogo de la campaña lo trae su paquete: la pantalla se prueba con un relato de relleno.
	var cuerpo := RELATO
	verificar("Ruta Nacional 8" in Copy.t("prologo.lugar") and "Córdoba" in Copy.t("prologo.lugar"), "placa: lugar")
	ui.relato(Copy.t("dia.martes"), cuerpo)
	verificar(ui.modo == "corte" and not ui.relato_listo, "presentación: empieza")
	await esperar(1.6)
	var placa := PackedStringArray()
	for l in visibles(ui._placa, "Label"):
		placa.append(l.text)
	verificar(placa.size() == 3 and Copy.t("menu.episodio") in placa, "placa: episodio, fecha y lugar (%s)" % [placa])
	verificar(Copy.t("dia.martes") in placa and Copy.t("prologo.lugar") in placa, "placa: fecha y lugar")
	verificar(ui._placa.visible and ui._placa.modulate.a > .9, "placa: a la vista")
	verificar(ui._relato.visible_characters == 0, "placa: el relato espera")
	revisar_estilo(ui.base, "placa")
	# Nadie toca nada: la placa se va, el relato se escribe y aparece cómo seguir.
	var limite := 90.0
	while not ui.relato_listo and limite > 0.0:
		await esperar(.5)
		limite -= .5
	verificar(ui.relato_listo, "presentación: sin tocar nada llega al final")
	verificar(not ui._placa.visible, "presentación: la placa no queda encima del relato")
	verificar(ui._relato_aviso.visible and ui._relato.visible_characters == -1, "presentación: «Continuar» a la vista")
	revisar_estilo(ui.base, "relato")
	verificar(relatos_cerrados == 0, "presentación: no sigue sola")
	tecla(KEY_E)
	verificar(relatos_cerrados == 1, "presentación: E sigue")
	# Apurada: la primera E saca la placa, la segunda completa el texto y la tercera sigue.
	ui.relato(Copy.t("dia.martes"), cuerpo)
	await esperar(.4)
	tecla(KEY_E)
	verificar(
		not ui._placa.visible and not ui.relato_listo and relatos_cerrados == 1, "presentación: E saltea la placa"
	)
	await esperar(.6)
	verificar(ui._relato.visible_characters > 0, "presentación: después de la placa escribe")
	tecla(KEY_SPACE)
	verificar(ui.relato_listo and relatos_cerrados == 1, "presentación: Espacio completa el texto")
	tecla(KEY_ENTER)
	verificar(relatos_cerrados == 2, "presentación: Enter sigue")
	# Teclas que no son de nada no la pasan ni la traban.
	ui.relato(Copy.t("dia.martes"), cuerpo)
	for k in [KEY_W, KEY_A, KEY_TAB, KEY_Q, KEY_UP, KEY_1]:
		tecla(k)
	verificar(ui.modo == "corte" and not ui.relato_listo and relatos_cerrados == 2, "presentación: teclas sueltas")
	# Un cartel de hora usa la misma letra.
	ui.corte("00:13", RELATO)
	revisar_estilo(ui.base, "cartel de hora")
	ui.final("Un final", "Una frase.", [Copy.t("final.volver_titulo"), Copy.t("final.salir")])
	revisar_estilo(ui.base, "final")
	ui.limpiar()


func botones_del_menu() -> Array:
	return visibles(j.hud.menu, "Button")


func revisar_pausa():
	var h = j.hud
	# Como entra quien juega: de la portada al turno, y ahí Esc.
	j.historia.jugar()
	await cuadros(2)
	tecla(KEY_ESCAPE)
	await cuadros(2)
	verificar(h.menu.is_visible_in_tree() and h.seguir.has_focus(), "pausa: abre en «Volver»")
	var lista := botones_del_menu()
	verificar(lista.size() <= 5, "pausa: %d opciones" % lista.size())
	revisar_estilo(h.menu, "pausa")
	verificar(is_instance_valid(h.fondo_pausa) and h.fondo_pausa.find_child("Velo", true, false) != null, "pausa: velo")
	var titulo := h.menu.find_child("TituloPausa", true, false) as Label
	verificar(titulo != null and titulo.text == Copy.t("pausa.titulo"), "pausa: título")
	# Flechas de más: el foco da vueltas por la lista y nunca se va del menú.
	var vistos := {}
	for i in lista.size() * 2 + 1:
		tecla(KEY_DOWN)
		var foco := root.gui_get_focus_owner()
		verificar(foco != null and h.menu.is_ancestor_of(foco), "pausa: el foco se va del menú")
		vistos[foco] = true
	verificar(vistos.size() == lista.size(), "pausa: las flechas llegan a %d de %d" % [vistos.size(), lista.size()])
	for k in [KEY_LEFT, KEY_RIGHT, KEY_Q, KEY_M, KEY_9, KEY_F]:
		tecla(k)
	verificar(j.pausa and h.menu.is_visible_in_tree(), "pausa: teclas sueltas no la cierran")
	# Cada subpágina se cierra con Esc y vuelve a la lista; otro Esc cierra la pausa.
	for boton in [h.boton_ayuda, h.boton_opciones]:
		boton.grab_focus()
		tecla(KEY_E)
		await cuadros(2)
		verificar(is_instance_valid(h.creditos_pausa), "pausa: «%s» abre" % boton.text)
		revisar_estilo(h.menu, "pausa · " + boton.text)
		verificar(botones_del_menu().size() <= 5, "pausa · %s: opciones de más" % boton.text)
		tecla(KEY_ESCAPE)
		await cuadros(2)
		verificar(j.pausa and not is_instance_valid(h.creditos_pausa), "pausa: Esc cierra «%s»" % boton.text)
		verificar(h.seguir.is_visible_in_tree(), "pausa: la lista vuelve después de «%s»" % boton.text)
	# Ajustes desde la pausa y vuelta.
	h.boton_ajustes.grab_focus()
	tecla(KEY_E)
	await cuadros(2)
	verificar(j.ajustes.visible, "pausa: Ajustes abre")
	for ficha in j.ajustes.FICHAS:
		j.ajustes.mostrar_ficha(ficha)
		revisar_estilo(j.ajustes, "ajustes · " + ficha)
	tecla(KEY_ESCAPE)
	await cuadros(2)
	verificar(not j.ajustes.visible and j.pausa, "ajustes: Esc vuelve a la pausa")
	# «Volver al título» pregunta; Esc y Enter apurado dejan todo como estaba.
	for b in botones_del_menu():
		if b.text == Copy.t("pausa.volver_titulo"):
			b.grab_focus()
	tecla(KEY_E)
	verificar(h.confirma.visible and h.confirma_no.has_focus(), "pausa: volver al título pregunta")
	tecla(KEY_ENTER)
	verificar(not h.confirma.visible and j.pausa, "pausa: Enter apurado se queda")
	tecla(KEY_ESCAPE)
	await cuadros(2)
	verificar(not j.pausa and not h.menu.is_visible_in_tree(), "pausa: Esc la cierra")
	# El menú suena con lo nuevo.
	verificar(h.voz_menu != null and h.voz_menu.stream != null, "pausa: sonido de menú")


func revisar_carga():
	var carga = Carga.new()
	root.add_child(carga)
	# Sin ventana no hay cuadro dibujado que esperar: la etapa se pone a mano.
	if DisplayServer.get_name() == "headless":
		carga.rotulo.text = Copy.t("carga.pueblo")
		carga.avance(.4)
	else:
		await carga.tramo(Copy.t("carga.pueblo"), .4)
	verificar(carga.rotulo.text == Copy.t("carga.pueblo") and carga.porcentaje.text == "40%", "carga: etapa y avance")
	carga.avance(.2)
	verificar(is_equal_approx(carga.fraccion, .4), "carga: la línea no retrocede")
	verificar(is_equal_approx(carga.linea.size.x, carga.ANCHO * .4) and carga.linea.size.y <= 2, "carga: una raya fina")
	revisar_estilo(carga.base, "carga")
	var dichos := visibles(carga.base, "Label")
	verificar(dichos.size() == 3, "carga: el nombre, la etapa y el avance (%d)" % dichos.size())
	carga.fallo()
	verificar(carga.rotulo.text == Copy.t("carga.error") and not carga.porcentaje.visible, "carga: aviso de error")
	for clave in ["estacion", "audio", "pueblo", "luces", "titulo", "turno", "lista", "error"]:
		var t := Copy.t("carga." + clave)
		verificar(t != t.to_upper(), "carga: «%s» en mayúsculas" % t)
	carga.queue_free()


func revisar_sonidos():
	var s = j.sonido
	var largos := {"portada_entrada": Vector2(5, 12), "menu_mover": Vector2(.03, .15), "menu_elegir": Vector2(.15, .7)}
	for id in largos:
		verificar(s.GAIN.has(id), "sonido: falta %s en GAIN" % id)
		var clip: AudioStreamWAV = s._clip(id)
		verificar(clip != null, "sonido: falta " + id)
		if clip:
			var largo := clip.get_length()
			verificar(largo >= largos[id].x and largo <= largos[id].y, "sonido: %s dura %.2f s" % [id, largo])
	verificar(s.canal_de("portada_entrada") == "Ambiente", "sonido: la entrada va con el ambiente")
	verificar(s.canal_de("menu_mover") == "Efectos", "sonido: los toques van con los efectos")
	# Los toques de menú son más bajos que la entrada: se oyen cien veces por partida.
	verificar(s.GAIN.menu_mover < s.GAIN.menu_elegir and s.GAIN.menu_elegir < s.GAIN.portada_entrada, "sonido: niveles")
	for viejo in ["inicio_tubo", "inicio_perilla", "inicio_aceptar", "sintonia_inicio"]:
		verificar(not s.GAIN.has(viejo), "sonido: queda %s en GAIN" % viejo)
		verificar(not FileAccess.file_exists("res://sonidos/%s.wav" % viejo), "sonido: queda %s.wav" % viejo)
	# Con ventana la portada tiene sus tres voces armadas.
	if j.titulo.listo and j.titulo.sintonia:
		verificar(j.titulo.sintonia.stream == s._clip("portada_entrada"), "portada: entrada nueva")
		verificar(j.titulo._perilla.stream == s._clip("menu_mover"), "portada: toque al moverse")
		verificar(j.titulo._aceptar_fx.stream == s._clip("menu_elegir"), "portada: llave al elegir")


func ejecutar():
	create_timer(420.0).timeout.connect(func(): terminar(true))
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	while j.carga:
		await process_frame
	j.ui.aceptada.connect(func(i): aceptadas.append(i))
	j.ui.relato_fin.connect(func(): relatos_cerrados += 1)
	verificar(not j.prueba and not j.ui.instantaneo, "la portada corre como en una partida de verdad")
	revisar_portada()
	tantear_portada()
	await revisar_reposo()
	revisar_aviso()
	revisar_sonidos()
	await revisar_carga()
	await revisar_presentacion()
	await revisar_pausa()
	terminar()


func terminar(expirado := false):
	verificar(not expirado, "tiempo agotado")
	if j:
		await j.apagar_audio_de_prueba()
	for sufijo in ["", ".partida"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(archivo + sufijo))
	print("Menú · fallos ", fallos)
	quit(1 if fallos else 0)
