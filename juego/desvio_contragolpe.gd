extends RefCounted
## El que vino por los papeles no era el único. Todo sucede en la puerta
## lateral, sin ocupar al actor de la ventanilla ni la línea del teléfono.
const UMBRAL := Vector3(8.56, 1.18, 2.)
var _hoja: Node3D
var _origen := 0.
var _haz: OmniLight3D
var _ultimo := 0.


func _soltar():
	if is_instance_valid(_hoja):
		_hoja.position.z = _origen
	_hoja = null


func limpiar():
	_soltar()
	_ultimo = 0.
	if is_instance_valid(_haz):
		_haz.hide()
		_haz.queue_free()
		_haz = null


func avanzar(a, dt: float, t: float):
	if t <= _ultimo or dt <= 0.:
		return
	var j = a.j
	var puerta: Dictionary = j.edificio.puertas.servicio
	var abierta: bool = puerta.abierta or puerta.moviendo
	# Al retomar en mitad de la escena no amontonar sonidos ya pasados.
	var antes := maxf(_ultimo, t - dt - .001)
	_ultimo = t
	if antes < 3.2 and t >= 3.2:
		j.clima.silencio(6.)
		j.sonido.play_fx("inq_ripio", Vector3(8.98, .1, 4.8)).unit_size = 10.
	if antes < 7.8 and t >= 7.8:
		j.sonido.play_fx("pasos_afuera" if abierta else "puerta_tension", UMBRAL).unit_size = 12.
		if j.nico.position.distance_squared_to(UMBRAL) < 225.:
			j.sonido.cuerpo("golpe_tension")
		if not abierta:
			_hoja = puerta.hoja
			_origen = _hoja.position.z
	if antes < 8.25 and t >= 8.25:
		var pos := Vector3(7.2, .12, 2.) if abierta else UMBRAL
		j.sonido.play_fx("inq_ripio" if abierta else "golpes", pos).unit_size = 10.
	if is_instance_valid(_hoja):
		if abierta or t > 8.94:
			_soltar()
		else:
			var pulso := t - (7.8 if t < 8.25 else 8.25)
			_hoja.position.z = _origen + .033 * sin(TAU * 9. * pulso) * exp(-7. * pulso)
	# La linterna barre el piso bajo la chapa. Si quedó abierta, entra más.
	if t >= 7.8 and t < 9.45:
		if not is_instance_valid(_haz):
			_haz = j.g.light(a, Vector3.ZERO, "#ffebb8", 0., 2.)
		var f := (t - 7.8) / 1.65
		_haz.position = Vector3(8.31 - (1.65 * sin(f * PI) if abierta else 0.), .11, 1.45 + f * 1.1)
		_haz.omni_range = 3. if abierta else 1.15
		_haz.light_energy = 1.8 * smoothstep(0., .08, f) * (1. - smoothstep(.64, 1., f))
	elif is_instance_valid(_haz):
		_haz.hide()
		_haz.queue_free()
		_haz = null
	if antes < 11.3 and t >= 11.3:
		j.sonido.play_fx("pasos_afuera" if abierta else "inq_ripio", Vector3(9.1, .12, .4)).unit_size = 9.
