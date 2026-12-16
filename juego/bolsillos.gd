extends Control
## Vista de los bolsillos de la camisa. Todo se dibuja en las coordenadas del HUD.
const Copy = preload("res://copy.gd")
const MONO = preload("res://fuentes/Cousine-Bold.ttf")
const ATLAS = preload("res://texturas/etiquetas.png")
const HILO := Color("#a0b4ad")
const BLANCO := Color("#edf1df")
const ORO := Color("#ffca68")
const ZONAS := [Rect2(195, 222, 404, 56), Rect2(195, 278, 404, 56), Rect2(195, 334, 404, 56)]
var salir := Rect2(783, 495, 170, 48)
var sobre_salir := false
var p
var j
var elegido := 0
var aviso := ""


func abrir(paseo):
	p = paseo
	j = p.j
	size = Vector2(1152, 648)
	position = Vector2.ZERO
	aviso = ""
	sobre_salir = false
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	elegido = 0
	if p.chico(j.objetos.mano) and p.bolsillos[0] and not p.bolsillos[1]:
		elegido = 1
	elif not j.objetos.mano and not p.bolsillos[0]:
		if p.bolsillos[1]:
			elegido = 1
		elif p.estado == "entregado":
			elegido = 2
	j.hud.volver.hide()
	show()
	modulate.a = 0
	create_tween().tween_property(self, "modulate:a", 1.0, .12)
	queue_redraw()


func cerrar():
	hide()
	j.hud.volver.show()


func seleccionar(i: int):
	elegido = i
	aviso = ""
	queue_redraw()


func error(txt: String):
	aviso = txt
	queue_redraw()


func entrada(e: InputEvent, inventario: bool):
	var k: int = e.keycode if e is InputEventKey and e.pressed and not e.echo else -1
	var cantidad := 3 if p.estado == "entregado" else 2
	if inventario or k in [KEY_ESCAPE, KEY_TAB]:
		j.cerrar()
	elif k in [KEY_LEFT, KEY_UP, KEY_RIGHT, KEY_DOWN]:
		seleccionar(posmod(elegido + (-1 if k in [KEY_LEFT, KEY_UP] else 1), cantidad))
	elif k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_E]:
		p.intercambiar(elegido)
	elif k >= KEY_1 and k < KEY_1 + cantidad:
		seleccionar(k - KEY_1)
		p.intercambiar(elegido)
	elif e is InputEventMouseMotion or e is InputEventMouseButton:
		var clic: bool = e is InputEventMouseButton and e.pressed
		if clic and e.button_index == MOUSE_BUTTON_RIGHT:
			j.cerrar()
			return
		var pos: Vector2 = e.position - position
		if sobre_salir != salir.has_point(pos):
			sobre_salir = salir.has_point(pos)
			queue_redraw()
		var activar: bool = clic and e.button_index == MOUSE_BUTTON_LEFT
		for i in cantidad:
			if ZONAS[i].has_point(pos):
				if elegido != i:
					seleccionar(i)
				if activar:
					p.intercambiar(i)
				return
		if activar and sobre_salir:
			j.cerrar()


func _texto(
	txt: String,
	x: float,
	y: float,
	ancho: float,
	px: int,
	color: Color,
	alineacion := HORIZONTAL_ALIGNMENT_LEFT,
	fuente: Font = MONO
):
	var tam := roundi(px * clampf(j.hud.escala, .94, 1.35))
	while tam > 12 and fuente.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x > ancho:
		tam -= 1
	draw_string(
		fuente,
		Vector2(x, y + (fuente.get_ascent(tam) - fuente.get_descent(tam)) * .5),
		txt,
		alineacion,
		ancho,
		tam,
		color
	)


func _dibujo(b, centro: Vector2, escala := 1.0):
	var id := str(b.get_meta("id"))
	var lata := id.begins_with("lata")
	var tam := Vector2(61, 89)
	if id.begins_with("encendedor"):
		tam = Vector2(28, 90)
	elif id.begins_with("alfajor"):
		tam = Vector2(109, 77)
	elif id.begins_with("chicles"):
		tam = Vector2(113, 53)
	elif lata:
		tam = Vector2(50, 88)
	draw_set_transform(centro, -.15, Vector2.ONE * escala)
	var r := Rect2(-tam * .5, tam)
	draw_rect(Rect2(r.position + Vector2(6, 6), tam), Color("#03060980"))
	if id.begins_with("encendedor"):
		draw_rect(r, Color("#2180ba") if id == "encendedor2" else Color("#c63927"))
		draw_rect(Rect2(-14, -45, 28, 17), Color("#c1bbaa"))
		draw_rect(Rect2(-14, -48, 15, 9), Color("#353539"))
		draw_rect(Rect2(2, -45, 12, 7), Color("#672622"))
		for i in 3:
			draw_rect(Rect2(-10 + i * 5, -35, 2, 4), Color("#403c37"))
		draw_rect(Rect2(-10, -26, 3, 67), Color("#ffffff44"))
		draw_rect(Rect2(8, -28, 6, 73), Color("#00000043"))
	else:
		draw_rect(r, Color("#aaacad"))
		if b.has_meta("marca"):
			var uv: Rect2 = j.g.celda(b.get_meta("marca"))
			var dim := ATLAS.get_size()
			draw_texture_rect_region(ATLAS, r, Rect2(uv.position * dim, uv.size * dim))
		draw_rect(Rect2(r.end.x - 6, r.position.y, 6, tam.y), Color("#00000044"))
		if lata:
			for y in [-45, 41]:
				draw_rect(Rect2(-24, y, 48, 5), Color("#c8c8bb"))
			draw_rect(Rect2(-18, -40, 6, 81), Color("#ffffff33"))
			draw_rect(Rect2(13, -40, 11, 81), Color("#00000033"))
	draw_set_transform(Vector2.ZERO)


func _draw():
	if not j:
		return
	var mano = j.objetos.mano
	var guardar: bool = p.chico(mano)
	var foto := elegido == 2
	var b = null if foto else p.bolsillos[elegido]
	var centro := Vector2(792, 304)
	_texto(Copy.t("paseo.titulo"), 205, 149, 395, 31, BLANCO)
	_texto(
		Copy.t("bolsillos.mano", {"objeto": p.nombre(mano)}) if mano else Copy.t("bolsillos.libre"),
		600,
		149,
		352,
		17,
		HILO,
		HORIZONTAL_ALIGNMENT_RIGHT
	)
	for y in [186, 483]:
		draw_line(Vector2(205, y), Vector2(952, y), Color("#b7cac255"))
	for i in 3 if p.estado == "entregado" else 2:
		var y: float = ZONAS[i].get_center().y
		var color := BLANCO if elegido == i else HILO
		if elegido == i:
			draw_colored_polygon(PackedVector2Array([Vector2(184, y - 7), Vector2(195, y), Vector2(184, y + 7)]), ORO)
		_texto("0" + str(i + 1), 205, y, 50, 16, ORO if elegido == i else HILO)
		var nombre: String = (
			Copy.t("paseo.foto") if i == 2 else (p.nombre(p.bolsillos[i]) if p.bolsillos[i] else Copy.t("paseo.vacio"))
		)
		_texto(nombre, 265, y, 345, 23, color)
	var ayuda: String = aviso if aviso != "" else p.bloqueo(elegido)
	if ayuda == "":
		if foto:
			ayuda = Copy.t("paseo.foto")
		elif b:
			ayuda = Copy.t("bolsillos.cambiar") if guardar else Copy.t("bolsillos.sacar")
		elif guardar:
			ayuda = Copy.t("bolsillos.guardar")
		else:
			ayuda = Copy.t("paseo.usar")
	if foto and p.foto:
		draw_rect(Rect2(681, 219, 222, 170), Color("#d4cebb"))
		draw_texture_rect(p.foto, Rect2(686, 224, 212, 159), false)
	elif b or guardar:
		_dibujo(b if b else mano, centro, 2.12)
		for y in range(196, 412, 4):
			draw_line(Vector2(645, y), Vector2(935, y), Color("#00000016"))
	_texto(ayuda, 615, 435, 352, 16, ORO, HORIZONTAL_ALIGNMENT_CENTER, j.hud.letra)
	if p.estado in ["pedido", "llevando"]:
		var nota := (Copy.t("paseo.disponible") if p.estado == "pedido" else Copy.t("paseo.encargo")).split("\n")
		for i in nota.size():
			_texto(
				nota[i], 205, 419 + 25 * i, 390, 17, BLANCO if i == 0 else HILO, HORIZONTAL_ALIGNMENT_LEFT, j.hud.letra
			)
	_texto(Copy.t("bolsillos.atajos"), 205, 519, 560, 17, HILO, HORIZONTAL_ALIGNMENT_LEFT, j.hud.letra)
	_texto(Copy.t("bolsillos.cerrar"), 783, 519, 170, 15, ORO if sobre_salir else HILO, HORIZONTAL_ALIGNMENT_RIGHT)
