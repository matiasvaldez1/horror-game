extends Node
## Each WAV is generated from herramientas/sonidos.mjs.
## Keep this node in the same viewport as Nico's camera for positional audio.

const GAIN := {
	"vidrio": -10.0,
	"chapa": -9.0,
	"madera": -9.0,
	"caja": -7.0,
	"mate": -12.0,
	"fijo": -12.0,
	"cafe": -11.0,
	"surtidor": -9.0,
	"papel": -12.0,
	"alarma": -18.0,
	"clic": -10.0,
	"motor": -8.0,
	"portazo": -6.0,
	"guardar": -17.0,
	"tecla": -16.0,
	"sms": -16.0,
	"timbre": -12.0,
	"nudillos": -7.0,
	"golpes": -8.0,
	"llenar": -7.5,
	"rotura_vidrio": -6.0,
	"agarrar": -16.0,
	"soltar": -13.0,
	"tirar": -14.0,
	"cebar": -11.0,
	"sorbo": -12.0,
	"sorbo_fin": -11.0,
	"yerba": -12.0,
	"sacudir": -12.0,
	"bombilla": -13.0,
	"enjuagar": -10.0,
	"vaciar": -9.0,
	"golpe_tension": -9.0,
	"revelacion": -10.0,
	"latido_rapido": -10.0,
	"respiracion": -8.0,
	"silencio_corte": -11.0,
	"puerta_tension": -4.0,
	"pasos_afuera": -6.0,
	"bolsa": -11.0,
	"tapa": -6.0,
	"gato": -9.0,
	"trapear": -13.0,
	"barrer": -13.0,
	"estante": -10.0,
	"frotar": -15.0,
	"varilla": -11.0,
	"rafaga": -9.0,
	"perro": -10.0,
	"bocina": -9.0,
	"persiana": -8.0,
	"compresor": -13.0,
	# Clima (clima.gd): truenos, viento, silbidos y chapa floja.
	"clima_trueno_cerca0": -2.0,
	"clima_trueno_cerca1": -2.0,
	"clima_trueno_lejos0": -7.0,
	"clima_trueno_lejos1": -7.0,
	"clima_trueno_lejos2": -7.0,
	"clima_viento": -16.0,
	"clima_viento_adentro": -22.0,
	"clima_silbido": -15.0,
	"clima_chapa": -9.0,
	"perro_ladrido0": -5.0,
	"perro_ladrido1": -5.0,
	"perro_ladrido_corto": -9.0,
	"perro_lejos": -13.0,
	"perro_gemido": -13.0,
	"perro_grunido": -9.0,
	"perro_jadeo": -19.0,
	"perro_collar": -21.0,
	"perro_pata0": -22.0,
	"perro_pata1": -22.0,
	"perro_pata2": -22.0,
	"perro_pata3": -22.0,
	"perro_pique": -12.0,
	"perro_sacudida": -13.0,
	# Chiquito (0.7): variantes de ladrido, voces chicas y ruidos de cerca. Igualados por RMS con los de arriba.
	"perro_ladrido2": -5.0,
	"perro_ladrido3": -5.5,
	"perro_ladrido_grave0": -4.0,
	"perro_ladrido_grave1": -4.5,
	"perro_ladrido_juego0": -9.5,
	"perro_ladrido_juego1": -9.5,
	"perro_ladrido_juego2": -10.0,
	"perro_lejos1": -13.0,
	"perro_grunido1": -10.5,
	"perro_gemido1": -14.5,
	"perro_gemido2": -14.5,
	"perro_sacudida1": -13.0,
	"perro_contento0": -16.0,
	"perro_contento1": -16.0,
	"perro_cola0": -12.0,
	"perro_cola1": -12.0,
	"perro_olfateo0": -15.0,
	"perro_olfateo1": -15.0,
	"perro_lamida0": -17.0,
	"perro_lamida1": -17.0,
	"perro_agua": -14.0,
	"perro_suspiro": -15.0,
	"perro_ronquido": -18.0,
	# Pava: hervor a borbotones, chirrido en el anafe y pava seca.
	"pava_borbotones": -12.0,
	"pava_chirrido": -13.0,
	"pava_seca": -15.0,
	# Mostrador: puerta de la heladera y cajón de la caja.
	"mostrador_heladera_abre": -12.0,
	"mostrador_heladera_cierra": -10.0,
	"mostrador_cajon": -9.0,
	# Mate: sorbos por la bombilla y el chupido del mate vacío.
	"mate_sorbo0": -13.0,
	"mate_sorbo1": -13.0,
	"mate_sorbo2": -13.0,
	"mate_sorbo3": -13.0,
	"mate_vacio": -11.0,
	# Utilería (utileria.gd): la cadena del inodoro.
	"int_cadena": -11.0,
	# Inquietud (inquietud.gd): la F-100, la radio con otra voz, el fijo que corta, el ripio, el agua y la bisagra.
	"inq_f100": -9.0,
	"inq_radio_hora": -8.0,
	"inq_timbre_uno": -12.0,
	"inq_ripio": -4.0,
	"inq_agua": -13.0,
	"inq_bisagra": -12.0,
	# Neón de la vidriera (luces.gd): zumbido en bucle y el chisporroteo del tramo que falla.
	"luz_neon": -30.0,
	"luz_chispa": -21.0,
}
## Capas de tensión. Se cruzan entre sí según la etapa.
const TENSION := {"tension_drone": -20.0, "tension_pulso": -17.0, "tension_cuerdas": -18.0}
const MATERIALES := ["lata", "vidrio", "carton", "plastico", "madera"]
const RADIOS := {
	"motor": 11.0,
	"int_cadena": 3.0,
	"portazo": 9.0,
	"timbre": 6.5,
	"golpes": 7.5,
	"nudillos": 7.5,
	"llenar": 3.1,
	"pasos_afuera": 10.0,
	"puerta_tension": 10.0,
	"rotura_vidrio": 4.0,
	"tapa": 8.0,
	"gato": 6.0,
	"rafaga": 14.0,
	"perro": 30.0,
	"bocina": 40.0,
	"persiana": 8.0,
	"compresor": 5.0,
	"clima_chapa": 7.0,
	"clima_silbido": 2.2,
	"perro_ladrido0": 14.0,
	"perro_ladrido1": 14.0,
	"perro_ladrido_corto": 8.0,
	"perro_lejos": 45.0,
	"perro_gemido": 4.5,
	"perro_grunido": 3.5,
	"perro_jadeo": 1.6,
	"perro_collar": 1.6,
	"perro_pata0": 1.4,
	"perro_pata1": 1.4,
	"perro_pata2": 1.4,
	"perro_pata3": 1.4,
	"perro_pique": 3.0,
	"perro_sacudida": 3.0,
	"perro_ladrido2": 14.0,
	"perro_ladrido3": 14.0,
	"perro_ladrido_grave0": 16.0,
	"perro_ladrido_grave1": 16.0,
	"perro_ladrido_juego0": 8.0,
	"perro_ladrido_juego1": 8.0,
	"perro_ladrido_juego2": 8.0,
	"perro_lejos1": 45.0,
	"perro_grunido1": 3.5,
	"perro_gemido1": 4.5,
	"perro_gemido2": 4.5,
	"perro_sacudida1": 3.0,
	"perro_contento0": 2.2,
	"perro_contento1": 2.2,
	"perro_cola0": 2.0,
	"perro_cola1": 2.0,
	"perro_olfateo0": 1.5,
	"perro_olfateo1": 1.5,
	"perro_lamida0": 1.2,
	"perro_lamida1": 1.2,
	"perro_agua": 1.6,
	"perro_suspiro": 1.8,
	"perro_ronquido": 1.6,
	# Pava.
	"pava_borbotones": 2.4,
	"pava_chirrido": 2.2,
	"pava_seca": 2.0,
	"mostrador_heladera_abre": 3.0,
	"mostrador_heladera_cierra": 3.5,
	"mostrador_cajon": 2.5,
	"mate_sorbo0": 1.2,
	"mate_sorbo1": 1.2,
	"mate_sorbo2": 1.2,
	"mate_sorbo3": 1.2,
	"mate_vacio": 1.4,
	"inq_f100": 14.0,
	"inq_radio_hora": 3.5,
	"inq_timbre_uno": 6.5,
	"inq_ripio": 6.0,
	"inq_agua": 3.0,
	"inq_bisagra": 4.0,
	# Neón de la vidriera (luces.gd).
	"luz_neon": 1.1,
	"luz_chispa": 2.5,
}
const CANALES := ["Master", "Ambiente", "Radio", "Efectos", "Pasos", "Alertas"]
## Tope de voces de un solo disparo por canal (golpes, efectos con posición, pisadas, truenos, cuerpo).
## Las fuentes se reusan: antes cada sonido, y cada letra de un diálogo, creaba y liberaba un reproductor.
## Si el canal está lleno se corta la voz que empezó hace más tiempo.
const VOCES := {"Efectos": 14, "Pasos": 3, "Alertas": 4, "Ambiente": 5, "Radio": 2}
const VOCES_2D := {"Efectos": 4, "Ambiente": 3}


func preparar_canales():
	for canal in CANALES:
		if AudioServer.get_bus_index(canal) == -1:
			AudioServer.add_bus()
			var indice := AudioServer.bus_count - 1
			AudioServer.set_bus_name(indice, canal)
			AudioServer.set_bus_send(indice, "Master")


func canal_de(id: String) -> String:
	if id.begins_with("baldosa") or id.begins_with("piedra"):
		return "Pasos"
	if id.begins_with("clima_"):
		return "Ambiente"
	if id.begins_with("radio"):
		return "Radio"
	# Los sorbos van con los efectos: son de Nico, no del ambiente.
	if id.begins_with("mate_"):
		return "Efectos"
	match id:
		"ventana", "lluvia", "heladera", "tubos", "gotera", "camion", "luz_neon":
			return "Ambiente"
		"pava_hervor", "tension_drone", "tension_pulso", "tension_cuerdas", "zumbido_tenso":
			return "Ambiente"
		"pava_silbido":
			return "Alertas"
		"fijo", "alarma", "sms", "timbre":
			return "Alertas"
		_:
			return "Efectos"


var _player: Node3D
var _motor: AudioStreamPlayer3D
var _alarma: AudioStreamPlayer3D
var _timbre: AudioStreamPlayer3D
var _bolsillo := Vector3.ZERO
var _samples: Dictionary = {}
var _inside := true
var puertas: Dictionary = {}
var _abertura := 0.0
var _aislado := 0.0
var _espera := false
var _recorte := 0.0
var compresor: AudioStreamPlayer3D
var canilla: AudioStreamPlayer3D
var _rain: AudioStreamPlayer
var _window: AudioStreamPlayer
## La radio del mostrador (radio.gd): estaciones, volumen y dial.
var radio: Node3D
var _truck: AudioStreamPlayer3D
## El camión de la ruta: arranca y termina más allá de la niebla y del lejano de la cámara
## (lo caminable va de x=-95 a x=150 y afuera se ve hasta 190 m).
const CAMION_DESDE := -300.0
const CAMION_HASTA := 360.0
const CAMION_VEL := 20.0
var _wet_mix := 0.0
var _last_step := -1
var _traffic_wait := 14.0
var _rng := RandomNumberGenerator.new()
var _capas := {}
var _capa_meta := {}
var _tubos: AudioStreamPlayer3D
var _zumbido: AudioStreamPlayer3D
var _tubo_tenso := false
## Lo maneja clima.gd: dB sobre la lluvia de siempre, viento y silbido entre 0 y 1.
var lluvia_db := 0.0
var viento := 0.0
var silbido := 0.0
var _viento: AudioStreamPlayer
var _viento_adentro: AudioStreamPlayer
var _silbidos: Array[AudioStreamPlayer3D] = []
## Canal → fuentes de un solo disparo, de la que sonó hace más tiempo a la última.
var _pool := {}
var _pool_2d := {}
## Las letras de los diálogos: un solo reproductor con polifonía y un azar de tres clips por voz.
var _letra: AudioStreamPlayer
var _letras := {}


func _clip(id: String, repeat := false) -> AudioStreamWAV:
	var key := id + "_loop" if repeat else id
	if _samples.has(key):
		return _samples[key]
	var path := "res://sonidos/" + id + ".wav"
	var clip: AudioStreamWAV
	if ResourceLoader.exists(path):
		clip = load(path) as AudioStreamWAV
	else:
		clip = AudioStreamWAV.load_from_file(path)
	if clip == null:
		push_warning("Falta sonido " + path)
		return null
	if repeat:
		# A single notification and a ringing alarm share the same WAV, not the loop flags.
		clip = clip.duplicate()
		clip.loop_begin = 0
		clip.loop_end = roundi(clip.get_length() * clip.mix_rate)
		clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
	_samples[key] = clip
	return clip


func _bed(id: String, db: float) -> AudioStreamPlayer:
	var speaker := AudioStreamPlayer.new()
	speaker.bus = canal_de(id)
	speaker.stream = _clip(id, true)
	speaker.volume_db = db
	add_child(speaker)
	speaker.play()
	return speaker


func _place(
	id: String, pos: Vector3, db: float, radius: float, repeat := false, autoplay := true
) -> AudioStreamPlayer3D:
	var speaker := AudioStreamPlayer3D.new()
	speaker.bus = canal_de(id)
	speaker.stream = _clip(id, repeat)
	speaker.volume_db = db
	speaker.unit_size = radius
	speaker.max_db = db
	speaker.max_distance = maxf(12.0, radius * 6.0)
	speaker.attenuation_filter_cutoff_hz = 6100.0
	speaker.attenuation_filter_db = -12.0
	add_child(speaker)
	speaker.global_position = pos
	if repeat and autoplay:
		speaker.play()
	return speaker


## Una fuente 3D libre del canal de `id`, ya ubicada y con el clip puesto (sin bucle). La que devuelve
## puede volver a usarse para otro sonido apenas termine: no guardarla para cortarla mucho después.
func _uno(id: String, pos: Vector3, db: float, radius: float) -> AudioStreamPlayer3D:
	var canal := canal_de(id)
	var lista: Array = _pool.get(canal, []).filter(
		func(f): return is_instance_valid(f) and not f.is_queued_for_deletion()
	)
	var speaker: AudioStreamPlayer3D = null
	for f in lista:
		if not f.playing:
			speaker = f
			break
	if speaker == null:
		if lista.size() < VOCES.get(canal, 6):
			speaker = AudioStreamPlayer3D.new()
			speaker.attenuation_filter_cutoff_hz = 6100.0
			speaker.attenuation_filter_db = -12.0
			add_child(speaker)
		else:
			# Lleno: se corta la que sonó hace más tiempo, salvo los microeventos de la hora muerta
			# (pasan una sola vez por partida) si hay otra que cortar.
			speaker = lista[0]
			for f in lista:
				if not f.get_meta("fijo", false):
					speaker = f
					break
			speaker.stop()
	lista.erase(speaker)
	lista.append(speaker)
	_pool[canal] = lista
	speaker.set_meta("fijo", id.begins_with("inq_"))
	speaker.bus = canal
	speaker.stream = _clip(id)
	speaker.volume_db = db
	speaker.unit_size = radius
	speaker.max_db = db
	speaker.max_distance = maxf(12.0, radius * 6.0)
	speaker.pitch_scale = 1.0
	speaker.remove_meta("prioridad")
	speaker.global_position = pos
	return speaker


## Lo mismo sin posición: truenos y sonidos del cuerpo.
func _uno_2d(id: String, canal: String) -> AudioStreamPlayer:
	var lista: Array = _pool_2d.get(canal, []).filter(is_instance_valid)
	var voice: AudioStreamPlayer = null
	for f in lista:
		if not f.playing:
			voice = f
			break
	if voice == null:
		if lista.size() < VOCES_2D.get(canal, 3):
			voice = AudioStreamPlayer.new()
			add_child(voice)
		else:
			voice = lista[0]
			voice.stop()
	lista.erase(voice)
	lista.append(voice)
	_pool_2d[canal] = lista
	voice.bus = canal
	voice.stream = _clip(id)
	voice.pitch_scale = 1.0
	return voice


func build(player: Node3D) -> void:
	_player = player
	player.get_viewport().audio_listener_enable_3d = true
	_window = _bed("ventana", -18.0)
	_rain = _bed("lluvia", -75.0)
	_viento = _bed("clima_viento", -80.0)
	_viento_adentro = _bed("clima_viento_adentro", -80.0)
	# Silbidos en la rejilla del baño y en la puerta de atrás del depósito.
	for punto in [Vector3(11.13, 2.23, -3.75), Vector3(8.3, 2.2, 4.6)]:
		var s := _place("clima_silbido", punto, -80.0, RADIOS.clima_silbido, true)
		s.play(_rng.randf_range(0.0, 10.0))
		_silbidos.append(s)
	compresor = _place("heladera", Vector3(-3.4, 0.7, -3.0), -18.0, 3.6, true)
	_tubos = _place("tubos", Vector3(0, 3.12, 1.8), -26.0, 2.5, true)
	_zumbido = _place("zumbido_tenso", Vector3(0, 3.12, 1.8), -60.0, 2.5, true, false)
	for id in TENSION:
		var capa := _bed(id, -80.0)
		capa.stop()
		_capas[id] = capa
		_capa_meta[id] = 0.0
	canilla = _place("gotera", Vector3(9.54, 0.94, -1.37), -12.0, 1.6, true)
	radio = get_tree().get_first_node_in_group("radio")
	if radio:
		radio.conectar(self)
	# Motor en bucle: la distancia la pone el 3D, que se apaga de a poco lejos de la ruta.
	_truck = _place("camion", Vector3(CAMION_DESDE, 1.3, -23), -14.0, 20.0, true, false)
	_truck.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	_truck.max_distance = 0.0
	for quien in ["mariana", "hombre", "ruben", "nico", "diego"]:
		var azar := AudioStreamRandomizer.new()
		azar.random_pitch = 1.05
		azar.playback_mode = AudioStreamRandomizer.PLAYBACK_RANDOM_NO_REPEATS
		for i in 3:
			var clip := _clip("voz_" + quien + str(i))
			if clip:
				azar.add_stream(-1, clip)
		if azar.streams_count > 0:
			_letras[quien] = azar
	_letra = AudioStreamPlayer.new()
	_letra.bus = "Efectos"
	_letra.volume_db = -19.0
	_letra.max_polyphony = 3
	add_child(_letra)
	for id in GAIN:
		_clip(id)
	for m in MATERIALES:
		for i in 3:
			_clip("golpe_" + m + str(i))
	for i in range(4):
		_clip("baldosa" + str(i))
		_clip("piedra" + str(i))
	_motor = _place("motor", Vector3.ZERO, GAIN.motor, RADIOS.motor)
	_timbre = _place("timbre", Vector3.ZERO, GAIN.timbre, RADIOS.timbre, true, false)
	_alarma = _place("alarma", Vector3.ZERO, GAIN.alarma, 2.5, true, false)


func _process(delta: float) -> void:
	if not _rain:
		return
	if _alarma.playing:
		_alarma.global_position = _player.global_position + _bolsillo
	for id in _capas:
		var capa: AudioStreamPlayer = _capas[id]
		var meta: float = _capa_meta[id]
		var actual := db_to_linear(capa.volume_db) if capa.playing else 0.0
		var nuevo := move_toward(actual, meta, delta * 0.35)
		if nuevo <= 0.001:
			if capa.playing:
				capa.stop()
		else:
			if not capa.playing:
				capa.play()
			capa.volume_db = linear_to_db(nuevo)
	if _zumbido:
		var z := move_toward(db_to_linear(_zumbido.volume_db), db_to_linear(-16.0) if _tubo_tenso else 0.0, delta * 0.2)
		_zumbido.volume_db = linear_to_db(maxf(z, 0.00001))
		if z > 0.001 and not _zumbido.playing:
			_zumbido.play()
		elif z <= 0.001 and _zumbido.playing:
			_zumbido.stop()
		_tubos.volume_db = -26.0 - 30.0 * z / db_to_linear(-16.0)
	# La lluvia entra por los vanos con una transición breve al abrir o cerrar.
	var paso := 0.0
	var p := _player.global_position
	if _inside:
		for id in puertas:
			var d: Dictionary = puertas[id]
			# Una puerta del baño abierta no deja entrar lluvia por la chapa del depósito.
			if d.abierta and id == _salida(p):
				var distancia := p.distance_to((d.area as Node3D).global_position)
				paso = maxf(paso, 1.0 - smoothstep(1.0, 5.0, distancia))
	var al_fondo := _inside and (p.x >= 5.0 or p.x < -5.0)
	_abertura = move_toward(_abertura, paso, delta * 1.9)
	_aislado = move_toward(_aislado, 1.0 if al_fondo else 0.0, delta * 1.4)
	var target := .42 * _abertura if _inside else 1.0
	var pared := _aislado * (1.0 - _abertura)
	_recorte = move_toward(_recorte, 1.0 if _espera else 0.0, delta * (.32 if _espera else .8))
	_tubos.volume_db -= 12.0 * _recorte
	compresor.volume_db = -18.0 - 9.0 * _aislado
	_motor.attenuation_filter_cutoff_hz = lerpf(6800, 1600, pared)
	_truck.attenuation_filter_cutoff_hz = lerpf(6100, 1200, pared)
	_wet_mix = move_toward(_wet_mix, target, delta * 1.45)
	# Medido en la caja: con -14/-18 la lluvia tapaba la radio (8 dB arriba) y las voces (6 dB); con 4 dB menos queda a la par.
	_rain.volume_db = -18.0 - 6.0 * _recorte + lluvia_db + linear_to_db(maxf(0.001, _wet_mix))
	_window.volume_db = (
		-22.0 - 9.0 * _recorte - 5.0 * pared + lluvia_db * 0.8 + linear_to_db(maxf(0.001, 1.0 - _wet_mix))
	)
	# Afuera el viento suena entero; adentro llega grave y tapado por los vidrios.
	_viento.volume_db = GAIN.clima_viento + linear_to_db(maxf(0.0005, viento * _wet_mix))
	_viento_adentro.volume_db = GAIN.clima_viento_adentro + linear_to_db(maxf(0.0005, viento * (1.0 - _wet_mix)))
	_viento.pitch_scale = 0.88 + 0.3 * viento
	for s in _silbidos:
		s.volume_db = GAIN.clima_silbido + linear_to_db(maxf(0.0005, silbido))
		s.max_db = s.volume_db


# El vehículo y su colisión avanzan al mismo ritmo aunque baje la tasa de dibujo.
func _physics_process(delta: float):
	if not _truck:
		return
	var pared := _aislado * (1.0 - _abertura)
	if _truck.playing:
		_truck.global_position.x += CAMION_VEL * delta
		_truck.volume_db = lerpf(-17.0, -11.0, _wet_mix) - 4.0 * pared - 9.0 * _recorte
		# Un Doppler simple: más agudo mientras se acerca, más grave cuando se aleja.
		var hacia := (_player.global_position - _truck.global_position).normalized()
		_truck.pitch_scale = 343.0 / (343.0 - CAMION_VEL * hacia.x)
		if _truck.global_position.x >= CAMION_HASTA:
			_truck.stop()
	else:
		_traffic_wait -= delta
		if _traffic_wait <= 0.0:
			_truck.global_position.x = CAMION_DESDE
			_truck.play()
			_traffic_wait = _rng.randf_range(34.0, 75.0)


## Trueno sin posición: rodea todo. Adentro llega más bajo.
func trueno(id: String, cerca: bool) -> void:
	if not GAIN.has(id):
		return
	var voice := _uno_2d(id, "Ambiente")
	voice.volume_db = GAIN[id] - 6.0 * (1.0 - _wet_mix) - (0.0 if cerca else 2.0)
	voice.pitch_scale = _rng.randf_range(0.9, 1.05) * (1.0 if _wet_mix > 0.5 else 0.94)
	voice.play()


## Devuelve la fuente, por si hay que cortarla antes de tiempo (el perro que se calla de golpe). Salvo las
## del perro, sale del pool: sirve para retocarla enseguida, no para guardarla.
func play_fx(id: String, pos: Vector3) -> AudioStreamPlayer3D:
	if not GAIN.has(id):
		return null
	if id == "motor":
		seguir_motor(pos)
		_motor.play()
		return null
	# El perro guarda sus voces para contarlas, cortarlas y liberarlas (perro.gd): las suyas no se reusan.
	if id.begins_with("perro_"):
		var propia := _place(id, pos, GAIN[id], RADIOS.get(id, 2.0))
		propia.finished.connect(propia.queue_free)
		propia.play()
		return propia
	var voice := _uno(id, pos, GAIN[id], RADIOS.get(id, 2.0))
	voice.play()
	return voice


# Golpes de objetos sueltos. La fuerza es el cambio de velocidad en m/s.
func golpe(material: String, pos: Vector3, fuerza: float) -> void:
	# La pelota del perro pica con su propio sonido.
	var id := "perro_pique" if material == "pelota" else "golpe_" + material + str(_rng.randi_range(0, 2))
	var voice := _uno(id, pos, -9.0, 1.6)
	voice.volume_db = -9.0 + linear_to_db(clampf(fuerza / 5.0, 0.06, 1.0))
	voice.pitch_scale = _rng.randf_range(0.9, 1.1)
	voice.play()


# Bucle que acompaña a un objeto que se mueve, como la pava o la canilla.
func bucle(id: String, nodo: Node3D, db: float, radio := 2.0) -> AudioStreamPlayer3D:
	var speaker := AudioStreamPlayer3D.new()
	speaker.bus = canal_de(id)
	speaker.stream = _clip(id, true)
	speaker.volume_db = db
	speaker.unit_size = radio
	speaker.max_distance = maxf(12.0, radio * 6.0)
	nodo.add_child(speaker)
	return speaker


# Pip de voz para el texto letra por letra.
func voz(quien: String) -> void:
	if not _player or not _letras.has(quien):
		return
	# Con polifonía, play() suma una voz sin cortar la anterior; cambiar de quien habla las corta.
	if _letra.stream != _letras[quien]:
		_letra.stream = _letras[quien]
	_letra.play()


func _salida(p: Vector3) -> String:
	if p.x < -5.0:
		return ""
	if p.x < 5.0:
		return "frente"
	return "bano" if p.x > 9.0 else "servicio"


## Antes de la alarma se alejan los fondos. Ni el teléfono ni los pasos pasan por este recorte.
func escucha(etapa: String):
	_espera = etapa == "espera"
	if _espera:
		compresor.stop()
	elif etapa in ["turno", "planilla"] and not compresor.playing:
		compresor.play()


## Deja sonando una sola capa de tensión (o ninguna con ""). El cruce dura unos segundos.
func tension(id: String, cuanto := 1.0) -> void:
	for capa in _capa_meta:
		_capa_meta[capa] = db_to_linear(TENSION[capa]) * cuanto if capa == id else 0.0


func tubos_tensos(valor: bool) -> void:
	_tubo_tenso = valor


## Sonidos del cuerpo de Nico o golpes de música, sin posición.
func cuerpo(id: String) -> void:
	if not GAIN.has(id):
		return
	var voice := _uno_2d(id, "Efectos")
	voice.volume_db = GAIN[id]
	voice.play()


func seguir_motor(pos: Vector3) -> void:
	_motor.global_position = pos


func sonar_alarma(pos: Vector3) -> void:
	_bolsillo = pos - _player.global_position
	_alarma.global_position = pos
	if not _alarma.playing:
		_alarma.play()


func silenciar_alarma() -> void:
	_alarma.stop()


func llamada(pos: Vector3) -> void:
	_timbre.global_position = pos
	if not _timbre.playing:
		_timbre.play()


func descolgar() -> void:
	_timbre.stop()


func set_inside(inside: bool) -> void:
	_inside = inside


func step(pos: Vector3, inside: bool) -> void:
	_last_step = (_last_step + _rng.randi_range(1, 3)) % 4
	var id := ("baldosa" if inside else "piedra") + str(_last_step)
	var asfalto := not inside and pos.z < -19 and pos.z > -28
	var voice := _uno(id, pos, -13.0, 2.0)
	voice.pitch_scale = _rng.randf_range(0.94, 1.06)
	if asfalto:
		voice.pitch_scale *= .82
		voice.volume_db -= 2.5
	elif inside and pos.x >= 5:
		voice.pitch_scale *= 1.09
	voice.play()


func apagar() -> void:
	for fuente in get_children():
		if fuente is AudioStreamPlayer3D or fuente is AudioStreamPlayer:
			fuente.stop()
	set_process(false)
	set_physics_process(false)
