extends RefCounted
## Las dos notas de la ruta reaparecen en la plaza. El regreso de la cantera
## depende de dónde dejó Nico la bici. Los indicios no cambian los objetivos.
const Copy = preload("res://copy.gd")
var a
var j
var _bocina := AudioStreamPlayer3D.new()
var _caida := 0.
var _lado := 0.
var _camara: SubViewport
var _cuadro := 0.


func montar(ambiente):
	a = ambiente
	j = a.j
	_bocina.stream = a._bocina.stream
	_bocina.bus = a._bocina.bus
	_bocina.position = Vector3(50, 1, 44)
	_bocina.unit_size = 20.
	_bocina.volume_db = -12.
	a.add_child(_bocina)


func fase(id: String):
	_bocina.stop()
	_enderezar()
	if _camara:
		_camara.queue_free()
		_camara = null
	if id == "decision" and j.desvio.datos.get("oculta", false):
		j.desvio.elenco.asedio.esconder(false)


func avanzar(dt: float):
	var d = j.desvio
	if not d.activo:
		return
	if _camara and j.lectura == "monitor" and d.paso == "presion":
		_cuadro -= dt
		if _cuadro <= 0.:
			_cuadro = .1
			_camara.render_target_update_mode = SubViewport.UPDATE_ONCE
	if j.lectura != "" or j.ui.modo != "":
		return
	if a.etapa == "buscar" and d.paso == "regresar":
		_regreso(dt)
	elif a.etapa in ["manana", "pueblo", "regreso"] and d.vida:
		_pueblo(d)
	elif a.etapa == "turno" and a._tiempo > 12. and a._silencio <= 0. and not a._hecho("patio"):
		if d.vida and d.vida.atiende("vec_cliente"):
			return
		var pie: Vector3 = j.nico.position
		if pie.z > 4.9 and pie.distance_to(a.FONDO) < 7. and not j.interior(pie):
			var lado := -1. if a._azar.randf() < .5 else 1.
			var lugar: Vector3 = a.FONDO + Vector3(4. * lado, .35, 0)
			j.sonido.play_fx("nudillos" if lado > 0. else "inq_ripio", lugar)
			if j.perro.visible_en_historia and j.perro.estado == "pasear" and not j.perro._en_boca:
				j.perro.ladrar_hacia(lugar, 1)
			a._marcar("patio")


func _pueblo(d):
	var pie: Vector3 = j.nico.position
	var plaza = d.vida.picadito
	if (
		not a._hecho("plaza")
		and plaza.visible
		and not plaza.vuelta
		and pie.distance_to(plaza.chico.raiz.position) < 12.
	):
		_bocina.position.x = a._azar.randf_range(44., 63.)
		_bocina.play()
		j.hud.rotular("bocina", _bocina.position)
		plaza.mirar_ruta()
		a._marcar("plaza")
	if not a._hecho("cabina_dia") and a._silencio <= 0. and pie.distance_to(a.CABINA) < 22.:
		var timbre = j.sonido.play_fx("inq_timbre_uno", a.CABINA)
		timbre.unit_size = 18.
		timbre.max_distance = 45.
		a._marcar("cabina_dia")


func _enderezar():
	if _lado != 0.:
		if not j.paseo.bici.montado:
			j.paseo.bici.rotation.z = 0.
		_lado = 0.
		_caida = 0.


func _regreso(dt: float):
	var bici = j.paseo.bici
	if _lado != 0.:
		if bici.montado:
			_enderezar()
		elif _caida < .5:
			_caida += dt
			bici.rotation.z = _lado * 1.24 * pow(minf(1., _caida * 2.), 2.)
			if _caida >= .5:
				j.sonido.play_fx("chapa", bici.position).unit_size = 8.
		return
	if a._hecho("caida") or a._hecho("faros"):
		return
	var pie: Vector3 = j.nico.position
	if pie.distance_to(a.CABINA) > 5.4 or j.desvio.ruta.casilla.ocupada(pie):
		return
	a._marcar("caida")
	if (
		not bici.montado
		and bici.visible
		and bici.position.distance_to(a.CABINA) < 19.
		and bici.position.distance_to(pie) > 1.45
	):
		var lado := 1. if bici.to_local(pie).x >= 0. else -1.
		var origen: Vector3 = bici.position + Vector3.UP * .4
		var fin: Vector3 = origen - bici.basis.x * lado * 1.3
		var rayo := PhysicsRayQueryParameters3D.create(origen, fin, 1)
		if bici.get_world_3d().direct_space_state.intersect_ray(rayo).is_empty():
			bici.campanita_sola()
			_lado = lado
			return
	# A pie o sin espacio para la bici, el mismo ruido sale de la banquina.
	j.sonido.play_fx("inq_ripio", pie + Vector3(-3., .1, -2.)).unit_size = 6.


func texto(id: String) -> String:
	if id == "bici" and _lado != 0.:
		return Copy.t("busqueda.accion_levantar_bici")
	var d = j.desvio
	if d.paso != "presion":
		return ""
	if id == "monitor":
		return Copy.t("asedio.accion_ver_lateral")
	if id == "planilla_relevo":
		if d.elenco.asedio.escondida:
			return Copy.t("asedio.planilla_a_salvo")
		if not d.elenco.asedio.dentro:
			return Copy.t("asedio.accion_esconder_planilla")
	return ""


func accion(id: String) -> bool:
	if id == "bici":
		_enderezar()
		return false
	var d = j.desvio
	if d.paso != "presion":
		return false
	if id == "monitor":
		_monitor()
		return true
	if id != "planilla_relevo":
		return false
	var asedio = d.elenco.asedio
	if not asedio.escondida:
		if asedio.dentro:
			return false
		asedio.esconder(true)
		d.datos.oculta = true
		d.guardar()
	d.aviso(Copy.t("asedio.planilla_a_salvo"))
	return true


func aviso():
	if not j.desvio.elenco.asedio.escondida and not j.desvio.cerrojo and not j.desvio.linea_abierta:
		j.desvio.aviso(Copy.t("asedio.riesgo_de_robo"))


func _monitor():
	if not _camara:
		_camara = SubViewport.new()
		_camara.size = Vector2i(240, 180)
		a.add_child(_camara)
		var lente := Camera3D.new()
		_camara.add_child(lente)
		lente.position = Vector3(11.2, 3.3, 3.6)
		lente.look_at(Vector3(9., .9, .58))
		lente.fov = 65.
	_cuadro = 0.
	j.ver("monitor", Copy.t("asedio.titulo_camara_lateral"), "", _camara.get_texture())
