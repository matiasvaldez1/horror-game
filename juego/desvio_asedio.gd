extends RefCounted
## Hasta la chapa manda el recorrido del playón. Acá el tiempo corre aunque
## Nico mire otra cosa. El director decide cuándo mostrar las consecuencias.
const ID := "hombre"
const HOJA := Vector3(.86, 1.04, 2.6)
const UMBRAL := Vector3(9.18, 0., 2.)
const ENTRADA := [UMBRAL, Vector3(7.3, 0, 2.1), Vector3(5.6, 0, 2.55), Vector3(4.35, 0, 2.56)]
const CAJA := [Vector3(2.6, 0, 3.28), Vector3(1.04, 0, 3.14)]
var estado := ""
var dentro := false
var resultado := ""
var detectado := false
var escucho := false
var _j
var _gente
var _total := 0.
var _tiempo := 0.
var _revision := 0.
var _avance := 0.
var _pausa := 0.
var _objeto: Node3D
var _hoja: Node3D
var _robo := false
var _trayecto := []


func montar(juego):
	_j = juego
	_gente = _j.gente
	_hoja = _j.historia.birome.get_parent()
	var mano: Node3D = _gente._actores.hombre.munecas[1]
	_objeto = Node3D.new()
	mano.add_child(_objeto)
	_objeto.position = Vector3(0, -.166, .016)
	_objeto.rotation.z = -.16
	_j.g.box(_objeto, Vector3.ZERO, Vector3(.008, .233, .17), "#efe6cc")
	_j.g.box(_objeto, Vector3(.005, 0, -.012), Vector3(.005, .227, .165), "#355275")
	_objeto.hide()


func limpiar():
	estado = ""
	resultado = ""
	dentro = false
	detectado = false
	escucho = false
	_robo = false
	_total = 0.
	_tiempo = 0.
	_pausa = 0.
	_revision = 0.
	_avance = 0.
	_trayecto.clear()
	_objeto.hide()
	_hoja.show()


func _cambiar(id: String):
	estado = id
	_tiempo = 0.


func _andar(puntos: Array, velocidad: float, rumbo: float):
	_gente.reposo(ID, "", 0.)
	_gente.andar(ID, puntos, velocidad, rumbo)
	_gente._actores.hombre.area.collision_layer = 0


func _resolver(guarda: bool) -> String:
	resultado = "salvo" if guarda else "robo"
	_cambiar("retirada")
	return resultado


## Antes de que cruce el umbral todavía sirve el pasador. Después, el fijo.
## El coche azul o un patrullero avisado antes interrumpen también la búsqueda.
func avanzar(dt: float, cerrojo: bool, linea: bool, patrulla: bool, testigo: bool) -> String:
	if resultado != "":
		return resultado
	if estado == "":
		_cambiar("chapa")
	_total += dt
	_tiempo += dt
	# Desde que levanta el papel, la ayuda ya llega tarde.
	if estado == "toma" and _tiempo >= .51:
		if not _robo:
			_robo = true
			_objeto.show()
			_hoja.hide()
			_j.sonido.play_fx("papel", HOJA)
		return _resolver(false) if _tiempo >= 1.05 else ""
	if (patrulla and _total >= 9.) or (testigo and _total >= 11.):
		return _resolver(true)
	if linea and _total >= 2.5:
		return _resolver(true)
	match estado:
		"chapa":
			var puerta: Dictionary = _j.edificio.puertas.servicio
			if puerta.moviendo:
				return ""
			if cerrojo:
				if _total >= 2.8:
					return _resolver(true)
			elif not puerta.abierta:
				if _tiempo >= 3.4 and _tiempo - dt < 3.4:
					_j.sonido.play_fx("puerta_tension", UMBRAL + Vector3.UP)
					_gente.gesto(ID, "ver_detras")
				if _tiempo >= 6.2:
					_j.accion_puerta("servicio")
			elif _tiempo >= 1.4:
				_entrar()
		"entra", "busca":
			_avanzar_adentro(dt)
	return ""


func _entrar():
	dentro = true
	_cambiar("entra")
	_trayecto = ENTRADA.duplicate()
	_gente.mirar(ID, Vector3(4.35, 1.36, 2.56))
	_andar(ENTRADA.slice(1), 1.25, -PI / 2.)
	_j.sonido.tension("tension_cuerdas", .95)


func _avanzar_adentro(dt: float):
	_revision -= dt
	if _revision <= 0 and not detectado:
		_revision = .12
		var ojos: Vector3 = _gente.cabeza_global(ID)
		var nico: Vector3 = _j.nico.cam.global_position
		var distancia := ojos.distance_to(nico)
		var velocidad: Vector3 = _j.nico.velocity
		if not escucho and distancia < 8. and Vector2(velocidad.x, velocidad.z).length() > 1.8:
			escucho = true
			_gente.mirar(ID, nico)
			_gente.gesto(ID, "buscar_adentro")
			_pausa = 1.2
		if distancia < 6.5 and _gente.ve(ojos, nico):
			detectado = true
			_gente.mirar(ID, _j.nico.cam)
			_gente._actores.hombre.velocidad = 2.35
			_j.sonido.cuerpo("golpe_tension")
			_pausa = .38
	if _gente.en_camino(ID):
		return
	_avance += dt
	if estado == "entra" and _avance >= maxf(_pausa, .33):
		_cambiar("busca")
		_trayecto.append_array(CAJA)
		_gente.mirar(ID, HOJA)
		_andar(CAJA, 2.15 if detectado else 1.32, -2.85)
		_avance = 0.
	elif estado == "busca" and _avance >= .34:
		_cambiar("toma")
		_gente.mirar(ID, HOJA)
		_gente.reposo(ID, "motor", 1.05)


## La pose se aplica después de la animación normal de los brazos.
func animar():
	if estado != "toma":
		return
	var a = _gente._actores.hombre
	var peso := smoothstep(.03, .46, _tiempo) * (1. - smoothstep(.62, .99, _tiempo))
	_gente._alcanzar(a, 1, peso, a.cuerpo.to_local(HOJA), Vector3(.86, -1., .12))


## No ir directamente desde la caja hasta el auto. Recorre los dos vanos
## en orden inverso aunque la ayuda llegue mientras todavía avanza.
func volver() -> Array:
	if not dentro:
		return []
	var pie: Vector3 = _gente.posicion(ID)
	var mas_cerca := INF
	var tramo := 0
	for i in range(1, _trayecto.size()):
		var p := Geometry3D.get_closest_point_to_segment(pie, _trayecto[i-1], _trayecto[i])
		var d := pie.distance_squared_to(p)
		if d < mas_cerca:
			mas_cerca = d
			tramo = i
	var puntos := []
	for i in range(tramo - 1, -1, -1):
		puntos.append(_trayecto[i])
	return puntos


func salida():
	if dentro and _gente.posicion(ID).x > 9.:
		dentro = false
