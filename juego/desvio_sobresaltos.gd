extends RefCounted
## El director decide cuándo hay lugar. Acá sólo importan las cosas que Nico
## está haciendo y el sitio donde las hace. No hay una cola de sustos pendientes.
const CALMA := ["turno", "cartel", "relevo", "familia", "matrimonio", "clio", "ruben", "comprobar"]
const MAXIMOS := 3
var _azar := RandomNumberGenerator.new()
var _situacion := ""
var _demora := 0.
var _marcha := 0.
var _puerta: Node3D
var _sacudida := 0.
var _origen := 0.


func reiniciar():
	_situacion = ""
	_marcha = 0.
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


func avanzar(a, dt: float):
	var j = a.j
	if not j.desvio.activo or a.etapa not in CALMA or a._espia != "" or j.tareas.frotando:
		_situacion = ""
		return
	if j.desvio.elenco.estado not in ["", "espera"] or (j.heredada and j.desvio.despedida != ""):
		_situacion = ""
		return
	var hechos: Dictionary = j.desvio.datos.ambiente
	if hechos.get("sobresaltos", 0) >= MAXIMOS or hechos.get("ultimo_tramo", "") == a.etapa:
		return
	var pie: Vector3 = j.nico.position
	var tipo := _tipo(j, pie)
	if tipo != _situacion:
		_situacion = tipo
		_marcha = 0.
		_demora = _esperar(tipo)
	if tipo == "" or hechos.has("contexto_" + tipo):
		return
	_marcha += dt
	if _marcha < _demora or a._silencio > 0. or a._tiempo < 4.:
		return
	# Reservar la bocina de Mariana y la aparición de la caja.
	if a.etapa == "clio" and not a._hecho("bocina"):
		return
	if j.desvio.paso in ["caja", "ticket", "anotar_venta"]:
		return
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
	hechos.sobresaltos = hechos.get("sobresaltos", 0) + 1
	hechos.ultimo_tramo = a.etapa
	a._marcar("contexto_" + tipo)
	a._silencio = _azar.randf_range(44., 75.)


# Reloj común a los tramos. Una aparición fuera de cuadro no equivale a
# haberla visto. El próximo indicio va a buscar al jugador por el oído.
func registrar(a, id: String):
	if not a.j.desvio.activo:
		return
	var h: Dictionary = a.j.desvio.datos.ambiente
	if id == "espia" or (id == "chata" and not a._vista):
		h.perdida = true
		return
	if id == "bocina" and h.get("perdida", false):
		return
	h.perdida = false
	h.sin_senal = 0.
	h.variacion = _azar.randf_range(.9, 1.18)


func compensar(a, dt: float):
	var j = a.j
	if not j.desvio.activo or a.etapa not in CALMA:
		return
	var h: Dictionary = j.desvio.datos.ambiente
	if h.get("refuerzos", 0) >= 3:
		return
	h.sin_senal = h.get("sin_senal", 0.) + dt
	if a._silencio > 0. or a._tiempo < 7. or a._espia != "" or a._linea > 0. or a._cuelga > 0.:
		return
	if (
		h.get("ultimo_tramo", "") == a.etapa
		or (j.heredada and j.desvio.despedida != "")
		or j.desvio.elenco.estado not in ["", "espera"]
	):
		return
	if j.tareas.frotando or j.nico.velocidad_bici > 0. or j.nico.sentado or j.objetos.sorbo > 0.:
		return
	if j.desvio.paso in ["caja", "ticket", "anotar_venta"] or (a.etapa == "clio" and not a._hecho("bocina")):
		return
	var intervalo := 99. if a.etapa in ["turno", "cartel", "relevo"] else 64.
	if h.get("perdida", false):
		intervalo = 18.
	if h.sin_senal < intervalo * h.get("variacion", 1.):
		return
	var pie: Vector3 = j.nico.position
	var pos: Vector3
	var sonido: String
	# Dentro, una fuente física en la fachada o la puerta lateral. Fuera,
	# pasos a espaldas de Nico, a distancia fija y sin seguir a la cámara.
	if absf(pie.x) < 5. and pie.z >= -4. and pie.z < 5.:
		pos = Vector3(clampf(pie.x, -2.1, 3.8), 1.47, -4.06)
		sonido = (
			"nudillos"
			if h.get("ultimo_sonido", "") != "nudillos" and not h.get("llamo_vidrio", false)
			else "pasos_afuera"
		)
		if sonido == "pasos_afuera":
			pos = Vector3(clampf(pie.x, -4., 4.), .1, 5.4)
	elif pie.distance_squared_to(a.SERVICIO) < 24.:
		pos = a.SERVICIO
		sonido = "puerta_tension" if not j.edificio.puertas.servicio.abierta else "inq_ripio"
	elif not j.interior(pie):
		pos = pie + j.nico.global_basis.z * 4.8 + Vector3.UP * .14
		sonido = "inq_ripio" if h.get("ultimo_sonido", "") != "inq_ripio" else "pasos_afuera"
	else:
		return
	if sonido == h.get("ultimo_sonido", ""):
		sonido = "clima_chapa"
		pos.y = 2.9
	j.clima.silencio(2.5)
	var voz: AudioStreamPlayer3D = j.sonido.play_fx(sonido, pos)
	voz.unit_size = maxf(6., pie.distance_to(pos))
	voz.pitch_scale = _azar.randf_range(.82, .98)
	h.refuerzos = h.get("refuerzos", 0) + 1
	h.ultimo_tramo = a.etapa
	h.ultimo_sonido = sonido
	a._marcar("refuerzo_" + a.etapa)
	a._silencio = _azar.randf_range(40., 55.)
