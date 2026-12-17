extends Control
## Teléfono de prepago. La bandeja es local y se conserva al perder la red.
const Copy = preload("res://copy.gd")
const LETRA = preload("res://fuentes/Cousine-Bold.ttf")
const TINTA := Color("182923")
const LCD := Color("bad093")
var j
var d
var modo := "menu"
var seleccion := 0
var actual := 0
var aviso := ""
var volver_a := "menu"
var tiempo := 0.
var ultima := ""
var zonas := []
var lineas := []
var tecla := ""


func montar(juego):
	j = juego
	d = j.desvio
	j.hud.panel.add_child(self)
	size = Vector2(1152, 648)
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()


func contactos() -> Array:
	return [Copy.t("movi.mama"), Copy.t("movi.rocio"), Copy.t("movi.hermana"), Copy.t("movi.sergio")]


## Quien firma un mensaje. Los que no están en la agenda los nombra el pasado de Nico (pasado.gd).
func remitente(i: int) -> String:
	var gente := contactos()
	return gente[i] if i < gente.size() or not d.pasado else d.pasado.remitente(i)


func mensajes() -> Array:
	var etapa: int = d.HORAS.keys().find(d.fase)
	var tarde: int = d.HORAS.keys().find("turno")
	var lista := [
		[1, "09:18", Copy.t("movi.taller"), [Copy.t("movi.herramientas"), Copy.t("movi.buscar")]],
		[0, "10:37", Copy.t("mensaje_mama.revista"), [Copy.t("movi.revista"), Copy.t("movi.bici")]]
	]
	if etapa >= tarde:
		lista.append([2, "16:20", Copy.t("movi.hermana_micro"), [Copy.t("movi.ventilador"), Copy.t("movi.micro")]])
	if etapa >= d.HORAS.keys().find("matrimonio"):
		lista.append(
			[
				0,
				"21:35",
				Copy.t("movi.promesa") if d.datos.get("promesa_mama", false) else Copy.t("movi.lluvia"),
				[Copy.t("movi.espero"), Copy.t("movi.quedo")]
			]
		)
	if d.fase == "amanecer":
		lista.append([0, "06:14", Copy.t("movi.amanecer"), [Copy.t("movi.bien")]])
	if d.pasado:
		lista = d.pasado.mensajes(lista)
	return lista


func aviso_pendiente(dt):
	if d.fase != ultima:
		tiempo = 0.
		ultima = d.fase
	tiempo += dt
	if tiempo < 7. or j.hud.tiempo > 0 or d.aviso_pendiente or d.despedida != "":
		return
	var perdida: bool = d.fase == "clio"
	if not perdida and d.fase not in ["manana", "turno", "matrimonio", "amanecer"]:
		return
	var id := "aviso_" + ultima
	var n := mensajes().size() - 1
	if d.datos.has(id) or (not perdida and d.datos.has("leido_" + str(n))):
		return
	d.datos[id] = true
	j.sonido.play_fx("sms", j.nico.cam.global_position)
	j.hud.aviso(
		Copy.t("movi.perdida") if perdida else Copy.t("movi.avisar", {"nombre": remitente(mensajes()[n][0])}), 6.
	)
	d.guardar()


func abrir():
	j.ver("sms", "", "")
	j.hud.volver.hide()
	j.historia.cursor(true)
	actual = mensajes().size() - 1
	show()
	if not d.datos.has("leido_" + str(actual)):
		_cambiar("leer")
	else:
		_cambiar("menu")
	position.y = 45.
	create_tween().tween_property(self, "position:y", 0., .15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func cerrar():
	hide()
	j.hud.volver.show()
	j.historia.cursor(false)


func _cambiar(pagina: String):
	modo = pagina
	seleccion = 0
	lineas.clear()
	tecla = Copy.t("movi.abrir")
	var lista := mensajes()
	var gente := contactos()
	match modo:
		"menu":
			lineas = [Copy.t("movi.inicio"), Copy.t("movi.salida"), Copy.t("movi.agenda"), Copy.t("movi.historial")]
		"inicio", "salida":
			for i in range(lista.size() - 1, -1, -1):
				var m: Array = lista[i]
				if modo == "salida":
					if d.datos.has("envio_" + str(i)):
						lineas.append([remitente(m[0]) + "  " + d.datos["envio_" + str(i)][1], i])
				else:
					lineas.append(
						[("  " if d.datos.has("leido_" + str(i)) else "* ") + remitente(m[0]) + "  " + m[1], i]
					)
			tecla = Copy.t("movi.leer")
		"agenda", "historial":
			if modo == "agenda":
				lineas = gente
			else:
				if d.HORAS.keys().find(d.fase) >= d.HORAS.keys().find("clio"):
					lineas.append([gente[0] + "  22:13", "mama"])
				if d.pasado:
					lineas.append_array(d.pasado.perdidas())
			tecla = Copy.t("movi.llamar")
		"leer":
			d.datos["leido_" + str(actual)] = true
			d.guardar()
			var sin_respuesta: bool = lista[actual][3].is_empty() or d.datos.has("envio_" + str(actual))
			tecla = "" if sin_respuesta else Copy.t("movi.responder")
		"responder":
			lineas = lista[actual][3].duplicate()
			tecla = Copy.t("movi.enviar")
		_:
			tecla = ""
	if lineas.is_empty() and modo != "leer":
		tecla = ""
	queue_redraw()


func _atras():
	match modo:
		"menu":
			j.cerrar()
		"leer":
			_cambiar("inicio")
		"responder":
			_cambiar("leer")
		"aviso":
			_cambiar(volver_a)
		_:
			_cambiar("menu")


func _aceptar():
	if tecla.is_empty():
		_atras()
		return
	match modo:
		"menu":
			_cambiar(["inicio", "salida", "agenda", "historial"][seleccion])
		"inicio":
			actual = lineas[seleccion][1]
			_cambiar("leer")
		"leer":
			_cambiar("responder")
		_:
			volver_a = modo
			if modo == "salida":
				var i: int = lineas[seleccion][1]
				aviso = mensajes()[i][3][int(d.datos["envio_" + str(i)][0])]
			elif d.fase in d.NOCHE:
				aviso = Copy.t("movi.fallo")
				if modo == "responder":
					volver_a = "leer"
			elif modo == "responder":
				d.datos["envio_" + str(actual)] = [seleccion, j.hud.reloj.text]
				if mensajes()[actual][0] == 0:
					d.datos.aviso_mama = true
				volver_a = "salida"
				aviso = Copy.t("movi.enviado")
				j.sonido.cuerpo("clic")
				d.guardar()
			elif modo == "historial" and lineas[seleccion][1] != "mama":
				aviso = d.pasado.devolver(lineas[seleccion][1])
				j.sonido.cuerpo("clic")
			else:
				if modo == "historial":
					seleccion = 0
				aviso = [
					Copy.t("movi.llamar_mama"),
					Copy.t("movi.llamar_rocio"),
					Copy.t("movi.llamar_vero"),
					Copy.t("movi.llamar_sergio")
				][seleccion]
				if seleccion == 0:
					d.datos.llamo_mama = true
					d.guardar()
				j.sonido.cuerpo("clic")
			_cambiar("aviso")


func entrada(e):
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_C, KEY_TAB:
				j.cerrar()
			KEY_LEFT, KEY_BACKSPACE:
				_atras()
			KEY_RIGHT, KEY_E, KEY_ENTER, KEY_SPACE:
				_aceptar()
			KEY_UP, KEY_DOWN:
				_mover(-1 if e.keycode == KEY_UP else 1)
	elif e is InputEventMouseButton and e.pressed:
		var p := get_local_mouse_position()
		match e.button_index:
			MOUSE_BUTTON_RIGHT:
				_atras()
			MOUSE_BUTTON_WHEEL_UP:
				_mover(-1)
			MOUSE_BUTTON_WHEEL_DOWN:
				_mover(1)
			MOUSE_BUTTON_LEFT:
				for zona in zonas:
					if zona[0].has_point(p):
						seleccion = zona[1]
						_aceptar()
						return
				if p.y > 335 and p.y < 445 and absf(p.x - 576) < 140:
					if p.y < 375:
						if p.x < 576:
							_aceptar()
						else:
							_atras()
					elif absf(p.x - 576) < 42:
						_mover(-1 if p.y < 400 else 1)
					elif p.x < 576:
						_aceptar()
					else:
						_atras()
				elif absf(p.x - 576) > 165:
					j.cerrar()


func _mover(salto: int):
	if not lineas.is_empty():
		seleccion = posmod(seleccion + salto, lineas.size())
		queue_redraw()


func _pieza(x, y, w, h, color, radio = 5):
	var caja := StyleBoxFlat.new()
	caja.bg_color = Color(color)
	caja.set_corner_radius_all(radio)
	draw_style_box(caja, Rect2(x, y, w, h))


func _texto(x, y, ancho, s, tam = 16, color = TINTA, alineacion = HORIZONTAL_ALIGNMENT_CENTER):
	draw_string(LETRA, Vector2(x, y), s, alineacion, ancho, tam, color)


func _bloque(y, s, tam = 16):
	draw_multiline_string(
		LETRA,
		Vector2(455, y),
		s,
		HORIZONTAL_ALIGNMENT_LEFT,
		242,
		tam,
		-1,
		TINTA,
		TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	)


func _draw():
	if not visible:
		return
	zonas.clear()
	# Carcasa bicolor, guarda de goma y teclado de membrana.
	_pieza(429, 36, 317, 559, "08090a99", 57)
	_pieza(418, 20, 316, 558, "14171b", 56)
	_pieza(422, 19, 308, 552, "88949a", 53)
	_pieza(425, 24, 302, 540, "343e50", 51)
	_pieza(431, 28, 290, 367, "1a1f29", 43)
	_pieza(535, 39, 82, 9, "0a0d14")
	for i in 15:
		draw_circle(Vector2(541 + 5 * i, 43), 1.2, Color("65707d"))
	_texto(437, 72, 278, "P A M P A     3 1 0", 13, Color("c2c5bb"))
	_pieza(439, 83, 274, 291, "626a6d", 12)
	_pieza(442, 86, 268, 285, "101719", 10)
	_pieza(446, 90, 260, 277, LCD, 7)
	_pieza(448, 92, 256, 4, "9ab47c", 2)
	for i in 4:
		draw_rect(Rect2(457 + 5 * i, 111 - i * 3, 3, 4 + i * 3), Color("899b77") if d.fase in d.NOCHE else TINTA)
	_texto(482, 115, 182, Copy.t("movi.red") if d.fase in d.NOCHE else j.hud.reloj.text, 15)
	draw_rect(Rect2(666, 103, 25, 12), TINTA, false, 2.)
	draw_rect(Rect2(692, 106, 3, 6), TINTA)
	for i in 1 if d.fase in d.NOCHE else 3:
		draw_rect(Rect2(669 + i * 7, 106, 5, 6), TINTA)
	draw_line(Vector2(451, 121), Vector2(701, 121), TINTA)
	if modo == "leer":
		var m: Array = mensajes()[actual]
		_texto(455, 144, 242, remitente(m[0]) + "  " + m[1], 17)
		_bloque(172, m[2], 15)
	elif modo == "aviso":
		_bloque(160, aviso)
	elif lineas.is_empty():
		_texto(454, 228, 244, Copy.t("movi.vacio"))
	else:
		var alto := 99 if modo == "responder" else 41
		for i in lineas.size():
			var y := 126 + i * alto
			var r := Rect2(451, y, 250, alto - 2)
			zonas.append([r, i])
			if i == seleccion:
				draw_rect(r, TINTA)
			var contenido: String = lineas[i][0] if lineas[i] is Array else lineas[i]
			draw_multiline_string(
				LETRA,
				Vector2(459, y + 24),
				contenido,
				HORIZONTAL_ALIGNMENT_LEFT,
				234,
				15 if modo == "responder" else 17,
				-1,
				LCD if i == seleccion else TINTA
			)
	draw_line(Vector2(451, 334), Vector2(701, 334), TINTA)
	_texto(455, 355, 122, tecla, 16)
	_texto(586, 355, 109, Copy.t("movi.cerrar") if modo == "menu" else Copy.t("movi.atras"), 16)
	for x in [447, 625]:
		_pieza(x, 386, 80, 35, "121820", 16)
		_pieza(x, 383, 80, 32, "adb3b4", 15)
		draw_line(Vector2(x + 24, 398), Vector2(x + 56, 398), TINTA, 3)
	draw_circle(Vector2(576, 405), 36, Color("121820"))
	draw_circle(Vector2(576, 403), 32, Color("a4aeb9"))
	for sg in [-1, 1]:
		for i in [-1, 1]:
			draw_line(Vector2(576, 403 + sg * 23), Vector2(576 + i * 9, 403 + sg * 15), TINTA, 3)
	draw_circle(Vector2(576, 403), 10, Color("3e4651"))
	for i in 12:
		var x := 452 + (i % 3) * 86
		var y := 444 + (i / 3) * 28
		_pieza(x, y + 3, 76, 23, "161a22", 10)
		_pieza(x, y, 76, 23, "697583", 10)
		_texto(
			x,
			y + 17,
			76,
			["1  .", "2 ABC", "3 DEF", "4 GHI", "5 JKL", "6 MNO", "7 PQRS", "8 TUV", "9 WXYZ", "*", "0  +", "#"][i],
			13,
			Color("eef3e8")
		)
	_texto(0, 619, 1152, Copy.t("movi.ayuda"), 16, Color("e3e5d9"))
