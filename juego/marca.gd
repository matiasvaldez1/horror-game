extends RefCounted
const Copy = preload("res://copy.gd")
## Identidad MADRUGADA: el logotipo (el ícono de la estación con la luna, la palabra y la antología), el
## título de la ventana, los créditos que comparten la portada y la pausa, y el link para mandar opinión.
## La misma composición sale como imagen de arranque con herramientas/marca.py.

## El link de opinión vive en project.godot. Vacío, no se muestra nada. Se puede cambiar sin exportar de
## nuevo con un override.cfg al lado del ejecutable (ver docs/auditorias/DISTRIBUCION-1.0.1.md).
const CLAVE_OPINION := "madrugada/feedback_url"
const ICONO := preload("res://madrugada.svg")
const OSWALD := preload("res://fuentes/Oswald-Variable.ttf")
const COBRE := Color("#f2ac6c")
const MARFIL := Color("#f0e6d1")
const GRIS := Color("#cebda6")


## El nombre de la antología en la barra de la ventana. config/name no cambia: con él se arma user://
## y una partida de la 0.9 o la 1.0 se sigue encontrando.
static func titular_ventana(w: Window):
	w.title = Copy.t("portada.ventana")


static func opinion() -> String:
	return str(ProjectSettings.get_setting(CLAVE_OPINION, "")).strip_edges()


## La carpeta donde quedan ritmo.csv, el guardado y los ajustes, como ruta del sistema.
static func carpeta_datos() -> String:
	return ProjectSettings.globalize_path("user://")


static func letra(tam: int) -> FontVariation:
	var f := FontVariation.new()
	f.base_font = OSWALD
	f.variation_opentype = {"wght": 600}
	f.spacing_glyph = roundi(tam * .2)
	return f


## Logotipo. `vertical`: el ícono arriba y todo centrado en `ancho`; si no, el ícono a la izquierda y las
## letras a su lado. `lado` es el ícono en píxeles de la pantalla de 1152x648. No sigue el tamaño de letra
## de Ajustes: es una imagen.
static func logo(
	padre: Control, pos: Vector2, ancho: float, lado: float, vertical := true, antologia := true
) -> Control:
	var caja := Control.new()
	caja.name = "LogoMadrugada"
	caja.position = pos
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(caja)
	var icono := TextureRect.new()
	icono.texture = ICONO
	icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icono.size = Vector2(lado, lado)
	icono.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.add_child(icono)
	var tam := roundi(lado * (.58 if vertical else .62))
	var palabra := _renglon(caja, Copy.t("portada.marca").to_upper(), tam, MARFIL)
	var chica: Label
	if antologia:
		chica = _renglon(
			caja, Copy.t("portada.antologia").to_upper(), maxi(10, roundi(tam * .3)), COBRE, roundi(tam * .09)
		)
	if vertical:
		icono.position = Vector2((ancho - lado) * .5, 0)
		palabra.position = Vector2(0, lado + tam * .12)
		palabra.size = Vector2(ancho, tam * 1.3)
		palabra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if chica:
			chica.position = Vector2(0, palabra.position.y + tam * 1.3)
			chica.size = Vector2(ancho, tam * .5)
			chica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caja.size = Vector2(ancho, (chica.position.y + chica.size.y) if chica else palabra.position.y + palabra.size.y)
	else:
		var x := lado + lado * .28
		palabra.position = Vector2(x, (lado - tam * 1.3) * (.2 if chica else .5))
		palabra.size = Vector2(ancho - x, tam * 1.3)
		if chica:
			chica.position = Vector2(x + 2, palabra.position.y + tam * 1.18)
			chica.size = Vector2(ancho - x, tam * .5)
		caja.size = Vector2(ancho, lado)
	return caja


static func _renglon(padre: Control, t: String, tam: int, color: Color, espacio := -1) -> Label:
	var l := Label.new()
	l.text = t
	var f := letra(tam)
	if espacio >= 0:
		f.spacing_glyph = espacio
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(l)
	return l


static func texto(
	hud, padre: Control, t: String, pos: Vector2, tam: Vector2, px: int, color: Color, centro := false
) -> Label:
	var l: Label = hud.rotulo(padre, t, pos, tam, px, centro)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func boton(
	hud, padre: Control, t: String, pos: Vector2, tam: Vector2, accion: Callable, foco := false
) -> Button:
	var b := Button.new()
	b.text = t
	b.position = pos
	b.size = tam
	b.focus_mode = Control.FOCUS_ALL if foco else Control.FOCUS_NONE
	b.add_theme_font_override("font", hud.letra)
	hud.medida(b, 14)
	for estado in ["normal", "hover", "pressed", "focus"]:
		var e := StyleBoxFlat.new()
		e.bg_color = Color("#372b20") if estado in ["hover", "focus"] else Color("#1c1a17")
		e.border_color = Color(COBRE, .8 if estado in ["hover", "focus"] else .45)
		e.set_border_width_all(1)
		e.set_corner_radius_all(2)
		b.add_theme_stylebox_override(estado, e)
	b.add_theme_color_override("font_color", MARFIL)
	b.add_theme_color_override("font_hover_color", COBRE)
	b.add_theme_color_override("font_focus_color", COBRE)
	if accion.is_valid():
		b.pressed.connect(accion)
	padre.add_child(b)
	return b


## El llamado a opinar: una línea, el botón que abre el link y el link a la vista para copiarlo.
## Sin link configurado no arma nada y devuelve null.
static func bloque_opinion(
	hud, padre: Control, pos: Vector2, ancho: float, titulo: String, cuerpo: String, foco := false
) -> Control:
	var url := opinion()
	if url == "":
		return null
	var caja := Control.new()
	caja.name = "Opinion"
	caja.position = pos
	caja.size = Vector2(ancho, 74)
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(caja)
	texto(hud, caja, titulo, Vector2.ZERO, Vector2(ancho, 22), 14, COBRE, true)
	texto(hud, caja, cuerpo, Vector2(0, 20), Vector2(ancho, 22), 13, MARFIL, true)
	var fila := 46.0
	var abrir := boton(
		hud, caja, Copy.t("creditos.abrir_link"), Vector2(0, fila), Vector2(196, 30), func(): OS.shell_open(url), foco
	)
	abrir.name = "AbrirOpinion"
	abrir.set_meta(&"url", url)
	var link := LineEdit.new()
	link.name = "LinkOpinion"
	link.text = url
	link.editable = false
	link.selecting_enabled = true
	link.position = Vector2(208, fila)
	link.size = Vector2(ancho - 208 - 108, 30)
	link.add_theme_font_override("font", hud.letra)
	hud.medida(link, 13)
	link.add_theme_color_override("font_uneditable_color", GRIS)
	caja.add_child(link)
	var copiar := boton(
		hud, caja, Copy.t("creditos.copiar"), Vector2(ancho - 96, fila), Vector2(96, 30), Callable(), foco
	)
	copiar.name = "CopiarOpinion"
	copiar.pressed.connect(
		func():
			DisplayServer.clipboard_set(url)
			copiar.text = Copy.t("creditos.copiado")
	)
	return caja


## La página de créditos sin los botones de abajo: la usan la portada y la pausa.
static func creditos(hud, padre: Control, foco := false):
	logo(padre, Vector2(0, 22), 1152, 58)
	texto(hud, padre, Copy.t("creditos.episodio"), Vector2(0, 150), Vector2(1152, 22), 13, GRIS, true)
	var izq := 176.0
	var der := 616.0
	var ancho := 360.0
	texto(hud, padre, Copy.t("portada.autoria"), Vector2(izq, 194), Vector2(ancho, 20), 12, COBRE)
	hud.a_maquina(texto(hud, padre, Copy.t("portada.autor"), Vector2(izq, 214), Vector2(ancho, 30), 20, MARFIL))
	texto(hud, padre, Copy.t("portada.desarrollo"), Vector2(izq, 246), Vector2(ancho, 22), 13, MARFIL)
	texto(hud, padre, Copy.t("portada.fuentes"), Vector2(izq, 284), Vector2(ancho, 20), 12, COBRE)
	texto(hud, padre, Copy.t("portada.licencias"), Vector2(izq, 304), Vector2(ancho, 42), 13, MARFIL)
	texto(hud, padre, Copy.t("portada.motor"), Vector2(izq, 348), Vector2(ancho, 22), 13, MARFIL)
	var y := 194.0
	var partes := [
		[Copy.t("creditos.sonido_titulo"), Copy.t("creditos.sonido")],
		[Copy.t("creditos.imagen_titulo"), Copy.t("creditos.imagen")],
		[Copy.t("creditos.gracias_titulo"), Copy.t("creditos.gracias")],
	]
	for parte in partes:
		texto(hud, padre, parte[0], Vector2(der, y), Vector2(ancho, 20), 12, COBRE)
		var l := texto(hud, padre, parte[1], Vector2(der, y + 20), Vector2(ancho, 40), 13, MARFIL)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		y += 64
	bloque_opinion(
		hud, padre, Vector2(236, 400), 680, Copy.t("creditos.opinion_titulo"), Copy.t("creditos.opinion"), foco
	)
