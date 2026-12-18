extends SceneTree
## La guía de estilo de copy/textos.md, en lo que se puede medir: las pausas de la caja de diálogo
## (el punto frena más que la coma, el salto de línea más que el punto, «17:15» no frena), ninguna
## línea de charla escrita como bloque, nada de la geografía vieja (Ruta 3, km 412, Azul…), nada
## anacrónico y la tonada cordobesa lejos de las líneas de Nico y de Rocío.
const Copy = preload("res://copy.gd")
const Pantallas = preload("res://pantallas.gd")
## Papeles, relatos, carteles y pantallas: ahí un párrafo largo es parte del objeto, no una charla.
const PAPELES := [
	"libreta.",
	"afueras.",
	"final.",
	"prologo.",
	"portada.",
	"ajustes.",
	"creditos.",
	"turno.relato",
	"chiquito.relato",
	"vigilia.diario"
]
## Lo que ya no existe en El Desvío o no existía en noviembre de 2006.
const VEDADO := (
	"Ruta 3\\b|\\bla tres\\b|[Kk]m 412|[Kk]ilómetro 412|Tres Arroyos|Bahía Blanca|\\bAzul\\b"
	+ "|\\b911\\b|[Cc]aminera|WhatsApp|[Ww]i-?[Ff]i|\\bmail\\b|Quilmes|Para Ti"
)
## Marcas de la tonada del pueblo que un porteño no dice.
const TONADA := "culiado|qué hacé'|¿vistes\\?"
var fallos := 0


func _initialize():
	call_deferred("ejecutar")


func verificar(ok: bool, nombre: String):
	if ok:
		return
	fallos += 1
	printerr("FALLÓ  ", nombre)


func pausa(t: String, signo: int) -> float:
	return Pantallas._pausa(t, signo)


func revisar_pausas():
	var frase := "Pará, Nico. Despacio… ¿Qué?\nNada."
	var coma := pausa(frase, frase.find(","))
	var punto := pausa(frase, frase.find("."))
	var suspensivos := pausa(frase, frase.find("…"))
	var salto := pausa(frase, frase.find("\n"))
	verificar(coma > 0.0, "la coma respira")
	verificar(punto > coma, "el punto frena más que la coma")
	verificar(suspensivos > punto, "los suspensivos frenan más que el punto")
	verificar(salto > suspensivos, "el salto de línea es la pausa más larga")
	verificar(pausa(frase, frase.find("?")) == punto, "la pregunta frena como el punto")
	# Signos en medio de un dato no frenan.
	var dato := "A las 17:15 cargó $ 1,89 el litro."
	verificar(pausa(dato, dato.find(":")) == 0.0, "la hora no frena")
	verificar(pausa(dato, dato.find(",")) == 0.0, "los centavos no frenan")
	# La raya del principio no frena; las comillas pasan la pausa del signo que cierran.
	var raya := "—Gracias, pibe."
	verificar(pausa(raya, 0) == 0.0, "la raya de diálogo no frena")
	var cita := "Dijo «Seguí derecho.» y se fue."
	verificar(pausa(cita, cita.find("»")) == 0.0 or pausa(cita, cita.find(".")) == 0.0, "una sola pausa por cita")
	verificar(pausa(cita, cita.find("»")) + pausa(cita, cita.find(".")) == punto, "la cita cierra como un punto")
	# Dos saltos seguidos (un párrafo) cobran una sola vez.
	var parrafo := "Uno.\n\nDos."
	verificar(pausa(parrafo, 5) == 0.0, "el segundo salto no suma")


func es_papel(clave: String) -> bool:
	if clave.ends_with("_nota"):
		return true
	for p in PAPELES:
		if clave.begins_with(p):
			return true
	return false


func revisar_textos():
	var textos := Copy.leer()
	verificar(textos.size() > 1500, "se leyó el guion")
	var vedado := RegEx.create_from_string(VEDADO)
	var tonada := RegEx.create_from_string(TONADA)
	var tres_puntos := RegEx.create_from_string("(?<!\\.)\\.\\.\\.(?!\\.)")
	var oracion := RegEx.create_from_string("[.?!…](?=\\s|$)")
	for clave in textos:
		var t: String = textos[clave]
		var m := vedado.search(t)
		verificar(m == null, "%s nombra «%s»" % [clave, m.get_string() if m else ""])
		verificar(tres_puntos.search(t) == null, "%s usa tres puntos en vez de «…»" % clave)
		if ".nico_" in clave or "pasado.rocio" in clave:
			verificar(tonada.search(t) == null, "%s: Nico y Rocío hablan porteño" % clave)
		if es_papel(clave):
			continue
		for linea in t.split("\n"):
			var largo := linea.length() > 150 and oracion.search_all(linea).size() >= 3
			verificar(not largo, "%s se lee como un bloque: cortá la línea" % clave)


func ejecutar():
	revisar_pausas()
	revisar_textos()
	print("prueba_estilo: ", "OK" if fallos == 0 else "%d fallos" % fallos)
	quit(0 if fallos == 0 else 1)
