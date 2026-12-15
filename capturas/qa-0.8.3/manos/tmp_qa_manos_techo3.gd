extends "res://tmp_qa_manos_techo.gd"

func prueba():
	var l := obj("lata_vacia")
	l.global_position = Vector3(0, 6, -10)
	l.linear_velocity = Vector3.ZERO
	await segundos(2.0)
	print("lata soltada sobre la marquesina: ", l.global_position)
	# Bolsa en el techo del shop: ¿alguien la rescata con el tiempo? ¿se puede apuntar?
	var b := bolsa()
	await revolear(b, Vector3(1.5, .02, -5.6), Vector3(1.5, .02, -5.6) + Vector3.UP * 1.6 + Vector3(0, 2.5, 1), .9)
	await segundos(40.0)
	print("bolsa a los 40s: ", b.global_position, " estado tacho: ", j.tareas.tachos["tacho_playon"].estado)
	for p in [Vector3(1.4, .02, -5.5), Vector3(1.4, .02, -1.5), Vector3(1.4, .02, -4.6)]:
		await mirar(p, b.global_position)
		print("   apuntando desde ", p, ": blanco=", j.blanco)
	var v := obj("varilla")
	await revolear(v, Vector3(1.5, .02, -5.6), Vector3(1.5, .02, -5.6) + Vector3.UP * 1.6 + Vector3(0, 2.5, 1), .9)
	await segundos(10.0)
	print("varilla a los 10s: ", v.global_position)
