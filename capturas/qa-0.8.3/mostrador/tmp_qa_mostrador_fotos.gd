extends "res://tmp_qa_mostrador_lib.gd"
const DIR := "/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/qa/mostrador/"

func foto(nombre: String):
	if j.pausa:
		j.poner_pausa(false)
	j.pista()
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(DIR + nombre + ".png")
	qlog("foto " + nombre)

func caso():
	await con_camionero()
	await pedir()
	# cambio dentro del cajón cerrado
	await sacar("cigarrera", "derbi")
	await mirar(BANDEJA_DESDE, m.BANDEJA + Vector3(-.15, 0, 0))
	tecla(KEY_E)
	await sacar("heladera1", "cola_coca")
	await mirar(BANDEJA_DESDE, m.BANDEJA + Vector3(-.2, 0, -.05))
	tecla(KEY_E)
	await correr(2.0)
	qlog("cliente=" + h.cliente)
	await mirar(CAJA_DESDE, j.local.visor.global_position + Vector3(0, -.11, .1))
	tecla(KEY_E)
	await cuadros(60)
	await mirar(CAJA_DESDE, m.cajon_area.global_position)
	tecla(KEY_E)
	var c: RigidBody3D = o.mano
	o.soltar(false)
	c.global_position = m.cajon.to_global(Vector3(0, .05, -.2))
	await cuadros(30)
	await mirar(CAJA_DESDE, m.cajon_area.global_position)
	await foto("cambio_cajon_abierto")
	tecla(KEY_E)
	await cuadros(60)
	await mirar(CAJA_DESDE, m.cajon_area.global_position)
	await foto("cambio_cajon_cerrado")
