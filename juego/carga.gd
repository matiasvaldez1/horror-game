extends CanvasLayer
## El mundo avanza por etapas. La línea sólo avanza cuando termina cada una.
## Negro, el nombre en chico al centro, una raya fina que se llena y qué se está preparando.
const Estilo = preload("res://menu_estilo.gd")
const Copy = preload("res://copy.gd")
var base := ColorRect.new()
var linea := ColorRect.new()
var rotulo: Label
var porcentaje: Label
var etapa := ""
var fraccion := 0.
var _desde := 0
## Cuánto trabajo de CPU acumular antes de devolver el control a la ventana.
const PRESUPUESTO_US := 12000
const ANCHO := 240.0
## TN_MEDIR_SOMBREADORES=1 (o TN_MEDIR_CARGA=1, que no muestra de a una las muestras del precalentado):
## una línea por tramo y por paso grande, con los ms desde el arranque.
static var medir := OS.has_environment("TN_MEDIR_SOMBREADORES") or OS.has_environment("TN_MEDIR_CARGA")
var _anotado := -1.0
var _cuadro := 0


func _ready():
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	base.color = Estilo.NEGRO
	add_child(base)
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var centro := Control.new()
	base.add_child(centro)
	centro.size = Vector2(ANCHO, 96)
	centro.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
	var marca := Estilo.texto(centro, Copy.t("portada.marca"), 0, 0, 24, Estilo.HUESO, Estilo.serif(500, 7))
	# El aire entre letras también queda después de la última: se corre la mitad para centrar lo que se ve.
	marca.position.x = 4
	marca.size.x = ANCHO
	marca.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var guia := ColorRect.new()
	guia.position = Vector2(0, 52)
	guia.size = Vector2(ANCHO, 1)
	guia.color = Color(Estilo.TENUE, .25)
	centro.add_child(guia)
	linea.position = guia.position
	linea.color = Color(Estilo.HUESO, .8)
	centro.add_child(linea)
	rotulo = Estilo.texto(centro, "", 0, 62, 13, Estilo.TENUE, Estilo.LETRA)
	porcentaje = Estilo.texto(centro, "", ANCHO - 60, 62, 13, Estilo.TENUE, Estilo.LETRA)
	porcentaje.custom_minimum_size.x = 60
	porcentaje.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_desde = Time.get_ticks_usec()
	if medir and OS.has_environment("TN_MEDIR_CUADROS"):
		_cuadro = Time.get_ticks_usec()
		RenderingServer.frame_post_draw.connect(_anotar_cuadro)


## Con TN_MEDIR_CUADROS además: «CUADRO\t<ms>\t<lo que duró>» por cada cuadro dibujado detrás de la carga.
func _anotar_cuadro():
	var t := Time.get_ticks_usec()
	print("CUADRO\t%d\t%.1f" % [t / 1000, (t - _cuadro) / 1000.0])
	_cuadro = t


func avance(valor: float):
	fraccion = clampf(valor, fraccion, 1.)
	linea.size = Vector2(ANCHO * fraccion, 1)
	porcentaje.text = "%d%%" % floori(fraccion * 100.)


## «CARGA\t<ms>\t<valor>\t<etapa>». El valor es la fracción de la línea, o un guion en un bloque sin ella.
static func anotar(etapa: String, valor := -1.0):
	if medir:
		print("CARGA\t%d\t%s\t%s" % [Time.get_ticks_msec(), "-" if valor < 0.0 else "%.3f" % valor, etapa])


func paso(valor: float):
	avance(valor)
	if medir and valor - _anotado >= .01:
		_anotado = valor
		anotar(etapa, valor)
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
	_anotado = valor
	anotar(texto, valor)
	await RenderingServer.frame_post_draw
	await get_tree().process_frame
	_desde = Time.get_ticks_usec()


func cerrar():
	anotar("lista")
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fundido := create_tween()
	fundido.tween_property(base, "modulate:a", 0., .18)
	fundido.tween_callback(queue_free)
