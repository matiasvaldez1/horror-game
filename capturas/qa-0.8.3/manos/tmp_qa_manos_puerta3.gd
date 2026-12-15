extends "res://tmp_qa_manos_base.gd"
const D = preload("res://escenas_dev.gd")

func prueba():
	D.abrir(j, "frente")
	await cuadros(3)
	var b := obj("bidon")
	var p := Vector3(0, .02, -3.35)
	await mirar(p, Vector3(0, 1.0, -4.3))
	var cam0: Camera3D = j.nico.cam
	b.global_position = cam0.global_position - cam0.global_basis.z * .4
	await cuadros(2)
	o.agarrar(b)
	await cuadros(10)
	for i in 10:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_WHEEL_DOWN
		e.pressed = true
		j._input(e)
	await segundos(1.0)
	print("bidón en la mano en el vano: ", b.global_position)
	await mirar(p, Vector3(.6, 1.6, -4.142))
	print("blanco: ", j.blanco, " prompt: ", j.hud.prompt.text)
	tecla(KEY_E)
	await segundos(1.5)
	print("puerta abierta: ", j.edificio.puertas["frente"].abierta, " bidón ", b.global_position, " mano=", o.mano == b)
	await mirar(p, Vector3(0, 1.0, -4.3))
	await segundos(1.0)
	print("mirando de nuevo al vano: bidón ", b.global_position, " mano=", o.mano == b)
	tecla(KEY_Q)
	await segundos(1.5)
	print("tras Q: ", b.global_position, " (hoja en z=-4.142, afuera si z<-4.2)")
