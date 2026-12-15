extends "res://tmp_qa_manos_base.gd"

func prueba():
	var b := obj("botella0")
	# Depósito: botellas en (3.95, 1.11, -2.55). Mirarla, E, y revolearla contra la pared.
	await mirar(Vector3(3.95, .02, -1.75), b.global_position)
	print("blanco ", j.blanco)
	o.agarrar(b)
	print("en la mano: ", o.mano == b)
	await cuadros(10)
	await mirar(Vector3(3.0, .02, -1.0), Vector3(3.0, 0.0, 1.0))
	boton(MOUSE_BUTTON_LEFT, true)
	await segundos(.9)
	boton(MOUSE_BUTTON_LEFT, false)
	await segundos(1.5)
	print("botella visible: ", b.visible, " vidrios sueltos: ", o._restos.size(), " charcos: ", o._charcos.size())
