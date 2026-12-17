extends Control
## Una copia de laboratorio en la conversación. La misma textura que Elvira tiene en la mano.
const Copy = preload("res://copy.gd")
const MANO = preload("res://fuentes/Caveat-Variable.ttf")
const FOTO := Rect2(9, 9, 318, 212)
# Recorte del paragolpes, en los píxeles de la hoja de 960 × 640.
const DETALLE := Rect2(606, 206, 288, 192)

var d
var imagen: Texture2D
var dorso := false
var cerca := false
var detalle := 0.0:
	set(porcion):
		detalle = porcion
		queue_redraw()
var zoom: Tween


func mostrar(director):
	d = director
	imagen = d.j.local._papel("cumple").albedo_texture
	name = "FotoElvira"
	mouse_filter = MOUSE_FILTER_IGNORE
	position = Vector2(43, 76)
	size = Vector2(336, 251)
	rotation = -.035
	d.j.ui.base.add_child(self)


func _input(e):
	if not is_visible_in_tree() or d.j.pausa or d.j.ui.modo != "dialogo":
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_X:
			dorso = not dorso
		elif e.keycode == KEY_F and not dorso:
			cerca = not cerca
		else:
			return
	elif e is InputEventMouseButton and e.pressed and Rect2(Vector2.ZERO, size).has_point(get_local_mouse_position()):
		if e.button_index == MOUSE_BUTTON_RIGHT or (dorso and e.button_index == MOUSE_BUTTON_LEFT):
			dorso = not dorso
		elif e.button_index == MOUSE_BUTTON_LEFT:
			cerca = not cerca
		else:
			return
	else:
		return
	get_viewport().set_input_as_handled()
	if zoom:
		zoom.kill()
	zoom = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	zoom.tween_property(self, "detalle", 1.0 if cerca else 0.0, .19)
	d.j.sonido.play_fx("papel", d.j.nico.position)
	if cerca and not dorso and not d.datos.get("foto_chata", false):
		d.datos.foto_chata = true
		d.guardar()
	queue_redraw()


func _draw():
	draw_rect(Rect2(Vector2(4, 5), size), Color(0, 0, 0, .45))
	draw_rect(Rect2(Vector2.ZERO, size), Color("#f1e4ce"))
	var ayuda := Copy.t("foto_cumple.ver_frente")
	if dorso:
		draw_string(
			MANO,
			Vector2(19, 104),
			Copy.t("foto_cumple.dedicatoria"),
			HORIZONTAL_ALIGNMENT_CENTER,
			298,
			22,
			Color("#334067")
		)
		draw_string(MANO, Vector2(189, 153), "12 / 11 / 06", HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color("#334067"))
	else:
		var zona := Rect2(Vector2.ZERO.lerp(DETALLE.position, detalle), imagen.get_size().lerp(DETALLE.size, detalle))
		draw_texture_rect_region(imagen, FOTO, zona)
		ayuda = Copy.t("foto_cumple.controles_zoom") if cerca else Copy.t("foto_cumple.controles")
	draw_string(d.j.hud.maquina, Vector2(9, 241), ayuda, HORIZONTAL_ALIGNMENT_CENTER, 318, 14, Color("#3e3025"))
