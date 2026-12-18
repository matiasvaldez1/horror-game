extends Node3D
const Copy = preload("res://copy.gd")
## La radio del mostrador: la perilla de la izquierda prende, apaga y sube el volumen; la de la
## derecha mueve la aguja del dial. interior.gd la arma con el gabinete y audio.gd le da sonido
## con conectar(). Las estaciones salen de herramientas/sonidos.mjs (radio_*.wav).
##
## Desde la historia, por ejemplo para cortar a estática en un momento tenso:
##   j.sonido.radio.interferencia(1.0)   # solo ruido; la estación sigue en el dial
##   j.sonido.radio.interferencia(0.0)   # vuelve la señal
##   j.sonido.radio.interferencia(.6,20.0)   # la estática crece de a poco, en 20 s
##   j.sonido.radio.cortar(true)   # se pierde todo: queda un soplido, ni estación ni ruido
##   j.sonido.radio.prendida(true)   ·   .estacion(0)   ·   .volumen(.4)

## La posición va de 0 a 1 sobre el dial. El AM y el FM comparten aguja, como en las radios baratas.
var ESTACIONES := [
	{
		"id": "radio_am740",
		"banda": "AM",
		"frec": "740",
		"nombre": Copy.t("radio.estacion.ruta"),
		"pos": .196,
		"db": 2.2,
		# Pasadas las dos, Radio Ruta es la trasnoche: el locutor habla despacio sobre un piano solo.
		"noche": "radio_trasnoche"
	},
	{
		"id": "radio_cumbia",
		"banda": "FM",
		"frec": "89.5",
		"nombre": Copy.t("radio.estacion.movida"),
		"pos": .075,
		"db": .3
	},
	{
		"id": "radio_rock",
		"banda": "FM",
		"frec": "94.1",
		"nombre": Copy.t("radio.estacion.sin_frenos"),
		"pos": .305,
		"db": -1.2
	},
	{
		"id": "radio_chamame",
		"banda": "FM",
		"frec": "97.3",
		"nombre": Copy.t("radio.estacion.pampa"),
		"pos": .465,
		"db": -2.8
	},
	{
		"id": "radio_tango",
		"banda": "FM",
		"frec": "102.7",
		"nombre": Copy.t("radio.estacion.arrabal"),
		"pos": .735,
		"db": 2.0
	},
	# Sin nombre y fuera de la vuelta con E: un camionero que se cuela por la banda ciudadana.
	# Solo aparece girando la rueda hasta el fondo del dial.
	{"id": "radio_muerta", "banda": "AM", "frec": "1580", "nombre": "", "pos": .981, "db": -3.5, "oculta": true},
]
## Media banda de cada estación sobre el dial.
const ANCHO := .04
const BASE := -12.0

var sonido
var encendida := false
var nivel := .6
var dial := .196
var ruido := 0.0
## Sin señal: ni estación ni estática, apenas el soplido del parlante.
var corte := false
## Sin corriente en los aparatos: la radio no suena aunque la perilla haya quedado prendida.
var sin_red := false
var _ruido_meta := 0.0
var _ruido_paso := 0.0
var fuentes: Array[AudioStreamPlayer3D] = []
var estatica: AudioStreamPlayer3D
var perilla_volumen: Node3D
var perilla_dial: Node3D
var aguja: MeshInstance3D
var area: Area3D
var area_volumen: Area3D
var area_dial: Area3D
var _meta := .196
var _ganancia: Array[float] = []
var _g_estatica := 0.0
var _duck := 0.0
var _reloj := 0.0
var _luz: MeshInstance3D
var _apagada: MeshInstance3D
## De 0 a 1: cuánto de la programación de la madrugada suena en las estaciones que la tienen (audio.gd).
var trasnoche := 0.0
## Segundos que le quedan a un hueco: la estación se pierde y vuelve sola (audio.gd, hueco("radio")).
var _hueco := 0.0
## Las fuentes de la trasnoche, por índice de estación.
var _noches := {}


func build(g) -> void:
	add_to_group("radio")
	# Ventana del dial: encendida brilla, apagada queda opaca.
	_luz = g.box(self, Vector3(.142, .049, .008), Vector3(.185, .077, .019), "#c9954c", false, .36)
	_apagada = g.box(self, Vector3(.142, .049, .008), Vector3(.185, .077, .019), "#7a5f3c")
	g.label(self, Copy.t("cartel.fm_88_92"), Vector3(.142, .046, .0185), .162, "#452d13")
	aguja = g.box(self, Vector3(_x(dial), .049, .0195), Vector3(.0025, .066, .002), "#b3241b")
	perilla_volumen = _perilla(g, .1)
	perilla_dial = _perilla(g, .195)
	g.label(self, Copy.t("cartel.volumen"), Vector3(.1, -.113, .0125), .042, "#a9a08f")
	g.label(self, Copy.t("cartel.dial"), Vector3(.195, -.113, .0125), .022, "#a9a08f")
	area = g.action(self, Vector3.ZERO, Vector3(.54, .319, .23), "radio", Copy.t("radio.accion.prender_radio"))
	# Las perillas sobresalen del área del gabinete: la mira las toma primero.
	area_volumen = g.action(self, Vector3(.1, -.068, .09), Vector3(.085, .085, .07), "radio_volumen", "")
	area_dial = g.action(self, Vector3(.195, -.068, .09), Vector3(.085, .085, .07), "radio_dial", "")
	_mostrar()


func _perilla(g, x: float) -> Node3D:
	var eje := Node3D.new()
	eje.position = Vector3(x, -.068, .022)
	add_child(eje)
	g.cyl(eje, Vector3.ZERO, .03, .045, "#92836e", 12).rotation.x = PI / 2
	# La rayita blanca deja ver cuánto giró.
	g.box(eje, Vector3(0, .017, .0235), Vector3(.005, .022, .003), "#e9e0cc")
	return eje


func _x(d: float) -> float:
	return .142 - .08 + .16 * d


## audio.gd crea una fuente por estación y una de estática, todas en el bus Radio y en la radio.
func conectar(audio) -> void:
	sonido = audio
	for i in ESTACIONES.size():
		fuentes.append(_fuente(ESTACIONES[i].id))
		_ganancia.append(0.0)
		if ESTACIONES[i].has("noche"):
			_noches[i] = _fuente(ESTACIONES[i].noche)
	estatica = _fuente("radio_estatica")


func _fuente(id: String) -> AudioStreamPlayer3D:
	var f: AudioStreamPlayer3D = sonido._place(id, global_position, -80.0, 3.5, true, false)
	f.max_db = 6.0
	return f


func prendida(valor: bool) -> void:
	if valor == encendida:
		return
	encendida = valor
	if sonido:
		sonido.play_fx("clic", global_position)
	_mostrar()


func volumen(v: float) -> void:
	nivel = clampf(v, 0.0, 1.0)
	_mostrar()


## Lleva la aguja hasta la estación. En el camino solo se oye ruido.
func estacion(i: int) -> void:
	_meta = ESTACIONES[i].pos
	_mostrar()


## La próxima estación con nombre a la derecha del dial; después de la última vuelve a la primera.
func siguiente() -> int:
	var elegida := -1
	var primera := -1
	for i in ESTACIONES.size():
		var e: Dictionary = ESTACIONES[i]
		if e.get("oculta", false):
			continue
		if primera == -1 or e.pos < ESTACIONES[primera].pos:
			primera = i
		if e.pos > _meta + .001 and (elegida == -1 or e.pos < ESTACIONES[elegida].pos):
			elegida = i
	if elegida == -1:
		elegida = primera
	estacion(elegida)
	return elegida


## La rueda gira el dial de a poco y se oye todo lo que hay en el camino.
## Devuelve la estación a la que acaba de llegar, o -1.
func sintonizar(paso: float) -> int:
	var antes := actual()
	dial = clampf(dial + paso, 0.0, 1.0)
	_meta = dial
	_mostrar()
	var ahora := actual()
	return ahora if ahora != antes else -1


## Ruido por encima de la señal, de 0 a 1. Lo usa la historia.
## Con `segundos` llega de a poco, como una tormenta que se acerca.
func interferencia(v: float, segundos := 0.0) -> void:
	_ruido_meta = clampf(v, 0.0, 1.0)
	_ruido_paso = absf(_ruido_meta - ruido) / segundos if segundos > 0.0 else 0.0
	if segundos <= 0.0:
		ruido = _ruido_meta


## La señal se va del todo o vuelve.
## La radio va enchufada: se anota en la corriente (corriente.gd).
func enchufar(red) -> void:
	red.registrar("aparatos", func(hay: bool): sin_red = not hay)


## Prendida y con corriente.
func suena() -> bool:
	return encendida and not sin_red


func cortar(valor: bool) -> void:
	corte = valor


## La estación se pierde un momento, sin moverse la aguja, y vuelve sola.
func perder(segundos: float) -> void:
	_hueco = maxf(_hueco, segundos)


func senal(i: int) -> float:
	return smoothstep(0.0, 1.0, 1.0 - absf(dial - ESTACIONES[i].pos) / ANCHO)


## La estación donde está la aguja, o -1 entre estaciones.
func actual() -> int:
	for i in ESTACIONES.size():
		if senal(i) > .5:
			return i
	return -1


func rotulo(i: int) -> String:
	if i < 0:
		return Copy.t("radio.sin_estacion")
	var e: Dictionary = ESTACIONES[i]
	return e.banda + " " + e.frec + ("  ·  " + e.nombre if e.nombre != "" else "")


func _mostrar() -> void:
	perilla_volumen.rotation.z = lerpf(2.4, -2.4, nivel)
	perilla_dial.rotation.z = -dial * TAU * 1.5
	aguja.position.x = _x(dial)
	_luz.visible = encendida
	_apagada.visible = not encendida
	var prender := Copy.t("radio.accion.apagar_radio") if encendida else Copy.t("radio.prender_radio")
	area.set_meta("prompt", prender)
	area_volumen.set_meta("prompt", Copy.t("radio.accion.volumen", {"accion": prender, "volumen": roundi(nivel * 100)}))
	area_dial.set_meta("prompt", Copy.t("radio.accion.dial", {"estacion": rotulo(actual()).trim_suffix(".")}))


func _process(delta: float) -> void:
	# audio.apagar() detiene todo al salir: la radio no vuelve a arrancar sola.
	if not sonido or not sonido.is_processing():
		return
	_reloj += delta
	_hueco = maxf(0.0, _hueco - delta)
	if _ruido_paso > 0.0:
		ruido = move_toward(ruido, _ruido_meta, delta * _ruido_paso)
	var moviendo := absf(dial - _meta) > .0005
	if moviendo:
		dial = move_toward(dial, _meta, delta * .8)
		_mostrar()
	_duck = move_toward(_duck, 1.0 if sonido._alarma.playing or sonido._timbre.playing else 0.0, delta * 2.0)
	var base := BASE + linear_to_db(maxf(nivel, .0001)) - 8.0 * _duck
	var mejor := 0.0
	# Del otro lado de una pared, o del vidrio, la radio llega más baja y sin agudos.
	var tapada: float = sonido.tapado_radio
	base -= sonido.TAPADO_DB * tapada
	_programacion(delta, base, tapada)
	for i in ESTACIONES.size():
		var s := senal(i) if suena() and not moviendo and not corte and _hueco <= 0.0 else 0.0
		mejor = maxf(mejor, s)
		_ganancia[i] = move_toward(_ganancia[i], s * (1.0 - ruido), delta * (12.0 if _hueco > 0.0 else 5.0))
		var noche: float = trasnoche if _noches.has(i) else 0.0
		var recorte := _atenuacion if i == PAMPA and not _parlante else 0.
		_mezclar(fuentes[i], _ganancia[i] * (1.0 - noche), base + ESTACIONES[i].db - recorte, i * 11.0, tapada)
		if _noches.has(i):
			_mezclar(_noches[i], _ganancia[i] * noche, base + ESTACIONES[i].db + 3.0, i * 11.0, tapada)
	if _hueco > 0.0:
		mejor = 0.0
	var e := maxf(1.0 - mejor, ruido) * .55 + .04 if suena() else 0.0
	if corte and suena():
		e = .04
	_g_estatica = move_toward(_g_estatica, e, delta * 5.0)
	_mezclar(estatica, _g_estatica, base - 3.0, 0.0, tapada)


# Las estaciones siguen al aire aunque nadie las escuche: al volver, retoman donde iban.
func _mezclar(f: AudioStreamPlayer3D, g: float, db: float, desfase: float, tapada := 0.0) -> void:
	if g <= .001:
		if f.playing:
			f.stop()
		return
	if not f.playing:
		f.play(fposmod(_reloj + desfase, f.stream.get_length()))
	f.volume_db = db + linear_to_db(g)
	f.attenuation_filter_cutoff_hz = lerpf(6100.0, sonido.TAPADO_HZ, tapada)
	f.attenuation_filter_db = lerpf(-12.0, -40.0, tapada)


## Los avisos salen una sola vez por franja, tanto en la radio del mostrador
## como en el parlante de la FM. De medianoche al alba se deja solo la música.
const PAMPA := 3
var _parte: AudioStreamPlayer3D
var _parlante := false
var _emitido := ""
var _rotulo := ""
var _demora := 1.25
var _atenuacion := 0.


func _programa(minutos: float) -> String:
	if minutos < 360.:
		return ""
	if minutos < 540.:
		return Copy.t("radio.pampa.alba")
	if minutos < 720.:
		return Copy.t("radio.pampa.manana")
	if minutos < 900.:
		return Copy.t("radio.pampa.mediodia")
	if minutos < 1080.:
		return Copy.t("radio.pampa.tarde")
	if minutos < 1200.:
		return Copy.t("radio.pampa.avisos")
	return Copy.t("radio.pampa.noche")


func _programacion(dt: float, base: float, tapada: float):
	var j = sonido._juego()
	if not j or not j.desvio.activo or not j.desvio.vida:
		if _parte and _parte.playing:
			_parte.stop()
		_atenuacion = 0.
		return
	var fm = j.desvio.vida._fm
	var cerca: bool = fm and fm.playing and j.nico.position.distance_squared_to(fm.global_position) < 25.
	var dial_fm: bool = (
		suena()
		and not corte
		and _hueco <= 0.
		and nivel > .04
		and ruido < .25
		and senal(PAMPA) > .7
		and absf(_meta - dial) < .001
		and tapada < .5
		and j.nico.position.distance_squared_to(global_position) < 36.
	)
	var escucha: bool = (
		(cerca or dial_fm)
		and not j.carga
		and j.ui.modo == ""
		and j.lectura == ""
		and not sonido._espera
		and not sonido._alarma.playing
		and not sonido._timbre.playing
		and j.historia.minutos >= 360.
		and not AudioServer.is_bus_mute(AudioServer.get_bus_index("Radio"))
	)
	if _parte and _parte.playing:
		if not escucha or cerca != _parlante:
			_parte.stop()
			if j.hud.texto.text == _rotulo:
				j.hud.tiempo = 0.
	elif escucha and j.hud.tiempo <= 0. and j.hud.cola.is_empty():
		_demora -= dt
		if _demora <= 0.:
			_demora = 1.25
			var aviso := _programa(j.historia.minutos)
			if aviso != "" and aviso != _emitido:
				_emitido = aviso
				_parlante = cerca
				if not _parte:
					_parte = sonido._place("radio_pampa_parte", global_position, sonido.GAIN.radio_pampa_parte, 3.5)
				_parte.global_position = fm.global_position if cerca else global_position
				_parte.play()
				_rotulo = aviso
				if j.hud.subtitulos:
					j.hud.aviso(aviso, 5.2, 0)
	else:
		_demora = 1.25
	var aire: bool = _parte != null and _parte.playing
	if aire:
		_parte.volume_db = -15. if _parlante else base + linear_to_db(senal(PAMPA) * (1. - ruido))
	_atenuacion = move_toward(_atenuacion, 9. if aire else 0., dt * 31.)
	if fm and _parlante:
		fm.volume_db = -18. - _atenuacion
