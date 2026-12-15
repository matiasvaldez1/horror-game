extends RefCounted
const CRT = preload("res://menu_crt.gd")
const Copy = preload("res://copy.gd")
## Identidad de la antología, créditos compartidos y enlace de opinión.

## El link de opinión vive en project.godot. Vacío, no se muestra nada. Se puede cambiar sin exportar de
## nuevo con un override.cfg al lado del ejecutable (ver docs/auditorias/DISTRIBUCION-1.0.1.md).
const CLAVE_OPINION := "madrugada/feedback_url"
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
	CRT.texto(padre, Copy.t("portada.creditos").to_upper(), 80, 84, 40)
	var marca := CRT.texto(padre, Copy.t("portada.marca") + "   /   " + Copy.t("creditos.episodio"), 80, 142, 16)
	marca.name = "LogoMadrugada"
	CRT.texto(
		padre,
		Copy.t("portada.version", {"version": ProjectSettings.get_setting("application/config/version")}),
		912,
		145,
		14
	)
	var izq := 80.0
	var der := 616.0
	var ancho := 460.0
	texto(hud, padre, Copy.t("portada.autoria"), Vector2(izq, 194), Vector2(ancho, 20), 12, CRT.TINTA)
	CRT.texto(padre, Copy.t("portada.autor"), 80, 216, 20)
	texto(hud, padre, Copy.t("portada.desarrollo"), Vector2(izq, 246), Vector2(ancho, 22), 13, CRT.TINTA)
	texto(hud, padre, Copy.t("portada.fuentes"), Vector2(izq, 284), Vector2(ancho, 20), 12, CRT.TINTA)
	texto(hud, padre, Copy.t("portada.licencias"), Vector2(izq, 304), Vector2(ancho, 42), 13, CRT.TINTA)
	texto(hud, padre, Copy.t("portada.motor"), Vector2(izq, 348), Vector2(ancho, 22), 13, CRT.TINTA)
	var y := 194.0
	var partes := [
		[Copy.t("creditos.sonido_titulo"), Copy.t("creditos.sonido")],
		[Copy.t("creditos.imagen_titulo"), Copy.t("creditos.imagen")],
		[Copy.t("creditos.gracias_titulo"), Copy.t("creditos.gracias")],
	]
	for parte in partes:
		texto(hud, padre, parte[0], Vector2(der, y), Vector2(ancho, 20), 12, CRT.TINTA)
		var l := texto(hud, padre, parte[1], Vector2(der, y + 20), Vector2(ancho, 40), 13, CRT.TINTA)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		y += 64
	bloque_opinion(
		hud, padre, Vector2(236, 400), 680, Copy.t("creditos.opinion_titulo"), Copy.t("creditos.opinion"), foco
	)
