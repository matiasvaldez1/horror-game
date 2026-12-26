extends CharacterBody3D
const Copy = preload("res://copy.gd")
signal pisada
## Destinos de entrega que no deben tapar objetos al recogerlos.
const CAPA_ENTREGA := 8
var cam := Camera3D.new()
var altura := 1.7
var agachado := false
## El día lo agacha sin la tecla (el miércoles, agarrando al perro del collar): mientras dure, queda abajo.
var agache_fijo := false
const AGACHARSE := [
	KEY_CTRL,
	KEY_V,
	KEY_B,
	KEY_N,
	KEY_H,
	KEY_G,
	KEY_Y,
	KEY_U,
	KEY_P,
	KEY_O,
	KEY_F,
	KEY_T,
	KEY_R,
	KEY_X,
	KEY_Q,
	KEY_A,
	KEY_E
]
var _bajar := 0.
var sentado := false
## En metros por segundo. Cero devuelve la marcha a pie.
var velocidad_bici := 0.0
var subiendo_bici := false
var manubrio := 0.
var _frenado := 0.
var limite_camino: Callable
var sensibilidad := .0023
var distancia := 0.0
var fase := 0.0
var enfocar := false
var balanceo := true
var intensidad_balanceo := 1.0
## Esquema de Ajustes («WASD», «WASD + IJKL», «WASD + ↑↓←→» o «personal») y cómo se lee en este teclado.
var esquema := "WASD"
var movimiento := "WASD"
const GIROS := {KEY_RIGHT: Vector2.RIGHT, KEY_LEFT: Vector2.LEFT, KEY_DOWN: Vector2.DOWN, KEY_UP: Vector2.UP}
const FLECHAS := {KEY_UP: "↑", KEY_LEFT: "←", KEY_DOWN: "↓", KEY_RIGHT: "→"}
var teclas: Array = [KEY_W, KEY_A, KEY_S, KEY_D]
## Lo que se reasigna en Ajustes además de caminar. Un número positivo es una tecla física (la posición,
## no la letra: en AZERTY la Q de fábrica es la A); uno negativo, un botón del mouse (-2, el clic derecho).
## El valor de fábrica es también la tecla con que el resto del juego reconoce la acción: traducir()
## convierte lo que se apretó en esa tecla, y turno.gd, hud.gd y pantallas.gd no se enteran del cambio.
const ACCIONES := {
	"usar": KEY_E,
	"tomar": KEY_R,
	"dejar": KEY_Q,
	"inspeccionar": -MOUSE_BUTTON_RIGHT,
	"girar": KEY_Z,
	"girar_otro": KEY_X,
	"enderezar": KEY_T,
	"correr": KEY_SHIFT,
	"celular": KEY_C,
	"ronda": KEY_TAB,
}
## Lo que se puede asignar a una acción además de las letras: no se pisan Esc, Enter ni Espacio, que mandan
## en los menús, ni el clic izquierdo, que agarra y revolea.
const SUELTAS := [KEY_TAB, KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_CAPSLOCK]
const BOTONES := [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_XBUTTON1, MOUSE_BUTTON_XBUTTON2]
var acciones := ACCIONES.duplicate()
var invertir_y := false
## De 0 a 1: cuánto tarda la mirada en alcanzar al mouse. En cero, nada.
var suavizado := 0.0
var _pendiente := Vector2.ZERO
## Cuánto del cabeceo del sorbo llega a la cámara (Menos destellos y el balanceo apagado lo achican).
var cabeceo := 1.0
## El cierre del lente al mirar de cerca. Con «Muy grande» se acerca más para leer carteles chicos.
var lupa := 37.0
var campo_visual := 65.0
## Lo que un gesto (el sorbo del mate) suma a la mirada: cabeceo y giro en radianes, cierre del lente
## en grados. Se aplica como diferencia: el mouse sigue mandando y al volver a cero queda como estaba.
var gesto := Vector3.ZERO
var _gesto_puesto := Vector3.ZERO


func _ready():
	var capsula := CapsuleShape3D.new()
	capsula.radius = .256
	capsula.height = 1.78
	var forma := CollisionShape3D.new()
	forma.shape = capsula
	forma.position.y = .90
	add_child(forma)
	# Nico no empuja ni frena los objetos sueltos.
	collision_layer = 16
	collision_mask = 1
	add_child(cam)
	floor_snap_length = .18
	cam.near = .04
	cam.far = 135
	cam.fov = campo_visual
	cam.current = true
	inicio()


func inicio():
	distancia = 0.
	fase = 0.
	agachado = false
	agache_fijo = false
	_bajar = 0.
	position = Vector3(-.17, .04, 4.27)
	rotation.y = .04
	cam.position = Vector3.UP * altura
	cam.rotation.x = -.157
	velocity = Vector3.ZERO
	# La mirada se puso de nuevo: lo que quede del gesto se vuelve a sumar desde acá.
	_gesto_puesto = Vector3.ZERO


func aplicar_gesto():
	var puesto := Vector3(gesto.x * cabeceo, gesto.y, gesto.z)
	var d := puesto - _gesto_puesto
	if d == Vector3.ZERO:
		return
	cam.rotation.x += d.x
	cam.rotation.y += d.y
	cam.fov -= d.z
	_gesto_puesto = puesto


## La mirada con el mouse: respeta el eje invertido y el suavizado de Ajustes.
func mirar(delta: Vector2):
	if subiendo_bici:
		return
	if invertir_y:
		delta.y = -delta.y
	if suavizado <= 0.0:
		girar_vista(delta)
	else:
		_pendiente += delta


func girar_vista(delta: Vector2):
	rotate_y(-delta.x * sensibilidad)
	cam.rotation.x = clampf(cam.rotation.x - delta.y * sensibilidad, -1.45, 1.45)


func _process(dt: float):
	if subiendo_bici:
		_pendiente = Vector2.ZERO
		return
	if _pendiente == Vector2.ZERO:
		return
	# Con 1 tarda un cuarto de segundo en llegar; el resto queda para el cuadro que sigue.
	var parte := 1.0 - pow(.001, dt / lerpf(.02, .25, suavizado))
	var paso := _pendiente * minf(1.0, parte)
	if _pendiente.length() < .05:
		paso = _pendiente
	_pendiente -= paso
	girar_vista(paso)


## La tecla física (positiva) o el botón del mouse (negativo) de un evento; cero si no es ninguno.
static func codigo(e: InputEvent) -> int:
	if e is InputEventKey:
		return e.physical_keycode if e.physical_keycode != KEY_NONE else e.keycode
	if e is InputEventMouseButton and e.button_index in BOTONES:
		return -e.button_index
	return 0


## El mismo evento con la tecla de fábrica de su acción: caminar se vuelve flechas (para los menús), una
## acción reasignada vuelve a su tecla y lo asignable que quedó libre no hace nada. Lo demás pasa igual.
func traducir(e: InputEvent) -> InputEvent:
	var k := codigo(e)
	if k == 0:
		return e
	var i := teclas.find(k)
	if i >= 0:
		return _como(e, [KEY_UP, KEY_LEFT, KEY_DOWN, KEY_RIGHT][i])
	for accion in acciones:
		if acciones[accion] == k:
			return _como(e, ACCIONES[accion])
	if k == KEY_M:
		return _como(e, KEY_M)
	if asignable(k):
		return _como(e, KEY_NONE)
	return e


func _como(e: InputEvent, destino: int) -> InputEvent:
	var eco: bool = e is InputEventKey and e.echo
	if destino < 0 and not eco:
		var b := InputEventMouseButton.new()
		b.button_index = -destino as MouseButton
		b.pressed = e.is_pressed()
		if e is InputEventMouseButton:
			b.position = e.position
			b.global_position = e.global_position
		return b
	var t := InputEventKey.new()
	t.keycode = maxi(destino, 0) as Key
	t.physical_keycode = t.keycode
	t.pressed = e.is_pressed()
	t.echo = eco
	return t


## Una tecla o botón que se puede asignar a una acción (sin mirar si ya lo usa otra).
static func asignable(k: int) -> bool:
	if k < 0:
		return -k in BOTONES
	return (k >= KEY_A and k <= KEY_Z) or k in SUELTAS


func apretada(accion: String) -> bool:
	var k: int = acciones[accion]
	return Input.is_physical_key_pressed(k) if k > 0 else Input.is_mouse_button_pressed(-k)


## Cómo se llama en pantalla una tecla física en el teclado de quien juega: en AZERTY la Q física es «A».
static func nombre(k: int) -> String:
	if k < 0:
		match -k:
			MOUSE_BUTTON_RIGHT:
				return Copy.t("ajustes.boton.der")
			MOUSE_BUTTON_MIDDLE:
				return Copy.t("ajustes.boton.medio")
			MOUSE_BUTTON_XBUTTON1:
				return Copy.t("ajustes.boton.4")
			MOUSE_BUTTON_XBUTTON2:
				return Copy.t("ajustes.boton.5")
		return "?"
	if k in FLECHAS:
		return FLECHAS[k]
	var letra := k
	if k >= KEY_A and k <= KEY_Z and DisplayServer.get_name() != "headless":
		var leida := DisplayServer.keyboard_get_label_from_physical(k as Key)
		if leida != KEY_NONE:
			letra = leida
	if letra == KEY_SHIFT:
		return Copy.t("ajustes.tecla.shift")
	if letra == KEY_CTRL:
		return Copy.t("ajustes.tecla.ctrl")
	if letra == KEY_CAPSLOCK:
		return Copy.t("ajustes.tecla.mayusculas")
	return OS.get_keycode_string(letra as Key)


func rotulo(accion: String) -> String:
	return nombre(acciones[accion])


## El esquema con las letras de este teclado: en AZERTY, «WASD» se lee «ZQSD».
func rotular_esquema(id: String) -> String:
	var fisicas := {"WASD": [KEY_W, KEY_A, KEY_S, KEY_D], "IJKL": [KEY_I, KEY_J, KEY_K, KEY_L]}
	var partes := []
	for parte in id.split(" + "):
		partes.append("".join(fisicas[parte].map(nombre)) if parte in fisicas else parte)
	return " + ".join(partes)


func tecla_bolsillos() -> String:
	return "0" if KEY_I in teclas or KEY_I in acciones.values() or esquema == "WASD + IJKL" else "I"


## Las teclas de cada acción quedan a mano de los textos: «[{tecla_usar}]  Abrir».
func publicar():
	var datos := {}
	for accion in acciones:
		datos["tecla_" + accion] = rotulo(accion)
	datos.tecla_girar = rotulo("girar") + " " + rotulo("girar_otro")
	datos.erase("tecla_girar_otro")
	datos.tecla_caminar = movimiento
	datos.tecla_mapa = "F6" if KEY_M in acciones.values() or KEY_M in teclas else nombre(KEY_M)
	datos.tecla_bolsillos = tecla_bolsillos()
	Copy.globales = datos


## Una tecla que también es de una acción (la J del esquema IJKL asignada a dejar) no camina.
func eje(pos, neg) -> float:
	var libres := acciones.values()
	var a := float(Input.is_physical_key_pressed(pos) and (pos in teclas or pos not in libres))
	var b := float(Input.is_physical_key_pressed(neg) and (neg in teclas or neg not in libres))
	return a - b


func direccion_marcha() -> Vector3:
	var marcha := Vector3(eje(teclas[3], teclas[1]), 0, eje(teclas[2], teclas[0])).normalized()
	if esquema == "WASD + IJKL":
		marcha = (marcha + Vector3(eje(KEY_L, KEY_J), 0, eje(KEY_K, KEY_I))).normalized()
	elif esquema == "WASD + ↑↓←→":
		marcha = (marcha + Vector3(eje(KEY_RIGHT, KEY_LEFT), 0, eje(KEY_DOWN, KEY_UP))).normalized()
	return marcha


func direccion_mirada() -> Vector2:
	if esquema == "WASD + ↑↓←→":
		return Vector2.ZERO
	var giro := Vector2.ZERO
	for k in GIROS:
		if k not in teclas and Input.is_physical_key_pressed(k):
			giro += GIROS[k]
	return giro


## Es una postura al caminar. C queda para el teléfono, M para el mapa,
## IJKL para el esquema extendido y las flechas para orientar la vista.
func tecla_agacharse() -> Key:
	for k in AGACHARSE:
		if k not in teclas and acciones.find_key(k) == null:
			return k
	return KEY_NONE


func caminar(dt: float):
	agachado = (
		not sentado
		and not subiendo_bici
		and velocidad_bici <= 0.
		and (agache_fijo or Input.is_physical_key_pressed(tecla_agacharse()))
	)
	# bicicleta.gd desplaza la cápsula hasta el asiento, incluida la prueba de colisión.
	if subiendo_bici:
		return
	var marcha := direccion_marcha()
	var velocidad := 3.65 if apretada("correr") else 2.04
	if enfocar:
		velocidad = 1.23
	if not sentado:
		_bajar = move_toward(_bajar, .82 if agachado else 0., 2.3 * dt)
		_desplazar(dt, marcha, .95 if agachado else velocidad)
	else:
		_bajar = 0.
		velocity = Vector3.ZERO
	cam.fov = move_toward(cam.fov, (lupa if enfocar else campo_visual) - _gesto_puesto.z, dt * 145)
	var giro := direccion_mirada()
	if invertir_y:
		giro.y = -giro.y
	girar_vista(giro * dt * 1.97 / sensibilidad)


func centrar_bici():
	manubrio = 0.
	_frenado = 0.
	_pendiente = Vector2.ZERO


func _desplazar(dt: float, marcha: Vector3, velocidad: float):
	if velocidad_bici > 0.0:
		# Primero frena. Sólo recula si se sigue apretando S una vez detenido.
		var avance := -velocity.dot(transform.basis.z)
		var rapidez := absf(avance)
		if marcha.z > 0. and avance <= .01:
			_frenado += dt
		else:
			_frenado = 0.
		if marcha.z > 0.:
			avance = move_toward(avance, -1.1 if _frenado > .24 else 0., dt * (8.8 if avance > 0. else 2.6))
		elif marcha.z < 0.:
			avance = move_toward(avance, velocidad_bici, dt * lerpf(4., 2.25, smoothstep(1., 5., rapidez)))
		else:
			avance = move_toward(avance, 0., dt * (1.15 + .26 * rapidez))
		# A poca velocidad se puede maniobrar cerrado. En ruta, una corrección
		# breve no debe desviar a Nico una cuadra entera.
		manubrio = move_toward(manubrio, signf(marcha.x), dt * (10. if is_zero_approx(marcha.x) else 7.))
		var giro := lerpf(1.95, 1.12, smoothstep(1.4, velocidad_bici, rapidez))
		rotate_y(-manubrio * dt * giro * clampf(avance / .8, -1., 1.))
		velocity.x = -transform.basis.z.x * avance
		velocity.z = -transform.basis.z.z * avance
	else:
		var objetivo := transform.basis * marcha * velocidad
		velocity.x = move_toward(velocity.x, objetivo.x, dt * 16)
		velocity.z = move_toward(velocity.z, objetivo.z, dt * 16)
	velocity.y = -1.4 if is_on_floor() else velocity.y - dt * 16
	var antes := position
	if limite_camino.is_valid():
		velocity = limite_camino.call(position, velocity)
	move_and_slide()
	# Un empujón, la inercia al soltar la tecla o la corrección de una
	# colisión no son zancadas. Tampoco contar saltos de posición.
	var paso := 0.
	if is_on_floor() and velocidad_bici <= 0.0 and not marcha.is_zero_approx():
		paso = minf(Vector2(position.x - antes.x, position.z - antes.z).length(), velocidad * dt)
		distancia += paso
		var zancada := lerpf(.75, 1.07, smoothstep(2., 3.65, velocidad))
		fase += PI * paso / zancada
		if distancia >= zancada:
			distancia -= zancada
			pisada.emit()
	else:
		distancia = 0.
	if position.y < -1.5:
		inicio()
	var mov := (
		sin(fase * 2.0) * .014 * intensidad_balanceo
		if paso > .001 and balanceo and not enfocar and velocidad_bici <= 0.0
		else 0.0
	)
	var altura_ojo := altura - .14 if velocidad_bici > 0.0 else altura + mov - _bajar
	cam.position.y = lerpf(cam.position.y, altura_ojo, minf(dt * 15, 1.0))


func apuntar(excluir: RigidBody3D = null) -> CollisionObject3D:
	var desde := cam.global_position
	var hasta := desde - cam.global_basis.z * 2.55
	var mundo := get_world_3d().direct_space_state
	var capas := 2 | 4
	if excluir and not excluir.has_meta("pose"):
		capas |= CAPA_ENTREGA
	var consulta := PhysicsRayQueryParameters3D.create(desde, hasta, capas)
	consulta.collide_with_areas = true
	consulta.collide_with_bodies = true
	if excluir:
		consulta.exclude = [excluir.get_rid()]
	consulta.hit_from_inside = true
	var blanco := mundo.intersect_ray(consulta)
	if blanco.is_empty():
		return null
	# Las áreas pueden sobresalir unos centímetros del mueble pero no se usan a través de paredes.
	var bloqueo := PhysicsRayQueryParameters3D.create(desde, blanco.position, 1, [get_rid()])
	var otro := mundo.intersect_ray(bloqueo)
	if not otro.is_empty() and otro.position.distance_to(blanco.position) > .14:
		return null
	# Con las manos vacías, lo suelto que quedó adentro de un área (la bombilla en la pileta o
	# al pie de la radio) se agarra: el área no lo tapa. Lo que se para (la pava sobre el anafe)
	# tiene que estar adentro del todo, para que el anafe se siga prendiendo.
	if not excluir and blanco.collider is Area3D:
		var cosa := mundo.intersect_ray(PhysicsRayQueryParameters3D.create(desde, hasta, 4))
		if not cosa.is_empty() and cosa.collider is RigidBody3D:
			var tapado := mundo.intersect_ray(PhysicsRayQueryParameters3D.create(desde, cosa.position, 1, [get_rid()]))
			if tapado.is_empty():
				var bola := SphereShape3D.new()
				bola.radius = .001 if cosa.collider.has_meta("parado") else .03
				var cerca := PhysicsShapeQueryParameters3D.new()
				cerca.shape = bola
				cerca.transform = Transform3D(Basis.IDENTITY, cosa.collider.global_position)
				cerca.collision_mask = 2
				cerca.collide_with_areas = true
				cerca.collide_with_bodies = false
				for r in mundo.intersect_shape(cerca, 8):
					if r.collider == blanco.collider:
						return cosa.collider
	return blanco.collider
