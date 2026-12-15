extends "res://tmp_qa_manos_base.gd"
const D = preload("res://escenas_dev.gd")

func prueba():
	for c in [["frente", "cajon", Vector3(0, .2, -4.142), Vector3(0, .02, -2.6)], ["servicio", "balde", null, null], ["bano", "rollo_bano", null, null]]:
		var id: String = c[0]
		var d: Dictionary = j.edificio.puertas[id]
		D.abrir(j, id)
		await cuadros(3)
		# Centro del vano cerrado, en coordenadas del mundo.
		var centro: Vector3 = d.base.to_global(Vector3(d.ancho * .5, .25, d.hoja.position.z))
		var b := obj(c[1])
		b.global_position = centro
		b.linear_velocity = Vector3.ZERO
		await segundos(1.0)
		var antes := b.global_position
		var lejos: Vector3 = d.base.to_global(Vector3(d.ancho * .5, 0, 1.4))
		j.nico.position = lejos
		var fx = j.edificio.mover(id, j.nico.position)
		print(id, " cerrar con ", c[1], " en el vano: fx=", fx)
		var maxv := 0.0
		for i in 60:
			await physics_frame
			maxv = maxf(maxv, b.linear_velocity.length())
		await segundos(1.0)
		var local: Vector3 = d.base.to_local(b.global_position)
		print("   antes ", antes, " despues ", b.global_position, " vel max %.1f" % maxv, " local z %.3f (hoja en %.3f)" % [local.z, d.hoja.position.z], " dormido ", b.sleeping)
		D.abrir(j, id)
		o.reponer(b)
