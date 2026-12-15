extends "res://tmp_qa_manos_techo.gd"

func prueba():
	for c in [["lata_vacia", Vector3(0, .02, -5.0), Vector3(0, 4, -1)], ["balde", Vector3(0, .02, -5.0), Vector3(0, 4, -1)],
			["lata_vacia", Vector3(1.5, .02, -5.6), Vector3(0, 2.5, 1)], ["balde", Vector3(1.5, .02, -5.6), Vector3(0, 2.5, 1)],
			["bolsa", Vector3(1.5, .02, -5.6), Vector3(0, 2.5, 1)], ["varilla", Vector3(1.5, .02, -5.6), Vector3(0, 2.5, 1)]]:
		var b: RigidBody3D = bolsa() if c[0] == "bolsa" else obj(c[0])
		await revolear(b, c[1], c[1] + Vector3.UP * 1.6 + c[2], .9)
		await seguir(c[0] + " desde " + str(c[1]), b)
		await segundos(3.0)
		print("   a los 5s: ", b.global_position)
