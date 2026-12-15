extends CharacterBody3D
signal pisada
var cam := Camera3D.new()
var altura := 1.7
var sensibilidad := .0023
var distancia := 0.0
var fase := 0.0
var enfocar := false
var balanceo := true
var intensidad_balanceo := 1.0
var movimiento := "WASD"
const GIROS := {KEY_RIGHT: Vector2.RIGHT, KEY_LEFT: Vector2.LEFT, KEY_DOWN: Vector2.DOWN, KEY_UP: Vector2.UP}
var teclas: Array = [KEY_W, KEY_A, KEY_S, KEY_D]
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
	position = Vector3(-.17, .04, 4.27)
	rotation.y = .04
	cam.position = Vector3.UP * altura
	cam.rotation.x = -.157
	velocity = Vector3.ZERO
	# La mirada se puso de nuevo: lo que quede del gesto se vuelve a sumar desde acá.
	_gesto_puesto = Vector3.ZERO


func aplicar_gesto():
	var d := gesto - _gesto_puesto
	if d == Vector3.ZERO:
		return
	cam.rotation.x += d.x
	cam.rotation.y += d.y
	cam.fov -= d.z
	_gesto_puesto = gesto


func mirar(delta: Vector2):
	rotate_y(-delta.x * sensibilidad)
	cam.rotation.x = clampf(cam.rotation.x - delta.y * sensibilidad, -1.45, 1.45)


func eje(pos, neg) -> float:
	return float(Input.is_physical_key_pressed(pos)) - float(Input.is_physical_key_pressed(neg))


func direccion_marcha() -> Vector3:
	var marcha := Vector3(eje(teclas[3], teclas[1]), 0, eje(teclas[2], teclas[0])).normalized()
	if movimiento == "WASD + IJKL":
		marcha = (marcha + Vector3(eje(KEY_L, KEY_J), 0, eje(KEY_K, KEY_I))).normalized()
	elif movimiento == "WASD + ↑↓←→":
		marcha = (marcha + Vector3(eje(KEY_RIGHT, KEY_LEFT), 0, eje(KEY_DOWN, KEY_UP))).normalized()
	return marcha


func direccion_mirada() -> Vector2:
	if movimiento == "WASD + ↑↓←→":
		return Vector2.ZERO
	var giro := Vector2.ZERO
	for k in GIROS:
		if k not in teclas and Input.is_physical_key_pressed(k):
			giro += GIROS[k]
	return giro


func caminar(dt: float):
	var marcha := direccion_marcha()
	var velocidad := 3.65 if Input.is_key_pressed(KEY_SHIFT) else 2.04
	if enfocar:
		velocidad = 1.23
	var objetivo := transform.basis * marcha * velocidad
	velocity.x = move_toward(velocity.x, objetivo.x, dt * 16)
	velocity.z = move_toward(velocity.z, objetivo.z, dt * 16)
	velocity.y = -1.4 if is_on_floor() else velocity.y - dt * 16
	var antes := position
	move_and_slide()
	var paso := Vector2(position.x - antes.x, position.z - antes.z).length()
	if is_on_floor():
		distancia += paso
		fase += paso * 4.2
		if distancia >= .75:
			distancia = 0
			pisada.emit()
	if position.y < -1.5:
		inicio()
	var mov := sin(fase * 2.0) * .014 * intensidad_balanceo if paso > .001 and balanceo and not enfocar else 0.0
	cam.position.y = lerpf(cam.position.y, altura + mov, minf(dt * 15, 1.0))
	cam.fov = move_toward(cam.fov, (37.0 if enfocar else campo_visual) - _gesto_puesto.z, dt * 145)
	mirar(direccion_mirada() * dt * 1.97 / sensibilidad)


func apuntar(excluir: RigidBody3D = null) -> CollisionObject3D:
	var desde := cam.global_position
	var hasta := desde - cam.global_basis.z * 2.55
	var mundo := get_world_3d().direct_space_state
	var consulta := PhysicsRayQueryParameters3D.create(desde, hasta, 2 | 4)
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
