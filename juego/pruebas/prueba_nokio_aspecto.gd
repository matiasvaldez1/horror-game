extends SceneTree
## El kit de aspecto del Nokio (nokio_fuente.gd, nokio_lcd.gd, nokio_pantallas.gd y nokio_carcasa.gd), sin el
## juego: la letra sabe dibujar todo lo que el guion le pide al celular, un texto largo se parte en pantallas
## sin cortar palabras, la lista marca la fila elegida en negativo, las etiquetas de las teclas van siempre en
## gruesa y separadas, la señal hace escalera, la luz de fondo se prende con una tecla y se apaga sola, las
## teclas se hunden y se encuentran con el puntero, y el kit no deja nodos colgados.
const Copy = preload("res://copy.gd")
const Fuente = preload("res://nokio_fuente.gd")
const Lcd = preload("res://nokio_lcd.gd")
const Pantallas = preload("res://nokio_pantallas.gd")
const Carcasa = preload("res://nokio_carcasa.gd")
## Las claves del guion que se leen en el aparato: el aparato, los mensajes y el hilo.
const DEL_CELULAR := ["movi.", "sms.", "hilo.", "nico.ahora_no"]
## Lo que la interfaz necesita aunque hoy ningún texto lo use.
const OBLIGADAS := "abcdefghijklmnñopqrstuvwxyzABCDEFGHIJKLMNÑOPQRSTUVWXYZ0123456789áéíóúüÁÉÍÓÚÜ¿?¡!.,:;-/()*#+…"
const LARGO := (
	"Ya hable con Sergio. Te espera mañana a la tarde. No le dije nada de la plata. Prende el telefono hijo."
	+ "\nTe llame cuatro veces hoy. Empezas mañana no? Avisame como te fue. Abrigate que alla refresca de noche."
)
var fallos := 0


func _initialize():
	call_deferred("ejecutar")


func verificar(ok: bool, nombre: String):
	if ok:
		return
	fallos += 1
	printerr("FALLÓ  ", nombre)


func revisar_letra():
	verificar(Fuente.faltantes(OBLIGADAS).is_empty(), "a la letra le falta «%s»" % Fuente.faltantes(OBLIGADAS))
	var textos := Copy.leer()
	var variable := RegEx.create_from_string("\\{[a-z_]+\\}")
	var leidos := 0
	for clave in textos:
		if not DEL_CELULAR.any(func(prefijo): return clave.begins_with(prefijo)):
			continue
		leidos += 1
		var faltan := Fuente.faltantes(variable.sub(textos[clave], "", true))
		verificar(faltan.is_empty(), "%s usa «%s», que la letra no tiene" % [clave, faltan])
	verificar(leidos >= 30, "se leyeron los textos del celular (%d)" % leidos)
	for nombre in Copy.TECLAS.values():
		verificar(Fuente.faltantes(nombre).is_empty(), "la letra no puede escribir la tecla «%s»" % nombre)
	# Cada letra tiene dibujo, entra en la caja y la gruesa no es más angosta que la fina.
	for letra in Fuente.letras():
		var fina := Fuente.glifo(letra)
		var gruesa := Fuente.glifo(letra, true)
		var tinta := 0
		for fila in fina[1]:
			tinta |= fila
			verificar(fila < 1 << int(fina[0]), "«%s» tiene puntos fuera de su ancho" % letra)
		verificar(fina[1].size() == Fuente.ALTO, "«%s» tiene %d filas" % [letra, fina[1].size()])
		verificar(tinta != 0 or letra in [" ", char(160)], "«%s» no tiene dibujo" % letra)
		verificar(int(fina[0]) >= 1 and int(fina[0]) <= 6, "«%s» mide %d de ancho" % [letra, fina[0]])
		verificar(
			int(gruesa[0]) >= int(fina[0]) and int(gruesa[0]) <= 9, "la gruesa de «%s» mide %d" % [letra, gruesa[0]]
		)
	# Las letras y los números gruesos no pasan de siete puntos: más anchos no entran trece por renglón.
	for letra in "abcdefghijklmnñopqrstuvwxyzABCDEFGHIJKLMNÑOPQRSTUVWXYZ0123456789áéíóúü":
		verificar(int(Fuente.glifo(letra, true)[0]) <= 7, "la gruesa de «%s» pasa de siete puntos" % letra)
	# La m gruesa tiene tres palos separados (se leía «Manná»); la n, dos.
	verificar(_palos("m", true) == 3 and _palos("n", true) == 2, "la m gruesa tiene tres palos y la n dos")
	verificar(_palos("m", false) == 3 and _palos("w", true) >= 2, "la m fina y la w gruesa no se empastan")
	verificar(Fuente.ancho("m", true) < Fuente.ancho("nn", true), "una m gruesa ocupa menos que dos n")
	# La A termina en punta (con techo plano era una R sin pata) y el cero es más angosto que la O.
	for gruesa in [false, true]:
		var a := Fuente.glifo("A", gruesa)
		var o := Fuente.glifo("O", gruesa)
		verificar(_puntos(a[1][1]) < _puntos(o[1][1]), "la A termina en punta (gruesa: %s)" % gruesa)
		verificar(a[1][1] != Fuente.glifo("R", gruesa)[1][1], "la A no arranca como la R (gruesa: %s)" % gruesa)
		verificar(int(Fuente.glifo("0", gruesa)[0]) < int(o[0]), "el cero es más angosto que la O")
	verificar(Fuente.glifo("D")[1] != Fuente.glifo("O")[1], "la D no es una O")
	# Las abreviaturas de las etiquetas: primeras letras y punto, sin vocal delante del punto.
	verificar(Fuente.abreviar("Responder", 40, true) == "Resp.", "Responder se abrevia Resp.")
	verificar(Fuente.abreviar("Atender", 40, true) == "Atend.", "Atender se abrevia Atend.")
	verificar(Fuente.abreviar("Leer", 40, true) == "Leer", "lo que entra no se abrevia")
	verificar(Fuente.ancho(Fuente.abreviar("Seleccionar", 30, true), true) <= 30, "la abreviatura entra en el tope")
	verificar(not Fuente.tiene("☎"), "una letra sin dibujo se informa como faltante")
	verificar(Fuente.glifo("☎")[0] == 5, "lo que falta se dibuja como un cuadradito")
	verificar(Fuente.glifo("ñ") != Fuente.glifo("n"), "la ñ no es una n")
	verificar(Fuente.glifo("á") != Fuente.glifo("a"), "la á lleva tilde")
	verificar(Fuente.ancho("Mamá", true) > Fuente.ancho("Mamá"), "la gruesa ocupa más que la fina")
	verificar(Fuente.ancho("") == 0 and Fuente.ancho("i") == 1, "el ancho no cuenta aire de más")
	var corto := Fuente.recortar("Cami perdoname. Yo no q", 60, true)
	verificar(corto.ends_with("…") and Fuente.ancho(corto, true) <= 60, "recortar entra en el tope: " + corto)


## Cuántos palos tiene una letra: los tramos de tinta de su fila de apoyo.
func _palos(letra: String, gruesa: bool) -> int:
	var glifo := Fuente.glifo(letra, gruesa)
	var fila: int = glifo[1][Fuente.BASE - 1]
	var palos := 0
	for c in int(glifo[0]):
		if fila & (1 << c) and (c == 0 or not fila & (1 << (c - 1))):
			palos += 1
	return palos


func _puntos(fila: int) -> int:
	var cuenta := 0
	while fila > 0:
		cuenta += fila & 1
		fila >>= 1
	return cuenta


## El hueco más ancho sin tinta entre la primera y la última columna pintada de una franja del cristal.
func _hueco(lcd, y: int, alto: int) -> int:
	var mayor := 0
	var vacias := 0
	var empezo := false
	for x in Lcd.ANCHO:
		if lcd.contar(x, y, 1, alto) > 0:
			if empezo:
				mayor = maxi(mayor, vacias)
			empezo = true
			vacias = 0
		else:
			vacias += 1
	return mayor


func revisar_partido():
	for gruesa in [false, true]:
		var hojas := Lcd.paginas(LARGO, Lcd.RENGLONES, gruesa)
		verificar(hojas.size() >= 3, "un mensaje largo ocupa varias pantallas (%d)" % hojas.size())
		var juntas := PackedStringArray()
		for hoja in hojas:
			verificar(hoja.size() <= Lcd.RENGLONES, "una pantalla tiene %d renglones" % hoja.size())
			verificar(not hoja[0].is_empty(), "una pantalla empieza con un renglón vacío")
			for renglon in hoja:
				verificar(Fuente.ancho(renglon, gruesa) <= Lcd.ANCHO - 2, "no entra: «%s»" % renglon)
				verificar(renglon == renglon.strip_edges(), "sobran espacios: «%s»" % renglon)
				juntas.append_array(renglon.split(" ", false))
		var palabras := LARGO.replace("\n", " ").split(" ", false)
		verificar(juntas == palabras, "las palabras salen enteras y en orden (gruesa: %s)" % gruesa)
		var renglones := Fuente.partir(LARGO, Lcd.ANCHO - 2, gruesa)
		var por_renglon := float(LARGO.length()) / renglones.size()
		verificar(gruesa or por_renglon >= 12., "en fina entran pocas letras por renglón (%.1f)" % por_renglon)
	verificar(Fuente.partir("uno\ndos", 90) == PackedStringArray(["uno", "dos"]), "el salto de línea se respeta")
	verificar(Fuente.partir("uno\n\ndos", 90).size() == 3, "un renglón en blanco del mensaje se conserva")
	# Una palabra que sola no entra es lo único que se parte, y no pierde letras.
	var largas := Fuente.partir("ok Supercalifragilisticoespialidoso fin", 60)
	verificar(
		largas.size() >= 3 and largas[0] == "ok" and largas[-1].ends_with("fin"), "la palabra larga se parte sola"
	)
	verificar("".join(largas).replace(" ", "") == "okSupercalifragilisticoespialidosofin", "no se pierden letras")
	verificar(Lcd.paginas("").size() == 1, "un mensaje vacío es una pantalla vacía")


func revisar_lista(lcd):
	var filas := ["Mamá", ["Cami (3)", "sobre"], "Julián", "Sergio", ["Casilla", "sobre_abierto", "9/11"], "Aviso"]
	lcd.limpiar()
	var primera: int = lcd.lista(filas, 0)
	verificar(primera == 0, "la lista empieza arriba")
	var ancho: int = Lcd.ANCHO - 4
	var llena := ancho * Lcd.FILA
	verificar(lcd.contar(0, Lcd.Y_CUERPO, ancho, Lcd.FILA) > llena * .6, "la fila elegida va en negativo")
	verificar(lcd.contar(0, Lcd.Y_CUERPO, ancho, Lcd.FILA) < llena, "en la fila elegida se lee el texto")
	for i in range(1, Lcd.RENGLONES):
		var prendidos: int = lcd.contar(0, Lcd.Y_CUERPO + i * Lcd.FILA, ancho, Lcd.FILA)
		verificar(prendidos > 0 and prendidos < llena * .4, "la fila %d no está elegida" % i)
	verificar(lcd.contar(Lcd.ANCHO - 3, Lcd.Y_CUERPO, 3, 44) > 0, "si no entran todas se dibuja la guía")
	lcd.limpiar()
	primera = lcd.lista(filas, 5)
	verificar(primera == 2, "la lista se corre para mostrar la elegida (%d)" % primera)
	var ultima: int = Lcd.Y_CUERPO + 3 * Lcd.FILA
	verificar(lcd.contar(0, ultima, ancho, Lcd.FILA) > llena * .6, "la elegida queda en la última fila")
	verificar(lcd.contar(0, Lcd.Y_CUERPO, ancho, Lcd.FILA) < llena * .4, "la de arriba ya no está marcada")
	lcd.limpiar()
	verificar(lcd.lista(filas, 3, primera) == 2, "subir dentro de lo visible no corre la lista")
	lcd.limpiar()
	lcd.lista(["Mamá", "Sergio"], 1)
	verificar(lcd.contar(Lcd.ANCHO - 3, Lcd.Y_CUERPO, 3, Lcd.FILA) == 0, "si entran todas no hay guía")
	verificar(
		lcd.contar(0, Lcd.Y_CUERPO + Lcd.FILA, Lcd.ANCHO, Lcd.FILA) > Lcd.ANCHO * Lcd.FILA * .6,
		"sin guía el negativo llega al borde"
	)
	# Las piezas no se pisan: el título arriba, el cuerpo en el medio y las teclas abajo.
	lcd.limpiar()
	lcd.titulo("Mensajes", "1-1")
	verificar(lcd.contar(0, Lcd.Y_CUERPO, Lcd.ANCHO, Lcd.ALTO) == 0, "el título no baja al cuerpo")
	verificar(lcd.contar(Lcd.ANCHO - 20, 0, 20, 10) > 0, "el numerito va arriba a la derecha")
	lcd.limpiar()
	lcd.titulo("Mamá", "1/2", "sigue")
	var con_flecha: int = lcd.contar(Lcd.ANCHO - 5, 0, 5, 10)
	verificar(con_flecha > 0, "la flecha de sigue va arriba, pegada al contador")
	verificar(lcd.contar(0, Lcd.Y_CUERPO, Lcd.ANCHO, Lcd.ALTO) == 0, "y no baja al cuerpo ni a las teclas")
	lcd.limpiar()
	lcd.teclas("Elegir", "Atrás")
	verificar(lcd.contar(0, 0, Lcd.ANCHO, Lcd.Y_TECLAS) == 0, "las teclas de función no suben al cuerpo")
	verificar(
		lcd.contar(0, Lcd.Y_TECLAS, 30, 10) > 0 and lcd.contar(66, Lcd.Y_TECLAS, 30, 10) > 0, "van las dos etiquetas"
	)
	# El renglón de abajo va siempre en gruesa: lo que no entra se abrevia, no se afina, y queda aire entre
	# las dos para que no se lean como una frase.
	for par in [
		["Responder", "Atrás"], ["Atender", "Cortar"], ["Usar número de la agenda", "Atrás"], ["Ok", "Seleccionar"]
	]:
		lcd.limpiar()
		var puestas: PackedStringArray = lcd.teclas(par[0], par[1])
		var tinta: int = lcd.contar(0, Lcd.Y_TECLAS, Lcd.ANCHO, 10)
		lcd.limpiar()
		lcd.texto(1, Lcd.Y_TECLAS, puestas[0], true)
		lcd.derecha(Lcd.ANCHO - 1, Lcd.Y_TECLAS, puestas[1], true)
		verificar(
			tinta == lcd.contar(0, Lcd.Y_TECLAS, Lcd.ANCHO, 10), "«%s» y «%s» van en gruesa" % [puestas[0], puestas[1]]
		)
		verificar(
			_hueco(lcd, Lcd.Y_TECLAS, 10) >= Lcd.AIRE_TECLAS, "entre «%s» y «%s» queda aire" % [puestas[0], puestas[1]]
		)
		var largo := Fuente.ancho(puestas[0], true) + Fuente.ancho(puestas[1], true)
		verificar(largo + Lcd.AIRE_TECLAS <= Lcd.ANCHO - 2, "«%s» y «%s» entran" % [puestas[0], puestas[1]])
	verificar(lcd.teclas("Responder", "Atrás")[0] == "Resp.", "Responder y Atrás no entran: se abrevia con punto")
	verificar(lcd.teclas("Leer", "Atrás") == PackedStringArray(["Leer", "Atrás"]), "lo que entra queda entero")
	# Entre la última fila de una lista y las etiquetas quedan dos puntos libres.
	lcd.limpiar()
	lcd.lista(filas, 3)
	lcd.teclas("Leer", "Salir")
	verificar(lcd.contar(0, Lcd.Y_TECLAS - 1, Lcd.ANCHO - 4, 2) == 0, "la última fila no se pega a las etiquetas")
	verificar(lcd.contar(0, Lcd.Y_TECLAS - 2, Lcd.ANCHO - 4, 1) > 0, "la última fila elegida llega hasta ahí")
	# El dato de la derecha cede: si el nombre no entra entero a su lado, no se escribe.
	lcd.limpiar()
	lcd.lista([["Número privado", "", "13/11"]], -1)
	var sin_dato: int = lcd.contar(0, Lcd.Y_CUERPO, Lcd.ANCHO, Lcd.FILA)
	lcd.limpiar()
	lcd.lista(["Número privado"], -1)
	verificar(sin_dato == lcd.contar(0, Lcd.Y_CUERPO, Lcd.ANCHO, Lcd.FILA), "un nombre largo le gana a la fecha")
	lcd.limpiar()
	lcd.lista([["Mamá", "sobre", "13/11"]], -1)
	verificar(lcd.contar(60, Lcd.Y_CUERPO, 36, Lcd.FILA) > 0, "con un nombre corto la fecha se escribe")
	# La señal y la carga hacen escalera: cada raya dos puntos más ancha que la de abajo.
	lcd.limpiar()
	lcd.senal(4)
	lcd.bateria(4)
	for i in 4:
		var y: int = 38 - i * 6
		verificar(lcd.contar(0, y, 12, 4) == (2 + i * 2) * 4, "la raya %d de señal mide %d de ancho" % [i, 2 + i * 2])
		verificar(lcd.contar(Lcd.ANCHO - 12, y, 12, 4) == (2 + i * 2) * 4, "la raya %d de carga, espejada" % i)
		verificar(lcd.contar(0, y + 4, 12, 2) == 0, "entre raya y raya queda aire")
	lcd.limpiar()
	lcd.senal(2)
	verificar(lcd.contar(0, 20, 12, 10) == 0 and lcd.contar(0, 32, 12, 4) == 16, "con dos rayas faltan las de arriba")
	lcd.limpiar()
	verificar(lcd.contar(0, 0, Lcd.ANCHO, Lcd.ALTO) == 0, "limpiar deja el cristal en blanco")
	lcd.punto(-1, 0)
	lcd.punto(Lcd.ANCHO, Lcd.ALTO)
	lcd.caja(90, 60, 30, 30)
	verificar(lcd.contar(0, 0, Lcd.ANCHO, Lcd.ALTO) == 30, "lo que cae fuera del cristal se recorta")
	lcd.invertir(0, 0, Lcd.ANCHO, Lcd.ALTO)
	verificar(lcd.contar(0, 0, Lcd.ANCHO, Lcd.ALTO) == Lcd.ANCHO * Lcd.ALTO - 30, "invertir da vuelta los puntos")


func revisar_pantallas(lcd):
	# Cada pantalla armada dibuja algo, con datos y sin ellos, y no deja el cristal apagado.
	var armadas := {
		"encendiendo": func(): Pantallas.encendiendo(lcd, "N O K I O", .5),
		"reposo": func(): Pantallas.reposo(lcd, {"operador": "AUSTRAL", "hora": "18:00", "senal": 2, "bateria": 3}),
		"menu": func(): Pantallas.menu(lcd, {"titulo": "Mensajes", "icono": "mensajes", "total": 8}),
		"lista": func(): Pantallas.lista(lcd, {"titulo": "Mensajes", "filas": ["Mamá", "Cami (3)"], "elegida": 1}),
		"lista vacía": func(): Pantallas.lista(lcd, {"titulo": "Perdidas", "vacio": "Sin registros"}),
		"leer": func(): Pantallas.leer(lcd, {"de": "Mamá", "texto": LARGO, "pagina": 1, "izquierda": "Responder"}),
		"escribir": func(): Pantallas.escribir(lcd, {"texto": "Cami perdoname. Yo no q", "opciones": 2}),
		"aviso": func(): Pantallas.aviso(lcd, {"texto": "Batería baja", "icono": "pila_baja"}),
		"llamada": func(): Pantallas.llamada(lcd, {"quien": "Número privado", "estado": "llama", "cuadro": 1}),
		"viborita":
		func(): Pantallas.vibora(lcd, {"cuerpo": [Vector2i(3, 3), Vector2i(2, 3)], "comida": Vector2i(9, 9)}),
		"perdiste": func(): Pantallas.vibora(lcd, {"cuerpo": [Vector2i(3, 3)], "fin": "Perdiste", "izquierda": "Otra"}),
	}
	for nombre in armadas:
		armadas[nombre].call()
		verificar(lcd.encendido and lcd.contar(0, 0, Lcd.ANCHO, Lcd.ALTO) > 20, "la pantalla «%s» dibuja" % nombre)
	Pantallas.reposo(lcd, {})
	Pantallas.menu(lcd, {})
	Pantallas.lista(lcd, {})
	Pantallas.leer(lcd, {})
	Pantallas.escribir(lcd, {})
	Pantallas.aviso(lcd, {})
	Pantallas.llamada(lcd, {})
	Pantallas.vibora(lcd, {})
	for dibujo in ["mensajes", "enviados", "borradores", "contactos", "perdidas", "linterna", "tono", "viborita"]:
		lcd.limpiar()
		Pantallas.dibujo(lcd, dibujo, 46, 32)
		verificar(lcd.contar(20, 12, 56, 42) > 40, "el dibujo «%s» del menú existe" % dibujo)
		verificar(lcd.contar(0, 0, Lcd.ANCHO, 12) == 0, "el dibujo «%s» no pisa el título" % dibujo)
		verificar(lcd.contar(0, Lcd.Y_TECLAS, Lcd.ANCHO, 10) == 0, "el dibujo «%s» no pisa las teclas" % dibujo)
	var hojas := Pantallas.leer(lcd, {"de": "Mamá", "texto": LARGO, "pagina": 99})
	verificar(hojas == Lcd.paginas(LARGO).size(), "leer devuelve cuántas pantallas tiene el mensaje")
	verificar(lcd.contar(Lcd.ANCHO - 5, 0, 5, 10) > 0, "la última pantalla lleva la flecha de volver, arriba")
	verificar(lcd.contar(30, Lcd.Y_TECLAS - 5, 36, 5) == 0, "entre el texto y las etiquetas no hay flecha")
	Pantallas.leer(lcd, {"de": "Mamá", "texto": "Ok", "pagina": 0})
	verificar(lcd.contar(Lcd.ANCHO - 12, 0, 12, 10) == 0, "un mensaje de una pantalla no lleva flecha ni contador")
	# La fecha va al final: no le saca un renglón a la primera pantalla ni suma una si en la última hay lugar.
	var sms := "Ya hable con Sergio. Te espera mañana a la tarde. No le dije nada de la plata. Prende el telefono hijo."
	Pantallas.leer(lcd, {"de": "Mamá", "texto": sms, "pagina": 0})
	var primera: PackedByteArray = lcd.puntos.duplicate()
	var con_fecha := Pantallas.leer(lcd, {"de": "Mamá", "texto": sms, "fecha": "12/11 18:15", "pagina": 0})
	verificar(lcd.puntos == primera, "con fecha, la primera pantalla del mensaje no cambia")
	verificar(con_fecha == Lcd.paginas(sms).size(), "la fecha no suma una pantalla si en la última hay lugar")
	Pantallas.leer(lcd, {"de": "Mamá", "texto": sms, "pagina": 1})
	var ultima: int = lcd.contar(0, Lcd.Y_CUERPO, Lcd.ANCHO, 40)
	Pantallas.leer(lcd, {"de": "Mamá", "texto": sms, "fecha": "12/11 18:15", "pagina": 1})
	verificar(lcd.contar(0, Lcd.Y_CUERPO, Lcd.ANCHO, 40) > ultima, "la fecha se lee al final del mensaje")
	var lleno := "uno\ndos\ntres\ncuatro"
	verificar(Pantallas.leer(lcd, {"texto": lleno, "fecha": "12/11 18:15"}) == 2, "si no hay lugar, la fecha va aparte")
	var rotulada := {"texto": "uno\ndos\ntres", "fecha": "12/11 18:15", "enviado": "Enviado:"}
	verificar(Pantallas.leer(lcd, rotulada) == 1, "el rótulo de la fecha no suma una pantalla")
	# En reposo las marcas van en hilera arriba a la izquierda y el medio queda para el reloj y la fecha.
	Pantallas.reposo(lcd, {"operador": "AUSTRAL", "hora": "18:00", "fecha": "mar 14-11", "marcas": ["sobre"]})
	verificar(lcd.contar(0, 0, 9, 9) > 10, "el sobrecito va arriba a la izquierda")
	verificar(lcd.contar(12, 43, 72, 11) == 0, "debajo de la fecha no queda ninguna marca")
	Pantallas.reposo(lcd, {"operador": "AUSTRAL", "hora": "18:00", "fecha": "mar 14-11"})
	verificar(lcd.contar(0, 0, 9, 9) == 0, "sin mensajes nuevos no hay sobrecito")
	# El borrador que se escribe solo: con más letras a la vista hay más tinta.
	Pantallas.escribir(lcd, {"texto": "Cami perdoname. Yo no quise", "letras": 23, "cursor": false})
	var antes: int = lcd.contar(0, Lcd.Y_CUERPO, Lcd.ANCHO, 40)
	Pantallas.escribir(lcd, {"texto": "Cami perdoname. Yo no quise", "letras": 27, "cursor": false})
	verificar(lcd.contar(0, Lcd.Y_CUERPO, Lcd.ANCHO, 40) > antes, "el borrador avanza letra por letra")
	# Lo que el aparato agrega a un mensaje (de quién es un número) va en negativo: el renglón queda lleno.
	var aviso := {"de": "Aviso", "texto": "011 4555-0162\n→ Mamá\n7 llamadas", "negativos": ["→ Mamá"]}
	Pantallas.leer(lcd, aviso)
	var negativo: int = lcd.contar(0, Lcd.Y_CUERPO + Lcd.RENGLON, Fuente.ancho("→ Mamá", true) + 4, Lcd.RENGLON - 1)
	aviso.erase("negativos")
	Pantallas.leer(lcd, aviso)
	var escrito: int = lcd.contar(0, Lcd.Y_CUERPO + Lcd.RENGLON, Fuente.ancho("→ Mamá", true) + 4, Lcd.RENGLON - 1)
	verificar(
		negativo > escrito * 2, "el renglón en negativo tiene más tinta que escrito (%d y %d)" % [negativo, escrito]
	)
	verificar(Pantallas.cuantas(aviso) == 1, "cuantas() dice las pantallas sin dibujar")
	verificar(Pantallas.cuantas({"texto": LARGO}) == Pantallas.leer(lcd, {"texto": LARGO}), "y coincide con leer()")
	# La respuesta tachada: se lee, con una raya por el medio de cada renglón y sin cursor.
	var tachada := {"texto": "Fui yo.", "opcion": 2, "opciones": 3, "tachada": true}
	Pantallas.escribir(lcd, tachada)
	verificar(
		lcd.contar(0, Lcd.Y_CUERPO + 5, Lcd.ANCHO, 1) >= Fuente.ancho("Fui yo."), "la raya cruza el renglón tachado"
	)
	verificar(lcd.contar(0, Lcd.Y_CUERPO + Lcd.RENGLON, Lcd.ANCHO, Lcd.RENGLON) == 0, "y no raya los renglones vacíos")
	tachada.tachada = false
	Pantallas.escribir(lcd, tachada)
	verificar(lcd.contar(0, Lcd.Y_CUERPO + 5, Lcd.ANCHO, 1) < Fuente.ancho("Fui yo."), "sin tachar no hay raya")
	# El borrador guardado: lo escrito arriba y, contra la derecha, el rótulo y la fecha en los dos renglones
	# de abajo. Si lo escrito crece, la fecha cede antes de tapar el texto.
	var guardado := {"para": "Para: Cami", "texto": "Cami perdoname. Yo no q", "rotulo": "Guardado"}
	guardado.fecha = "09/11/06 21:52"
	Pantallas.borrador(lcd, guardado)
	var abajo: int = Lcd.Y_CUERPO + 2 * Lcd.RENGLON
	verificar(lcd.contar(0, abajo, 20, 2 * Lcd.RENGLON) == 0, "el rótulo y la fecha van contra la derecha")
	verificar(lcd.contar(40, abajo, 56, Lcd.RENGLON) > 20, "el rótulo, en el tercer renglón")
	verificar(lcd.contar(20, abajo + Lcd.RENGLON, 76, Lcd.RENGLON) > 40, "y la fecha, en el cuarto")
	guardado.texto = "Cami perdoname. Yo no quise hacerte nada de eso, te lo juro por mi vieja"
	Pantallas.borrador(lcd, guardado)
	verificar(lcd.contar(0, abajo + Lcd.RENGLON, 20, Lcd.RENGLON) > 0, "un borrador largo ocupa los cuatro renglones")
	# El lugar de la tilde: una fila sin tilde deja su hueco y los nombres quedan en columna.
	lcd.limpiar()
	lcd.lista([["Clásico", "tilde"], ["Campanita", "hueco"]], 0)
	var con_tilde := 0
	var con_hueco := 0
	for x in Lcd.ANCHO:
		if con_hueco == 0 and lcd.contar(x, Lcd.Y_CUERPO + Lcd.FILA, 1, Lcd.FILA - 1) > 0:
			con_hueco = x
	lcd.limpiar()
	lcd.lista([["Clásico", "hueco"], ["Campanita", "tilde"]], 1)
	for x in Lcd.ANCHO:
		if con_tilde == 0 and lcd.contar(x, Lcd.Y_CUERPO, 1, Lcd.FILA - 1) > 0:
			con_tilde = x
	verificar(con_hueco == 11 and con_tilde == 11, "los nombres arrancan en la misma columna (%d)" % con_hueco)
	Pantallas.apagado(lcd)
	verificar(not lcd.encendido and lcd.contar(0, 0, Lcd.ANCHO, Lcd.ALTO) == 0, "apagado no muestra nada")


func revisar_luz(nokio):
	var lcd = nokio.lcd
	Pantallas.reposo(lcd, {})
	lcd.fijar_luz(0.)
	verificar(lcd.luz == 0., "la luz de fondo arranca apagada")
	lcd.tocar()
	lcd.avanzar(.2)
	verificar(lcd.luz == 1., "una tecla prende la luz de fondo")
	lcd.avanzar(Lcd.LUZ_DURA - 1.)
	verificar(lcd.luz == 1., "la luz sigue prendida mientras dura")
	lcd.tocar()
	lcd.avanzar(Lcd.LUZ_DURA - 1.)
	verificar(lcd.luz == 1., "otra tecla vuelve a contar el tiempo")
	lcd.avanzar(1.2)
	verificar(lcd.luz < 1. and lcd.luz > 0., "al vencer se va apagando de a poco (%.2f)" % lcd.luz)
	lcd.avanzar(Lcd.LUZ_APAGA)
	verificar(lcd.luz == 0., "la luz de fondo se apaga sola")
	lcd.avanzar(30.)
	verificar(lcd.luz == 0., "y queda apagada")
	nokio.apretar("5")
	verificar(nokio._hundidas.has("5"), "la tecla apretada se hunde")
	nokio._process(.05)
	lcd.avanzar(.2)
	verificar(lcd.luz == 1., "apretar una tecla del cuerpo prende la luz")
	verificar(nokio._hundidas.has("5"), "la tecla sigue hundida un instante")
	nokio._process(Carcasa.HUNDE)
	verificar(nokio._hundidas.is_empty(), "la tecla vuelve a subir sola")
	Pantallas.apagado(lcd)
	lcd.avanzar(Lcd.LUZ_APAGA + .1)
	verificar(lcd.luz == 0., "apagar el aparato apaga la luz")
	lcd.tocar()
	lcd.avanzar(.5)
	verificar(lcd.luz == 0., "apagado, una tecla no prende la luz")
	# El puntero encuentra cada tecla donde está dibujada, a cualquier escala.
	for escala in [3., 1.8]:
		nokio.escala = escala
		var cuerpo: Vector2 = Vector2(Carcasa.ANCHO, Carcasa.ALTO) * escala
		verificar(nokio.size.distance_to(cuerpo) < 1., "el cuerpo sigue la escala")
		verificar(lcd.size.distance_to(lcd.tamano()) < 1. and lcd.escala == escala, "el cristal sigue al cuerpo")
		var vistas := {}
		for i in Carcasa.NUMEROS.size():
			var id: String = nokio.tecla_en(nokio._numero(i).get_center() * escala)
			verificar(id == Carcasa.NUMEROS[i][0], "la tecla %s se encuentra (dio «%s»)" % [Carcasa.NUMEROS[i][0], id])
			vistas[id] = true
		for f in Carcasa.FUNCIONES:
			var id: String = nokio.tecla_en(Rect2(f[1], f[2], f[3], f[4]).get_center() * escala)
			verificar(id == f[0], "la tecla %s se encuentra" % f[0])
			vistas[id] = true
		var centro := Carcasa.NAVEGAR.get_center()
		for par in [
			["arriba", Vector2.UP], ["abajo", Vector2.DOWN], ["izquierda", Vector2.LEFT], ["derecha", Vector2.RIGHT]
		]:
			verificar(nokio.tecla_en((centro + par[1] * 14.) * escala) == par[0], "navegar hacia " + par[0])
			vistas[par[0]] = true
		verificar(vistas.size() == 20, "son veinte teclas distintas (%d)" % vistas.size())
		# La de navegar es una almohadilla sin botón en el medio: el centro también es de una dirección.
		verificar(
			nokio.tecla_en((centro + Vector2(.5, -1.)) * escala) == "arriba", "el medio de navegar no es otra tecla"
		)
		verificar(nokio.tecla_en(Carcasa.CRISTAL * escala + Vector2(20, 20)) == "", "el cristal no es una tecla")
		verificar(nokio.tecla_en(Vector2(-5, -5)) == "", "fuera del cuerpo no hay tecla")
	nokio.encuadrar()
	verificar(nokio.position.y >= 0. and nokio.position.y + nokio.size.y <= 648., "a 1,8 el teléfono entra entero")
	nokio.escala = 3.
	nokio.encuadrar()
	verificar(
		nokio.position.y > 0. and nokio.position.y + nokio.size.y > 648., "a 3 queda cortado abajo, cerca de la cara"
	)
	# El borde del lienzo cae en un hueco entre filas: no parte ninguna tecla.
	var corte: float = (648. - nokio.position.y) / nokio.escala
	var vistas_enteras := 0
	for i in Carcasa.NUMEROS.size():
		var tecla: Rect2 = nokio._numero(i).grow(2.)
		verificar(
			tecla.end.y <= corte or tecla.position.y >= corte, "el cuadro parte la tecla %s" % Carcasa.NUMEROS[i][0]
		)
		vistas_enteras += int(tecla.end.y <= corte)
	verificar(vistas_enteras == 3, "a 3 se ve entera la primera fila de números (%d teclas)" % vistas_enteras)
	verificar(Carcasa.NAVEGAR.end.y < corte, "y la tecla de navegar")
	# Las filas del teclado hacen curva: la del medio va más abajo y las de los costados giran.
	verificar(nokio._centro_numero(1).y > nokio._centro_numero(0).y, "la tecla del medio va más abajo")
	verificar(is_equal_approx(nokio._centro_numero(0).y, nokio._centro_numero(2).y), "los costados van a la par")
	verificar(nokio._giro_numero(0) == -nokio._giro_numero(2) and nokio._giro_numero(1) == 0., "los costados giran")
	verificar(nokio._tamano_numero(10).x < nokio._tamano_numero(1).x, "la fila de abajo es más angosta")
	var cristal := Rect2(nokio.position + lcd.position, lcd.size)
	verificar(Rect2(0, 0, 1152, 648).encloses(cristal), "el cristal queda entero dentro del lienzo")
	verificar(Lcd.ANCHO * Lcd.ALTO * 9. < 1152. * 648. * .09, "el cristal es chico: menos de una décima del lienzo")
	nokio.tapa = "no existe"
	verificar(nokio.tapa == "azul", "una tapa desconocida vuelve a la de fábrica")
	nokio.marca = "N O K I O"
	verificar(nokio.marca == "NOKIO", "la marca se imprime sin los espacios del guion")
	nokio.ambiente = .1
	verificar(lcd.ambiente == .1, "la luz del lugar llega al cristal")


func revisar_nodos():
	var colgados := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	var en_arbol := root.get_child_count()
	var suelto = Carcasa.new()
	verificar(
		Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) > colgados, "sin árbol, el kit cuenta como suelto"
	)
	suelto.free()
	verificar(
		Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) == colgados, "liberar el cuerpo libera el cristal"
	)
	var nokio = Carcasa.new()
	root.add_child(nokio)
	var lcd = nokio.lcd
	verificar(lcd.get_parent() == nokio and nokio.get_child_count() == 2, "el cuerpo lleva el cristal y el vidrio")
	revisar_lista(lcd)
	revisar_pantallas(lcd)
	revisar_luz(nokio)
	for i in 3:
		await process_frame
	nokio.queue_free()
	for i in 3:
		await process_frame
	verificar(not is_instance_valid(nokio) and not is_instance_valid(lcd), "al cerrar no queda el cristal")
	verificar(root.get_child_count() == en_arbol, "el árbol queda como estaba")
	verificar(
		Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) == colgados, "el kit no deja nodos colgados"
	)


func ejecutar():
	revisar_letra()
	revisar_partido()
	await revisar_nodos()
	print("prueba_nokio_aspecto: ", "OK" if fallos == 0 else "%d fallos" % fallos)
	quit(0 if fallos == 0 else 1)
