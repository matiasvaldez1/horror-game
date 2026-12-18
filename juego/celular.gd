extends Control
## El Nokio de prepago de Nico. La bandeja es local y se conserva al perder la red.
## Pantalla monocroma: mensajes, agenda, perdidas, linterna, tono y la viborita. La señal depende
## de dónde está Nico (de día ya se aprende que en la cantera no agarra) y de noche no hay.
const Copy = preload("res://copy.gd")
const LETRA = preload("res://fuentes/Cousine-Bold.ttf")
const TINTA := Color("182923")
const LCD := Color("bad093")
const APAGADO := Color("899b77")
## La antena de la compañía está para el lado del pueblo. Más lejos, menos rayitas.
const ANTENA := Vector3(75, 0, 80)
const POR_RAYA := 45.0
## Pasando la tranquera la cantera es un pozo: ni una rayita, ni de día.
const POZO_X := 112.0
const CANTERA_X := 95.0
const TONOS := ["nokio_tono", "nokio_tono2", "nokio_vibra"]
## Pantalla de la viborita: celdas de 10 px dentro del LCD.
const GRILLA := Vector2(452, 128)
const COLUMNAS := 25
const FILAS := 20
const CELDA := 10
const LISTA_Y := 126
const LISTA_ALTO := 208
var j
var d
var modo := "menu"
var seleccion := 0
var primera := 0
var actual := 0
var aviso := ""
var volver_a := "menu"
var tiempo := 0.
var ultima := ""
var zonas := []
var lineas := []
var tecla := ""
var luz: SpotLight3D
var _parpadeo := 0.
# Viborita
var vibora: Array[Vector2i] = []
var rumbo := Vector2i.RIGHT
var _proximo := Vector2i.RIGHT
var comida := Vector2i.ZERO
var puntos := 0
var perdio := false
var _paso := 0.
var _azar := RandomNumberGenerator.new()


func montar(juego):
	j = juego
	d = j.desvio
	j.hud.panel.add_child(self)
	size = Vector2(1152, 648)
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()
	# Linterna chica: luz blanca fría, corta y sin sombra, pegada a la cámara.
	luz = SpotLight3D.new()
	luz.name = "linterna_nokio"
	luz.position = Vector3(.14, -.12, 0)
	luz.rotation.x = .05
	luz.spot_range = 8.0
	luz.spot_angle = 22.0
	luz.spot_attenuation = 1.3
	luz.light_color = Color("#eef3ff")
	luz.light_energy = 1.7
	luz.light_specular = .1
	luz.visible = false
	j.nico.cam.add_child(luz)


func contactos() -> Array:
	# «Ahora no»: la agenda nueva la trae el paquete del Nokio. Hasta entonces, sólo la madre y Sergio.
	if not j.heredada:
		return [Copy.t("movi.mama"), Copy.t("movi.sergio")]
	return [Copy.t("movi.mama"), Copy.t("movi.rocio"), Copy.t("movi.hermana"), Copy.t("movi.sergio")]


## Quien firma un mensaje. Los que no están en la agenda los nombra el pasado de Nico (pasado.gd).
func remitente(i: int) -> String:
	var gente := contactos()
	return gente[i] if i < gente.size() or not j.heredada or not d.pasado else d.pasado.remitente(i)


func mensajes() -> Array:
	# «Ahora no»: la bandeja con ids estables la trae el paquete del Nokio. Hasta entonces, vacía.
	if not j.heredada:
		return []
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


## Rayitas de señal, de 0 a 4. De noche la antena de la ruta no llega a la estación ni a la cantera.
func senal() -> int:
	# «Ahora no»: la estación tiene dos rayitas a toda hora (la señal por lugar es del paquete del Nokio).
	if d and not j.heredada:
		return 2
	if not d or d.fase in d.NOCHE:
		return 0
	var p: Vector3 = j.nico.global_position
	if p.x > POZO_X:
		return 0
	var rayas := 4 - int(Vector2(p.x - ANTENA.x, p.z - ANTENA.z).length() / POR_RAYA)
	if p.x > CANTERA_X:
		rayas -= 2
	return clampi(rayas, 0, 4)


## Carga de 0 a 1. Amaneció al 96 % y baja con las horas; la linterna y la viborita la gastan más.
## Nunca se apaga: a las seis de la mañana todavía tiene que entrar el aviso de la compañía.
func bateria() -> float:
	# El Desvío arranca a las 10:37; en «Ahora no» cada día empieza a las 18:00 con la carga llena.
	var desde := posmod(int(d.h.minutos) - (637 if j.heredada else 1080), 1440)
	return clampf(.96 - desde / 1440. * .9 - float(d.datos.get("nokio_gasto", 0.)) * .0006, .05, 1.)


## Lo que suena al entrar una llamada, según el tono elegido. pasado.gd lo pide en cada toque.
func timbre():
	j.sonido.cuerpo(TONOS[clampi(int(d.datos.get("nokio_tono", 0)), 0, TONOS.size() - 1)])
	j.hud.rotular("celular")


## La linterna del Nokio está alumbrando en este momento.
func foco_prendido() -> bool:
	return luz.visible


func linterna() -> bool:
	return d.activo and d.datos.get("nokio_luz", false)


func _process(dt: float):
	if not d:
		return
	var prendida: bool = linterna() and not j.pausa
	if luz.visible != prendida:
		luz.visible = prendida
	if prendida:
		d.datos.nokio_gasto = float(d.datos.get("nokio_gasto", 0.)) + dt
	if not visible or j.pausa:
		return
	_parpadeo += dt
	if modo == "viborita":
		d.datos.nokio_gasto = float(d.datos.get("nokio_gasto", 0.)) + dt * .3
		_vibora(dt)
	elif bateria() < .25 and int(_parpadeo * 2.) != int((_parpadeo - dt) * 2.):
		queue_redraw()


func aviso_pendiente(dt):
	# Los avisos de mensaje por tramo son de El Desvío.
	if not j.heredada:
		return
	if d.fase != ultima:
		tiempo = 0.
		ultima = d.fase
	tiempo += dt
	# La primera vez que se queda sin señal de día, Nico se da cuenta. De noche ya lo sabe.
	if senal() == 0 and d.fase not in d.NOCHE and not d.datos.has("nokio_sin_senal") and j.hud.tiempo <= 0:
		d.datos.nokio_sin_senal = true
		j.hud.aviso(Copy.t("movi.sin_senal_dia"), 6.)
		return
	if tiempo < 7. or j.hud.tiempo > 0 or d.aviso_pendiente or d.despedida != "" or senal() == 0:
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
	if actual >= 0 and not d.datos.has("leido_" + str(actual)):
		_cambiar("leer")
	else:
		_cambiar("menu")
	position.y = 45.
	create_tween().tween_property(self, "position:y", 0., .15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func cerrar():
	if modo == "viborita":
		_cambiar("menu")
	hide()
	j.hud.volver.show()
	j.historia.cursor(false)


func _menu() -> Array:
	return [
		[Copy.t("movi.inicio"), "inicio"],
		[Copy.t("movi.salida"), "salida"],
		[Copy.t("movi.agenda"), "agenda"],
		[Copy.t("movi.historial"), "historial"],
		[Copy.t("movi.linterna_apagar") if linterna() else Copy.t("movi.linterna_prender"), "linterna"],
		[Copy.t("movi.tono"), "tono"],
		[Copy.t("movi.viborita"), "viborita"],
	]


func _cambiar(pagina: String):
	modo = pagina
	seleccion = 0
	primera = 0
	lineas.clear()
	tecla = Copy.t("movi.abrir")
	var lista := mensajes()
	var gente := contactos()
	match modo:
		"menu":
			lineas = _menu()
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
				if j.heredada and d.HORAS.keys().find(d.fase) >= d.HORAS.keys().find("clio"):
					lineas.append([gente[0] + "  22:13", "mama"])
				if j.heredada and d.pasado:
					lineas.append_array(d.pasado.perdidas())
			tecla = Copy.t("movi.llamar")
		"tono":
			var elegido := int(d.datos.get("nokio_tono", 0))
			var nombres := [Copy.t("movi.tono_clasico"), Copy.t("movi.tono_campanita"), Copy.t("movi.tono_vibrar")]
			for i in nombres.size():
				lineas.append([("* " if i == elegido else "  ") + nombres[i], i])
			seleccion = elegido
			tecla = Copy.t("movi.elegir")
		"viborita":
			_empezar_vibora()
			tecla = ""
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
	if lineas.is_empty() and modo not in ["leer", "viborita"]:
		tecla = ""
	_seguir_seleccion()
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
	if modo == "viborita":
		if perdio:
			_empezar_vibora()
		return
	if tecla.is_empty():
		_atras()
		return
	match modo:
		"menu":
			var id: String = lineas[seleccion][1]
			if id == "linterna":
				d.datos.nokio_luz = not linterna()
				j.sonido.cuerpo("clic")
				lineas = _menu()
				queue_redraw()
				return
			_cambiar(id)
		"inicio":
			actual = lineas[seleccion][1]
			_cambiar("leer")
		"leer":
			_cambiar("responder")
		"tono":
			d.datos.nokio_tono = lineas[seleccion][1]
			var cual := seleccion
			_cambiar("tono")
			seleccion = cual
			timbre()
		_:
			volver_a = modo
			if modo == "salida":
				var i: int = lineas[seleccion][1]
				aviso = mensajes()[i][3][int(d.datos["envio_" + str(i)][0])]
			elif senal() == 0:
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
		if modo == "viborita" and _girar(e.keycode):
			return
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
						if modo == "viborita":
							_girar(KEY_UP if p.y < 400 else KEY_DOWN)
						else:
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
		j.sonido.cuerpo("nokio_tecla")
		_seguir_seleccion()
		queue_redraw()


func _alto() -> int:
	return 99 if modo == "responder" else 41


## La lista se corre para que lo elegido quede siempre en la pantalla.
func _seguir_seleccion():
	var entran := maxi(1, LISTA_ALTO / _alto())
	if seleccion < primera:
		primera = seleccion
	elif seleccion >= primera + entran:
		primera = seleccion - entran + 1


# --- Viborita -----------------------------------------------------------------------------------


func _empezar_vibora():
	_azar.randomize()
	vibora = [Vector2i(7, 10), Vector2i(6, 10), Vector2i(5, 10), Vector2i(4, 10)]
	rumbo = Vector2i.RIGHT
	_proximo = rumbo
	puntos = 0
	perdio = false
	_paso = 0.
	_nueva_comida()


func _nueva_comida():
	var libres := []
	for x in COLUMNAS:
		for y in FILAS:
			if Vector2i(x, y) not in vibora:
				libres.append(Vector2i(x, y))
	comida = libres[_azar.randi_range(0, libres.size() - 1)] if not libres.is_empty() else Vector2i(-1, -1)


## Flechas, o 2 4 6 8 del teclado como en el teléfono. No se puede dar media vuelta sobre sí misma.
func _girar(k: Key) -> bool:
	var hacia := Vector2i.ZERO
	match k:
		KEY_UP, KEY_2, KEY_KP_8:
			hacia = Vector2i.UP
		KEY_DOWN, KEY_8, KEY_KP_2:
			hacia = Vector2i.DOWN
		KEY_LEFT, KEY_4, KEY_KP_4:
			hacia = Vector2i.LEFT
		KEY_RIGHT, KEY_6, KEY_KP_6:
			hacia = Vector2i.RIGHT
		_:
			return false
	if not perdio and hacia != -rumbo:
		_proximo = hacia
	return true


## Un paso cada tanto; más rápido a medida que come.
func _vibora(dt: float):
	if perdio:
		return
	_paso += dt
	var cadencia := maxf(.075, .17 - puntos * .004)
	if _paso < cadencia:
		return
	_paso = 0.
	avanzar_vibora()


func avanzar_vibora():
	rumbo = _proximo
	var cabeza: Vector2i = vibora[0] + rumbo
	var afuera := cabeza.x < 0 or cabeza.y < 0 or cabeza.x >= COLUMNAS or cabeza.y >= FILAS
	if afuera or cabeza in vibora.slice(0, vibora.size() - 1):
		perdio = true
		if puntos > int(d.datos.get("viborita_record", 0)):
			d.datos.viborita_record = puntos
			d.guardar()
		j.sonido.cuerpo("nokio_choque")
		queue_redraw()
		return
	vibora.push_front(cabeza)
	if cabeza == comida:
		puntos += 1
		j.sonido.cuerpo("nokio_come")
		_nueva_comida()
	else:
		vibora.pop_back()
	queue_redraw()


# --- Dibujo -------------------------------------------------------------------------------------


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


func _estado():
	var rayas := senal()
	for i in 4:
		draw_rect(Rect2(457 + 5 * i, 111 - i * 3, 3, 4 + i * 3), TINTA if i < rayas else APAGADO)
	var carga := bateria()
	var baja := carga < .25
	var arriba: String = Copy.t("movi.red") if rayas == 0 else j.hud.reloj.text
	if modo == "viborita":
		arriba = Copy.t("movi.viborita_marcador", {"puntos": puntos, "record": d.datos.get("viborita_record", 0)})
	elif baja and int(_parpadeo * 2.) % 2 == 1:
		arriba = Copy.t("movi.bateria_baja")
	_texto(482, 115, 182, arriba, 15)
	draw_rect(Rect2(666, 103, 25, 12), TINTA, false, 2.)
	draw_rect(Rect2(692, 106, 3, 6), TINTA)
	if not baja or int(_parpadeo * 2.) % 2 == 0:
		for i in ceili(carga * 4.):
			draw_rect(Rect2(668.5 + i * 5.5, 106, 4, 6), TINTA)
	draw_line(Vector2(451, 121), Vector2(701, 121), TINTA)


func _pantalla_vibora():
	var marco := Rect2(GRILLA - Vector2(2, 2), Vector2(COLUMNAS, FILAS) * CELDA + Vector2(4, 4))
	draw_rect(marco, TINTA, false, 1.)
	for parte in vibora:
		draw_rect(Rect2(GRILLA + Vector2(parte) * CELDA + Vector2(1, 1), Vector2(CELDA - 2, CELDA - 2)), TINTA)
	if comida.x >= 0:
		var c := GRILLA + Vector2(comida) * CELDA + Vector2(CELDA, CELDA) * .5
		draw_rect(Rect2(c - Vector2(2, 4), Vector2(4, 2)), TINTA)
		draw_rect(Rect2(c - Vector2(4, 2), Vector2(2, 4)), TINTA)
		draw_rect(Rect2(c + Vector2(2, -2), Vector2(2, 4)), TINTA)
		draw_rect(Rect2(c + Vector2(-2, 2), Vector2(4, 2)), TINTA)
	if perdio:
		draw_rect(Rect2(470, 196, 212, 66), LCD)
		draw_rect(Rect2(470, 196, 212, 66), TINTA, false, 2.)
		_texto(470, 222, 212, Copy.t("movi.viborita_fin"), 17)
		_texto(470, 248, 212, Copy.t("movi.viborita_puntos", {"puntos": puntos}), 15)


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
	_texto(437, 72, 278, Copy.t("movi.marca"), 13, Color("c2c5bb"))
	_pieza(439, 83, 274, 291, "626a6d", 12)
	_pieza(442, 86, 268, 285, "101719", 10)
	_pieza(446, 90, 260, 277, LCD, 7)
	_pieza(448, 92, 256, 4, "9ab47c", 2)
	_estado()
	if modo == "viborita":
		_pantalla_vibora()
	elif modo == "leer":
		var m: Array = mensajes()[actual]
		_texto(455, 144, 242, remitente(m[0]) + "  " + m[1], 17)
		_bloque(172, m[2], 15)
	elif modo == "aviso":
		_bloque(160, aviso)
	elif lineas.is_empty():
		_texto(454, 228, 244, Copy.t("movi.vacio"))
	else:
		var alto := _alto()
		var entran := maxi(1, LISTA_ALTO / alto)
		for i in range(primera, mini(lineas.size(), primera + entran)):
			var y := LISTA_Y + (i - primera) * alto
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
				228,
				15 if modo == "responder" else 17,
				-1,
				LCD if i == seleccion else TINTA
			)
		# Barra de desplazamiento fina, como en la pantalla de un teléfono, sólo si no entra todo.
		if lineas.size() > entran:
			var largo := LISTA_ALTO * float(entran) / lineas.size()
			var desde := LISTA_Y + (LISTA_ALTO - largo) * float(primera) / (lineas.size() - entran)
			draw_line(Vector2(699, LISTA_Y), Vector2(699, LISTA_Y + LISTA_ALTO), APAGADO, 1.)
			draw_rect(Rect2(697, desde, 4, largo), TINTA)
	draw_line(Vector2(451, 334), Vector2(701, 334), TINTA)
	var izquierda := tecla
	if modo == "viborita":
		izquierda = Copy.t("movi.viborita_otra") if perdio else ""
	_texto(455, 355, 122, izquierda, 16)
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
	_texto(
		0, 619, 1152, Copy.t("movi.ayuda_viborita") if modo == "viborita" else Copy.t("movi.ayuda"), 16, Color("e3e5d9")
	)
