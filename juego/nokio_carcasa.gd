extends Control
## El cuerpo del Nokio: un teléfono de barra barato de 2005, alto y angosto, con hombros redondos y cintura,
## tapa de color sobre un cuerpo de goma oscura que asoma en los costados, frente plateado con las ranuras
## del parlante, un cristal chico y apaisado, dos teclas de función, la tecla de navegar, llamar y cortar y
## doce teclas ovaladas en filas con curva. Es un modelo inventado: toma las convenciones de la época, no la
## silueta de ninguno (docs/diseno/NOKIO-ASPECTO.md). Y es el de Nico, no uno de vidriera: el plástico tiene
## grano, el vidrio tiene rayas, las juntas juntan mugre y el 5 está lustroso de tanto uso.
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
## Tapas intercambiables: el color del frente y el de la goma del cuerpo, que asoma en la cintura.
const TAPAS := {
	"azul": [Color("304a7a"), Color("1b1e25")],
	"bordo": [Color("7b2c35"), Color("231c1c")],
	"grafito": [Color("444a52"), Color("17181a")],
	"verde": [Color("2e6a5a"), Color("1a211f")],
}
const PLATA := Color("b9bebe")
const PLATA_SOMBRA := Color("8d9496")
const TECLA := Color("cdd1d0")
const TECLA_SOMBRA := Color("9aa1a3")
const LEYENDA := Color("1f252b")
## El verde de la luz del teclado: en lo oscuro las teclas se aclaran desde el centro, como plástico
## traslúcido, y algo se cuela por las juntas.
const LUZ_TECLAS := Color(.62, .82, .33)
## Lo que se junta alrededor de las teclas.
const MUGRE := Color(.05, .045, .035)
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
## Las filas del teclado hacen curva: la tecla del medio va SONRISA puntos más abajo y las de los costados
## giran GIRO radianes, con la punta de afuera hacia arriba. La fila de abajo es más angosta, como la base.
const TECLADO_Y := 183.
const TECLA_ALTO := 19.
const PASO_FILA := 27.5
const SONRISA := 3.
const GIRO := .065
## Las teclas con el lomo lustroso: la que acepta y el 5, que es la de jugar a la viborita.
const GASTADAS := ["izq", "5"]
## Hasta dónde se deja bajar el teléfono para que el borde del lienzo caiga entre dos filas de teclas.
const MARGEN_CORTE := .1
static var _grano: ImageTexture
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
## La marca, impresa chica y en minúscula en una esquina del vidrio.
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
## Cuánto tiene que bajar la luz de fondo para que el cuerpo se vuelva a dibujar mientras se apaga. En cero,
## el cuerpo se dibuja en cada cuadro en que la luz cambia. Dibujarlo cuesta (son unas cuatrocientas llamadas
## y unos milisegundos de armar formas): quien lo muestra a través de una lámina sube este paso, y entonces
## al prenderse se dibuja una vez, cuando la luz llega, y al apagarse por escalones.
var paso_de_luz := 0.
var _hundidas := {}
var _luz_vista := -1.
var _vidrio: Control
## Las formas del cuerpo, en puntos del cristal: no dependen de la escala y se calculan una vez.
var _formas := {}


func _init():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	lcd = Lcd.new()
	lcd.name = "cristal"
	lcd.texture_repeat = CanvasItem.TEXTURE_REPEAT_DISABLED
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


## Centra el teléfono en el lienzo. Si no entra entero lo cuelga de arriba y lo baja lo justo para que el
## borde del lienzo caiga en un hueco entre dos filas de teclas (`cortes()`) y no por el medio de una: se ven
## el parlante, el cristal y las primeras teclas, y el resto queda fuera de cuadro.
func encuadrar(lienzo := Vector2(1152, 648), margen := 8.):
	position.x = roundf((lienzo.x - size.x) * .5)
	if size.y + margen * 2. <= lienzo.y:
		position.y = roundf((lienzo.y - size.y) * .5)
		return
	position.y = margen
	for corte in cortes():
		var y := roundf(lienzo.y - corte * escala)
		if y >= margen and y <= lienzo.y * MARGEN_CORTE:
			position.y = y


## Las alturas (en puntos del cristal, de arriba abajo) por donde se puede cortar el cuerpo sin partir una
## tecla: entre la tecla de navegar y los números, y entre fila y fila del teclado.
func cortes() -> Array:
	var alturas := [(NAVEGAR.end.y + 2. + TECLADO_Y) * .5]
	for fila in 3:
		var fondo := TECLADO_Y + fila * PASO_FILA + TECLA_ALTO + SONRISA
		alturas.append((fondo + TECLADO_Y + (fila + 1) * PASO_FILA) * .5)
	return alturas


## Hunde una tecla un instante y prende la luz de fondo. Ids: "izq", "der", "llamar", "cortar", "arriba",
## "abajo", "izquierda", "derecha" y "1" a "9", "*", "0", "#".
func apretar(id: String, segundos := HUNDE):
	_hundidas[id] = segundos
	lcd.tocar()
	queue_redraw()


## La tecla que hay en un punto del lienzo de este nodo (por ejemplo get_local_mouse_position()), o "".
## La de navegar no tiene centro: es una almohadilla de cuatro lados y cada punto es de uno.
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
		var t := _tamano_numero(i)
		if Rect2(-t * .5, t).has_point((u - _centro_numero(i)).rotated(-_giro_numero(i))):
			return NUMEROS[i][0]
	return ""


## El cuerpo sólo se vuelve a dibujar cuando cambia algo que se ve: una tecla que se suelta (la que se hunde
## ya pidió su dibujo en `apretar`) o la luz de fondo mientras sube o baja. Con el teléfono quieto no hace nada.
func _process(dt: float):
	if not _hundidas.is_empty():
		for id in _hundidas.keys():
			_hundidas[id] -= dt
			if _hundidas[id] <= 0.:
				_hundidas.erase(id)
				queue_redraw()
	# La luz de fondo cambia el cuerpo (el resplandor alrededor del cristal, las teclas en lo oscuro). Con
	# `paso_de_luz` en cero se dibuja en cada cuadro en que cambia; si no, cuando termina de prenderse y, al
	# apagarse, por escalones.
	var salto := absf(_luz_vista - lcd.luz)
	if is_zero_approx(salto):
		return
	var en_punta: bool = lcd.luz <= 0. or lcd.luz >= 1.
	if paso_de_luz <= 0. or en_punta or (lcd.luz < _luz_vista and salto >= paso_de_luz):
		queue_redraw()


# --- El teclado numérico ----------------------------------------------------------------------------


func _tamano_numero(i: int) -> Vector2:
	return Vector2(37. if i / 3 == 3 else 40., TECLA_ALTO)


func _centro_numero(i: int) -> Vector2:
	var columna := i % 3 - 1
	var fila := i / 3
	var paso := 40.5 if fila == 3 else 43.
	var y := TECLADO_Y + TECLA_ALTO * .5 + fila * PASO_FILA + (SONRISA if columna == 0 else 0.)
	return Vector2(ANCHO * .5 + columna * paso, y)


func _giro_numero(i: int) -> float:
	return -(i % 3 - 1) * GIRO


## El rectángulo de una tecla numérica sin girar (el centro es el de la tecla).
func _numero(i: int) -> Rect2:
	var t := _tamano_numero(i)
	return Rect2(_centro_numero(i) - t * .5, t)


## El óvalo de una tecla numérica alrededor de su centro. Las de los costados se afinan hacia afuera.
func _forma_numero(i: int) -> PackedVector2Array:
	var nombre := "numero%d" % i
	if not _formas.has(nombre):
		var t := _tamano_numero(i)
		var forma := _ovalo(Rect2(-t * .5, t))
		var lado := i % 3 - 1
		for j in forma.size():
			var p := forma[j]
			var afuera := clampf(p.x * lado / (t.x * .5), 0., 1.)
			forma[j] = Vector2(p.x, p.y * (1. - .2 * afuera * afuera))
		_formas[nombre] = forma
	return _formas[nombre]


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


## Cuánto asoma la goma del cuerpo a cada altura, de 0 a 1: sólo en la cintura, donde agarra la mano.
func _agarre(y: float) -> float:
	return smoothstep(98., 134., y) * (1. - smoothstep(232., 278., y))


func _silueta() -> PackedVector2Array:
	var puntos := PackedVector2Array()
	var pasos := 72
	for i in pasos + 1:
		var y := ALTO * (.5 - .5 * cos(PI * i / pasos))
		puntos.append(Vector2(ANCHO * .5 + _media(y), y))
	for i in range(pasos - 1, 0, -1):
		var y := ALTO * (.5 - .5 * cos(PI * i / pasos))
		puntos.append(Vector2(ANCHO * .5 - _media(y), y))
	return puntos


## Las formas grandes del cuerpo, guardadas por nombre.
func _forma(nombre: String) -> PackedVector2Array:
	if _formas.has(nombre):
		return _formas[nombre]
	var forma := PackedVector2Array()
	match nombre:
		"silueta":
			forma = _silueta()
		"sombra":
			forma = _corrida(_forma("silueta"), -15.)
		"tapa":
			# La tapa llega casi al borde, salvo en la cintura, donde deja ver la goma del cuerpo.
			forma = _corrida(_forma("silueta"), .9)
			for i in forma.size():
				var p := forma[i]
				forma[i] = Vector2(p.x - signf(p.x - ANCHO * .5) * 4.6 * _agarre(p.y), p.y)
		"tapa_canto":
			forma = _corrida(_forma("tapa"), 8.)
		"placa":
			forma = _placa()
		"placa_junta":
			var crecida := Geometry2D.offset_polygon(_forma("placa"), .9)
			forma = crecida[0] if not crecida.is_empty() else _forma("placa")
		"ventana":
			forma = _redondo(VENTANA, 11., 2.6, 9)
			var centro := VENTANA.get_center()
			for i in forma.size():
				var p := forma[i]
				if p.y > centro.y:
					var lado := (p.x - centro.x) / (VENTANA.size.x * .5)
					forma[i] = p + Vector2(0, 3. * (1. - lado * lado) * (p.y - centro.y) / (VENTANA.size.y * .5))
		"navegar":
			forma = _redondo(NAVEGAR, 12., 2.6, 9)
	_formas[nombre] = forma
	return forma


## La misma forma corrida `dentro` puntos hacia adentro (o hacia afuera si es negativo), punto por punto: sale
## con la misma cantidad de puntos, así entre las dos se puede tender un degradé (`_anillo`). Sirve para
## formas redondeadas; en una esquina viva es sólo aproximada.
static func _corrida(forma: PackedVector2Array, dentro: float) -> PackedVector2Array:
	var puntos := PackedVector2Array()
	var n := forma.size()
	var giro := 0.
	for i in n:
		giro += forma[i].cross(forma[(i + 1) % n])
	for i in n:
		var a := forma[(i + n - 1) % n]
		var b := forma[(i + 1) % n]
		if a.is_equal_approx(b):
			puntos.append(forma[i])
			continue
		var normal := (b - a).normalized().orthogonal() * signf(giro)
		puntos.append(forma[i] - normal * dentro)
	return puntos


## La forma achicada hacia un centro.
static func _achicada(forma: PackedVector2Array, cuanto: float, centro := Vector2.ZERO) -> PackedVector2Array:
	var puntos := PackedVector2Array()
	for p in forma:
		puntos.append(centro + (p - centro) * cuanto)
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


## Un degradé entre dos formas con la misma cantidad de puntos (una forma y su `_corrida` o su `_achicada`):
## de `color_afuera` en la primera a `color_adentro` en la segunda. Así se hacen las sombras blandas, el
## canto redondeado de la tapa, la luz que se escapa del cristal y la mugre de las juntas, sin escalones.
func _anillo(
	afuera: PackedVector2Array,
	adentro: PackedVector2Array,
	color_afuera: Color,
	color_adentro: Color,
	corrida := Vector2.ZERO
):
	var n := afuera.size()
	if n < 3 or adentro.size() != n:
		return
	var puntos := PackedVector2Array()
	var colores := PackedColorArray()
	var indices := PackedInt32Array()
	for p in afuera:
		puntos.append((p + corrida) * escala)
		colores.append(color_afuera)
	for p in adentro:
		puntos.append((p + corrida) * escala)
		colores.append(color_adentro)
	for i in n:
		var j := (i + 1) % n
		indices.append_array([i, j, n + i, j, n + j, n + i])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, puntos, colores)


func _borde(forma: PackedVector2Array, color: Color, grosor := 1., corrida := Vector2.ZERO):
	var puntos := PackedVector2Array()
	for p in forma:
		puntos.append((p + corrida) * escala)
	puntos.append(puntos[0])
	draw_polyline(puntos, _sombra(color), grosor, true)


func _leyenda(p: Vector2, texto: String, cuerpo: float, color: Color, ancho := -1.):
	var alineacion := HORIZONTAL_ALIGNMENT_LEFT if ancho < 0. else HORIZONTAL_ALIGNMENT_CENTER
	draw_string(LETRA, p * escala, texto, alineacion, ancho * escala, int(roundf(cuerpo * escala)), _sombra(color))


func _a_lienzo(forma: PackedVector2Array, corrida := Vector2.ZERO) -> PackedVector2Array:
	var puntos := PackedVector2Array()
	for p in forma:
		puntos.append((p + corrida) * escala)
	return puntos


## El grano del plástico: una textura chica de motas claras y oscuras que se repite sobre la forma.
func _granular(forma: PackedVector2Array, fuerza: float):
	if _grano == null:
		var azar := RandomNumberGenerator.new()
		azar.seed = 2006
		var imagen := Image.create(96, 96, false, Image.FORMAT_RGBA8)
		for y in 96:
			for x in 96:
				var v := azar.randf() - .5
				imagen.set_pixel(x, y, Color(1, 1, 1, v * .24) if v > 0. else Color(0, 0, 0, -v * .34))
		_grano = ImageTexture.create_from_image(imagen)
	# La mota mide un tercio de punto del cristal: a escala 3 es un punto del lienzo.
	var puntos := _a_lienzo(forma)
	var uvs := PackedVector2Array()
	for p in forma:
		uvs.append(p / 32.)
	var k: float = .13 + .87 * ambiente
	draw_polygon(puntos, PackedColorArray([Color(k, k, k, fuerza)]), uvs, _grano)


# --- Dibujo -----------------------------------------------------------------------------------------


func _draw():
	_luz_vista = lcd.luz
	var colores: Array = TAPAS[tapa]
	var frente: Color = colores[0]
	var goma: Color = colores[1]
	var silueta := _forma("silueta")
	# La sombra del aparato sobre lo que haya detrás: blanda y corrida hacia abajo.
	var caida := Vector2(0, 7)
	_anillo(_forma("sombra"), silueta, Color(0, 0, 0, 0), Color(0, 0, 0, .5), caida)
	draw_colored_polygon(_a_lienzo(silueta, caida), Color(0, 0, 0, .5))
	# El cuerpo de goma, que asoma en la cintura con sus estrías, y la tapa de color encima.
	_pintar(silueta, goma.lightened(.2), goma.darkened(.15))
	for y in range(104, 276, 4):
		var asoma := _agarre(y)
		if asoma < .3:
			continue
		for lado: float in [-1., 1.]:
			var desde := Vector2(ANCHO * .5 + lado * (_media(y) - .5), y)
			var hasta := Vector2(ANCHO * .5 + lado * (_media(y) - 4.6 * asoma), y)
			draw_line(desde * escala, hasta * escala, _sombra(Color(1, 1, 1, .1)), maxf(1., .45 * escala))
	var tapa_forma := _forma("tapa")
	_pintar(tapa_forma, frente.lightened(.16), frente.darkened(.34))
	_granular(tapa_forma, 1.)
	# El canto de la tapa se redondea hacia el borde, y en un hombro le pega la luz.
	_anillo(tapa_forma, _forma("tapa_canto"), Color(0, 0, 0, .34), Color(0, 0, 0, 0))
	_brillo_del_hombro()
	# El frente plateado: del parlante al borde de abajo del cristal, con su junta contra la tapa.
	var placa := _forma("placa")
	_pintar(_forma("placa_junta"), Color("0a0c10"), Color("0a0c10"), Vector2(0, .3))
	_pintar(placa, PLATA.lightened(.2), PLATA_SOMBRA)
	_granular(placa, .7)
	# Las ranuras del parlante.
	_pintar(_ovalo(Rect2(56, 12, 48, 17), 3.4), PLATA_SOMBRA.darkened(.12), PLATA.lightened(.05))
	for i in 3:
		var ranura := Rect2(67. - (4. if i == 1 else 0.), 15.2 + i * 4.2, 26. + (8. if i == 1 else 0.), 2.2)
		_pintar(_redondo(ranura, 1.1), Color("0c0e10"))
		_pintar(
			_redondo(Rect2(ranura.position + Vector2(1, 2.2), Vector2(ranura.size.x - 2., .5)), .2),
			PLATA.lightened(.35)
		)
	_ventana()
	_teclado()
	# El micrófono.
	_pintar(_redondo(Rect2(73, 316, 14, 2.2), 1.1), Color("0c0e10"))
	_pintar(_redondo(Rect2(74, 318.3, 12, .5), .2), Color(1, 1, 1, .22))


## Un brillo largo y angosto que sigue el hombro izquierdo de la tapa: se afina y se apaga en las puntas.
func _brillo_del_hombro():
	var silueta := _forma("silueta")
	var puntos := PackedVector2Array()
	var colores := PackedColorArray()
	var indices := PackedInt32Array()
	# Los puntos del costado izquierdo van de abajo hacia arriba al final de la silueta.
	var desde := silueta.size() - 30
	var cuantos := 25
	var claro := _sombra(Color(1, 1, 1))
	for i in cuantos:
		var t := float(i) / (cuantos - 1)
		var fuerza := pow(sin(PI * t), 1.4)
		var n := silueta.size()
		var a := silueta[(desde + i - 1) % n]
		var b := silueta[(desde + i + 1) % n]
		var normal := (b - a).normalized().orthogonal()
		var eje := silueta[desde + i] - normal * 4.3
		for capa in 3:
			puntos.append((eje - normal * (capa - 1) * (.5 + 1.1 * fuerza)) * escala)
			colores.append(Color(claro, .5 * fuerza if capa == 1 else 0.))
		if i > 0:
			var k := i * 3
			for capa in 2:
				indices.append_array([k - 3 + capa, k - 2 + capa, k + capa, k - 2 + capa, k + 1 + capa, k + capa])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, puntos, colores)


## El frente plateado sigue los hombros del cuerpo y termina en una curva debajo del cristal.
func _placa() -> PackedVector2Array:
	var recorte := PackedVector2Array([Vector2(0, 0), Vector2(ANCHO, 0)])
	var pasos := 24
	for i in pasos + 1:
		var lado := 1. - 2. * i / pasos
		recorte.append(Vector2(ANCHO * (.5 + .5 * lado), 127.5 + 6.5 * (1. - lado * lado)))
	var achicada := Geometry2D.offset_polygon(_forma("silueta"), -9.)
	if achicada.is_empty():
		return recorte
	var partes := Geometry2D.intersect_polygons(achicada[0], recorte)
	return partes[0] if not partes.is_empty() else recorte


## La ventana: un vidrio ahumado más grande que el cristal, con el borde de abajo en curva. La marca va
## impresa chica en una esquina del vidrio, no debajo del parlante.
func _ventana():
	var vidrio := _forma("ventana")
	_pintar(vidrio, Color(0, 0, 0, .35), Color(0, 0, 0, .35), Vector2(0, .9))
	_pintar(vidrio, Color("15181b"), Color("0a0c0e"))
	_borde(vidrio, Color(1, 1, 1, .2), 1.)
	var cristal := Rect2(CRISTAL, lcd.tamano() / escala)
	if lcd.luz > .01:
		# La luz de fondo se derrama sobre el vidrio alrededor del cristal y se pierde antes del borde.
		var cerca := _redondo(cristal.grow(1.2), 2.2)
		var lejos := _redondo(cristal.grow(5.8), 6.)
		_anillo(lejos, cerca, Color(LUZ_TECLAS, 0.), Color(LUZ_TECLAS, .3 * lcd.luz))
	_pintar(_redondo(cristal.grow(1.6), 2.2), Color("1c211b"), Color("262c23"))
	if not marca.is_empty():
		var cuerpo := int(roundf(6.2 * escala))
		var inclinada := Transform2D(Vector2(1, 0), Vector2(-.2, 1), Vector2(31.5, 126.2) * escala)
		draw_set_transform_matrix(inclinada)
		draw_string(
			LETRA, Vector2.ZERO, marca.to_lower(), HORIZONTAL_ALIGNMENT_LEFT, -1, cuerpo, _sombra(Color("7d8488"))
		)
		draw_set_transform_matrix(Transform2D.IDENTITY)


## El reflejo y las rayas del vidrio van encima del cristal: por eso los dibuja un nodo aparte.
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
	# Las rayas de andar en el bolsillo con las llaves: finas, y casi todas fuera del cristal.
	var rayas := [
		[Vector2(101, 119.5), Vector2(138, 124), .08],
		[Vector2(132, 45.5), Vector2(140, 72), .06],
		[Vector2(20, 96), Vector2(28.5, 120), .06],
		[Vector2(86, 121), Vector2(97, 126.5), .05],
	]
	for raya in rayas:
		_vidrio.draw_line(raya[0] * escala, raya[1] * escala, Color(1, 1, 1, raya[2] * k), 1., true)


func _teclado():
	# La luz del teclado sólo se nota cuando el lugar está oscuro.
	var brillo: float = lcd.luz * pow(1. - ambiente, 1.3)
	for f in FUNCIONES:
		var r := Rect2(f[1], f[2], f[3], f[4])
		var hundida: bool = _hundidas.has(f[0])
		_tecla(_redondo(r, 7., 2.4), hundida, brillo, f[0] in GASTADAS, r.get_center())
		var c := r.get_center() + Vector2(0, 1.1 if hundida else 0.)
		match f[0]:
			"izq", "der":
				# Una rayita en relieve, del color de la tecla: no lleva tinta.
				_pintar(_redondo(Rect2(c - Vector2(5, .2), Vector2(10, 1.5)), .7), Color(1, 1, 1, .5))
				_pintar(_redondo(Rect2(c - Vector2(5, .9), Vector2(10, 1.5)), .7), Color("596168"))
			"llamar":
				_tubo(c, Color("1f9a4c"), -.55)
			"cortar":
				_tubo(c, Color("c8342b"), 0.)
	_navegar(brillo)
	for i in NUMEROS.size():
		var t := _tamano_numero(i)
		var hundida: bool = _hundidas.has(NUMEROS[i][0])
		var gastada: bool = NUMEROS[i][0] in GASTADAS
		draw_set_transform(_centro_numero(i) * escala, _giro_numero(i))
		_tecla(_forma_numero(i), hundida, brillo, gastada)
		var baja := Vector2(0, 1.1 if hundida else 0.)
		var letras: String = NUMEROS[i][1]
		var solo := letras.is_empty()
		var tinta := LEYENDA.lightened(.1) if gastada else LEYENDA
		_leyenda(Vector2(-14.5, 4.4) + baja, NUMEROS[i][0], 12., tinta, 29. if solo else 9.)
		match letras:
			"oo":
				var o := Vector2(2.5, 1.5) + baja
				draw_arc(o * escala, 1.9 * escala, 0, TAU, 14, _sombra(tinta), .8 * escala, true)
				draw_arc((o + Vector2(6, 0)) * escala, 1.9 * escala, 0, TAU, 14, _sombra(tinta), .8 * escala, true)
				draw_line((o + Vector2(0, 1.9)) * escala, (o + Vector2(6, 1.9)) * escala, _sombra(tinta), .8 * escala)
			"_":
				var o := Vector2(0., 1.6) + baja
				draw_polyline(
					PackedVector2Array(
						[
							o * escala,
							(o + Vector2(0, 2)) * escala,
							(o + Vector2(8, 2)) * escala,
							(o + Vector2(8, 0)) * escala
						]
					),
					_sombra(tinta),
					.8 * escala
				)
			_:
				_leyenda(Vector2(-3.5, 3.2) + baja, letras, 6.6, tinta.lightened(.12), 19.)
		draw_set_transform(Vector2.ZERO)


## Una tecla: la junta con su mugre, la sombra, el cuerpo con degradé y el lomo más claro. Hundida baja y
## pierde la sombra. Con la luz del teclado prendida, en lo oscuro, la tecla entera se aclara desde el centro
## (`centro`) y algo de luz se cuela por la junta. `gastada` le lustra el lomo.
func _tecla(forma: PackedVector2Array, hundida: bool, brillo: float, gastada := false, centro := Vector2.ZERO):
	var baja := Vector2(0, 1.1) if hundida else Vector2.ZERO
	_anillo(_corrida(forma, -2.2), forma, Color(MUGRE, 0.), Color(MUGRE, .6), Vector2(0, .6))
	_pintar(forma, Color(0, 0, 0, .5), Color(0, 0, 0, .5), Vector2(0, .5 if hundida else 1.7))
	if brillo > .02:
		_anillo(_corrida(forma, -2.6), forma, Color(LUZ_TECLAS, 0.), Color(LUZ_TECLAS, .22 * brillo), baja)
	var arriba := TECLA.lightened(.12)
	var abajo := TECLA_SOMBRA
	if hundida:
		arriba = TECLA.darkened(.12)
		abajo = TECLA_SOMBRA.darkened(.12)
	_pintar(forma, arriba, abajo, baja, .34 * brillo)
	if brillo > .02:
		var nucleo := _achicada(forma, .35, centro)
		_anillo(forma, nucleo, Color(LUZ_TECLAS, 0.), Color(LUZ_TECLAS, .42 * brillo), baja)
		draw_colored_polygon(_a_lienzo(nucleo, baja), Color(LUZ_TECLAS, .42 * brillo))
	var lomo := Geometry2D.offset_polygon(forma, -1.5)
	if not lomo.is_empty() and not hundida:
		_pintar(lomo[0], Color(1, 1, 1, .34), Color(1, 1, 1, 0.), baja + Vector2(0, -.5))
	if gastada:
		# El plástico mate se pule donde apoya el dedo: una mancha lustrosa en el medio del lomo.
		var lustre := _achicada(forma, .62, centro)
		var foco := _achicada(forma, .2, centro)
		var claro := _sombra(Color(1, 1, 1, .34))
		_anillo(lustre, foco, Color(claro, 0.), claro, baja + Vector2(-.6, -.9))
		draw_colored_polygon(_a_lienzo(foco, baja + Vector2(-.6, -.9)), claro)
	_borde(forma, Color(0, 0, 0, .28), 1., baja)


## El tubito de las teclas de llamar y cortar.
func _tubo(centro: Vector2, color: Color, giro: float):
	var puntos := PackedVector2Array()
	for i in 13:
		var a := PI * (1.18 + .64 * i / 12.)
		puntos.append((centro + (Vector2(cos(a), sin(a)) * 7.5 + Vector2(0, 5.2)).rotated(giro)) * escala)
	draw_polyline(puntos, _sombra(color), 2.1 * escala, true)
	for extremo in [puntos[0], puntos[-1]]:
		draw_circle(extremo, 1.7 * escala, _sombra(color), true, -1., true)


## La tecla de navegar: una almohadilla lisa de cuatro flechas, apenas abombada, con un hoyuelo en el medio
## para ubicar el pulgar. No tiene botón central: el medio no es una tecla.
func _navegar(brillo: float):
	var aro := _forma("navegar")
	var centro := NAVEGAR.get_center()
	_anillo(_corrida(aro, -2.2), aro, Color(MUGRE, 0.), Color(MUGRE, .6), Vector2(0, .6))
	_pintar(aro, Color(0, 0, 0, .5), Color(0, 0, 0, .5), Vector2(0, 1.8))
	if brillo > .02:
		_anillo(_corrida(aro, -2.6), aro, Color(LUZ_TECLAS, 0.), Color(LUZ_TECLAS, .22 * brillo))
	_pintar(aro, TECLA.lightened(.14), TECLA_SOMBRA, Vector2.ZERO, .34 * brillo)
	if brillo > .02:
		var nucleo := _achicada(aro, .3, centro)
		_anillo(aro, nucleo, Color(LUZ_TECLAS, 0.), Color(LUZ_TECLAS, .42 * brillo))
		draw_colored_polygon(_a_lienzo(nucleo), Color(LUZ_TECLAS, .42 * brillo))
	# Abombada: el canto cae hacia la junta.
	_anillo(aro, _corrida(aro, 5.), Color(0, 0, 0, .16), Color(0, 0, 0, 0))
	var lados := {"arriba": Vector2.UP, "abajo": Vector2.DOWN, "izquierda": Vector2.LEFT, "derecha": Vector2.RIGHT}
	for id in lados:
		var hacia: Vector2 = lados[id]
		var costado := Vector2(-hacia.y, hacia.x)
		if _hundidas.has(id):
			var cuna := PackedVector2Array([centro, centro + (hacia + costado) * 19., centro + (hacia - costado) * 19.])
			for parte in Geometry2D.intersect_polygons(cuna, aro):
				draw_colored_polygon(_a_lienzo(parte), Color(0, 0, 0, .2))
		var punta := centro + hacia * 15.4
		var flecha := PackedVector2Array(
			[punta, punta - hacia * 2.6 + costado * 2.9, punta - hacia * 2.6 - costado * 2.9]
		)
		draw_colored_polygon(_a_lienzo(flecha), _sombra(LEYENDA.lightened(.15)))
	var hoyo := _ovalo(Rect2(centro - Vector2(4.6, 4.6), Vector2(9.2, 9.2)), 2., 24)
	var fondo := _achicada(hoyo, .25, centro)
	_anillo(hoyo, fondo, Color(0, 0, 0, 0.), Color(0, 0, 0, .13), Vector2(0, -.4))
	draw_colored_polygon(_a_lienzo(fondo, Vector2(0, -.4)), Color(0, 0, 0, .13))
	draw_arc(centro * escala, 4.6 * escala, .35, PI - .35, 14, _sombra(Color(1, 1, 1, .3)), 1., true)
	_borde(aro, Color(0, 0, 0, .28), 1.)
