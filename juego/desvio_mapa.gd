extends Control
## Croquis rutero doblado en tres. La huella se anota a birome recién al conocerla.
## Abrir sobre j.hud.panel con j.ver("desvio_mapa", "", "").
const Copy = preload("res://copy.gd")
const Vecinos = preload("res://vecinos.gd")
const TITULAR = preload("res://fuentes/Oswald-Variable.ttf")
const LETRA = preload("res://fuentes/BarlowSemiCondensed-Medium.ttf")
const BIROME = preload("res://fuentes/Caveat-Variable.ttf")
const MONO = preload("res://fuentes/Cousine-Bold.ttf")
const PAPEL := Color("#ebe3c8")
const TINTA := Color("#193c43")
const AZUL := Color("#193a79")
const ROJO := Color("#b92a17")
const CAMINO := Color("#fff9e2")
const BORDE := Color("#7a725a")
const MEDIDA := Vector2(816, 512)
var con_ramal := false
var con_casilla := false
var con_atajo := false
var almuerzo := false
var aqui := Vector2.ZERO
var rumbo := Vector2.UP


func abrir(juego, con_huella: bool):
	size = MEDIDA
	position = Vector2(168, 66) if juego.desvio.activo else Vector2(168, 32)
	pivot_offset = MEDIDA / 2
	rotation = -.012
	mouse_filter = MOUSE_FILTER_IGNORE
	con_ramal = con_huella
	con_casilla = juego.desvio.fase in ["llamada", "buscar", "aviso", "amenaza", "decision", "salida", "amanecer"]
	con_atajo = juego.desvio.datos.get("evidencia", false)
	almuerzo = (
		juego.desvio.fase == "regreso" and juego.desvio.paso == "libro" and not juego.desvio.datos.get("almorzo", false)
	)
	var nico = juego.nico
	var frente: Vector3 = -nico.cam.global_basis.z
	frente.y = 0
	if frente.length_squared() < .0001:
		frente = -nico.global_basis.z
	aqui = punto(nico.global_position)
	rumbo = (punto(nico.global_position + frente.normalized()) - aqui).normalized()
	show()
	queue_redraw()


func cerrar():
	hide()


## Misma proyección para cada esquina, cada rótulo y la posición del jugador.
## Se comprime el campo al norte de la ruta para que entre la calle entera.
static func punto(p: Vector3) -> Vector2:
	var y := 104. + (p.z + 23.) * (1.37 if p.z < -23. else 2.36)
	return Vector2(321. + p.x * 3.12, y)


func _texto(pos: Vector2, txt: String, px: int, ancho: float, fuente: Font = LETRA, tinta := TINTA, angulo := 0.):
	while px > 12 and fuente.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > ancho:
		px -= 1
	draw_set_transform(pos, angulo)
	draw_string(fuente, Vector2.ZERO, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, px, tinta)
	draw_set_transform(Vector2.ZERO)


func _papel():
	for i in 5:
		draw_rect(Rect2(4, 8, 816, 512).grow(i * 2), Color("#03070723"))
	draw_rect(Rect2(Vector2.ZERO, MEDIDA), PAPEL)
	# Potreros en dos tintas, con rayado de imprenta y montes de eucaliptos.
	var azar := RandomNumberGenerator.new()
	azar.seed = 412
	for r in [
		Rect2(14, 14, 216, 64),
		Rect2(248, 14, 278, 64),
		Rect2(26, 229, 156, 72),
		Rect2(218, 201, 140, 74),
		Rect2(568, 126, 230, 56),
		Rect2(700, 277, 98, 216),
		Rect2(261, 355, 114, 139)
	]:
		draw_rect(r, Color("#8192573c"))
		for k in range(0, int(r.size.x + r.size.y), 9):
			var x: float = r.position.x + k
			draw_line(
				Vector2(minf(x, r.end.x), r.position.y + maxf(0., x - r.end.x)),
				Vector2(maxf(x - r.size.y, r.position.x), minf(r.end.y, r.position.y + k)),
				Color("#81925752"),
				1.
			)
	for i in 130:
		var c: Vector2 = [
			Vector2(164, 51),
			Vector2(76, 267),
			Vector2(299, 234),
			Vector2(740, 155),
			Vector2(748, 333),
			Vector2(315, 441)
		][i % 6]
		var centro := c + Vector2(azar.randf_range(-39, 39), azar.randf_range(-18, 18))
		draw_circle(centro, azar.randf_range(2., 6.), Color("#516c465c"))
	for x in range(28, 815, 48):
		draw_line(Vector2(x, 12), Vector2(x, 500), Color("#1b656818"))
	for y in range(22, 505, 48):
		draw_line(Vector2(12, y), Vector2(804, y), Color("#1b656818"))
	# Pliegues y grano de papel, sin animar. Sólo se dibuja una vez al abrir.
	for x in [272, 544]:
		for i in 10:
			draw_rect(Rect2(x - i, 0, 1, MEDIDA.y), Color(.24, .14, .04, (10 - i) * .012))
			draw_rect(Rect2(x + i, 0, 1, MEDIDA.y), Color(1., 1., .96, (10 - i) * .028))
	for i in 1200:
		draw_rect(Rect2(azar.randi_range(1, 813), azar.randi_range(1, 510), 2, 1), Color("#48300d12"))
	draw_rect(Rect2(11, 11, 794, 490), Color("#466258"), false, 1.2)


func _calles():
	var calles := [
		[Vector3(50, 0, -23), Vector3(50, 0, 133), 15.],
		[Vector3(22, 0, 55), Vector3(118, 0, 55), 9.],
		[Vector3(22, 0, 100), Vector3(118, 0, 100), 9.],
		[Vector3(95, 0, 55), Vector3(95, 0, 125), 9.]
	]
	for color in [BORDE, CAMINO]:
		for calle in calles:
			draw_line(punto(calle[0]), punto(calle[1]), color, calle[2] + (2.8 if color == BORDE else 0.), true)
	var plaza := Rect2(493, 303, 71, 42)
	draw_rect(plaza, Color("#99ae76"))
	draw_line(Vector2(528, 303), Vector2(528, 345), CAMINO, 3.)
	draw_line(Vector2(493, 324), Vector2(564, 324), CAMINO, 3.)
	for sitio in [
		Vector3(42, 0, 75),
		Vector3(42, 0, 89),
		Vector3(88, 0, 90),
		Vector3(60, 0, 107),
		Vector3(70, 0, 47),
		Vector3(102, 0, 72),
		Vector3(78, 0, 108)
	]:
		draw_rect(Rect2(punto(sitio) - Vector2(8, 6), Vector2(16, 12)), Color("#967964ad"))
	# El acceso a la estación es el propio playón, abierto a la banquina.
	draw_rect(Rect2(270, 106, 102, 73), Color("#cec4a7"))
	draw_rect(Rect2(289, 129, 64, 12), Color("#867b66"))
	draw_rect(Rect2(299, 152, 44, 22), TINTA)
	draw_rect(Rect2(12, 94, 792, 20), BORDE)
	draw_rect(Rect2(12, 96, 792, 16), Color("#d58b36"))
	draw_dashed_line(Vector2(13, 104), Vector2(802, 104), CAMINO, 2., 10.)
	# Escudo de la ruta.
	var escudo := PackedVector2Array(
		[
			Vector2(0, -16),
			Vector2(22, -21),
			Vector2(20, 6),
			Vector2(0, 21),
			Vector2(-20, 6),
			Vector2(-22, -21),
			Vector2(0, -16)
		]
	)
	draw_set_transform(Vector2(70, 104))
	draw_colored_polygon(escudo, CAMINO)
	draw_polyline(escudo, TINTA, 2.6, true)
	draw_set_transform(Vector2.ZERO)
	_texto(Vector2(63, 113), "3", 29, 16, TITULAR)
	_texto(Vector2(111, 89), Copy.t("mapa.ruta"), 18, 146, LETRA)
	_texto(Vector2(471, 86), Copy.t("mapa.acceso"), 26, 120, BIROME, AZUL, -.045)
	_texto(Vector2(126, 160), Copy.t("mapa.estacion"), 24, 138, LETRA)
	_texto(Vector2(157, 183), Copy.t("mapa.km"), 16, 100, MONO)
	draw_line(Vector2(264, 154), Vector2(295, 164), TINTA, 1.5, true)
	# Rosa norte.
	draw_colored_polygon(
		PackedVector2Array([Vector2(756, 39), Vector2(768, 78), Vector2(756, 69), Vector2(744, 78)]), TINTA
	)
	draw_line(Vector2(756, 47), Vector2(756, 67), PAPEL, 1.5)
	_texto(Vector2(750, 34), "N", 18, 16, MONO)


func _anotar():
	var cruce := punto(Vector3(50, 0, 33))
	if con_ramal:
		if con_casilla:
			var casa := punto(Vector3(96, 0, 26))
			if con_atajo:
				draw_dashed_line(casa, punto(Vector3(56, 0, 14)), AZUL, 1.6, 6.)
			draw_rect(Rect2(casa - Vector2(5, 5), Vector2(10, 10)), AZUL)
			_texto(casa + Vector2(-46, -11), Copy.t("mapa.casilla"), 22, 76, BIROME, AZUL, -.05)
		var porton := punto(Vector3(118, 0, 33))
		draw_dashed_line(cruce, porton, AZUL, 2.6, 9.)
		_texto(cruce + Vector2(65, -8), Copy.t("mapa.huella"), 24, 85, BIROME, AZUL, -.03)
		_texto(porton + Vector2(-34, -15), Copy.t("mapa.tranquera"), 25, 134, BIROME, AZUL, -.055)
		draw_line(porton - Vector2(0, 10), porton + Vector2(0, 10), AZUL, 3.)
		draw_line(porton + Vector2(6, -10), porton + Vector2(6, 10), AZUL, 2.)
	draw_arc(cruce, 14., -.12, TAU, 24, AZUL, 2.2, true)
	_texto(cruce - Vector2(88, 4), Copy.t("mapa.cruce"), 29, 72, BIROME, AZUL, -.065)
	if almuerzo:
		var casa := punto(Vector3(45, 0, 75))
		draw_line(casa, Vector2(412, 352), AZUL, 2., true)
		draw_arc(casa, 9., -.42, TAU, 18, AZUL, 1.9, true)
		_texto(Vector2(243, 366), Copy.t("mapa.casa_nico"), 25, 165, BIROME, AZUL, -.05)
	# Referencias del camino, sin anticipar la cantera ni la casilla.
	for sitio in [
		[Vector3(44.8, 0, 15.5), Vector2(278, 203), Copy.t("mapa.puestos")],
		[Vector3(62, 0, 7), Vector2(547, 165), Copy.t("mapa.granja")],
		[Vector3(70, 0, 50), Vector2(587, 270), Copy.t("mapa.fm")],
		[Vector3(79.5, 0, 103), Vector2(634, 436), Copy.t("mapa.club")]
	]:
		var marca := punto(sitio[0])
		var texto: Vector2 = sitio[1]
		draw_line(marca, texto + Vector2(122 if texto.x < marca.x else -6, -5), TINTA, 1.3, true)
		draw_circle(marca, 3.5, TINTA)
		_texto(texto, sitio[2], 18, 118, LETRA)
	var kiosco := punto(Vecinos.KIOSCO)
	var taller := punto(Vecinos.REMIS)
	draw_line(kiosco, Vector2(409, 318), AZUL, 2., true)
	draw_line(taller, Vector2(505, 365), AZUL, 2., true)
	for p in [kiosco, taller]:
		draw_circle(p, 6., AZUL)
		draw_circle(p, 2.2, CAMINO)
	_texto(Vector2(235, 332), Copy.t("mapa.kiosco"), 29, 166, BIROME, AZUL, -.055)
	_texto(Vector2(510, 371), Copy.t("mapa.taller"), 27, 88, BIROME, AZUL, -.06)
	_texto(Vector2(502, 478), Copy.t("mapa.escuela"), 27, 157, BIROME, AZUL, -.045)
	draw_polyline(PackedVector2Array([Vector2(468, 454), Vector2(477, 469), Vector2(486, 452)]), AZUL, 2.5, true)
	draw_line(Vector2(477, 420), Vector2(477, 469), AZUL, 2.5, true)


func _puntero(p: Vector2, hacia: Vector2):
	draw_circle(p, 11., CAMINO)
	draw_circle(p, 8., ROJO)
	var d := hacia.orthogonal()
	draw_colored_polygon(PackedVector2Array([p + hacia * 22., p + hacia * 6. + d * 7., p + hacia * 6. - d * 7.]), ROJO)


func _draw():
	_papel()
	_calles()
	_anotar()
	_texto(Vector2(44, 397), Copy.t("mapa.titulo"), 58, 200, TITULAR)
	draw_line(Vector2(44, 412), Vector2(226, 412), TINTA, 2.)
	_puntero(Vector2(62, 448), Vector2(.5, -.866))
	_texto(Vector2(86, 456), Copy.t("mapa.nico"), 27, 161, BIROME, ROJO, -.03)
	_puntero(aqui, rumbo)
