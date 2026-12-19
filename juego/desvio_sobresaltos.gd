extends RefCounted
## Sobresaltos chicos según lo que Nico está haciendo y dónde: el tirador del baño, un golpe en el vidrio
## mientras toma mate, una respiración en la esquina que no se ve desde la silla, pasos afuera, el pasto del
## alambrado al pasar en bici. No hay cola ni planificador: el día que los quiera llama avanzar() mientras
## dure su paso, y animar() cada cuadro. Nunca en un tramo tenso (la tabla de tramos, columna «sonido»), ni
## dos en el mismo tramo, ni más de MAXIMOS por partida. Lo que pasó queda en datos.sobresaltos.
const Tramos = preload("res://tramos.gd")
const MAXIMOS := 3
## Segundos sin sobresaltos después de uno.
const SILENCIO := Vector2(44., 75.)
var _azar := RandomNumberGenerator.new()
var _situacion := ""
var _demora := 0.
var _marcha := 0.
var _silencio := 0.
var _puerta: Node3D
var _sacudida := 0.
var _origen := 0.


func reiniciar():
	_situacion = ""
	_marcha = 0.
	_silencio = 0.
	_soltar()


func _soltar():
	if is_instance_valid(_puerta):
		_puerta.position.z = _origen
	_puerta = null


func animar(j, dt: float):
	if not is_instance_valid(_puerta):
		return
	_sacudida += dt
	if _sacudida >= .74 or j.edificio.puertas.bano.moviendo:
		_soltar()
		return
	# El canto de la corrediza golpea dos veces contra el marco. El recorrido
	# de abrir y cerrar usa X, la holgura contra el marco va por Z.
	var t := _sacudida if _sacudida < .39 else _sacudida - .39
	_puerta.position.z = _origen + .023 * sin(t * TAU * 8.) * exp(-8. * t)


func _tipo(j, pie: Vector3) -> String:
	if j.nico.velocidad_bici > 0.:
		# El pasto alto del campo acompaña al ciclista sólo en este tramo.
		if pie.x > 46. and pie.x < 54. and pie.z > -9. and pie.z < 30. and j.nico.velocity.length_squared() > 6.:
			return "alambrado"
		return ""
	if j.inquietud._en_bano(pie):
		var puerta: Dictionary = j.edificio.puertas.bano
		return "tirador" if not puerta.moviendo and not puerta.abierta else ""
	if absf(pie.x) > 5. or pie.z < -6. or pie.z > 5.:
		return ""
	if j.objetos.sorbo > .5 and j.objetos.mano == j.mate.mate:
		return "vidrio"
	if j.nico.sentado:
		if j.descanso.silla == "silla_afuera" and j.descanso.pitadas > 0:
			return "costado"
		return "silla"
	return ""


func _esperar(tipo: String) -> float:
	match tipo:
		"tirador":
			return _azar.randf_range(2.1, 4.3)
		"alambrado":
			return _azar.randf_range(1.2, 3.)
		"vidrio":
			return _azar.randf_range(.16, .39)
		"costado":
			return _azar.randf_range(2.7, 5.4)
	return _azar.randf_range(9., 17.)


## Lo que pasó en esta partida: cuántos, en qué tramo fue el último y cuáles situaciones ya se usaron.
func hechos(j) -> Dictionary:
	if not j.desvio.datos.has("sobresaltos"):
		j.desvio.datos.sobresaltos = {"cuantos": 0, "tramo": "", "usados": []}
	return j.desvio.datos.sobresaltos


## Devuelve la situación que disparó ("" si no pasó nada).
func avanzar(j, dt: float) -> String:
	var d = j.desvio
	_silencio = maxf(0., _silencio - dt)
	var calmo: bool = d.activo and Tramos.existe(d.fase) and Tramos.rasgo(d.fase, "sonido") != "tenso"
	if not calmo or j.tareas.frotando or d.elenco.estado not in ["", "espera"]:
		_situacion = ""
		return ""
	var h := hechos(j)
	if h.cuantos >= MAXIMOS or h.tramo == d.fase:
		return ""
	var pie: Vector3 = j.nico.position
	var tipo := _tipo(j, pie)
	if tipo != _situacion:
		_situacion = tipo
		_marcha = 0.
		_demora = _esperar(tipo)
	if tipo == "" or tipo in h.usados:
		return ""
	_marcha += dt
	if _marcha < _demora or _silencio > 0.:
		return ""
	match tipo:
		"tirador":
			_puerta = j.edificio.puertas.bano.hoja
			_origen = _puerta.position.z
			_sacudida = 0.
			j.sonido.play_fx("puerta_tension", _puerta.to_global(Vector3(1.04, 1.09, 0)))
		"vidrio":
			var punto := Vector3(clampf(pie.x, 1., 4.34), 1.54, -4.06)
			j.sonido.play_fx("nudillos", punto).pitch_scale = _azar.randf_range(.83, .98)
		"costado":
			# En la esquina que el fumador no alcanza a ver desde su silla.
			var aire = j.sonido.play_fx("respiracion", Vector3(-5.38, 1.5, -3.2))
			aire.pitch_scale = .79
			aire.unit_size = 4.
		"silla":
			var perro = j.perro
			if (
				perro.visible_en_historia
				and perro._modo == "libre"
				and not perro._en_boca
				and perro._caricia <= 0.
				and perro.raiz.position.distance_squared_to(pie) < 150.
			):
				perro.ladrar_hacia(Vector3(-6.5, .1, -10.), 1)
			else:
				j.sonido.play_fx("pasos_afuera", Vector3(-5.5, .08, pie.z))
		"alambrado":
			var lado := -1. if _azar.randf() < .5 else 1.
			var ruido = j.sonido.play_fx(
				"inq_ripio", Vector3(50. + lado * 5., .1, pie.z - signf(j.nico.velocity.z) * 2.)
			)
			ruido.pitch_scale = 1.19
			ruido.unit_size = 8.
	j.clima.silencio(2.)
	h.cuantos += 1
	h.tramo = d.fase
	h.usados.append(tipo)
	_silencio = _azar.randf_range(SILENCIO.x, SILENCIO.y)
	return tipo
