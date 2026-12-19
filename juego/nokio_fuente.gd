extends RefCounted
## La letra del Nokio: una fuente de mapa de bits propia, dibujada acá abajo punto por punto. No es la de
## ningún teléfono real: toma la convención de la época (caja de cinco puntos de ancho por siete de alto,
## minúsculas de cinco, trazo de un punto) y nada más. Tiene ñ, tildes, ü, ¿ y ¡.
##
## Cada hoja es [nombres, dibujo]: los nombres separados por un espacio y, abajo, diez filas con un bloque de
## «#» y «.» por letra, en el mismo orden. La fila 0 es de las tildes de las mayúsculas, las filas 1 a 7 son
## la altura de una mayúscula, las minúsculas van de la 3 a la 7 y las que bajan (g, j, p, q, y) llegan a la
## 9. El ancho de cada letra es el de su bloque. Para corregir una letra se retocan sus puntos acá.
##
## La gruesa no se dibuja: sale de la fina corriendo cada trazo un punto a la derecha (ver `_engrosar`), salvo
## las pocas de HOJAS_GRUESAS, que corridas quedaban demasiado anchas o con los palos pegados (la m se leía
## como dos n).
const ALTO := 10
## Fila donde apoyan las letras: de ahí para abajo sólo bajan g, j, p, q, y, la coma y el guion bajo.
const BASE := 8
## Columnas vacías entre letra y letra.
const AIRE := 1
## Los que no pueden ir escritos en la fila de nombres.
const NOMBRES := {"esp": " ", "barra_inv": "\\", "comillas": '"'}
## Signos que se dibujan con el glifo de otro.
## Las que no quedan delante del punto de una abreviatura.
const VOCALES := "aeiouáéíóúüAEIOUÁÉÍÓÚÜ "
const IGUALES := {"“": '"', "”": '"', "‘": "'", "’": "'", "´": "'", "º": "°", "\t": " "}
const HOJAS := [
	[
		"A B C D E F G H I J K L M N O P",
		"""
..... ..... ..... ..... .... .... ..... ..... ... .... ..... .... ..... ..... ..... .....
..#.. ####. .###. ###.. #### #### .###. #...# ### ..## #...# #... #...# #...# .###. ####.
.#.#. #...# #...# #..#. #... #... #...# #...# .#. ...# #..#. #... ##.## ##..# #...# #...#
#...# #...# #.... #...# #... #... #.... #...# .#. ...# #.#.. #... #.#.# #.#.# #...# #...#
#...# ####. #.... #...# ###. ###. #.### ##### .#. ...# ##... #... #.#.# #.#.# #...# ####.
##### #...# #.... #...# #... #... #...# #...# .#. ...# #.#.. #... #...# #..## #...# #....
#...# #...# #...# #..#. #... #... #...# #...# .#. #..# #..#. #... #...# #...# #...# #....
#...# ####. .###. ###.. #### #... .###. #...# ### .##. #...# #### #...# #...# .###. #....
..... ..... ..... ..... .... .... ..... ..... ... .... ..... .... ..... ..... ..... .....
..... ..... ..... ..... .... .... ..... ..... ... .... ..... .... ..... ..... ..... .....
"""
	],
	[
		"Q R S T U V W X Y Z Á É Í Ó Ú Ü",
		"""
..... ..... ..... ..... ..... ..... ..... ..... ..... ..... ...#. ..#. ..# ...#. ...#. .#.#.
.###. ####. .###. ##### #...# #...# #...# #...# #...# ##### ..#.. .#.. .#. ..#.. ..#.. .....
#...# #...# #...# ..#.. #...# #...# #...# #...# #...# ....# .#.#. #### ### .###. #...# #...#
#...# #...# #.... ..#.. #...# #...# #...# .#.#. .#.#. ...#. #...# #... .#. #...# #...# #...#
#...# ####. .###. ..#.. #...# #...# #.#.# ..#.. ..#.. ..#.. #...# ###. .#. #...# #...# #...#
#.#.# #.#.. ....# ..#.. #...# .#.#. #.#.# .#.#. ..#.. .#... ##### #... .#. #...# #...# #...#
#..#. #..#. #...# ..#.. #...# .#.#. ##.## #...# ..#.. #.... #...# #... .#. #...# #...# #...#
.##.# #...# .###. ..#.. .###. ..#.. #...# #...# ..#.. ##### #...# #### ### .###. .###. .###.
..... ..... ..... ..... ..... ..... ..... ..... ..... ..... ..... .... ... ..... ..... .....
..... ..... ..... ..... ..... ..... ..... ..... ..... ..... ..... .... ... ..... ..... .....
"""
	],
	[
		"Ñ a b c d e f g h i j k l m n o",
		"""
.###. ..... ..... .... ..... ..... .... ..... ..... . ... .... .. ..... ..... .....
..... ..... #.... .... ....# ..... ..## ..... #.... # ..# #... #. ..... ..... .....
#...# ..... #.... .... ....# ..... .#.. ..... #.... . ... #... #. ..... ..... .....
##..# .###. ####. .### .#### .###. ###. .#### ####. # ..# #..# #. ##.#. #.##. .###.
#.#.# ....# #...# #... #...# #...# .#.. #...# #...# # ..# #.#. #. #.#.# ##..# #...#
#..## .#### #...# #... #...# ##### .#.. #...# #...# # ..# ##.. #. #.#.# #...# #...#
#...# #...# #...# #... #...# #.... .#.. #...# #...# # ..# #.#. #. #.#.# #...# #...#
#...# .#### ####. .### .#### .###. .#.. .#### #...# # ..# #..# .# #.#.# #...# .###.
..... ..... ..... .... ..... ..... .... ....# ..... . ..# .... .. ..... ..... .....
..... ..... ..... .... ..... ..... .... .###. ..... . ##. .... .. ..... ..... .....
"""
	],
	[
		"p q r s t u v w x y z á é í ó ú",
		"""
..... ..... .... .... .... ..... ..... ..... ..... ..... .... ...#. ...#. ..# ...#. ...#.
..... ..... .... .... .#.. ..... ..... ..... ..... ..... .... ..#.. ..#.. .#. ..#.. ..#..
..... ..... .... .... .#.. ..... ..... ..... ..... ..... .... ..... ..... ... ..... .....
####. .#### #.## .### ###. #...# #...# #...# #...# #...# #### .###. .###. .#. .###. #...#
#...# #...# ##.. #... .#.. #...# #...# #...# .#.#. #...# ..#. ....# #...# .#. #...# #...#
#...# #...# #... .##. .#.. #...# #...# #.#.# ..#.. #...# .#.. .#### ##### .#. #...# #...#
#...# #...# #... ...# .#.. #..## .#.#. #.#.# .#.#. #...# #... #...# #.... .#. #...# #..##
####. .#### #... ###. ..## .##.# ..#.. .#.#. #...# .#### #### .#### .###. .#. .###. .##.#
#.... ....# .... .... .... ..... ..... ..... ..... ....# .... ..... ..... ... ..... .....
#.... ....# .... .... .... ..... ..... ..... ..... .###. .... ..... ..... ... ..... .....
"""
	],
	[
		"ü ñ 0 1 2 3 4 5 6 7 8 9 esp . , :",
		"""
..... .##.# .... ..... ..... ..... ..... ..... ..... ..... ..... ..... ... . .. .
.#.#. #.##. .##. ..#.. .###. .###. ...#. ##### ..##. ##### .###. .###. ... . .. .
..... ..... #..# .##.. #...# #...# ..##. #.... .#... ....# #...# #...# ... . .. .
#...# #.##. #..# ..#.. ....# ....# .#.#. ####. #.... ...#. #...# #...# ... . .. #
#...# ##..# #..# ..#.. ...#. ..##. #..#. ....# ####. ..#.. .###. .#### ... . .. .
#...# #...# #..# ..#.. ..#.. ....# ##### ....# #...# ..#.. #...# ....# ... . .. .
#..## #...# #..# ..#.. .#... #...# ...#. #...# #...# .#... #...# ...#. ... . .. #
.##.# #...# .##. .###. ##### .###. ...#. .###. .###. .#... .###. .##.. ... # .# .
..... ..... .... ..... ..... ..... ..... ..... ..... ..... ..... ..... ... . #. .
..... ..... .... ..... ..... ..... ..... ..... ..... ..... ..... ..... ... . .. .
"""
	],
	[
		"; ! ¡ ? ¿ - – — _ + * / barra_inv ( ) [",
		"""
.. . . .... .... ... .... ...... ..... ..... ..... .... .... .. .. ..
.. # . .##. .... ... .... ...... ..... ..... ..... ...# #... .# #. ##
.. # . #..# .... ... .... ...... ..... ..#.. #.#.# ...# #... #. .# #.
.# # # ...# ..#. ... .... ...... ..... ..#.. .###. ..#. .#.. #. .# #.
.. # . ..#. .... ### #### ###### ..... ##### #.#.# ..#. .#.. #. .# #.
.. # # .#.. ..#. ... .... ...... ..... ..#.. ..... .#.. ..#. #. .# #.
.. . # .... .#.. ... .... ...... ..... ..#.. ..... .#.. ..#. #. .# #.
.# # # .#.. #... ... .... ...... ..... ..... ..... #... ...# .# #. ##
#. . # .... #..# ... .... ...... ##### ..... ..... .... .... .. .. ..
.. . # .... .##. ... .... ...... ..... ..... ..... .... .... .. .. ..
"""
	],
	[
		"] { } comillas ' # $ % & @ = < > « » ·",
		"""
.. ... ... ... . ..... ..... ..... ..... ..... .... ... ... ..... ..... .
## .## ##. #.# # ..... ..#.. ##..# .##.. .###. .... ... ... ..... ..... .
.# .#. .#. #.# # .#.#. .#### ##.#. #..#. #...# .... ..# #.. ..... ..... .
.# .#. .#. ... . ##### #.#.. ...#. #.#.. #.### #### .#. .#. ..#.# #.#.. .
.# #.. ..# ... . .#.#. .###. ..#.. .#... #.#.# .... #.. ..# .#.#. .#.#. #
.# .#. .#. ... . ##### ..#.# .#... #.#.# #.### #### .#. .#. #.#.. ..#.# .
.# .#. .#. ... . .#.#. ####. .#.## #..#. #.... .... ..# #.. .#.#. .#.#. .
## .## ##. ... . ..... ..#.. #..## .##.# .###. .... ... ... ..#.# #.#.. .
.. ... ... ... . ..... ..... ..... ..... ..... .... ... ... ..... ..... .
.. ... ... ... . ..... ..... ..... ..... ..... .... ... ... ..... ..... .
"""
	],
	[
		"… ° | ~ ^ ` ← → ↑ ↓",
		"""
..... ... . ..... ... .. ..... ..... ..... .....
..... .#. # ..... .#. #. ..... ..... ..... .....
..... #.# # ..... #.# .# ..#.. ..#.. ..#.. ..#..
..... .#. # .#... ... .. .#... ...#. .###. ..#..
..... ... # #.#.# ... .. ##### ##### #.#.# #.#.#
..... ... # ...#. ... .. .#... ...#. ..#.. .###.
..... ... # ..... ... .. ..#.. ..#.. ..#.. ..#..
#.#.# ... # ..... ... .. ..... ..... ..... .....
..... ... . ..... ... .. ..... ..... ..... .....
..... ... . ..... ... .. ..... ..... ..... .....
"""
	],
]
## Las gruesas que se dibujan a mano porque corridas quedan demasiado anchas o se empastan: ninguna pasa de
## siete puntos. Mismo formato que HOJAS.
const HOJAS_GRUESAS := [
	[
		"M N W Ñ m w A Á",
		"""
....... ....... ....... .#####. ....... ....... ...... ...##.
##...## ##...## ##...## ....... ....... ....... ..##.. ..##..
###.### ###..## ##...## ##...## ....... ....... .####. .####.
####### ####.## ##...## ###..## ###.##. ##...## ##..## ##..##
##.#.## ##.#### ##.#.## ####.## ##.#.## ##...## ##..## ##..##
##...## ##..### ####### ##.#### ##.#.## ##.#.## ###### ######
##...## ##...## ###.### ##..### ##.#.## ##.#.## ##..## ##..##
##...## ##...## ##...## ##...## ##.#.## .##.##. ##..## ##..##
....... ....... ....... ....... ....... ....... ...... ......
....... ....... ....... ....... ....... ....... ...... ......
"""
	],
	[
		"G K Q R n ñ r u ú ü 4",
		"""
...... ...... ....... ...... ...... .##.## ..... ...... ...##. ...... ......
.####. ##..## .####.. #####. ...... ##.##. ..... ...... ..##.. ##..## ...##.
##..## ##.##. ##..##. ##..## ...... ...... ..... ...... ...... ...... ..###.
##.... ####.. ##..##. ##..## #####. #####. ##.## ##..## ##..## ##..## .####.
##.### ###... ##..##. #####. ##..## ##..## ####. ##..## ##..## ##..## ##.##.
##..## ####.. ##.###. ##.##. ##..## ##..## ##... ##..## ##..## ##..## ######
##..## ##.##. ##..##. ##..## ##..## ##..## ##... ##..## ##..## ##..## ...##.
.####. ##..## .###.## ##..## ##..## ##..## ##... .##### .##### .##### ...##.
...... ...... ....... ...... ...... ...... ..... ...... ...... ...... ......
...... ...... ....... ...... ...... ...... ..... ...... ...... ...... ......
"""
	],
]
static var _fina := {}
static var _gruesa := {}


static func _cargar():
	if not _fina.is_empty():
		return
	_leer(HOJAS, _fina)
	for letra in _fina:
		_gruesa[letra] = _engrosar(_fina[letra][0], _fina[letra][1])
	_leer(HOJAS_GRUESAS, _gruesa)
	# El espacio duro se dibuja como un espacio.
	_fina[char(160)] = _fina[" "]
	_gruesa[char(160)] = _gruesa[" "]


static func _leer(hojas: Array, tabla: Dictionary):
	for hoja in hojas:
		var nombres: PackedStringArray = hoja[0].split(" ")
		var filas: PackedStringArray = hoja[1].strip_edges().split("\n")
		assert(filas.size() == ALTO, "hoja con %d filas: %s" % [filas.size(), hoja[0]])
		var bloques := []
		for fila in filas:
			bloques.append(fila.split(" ", false))
			assert(bloques[-1].size() == nombres.size(), "fila despareja en la hoja " + hoja[0])
		for i in nombres.size():
			var ancho_letra: int = bloques[0][i].length()
			var puntos := PackedInt32Array()
			for f in ALTO:
				var bloque: String = bloques[f][i]
				assert(bloque.length() == ancho_letra, "ancho desparejo en " + nombres[i])
				var bits := 0
				for c in ancho_letra:
					if bloque[c] == "#":
						bits |= 1 << c
				puntos.append(bits)
			tabla[NOMBRES.get(nombres[i], nombres[i])] = [ancho_letra, puntos]


## La gruesa de una letra: cada trazo se corre un punto a la derecha. Donde dos trazos están a un punto de
## distancia (la m, la M, el #), esa columna se duplica antes para que el hueco no se tape.
static func _engrosar(ancho_letra: int, puntos: PackedInt32Array) -> Array:
	var tinta := 0
	for bits in puntos:
		tinta |= bits
	if tinta == 0:
		return [ancho_letra, puntos]
	var doble := []
	for c in ancho_letra:
		var hueco := false
		if c > 0 and c < ancho_letra - 1:
			for bits in puntos:
				if bits & (1 << (c - 1)) and not bits & (1 << c) and bits & (1 << (c + 1)):
					hueco = true
		doble.append(hueco)
	var gordos := PackedInt32Array()
	var nuevo := 0
	for bits in puntos:
		var fila := 0
		nuevo = 0
		for c in ancho_letra:
			for vez in 2 if doble[c] else 1:
				if bits & (1 << c):
					fila |= 1 << nuevo
				nuevo += 1
		gordos.append(fila | fila << 1)
	return [nuevo + 1, gordos]


## El glifo de una letra: [ancho, filas], cada fila con un bit por columna (el bit 0 es la de la izquierda).
## Si la letra no está dibujada devuelve el cuadradito de «falta».
static func glifo(letra: String, gruesa := false) -> Array:
	_cargar()
	var tabla := _gruesa if gruesa else _fina
	letra = IGUALES.get(letra, letra)
	if tabla.has(letra):
		return tabla[letra]
	return [5, PackedInt32Array([0, 31, 17, 17, 17, 17, 17, 31, 0, 0])]


static func tiene(letra: String) -> bool:
	_cargar()
	return _fina.has(IGUALES.get(letra, letra))


## Las letras de un texto que la fuente no sabe dibujar, sin repetir. Los saltos de línea no cuentan.
static func faltantes(texto: String) -> String:
	var faltan := ""
	for letra in texto:
		if letra != "\n" and not tiene(letra) and letra not in faltan:
			faltan += letra
	return faltan


## Todo lo que está dibujado, para la hoja de muestra y la prueba.
static func letras() -> Array:
	_cargar()
	return _fina.keys()


## Ancho en puntos de un renglón (sin saltos de línea).
static func ancho(texto: String, gruesa := false, escala := 1) -> int:
	var total := 0
	for letra in texto:
		total += (int(glifo(letra, gruesa)[0]) + AIRE) * escala
	return maxi(0, total - AIRE * escala)


## Parte un texto en renglones que entren en `tope` puntos. Corta en los espacios y respeta los saltos de
## línea; una palabra sólo se parte si sola no entra en un renglón.
static func partir(texto: String, tope: int, gruesa := false) -> PackedStringArray:
	var renglones := PackedStringArray()
	for parrafo in texto.split("\n"):
		var renglon := ""
		for palabra in parrafo.split(" ", false):
			var prueba := palabra if renglon.is_empty() else renglon + " " + palabra
			if ancho(prueba, gruesa) <= tope:
				renglon = prueba
				continue
			if not renglon.is_empty():
				renglones.append(renglon)
			renglon = palabra
			while ancho(renglon, gruesa) > tope:
				var entran := 1
				while entran < renglon.length() and ancho(renglon.left(entran + 1), gruesa) <= tope:
					entran += 1
				renglones.append(renglon.left(entran))
				renglon = renglon.substr(entran)
		renglones.append(renglon)
	return renglones


## Acorta un renglón para que entre en `tope` puntos, con puntos suspensivos al final.
static func recortar(texto: String, tope: int, gruesa := false) -> String:
	if ancho(texto, gruesa) <= tope:
		return texto
	while not texto.is_empty() and ancho(texto + "…", gruesa) > tope:
		texto = texto.left(-1)
	return texto.strip_edges(false, true) + "…"


## Abrevia una etiqueta para que entre en `tope` puntos, como lo hacían esos teléfonos: las primeras letras
## y un punto («Selec.», «Resp.», «Atend.»). Arranca en cinco letras, va sacando y no deja una vocal delante
## del punto. Si ya entra la devuelve entera.
static func abreviar(texto: String, tope: int, gruesa := false) -> String:
	if ancho(texto, gruesa) <= tope:
		return texto
	for letras in range(mini(5, texto.length() - 1), 0, -1):
		var corto := texto.left(letras)
		while corto.length() > 1 and corto[-1] in VOCALES:
			corto = corto.left(-1)
		if ancho(corto + ".", gruesa) <= tope:
			return corto + "."
	return texto.left(1)
