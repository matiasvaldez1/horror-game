extends Control
## Vista de los bolsillos de la camisa. Todo se dibuja en las coordenadas del HUD.
const Copy = preload("res://copy.gd")
const MONO = preload("res://fuentes/Cousine-Bold.ttf")
const ATLAS = preload("res://texturas/etiquetas.png")
const HILO := Color("#a0b4ad")
const BLANCO := Color("#edf1df")
const ORO := Color("#ffca68")
const TINTA := Color("#121d22")
const ZONAS := [Rect2(286, 179, 279, 230), Rect2(587, 179, 279, 230), Rect2(286, 432, 580, 80)]
var salir := Rect2(728, 537, 138, 43)
var sobre_salir := false
var p
var j
var elegido := 0
var aviso := ""


func abrir(paseo):
	p = paseo
	j = p.j
	size = Vector2(1152, 648)
	position.y = 0 if p.estado in ["pedido", "llevando", "entregado"] else 50
	salir.position.y = 537 - 2 * position.y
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


func _bolsillo(i: int):
	var r: Rect2 = ZONAS[i]
	var x := r.position.x
	var y := r.position.y
	var activo := elegido == i
	var color := ORO if activo else HILO
	var b = p.bolsillos[i]
	var mano = j.objetos.mano
	var guardar: bool = p.chico(mano)
	draw_set_transform(r.position)
	var perfil := PackedVector2Array(
		[Vector2(0, 0), Vector2(279, 0), Vector2(279, 209), Vector2(239, 230), Vector2(40, 230), Vector2(0, 209)]
	)
	draw_colored_polygon(perfil, Color("#243a49") if activo else Color("#192835"))
	for fila in range(3, 209, 4):
		draw_line(Vector2(1, fila), Vector2(278, fila), Color("#00000019"))
	for k in range(1, perfil.size()):
		var a := perfil[k].lerp(Vector2(139, 115), .055)
		var z := perfil[(k + 1) % perfil.size()].lerp(Vector2(139, 115), .055)
		draw_dashed_line(a, z, Color(color, .53), 1, 4)
	draw_rect(Rect2(0, 0, 279, 5), color if activo else Color("#506571"))
	draw_rect(Rect2(17, 16, 29, 28), color)
	draw_set_transform(Vector2.ZERO)
	_texto(str(i + 1), x + 17, y + 30, 29, 16, TINTA, HORIZONTAL_ALIGNMENT_CENTER)
	var nombre := Copy.t("paseo.vacio")
	var accion := ""
	if b:
		_dibujo(b, Vector2(x + 139, y + 76))
		nombre = p.nombre(b)
		accion = Copy.t("bolso.cambiar") if guardar else Copy.t("bolso.sacar")
	elif guardar:
		draw_line(Vector2(x + 127, y + 76), Vector2(x + 151, y + 76), HILO, 2)
		draw_line(Vector2(x + 139, y + 64), Vector2(x + 139, y + 88), HILO, 2)
		accion = Copy.t("bolso.guardar")
	else:
		# Una abertura vacía con la costura a la vista.
		draw_rect(Rect2(x + 93, y + 76, 93, 6), Color("#101920"))
		draw_dashed_line(Vector2(x + 93, y + 71), Vector2(x + 186, y + 71), HILO, 1, 4)
	_texto(nombre, x + 14, y + 151, 251, 22, BLANCO if b else HILO, HORIZONTAL_ALIGNMENT_CENTER, j.hud.letra)
	if p.bloqueo(i) != "":
		accion = ""
	_texto(accion, x + 14, y + 187, 251, 14, color, HORIZONTAL_ALIGNMENT_CENTER)


func _draw():
	if not j:
		return
	_texto(Copy.t("paseo.titulo"), 286, 128, 240, 31, BLANCO)
	var b = j.objetos.mano
	if b and p.chico(b):
		_dibujo(b, Vector2(846, 125), .46)
	_texto(
		Copy.t("bolso.mano", {"objeto": p.nombre(b)}) if b else Copy.t("bolso.libre"),
		526,
		130,
		285 if b and p.chico(b) else 340,
		18,
		HILO,
		HORIZONTAL_ALIGNMENT_RIGHT,
		j.hud.letra
	)
	for i in 2:
		_bolsillo(i)
	var nota := ""
	if p.estado == "pedido":
		nota = Copy.t("paseo.disponible")
	elif p.estado == "llevando":
		nota = Copy.t("paseo.encargo")
	elif p.estado == "entregado":
		nota = Copy.t("paseo.foto")
	if nota != "":
		var r: Rect2 = ZONAS[2]
		draw_rect(r, Color("#eadcbb") if elegido != 2 else ORO)
		draw_rect(Rect2(291, 432, 2, 80), Color("#ad6657"))
		if p.estado == "entregado":
			_texto("[3]", 300, 470, 54, 18, TINTA, HORIZONTAL_ALIGNMENT_CENTER)
		else:
			draw_rect(Rect2(310, 459, 36, 25), Color("#b6863f"))
			draw_polyline(PackedVector2Array([Vector2(310, 459), Vector2(328, 474), Vector2(346, 459)]), TINTA, 1.5)
		var lineas := nota.split("\n")
		for i in lineas.size():
			_texto(
				lineas[i],
				364,
				472 + (i - (lineas.size() - 1) * .5) * 25,
				484,
				17,
				TINTA,
				HORIZONTAL_ALIGNMENT_LEFT,
				j.hud.letra
			)
	var ayuda: String = aviso if aviso != "" else p.bloqueo(elegido)
	if ayuda == "" and not b and not p.bolsillos[0] and not p.bolsillos[1] and elegido != 2:
		ayuda = Copy.t("paseo.usar")
	if ayuda == "":
		ayuda = Copy.t("bolso.atajos")
	var y := salir.get_center().y
	draw_line(Vector2(286, y - 26), Vector2(866, y - 26), Color("#63716f"))
	_texto(ayuda, 286, y, 439, 17, ORO if aviso != "" else BLANCO, HORIZONTAL_ALIGNMENT_LEFT, j.hud.letra)
	_texto(Copy.t("bolso.cerrar"), 728, y, 138, 14, ORO if sobre_salir else HILO, HORIZONTAL_ALIGNMENT_RIGHT)
