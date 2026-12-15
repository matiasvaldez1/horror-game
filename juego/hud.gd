extends Control
const Copy = preload("res://copy.gd")
const Marca = preload("res://marca.gd")

var atajo: Label
var prompt: Label
var texto: Label
var tiempo := 0.0
var menu: ColorRect
var controles_pausa: Label
var seguir: Button
var boton_ajustes: Button
var confirma: ColorRect
var confirma_si: Button
var confirma_no: Button
var boton_caja: Button
## Créditos y opinión desde la pausa: tapan el menú sin salir del turno.
var creditos_pausa: Control
var boton_creditos: Button
## Cuándo se abrió «¿Seguro?»: el segundo clic de un doble clic no cae en «Sí».
var confirma_desde := 0
var al_confirmar: Callable
var foco_previo: Control
var panel: ColorRect
var titulo: Label
var parrafo: Label
var video: TextureRect
var cruz: ColorRect
var reloj: Label
var centro: ColorRect
var crema := Color("#faecd2")
var naranja := Color("#ffad67")
var letra: FontFile = preload("res://fuentes/BarlowSemiCondensed-Medium.ttf")
var maquina: FontFile = preload("res://fuentes/SpecialElite-Regular.ttf")
var mono := SystemFont.new()
var escala := 1.0
const ESCALAS := {"Chico": .88, "Normal": 1.0, "Grande": 1.14}


func rect(p, pos: Vector2, tam: Vector2, c: Color):
	var r := ColorRect.new()
	r.position = pos
	r.size = tam
	r.color = c
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(r)
	return r


func rotulo(p, txt: String, pos: Vector2, tam: Vector2, px: int = 15, centrar: bool = false):
	var l := Label.new()
	l.position = pos
	l.size = tam
	l.text = txt
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if centrar:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", letra)
	medida(l, px)
	l.add_theme_color_override("font_color", crema)
	l.add_theme_constant_override("outline_size", 3)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, .9))
	p.add_child(l)
	return l


func boton(p, txt: String, y: float, fn: Callable) -> Button:
	var b := Button.new()
	b.text = txt
	b.position = Vector2(416, y)
	b.size = Vector2(320, 38)
	b.add_theme_font_override("font", letra)
	medida(b, 15)
	b.pressed.connect(fn)
	p.add_child(b)
	return b


# El tamaño base queda guardado para poder cambiar la escala desde Ajustes.
func medida(c: Control, px: int):
	c.set_meta(&"px", px)
	c.add_theme_font_size_override("font_size", maxi(8, roundi(px * escala)))


func a_maquina(l: Control) -> Control:
	l.add_theme_font_override("font", maquina)
	return l


func reescalar(raiz: Node, nueva: float):
	escala = nueva
	if raiz.has_meta(&"px") and raiz is Control:
		medida(raiz, raiz.get_meta(&"px"))
	for n in raiz.get_children():
		reescalar(n, nueva)


func montar(juego):
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	# Los símbolos del celular y las flechas salen de una letra del sistema.
	mono.font_names = PackedStringArray(["Menlo", "Consolas", "DejaVu Sans Mono", "monospace"])
	for f in [letra, maquina]:
		if f.fallbacks.is_empty():
			f.fallbacks = [mono]
	reloj = a_maquina(rotulo(self, "03:17", Vector2(36, 20), Vector2(148, 35), 14))
	atajo = rotulo(self, Copy.t("ayuda.tab_ronda"), Vector2(826, 20), Vector2(292, 35), 11)
	atajo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	centro = rect(self, Vector2(573, 321), Vector2(6, 6), Color("#1b1610aa"))
	cruz = rect(centro, Vector2.ONE, Vector2(4, 4), crema)
	prompt = rotulo(self, "", Vector2(90, 366), Vector2(972, 32), 12, true)
	texto = rotulo(self, "", Vector2(126, 535), Vector2(900, 70), 13, true)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Sobre la escena 3D el borde negro tiene que sostener la letra chica.
	for l in [prompt, texto]:
		l.add_theme_constant_override("outline_size", 5)
	panel = rect(self, Vector2.ZERO, Vector2(1152, 648), Color("#06080bd8"))
	titulo = a_maquina(rotulo(panel, "", Vector2(84, 60), Vector2(984, 46), 22, true))
	titulo.modulate = naranja
	parrafo = a_maquina(rotulo(panel, "", Vector2(196, 125), Vector2(760, 390), 16))
	parrafo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	video = TextureRect.new()
	video.position = Vector2(296, 115)
	video.size = Vector2(560, 420)
	video.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.add_child(video)
	rotulo(panel, Copy.t("ayuda.volver"), Vector2(0, 560), Vector2(1152, 32), 13, true)
	cerrar()
	menu = rect(self, Vector2.ZERO, Vector2(1152, 648), Color("#06090ceb"))
	# Sobre la pantalla final el menú tapa sus botones: un clic que no cae en el menú no los toca.
	menu.mouse_filter = Control.MOUSE_FILTER_STOP
	menu.visible = false
	menu.visibility_changed.connect(
		func():
			if not menu.visible:
				cerrar_creditos()
	)
	Marca.logo(menu, Vector2(0, 20), 1152, 44, true, false)
	rotulo(menu, Copy.t("pausa.subtitulo", {"version": ProjectSettings.get_setting("application/config/version")}), Vector2(0, 106), Vector2(1152, 28), 13, true).modulate = naranja
	seguir = boton(menu, Copy.t("pausa.volver_turno"), 158, func(): juego.poner_pausa(false))
	boton_ajustes = boton(menu, Copy.t("pausa.ajustes"), 214, juego.ajustes.abrir)
	boton_caja = boton(
		menu,
		Copy.t("pausa.volver_caja"),
		270,
		func():
			if boton_caja.disabled:
				return
			juego.cerrar()
			juego.nico.inicio()
			juego.poner_pausa(false)
	)
	boton(menu, Copy.t("pausa.volver_titulo"), 326, func(): confirmar(func(): juego.salir(true)))
	boton_creditos = boton(menu, Copy.t("creditos.pausa"), 382, abrir_creditos)
	boton(menu, Copy.t("pausa.salir"), 438, func(): confirmar(juego.salir))
	if OS.is_debug_build():
		boton(
			menu,
			Copy.t("pausa.f1_panel_desarrollo"),
			584,
			func():
				if juego.dev:
					juego.dev.abrir()
		)
	controles_pausa = rotulo(menu, "", Vector2(0, 488), Vector2(1152, 92), 13, true)
	actualizar_controles(juego.nico.movimiento)
	# «¿Seguro?» antes de volver al título o salir. Va en la raíz porque en la portada el HUD está oculto.
	confirma = rect(juego, Vector2.ZERO, Vector2(1152, 648), Color("#06090cf2"))
	confirma.mouse_filter = Control.MOUSE_FILTER_STOP
	confirma.z_index = 20
	confirma.visible = false
	a_maquina(rotulo(confirma, Copy.t("pausa.seguro"), Vector2(0, 230), Vector2(1152, 60), 24, true))
	confirma_si = boton(confirma, Copy.t("pausa.si"), 314, func(): responder_confirma(true))
	confirma_no = boton(confirma, Copy.t("pausa.no"), 370, func(): responder_confirma(false))
	for b in [confirma_si, confirma_no]:
		b.mouse_entered.connect(b.grab_focus)


## La misma página de créditos de la portada, con el link de opinión, sobre la pausa.
func abrir_creditos():
	cerrar_creditos()
	for n in menu.get_children():
		if n is CanvasItem:
			n.set_meta(&"antes_creditos", n.visible)
			n.visible = false
	creditos_pausa = Control.new()
	creditos_pausa.name = "CreditosPausa"
	creditos_pausa.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	creditos_pausa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(creditos_pausa)
	Marca.creditos(self, creditos_pausa, true)
	var volver := boton(creditos_pausa, Copy.t("creditos.volver_pausa"), 500, cerrar_creditos)
	volver.grab_focus()


func cerrar_creditos():
	if not is_instance_valid(creditos_pausa):
		return
	menu.remove_child(creditos_pausa)
	creditos_pausa.queue_free()
	creditos_pausa = null
	for n in menu.get_children():
		if n.has_meta(&"antes_creditos"):
			n.visible = n.get_meta(&"antes_creditos")
			n.remove_meta(&"antes_creditos")
	if menu.visible:
		boton_creditos.grab_focus()


func actualizar_controles(movimiento: String):
	if controles_pausa:
		controles_pausa.text = Copy.t("pausa.controles", {"movimiento": movimiento})


func confirmar(fn: Callable):
	al_confirmar = fn
	foco_previo = get_viewport().gui_get_focus_owner()
	confirma.get_parent().move_child(confirma, -1)
	confirma.visible = true
	confirma_no.grab_focus()
	confirma_desde = Time.get_ticks_msec()


func responder_confirma(si: bool):
	if si and Time.get_ticks_msec() - confirma_desde < 400:
		return
	confirma.visible = false
	if si:
		al_confirmar.call()
	elif is_instance_valid(foco_previo) and foco_previo.is_visible_in_tree():
		foco_previo.grab_focus()


func tecla_confirma(k: int):
	if k == KEY_ESCAPE:
		responder_confirma(false)
	elif k in [KEY_UP, KEY_W, KEY_DOWN, KEY_S, KEY_LEFT, KEY_A, KEY_RIGHT, KEY_D, KEY_TAB]:
		(confirma_no if confirma_si.has_focus() else confirma_si).grab_focus()
	elif k in [KEY_E, KEY_ENTER, KEY_SPACE, KEY_KP_ENTER]:
		responder_confirma(confirma_si.has_focus())


## W, S y E en la pausa, como en la portada y en «¿Seguro?». Las flechas, Enter y Espacio los maneja la GUI.
func tecla_menu(k: int) -> bool:
	var actual := get_viewport().gui_get_focus_owner()
	if not actual or not menu.is_ancestor_of(actual):
		actual = null
	if k in [KEY_W, KEY_S]:
		if not actual:
			seguir.grab_focus()
			return true
		# El orden de foco recorre todo el árbol: se saltea lo que no es del menú.
		var otro: Control = actual
		for i in 64:
			otro = otro.find_prev_valid_focus() if k == KEY_W else otro.find_next_valid_focus()
			if not otro or otro == actual or menu.is_ancestor_of(otro):
				break
		if otro and otro != actual and menu.is_ancestor_of(otro):
			otro.grab_focus()
		return true
	if k == KEY_E and actual is Button and not actual.disabled:
		actual.pressed.emit()
		return true
	return false


func foco(a):
	var r = a.get_meta("prompt") if is_instance_valid(a) and a.has_meta("prompt") else null
	prompt.text = "[E]  " + str(r) if r != null and str(r) != "" else ""
	cruz.color = naranja if prompt.text else crema


func aviso(txt: String, segundos: float = 3.0):
	tiempo = segundos
	texto.text = txt
	texto.modulate.a = 1.0


func _process(dt):
	if not menu.visible and not panel.visible:
		tiempo = maxf(0, tiempo - dt)
		texto.modulate.a = minf(1.0, tiempo * 4)


func leer(t: String, txt: String, imagen = null):
	titulo.text = t
	parrafo.text = txt
	panel.visible = true
	centro.visible = false
	texto.visible = false
	prompt.visible = false
	video.visible = imagen != null
	video.texture = imagen


func cerrar():
	panel.visible = false
	centro.visible = true
	texto.visible = true
	prompt.visible = true
