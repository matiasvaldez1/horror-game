extends RefCounted
## Paisaje sonoro según la hora, el lugar, el clima y el tramo. Los WAV salen de herramientas/sonidos30.py.
## Suena de a un sonido por vez, lejos de Nico, y cada uno se queda donde nació aunque Nico se vaya. No
## empieza nada mientras alguien habla o Nico lee, y baja lo que ya estaba sonando.
##
## Para el terror (desde cualquier sistema con el turno a mano, `j.sonido.campo`):
##   silencio(segundos := 8.0, remate := "ripio", donde := Vector3.INF) -> bool
##       Todo se calla de golpe: los grillos, los pájaros, el perro de lejos, las chicharras y la ruta deja
##       de mandar autos. A los REMATE segundos suena una sola cosa: una pisada en el ripio ("ripio"), una
##       rama que se quiebra ("rama") o nada (""). Suena en `donde` o, si no se da, a unos 10 m a espaldas
##       de quien escucha. Después nada, hasta que pasan `segundos`, y el campo vuelve de a poco (VUELTA).
##       Si ya había un silencio lo estira y devuelve false (no repite el remate).
##   callado() -> bool                  Mientras dura el silencio y la vuelta. Los demás no disparan nada.
##   sonar(tipo, donde := Vector3.INF)  Un sonido del campo a mano ("campana_suelta", "lechuza", "rama"…).
##   forzar(estado)                     "calmo", "inquieto" o "tenso"; "" vuelve al que marca el tramo.
##   señal silencio_termino             Cuando el campo terminó de volver.
signal silencio_termino

const Tramos = preload("res://tramos.gd")
const VOCES := 3
## Cuánto bajan los sonidos del campo mientras hay un diálogo o un papel abierto, y qué tan rápido.
const DUCK_DB := 12.0
const DUCK_VEL := 3.0
const REMATE := 2.6
const VUELTA := 7.0
const CAMPANARIO := Vector3(82.5, 5.5, 70.)
const PLAZA := Vector3(67., 1., 70.)
## Casas del pueblo con la radio prendida por la ventana.
const RADIOS_VECINOS := [Vector3(52.1, 1.4, 86.), Vector3(44.25, 1.4, 87.87), Vector3(72., 1.4, 58.)]
const PUEBLO := Rect2(36., 46., 64., 80.)
const ESTACION := Rect2(-22., -20., 44., 34.)
## Las campanadas de la capilla: el mediodía y la oración de la tarde (en minutos del día).
const CAMPANADAS := [720., 1140.]
## Segundos entre un sonido y el siguiente, por franja (mínimo, máximo).
const ESPERA := {
	"manana": Vector2(5., 11.), "tarde": Vector2(6., 13.), "noche": Vector2(8., 17.), "madrugada": Vector2(13., 28.)
}
## Lo que puede sonar. `franjas`: peso en cada franja. `lejos`: metros desde quien escucha. `alto`: sobre el
## piso. `lugares`: dónde se oye (si falta, en todos). `en`: puntos fijos en vez de una distancia. `estado`:
## el tramo mínimo ("inquieto" o "tenso"). `detras`: nace a espaldas de quien escucha. `afuera`: solo si Nico
## está afuera. `animal`: la lluvia lo calla. `inquieta`: cuánto más pesa con el tramo inquieto o tenso.
const TIPOS := {
	"pajaros":
	{
		"clips": ["amb_pajaro0", "amb_pajaro1", "amb_pajaro2"],
		"franjas": {"manana": 5., "tarde": 3.},
		"lejos": Vector2(8., 20.),
		"alto": 4.,
		"animal": true
	},
	"cotorras":
	{
		"clips": ["amb_cotorras"],
		"franjas": {"manana": 1.5, "tarde": 2.},
		"lejos": Vector2(18., 34.),
		"alto": 8.,
		"animal": true
	},
	"camion":
	{
		"clips": ["amb_camion_lejos"],
		"franjas": {"manana": 1., "tarde": 1., "noche": .7, "madrugada": .35},
		"lejos": Vector2(140., 210.),
		"alto": 1.
	},
	"chicos":
	{
		"clips": ["amb_chicos"],
		"franjas": {"manana": .7, "tarde": 2.2},
		"lugares": ["pueblo"],
		"en": [PLAZA],
		"animal": true
	},
	"radio":
	{
		"clips": ["amb_radio_vecino", "amb_radio_vecino1"],
		"franjas": {"manana": 1., "tarde": 1.4},
		"lugares": ["pueblo"],
		"en": RADIOS_VECINOS
	},
	"perro":
	{
		"clips": ["perro_lejos", "perro_lejos1"],
		"franjas": {"manana": .5, "tarde": .9, "noche": 1.6, "madrugada": .8},
		"lejos": Vector2(45., 80.),
		"alto": .5
	},
	"hojas":
	{
		"clips": ["amb_hojas"],
		"franjas": {"tarde": .4, "noche": 1.3, "madrugada": 1.2},
		"lejos": Vector2(6., 12.),
		"alto": 3.,
		"afuera": true
	},
	"rama":
	{
		"clips": ["amb_rama"],
		"franjas": {"noche": .5, "madrugada": .8},
		"lejos": Vector2(7., 13.),
		"alto": .3,
		"afuera": true
	},
	"lechuza":
	{
		"clips": ["amb_lechuza"],
		"franjas": {"noche": 1., "madrugada": 1.},
		"lejos": Vector2(14., 28.),
		"alto": 6.,
		"animal": true
	},
	"nacurutu":
	{
		"clips": ["amb_nacurutu"],
		"franjas": {"noche": .8, "madrugada": .6},
		"lejos": Vector2(25., 45.),
		"alto": 7.,
		"animal": true
	},
	"zorro":
	{
		"clips": ["amb_zorro"],
		"franjas": {"noche": .6, "madrugada": .9},
		"lejos": Vector2(35., 60.),
		"alto": .4,
		"lugares": ["campo", "estacion"],
		"animal": true
	},
	"silbido":
	{
		"clips": ["amb_silbido"],
		"franjas": {"noche": .3, "madrugada": .4},
		"lejos": Vector2(40., 70.),
		"alto": 1.6,
		"estado": "inquieto"
	},
	## En Córdoba no hay lobos: los del pueblo dicen que es un perro cimarrón o un zorro, alguno jura que es un
	## lobo. Nunca se ve. No sale solo: como mucho dos por noche, cuando lo pide desvio_espontaneos.gd con sonar().
	"aullido":
	{"clips": ["amb_aullido", "amb_aullido1"], "franjas": {}, "lejos": Vector2(60., 100.), "alto": .6, "inquieta": 1.8},
	"cimarrones":
	{
		"clips": ["amb_cimarrones"],
		"franjas": {"noche": .45, "madrugada": .55},
		"lejos": Vector2(70., 120.),
		"alto": .4,
		"lugares": ["campo", "estacion"],
		"animal": true
	},
	## Cuatro pasos en el ripio y se frenan. Puede ser cualquiera que vuelve tarde.
	"pasos":
	{
		"clips": ["amb_pasos_ripio"],
		"franjas": {"madrugada": .3, "noche": .1},
		"lejos": Vector2(13., 20.),
		"alto": .05,
		"lugares": ["campo", "estacion"],
		"estado": "inquieto",
		"afuera": true
	},
	"respiracion":
	{
		"clips": ["amb_respiracion"],
		"franjas": {"madrugada": .3},
		"lejos": Vector2(2.6, 4.),
		"alto": 1.5,
		"estado": "inquieto",
		"detras": true,
		"afuera": true
	},
	"murmullo":
	{
		"clips": ["amb_murmullo"],
		"franjas": {"madrugada": .18},
		"lejos": Vector2(6., 10.),
		"alto": 1.5,
		"estado": "tenso",
		"detras": true,
		"afuera": true
	},
	## Un perro que corrió o alguien agachado entre los árboles: no se sabe.
	"jadeo":
	{
		"clips": ["amb_jadeo"],
		"franjas": {"madrugada": .15},
		"lejos": Vector2(7., 11.),
		"alto": .9,
		"estado": "tenso",
		"detras": true,
		"afuera": true
	},
	"campana": {"clips": ["amb_campana"], "franjas": {}, "en": [CAMPANARIO]},
	"campana_suelta": {"clips": ["amb_campana_suelta"], "franjas": {}, "en": [CAMPANARIO]},
}
## Tramos de El Desvío según cuánto pesa la noche.
const INQUIETOS := ["familia", "matrimonio", "clio", "ruben", "comprobar", "llamada", "buscar", "aviso"]
const TENSOS := ["amenaza", "decision", "salida"]
const NIVEL := {"calmo": 0, "inquieto": 1, "tenso": 2}

var _azar := RandomNumberGenerator.new()
var _voces: Array[AudioStreamPlayer3D] = []
## Reloj propio (segundos sumados en avanzar): cuándo termina cada voz, aunque el motor de audio no mezcle.
var _reloj := 0.0
var _paso := 0.0
var _espera := 6.0
var _ultimo := ""
var _forzado := ""
var _minutos_antes := -1.0
var _duck := 0.0
## 1 es el campo entero; 0, el silencio. Lo leen los grillos de audio.gd.
var calma := 1.0
var _silencio := 0.0
var _remate := ""
var _remate_t := -1.0
var _remate_en := Vector3.INF
## Lo que sonó, los últimos LIBRETA en orden: [tipo, clip, franja, lugar]. `cuenta` suma todos.
const LIBRETA := 200
var sonados: Array = []
var cuenta := 0
var silencios := 0


func montar(s):
	_azar.randomize()
	for i in VOCES:
		var f := AudioStreamPlayer3D.new()
		f.bus = "Ambiente"
		f.attenuation_filter_cutoff_hz = 6100.0
		f.attenuation_filter_db = -12.0
		f.set_meta("fin", 0.0)
		s.add_child(f)
		_voces.append(f)


static func franja(minutos: float) -> String:
	if minutos >= 360. and minutos < 720.:
		return "manana"
	if minutos >= 720. and minutos < 1200.:
		return "tarde"
	if minutos >= 120. and minutos < 360.:
		return "madrugada"
	return "noche"


static func lugar(p: Vector3) -> String:
	var q := Vector2(p.x, p.z)
	if PUEBLO.has_point(q):
		return "pueblo"
	if ESTACION.has_point(q):
		return "estacion"
	return "campo"


func estado(j) -> String:
	if _forzado != "":
		return _forzado
	var d = j.get("desvio") if j else null
	if not d or not d.activo:
		return "calmo"
	# «Ahora no»: el estado sonoro de cada tramo está en la tabla. Las dos listas son de El Desvío.
	if Tramos.existe(d.fase):
		return Tramos.rasgo(d.fase, "sonido")
	if d.fase in TENSOS:
		return "tenso"
	if d.fase in INQUIETOS:
		return "inquieto"
	return "calmo"


func forzar(nuevo: String):
	_forzado = nuevo if NIVEL.has(nuevo) else ""


func callado() -> bool:
	return _silencio > 0.0 or calma < .6


## Voces del campo que siguen sonando según el reloj propio.
func sonando() -> int:
	var n := 0
	for f in _voces:
		if f.get_meta("fin") > _reloj:
			n += 1
	return n


func silencio(segundos := 8.0, remate := "ripio", donde := Vector3.INF) -> bool:
	if _silencio > 0.0:
		_silencio = maxf(_silencio, segundos)
		return false
	_silencio = maxf(segundos, REMATE + .5)
	_remate = remate
	_remate_t = REMATE
	_remate_en = donde
	calma = 0.0
	silencios += 1
	_cortar_todo()
	var s = _s()
	if s:
		s._traffic_wait = maxf(s._traffic_wait, _silencio + VUELTA)
		var j = s._juego()
		if j and j.get("hud"):
			j.hud.rotular("silencio")
	return true


## El sonido `tipo` de TIPOS (o un id de GAIN) en `donde`; sin `donde`, a la distancia de su tipo.
func sonar(tipo: String, donde := Vector3.INF) -> AudioStreamPlayer3D:
	var s = _s()
	if not s:
		return null
	var clips: Array = TIPOS[tipo].clips if TIPOS.has(tipo) else [tipo]
	var id: String = clips[_azar.randi_range(0, clips.size() - 1)]
	if not s.GAIN.has(id):
		return null
	if donde == Vector3.INF:
		donde = _donde(s, TIPOS.get(tipo, {}), s._oyente())
	return _tocar(s, id, donde, tipo)


var _audio: WeakRef


func _s():
	return _audio.get_ref() if _audio else null


func avanzar(s, j, dt: float):
	if not _audio:
		_audio = weakref(s)
	_paso += dt
	if _paso < .12:
		return
	dt = _paso
	_paso = 0.
	_reloj += dt
	var hablando: bool = j.ui.modo != "" or j.lectura != "" or j.pausa
	_duck = move_toward(_duck, 1.0 if hablando else 0.0, dt * DUCK_VEL)
	for f in _voces:
		if f.playing:
			f.volume_db = f.get_meta("db", -80.0) - DUCK_DB * _duck
	var minutos: float = j.historia.minutos
	_campanadas(s, j, minutos, hablando)
	if _silencio > 0.0:
		_silencio -= dt
		if _remate_t >= 0.0:
			_remate_t -= dt
			if _remate_t < 0.0:
				_rematar(s, j)
		return
	if calma < 1.0:
		calma = minf(1.0, calma + dt / VUELTA)
		if calma >= 1.0:
			silencio_termino.emit()
	var activo: bool = j.historia.activo or (j.get("desvio") and j.desvio.activo)
	if not activo or hablando or j.get("carga") != null:
		return
	_espera -= dt * calma
	if _espera > 0.0:
		return
	var fr := franja(minutos)
	var rango: Vector2 = ESPERA[fr]
	var est := estado(j)
	# En lo más tenso el campo se vacía: los silencios largos asustan más que cualquier ruido.
	_espera = _azar.randf_range(rango.x, rango.y) * (1.8 if est == "tenso" else 1.0)
	if sonando() >= VOCES:
		return
	var tipo := elegir(fr, lugar(s._oyente()), est, _lluvia(s), s.viento, j.interior(j.nico.position))
	if tipo == "":
		return
	var t: Dictionary = TIPOS[tipo]
	var id: String = t.clips[_azar.randi_range(0, t.clips.size() - 1)]
	_tocar(s, id, _donde(s, t, s._oyente()), tipo)


## El tipo que toca ahora, o "" si nada. No repite el anterior si hay otro posible.
func elegir(fr: String, donde: String, est: String, lluvia: float, viento: float, adentro: bool) -> String:
	var pesos := {}
	var total := 0.0
	for tipo in TIPOS:
		var peso := pesar(tipo, fr, donde, est, lluvia, viento, adentro)
		if peso > 0.0:
			pesos[tipo] = peso
	if pesos.size() > 1:
		pesos.erase(_ultimo)
	for tipo in pesos:
		total += pesos[tipo]
	if total <= 0.0:
		return ""
	var r := _azar.randf() * total
	for tipo in pesos:
		r -= pesos[tipo]
		if r <= 0.0:
			_ultimo = tipo
			return tipo
	_ultimo = pesos.keys()[-1]
	return _ultimo


func pesar(tipo: String, fr: String, donde: String, est: String, lluvia: float, viento: float, adentro: bool) -> float:
	var t: Dictionary = TIPOS[tipo]
	var peso: float = t.franjas.get(fr, 0.0)
	if peso <= 0.0:
		return 0.0
	if t.has("lugares") and donde not in t.lugares:
		return 0.0
	if NIVEL[est] < NIVEL[t.get("estado", "calmo")]:
		return 0.0
	if adentro:
		if t.get("afuera", false):
			return 0.0
		peso *= .5
	if t.get("animal", false):
		peso *= 1.0 - smoothstep(.15, .7, lluvia)
	if tipo == "hojas":
		peso *= 1.0 + 2.0 * viento
	if est != "calmo":
		peso *= t.get("inquieta", 1.0)
	# Con la noche cargada, los pájaros y los chicos ya no están; lo raro gana lugar.
	if est == "tenso" and not t.has("estado"):
		peso *= .5
	return peso


## Lo fuerte que llueve, de 0 a 1 (lluvia_db va de -80 sin lluvia a 5 en la tormenta).
func _lluvia(s) -> float:
	return 0.0 if s.lluvia_db < -60.0 else clampf((s.lluvia_db + 16.0) / 21.0, 0.0, 1.0)


func _donde(s, t: Dictionary, oyente: Vector3) -> Vector3:
	if t.has("en"):
		var puntos: Array = t.en
		return puntos[_azar.randi_range(0, puntos.size() - 1)]
	var rango: Vector2 = t.get("lejos", Vector2(10., 20.))
	var dist := _azar.randf_range(rango.x, rango.y)
	var angulo := _azar.randf() * TAU
	if t.get("detras", false):
		var cam: Camera3D = s._player.get_viewport().get_camera_3d() if s._player else null
		var atras := cam.global_basis.z if cam else Vector3.BACK
		angulo = atan2(atras.x, atras.z) + _azar.randf_range(-.7, .7)
	var p := oyente + Vector3(sin(angulo), 0, cos(angulo)) * dist
	p.y = t.get("alto", 1.0)
	return p


func _tocar(s, id: String, donde: Vector3, tipo: String) -> AudioStreamPlayer3D:
	# La que está libre o, si no hay, la que termina antes.
	var f: AudioStreamPlayer3D = _voces[0]
	for v in _voces:
		if v.get_meta("fin") < f.get_meta("fin"):
			f = v
	f.stop()
	var clip: AudioStreamWAV = s._clip(id)
	if clip == null:
		return null
	var radio: float = s.RADIOS.get(id, 4.0)
	f.stream = clip
	f.unit_size = radio
	f.max_distance = maxf(12.0, radio * 6.0)
	f.panning_strength = s._paneo
	f.pitch_scale = _azar.randf_range(.94, 1.06) if tipo not in ["campana", "campana_suelta", "radio"] else 1.0
	f.global_position = donde
	s._tapar(f, s.GAIN[id], s.oclusion(donde, s._oyente()))
	f.set_meta("db", f.volume_db)
	f.volume_db -= DUCK_DB * _duck
	f.set_meta("fin", _reloj + clip.get_length() / f.pitch_scale)
	f.play()
	sonados.append([tipo, id, franja(s._minutos()), lugar(s._oyente())])
	cuenta += 1
	if sonados.size() > LIBRETA:
		sonados.pop_front()
	return f


func _cortar_todo():
	for f in _voces:
		f.stop()
		f.set_meta("fin", 0.0)
	var s = _s()
	if not s:
		return
	# Los sonidos sueltos del Ambiente (chicharras, corral, pájaros del patio) y el perro de lejos.
	for f in s._pool.get("Ambiente", []):
		if is_instance_valid(f) and f.playing:
			f.stop()
	for f in s.get_children():
		if f is AudioStreamPlayer3D and f.playing and f.stream and str(f.stream.resource_path).contains("perro_lejos"):
			f.stop()


func _rematar(s, j):
	_remate_t = -1.0
	var id := ""
	match _remate:
		"ripio":
			id = "paso_ripio%d" % _azar.randi_range(0, 3)
		"rama":
			id = "amb_rama"
		_:
			return
	var donde := _remate_en
	if donde == Vector3.INF:
		donde = _donde(s, {"lejos": Vector2(9., 11.), "alto": .05, "detras": true}, s._oyente())
	var f := _tocar(s, id, donde, "remate")
	if f and id.begins_with("paso_"):
		# Una pisada sola tiene que oírse: más fuerte que un paso común y desde más lejos.
		f.unit_size = 6.0
		f.max_distance = 40.0
		f.volume_db += 4.0
		f.max_db = f.volume_db
		f.set_meta("db", f.volume_db)
		if j.get("hud"):
			j.hud.rotular("pisada", donde)


## La capilla toca al mediodía y a la oración de la tarde. Si el reloj salta (un corte de tramo) no toca.
func _campanadas(s, j, minutos: float, hablando: bool):
	var antes := _minutos_antes
	_minutos_antes = minutos
	if antes < 0.0 or minutos < antes or minutos - antes > 3.0 or callado():
		return
	for hora in CAMPANADAS:
		if antes < hora and minutos >= hora and j.historia.activo:
			var f := _tocar(s, "amb_campana", CAMPANARIO, "campana")
			if f and j.afueras and j.afueras.caserio:
				j.afueras.caserio.campana()
			if f and hablando:
				f.volume_db = f.get_meta("db") - DUCK_DB
