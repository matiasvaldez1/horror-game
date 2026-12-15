extends "res://tmp_qa_mostrador_lib.gd"

func caso():
	await con_camionero()
	await pedir()
	var pelota: RigidBody3D = j.perro.pelota
	pelota.show()
	o.agarrar(pelota)
	var t := await mirar(BANDEJA_DESDE, m.BANDEJA)
	qlog("pelota en mano, bandeja limpia: blanco=" + str(j.blanco) + " prompt=[" + t + "] pose=" + str(pelota.has_meta("pose")) + " visible=" + str(pelota.visible) + " capa=" + str(pelota.collision_layer))
	o.soltar(false)
	await sacar("cigarrera", "derbi")
	await a_la_bandeja()
	await sacar("heladera1", "cola_coca")
	await a_la_bandeja()
	await correr(2.0)
	qlog("cliente=" + h.cliente)
	await mirar(BANDEJA_DESDE, m.billete.global_position)
	tecla(KEY_E)
	qlog("mano=" + str(o.mano.get_meta("nombre") if o.mano else "null"))
	j.nico.position = Vector3(-1.44, 0, -2.46)
	h.atender("ventana")
	qlog("hablarle con el billete en la mano: " + j.hud.texto.text)
