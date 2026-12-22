extends Control
const Estilo = preload("res://menu_estilo.gd")
const Copy = preload("res://copy.gd")
const Marca = preload("res://marca.gd")
## Presentación del episodio. El director conserva la lógica de la noche.
signal aceptada(indice: int)
signal atras
signal pip(voz: String)
signal saltar_corte
signal relato_fin
## E, Enter, Espacio o un clic durante un plano con cámara propia (la entrada a la noche, el cierre del final).
signal saltar_plano
## Relato de entrada: un texto largo que se escribe a máquina, letra por letra.
var relato_listo := false
var _relato: Label
var _relato_aviso: Label
var _relato_letras := 0.0
## La placa del episodio antes del relato y cuánto lleva en pantalla.
var _placa: Control
var _placa_t := 0.0
const PLACA := 4.6
## Segundos sin tocar nada en la portada. Pasado QUIETO el texto se apaga y queda la imagen.
var _quieto := 0.0
const QUIETO := 24.0
## Recién despierta: por un momento no elige nada, para que el clic o la tecla que la trajo no arranque.
var _despertar := 0.0
var hud
var modo := ""
## Créditos y calibración comparten las reglas de entrada de la portada.
var ficha := ""
var brillo: HSlider
var muestras: Array[ColorRect] = []
var nivel: Label
var avisos_legales: RichTextLabel
var _opcion_previa := 0
var _brillo_previo := 50
var opciones: Array = []
var seleccion := 0
var botones: Array[Button] = []
var base: Control
var cabecera: Label
var texto: Label
## Caja de diálogo: velo de abajo, filete junto al nombre, números de las respuestas y teclas.
var velo: TextureRect
var filete: TextureRect
var numeros: Array[Label] = []
var teclas: Label
var _escala := 1.0
var escribiendo := false
var instantaneo := false
var _letras := 0.0
var _voz := ""
## Segundos en los que la pantalla final (o la portada que le sigue) no acepta con el teclado:
## quien venía pasando carteles con la E no se saltea el cierre ni arranca otra partida.
var gracia := 0.0
const GRACIA := 1.5
## Lo mismo en la elección del final, más largo: quien venía pasando texto no elige sin leer.
const GRACIA_FINAL := 2.0
## Respuestas que se ven y no se pueden elegir: lo que Nico no puede decir. Son índices de la lista, que
## no se corre: el que llega a responder() es el de siempre.
var tachadas: Array = []
## El diálogo en curso es la elección del final: ninguna respuesta apuntada de entrada y gracia larga.
var _final := false
## El aviso de contenido de esta versión. Quien vio uno anterior lo vuelve a ver.
const AVISO := 4
var _detalle := false
## Ya se mostró en esta sesión el renglón de la partida de la campaña anterior.
var _anterior := false
## Los carteles negros entran y salen con un fundido: sobre la estación, sobre otro cartel o hacia la caja.
const APARECE := .6
const DESAPARECE := .9
## El cartel en pantalla ya se leyó entero (o es un cartel de hora): al irse se funde en vez de cortar.
var _fundir_salida := false
const COBRE := Color("#f2ac6c")
const MARFIL := Color("#f0e6d1")
const VERDE := Color("#b5c779")
const NOCHE := Color("#04070a")
## El nombre de quien habla toma el color de su voz; el teléfono y Nico quedan en cobre.
const VOCES := {
	"diego": Color("#eab46a"),
	"mariana": Color("#ec9f8c"),
	"hombre": Color("#9fc2b4"),
	"ruben": Color("#d9b77f"),
}


func montar(h):
	hud = h
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func limpiar():
	escribiendo = false
	if is_instance_valid(base):
		if modo == "corte" and _fundir_salida and not instantaneo:
			# El cartel que se va queda encima un momento y se apaga solo; no se puede volver a tocar.
			var viejo := base
			_relato = null
			var t := viejo.create_tween()
			t.tween_property(viejo, "modulate:a", 0.0, DESAPARECE).set_trans(Tween.TRANS_SINE)
			t.tween_callback(viejo.queue_free)
		else:
			base.visible = false
			base.queue_free()
	base = null
	_fundir_salida = false
	modo = ""
	ficha = ""
	muestras.clear()
	botones.clear()
	hud.centro.visible = true
	hud.texto.visible = true
	hud.prompt.visible = true


func iniciar(tipo: String):
	limpiar()
	base = Control.new()
	add_child(base)
	base.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	modo = tipo
	_fundir_salida = false
	hud.centro.visible = false
	hud.prompt.visible = false
	hud.texto.visible = false
	seleccion = 0


## Un cartel nuevo entra desde transparente sobre lo que haya debajo.
func _aparecer():
	_fundir_salida = true
	if instantaneo:
		return
	base.modulate.a = 0.0
	base.create_tween().tween_property(base, "modulate:a", 1.0, APARECE).set_trans(Tween.TRANS_SINE)


## Un plano en el mundo con cámara propia: la interfaz queda vacía y el juego, quieto, hasta que termina.
func plano():
	iniciar("plano")


## La pausa y Ajustes conservan estas pantallas para no destapar la escena 3D.
func sobre_negro() -> bool:
	return modo in ["corte", "final", "regional"]


func rotulo(
	mensaje: String, x: int, y: int, w: int, h: int, tam: int, color: Color = MARFIL, centro: bool = false
) -> Label:
	var l: Label = hud.rotulo(base, mensaje, Vector2(x, y), Vector2(w, h), tam, centro)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func fondo(x: int, y: int, w: int, h: int, color: Color):
	return hud.rect(base, Vector2(x, y), Vector2(w, h), color)


func estilo(color: Color, radio: int = 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radio)
	return s


func boton(t: String, x: int, y: int, w: int, h: int, accion: Callable, tecla := false):
	var b := Button.new()
	b.text = t
	b.position = Vector2(x, y)
	b.size = Vector2(w, h)
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER if tecla else HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = FOCUS_NONE
	b.add_theme_font_override("font", hud.letra)
	hud.medida(b, 14 if tecla else 15)
	for estado in ["hover", "pressed", "normal"]:
		b.add_theme_stylebox_override(
			estado, estilo(Color("#454e54") if tecla else Color.TRANSPARENT, 9 if tecla else 0)
		)
		b.add_theme_color_override("font_" + estado + "_color", MARFIL)
	b.add_theme_color_override("font_hover_color", COBRE)
	base.add_child(b)
	b.pressed.connect(accion)
	return b


## Apunta una opción. En un diálogo saltea las tachadas, hacia «sentido»; con i negativo no apunta ninguna.
func apuntar(i: int, sentido := 1):
	if botones.is_empty():
		return
	if modo == "dialogo":
		seleccion = _libre(posmod(i, botones.size()), sentido) if i >= 0 else -1
	else:
		seleccion = posmod(i, botones.size())
	for j in botones.size():
		var activo: bool = j == seleccion
		if modo == "dialogo":
			_marcar(j, activo)
			continue
		var b: Button = botones[j]
		b.set_meta(&"seleccionado", activo)
		# La elegida se enciende; el mouse por encima de otra no la prende sola.
		for estado in ["", "hover_", "pressed_"]:
			b.add_theme_color_override("font_" + estado + "color", Estilo.HUESO if activo else Estilo.TENUE)
		b.queue_redraw()


## La primera respuesta sin tachar desde i, en ese sentido. -1 si están todas tachadas.
func _libre(i: int, sentido: int) -> int:
	for n in botones.size():
		var k := posmod(i + n * sentido, botones.size())
		if k not in tachadas:
			return k
	return -1


## Tacha respuestas del diálogo que ya está en pantalla (para quien lo abre por historia.hablar, que no
## pasa la lista). Si la apuntada quedó tachada, pasa a la siguiente.
func tachar(lista: Array):
	if modo != "dialogo":
		return
	tachadas = lista.duplicate()
	apuntar(seleccion)
	for b in botones:
		b.queue_redraw()


## Vuelve la elección del final al diálogo que ya está en pantalla: nada apuntado y dos segundos de gracia.
func decisivo():
	if modo != "dialogo":
		return
	_final = true
	gracia = 0.0 if instantaneo else GRACIA_FINAL
	apuntar(-1)


## La raya de la respuesta tachada, sobre el texto.
func _raya(b: Button, i: int):
	if i not in tachadas:
		return
	var fuente := b.get_theme_font("font")
	var largo := fuente.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x
	var y := roundf(b.size.y * .5) + 1.0
	b.draw_line(Vector2(36, y), Vector2(44 + largo, y), Color(MARFIL, .62), 1.5)


## Elegir una respuesta del diálogo, con la tecla, el número o el mouse. Una tachada no se elige, y en la
## elección del final tampoco nada durante la gracia.
func elegir_respuesta(i: int):
	if i < 0 or i >= botones.size() or i in tachadas:
		return
	if _final and gracia > 0.0:
		return
	aceptada.emit(i)


## Respuesta de diálogo: la elegida se enciende en cobre con una raya a la izquierda; el resto, en marfil.
## La tachada queda apagada, con su raya encima.
func _marcar(j: int, activo: bool):
	if j in tachadas:
		var apagada := estilo(Color.TRANSPARENT, 3)
		apagada.content_margin_left = 40
		apagada.content_margin_right = 12
		for estado in ["normal", "hover", "pressed"]:
			botones[j].add_theme_stylebox_override(estado, apagada)
		for estado in ["", "hover_", "pressed_"]:
			botones[j].add_theme_color_override("font_" + estado + "color", Color(MARFIL, .42))
		if j < numeros.size():
			numeros[j].add_theme_color_override("font_color", Color(MARFIL, .2))
		return
	var e := estilo(Color(COBRE, .13) if activo else Color.TRANSPARENT, 3)
	e.content_margin_left = 40
	e.content_margin_right = 12
	if activo:
		e.border_width_left = 2
		e.border_color = COBRE
	for estado in ["normal", "hover", "pressed"]:
		botones[j].add_theme_stylebox_override(estado, e)
	var c: Color = COBRE if activo else Color(MARFIL, .86)
	for estado in ["", "hover_", "pressed_"]:
		botones[j].add_theme_color_override("font_" + estado + "color", c)
	if j < numeros.size():
		numeros[j].add_theme_color_override("font_color", Color(COBRE, .9) if activo else Color(MARFIL, .4))


func elegir(lista: Array, x: int, y: int, w: int, paso: int):
	opciones = lista
	for i in lista.size():
		var b: Button = boton("", x, y + i * paso, w, paso - 2, func(): elegir_opcion(i))
		var etiqueta: String = lista[i]
		if etiqueta == Copy.t("menu.inicio"):
			etiqueta = Copy.t("menu.empezar")
		elif etiqueta == Copy.t("portada.explorar_estacion"):
			etiqueta = Copy.t("menu.explorar")
		b.text = etiqueta
		Estilo.plano(b)
		hud.medida(b, 21 if paso >= Estilo.PASO else 18)
		b.mouse_entered.connect(func(): apuntar(i))
		botones.append(b)
	apuntar(0)


func elegir_opcion(i: int):
	if modo == "dialogo":
		elegir_respuesta(i)
		return
	if modo != "inicio" or instantaneo:
		aceptada.emit(i)
		return
	# Con el menú apagado, un clic a ciegas sólo lo trae de vuelta.
	if dormida() or _despertar > 0.0:
		_despabilar()
		return
	var ajustes = hud.get_parent().ajustes
	if ficha == "creditos" and i == 1:
		licencias()
	elif ficha == "licencias":
		creditos()
		apuntar(1)
	elif ficha == "aviso":
		_elegir_aviso(opciones[i])
	elif ficha == "creditos" or (ficha == "brillo" and i == 1):
		volver_portada()
	elif ficha == "brillo":
		ajustes.valores.calibrado = true
		ajustes.guardar()
		# El director lee la opción desde la lista original de la portada.
		portada()
		aceptada.emit(_opcion_previa)
	elif opciones[i] == Copy.t("portada.creditos"):
		_opcion_previa = i
		creditos()
	elif opciones[i] in [Copy.t("menu.inicio"), Copy.t("menu.continuar")] and _pide_aviso(opciones[i]):
		_opcion_previa = i
		aviso()
	elif opciones[i] in [Copy.t("menu.inicio"), Copy.t("menu.continuar")] and not ajustes.valores.calibrado:
		_opcion_previa = i
		calibrar()
	else:
		aceptada.emit(i)


func volver_portada():
	if ficha == "brillo":
		hud.get_parent().ajustes.cambiar("brillo", _brillo_previo)
	portada()
	apuntar(_opcion_previa)


func creditos():
	iniciar("inicio")
	ficha = "creditos"
	Estilo.fondo(base, true)
	Marca.creditos(hud, base)
	hud.pie_de_ayuda(base, 604.0, 536.0, 452.0)
	elegir([Copy.t("portada.volver"), Copy.t("portada.ver_licencias")], 98, 528, 360, 32)


func licencias():
	iniciar("inicio")
	ficha = "licencias"
	Estilo.fondo(base, true)
	Estilo.texto(base, Copy.t("portada.ver_licencias"), 96, 50, 30)
	var textos := PackedStringArray([Copy.t("creditos.hecho_aca")])
	for archivo in [
		"OFL-EBGaramond.txt",
		"OFL-Cousine.txt",
		"OFL-Barlow.txt",
		"OFL-Caveat.txt",
		"OFL-DSEG.txt",
		"OFL-Oswald.txt",
		"LICENSE-SpecialElite.txt"
	]:
		textos.append(archivo.get_basename() + "\n\n" + FileAccess.get_file_as_string("res://fuentes/" + archivo))
	textos.append("Godot Engine\n\n" + Engine.get_license_text())
	for componente in Engine.get_copyright_info():
		textos.append(componente.name)
		for parte in componente.parts:
			textos.append(" · ".join(parte.copyright) + "  /  " + parte.license)
	var licencias_motor := Engine.get_license_info()
	for nombre in licencias_motor:
		textos.append(nombre + "\n\n" + licencias_motor[nombre])
	avisos_legales = RichTextLabel.new()
	avisos_legales.position = Vector2(98, 112)
	avisos_legales.size = Vector2(958, 400)
	avisos_legales.add_theme_font_override("normal_font", Estilo.LETRA)
	avisos_legales.add_theme_font_size_override("normal_font_size", roundi(15 * hud.escala))
	avisos_legales.add_theme_color_override("default_color", Color(Estilo.HUESO, .84))
	avisos_legales.add_theme_constant_override("line_separation", 3)
	avisos_legales.selection_enabled = true
	avisos_legales.text = "\n\n".join(textos)
	base.add_child(avisos_legales)
	elegir([Copy.t("portada.volver_creditos")], 98, 546, 300, 32)
	var desplazar := rotulo(Copy.t("portada.desplazar"), 656, 546, 400, 32, 13, Estilo.TENUE)
	desplazar.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


## El aviso de contenido va siempre que se empieza una partida nueva, haya o no calibrado el brillo, y al
## continuar si el último que se vio es de una versión anterior.
func _pide_aviso(opcion: String) -> bool:
	return opcion == Copy.t("menu.inicio") or hud.get_parent().ajustes.valores.aviso_version < AVISO


## El aviso de contenido, sobre negro, en dos niveles: el general se muestra siempre; el detalle, que
## adelanta la trama, sólo si se pide.
func aviso(detalle := false):
	iniciar("inicio")
	ficha = "aviso"
	_detalle = detalle
	fondo(0, 0, 1152, 648, Estilo.NEGRO)
	var titulo := rotulo(Copy.t("portada.preparar"), 0, 50, 1152, 48, 30, Estilo.HUESO, true)
	titulo.add_theme_font_override("font", Estilo.serif(480, 2))
	var cuerpo := Copy.t("portada.aviso")
	if detalle:
		cuerpo += "\n\n" + Copy.t("portada.aviso_detalle_texto")
	var ancho := 720
	var l := rotulo(cuerpo, (1152 - ancho) / 2, 116, ancho, 10, 16, Color(Estilo.HUESO, .86), true)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l.add_theme_constant_override("line_spacing", 4)
	# La letra de Ajustes cambia el alto del texto: las opciones van debajo, donde termine.
	var fuente := l.get_theme_font("font")
	var px := l.get_theme_font_size("font_size")
	var corte := TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND
	var alto := fuente.get_multiline_string_size(cuerpo, HORIZONTAL_ALIGNMENT_CENTER, ancho, px, -1, corte).y
	alto += 4.0 * (alto / fuente.get_height(px))
	l.size.y = alto
	var lista := [Copy.t("portada.aviso_seguir"), Copy.t("portada.aviso_salir")]
	if not detalle:
		lista.insert(1, Copy.t("portada.aviso_detalle"))
	var y := clampi(roundi(116 + alto + 26), 360, 648 - 44 - lista.size() * Estilo.PASO)
	elegir(lista, 456, y, 360, Estilo.PASO)


func _elegir_aviso(opcion: String):
	if opcion == Copy.t("portada.aviso_detalle"):
		aviso(true)
	elif opcion == Copy.t("portada.aviso_salir"):
		volver_portada()
	else:
		var ajustes = hud.get_parent().ajustes
		ajustes.valores.aviso_version = AVISO
		ajustes.guardar()
		if not ajustes.valores.calibrado:
			calibrar()
		else:
			# El director lee la opción desde la lista original de la portada.
			portada()
			aceptada.emit(_opcion_previa)


## Antes del primer turno, después del aviso: los auriculares y el brillo, sobre negro, en una sola columna
## centrada.
func calibrar():
	var ajustes = hud.get_parent().ajustes
	iniciar("inicio")
	ficha = "brillo"
	_brillo_previo = ajustes.valores.brillo
	fondo(0, 0, 1152, 648, Estilo.NEGRO)
	var titulo := rotulo(Copy.t("portada.preparar"), 0, 58, 1152, 48, 30, Estilo.HUESO, true)
	titulo.add_theme_font_override("font", Estilo.serif(480, 2))
	rotulo(Copy.t("portada.auriculares"), 0, 150, 1152, 26, 15, Estilo.TENUE, true)
	fondo(369, 248, 414, 84, Color.BLACK)
	for x in [387, 515, 643]:
		muestras.append(fondo(x, 261, 122, 58, Color.BLACK))
	rotulo(Copy.t("portada.calibrar"), 0, 344, 1152, 32, 16, Color(Estilo.HUESO, .86), true)
	brillo = HSlider.new()
	brillo.position = Vector2(398, 388)
	brillo.size = Vector2(320, 26)
	brillo.focus_mode = FOCUS_NONE
	brillo.scrollable = false
	brillo.value = _brillo_previo
	Estilo.barra(brillo)
	base.add_child(brillo)
	nivel = rotulo("", 728, 385, 60, 32, 14, Estilo.TENUE)
	actualizar_muestras()
	brillo.value_changed.connect(
		func(v):
			ajustes.cambiar("brillo", roundi(v))
			actualizar_muestras()
	)
	rotulo(Copy.t("portada.flechas"), 0, 424, 1152, 26, 13, Estilo.TENUE, true)
	elegir([Copy.t("portada.continuar"), Copy.t("portada.volver")], 520, 488, 220, Estilo.PASO)


func actualizar_muestras():
	var exponente: float = hud.get_parent().ajustes.gamma_imagen()
	for i in muestras.size():
		var v := pow([.045, .18, .74][i], exponente)
		muestras[i].color = Color(v, v, v)
	nivel.text = str(roundi(brillo.value)) + "%"


## La portada: el nombre, el episodio y pocas opciones abajo a la izquierda, sobre los planos de la
## estación. Quieta un rato, el texto se apaga y queda sólo la imagen; cualquier tecla o el mouse lo traen.
func portada():
	iniciar("inicio")
	if get_tree().get_meta(&"tn_gracia_portada", false):
		get_tree().remove_meta(&"tn_gracia_portada")
		gracia = 0.0 if instantaneo else GRACIA
	Estilo.fondo(base)
	var lista: Array = []
	var juego = hud.get_parent()
	if juego.afueras:
		if juego.desvio.guardada():
			lista.append(Copy.t("menu.continuar"))
		lista.append(Copy.t("menu.inicio"))
	# El paseo de la 0.1 y el panel F1 quedan para el editor y las pruebas: el release no los muestra.
	if OS.is_debug_build():
		lista.append(Copy.t("portada.explorar_estacion"))
	lista.append_array([Copy.t("portada.ajustes"), Copy.t("portada.creditos"), Copy.t("portada.salir")])
	var y := 648 - 54 - lista.size() * Estilo.PASO
	Estilo.logotipo(base, Copy.t("portada.marca"), 95, y - 137, 414)
	Estilo.texto(base, Copy.t("menu.episodio"), 98, y - 60, 23, Color(Estilo.HUESO, .8), Estilo.serif(420, 1, true))
	elegir(lista, 98, y, 320, Estilo.PASO)
	var lugar := rotulo(Copy.t("portada.lugar"), 656, 596, 400, 24, 12, Estilo.TENUE)
	lugar.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_avisar_partida_anterior(juego)
	_quieto = 0.0
	_despertar = 0.0


## Quien tiene guardada una partida de la campaña anterior y ninguna de esta lo lee una vez, en un renglón:
## esa partida no se toca ni se borra, pero no sigue acá. Queda anotado en ajustes.cfg ([uso]).
func _avisar_partida_anterior(juego):
	if not juego.afueras or not juego.historia or juego.desvio.guardada():
		return
	if not FileAccess.file_exists(str(juego.historia.partida) + ".desvio"):
		return
	if not _anterior:
		if juego.ajustes.uso.get("partida_anterior_vista", 0) > 0:
			return
		_anterior = true
		juego.ajustes.contar("partida_anterior_vista")
	var l := rotulo(Copy.t("menu.partida_anterior"), 556, 572, 500, 24, 12, Estilo.TENUE)
	l.name = "PartidaAnterior"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


## La portada lleva un rato quieta y el texto ya se apagó (o casi).
func dormida() -> bool:
	return modo == "inicio" and ficha == "" and is_instance_valid(base) and base.modulate.a < .5


func _despabilar():
	if dormida():
		_despertar = .45
	_quieto = 0.0


func _respirar(dt: float):
	_quieto += dt
	_despertar = maxf(0.0, _despertar - dt)
	var meta := 0.0 if _quieto > QUIETO else 1.0
	base.modulate.a = move_toward(base.modulate.a, meta, dt / (2.8 if meta == 0.0 else .3))


## Una línea con sus respuestas. «tachar_lista» son los índices de las que se ven y no se pueden elegir (ni
## con el número, ni con la tecla de usar, ni con un clic). «final_dialogo» es la elección del final: no
## hay nada apuntado de entrada y los primeros dos segundos no elige.
func dialogo(
	quien: String,
	linea: String,
	respuestas: Array,
	voz := "",
	seguido := false,
	tachar_lista: Array = [],
	final_dialogo := false
):
	iniciar("dialogo")
	tachadas = tachar_lista.duplicate()
	if tachadas.is_empty():
		tachadas = _tachadas_del_director(respuestas)
	_final = final_dialogo
	gracia = 0.0 if instantaneo or not _final else GRACIA_FINAL
	var tono: Color = VOCES.get(voz, COBRE)
	# Un velo que sube desde las barras de cine: la escena se sigue viendo arriba del texto.
	velo = TextureRect.new()
	velo.texture = degrade(
		[Color(NOCHE, 0), Color(NOCHE, .3), Color(NOCHE, .52), Color(NOCHE, .66)], [0.0, .3, .6, 1.0], true
	)
	velo.stretch_mode = TextureRect.STRETCH_SCALE
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	base.add_child(velo)
	cabecera = hud.a_maquina(rotulo(quien, 0, 0, 10, 10, 16, tono))
	cabecera.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_sombra(cabecera, 3)
	filete = TextureRect.new()
	filete.texture = degrade([Color(tono, .55), Color(tono, 0)], [0.0, 1.0], false)
	filete.stretch_mode = TextureRect.STRETCH_SCALE
	filete.mouse_filter = Control.MOUSE_FILTER_IGNORE
	base.add_child(filete)
	texto = rotulo(linea, 0, 0, 10, 10, 19)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	texto.add_theme_constant_override("line_spacing", 5)
	_sombra(texto, 4)
	opciones = respuestas
	numeros.clear()
	for i in respuestas.size():
		var b: Button = boton(respuestas[i], 0, 0, 10, 10, func(): elegir_respuesta(i))
		hud.medida(b, 16)
		b.add_theme_constant_override("outline_size", 4)
		b.add_theme_color_override("font_outline_color", Color(0, 0, 0, .5))
		b.mouse_entered.connect(
			func():
				if i not in tachadas:
					apuntar(i)
		)
		b.draw.connect(_raya.bind(b, i))
		botones.append(b)
		# Las respuestas llevan el número con que se eligen; con una sola no hace falta.
		var n := rotulo(str(i + 1) if respuestas.size() > 1 else "", 0, 0, 10, 10, 13, Color(MARFIL, .45), true)
		n.add_theme_font_override("font", hud.mono)
		n.reparent(b, false)
		numeros.append(n)
	var ayuda := Copy.t("interfaz.dialogo.teclas") if respuestas.size() > 1 else Copy.t("interfaz.dialogo.seguir")
	teclas = rotulo(ayuda, 0, 0, 10, 10, 12)
	teclas.add_theme_color_override("font_color", Color(MARFIL, .7))
	teclas.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	teclas.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_sombra(teclas, 3)
	apuntar(-1 if _final else 0)
	acomodar()
	_voz = voz
	if not seguido and not instantaneo:
		base.modulate.a = 0.0
		base.position.y = 18
		var t := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.tween_property(base, "modulate:a", 1.0, .28)
		t.tween_property(base, "position:y", 0.0, .32)
	if instantaneo:
		_mostrar_respuestas(false)
		return
	# El texto entra letra por letra y las respuestas aparecen al final, en el lugar que ya tenían.
	escribiendo = true
	_letras = -4.0 if not seguido else 0.0
	texto.visible_characters = 0
	for b in botones:
		b.hide()
	teclas.hide()


## Quien abre el diálogo por el director (dias.hablar) le deja ahí las tachadas de esas mismas respuestas;
## historia.hablar no las pasa. Se leen de lo último que dijo, si es esta misma lista.
func _tachadas_del_director(respuestas: Array) -> Array:
	var juego = hud.get_parent() if hud else null
	var d = juego.get("desvio") if juego else null
	var dicho = d.get("_dicho") if d and d.get("activo") else null
	if dicho is Array and dicho.size() == 5 and dicho[3] is Array and dicho[4] is Array and dicho[3] == respuestas:
		return dicho[4].duplicate()
	return []


## Sombra corrida y un borde suave: la letra se sostiene sobre el velo y sobre la escena.
func _sombra(l: Control, borde: int):
	l.add_theme_constant_override("outline_size", borde)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, .45))
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .7))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.add_theme_constant_override("shadow_outline_size", 5)


func degrade(colores: Array, puntos: Array, vertical: bool) -> GradientTexture2D:
	var g := Gradient.new()
	g.colors = PackedColorArray(colores)
	g.offsets = PackedFloat32Array(puntos)
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 4 if vertical else 128
	t.height = 128 if vertical else 4
	t.fill_to = Vector2(0, 1) if vertical else Vector2(1, 0)
	return t


## Arma la caja de abajo hacia arriba según el tamaño de letra de Ajustes. Una columna centrada de
## unos 65 caracteres, con el mismo aire entre nombre, frase y respuestas en cualquier tamaño.
func acomodar():
	if modo != "dialogo" or not is_instance_valid(texto):
		return
	_escala = hud.escala
	var e: float = hud.escala
	var ancho := roundf(clampf(530.0 * e, 440.0, 640.0))
	var x := roundf((1152.0 - ancho) * .5)
	var aire := roundf(12.0 * e)
	var fila := roundf(31.0 * e)
	var y := 648.0 - 24.0 - fila * botones.size()
	for i in botones.size():
		var b := botones[i]
		b.position = Vector2(x - 12, y + i * fila)
		b.size = Vector2(ancho + 24, fila - 3)
		numeros[i].position = Vector2(4, 0)
		numeros[i].size = Vector2(28, fila - 3)
	texto.position.x = x
	texto.size = Vector2(ancho, 0)
	var renglones := maxi(1, texto.get_line_count())
	var alto := renglones * texto.get_line_height() + (renglones - 1) * texto.get_theme_constant("line_spacing")
	texto.size.y = alto
	y -= aire + alto
	texto.position.y = y
	var nombre := roundf(22.0 * e)
	y -= roundf(8.0 * e) + nombre
	cabecera.position = Vector2(x, y)
	cabecera.size = Vector2(ancho * .7, nombre)
	var largo := cabecera.get_theme_font("font").get_string_size(
		cabecera.text, HORIZONTAL_ALIGNMENT_LEFT, -1, cabecera.get_theme_font_size("font_size")
	)
	var pie := roundf(70.0 * e)
	filete.position = Vector2(x + largo.x + 14, y + roundf(nombre * .55))
	filete.size = Vector2(maxf(24.0, ancho - largo.x - 30 - pie), 1)
	teclas.position = Vector2(x + ancho - pie, y + 2)
	teclas.size = Vector2(pie, nombre)
	# El velo empieza bastante más arriba del nombre para que el borde no se note.
	velo.position = Vector2(0, y - 80)
	velo.size = Vector2(1152, 648 - velo.position.y)


func _mostrar_respuestas(suave: bool):
	for i in botones.size():
		var b := botones[i]
		if not is_instance_valid(b):
			continue
		b.show()
		if suave:
			b.modulate.a = 0.0
			b.create_tween().tween_property(b, "modulate:a", 1.0, .18).set_delay(.04 * i)
	# En la elección del final la gracia corre desde que las respuestas están a la vista.
	if _final and not instantaneo:
		gracia = GRACIA_FINAL
	if is_instance_valid(teclas):
		teclas.show()
		teclas.modulate.a = 0.0
		# Respira despacio: avisa que se puede seguir sin llamar la atención. En el valle no se pierde
		# sobre el velo (la letra ya es chica y va al 70 %).
		var t := teclas.create_tween().set_loops()
		t.tween_property(teclas, "modulate:a", 1.0, .9)
		t.tween_property(teclas, "modulate:a", .62, .9)


func completar():
	if not escribiendo:
		return
	escribiendo = false
	if is_instance_valid(texto):
		texto.visible_characters = -1
	_mostrar_respuestas(true)
	apuntar(seleccion)


func _process(dt: float):
	gracia = maxf(0.0, gracia - dt)
	# Cambiar el tamaño de letra en Ajustes con una charla abierta rearma la caja.
	if modo == "dialogo" and _escala != hud.escala:
		acomodar()
	if modo == "corte" and is_instance_valid(_relato) and not relato_listo and not _pasar_placa(dt):
		_escribir_relato(dt)
	if modo == "inicio" and ficha == "" and is_instance_valid(base) and not instantaneo:
		_respirar(dt)
	if not escribiendo:
		return
	if modo != "dialogo" or not is_instance_valid(texto):
		escribiendo = false
		return
	var antes := texto.visible_characters
	# Velocidad del texto de Ajustes; «Al instante» lo muestra entero.
	if hud.velocidad_texto <= 0.0:
		completar()
		return
	_letras += dt * 48.0 * hud.velocidad_texto
	var ahora := clampi(floori(_letras), antes, texto.text.length())
	if ahora <= antes:
		return
	texto.visible_characters = ahora
	for i in range(antes, ahora):
		var c := texto.text[i]
		_letras -= pausa(texto.text, i)
		if _voz != "" and i % 3 == 0 and c != " ":
			pip.emit(_voz)
	if ahora >= texto.text.length():
		completar()


## Cuántas letras de silencio cobra el signo en la posición i de una charla. La coma respira, el
## punto cierra, los suspensivos y la raya dejan un hueco y el salto de línea es la pausa más larga.
## Sólo cuenta si después viene un espacio, un salto o el final: los signos de «17:15» o «$ 1,89» no
## frenan. Una seguidilla de signos («?!», «…?», «.»») cobra una sola vez, en el último.
static func pausa(t: String, i: int) -> float:
	var c := t[i]
	if c == "\n":
		return 0.0 if i > 0 and t[i - 1] == "\n" else 14.0
	var sigue := t[i + 1] if i + 1 < t.length() else ""
	if sigue != "" and sigue != " " and sigue != "\n":
		return 0.0
	if c in ".?!":
		return 9.0
	if c in "…—":
		return 12.0
	if c in ",;:":
		return 4.0
	if c in '»")' and i > 0:
		return pausa(t.substr(0, i), i - 1)
	return 0.0


## La presentación del episodio: primero una placa con el nombre, la fecha y el lugar, sola sobre negro;
## después el relato de Nico, que se escribe letra por letra en una columna angosta. E o un clic adelantan
## cada parte.
## «titulo» y «lugar_placa» cambian lo que dice la placa: sin ellos es la del episodio (el nombre y el
## lugar); el cierre de un día pone ahí el día que termina.
func relato(cabeza: String, cuerpo: String, titulo := "", lugar_placa := ""):
	iniciar("corte")
	fondo(0, 0, 1152, 648, Color("#050708"))
	_placa = Control.new()
	_placa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	base.add_child(_placa)
	var nombre := titulo if titulo != "" else Copy.t("menu.episodio")
	var episodio := rotulo(nombre, 0, 250, 1152, 56, 40, Estilo.HUESO, true)
	episodio.add_theme_font_override("font", Estilo.serif(480, 4))
	var fecha := rotulo(cabeza, 0, 310, 1152, 30, 19, Color(Estilo.HUESO, .78), true)
	fecha.add_theme_font_override("font", Estilo.serif(420, 0, true))
	var donde := lugar_placa if lugar_placa != "" else Copy.t("prologo.lugar")
	var lugar := rotulo(donde, 0, 346, 1152, 24, 13, Estilo.TENUE, true)
	for l in [episodio, fecha, lugar]:
		l.reparent(_placa)
	_placa.modulate.a = 0.0
	_placa_t = 0.0
	_relato = rotulo(cuerpo, 276, 112, 600, 450, 19, Color(Estilo.HUESO, .92))
	_relato.add_theme_font_override("font", Estilo.serif(440))
	_relato.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_relato.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_relato.add_theme_constant_override("line_spacing", 5)
	_relato_aviso = rotulo(Copy.t("prologo.continuar"), 276, 592, 600, 22, 12, Estilo.TENUE)
	_relato_aviso.hide()
	relato_listo = false
	_relato_letras = -12.0
	_fundir_salida = false
	_relato.visible_characters = 0
	if instantaneo:
		_cerrar_relato()


## La placa entra, se queda y se apaga; recién después empieza la máquina.
func _pasar_placa(dt: float) -> bool:
	if _placa_t >= PLACA or not is_instance_valid(_placa):
		return false
	_placa_t += dt
	var a := minf(smoothstep(.3, 1.5, _placa_t), 1.0 - smoothstep(PLACA - 1.1, PLACA - .1, _placa_t))
	_placa.modulate.a = a
	if _placa_t >= PLACA:
		_saltar_placa()
	return true


func _saltar_placa():
	_placa_t = PLACA
	if is_instance_valid(_placa):
		_placa.hide()


func _escribir_relato(dt: float):
	var antes := _relato.visible_characters
	if hud.velocidad_texto <= 0.0:
		_cerrar_relato()
		return
	_relato_letras += dt * 34.0 * hud.velocidad_texto
	# Nunca retrocede: la pausa de un punto se cobra una sola vez.
	var ahora := clampi(floori(_relato_letras), antes, _relato.text.length())
	if ahora <= antes:
		return
	_relato.visible_characters = ahora
	# La máquina se detiene en los puntos y más todavía entre párrafos.
	for i in range(antes, ahora):
		var c := _relato.text[i]
		if c == "\n":
			_relato_letras -= 9.0
		elif c in ".?!…":
			_relato_letras -= 7.0
		elif c in ",;:—":
			_relato_letras -= 3.0
	if ahora >= _relato.text.length():
		_cerrar_relato()


func _cerrar_relato():
	_saltar_placa()
	relato_listo = true
	_fundir_salida = true
	_relato.visible_characters = -1
	_relato_aviso.show()
	# El parpadeo vive en el rótulo: muere con él cuando cambia la pantalla.
	var t := _relato_aviso.create_tween().set_loops()
	t.tween_property(_relato_aviso, "modulate:a", .35, .8)
	t.tween_property(_relato_aviso, "modulate:a", 1.0, .8)


func corte(hora: String, frase: String):
	iniciar("corte")
	fondo(0, 0, 1152, 648, Color("#050708"))
	var cuando := rotulo(hora, 0, 236, 1152, 72, 44, Estilo.HUESO, true)
	cuando.add_theme_font_override("font", Estilo.serif(460, 3))
	var donde := rotulo(frase, 35, 314, 1082, 64, 19, Color(Estilo.HUESO, .76), true)
	donde.add_theme_font_override("font", Estilo.serif(420, 0, true))
	_aparecer()


## Diario de días después: una hoja sobre negro. Se pasa como un cartel.
func diario(fecha: String, titular: String, cuerpo: String):
	iniciar("corte")
	fondo(0, 0, 1152, 648, Color("#050708"))
	var hoja: ColorRect = fondo(286, 86, 580, 446, Color("#d8d0bb"))
	hoja.rotation = -.012
	var tinta := Color("#24211c")
	rotulo(Copy.t("final.diario.regional"), 306, 100, 540, 46, 30, tinta, true)
	rotulo(Copy.t("final.diario.fecha", {"fecha": fecha}), 306, 146, 540, 22, 11, Color("#5b554a"), true)
	fondo(306, 172, 540, 2, tinta)
	fondo(306, 177, 540, 1, tinta)
	rotulo(Copy.t("final.diario.policiales_ruta"), 316, 192, 520, 20, 11, Color("#8a2f1c"))
	var t := rotulo(titular.to_upper(), 316, 214, 520, 64, 22, tinta)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var c := rotulo(cuerpo, 316, 290, 520, 190, 14, tinta)
	c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	c.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	fondo(316, 494, 520, 1, Color("#9d957f"))
	rotulo(Copy.t("final.diario.cualquier_dato_comisaria"), 316, 500, 520, 22, 11, Color("#5b554a"))
	rotulo(Copy.t("final.diario.seguir"), 0, 606, 1152, 24, 12, Color("#adb4a7"), true)
	_aparecer()


## Recorte opcional de El Regional. Sin temporizador, para leerlo con la letra elegida en Ajustes.
func regional(hechos: PackedStringArray):
	iniciar("regional")
	gracia = 0.0 if instantaneo else GRACIA
	fondo(0, 0, 1152, 648, Color("#050708"))
	var tinta := Color("#24211c")
	fondo(184, 38, 784, 488, Color("#d8d0bb"))
	var cabecera := rotulo(Copy.t("final.diario.regional"), 226, 51, 700, 66, 34, tinta, true)
	cabecera.add_theme_font_override("font", Estilo.serif(720, 2))
	fondo(220, 128, 712, 2, tinta)
	fondo(220, 133, 712, 1, tinta)
	rotulo(Copy.t("final.diario.policiales_ruta"), 222, 142, 706, 28, 13, Color("#802e21"))
	var texto_nota := rotulo("\n\n".join(hechos), 222, 185, 706, 310, 18, tinta)
	texto_nota.name = "Hechos"
	texto_nota.add_theme_font_override("font", Estilo.serif(440, 0))
	texto_nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto_nota.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	ajustar_regional()
	fondo(220, 502, 712, 1, tinta)
	elegir([Copy.t("movi.atras")], 515, 558, 185, Estilo.PASO)
	_aparecer()


## Al perder el foco, la pausa permite cambiar la letra incluso con la nota abierta.
func ajustar_regional():
	var texto_nota: Label = base.get_node("Hechos")
	texto_nota.update_minimum_size()
	while texto_nota.get_minimum_size().y > 310 and texto_nota.get_theme_font_size("font_size") > 14:
		texto_nota.add_theme_font_size_override("font_size", texto_nota.get_theme_font_size("font_size") - 1)
		texto_nota.update_minimum_size()


## Pantalla de cierre del episodio: nombre del final, una frase de Nico, la antología que sigue, el link
## para opinar, la carpeta con ritmo.csv y la vuelta al título. Los botones de abajo van con el mouse: la
## lista de siempre se sigue eligiendo con el teclado y la E de los carteles no abre nada.
func final(nombre: String, frase: String, lista: Array):
	iniciar("final")
	gracia = 0.0 if instantaneo else GRACIA
	fondo(0, 0, 1152, 648, Color("#050708"))
	Estilo.logotipo(base, Copy.t("portada.marca"), 468, 27, 216)
	var ep := Estilo.texto(base, Copy.t("menu.episodio"), 0, 72, 17, Estilo.TENUE, Estilo.serif(420, 1, true))
	ep.position.x = (1152 - ep.get_minimum_size().x) * .5
	var titulo := rotulo(nombre, 0, 136, 1152, 70, 44, Estilo.HUESO, true)
	titulo.add_theme_font_override("font", Estilo.serif(480, 2))
	var l := rotulo(frase, 176, 212, 800, 52, 16, Color(Estilo.HUESO, .82), true)
	l.add_theme_font_override("font", Estilo.serif(420, 0, true))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Dejar la línea de ayuda y el pie libres también con el acceso al diario.
	fondo(556, 276, 40, 1, Estilo.TENUE)
	elegir(lista, 486, 344 - (lista.size() - 2) * Estilo.PASO, 320, Estilo.PASO)
	var opinion := Marca.bloque_opinion(
		hud, base, Vector2(176, 438), 800, Copy.t("final.opinion_titulo"), Copy.t("final.opinion")
	)
	var y := 526 if opinion else 452
	var datos := rotulo(Copy.t("final.carpeta_texto"), 176, y, 560, 56, 12, Estilo.TENUE)
	datos.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	datos.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var carpeta := Marca.boton(
		hud,
		base,
		Copy.t("final.carpeta"),
		Vector2(756, y + 6),
		Vector2(220, 30),
		func(): OS.shell_open(Marca.carpeta_datos())
	)
	carpeta.name = "CarpetaDatos"
	carpeta.set_meta(&"ruta", Marca.carpeta_datos())
	var pie := rotulo(
		Copy.t("final.pie", {"version": ProjectSettings.get_setting("application/config/version")}),
		0,
		596,
		1152,
		24,
		12,
		Estilo.TENUE,
		true
	)
	pie.name = "PieVersion"


## La línea de ayuda va abajo de todo. Con la letra grande ocupa dos renglones: el pie de la versión sube lo
## que haga falta para no pisarla.
func despejar_pie(ayuda: Label):
	var pie := base.get_node_or_null("PieVersion") as Control
	if pie == null:
		return
	var arriba := ayuda.position.y + ayuda.size.y - ayuda.get_line_count() * ayuda.get_line_height() - 4.0
	pie.position.y = minf(pie.position.y, arriba - pie.size.y)


func entrada(e: InputEvent):
	if modo == "plano" and e.is_pressed() and not e.is_echo():
		if e is InputEventKey and e.keycode == KEY_ESCAPE:
			atras.emit()
		elif (
			(e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT)
			or (e is InputEventKey and e.keycode in [KEY_E, KEY_ENTER, KEY_SPACE, KEY_KP_ENTER])
		):
			saltar_plano.emit()
		return
	if modo == "inicio" and ficha == "" and (e is InputEventMouseMotion or e.is_pressed()):
		var apagada := dormida()
		_despabilar()
		# La primera tecla con el menú apagado sólo lo trae: no elige nada a ciegas.
		if apagada and e is InputEventKey:
			return
	if modo == "corte" and is_instance_valid(_relato) and e.is_pressed() and not e.is_echo():
		var seguir: bool = (
			(e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT)
			or (e is InputEventKey and e.keycode in [KEY_E, KEY_ENTER, KEY_SPACE, KEY_KP_ENTER])
		)
		if seguir:
			if _placa_t < PLACA:
				_saltar_placa()
			elif relato_listo:
				relato_fin.emit()
			else:
				_cerrar_relato()
			return
	if escribiendo and e.is_pressed() and not e.is_echo():
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			completar()
			return
		if e is InputEventKey and e.keycode in [KEY_E, KEY_ENTER, KEY_SPACE, KEY_KP_ENTER]:
			completar()
			return
		if e is InputEventKey and e.keycode >= KEY_1 and e.keycode <= KEY_5:
			completar()
	if not e is InputEventKey or not e.pressed or e.echo:
		return
	# Nico ya tradujo las teclas de movimiento y de interacción.
	var k = e.keycode
	if ficha == "licencias":
		var barra := avisos_legales.get_v_scroll_bar()
		if k in [KEY_UP, KEY_DOWN, KEY_PAGEUP, KEY_PAGEDOWN]:
			var salto := 360 if k in [KEY_PAGEUP, KEY_PAGEDOWN] else 56
			barra.value += -salto if k in [KEY_UP, KEY_PAGEUP] else salto
			return
		if k == KEY_ESCAPE:
			elegir_opcion(0)
			return
	if ficha != "" and k == KEY_ESCAPE:
		volver_portada()
		return
	if ficha == "brillo" and k in [KEY_LEFT, KEY_RIGHT]:
		brillo.value += -2 if k == KEY_LEFT else 2
		return
	if (
		gracia > 0.0
		and (modo in ["final", "inicio", "regional"] or (modo == "dialogo" and _final))
		and (k in [KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER] or (k >= KEY_1 and k <= KEY_5))
	):
		return
	if modo == "corte" and k in [KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
		saltar_corte.emit()
		return
	if not botones.is_empty():
		# Sin nada apuntado (la elección del final), la primera flecha entra por la punta que corresponde.
		if k == KEY_UP:
			apuntar(posmod(seleccion - 1, botones.size()) if seleccion >= 0 else botones.size() - 1, -1)
		elif k == KEY_DOWN:
			apuntar(posmod(seleccion + 1, botones.size()) if seleccion >= 0 else 0, 1)
		elif k in [KEY_E, KEY_ENTER, KEY_SPACE, KEY_KP_ENTER]:
			elegir_opcion(seleccion)
		elif k >= KEY_1 and k <= KEY_5 and k - KEY_1 < botones.size():
			elegir_opcion(k - KEY_1)
		elif k == KEY_ESCAPE:
			atras.emit()
