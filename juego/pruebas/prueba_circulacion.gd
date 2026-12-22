extends "res://pruebas/arnes_dias.gd"
## El recorrido completo con el cuerpo de Nico. Una prueba de cada mueble por separado no detecta
## que la salida de un pasillo desemboca contra otro mueble, o que no se puede doblar en la esquina.
const Miercoles = preload("res://dia_miercoles.gd")


func probar():
	await escena()
	await campana(j, false, true)
	soltar_pantallas()
	for id in j.edificio.puertas:
		j.edificio.abrir_de_una(id, true)
	await physics_frame
	await physics_frame
	var cuerpo: CollisionShape3D = j.nico.find_children("*", "CollisionShape3D", false, false)[0]
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cuerpo.shape
	q.collision_mask = j.nico.collision_mask
	var frente := Vector2(0, -2.8)
	var caja := Vector2(-.42, 3.6)
	var paso := Vector2(2.37, 3.55)
	var patio := Vector2(9.45, 2)
	var fondo := Vector2(9.45, 6.6)
	var tapas := [Vector2(0, -5.4), Vector2(-4.9, -7.3)]
	for boca in j.tareas.BOCAS.values():
		tapas.append(Vector2(boca.x, boca.z + 1.25))
	_recorrer(q, "puerta a los dos medidores", tapas)
	_recorrer(q, "playón a caja", [Vector2(0, -5.4), frente, Vector2(2.37, .3), paso, caja])
	_recorrer(
		q,
		"vuelta por las góndolas",
		[
			caja,
			Vector2(-3.8, 3.6),
			Vector2(-4.4, 1.3),
			Vector2(-4.4, -2.2),
			frente,
		]
	)
	var irma := []
	for p in Miercoles.IRMA_ENTRA:
		irma.append(Vector2(p.x, p.z))
	_recorrer(q, "Irma entra por la puerta", irma)
	_recorrer(
		q,
		"depósito al baño",
		[
			paso,
			Vector2(3, 2.6),
			Vector2(6.6, 2.6),
			Vector2(7.5, 2),
			patio,
			Vector2(9.45, -.1),
			Vector2(11.2, -.1),
			Vector2(11.2, -2.2),
		]
	)
	# Un solo rayo por el centro daba por bueno un giro que obligaba a caminar al milímetro.
	for margen in [-.33, .0, .33]:
		_recorrer(q, "cruce del depósito", [Vector2(3.4, 2.06 + margen), Vector2(9.37, 2.06 + margen)])
		_recorrer(
			q, "bajo la parra", [Vector2(7.98, -2.94), Vector2(8.06, -.13 + margen), Vector2(11.12, -.13 + margen)]
		)
		_recorrer(
			q,
			"girar en el baño",
			[
				Vector2(11.16 + margen, .42),
				Vector2(11.16 + margen, -2.26),
				Vector2(9.86, -2.26),
				Vector2(10.72, -2.26),
				Vector2(10.72, -3.22),
			]
		)
	_recorrer(q, "patio a la tranquera", [patio, fondo, Vector2(9.1, 8.75), Vector2(6, 8.7), Vector2(6, 9.6)])
	_recorrer(
		q,
		"generador y vuelta al frente",
		[
			fondo,
			Vector2(10.9, 7.3),
			Vector2(13.3, 7.3),
			Vector2(13.3, -4.8),
		]
	)
	d.detener()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("CIRCULACIÓN · ", fallos, " fallos")
	quit(1 if fallos else 0)


func _recorrer(q: PhysicsShapeQueryParameters3D, tramo: String, puntos: Array):
	var espacio: PhysicsDirectSpaceState3D = j.nico.get_world_3d().direct_space_state
	for i in range(1, puntos.size()):
		var a: Vector2 = puntos[i - 1]
		var b: Vector2 = puntos[i]
		# A la altura del pequeño umbral. cast_motion ignora lo que ya toca al salir.
		q.transform = Transform3D(Basis(), Vector3(a.x, .94, a.y))
		q.motion = Vector3.ZERO
		ver(espacio.intersect_shape(q, 1).is_empty(), "%s · salida libre en %s" % [tramo, a])
		q.motion = Vector3(b.x - a.x, 0, b.y - a.y)
		var libre := espacio.cast_motion(q)[0]
		ver(libre == 1.0, "%s · de %s a %s, obstáculo en %s" % [tramo, a, b, a.lerp(b, libre)])
