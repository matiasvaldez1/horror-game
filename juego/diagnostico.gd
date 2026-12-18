extends Node
## Sólo con -- --rendimiento. Mide reloj real, incluso con el juego pausado
## o el delta recortado. No registra posiciones, entradas ni la partida.
var archivo: FileAccess
var anterior := 0
var desde := 0
var peor := 0
var lentos := 0
var cuadros := 0
var pico := ""
var equipo: PackedStringArray


func _ready():
	process_mode = PROCESS_MODE_ALWAYS
	archivo = FileAccess.open("user://rendimiento.csv", FileAccess.WRITE)
	if not archivo:
		push_warning("No se pudo crear rendimiento.csv")
		queue_free()
		return
	equipo = PackedStringArray(
		[
			OS.get_name(),
			RenderingServer.get_video_adapter_name(),
			ProjectSettings.get_setting("application/config/version")
		]
	)
	archivo.store_csv_line(
		["desde_ms", "hasta_ms", "cuadros", "desde_50ms", "peor_ms", "situacion_del_pico", "sistema", "gpu", "version"]
	)
	desde = Time.get_ticks_usec()
	anterior = desde


func _situacion() -> String:
	var j := get_tree().current_scene
	if not j or not j.has_method("abrir_carga"):
		return "inicio"
	if j.carga:
		return "carga %d%%" % floori(j.carga.fraccion * 100.)
	var s: String = j.ajustes.valores.calidad
	if j.pausa:
		return s + " pausa"
	if j.desvio.activo:
		s += " " + j.desvio.fase + "/" + j.desvio.paso
	if j.paseo.bici.montado:
		s += " bici"
	if j.objetos.mano:
		s += " objeto"
	if j.clima.destello > .01:
		s += " rayo"
	return s


func _process(_dt: float):
	var ahora := Time.get_ticks_usec()
	var intervalo := ahora - anterior
	anterior = ahora
	cuadros += 1
	if intervalo >= 50000:
		lentos += 1
	if intervalo > peor:
		peor = intervalo
		pico = _situacion()
	if ahora - desde >= 2000000 or intervalo >= 250000:
		_volcar()


func _volcar():
	if not archivo or not cuadros:
		return
	var fila := PackedStringArray(
		[str(desde / 1000), str(anterior / 1000), str(cuadros), str(lentos), "%.2f" % (peor / 1000.), pico]
	)
	archivo.store_csv_line(fila + equipo)
	archivo.flush()
	cuadros = 0
	lentos = 0
	peor = 0
	desde = anterior


func _exit_tree():
	_volcar()
