extends Node3D
## Detalles opcionales del segundo episodio. No abren un objetivo, no toman el control
## de Nico y no usan el motor ni las luces de los clientes del surtidor.
const Autos = preload("res://desvio_auto.gd")
# Entre dos mojones, en el borde exterior del carril oeste.
const BANQUINA := Vector3(-9, -.032, -26.78)
const FONDO := Vector3(1.9, .14, 5.94)
const CRUCE := Vector3(32, .7, -17)
const MANANA := ["manana", "pueblo", "regreso"]
const SILENCIO := 36.0

var j
var etapa := ""
var _tiempo := 0.0
var _silencio := 0.0
var _chata: Node3D
var _motor: AudioStreamPlayer3D
var _vista := false
var _sin_mirar := 0.0
var _espera := 0.0
var _saliendo := false
var _velocidad := 0.0
var _mirar_en := 0.0


func montar(juego):
	j = juego
	_chata = Autos.armar(j.g, "vial")
	_chata.hide()
	# Es una aparición a distancia. Nunca dejar un obstáculo invisible en la ruta.
	_chata.get_node("Casco").collision_layer = 0
	_chata.get_node("Conductor").show()
	add_child(_chata)
	_motor = j.sonido.bucle("inq_f100", _chata, -10, 13)


func fase(id: String, retoma := false):
	if is_instance_valid(testigo) and id not in ["decision", "salida"]:
		_motor_azul.stop()
		testigo.hide()
		testigo.queue_free()
		testigo = null
	etapa = id
	_tiempo = 0.0
	if id == "":
		_guardar_chata()
		_silencio = 0.0
		return
	if not j.desvio.datos.has("ambiente"):
		j.desvio.datos.ambiente = {}
	if id == "manana":
		_guardar_chata()
		_silencio = 0.0
		if not _hecho("chata"):
			# Se arma bajo el relato de la mañana, antes de que se vea el mundo.
			_chata.position = BANQUINA
			_chata.rotation.y = PI / 2.0
			_chata.show()
			_vista = false
			_sin_mirar = 0.0
			_espera = 0.0
			_mirar_en = 0.0
	elif id not in MANANA or retoma:
		_guardar_chata()


func _hecho(id: String) -> bool:
	return j.desvio.datos.ambiente.has(id)


func _marcar(id: String):
	# Persiste con el próximo objetivo, sin forzar guardados en plena acción.
	j.desvio.datos.ambiente[id] = true
	_silencio = SILENCIO


func _guardar_chata():
	_chata.hide()
	_saliendo = false
	_velocidad = 0.0
	_motor.stop()


func _banquina(dt: float):
	if _saliendo:
		_velocidad = move_toward(_velocidad, 16.0, 4.4 * dt)
		var avance := _velocidad * dt
		_chata.position.x -= avance
		_motor.pitch_scale = .74 + _velocidad * .026
		for rueda in _chata.get_node("Ruedas").get_children():
			rueda.rotate_x(-avance / .313)
		if _chata.position.x < -164.0:
			_guardar_chata()
		return
	_espera += dt
	_mirar_en -= dt
	if _mirar_en <= 0.0:
		_mirar_en = .12
		if j.inquietud._a_la_vista(BANQUINA + Vector3.UP * 1.3, 54.0):
			_vista = true
			_sin_mirar = 0.0
		elif _vista:
			_sin_mirar += .12
	# Se queda si la miramos. Si la perdemos de vista, alcanzamos a verla arrancar
	# al volvernos. También sale si Nico se acerca en bici o se aleja hacia el pueblo.
	var distancia: float = j.nico.position.distance_to(BANQUINA)
	if distancia < 18.0 or distancia > 51.0 or (_espera > 4.0 and _sin_mirar >= .75):
		_saliendo = true
		_motor.pitch_scale = .74
		_motor.play()
		_marcar("chata")


func avanzar(dt: float):
	if etapa == "" or j.pausa:
		return
	if is_instance_valid(testigo):
		_vuelta(dt)
	if j.lectura != "" or j.ui.modo != "":
		return
	_tiempo += dt
	_silencio = maxf(0, _silencio - dt)
	if _chata.visible:
		_banquina(dt)
		return
	if _silencio > 0 or j.tareas.frotando or j.nico.velocidad_bici > 0 or j.nico.sentado:
		return
	var pie: Vector3 = j.nico.position
	match etapa:
		"turno":
			# Un solo ring. Quien esté en el fondo lo puede confundir con la caja.
			if _tiempo < 18 or _hecho("timbre"):
				return
			var fijo: Vector3 = j.historia.FIJO
			if pie.distance_to(fijo) < 10 and pie.distance_to(fijo) > 2.1:
				j.sonido.play_fx("inq_timbre_uno", fijo)
				_marcar("timbre")
		"relevo":
			# Esperar a que la camioneta se haya ido. No quitarle la pelota al perro.
			if _tiempo < 14 or _hecho("perro") or j.desvio.elenco.estado != "":
				return
			var p = j.perro
			if not p.visible_en_historia or p._modo != "libre" or p.estado != "pasear" or p._en_boca or p._caricia > 0:
				return
			if pie.distance_to(p.raiz.position) < 16.0 and not j.interior(pie):
				p.ladrar_hacia(CRUCE, 1)
				_marcar("perro")
		"clio", "ruben":
			# Los pasos vienen de atrás del shop mientras el cliente espera adelante.
			if _tiempo < 14 or _hecho("ripio") or j.desvio.elenco.estado != "espera":
				return
			if j.interior(pie) and pie.distance_to(FONDO) < 5.3:
				j.sonido.play_fx("inq_ripio", FONDO)
				_marcar("ripio")


# El testigo que dimos por perdido dobla desde el carril de vuelta. Frena en
# la banquina, sin entrar en la trayectoria de la camioneta que sale del shop.
var testigo: Node3D
var _regreso := 0.0
var _motor_azul: AudioStreamPlayer3D
var _trayecto: Curve3D


func volver():
	if is_instance_valid(testigo):
		return
	testigo = Autos.armar(j.g, "aviso")
	add_child(testigo)
	testigo.get_node("Conductor").show()
	testigo.get_node("Faros").show()
	testigo.get_node("Casco").collision_layer = 0
	_trayecto = Curve3D.new()
	_trayecto.add_point(Vector3(55, 0, -24.4), Vector3.ZERO, Vector3(-16, 0, 0))
	_trayecto.add_point(Vector3(7, 0, -24.4), Vector3(8, 0, 0), Vector3(-8, 0, 0))
	_trayecto.add_point(Vector3(-5, 0, -18.4), Vector3(0, 0, -4))
	testigo.transform = _trayecto.sample_baked_with_rotation(0)
	_motor_azul = j.sonido.motor_visita(testigo, false)
	_motor_azul.play()
	_regreso = 0.0


func _vuelta(dt: float):
	var antes := _regreso
	_regreso += dt
	if antes < 6.0:
		var t := minf(1.0, _regreso / 6.)
		var metros := _trayecto.get_baked_length() * (1.0 - pow(1.0 - t, 1.6))
		var pos := testigo.position
		testigo.transform = _trayecto.sample_baked_with_rotation(metros, true)
		var avance := pos.distance_to(testigo.position)
		for rueda in testigo.get_node("Ruedas").get_children():
			rueda.rotate_x(-avance / .313)
		j.sonido.acelerar_visita(_motor_azul, avance / maxf(dt, .001), false)
		if t >= 1.0:
			_motor_azul.stop()
	for instante in [5.5, 6.1]:
		if antes < instante and _regreso >= instante:
			j.sonido.play_fx("bocina", testigo.position + Vector3.UP)
	testigo.get_node("Balizas").visible = _regreso > 6.0 and fmod(_regreso, .94) < .46
