extends RefCounted
## Hasta la chapa manda el recorrido del playón. Acá el tiempo corre aunque
## Nico mire otra cosa. El director decide cuándo mostrar las consecuencias.
const Copy = preload("res://copy.gd")
const ID := "hombre"
## La planilla colgada en la pared de atrás de la caja (episodio.gd PLANILLA).
const HOJA := Vector3(1.25, 1.5, 4.9)
const UMBRAL := Vector3(9.18, 0., 2.)
const ENTRADA := [UMBRAL, Vector3(7.3, 0, 2.1), Vector3(5.6, 0, 2.55), Vector3(4.35, 0, 2.56)]
# Se para frente a la mesada del mate, de cara a la planilla: más cerca, la mesada le traba los pies.
const CAJA := [Vector3(2.6, 0, 3.28), Vector3(1.25, 0, 3.85)]
# Del lado de la punta del mostrador se abren dos corredores. Los giros se
# hacen acá para que no atraviese la góndola al seguir un ruido.
const ESQUINA := Vector3(2.72, 0, 2.55)
const PASILLO := Vector3(2.72, 0, 1.02)
const FRENTE := Vector3(2.72, 0, -2.42)
var estado := ""
var dentro := false
var resultado := ""
var detectado := false
var encaro := false
## Agarró a Nico de la manga (facon.gd): mientras lo tiene, no sigue de largo.
var sujeta := false
var _ultima_vista := Vector3.ZERO
var _ancla := Vector3.ZERO
var _interrupcion := ""
var _mirando := false
var escucho := false
var _j
var _gente
var _total := 0.
var _tiempo := 0.
var _revision := 0.
var _avance := 0.
var distraido := false
var _sonido := Vector3.ZERO
var _mirada := 0.
var _regreso := []
var _pendiente := []
var _rumbo := 0.
var _aviso := false
var _objeto: Node3D
var _hoja: Node3D
var escondida := false
var _capa := 0
var _origen: Vector3
var _papel: Tween
var _robo := false
var _trayecto := []
var _vuelta := []


func montar(juego):
	_j = juego
	_gente = _j.gente
	_hoja = _j.historia.birome.get_parent()
	_origen = _hoja.position
	_capa = _j.historia.planilla.collision_layer
	var mano: Node3D = _gente._actores.hombre.munecas[1]
	_objeto = Node3D.new()
	mano.add_child(_objeto)
	_objeto.position = Vector3(0, -.166, .016)
	_objeto.rotation.z = -.16
	_j.g.box(_objeto, Vector3.ZERO, Vector3(.008, .233, .17), "#efe6cc")
	_j.g.box(_objeto, Vector3(.005, 0, -.012), Vector3(.005, .227, .165), "#355275")
	_objeto.hide()


func esconder(animar: bool):
	if escondida:
		return
	escondida = true
	_j.historia.planilla.collision_layer = 0
	if not animar:
		_hoja.hide()
		return
	_j.sonido.play_fx("papel", HOJA)
	_papel = _hoja.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	# Nico la descuelga del clavo y la baja hasta abajo de la caja.
	_papel.tween_property(_hoja, "position", _origen + Vector3(0, -.06, -.22), .16)
	_papel.tween_property(_hoja, "position", _origen + Vector3(0, -.62, -.4), .16)
	_papel.tween_callback(_hoja.hide)


func limpiar():
	_aviso = false
	estado = ""
	resultado = ""
	sujeta = false
	dentro = false
	detectado = false
	encaro = false
	_ultima_vista = Vector3.ZERO
	_interrupcion = ""
	_mirando = false
	escucho = false
	_robo = false
	_total = 0.
	_tiempo = 0.
	distraido = false
	_sonido = Vector3.ZERO
	_mirada = 0.
	_regreso.clear()
	_pendiente.clear()
	if _j.objetos.impacto_en_el_shop.is_connected(_golpe):
		_j.objetos.impacto_en_el_shop.disconnect(_golpe)
	_revision = 0.
	_avance = 0.
	_trayecto.clear()
	_vuelta.clear()
	_objeto.hide()
	if _papel:
		_papel.kill()
		_papel = null
	escondida = false
	_j.historia.planilla.collision_layer = _capa
	_hoja.position = _origen
	_hoja.show()


func _cambiar(id: String):
	estado = id
	_tiempo = 0.


func _andar(puntos: Array, velocidad: float, rumbo: float):
	_gente.reposo(ID, "", 0.)
	_gente.andar(ID, puntos, velocidad, rumbo)
	_gente._actores.hombre.area.collision_layer = 0


func avisar_cobertura():
	if _aviso or resultado != "":
		return
	var n = _j.nico
	var pie: Vector3 = n.position
	if pie.x > -4.9 and pie.x < -1.65 and pie.z > -2.85 and pie.z < 1.6:
		_aviso = true
		_j.hud.aviso(Copy.t("intruso.cubrirse", {"tecla": n.nombre(n.tecla_agacharse())}), 3.1)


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
		if escondida:
			if _tiempo - dt < .51:
				_j.sonido.play_fx("papel", HOJA)
				_j.hud.aviso(Copy.t("asedio.ruido_de_papeles"), 2.)
			if _tiempo - dt < 1.1 and _tiempo >= 1.1:
				_gente.mirar(ID, Vector3(-.48, 1.24, 2.22))
				_gente.reposo(ID, "motor", 1.25)
				_j.sonido.play_fx("papel", HOJA)
			return _resolver(true) if _tiempo >= 2.6 else ""
		if not _robo:
			_robo = true
			_objeto.show()
			_hoja.hide()
			_j.historia.planilla.collision_layer = 0
			_j.sonido.play_fx("papel", HOJA)
		return _resolver(false) if _tiempo >= 1.05 else ""
	if (patrulla and _total >= 9.) or (testigo and _total >= 18.):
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
		"entra", "escucha", "revisa", "mira", "busca", "acerca", "encara", "retoma":
			_avanzar_adentro(dt)
	return ""


func _entrar():
	dentro = true
	_j.objetos.impacto_en_el_shop.connect(_golpe)
	_cambiar("entra")
	_trayecto = ENTRADA.duplicate()
	_gente.mirar(ID, Vector3(4.35, 1.36, 2.56))
	_andar(ENTRADA.slice(1), 1.25, -PI / 2.)
	_j.sonido.tension("tension_cuerdas", .95)


## Un golpe seco cambia la búsqueda una vez. Los rebotes de una misma lata
## no reinician el reloj, y una vez junto al papel ya no se aparta.
func _golpe(pos: Vector3):
	if distraido or estado not in ["entra", "escucha", "revisa", "mira", "busca"]:
		return
	var pie: Vector3 = _gente.posicion(ID)
	if pie.distance_to(pos) > 9. or pos.z < -4. or pos.z > 5. or pos.x > 8.55:
		return
	distraido = true
	_sonido = pos
	_mirada = 4.15
	var actor = _gente._actores.hombre
	_pendiente = actor.camino.duplicate()
	_rumbo = actor.rumbo
	actor.camino.clear()
	actor.rumbo = atan2(pos.x - pie.x, pos.z - pie.z)
	_gente.mirar(ID, pos)
	_gente.gesto(ID, "escuchar")
	_j.historia.comentar(ID, Copy.t("intruso.ruido"))


func _percibir():
	var ojos: Vector3 = _gente.cabeza_global(ID)
	var nico: Vector3 = _j.nico.cam.global_position
	var distancia := ojos.distance_to(nico)
	var velocidad: Vector3 = _j.nico.velocity
	if not escucho and not distraido and distancia < 8. and Vector2(velocidad.x, velocidad.z).length() > 1.8:
		escucho = true
		_sonido = nico
		_gente.mirar(ID, nico)
		_gente.gesto(ID, "escuchar")
		_j.historia.comentar(ID, Copy.t("escondite.pasos"))
	# Oye pasos a través del estante, pero no ve detrás de la chapa ni tiene
	# ojos en la nuca. Mientras busca una lata puede pasar Nico a su espalda.
	var frente: Vector3 = _gente._actores.hombre.raiz.global_basis.z
	if distancia > 6.5 or frente.dot((nico - ojos).normalized()) < .24:
		return
	if not detectado and _gente.ve(ojos, nico):
		detectado = true
		_gente.mirar(ID, nico)
		_ultima_vista = nico
		_j.sonido.cuerpo("golpe_tension")
		if not distraido and _total < 19.:
			_encarar()
		else:
			_j.historia.comentar(ID, Copy.t("intruso.visto"))


## Ve por encima de la góndola, pero los pies respetan los muebles. Sólo
## investiga la última posición que vio. Si Nico dobla la esquina lo pierde.
func _encarar():
	_interrupcion = estado
	_ancla = _gente.posicion(ID)
	var actor = _gente._actores.hombre
	_pendiente = actor.camino.duplicate()
	_rumbo = actor.rumbo
	actor.camino.clear()
	var hacia := _ultima_vista - _ancla
	hacia.y = 0.
	var cerca := minf(3.4, hacia.length() - 1.12)
	var rumbo := atan2(hacia.x, hacia.z)
	actor.rumbo = rumbo
	_cambiar("acerca")
	_j.historia.comentar(ID, Copy.t("escondite.quieto"))
	# Si hay un estante en el medio, frena antes. No sigue viendo a Nico
	# a través de la esquina ni pisa el espacio ocupado por su cuerpo.
	while cerca > .26:
		var destino := _ancla + hacia.normalized() * cerca
		if _gente._pisable(_ancla, destino) and _gente._pisable(destino, _ancla):
			_andar([destino], 1.93, rumbo)
			break
		cerca -= .38


func _continuar():
	var actor = _gente._actores.hombre
	_cambiar(_interrupcion)
	_interrupcion = ""
	_gente.reposo(ID, "", 0.)
	actor.camino.assign(_pendiente)
	actor.rumbo = _rumbo
	actor.velocidad = 2.15
	_pendiente.clear()
	_gente.mirar(ID, HOJA)


func _inspeccionar():
	_cambiar("revisa")
	var puntos := [ESQUINA, PASILLO]
	var destino := Vector3(-1.8, .45, .95)
	if distraido or escucho:
		destino = _sonido
		if destino.x > 4.5 and destino.z > 1.:
			# El golpe fue atrás. Vuelve sobre sus pasos hasta el estante.
			puntos = [ENTRADA[2], ENTRADA[1]]
			_regreso = [ENTRADA[2], ENTRADA[3], ESQUINA]
		elif destino.z < -.4:
			puntos.append(FRENTE)
			_regreso = [PASILLO, ESQUINA]
	if _regreso.is_empty():
		_regreso = [ESQUINA]
		if not escucho and not distraido:
			# Sin rastro, se arrima al extremo del primer estante y escucha.
			puntos.append(Vector3(1.6, 0, .94))
			_regreso.push_front(PASILLO)
	_trayecto.append_array(puntos)
	var dir: Vector3 = destino - puntos.back()
	_gente.mirar(ID, destino)
	_andar(puntos, 1.56, atan2(dir.x, dir.z))


func _ir_a_caja():
	# La salida es por el codo del mostrador aun si llega la ayuda a mitad de la vuelta.
	var puntos := _regreso + CAJA
	# Hasta salir del pasillo conserva el camino de ida para desandarlo.
	_vuelta = ENTRADA.duplicate()
	if not _regreso.is_empty():
		_vuelta.append(ESQUINA)
	_vuelta.append_array(CAJA)
	_avance = 0.
	_cambiar("busca")
	_gente.mirar(ID, HOJA)
	_andar(puntos, 2.15 if detectado else 1.53, 0.)


func _avanzar_adentro(dt: float):
	_revision -= dt
	if _mirada > 0.:
		_tiempo -= dt
		_mirada = maxf(0., _mirada - dt)
		if _mirada > 0.:
			if _mirada <= 2.3 and _mirada + dt > 2.3:
				_gente.gesto(ID, "buscar_adentro")
			return
		var actor = _gente._actores.hombre
		actor.camino.assign(_pendiente)
		actor.rumbo = _rumbo
		_pendiente.clear()
	if _revision <= 0 and not detectado:
		_revision = .12
		_percibir()
	if _gente.en_camino(ID):
		return
	match estado:
		"acerca":
			_cambiar("encara")
			encaro = true
			_gente.gesto(ID, "pedir")
		"encara":
			var cabeza: Vector3 = _j.nico.cam.global_position
			if not _mirando and _tiempo >= .67:
				_mirando = true
				if _gente.ve(_gente.cabeza_global(ID), cabeza) and cabeza.distance_to(_ultima_vista) < 1.8:
					_gente.mirar(ID, cabeza)
				else:
					_gente.gesto(ID, "buscar_adentro")
			if _tiempo >= 1.64 and not sujeta:
				_cambiar("retoma")
				if _ancla.distance_to(_gente.posicion(ID)) > .12:
					_andar([_ancla], 2.22, _rumbo)
				else:
					_continuar()
		"retoma":
			_continuar()
		"entra":
			_cambiar("escucha")
			_gente.reposo(ID, "escuchar")
			if not detectado and not distraido:
				_j.historia.comentar(ID, Copy.t("intruso.llama"))
				_gente.gesto(ID, "buscar_adentro")
		"escucha":
			if detectado and not distraido and _tiempo >= .9:
				_ir_a_caja()
			elif _tiempo >= 1.65:
				_inspeccionar()
		"revisa":
			_cambiar("mira")
			_gente.reposo(ID, "motor")
			_gente.gesto(ID, "buscar_adentro")
			if not detectado:
				_j.historia.comentar(ID, Copy.t("escondite.oculto"))
		"mira":
			if not detectado and _tiempo >= 1.8 and _tiempo - dt < 1.8:
				_gente.reposo(ID, "escuchar")
				_gente.mirar(ID, Vector3(-2.9, 1.14, -1.6))
			if _tiempo >= (1.1 if detectado and not distraido else 4.2):
				_ir_a_caja()
		"busca":
			_avance += dt
			if _avance >= .5:
				_cambiar("toma")
				_gente.mirar(ID, HOJA)
				_gente.reposo(ID, "motor", 1.05)


## La pose se aplica después de la animación normal de los brazos.
func animar():
	if estado != "toma":
		return
	var a = _gente._actores.hombre
	var peso := smoothstep(.03, .46, _tiempo) * (1. - smoothstep(.62, .99, _tiempo))
	var punto := HOJA
	if escondida and _tiempo > 1.:
		peso = smoothstep(1., 1.34, _tiempo) * (1. - smoothstep(1.94, 2.38, _tiempo))
		punto.x -= .18 + .19 * sin((_tiempo - 1.) * 6.)
	_gente._alcanzar(a, 1, peso, a.cuerpo.to_local(punto), Vector3(.86, -1., .12))


## No ir directamente desde la caja hasta el auto. Recorre los dos vanos
## en orden inverso aunque la ayuda llegue mientras todavía avanza.
func volver() -> Array:
	if not dentro:
		return []
	var pie: Vector3 = _gente.posicion(ID)
	var puntos := []
	if _interrupcion != "":
		puntos.append(_ancla)
		pie = _ancla
	var ruta := _trayecto
	if not _vuelta.is_empty() and (_regreso.is_empty() or pie.z >= ESQUINA.z - .1 and pie.x <= ESQUINA.x + .1):
		ruta = _vuelta
	var mas_cerca := INF
	var tramo := 0
	for i in range(1, ruta.size()):
		var p := Geometry3D.get_closest_point_to_segment(pie, ruta[i - 1], ruta[i])
		var d := pie.distance_squared_to(p)
		if d < mas_cerca:
			mas_cerca = d
			tramo = i
	for i in range(tramo - 1, -1, -1):
		puntos.append(ruta[i])
	return puntos


func salida():
	if dentro and _gente.posicion(ID).x > 9.:
		dentro = false
