extends "res://tmp_qa_manos_base.gd"

func revolear(b: RigidBody3D, desde: Vector3, hacia: Vector3, carga := .9):
	await mirar(desde, hacia)
	o.agarrar(b)
	await cuadros(8)
	boton(MOUSE_BUTTON_LEFT, true)
	await segundos(carga)
	boton(MOUSE_BUTTON_LEFT, false)

func bolsa() -> RigidBody3D:
	var t: Dictionary = j.tareas.tachos["tacho_playon"]
	if t.estado == "lleno":
		j.tareas.ejecutar(null, area("tacho_playon"))
		o.soltar(false)
	return t.bolsa

func seguir(id: String, b: RigidBody3D):
	var maxy := -10.0
	for i in 150:
		await physics_frame
		maxy = maxf(maxy, b.global_position.y)
	await segundos(2.0)
	print("%s: altura max %.2f, final %s, visible %s, dormido %s" % [id, maxy, str(b.global_position), b.visible, b.sleeping])

func prueba():
	for carga in [.25, .35, .45]:
		for id in ["bolsa", "balde", "varilla", "lata_vacia"]:
			var b: RigidBody3D = bolsa() if id == "bolsa" else obj(id)
			var desde := Vector3(0, .02, -5.4)
			await revolear(b, desde, desde + Vector3(0, 1.6 + 2.6, -1.5), carga)
			await seguir("carga %.2f %s" % [carga, id], b)
	# Hacia afuera del mapa, por atrás del contenedor y por el costado.
	for dir in [Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(-1, 0, 0)]:
		var b := bolsa()
		var desde := Vector3(10.0, .02, 6.0) if dir.z > 0 else (Vector3(14.0, .02, -2.0) if dir.x > 0 else Vector3(-14.0, .02, -2.0))
		await revolear(b, desde, desde + Vector3(0, 1.6 + 1.0, 0) + dir, .9)
		await seguir("bolsa hacia " + str(dir), b)
