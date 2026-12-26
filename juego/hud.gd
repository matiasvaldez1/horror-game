extends Control
const Copy = preload("res://copy.gd")
const Estilo = preload("res://menu_estilo.gd")
const Marca = preload("res://marca.gd")

var j
var atajo: Label
var objetivo: Label
var _consulta_objetivo := 0.0
var prompt: Label
var texto: Label
var tiempo := 0.0
var capa_juego: Control
var menu: ColorRect
var fondo_pausa: Control
var subtitulo_pausa: Label
var boton_ayuda: Button
var boton_opciones: Button
var controles_pausa: Label
## La segunda columna de controles de la pausa: herramientas y atajos.
var controles_atajos: Label
var seguir: Button
var boton_ajustes: Button
var confirma: ColorRect
var fondo_confirma: Control
var confirma_si: Button
var confirma_no: Button
var boton_caja: Button
## Subpáginas de la pausa. Esc las cierra desde turno.gd sin reanudar el juego.
var creditos_pausa: Control
var boton_creditos: Button
var opciones: Control
var volver_a: Button
## Cuándo se abrió «¿Seguro?»: el segundo clic de un doble clic no cae en «Sí».
var confirma_desde := 0
var al_confirmar: Callable
var foco_previo: Control
var voz_menu: AudioStreamPlayer
var panel: ColorRect
var titulo: Label
var hoja: Control
var parrafo: Label
var video: TextureRect
var nota_cinta: Label
var volver: Label
## La hoja de lectura del Nokio (lectura.gd): el hilo de Cami y el mensaje de voz.
var lector: Control
## El renglón de ayuda de fuera de la ficción, al pie de la pausa.
var linea_ayuda: Label
var cruz: ColorRect
var reloj: Label
var centro: ColorRect
var crema := Color("#faecd2")
var naranja := Color("#ffad67")
var letra: FontFile = preload("res://fuentes/BarlowSemiCondensed-Medium.ttf")
var maquina: FontFile = preload("res://fuentes/SpecialElite-Regular.ttf")
var mono := SystemFont.new()
var escala := 1.0
const ESCALAS := {"Chico": .88, "Normal": 1.0, "Grande": 1.14, "Muy grande": 1.35}
## La ayuda, los avisos y el atajo no bajan de esto (en píxeles de 1152x648) en ningún tamaño.
const MINIMO := 13
## Usos de una acción después de los cuales la ayuda deja de nombrarla (el atajo de arriba, con uno).
const APRENDIDO := 3
## Dónde se centra la ayuda: con algo en la mano baja para no tapar el objeto. El aviso empieza en AVISO.
const AYUDA_Y := 385.0
const AYUDA_MANO_Y := 494.0
const AVISO := 535.0
## Avisos: el que está en pantalla, los que esperan y el texto que puso el HUD (si otro lo pisa a mano,
## la cola se descarta).
var actual := {}
var cola: Array[Dictionary] = []
var _puesto := ""
var _previo := 0.0
var _hueco := 0.0
var fondo_aviso: ColorRect
## Preferencias de Ajustes.
var subtitulos := true
var opacidad := 0.0
var velocidad_texto := 1.0
var rotulos_sonido := false
var atajo_historia := false
## Rótulos de sonido: arriba a la izquierda, debajo del reloj. [texto, segundos que le quedan].
var sonidos: Label
var _rotulos: Array = []
var _fuentes := {}
var _ids := {}
var _dichos := {}
var _radio := false
## Prefijo del sonido → clave de ayuda.sonido.*: lo que se oye y pesa en la historia.
const ROTULOS := [
	["clima_trueno_cerca", "trueno_cerca"],
	["clima_trueno_lejos", "trueno_lejos"],
	["clima_chapa", "chapa"],
	["perro_ladrido", "ladrido"],
	["perro_lejos", "perro_lejos"],
	["perro_grunido", "grunido"],
	["perro_gemido", "gemido"],
	["inq_f100", "f100"],
	["inq_radio_hora", "radio_voz"],
	["inq_agua", "agua"],
	["canilla_chorro", "agua"],
	["inq_timbre_uno", "timbre_uno"],
	["inq_ripio", "ripio"],
	["inq_bisagra", "bisagra"],
	["pasos_afuera", "pasos"],
	["nudillos", "nudillos"],
	["aplausos", "aplausos"],
	["chiflado", "chiflado"],
	["golpes", "golpes"],
	["puerta_tension", "puerta"],
	["portazo", "portazo"],
	["rotura_vidrio", "vidrio"],
	["motor", "motor"],
	["bocina", "bocina"],
	["alarma", "alarma"],
	["timbre", "telefono"],
	["sms", "sms"],
	["persiana", "persiana"],
	["gato", "gato"],
	# Paisaje sonoro (campo_sonoro.gd): solo lo que puede pesar de noche. Los pájaros no se rotulan.
	["amb_campana", "campana"],
	["amb_silbido", "silbido_lejos"],
	["amb_cimarrones", "cimarrones"],
	["amb_pasos_ripio", "pasos_lejos"],
	["amb_jadeo", "jadeo"],
	["amb_zorro", "zorro"],
	["amb_lechuza", "lechuza"],
	["amb_rama", "rama"],
	["amb_respiracion", "respiracion"],
	["amb_murmullo", "murmullo"],
	["animal_relincho", "relincho"],
	["animal_aleteo", "aleteo"],
	["animal_cascos", "cascos"],
]


func rect(p, pos: Vector2, tam: Vector2, c: Color):
	var r := ColorRect.new()
	r.position = pos
	r.size = tam
	r.color = c
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(r)
	return r


func rotulo(p, txt: String, pos: Vector2, tam: Vector2, px: int = 15, centrar: bool = false):
	var l := Label.new()
	l.position = pos
	l.size = tam
	l.text = txt
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if centrar:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", letra)
	medida(l, px)
	l.add_theme_color_override("font_color", crema)
	l.add_theme_constant_override("outline_size", 3)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, .9))
	p.add_child(l)
	return l


func boton(p, txt: String, y: float, fn: Callable) -> Button:
	var b := Button.new()
	b.text = txt
	b.position = Vector2(98, y)
	b.size = Vector2(0, 32)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	Estilo.plano(b)
	medida(b, 21)
	b.mouse_entered.connect(
		func():
			if not b.disabled:
				b.grab_focus()
	)
	# Al pasar del mouse al teclado, sólo el botón con foco conserva la raya.
	b.set_meta(&"seleccionado", false)
	b.focus_entered.connect(
		func():
			b.set_meta(&"seleccionado", true)
			sonar_menu("menu_mover")
	)
	b.focus_exited.connect(func(): b.set_meta(&"seleccionado", false))
	b.pressed.connect(func(): sonar_menu("menu_elegir"))
	b.pressed.connect(fn)
	p.add_child(b)
	return b


func encabezado(padre: Control, txt: String, y: float, px: int) -> Label:
	var l: Label = rotulo(padre, txt, Vector2(96, y), Vector2(960, 0), px)
	l.add_theme_font_override("font", Estilo.serif(480, 2))
	l.add_theme_constant_override("outline_size", 0)
	l.add_theme_color_override("font_color", Estilo.HUESO)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .55))
	l.add_theme_constant_override("shadow_outline_size", 4)
	return l


## El juego queda quieto detrás de la pausa, con el velo de la portada; oscuro para lo que se lee.
func camara(padre: Control, oscuro: bool) -> Control:
	var fondo := Control.new()
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(fondo)
	fondo.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	padre.move_child(fondo, 0)
	Estilo.fondo(fondo, oscuro, Estilo.TAPA_PAUSA)
	# La fecha y la hora, chicas, abajo a la derecha. Ningún día cruza la medianoche: la fecha la da el
	# director.
	var fecha := "14/11/06"
	if j and j.get("desvio") and j.desvio.activo:
		fecha = j.desvio.fecha()
	var sello: Label = rotulo(fondo, fecha + "   " + reloj.text, Vector2(656, 596), Vector2(400, 24), 12)
	sello.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	sello.add_theme_color_override("font_color", Estilo.TENUE)
	sello.add_theme_constant_override("outline_size", 0)
	return fondo


## Los sonidos de la pausa y de Ajustes: un toque al moverse, otro al elegir. En las pruebas, nada.
func sonar_menu(id: String):
	if not j or j.prueba or not j.sonido or not is_visible_in_tree() and not j.ajustes.visible:
		return
	if not voz_menu:
		voz_menu = AudioStreamPlayer.new()
		voz_menu.bus = "Efectos"
		voz_menu.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(voz_menu)
	var clip: AudioStreamWAV = j.sonido._clip(id)
	if not clip:
		return
	voz_menu.stream = clip
	voz_menu.volume_db = j.sonido.GAIN.get(id, -18.0)
	voz_menu.play()


func fondo_de_pausa(oscuro := false):
	if is_instance_valid(fondo_pausa):
		fondo_pausa.free()
	fondo_pausa = camara(menu, oscuro or j.ui.sobre_negro())


func al_pausar():
	# Ajustes sólo oculta el menú. Mantener la toma y los avisos suspendidos hasta reanudar.
	capa_juego.visible = not j.pausa
	if not j.pausa:
		cerrar_creditos()
		if is_instance_valid(fondo_pausa):
			fondo_pausa.free()
	elif menu.is_visible_in_tree() and not is_instance_valid(fondo_pausa):
		subtitulo_pausa.text = Copy.t("pausa.turno_hora", {"hora": reloj.text})
		boton_caja.text = Copy.t("pausa.volver_caja")
		if j.get("desvio") and j.desvio.activo:
			if j.desvio.paso == "regresar":
				boton_caja.text = Copy.t("pausa.volver_cabina")
			elif j.desvio.paso in ["cargando", "lavar"]:
				# Conservar la pasada o el importe exactos si se sale desde la pausa.
				j.desvio.guardar()
			subtitulo_pausa.text = Copy.t("pausa.titulo_desvio", {"hora": reloj.text})
		fondo_de_pausa()


# El tamaño base queda guardado para poder cambiar la escala desde Ajustes.
func medida(c: Control, px: int, minimo := 8):
	c.set_meta(&"px", px)
	c.set_meta(&"minimo", minimo)
	c.add_theme_font_size_override("font_size", maxi(minimo, roundi(px * escala)))


func a_maquina(l: Control) -> Control:
	l.add_theme_font_override("font", maquina)
	return l


func reescalar(raiz: Node, nueva: float):
	escala = nueva
	if raiz.has_meta(&"px") and raiz is Control:
		medida(raiz, raiz.get_meta(&"px"), raiz.get_meta(&"minimo", 8))
	for n in raiz.get_children():
		reescalar(n, nueva)


func montar(juego):
	j = juego
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	# Los símbolos del celular y las flechas salen de una letra del sistema.
	mono.font_names = PackedStringArray(["Menlo", "Consolas", "DejaVu Sans Mono", "monospace"])
	for f in [letra, maquina]:
		if f.fallbacks.is_empty():
			f.fallbacks = [mono]
	capa_juego = Control.new()
	capa_juego.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(capa_juego)
	capa_juego.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	reloj = a_maquina(rotulo(capa_juego, "03:17", Vector2(36, 20), Vector2(148, 35), 14))
	atajo = rotulo(capa_juego, "", Vector2(676, 20), Vector2(442, 35), MINIMO)
	objetivo = rotulo(capa_juego, "", Vector2(676, 20), Vector2(442, 35), 17)
	objetivo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	objetivo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	medida(objetivo, 17, MINIMO)
	objetivo.hide()
	for rot in [atajo, reloj, objetivo]:
		rot.add_theme_color_override("font_outline_color", Color("#090f12dc"))
		rot.add_theme_constant_override("outline_size", 3)
	atajo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	medida(atajo, MINIMO, MINIMO)
	refrescar_atajo()
	sonidos = rotulo(capa_juego, "", Vector2(36, 58), Vector2(460, 80), 14)
	medida(sonidos, 14, MINIMO)
	sonidos.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	sonidos.add_theme_constant_override("outline_size", 5)
	sonidos.modulate = Color("#e6dcc4")
	centro = rect(capa_juego, Vector2(573, 321), Vector2(6, 6), Color("#1b1610aa"))
	cruz = rect(centro, Vector2.ONE, Vector2(4, 4), crema)
	fondo_aviso = rect(capa_juego, Vector2.ZERO, Vector2.ZERO, Color(0, 0, 0, 0))
	prompt = rotulo(capa_juego, "", Vector2(90, 366), Vector2(972, 32), 14, true)
	medida(prompt, 14, MINIMO)
	prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto = rotulo(capa_juego, "", Vector2(126, AVISO), Vector2(900, 70), 15, true)
	medida(texto, 15, MINIMO)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Sobre la escena 3D el borde negro tiene que sostener la letra chica.
	for l in [prompt, texto]:
		l.add_theme_constant_override("outline_size", 5)
	for n in juego.find_children("*", "AudioStreamPlayer3D", true, false):
		_fuente(n)
	for n in juego.find_children("*", "AudioStreamPlayer", true, false):
		_fuente(n)
	get_tree().node_added.connect(_fuente)
	panel = rect(capa_juego, Vector2.ZERO, Vector2(1152, 648), Color("#06080bd8"))
	hoja = Control.new()
	hoja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(hoja)
	hoja.draw.connect(_dibujar_hoja)
	titulo = a_maquina(rotulo(panel, "", Vector2(84, 60), Vector2(984, 46), 22, true))
	titulo.modulate = naranja
	parrafo = a_maquina(rotulo(panel, "", Vector2(196, 125), Vector2(760, 390), 16))
	parrafo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	video = TextureRect.new()
	video.position = Vector2(296, 115)
	video.size = Vector2(560, 420)
	video.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.add_child(video)
	nota_cinta = rotulo(panel, "", Vector2(56, 535), Vector2(1040, 29), 16, true)
	medida(nota_cinta, 16, MINIMO)
	volver = rotulo(panel, Copy.t("ayuda.volver"), Vector2(0, 560), Vector2(1152, 32), 14, true)
	lector = preload("res://lectura.gd").new()
	panel.add_child(lector)
	lector.montar(self)
	cerrar()
	menu = rect(self, Vector2.ZERO, Vector2(1152, 648), Color.TRANSPARENT)
	menu.mouse_filter = Control.MOUSE_FILTER_STOP
	menu.hide()
	menu.visibility_changed.connect(al_pausar)
	encabezado(menu, Copy.t("pausa.titulo"), 236, 34).name = "TituloPausa"
	subtitulo_pausa = rotulo(menu, "", Vector2(98, 284), Vector2(600, 20), 13)
	subtitulo_pausa.name = "SubtituloPausa"
	subtitulo_pausa.add_theme_color_override("font_color", Estilo.TENUE)
	subtitulo_pausa.add_theme_constant_override("outline_size", 0)
	seguir = boton(menu, Copy.t("pausa.volver_turno"), 334, func(): juego.poner_pausa(false))
	boton_ajustes = boton(menu, Copy.t("pausa.ajustes"), 368, juego.ajustes.abrir)
	boton_ayuda = boton(menu, Copy.t("pausa.ayuda"), 402, abrir_ayuda)
	boton(menu, Copy.t("pausa.volver_titulo"), 436, func(): confirmar(func(): juego.salir(true)))
	boton_opciones = boton(menu, Copy.t("pausa.opciones"), 470, abrir_opciones)
	linea_ayuda = pie_de_ayuda(menu)
	linea_ayuda.name = "LineaAyuda"

	opciones = Control.new()
	menu.add_child(opciones)
	opciones.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	opciones.hide()
	encabezado(opciones, Copy.t("pausa.opciones"), 236, 34)
	boton_caja = boton(
		opciones,
		Copy.t("pausa.volver_caja"),
		334,
		func():
			if boton_caja.disabled:
				return
			juego.cerrar()
			juego.dejar_asiento()
			juego.nico.inicio()
			if juego.desvio.activo:
				if juego.desvio.paso == "regresar":
					rescatar_en_cabina()
				else:
					juego.paseo.bici.position = juego.paseo.bici.ORIGEN
					juego.paseo.bici.rotation = Vector3(0, -PI / 2 + .49, 0)
			juego.poner_pausa(false)
	)
	boton_creditos = boton(opciones, Copy.t("creditos.pausa"), 368, abrir_creditos)
	boton(opciones, Copy.t("pausa.salir"), 402, func(): confirmar(juego.salir))
	if OS.is_debug_build():
		boton(
			opciones,
			Copy.t("pausa.f1_panel_desarrollo"),
			436,
			func():
				if juego.dev:
					juego.dev.abrir()
		)
	boton(opciones, Copy.t("creditos.volver_pausa"), 470 if OS.is_debug_build() else 436, cerrar_creditos)

	controles_pausa = rotulo(menu, "", Vector2(98, 120), Vector2(470, 400), 15)
	controles_atajos = rotulo(menu, "", Vector2(596, 120), Vector2(480, 400), 15)
	for l in [controles_pausa, controles_atajos]:
		l.hide()
		l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_constant_override("outline_size", 0)
		l.add_theme_constant_override("line_spacing", 4)
		l.add_theme_color_override("font_color", Color(Estilo.HUESO, .88))
	actualizar_controles(juego.nico.movimiento)

	# En la portada el HUD está oculto, así que la confirmación va en la raíz.
	confirma = rect(juego, Vector2.ZERO, Vector2(1152, 648), Color.TRANSPARENT)
	confirma.mouse_filter = Control.MOUSE_FILTER_STOP
	confirma.z_index = 20
	confirma.visible = false
	encabezado(confirma, Copy.t("pausa.seguro"), 270, 30)
	confirma_no = boton(confirma, Copy.t("pausa.no"), 334, func(): responder_confirma(false))
	confirma_si = boton(confirma, Copy.t("pausa.si"), 368, func(): responder_confirma(true))


## La línea de ayuda de fuera de la ficción (ayuda.linea): chica y apagada, abajo a la izquierda. Va en la
## pausa y en los créditos.
func pie_de_ayuda(padre: Control, x := 98.0, y := 556.0, ancho := 520.0) -> Label:
	var l: Label = rotulo(padre, Copy.t("ayuda.linea"), Vector2(x, y), Vector2(ancho, 44), 12)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	l.add_theme_color_override("font_color", Estilo.TENUE)
	l.add_theme_constant_override("outline_size", 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func subpagina(nombre: String, origen: Button):
	cerrar_creditos()
	volver_a = origen
	for n in menu.get_children():
		if n is CanvasItem and n != fondo_pausa:
			n.set_meta(&"antes_creditos", n.visible)
			n.hide()
	creditos_pausa = Control.new()
	creditos_pausa.name = nombre
	creditos_pausa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(creditos_pausa)
	creditos_pausa.set_anchors_and_offsets_preset(PRESET_FULL_RECT)


## Al volver de la cantera, aparecer directamente en la caja saltearía el trayecto por El Tala.
func rescatar_en_cabina():
	j.nico.position = Vector3(111, 0, 33)
	j.paseo.bici.position = Vector3(109, 0, 33)
	j.paseo.bici.rotation = Vector3(0, PI / 2, 0)


func abrir_opciones():
	subpagina("OpcionesPausa", boton_opciones)
	opciones.show()
	(boton_creditos if boton_caja.disabled else boton_caja).grab_focus()


func abrir_ayuda():
	subpagina("AyudaPausa", boton_ayuda)
	fondo_de_pausa(true)
	encabezado(creditos_pausa, Copy.t("pausa.ayuda"), 60, 30)
	controles_pausa.show()
	controles_atajos.show()
	boton(creditos_pausa, Copy.t("creditos.volver_pausa"), 535, cerrar_creditos).grab_focus()


func abrir_creditos():
	subpagina("CreditosPausa", boton_opciones)
	fondo_de_pausa(true)
	Marca.creditos(self, creditos_pausa, true)
	pie_de_ayuda(creditos_pausa, 604.0, 536.0, 452.0)
	boton(creditos_pausa, Copy.t("creditos.volver_pausa"), 535, cerrar_creditos).grab_focus()


func cerrar_creditos():
	if not is_instance_valid(creditos_pausa):
		return
	menu.remove_child(creditos_pausa)
	creditos_pausa.queue_free()
	creditos_pausa = null
	for n in menu.get_children():
		if n.has_meta(&"antes_creditos"):
			n.visible = n.get_meta(&"antes_creditos")
			n.remove_meta(&"antes_creditos")
	if menu.is_visible_in_tree():
		fondo_de_pausa()
		volver_a.grab_focus()


func actualizar_controles(movimiento: String):
	if controles_pausa:
		controles_pausa.text = (
			Copy.t(
				"pausa.controles.caminar",
				{"movimiento": movimiento, "agacharse": j.nico.nombre(j.nico.tecla_agacharse())}
			)
			+ "\n\n"
			+ Copy.t("pausa.controles.mano")
		)
		controles_atajos.text = Copy.t("pausa.controles.herramientas") + "\n\n" + Copy.t("pausa.controles.atajos")
	if volver:
		volver.text = Copy.t("ayuda.volver")
	refrescar_atajo()


## Cuántas veces se usó una acción (persistente en ajustes.cfg). La ayuda que nombra una tecla se calla
## cuando quien juega ya la conoce.
func conoce(accion: String, veces := APRENDIDO) -> bool:
	return j != null and (not j.ajustes.valores.guias or j.ajustes.uso.get(accion, 0) >= veces)


func usado(accion: String):
	if j:
		j.ajustes.contar(accion)
	if accion in ["celular", "ronda"]:
		refrescar_atajo()


## El atajo de arriba a la derecha: tenue, y cada tecla se va después de usarla una vez.
func atajos(historia: bool):
	atajo_historia = historia
	refrescar_atajo()


func refrescar_atajo():
	if not atajo:
		return
	var partes: Array[String] = []
	# El celular arranca apagado en la mochila: su tecla se enseña cuando se prende o el guion lo trae.
	if atajo_historia and not conoce("celular", 1) and j and j.celular and j.celular.a_la_vista():
		partes.append(Copy.t("ayuda.atajo.celular"))
	if not conoce("ronda", 1):
		partes.append(Copy.t("ayuda.atajo.pendientes") if atajo_historia else Copy.t("ayuda.atajo.ronda"))
	atajo.text = "    ".join(partes)
	atajo.modulate.a = .62


func confirmar(fn: Callable):
	al_confirmar = fn
	foco_previo = get_viewport().gui_get_focus_owner()
	confirma.get_parent().move_child(confirma, -1)
	fondo_confirma = camara(confirma, true)
	if j.pausa:
		menu.modulate.a = 0.0
	else:
		j.ui.hide()
	confirma.visible = true
	confirma_no.grab_focus()
	confirma_desde = Time.get_ticks_msec()


func responder_confirma(si: bool):
	if si and Time.get_ticks_msec() - confirma_desde < 400:
		return
	confirma.visible = false
	fondo_confirma.free()
	if j.pausa:
		menu.modulate.a = 1.0
	else:
		j.ui.show()
	if si:
		al_confirmar.call()
	elif is_instance_valid(foco_previo) and foco_previo.is_visible_in_tree():
		foco_previo.grab_focus()


func tecla_confirma(k: int):
	if k == KEY_ESCAPE:
		responder_confirma(false)
	elif k in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_TAB]:
		(confirma_no if confirma_si.has_focus() else confirma_si).grab_focus()
	elif k in [KEY_E, KEY_ENTER, KEY_SPACE, KEY_KP_ENTER]:
		responder_confirma(confirma_si.has_focus())


## Caminar y usar en la pausa, como en la portada y en «¿Seguro?». turno.gd ya tradujo las teclas de
## quien juega (nico.traducir): avanzar y retroceder llegan como flechas y usar como E. Enter y Espacio
## los maneja la GUI.
func tecla_menu(k: int) -> bool:
	var enfocado := get_viewport().gui_get_focus_owner()
	if not enfocado or not menu.is_ancestor_of(enfocado):
		enfocado = null
	if k in [KEY_UP, KEY_DOWN]:
		if not enfocado:
			seguir.grab_focus()
			return true
		# El orden de foco recorre todo el árbol: se saltea lo que no es del menú.
		var otro: Control = enfocado
		for i in 64:
			otro = otro.find_prev_valid_focus() if k == KEY_UP else otro.find_next_valid_focus()
			if not otro or otro == enfocado or menu.is_ancestor_of(otro):
				break
		if otro and otro != enfocado and menu.is_ancestor_of(otro):
			otro.grab_focus()
		return true
	if k == KEY_E and enfocado is Button and not enfocado.disabled:
		enfocado.pressed.emit()
		return true
	return false


## Lo último que puso ayuda().
var _ayuda_hecha := false
var _ayuda_txt := ""
var _ayuda_mano := false
var _ayuda_px := 0
var _ayuda_fuente: Font


func foco(a):
	var r = a.get_meta("prompt") if is_instance_valid(a) and a.has_meta("prompt") else null
	ayuda(tecla("usar") + str(r) if r != null and str(r) != "" else "", false)


## «[E]  » con la tecla que eligió quien juega para la acción.
func tecla(accion: String) -> String:
	return "[%s]  " % (j.nico.rotulo(accion) if j else Copy.TECLAS["tecla_" + accion])


## La ayuda de pantalla. Con algo en la mano baja; si no entra en un renglón crece hacia arriba y nunca
## llega al aviso.
func ayuda(txt: String, con_mano: bool):
	# El reloj la llama en cada paso de física con lo mismo casi siempre: medir el texto y volver a
	# acomodar el rótulo sólo cuando cambia algo (el texto, la mano, la letra elegida en Ajustes).
	var fuente: Font = prompt.get_theme_font("font")
	var px := prompt.get_theme_font_size("font_size")
	if _ayuda_hecha and txt == _ayuda_txt and con_mano == _ayuda_mano and px == _ayuda_px and fuente == _ayuda_fuente:
		return
	_ayuda_hecha = true
	_ayuda_txt = txt
	_ayuda_mano = con_mano
	_ayuda_px = px
	_ayuda_fuente = fuente
	prompt.text = txt
	var alto := alto_ayuda()
	prompt.size = Vector2(972, alto)
	prompt.position.y = roundf((AYUDA_MANO_Y if con_mano else AYUDA_Y) - alto * .5)
	cruz.color = naranja if txt != "" else crema


## Alto del texto de la ayuda en su ancho y tamaño actuales.
func alto_ayuda() -> float:
	var fuente: Font = prompt.get_theme_font("font")
	var px := prompt.get_theme_font_size("font_size")
	if prompt.text == "":
		return fuente.get_height(px)
	var medida_texto := fuente.get_multiline_string_size(
		prompt.text,
		HORIZONTAL_ALIGNMENT_CENTER,
		prompt.size.x,
		px,
		-1,
		TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND
	)
	return maxf(medida_texto.y, fuente.get_height(px))


## Lo que tarda en leerse un aviso: un poco más de un segundo más el texto a quince letras por segundo.
static func lectura(txt: String) -> float:
	return clampf(1.2 + txt.length() / 15.0, 2.2, 8.0)


## Un aviso abajo. No pisa al que se está leyendo: si el nuevo es menos importante espera su turno, y si
## pasa adelante, el cortado vuelve después. Dura según su largo (nunca menos que `segundos`).
## Prioridad: 0 espera siempre, 1 lo normal, 2 urgente (el cortado no vuelve). Vacío, borra todo.
## Los pensamientos encadenados llevan el mismo grupo. Al avanzar en la escena,
## una pista anterior ya no tiene sentido aunque no se haya terminado de leer.
func aviso(txt: String, segundos: float = 3.0, prioridad := 1, grupo := ""):
	# Un aviso vacío borra lo que hay y lo que esperaba.
	if txt == "":
		cola.clear()
		_mostrar({"texto": "", "dura": 0.0, "prioridad": 1})
		return
	var nuevo := {"texto": txt, "dura": maxf(segundos, lectura(txt)), "prioridad": prioridad, "desde": _ahora()}
	if grupo != "":
		nuevo["grupo"] = grupo
		for i in range(cola.size() - 1, -1, -1):
			if cola[i].get("grupo", "") == grupo:
				cola.remove_at(i)
	var leyendo := tiempo > .25 and _puesto != "" and texto.text == _puesto
	if leyendo and txt == _puesto:
		tiempo = maxf(tiempo, nuevo.dura)
		return
	if leyendo and prioridad < actual.get("prioridad", 1):
		_encolar(nuevo)
		return
	var reemplaza: bool = grupo != "" and actual.get("grupo", "") == grupo
	if leyendo and not reemplaza and prioridad < 2 and actual.get("prioridad", 1) >= 1:
		var dura: float = actual.get("dura", 3.0)
		if dura - tiempo < dura * .6 and not actual.get("reanudado", false):
			var resto := actual.duplicate()
			resto.reanudado = true
			resto.dura = maxf(1.8, tiempo)
			resto.desde = _ahora()
			_encolar(resto, true)
	_mostrar(nuevo)


func _encolar(item: Dictionary, adelante := false):
	for otro in cola:
		if otro.texto == item.texto:
			return
	if adelante:
		cola.push_front(item)
	else:
		cola.append(item)
	while cola.size() > 3:
		cola.pop_back()


func _mostrar(item: Dictionary):
	actual = item
	tiempo = item.dura
	_previo = tiempo
	texto.text = item.texto
	_puesto = texto.text
	texto.modulate.a = 1.0
	_hueco = 0.0


func _ahora() -> float:
	return Time.get_ticks_msec() / 1000.0


## ¿Se puede decir algo ya? Sin aviso en pantalla ni otros esperando.
func libre() -> bool:
	return tiempo <= .25 and cola.is_empty()


## El teléfono, el cobro y el cierre pueden cambiar la indicación sin cambiar de paso.
## Los subtítulos y su cola son independientes de este renglón.
func actualizar_objetivo(dt := 0.0):
	var libre: bool = reloj.visible and not j.pausa and not panel.visible and j.ui.modo == "" and j.lectura == ""
	var mostrar: bool = libre and j.desvio != null and j.desvio.activo
	var en_orilla: bool = mostrar and j.tajamar.decide_celular()
	atajo.self_modulate.a = 1.0 if libre and not en_orilla else 0.0
	if mostrar and objetivo.visible and dt > 0.0:
		_consulta_objetivo -= dt
		if _consulta_objetivo > 0.0:
			return
	var siguiente: String = j.desvio.indicador() if mostrar else ""
	_consulta_objetivo = .12
	if objetivo.text == siguiente:
		return
	objetivo.text = siguiente
	objetivo.visible = siguiente != ""
	atajo.position.y = 48 if objetivo.visible else 20


func _process(dt):
	actualizar_objetivo(dt)
	if not j.pausa and not panel.visible:
		# Alguien escribió el aviso a mano o lo cortó (una etapa nueva): lo que esperaba ya no corresponde.
		if texto.text != _puesto or tiempo < _previo - dt - .05:
			cola.clear()
			_puesto = texto.text
			actual = {"texto": texto.text, "dura": tiempo, "prioridad": 1}
		tiempo = maxf(0, tiempo - dt)
		_previo = tiempo
		if tiempo <= 0.0 and not cola.is_empty():
			_hueco += dt
			if _hueco > .3:
				var item: Dictionary = cola.pop_front()
				if _ahora() - item.desde < 12.0:
					_mostrar(item)
		texto.modulate.a = minf(1.0, tiempo * 4)
	texto.self_modulate.a = 1.0 if subtitulos else 0.0
	_pintar_fondo()
	_escuchar(dt)


## El fondo del aviso: una franja a la medida del texto, con la opacidad de Ajustes.
func _pintar_fondo():
	var ver := opacidad > 0.0 and subtitulos and texto.visible and texto.text != "" and texto.modulate.a > .01
	fondo_aviso.visible = ver
	if not ver:
		return
	var fuente: Font = texto.get_theme_font("font")
	var px := texto.get_theme_font_size("font_size")
	var caja := fuente.get_multiline_string_size(
		texto.text,
		HORIZONTAL_ALIGNMENT_CENTER,
		texto.size.x,
		px,
		-1,
		TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND
	)
	var tam := Vector2(minf(caja.x, texto.size.x) + 28, caja.y + 10)
	fondo_aviso.size = tam
	fondo_aviso.position = texto.position + texto.size * .5 - tam * .5
	fondo_aviso.color = Color(0, 0, 0, opacidad * .85 * texto.modulate.a)


# --- Rótulos de sonido -----------------------------------------------------


## Lo que suena con peso en la historia, escrito entre corchetes. El director puede pedir uno a mano.
func rotular(clave: String, desde := Vector3.INF):
	if not rotulos_sonido or not visible or (j and (j.pausa or j.ui.modo == "inicio")):
		return
	if _dichos.get(clave, -100.0) > _ahora() - 6.0:
		return
	_dichos[clave] = _ahora()
	var lado := ""
	if desde != Vector3.INF and j:
		var cam: Camera3D = j.nico.cam
		var hacia := cam.global_transform.affine_inverse() * desde
		if hacia.z > 0 and absf(hacia.x) < hacia.z:
			lado = "  ↓"
		elif hacia.x < -.5:
			lado = "  ←"
		elif hacia.x > .5:
			lado = "  →"
	_rotulos.append([texto_sonido(clave) + lado, 4.0])
	while _rotulos.size() > 3:
		_rotulos.pop_front()
	_pintar_rotulos()


var _textos_sonido := {}


func texto_sonido(clave: String) -> String:
	if _textos_sonido.is_empty():
		_textos_sonido = {
			"trueno_cerca": Copy.t("ayuda.sonido.trueno_cerca"),
			"trueno_lejos": Copy.t("ayuda.sonido.trueno_lejos"),
			"chapa": Copy.t("ayuda.sonido.chapa"),
			"ladrido": Copy.t("ayuda.sonido.ladrido"),
			"perro_lejos": Copy.t("ayuda.sonido.perro_lejos"),
			"grunido": Copy.t("ayuda.sonido.grunido"),
			"gemido": Copy.t("ayuda.sonido.gemido"),
			"f100": Copy.t("ayuda.sonido.f100"),
			"radio_voz": Copy.t("ayuda.sonido.radio_voz"),
			"radio_corta": Copy.t("ayuda.sonido.radio_corta"),
			"agua": Copy.t("ayuda.sonido.agua"),
			"campanita": Copy.t("llamada_extrana.campanita"),
			"timbre_uno": Copy.t("ayuda.sonido.timbre_uno"),
			"ripio": Copy.t("ayuda.sonido.ripio"),
			"bisagra": Copy.t("ayuda.sonido.bisagra"),
			"pasos": Copy.t("ayuda.sonido.pasos"),
			"nudillos": Copy.t("ayuda.sonido.nudillos"),
			"aplausos": Copy.t("ayuda.sonido.aplausos"),
			"chiflado": Copy.t("ayuda.sonido.chiflado"),
			"golpes": Copy.t("ayuda.sonido.golpes"),
			"golpe": Copy.t("ayuda.sonido.golpe"),
			"puerta": Copy.t("ayuda.sonido.puerta"),
			"portazo": Copy.t("ayuda.sonido.portazo"),
			"vidrio": Copy.t("ayuda.sonido.vidrio"),
			"motor": Copy.t("ayuda.sonido.motor"),
			"bocina": Copy.t("ayuda.sonido.bocina"),
			"alarma": Copy.t("ayuda.sonido.alarma"),
			"telefono": Copy.t("ayuda.sonido.telefono"),
			"sms": Copy.t("ayuda.sonido.sms"),
			"celular": Copy.t("ayuda.sonido.celular"),
			"persiana": Copy.t("ayuda.sonido.persiana"),
			"gato": Copy.t("ayuda.sonido.gato"),
			"campana": Copy.t("ayuda.sonido.campana"),
			"silbido_lejos": Copy.t("ayuda.sonido.silbido_lejos"),
			"cimarrones": Copy.t("ayuda.sonido.cimarrones"),
			"pasos_lejos": Copy.t("ayuda.sonido.pasos_lejos"),
			"pasos_pasto": Copy.t("ayuda.sonido.pasos_pasto"),
			"jadeo": Copy.t("ayuda.sonido.jadeo"),
			"zorro": Copy.t("ayuda.sonido.zorro"),
			"lechuza": Copy.t("ayuda.sonido.lechuza"),
			"rama": Copy.t("ayuda.sonido.rama"),
			"respiracion": Copy.t("ayuda.sonido.respiracion"),
			"murmullo": Copy.t("ayuda.sonido.murmullo"),
			"relincho": Copy.t("ayuda.sonido.relincho"),
			"aleteo": Copy.t("ayuda.sonido.aleteo"),
			"cascos": Copy.t("ayuda.sonido.cascos"),
			"silencio": Copy.t("ayuda.sonido.silencio"),
			"pisada": Copy.t("ayuda.sonido.pisada"),
		}
	return _textos_sonido.get(clave, "")


## Lo que la ayuda dice de una acción que es siempre igual (se calla cuando ya se aprendió).
func ayuda_general(accion: String) -> String:
	match accion:
		"dejar":
			return Copy.t("ayuda.dejar")
		"inspeccionar":
			return Copy.t("ayuda.inspeccionar")
		"tirar":
			return Copy.t("ayuda.tirar")
		"girar":
			return Copy.t("ayuda.girar")
		"acercar":
			return Copy.t("ayuda.acercar")
		"enderezar":
			return Copy.t("ayuda.enderezar")
	return ""


func _pintar_rotulos():
	var lineas: Array[String] = []
	for r in _rotulos:
		lineas.append(r[0])
	sonidos.text = "\n".join(lineas)


## Anota las fuentes de sonido que se van creando (también las que cuelgan de otros nodos).
func _fuente(n: Node):
	if n is AudioStreamPlayer3D or n is AudioStreamPlayer:
		_fuentes[n] = [false, null, 0.0]
		# Las voces del perro se liberan al terminar: no quedan anotadas.
		n.tree_exiting.connect(_olvidar.bind(n), CONNECT_ONE_SHOT)


func _olvidar(n: Node):
	_fuentes.erase(n)


func _escuchar(dt: float):
	if not _rotulos.is_empty():
		for r in _rotulos:
			r[1] -= dt
		var antes := _rotulos.size()
		_rotulos = _rotulos.filter(func(r): return r[1] > 0.0)
		if _rotulos.size() != antes:
			_pintar_rotulos()
		sonidos.modulate.a = minf(1.0, _rotulos[-1][1] * 2.0) if not _rotulos.is_empty() else 0.0
	sonidos.visible = rotulos_sonido and not menu.visible and not panel.visible
	if not rotulos_sonido or not j or j.pausa or not j.sonido:
		return
	if _ids.is_empty() or _ids.size() < j.sonido._samples.size():
		for clave in j.sonido._samples:
			_ids[j.sonido._samples[clave]] = clave.trim_suffix("_loop")
	var oido: Vector3 = j.nico.cam.global_position
	for f in _fuentes.keys():
		if not is_instance_valid(f):
			_fuentes.erase(f)
			continue
		var antes: Array = _fuentes[f]
		var suena: bool = f.playing and f.stream != null
		var pos: float = f.get_playback_position() if suena else 0.0
		# Un bucle que da la vuelta no vuelve a empezar.
		var vuelta: bool = f.stream is AudioStreamWAV and f.stream.loop_mode != AudioStreamWAV.LOOP_DISABLED
		var empieza: bool = suena and (not antes[0] or antes[1] != f.stream or (not vuelta and pos + .05 < antes[2]))
		_fuentes[f] = [suena, f.stream, pos]
		if not empieza:
			continue
		var id: String = _ids.get(f.stream, "")
		var clave := _clave_sonido(id)
		if clave == "":
			continue
		var donde := Vector3.INF
		if f is AudioStreamPlayer3D:
			donde = f.global_position
			if f.volume_db < -50.0 or oido.distance_to(donde) > maxf(8.0, f.max_distance * .7):
				continue
		rotular(clave, donde)
	# La radio que se corta sola (no la apagó Nico mirándola).
	var radio = j.sonido.radio
	if radio:
		var mirando: bool = is_instance_valid(j.blanco) and str(j.blanco.get_meta("id", "")).begins_with("radio")
		if _radio and not radio.encendida and not mirando:
			rotular("radio_corta", radio.global_position)
		_radio = radio.encendida


static func _clave_sonido(id: String) -> String:
	for r in ROTULOS:
		if id.begins_with(r[0]):
			return r[1]
	return ""


# El papel sólo aparece al abrir la libreta de Nico. El video y los demás
# documentos comparten el panel y recuperan sus colores al cambiar de vista.
func _dibujar_hoja():
	var ancho := 980. if escala > 1.2 else 860.
	var x := (1152. - ancho) * .5
	hoja.draw_rect(Rect2(x + 7, 48, ancho, 504), Color("#110f0abc"))
	hoja.draw_rect(Rect2(x, 42, ancho, 504), Color("#e8dfbf"))
	hoja.draw_rect(Rect2(x, 42, 14, 504), Color("#6a5141"))
	for y in range(62, 540, 28):
		hoja.draw_circle(Vector2(x + 25, y), 4., Color("#655645"))
		hoja.draw_line(Vector2(x - 4, y), Vector2(x + 25, y), Color("#918d7c"), 3.)
	for y in range(112, 544, 25):
		hoja.draw_line(Vector2(x + 14, y), Vector2(x + ancho, y), Color("#55758538"))
	hoja.draw_line(Vector2(x + 41, 42), Vector2(x + 41, 546), Color("#a2524c88"), 1.5)


## Un papel en el panel. Con «nokio» (las opciones de lectura.abrir) es la hoja de lectura del celular: el
## hilo de Cami o el mensaje de voz, a pantalla completa y con la letra de Ajustes.
func leer(t: String, txt: String, imagen = null, nokio: Dictionary = {}):
	if not nokio.is_empty():
		hoja.visible = false
		titulo.text = ""
		parrafo.text = ""
		video.visible = false
		nota_cinta.text = ""
		panel.visible = true
		centro.visible = false
		texto.visible = false
		prompt.visible = false
		lector.abrir(t, txt, nokio)
		return
	if lector.abierta:
		lector.cerrar()
	hoja.visible = j.desvio.activo and j.lectura in ["ronda", "diario"]
	if hoja.visible:
		hoja.queue_redraw()
	titulo.modulate = Color("#833c27") if hoja.visible else naranja
	parrafo.modulate = Color("#193558") if hoja.visible else Color.WHITE
	parrafo.vertical_alignment = VERTICAL_ALIGNMENT_TOP if hoja.visible else VERTICAL_ALIGNMENT_CENTER
	for l in [titulo, parrafo]:
		l.add_theme_constant_override("outline_size", 0 if hoja.visible else 3)
	volver.text = Copy.t("ayuda.volver")
	titulo.text = t
	parrafo.text = txt
	_acomodar_papel()
	panel.visible = true
	centro.visible = false
	texto.visible = false
	prompt.visible = false
	video.visible = imagen != null
	video.texture = imagen
	nota_cinta.text = ""


## Los papeles siguen el tamaño de letra; con «Muy grande» la hoja se agranda y, si aun así no entra,
## la letra baja hasta caber.
func _acomodar_papel():
	var grande := escala > 1.2
	parrafo.position = Vector2(136, 118) if grande else Vector2(196, 125)
	parrafo.size = Vector2(880, 430) if grande else Vector2(760, 390)
	# Label suma separación entre renglones y puede agrandarse solo. Medir
	# su altura real contra la hoja, incluso al volver de una página larga.
	if hoja.visible:
		var letra_px := roundi(18 * escala)
		while letra_px >= 13:
			parrafo.add_theme_font_size_override("font_size", letra_px)
			if parrafo.get_minimum_size().y <= 532. - parrafo.position.y:
				break
			letra_px -= 1
		return
	var base := roundi(16 * escala)
	var fuente: Font = parrafo.get_theme_font("font")
	var px := base
	while px > 13:
		var caja := fuente.get_multiline_string_size(
			parrafo.text,
			HORIZONTAL_ALIGNMENT_LEFT,
			parrafo.size.x,
			px,
			-1,
			TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND
		)
		if caja.y <= parrafo.size.y:
			break
		px -= 1
	parrafo.add_theme_font_size_override("font_size", px)


func cerrar():
	if lector and lector.abierta:
		lector.cerrar()
	panel.visible = false
	centro.visible = true
	texto.visible = true
	prompt.visible = true
