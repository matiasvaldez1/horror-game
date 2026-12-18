extends Node3D
## Señales del segundo episodio. No abren un objetivo, no toman el control
## de Nico y no usan el motor ni las luces de los clientes del surtidor.
const Copy = preload("res://copy.gd")
const Autos = preload("res://desvio_auto.gd")
# Entre dos mojones, en el borde exterior del carril oeste.
const BANQUINA := Vector3(-9, -.032, -26.78)
const FONDO := Vector3(1.9, .14, 5.94)
const CRUCE := Vector3(32, .7, -17)
const MANANA := ["manana", "pueblo", "regreso"]
const SILENCIO := 36.0
const SERVICIO := Vector3(8.56, 1.25, 2.0)
# Tras la tranquera cerrada, a contramano del Clio. La trompa mira a la huella.
const MANGA := Vector3(133.6, -.09, 29.6)
const CABINA := Vector3(114, 1.44, 35.48)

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
var _bocina := AudioStreamPlayer3D.new()
var _azar := RandomNumberGenerator.new()
var _umbral := 0.0
var _hora_portazo := -1.0
var _salida := -1.0
var _recular := false
var _espia := ""
var _quieto := 0.0
var _visto := 0.0
var extra = preload("res://desvio_terror26.gd").new()
var contexto = preload("res://desvio_sobresaltos.gd").new()
var contragolpe = preload("res://desvio_contragolpe.gd").new()
## Lo que pasa de noche sin que nadie lo mande (aullido, silencios, la llamada muda…).
var espontaneos = preload("res://desvio_espontaneos.gd").new()
var _grasa: MeshInstance3D
var _linea := 0.
var _cuelga := 0.
var _eco := AudioStreamPlayer3D.new()


func montar(juego):
	j = juego
	set_process(false)
	add_child(_eco)
	_eco.bus = j.sonido.canal_de("fijo")
	_eco.position = j.historia.FIJO
	_eco.volume_db = -9.
	_eco.unit_size = 2.
	_eco.max_distance = 6.
	_eco.attenuation_filter_cutoff_hz = 3400.
	_eco.attenuation_filter_db = -24.
	_chata = Autos.armar(j.g, "vial")
	_chata.hide()
	# Es una aparición a distancia. Nunca dejar un obstáculo invisible en la ruta.
	_chata.get_node("Casco").collision_layer = 0
	_chata.get_node("Conductor").show()
	add_child(_chata)
	# El campo jugable termina en x=130.0 La chata queda del otro lado
	# incluso si alguien toma el atajo campo traviesa en vez de la huella.
	for luz in _chata.get_node("Faros").find_children("*", "SpotLight3D", false, false):
		luz.spot_range = 35.0
		luz.spot_angle = 18.0
		luz.rotation.x = -.055
		luz.spot_attenuation = .68
		luz.light_energy = 4.8
	_motor = j.sonido.bucle("inq_f100", _chata, -10, 13)
	_bocina.stream = _dos_toques()
	_bocina.bus = j.sonido.canal_de("bocina")
	_bocina.position = CRUCE
	_bocina.unit_size = 31.0
	_bocina.volume_db = -13.0
	_bocina.max_db = -13.0
	_bocina.max_distance = 125.0
	add_child(_bocina)
	extra.montar(self)
	espontaneos.montar(self)
	_marcar_manubrio()


# Una sola malla en la dirección de la bici de Nico. Dos dedos en la campana
# y un arrastre de grasa sobre el cromado, sin modificar el rodado de los vecinos.
func _marcar_manubrio():
	var bici = j.paseo.bici
	var p = preload("res://personas.gd").Pieza.new()
	var oscuro := "#231e19"
	for huella in [
		[.112, 1.187, -.355, .007, .013, oscuro],
		[.116, 1.1874, -.348, .005, .012, "#413224"],
		[.141, 1.187, -.35, .008, .014, oscuro],
		[.149, 1.1874, -.344, .005, .007, "#513f2e"],
		[.145, 1.1775, -.325, .005, .004, oscuro],
		[.081, 1.1373, -.36, .024, .005, oscuro],
		[.062, 1.1375, -.358, .013, .003, "#413224"],
		[.042, 1.1373, -.36, .005, .003, oscuro],
	]:
		var x: float = huella[0]
		var y: float = huella[1]
		var z: float = huella[2]
		p.forma([[y, huella[3], huella[4], z, x]], huella[5])
	_grasa = p.terminar(bici._direccion, j.gente._material)
	_grasa.position = -bici._direccion.position
	_grasa.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_grasa.hide()


func _primera_vuelta():
	var bici = j.paseo.bici
	if bici.montado and bici._subida >= 1. and not _hecho("grasa"):
		j.desvio.datos.ambiente.grasa = true
		j.hud.aviso(Copy.t("encargo.grasa_timbre"), 3., 0)
	# Cuando sale con el sobre, las dos notas que después va a reconocer en
	# la plaza vienen de la chata real. Si ya se fue nunca suenan en el vacío.
	var pie: Vector3 = j.nico.position
	if (
		etapa == "pueblo"
		and _chata.visible
		and not _saliendo
		and pie.z <= -4.15
		and pie.distance_squared_to(bici.ORIGEN) <= 100.
	):
		_llamar_desde_la_chata()


func _llamar_desde_la_chata():
	if _hecho("llamado"):
		return
	_bocina.position = _chata.position + Vector3.UP
	_bocina.play()
	j.hud.rotular("bocina", _bocina.position)
	j.desvio.datos.ambiente.llamado = true


func falsa_calma(dt: float, segundos: float):
	if etapa == "salida" and not j.pausa:
		contragolpe.avanzar(self, dt, segundos)


func fase(id: String, retoma := false):
	contragolpe.limpiar()
	if _espia != "":
		# El director monta al siguiente cliente antes de cambiar el ambiente.
		if id not in ["vial", "cartel", "amenaza", "decision", "salida"]:
			j.gente.ocultar("hombre")
		_espia = ""
	if is_instance_valid(testigo) and id not in ["decision", "salida"]:
		_motor_azul.stop()
		testigo.hide()
		testigo.queue_free()
		testigo = null
	contexto.reiniciar()
	_linea = 0.
	_cuelga = 0.
	_eco.stop()
	set_process(false)
	etapa = id
	extra.fase(id)
	espontaneos.fase(id)
	_tiempo = 0.0
	_bocina.stop()
	_bocina.position = CRUCE
	_grasa.visible = id != ""
	if id == "":
		_guardar_chata()
		_silencio = 0.0
		return
	if not j.desvio.datos.has("ambiente"):
		j.desvio.datos.ambiente = {}
	if id in ["familia", "clio"] and not j.desvio.datos.has("observado_en"):
		j.desvio.datos.observado_en = "familia" if id == "familia" and _azar.randf() < .45 else "clio"
	# Puede volver al menú con el sobre recién levantado, antes de salir.
	# Al restaurar, el paseo ya se cargó pero el objetivo aún no se asignó.
	if id == "manana" or (id == "pueblo" and retoma and j.paseo.estado == "llevando"):
		_guardar_chata()
		_silencio = 0.0
		if not _hecho("chata") and not _hecho("llamado"):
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
	if id == "buscar":
		# La chata ya está ahí cuando Nico dobla. Si la descubre antes, puede
		# verla a oscuras y alcanzar a ver cerrarse la puerta con el relámpago.
		_hora_portazo = -1.0
		_salida = -1.0
		_recular = false
		_umbral = _azar.randf_range(85.0, 91.0)
		if not _hecho("faros"):
			_chata.position = MANGA
			_chata.rotation.y = PI / 2.0
			_chata.get_node("Puerta").rotation.y = 0.0 if j.desvio.datos.has("ruido") else -.94
			_chata.show()
	elif id in ["familia", "matrimonio"]:
		_umbral = _azar.randf_range(9.0, 19.0)


func _hecho(id: String) -> bool:
	return j.desvio.datos.ambiente.has(id)


func _marcar(id: String):
	# Persiste con el próximo objetivo, sin forzar guardados en plena acción.
	j.desvio.datos.ambiente[id] = true
	_silencio = SILENCIO
	contexto.registrar(self, id)


func _guardar_chata():
	_chata.hide()
	_chata.get_node("Puerta").rotation.y = 0.0
	_chata.get_node("Faros").hide()
	_chata.get_node("Balizas").hide()
	_saliendo = false
	_velocidad = 0.0
	_motor.unit_size = 13.0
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
		# Si Nico la descubrió antes de hablar con Sergio, la bocina
		# lo alcanza al darse vuelta, no después de que se fue.
		if j.desvio.activo and distancia < 39.:
			_llamar_desde_la_chata()
		_saliendo = true
		_motor.pitch_scale = .74
		_motor.play()
		_marcar("chata")


# La pared opaca de la izquierda tapa la entrada y la salida del observador.
# El actor no es un segundo cliente ni debe capturar el rayo de interacción.
func al_cobrar():
	if etapa != j.desvio.datos.get("observado_en", "") or _hecho("espia"):
		return
	if absf(j.nico.position.x) >= 5. or j.nico.position.z < .5:
		return
	_marcar("espia")
	_espia = "llega"
	_quieto = 0.
	_visto = 0.
	j.gente.ubicar("hombre", Vector3(-3.65, 0, -4.67), PI / 2)
	j.gente.andar("hombre", [Vector3(-1.82, 0, -4.54)], 1.25, .25)
	j.gente._actores.hombre.area.collision_layer = 0


func _observar(dt: float):
	if j.gente.en_camino("hombre"):
		return
	if _espia == "sale":
		j.gente.ocultar("hombre")
		_espia = ""
		return
	if _espia == "llega":
		_espia = "mira"
		j.gente.mirar("hombre", j.nico.cam)
		j.gente.gesto("hombre", "ver_detras")
	_quieto += dt
	var ojos := Vector3(-1.82, 1.58, -4.54)
	# En la caja el volumen de colisión del monitor puede tapar el rayo
	# aunque el jugador vea la cara por encima del tubo.
	var cam: Camera3D = j.nico.cam
	var en_caja := cam.global_position.distance_to(Vector3(.3, 1.6, 3.6)) < 1.8
	var de_frente := -cam.global_basis.z.dot(cam.global_position.direction_to(ojos)) > .93
	if de_frente and (en_caja or j.inquietud._a_la_vista(ojos, 13.)):
		_visto += dt
		if _visto >= .3 and not _hecho("espia_visto"):
			j.desvio.datos.ambiente.espia_visto = true
			contexto.registrar(self, "espia_visto")
	elif _quieto >= 4. and _visto < .12 and not _hecho("llamo_vidrio") and j.interior(j.nico.position):
		j.desvio.datos.ambiente.llamo_vidrio = true
		j.sonido.play_fx("nudillos", ojos).unit_size = 9.
	if _visto < .62 and _quieto < 13. and j.nico.position.distance_to(ojos) > 3.4:
		return
	_espia = "sale"
	j.gente.mirar("hombre", null)
	j.gente.andar("hombre", [Vector3(-5.55, 0, -4.8), Vector3(-5.75, 0, -3.2)], 2.2, 0.)
	j.gente._actores.hombre.area.collision_layer = 0


func eco_disponible() -> bool:
	return etapa == "turno" and _linea > 0.


func atender_eco() -> bool:
	if not eco_disponible():
		return false
	_linea = 0.
	_marcar("eco")
	j.sonido.play_fx("clic", _eco.position)
	var radio = j.sonido.radio
	var i: int = radio.actual() if radio and radio.encendida and radio.nivel > .05 else -1
	if i >= 0 and radio.fuentes[i].playing:
		var fuente: AudioStreamPlayer3D = radio.fuentes[i]
		_eco.stream = fuente.stream
		_eco.play(fposmod(fuente.get_playback_position() - .37, _eco.stream.get_length()))
		j.hud.aviso(Copy.t("llamada_extrana.radio_repetida"), 4.)
	else:
		j.sonido.play_fx("respiracion", _eco.position)
		j.hud.aviso(Copy.t("llamada_extrana.respiracion"), 4.)
	set_process(true)
	_cuelga = 3.6
	return true


# La señal de radio es un loop. Al abrir la libreta, el director deja de avanzar
# pero la señal sigue sonando, así que cortar el tubo al empezar otra interacción.
func _process(_dt: float):
	if not j.pausa and (j.ui.modo != "" or j.lectura != ""):
		_cuelga = 0.
		_eco.stop()
		set_process(false)


func avanzar(dt: float):
	if etapa == "" or j.pausa:
		return
	extra.avanzar(dt)
	contexto.animar(j, dt)
	espontaneos.avanzar(dt)
	if _cuelga > 0.:
		_cuelga -= dt
		if _cuelga <= 0.:
			_eco.stop()
			set_process(false)
			j.sonido.play_fx("clic", _eco.position)
	_linea = maxf(0., _linea - dt)
	if is_instance_valid(testigo):
		_vuelta(dt)
	if j.lectura != "" or j.ui.modo != "":
		return
	if _espia != "":
		_observar(dt)
	_tiempo += dt
	_silencio = maxf(0, _silencio - dt)
	if etapa == "buscar":
		_cantera(dt)
		return
	if etapa == "clio" and j.desvio.paso == "cargando":
		# El reloj de la carga sobrevive al guardado. Reservar el primer plano
		# sonoro para el aviso de la curva, incluso si veníamos de otro indicio.
		if not _hecho("bocina") and j.desvio.demora <= 4.0:
			j.clima.silencio(1.5)
			_bocina.play()
			j.hud.rotular("bocina", CRUCE)
			_marcar("bocina")
		return
	if etapa in MANANA and j.desvio.activo:
		_primera_vuelta()
	if _chata.visible:
		_banquina(dt)
		return
	if etapa == "turno" and j.desvio.vida and j.desvio.vida.atiende("vec_cliente"):
		return
	contexto.avanzar(self, dt)
	contexto.compensar(self, dt)
	if _silencio > 0 or j.tareas.frotando or j.nico.velocidad_bici > 0 or j.nico.sentado:
		return
	var pie: Vector3 = j.nico.position
	match etapa:
		"turno":
			# Un solo ring. Quien esté en el fondo lo puede confundir con la caja.
			if _tiempo < 18 or _hecho("timbre"):
				return
			var fijo: Vector3 = j.historia.FIJO
			if pie.distance_to(fijo) < 10 and (pie.distance_to(fijo) > 2.1 or _tiempo > 26):
				j.sonido.play_fx("inq_timbre_uno", fijo)
				_linea = 16.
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
		"familia", "matrimonio":
			# Una sola vez, en el depósito o al pasar junto a la caja. El ruido
			# viene de la puerta de servicio a espaldas de quien atiende.
			if _tiempo < _umbral or _hecho("servicio") or j.desvio.elenco.estado != "espera":
				return
			if j.interior(pie) and pie.distance_to(SERVICIO) < 8.0 and not j.nico.cam.is_position_in_frustum(SERVICIO):
				var abierta: bool = j.edificio.puertas.servicio.abierta
				j.sonido.play_fx("inq_ripio" if abierta else "golpes", SERVICIO)
				_marcar("servicio")
		"clio", "ruben":
			# Los pasos vienen de atrás del shop mientras el cliente espera adelante.
			if etapa == "clio" and not _hecho("bocina"):
				return
			if _tiempo < 14 or _hecho("ripio") or j.desvio.elenco.estado != "espera":
				return
			if j.interior(pie) and pie.distance_to(FONDO) < 5.3:
				j.sonido.play_fx("inq_ripio", FONDO)
				_marcar("ripio")


# La bocina de paso es larga y tiene Doppler. Ésta es una señal entre
# vehículos parados: dos notas de la misma bocina, con la segunda más corta.
func _dos_toques() -> AudioStreamWAV:
	var tono := AudioStreamWAV.new()
	tono.mix_rate = 16000
	tono.format = AudioStreamWAV.FORMAT_16_BITS
	var pcm := PackedByteArray()
	pcm.resize(2 * int(tono.mix_rate * .72))
	for i in pcm.size() / 2:
		var t := float(i) / tono.mix_rate
		var largo := .2 if t < .39 else .154
		if t >= .39:
			t -= .39
		var volumen := smoothstep(0.0, .015, t) * (1.0 - smoothstep(largo, largo + .13, t))
		var onda := sin(TAU * 396 * t) + .78 * sin(TAU * 498 * t) + .28 * sin(TAU * 792 * t)
		pcm.encode_s16(2 * i, int(12500 * onda * volumen))
	tono.data = pcm
	return tono


func _cantera(dt: float):
	if not _chata.visible:
		return
	var pie: Vector3 = j.nico.position
	if j.desvio.paso == "regresar":
		_retirada(dt, pie)
		return
	if absf(pie.z - 33.0) > 8.0 or pie.x < _umbral:
		return
	# Los dos nombres siguen en la raíz por compatibilidad con la 2.1.0
	if not j.desvio.datos.has("ruido"):
		j.desvio.datos.ruido = true
		_hora_portazo = _tiempo
		var golpe = j.sonido.play_fx("portazo", MANGA + Vector3.UP)
		golpe.unit_size = 24.0
		golpe.max_distance = 105.0
		j.clima.relampago(true)
	if _hora_portazo >= 0.0:
		var t := _tiempo - _hora_portazo
		_chata.get_node("Puerta").rotation.y = -.94 * (1.0 - smoothstep(0.0, .16, t))
		if t < 2.8:
			return
		_hora_portazo = -1.0
	if pie.x >= 98.0 and not j.desvio.datos.has("pasos"):
		j.desvio.datos.pasos = true
		var lado := -1.0 if _azar.randf() < .5 else 1.0
		j.sonido.play_fx("pasos_afuera", Vector3(pie.x - 7.0, .17, 33.0 + 3.95 * lado))
		j.sonido.tension("tension_pulso", .9)


func _retirada(dt: float, pie: Vector3):
	# También se sale por acá cuando Nico ya llamó desde el shop. Soltar
	# el teléfono sólo arma la escena. El movimiento de Nico la dispara.
	if _salida < 0.0:
		if j.lectura != "":
			return
		if j.desvio.ruta and j.desvio.ruta.casilla.ocupada(pie):
			return
		if pie.distance_to(CABINA) < 5.5:
			return
		_salida = 0.0
		_chata.get_node("Puerta").rotation.y = 0.0
		_chata.get_node("Faros").show()
		# Encima de la tranquera se distingue la barra ámbar del techo.
		_chata.get_node("Balizas").show()
		_motor.pitch_scale = .84
		_motor.unit_size = 21.0
		_motor.play()
		_marcar("faros")
		return
	_salida += dt
	# Si vuelve la cabeza, el conductor lo ve y recula en seguida. Quien no
	# se dé vuelta igual escucha cómo se aleja el motor detrás del alambrado.
	if not _recular:
		if _salida < .72:
			return
		if _salida < 3.6 and not j.nico.cam.is_position_in_frustum(MANGA + Vector3.UP):
			return
		_recular = true
		_salida = 0.0
	var falta := 154.0 - _chata.position.x
	if falta <= .01:
		if _motor.playing:
			_motor.stop()
		# No desvanecer la carrocería frente al jugador que se quedó mirando.
		if not j.nico.cam.is_position_in_frustum(_chata.position + Vector3.UP):
			_guardar_chata()
		return
	var meta := minf(6.0, sqrt(2.0 * 4.8 * falta))
	_velocidad = move_toward(_velocidad, meta, 4.8 * dt)
	var avance := minf(falta, _velocidad * dt)
	_chata.position.x += avance
	for rueda in _chata.get_node("Ruedas").get_children():
		rueda.rotate_x(avance / .313)
	_motor.pitch_scale = .84 + _velocidad * .044
	if _salida >= 1.5:
		_chata.get_node("Balizas").hide()
		_chata.get_node("Faros").hide()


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
		var t := minf(1.0, _regreso / 6.0)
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


func texto26(id: String) -> String:
	return extra.texto(id)


func accion26(id: String) -> bool:
	return extra.accion(id)


func aviso26():
	extra.aviso()
