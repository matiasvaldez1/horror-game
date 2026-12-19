extends SceneTree
## La guía de estilo de copy/textos.md, en lo que se puede medir: las pausas de la caja de diálogo
## (el punto frena más que la coma, el salto de línea más que el punto, «17:15» no frena), ninguna
## línea de charla escrita como bloque, nada de la geografía vieja (Ruta 3, km 412, Azul…), nada
## anacrónico, ninguno de los nombres que la campaña retiró y la tonada cordobesa lejos de las líneas de
## los porteños (Nico, Julián y Camila).
const Copy = preload("res://copy.gd")
const Pantallas = preload("res://pantallas.gd")
## Papeles, relatos, carteles y pantallas: ahí un párrafo largo es parte del objeto, no una charla.
## Un SMS de 160 caracteres, el hilo, un cierre de día, lo que dice Julián de corrido, la tele y el volante
## también pasan del tope de una línea de charla.
const PAPELES := [
	"libreta.",
	"afueras.",
	"final.",
	"prologo.",
	"portada.",
	"ajustes.",
	"creditos.",
	"sms.",
	"hilo.",
	"cierre.",
	"julian.",
	"tele.",
	"viernes.volante"
]
## Lo que no existe en El Tala o no existía en noviembre de 2006.
const VEDADO := (
	"Ruta 3\\b|\\bla tres\\b|[Kk]m 412|[Kk]ilómetro 412|Tres Arroyos|Bahía Blanca|\\bAzul\\b"
	+ "|\\b911\\b|[Cc]aminera|WhatsApp|[Ww]i-?[Ff]i|\\bmail\\b|Quilmes|Para Ti"
)
## Textos de fuera de la ficción: hablan de hoy, no de 2006 (la línea de ayuda nombra el 911).
const DE_HOY := ["ayuda.linea"]
## Un SMS no pasa de esto. Los de ella llevan tildes y llegan partidos: eso lo muestra la hoja de lectura.
const SMS := 160
## Los nombres que la campaña retiró (docs/diseno/NICO.md): la ex anterior, la hermana, los dos prestamistas
## y el hombre de la camioneta. Van partidos para que este archivo no los lleve escritos de corrido.
const RETIRADOS := ["Roc" + "[ií]o", "Ver" + "o", "Rus" + "o", "Galleg" + "o", "Bet" + "o"]
## Marcas de la tonada del pueblo que un porteño no dice.
const TONADA := "culiado|qué hacé'|¿vistes\\?"
## Claves de quienes hablan porteño: lo que dice Nico, lo que dice Julián y lo que escribió Camila.
const PORTENOS := [".nico_", "julian.", "hilo."]
## Cuántos textos tiene que haber, por lo menos. Bajó con el corte de la trama vieja: vuelve a subir cuando
## el guion nuevo esté volcado (paquete de cierre).
const PISO := 1000
var fallos := 0


func _initialize():
	call_deferred("ejecutar")


func verificar(ok: bool, nombre: String):
	if ok:
		return
	fallos += 1
	printerr("FALLÓ  ", nombre)


func pausa(t: String, signo: int) -> float:
	return Pantallas.pausa(t, signo)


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
	verificar(textos.size() > PISO, "se leyó el guion")
	var vedado := RegEx.create_from_string(VEDADO)
	var retirados := RegEx.create_from_string("(?i)\\b(" + "|".join(RETIRADOS) + ")\\b")
	var tonada := RegEx.create_from_string(TONADA)
	var tres_puntos := RegEx.create_from_string("(?<!\\.)\\.\\.\\.(?!\\.)")
	var oracion := RegEx.create_from_string("[.?!…](?=\\s|$)")
	for clave in textos:
		var t: String = textos[clave]
		var m := vedado.search(t) if clave not in DE_HOY else null
		verificar(m == null, "%s nombra «%s»" % [clave, m.get_string() if m else ""])
		if clave.begins_with("sms."):
			verificar(t.length() <= SMS, "%s tiene %d caracteres: un SMS no pasa de %d" % [clave, t.length(), SMS])
		verificar(tres_puntos.search(t) == null, "%s usa tres puntos en vez de «…»" % clave)
		var nombre := retirados.search(t)
		verificar(nombre == null, "%s nombra a «%s», que ya no existe" % [clave, nombre.get_string() if nombre else ""])
		if PORTENOS.any(func(p): return p in clave):
			verificar(tonada.search(t) == null, "%s: un porteño no habla con tonada" % clave)
		if es_papel(clave):
			continue
		for linea in t.split("\n"):
			var largo := linea.length() > 150 and oracion.search_all(linea).size() >= 3
			verificar(not largo, "%s se lee como un bloque: cortá la línea" % clave)


## El hilo de Cami, cuando el guion lo traiga: los mensajes de Nico entran en un SMS y no llevan tildes;
## cada mensaje tiene quién y hora, y el que marca el corte de la lectura existe.
func revisar_hilo():
	var textos := Copy.leer()
	var datos = load("res://bandeja_datos.gd")
	verificar(datos.CAMI.recibidos == 10 and datos.CAMI.enviados == 17, "el hilo cuenta 10 recibidos y 17 enviados")
	if not textos.has(datos.CAMI.hilo):
		return
	var cabeza := RegEx.create_from_string("^(\\S.*?)  (\\d{1,2}:\\d{2})$")
	var tildes := RegEx.create_from_string("[áéíóúÁÉÍÓÚ¿¡]")
	var yo: String = textos.get("movi.yo", "")
	var dia := ""
	var suyos := 0
	var de_ella := 0
	var corte := false
	for parrafo in textos[datos.CAMI.hilo].split("\n\n", false):
		var renglones: PackedStringArray = parrafo.strip_edges().split("\n")
		var m := cabeza.search(renglones[0])
		if m == null or renglones.size() < 2:
			dia = renglones[0].strip_edges()
			continue
		var cuerpo := " ".join(renglones.slice(1))
		var marca := dia.get_slice(" ", dia.get_slice_count(" ") - 1) + " " + m.get_string(2)
		corte = corte or marca == datos.CAMI.corte
		if m.get_string(1) == yo:
			suyos += 1
			verificar(
				cuerpo.length() <= SMS, "hilo, %s: el mensaje de Nico tiene %d caracteres" % [marca, cuerpo.length()]
			)
			verificar(tildes.search(cuerpo) == null, "hilo, %s: Nico escribe sin tildes ni signos de apertura" % marca)
		else:
			de_ella += 1
	verificar(corte, "el hilo tiene el mensaje del corte (%s)" % datos.CAMI.corte)
	verificar(
		suyos == datos.CAMI.enviados,
		"el hilo trae %d mensajes de Nico y la cuenta dice %d" % [suyos, datos.CAMI.enviados]
	)
	verificar(
		de_ella == datos.CAMI.recibidos,
		"el hilo trae %d mensajes de ella y la cuenta dice %d" % [de_ella, datos.CAMI.recibidos]
	)


func ejecutar():
	revisar_pausas()
	revisar_textos()
	revisar_hilo()
	print("prueba_estilo: ", "OK" if fallos == 0 else "%d fallos" % fallos)
	quit(0 if fallos == 0 else 1)
