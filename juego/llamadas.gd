extends Node
## Las llamadas de «Ahora no»: al Nokio de Nico y al fijo de la estación. Es el motor: hace sonar, deja
## atender, anota la perdida y baja el ambiente mientras se habla. Qué se dice del otro lado lo trae el día:
## al atender o al perderse una llamada le llega d.responder("llamada:" + id, 0 o -1), además de las señales.
## La tabla está en bandeja_datos.gd (LLAMADAS). El estado, en datos.llamadas {id: "atendida" | "perdida"}
## y datos.llamadas_hora {id: [día, minutos]}.
## También hace entrar, de a uno, los mensajes que esperaban con el teléfono apagado o sin señal.
const Copy = preload("res://copy.gd")
const Datos = preload("res://bandeja_datos.gd")
const Tramos = preload("res://tramos.gd")
## Segundos que suena cada línea antes de perderse: el Nokio, veinte; el fijo, ocho timbres.
const TIMBRE := {"nokio": 20.0, "fijo": 16.0}
## Cada cuánto vuelve a sonar el tono del Nokio.
const CADENCIA := 1.6
## Lo que baja el ambiente al atender. El silencio es la pieza central de las llamadas.
const SILENCIO_DB := -10.0
## Cada cuánto entra un mensaje de los que esperaban: un timbre por mensaje.
const ENTRADA := 1.2
## Cada cuánto se mira si a una llamada con hora le toca sonar.
const PULSO := .5
signal suena(id: String)
signal atendida(id: String)
signal perdida(id: String)
var j
var d
## La tabla. Una prueba puede poner la suya.
var tabla: Array = Datos.LLAMADAS
## El id de la que está sonando, o "".
var sonando := ""
## Mientras se escucha del otro lado, el tubo ya está descolgado aunque no haya diálogo en pantalla.
var linea_atendida := ""
## El tramo en que empezó a sonar: si cambia, se pierde.
var _fase_sonando := ""
var _resta := 0.0
var _toque := 0.0
var _entrada := 0.0
var _pulso := 0.0
var _ambiente := 0.0
var _callado := false
var _silencio: Tween
var _partida: Dictionary


func montar(juego, director):
	j = juego
	d = director


func _estados() -> Dictionary:
	if not d.datos.get("llamadas") is Dictionary:
		d.datos.llamadas = {}
	return d.datos.llamadas


func fila(id: String) -> Array:
	for f in tabla:
		if f[0] == id:
			return f
	return []


## "" si no sonó o está sonando; "atendida" o "perdida".
func estado(id: String) -> String:
	return str(_estados().get(id, ""))


func linea(id: String) -> String:
	var f := fila(id)
	return "" if f.is_empty() else str(f[4])


## El nombre de quien llama, como lo muestra el aparato.
func quien(id: String) -> String:
	var f := fila(id)
	return d.bandeja.nombre(str(f[3]) if not f.is_empty() else "")


## La línea por la que está sonando algo ahora: "nokio", "fijo" o "".
func sonando_en() -> String:
	return linea(sonando) if sonando != "" else ""


func _puede(cual: String) -> bool:
	# El fijo suena siempre. El Nokio, prendido y con señal: en el fondo no entra nada.
	return cual == "fijo" or (j.celular.prendido() and j.celular.senal() > 0)


## El reloj único (turno.tick): corre también con el Nokio o un papel abierto, y se detiene con la pausa.
func avanzar(dt: float):
	if not d.activo or d.final != "":
		return
	if not is_same(_partida, d.datos):
		reponer(d.datos)
	_entrar_mensajes(dt)
	if sonando != "":
		_sonar(dt)
		return
	if tabla.is_empty():
		return
	_pulso -= dt
	if _pulso > 0.0:
		return
	_pulso = PULSO
	if j.ui.modo != "" or j.lectura != "":
		return
	for f in tabla:
		if f[2] >= 0.0 and f[1] == d.fase and d.segundos >= f[2] and estado(f[0]) == "" and _puede(f[4]):
			_empezar(f[0])
			return


func _entrar_mensajes(dt: float):
	_entrada = maxf(0.0, _entrada - dt)
	if _entrada > 0.0 or d.datos.get("sms_espera", []).is_empty():
		return
	if not (j.celular.prendido() and j.celular.senal() > 0):
		return
	if d.bandeja.entrar_pendiente() != "":
		_entrada = ENTRADA


## Para el día: hace sonar `id` ahora, si la línea puede y no hay otra en curso. Una llamada suena una
## sola vez por partida; con «de_nuevo», una que se perdió vuelve a sonar (el fijo del martes insiste).
func llamar(id: String, de_nuevo := false) -> bool:
	# Al retomar, el paso puede hacer sonar el fijo antes del primer avanzar().
	# Limpiar la partida anterior ahora evita cortar la llamada nueva en ese cuadro.
	if not is_same(_partida, d.datos):
		reponer(d.datos)
	var f := fila(id)
	if f.is_empty():
		push_error("Llamadas: no existe la llamada " + id)
		return false
	if sonando != "" or estado(id) == "atendida" or (estado(id) == "perdida" and not de_nuevo):
		return false
	if not _puede(f[4]):
		return false
	_empezar(id)
	return true


func _empezar(id: String):
	sonando = id
	_fase_sonando = d.fase
	_resta = TIMBRE.get(linea(id), 14.0)
	_toque = 0.0
	if linea(id) == "fijo":
		j.sonido.llamada(j.historia.FIJO)
	else:
		j.hud.aviso("")
		j.hud.aviso(Copy.t("movi.sonando", {"quien": quien(id)}), _resta, 2)
	suena.emit(id)


func _sonar(dt: float):
	# Cambió el tramo: la llamada se pierde sin sonar más.
	if d.fase != _fase_sonando:
		_perder()
		return
	if linea(sonando) == "nokio":
		_toque -= dt
		if _toque <= 0.0:
			_toque = CADENCIA
			j.celular.timbre()
	_resta -= dt
	if _resta <= 0.0:
		_perder()


func _anotar(id: String, valor: String):
	_estados()[id] = valor
	if not d.datos.get("llamadas_hora") is Dictionary:
		d.datos.llamadas_hora = {}
	d.datos.llamadas_hora[id] = [d.dia, int(d.h.minutos)]


func _perder():
	var id := sonando
	sonando = ""
	_anotar(id, "perdida")
	if linea(id) == "fijo":
		j.sonido.descolgar()
	else:
		j.hud.aviso("")
	d.guardar()
	perdida.emit(id)
	d.responder("llamada:" + id, -1)


## Atiende lo que suena por esa línea. El Nokio, con la tecla del celular (celular.abrir pregunta antes de
## abrir el aparato); el fijo, desde su zona, cuando el día lo decide. Devuelve si había algo que atender.
func atender(cual := "nokio") -> bool:
	if sonando == "" or linea(sonando) != cual:
		return false
	var id := sonando
	sonando = ""
	linea_atendida = cual
	_anotar(id, "atendida")
	if cual == "fijo":
		j.sonido.descolgar()
	else:
		j.hud.aviso("")
	j.sonido.cuerpo("clic")
	callar(true)
	d.guardar()
	atendida.emit(id)
	d.responder("llamada:" + id, 0)
	return true


## Corta sin atender lo que suena por esa línea (la tecla de cortar del Nokio): queda como perdida, igual
## que si hubiera sonado hasta el final. Devuelve si había algo sonando.
func rechazar(cual := "nokio") -> bool:
	if sonando == "" or linea(sonando) != cual:
		return false
	_perder()
	return true


## Corta: el ambiente vuelve despacio.
func colgar():
	linea_atendida = ""
	callar(false)
	j.sonido.cuerpo("clic")


## La llamada en la que no habla nadie: se oye respirar por la línea y a los tantos segundos cortan.
func muda(segundos := 4.0):
	callar(true)
	j.sonido.cuerpo("respiracion_telefono")
	await j.temporizador(segundos)
	j.sonido.cuerpo("linea_muerta")
	callar(false)


## El ambiente se aleja mientras dura la llamada (o el mensaje de voz) y vuelve despacio al cortar.
func callar(si: bool):
	var bus := AudioServer.get_bus_index("Ambiente")
	if bus < 0 or si == _callado:
		return
	if _silencio and _silencio.is_valid():
		_silencio.kill()
	if si:
		_ambiente = AudioServer.get_bus_volume_db(bus)
	_callado = si
	var desde := AudioServer.get_bus_volume_db(bus)
	var hasta := _ambiente + (SILENCIO_DB if si else 0.0)
	_silencio = create_tween()
	_silencio.tween_method(func(db: float): AudioServer.set_bus_volume_db(bus, db), desde, hasta, .35 if si else 1.6)


func callado() -> bool:
	return _callado


## Las llamadas al Nokio que no atendió: [texto, quién], de la más nueva a la más vieja.
func perdidas() -> Array:
	var filas := []
	var horas: Dictionary = d.datos.get("llamadas_hora", {})
	for f in tabla:
		if f[4] != "nokio" or estado(f[0]) != "perdida":
			continue
		var h: Array = horas.get(f[0], [0, 0])
		var fecha: String = Tramos.FECHAS[clampi(int(h[0]), 0, Tramos.FECHAS.size() - 1)].left(5)
		var hora := "%02d:%02d" % [int(h[1]) / 60, int(h[1]) % 60]
		var cuando: String = hora if int(h[0]) == d.dia else fecha
		filas.append([int(h[0]) * 1440 + int(h[1]), [quien(f[0]) + "  " + cuando, str(f[3])]])
	filas.sort_custom(func(a, b): return a[0] > b[0])
	var lista := []
	for par in filas:
		lista.append(par[1])
	return lista


## Al cambiar de partida o saltar: nada sonando y el ambiente en su lugar.
func reponer(datos: Dictionary):
	_partida = datos
	if sonando != "" and linea(sonando) == "fijo":
		j.sonido.descolgar()
	sonando = ""
	linea_atendida = ""
	callar(false)
