extends Control
## El Nokio de prepago de Nico: el aparato. Cristal de dos tintas con reposo, mensajes, enviados, borradores,
## contactos, perdidas, linterna, tono y la viborita. Arranca apagado. Los mensajes salen de bandeja.gd (el
## modelo) y las llamadas de llamadas.gd (el motor): este archivo los monta, los deja en d.bandeja y
## d.llamadas, lleva el modo y atiende las teclas. No dibuja: el cuerpo y el teclado son de nokio_carcasa.gd,
## el cristal de nokio_lcd.gd y cada pantalla de nokio_pantallas.gd (docs/diseno/NOKIO-ASPECTO.md). El hilo de
## Cami y el mensaje de voz no se leen acá: van a la hoja de lectura (hud.leer).
## Para los días: prender(), agendar(), ensenar(), presentar(fila, modo), animar_borrador(), llamar(quien)
## y las señales «prendio» y «cerrado». «quieto» son los segundos que lleva abierto sin que nadie lo toque.
const Copy = preload("res://copy.gd")
const Bandeja = preload("res://bandeja.gd")
const Llamadas = preload("res://llamadas.gd")
const Datos = preload("res://bandeja_datos.gd")
const Tramos = preload("res://tramos.gd")
const Campo = preload("res://campo_sonoro.gd")
const Carcasa = preload("res://nokio_carcasa.gd")
const Pant = preload("res://nokio_pantallas.gd")
const Lcd = preload("res://nokio_lcd.gd")
const Fuente = preload("res://nokio_fuente.gd")
## La letra y las tintas de la hoja de lectura (lectura.gd) y de la ayuda de al lado del aparato. El cristal
## tiene su letra propia, de puntos (nokio_fuente.gd).
const LETRA = preload("res://fuentes/Cousine-Bold.ttf")
const TINTA := Color("182923")
const LCD := Color("bad093")
const APAGADO := Color("899b77")
const TONOS := ["nokio_tono", "nokio_tono2", "nokio_vibra"]
## El tablero de la viborita: el que entra en el cristal con celdas de cuatro puntos.
const COLUMNAS := Pant.VIBORA_COLUMNAS
const FILAS := Pant.VIBORA_FILAS
## Donde no hay señal: el fondo. Valen las zonas que publique fondo.gd (ZONAS); mientras no las tenga, las
## del croquis de docs/diseno/CINCO-DIAS-TECNICO.md §3.9.
const FONDO := [Rect2(-4, 10.1, 14, 12), Rect2(-36, 18, 38, 30), Rect2(-70, 36, 40, 26)]
## El sábado, desde las 21:25, el teléfono de Julián está prendido: si Nico lo llama, suena en el mundo.
const JULIAN_PRENDE := 21 * 60 + 25
## Dónde suena si todavía nadie puso a Julián en el mundo: la banquina de enfrente.
const JULIAN_ESPERA := Vector3(-9, 1.0, -26.78)
## La pantalla prendida alumbra apenas; la linterna, como siempre. [alcance, ángulo, energía, color]
const LUZ_PANTALLA := [3.4, 58.0, .42, Color("#d5e8b4")]
const LUZ_FOCO := [8.0, 22.0, 1.7, Color("#eef3ff")]
## Lo que queda del resplandor de la pantalla cuando la luz de fondo se apagó sola: nunca se pierde del todo.
const LUZ_PISO := .45
## El cursor del borrador: segundos entre letra y letra al escribir, quieto y al borrar.
const CURSOR := {"antes": .9, "escribe": .34, "quieto": 1.0, "borra": .15}
## Milisegundos en que «¿Borrar…?» no acepta: la tecla que eligió «Borrar todos» no confirma sola.
const CONFIRMA_MS := 500
## Segundos del arranque (la antena que busca red) y de «Llamando a…» antes de que conteste la operadora.
const ARRANQUE := 1.6
const MARCA := 1.5
## Cada cuánto el aparato mira lo que cambia sin que nadie lo toque: la hora del reposo, la señal, el cursor
## que parpadea y el tubo de una llamada. Fuera de eso el cristal sólo se pinta cuando pasa algo.
const LATIDO := .5
## Puntos del cristal de aire alrededor del cuerpo en la lámina: lo que ocupa su sombra.
const AIRE := 16.
## Cuánto baja la luz de fondo entre un dibujo del cuerpo y el siguiente mientras se apaga: cinco dibujos en
## todo el apagado, no uno por cuadro. El cristal no espera: su luz baja pareja, que es sólo un número.
const ESCALON := .2
## Lo que separa una ayuda de otra en `movi.ayuda`: al lado del aparato va una por renglón.
const SEPARA := "     "
## Las teclas del teclado que hunden un número del teléfono.
const NUMEROS := {
	KEY_0: "0",
	KEY_1: "1",
	KEY_2: "2",
	KEY_3: "3",
	KEY_4: "4",
	KEY_5: "5",
	KEY_6: "6",
	KEY_7: "7",
	KEY_8: "8",
	KEY_9: "9",
	KEY_KP_0: "0",
	KEY_KP_1: "1",
	KEY_KP_2: "2",
	KEY_KP_3: "3",
	KEY_KP_4: "4",
	KEY_KP_5: "5",
	KEY_KP_6: "6",
	KEY_KP_7: "7",
	KEY_KP_8: "8",
	KEY_KP_9: "9",
	KEY_ASTERISK: "*",
	KEY_KP_MULTIPLY: "*",
	KEY_NUMBERSIGN: "#",
}
## La viborita: flechas, o 2 4 6 8 como en el teléfono. [hacia dónde, la tecla del aparato que se hunde]. En
## el teclado numérico de la computadora el 8 está arriba: ahí manda el lugar y se hunde el 2.
const GIROS := {
	KEY_UP: [Vector2i.UP, "arriba"],
	KEY_2: [Vector2i.UP, "2"],
	KEY_KP_8: [Vector2i.UP, "2"],
	KEY_DOWN: [Vector2i.DOWN, "abajo"],
	KEY_8: [Vector2i.DOWN, "8"],
	KEY_KP_2: [Vector2i.DOWN, "8"],
	KEY_LEFT: [Vector2i.LEFT, "izquierda"],
	KEY_4: [Vector2i.LEFT, "4"],
	KEY_KP_4: [Vector2i.LEFT, "4"],
	KEY_RIGHT: [Vector2i.RIGHT, "derecha"],
	KEY_6: [Vector2i.RIGHT, "6"],
	KEY_KP_6: [Vector2i.RIGHT, "6"],
}
## Lo mismo para un clic sobre una tecla del aparato.
const RUMBOS := {
	"arriba": Vector2i.UP,
	"2": Vector2i.UP,
	"abajo": Vector2i.DOWN,
	"8": Vector2i.DOWN,
	"izquierda": Vector2i.LEFT,
	"4": Vector2i.LEFT,
	"derecha": Vector2i.RIGHT,
	"6": Vector2i.RIGHT,
}
signal prendio(por: String)
signal cerrado
var j
var d
var bandeja
var llamadas
## El cuerpo del teléfono (nokio_carcasa.gd); su cristal es nokio.lcd.
var nokio: Control
## El cuerpo no se dibuja en cada cuadro: son unas cuatrocientas llamadas de dibujo. Vive en una lámina
## aparte (un SubViewport que se actualiza una vez cada vez que el cuerpo pide dibujo: una tecla que se hunde
## o se suelta, la luz de fondo, la luz del lugar) y lo que se ve en pantalla es esa lámina: una llamada.
## Encima van, sueltos, el cristal (una llamada, y su luz es un número del sombreador) y el vidrio con sus
## rayas. `laminas` cuenta las veces que se reveló.
var lamina: SubViewport
var foto: TextureRect
var vidrio: Control
var laminas := 0
## Dónde queda la esquina del cuerpo en el lienzo de 1152 × 648.
var donde := Vector2.ZERO
## La ayuda de teclas, al costado del aparato.
var pie: Label
var modo := "reposo"
var seleccion := 0
## La fila de arriba de la lista: la corre sola la pantalla para que lo elegido quede a la vista.
var primera := 0
## La pantalla de un mensaje que se lee por partes, y cuántas tiene.
var pagina := 0
var paginas := 1
## El id del mensaje abierto.
var actual := ""
var aviso := ""
var volver_a := "reposo"
## Las filas del modo: [texto, id] y, en las respuestas, si está tachada.
var lineas := []
## La etiqueta de la tecla izquierda: lo que hace aceptar. Vacía, no hace nada.
var tecla := ""
## El rótulo de arriba de una lista que no sale del menú (el submenú de Cami).
var cabeza := ""
## El mensaje abierto, renglón por renglón y de corrido: [texto, "" | "numero"].
var cuerpo := []
## Lo que se escribe en el borrador mientras el cursor anda solo.
var borrador := ""
var luz: SpotLight3D
var abierto := false
var quieto := 0.0
var sin_senal: Array = FONDO
## Las mismas filas como las quiere el cristal: [texto, ícono, dato a la derecha].
var _filas := []
## El mensaje abierto con lo que el aparato le agrega (de quién es cada número), y esos renglones.
var _texto := ""
var _negativos := []
## Cómo se muestra el aviso: «icono» (un dibujo arriba), «de» y «fecha» (se lee como un mensaje), «marca» (a
## quién se está llamando) y «sigue» (la llamada no se corta sola).
var _como := {}
var _marcando := 0.
var _fila_antes = null
var _cortas := {}
var _pendiente := false
## Cuántas veces se pintó el cristal: lo leen las pruebas y medicion/medir_telefono.gd.
var pintadas := 0
var _latido := 0.
var _cuadro := 0
var _arranque := 0.
var _visto := []
var _luz_modo := ""
var _desde := 0
var _cursor := ""
var _cursor_t := 0.0
var _partida: Dictionary
# Viborita
var vibora: Array[Vector2i] = []
var rumbo := Vector2i.RIGHT
var _proximo := Vector2i.RIGHT
var comida := Vector2i.ZERO
var puntos := 0
var perdio := false
var _paso := 0.
var _azar := RandomNumberGenerator.new()


func montar(juego):
	j = juego
	d = j.desvio
	j.hud.panel.add_child(self)
	size = Vector2(1152, 648)
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()
	lamina = SubViewport.new()
	lamina.name = "lamina"
	lamina.transparent_bg = true
	lamina.disable_3d = true
	lamina.gui_disable_input = true
	lamina.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(lamina)
	nokio = Carcasa.new()
	nokio.name = "nokio"
	nokio.marca = Copy.t("movi.marca")
	nokio.paso_de_luz = ESCALON
	lamina.add_child(nokio)
	# El cuerpo y el cristal no corren solos: los mueve _process mientras el teléfono está en la mano y el
	# juego no está en pausa. Guardado, no cuestan nada.
	nokio.set_process(false)
	nokio.lcd.set_process(false)
	nokio.draw.connect(_revelar)
	foto = TextureRect.new()
	foto.name = "foto"
	foto.texture = lamina.get_texture()
	foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	foto.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	foto.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(foto)
	# El cristal y el vidrio salen del cuerpo y van sobre la lámina, en el mismo lugar.
	vidrio = nokio.get_node("vidrio")
	for nodo in [nokio.lcd, vidrio]:
		nokio.remove_child(nodo)
		add_child(nodo)
	# Si la ventana cambia de tamaño con el teléfono en la mano, la lámina se vuelve a medir.
	j.get_viewport().size_changed.connect(_al_cambiar_la_ventana)
	pie = Label.new()
	pie.name = "ayuda"
	pie.mouse_filter = MOUSE_FILTER_IGNORE
	pie.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	pie.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pie.add_theme_font_override("font", LETRA)
	pie.add_theme_color_override("font_color", Color("e3e5d9"))
	pie.add_theme_constant_override("line_spacing", 7)
	j.hud.medida(pie, 16, j.hud.MINIMO)
	add_child(pie)
	_acomodar()
	# Las etiquetas que no entran al lado de la otra tecla tienen su forma corta en el guion.
	_cortas = {
		Copy.t("movi.agenda"): Copy.t("movi.agenda_corta"),
		Copy.t("movi.responder"): Copy.t("movi.responder_corta"),
		Copy.t("movi.numeros"): Copy.t("movi.numeros_corta"),
		Copy.t("movi.llamar_casilla"): Copy.t("movi.llamar"),
		Copy.t("movi.numero_privado"): Copy.t("movi.numero_privado_corta"),
	}
	# Una sola luz chica, sin sombra, pegada a la cámara y en el árbol desde la carga: es la linterna del
	# Nokio y también el resplandor de la pantalla abierta a oscuras, que no se pierde nunca. Es el mismo
	# nodo en los dos usos: no suma una luz ni una combinación nueva a las que ya pedía la linterna.
	luz = SpotLight3D.new()
	luz.name = "linterna_nokio"
	luz.position = Vector3(.14, -.12, 0)
	luz.rotation.x = .05
	luz.spot_attenuation = 1.3
	luz.light_specular = .1
	luz.visible = false
	j.nico.cam.add_child(luz)
	_poner_luz("foco")
	bandeja = Bandeja.new()
	bandeja.montar(d, j)
	bandeja.llego.connect(_llego)
	d.bandeja = bandeja
	llamadas = Llamadas.new()
	llamadas.name = "llamadas"
	j.mundo.add_child(llamadas)
	llamadas.montar(j, d)
	llamadas.suena.connect(_suena)
	llamadas.perdida.connect(_perdida)
	d.llamadas = llamadas
	j.registrar(llamadas, 6)
	var del_fondo = j.fondo.get_script().get_script_constant_map().get("ZONAS") if j.get("fondo") else null
	if del_fondo is Array and not del_fondo.is_empty():
		sin_senal = del_fondo
	# «tn_nokio_frio» lo pone medicion/medir_telefono.gd para medir cuánto ahorra.
	if j.get("carga") and DisplayServer.get_name() != "headless" and not j.get_tree().has_meta(&"tn_nokio_frio"):
		_entibiar()


## El sombreador del cristal es de lienzo y g.precalentar sólo dibuja materiales del mundo: se compila acá.
## Durante la carga el cristal se dibuja un par de cuadros debajo de la pantalla de carga (que va en una capa
## más alta), con una pantalla puesta, y la lámina del cuerpo se revela una vez a su tamaño de verdad: quedan
## compilado el sombreador, armado el grano del plástico y dibujadas las leyendas de las teclas. Después el
## cristal vuelve a su lugar, oculto con el teléfono.
func _entibiar():
	var cristal: Control = nokio.lcd
	var lugar := cristal.get_index()
	remove_child(cristal)
	j.add_child(cristal)
	cristal.fijar_luz(1.)
	Pant.encendiendo(cristal, Copy.t("movi.marca"), 1.)
	_revelar()
	for n in 3:
		await RenderingServer.frame_post_draw
	cristal.fijar_luz(0.)
	j.remove_child(cristal)
	add_child(cristal)
	move_child(cristal, lugar)


## Algo del aparato pidió dibujo: la lámina se actualiza una vez, en el próximo cuadro.
func _revelar():
	laminas += 1
	lamina.render_target_update_mode = SubViewport.UPDATE_ONCE


func _al_cambiar_la_ventana():
	if abierto:
		_acomodar()


## Un punto de la pantalla, en el lienzo del cuerpo del aparato: lo que espera nokio.tecla_en().
func al_aparato(pantalla: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * pantalla - donde


## Al revés: dónde queda en la pantalla un punto del cuerpo del aparato.
func en_pantalla(punto: Vector2) -> Vector2:
	return get_global_transform_with_canvas() * (donde + punto)


func _poner_luz(cual: String):
	if _luz_modo == cual:
		return
	_luz_modo = cual
	var v: Array = LUZ_FOCO if cual == "foco" else LUZ_PANTALLA
	luz.spot_range = v[0]
	luz.spot_angle = v[1]
	luz.light_energy = v[2]
	luz.light_color = v[3]


# --- Estado del aparato ------------------------------------------------------------------------


func prendido() -> bool:
	return d != null and d.datos.get("nokio_prendido", false)


## Prende el aparato. «por» queda en datos.nokio_prendio: "solo" si lo prendió quien juega, "sergio" si
## hubo que pedírselo. Lo que la red tenía guardado entra de a uno, con un timbre cada vez.
func prender(por := "solo"):
	if prendido():
		return
	d.datos.nokio_prendido = true
	d.datos.nokio_prendio = por
	bandeja.prender()
	j.sonido.cuerpo("clic")
	j.hud.refrescar_atajo()
	d.guardar()
	if abierto:
		nokio.lcd.tocar()
		_cambiar("encendiendo")
	prendio.emit(por)


## El guion trae el teléfono a cuento (Sergio pide el número): desde acá el atajo enseña su tecla.
func ensenar():
	d.datos.nokio_atajo = true
	j.hud.refrescar_atajo()


## El atajo de arriba nombra la tecla recién cuando el teléfono está prendido o alguien lo trajo.
func a_la_vista() -> bool:
	return d != null and d.activo and (prendido() or d.datos.get("nokio_atajo", false))


## Los contactos, por id, en el orden de la agenda.
func contactos() -> Array:
	var extra: Array = d.datos.get("nokio_agenda", [])
	var lista := []
	for c in Datos.AGENDA:
		if c[0] in Datos.AGENDA_INICIAL or c[0] in extra:
			lista.append(c[0])
	return lista


## Los mensajes de la bandeja como los lista el aparato, lo más nuevo arriba: [id, remitente, cuándo,
## texto]. La fila de Cami no es un mensaje: de ella habla bandeja.cami_estado().
func mensajes() -> Array:
	var lista := []
	for id in bandeja.visibles():
		if id != Bandeja.CAMI:
			lista.append([id, bandeja.remitente(id), bandeja.cuando(id), bandeja.texto(id)])
	return lista


## Suma un contacto de la agenda que todavía no estaba (Sergio, el martes).
func agendar(quien: String):
	if quien in contactos():
		return
	if not d.datos.get("nokio_agenda") is Array:
		d.datos.nokio_agenda = []
	d.datos.nokio_agenda.append(quien)
	d.guardar()


## Rayitas de señal, de 0 a 4, según dónde está Nico: dos en la estación y en la ruta, cuatro en el pueblo
## y ninguna en el fondo.
func senal() -> int:
	if not d or not d.activo:
		return 0
	var p := Vector2(j.nico.global_position.x, j.nico.global_position.z)
	for zona in sin_senal:
		if zona.has_point(p):
			return 0
	return 4 if Campo.PUEBLO.has_point(p) else 2


## Carga de 0 a 1. Cada día arranca con la carga llena y baja con las horas del turno; la linterna y la
## viborita la gastan más. Nunca se apaga.
func bateria() -> float:
	var desde := maxi(0, int(d.h.minutos) - Tramos.minutos(Tramos.primero(d.dia)))
	return clampf(.96 - desde / 1440. * .9 - float(d.datos.get("nokio_gasto", 0.)) * .0006, .05, 1.)


## La carga como la dibuja el cristal: de una a cuatro rayas.
func pilas() -> int:
	return ceili(bateria() * 4.)


## Lo que suena al entrar una llamada, según el tono elegido.
func timbre():
	j.sonido.cuerpo(TONOS[clampi(int(d.datos.get("nokio_tono", 0)), 0, TONOS.size() - 1)])
	j.hud.rotular("celular")


## Entró un mensaje. En la tanda que entra al prender suena el tono; uno suelto, el pitido de mensaje (o
## la vibración, si el tono elegido es sólo vibrar). Con el aparato guardado, además, avisa abajo.
func sonar_mensaje(id: String, en_tanda := false):
	if en_tanda:
		timbre()
	else:
		j.sonido.cuerpo("nokio_vibra" if int(d.datos.get("nokio_tono", 0)) == 2 else "sms")
		j.hud.rotular("sms")
	if not abierto:
		j.hud.aviso(Copy.t("movi.avisar", {"nombre": bandeja.remitente(id)}), 6.)


func _llego(_id: String):
	if abierto and modo == "inicio":
		var elegido = lineas[seleccion][1] if seleccion < lineas.size() else ""
		_cambiar("inicio")
		_elegir_fila(elegido)
	elif abierto:
		# En reposo aparece el sobrecito y la tecla pasa a decir «Leer»; la luz se prende como con
		# cualquier mensaje que entra.
		if modo == "reposo":
			tecla = _tecla_del_reposo()
		nokio.lcd.tocar()
		_repintar()


## Hay una luz de Nico prendida: la linterna del Nokio o su pantalla abierta (linterna.luz_propia la lee).
## Vale aunque la pantalla no esté alumbrando el mundo: de lejos se ve igual.
func foco_prendido() -> bool:
	return d != null and d.activo and (linterna() or (abierto and prendido()))


## La pantalla alumbra el mundo sólo donde hace falta: de noche, afuera o con la estación sin corriente.
## De día o bajo los tubos no se notaría, y prender una luz ahí sería pedirle al motor una combinación de
## luces que nadie precalentó.
func a_oscuras() -> bool:
	if not d.de_noche():
		return false
	return not j.adentro or str(j.corriente.get("estado")) in ["corte", "apagon"]


func linterna() -> bool:
	return d.activo and prendido() and d.datos.get("nokio_luz", false)


## La luz del lugar como la ve el aparato, de 0 a 1: de día, bajo los tubos del shop, o a oscuras. Oscurece el
## cuerpo y el cristal sin luz de fondo, y en lo oscuro deja ver la luz verde del teclado.
func luz_del_lugar() -> float:
	if not d.activo or not d.de_noche():
		return 1.
	return .12 if a_oscuras() else .85


func _process(dt: float):
	if not d:
		return
	# Otra partida (empezar, continuar, un salto): el atajo vuelve a mirar si el teléfono ya está prendido.
	if not is_same(_partida, d.datos):
		_partida = d.datos
		j.hud.refrescar_atajo()
	var foco: bool = linterna() and not j.pausa
	var pantalla: bool = abierto and prendido() and d.activo and not j.pausa and a_oscuras()
	if foco or pantalla:
		_poner_luz("foco" if foco else "pantalla")
		if not foco:
			# El resplandor sigue a la luz de fondo: baja cuando se apaga sola y vuelve con cualquier tecla.
			var fuerza: float = LUZ_PANTALLA[2] * lerpf(LUZ_PISO, 1., nokio.lcd.luz)
			if not is_equal_approx(luz.light_energy, fuerza):
				luz.light_energy = fuerza
	if luz.visible != (foco or pantalla):
		luz.visible = foco or pantalla
	if foco:
		d.datos.nokio_gasto = float(d.datos.get("nokio_gasto", 0.)) + dt
	if not abierto or j.pausa:
		return
	quieto += dt
	if not visible:
		return
	# La luz de fondo y las teclas hundidas: sólo piden dibujo mientras cambian.
	nokio.lcd.avanzar(dt)
	nokio._process(dt)
	if _cursor != "":
		_mover_cursor(dt)
	if _marcando > 0.:
		_marcando -= dt
		if _marcando <= 0.:
			_repintar()
	if modo == "viborita":
		d.datos.nokio_gasto = float(d.datos.get("nokio_gasto", 0.)) + dt * .3
		_vibora(dt)
	elif modo == "encendiendo":
		_arrancar(dt)
	_latido -= dt
	if _latido <= 0.:
		_latido = LATIDO
		_latir()


## Lo que cambia sin que nadie toque el aparato, mirado dos veces por segundo.
func _latir():
	_cuadro += 1
	var lugar := luz_del_lugar()
	if not is_equal_approx(nokio.ambiente, lugar):
		nokio.ambiente = lugar
	match modo:
		"reposo":
			if _estado_del_reposo() != _visto:
				_repintar()
		"responder":
			_repintar()
		"borradores":
			if borrador != "" and _cursor == "":
				_repintar()
		"llamada":
			if llamadas.sonando_en() != "nokio":
				_cambiar("reposo")
			else:
				_repintar()
		"aviso":
			if _marcando > 0.:
				_repintar()


## El arranque: la antena va sumando rayitas y queda en reposo. El cristal se pinta una vez por rayita.
func _arrancar(dt: float):
	var antes := int(_arranque / ARRANQUE * 5.)
	_arranque += dt
	if _arranque >= ARRANQUE:
		_cambiar("reposo")
	elif int(_arranque / ARRANQUE * 5.) != antes:
		_repintar()


# --- Abrir, cerrar y presentar -----------------------------------------------------------------


## La tecla del celular. Si está sonando, atiende; si no, saca el aparato: apagado, o en reposo. Nunca
## salta solo a un mensaje ni lo da por leído.
func abrir():
	if llamadas.atender("nokio"):
		return
	_sacar("")


func _sacar(pantalla: String):
	j.ver("sms", "", "")
	j.hud.volver.hide()
	j.historia.cursor(true)
	abierto = true
	quieto = 0.0
	_latido = LATIDO
	_acomodar()
	nokio.ambiente = luz_del_lugar()
	# La luz de fondo sale ya prendida: así el cuerpo se dibuja una sola vez al sacarlo, con su resplandor.
	if prendido():
		nokio.lcd.fijar_luz(1., Lcd.LUZ_DURA)
	show()
	_cambiar(pantalla if pantalla != "" else ("reposo" if prendido() else "apagado"))
	# Con poca carga lo dice al sacarlo, una vez por día.
	if pantalla == "" and prendido() and bateria() < .25 and int(d.datos.get("nokio_pila", -1)) != d.dia:
		d.datos.nokio_pila = d.dia
		_avisar(Copy.t("movi.bateria_baja"), "reposo", {"icono": "pila_baja"})
	pintar()
	position.y = 45.
	create_tween().tween_property(self, "position:y", 0., .15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


## El tamaño del aparato sigue la letra de Ajustes (un punto del cristal mide 3 del lienzo; con «Muy grande»,
## 4) y la ayuda de teclas se acomoda a su derecha: abajo está el cuerpo del teléfono. La lámina mide lo que
## se ve del cuerpo más el aire de su sombra, a la definición de la ventana: el lienzo de 1152 × 648 se
## estira con ella y el aparato tiene que seguir nítido.
func _acomodar():
	var escala := 4. if j.hud.escala > 1.2 else 3.
	if not is_equal_approx(nokio.escala, escala):
		nokio.escala = escala
	nokio.encuadrar(size)
	donde = nokio.position
	var aire := Vector2.ONE * AIRE * escala
	nokio.position = aire
	# De alto, hasta el borde de abajo del lienzo y lo que asoma mientras el teléfono sube al sacarlo.
	var lienzo := Vector2(nokio.size.x + aire.x * 2., minf(nokio.size.y + aire.y * 2., size.y - donde.y + aire.y + 48.))
	var k := 1.
	if is_inside_tree():
		k = clampf(get_viewport().get_stretch_transform().get_scale().x, .5, 3.)
	var puntos := Vector2i((lienzo * k).ceil())
	if lamina.size != puntos:
		lamina.size = puntos
	lamina.canvas_transform = Transform2D.IDENTITY.scaled(Vector2(k, k))
	foto.position = donde - aire
	foto.size = lienzo
	nokio.lcd.position = donde + Carcasa.CRISTAL * escala
	vidrio.position = donde
	_revelar()
	var x := donde.x + nokio.size.x + 28.
	pie.position = Vector2(x, 380.)
	pie.size = Vector2(size.x - 20. - x, 244.)


func cerrar():
	if not abierto:
		return
	if modo == "viborita":
		_cambiar("menu")
	_cortar_cursor()
	abierto = false
	nokio.lcd.fijar_luz(0.)
	hide()
	j.hud.volver.show()
	j.historia.cursor(false)
	cerrado.emit()


## Para un día: saca el aparato con una fila marcada y un modo ya puesto, sin que nadie lo busque.
##   presentar("cami", "opciones")     la fila de Cami con Abrir / Borrar todos / Atrás abierto. Desde
##                                     acá la fila se abre: antes contestaba «Ahora no».
##   presentar("", "borradores")       el borrador en pantalla (después, animar_borrador()).
##   presentar(id, "leer")             un mensaje abierto, esté o no en la bandeja.
##   presentar(id, "inicio")           la bandeja con esa fila marcada.
func presentar(fila: String, pantalla := "inicio"):
	if not prendido():
		prender("guion")
	if fila == Bandeja.CAMI:
		d.datos.cami_abre = true
	if not abierto:
		_sacar("inicio")
	else:
		show()
		nokio.lcd.tocar()
		_cambiar("inicio")
	match pantalla:
		"opciones":
			_elegir_fila(fila)
			if fila == Bandeja.CAMI and bandeja.cami_visible():
				_cambiar("opciones")
		"leer":
			if not bandeja.fila(fila).is_empty():
				actual = fila
				_cambiar("leer")
		"borradores":
			_cambiar("borradores")
		_:
			_elegir_fila(fila)
	quieto = 0.0


## La hoja de lectura tapa el aparato mientras dura; al salir, vuelve al submenú de Cami.
func a_la_hoja():
	hide()


## Está leyendo el hilo o escuchando el mensaje de voz (el aparato sigue en la mano, tapado por la hoja).
func leyendo() -> bool:
	return abierto and j.hud.lector.abierta


func de_la_hoja():
	if not abierto:
		return
	show()
	quieto = 0.0
	nokio.lcd.tocar()
	_cambiar("inicio")
	_elegir_fila(Bandeja.CAMI)
	if bandeja.cami_abre():
		_cambiar("opciones")


func _elegir_fila(id):
	for i in lineas.size():
		if lineas[i] is Array and lineas[i].size() > 1 and str(lineas[i][1]) == str(id):
			seleccion = i
			if modo == "menu":
				tecla = _tecla_del_menu()
			_repintar()
			return


# --- Pantallas ---------------------------------------------------------------------------------


## El menú principal: [nombre, id]. El id es el modo al que lleva y también su dibujo.
func _menu() -> Array:
	return [
		[Copy.t("movi.inicio"), "inicio"],
		[Copy.t("movi.salida"), "salida"],
		[Copy.t("movi.borradores"), "borradores"],
		[Copy.t("movi.agenda"), "agenda"],
		[Copy.t("movi.historial"), "historial"],
		[Copy.t("movi.linterna_prender"), "linterna"],
		[Copy.t("movi.tono"), "tono"],
		[Copy.t("movi.viborita"), "viborita"],
	]


## En reposo la tecla izquierda abre el menú. Con mensajes sin leer dice «Leer» y lleva derecho a la bandeja,
## como esos equipos cuando entraba uno; no abre ningún mensaje ni lo da por leído. Al menú se llega igual,
## volviendo desde la bandeja.
func _tecla_del_reposo() -> String:
	return Copy.t("movi.leer") if bandeja.sin_leer() > 0 else Copy.t("movi.menu")


## En el menú la tecla izquierda dice qué hace con lo que está a la vista: la linterna se prende o se apaga.
func _tecla_del_menu() -> String:
	if seleccion < lineas.size() and lineas[seleccion][1] == "linterna":
		return Copy.t("movi.apagar") if linterna() else Copy.t("movi.prender")
	return Copy.t("movi.abrir")


func _cambiar(pantalla: String):
	_cortar_cursor()
	modo = pantalla
	seleccion = 0
	primera = 0
	pagina = 0
	paginas = 1
	_marcando = 0.
	lineas.clear()
	_filas.clear()
	cuerpo.clear()
	cabeza = ""
	tecla = Copy.t("movi.abrir")
	match modo:
		"apagado":
			tecla = Copy.t("movi.prender")
		"encendiendo":
			_arranque = 0.
			tecla = ""
		"reposo":
			tecla = _tecla_del_reposo()
		"menu":
			lineas = _menu()
			tecla = _tecla_del_menu()
		"inicio":
			for id in bandeja.visibles():
				if id == Bandeja.CAMI:
					var leido: bool = bandeja.cami_estado() == "abrio" or d.datos.get("cami_hilo", "") == "leido"
					lineas.append([bandeja.nombre(id) if leido else Copy.t("movi.cami_fila"), id])
					_filas.append([lineas[-1][0], "sobre_abierto" if leido else "sobre"])
				else:
					var sobre := "sobre" if bandeja.estado(id) == "nuevo" else "sobre_abierto"
					lineas.append([bandeja.remitente(id), id])
					_filas.append([bandeja.remitente(id), sobre, bandeja.cuando(id, true)])
			tecla = Copy.t("movi.leer")
		"salida":
			for e in bandeja.enviados():
				# De hoy, la hora; de otro día, la fecha.
				var hoy: bool = e[2].get_slice(" ", 0) == d.fecha().left(5)
				lineas.append([bandeja.remitente(e[0]), e[0]])
				_filas.append([bandeja.remitente(e[0]), "sobre_enviado", e[2].get_slice(" ", 1 if hoy else 0)])
			if bandeja.cami_visible():
				lineas.append([Copy.t("movi.cami_enviados"), Bandeja.CAMI])
				_filas.append([Copy.t("movi.cami_enviados"), "sobre_enviado"])
			tecla = Copy.t("movi.leer")
		"agenda":
			for quien in contactos():
				lineas.append([bandeja.nombre(quien), quien])
				_filas.append([bandeja.nombre(quien), "persona"])
			tecla = Copy.t("movi.llamar")
		"historial":
			lineas = llamadas.perdidas()
			for fila in lineas:
				# llamadas.perdidas() trae «quién  cuándo» en un solo texto: el cristal los quiere aparte.
				# El nombre que no deja lugar para la hora va en su forma corta.
				var partes: PackedStringArray = str(fila[0]).rsplit("  ", true, 1)
				_filas.append([_cortas.get(partes[0], partes[0]), "perdida", partes[1] if partes.size() > 1 else ""])
			tecla = Copy.t("movi.llamar")
		"tono":
			var elegido := int(d.datos.get("nokio_tono", 0))
			var nombres := [Copy.t("movi.tono_clasico"), Copy.t("movi.tono_campanita"), Copy.t("movi.tono_vibrar")]
			for i in nombres.size():
				lineas.append([nombres[i], i])
				_filas.append([nombres[i], "tilde" if i == elegido else "hueco"])
			seleccion = elegido
			tecla = Copy.t("movi.elegir")
		"viborita":
			_empezar_vibora()
			tecla = ""
		"leer":
			# Abrirlo es leerlo: recién acá deja de ser nuevo.
			if bandeja.estado(actual) == "nuevo":
				bandeja.marcar(actual, "leido")
			_armar_cuerpo()
			tecla = _tecla_de_leer()
		"responder":
			for r in bandeja.respuestas(actual):
				lineas.append([r[0], lineas.size(), r[2]])
			tecla = Copy.t("movi.enviar")
			seleccion = maxi(0, _libre(0, 1))
		"numeros":
			for n in bandeja.numeros(actual):
				lineas.append([bandeja.nombre(n[1]), n[1]])
				_filas.append([bandeja.nombre(n[1]), "persona"])
			tecla = Copy.t("movi.llamar")
		"opciones":
			cabeza = Copy.t("movi.cami_fila")
			lineas = [
				[Copy.t("movi.cami_abrir"), "abrir"],
				[Copy.t("movi.cami_borrar"), "borrar"],
				[Copy.t("movi.cami_atras"), "atras"],
			]
			tecla = Copy.t("movi.elegir")
		"confirmar":
			_desde = Time.get_ticks_msec()
			tecla = Copy.t("movi.borrar")
		"carpeta":
			# La carpeta de borradores: el único que hay, por sus primeras palabras.
			var guardado: String = Bandeja.texto_de(bandeja.hilo.borrador)
			if guardado != "":
				lineas.append([guardado, "borrador"])
				_filas.append([guardado, "lapiz"])
		"borradores":
			borrador = Bandeja.texto_de(bandeja.hilo.borrador)
			tecla = Copy.t("movi.borrar") if borrador != "" else ""
		"aviso":
			tecla = ""
			if _como.has("de"):
				paginas = Pant.cuantas(_hoja_del_aviso())
		"llamada":
			tecla = Copy.t("movi.atender")
		_:
			tecla = ""
	if _filas.is_empty():
		for fila in lineas:
			_filas.append(fila[0])
	if lineas.is_empty() and modo in ["inicio", "salida", "agenda", "historial", "numeros", "carpeta"]:
		tecla = ""
	pie.text = _ayuda()
	_repintar()


## La ayuda de teclas de al lado del aparato, una por renglón.
func _ayuda() -> String:
	match modo:
		"apagado":
			# La pantalla negra no dice nada: lo dice la ayuda.
			var enciende: String = j.hud.tecla("usar") + Copy.t("movi.prender")
			return "\n".join([Copy.t("movi.apagado"), enciende, j.hud.tecla("celular") + Copy.t("movi.guardar")])
		"viborita":
			return Copy.t("movi.ayuda_viborita").replace(SEPARA, "\n")
		"llamada":
			return Copy.t("movi.ayuda_llamada").replace(SEPARA, "\n")
	return Copy.t("movi.ayuda").replace(SEPARA, "\n")


## La tecla izquierda de un mensaje abierto. Uno sin respuestas, sin números y que no es de la casilla la
## deja vacía: no hay nada que hacer con él.
func _tecla_de_leer() -> String:
	if not bandeja.respuestas(actual).is_empty() and bandeja.respondido(actual) < 0:
		return Copy.t("movi.responder")
	var f: Array = bandeja.fila(actual)
	if not f.is_empty() and f[3] == "casilla":
		return Copy.t("movi.llamar_casilla")
	if not bandeja.numeros(actual).is_empty():
		return Copy.t("movi.numeros")
	return ""


## Arma el mensaje como se lee en el cristal. Debajo de cada renglón de la red que trae un número de la
## agenda va, resuelto y en negativo, de quién es: «→ Mamá». «cuerpo» lo deja renglón por renglón.
func _armar_cuerpo():
	cuerpo.clear()
	_negativos.clear()
	var numeros: Array = bandeja.numeros(actual)
	var parrafos := PackedStringArray()
	for parrafo in bandeja.texto(actual).split("\n"):
		parrafos.append(parrafo)
		for n in numeros:
			if n[0] in parrafo:
				var de_quien: String = Copy.t("movi.usar_numero", {"nombre": bandeja.nombre(n[1])})
				parrafos.append(de_quien)
				_negativos.append(de_quien)
	_texto = "\n".join(parrafos)
	var hoja := _hoja_de_leer()
	paginas = Pant.cuantas(hoja)
	for renglones in Pant.hojas_de(hoja):
		for renglon in renglones:
			cuerpo.append([renglon, "numero" if renglon in _negativos else ""])


func _hoja_de_leer() -> Dictionary:
	return {"de": bandeja.remitente(actual), "texto": _texto, "fecha": bandeja.cuando(actual), "negativos": _negativos}


func _hoja_del_aviso() -> Dictionary:
	return {
		"de": _como.get("de", ""), "texto": aviso, "fecha": _como.get("fecha", ""), "enviado": _como.get("enviado", "")
	}


## El borrador como lo quiere el cristal. `hilo.borrador_cabeza` trae para quién es en el primer renglón y
## cuándo se guardó en el segundo («Guardado 09/11/06  21:52»): la primera palabra es el rótulo de la fecha.
func _hoja_del_borrador() -> Dictionary:
	var renglones: PackedStringArray = Bandeja.texto_de(bandeja.hilo.borrador_cabeza).split("\n")
	var guardado := " ".join(renglones[1].split(" ", false)) if renglones.size() > 1 else ""
	var corte := guardado.find(" ")
	return {
		"para": renglones[0],
		"texto": borrador,
		"rotulo": guardado.left(corte) if corte > 0 else "",
		"fecha": guardado.substr(corte + 1),
		# El cursor: fijo mientras escribe o borra solo; si no, parpadea.
		"cursor": _cursor in ["escribe", "borra"] or _cuadro % 2 == 0,
	}


## Corta por palabras a un ancho, con la letra de la hoja de lectura (lectura.gd). Un párrafo vacío es un
## renglón en blanco.
static func _partir(texto: String, ancho: float, tam: int) -> PackedStringArray:
	var salida := PackedStringArray()
	var renglon := ""
	for palabra in texto.split(" ", false):
		var candidato := palabra if renglon == "" else renglon + " " + palabra
		if LETRA.get_string_size(candidato, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x <= ancho:
			renglon = candidato
			continue
		if renglon != "":
			salida.append(renglon)
		renglon = ""
		for c in palabra:
			if LETRA.get_string_size(renglon + c, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x > ancho:
				salida.append(renglon)
				renglon = ""
			renglon += c
	salida.append(renglon)
	return salida


func _atras():
	match modo:
		"reposo", "apagado", "encendiendo":
			j.cerrar()
		"llamada":
			# Una llamada no se pierde por volver atrás: se corta con su tecla.
			pass
		"menu":
			_cambiar("reposo")
		"leer":
			_cambiar(volver_a if volver_a in ["inicio", "salida"] else "inicio")
			_elegir_fila(actual)
		"responder", "numeros":
			_cambiar("leer")
		"aviso":
			_cambiar(volver_a)
			_elegir_fila(_fila_antes)
		"opciones":
			_cambiar("inicio")
			_elegir_fila(Bandeja.CAMI)
		"confirmar":
			_cambiar("opciones")
			seleccion = 1
		"borradores":
			_cambiar("carpeta")
		_:
			# Vuelve al menú, parado en la opción de la que venía.
			var venia := "borradores" if modo == "carpeta" else modo
			_cambiar("menu")
			_elegir_fila(venia)


## Un cartel del aparato. «como» dice cómo se muestra: {"icono": dibujo}, {"de", "fecha", "enviado"} para
## lo que se lee como un mensaje, y {"marca": contacto} para lo que contesta una llamada: primero se ve
## «Llamando a…» y después el texto (con "sigue", la llamada queda sonando hasta que se corta).
func _avisar(texto: String, vuelve := "", como := {}):
	if vuelve != "":
		volver_a = vuelve
	elif modo != "aviso":
		volver_a = modo
	_fila_antes = lineas[seleccion][1] if seleccion < lineas.size() and lineas[seleccion] is Array else null
	aviso = texto
	_como = como
	_cambiar("aviso")
	if como.has("marca"):
		_marcando = INF if como.get("sigue", false) else MARCA


func _aceptar():
	if modo == "viborita":
		if perdio:
			_empezar_vibora()
			_repintar()
		return
	if modo == "encendiendo":
		_cambiar("reposo")
		return
	if tecla.is_empty():
		# Una tecla sin rótulo no hace nada con un mensaje abierto; en una lista vacía o un cartel, vuelve.
		if modo not in ["leer", "borradores"]:
			_atras()
		return
	match modo:
		"apagado":
			prender("solo")
		"reposo":
			_cambiar("inicio" if bandeja.sin_leer() > 0 else "menu")
		"menu":
			var id: String = lineas[seleccion][1]
			if id == "linterna":
				d.datos.nokio_luz = not linterna()
				j.sonido.cuerpo("clic")
				tecla = _tecla_del_menu()
				_repintar()
				return
			_cambiar("carpeta" if id == "borradores" else id)
		"carpeta":
			_cambiar("borradores")
		"inicio", "salida":
			var id: String = lineas[seleccion][1]
			if id == Bandeja.CAMI:
				_fila_de_cami()
			elif modo == "salida":
				var enviado := {"de": bandeja.remitente(id), "enviado": Copy.t("movi.enviado_el")}
				for e in bandeja.enviados():
					if e[0] == id:
						enviado.fecha = e[2]
				_avisar(bandeja.respuestas(id)[bandeja.respondido(id)][0], "", enviado)
			else:
				actual = id
				volver_a = "inicio"
				_cambiar("leer")
		"leer":
			if tecla == Copy.t("movi.responder"):
				_cambiar("responder")
			elif tecla == Copy.t("movi.llamar_casilla"):
				llamar("casilla")
			else:
				_cambiar("numeros")
		"responder":
			if seleccion < 0 or seleccion >= lineas.size() or lineas[seleccion][2]:
				return
			if senal() == 0:
				_avisar(Copy.t("movi.fallo"), "leer", {"icono": "sin_red"})
			elif bandeja.responder(actual, seleccion):
				j.sonido.cuerpo("clic")
				_avisar(Copy.t("movi.enviado"), "salida", {"icono": "listo"})
		"numeros", "agenda", "historial":
			llamar(str(lineas[seleccion][1]))
		"tono":
			d.datos.nokio_tono = lineas[seleccion][1]
			var cual := seleccion
			_cambiar("tono")
			seleccion = cual
			timbre()
		"opciones":
			match lineas[seleccion][1]:
				"abrir":
					bandeja.cami_abrir()
				"borrar":
					_cambiar("confirmar")
				_:
					_atras()
		"confirmar":
			if Time.get_ticks_msec() - _desde < CONFIRMA_MS and not j.prueba:
				return
			bandeja.cami_borrar()
			j.sonido.cuerpo("clic")
			_avisar(Copy.t("movi.cami_borrados"), "inicio", {"icono": "listo"})
		"borradores":
			# «Borrar» no borra nada: Nico vuelve al menú sin decir una palabra.
			_cambiar("menu")
			_elegir_fila("borradores")
		"llamada":
			_atender()


## De martes a jueves la fila de Cami no entra: Nico guarda el teléfono. Es, con «Llamar *555», el único
## lugar del juego donde se dice esa frase.
func _fila_de_cami():
	if bandeja.cami_abre():
		_cambiar("opciones")
		return
	j.cerrar()
	j.hud.aviso(Copy.t("nico.ahora_no"), 3.0)


## Llama a alguien de la agenda (o a la casilla). El día puede quedarse con la llamada contestando true a
## responder("llamar:" + quien, 0); si no, pasa lo de siempre.
func llamar(quien: String):
	if senal() == 0:
		_avisar(Copy.t("movi.fallo"), "", {"icono": "sin_red"})
		return
	j.sonido.cuerpo("clic")
	if d._dia and d._dia.responder("llamar:" + quien, 0):
		return
	match quien:
		"casilla":
			j.cerrar()
			j.hud.aviso(Copy.t("nico.ahora_no"), 3.0)
		"cami":
			_avisar(Copy.t("movi.llamar_cami"), "", {"marca": quien, "de": bandeja.nombre(quien)})
		"sergio":
			_avisar(Copy.t("movi.llamar_sergio"), "", {"marca": quien})
		"julian":
			if d.dia < 3:
				# No marca y no dice nada: guarda el teléfono.
				j.cerrar()
			elif d.dia == 4 and int(d.h.minutos) >= JULIAN_PRENDE:
				_sonar_julian()
			else:
				_avisar(Copy.t("movi.llamar_julian"), "", {"marca": quien, "de": bandeja.nombre(quien)})
		"":
			_avisar(Copy.t("movi.privado_no"))
		_:
			# A la madre no la llama: guarda el teléfono sin decir nada.
			j.cerrar()


## El sábado, el teléfono de Julián suena donde esté él: un tono polifónico en lo oscuro, que lo delata.
func _sonar_julian():
	var donde := JULIAN_ESPERA
	var actores: Dictionary = j.gente.get("_actores") if j.gente.get("_actores") is Dictionary else {}
	# Julián es el actor «hombre» (personas.gd): suena donde esté parado, no en la banquina.
	if actores.has("hombre") and actores.hombre.raiz.visible:
		donde = actores.hombre.raiz.global_position + Vector3.UP * 1.0
	d.datos.sab_llamo_julian = true
	j.sonido.play_fx("tono_julian", donde)
	j.hud.rotular("celular", donde)
	if j.persecucion.has_method("ruido"):
		j.persecucion.ruido(donde, 1.0)
	_avisar(Copy.t("movi.llamando", {"nombre": bandeja.nombre("julian")}), "", {"marca": "julian", "sigue": true})


# --- Una llamada que entra con el aparato en la mano -------------------------------------------------


## Con el teléfono guardado, la tecla del celular atiende (abrir()). Si suena con el aparato en la mano
## (el jueves, con el borrador en pantalla), el cristal muestra quién llama y se atiende o se corta ahí.
func _suena(id: String):
	if abierto and visible and llamadas.linea(id) == "nokio":
		nokio.lcd.tocar()
		_cambiar("llamada")


func _perdida(_id: String):
	if abierto and modo == "llamada":
		_cambiar("reposo")


## Atender guarda el aparato: lo que se dice del otro lado lo trae el día, como cuando sonaba en el bolsillo.
func _atender():
	j.cerrar()
	llamadas.atender("nokio")


func _rechazar():
	llamadas.rechazar("nokio")


# --- El borrador que se escribe solo -----------------------------------------------------------


## El cursor escribe lo que falta de hilo.borrador_sigue, se queda quieto y lo borra. Una sola vez por
## partida, con el borrador en pantalla (presentar("", "borradores")). Devuelve si arrancó.
func animar_borrador() -> bool:
	var sigue: String = Bandeja.texto_de(bandeja.hilo.borrador_sigue)
	var base: String = Bandeja.texto_de(bandeja.hilo.borrador)
	if d.datos.get("nokio_cursor", false) or modo != "borradores" or base == "":
		return false
	if sigue.length() <= base.length() or not sigue.begins_with(base):
		return false
	d.datos.nokio_cursor = true
	d.guardar()
	_cursor = "antes"
	_cursor_t = CURSOR.antes
	# Es lo que Nico no puede dejar de ver: mientras dura no suena nada de música.
	if j.get("musica"):
		j.musica.vedar(true)
	return true


func animando() -> bool:
	return _cursor != ""


func _mover_cursor(dt: float):
	_cursor_t -= dt
	if _cursor_t > 0.0:
		return
	var sigue: String = Bandeja.texto_de(bandeja.hilo.borrador_sigue)
	var base: String = Bandeja.texto_de(bandeja.hilo.borrador)
	match _cursor:
		"antes":
			_cursor = "escribe"
		"escribe":
			if borrador.length() < sigue.length():
				borrador = sigue.left(borrador.length() + 1)
				j.sonido.cuerpo("nokio_tecla")
				_cursor_t = CURSOR.escribe
			else:
				_cursor = "borra"
				_cursor_t = CURSOR.quieto
		"borra":
			if borrador.length() > base.length():
				borrador = borrador.left(borrador.length() - 1)
				j.sonido.cuerpo("nokio_tecla")
				_cursor_t = CURSOR.borra
			else:
				_cortar_cursor()
	# El aparato escribe: la luz de fondo no se apaga mientras tanto.
	nokio.lcd.tocar()
	_repintar()


## Con cualquier tecla, o al terminar, el borrador vuelve a decir lo que dice.
func _cortar_cursor():
	if _cursor == "":
		return
	_cursor = ""
	borrador = Bandeja.texto_de(bandeja.hilo.borrador)
	if j.get("musica"):
		j.musica.vedar(false)
	_repintar()


# --- Entrada -----------------------------------------------------------------------------------


## Las teclas del juego son las del teléfono: la que se aprieta se hunde y prende la luz de fondo.
##   usar, Enter, Espacio   la tecla de función izquierda (lo que diga su etiqueta)
##   Retroceso              la de función derecha
##   ↑ ↓ ← →                la tecla de navegar: arriba y abajo eligen, ← vuelve y → acepta
##   0 a 9, * y #           su número (en la viborita, 2 4 6 8 mueven)
## Un clic sobre cualquier tecla del aparato hace lo mismo, y también sobre llamar y cortar. El clic
## derecho vuelve, la rueda elige y un clic fuera del aparato lo guarda, como la tecla del celular.
func entrada(e):
	var toque: bool = (e is InputEventKey or e is InputEventMouseButton) and e.pressed and not e.is_echo()
	if toque:
		quieto = 0.0
	# Con la hoja de lectura abierta las teclas son de ella.
	if j.hud.lector.abierta:
		j.hud.lector.entrada(e)
		return
	if toque and _cursor != "":
		nokio.lcd.tocar()
		_cortar_cursor()
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if modo == "viborita" and _girar(e.keycode):
			return
		match e.keycode:
			KEY_C, KEY_TAB:
				if modo == "llamada":
					_atender()
				else:
					j.cerrar()
			KEY_E, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				_pulsar("izq")
			KEY_BACKSPACE:
				_pulsar("der")
			KEY_UP:
				_pulsar("arriba")
			KEY_DOWN:
				_pulsar("abajo")
			KEY_LEFT:
				_pulsar("izquierda")
			KEY_RIGHT:
				_pulsar("derecha")
			_:
				if NUMEROS.has(e.keycode):
					_pulsar(NUMEROS[e.keycode])
	elif e is InputEventMouseButton and e.pressed:
		match e.button_index:
			MOUSE_BUTTON_RIGHT:
				if modo == "llamada":
					_pulsar("cortar")
				else:
					nokio.lcd.tocar()
					_atras()
			MOUSE_BUTTON_WHEEL_UP:
				_pulsar("arriba")
			MOUSE_BUTTON_WHEEL_DOWN:
				_pulsar("abajo")
			MOUSE_BUTTON_LEFT:
				var p: Vector2 = al_aparato(e.position)
				var id: String = nokio.tecla_en(p)
				if id != "":
					_pulsar(id)
				elif not Rect2(Vector2.ZERO, nokio.size).grow(16.).has_point(p):
					j.cerrar()


## Una tecla del aparato, por su id (los de nokio_carcasa.gd): se hunde, prende la luz y hace lo suyo.
func _pulsar(id: String):
	nokio.apretar(id)
	if modo == "viborita" and RUMBOS.has(id):
		_rumbear(RUMBOS[id])
		return
	match id:
		"izq":
			_aceptar()
		"der":
			_derecha()
		"arriba":
			_mover(-1)
		"abajo":
			_mover(1)
		"izquierda":
			_atras()
		"derecha":
			_aceptar()
		"llamar":
			_verde()
		"cortar":
			_rojo()
		_:
			# Un número: suena la tecla y nada más. Nico no marca de memoria.
			if prendido():
				j.sonido.cuerpo("nokio_tecla")


## La tecla de función derecha hace lo que dice su etiqueta: en reposo abre los contactos, en una llamada
## corta y en lo demás vuelve.
func _derecha():
	match modo:
		"reposo":
			_cambiar("agenda")
		"llamada":
			_rechazar()
		_:
			_atras()


## La tecla verde: atiende, llama al que está elegido y, en reposo, muestra las llamadas perdidas.
func _verde():
	match modo:
		"llamada":
			_atender()
		"reposo":
			_cambiar("historial")
		"agenda", "historial", "numeros":
			_aceptar()


## La tecla roja: corta, vuelve al reposo desde cualquier lado y es la de prender.
func _rojo():
	match modo:
		"llamada":
			_rechazar()
		"apagado":
			prender("solo")
		"reposo", "encendiendo":
			j.cerrar()
		"aviso":
			if _marcando > 0.:
				_atras()
			else:
				_cambiar("reposo")
		_:
			_cambiar("reposo")


## En una lista con tachadas, la primera fila que se puede elegir desde i en ese sentido. -1 si no hay.
func _libre(i: int, sentido: int) -> int:
	for n in lineas.size():
		var k := posmod(i + n * sentido, lineas.size())
		if lineas[k].size() < 3 or not lineas[k][2]:
			return k
	return -1


## Arriba y abajo. En un mensaje pasan de pantalla; en una lista eligen. Una respuesta tachada se ve como
## las demás, con su raya: lo que no se puede es mandarla. En reposo, abajo abre los contactos.
func _mover(salto: int):
	match modo:
		"leer", "aviso":
			var nueva := clampi(pagina + salto, 0, paginas - 1)
			if nueva != pagina and _marcando <= 0.:
				pagina = nueva
				j.sonido.cuerpo("nokio_tecla")
				_repintar()
			return
		"reposo":
			if salto > 0:
				_cambiar("agenda")
			return
		"apagado", "encendiendo", "llamada", "confirmar", "borradores", "viborita":
			return
	if lineas.is_empty():
		return
	seleccion = posmod(seleccion + salto, lineas.size())
	if modo == "menu":
		tecla = _tecla_del_menu()
	j.sonido.cuerpo("nokio_tecla")
	_repintar()


# --- El cristal ----------------------------------------------------------------------------------


## Pide que el cristal se pinte al terminar el cuadro: aunque cambien varias cosas juntas, se pinta una vez.
func _repintar():
	if _pendiente or not abierto:
		return
	_pendiente = true
	_al_final.call_deferred()


func _al_final():
	if _pendiente:
		pintar()


## Pinta el cristal según el modo, con una pantalla de nokio_pantallas.gd. No se llama por cuadro: sólo
## cuando algo cambió (una tecla, un mensaje que entra, el latido).
func pintar():
	_pendiente = false
	if not abierto:
		return
	pintadas += 1
	var lcd = nokio.lcd
	var par := _etiquetas()
	var teclas := {"izquierda": par[0], "derecha": par[1]}
	match modo:
		"apagado":
			Pant.apagado(lcd)
		"encendiendo":
			Pant.encendiendo(lcd, Copy.t("movi.marca"), _arranque / ARRANQUE)
		"reposo":
			_visto = _estado_del_reposo()
			var reposo := {
				"operador": Copy.t("movi.operador") if _visto[1] > 0 else Copy.t("movi.red"),
				"hora": _visto[0],
				"fecha": d.nombre_dia().left(3).to_lower() + " " + d.fecha().left(5),
				"senal": _visto[1],
				"bateria": _visto[2],
				"marcas": ["sobre"] if _visto[3] else [],
			}
			Pant.reposo(lcd, reposo.merged(teclas))
		"menu":
			var opcion := {
				"titulo": lineas[seleccion][0],
				"icono": lineas[seleccion][1],
				"posicion": seleccion,
				"total": lineas.size(),
			}
			Pant.menu(lcd, opcion.merged(teclas))
		"leer":
			Pant.leer(lcd, _hoja_de_leer().merged(teclas).merged({"pagina": pagina}))
		"responder":
			var respuesta := {
				"texto": lineas[seleccion][0],
				"opcion": seleccion,
				"opciones": lineas.size(),
				"modo": Copy.t("movi.modo_escribir"),
				"tachada": lineas[seleccion][2],
				"cursor": _cuadro % 2 == 0,
			}
			Pant.escribir(lcd, respuesta.merged(teclas))
		"aviso":
			if _marcando > 0.:
				var marcando := {
					"quien": Copy.t("movi.llamando", {"nombre": bandeja.nombre(_como.marca)}),
					"cuadro": _cuadro,
					"senal": senal(),
					"bateria": pilas(),
				}
				Pant.llamada(lcd, marcando.merged(teclas))
			elif _como.has("de"):
				Pant.leer(lcd, _hoja_del_aviso().merged(teclas).merged({"pagina": pagina}))
			else:
				Pant.aviso(lcd, {"texto": aviso, "icono": _como.get("icono", "")}.merged(teclas))
		"confirmar":
			var pregunta: String = Copy.t(
				"movi.cami_confirmar", {"recibidos": bandeja.hilo.recibidos, "enviados": bandeja.hilo.enviados}
			)
			Pant.aviso(lcd, {"texto": pregunta}.merged(teclas))
		"borradores":
			if borrador == "":
				Pant.lista(lcd, {"titulo": _titulo(), "vacio": Copy.t("movi.vacio")}.merged(teclas))
			else:
				Pant.borrador(lcd, _hoja_del_borrador().merged(teclas))
		"viborita":
			var tablero := {
				"cuerpo": vibora,
				"comida": comida,
				"puntos": puntos,
				"record": int(d.datos.get("viborita_record", 0)),
				"columnas": COLUMNAS,
				"filas": FILAS,
				"fin": Copy.t("movi.viborita_fin") if perdio else "",
				"fin_puntos": Copy.t("movi.viborita_puntos", {"puntos": puntos}),
			}
			Pant.vibora(lcd, tablero.merged(teclas))
		"llamada":
			var entra := {
				"quien": llamadas.quien(llamadas.sonando),
				"estado": Copy.t("movi.llama"),
				"cuadro": _cuadro,
				"senal": senal(),
				"bateria": pilas(),
			}
			Pant.llamada(lcd, entra.merged(teclas))
		_:
			var lista := {
				"titulo": _titulo(),
				"indice": _indice(),
				"filas": _filas,
				"elegida": seleccion,
				"primera": primera,
				"vacio": Copy.t("movi.vacio"),
			}
			primera = Pant.lista(lcd, lista.merged(teclas))


## Lo que muestra el reposo: [hora, señal, carga, si hay mensajes sin leer]. Si no cambió, no se repinta.
func _estado_del_reposo() -> Array:
	return [j.hud.reloj.text, senal(), pilas(), bandeja.sin_leer() > 0]


## Las etiquetas de las dos teclas de función, como van en el cristal: [izquierda, derecha]. Si las dos no
## entran en el renglón, la más larga pasa a su forma corta del guion (`movi.*_corta`); recién si no la
## tiene, el cristal la abrevia solo.
func _etiquetas() -> Array:
	var izquierda := tecla
	var derecha := Copy.t("movi.atras")
	match modo:
		"apagado", "encendiendo":
			return ["", ""]
		"reposo":
			derecha = Copy.t("movi.agenda")
		"menu":
			derecha = Copy.t("movi.cerrar")
		"llamada":
			derecha = Copy.t("movi.cortar")
		"viborita":
			izquierda = Copy.t("movi.viborita_otra") if perdio else ""
			derecha = Copy.t("movi.cerrar") if perdio else ""
		"responder":
			if lineas[seleccion][2]:
				izquierda = ""
		"aviso":
			if _marcando > 0.:
				derecha = Copy.t("movi.cortar")
	var tope := Lcd.ANCHO - 2 - Lcd.AIRE_TECLAS
	if not izquierda.is_empty() and Fuente.ancho(izquierda, true) + Fuente.ancho(derecha, true) > tope:
		if Fuente.ancho(izquierda, true) >= Fuente.ancho(derecha, true):
			izquierda = _cortas.get(izquierda, izquierda)
		else:
			derecha = _cortas.get(derecha, derecha)
	return [izquierda, derecha]


## El título de una lista.
func _titulo() -> String:
	match modo:
		"inicio":
			return Copy.t("movi.inicio")
		"salida":
			return Copy.t("movi.salida")
		"agenda":
			return Copy.t("movi.agenda")
		"historial":
			return Copy.t("movi.historial")
		"tono":
			return Copy.t("movi.tono")
		"numeros":
			return Copy.t("movi.numeros")
		"carpeta", "borradores":
			return Copy.t("movi.borradores_corta")
	return cabeza


## El numerito de arriba a la derecha de una lista que sale del menú: su lugar en el menú y la fila elegida.
func _indice() -> String:
	if lineas.is_empty():
		return ""
	var venia := "borradores" if modo == "carpeta" else modo
	var opciones := _menu()
	for i in opciones.size():
		if opciones[i][1] == venia:
			return "%d-%d" % [i + 1, seleccion + 1]
	return ""


# --- Viborita -----------------------------------------------------------------------------------


func _empezar_vibora():
	_azar.randomize()
	var fila := FILAS / 2
	vibora = [Vector2i(7, fila), Vector2i(6, fila), Vector2i(5, fila), Vector2i(4, fila)]
	rumbo = Vector2i.RIGHT
	_proximo = rumbo
	puntos = 0
	perdio = false
	_paso = 0.
	_nueva_comida()


func _nueva_comida():
	var libres := []
	for x in COLUMNAS:
		for y in FILAS:
			if Vector2i(x, y) not in vibora:
				libres.append(Vector2i(x, y))
	comida = libres[_azar.randi_range(0, libres.size() - 1)] if not libres.is_empty() else Vector2i(-1, -1)


## Flechas, o 2 4 6 8 del teclado como en el teléfono: la tecla se hunde y la víbora gira.
func _girar(k: Key) -> bool:
	if not GIROS.has(k):
		return false
	nokio.apretar(GIROS[k][1])
	_rumbear(GIROS[k][0])
	return true


## No se puede dar media vuelta sobre sí misma.
func _rumbear(hacia: Vector2i):
	if not perdio and hacia != -rumbo:
		_proximo = hacia


## Un paso cada tanto; más rápido a medida que come.
func _vibora(dt: float):
	if perdio:
		return
	_paso += dt
	var cadencia := maxf(.075, .17 - puntos * .004)
	if _paso < cadencia:
		return
	_paso = 0.
	avanzar_vibora()


func avanzar_vibora():
	rumbo = _proximo
	var cabeza_nueva: Vector2i = vibora[0] + rumbo
	var afuera := cabeza_nueva.x < 0 or cabeza_nueva.y < 0 or cabeza_nueva.x >= COLUMNAS or cabeza_nueva.y >= FILAS
	if afuera or cabeza_nueva in vibora.slice(0, vibora.size() - 1):
		perdio = true
		if puntos > int(d.datos.get("viborita_record", 0)):
			d.datos.viborita_record = puntos
			d.guardar()
		j.sonido.cuerpo("nokio_choque")
		_repintar()
		return
	vibora.push_front(cabeza_nueva)
	if cabeza_nueva == comida:
		puntos += 1
		j.sonido.cuerpo("nokio_come")
		_nueva_comida()
	else:
		vibora.pop_back()
	# Mientras se juega la luz de fondo no se apaga.
	nokio.lcd.tocar()
	_repintar()
