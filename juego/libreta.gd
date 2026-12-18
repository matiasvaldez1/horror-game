extends Control
## La ronda, los apuntes, el croquis y las conversaciones comparten un solo atril en el panel del HUD.
## Los datos vuelven a leerse al abrir, también al recuperar una partida vieja.
const Copy = preload("res://copy.gd")
const MANO = preload("res://fuentes/Caveat-Variable.ttf")
const PLOMO = preload("res://fuentes/SpecialElite-Regular.ttf")
const IMPRENTA = preload("res://fuentes/BarlowSemiCondensed-Medium.ttf")
const MONO = preload("res://fuentes/Cousine-Bold.ttf")
const Charlas = preload("res://charlas.gd")
const SECCIONES := ["ronda", "diario", "desvio_mapa", "charlas"]
const TINTA := Color("#1b3661")
const LAPIZ := Color("#5c5543")
const SELLO := Color("#953d31")
const HOJA := Color("#f1e7cd")
const RECT := Rect2(168, 65, 816, 510)
const PREV := Rect2(716, 524, 63, 43)
const SIG := Rect2(872, 524, 63, 43)
const SALIR := Rect2(850, 581, 135, 53)
## En Conversaciones, el pie de la hoja elige de quién se leen las charlas.
const QUIEN := Rect2(219, 524, 360, 43)
var j
var solapa := 0
var paginas := []
var pagina := 0
var alto := 32
var tam := 26
var fuente: Font
var cursor := Input.MOUSE_MODE_CAPTURED
var sobre := -1
var abierto := false
## Filtro de Conversaciones: "" son todas.
var quien := ""


func _ready():
	size = Vector2(1152, 648)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()


func mostrar(juego, id: String, contenido: String):
	if not juego.desvio.activo or id not in SECCIONES:
		cerrar()
		return
	if not abierto:
		cursor = Input.mouse_mode
		abierto = true
	j = juego
	solapa = SECCIONES.find(id)
	if solapa != 2 and j.desvio.mapa:
		j.desvio.mapa.cerrar()
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# El panel conserva sus etiquetas de texto para lectores y pruebas de contenido.
	for n in [j.hud.hoja, j.hud.parrafo, j.hud.titulo, j.hud.volver]:
		n.hide()
	sobre = -1
	pagina = 0
	paginas = []
	if solapa == 3:
		_paginar(_charlas())
	elif solapa != 2:
		_paginar(apuntes(j.desvio) if solapa == 1 else _pendientes(contenido))
	show()
	queue_redraw()


func cerrar():
	if not abierto:
		return
	hide()
	abierto = false
	if j.desvio.mapa:
		j.desvio.mapa.cerrar()
	for n in [j.hud.parrafo, j.hud.titulo, j.hud.volver]:
		n.show()
	if DisplayServer.get_name() != "headless" and not j.pausa:
		Input.mouse_mode = cursor


func _pestana(i: int) -> Rect2:
	return Rect2(192 + 188 * i, 22, 181, 43)


func _boton(p: Vector2) -> int:
	for i in SECCIONES.size():
		if _pestana(i).has_point(p):
			return i
	if pagina > 0 and PREV.has_point(p):
		return 10
	if pagina + 1 < paginas.size() and SIG.has_point(p):
		return 11
	if SALIR.has_point(p):
		return 12
	if solapa == 3 and QUIEN.has_point(p):
		return 13
	return -1


func _seccion(i: int):
	if solapa == i:
		return
	match i:
		0:
			j.desvio.ronda()
		1:
			j.desvio.diario()
		2:
			j.desvio.croquis()
		3:
			charlas(j)


## Abre Conversaciones. El texto plano queda en el panel para lectores y pruebas.
func charlas(juego):
	var filas := PackedStringArray()
	for c in Charlas.lista(juego.desvio):
		filas.append(c[0] + "  " + Copy.t("libreta.charla", {"nombre": c[1], "texto": c[2]}))
	juego.ver("charlas", Copy.t("libreta.conversaciones"), "\n\n".join(filas))


## Pasa al siguiente de la lista de gente; después del último, vuelven a ser todas.
func cambiar_quien():
	var gente: Array = Charlas.gente(j.desvio)
	var i := gente.find(quien) + 1
	quien = gente[i] if i < gente.size() else ""
	pagina = 0
	paginas = []
	_paginar(_charlas())
	queue_redraw()


func _charlas() -> Array:
	var entradas := []
	if quien != "" and quien not in Charlas.gente(j.desvio):
		quien = ""
	var lista: Array = Charlas.lista(j.desvio, quien)
	lista.reverse()
	for c in lista:
		entradas.append([c[0], Copy.t("libreta.charla", {"nombre": c[1], "texto": c[2]})])
	if entradas.is_empty():
		entradas.append(["", Copy.t("libreta.sin_charlas")])
	return entradas


func _pasar(delta: int):
	if paginas.size() < 2:
		return
	pagina = clampi(pagina + delta, 0, paginas.size() - 1)
	sobre = -1
	queue_redraw()


func entrada(event: InputEvent) -> bool:
	if not abierto:
		return false
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_LEFT, KEY_RIGHT:
				if not event.echo:
					_seccion(posmod(solapa + (1 if event.keycode == KEY_RIGHT else -1), SECCIONES.size()))
			KEY_UP, KEY_PAGEUP:
				_pasar(-1)
			KEY_DOWN, KEY_PAGEDOWN:
				_pasar(1)
			KEY_E:
				# En Conversaciones la tecla de usar elige de quién leer; en las otras hojas cierra.
				if solapa != 3:
					return false
				if not event.echo:
					cambiar_quien()
			_:
				return false
		return true
	if event is InputEventMouse:
		var boton := _boton(get_global_transform_with_canvas().affine_inverse() * event.position)
		if boton != sobre:
			sobre = boton
			queue_redraw()
		if event is InputEventMouseButton and event.pressed:
			match event.button_index:
				MOUSE_BUTTON_WHEEL_UP:
					_pasar(-1)
				MOUSE_BUTTON_WHEEL_DOWN:
					_pasar(1)
				MOUSE_BUTTON_LEFT:
					match boton:
						0, 1, 2, 3:
							_seccion(boton)
						13:
							cambiar_quien()
						10:
							_pasar(-1)
						11:
							_pasar(1)
						12:
							j.cerrar()
						_:
							if not RECT.has_point(event.position):
								j.cerrar()
		return true
	return false


## De lo más reciente a lo más viejo. La hora es la del tramo, no la hora actual.
## No mostrar conclusiones de otros recorridos ni de objetos no inspeccionados.
static func apuntes(d) -> Array:
	# «Ahora no»: los renglones los arma el director con lo que anotó cada día.
	if not d.j.heredada:
		return d.apuntes()
	var a := [[Copy.t("libreta.margen"), Copy.t("libreta.casa")]]
	var h: Dictionary = d.HORAS
	var x: Dictionary = d.datos
	if d.paso == "sobre" or d.paso == "elvira" or d.fase != "manana":
		a.append([h.manana, Copy.t("libreta.sobre")])
	if d.fase != "manana":
		a.append([h.pueblo, Copy.t("libreta.familia")])
	if x.has("pregunto_chata"):
		a.append([h.pueblo, Copy.t("libreta.fotos_chata") if x.pregunto_chata else Copy.t("libreta.fotos_club")])
	if x.get("cabina", false):
		a.append([h.pueblo, Copy.t("libreta.cabina")])
	if x.get("almorzo", false):
		a.append([h.regreso, Copy.t("libreta.almuerzo")])
	if x.get("promesa_mama", false):
		a.append([h.regreso, Copy.t("libreta.promesa")])
	if x.has("libro"):
		a.append([h.regreso, Copy.t("libreta.libro")])
	if h.keys().find(d.fase) >= h.keys().find("turno"):
		a.append([h.turno, Copy.t("libreta.turno")])
	if d.j.tareas.hecho.trapear:
		a.append([h.turno, Copy.t("libreta.trapo")])
	if x.get("repuesto", false):
		a.append([h.vial, Copy.t("libreta.mariposa")])
	if x.get("verifico", false):
		a.append(["*", Copy.t("libreta.consulta")])
	if x.has("solo"):
		a.append([h.cartel, Copy.t("libreta.solo") if x.solo else Copy.t("libreta.dos")])
	if x.get("anotada", false):
		a.append([h.relevo, Copy.t("libreta.chata")])
	if x.has("familia"):
		a.append([h.familia, Copy.t("libreta.familia_auto")])
	if x.has("matrimonio"):
		a.append([h.matrimonio, Copy.t("libreta.oscar")])
	if x.get("nombre", false):
		a.append([h.clio, Copy.t("libreta.mariana")])
	if x.has("ruben") or d.paso in ["registro", "camara", "volver_parte", "volver_ruben"]:
		a.append([h.ruben, Copy.t("libreta.ruben")])
	if x.get("cinta", false):
		a.append([h.ruben, Copy.t("libreta.cinta") if d.vio_bici() else Copy.t("libreta.cinta_anterior")])
	if d.ruta and d.ruta.corregido:
		a.append(["*", Copy.t("libreta.corregido")])
	if d.ruta and d.ruta.recogido:
		a.append([h.buscar, Copy.t("libreta.delfin")])
	if x.get("patrulla", false):
		a.append(["*", Copy.t("libreta.patrulla")])
	if x.get("testigo", false):
		a.append([h.aviso, Copy.t("libreta.testigo")])
	if d.fase == "amanecer":
		a.append([h.amanecer, Copy.t("libreta.amanecer")])
	# El aviso se puede leer en cualquier visita, incluso pasada la medianoche.
	if x.has("feria_dia"):
		_intercalar(a, x.feria_dia, Copy.t("cruce.aviso_dia"))
	if x.has("feria_noche"):
		_intercalar(
			a, x.feria_noche, Copy.t("cruce.aviso_cambiado") if x.has("feria_dia") else Copy.t("cruce.aviso_chapa")
		)
	if d.pasado:
		for nota in d.pasado.notas():
			if nota[0] == "*":
				a.append(nota)
			else:
				_intercalar(a, nota[0], nota[1])
	if d.ambiente:
		for nota in d.ambiente.espontaneos.notas():
			_intercalar(a, nota[0], nota[1])
	if d.vida:
		for nota in d.vida.rutinas.notas():
			if nota[0] == "*":
				a.append(nota)
			else:
				_intercalar(a, nota[0], nota[1])
	if d.j.afueras and d.j.afueras.laguna:
		for nota in d.j.afueras.laguna.notas():
			_intercalar(a, nota[0], nota[1])
	a.reverse()
	return a


static func _minutos_turno(hora: String) -> int:
	# El turno empieza a las diez y termina a la mañana siguiente.
	return posmod(int(hora.left(2)) - 10, 24) * 60 + int(hora.right(2))


static func _intercalar(notas: Array, hora: String, texto: String):
	var instante := _minutos_turno(hora)
	for i in range(1, notas.size()):
		var marca: String = notas[i][0]
		if marca != "*" and _minutos_turno(marca) > instante:
			notas.insert(i, [hora, texto])
			return
	notas.append([hora, texto])


func _pendientes(contenido: String) -> Array:
	var entradas := []
	for linea in contenido.split("\n", false):
		var marca := ""
		if linea.begins_with("[x]") or linea.begins_with("[ ]"):
			marca = linea.left(3)
			linea = linea.substr(3).strip_edges().replace("  ", "  ·  ")
		entradas.append([marca, linea])
	return entradas


func _paginar(entradas: Array):
	var mano := solapa in [1, 3]
	fuente = MANO if mano else IMPRENTA
	tam = roundi((26 if mano else 20) * clampf(j.hud.escala, .9, 1.35))
	alto = maxi(27, ceili(fuente.get_height(tam)))
	var capacidad := floori(357. / alto)
	var pagina_actual := []
	for par in entradas:
		var lineas := renglones(par[1])
		# Conservar cada nota entera si cabe en una página vacía.
		if not pagina_actual.is_empty() and pagina_actual.size() + lineas.size() > capacidad:
			paginas.append(pagina_actual)
			pagina_actual = []
		for i in lineas.size():
			if pagina_actual.size() == capacidad:
				paginas.append(pagina_actual)
				pagina_actual = []
			pagina_actual.append([par[0] if i == 0 else "", lineas[i]])
	if not pagina_actual.is_empty():
		paginas.append(pagina_actual)


func renglones(texto: String) -> PackedStringArray:
	var ancho := 637. if solapa in [1, 3] else 683.
	var lineas := PackedStringArray()
	var renglon := ""
	for palabra in texto.split(" ", false):
		var candidato := palabra if renglon.is_empty() else renglon + " " + palabra
		if fuente.get_string_size(candidato, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x <= ancho:
			renglon = candidato
			continue
		if not renglon.is_empty():
			lineas.append(renglon)
		renglon = ""
		for c in palabra:
			if fuente.get_string_size(renglon + c, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x > ancho:
				lineas.append(renglon)
				renglon = ""
			renglon += c
	if not renglon.is_empty():
		lineas.append(renglon)
	return lineas


func _centrar(r: Rect2, txt: String, letra: Font, px: int, tinta: Color):
	while px > 12 and letra.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > r.size.x - 10.:
		px -= 1
	var y := r.get_center().y + (letra.get_ascent(px) - letra.get_descent(px)) * .5
	draw_string(letra, Vector2(r.position.x, roundf(y)), txt, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, px, tinta)


func _papel():
	# Contratapa de cartón, hojas desplazadas, guardas de la imprenta.
	for d in [18., 12., 7.]:
		draw_rect(Rect2(RECT.position + Vector2(-d * .2, d * .5), RECT.size + Vector2(d, d * .4)), Color("#0508013a"))
	draw_rect(RECT.grow(4.), Color("#714029"))
	draw_rect(RECT.grow(2.), Color("#ad8860"))
	for i in range(3, 0, -1):
		draw_rect(Rect2(RECT.position + Vector2(i * 1.8, i * 1.6), RECT.size), Color("#baab8c"))
		draw_rect(Rect2(RECT.position + Vector2(i * 1.8, i * 1.6), RECT.size), LAPIZ, false)
	draw_rect(RECT, HOJA)
	var azar := RandomNumberGenerator.new()
	azar.seed = 1162 + pagina
	for i in 930:
		var punto := Vector2(azar.randi_range(169, 980), azar.randi_range(67, 573))
		draw_rect(Rect2(punto, Vector2(azar.randi_range(1, 4), 1)), Color("#67421a14"))
	for i in 18:
		draw_rect(Rect2(RECT.position + Vector2(i, 0), Vector2(1, RECT.size.y)), Color(.22, .14, .07, (18 - i) * .014))
	for y in range(83, 570, 24):
		var agujero := Vector2(190, y)
		draw_circle(agujero, 5.3, Color("#fffae5"))
		draw_circle(agujero, 4.6, Color("#463528"))
		var centro := agujero - Vector2(14, -1)
		draw_set_transform(centro, -.1, Vector2(1, .57))
		draw_arc(Vector2(1, 4), 14., PI * .78, TAU, 19, Color("#30180455"), 5., true)
		draw_arc(Vector2.ZERO, 14., PI * .82, TAU, 19, Color("#423b30"), 4., true)
		draw_arc(Vector2.ZERO, 14., PI * .82, TAU, 19, Color("#c3b594"), 2., true)
		draw_arc(Vector2.ZERO, 13.5, PI * 1.35, PI * 1.7, 9, Color("#fff0c9"), 1.5, true)
		draw_set_transform(Vector2.ZERO)
	draw_line(Vector2(219, 140), Vector2(954, 140), SELLO, 1.4)
	draw_line(Vector2(219, 144), Vector2(954, 144), SELLO, .6)
	var margen := 296. if solapa in [1, 3] else 250.
	draw_line(Vector2(margen, 145), Vector2(margen, 511), Color("#aa383f77"))
	for y in range(151 + alto, 516, alto):
		draw_line(Vector2(219, y), Vector2(956, y), Color("#476f8950"))
	draw_line(Vector2(219, 514), Vector2(954, 514), Color("#67574265"))
	# Marca del mate, con la interrupción que deja el aro del pie.
	draw_set_transform(Vector2(886, 427), .1, Vector2(1., .94))
	for i in 9:
		draw_arc(
			Vector2.ZERO, 54. + i * .9, .67 + azar.randf() * .2, 5.7 - azar.randf(), 66, Color("#8e551711"), 1.2, true
		)
	for i in 16:
		draw_circle(
			Vector2.from_angle(azar.randf_range(2., 3.6)) * azar.randf_range(57., 74.),
			azar.randf_range(.5, 2.5),
			Color("#8654141e")
		)
	draw_set_transform(Vector2.ZERO)
	var esquina := Vector2(984, 575)
	draw_colored_polygon(
		PackedVector2Array([esquina, esquina - Vector2(0, 29), esquina - Vector2(31, 0)]), Color("#a58d6d")
	)
	draw_colored_polygon(
		PackedVector2Array([esquina - Vector2(26, 26), esquina - Vector2(0, 29), esquina - Vector2(31, 0)]),
		Color("#d8c6a5")
	)


func _surtidor():
	# Garabato al pie de las hojas que tienen espacio libre.
	draw_set_transform(Vector2(741, 446), -.095)
	var tinta := Color("#244479cc")
	for linea in [
		[Vector2(-67, 28), Vector2(54, 29)],
		[Vector2(-47, 32), Vector2(19, 32)],
		[Vector2(-24, 24), Vector2(-25, -29), Vector2(-19, -37), Vector2(7, -36), Vector2(11, -29), Vector2(13, 25)],
		[Vector2(-20, -27), Vector2(6, -27), Vector2(7, -13), Vector2(-20, -14), Vector2(-20, -26)],
		[Vector2(-32, 27), Vector2(-31, 22), Vector2(18, 22), Vector2(19, 28)],
		[Vector2(12, 8), Vector2(17, 16), Vector2(23, 17), Vector2(27, 12), Vector2(26, -19), Vector2(18, -28)],
		[Vector2(25, -13), Vector2(21, -15), Vector2(20, -22), Vector2(22, -24)]
	]:
		draw_polyline(PackedVector2Array(linea), tinta, 1.6, true)
	draw_arc(Vector2(-6, 5), 9, 0., TAU, 18, tinta, 1.4, true)
	draw_line(Vector2(-11, 6), Vector2(3, 6), tinta, 1.5, true)
	draw_set_transform(Vector2.ZERO)


func _contenido():
	var personal := solapa in [1, 3]
	var h: String = j.hud.reloj.text
	var hoy: String = j.desvio.fecha() if not j.heredada else "14/11/06"
	if j.heredada and (j.desvio.fase in j.desvio.NOCHE or j.desvio.fase == "amanecer"):
		hoy = "15/11/06"
	var titulo := Copy.t("libreta.apunte") if solapa == 1 else Copy.t("libreta.pendientes")
	if solapa == 3:
		titulo = Copy.t("libreta.conversaciones")
	draw_set_transform(Vector2(222, 120), -.034)
	draw_string(MANO, Vector2.ZERO, titulo, HORIZONTAL_ALIGNMENT_LEFT, 396, 40, TINTA)
	draw_set_transform(Vector2.ZERO)
	_centrar(Rect2(645, 87, 223, 40), Copy.t("libreta.turno_fecha", {"fecha": hoy}), PLOMO, 16, LAPIZ)
	draw_rect(Rect2(866, 89, 88, 34), Color("#93331cbe"), false, 1.5)
	_centrar(Rect2(866, 89, 88, 34), h, MONO, 19, SELLO)
	if solapa == 3:
		_quien()
	if paginas.is_empty():
		return
	var filas: Array = paginas[pagina]
	for i in filas.size():
		var y := 151. + i * alto
		var marca: String = filas[i][0]
		if marca in ["[ ]", "[x]"]:
			var m := Vector2(225, y + alto * .5 - 7.)
			draw_rect(Rect2(m, Vector2(14, 14)), LAPIZ, false, 1.4)
			if marca == "[x]":
				draw_polyline(
					PackedVector2Array([m + Vector2(1, 6), m + Vector2(6, 12), m + Vector2(19, -4)]), TINTA, 2.7, true
				)
		elif marca:
			_centrar(Rect2(216, y, 78, alto), marca, MONO, 15, SELLO)
		var x := 311. if personal else 266.
		var base := y + alto - fuente.get_descent(tam) - 1.
		var color := TINTA if personal or marca or i == 0 else LAPIZ
		draw_string(fuente, Vector2(x, base), filas[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, tam, color)
		if marca == "[x]":
			var largo := fuente.get_string_size(filas[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
			draw_line(Vector2(x, base - 6), Vector2(x + largo, base - 9), TINTA, 1.3, true)
	if filas.size() * alto < 239:
		_surtidor()
	_centrar(Rect2(780, 524, 91, 43), "%d / %d" % [pagina + 1, paginas.size()], MONO, 16, LAPIZ)
	if paginas.size() > 1 and solapa != 3:
		draw_string(IMPRENTA, Vector2(221, 551), Copy.t("libreta.paginar"), HORIZONTAL_ALIGNMENT_LEFT, 457, 18, LAPIZ)
		for i in 2:
			var r: Rect2 = [PREV, SIG][i]
			var puede := pagina > 0 if i == 0 else pagina + 1 < paginas.size()
			if sobre == i + 10:
				draw_rect(r, Color("#c7ad7540"))
			var c := r.get_center()
			var d := -11 if i == 0 else 11
			draw_line(c - Vector2(d, 0), c + Vector2(d, 0), TINTA if puede else Color("#c4b999"), 2., true)
			draw_polyline(
				PackedVector2Array([c + Vector2(0, -7), c + Vector2(d, 0), c + Vector2(0, 7)]),
				TINTA if puede else Color("#c4b999"),
				2.,
				true
			)


## Al pie de Conversaciones: de quién se están leyendo las charlas. Se cambia con un clic.
func _quien():
	var nombre := quien if quien != "" else Copy.t("libreta.quien_todos")
	var texto: String = j.hud.tecla("usar") + Copy.t("libreta.quien", {"nombre": nombre})
	if sobre == 13:
		draw_rect(QUIEN, Color("#c7ad7540"))
	draw_string(IMPRENTA, Vector2(QUIEN.position.x + 2, 551), texto, HORIZONTAL_ALIGNMENT_LEFT, QUIEN.size.x, 18, TINTA)
	var largo := IMPRENTA.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	draw_line(Vector2(QUIEN.position.x + 2, 556), Vector2(QUIEN.position.x + 2 + largo, 556), LAPIZ, 1.)


func _draw():
	var nombres := [
		Copy.t("libreta.pendientes"),
		Copy.t("libreta.personal"),
		Copy.t("libreta.mapa"),
		Copy.t("libreta.conversaciones")
	]
	for i in SECCIONES.size():
		var r := _pestana(i)
		var fondo: Color = [Color("#c2a97d"), Color("#ced1a9"), Color("#9eb8af"), Color("#c9b9a3")][i]
		if solapa == i:
			fondo = HOJA
		elif sobre == i:
			fondo = fondo.lightened(.25)
		else:
			r.position.y += 5
			r.size.y -= 5
		draw_rect(r, fondo)
		_centrar(r, nombres[i], IMPRENTA, 22, TINTA if i == solapa else Color("#353222"))
		if i == solapa:
			draw_line(r.position + Vector2(27, 36), r.position + Vector2(r.size.x - 25, 34), SELLO, 2., true)
	if solapa != 2:
		_papel()
		_contenido()
	_centrar(Rect2(156, 581, 163, 53), Copy.t("libreta.cambiar"), IMPRENTA, 18, HOJA)
	_centrar(SALIR, Copy.t("libreta.cerrar"), IMPRENTA, 18, Color.WHITE if sobre == 12 else HOJA)
	if sobre == 12:
		draw_line(Vector2(871, 621), Vector2(965, 621), HOJA)
