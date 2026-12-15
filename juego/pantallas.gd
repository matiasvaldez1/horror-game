extends Control
const Copy = preload("res://copy.gd")
const Marca = preload("res://marca.gd")
## Presentación del episodio. El director conserva la lógica de la noche.
signal aceptada(indice: int)
signal tecla_celular(tecla: String)
signal atras
signal pip(voz: String)
signal saltar_corte
signal relato_fin
## E, Enter, Espacio o un clic durante un plano con cámara propia (la entrada a la noche, el cierre del final).
signal saltar_plano
## Relato de entrada: un texto largo que se escribe a máquina, letra por letra.
var relato_listo := false
var _relato: Label
var _relato_aviso: Label
var _relato_letras := 0.0
var hud
var modo := ""
## Créditos y calibración comparten las reglas de entrada de la portada.
var ficha := ""
var reanudable := false
## Texto de la opción para retomar, con la hora del punto guardado (lo arma episodio.gd).
var retomar := ""
var brillo: HSlider
var muestras: Array[ColorRect] = []
var nivel: Label
var avisos_legales: RichTextLabel
var _opcion_previa := 0
var _brillo_previo := 50
var opciones: Array = []
var seleccion := 0
var botones: Array[Button] = []
var lcd: Label
var indicacion: Label
var base: Control
var cabecera: Label
var texto: Label
## Caja de diálogo: velo de abajo, filete junto al nombre, números de las respuestas y teclas.
var velo: TextureRect
var filete: TextureRect
var numeros: Array[Label] = []
var teclas: Label
var _escala := 1.0
var escribiendo := false
var instantaneo := false
var _letras := 0.0
var _voz := ""
## Segundos en los que la pantalla final (o la portada que le sigue) no acepta con el teclado:
## quien venía pasando carteles con la E no se saltea el cierre ni arranca otra partida.
var gracia := 0.0
const GRACIA := 1.5
## Los carteles negros entran y salen con un fundido: sobre la estación, sobre otro cartel o hacia la caja.
const APARECE := .6
const DESAPARECE := .9
## El cartel en pantalla ya se leyó entero (o es un cartel de hora): al irse se funde en vez de cortar.
var _fundir_salida := false
const COBRE := Color("#f2ac6c")
const MARFIL := Color("#f0e6d1")
const TINTA := Color("#181e1a")
const VERDE := Color("#b5c779")
const NOCHE := Color("#04070a")
## El nombre de quien habla toma el color de su voz; el teléfono y Nico quedan en cobre.
const VOCES := {
	"diego": Color("#eab46a"),
	"mariana": Color("#ec9f8c"),
	"hombre": Color("#9fc2b4"),
	"ruben": Color("#d9b77f"),
}


func montar(h):
	hud = h
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func limpiar():
	escribiendo = false
	if is_instance_valid(base):
		if modo == "corte" and _fundir_salida and not instantaneo:
			# El cartel que se va queda encima un momento y se apaga solo; no se puede volver a tocar.
			var viejo := base
			_relato = null
			var t := viejo.create_tween()
			t.tween_property(viejo, "modulate:a", 0.0, DESAPARECE).set_trans(Tween.TRANS_SINE)
			t.tween_callback(viejo.queue_free)
		else:
			base.visible = false
			base.queue_free()
	base = null
	_fundir_salida = false
	modo = ""
	ficha = ""
	muestras.clear()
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
	_fundir_salida = false
	hud.centro.visible = false
	hud.prompt.visible = false
	hud.texto.visible = false
	seleccion = 0


## Un cartel nuevo entra desde transparente sobre lo que haya debajo.
func _aparecer():
	_fundir_salida = true
	if instantaneo:
		return
	base.modulate.a = 0.0
	base.create_tween().tween_property(base, "modulate:a", 1.0, APARECE).set_trans(Tween.TRANS_SINE)


## Un plano en el mundo con cámara propia: la interfaz queda vacía y el juego, quieto, hasta que termina.
func plano():
	iniciar("plano")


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
		if modo == "dialogo":
			_marcar(j, activo)
			continue
		botones[j].text = ("  >  " if activo else "     ") + opciones[j]
		botones[j].add_theme_color_override("font_color", COBRE if activo else MARFIL)
		var e := estilo(Color("#372b20ea") if activo else Color.TRANSPARENT)
		botones[j].add_theme_stylebox_override("normal", e)
		botones[j].add_theme_stylebox_override("hover", e)


## Respuesta de diálogo: la elegida se enciende en cobre con una raya a la izquierda; el resto, en marfil.
func _marcar(j: int, activo: bool):
	var e := estilo(Color(COBRE, .13) if activo else Color.TRANSPARENT, 3)
	e.content_margin_left = 40
	e.content_margin_right = 12
	if activo:
		e.border_width_left = 2
		e.border_color = COBRE
	for estado in ["normal", "hover", "pressed"]:
		botones[j].add_theme_stylebox_override(estado, e)
	var c: Color = COBRE if activo else Color(MARFIL, .86)
	for estado in ["", "hover_", "pressed_"]:
		botones[j].add_theme_color_override("font_" + estado + "color", c)
	if j < numeros.size():
		numeros[j].add_theme_color_override("font_color", Color(COBRE, .9) if activo else Color(MARFIL, .4))


func elegir(lista: Array, x: int, y: int, w: int, paso: int):
	opciones = lista
	for i in lista.size():
		var b: Button = boton("", x, y + i * paso, w, paso - 3, func(): elegir_opcion(i))
		b.mouse_entered.connect(func(): apuntar(i))
		botones.append(b)
	apuntar(0)


func elegir_opcion(i: int):
	if modo != "inicio" or instantaneo:
		aceptada.emit(i)
		return
	var ajustes = hud.get_parent().ajustes
	if ficha == "creditos" and i == 1:
		licencias()
	elif ficha == "licencias":
		creditos()
		apuntar(1)
	elif ficha == "creditos" or (ficha == "brillo" and i == 1):
		volver_portada()
	elif ficha == "brillo":
		ajustes.valores.calibrado = true
		ajustes.guardar()
		# El director lee la opción desde la lista original de la portada.
		portada(reanudable)
		aceptada.emit(_opcion_previa)
	elif opciones[i] == Copy.t("portada.creditos"):
		_opcion_previa = i
		creditos()
	elif (
		opciones[i] in [Copy.t("portada.empezar_historia"), Copy.t("portada.retomar_03_12"), retomar]
		and not ajustes.valores.calibrado
	):
		_opcion_previa = i
		calibrar()
	else:
		aceptada.emit(i)


func volver_portada():
	if ficha == "brillo":
		hud.get_parent().ajustes.cambiar("brillo", _brillo_previo)
	portada(reanudable)
	apuntar(_opcion_previa)


func creditos():
	iniciar("inicio")
	ficha = "creditos"
	fondo(0, 0, 1152, 648, Color("#04070af4"))
	# La misma página que abre la pausa: logo, autoría, sonido, imagen, gracias y el link de opinión.
	Marca.creditos(hud, base)
	elegir([Copy.t("portada.volver"), Copy.t("portada.ver_licencias")], 464, 502, 224, 38)


func licencias():
	iniciar("inicio")
	ficha = "licencias"
	fondo(0, 0, 1152, 648, NOCHE)
	hud.a_maquina(rotulo(Copy.t("portada.ver_licencias"), 120, 42, 912, 50, 28, COBRE))
	var textos := PackedStringArray([Copy.t("creditos.hecho_aca")])
	for archivo in ["OFL-Barlow.txt", "OFL-Caveat.txt", "OFL-DSEG.txt", "OFL-Oswald.txt", "LICENSE-SpecialElite.txt"]:
		textos.append(archivo.get_basename() + "\n\n" + FileAccess.get_file_as_string("res://fuentes/" + archivo))
	textos.append("Godot Engine\n\n" + Engine.get_license_text())
	for componente in Engine.get_copyright_info():
		textos.append(componente.name)
		for parte in componente.parts:
			textos.append(" · ".join(parte.copyright) + "  /  " + parte.license)
	var licencias_motor := Engine.get_license_info()
	for nombre in licencias_motor:
		textos.append(nombre + "\n\n" + licencias_motor[nombre])
	avisos_legales = RichTextLabel.new()
	avisos_legales.position = Vector2(120, 108)
	avisos_legales.size = Vector2(912, 401)
	avisos_legales.add_theme_font_override("normal_font", hud.letra)
	avisos_legales.add_theme_font_size_override("normal_font_size", roundi(17 * hud.escala))
	avisos_legales.add_theme_color_override("default_color", MARFIL)
	avisos_legales.selection_enabled = true
	avisos_legales.text = "\n\n".join(textos)
	base.add_child(avisos_legales)
	elegir([Copy.t("portada.volver_creditos")], 120, 551, 224, 40)
	rotulo(Copy.t("portada.desplazar"), 736, 550, 296, 40, 14, COBRE, true)


func calibrar():
	var ajustes = hud.get_parent().ajustes
	iniciar("inicio")
	ficha = "brillo"
	_brillo_previo = ajustes.valores.brillo
	fondo(0, 0, 1152, 648, NOCHE)
	hud.a_maquina(rotulo(Copy.t("portada.preparar"), 0, 45, 1152, 62, 36, MARFIL, true))
	rotulo(Copy.t("portada.aviso"), 0, 125, 1152, 58, 17, MARFIL, true)
	rotulo(Copy.t("portada.auriculares"), 0, 193, 1152, 28, 16, COBRE, true)
	fondo(369, 245, 414, 86, Color.BLACK)
	for x in [387, 515, 643]:
		muestras.append(fondo(x, 259, 122, 58, Color.BLACK))
	rotulo(Copy.t("portada.calibrar"), 0, 343, 1152, 34, 17, MARFIL, true)
	brillo = HSlider.new()
	brillo.position = Vector2(372, 385)
	brillo.size = Vector2(365, 32)
	brillo.focus_mode = FOCUS_NONE
	brillo.scrollable = false
	brillo.value = _brillo_previo
	base.add_child(brillo)
	nivel = rotulo("", 750, 385, 60, 32, 16, COBRE)
	actualizar_muestras()
	brillo.value_changed.connect(
		func(v):
			ajustes.cambiar("brillo", roundi(v))
			actualizar_muestras()
	)
	rotulo(Copy.t("portada.flechas"), 0, 425, 1152, 27, 14, Color("#cebda6"), true)
	elegir([Copy.t("portada.continuar"), Copy.t("portada.volver")], 476, 491, 200, 40)


func actualizar_muestras():
	var exponente: float = hud.get_parent().ajustes.gamma_imagen()
	for i in muestras.size():
		var v := pow([.045, .18, .74][i], exponente)
		muestras[i].color = Color(v, v, v)
	nivel.text = str(roundi(brillo.value)) + "%"


func portada(continuar: bool):
	reanudable = continuar
	iniciar("inicio")
	if get_tree().get_meta(&"tn_gracia_portada", false):
		get_tree().remove_meta(&"tn_gracia_portada")
		gracia = 0.0 if instantaneo else GRACIA
	fondo(0, 0, 1152, 648, Color("#05070950"))
	var sombra := TextureRect.new()
	sombra.texture = degrade([Color("#050708f5"), Color("#050708ca"), Color("#05070800")], [0, .40, 1], false)
	sombra.size = Vector2(658, 648)
	sombra.mouse_filter = MOUSE_FILTER_IGNORE
	base.add_child(sombra)
	Marca.logo(base, Vector2(70, 28), 440, 52, false)
	fondo(72, 114, 43, 1, COBRE)
	rotulo(Copy.t("portada.episodio"), 127, 103, 185, 22, 13, COBRE)
	var titulo: Label = hud.a_maquina(rotulo(Copy.t("portada.turno_noche"), 65, 140, 490, 162, 69))
	titulo.add_theme_constant_override("line_spacing", -14)
	rotulo(Copy.t("portada.despertame_tres_media"), 72, 315, 600, 32, 16)
	hud.a_maquina(rotulo(Copy.t("portada.ruta_3_km"), 883, 522, 237, 31, 16, COBRE, true))
	var lista: Array = [Copy.t("portada.empezar_historia")]
	if continuar:
		lista.append(retomar if retomar != "" else Copy.t("portada.retomar_03_12"))
	# El paseo de la 0.1 y el panel F1 quedan para el editor y las pruebas: el release no los muestra.
	if OS.is_debug_build():
		lista.append(Copy.t("portada.explorar_estacion"))
	lista.append_array([Copy.t("portada.ajustes"), Copy.t("portada.creditos"), Copy.t("portada.salir")])
	elegir(lista, 58, 363, 340, 35)
	if OS.is_debug_build():
		rotulo(Copy.t("portada.f1_panel_desarrollo"), 70, 596, 410, 24, 12, Color("#cebda6"))
	# Fija, no solo en la calibración: el turno se juega con el oído.
	rotulo(Copy.t("portada.auriculares"), 70, 616, 480, 22, 12, Color("#cebda6"))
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
	var tono: Color = VOCES.get(voz, COBRE)
	# Un velo que sube desde las barras de cine: la escena se sigue viendo arriba del texto.
	velo = TextureRect.new()
	velo.texture = degrade(
		[Color(NOCHE, 0), Color(NOCHE, .62), Color(NOCHE, .84), Color(NOCHE, .94)], [0.0, .26, .55, 1.0], true
	)
	velo.stretch_mode = TextureRect.STRETCH_SCALE
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	base.add_child(velo)
	cabecera = hud.a_maquina(rotulo(quien, 0, 0, 10, 10, 16, tono))
	cabecera.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_sombra(cabecera, 3)
	filete = TextureRect.new()
	filete.texture = degrade([Color(tono, .55), Color(tono, 0)], [0.0, 1.0], false)
	filete.stretch_mode = TextureRect.STRETCH_SCALE
	filete.mouse_filter = Control.MOUSE_FILTER_IGNORE
	base.add_child(filete)
	texto = rotulo(linea, 0, 0, 10, 10, 19)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	texto.add_theme_constant_override("line_spacing", 5)
	_sombra(texto, 4)
	opciones = respuestas
	numeros.clear()
	for i in respuestas.size():
		var b: Button = boton(respuestas[i], 0, 0, 10, 10, func(): aceptada.emit(i))
		hud.medida(b, 16)
		b.add_theme_constant_override("outline_size", 4)
		b.add_theme_color_override("font_outline_color", Color(0, 0, 0, .5))
		b.mouse_entered.connect(func(): apuntar(i))
		botones.append(b)
		# Las respuestas llevan el número con que se eligen; con una sola no hace falta.
		var n := rotulo(str(i + 1) if respuestas.size() > 1 else "", 0, 0, 10, 10, 13, Color(MARFIL, .45), true)
		n.add_theme_font_override("font", hud.mono)
		n.reparent(b, false)
		numeros.append(n)
	var ayuda := Copy.t("ui.dialogo.teclas") if respuestas.size() > 1 else Copy.t("ui.dialogo.seguir")
	teclas = rotulo(ayuda, 0, 0, 10, 10, 12)
	teclas.add_theme_color_override("font_color", Color(MARFIL, .7))
	teclas.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	teclas.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_sombra(teclas, 3)
	apuntar(0)
	acomodar()
	_voz = voz
	if not seguido and not instantaneo:
		base.modulate.a = 0.0
		base.position.y = 18
		var t := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.tween_property(base, "modulate:a", 1.0, .28)
		t.tween_property(base, "position:y", 0.0, .32)
	if instantaneo:
		_mostrar_respuestas(false)
		return
	# El texto entra letra por letra y las respuestas aparecen al final, en el lugar que ya tenían.
	escribiendo = true
	_letras = -4.0 if not seguido else 0.0
	texto.visible_characters = 0
	for b in botones:
		b.hide()
	teclas.hide()


## Sombra corrida y un borde suave: la letra se sostiene sobre el velo y sobre la escena.
func _sombra(l: Control, borde: int):
	l.add_theme_constant_override("outline_size", borde)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, .45))
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .7))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.add_theme_constant_override("shadow_outline_size", 5)


func degrade(colores: Array, puntos: Array, vertical: bool) -> GradientTexture2D:
	var g := Gradient.new()
	g.colors = PackedColorArray(colores)
	g.offsets = PackedFloat32Array(puntos)
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 4 if vertical else 128
	t.height = 128 if vertical else 4
	t.fill_to = Vector2(0, 1) if vertical else Vector2(1, 0)
	return t


## Arma la caja de abajo hacia arriba según el tamaño de letra de Ajustes. Una columna centrada de
## unos 65 caracteres, con el mismo aire entre nombre, frase y respuestas en cualquier tamaño.
func acomodar():
	if modo != "dialogo" or not is_instance_valid(texto):
		return
	_escala = hud.escala
	var e: float = hud.escala
	var ancho := roundf(clampf(530.0 * e, 440.0, 640.0))
	var x := roundf((1152.0 - ancho) * .5)
	var aire := roundf(12.0 * e)
	var fila := roundf(31.0 * e)
	var y := 648.0 - 24.0 - fila * botones.size()
	for i in botones.size():
		var b := botones[i]
		b.position = Vector2(x - 12, y + i * fila)
		b.size = Vector2(ancho + 24, fila - 3)
		numeros[i].position = Vector2(4, 0)
		numeros[i].size = Vector2(28, fila - 3)
	texto.position.x = x
	texto.size = Vector2(ancho, 0)
	var renglones := maxi(1, texto.get_line_count())
	var alto := renglones * texto.get_line_height() + (renglones - 1) * texto.get_theme_constant("line_spacing")
	texto.size.y = alto
	y -= aire + alto
	texto.position.y = y
	var nombre := roundf(22.0 * e)
	y -= roundf(8.0 * e) + nombre
	cabecera.position = Vector2(x, y)
	cabecera.size = Vector2(ancho * .7, nombre)
	var largo := cabecera.get_theme_font("font").get_string_size(
		cabecera.text, HORIZONTAL_ALIGNMENT_LEFT, -1, cabecera.get_theme_font_size("font_size")
	)
	var pie := roundf(70.0 * e)
	filete.position = Vector2(x + largo.x + 14, y + roundf(nombre * .55))
	filete.size = Vector2(maxf(24.0, ancho - largo.x - 30 - pie), 1)
	teclas.position = Vector2(x + ancho - pie, y + 2)
	teclas.size = Vector2(pie, nombre)
	# El velo empieza bastante más arriba del nombre para que el borde no se note.
	velo.position = Vector2(0, y - 110)
	velo.size = Vector2(1152, 648 - velo.position.y)


func _mostrar_respuestas(suave: bool):
	for i in botones.size():
		var b := botones[i]
		if not is_instance_valid(b):
			continue
		b.show()
		if suave:
			b.modulate.a = 0.0
			b.create_tween().tween_property(b, "modulate:a", 1.0, .18).set_delay(.04 * i)
	if is_instance_valid(teclas):
		teclas.show()
		teclas.modulate.a = 0.0
		# Respira despacio: avisa que se puede seguir sin llamar la atención. En el valle no se pierde
		# sobre el velo (la letra ya es chica y va al 70 %).
		var t := teclas.create_tween().set_loops()
		t.tween_property(teclas, "modulate:a", 1.0, .9)
		t.tween_property(teclas, "modulate:a", .62, .9)


func completar():
	if not escribiendo:
		return
	escribiendo = false
	if is_instance_valid(texto):
		texto.visible_characters = -1
	_mostrar_respuestas(true)
	apuntar(seleccion)


func _process(dt: float):
	gracia = maxf(0.0, gracia - dt)
	# Cambiar el tamaño de letra en Ajustes con una charla abierta rearma la caja.
	if modo == "dialogo" and _escala != hud.escala:
		acomodar()
	if modo == "corte" and is_instance_valid(_relato) and not relato_listo:
		_escribir_relato(dt)
	if not escribiendo:
		return
	if modo != "dialogo" or not is_instance_valid(texto):
		escribiendo = false
		return
	var antes := texto.visible_characters
	# Velocidad del texto de Ajustes; «Al instante» lo muestra entero.
	if hud.velocidad_texto <= 0.0:
		completar()
		return
	_letras += dt * 48.0 * hud.velocidad_texto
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
	hud.medida(indicacion, 13, hud.MINIMO)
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
	# La tecla del celular es la que eligió quien juega; la letra no baja del mínimo de las ayudas.
	hud.medida(rotulo(Copy.t("celular.c_guardar_celular"), 320, 610, 512, 33, 13, MARFIL, true), 13, hud.MINIMO)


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
	_fundir_salida = false
	_relato.visible_characters = 0
	if instantaneo:
		_cerrar_relato()


func _escribir_relato(dt: float):
	var antes := _relato.visible_characters
	if hud.velocidad_texto <= 0.0:
		_cerrar_relato()
		return
	_relato_letras += dt * 34.0 * hud.velocidad_texto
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
	_fundir_salida = true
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
	_aparecer()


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
	_aparecer()


## Pantalla de cierre del episodio: nombre del final, una frase de Nico, la antología que sigue, el link
## para opinar, la carpeta con ritmo.csv y la vuelta al título. Los botones de abajo van con el mouse: la
## lista de siempre se sigue eligiendo con el teclado y la E de los carteles no abre nada.
func final(nombre: String, frase: String, lista: Array):
	iniciar("final")
	gracia = 0.0 if instantaneo else GRACIA
	fondo(0, 0, 1152, 648, Color("#050708"))
	Marca.logo(base, Vector2(0, 24), 1152, 40, true, false)
	rotulo(Copy.t("portada.episodio") + "   /   " + Copy.t("final.turno_noche"), 0, 104, 1152, 24, 13, COBRE, true)
	hud.a_maquina(rotulo(nombre, 0, 140, 1152, 70, 44, MARFIL, true))
	var l := rotulo(frase, 176, 212, 800, 52, 16, COBRE, true)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fondo(536, 276, 80, 1, Color("#5c5245"))
	rotulo(Copy.t("final.gracias"), 0, 286, 1152, 26, 16, MARFIL, true)
	var antologia := rotulo(Copy.t("final.antologia"), 176, 312, 800, 24, 13, Color("#cebda6"), true)
	antologia.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	elegir(lista, 436, 350, 280, 34)
	var opinion := Marca.bloque_opinion(
		hud, base, Vector2(176, 438), 800, Copy.t("final.opinion_titulo"), Copy.t("final.opinion")
	)
	var y := 526 if opinion else 452
	var datos := rotulo(Copy.t("final.carpeta_texto"), 176, y, 560, 56, 12, Color("#cebda6"))
	datos.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	datos.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var carpeta := Marca.boton(
		hud,
		base,
		Copy.t("final.carpeta"),
		Vector2(756, y + 6),
		Vector2(220, 30),
		func(): OS.shell_open(Marca.carpeta_datos())
	)
	carpeta.name = "CarpetaDatos"
	carpeta.set_meta(&"ruta", Marca.carpeta_datos())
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
	if modo == "plano" and e.is_pressed() and not e.is_echo():
		if e is InputEventKey and e.keycode == KEY_ESCAPE:
			atras.emit()
		elif (
			(e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT)
			or (e is InputEventKey and e.keycode in [KEY_E, KEY_ENTER, KEY_SPACE, KEY_KP_ENTER])
		):
			saltar_plano.emit()
		return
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
	# turno.gd ya tradujo las teclas de quien juega: caminar llega como flechas, usar como E y el celular
	# como C (nico.traducir).
	var k = e.keycode
	if ficha == "licencias":
		var barra := avisos_legales.get_v_scroll_bar()
		if k in [KEY_UP, KEY_DOWN, KEY_PAGEUP, KEY_PAGEDOWN]:
			var salto := 360 if k in [KEY_PAGEUP, KEY_PAGEDOWN] else 56
			barra.value += -salto if k in [KEY_UP, KEY_PAGEUP] else salto
			return
		if k == KEY_ESCAPE:
			elegir_opcion(0)
			return
	if ficha != "" and k == KEY_ESCAPE:
		volver_portada()
		return
	if ficha == "brillo" and k in [KEY_LEFT, KEY_RIGHT]:
		brillo.value += -2 if k == KEY_LEFT else 2
		return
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
		if k == KEY_UP:
			apuntar(seleccion - 1)
		elif k == KEY_DOWN:
			apuntar(seleccion + 1)
		elif k in [KEY_E, KEY_ENTER, KEY_SPACE, KEY_KP_ENTER]:
			elegir_opcion(seleccion)
		elif k >= KEY_1 and k <= KEY_5 and k - KEY_1 < botones.size():
			elegir_opcion(k - KEY_1)
		elif k == KEY_ESCAPE:
			atras.emit()
