extends CanvasLayer
## El mundo avanza por etapas. La cinta sólo avanza cuando termina cada una.
const CRT = preload("res://menu_crt.gd")
const Copy = preload("res://copy.gd")
var base := ColorRect.new()
var linea := ColorRect.new()
var rotulo: Label
var porcentaje: Label
var piloto := ColorRect.new()
var etapa := ""
var fraccion := 0.
var _desde := 0
## Cuánto trabajo de CPU acumular antes de devolver el control a la ventana.
const PRESUPUESTO_US := 12000


func _ready():
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	base.color = Color("#030806")
	add_child(base)
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var centro := Control.new()
	base.add_child(centro)
	centro.size = Vector2(304, 116)
	centro.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
	CRT.texto(centro, Copy.t("portada.marca"), 0, 0, 56)
	var guia := ColorRect.new()
	guia.position = Vector2(2, 78)
	guia.size = Vector2(300, 2)
	guia.color = Color("#24352e")
	centro.add_child(guia)
	linea.position = guia.position
	linea.color = CRT.TINTA
	centro.add_child(linea)
	rotulo = CRT.texto(centro, "", 2, 96, 15)
	rotulo.modulate = Color("#b4c8bd")
	porcentaje = CRT.texto(centro, "", 243, 96, 15)
	porcentaje.custom_minimum_size.x = 59
	porcentaje.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	piloto.color = Color("#eb594f")
	piloto.size = Vector2(5, 5)
	piloto.position = Vector2(297, 7)
	centro.add_child(piloto)
	_desde = Time.get_ticks_usec()


func _process(_delta):
	piloto.modulate.a = .65 + .35 * sin(Time.get_ticks_msec() * .005)


func avance(valor: float):
	fraccion = clampf(valor, fraccion, 1.)
	linea.size = Vector2(300 * fraccion, 2)
	porcentaje.text = "%d%%" % floori(fraccion * 100.)


func paso(valor: float):
	avance(valor)
	if Time.get_ticks_usec() - _desde >= PRESUPUESTO_US:
		await get_tree().process_frame
		_desde = Time.get_ticks_usec()


func fallo():
	set_process(false)
	porcentaje.hide()
	rotulo.text = Copy.t("carga.error")


func tramo(texto: String, valor: float):
	etapa = texto
	rotulo.text = texto
	avance(valor)
	await RenderingServer.frame_post_draw
	await get_tree().process_frame
	_desde = Time.get_ticks_usec()


func cerrar():
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fundido := create_tween()
	fundido.tween_property(base, "modulate:a", 0., .18)
	fundido.tween_callback(queue_free)
