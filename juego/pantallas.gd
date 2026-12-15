extends Control
const Copy = preload("res://copy.gd")
## Presentación del episodio. El director conserva la lógica de la noche.
signal aceptada(indice: int)
signal tecla_celular(tecla: String)
signal atras
signal pip(voz: String)
signal saltar_corte
signal relato_fin
## Relato de entrada: un texto largo que se escribe a máquina, letra por letra.
var relato_listo := false
var _relato: Label
var _relato_aviso: Label
var _relato_letras := 0.0
var hud
var modo := ""
var opciones: Array = []
var seleccion := 0
var botones: Array[Button] = []
var lcd: Label
var indicacion: Label
var base: Control
var cabecera: Label
var texto: Label
var escribiendo := false
var instantaneo := false
var _letras := 0.0
var _voz := ""
## Segundos en los que la pantalla final (o la portada que le sigue) no acepta con el teclado:
## quien venía pasando carteles con la E no se saltea el cierre ni arranca otra partida.
var gracia := 0.0
const GRACIA := 1.5
const COBRE := Color("#f2ac6c")
const MARFIL := Color("#f0e6d1")
const TINTA := Color("#181e1a")
const VERDE := Color("#b5c779")


func montar(h):
	hud = h
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func limpiar():
	escribiendo = false
	if is_instance_valid(base):
		base.visible = false
		base.queue_free()
	modo = ""
	botones.clear()
	hud.centro.visible = true
	hud.texto.visible = true
	hud.prompt.visible = true


func iniciar(tipo: String):
	limpiar()
	base = Control.new()
	add_child(base)
	base.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	modo = tipo
	hud.centro.visible = false
	hud.prompt.visible = false
	hud.texto.visible = false
	seleccion = 0


func rotulo(
	mensaje: String, x: int, y: int, w: int, h: int, tam: int, color: Color = MARFIL, centro: bool = false
) -> Label:
	var l: Label = hud.rotulo(base, mensaje, Vector2(x, y), Vector2(w, h), tam, centro)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func fondo(x: int, y: int, w: int, h: int, color: Color):
	return hud.rect(base, Vector2(x, y), Vector2(w, h), color)


func estilo(color: Color, radio: int = 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radio)
	return s


func boton(t: String, x: int, y: int, w: int, h: int, accion: Callable, tecla := false):
	var b := Button.new()
	b.text = t
	b.position = Vector2(x, y)
	b.size = Vector2(w, h)
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER if tecla else HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = FOCUS_NONE
	b.add_theme_font_override("font", hud.letra)
	hud.medida(b, 14 if tecla else 15)
	for estado in ["hover", "pressed", "normal"]:
		b.add_theme_stylebox_override(
			estado, estilo(Color("#454e54") if tecla else Color.TRANSPARENT, 9 if tecla else 0)
		)
		b.add_theme_color_override("font_" + estado + "_color", MARFIL)
	b.add_theme_color_override("font_hover_color", COBRE)
	base.add_child(b)
	b.pressed.connect(accion)
	return b


func apuntar(i: int):
	if botones.is_empty():
		return
	seleccion = posmod(i, botones.size())
	for j in botones.size():
		var activo: bool = j == seleccion
		botones[j].text = ("  >  " if activo else "     ") + opciones[j]
		botones[j].add_theme_color_override("font_color", COBRE if activo else MARFIL)
		var e := estilo(Color("#372b20ea") if activo else Color.TRANSPARENT)
		botones[j].add_theme_stylebox_override("normal", e)
		botones[j].add_theme_stylebox_override("hover", e)


func elegir(lista: Array, x: int, y: int, w: int, paso: int):
	opciones = lista
	for i in lista.size():
		var b: Button = boton("", x, y + i * paso, w, paso - 3, func(): aceptada.emit(i))
		b.mouse_entered.connect(func(): apuntar(i))
		botones.append(b)
	apuntar(0)


func portada(continuar: bool):
	iniciar("inicio")
	if get_tree().get_meta(&"tn_gracia_portada", false):
		get_tree().remove_meta(&"tn_gracia_portada")
		gracia = 0.0 if instantaneo else GRACIA
	fondo(0, 0, 1152, 648, Color("#05070950"))
	for i in 80:
		fondo(8 * i, 0, 8, 648, Color(.02, .026, .025, .87 * (1.0 - pow(i / 80.0, 2))))
	hud.a_maquina(rotulo(Copy.t("portada.ruta_3_km"), 70, 88, 520, 32, 16, COBRE))
	var titulo: Label = hud.a_maquina(rotulo(Copy.t("portada.turno_noche"), 64, 120, 490, 190, 82))
	titulo.add_theme_constant_override("line_spacing", -22)
	rotulo(Copy.t("portada.despertame_tres_media"), 72, 318, 600, 32, 16)
	var lista: Array = [Copy.t("portada.empezar_historia")]
	if continuar:
		lista.append(Copy.t("portada.retomar_03_12"))
	# El paseo de la 0.1 y el panel F1 quedan para el editor y las pruebas: el release no los muestra.
	if OS.is_debug_build():
		lista.append(Copy.t("portada.explorar_estacion"))
	lista.append_array([Copy.t("portada.ajustes"), Copy.t("portada.salir")])
	elegir(lista, 58, 372, 340, 34)
	if OS.is_debug_build():
		rotulo(Copy.t("portada.f1_panel_desarrollo"), 70, 596, 410, 24, 12, Color("#cebda6"))
	hud.a_maquina(rotulo(Copy.t("portada.14_nov_2006"), 899, 556, 205, 34, 17, MARFIL, true))
	rotulo(
		Copy.t("portada.version", {"version": ProjectSettings.get_setting("application/config/version")}),
		899,
		586,
		205,
		20,
		11,
		COBRE,
		true
	)


func dialogo(quien: String, linea: String, respuestas: Array, voz := "", seguido := false):
	iniciar("dialogo")
	var alto: int = 108 + respuestas.size() * 31
	var top: int = 622 - alto
	fondo(146, top, 860, alto, Color("#080c0df0"))
	fondo(146, top, 3, alto, COBRE)
	cabecera = hud.a_maquina(rotulo(quien, 176, top + 10, 700, 24, 14, COBRE))
	texto = rotulo(linea, 176, top + 36, 800, 60, 16)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	elegir(respuestas, 164, top + 98, 812, 31)
	rotulo(Copy.t("ui.dialogo.teclas"), 880, top + 10, 100, 24, 12, Color("#adb4a7"))
	_voz = voz
	if not seguido and not instantaneo:
		base.modulate.a = 0.0
		base.position.y = 22
		var t := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.tween_property(base, "modulate:a", 1.0, .28)
		t.tween_property(base, "position:y", 0.0, .32)
	if instantaneo:
		return
	# El texto entra letra por letra y las respuestas aparecen al final.
	escribiendo = true
	_letras = -4.0 if not seguido else 0.0
	texto.visible_characters = 0
	for b in botones:
		b.hide()


func completar():
	if not escribiendo:
		return
	escribiendo = false
	if is_instance_valid(texto):
		texto.visible_characters = -1
	for b in botones:
		if is_instance_valid(b):
			b.show()
	apuntar(seleccion)


func _process(dt: float):
	gracia = maxf(0.0, gracia - dt)
	if modo == "corte" and is_instance_valid(_relato) and not relato_listo:
		_escribir_relato(dt)
	if not escribiendo:
		return
	if modo != "dialogo" or not is_instance_valid(texto):
		escribiendo = false
		return
	var antes := texto.visible_characters
	_letras += dt * 48.0
	var ahora := clampi(floori(_letras), antes, texto.text.length())
	if ahora <= antes:
		return
	texto.visible_characters = ahora
	for i in range(antes, ahora):
		var c := texto.text[i]
		if c in ",.;:?!…—":
			_letras -= 2.6
		if _voz != "" and i % 3 == 0 and c != " ":
			pip.emit(_voz)
	if ahora >= texto.text.length():
		completar()


func celular(hora: String, estado: String, ayuda: String):
	iniciar("celular")
	fondo(0, 0, 1152, 648, Color("#04080ab0"))
	var carcasa := Panel.new()
	carcasa.position = Vector2(416, 40)
	carcasa.size = Vector2(320, 568)
	carcasa.add_theme_stylebox_override("panel", estilo(Color("#303942"), 46))
	base.add_child(carcasa)
	rotulo(Copy.t("celular.marca"), 432, 55, 288, 34, 14, MARFIL, true)
	fondo(433, 97, 286, 207, Color("#11171a"))
	fondo(441, 105, 270, 191, VERDE)
	rotulo(Copy.t("celular.pantalla", {"hora": hora}), 452, 108, 251, 31, 13, TINTA, true)
	fondo(451, 141, 250, 2, TINTA)
	rotulo(Copy.t("celular.despertador"), 451, 149, 250, 26, 16, TINTA, true)
	lcd = rotulo(estado, 451, 181, 250, 65, 38, TINTA, true)
	lcd.add_theme_font_override("font", hud.mono)
	indicacion = rotulo(ayuda, 446, 254, 260, 30, 13, TINTA, true)
	# Como un Nokia de 2006: una sola tecla de arriba. Confirmar es el OK del teclado.
	boton(Copy.t("celular.volver"), 443, 322, 265, 42, func(): tecla_celular.emit("Volver"), true)
	for i in 12:
		var t: String = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "Borrar", "0", "OK"][i]
		boton(
			{"Borrar": Copy.t("celular.borrar"), "OK": Copy.t("celular.ok")}.get(t, t),
			444 + 90 * (i % 3),
			379 + 50 * floori(i / 3.0),
			84,
			42,
			func(): tecla_celular.emit(t),
			true
		)
	rotulo(Copy.t("celular.c_guardar_celular"), 320, 612, 512, 31, 12, MARFIL, true)


func relato(cabeza: String, cuerpo: String):
	iniciar("corte")
	fondo(0, 0, 1152, 648, Color("#050708"))
	hud.a_maquina(rotulo(cabeza, 236, 58, 680, 28, 13, COBRE))
	_relato = hud.a_maquina(rotulo(cuerpo, 236, 104, 680, 460, 16, MARFIL))
	_relato.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_relato.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_relato.add_theme_constant_override("line_spacing", 5)
	_relato_aviso = rotulo(Copy.t("intro.continuar"), 236, 588, 680, 22, 12, Color("#8f8778"))
	_relato_aviso.hide()
	relato_listo = false
	_relato_letras = -12.0
	_relato.visible_characters = 0
	if instantaneo:
		_cerrar_relato()


func _escribir_relato(dt: float):
	var antes := _relato.visible_characters
	_relato_letras += dt * 34.0
	# Nunca retrocede: la pausa de un punto se cobra una sola vez.
	var ahora := clampi(floori(_relato_letras), antes, _relato.text.length())
	if ahora <= antes:
		return
	_relato.visible_characters = ahora
	# La máquina se detiene en los puntos y más todavía entre párrafos.
	for i in range(antes, ahora):
		var c := _relato.text[i]
		if c == "\n":
			_relato_letras -= 9.0
		elif c in ".?!…":
			_relato_letras -= 7.0
		elif c in ",;:—":
			_relato_letras -= 3.0
	if ahora >= _relato.text.length():
		_cerrar_relato()


func _cerrar_relato():
	relato_listo = true
	_relato.visible_characters = -1
	_relato_aviso.show()
	# El parpadeo vive en el rótulo: muere con él cuando cambia la pantalla.
	var t := _relato_aviso.create_tween().set_loops()
	t.tween_property(_relato_aviso, "modulate:a", .35, .8)
	t.tween_property(_relato_aviso, "modulate:a", 1.0, .8)


func corte(hora: String, frase: String):
	iniciar("corte")
	fondo(0, 0, 1152, 648, Color("#050708"))
	hud.a_maquina(rotulo(hora, 0, 232, 1152, 80, 40, MARFIL, true))
	hud.a_maquina(rotulo(frase, 35, 318, 1082, 64, 16, COBRE, true))


## Diario de días después: una hoja sobre negro. Se pasa como un cartel.
func diario(fecha: String, titular: String, cuerpo: String):
	iniciar("corte")
	fondo(0, 0, 1152, 648, Color("#050708"))
	var hoja: ColorRect = fondo(286, 86, 580, 446, Color("#d8d0bb"))
	hoja.rotation = -.012
	var tinta := Color("#24211c")
	rotulo(Copy.t("final.diario.regional"), 306, 100, 540, 46, 30, tinta, true)
	rotulo(Copy.t("final.diario.fecha", {"fecha": fecha}), 306, 146, 540, 22, 11, Color("#5b554a"), true)
	fondo(306, 172, 540, 2, tinta)
	fondo(306, 177, 540, 1, tinta)
	rotulo(Copy.t("final.diario.policiales_ruta_3"), 316, 192, 520, 20, 11, Color("#8a2f1c"))
	var t := rotulo(titular.to_upper(), 316, 214, 520, 64, 22, tinta)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var c := rotulo(cuerpo, 316, 290, 520, 190, 14, tinta)
	c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	c.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	fondo(316, 494, 520, 1, Color("#9d957f"))
	rotulo(Copy.t("final.diario.cualquier_dato_comisaria"), 316, 500, 520, 22, 11, Color("#5b554a"))
	rotulo(Copy.t("final.diario.seguir"), 0, 606, 1152, 24, 12, Color("#adb4a7"), true)


## Pantalla de cierre del episodio: nombre del final, una frase de Nico y la vuelta al título.
func final(nombre: String, frase: String, lista: Array):
	iniciar("final")
	gracia = 0.0 if instantaneo else GRACIA
	fondo(0, 0, 1152, 648, Color("#050708"))
	rotulo(Copy.t("final.turno_noche"), 0, 150, 1152, 28, 14, COBRE, true)
	hud.a_maquina(rotulo(nombre, 0, 184, 1152, 80, 44, MARFIL, true))
	var l := rotulo(frase, 176, 276, 800, 60, 16, COBRE, true)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fondo(536, 352, 80, 1, Color("#5c5245"))
	elegir(lista, 436, 380, 280, 34)
	rotulo(
		Copy.t("final.pie", {"version": ProjectSettings.get_setting("application/config/version")}),
		0,
		596,
		1152,
		24,
		12,
		Color("#cebda6"),
		true
	)


func entrada(e: InputEvent):
	if modo == "corte" and is_instance_valid(_relato) and e.is_pressed() and not e.is_echo():
		var seguir: bool = (
			(e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT)
			or (e is InputEventKey and e.keycode in [KEY_E, KEY_ENTER, KEY_SPACE, KEY_KP_ENTER])
		)
		if seguir:
			if relato_listo:
				relato_fin.emit()
			else:
				_cerrar_relato()
			return
	if escribiendo and e.is_pressed() and not e.is_echo():
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			completar()
			return
		if e is InputEventKey and e.keycode in [KEY_E, KEY_ENTER, KEY_SPACE, KEY_KP_ENTER]:
			completar()
			return
		if e is InputEventKey and e.keycode >= KEY_1 and e.keycode <= KEY_5:
			completar()
	if not e is InputEventKey or not e.pressed or e.echo:
		return
	var k = e.keycode
	if (
		gracia > 0.0
		and modo in ["final", "inicio"]
		and (k in [KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER] or (k >= KEY_1 and k <= KEY_5))
	):
		return
	if modo == "corte" and k in [KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
		saltar_corte.emit()
		return
	if modo == "celular":
		if k in [KEY_ESCAPE, KEY_C]:
			tecla_celular.emit("Volver")
		elif k in [KEY_E, KEY_ENTER, KEY_KP_ENTER]:
			tecla_celular.emit("OK")
		elif k in [KEY_BACKSPACE, KEY_DELETE]:
			tecla_celular.emit("Borrar")
		elif k >= KEY_0 and k <= KEY_9:
			tecla_celular.emit(str(k - KEY_0))
		elif k >= KEY_KP_0 and k <= KEY_KP_9:
			tecla_celular.emit(str(k - KEY_KP_0))
	elif not botones.is_empty():
		if k in [KEY_UP, KEY_W]:
			apuntar(seleccion - 1)
		elif k in [KEY_DOWN, KEY_S]:
			apuntar(seleccion + 1)
		elif k in [KEY_E, KEY_ENTER, KEY_SPACE, KEY_KP_ENTER]:
			aceptada.emit(seleccion)
		elif k >= KEY_1 and k <= KEY_5 and k - KEY_1 < botones.size():
			aceptada.emit(k - KEY_1)
		elif k == KEY_ESCAPE:
			atras.emit()
