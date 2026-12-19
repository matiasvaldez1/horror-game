extends Control
## La hoja de lectura del Nokio: lo que no se puede leer en un LCD de 250 px. Ocupa la pantalla con la letra
## de Ajustes, el marco del aparato arriba y dos usos:
##   "hilo"     Los mensajes de Cami y los de Nico, ordenados por fecha: cada uno con quién y a qué hora, y
##              los de ella, que llegaron partidos, con su marca «1/2», «2/2». Se corre con las flechas.
##              Lleva la cuenta de lo que ya pasó por la pantalla (paso(), señal «avance»).
##   "casilla"  El mensaje de voz, como texto: letra por letra, con las pausas de una charla, un pip por
##              letra y lo que se oye entre corchetes. Se muestra siempre, con o sin subtítulos.
## No es un modo del aparato: la abre hud.leer(título, texto, null, opciones) y se sale manteniendo Atrás.
## El texto del hilo es un guion de corrido: un renglón solo es un día («Lunes 6/11»); un párrafo que
## empieza con «Quién  hh:mm» (dos espacios) es un mensaje.
const Copy = preload("res://copy.gd")
const Nokio = preload("res://celular.gd")
const Carcasa = preload("res://nokio_carcasa.gd")
const Pantallas = preload("res://pantallas.gd")
## Segundos manteniendo Atrás para salir.
const SOSTEN := .9
## Un mensaje de ella con tildes se parte a los 70 caracteres; cada parte lleva hasta 67.
const ENTERO := 70
const PARTE := 67
## Lo que entra el texto de los mensajes de Nico respecto de los de ella.
const SANGRIA := 44.0
## El área del texto dentro del marco.
const ARRIBA := 104.0
const ABAJO := 548.0
## El mensaje de voz: letras por segundo, segundos por «letra de pausa» y esperas entre partes.
const VOZ := 21.0
const PAUSA := .034
const ENTRE := 1.1
const ACOTACION := 1.7
## Al terminar el hilo, lo que tarda en aceptar la acción del pie: quien venía pasando no llama sin querer.
const GRACIA := .8
## Después del mensaje de voz el teléfono se guarda solo.
const CIERRE := 10.0
signal avance(marca: String)
signal fin
signal accion
signal salida(como: String)
var hud
var j
var abierta := false
## "hilo" o "casilla".
var como := ""
var titulo := ""
var pie_fin := ""
var pie_accion := ""
var desplazamiento := 0.0
var _texto := ""
var _opciones := {}
var _items: Array = []
var _alto_total := 0.0
var _pasadas := {}
var _mensajes := 0
var _escala := 0.0
var _ancho := 520.0
var _zona: Control
var _en_fin := false
var _fin_t := 0.0
var _sosteniendo := false
var _sosten := 0.0
# Mensaje de voz
var _paso := 0
var _letras := 0
var _acum := 0.0
var _espera := 0.0
var _cierre := -1.0
var _acotaciones := 0
var _cabeza := RegEx.create_from_string("^(\\S.*?)  (\\d{1,2}:\\d{2})$")


func montar(tablero):
	hud = tablero
	j = hud.j
	size = Vector2(1152, 648)
	mouse_filter = MOUSE_FILTER_IGNORE
	_zona = Control.new()
	_zona.mouse_filter = MOUSE_FILTER_IGNORE
	_zona.clip_contents = true
	_zona.draw.connect(_dibujar_texto)
	add_child(_zona)
	hide()
	set_process(false)


## opciones: como ("hilo" | "casilla"), yo (cómo firma Nico en el hilo), fin (el renglón del final),
## accion (lo que se ofrece al terminar el hilo), cabeza (lo que dice la operadora antes), sonidos (uno por
## acotación) y voz (el timbre de los pips).
func abrir(t: String, texto: String, opciones: Dictionary):
	titulo = t
	_texto = texto
	_opciones = opciones
	como = str(opciones.get("como", "hilo"))
	pie_fin = str(opciones.get("fin", ""))
	pie_accion = str(opciones.get("accion", ""))
	desplazamiento = 0.0
	_pasadas.clear()
	_en_fin = false
	_fin_t = 0.0
	_sosteniendo = false
	_sosten = 0.0
	_paso = 0
	_letras = 0
	_acum = 0.0
	_espera = .6
	_cierre = -1.0
	_acotaciones = 0
	abierta = true
	_armar()
	show()
	set_process(true)
	if como == "casilla":
		j.sonido.cuerpo("casilla_beep")
	else:
		_revisar()


## Cierra sin preguntar (Esc, o el juego que cambia de pantalla). Avisa por dónde iba.
func cerrar():
	if not abierta:
		return
	abierta = false
	hide()
	set_process(false)
	salida.emit(como)


## El mensaje con esa marca («6/11 23:48») ya pasó entero por la pantalla.
func paso(marca: String) -> bool:
	return _pasadas.has(marca)


## Cuánto del hilo pasó: de 0 a 1.
func progreso() -> float:
	return float(_pasadas.size()) / _mensajes if _mensajes > 0 else 0.0


func _tam(px: float, minimo := 13) -> int:
	return maxi(minimo, roundi(px * hud.escala))


func _renglon(tam: int) -> float:
	return ceilf(Nokio.LETRA.get_height(tam)) + 3.0


func _armar():
	_escala = hud.escala
	_ancho = roundf(clampf(520.0 * hud.escala, 480.0, 720.0))
	_zona.position = Vector2(576.0 - _ancho * .5, ARRIBA)
	_zona.size = Vector2(_ancho, ABAJO - ARRIBA)
	_items.clear()
	if como == "casilla":
		_armar_casilla()
	else:
		_armar_hilo()
	desplazamiento = clampf(desplazamiento, 0.0, _tope())
	queue_redraw()
	_zona.queue_redraw()


func _tope() -> float:
	return maxf(0.0, _alto_total - _zona.size.y)


## Parte el cuerpo de un mensaje de ella como lo partió la red: de a 67 caracteres, sin cortar palabras.
static func partes(cuerpo: String) -> PackedStringArray:
	var lista := PackedStringArray()
	if cuerpo.length() <= ENTERO:
		lista.append(cuerpo)
		return lista
	var parte := ""
	for palabra in cuerpo.split(" ", false):
		var candidato := palabra if parte == "" else parte + " " + palabra
		if candidato.length() <= PARTE or parte == "":
			parte = candidato
		else:
			lista.append(parte)
			parte = palabra
	if parte != "":
		lista.append(parte)
	return lista


func _armar_hilo():
	var cuerpo := _tam(17)
	var chico := _tam(14)
	var alto_cuerpo := _renglon(cuerpo)
	var alto_chico := _renglon(chico)
	var yo: String = str(_opciones.get("yo", ""))
	var y := 6.0
	var dia := ""
	_mensajes = 0
	for parrafo in _texto.split("\n\n", false):
		var renglones: PackedStringArray = parrafo.strip_edges().split("\n")
		var m := _cabeza.search(renglones[0])
		if m == null or renglones.size() < 2:
			dia = renglones[0].strip_edges()
			y += 10.0
			_items.append({"tipo": "dia", "y": y, "alto": alto_chico + 8.0, "texto": dia, "tam": chico})
			y += alto_chico + 18.0
			continue
		var quien := m.get_string(1)
		var hora := m.get_string(2)
		var propio := quien == yo
		var texto := " ".join(renglones.slice(1))
		var trozos := PackedStringArray([texto]) if propio else partes(texto)
		var sangria: float = SANGRIA * hud.escala if propio else 0.0
		_mensajes += 1
		for k in trozos.size():
			var lineas := Nokio._partir(trozos[k], _ancho - sangria - 4.0, cuerpo)
			var alto := alto_chico + 2.0 + lineas.size() * alto_cuerpo
			var item := {
				"tipo": "msj",
				"y": y,
				"alto": alto,
				"quien": quien,
				"hora": hora,
				"parte": "%d/%d" % [k + 1, trozos.size()] if trozos.size() > 1 else "",
				"lineas": lineas,
				"sangria": sangria,
				"propio": propio,
				"tam": cuerpo,
				"chico": chico,
				"marca": "",
			}
			# La marca va en la última parte: el mensaje pasó cuando se vio entero.
			if k == trozos.size() - 1:
				item.marca = (dia.get_slice(" ", dia.get_slice_count(" ") - 1) + " " + hora).strip_edges()
			_items.append(item)
			y += alto + (6.0 if k < trozos.size() - 1 else 14.0)
	if pie_fin != "":
		y += 8.0
		_items.append({"tipo": "dia", "y": y, "alto": alto_chico + 8.0, "texto": pie_fin, "tam": chico})
		y += alto_chico + 16.0
	if pie_accion != "":
		_items.append(
			{
				"tipo": "accion",
				"y": y,
				"alto": alto_cuerpo + 8.0,
				"texto": hud.tecla("usar") + pie_accion,
				"tam": cuerpo
			}
		)
		y += alto_cuerpo + 14.0
	_alto_total = y + 4.0


## Lo que dice la operadora, el mensaje párrafo por párrafo y el cierre. Lo que va entre corchetes es lo
## que se oye: aparece de una vez y suena.
func _armar_casilla():
	var cuerpo := _tam(17)
	var chico := _tam(14)
	var y := 6.0
	var bloques := []
	var arriba: String = str(_opciones.get("cabeza", ""))
	if arriba != "":
		bloques.append(["sistema", arriba])
	for parrafo in _texto.split("\n\n", false):
		var limpio := parrafo.strip_edges()
		bloques.append(["acotacion" if limpio.begins_with("[") else "voz", limpio])
	if pie_fin != "":
		bloques.append(["sistema", pie_fin])
	for b in bloques:
		var tam := cuerpo if b[0] == "voz" else chico
		var lineas := PackedStringArray()
		for renglon in b[1].split("\n"):
			lineas.append_array(Nokio._partir(renglon, _ancho - 4.0, tam))
		var alto := lineas.size() * _renglon(tam)
		_items.append(
			{
				"tipo": b[0],
				"y": y,
				"alto": alto,
				"lineas": lineas,
				"tam": tam,
				"texto": "\n".join(lineas),
				"sonado": false
			}
		)
		y += alto + (16.0 if b[0] == "voz" else 12.0)
	_alto_total = y + 4.0


# --- Reloj -------------------------------------------------------------------------------------


func _process(dt: float):
	if abierta and not j.pausa:
		avanzar(dt)


func avanzar(dt: float):
	if not abierta:
		return
	if _escala != hud.escala:
		_armar()
	if _sosteniendo:
		_sosten += dt
		queue_redraw()
		if _sosten >= SOSTEN:
			_salir()
			return
	elif _sosten > 0.0:
		_sosten = maxf(0.0, _sosten - dt * 3.0)
		queue_redraw()
	if _en_fin:
		_fin_t += dt
	if como == "casilla":
		_hablar(dt)


func _salir():
	j.sonido.cuerpo("nokio_tecla")
	cerrar()


## Marca lo que ya se vio entero y avisa del final.
func _revisar():
	var borde := desplazamiento + _zona.size.y + .5
	for item in _items:
		if item.tipo != "msj" or item.marca == "" or _pasadas.has(item.marca):
			continue
		if item.y + item.alto <= borde:
			_pasadas[item.marca] = true
			avance.emit(item.marca)
	if not _en_fin and desplazamiento >= _tope() - .5:
		_en_fin = true
		_fin_t = 0.0
		fin.emit()


func _correr(dy: float):
	var antes := desplazamiento
	desplazamiento = clampf(desplazamiento + dy, 0.0, _tope())
	if desplazamiento == antes:
		return
	_zona.queue_redraw()
	queue_redraw()
	_revisar()


func _hablar(dt: float):
	if _cierre >= 0.0:
		_cierre -= dt
		if _cierre <= 0.0:
			cerrar()
		return
	_espera -= dt
	if _espera > 0.0:
		return
	if _paso >= _items.size():
		_cierre = CIERRE
		return
	var item: Dictionary = _items[_paso]
	if item.tipo != "voz":
		# La operadora y lo que se oye aparecen enteros.
		if item.tipo == "acotacion":
			var sonidos: Array = _opciones.get("sonidos", [])
			var id: String = str(sonidos[_acotaciones]) if _acotaciones < sonidos.size() else ""
			if id != "":
				j.sonido.cuerpo(id)
			_acotaciones += 1
		_paso += 1
		_letras = 0
		_espera = ACOTACION if item.tipo == "acotacion" else ENTRE
		_seguir()
		return
	var texto: String = item.texto
	var velocidad: float = hud.velocidad_texto if hud.velocidad_texto > 0.0 else 1.0
	_acum += dt * VOZ * velocidad
	while _acum >= 1.0 and _letras < texto.length():
		_acum -= 1.0
		var c := texto[_letras]
		if c != " " and c != "\n":
			j.sonido.voz(str(_opciones.get("voz", "")))
		# El corte de renglón de la hoja no es una pausa de quien habla.
		var frena := 0.0 if c == "\n" else Pantallas.pausa(texto, _letras)
		_letras += 1
		if frena > 0.0:
			_espera = frena * PAUSA
			_acum = 0.0
			break
	if _letras >= texto.length():
		_paso += 1
		_letras = 0
		_acum = 0.0
		_espera = maxf(_espera, ENTRE)
	_seguir()


## El mensaje de voz se corre solo para que lo último que se dijo quede a la vista.
func _seguir():
	var hasta := 0.0
	for i in mini(_paso + 1, _items.size()):
		hasta = _items[i].y + _items[i].alto
	desplazamiento = clampf(hasta + 8.0 - _zona.size.y, 0.0, _tope())
	_zona.queue_redraw()


# --- Entrada -----------------------------------------------------------------------------------


func _es_atras(e) -> bool:
	if e is InputEventKey:
		return e.keycode in [KEY_LEFT, KEY_BACKSPACE, KEY_C, KEY_TAB]
	return e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_RIGHT


func entrada(e):
	if not abierta:
		return
	if _es_atras(e):
		if e.is_echo():
			return
		_sosteniendo = e.pressed
		queue_redraw()
		return
	if como == "casilla" or not e.is_pressed():
		return
	var pagina: float = _zona.size.y * .72
	var renglon := _renglon(_tam(17))
	if e is InputEventKey:
		match e.keycode:
			KEY_DOWN:
				_correr(renglon * 2.0)
			KEY_UP:
				_correr(-renglon * 2.0)
			KEY_PAGEUP:
				_correr(-pagina)
			KEY_PAGEDOWN:
				_correr(pagina)
			KEY_E, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_RIGHT:
				if not e.echo:
					_seguir_leyendo(pagina)
	elif e is InputEventMouseButton:
		match e.button_index:
			MOUSE_BUTTON_WHEEL_DOWN:
				_correr(renglon * 3.0)
			MOUSE_BUTTON_WHEEL_UP:
				_correr(-renglon * 3.0)
			MOUSE_BUTTON_LEFT:
				_seguir_leyendo(pagina)


## La tecla de usar pasa de página; al final del hilo, toma lo que se ofrece ahí (una sola vez).
func _seguir_leyendo(pagina: float):
	if desplazamiento < _tope() - .5:
		j.sonido.cuerpo("nokio_tecla")
		_correr(pagina)
		return
	if pie_accion != "" and _en_fin and (_fin_t >= GRACIA or j.prueba):
		accion.emit()


# --- Dibujo ------------------------------------------------------------------------------------


func _pieza(x: float, y: float, w: float, h: float, color: String, radio := 5):
	var caja := StyleBoxFlat.new()
	caja.bg_color = Color(color)
	caja.set_corner_radius_all(radio)
	draw_style_box(caja, Rect2(x, y, w, h))


func _escribir(
	lienzo: CanvasItem,
	x: float,
	y: float,
	ancho: float,
	s: String,
	tam: int,
	color: Color,
	al: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
):
	lienzo.draw_string(Nokio.LETRA, Vector2(x, y), s, al, ancho, tam, color)


## El marco: el cuerpo del Nokio que asoma arriba (la tapa de color, el frente plateado con las ranuras del
## parlante y el vidrio ahumado, como en nokio_carcasa.gd) y su pantalla estirada hasta abajo. Acá el cristal
## no es el de puntos: la hoja se lee con la letra de Ajustes.
func _draw():
	var x := _zona.position.x - 26.0
	var w := _ancho + 52.0
	var tapa: Color = Carcasa.TAPAS[j.celular.nokio.tapa if j.celular else "azul"][0]
	_pieza(x - 26, -44, w + 52, 760, "0b0d10", 60)
	_pieza(x - 22, -46, w + 44, 760, tapa.lightened(.16).to_html(), 58)
	_pieza(x - 19, -42, w + 38, 760, tapa.darkened(.12).to_html(), 56)
	# El frente plateado termina en curva debajo del vidrio: la ayuda del pie queda sobre la tapa.
	_pieza(x - 13, -38, w + 26, 649, Carcasa.PLATA.darkened(.1).to_html(), 40)
	# Las ranuras del parlante: tres, la del medio más larga.
	_pieza(576 - 46, 4, 92, 30, Carcasa.PLATA_SOMBRA.to_html(), 15)
	for i in 3:
		var largo := 62.0 if i == 1 else 46.0
		_pieza(576 - largo * .5, 9.0 + i * 7.5, largo, 4, "0c0e10", 2)
	# La marca, impresa chica en una esquina del frente.
	_escribir(self, x - 2, 38, 80, Copy.t("movi.marca").replace(" ", "").to_lower(), 13, Color("7d8488"))
	_pieza(x - 7, 46, w + 14, 560, "15181b", 12)
	_pieza(x - 4, 49, w + 8, 554, "0a0c0e", 10)
	_pieza(x, 53, w, 546, "bad093", 7)
	_pieza(x + 2, 55, w - 4, 4, "9ab47c", 2)
	# La fila de estado del aparato: señal, hora y batería.
	var tinta: Color = Nokio.TINTA
	var c = j.celular
	var rayas: int = c.senal() if c else 0
	for i in 4:
		draw_rect(Rect2(x + 12 + 5 * i, 76 - i * 3, 3, 4 + i * 3), tinta if i < rayas else Nokio.APAGADO)
	_escribir(self, x, 80, w, hud.reloj.text, 15, tinta, HORIZONTAL_ALIGNMENT_CENTER)
	var carga: float = c.bateria() if c and j.desvio.activo else 1.0
	draw_rect(Rect2(x + w - 40, 68, 25, 12), tinta, false, 2.)
	draw_rect(Rect2(x + w - 14, 71, 3, 6), tinta)
	for i in ceili(carga * 4.):
		draw_rect(Rect2(x + w - 37.5 + i * 5.5, 71, 4, 6), tinta)
	draw_line(Vector2(x + 8, 88), Vector2(x + w - 8, 88), tinta)
	# Abajo, las dos teclas: la izquierda vacía y Atrás, que se llena mientras se la mantiene.
	draw_line(Vector2(x + 8, 558), Vector2(x + w - 8, 558), tinta)
	var chico := _tam(14)
	if como == "hilo" and _mensajes > 0:
		_escribir(self, x + 14, 581, w * .5, "%d / %d" % [_pasadas.size(), _mensajes], chico, tinta)
	_escribir(self, x + w * .5, 581, w * .5 - 14, Copy.t("movi.atras"), chico, tinta, HORIZONTAL_ALIGNMENT_RIGHT)
	if _sosten > 0.0:
		var largo := 84.0 * clampf(_sosten / SOSTEN, 0.0, 1.0)
		draw_rect(Rect2(x + w - 14 - largo, 587, largo, 3), tinta)
	_escribir(
		self,
		0,
		628,
		1152,
		Copy.t("movi.hoja_ayuda_voz") if como == "casilla" else Copy.t("movi.hoja_ayuda"),
		16,
		Color("e3e5d9"),
		HORIZONTAL_ALIGNMENT_CENTER
	)
	# Si queda texto abajo o arriba, una barra fina lo dice.
	if _tope() > 0.0:
		var alto := _zona.size.y
		var tramo := alto * alto / _alto_total
		var desde := ARRIBA + (alto - tramo) * desplazamiento / _tope()
		draw_line(Vector2(x + w - 7, ARRIBA), Vector2(x + w - 7, ABAJO), Nokio.APAGADO, 1.)
		draw_rect(Rect2(x + w - 9, desde, 4, tramo), tinta)


func _dibujar_texto():
	var tinta: Color = Nokio.TINTA
	var alto_zona := _zona.size.y
	for i in _items.size():
		var item: Dictionary = _items[i]
		var y: float = item.y - desplazamiento
		if y > alto_zona or y + item.alto < 0.0:
			continue
		var tam: int = item.tam
		var base := y + Nokio.LETRA.get_ascent(tam)
		match item.tipo:
			"dia":
				var largo := Nokio.LETRA.get_string_size(item.texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
				var medio: float = y + item.alto * .5
				_escribir(_zona, 0, base + 3, _ancho, item.texto, tam, tinta, HORIZONTAL_ALIGNMENT_CENTER)
				_zona.draw_line(Vector2(0, medio), Vector2(_ancho * .5 - largo * .5 - 12, medio), Nokio.APAGADO)
				_zona.draw_line(Vector2(_ancho * .5 + largo * .5 + 12, medio), Vector2(_ancho, medio), Nokio.APAGADO)
			"accion":
				var largo := Nokio.LETRA.get_string_size(item.texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
				var x0 := (_ancho - largo) * .5 - 10
				_zona.draw_rect(Rect2(x0, y, largo + 20, item.alto), tinta)
				_escribir(_zona, x0 + 10, base + 4, largo + 4, item.texto, tam, Nokio.LCD)
			"msj":
				_dibujar_mensaje(item, y)
			_:
				_dibujar_voz(item, i, y)


## Quién y a qué hora en un renglón chico (ella, sobre tinta; él, apenas subrayado) y el texto debajo.
func _dibujar_mensaje(item: Dictionary, y: float):
	var tinta: Color = Nokio.TINTA
	var chico: int = item.chico
	var x: float = item.sangria
	var firma: String = item.quien + "  " + item.hora
	var largo := Nokio.LETRA.get_string_size(firma, HORIZONTAL_ALIGNMENT_LEFT, -1, chico).x
	var alto_chico := _renglon(chico)
	var base := y + Nokio.LETRA.get_ascent(chico) + 1.0
	if item.propio:
		_escribir(_zona, x, base, _ancho - x, firma, chico, tinta)
		_zona.draw_line(Vector2(x, y + alto_chico - 1), Vector2(x + largo, y + alto_chico - 1), tinta)
	else:
		_zona.draw_rect(Rect2(x, y, largo + 12, alto_chico), tinta)
		_escribir(_zona, x + 6, base, largo + 4, firma, chico, Nokio.LCD)
		if item.parte != "":
			_escribir(_zona, x + largo + 22, base, 80, item.parte, chico, tinta)
	var tam: int = item.tam
	var paso_y := _renglon(tam)
	for k in item.lineas.size():
		var linea_y: float = y + alto_chico + 2.0 + k * paso_y + Nokio.LETRA.get_ascent(tam)
		_escribir(_zona, x, linea_y, _ancho - x, item.lineas[k], tam, tinta)


## Una parte del mensaje de voz: lo ya dicho entero, lo que se está diciendo hasta la letra que va y lo
## que falta, nada.
func _dibujar_voz(item: Dictionary, i: int, y: float):
	if i > _paso or (i == _paso and item.tipo != "voz"):
		return
	var tam: int = item.tam
	var paso_y := _renglon(tam)
	var color: Color = Nokio.TINTA if item.tipo == "voz" else Color(Nokio.TINTA, .72)
	var quedan := _letras if i == _paso else 1 << 30
	for k in item.lineas.size():
		if quedan <= 0:
			break
		var renglon: String = item.lineas[k]
		_escribir(_zona, 0, y + k * paso_y + Nokio.LETRA.get_ascent(tam), _ancho, renglon.left(quedan), tam, color)
		# El salto de renglón también cuenta como letra del texto.
		quedan -= renglon.length() + 1
