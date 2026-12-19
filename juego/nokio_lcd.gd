extends Control
## El cristal del Nokio: un lienzo de 96 × 65 puntos de dos tintas, como el de un teléfono de barra de 2005.
## Se dibuja con primitivas sobre `puntos` (un byte por punto) y `mostrar()` lo pasa a una imagen chica que
## se ve ampliada sin suavizar. El sombreador le pone lo que tiene un cristal de verdad: la rendija entre
## punto y punto, la sombra que cada punto tira sobre el fondo, el punto apagado que se adivina y la luz de
## fondo verde amarillenta, despareja, que se prende con `tocar()` y se apaga sola.
##
## Uso: limpiar(), dibujar (titulo, lista, texto, teclas, icono…) y mostrar(). Las pantallas armadas están en
## nokio_pantallas.gd; el cuerpo y el teclado, en nokio_carcasa.gd. Guía: docs/diseno/NOKIO-ASPECTO.md.
const Fuente = preload("res://nokio_fuente.gd")
const ANCHO := 96
const ALTO := 65
## Puntos de cristal sin matriz alrededor de la zona que dibuja.
const MARGEN := 2
## Alto de un renglón de texto.
const RENGLON := 10
## Paso de una fila de lista: diez puntos de negativo y uno de aire, para que la tilde de una fila no toque
## el negativo de la de arriba y la última no se pegue a las etiquetas.
const FILA := 11
## Dónde va cada cosa: el título arriba, el cuerpo debajo y las etiquetas de las teclas de función abajo.
const Y_TITULO := 0
const Y_CUERPO := 11
const Y_TECLAS := 55
## Renglones que entran en el cuerpo con título y sin él.
const RENGLONES := 4
const RENGLONES_SIN_TITULO := 5
## Aire mínimo entre las etiquetas de las dos teclas de función: con menos se leen como una sola frase.
const AIRE_TECLAS := 10
## Segundos que la luz de fondo queda prendida después de la última tecla, y lo que tarda en irse.
const LUZ_DURA := 9.0
const LUZ_PRENDE := .07
const LUZ_APAGA := .8
## Íconos chicos. Los grandes del menú se dibujan con primitivas en nokio_pantallas.gd.
const ICONOS := {
	"sobre": ["#########", "##.....##", "#.#...#.#", "#..#.#..#", "#...#...#", "#.......#", "#########"],
	"sobre_abierto":
	["....#....", "..##.##..", "##.....##", "#.#...#.#", "#..###..#", "#.......#", "#.......#", "#########"],
	"sobre_enviado": ["#######..", "##...##..", "#.#.#.#..", "#..#..#.#", "#.....###", "#######.#", "........."],
	"lapiz": [".....#.", "....###", "...###.", "..###..", ".###...", ".##....", "#......"],
	"sigue": ["#####", ".###.", "..#.."],
	"antes": ["..#..", ".###.", "#####"],
	"cambia": ["..#..", ".###.", "#####", ".....", "#####", ".###.", "..#.."],
	"antena": ["#.#.#", ".###.", "..#..", "..#..", "..#..", "..#..", "..#.."],
	"pila": [".###.", "#####", "#...#", "#...#", "#...#", "#...#", "#####"],
	"sin_red": ["#.#", ".#.", "#.#"],
	"auricular": [".###.....", "####.....", "###......", "###......", "####..##.", ".########", "..######."],
	"perdida": ["#....", "#...#", "#..#.", "#.#..", "##...", "#####"],
	"candado": [".###.", "#...#", "#...#", "#####", "##.##", "##.##", "#####"],
	"silencio": ["#..#...", ".#.##..", "..#.#..", ".#.#.#.", ".###.#.", "#######", "..##..#"],
	"persona": ["..###..", "..###..", "..###..", ".......", ".#####.", "#######", "#######"],
	"tilde": ["......#", ".....#.", "#...#..", ".#.#...", "..#...."],
	# Sin dibujo: guarda el lugar de la tilde en las filas que no la llevan, para que los nombres queden en columna.
	"hueco": ["......."],
	"alarma": ["#.###.#", ".#...#.", "#..#..#", "#..##.#", "#.....#", ".#...#.", "#.###.#"],
}
const SOMBREADOR := """
shader_type canvas_item;
// El cristal de dos tintas: rendija entre puntos, sombra del punto sobre el reflector y luz de fondo.
uniform sampler2D matriz : filter_nearest;
uniform vec2 puntos = vec2(96.0, 65.0);
uniform float margen = 2.0;
uniform float luz = 0.0;
uniform float ambiente = 1.0;
uniform float corriente = 1.0;
uniform float rendija = 0.17;
uniform vec3 fondo : source_color = vec3(0.50, 0.55, 0.44);
uniform vec3 fondo_luz : source_color = vec3(0.67, 0.80, 0.31);
uniform vec3 tinta : source_color = vec3(0.07, 0.10, 0.08);

float punto(vec2 p) {
	if (p.x < 0.0 || p.y < 0.0 || p.x >= puntos.x || p.y >= puntos.y) {
		return 0.0;
	}
	return texture(matriz, (floor(p) + 0.5) / puntos).r * corriente;
}

void fragment() {
	vec2 p = UV * (puntos + 2.0 * margen) - margen;
	vec2 px = fwidth(p);
	vec2 f = fract(p);
	float adentro = step(0.0, p.x) * step(0.0, p.y) * step(p.x, puntos.x) * step(p.y, puntos.y);
	// Cada punto es un cuadradito: a su izquierda y arriba queda la rendija que lo separa del vecino.
	vec2 lleno = clamp((f - rendija) / px + 0.5, 0.0, 1.0) * clamp((1.0 - f) / px + 0.5, 0.0, 1.0);
	float celda = lleno.x * lleno.y * adentro;
	float prendido = punto(p);
	// Entre dos puntos prendidos la rendija casi se cierra: una zona oscura se ve llena, con una trama fina.
	float izquierda = punto(p - vec2(1.0, 0.0));
	float arriba = punto(p - vec2(0.0, 1.0));
	float esquina = punto(p - vec2(1.0, 1.0));
	vec2 hueco = 1.0 - lleno;
	float puente = max(hueco.x * lleno.y * izquierda, hueco.y * lleno.x * arriba);
	puente = max(puente, hueco.x * hueco.y * izquierda * arriba * esquina) * prendido;
	// El cristal está separado del fondo: cada punto oscuro tira una sombra corrida abajo y a la derecha.
	vec2 ps = p - vec2(0.36, 0.40);
	vec2 fs = fract(ps);
	vec2 ls = clamp((fs - rendija) / px + 0.5, 0.0, 1.0) * clamp((1.0 - fs) / px + 0.5, 0.0, 1.0);
	float sombra = punto(ps) * ls.x * ls.y;
	float claridad = 0.10 + 0.90 * ambiente;
	// La luz de fondo son dos leds a los costados, abajo: no llega pareja.
	vec2 q = (UV - vec2(0.5, 0.58)) * vec2(1.0, 0.8);
	float mancha = 1.0 - 0.75 * dot(q, q);
	vec3 color = mix(fondo * claridad, fondo_luz * mancha, luz * (1.0 - 0.45 * ambiente));
	color *= 1.0 - 0.05 * celda;
	float oscuro = clamp(prendido * celda * 0.95 + puente * 0.62, 0.0, 1.0);
	color *= 1.0 - 0.24 * sombra * (1.0 - 0.45 * luz) * (1.0 - oscuro);
	vec3 negro = tinta * (0.30 + 0.70 * max(claridad, luz));
	color = mix(color, negro, oscuro);
	// El marco tapa un poco de luz en los bordes del cristal.
	vec2 orilla = min(UV, 1.0 - UV) * (puntos + 2.0 * margen);
	color *= mix(0.80, 1.0, smoothstep(0.0, 2.4, min(orilla.x, orilla.y)));
	COLOR = vec4(color, 1.0);
}
"""
static var _sombreador: Shader
## Un byte por punto, de izquierda a derecha y de arriba abajo: 0 apagado, 255 prendido.
var puntos := PackedByteArray()
## Cuántos puntos de monitor mide un punto del cristal (en el lienzo de 1152 × 648).
var escala := 3.0:
	set(valor):
		escala = valor
		size = tamano()
		queue_redraw()
## Luz del lugar, de 0 (monte sin luna) a 1 (de día o bajo los tubos del shop).
var ambiente := 1.0:
	set(valor):
		ambiente = clampf(valor, 0., 1.)
		material.set_shader_parameter("ambiente", ambiente)
## El cristal con corriente. Apagado no muestra nada aunque `puntos` tenga un dibujo.
var encendido := true:
	set(valor):
		encendido = valor
		material.set_shader_parameter("corriente", 1. if encendido else 0.)
## Luz de fondo en este momento, de 0 a 1. La mueve `avanzar()`.
var luz := 0.
var _resta := 0.
var _imagen: Image
var _textura: ImageTexture


func _init():
	puntos.resize(ANCHO * ALTO)
	_imagen = Image.create_from_data(ANCHO, ALTO, false, Image.FORMAT_L8, puntos)
	_textura = ImageTexture.create_from_image(_imagen)
	if _sombreador == null:
		_sombreador = Shader.new()
		_sombreador.code = SOMBREADOR
	var m := ShaderMaterial.new()
	m.shader = _sombreador
	m.set_shader_parameter("puntos", Vector2(ANCHO, ALTO))
	m.set_shader_parameter("margen", float(MARGEN))
	m.set_shader_parameter("matriz", _textura)
	material = m
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = tamano()


## Lo que ocupa el cristal en el lienzo, con su margen sin matriz.
func tamano() -> Vector2:
	return Vector2(ANCHO + 2 * MARGEN, ALTO + 2 * MARGEN) * escala


func _draw():
	draw_texture_rect(_textura, Rect2(Vector2.ZERO, size), false)


func _process(dt: float):
	avanzar(dt)


# --- Luz de fondo -----------------------------------------------------------------------------------


## Una tecla: prende la luz de fondo y vuelve a contar los segundos que le quedan.
func tocar(segundos := LUZ_DURA):
	_resta = segundos


## Apaga la luz ya (al guardar el teléfono, o cuando el aparato se apaga).
func oscurecer():
	_resta = 0.


## Mueve la luz `dt` segundos: sube mientras le queda tiempo y después baja de a poco. La llama `_process`;
## una prueba la puede llamar con el tiempo que quiera.
func avanzar(dt: float):
	var antes := luz
	var sostenida := minf(dt, _resta) if encendido else 0.
	_resta = maxf(0., _resta - dt)
	luz = move_toward(luz, 1., sostenida / LUZ_PRENDE)
	luz = move_toward(luz, 0., (dt - sostenida) / LUZ_APAGA)
	if luz != antes:
		material.set_shader_parameter("luz", luz)


## Fija la luz sin esperar (para una captura o una prueba): `cuanto` de 0 a 1 y los segundos que le quedan.
func fijar_luz(cuanto: float, segundos := 0.):
	luz = clampf(cuanto, 0., 1.)
	_resta = segundos
	material.set_shader_parameter("luz", luz)


# --- Puntos, cajas y líneas -------------------------------------------------------------------------


func limpiar():
	puntos.fill(0)


## Pasa lo dibujado al cristal. Sin esto la pantalla no cambia.
func mostrar():
	_imagen.set_data(ANCHO, ALTO, false, Image.FORMAT_L8, puntos)
	_textura.update(_imagen)
	queue_redraw()


func punto(x: int, y: int, tinta := true):
	if x >= 0 and y >= 0 and x < ANCHO and y < ALTO:
		puntos[y * ANCHO + x] = 255 if tinta else 0


func leer(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < ANCHO and y < ALTO and puntos[y * ANCHO + x] != 0


## Cuántos puntos prendidos hay en un rectángulo (para pruebas).
func contar(x: int, y: int, ancho: int, alto: int) -> int:
	var total := 0
	for b in range(maxi(0, y), mini(ALTO, y + alto)):
		for a in range(maxi(0, x), mini(ANCHO, x + ancho)):
			total += int(puntos[b * ANCHO + a] != 0)
	return total


## Rectángulo lleno.
func caja(x: int, y: int, ancho: int, alto: int, tinta := true):
	var valor := 255 if tinta else 0
	for b in range(maxi(0, y), mini(ALTO, y + alto)):
		for a in range(maxi(0, x), mini(ANCHO, x + ancho)):
			puntos[b * ANCHO + a] = valor


## Rectángulo hueco de un punto de grosor.
func marco(x: int, y: int, ancho: int, alto: int, tinta := true):
	caja(x, y, ancho, 1, tinta)
	caja(x, y + alto - 1, ancho, 1, tinta)
	caja(x, y, 1, alto, tinta)
	caja(x + ancho - 1, y, 1, alto, tinta)


## Da vuelta un rectángulo: lo oscuro pasa a claro. Así se marca el renglón elegido.
func invertir(x: int, y: int, ancho: int, alto: int):
	for b in range(maxi(0, y), mini(ALTO, y + alto)):
		for a in range(maxi(0, x), mini(ANCHO, x + ancho)):
			puntos[b * ANCHO + a] = 255 - puntos[b * ANCHO + a]


func linea(x0: int, y0: int, x1: int, y1: int, tinta := true):
	var dx := absi(x1 - x0)
	var dy := -absi(y1 - y0)
	var sx := 1 if x0 < x1 else -1
	var sy := 1 if y0 < y1 else -1
	var error := dx + dy
	while true:
		punto(x0, y0, tinta)
		if x0 == x1 and y0 == y1:
			break
		var doble := 2 * error
		if doble >= dy:
			error += dy
			x0 += sx
		if doble <= dx:
			error += dx
			y0 += sy


## Óvalo centrado en (cx, cy) con radios rx y ry; lleno o sólo el borde.
func ovalo(cx: float, cy: float, rx: float, ry: float, lleno := true, tinta := true):
	for b in range(floori(cy - ry), ceili(cy + ry) + 1):
		for a in range(floori(cx - rx), ceili(cx + rx) + 1):
			var d := pow((a - cx) / rx, 2.) + pow((b - cy) / ry, 2.)
			var borde := pow((a - cx) / maxf(.5, rx - 1.), 2.) + pow((b - cy) / maxf(.5, ry - 1.), 2.)
			if d <= 1. and (lleno or borde > 1.):
				punto(a, b, tinta)


## Trama de puntos salteados (una raya punteada si el alto es 1).
func trama(x: int, y: int, ancho: int, alto: int, tinta := true):
	for b in range(y, y + alto):
		for a in range(x, x + ancho):
			if (a + b) % 2 == 0:
				punto(a, b, tinta)


# --- Texto ------------------------------------------------------------------------------------------


## Escribe un renglón con la esquina de arriba a la izquierda en (x, y). Devuelve la x donde terminó.
## `gruesa` usa el trazo doble; `tinta` en false escribe en claro (sobre un renglón en negativo);
## `agrandar` multiplica cada punto (2 para el reloj en reposo).
func texto(x: int, y: int, renglon: String, gruesa := false, tinta := true, agrandar := 1) -> int:
	for letra in renglon:
		var glifo := Fuente.glifo(letra, gruesa)
		var filas: PackedInt32Array = glifo[1]
		var ancho: int = glifo[0]
		for f in Fuente.ALTO:
			var bits := filas[f]
			if bits == 0:
				continue
			for c in ancho:
				if bits & (1 << c):
					if agrandar == 1:
						punto(x + c, y + f, tinta)
					else:
						caja(x + c * agrandar, y + f * agrandar, agrandar, agrandar, tinta)
		x += (ancho + Fuente.AIRE) * agrandar
	return x


## Un renglón centrado entre x0 y x1.
func centrado(y: int, renglon: String, gruesa := false, tinta := true, agrandar := 1, x0 := 0, x1 := ANCHO):
	texto(x0 + (x1 - x0 - Fuente.ancho(renglon, gruesa, agrandar)) / 2, y, renglon, gruesa, tinta, agrandar)


## Un renglón que termina en `x` (alineado a la derecha).
func derecha(x: int, y: int, renglon: String, gruesa := false, tinta := true, agrandar := 1):
	texto(x - Fuente.ancho(renglon, gruesa, agrandar), y, renglon, gruesa, tinta, agrandar)


## Varios renglones seguidos, uno cada RENGLON puntos.
func bloque(x: int, y: int, renglones: PackedStringArray, gruesa := false, tinta := true):
	for i in renglones.size():
		texto(x, y + i * RENGLON, renglones[i], gruesa, tinta)


## Parte un texto largo en pantallas de `renglones` renglones, sin cortar palabras. Cada pantalla es un
## PackedStringArray. Una pantalla nunca empieza con un renglón vacío.
static func paginas(mensaje: String, renglones := RENGLONES, gruesa := false, tope := ANCHO - 2) -> Array:
	var hojas := []
	var hoja := PackedStringArray()
	for renglon in Fuente.partir(mensaje, tope, gruesa):
		if hoja.is_empty() and renglon.is_empty() and not hojas.is_empty():
			continue
		hoja.append(renglon)
		if hoja.size() == renglones:
			hojas.append(hoja)
			hoja = PackedStringArray()
	if not hoja.is_empty() or hojas.is_empty():
		hojas.append(hoja)
	return hojas


# --- Piezas de pantalla -----------------------------------------------------------------------------


## El título, arriba a la izquierda y en gruesa, y a la derecha el numerito de posición («3-1», «1/2»).
## `flecha` es un ícono chico que va pegado al numerito, contra el borde: "sigue" (hay más abajo), "antes"
## (se terminó, sólo se vuelve) o "cambia" (para los dos lados).
func titulo(nombre: String, indice := "", flecha := ""):
	var borde := ANCHO - 1
	if ICONOS.has(flecha):
		borde = ANCHO - _ancho_icono(flecha)
		icono(flecha, borde, Y_TITULO + 1 + (8 - ICONOS[flecha].size()) / 2)
		borde -= 1
	if not indice.is_empty():
		derecha(borde, Y_TITULO, indice)
		borde -= Fuente.ancho(indice) + 1
	texto(1, Y_TITULO, Fuente.recortar(nombre, borde - 3, true), true)


## Las etiquetas de las dos teclas de función, en el renglón de abajo y siempre en gruesa: ese renglón no
## cambia de letra de una pantalla a otra. Entre las dos queda AIRE_TECLAS; si no entran se abrevia con
## punto la más larga («Resp.», «Atend.») y, si hace falta, también la otra. Devuelve las dos como
## quedaron escritas.
func teclas(izquierda: String, derecha_ := "") -> PackedStringArray:
	var tope := ANCHO - 2
	if not izquierda.is_empty() and not derecha_.is_empty():
		tope -= AIRE_TECLAS
	var a := Fuente.ancho(izquierda, true)
	var b := Fuente.ancho(derecha_, true)
	if a + b > tope and a >= b:
		izquierda = Fuente.abreviar(izquierda, maxi(tope - b, tope / 2), true)
		derecha_ = Fuente.abreviar(derecha_, tope - Fuente.ancho(izquierda, true), true)
	elif a + b > tope:
		derecha_ = Fuente.abreviar(derecha_, maxi(tope - a, tope / 2), true)
		izquierda = Fuente.abreviar(izquierda, tope - Fuente.ancho(derecha_, true), true)
	texto(1, Y_TECLAS, izquierda, true)
	derecha(ANCHO - 1, Y_TECLAS, derecha_, true)
	return PackedStringArray([izquierda, derecha_])


## Lista de una fila por renglón con la elegida en negativo. Cada fila es un texto o [texto, ícono, dato a
## la derecha]. El dato (una fecha corta) sólo se escribe si el texto entra entero a su lado: el nombre
## manda. `primera` es la fila de arriba: se corre sola para que la elegida quede a la vista, y la función
## devuelve la que usó para que quien llama la recuerde. Si no entran todas dibuja la guía de
## desplazamiento a la derecha.
func lista(filas: Array, elegida: int, primera := 0, y := Y_CUERPO, renglones := RENGLONES) -> int:
	primera = clampi(primera, 0, maxi(0, filas.size() - renglones))
	if elegida < primera:
		primera = elegida
	elif elegida >= primera + renglones:
		primera = elegida - renglones + 1
	var sobra := filas.size() > renglones
	var ancho := ANCHO - (4 if sobra else 0)
	for i in range(primera, mini(filas.size(), primera + renglones)):
		var fila: Array = filas[i] if filas[i] is Array else [filas[i]]
		var fy := y + (i - primera) * FILA
		var claro := i == elegida
		if claro:
			caja(0, fy, ancho, FILA - 1)
		var x := 2
		var tope := ancho - 2
		if fila.size() > 1 and ICONOS.has(fila[1]):
			icono(fila[1], x, fy + (FILA - ICONOS[fila[1]].size()) / 2, not claro)
			x += _ancho_icono(fila[1]) + 2
		var dato := str(fila[2]) if fila.size() > 2 else ""
		if not dato.is_empty() and x + Fuente.ancho(str(fila[0]), true) + 4 + Fuente.ancho(dato, true) <= tope:
			derecha(ancho - 1, fy, dato, true, not claro)
		texto(x, fy, Fuente.recortar(str(fila[0]), tope - x, true), true, not claro)
	if sobra:
		guia(primera, renglones, filas.size(), y, renglones * FILA - 1)
	return primera


## Guía de desplazamiento pegada al borde derecho: una raya punteada y, de dos puntos de ancho, el tramo
## que se está viendo.
func guia(primera: int, visibles: int, total: int, y := Y_CUERPO, alto := RENGLONES * FILA - 1):
	trama(ANCHO - 1, y, 1, alto)
	var largo := maxi(4, alto * visibles / maxi(1, total))
	var corrida := (alto - largo) * primera / maxi(1, total - visibles)
	caja(ANCHO - 2, y + corrida, 2, largo)


## Un ícono chico de ICONOS con la esquina en (x, y).
func icono(nombre: String, x: int, y: int, tinta := true):
	var filas: Array = ICONOS.get(nombre, [])
	for f in filas.size():
		for c in filas[f].length():
			if filas[f][c] == "#":
				punto(x + c, y + f, tinta)


func _ancho_icono(nombre: String) -> int:
	return ICONOS[nombre][0].length() if ICONOS.has(nombre) else 0


## Las rayitas de señal (0 a 4), en escalera contra el borde izquierdo con la antena abajo: chatas, y cada
## una dos puntos más ancha que la de abajo (2, 4, 6 y 8). Sin señal queda la antena con una cruz.
func senal(nivel: int):
	icono("antena", 0, 44)
	for i in clampi(nivel, 0, 4):
		caja(0, 38 - i * 6, 2 + i * 2, 4)
	if nivel <= 0:
		icono("sin_red", 1, 39)


## La carga (0 a 4), la misma escalera espejada contra el borde derecho y con la pila abajo.
func bateria(nivel: int):
	icono("pila", ANCHO - 5, 44)
	for i in clampi(nivel, 0, 4):
		caja(ANCHO - 2 - i * 2, 38 - i * 6, 2 + i * 2, 4)
