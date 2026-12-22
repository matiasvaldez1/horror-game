extends RefCounted
## Estilo de la portada, la pausa, Ajustes, los créditos y la carga (3.0). Texto sobre el fondo, sin cajas:
## una serif (EB Garamond) para lo que se elige y lo que se lee de lejos, la Barlow del HUD para lo chico.
## Dos tonos del mismo hueso. La opción elegida se enciende y lleva una raya corta a la izquierda; el resto
## queda apagado. Referencias y fuentes en docs/diseno/UI-3.0.md.
const HUESO := Color("#e6dfd2")
## Lo que no está elegido y las notas: el mismo hueso, apagado.
const TENUE := Color(0.902, 0.875, 0.824, .5)
const NEGRO := Color("#060708")
const SERIF := preload("res://fuentes/EBGaramond-Variable.ttf")
const CURSIVA := preload("res://fuentes/EBGaramond-Italic-Variable.ttf")
const LETRA := preload("res://fuentes/BarlowSemiCondensed-Medium.ttf")
## Separación entre opciones de una lista, en píxeles de 1152x648 (sin la escala de la letra).
const PASO := 34
static var _fuentes := {}


## La serif con peso y aire entre letras. Se guarda una por combinación: los Label la comparten.
static func serif(peso := 480, aire := 0, cursiva := false) -> Font:
	var clave := "%d/%d/%s" % [peso, aire, cursiva]
	if _fuentes.has(clave):
		return _fuentes[clave]
	var f := FontVariation.new()
	f.base_font = CURSIVA if cursiva else SERIF
	f.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): peso}
	f.spacing_glyph = aire
	_fuentes[clave] = f
	return f


static func fuente() -> Font:
	return serif()


static func texto(padre: Control, valor: String, x: int, y: int, px: int, color := HUESO, letra: Font = null) -> Label:
	var l := Label.new()
	l.position = Vector2(x, y)
	l.text = valor
	l.add_theme_font_override("font", letra if letra else serif())
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", color)
	# Una sombra corta: la letra se sostiene sobre la lluvia clara sin caja detrás.
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .55))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 1)
	l.add_theme_constant_override("shadow_outline_size", 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(l)
	return l


## El mismo dibujo en portada, carga, créditos y cierre. Si cambia el nombre en el
## archivo de textos, mostramos el nombre nuevo mientras se prepara otro dibujo.
const LOGOTIPO := preload("res://logotipo.svg")


static func logotipo(padre: Control, titulo: String, x: int, y: int, ancho: int) -> Control:
	var pieza: Control
	if titulo == "MADRUGADA":
		var logo := TextureRect.new()
		logo.texture = LOGOTIPO
		logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		logo.position = Vector2(x, y)
		logo.size = Vector2(ancho, roundf(ancho * LOGOTIPO.get_height() / float(LOGOTIPO.get_width())))
		logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		padre.add_child(logo)
		pieza = logo
	else:
		pieza = texto(padre, titulo, x, y, int(ancho * .128), HUESO, serif(500, 2))
	pieza.name = "LogoMadrugada"
	pieza.accessibility_name = titulo
	return pieza


## El velo que oscurece el fondo donde va el texto: más denso abajo a la izquierda, casi nada arriba a
## la derecha, para que la imagen respire. `tapa` oscurece además todo el cuadro por igual: nada en la
## portada (ya es de noche), algo en la pausa (el shop está prendido) y casi todo en lo que se lee
## (Ajustes, créditos, controles), donde la imagen queda apenas adivinada.
const TAPA_PAUSA := .5
const TAPA_LECTURA := .86


static func fondo(padre: Control, oscuro := false, tapa := 0.0) -> Control:
	var capa := Control.new()
	capa.name = "Velo"
	capa.size = Vector2(1152, 648)
	capa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(capa)
	if oscuro:
		tapa = maxf(tapa, TAPA_LECTURA)
	if tapa > 0.0:
		var base := ColorRect.new()
		base.size = capa.size
		base.color = Color(NEGRO, tapa)
		base.mouse_filter = Control.MOUSE_FILTER_IGNORE
		capa.add_child(base)
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(NEGRO, .6 if oscuro else .8), Color(NEGRO, .4), Color(NEGRO, 0)])
	g.offsets = PackedFloat32Array([0.0, .42, 1.0])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 96
	t.height = 54
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(.04, 1.0)
	t.fill_to = Vector2(.92, .02)
	var velo := TextureRect.new()
	velo.texture = t
	velo.size = capa.size
	velo.stretch_mode = TextureRect.STRETCH_SCALE
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(velo)
	return capa


## La raya de la opción elegida: corta, fina, a la izquierda del texto. Nada de flechas ni barras.
static func cursor(b: Button):
	b.draw.connect(
		func():
			var elegido: bool = b.get_meta(&"seleccionado", b.has_focus())
			if elegido and not b.disabled:
				var y := roundf(b.size.y * .52)
				b.draw_line(Vector2(-22, y), Vector2(-8, y), HUESO, 1.0)
	)


## Una barra de volumen o de brillo: una línea fina apagada, lo lleno en hueso y una marca angosta.
static func barra(b: HSlider):
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for tipo in ["slider", "grabber_area", "grabber_area_highlight"]:
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = Color(TENUE, .32) if tipo == "slider" else Color(HUESO, .78)
		estilo.content_margin_top = .5
		estilo.content_margin_bottom = .5
		b.add_theme_stylebox_override(tipo, estilo)
	for tipo in ["grabber", "grabber_highlight", "grabber_disabled"]:
		var activo: bool = tipo == "grabber_highlight"
		var marca := Image.create(2 if not activo else 3, 14 if not activo else 18, false, Image.FORMAT_RGBA8)
		marca.fill(HUESO if tipo != "grabber_disabled" else TENUE)
		b.add_theme_icon_override(tipo, ImageTexture.create_from_image(marca))


## Un botón de texto plano: apagado, se enciende al elegirlo. Sin fondo en ningún estado.
static func plano(b: Button, letra: Font = null):
	b.add_theme_font_override("font", letra if letra else serif())
	var vacio := StyleBoxEmpty.new()
	for estado in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(estado, vacio)
	b.add_theme_color_override("font_color", TENUE)
	b.add_theme_color_override("font_disabled_color", Color(TENUE, .28))
	for estado in ["font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(estado, HUESO)
	b.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .5))
	b.add_theme_constant_override("shadow_offset_y", 1)
	b.add_theme_constant_override("shadow_outline_size", 4)
	cursor(b)
