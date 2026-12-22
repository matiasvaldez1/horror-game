extends Node3D
## Puesta del playón: Sergio en la caja cuando la tabla de tramos lo dice, y una visita con auto a la vez.
## La visita la pide el día (visitar): un auto entra, para junto al pico, alguien baja, espera a Nico y se
## va cuando lo despiden. El auto no bloquea el paso en movimiento.
## Los que vienen son los clientes sin trama: el camionero (cliente), don Oscar, el viajero y la familia de
## la rural. Julián y Camila no pasan por acá: lo de ellos es de acecho.gd y de culpa.gd.
## Cada modelo de auto se arma una sola vez (la primera que viene) y después se guarda oculto: una visita
## repetida no vuelve a armar ni a liberar mallas en pleno juego.
const Autos = preload("res://desvio_auto.gd")
const Personas = preload("res://personas.gd")
const Copy = preload("res://copy.gd")
const Tramos = preload("res://tramos.gd")
const SERGIO := Vector3(.3, 0, 1.45)
## Mientras Nico cobra, Sergio le deja la caja: da la vuelta por la punta oeste del mostrador y espera del
## lado de adentro, junto a la radio. RODEO es la vuelta, por el medio del pasillo y lejos de la esquina.
const SERGIO_APARTE := Vector3(-2.6, 0, 3.27)
const RODEO := [Vector3(-3.7, 0, 1.35), Vector3(-3.7, 0, 3.27)]
## Al salir de ahí, la punta de la góndola: recién después encara la puerta.
const ESQUINA := Vector3(-.2, 0, 1.3)
const PLAYA := Vector3(4.2, 0, -7.2)
## Desde la isla pasa por el centro de la puerta y espera del lado del público.
const CAJA := Vector3(-.38, 0, 1.32)
const HASTA_CAJA := [PLAYA, Vector3(.05, 0, -5.45), Vector3(0, 0, -2.9), CAJA]
const VIDRIO := Vector3(1.46, 0, -4.61)
const SALIR := [
	Vector3(.1, 0, -2.3), Vector3(0, 0, -5.3), Vector3(-6, 0, -5.6), Vector3(-16.5, 0, -6.3), Vector3(-17.3, 0, 4.1)
]
## Lo que se le puede pedir a una visita. Lo que el día no nombra queda así.
##   quien   el actor que baja (personas.gd).
##   auto    el modelo (desvio_auto.gd).
##   carga   se queda junto al surtidor (true) o camina hasta la ventanilla (false).
##   sitio   dónde se para, si no es el lugar de siempre: dos visitas no pisan la misma baldosa.
##   desde   "oeste" (los que van para El Tala) o "este".
##   hacia   "este" (sigue viaje), "oeste" (pega la vuelta) o "pueblo" (dobla para El Tala).
##   gesto   lo que hace mientras espera.
##   llama   el sonido con que avisa que llegó ("" si no avisa).
##   paso    metros por segundo al caminar.
const VISITA := {
	"quien": "cliente",
	"auto": "rural",
	"carga": true,
	"sitio": null,
	"desde": "oeste",
	"hacia": "este",
	"gesto": "",
	"llama": "aplausos",
	"paso": 1.52,
}
const PESADOS := ["pickup", "camion"]
var j
var auto_actual: Node3D
## "" | "llega" | "baja" | "camina" | "espera" | "vuelve" | "sube" | "sale"
var estado := ""
var etapa := ""
## La visita en curso, con todos los campos de VISITA. Vacía si no hay ninguna.
var visita := {}
var _gente
var _vidrio: Material
var _id := ""
var _reloj := 0.0
var _curva: Curve3D
var _largo := 0.0
var _avance := 0.0
var _velocidad := 0.0
var _motor: AudioStreamPlayer3D
var _mezcla := 0.0
var _bocina := 0.0
var _aviso := false
var _veces := 0
var _mirar_en := 0.
var _volver_en := 0.
var _sergio_sale := false
## Va camino a SERGIO_APARTE.
var _sergio_va := false
## Los autos ya armados, por modelo, con su motor.
var _autos := {}


func montar(juego):
	j = juego
	_gente = j.gente
	_vidrio = j.playa._cristal()
	_reparto()
	set_process(false)


func _reparto():
	# Los visitantes secundarios tienen sus propias caras, ropa y maneras de esperar.
	var oscar = _gente.vecino(
		j.g, "don_oscar", Copy.t("personas.nombre.hombre"), .965, "#af8768", "#97887c", "#846043", "#403735"
	)
	var p := Personas.Pieza.new()
	for lado in [-1, 1]:
		for alto in [.097, .125]:
			p.frente(.039 * lado, alto, .122, .061, .005, "#4a3b2c")
		for x in [-.029, .029]:
			p.frente(.039 * lado + x, .111, .123, .004, .028, "#4a3b2c")
	p.frente(0, .117, .123, .019, .005, "#695136")
	p.frente(0, .069, .116, .074, .014, "#806f62")
	p.terminar(oscar.cabeza, _gente._material)
	var viajero = _gente.vecino(
		j.g, "viajero", Copy.t("personas.nombre.hombre"), 1.024, "#c18d66", "#261b1c", "#385572", "#343f41"
	)
	p = Personas.Pieza.new()
	p.forma([[.48, .154, .142, -.055], [.537, .192, .137, -.054], [.602, .144, .111, -.048]], "#202638", 10)
	p.forma([[.21, .232, .169], [.241, .23, .169]], "#d8ccac", 10)
	p.terminar(viajero.cuerpo, _gente._material)


## Con quién habla Nico en el playón: la visita, si hay una, o Sergio cuando atiende la caja.
func interlocutor() -> String:
	if _id != "":
		return _id
	return "sergio" if _sergio_en_caja(etapa) else ""


## Hay alguien esperando a Nico.
func listo() -> bool:
	return estado == "espera" if _id != "" else _sergio_en_caja(etapa)


## Sergio atiende la caja en ese tramo: lo dice la tabla de tramos.
func _sergio_en_caja(id: String) -> bool:
	return Tramos.existe(id) and Tramos.rasgo(id, "caja") == "sergio"


## Cambio de tramo: pone o saca a Sergio. La visita en curso no se toca, salvo al retomar o al cerrar.
func fase(id: String, instantaneo := false):
	if etapa == id and not instantaneo:
		return
	var antes := etapa
	etapa = id
	if id == "":
		_limpiar()
		_gente.ocultar("sergio")
		_sergio_sale = false
		set_process(false)
		return
	set_process(true)
	if antes == "":
		j.playa.estacionar("ruta")
	if _sergio_en_caja(id):
		if not _gente._actores.sergio.raiz.visible or instantaneo:
			_gente.ubicar("sergio", SERGIO, -.15)
			_gente.mirar("sergio", j.nico.cam)
			_sergio_va = false
		_sergio_sale = false
	elif _sergio_en_caja(antes) and not instantaneo and _gente._actores.sergio.raiz.visible:
		_salir_sergio()
	elif not _sergio_sale or instantaneo:
		_gente.ocultar("sergio")
		_sergio_sale = false
	if instantaneo:
		_limpiar()


## Trae una visita. Con «instantaneo» ya está estacionada y esperando (al retomar o al saltar).
func visitar(datos: Dictionary, instantaneo := false):
	_limpiar()
	visita = VISITA.duplicate()
	visita.merge(datos, true)
	_id = visita.quien
	set_process(true)
	auto_actual = _auto_de(visita.auto)
	_motor = auto_actual.get_meta("motor")
	auto_actual.show()
	auto_actual.get_node("Puerta").rotation.y = 0.0
	auto_actual.get_node("Pasajeros").show()
	_colision(false)
	if instantaneo:
		_estacionar()
		_gente.ubicar(_id, _destino(), -.65 if visita.carga else 0.0)
		_esperar(false)
	else:
		_entrar()


func _auto_de(modelo: String) -> Node3D:
	if not _autos.has(modelo):
		var auto: Node3D = Autos.armar(j.g, modelo, _vidrio)
		add_child(auto)
		auto.set_meta("motor", j.sonido.motor_visita(auto, modelo in PESADOS))
		_autos[modelo] = auto
	return _autos[modelo]


func _salir_sergio():
	if not j.edificio.puertas.frente.abierta:
		j.accion_puerta("frente")
	_gente.mirar("sergio", null)
	_gente.andar("sergio", _salida_de_sergio(), 1.69, PI)
	_sergio_va = false
	_sergio_sale = true


## Desde donde esté, sin cortar por el mostrador ni por la góndola.
func _salida_de_sergio() -> Array:
	var p: Vector3 = _gente.posicion("sergio")
	var camino := []
	if p.z > RODEO[0].z + .5:
		if p.x > RODEO[1].x + .4:
			camino.append(RODEO[1])
		camino.append(RODEO[0])
	if p.x < ESQUINA.x:
		camino.append(ESQUINA)
	return camino + SALIR


## Le deja la caja a Nico durante el cobro. Con «instantaneo» ya está del otro lado (al retomar).
func apartar_sergio(instantaneo := false):
	if not _sergio_en_caja(etapa) or _sergio_sale or not _gente._actores.sergio.raiz.visible:
		return
	if instantaneo:
		_gente.ubicar("sergio", SERGIO_APARTE, PI / 2)
		_gente.mirar("sergio", j.nico.cam)
		_sergio_va = false
		return
	_gente.mirar("sergio", null)
	_gente.andar("sergio", RODEO + [SERGIO_APARTE], 1.6, PI / 2)
	_sergio_va = true


func _limpiar():
	if _id != "":
		_gente.ocultar(_id)
	if auto_actual:
		_motor.stop()
		_motor = null
		_colision(false)
		auto_actual.hide()
		auto_actual = null
	_id = ""
	visita = {}
	estado = ""
	_reloj = 0
	_bocina = 0
	_aviso = false


func _colision(activar: bool):
	auto_actual.get_node("Casco").collision_layer = 1 if activar else 0


func _estacionar():
	_motor.stop()
	auto_actual.position = j.playa.POS_DOS
	auto_actual.rotation.y = j.playa.ANG_DOS
	auto_actual.get_node("Faros").hide()
	auto_actual.get_node("Conductor").hide()
	_colision(not _estorba(auto_actual.transform))


func _destino() -> Vector3:
	if visita.sitio is Vector3:
		return visita.sitio
	return PLAYA if visita.carga else VIDRIO


## Al costado de la puerta del conductor, fuera de la chapa aunque el vehículo sea el camión.
func _chofer() -> Vector3:
	var ancho: float = auto_actual.get_node("Casco").get_child(0).shape.size.x
	return auto_actual.transform * Vector3(-ancho * .5 - .46, 0, .29)


func pasar_a_caja(retoma: bool):
	visita.sitio = CAJA
	visita.llama = ""
	apartar_sergio(retoma)
	if retoma:
		_gente.ubicar(_id, CAJA, 0.0)
		_esperar(false)
		return
	_gente.mirar(_id, null)
	_gente.andar(_id, HASTA_CAJA.slice(1), visita.paso, 0.0)
	_gente._actores[_id].area.collision_layer = 0
	estado = "camina"


func _camino() -> Array:
	if visita.sitio == CAJA:
		return [Vector3(3.968, 0, -7.65)] + HASTA_CAJA
	var meta := _destino()
	if visita.carga:
		return [Vector3(3.968, 0, -7.65), meta]
	return [Vector3(3.96, 0, -7.49), Vector3(3.24, 0, -5.92), Vector3(meta.x + .17, 0, -5.24), meta]


func _esperar(avisar: bool):
	estado = "espera"
	_reloj = 0
	_mirar_en = 5.4
	_volver_en = 0.
	_gente.mirar(_id, j.nico.cam)
	if visita.gesto != "":
		_gente.gesto(_id, visita.gesto)
	if avisar and visita.llama != "":
		j.sonido.play_fx(visita.llama, _destino() + Vector3.UP * 1.36)


## Mientras espera se ocupa de lo suyo: cada tanto mira el auto. Si Nico le habla, la conversación manda.
func _espera_viva():
	var a = _gente._actores[_id]
	if a.habla:
		_volver_en = 0.
		_mirar_en = _reloj + 3.6
		return
	if _volver_en > 0. and _reloj >= _volver_en:
		_volver_en = 0.
		_gente.mirar(_id, j.nico.cam)
	if _reloj < _mirar_en or a.gesto != "" or a.voz > .05:
		return
	_mirar_en = _reloj + a.azar.randf_range(8., 15.)
	_volver_en = _reloj + a.azar.randf_range(1.65, 2.6)
	_gente.mirar(_id, auto_actual.to_global(Vector3(.32, 1.18, .77)))


## La visita vuelve al auto y se va.
func despedir():
	if estado != "espera":
		return
	_gente.vigilar(_id, null, false)
	_gente.mirar(_id, null)
	var camino := _camino()
	camino.reverse()
	camino.pop_front()
	camino.append(_chofer())
	_gente.andar(_id, camino, 1.82, PI / 2, j.clima.intensidad)
	_gente._actores[_id].area.collision_layer = 0
	_gente.reposo(_id, "", 0.)
	estado = "vuelve"
	_reloj = 0


func _entrar():
	estado = "llega"
	# Los que van a El Tala llegan desde el oeste.
	var puntos := [Vector4(-52, -21.5, -PI / 2, 8), Vector4(2, -21.5, -PI / 2, 5), j.playa.ENTRA_OESTE]
	if visita.desde == "este":
		puntos = [Vector4(65, -24.4, PI / 2, 9), Vector4(18, -24.4, PI / 2, 5), j.playa.ENTRA_ESTE]
	puntos.append_array(j.playa.AL_PICO)
	_recorrido(puntos)


func _salir():
	estado = "sale"
	var pico := Vector4(j.playa.POS_DOS.x, j.playa.POS_DOS.z, j.playa.ANG_DOS, 2)
	var puntos := [pico, j.playa.SALIDA_DOS]
	match visita.hacia:
		"pueblo":
			# Elvira queda en z 60.8, la escuela está más allá de las últimas casas.
			puntos.append_array(
				[
					Vector4(16, -21.5, -PI / 2, 5),
					Vector4(43, -21.5, -PI / 2, 3),
					Vector4(49, -14.4, -PI, 3.5),
					Vector4(49, 28.3, -PI, 2.7),
					Vector4(49, 60, -PI, 7),
					Vector4(49, 118, -PI, 10)
				]
			)
		"oeste":
			puntos = [pico, Vector4(6.7, -17, .38, 3), Vector4(-4, -24.4, PI / 2, 4), Vector4(-89, -24.4, PI / 2, 16)]
		_:
			puntos.append_array([Vector4(17, -21.5, -PI / 2, 5), Vector4(115, -21.5, -PI / 2, 17)])
	_recorrido(puntos)


func _recorrido(puntos: Array):
	_reloj = 0
	_curva = Curve3D.new()
	_curva.bake_interval = .08
	for paso in puntos:
		var dir: Vector3 = Vector3(-sin(paso.z), 0, -cos(paso.z)) * paso.w
		_curva.add_point(Vector3(paso.x, 0, paso.y), -dir, dir)
	_largo = _curva.get_baked_length()
	_avance = 0.
	_velocidad = 16. if estado == "llega" else 0.
	_mezcla = 0.
	auto_actual.transform = _curva.sample_baked_with_rotation(0)
	auto_actual.get_node("Faros").show()
	auto_actual.get_node("Conductor").show()
	_colision(false)
	j.sonido.acelerar_visita(_motor, _velocidad, visita.auto in PESADOS)
	_motor.play()


func _estorba(pose: Transform3D) -> bool:
	var n: Vector3 = pose.affine_inverse() * j.nico.position
	var tam: Vector3 = auto_actual.get_node("Casco").get_child(0).shape.size
	return absf(n.x) < tam.x / 2 + .41 and absf(n.z) < tam.z / 2 + .45


func _mover(dt: float):
	# Velocidad en m/s según la distancia al surtidor. Separar el último giro
	# de la recta evita pasar la bomba a velocidad de ruta.
	var resta := _largo - _avance
	var meta: float
	if estado == "llega":
		meta = minf(sqrt(4.6 * resta), 3.05 + 13. * smoothstep(10., 46., resta))
	else:
		meta = 3.2 + 13.0 * smoothstep(9., 34., _avance)
		if visita.hacia == "pueblo":
			meta = minf(meta, 5.0 + 6. * smoothstep(0., 17., absf(_avance - 57.)))
	_velocidad = minf(meta, _velocidad + dt * 3.2)
	var distancia := minf(_largo, _avance + dt * _velocidad)
	var pose := _curva.sample_baked_with_rotation(distancia, true)
	_mezcla -= dt
	if _mezcla <= 0:
		j.sonido.acelerar_visita(_motor, _velocidad, visita.auto in PESADOS)
		_mezcla = .1
	if _estorba(pose):
		_velocidad = 0.
		if _bocina <= 0:
			j.sonido.play_fx("bocina", auto_actual.position)
			_bocina = 8.0
			# Al despistado que sigue en el medio se le repite cada tres bocinazos.
			_veces += 1
			if not _aviso or _veces % 3 == 0:
				j.hud.aviso(Copy.t("visita.correrse"), 3.5)
				_aviso = true
		return
	_reloj += dt
	var avance := auto_actual.position.distance_to(pose.origin)
	auto_actual.transform = pose
	_avance = distancia
	for rueda in auto_actual.get_node("Ruedas").get_children():
		rueda.rotate_x(-avance / rueda.get_child(0).scale.x)
	if distancia < _largo:
		return
	if estado == "sale":
		_limpiar()
		return
	_estacionar()
	estado = "baja"
	_reloj = 0
	_gente.ubicar(_id, _chofer(), -.6)
	_gente.transicion(_id, "bajar_auto")
	_gente._actores[_id].area.collision_layer = 0


func _process(dt: float):
	if j.pausa:
		return
	if _sergio_va and not _gente.en_camino("sergio"):
		_sergio_va = false
		_gente.mirar("sergio", j.nico.cam)
	# Nico llega desde la playa y puede acercarse por ambos lados de la caja.
	if _sergio_en_caja(etapa) and not _sergio_sale and not _sergio_va:
		var hacia: Vector3 = j.nico.position - _gente.posicion("sergio")
		var metros := Vector2(hacia.x, hacia.z).length()
		if metros > .38 and metros < 5.5:
			_gente._actores.sergio.rumbo = atan2(hacia.x, hacia.z)
	if _sergio_sale and not _gente.en_camino("sergio"):
		_gente.ocultar("sergio")
		_sergio_sale = false
	if not auto_actual:
		return
	if visita.sitio == CAJA and estado in ["camina", "vuelve"]:
		var z: float = _gente.posicion(_id).z
		if absf(z + 4.) < 2. and not j.edificio.puertas.frente.abierta:
			j.accion_puerta("frente")
	_bocina -= dt
	var nene: Node3D = auto_actual.get_node_or_null("Pasajeros/Nene")
	if nene:
		# El de atrás se da vuelta cuando el que bajó le hace señas.
		var saludo: bool = estado == "espera" and _gente._actores[_id].gesto == "saludo_corto"
		nene.rotation.y = lerp_angle(nene.rotation.y, 1.6 if saludo else 0., 1. - exp(-dt * 3.))
	if estado in ["llega", "sale"]:
		_mover(dt)
		return
	if auto_actual.get_node("Casco").collision_layer == 0 and not _estorba(auto_actual.transform):
		_colision(true)
	_reloj += dt
	match estado:
		"baja", "sube":
			var sube := estado == "sube"
			var dur := .9 if sube else 1.1
			auto_actual.get_node("Puerta").rotation.y = -.76 * sin(PI * minf(1., _reloj / dur))
			if _reloj < dur:
				return
			j.sonido.play_fx("portazo", _chofer() + Vector3.UP)
			if sube:
				_gente.ocultar(_id)
				_salir()
			else:
				estado = "camina"
				_reloj = 0
				_gente.andar(_id, _camino(), visita.paso, -.65 if visita.carga else 0.0, j.clima.intensidad)
				_gente._actores[_id].area.collision_layer = 0
		"espera":
			_espera_viva()
		"camina":
			if not _gente.en_camino(_id):
				_gente._actores[_id].area.collision_layer = 2
				_esperar(true)
		"vuelve":
			if not _gente.en_camino(_id):
				_gente.transicion(_id, "subir_auto")
				estado = "sube"
				_reloj = 0
