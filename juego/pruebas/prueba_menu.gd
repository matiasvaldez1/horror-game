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
	var marca := ui.base.find_child("LogoMadrugada", true, false) as TextureRect
	verificar(
		(
			marca != null
			and marca.texture == preload("res://logotipo.svg")
			and marca.accessibility_name == Copy.t("portada.marca")
		),
		"portada: el nombre"
	)
	var dichos := PackedStringArray()
	for l in visibles(ui.base, "Label"):
		dichos.append(l.text)
	verificar(Copy.t("menu.episodio") in dichos, "portada: el episodio")
	verificar(Copy.t("portada.lugar") in dichos and "Córdoba" in Copy.t("portada.lugar"), "portada: el lugar")
	verificar(dichos.size() <= 4, "portada: %d rótulos además de las opciones" % dichos.size())
	# La imagen respira: el nombre y la lista ocupan la esquina de abajo a la izquierda y nada más.
	var bloque: Rect2 = marca.get_global_rect()
	verificar(bloque.size.x > 300 and bloque.size.y > 50, "marca visible en portada")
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
	# Despierta, Enter sobre «Empezar» sí responde: va al aviso de contenido.
	ui.apuntar(0)
	tecla(KEY_ENTER)
	verificar(ui.ficha == "aviso", "portada: Empezar lleva al aviso de contenido")


## Lo que dicen los rótulos de la pantalla, de corrido.
func dicho(raiz: Control) -> String:
	var partes := PackedStringArray()
	for l in visibles(raiz, "Label"):
		partes.append(l.text)
	return "\n".join(partes)


## El aviso de contenido: dos niveles, y aparece en toda partida nueva aunque el brillo ya esté calibrado.
func revisar_contenido():
	var ui = j.ui
	var a = j.ajustes
	revisar_estilo(ui.base, "aviso de contenido")
	verificar(Copy.t("portada.aviso") in dicho(ui.base), "aviso: el texto general")
	verificar(not Copy.t("portada.aviso_detalle_texto") in dicho(ui.base), "aviso: el detalle no se muestra solo")
	verificar(not "femicidio" in dicho(ui.base).to_lower(), "aviso: el primer nivel no adelanta la trama")
	var opciones := [Copy.t("portada.aviso_seguir"), Copy.t("portada.aviso_detalle"), Copy.t("portada.aviso_salir")]
	verificar(
		ui.opciones == opciones and ui.seleccion == 0, "aviso: empezar, ver detalle u hoy no (%s)" % [ui.opciones]
	)
	# Esc, o «Hoy no», vuelven a la portada sin dar el aviso por visto.
	tecla(KEY_ESCAPE)
	verificar(ui.ficha == "" and ui.modo == "inicio" and a.valores.aviso_version == 0, "aviso: Esc vuelve")
	ui.apuntar(0)
	tecla(KEY_ENTER)
	tecla(KEY_UP)
	verificar(ui.opciones[ui.seleccion] == Copy.t("portada.aviso_salir"), "aviso: subir da la vuelta")
	tecla(KEY_ENTER)
	verificar(ui.ficha == "" and a.valores.aviso_version == 0 and aceptadas.is_empty(), "aviso: «Hoy no» no empieza")
	# El detalle, sólo si se pide.
	ui.apuntar(0)
	tecla(KEY_ENTER)
	tecla(KEY_DOWN)
	tecla(KEY_ENTER)
	verificar(ui.ficha == "aviso" and ui._detalle, "aviso: el detalle se abre al pedirlo")
	verificar(Copy.t("portada.aviso_detalle_texto") in dicho(ui.base), "aviso: con el texto completo")
	verificar(Copy.t("portada.aviso") in dicho(ui.base), "aviso: sin perder el general")
	verificar(ui.opciones == [opciones[0], opciones[2]], "aviso: con el detalle abierto quedan dos opciones")
	# En cualquier tamaño de letra el texto entra arriba de las opciones y nada se sale de la pantalla.
	for letra in j.hud.ESCALAS:
		j.hud.reescalar(j, j.hud.ESCALAS[letra])
		for detalle in [false, true]:
			ui.aviso(detalle)
			revisar_estilo(ui.base, "aviso · " + letra)
			var texto: Label
			for l in visibles(ui.base, "Label"):
				if l.text.begins_with(Copy.t("portada.aviso")):
					texto = l
			var abajo: float = texto.position.y + texto.size.y
			verificar(abajo <= ui.botones[0].position.y, "%s: el aviso (%.0f) pisa las opciones" % [letra, abajo])
			var renglones: float = texto.get_line_count() * (texto.get_line_height() + 4)
			verificar(renglones <= texto.size.y + 6, "%s: el aviso no entra en su caja (%.0f)" % [letra, renglones])
			var fin: float = ui.botones[-1].position.y + ui.botones[-1].size.y
			verificar(fin <= 648 - 24, "%s: las opciones se salen de la pantalla (%.0f)" % [letra, fin])
	j.hud.reescalar(j, 1.0)
	ui.aviso(true)
	# «Empezar» lo da por visto. Sin calibrar, sigue el brillo.
	tecla(KEY_ENTER)
	verificar(a.valores.aviso_version == ui.AVISO and aceptadas.is_empty(), "aviso: visto")
	verificar(ui.ficha == "brillo", "aviso: sin calibrar, después viene el brillo")
	# Con el brillo ya calibrado, una partida nueva lo muestra igual; continuar una empezada, no.
	a.valores.calibrado = true
	verificar(ui._pide_aviso(Copy.t("menu.inicio")), "aviso: partida nueva, siempre")
	verificar(not ui._pide_aviso(Copy.t("menu.continuar")), "aviso: continuar, no se repite")
	a.valores.aviso_version = 3
	verificar(ui._pide_aviso(Copy.t("menu.continuar")), "aviso: quien vio el de una versión anterior lo vuelve a ver")
	a.valores.aviso_version = ui.AVISO
	tecla(KEY_ESCAPE)
	ui.apuntar(0)
	tecla(KEY_ENTER)
	verificar(ui.ficha == "aviso", "aviso: aparece aunque el brillo esté calibrado")
	tecla(KEY_ESCAPE)
	a.valores.calibrado = false
	a.valores.aviso_version = 0
	ui.apuntar(0)
	tecla(KEY_ENTER)
	tecla(KEY_ENTER)
	verificar(ui.ficha == "brillo", "aviso: y de ahí al brillo")
	a.valores.aviso_version = 0


func revisar_aviso():
	var ui = j.ui
	revisar_estilo(ui.base, "brillo")
	verificar(ui.botones.size() == 2, "brillo: dos opciones")
	var antes: float = ui.brillo.value
	for i in 4:
		tecla(KEY_RIGHT)
	verificar(ui.brillo.value == antes + 8, "aviso: las flechas mueven el brillo")
	# Quien no entiende la pantalla y aprieta Esc vuelve a la portada con el brillo que tenía.
	tecla(KEY_ESCAPE)
	verificar(ui.ficha == "" and ui.modo == "inicio", "aviso: Esc vuelve a la portada")
	verificar(j.ajustes.valores.brillo == roundi(antes), "aviso: Esc no deja el brillo cambiado")
	verificar(not j.ajustes.valores.calibrado and aceptadas.is_empty(), "brillo: Esc no lo da por calibrado")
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
	verificar(not "Gracias" in dicho(ui.base), "final: después de esta historia no se agradece nada")
	# La placa del cierre de un día: el día que termina en lugar del nombre del episodio.
	ui.relato("14/11/06", cuerpo, Copy.t("dia.martes"), "El Tala")
	await esperar(1.6)
	placa = PackedStringArray()
	for l in visibles(ui._placa, "Label"):
		placa.append(l.text)
	verificar(placa == PackedStringArray([Copy.t("dia.martes"), "14/11/06", "El Tala"]), "placa de día: %s" % [placa])
	revisar_estilo(ui.base, "placa de día")
	ui.limpiar()


## Las respuestas tachadas y la elección del final, con las teclas y el mouse de quien juega.
func revisar_dialogo():
	var ui = j.ui
	var respuestas := ["La maté yo.", "No la dejé irse.", "Perdoname.", "…"]
	aceptadas.clear()
	ui.dialogo("Julián", "¿Qué le hiciste?", respuestas, "", false, [0, 2])
	tecla(KEY_E)
	verificar(not ui.escribiendo and aceptadas.is_empty(), "diálogo: la primera tecla completa el texto")
	verificar(ui.seleccion == 1, "tachadas: arranca en la primera que se puede decir (%d)" % ui.seleccion)
	verificar(ui.botones.size() == 4 and ui.opciones == respuestas, "tachadas: se ven las cuatro")
	verificar(ui.botones[0].get_theme_color("font_color").a < .5, "tachadas: la tachada va apagada")
	verificar(ui.botones[1].get_theme_color("font_color").a > .9, "tachadas: la apuntada, encendida")
	for k in [KEY_1, KEY_3]:
		tecla(k)
	verificar(aceptadas.is_empty() and ui.modo == "dialogo", "tachadas: el número no la elige")
	ui.botones[0].pressed.emit()
	ui.botones[2].pressed.emit()
	verificar(aceptadas.is_empty() and ui.modo == "dialogo", "tachadas: el clic tampoco")
	ui.botones[0].mouse_entered.emit()
	verificar(ui.seleccion == 1, "tachadas: el mouse por encima no la apunta")
	tecla(KEY_UP)
	verificar(ui.seleccion == 3, "tachadas: subir saltea la tachada y da la vuelta (%d)" % ui.seleccion)
	tecla(KEY_DOWN)
	verificar(ui.seleccion == 1, "tachadas: bajar también (%d)" % ui.seleccion)
	tecla(KEY_DOWN)
	verificar(ui.seleccion == 3, "tachadas: de la segunda a la cuarta (%d)" % ui.seleccion)
	ui.seleccion = 2
	tecla(KEY_E)
	verificar(aceptadas.is_empty(), "tachadas: la tecla de usar no la elige ni forzando la selección")
	ui.apuntar(3)
	tecla(KEY_E)
	verificar(aceptadas == [3], "tachadas: la que se elige llega con su índice de siempre (%s)" % [aceptadas])
	# Tachar después de abrir (lo que hace quien abre el diálogo por historia.hablar).
	aceptadas.clear()
	ui.dialogo("Irma", "Una chica igualita.", ["Es ella.", "No sé."])
	tecla(KEY_E)
	ui.tachar([0])
	verificar(ui.seleccion == 1 and ui.tachadas == [0], "tachar(): la apuntada pasa a la siguiente")
	tecla(KEY_1)
	verificar(aceptadas.is_empty(), "tachar(): ya no se elige")
	tecla(KEY_2)
	verificar(aceptadas == [1], "tachar(): la otra sí")
	# La elección del final: nada apuntado, y los primeros dos segundos no elige nada.
	aceptadas.clear()
	ui.dialogo("", "…", ["Entregarse.", "No sé de qué me hablás.", "La linterna."], "", false, [1], true)
	tecla(KEY_E)
	verificar(not ui.escribiendo and ui.seleccion == -1, "final: ninguna opción apuntada de entrada")
	for b in ui.botones:
		verificar(b.get_theme_color("font_color") != ui.COBRE, "final: ninguna encendida")
	tecla(KEY_E)
	tecla(KEY_ENTER)
	tecla(KEY_1)
	tecla(KEY_3)
	ui.botones[0].pressed.emit()
	verificar(aceptadas.is_empty() and ui.modo == "dialogo", "final: un toque en los primeros dos segundos no elige")
	verificar(ui.gracia > 0.0, "final: la gracia sigue corriendo")
	await esperar(ui.GRACIA_FINAL + .3)
	verificar(ui.gracia == 0.0, "final: pasaron los dos segundos")
	tecla(KEY_E)
	verificar(aceptadas.is_empty(), "final: sin nada apuntado, la tecla de usar no elige")
	tecla(KEY_2)
	verificar(aceptadas.is_empty(), "final: la tachada tampoco, con su número")
	tecla(KEY_DOWN)
	verificar(ui.seleccion == 0, "final: la primera flecha apunta la primera")
	tecla(KEY_DOWN)
	verificar(ui.seleccion == 2, "final: y saltea la tachada")
	tecla(KEY_E)
	verificar(aceptadas == [2], "final: recién ahí elige (%s)" % [aceptadas])
	# decisivo(): lo mismo sobre un diálogo ya abierto.
	aceptadas.clear()
	ui.dialogo("", "…", ["Entregarse.", "La linterna."])
	tecla(KEY_E)
	ui.decisivo()
	verificar(ui.seleccion == -1 and ui.gracia > 0.0, "decisivo(): sin apuntar y con gracia")
	tecla(KEY_1)
	verificar(aceptadas.is_empty(), "decisivo(): el toque apurado no elige")
	# Un diálogo común no hereda nada de eso.
	ui.dialogo("Sergio", "¿Todo bien?", ["Sí.", "No."])
	tecla(KEY_E)
	verificar(
		ui.seleccion == 0 and ui.tachadas.is_empty() and ui.gracia == 0.0, "un diálogo común arranca como siempre"
	)
	tecla(KEY_2)
	verificar(aceptadas == [1], "y se elige con el número")
	aceptadas.clear()
	ui.limpiar()


## Quien tiene una partida de la campaña anterior lo lee una vez en la portada; esa partida no se toca.
func revisar_anterior():
	var ui = j.ui
	var vieja := str(j.historia.partida) + ".desvio"
	verificar(FileAccess.file_exists(vieja), "partida anterior: el archivo de la campaña vieja sigue en su lugar")
	verificar(j.ajustes.uso.get("partida_anterior_vista", 0) == 1, "partida anterior: quedó anotado que se avisó")
	ui.portada()
	var renglon := ui.base.find_child("PartidaAnterior", true, false) as Label
	verificar(renglon != null and renglon.text == Copy.t("menu.partida_anterior"), "partida anterior: el renglón")
	verificar(Copy.t("menu.continuar") not in ui.opciones, "partida anterior: no habilita Continuar")
	revisar_estilo(ui.base, "portada con partida anterior")
	# Otra sesión: ya se avisó, no se repite.
	ui._anterior = false
	ui.portada()
	verificar(ui.base.find_child("PartidaAnterior", true, false) == null, "partida anterior: una sola vez")
	verificar(j.ajustes.uso.get("partida_anterior_vista", 0) == 1, "partida anterior: no vuelve a contar")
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
	revisar_estilo(carga.base, "carga", false)
	var dichos := visibles(carga.base, "Label")
	var logo := carga.base.find_child("LogoMadrugada", true, false) as TextureRect
	verificar(
		logo and logo.texture == preload("res://logotipo.svg") and logo.size.x == carga.ANCHO, "carga: mismo logo"
	)
	verificar(dichos.size() == 2, "carga: etapa y avance (%d)" % dichos.size())
	carga.fallo()
	verificar(carga.rotulo.text == Copy.t("carga.error") and not carga.porcentaje.visible, "carga: aviso de error")
	for clave in ["estacion", "audio", "pueblo", "luces", "titulo", "turno", "lista", "error"]:
		var t := Copy.t("carga." + clave)
		verificar(t != t.to_upper(), "carga: «%s» en mayúsculas" % t)
	carga.cerrar()
	var cuadros := 0
	while is_instance_valid(carga) and cuadros < 180:
		verificar(carga.base.modulate.a >= .999 or carga.centro.modulate.a <= .001, "los dos logos no se superponen")
		cuadros += 1
		await process_frame
	verificar(not is_instance_valid(carga), "la carga se retira al terminar el fundido")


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
	# Una partida de la campaña anterior en el disco, antes de que arme la portada.
	var vieja := ConfigFile.new()
	vieja.set_value("ruta", "partida", {"version": 2, "fase": "turno", "paso": "limpiar", "datos": {}, "tareas": {}})
	vieja.save(archivo + ".partida.desvio")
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
	revisar_contenido()
	revisar_aviso()
	revisar_sonidos()
	await revisar_carga()
	await revisar_presentacion()
	await revisar_dialogo()
	revisar_anterior()
	await revisar_pausa()
	terminar()


func terminar(expirado := false):
	verificar(not expirado, "tiempo agotado")
	if j:
		await j.apagar_audio_de_prueba()
	for sufijo in ["", ".partida", ".partida.desvio", ".partida.dias"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(archivo + sufijo))
	print("Menú · fallos ", fallos)
	quit(1 if fallos else 0)
