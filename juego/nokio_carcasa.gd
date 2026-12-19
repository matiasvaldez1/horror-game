extends Control
## El cuerpo del Nokio: un teléfono de barra barato de 2005, alto y angosto, con hombros redondos y cintura,
## tapa de color sobre un cuerpo oscuro, frente plateado con las ranuras del parlante, un cristal chico y
## apaisado, dos teclas de función, la tecla de navegar, llamar y cortar y doce teclas ovaladas. Es un modelo
## inventado: toma las convenciones de la época, no la silueta de ninguno (docs/diseno/NOKIO-ASPECTO.md).
##
## Todo se mide en puntos del cristal y se multiplica por `escala`: con 3 el teléfono no entra entero en el
## lienzo y se ve como sostenido cerca de la cara; con 1,8 entra entero. El cristal es `lcd` (nokio_lcd.gd).
## `apretar(id)` hunde una tecla un instante y prende la luz de fondo; `tecla_en(p)` dice qué tecla hay
## debajo del puntero.
const Lcd = preload("res://nokio_lcd.gd")
const LETRA = preload("res://fuentes/BarlowSemiCondensed-Medium.ttf")
## Tamaño del cuerpo, en puntos del cristal.
const ANCHO := 160.
const ALTO := 344.
## Esquina del cristal (con su margen sin matriz) dentro del cuerpo.
const CRISTAL := Vector2(30, 48)
## Segundos que una tecla queda hundida.
const HUNDE := .14
## Tapas intercambiables: el color del frente y el del cuerpo que asoma por los costados.
const TAPAS := {
	"azul": [Color("304a7a"), Color("141a28")],
	"bordo": [Color("7b2c35"), Color("221315")],
	"grafito": [Color("444a52"), Color("141618")],
	"verde": [Color("2e6a5a"), Color("12211d")],
}
const PLATA := Color("b9bebe")
const PLATA_SOMBRA := Color("8d9496")
const TECLA := Color("cdd1d0")
const TECLA_SOMBRA := Color("9aa1a3")
const LEYENDA := Color("1f252b")
## El verde de la luz del teclado, que se cuela alrededor de las teclas.
const LUZ_TECLAS := Color(.62, .82, .33)
const VENTANA := Rect2(17, 42, 126, 86)
const NAVEGAR := Rect2(61, 135, 38, 38)
## Teclas de función y de llamada: [id, x, y, ancho, alto].
const FUNCIONES := [
	["izq", 15, 136, 42, 16],
	["der", 103, 136, 42, 16],
	["llamar", 15, 156, 42, 16],
	["cortar", 103, 156, 42, 16],
]
## El teclado: [número, letras].
const NUMEROS := [
	["1", "oo"],
	["2", "abc"],
	["3", "def"],
	["4", "ghi"],
	["5", "jkl"],
	["6", "mno"],
	["7", "pqrs"],
	["8", "tuv"],
	["9", "wxyz"],
	["*", "+"],
	["0", "_"],
	["#", ""],
]
var lcd: Control
## Puntos de monitor por punto del cristal.
var escala := 3.0:
	set(valor):
		escala = valor
		_acomodar()
## Qué tapa lleva: una clave de TAPAS.
var tapa := "azul":
	set(valor):
		tapa = valor if TAPAS.has(valor) else "azul"
		queue_redraw()
## Lo que dice el frente, debajo del parlante.
var marca := "":
	set(valor):
		marca = valor.replace(" ", "")
		queue_redraw()
## Luz del lugar, de 0 a 1: oscurece el cuerpo y el cristal sin luz de fondo.
var ambiente := 1.0:
	set(valor):
		ambiente = clampf(valor, 0., 1.)
		lcd.ambiente = ambiente
		queue_redraw()
		_vidrio.queue_redraw()
var _hundidas := {}
var _luz_vista := -1.
var _vidrio: Control


func _init():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	lcd = Lcd.new()
	lcd.name = "cristal"
	add_child(lcd)
	_vidrio = Control.new()
	_vidrio.name = "vidrio"
	_vidrio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vidrio.draw.connect(_reflejo)
	add_child(_vidrio)
	_acomodar()


func _acomodar():
	size = Vector2(ANCHO, ALTO) * escala
	lcd.escala = escala
	lcd.position = CRISTAL * escala
	_vidrio.size = size
	queue_redraw()
	_vidrio.queue_redraw()


## Centra el teléfono en el lienzo. Si no entra entero lo cuelga del margen de arriba: se ven el parlante, el
## cristal y las primeras teclas, y el resto queda fuera de cuadro.
func encuadrar(lienzo := Vector2(1152, 648), margen := 8.):
	position.x = roundf((lienzo.x - size.x) * .5)
	position.y = roundf((lienzo.y - size.y) * .5) if size.y + margen * 2. <= lienzo.y else margen


## Hunde una tecla un instante y prende la luz de fondo. Ids: "izq", "der", "llamar", "cortar", "arriba",
## "abajo", "izquierda", "derecha" y "1" a "9", "*", "0", "#".
func apretar(id: String, segundos := HUNDE):
	_hundidas[id] = segundos
	lcd.tocar()
	queue_redraw()


## La tecla que hay en un punto del lienzo de este nodo (por ejemplo get_local_mouse_position()), o "".
func tecla_en(p: Vector2) -> String:
	var u := p / escala
	for f in FUNCIONES:
		if Rect2(f[1], f[2], f[3], f[4]).has_point(u):
			return f[0]
	if NAVEGAR.has_point(u):
		var d := u - NAVEGAR.get_center()
		if absf(d.x) > absf(d.y):
			return "derecha" if d.x > 0. else "izquierda"
		return "abajo" if d.y > 0. else "arriba"
	for i in NUMEROS.size():
		if _numero(i).has_point(u):
			return NUMEROS[i][0]
	return ""


func _process(dt: float):
	if not _hundidas.is_empty():
		for id in _hundidas.keys():
			_hundidas[id] -= dt
			if _hundidas[id] <= 0.:
				_hundidas.erase(id)
		queue_redraw()
	if not is_equal_approx(_luz_vista, lcd.luz):
		queue_redraw()


func _numero(i: int) -> Rect2:
	return Rect2(17. + (i % 3) * 43., 183. + (i / 3) * 26., 40., 20.)


# --- Formas -----------------------------------------------------------------------------------------


## Media anchura del cuerpo a cada altura: hombros redondos, cintura a la altura de la tecla de navegar y
## una base más angosta que los hombros.
func _media(y: float) -> float:
	var arriba := 36.
	var abajo := 60.
	var m := ANCHO * .5
	m -= 4.5 * pow(sin(PI * clampf((y - 50.) / (ALTO - 110.), 0., 1.)), 2.)
	m -= 4. * smoothstep(.55, 1., y / ALTO)
	if y < arriba:
		m *= pow(1. - pow(1. - y / arriba, 2.7), 1. / 2.7)
	elif y > ALTO - abajo:
		m *= pow(1. - pow((y - (ALTO - abajo)) / abajo, 2.5), 1. / 2.5)
	return m


func _silueta(dentro := 0.) -> PackedVector2Array:
	var puntos := PackedVector2Array()
	var pasos := 72
	for i in pasos + 1:
		var y := ALTO * (.5 - .5 * cos(PI * i / pasos))
		puntos.append(Vector2(ANCHO * .5 + _media(y), y))
	for i in range(pasos - 1, 0, -1):
		var y := ALTO * (.5 - .5 * cos(PI * i / pasos))
		puntos.append(Vector2(ANCHO * .5 - _media(y), y))
	if dentro > 0.:
		var achicada := Geometry2D.offset_polygon(puntos, -dentro)
		if not achicada.is_empty():
			return achicada[0]
	return puntos


## Rectángulo de esquinas redondas. Con `curva` mayor que 2 la esquina se pone más cuadrada (superelipse).
static func _redondo(r: Rect2, radio: float, curva := 2., pasos := 7) -> PackedVector2Array:
	var puntos := PackedVector2Array()
	radio = minf(radio, minf(r.size.x, r.size.y) * .5)
	var centros := [
		r.position + Vector2(r.size.x - radio, radio),
		r.end - Vector2(radio, radio),
		r.position + Vector2(radio, r.size.y - radio),
		r.position + Vector2(radio, radio),
	]
	for esquina in 4:
		for i in pasos + 1:
			var a := -PI * .5 + (esquina + float(i) / pasos) * PI * .5
			var c := cos(a)
			var s := sin(a)
			var p := Vector2(signf(c) * pow(absf(c), 2. / curva), signf(s) * pow(absf(s), 2. / curva))
			puntos.append(centros[esquina] + p * radio)
	return puntos


## Óvalo de tecla: una superelipse, más llena que una elipse.
static func _ovalo(r: Rect2, curva := 2.9, pasos := 40) -> PackedVector2Array:
	var puntos := PackedVector2Array()
	for i in pasos:
		var a := TAU * i / pasos
		var c := cos(a)
		var s := sin(a)
		var p := Vector2(signf(c) * pow(absf(c), 2. / curva), signf(s) * pow(absf(s), 2. / curva))
		puntos.append(r.get_center() + p * r.size * .5)
	return puntos


func _sombra(c: Color) -> Color:
	# Lo que alumbra el lugar, más lo poco que el cristal prendido le tira al frente.
	var k: float = .13 + .87 * ambiente + .1 * lcd.luz * (1. - ambiente)
	return Color(c.r * k, c.g * k, c.b * k, c.a)


## Pinta una forma (en puntos del cristal) con un degradé de arriba abajo y el borde suavizado. `emite` la
## acerca al verde de la luz del teclado, que no depende de la luz del lugar.
func _pintar(forma: PackedVector2Array, arriba: Color, abajo := Color(-1, 0, 0), corrida := Vector2.ZERO, emite := 0.):
	if abajo.r < 0.:
		abajo = arriba
	var y0 := INF
	var y1 := -INF
	for p in forma:
		y0 = minf(y0, p.y)
		y1 = maxf(y1, p.y)
	var puntos := PackedVector2Array()
	var colores := PackedColorArray()
	for p in forma:
		puntos.append((p + corrida) * escala)
		var color := _sombra(arriba.lerp(abajo, (p.y - y0) / maxf(.001, y1 - y0)))
		colores.append(color.lerp(Color(LUZ_TECLAS, color.a), emite))
	draw_polygon(puntos, colores)
	puntos.append(puntos[0])
	colores.append(colores[0])
	draw_polyline_colors(puntos, colores, 1., true)


func _borde(forma: PackedVector2Array, color: Color, grosor := 1., corrida := Vector2.ZERO):
	var puntos := PackedVector2Array()
	for p in forma:
		puntos.append((p + corrida) * escala)
	puntos.append(puntos[0])
	draw_polyline(puntos, _sombra(color), grosor, true)


func _leyenda(p: Vector2, texto: String, cuerpo: float, color: Color, ancho := -1.):
	var alineacion := HORIZONTAL_ALIGNMENT_LEFT if ancho < 0. else HORIZONTAL_ALIGNMENT_CENTER
	draw_string(LETRA, p * escala, texto, alineacion, ancho * escala, int(roundf(cuerpo * escala)), _sombra(color))


# --- Dibujo -----------------------------------------------------------------------------------------


func _draw():
	_luz_vista = lcd.luz
	var colores: Array = TAPAS[tapa]
	var frente: Color = colores[0]
	var cuerpo: Color = colores[1]
	var silueta := _silueta()
	# La sombra del aparato sobre lo que haya detrás.
	for i in 8:
		_pintar(silueta, Color(0, 0, 0, .05), Color(0, 0, 0, .05), Vector2(1.5 + i * .8, 2. + i * 1.1))
	# El cuerpo oscuro que asoma por los costados y la tapa de color encima.
	_pintar(silueta, cuerpo.lightened(.12), cuerpo.darkened(.25))
	var tapa_forma := _silueta(4.2)
	_pintar(tapa_forma, frente.lightened(.16), frente.darkened(.34))
	_borde(tapa_forma, Color(1, 1, 1, .16), 1.)
	_borde(_silueta(6.4), Color(0, 0, 0, .14), 1.)
	# El frente plateado: del parlante al borde de abajo del cristal.
	var placa := _placa()
	_pintar(placa, Color(0, 0, 0, .3), Color(0, 0, 0, .3), Vector2(0, 1.2))
	_pintar(placa, PLATA.lightened(.2), PLATA_SOMBRA)
	_borde(placa, Color(1, 1, 1, .35), 1., Vector2(0, -.4))
	# Las ranuras del parlante.
	_pintar(_ovalo(Rect2(56, 12, 48, 17), 3.4), PLATA_SOMBRA.darkened(.12), PLATA.lightened(.05))
	for i in 3:
		var ranura := Rect2(67. - (4. if i == 1 else 0.), 15.2 + i * 4.2, 26. + (8. if i == 1 else 0.), 2.2)
		_pintar(_redondo(ranura, 1.1), Color("0c0e10"))
		_pintar(
			_redondo(Rect2(ranura.position + Vector2(1, 2.2), Vector2(ranura.size.x - 2., .5)), .2),
			PLATA.lightened(.35)
		)
	if not marca.is_empty():
		var paso := 7.4
		var x := 80. - paso * (marca.length() - 1) * .5
		for letra in marca:
			_leyenda(Vector2(x - 5., 39.2), letra, 6.4, Color("33393f"), 10.)
			x += paso
	_ventana()
	_teclado()
	# El micrófono.
	_pintar(_redondo(Rect2(73, 316, 14, 2.2), 1.1), Color("0c0e10"))
	_pintar(_redondo(Rect2(74, 318.3, 12, .5), .2), Color(1, 1, 1, .22))


## El frente plateado sigue los hombros del cuerpo y termina en una curva debajo del cristal.
func _placa() -> PackedVector2Array:
	var recorte := PackedVector2Array([Vector2(0, 0), Vector2(ANCHO, 0)])
	var pasos := 24
	for i in pasos + 1:
		var lado := 1. - 2. * i / pasos
		recorte.append(Vector2(ANCHO * (.5 + .5 * lado), 127.5 + 6.5 * (1. - lado * lado)))
	var partes := Geometry2D.intersect_polygons(_silueta(9.), recorte)
	return partes[0] if not partes.is_empty() else recorte


## La ventana: un vidrio ahumado más grande que el cristal, con el borde de abajo en curva.
func _ventana():
	var vidrio := _redondo(VENTANA, 11., 2.6, 9)
	var centro := VENTANA.get_center()
	for i in vidrio.size():
		var p := vidrio[i]
		if p.y > centro.y:
			var lado := (p.x - centro.x) / (VENTANA.size.x * .5)
			p.y += 3. * (1. - lado * lado) * (p.y - centro.y) / (VENTANA.size.y * .5)
		vidrio[i] = p
	_pintar(vidrio, Color(0, 0, 0, .35), Color(0, 0, 0, .35), Vector2(0, .9))
	_pintar(vidrio, Color("15181b"), Color("0a0c0e"))
	_borde(vidrio, Color(1, 1, 1, .2), 1.)
	var cristal := Rect2(CRISTAL, lcd.tamano() / escala)
	if lcd.luz > .01:
		# La luz de fondo se escapa un poco por los bordes del cristal.
		for i in 3:
			var halo := cristal.grow(1.5 + i * 1.8)
			draw_colored_polygon(_a_lienzo(_redondo(halo, 3. + i * 1.5)), Color(LUZ_TECLAS, .1 * lcd.luz))
	_pintar(_redondo(cristal.grow(1.6), 2.2), Color("1c211b"), Color("262c23"))


func _a_lienzo(forma: PackedVector2Array) -> PackedVector2Array:
	var puntos := PackedVector2Array()
	for p in forma:
		puntos.append(p * escala)
	return puntos


## El reflejo del vidrio va encima del cristal: por eso lo dibuja un nodo aparte.
func _reflejo():
	var k := .25 + .75 * ambiente
	var franja := PackedVector2Array(
		[
			Vector2(VENTANA.position.x + 16., VENTANA.position.y + 2.),
			Vector2(VENTANA.position.x + 62., VENTANA.position.y + 2.),
			Vector2(VENTANA.position.x + 24., VENTANA.end.y - 1.),
			Vector2(VENTANA.position.x + 5., VENTANA.end.y - 6.),
			Vector2(VENTANA.position.x + 3., VENTANA.position.y + 30.),
		]
	)
	_vidrio.draw_colored_polygon(_a_lienzo(franja), Color(1, 1, 1, .03 * k))
	var linea := PackedVector2Array(
		[
			Vector2(VENTANA.position.x + 9., VENTANA.position.y + 1.4) * escala,
			Vector2(VENTANA.end.x - 9., VENTANA.position.y + 1.4) * escala,
		]
	)
	_vidrio.draw_polyline(linea, Color(1, 1, 1, .13 * k), 1., true)


func _teclado():
	# La luz del teclado sólo se nota cuando el lugar está oscuro.
	var brillo: float = lcd.luz * pow(1. - ambiente, 1.3)
	for f in FUNCIONES:
		var r := Rect2(f[1], f[2], f[3], f[4])
		var hundida: bool = _hundidas.has(f[0])
		_tecla(_redondo(r, 7., 2.4), hundida, brillo)
		var c := r.get_center() + Vector2(0, 1.1 if hundida else 0.)
		match f[0]:
			"izq", "der":
				_pintar(_redondo(Rect2(c - Vector2(7, 1), Vector2(14, 2)), 1.), Color("2c6fd6"))
			"llamar":
				_tubo(c, Color("1f9a4c"), -.55)
			"cortar":
				_tubo(c, Color("c8342b"), 0.)
	_navegar(brillo)
	for i in NUMEROS.size():
		var r := _numero(i)
		var hundida: bool = _hundidas.has(NUMEROS[i][0])
		_tecla(_ovalo(r), hundida, brillo)
		var baja := Vector2(0, 1.1 if hundida else 0.)
		var letras: String = NUMEROS[i][1]
		var solo := letras.is_empty()
		_leyenda(r.position + Vector2(5.5, 14.4) + baja, NUMEROS[i][0], 12., LEYENDA, 29. if solo else 9.)
		match letras:
			"oo":
				var o := r.position + Vector2(22.5, 11.) + baja
				draw_arc(o * escala, 1.9 * escala, 0, TAU, 14, _sombra(LEYENDA), .8 * escala, true)
				draw_arc((o + Vector2(6, 0)) * escala, 1.9 * escala, 0, TAU, 14, _sombra(LEYENDA), .8 * escala, true)
				draw_line((o + Vector2(0, 1.9)) * escala, (o + Vector2(6, 1.9)) * escala, _sombra(LEYENDA), .8 * escala)
			"_":
				var o := r.position + Vector2(20., 11.5) + baja
				draw_polyline(
					PackedVector2Array(
						[
							o * escala,
							(o + Vector2(0, 2)) * escala,
							(o + Vector2(8, 2)) * escala,
							(o + Vector2(8, 0)) * escala
						]
					),
					_sombra(LEYENDA),
					.8 * escala
				)
			_:
				_leyenda(r.position + Vector2(16.5, 13.) + baja, letras, 6.6, LEYENDA.lightened(.12), 19.)


## Una tecla: la sombra, el cuerpo con degradé y el lomo más claro. Hundida baja y pierde la sombra. Con la
## luz del teclado prendida, en lo oscuro, la sombra pasa a ser un resplandor verde alrededor.
func _tecla(forma: PackedVector2Array, hundida: bool, brillo: float):
	var baja := Vector2(0, 1.1) if hundida else Vector2.ZERO
	_pintar(forma, Color(0, 0, 0, .5), Color(0, 0, 0, .5), Vector2(0, .5 if hundida else 1.7))
	_resplandor(forma, brillo)
	var arriba := TECLA.lightened(.12)
	var abajo := TECLA_SOMBRA
	if hundida:
		arriba = TECLA.darkened(.12)
		abajo = TECLA_SOMBRA.darkened(.12)
	_pintar(forma, arriba, abajo, baja, .3 * brillo)
	var lomo := Geometry2D.offset_polygon(forma, -1.5)
	if not lomo.is_empty() and not hundida:
		_pintar(lomo[0], Color(1, 1, 1, .34), Color(1, 1, 1, 0.), baja + Vector2(0, -.5))
	_borde(forma, Color(0, 0, 0, .28), 1., baja)


func _resplandor(forma: PackedVector2Array, brillo: float):
	if brillo <= .02:
		return
	for i in 3:
		var halo := Geometry2D.offset_polygon(forma, .8 + i * 1.1)
		if not halo.is_empty():
			draw_colored_polygon(_a_lienzo(halo[0]), Color(LUZ_TECLAS, .2 * brillo))


## El tubito de las teclas de llamar y cortar.
func _tubo(centro: Vector2, color: Color, giro: float):
	var puntos := PackedVector2Array()
	for i in 13:
		var a := PI * (1.18 + .64 * i / 12.)
		puntos.append((centro + (Vector2(cos(a), sin(a)) * 7.5 + Vector2(0, 5.2)).rotated(giro)) * escala)
	draw_polyline(puntos, _sombra(color), 2.1 * escala, true)
	for extremo in [puntos[0], puntos[-1]]:
		draw_circle(extremo, 1.7 * escala, _sombra(color), true, -1., true)


## La tecla de navegar: un aro de cuatro direcciones con el centro hundido.
func _navegar(brillo: float):
	var aro := _redondo(NAVEGAR, 11., 2.6, 9)
	_pintar(aro, Color(0, 0, 0, .5), Color(0, 0, 0, .5), Vector2(0, 1.8))
	_resplandor(aro, brillo)
	_pintar(aro, TECLA.lightened(.14), TECLA_SOMBRA, Vector2.ZERO, .3 * brillo)
	_borde(aro, Color(0, 0, 0, .28), 1.)
	var centro := NAVEGAR.get_center()
	var lados := {"arriba": Vector2.UP, "abajo": Vector2.DOWN, "izquierda": Vector2.LEFT, "derecha": Vector2.RIGHT}
	for id in lados:
		var hacia: Vector2 = lados[id]
		var costado := Vector2(-hacia.y, hacia.x)
		if _hundidas.has(id):
			var cuna := PackedVector2Array(
				[centro, centro + (hacia + costado) * 17.5, centro + (hacia - costado) * 17.5]
			)
			draw_colored_polygon(_a_lienzo(cuna), Color(0, 0, 0, .2))
		var punta := centro + hacia * 15.6
		var flecha := PackedVector2Array(
			[punta, punta - hacia * 2.4 + costado * 2.6, punta - hacia * 2.4 - costado * 2.6]
		)
		draw_colored_polygon(_a_lienzo(flecha), _sombra(LEYENDA.lightened(.15)))
	var hueco := _redondo(NAVEGAR.grow(-10.5), 5., 2.4, 7)
	_pintar(hueco, TECLA_SOMBRA.darkened(.16), TECLA.darkened(.02))
	_borde(hueco, Color(0, 0, 0, .3), 1.)
