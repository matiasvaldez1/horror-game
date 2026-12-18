extends RefCounted
## Sonidos puntuales de El Tala. El reloj narrativo puede saltar de 23:59 a 00:00.
## Las aves y el parlante de la emisora siguen en desvio_vida. Nunca muevas una
## fuente con Nico, aun si cruza en bicicleta antes de que termine el sonido.
const ANIMALES := {
	"campo_vaca": Vector3(59., 1.1, 6.),
	"campo_oveja": Vector3(61., .65, 8.),
	"campo_chancho": Vector3(58., .42, 10.),
}
const MONTES := [Vector3(-17, 3, 10), Vector3(33, 2, 10), Vector3(83, 2, 24), Vector3(46, 3, 57)]
var _azar := RandomNumberGenerator.new()
var _corral := 1.3
var _monte := 4.5
var _ultimo := ""
var _ventilador: AudioStreamPlayer3D
var _partido: AudioStreamPlayer3D
var _paso := 0.


func _aparato(s, f: AudioStreamPlayer3D, id: String, p: Vector3, encendido: bool) -> AudioStreamPlayer3D:
	if encendido:
		if not f:
			f = s._place(id, p, s.GAIN[id], 1.65, true, false)
			f.max_distance = 10.
		if not f.playing:
			f.play()
	elif f and f.playing:
		f.stop()
	return f


func avanzar(s, j, p: Vector3, dt: float):
	_paso += dt
	if _paso < .12:
		return
	dt = _paso
	_paso = 0.
	var activo: bool = j.desvio.activo and j.carga == null
	var casa = j.afueras.hogar if activo and j.afueras else null
	var abierta: bool = casa != null and j.desvio.fase in ["pueblo", "regreso"]
	var fan: Vector3 = casa.aspas.global_position if abierta else Vector3.ZERO
	var tv: Vector3 = casa.to_global(Vector3(2.42, 1., 2.23)) if abierta else Vector3.ZERO
	_ventilador = _aparato(
		s, _ventilador, "campo_ventilador", fan, abierta and casa.gira and p.distance_squared_to(fan) < 100.
	)
	_partido = _aparato(
		s, _partido, "campo_partido", tv, abierta and casa.tv.visible and p.distance_squared_to(tv) < 100.
	)
	if not activo or j.ui.modo != "" or j.lectura != "" or s._espera or s._inside or s.campo.callado():
		return
	# De día cantan los animales del corral y el monte. En «Ahora no» lo dice el director; la lista es de
	# El Desvío.
	var de_dia: bool = (
		j.desvio.fase in ["manana", "pueblo", "regreso", "siesta", "turno", "vial", "cartel", "relevo", "amanecer"]
		if j.heredada
		else not j.desvio.de_noche()
	)
	if not de_dia:
		return
	if p.distance_squared_to(ANIMALES.campo_oveja) < 24. * 24.:
		_corral -= dt
		if _corral <= 0.:
			var candidatos := ANIMALES.keys()
			candidatos.erase(_ultimo)
			_ultimo = candidatos[_azar.randi_range(0, candidatos.size() - 1)]
			var animal = s.play_fx(_ultimo, ANIMALES[_ultimo])
			animal.pitch_scale = _azar.randf_range(.92, 1.08)
			_corral = _azar.randf_range(9., 23.)
	if j.desvio.fase in ["amanecer", "relevo"] or (abierta and j.heredada and j.desvio.casa.adentro()):
		return
	_monte -= dt
	if _monte > 0.:
		return
	_monte = .8
	for arbol in MONTES:
		if p.distance_squared_to(arbol) <= 20. * 20.:
			var insectos = s.play_fx("campo_chicharras", arbol)
			insectos.pitch_scale = _azar.randf_range(.91, 1.06)
			_monte = _azar.randf_range(16., 32.)
			return
