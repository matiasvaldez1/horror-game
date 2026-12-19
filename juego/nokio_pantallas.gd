extends RefCounted
## Las pantallas del Nokio, armadas con las primitivas de nokio_lcd.gd. Cada función limpia el cristal, dibuja
## una pantalla entera y la muestra. No guardan estado ni leen el guion: los textos y los datos llegan en un
## diccionario, así que quien llama (celular.gd) sigue siendo el dueño de la lógica y de Copy.t.
## Qué llamar para cada pantalla: docs/diseno/NOKIO-ASPECTO.md.
const Lcd = preload("res://nokio_lcd.gd")
const Fuente = preload("res://nokio_fuente.gd")
## El tablero de la viborita que entra entero con celdas de cuatro puntos.
const VIBORA_COLUMNAS := 23
const VIBORA_FILAS := 13


## El aparato apagado: el cristal sin corriente y sin luz.
static func apagado(lcd):
	lcd.limpiar()
	lcd.encendido = false
	lcd.oscurecer()
	lcd.mostrar()


## El arranque: una antena que busca red y va sumando rayitas, con la marca chica debajo. Es un dibujo
## propio: ningún fabricante arrancaba así. `avance` va de 0 a 1.
static func encendiendo(lcd, marca: String, avance: float):
	_empezar(lcd)
	var rayas := clampi(int(avance * 5.), 0, 4)
	# El mástil con sus tres varillas.
	lcd.caja(28, 12, 2, 30)
	for i in 9:
		lcd.caja(19 + i, 9 + i, 2, 2)
		lcd.caja(37 - i, 9 + i, 2, 2)
	lcd.caja(24, 42, 10, 2)
	# Las rayitas: las que faltan quedan marcadas con una trama.
	for i in 4:
		var alto := 6 + i * 7
		var x := 43 + i * 10
		if i < rayas:
			lcd.caja(x, 44 - alto, 7, alto)
		else:
			lcd.trama(x, 44 - alto, 7, alto)
	var nombre := marca.replace(" ", "")
	lcd.centrado(46, nombre.left(1) + nombre.substr(1).to_lower(), true)
	lcd.mostrar()


## En reposo: las marcas en hilera arriba a la izquierda (el sobrecito del mensaje nuevo), el operador a su
## lado, el reloj grande y la fecha en el medio, la señal a un costado y la carga al otro.
## d: operador, hora, fecha, senal (0-4), bateria (0-4), marcas (íconos chicos: "sobre", "silencio",
## "candado", "alarma"), izquierda y derecha (etiquetas de las teclas de función).
static func reposo(lcd, d: Dictionary):
	_empezar(lcd)
	lcd.senal(d.get("senal", 0))
	lcd.bateria(d.get("bateria", 4))
	var x := 0
	for marca in d.get("marcas", []):
		lcd.icono(marca, x, 1)
		x += lcd._ancho_icono(marca) + 2
	# El operador va centrado en el cristal si las marcas lo dejan; si no, en lo que queda a su derecha.
	var operador: String = d.get("operador", "")
	var libre := Lcd.ANCHO - 2 * x
	if Fuente.ancho(operador, true) > libre:
		libre = Lcd.ANCHO - x
		operador = Fuente.recortar(operador, libre, true)
		lcd.centrado(0, operador, true, true, 1, x, Lcd.ANCHO)
	else:
		lcd.centrado(0, operador, true)
	lcd.centrado(13, d.get("hora", ""), true, true, 2, 9, 87)
	lcd.centrado(34, d.get("fecha", ""), false, true, 1, 9, 87)
	lcd.teclas(d.get("izquierda", ""), d.get("derecha", ""))
	lcd.mostrar()


## El menú principal, de a una opción por pantalla: el nombre arriba, el numerito de posición a la derecha,
## el dibujo en el medio y la guía de desplazamiento.
## d: titulo, icono (ver `dibujo`), posicion (desde 0), total, izquierda, derecha.
static func menu(lcd, d: Dictionary):
	_empezar(lcd)
	var posicion: int = d.get("posicion", 0)
	lcd.titulo(d.get("titulo", ""), str(posicion + 1))
	dibujo(lcd, d.get("icono", ""), 46, 32)
	lcd.guia(posicion, 1, d.get("total", 1), 12, 40)
	lcd.teclas(d.get("izquierda", ""), d.get("derecha", ""))
	lcd.mostrar()


## Una lista con título: la bandeja, los borradores, la agenda, los tonos. Devuelve la primera fila visible
## para guardarla y pasarla la próxima vez.
## d: titulo, indice («1-2»), filas (texto o [texto, ícono, dato a la derecha]), elegida, primera, vacio
## (lo que dice si no hay filas), izquierda, derecha.
static func lista(lcd, d: Dictionary) -> int:
	_empezar(lcd)
	lcd.titulo(d.get("titulo", ""), d.get("indice", ""))
	var filas: Array = d.get("filas", [])
	var primera := 0
	if filas.is_empty():
		lcd.centrado(26, d.get("vacio", ""))
	else:
		primera = lcd.lista(filas, d.get("elegida", 0), d.get("primera", 0))
	lcd.teclas(d.get("izquierda", ""), d.get("derecha", ""))
	lcd.mostrar()
	return primera


## Un mensaje que se lee por pantallas: quién lo manda arriba, «2/3» a la derecha con la flecha de «sigue»
## pegada, y cuatro renglones. El renglón de abajo queda sólo para las etiquetas. La fecha va al final, en la
## última pantalla y contra la derecha, que es donde la ponían esos teléfonos: no le saca un renglón a la
## primera. Devuelve cuántas pantallas tiene, para saber hasta dónde avanzar.
## d: de, texto, fecha («12/11 18:15»), enviado (un rótulo para la fecha, «Enviado:»; se escribe si entra sin
## sumar una pantalla), pagina (desde 0), negativos (renglones enteros que van en gruesa sobre fondo oscuro:
## lo que el aparato agrega al mensaje, como de quién es un número), izquierda, derecha, gruesa.
static func leer(lcd, d: Dictionary) -> int:
	_empezar(lcd)
	var gruesa: bool = d.get("gruesa", false)
	var hojas := hojas_de(d)
	var pie := _pie(d, gruesa, hojas)
	if hojas[-1].size() + pie.size() > Lcd.RENGLONES:
		hojas.append(PackedStringArray())
	var pagina := clampi(d.get("pagina", 0), 0, hojas.size() - 1)
	var flecha := ""
	if hojas.size() > 1:
		flecha = "sigue" if pagina == 0 else ("antes" if pagina == hojas.size() - 1 else "cambia")
	lcd.titulo(d.get("de", ""), "%d/%d" % [pagina + 1, hojas.size()] if hojas.size() > 1 else "", flecha)
	var negativos: Array = d.get("negativos", [])
	for i in hojas[pagina].size():
		var renglon: String = hojas[pagina][i]
		var y: int = Lcd.Y_CUERPO + i * Lcd.RENGLON
		if renglon in negativos:
			lcd.caja(0, y, mini(Lcd.ANCHO, Fuente.ancho(renglon, true) + 4), Lcd.RENGLON - 1)
			lcd.texto(2, y, renglon, true, false)
		else:
			lcd.texto(1, y, renglon, gruesa)
	if pagina == hojas.size() - 1:
		for i in pie.size():
			var y: int = Lcd.Y_CUERPO + (hojas[pagina].size() + i) * Lcd.RENGLON
			lcd.derecha(Lcd.ANCHO - 1, y, pie[i], gruesa)
	lcd.teclas(d.get("izquierda", ""), d.get("derecha", ""))
	lcd.mostrar()
	return hojas.size()


## Cuántas pantallas tiene un mensaje, sin dibujarlo: lo mismo que devuelve `leer`.
static func cuantas(d: Dictionary) -> int:
	var hojas := hojas_de(d)
	var pie := _pie(d, d.get("gruesa", false), hojas)
	return hojas.size() + (1 if hojas[-1].size() + pie.size() > Lcd.RENGLONES else 0)


## Las pantallas del texto de un mensaje, sin la fecha.
static func hojas_de(d: Dictionary) -> Array:
	return Lcd.paginas(d.get("texto", ""), Lcd.RENGLONES, d.get("gruesa", false))


## Los renglones de la fecha al pie del mensaje: «Enviado: 12/11 18:15» si entra en uno; si no, el rótulo y
## la fecha en dos cuando la última pantalla tiene lugar, y la fecha sola cuando no.
static func _pie(d: Dictionary, gruesa: bool, hojas: Array) -> PackedStringArray:
	var fecha := str(d.get("fecha", ""))
	if fecha.is_empty():
		return PackedStringArray()
	var rotulo := str(d.get("enviado", ""))
	if rotulo.is_empty():
		return PackedStringArray([fecha])
	if Fuente.ancho(rotulo + " " + fecha, gruesa) <= Lcd.ANCHO - 2:
		return PackedStringArray([rotulo + " " + fecha])
	if hojas[-1].size() + 2 <= Lcd.RENGLONES:
		return PackedStringArray([rotulo, fecha])
	return PackedStringArray([fecha])


## El editor: el lápiz y el modo arriba a la izquierda, lo que queda por escribir a la derecha, el texto con
## el cursor al final. Sirve para elegir una respuesta entre varias (opcion y opciones dibujan «2/3» y las
## flechas de cambiar arriba) y para el borrador que se escribe solo (letras: cuántas se ven).
## d: texto, letras (-1 todas), cursor (bool, para el parpadeo), modo («Abc»), tope (160), opcion (desde 0),
## opciones, tachada (la opción que se ve y no se puede mandar: una raya por el medio de cada renglón y sin
## cursor), izquierda, derecha, gruesa.
static func escribir(lcd, d: Dictionary):
	_empezar(lcd)
	var gruesa: bool = d.get("gruesa", false)
	var tachada: bool = d.get("tachada", false)
	var escrito: String = d.get("texto", "")
	if d.get("letras", -1) >= 0:
		escrito = escrito.left(d.letras)
	lcd.icono("lapiz", 1, 1)
	lcd.texto(10, Lcd.Y_TITULO, d.get("modo", ""))
	lcd.derecha(Lcd.ANCHO - 1, Lcd.Y_TITULO, str(int(d.get("tope", 160)) - escrito.length()))
	var opciones: int = d.get("opciones", 1)
	if opciones > 1:
		var cual := "%d/%d" % [int(d.get("opcion", 0)) + 1, opciones]
		var x0 := (Lcd.ANCHO - Fuente.ancho(cual) - 8) / 2 + 3
		lcd.icono("cambia", lcd.texto(x0, Lcd.Y_TITULO, cual) + 2, 1)
	var renglones := Fuente.partir(escrito, Lcd.ANCHO - 4, gruesa)
	var desde := maxi(0, renglones.size() - Lcd.RENGLONES)
	lcd.bloque(1, Lcd.Y_CUERPO, renglones.slice(desde), gruesa)
	if tachada:
		for i in renglones.size() - desde:
			var largo := Fuente.ancho(renglones[desde + i], gruesa)
			if largo > 0:
				lcd.caja(0, Lcd.Y_CUERPO + i * Lcd.RENGLON + 5, largo + 3, 1)
	elif d.get("cursor", true):
		_cursor(lcd, renglones, desde, gruesa)
	lcd.teclas(d.get("izquierda", ""), d.get("derecha", ""))
	lcd.mostrar()


## Un borrador guardado, abierto: el lápiz y para quién es arriba, lo escrito con el cursor al final y, contra
## la derecha, cuándo se guardó. Es la pantalla de `leer` con cursor: lo que importa acá es el texto sin
## terminar y su fecha, no la cuenta de letras.
## d: para («Para: Cami»), texto, letras (-1 todas), cursor (bool), rotulo («Guardado») y fecha
## («09/11/06 21:52»; van en un renglón si entran y si no en dos), izquierda, derecha.
static func borrador(lcd, d: Dictionary):
	_empezar(lcd)
	var escrito: String = d.get("texto", "")
	if d.get("letras", -1) >= 0:
		escrito = escrito.left(d.letras)
	lcd.icono("lapiz", 1, 1)
	lcd.texto(10, Lcd.Y_TITULO, Fuente.recortar(d.get("para", ""), Lcd.ANCHO - 12, true), true)
	var renglones := Fuente.partir(escrito, Lcd.ANCHO - 4)
	var pie := PackedStringArray()
	var rotulo := str(d.get("rotulo", ""))
	var fecha := str(d.get("fecha", ""))
	if Fuente.ancho((rotulo + " " + fecha).strip_edges()) <= Lcd.ANCHO - 2:
		pie.append((rotulo + " " + fecha).strip_edges())
	else:
		pie.append(rotulo)
		pie.append(fecha)
	if pie[0].is_empty():
		pie.clear()
	# Lo escrito manda: si no entra todo, se pierde primero el rótulo y después la fecha.
	while not pie.is_empty() and renglones.size() + pie.size() > Lcd.RENGLONES:
		pie.remove_at(0)
	var desde := maxi(0, renglones.size() - Lcd.RENGLONES)
	lcd.bloque(1, Lcd.Y_CUERPO, renglones.slice(desde))
	if d.get("cursor", true):
		_cursor(lcd, renglones, desde, false)
	for i in pie.size():
		lcd.derecha(Lcd.ANCHO - 1, Lcd.Y_CUERPO + (Lcd.RENGLONES - pie.size() + i) * Lcd.RENGLON, pie[i])
	lcd.teclas(d.get("izquierda", ""), d.get("derecha", ""))
	lcd.mostrar()


## El cursor del editor: una barra al final de lo escrito.
static func _cursor(lcd, renglones: PackedStringArray, desde: int, gruesa: bool):
	var ultimo := renglones.size() - 1 - desde
	var x := 1 + Fuente.ancho(renglones[-1], gruesa) + (1 if not renglones[-1].is_empty() else 0)
	lcd.caja(x, Lcd.Y_CUERPO + ultimo * Lcd.RENGLON + 1, 1, 8)


## Un cartel a pantalla entera: «Mensaje enviado», «Batería baja», «Sin señal». Con dibujo va el dibujo
## arriba y hasta dos renglones debajo; sin dibujo, el texto centrado.
## d: texto, icono (ver `dibujo`), izquierda, derecha.
static func aviso(lcd, d: Dictionary):
	_empezar(lcd)
	var renglones := Fuente.partir(d.get("texto", ""), Lcd.ANCHO - 6, true).slice(0, 5)
	var y := 2 + (5 - renglones.size()) * Lcd.RENGLON / 2
	if not str(d.get("icono", "")).is_empty():
		dibujo(lcd, d.icono, 48, 16)
		renglones = renglones.slice(0, 2)
		y = 33 if renglones.size() > 1 else 38
	for renglon in renglones:
		lcd.centrado(y, renglon, true)
		y += Lcd.RENGLON
	lcd.teclas(d.get("izquierda", ""), d.get("derecha", ""))
	lcd.mostrar()


## Una llamada: el auricular que tiembla, quién llama en gruesa y debajo el estado («llama», «Llamando…»).
## d: quien, estado, cuadro (entero que avanza para la animación), senal, bateria, izquierda, derecha.
static func llamada(lcd, d: Dictionary):
	_empezar(lcd)
	lcd.senal(d.get("senal", 0))
	lcd.bateria(d.get("bateria", 4))
	var cuadro: int = d.get("cuadro", 0)
	_auricular(lcd, 48 + (cuadro % 2) * 2 - 1, 8)
	for i in 1 + cuadro % 3:
		lcd.linea(30 - i * 4, 6 + i, 30 - i * 4, 12 - i)
		lcd.linea(66 + i * 4, 6 + i, 66 + i * 4, 12 - i)
	var renglones := Fuente.partir(d.get("quien", ""), 76, true).slice(0, 2)
	var y := 23 if renglones.size() > 1 else 27
	for renglon in renglones:
		lcd.centrado(y, renglon, true, true, 1, 9, 87)
		y += Lcd.RENGLON
	lcd.centrado(y, d.get("estado", ""), false, true, 1, 9, 87)
	lcd.teclas(d.get("izquierda", ""), d.get("derecha", ""))
	lcd.mostrar()


## La viborita. El tablero ocupa el cristal entero debajo del marcador; con 23 × 13 celdas cada una mide
## cuatro puntos. Al perder va el cartel en el medio y las etiquetas de las teclas abajo.
## d: cuerpo (Array de Vector2i, la cabeza primero), comida (Vector2i), puntos, record, columnas, filas,
## fin («Perdiste»; vacío mientras se juega), fin_puntos, izquierda, derecha.
static func vibora(lcd, d: Dictionary):
	_empezar(lcd)
	var columnas: int = d.get("columnas", VIBORA_COLUMNAS)
	var filas: int = d.get("filas", VIBORA_FILAS)
	var celda := maxi(2, mini(92 / columnas, 52 / filas))
	var origen := Vector2i(1 + (94 - columnas * celda) / 2, 9 + (55 - filas * celda) / 2)
	lcd.texto(1, -1, "%04d" % int(d.get("puntos", 0)))
	if d.has("record"):
		lcd.derecha(Lcd.ANCHO - 1, -1, "%04d" % int(d.record))
	lcd.marco(0, 8, Lcd.ANCHO, 57)
	var cuerpo: Array = d.get("cuerpo", [])
	for i in cuerpo.size():
		var p: Vector2i = origen + cuerpo[i] * celda
		lcd.caja(p.x, p.y, celda - 1, celda - 1)
		if i + 1 < cuerpo.size():
			var paso: Vector2i = cuerpo[i + 1] - cuerpo[i]
			if paso == Vector2i.RIGHT:
				lcd.caja(p.x + celda - 1, p.y, 1, celda - 1)
			elif paso == Vector2i.LEFT:
				lcd.caja(p.x - 1, p.y, 1, celda - 1)
			elif paso == Vector2i.DOWN:
				lcd.caja(p.x, p.y + celda - 1, celda - 1, 1)
			elif paso == Vector2i.UP:
				lcd.caja(p.x, p.y - 1, celda - 1, 1)
	if not cuerpo.is_empty() and celda >= 4:
		var cabeza: Vector2i = origen + cuerpo[0] * celda
		lcd.punto(cabeza.x + 1, cabeza.y + 1, false)
	var comida: Vector2i = d.get("comida", Vector2i(-1, -1))
	if comida.x >= 0:
		var c: Vector2i = origen + comida * celda
		var m := (celda - 1) / 2
		lcd.punto(c.x + m, c.y)
		lcd.punto(c.x, c.y + m)
		lcd.punto(c.x + 2 * m, c.y + m)
		lcd.punto(c.x + m, c.y + 2 * m)
	if not str(d.get("fin", "")).is_empty():
		lcd.caja(12, 14, 72, 33, false)
		lcd.marco(14, 16, 68, 29)
		lcd.centrado(19, d.fin, true)
		lcd.centrado(31, d.get("fin_puntos", ""))
		lcd.caja(0, 53, Lcd.ANCHO, 12, false)
		lcd.caja(0, 53, Lcd.ANCHO, 1)
		lcd.teclas(d.get("izquierda", ""), d.get("derecha", ""))
	lcd.mostrar()


## Un dibujo grande centrado en (cx, cy), para el menú y los carteles: "mensajes", "enviados", "borradores",
## "contactos", "perdidas", "linterna", "tono", "viborita", "pila_baja", "sin_red", "listo". También responde
## a los ids del menú de celular.gd: "inicio", "salida", "agenda" e "historial".
static func dibujo(lcd, nombre: String, cx: int, cy: int):
	match nombre:
		"mensajes", "inicio":
			_sobre(lcd, cx - 17, cy - 11, 34, 23)
		"enviados", "salida":
			_sobre(lcd, cx - 21, cy - 7, 26, 18)
			lcd.caja(cx + 8, cy - 9, 10, 2)
			for i in 5:
				lcd.caja(cx + 15 + i, cy - 12 + i, 1, 8 - 2 * i)
		"borradores":
			lcd.marco(cx - 16, cy - 13, 21, 27)
			lcd.marco(cx - 15, cy - 12, 19, 25)
			for i in 4:
				lcd.caja(cx - 11, cy - 8 + i * 5, 11 - (5 if i == 3 else 0), 2)
			for i in 14:
				lcd.caja(cx + 4 + i, cy + 8 - i, 4, 3, false)
			for i in 14:
				lcd.caja(cx + 5 + i, cy + 9 - i, 3, 1)
				lcd.punto(cx + 4 + i, cy + 8 - i)
				lcd.punto(cx + 8 + i, cy + 10 - i)
			lcd.caja(cx + 2, cy + 10, 3, 3)
			lcd.punto(cx + 1, cy + 13)
		"contactos", "agenda":
			lcd.marco(cx - 11, cy - 14, 25, 29)
			lcd.marco(cx - 10, cy - 13, 23, 27)
			for i in 4:
				lcd.caja(cx - 14, cy - 10 + i * 7, 6, 2)
			lcd.ovalo(cx + 2, cy - 5, 3.6, 3.6)
			lcd.ovalo(cx + 2, cy + 8, 7.5, 6.)
			lcd.caja(cx - 8, cy + 9, 20, 4, false)
		"perdidas", "historial":
			_auricular(lcd, cx, cy + 6)
			lcd.linea(cx + 11, cy - 14, cx, cy - 4)
			lcd.linea(cx + 12, cy - 14, cx + 1, cy - 4)
			lcd.linea(cx, cy - 4, cx - 11, cy - 14)
			lcd.linea(cx + 1, cy - 4, cx - 10, cy - 14)
			lcd.caja(cx - 12, cy - 15, 7, 2)
			lcd.caja(cx - 12, cy - 15, 2, 7)
		"linterna":
			lcd.caja(cx - 18, cy - 3, 20, 9)
			lcd.caja(cx - 16, cy - 1, 16, 5, false)
			lcd.caja(cx - 11, cy - 6, 6, 3)
			for i in 9:
				var alto := 5 + i / 2
				lcd.caja(cx + 2 + i, cy + 1 - alto, 1, alto * 2 + 1)
			lcd.caja(cx + 14, cy + 1, 6, 1)
			lcd.linea(cx + 14, cy - 4, cx + 19, cy - 8)
			lcd.linea(cx + 14, cy + 6, cx + 19, cy + 10)
		"tono":
			lcd.ovalo(cx - 9, cy + 10, 4.4, 3.2)
			lcd.ovalo(cx + 8, cy + 7, 4.4, 3.2)
			lcd.caja(cx - 6, cy - 9, 2, 19)
			lcd.caja(cx + 11, cy - 12, 2, 19)
			for i in 19:
				lcd.caja(cx - 6 + i, cy - 9 - i * 3 / 18, 1, 4)
		"viborita":
			lcd.caja(cx - 17, cy - 11, 24, 3)
			lcd.caja(cx + 4, cy - 11, 3, 11)
			lcd.caja(cx - 13, cy - 3, 20, 3)
			lcd.caja(cx - 13, cy - 3, 3, 11)
			lcd.caja(cx - 13, cy + 5, 25, 3)
			lcd.caja(cx + 11, cy + 4, 6, 5)
			lcd.punto(cx + 14, cy + 5, false)
			lcd.caja(cx + 17, cy + 6, 2, 1)
			lcd.punto(cx - 19, cy - 10)
			lcd.ovalo(cx + 14, cy - 8, 2.5, 2.5, false)
		"pila_baja":
			lcd.marco(cx - 15, cy - 7, 27, 15)
			lcd.marco(cx - 14, cy - 6, 25, 13)
			lcd.caja(cx + 12, cy - 3, 3, 7)
			lcd.caja(cx - 11, cy - 3, 4, 7)
		"sin_red":
			lcd.caja(cx - 1, cy - 6, 2, 17)
			lcd.linea(cx - 8, cy - 11, cx - 1, cy - 4)
			lcd.linea(cx + 7, cy - 11, cx, cy - 4)
			lcd.linea(cx - 8, cy - 10, cx - 1, cy - 3)
			lcd.linea(cx + 7, cy - 10, cx, cy - 3)
			for i in 7:
				lcd.caja(cx + 9 + i, cy + 3 + i, 2, 1)
				lcd.caja(cx + 15 - i, cy + 3 + i, 2, 1)
		"listo":
			for i in 7:
				lcd.caja(cx - 10 + i, cy + i, 1, 4)
			for i in 14:
				lcd.caja(cx - 3 + i, cy + 6 - i, 1, 4)


static func _empezar(lcd):
	lcd.encendido = true
	lcd.limpiar()


static func _sobre(lcd, x: int, y: int, ancho: int, alto: int):
	lcd.marco(x, y, ancho, alto)
	lcd.marco(x + 1, y + 1, ancho - 2, alto - 2)
	var medio := x + ancho / 2
	var pico := y + alto / 2 + 1
	for grosor in 2:
		lcd.linea(x + 1, y + 1 + grosor, medio - 1, pico + grosor)
		lcd.linea(x + ancho - 2, y + 1 + grosor, medio, pico + grosor)
	lcd.linea(x + 2, y + alto - 3, x + ancho / 3, pico - 1)
	lcd.linea(x + ancho - 3, y + alto - 3, x + ancho - 1 - ancho / 3, pico - 1)


## El tubo de teléfono visto de frente, centrado en (cx, cy).
static func _auricular(lcd, cx: int, cy: int):
	lcd.caja(cx - 13, cy - 4, 26, 5)
	lcd.caja(cx - 15, cy - 2, 9, 8)
	lcd.caja(cx + 6, cy - 2, 9, 8)
	lcd.punto(cx - 13, cy - 4, false)
	lcd.punto(cx + 12, cy - 4, false)
	lcd.caja(cx - 15, cy - 2, 1, 1, false)
	lcd.caja(cx + 14, cy - 2, 1, 1, false)
	lcd.caja(cx - 15, cy + 5, 1, 1, false)
	lcd.caja(cx + 14, cy + 5, 1, 1, false)
