extends RefCounted
const Estilo = preload("res://menu_estilo.gd")
const Copy = preload("res://copy.gd")
## Identidad de la antología, créditos compartidos y enlace de opinión.

## El link de opinión vive en project.godot. Vacío, no se muestra nada. Se puede cambiar sin exportar de
## nuevo con un override.cfg al lado del ejecutable.
const CLAVE_OPINION := "madrugada/feedback_url"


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
	b.add_theme_font_override("font", Estilo.LETRA)
	hud.medida(b, 14)
	# Texto con un subrayado fino: se lee como un enlace, no como una pastilla.
	for estado in ["normal", "hover", "pressed", "focus"]:
		var e := StyleBoxFlat.new()
		e.draw_center = false
		e.border_width_bottom = 1
		e.border_color = Estilo.HUESO if estado in ["hover", "focus"] else Color(Estilo.TENUE, .4)
		e.content_margin_left = 0
		e.content_margin_right = 0
		b.add_theme_stylebox_override(estado, e)
	b.add_theme_color_override("font_color", Color(Estilo.HUESO, .82))
	b.add_theme_color_override("font_hover_color", Estilo.HUESO)
	b.add_theme_color_override("font_focus_color", Estilo.HUESO)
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
	texto(hud, caja, titulo, Vector2.ZERO, Vector2(ancho, 22), 14, Estilo.HUESO, true)
	texto(hud, caja, cuerpo, Vector2(0, 20), Vector2(ancho, 22), 13, Estilo.TENUE, true)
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
	link.add_theme_color_override("font_uneditable_color", Estilo.TENUE)
	var linea := StyleBoxFlat.new()
	linea.draw_center = false
	linea.border_width_bottom = 1
	linea.border_color = Color(Estilo.TENUE, .4)
	link.add_theme_stylebox_override("read_only", linea)
	link.add_theme_stylebox_override("normal", linea)
	link.add_theme_stylebox_override("focus", linea)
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


## La página de créditos sin los botones de abajo: la usan la portada y la pausa. Dos columnas de texto
## sobre el velo: un rótulo chico apagado y lo que dice, en hueso.
static func creditos(hud, padre: Control, foco := false):
	Estilo.texto(padre, Copy.t("portada.creditos"), 96, 48, 34)
	Estilo.logotipo(padre, Copy.t("portada.marca"), 97, 93, 152)
	Estilo.texto(padre, Copy.t("menu.episodio"), 261, 97, 17, Estilo.TENUE, Estilo.serif(420, 1, true))
	var version := Copy.t("portada.version", {"version": ProjectSettings.get_setting("application/config/version")})
	Estilo.texto(padre, version, 98, 124, 12, Estilo.TENUE, Estilo.LETRA)
	var izq := [
		[Copy.t("portada.autoria"), Copy.t("portada.autor"), Copy.t("portada.desarrollo")],
		[Copy.t("portada.fuentes"), Copy.t("portada.licencias")],
		[Copy.t("creditos.motor_titulo"), Copy.t("portada.motor")],
	]
	var der := [
		[Copy.t("creditos.sonido_titulo"), Copy.t("creditos.sonido")],
		[Copy.t("creditos.imagen_titulo"), Copy.t("creditos.imagen")],
		[Copy.t("creditos.gracias_titulo"), Copy.t("creditos.gracias")],
	]
	for columna in [[izq, 98.0], [der, 604.0]]:
		var y := 176.0
		for parte in columna[0]:
			texto(hud, padre, parte[0], Vector2(columna[1], y), Vector2(452, 18), 12, Estilo.TENUE)
			var l := texto(hud, padre, parte[1], Vector2(columna[1], y + 19), Vector2(452, 40), 14, Estilo.HUESO)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
			l.add_theme_constant_override("line_spacing", 2)
			if parte.size() > 2:
				texto(hud, padre, parte[2], Vector2(columna[1], y + 39), Vector2(452, 20), 13, Estilo.TENUE)
				y += 20
			y += maxf(70.0, 30.0 + l.get_minimum_size().y)
	bloque_opinion(
		hud, padre, Vector2(236, 400), 680, Copy.t("creditos.opinion_titulo"), Copy.t("creditos.opinion"), foco
	)
