extends "res://tmp_qa_mostrador_lib.gd"
const DIR := "/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/qa/mostrador/"

func foto(nombre: String):
	if j.pausa:
		j.poner_pausa(false)
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(DIR + nombre + ".png")
	qlog("foto " + nombre)

func caso():
	await con_camionero()
	await pedir()
	var cuerpos := []
	for marca in ["esprait", "fanti", "manaus", "siete_op", "toritos"]:
		var i := lugar("heladera1", marca)
		if i < 0:
			i = lugar("heladera0", marca)
		if i < 0:
			qlog("no hay " + marca)
			continue
		await sacar(j.local.lugares[i].zona, marca)
		cuerpos.append(o.mano)
		# dejar con E en la bandeja apuntando a una parte libre de la chapa
		var ok := false
		for dx in [0.0, .1, -.1, .2, -.2]:
			var t := await mirar(BANDEJA_DESDE, m.BANDEJA + Vector3(dx, 0, -.05))
			if t == "Dejar en la bandeja":
				tecla(KEY_E)
				ok = true
				break
		qlog("dejo " + marca + " ok=" + str(ok))
		await correr(1.5)
	await correr(2.0)
	for b in cuerpos:
		qlog("%s pos=%s up=%s en_bandeja=%s" % [b.get_meta("nombre"), str(b.global_position.snappedf(.01)), str(b.global_basis.y.snappedf(.01)), m.en_bandeja().has(b)])
	await mirar(Vector3(-1.44, 0, -2.75), m.BANDEJA + Vector3(0, .1, 0))
	await foto("pila_rechazos")
