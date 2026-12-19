extends SceneTree
## Muestrario del aspecto del Nokio (nokio_carcasa.gd, nokio_lcd.gd, nokio_pantallas.gd y nokio_fuente.gd) con
## datos de ejemplo. No arranca el juego ni toca celular.gd. Desde la raíz, con ventana:
## "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --script res://medicion/capturas_nokio_aspecto.gd
## Opciones (después de --): --salida carpeta (por defecto capturas/4.0/nokio), --solo nombre, --lamina (arma
## lamina.jpg con antes.png, si está en la carpeta, y las pantallas nuevas).
const Carcasa = preload("res://nokio_carcasa.gd")
const Lcd = preload("res://nokio_lcd.gd")
const Pantallas = preload("res://nokio_pantallas.gd")
const Fuente = preload("res://nokio_fuente.gd")
const MARCA := "N O K I O"
const OPERADOR := "AUSTRAL"
const SMS := "Ya hable con Sergio. Te espera mañana a la tarde. No le dije nada de la plata. Prende el telefono hijo."
const SMS_FECHA := "12/11 18:15"
const VIBORA := [
	Vector2i(14, 6),
	Vector2i(13, 6),
	Vector2i(12, 6),
	Vector2i(11, 6),
	Vector2i(11, 5),
	Vector2i(11, 4),
	Vector2i(10, 4),
	Vector2i(9, 4),
	Vector2i(8, 4),
	Vector2i(8, 5),
	Vector2i(8, 6),
	Vector2i(8, 7),
	Vector2i(8, 8),
	Vector2i(7, 8),
	Vector2i(6, 8),
	Vector2i(5, 8),
]
var salida := ""
var solo := ""
var fallos := 0
var hechas: Array[String] = []
var fondo: Control
var nokio: Control
var sueltos: Array = []


func _initialize():
	if DisplayServer.get_name() == "headless":
		printerr("Las capturas requieren un dispositivo gráfico")
		quit(1)
		return
	salida = ProjectSettings.globalize_path("res://").path_join("../capturas/4.0/nokio").simplify_path()
	var args := OS.get_cmdline_user_args()
	var i := args.find("--salida")
	if i >= 0 and i + 1 < args.size():
		salida = args[i + 1]
	i = args.find("--solo")
	if i >= 0 and i + 1 < args.size():
		solo = args[i + 1]
	DirAccess.make_dir_recursive_absolute(salida)
	call_deferred("ejecutar")


## Un fondo oscuro con una mancha de luz, como el juego atenuado detrás del teléfono.
func _armar():
	fondo = Control.new()
	fondo.size = Vector2(1152, 648)
	root.add_child(fondo)
	var degrade := Gradient.new()
	degrade.set_color(0, Color("27303a"))
	degrade.set_color(1, Color("0b0d11"))
	var mancha := GradientTexture2D.new()
	mancha.gradient = degrade
	mancha.fill = GradientTexture2D.FILL_RADIAL
	mancha.fill_from = Vector2(.5, .42)
	mancha.fill_to = Vector2(1.05, .9)
	var pared := TextureRect.new()
	pared.texture = mancha
	pared.size = fondo.size
	pared.stretch_mode = TextureRect.STRETCH_SCALE
	fondo.add_child(pared)
	nokio = Carcasa.new()
	nokio.marca = MARCA
	fondo.add_child(nokio)


func _limpiar():
	for nodo in sueltos:
		nodo.queue_free()
	sueltos.clear()
	nokio.show()
	nokio.tapa = "azul"
	nokio.escala = 3.
	nokio.ambiente = .85
	nokio._hundidas.clear()
	nokio.encuadrar()
	nokio.lcd.fijar_luz(1., 999.)


func foto(nombre: String, armar: Callable):
	if not solo.is_empty() and solo not in nombre:
		return
	_limpiar()
	armar.call()
	for i in 4:
		await process_frame
		RenderingServer.force_draw(false)
	var imagen := root.get_texture().get_image()
	if imagen == null or imagen.is_empty() or imagen.save_png(salida.path_join(nombre + ".png")) != OK:
		fallos += 1
		printerr("FALLÓ ", nombre)
		return
	hechas.append(nombre)


func _reposo(senal := 4, bateria := 4, operador := OPERADOR, marcas := ["sobre"]) -> Dictionary:
	return {
		"operador": operador,
		"hora": "18:00",
		"fecha": "mar 14-11",
		"senal": senal,
		"bateria": bateria,
		"marcas": marcas,
		"izquierda": "Menú",
		"derecha": "Contact."
	}


func ejecutar():
	create_timer(90.0).timeout.connect(func(): quit(1))
	_armar()
	var lcd: Control = nokio.lcd
	await foto("aspecto_00_letra", _hoja_de_letra)
	await foto("aspecto_01_apagado", _apagado)
	await foto("aspecto_02_encendiendo", func(): Pantallas.encendiendo(lcd, MARCA, .62))
	await foto("aspecto_03_reposo", func(): Pantallas.reposo(lcd, _reposo()))
	await foto(
		"aspecto_04_menu",
		func():
			nokio.apretar("abajo", 99.)
			Pantallas.menu(
				lcd,
				{
					"titulo": "Mensajes",
					"icono": "mensajes",
					"posicion": 0,
					"total": 8,
					"izquierda": "Elegir",
					"derecha": "Salir"
				}
			)
	)
	await foto(
		"aspecto_05_bandeja",
		func():
			(
				Pantallas
				. lista(
					lcd,
					{
						"titulo": "Mensajes",
						"indice": "1-1",
						"filas":
						[
							["Mamá", "sobre", "13/11"],
							["Mamá", "sobre", "12/11"],
							["Mamá", "sobre", "10/11"],
							["Cami (3)", "sobre"],
							["Casilla", "sobre_abierto", "09/11"],
							["Aviso", "sobre_abierto"],
						],
						"elegida": 0,
						"izquierda": "Leer",
						"derecha": "Atrás"
					}
				)
			)
	)
	for pagina in Lcd.paginas(SMS).size():
		await foto("aspecto_06_sms_%d" % (pagina + 1), func(): Pantallas.leer(lcd, _sms(pagina)))
	await foto(
		"aspecto_07_responder",
		func():
			nokio.apretar("izq", 99.)
			Pantallas.escribir(
				lcd,
				{
					"texto": "Por lo de Cami. No quiero hablar.",
					"modo": "Abc",
					"opcion": 0,
					"opciones": 2,
					"izquierda": "Enviar",
					"derecha": "Atrás"
				}
			)
	)
	await foto(
		"aspecto_08_borradores",
		func():
			Pantallas.lista(
				lcd,
				{
					"titulo": "Borradores",
					"indice": "1-3",
					"filas": [["Cami perdoname. Yo no q", "lapiz"]],
					"elegida": 0,
					"izquierda": "Abrir",
					"derecha": "Atrás"
				}
			)
	)
	await foto(
		"aspecto_09_borrador",
		func():
			Pantallas.escribir(
				lcd,
				{
					"texto": "Cami perdoname. Yo no quise",
					"letras": 25,
					"modo": "Abc",
					"izquierda": "Opciones",
					"derecha": "Atrás"
				}
			)
	)
	await foto(
		"aspecto_10_llamada",
		func():
			Pantallas.llamada(
				lcd,
				{
					"quien": "Número privado",
					"estado": "llama",
					"cuadro": 2,
					"senal": 3,
					"bateria": 2,
					"izquierda": "Atender",
					"derecha": "Cortar"
				}
			)
	)
	await foto("aspecto_11_sin_senal", func(): Pantallas.reposo(lcd, _reposo(0, 2, "Sin servicio", ["silencio"])))
	await foto(
		"aspecto_12_bateria_baja",
		func(): Pantallas.aviso(lcd, {"texto": "Batería baja", "icono": "pila_baja", "derecha": "Salir"})
	)
	await foto(
		"aspecto_13_viborita",
		func():
			nokio.apretar("2", 99.)
			Pantallas.vibora(lcd, {"cuerpo": VIBORA, "comida": Vector2i(18, 3), "puntos": 12, "record": 31})
	)
	await foto(
		"aspecto_14_viborita_fin",
		func():
			Pantallas.vibora(
				lcd,
				{
					"cuerpo": VIBORA,
					"comida": Vector2i(18, 3),
					"puntos": 12,
					"record": 31,
					"fin": "Perdiste",
					"fin_puntos": "Puntos: 12",
					"izquierda": "Otra",
					"derecha": "Salir"
				}
			)
	)
	await foto("aspecto_15_luces", _cuatro_luces)
	await foto(
		"aspecto_16_entero",
		func():
			nokio.escala = 1.8
			nokio.encuadrar()
			Pantallas.reposo(lcd, _reposo())
	)
	await foto(
		"aspecto_17_noche",
		func():
			nokio.ambiente = .12
			Pantallas.leer(lcd, _sms(0))
	)
	if "--lamina" in OS.get_cmdline_user_args():
		_lamina()
	print("Capturas en ", salida, " · ", hechas.size(), " hechas · ", fallos, " fallos")
	quit(int(fallos > 0))


## El SMS de muestra. «Responder» y «Atrás» no entran juntas: el cristal las abrevia solo.
func _sms(pagina: int) -> Dictionary:
	return {
		"de": "Mamá", "texto": SMS, "fecha": SMS_FECHA, "pagina": pagina, "izquierda": "Responder", "derecha": "Atrás"
	}


func _apagado():
	Pantallas.apagado(nokio.lcd)
	nokio.lcd.fijar_luz(0.)


## Cuatro teléfonos enteros: de día sin luz de fondo y con luz, de noche sin luz y con luz, cada uno con otra
## tapa y con otra cantidad de señal y de carga, para ver la escalera entera y a medias.
func _cuatro_luces():
	nokio.hide()
	var casos := [["azul", 1., 0., 4, 4], ["bordo", 1., 1., 3, 2], ["grafito", .12, 0., 2, 3], ["verde", .12, 1., 1, 1]]
	for i in casos.size():
		var otro: Control = Carcasa.new()
		otro.marca = MARCA
		otro.tapa = casos[i][0]
		otro.escala = 1.8
		fondo.add_child(otro)
		otro.ambiente = casos[i][1]
		otro.position = Vector2(8 + i * 287, 14)
		otro.lcd.fijar_luz(casos[i][2], 999. if casos[i][2] > 0. else 0.)
		Pantallas.reposo(otro.lcd, _reposo(casos[i][3], casos[i][4]))
		sueltos.append(otro)


## Toda la letra, fina y gruesa, en seis cristales sueltos.
func _hoja_de_letra():
	nokio.hide()
	var renglones := [
		"ABCDEFGHIJKLMN",
		"OPQRSTUVWXYZÑ",
		"abcdefghijklmnñ",
		"opqrstuvwxyz",
		"áéíóúü ÁÉÍÓÚÜ",
		"0123456789 $%&@",
		".,:;¡!¿?()[]{}",
		"+-*/=<>#_|\\~^`",
		"\"' «» · … – — °",
		"← ↑ → ↓",
	]
	for i in 6:
		var cristal: Control = Lcd.new()
		cristal.escala = 3.
		cristal.position = Vector2(42 + (i % 3) * 366, 60 + (i / 3) * 290)
		fondo.add_child(cristal)
		sueltos.append(cristal)
		cristal.ambiente = .9
		cristal.fijar_luz(1. if i % 3 != 2 else 0., 999.)
		var gruesa := i >= 3
		match i % 3:
			0:
				cristal.bloque(1, 1, PackedStringArray(renglones.slice(0, 6)), gruesa)
			1:
				cristal.bloque(1, 1, PackedStringArray(renglones.slice(6, 10)), gruesa)
				cristal.texto(1, 41, "Mañana, ¿venís?", gruesa)
				cristal.texto(1, 53, "Julián pingüino", gruesa)
			2:
				var frase := "Te llame cuatro veces hoy. Empezas mañana no? Avisame como te fue."
				cristal.bloque(1, 1, Lcd.paginas(frase, 6, gruesa)[0], gruesa)
		cristal.mostrar()


## Pega el antes y las pantallas nuevas en una sola lámina, con el nombre de cada una escrito con la letra
## del Nokio.
func _lamina():
	var nombres := []
	if FileAccess.file_exists(salida.path_join("antes.png")):
		nombres.append("antes")
	nombres.append_array(hechas)
	var columnas := 4
	var celda := Vector2i(576, 324)
	var rotulo := 28
	var filas := ceili(float(nombres.size()) / columnas)
	var lamina := Image.create(columnas * celda.x, filas * (celda.y + rotulo), false, Image.FORMAT_RGB8)
	lamina.fill(Color("101216"))
	for i in nombres.size():
		var imagen := Image.load_from_file(salida.path_join(nombres[i] + ".png"))
		if imagen == null:
			continue
		imagen.convert(Image.FORMAT_RGB8)
		imagen.resize(celda.x, celda.y, Image.INTERPOLATE_LANCZOS)
		var esquina := Vector2i((i % columnas) * celda.x, (i / columnas) * (celda.y + rotulo))
		lamina.blit_rect(imagen, Rect2i(Vector2i.ZERO, celda), esquina + Vector2i(0, rotulo))
		_rotular(lamina, esquina + Vector2i(10, 4), nombres[i].replace("aspecto_", "").replace("_", " "))
	if lamina.save_jpg(salida.path_join("lamina.jpg"), .9) != OK:
		fallos += 1
		printerr("FALLÓ la lámina")


func _rotular(lamina: Image, donde: Vector2i, rotulo: String):
	var x := donde.x
	for letra in rotulo:
		var glifo := Fuente.glifo(letra, true)
		var filas: PackedInt32Array = glifo[1]
		for f in Fuente.ALTO:
			for c in int(glifo[0]):
				if filas[f] & (1 << c):
					lamina.fill_rect(Rect2i(x + c * 2, donde.y + f * 2, 2, 2), Color("c9d67a"))
		x += (int(glifo[0]) + 1) * 2
