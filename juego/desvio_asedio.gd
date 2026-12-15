extends RefCounted
## Hasta la chapa manda el recorrido del playón. Acá el tiempo corre aunque
## Nico mire otra cosa. El director decide cuándo mostrar las consecuencias.
const Copy = preload("res://copy.gd")
const ID := "hombre"
const HOJA := Vector3(.86, 1.04, 2.6)
const UMBRAL := Vector3(9.18, 0., 2.)
const ENTRADA := [UMBRAL, Vector3(7.3, 0, 2.1), Vector3(5.6, 0, 2.55), Vector3(4.35, 0, 2.56)]
const CAJA := [Vector3(2.6, 0, 3.28), Vector3(1.04, 0, 3.14)]
# Del lado de la punta del mostrador se abren dos corredores. Los giros se
# hacen acá para que no atraviese la góndola al seguir un ruido.
const ESQUINA := Vector3(2.72, 0, 2.55)
const PASILLO := Vector3(2.72, 0, 1.02)
const FRENTE := Vector3(2.72, 0, -2.42)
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
var distraido := false
var _sonido := Vector3.ZERO
var _mirada := 0.
var _regreso := []
var _pendiente := []
var _rumbo := 0.
var _aviso := false
var _tecla := KEY_NONE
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
	_aviso = false
	_tecla = KEY_NONE
	_j.nico.agachado = false
	estado = ""
	resultado = ""
	dentro = false
	detectado = false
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
	_objeto.hide()
	_hoja.show()


func _cambiar(id: String):
	estado = id
	_tiempo = 0.


func _andar(puntos: Array, velocidad: float, rumbo: float):
	_gente.reposo(ID, "", 0.)
	_gente.andar(ID, puntos, velocidad, rumbo)
	_gente._actores.hombre.area.collision_layer = 0


## El celular usa C. Si en Ajustes se cambió Ctrl por otra acción,
## escoger una tecla libre sin tocar el mapa que guardó el jugador.
func tecla_libre() -> Key:
	var n = _j.nico
	for k in [KEY_CTRL, KEY_V, KEY_B, KEY_N, KEY_H, KEY_G, KEY_Y, KEY_U, KEY_P, KEY_O, KEY_F, KEY_T, KEY_R, KEY_X, KEY_Q, KEY_A, KEY_E]:
		if k not in n.acciones.values() and k not in n.teclas:
			return k
	return KEY_NONE


func cubrirse():
	var n = _j.nico
	var pie: Vector3 = n.position
	var tienda := absf(pie.x) < 5. and pie.z > -4. and pie.z < 5.
	if resultado != "" or not tienda or n.sentado or n.velocidad_bici > 0.:
		n.agachado = false
		return
	if _tecla == KEY_NONE or _tecla in n.acciones.values() or _tecla in n.teclas:
		_tecla = tecla_libre()
		_aviso = false
	n.agachado = Input.is_physical_key_pressed(_tecla)
	if not _aviso and pie.x < -1.65 and pie.z > -2.85 and pie.z < 1.6:
		_aviso = true
		_j.hud.aviso(Copy.t("asedio24.cubrirse", {"tecla": n.nombre(_tecla)}), 3.1)


func _resolver(guarda: bool) -> String:
	_j.nico.agachado = false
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
		"entra", "escucha", "revisa", "mira", "busca":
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
	_mirada = 2.35
	var actor = _gente._actores.hombre
	_pendiente = actor.camino.duplicate()
	_rumbo = actor.rumbo
	actor.camino.clear()
	actor.rumbo = atan2(pos.x - pie.x, pos.z - pie.z)
	_gente.mirar(ID, pos)
	_gente.gesto(ID, "escuchar")
	_j.historia.comentar(ID, Copy.t("asedio24.ruido"))


func _percibir():
	var ojos: Vector3 = _gente.cabeza_global(ID)
	var nico: Vector3 = _j.nico.cam.global_position
	var distancia := ojos.distance_to(nico)
	var velocidad: Vector3 = _j.nico.velocity
	if not escucho and not distraido and distancia < 8. and Vector2(velocidad.x, velocidad.z).length() > 1.8:
		escucho = true
		_sonido = nico
		_gente.mirar(ID, nico)
		_gente.gesto(ID, "buscar_adentro")
	# Oye pasos a través del estante, pero no ve detrás de la chapa ni tiene
	# ojos en la nuca. Mientras busca una lata puede pasar Nico a su espalda.
	var frente: Vector3 = _gente._actores.hombre.raiz.global_basis.z
	if distancia > 6.5 or frente.dot((nico - ojos).normalized()) < .24:
		return
	if not detectado and _gente.ve(ojos, nico):
		detectado = true
		_gente.mirar(ID, nico)
		_gente._actores.hombre.velocidad = 2.15
		_j.sonido.cuerpo("golpe_tension")
		_j.historia.comentar(ID, Copy.t("asedio24.visto"))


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
	_trayecto.append_array(puntos)
	var dir: Vector3 = destino - puntos.back()
	_gente.mirar(ID, destino)
	_andar(puntos, 1.56, atan2(dir.x, dir.z))


func _ir_a_caja():
	# La salida es por el codo del mostrador aun si llega la ayuda a mitad de la vuelta.
	var puntos := _regreso + CAJA
	_trayecto = ENTRADA.duplicate()
	if not _regreso.is_empty():
		_trayecto.append(ESQUINA)
	_trayecto.append_array(CAJA)
	_avance = 0.
	_cambiar("busca")
	_gente.mirar(ID, HOJA)
	_andar(puntos, 2.15 if detectado else 1.53, -2.85)


func _avanzar_adentro(dt: float):
	_revision -= dt
	if _mirada > 0.:
		_mirada = maxf(0., _mirada - dt)
		if _mirada > 0.:
			return
		var actor = _gente._actores.hombre
		actor.camino.assign(_pendiente)
		actor.rumbo = _rumbo
		_pendiente.clear()
	if _revision <= 0:
		_revision = .12
		_percibir()
	if _gente.en_camino(ID):
		return
	_avance += dt
	match estado:
		"entra":
			_cambiar("escucha")
			_gente.reposo(ID, "escuchar")
			if not detectado and not distraido:
				_j.historia.comentar(ID, Copy.t("asedio24.llama"))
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
		"mira":
			if _tiempo >= (1.1 if detectado else 2.1):
				_ir_a_caja()
		"busca":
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
