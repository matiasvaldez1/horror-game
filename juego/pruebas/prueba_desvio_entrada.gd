extends "res://pruebas/arnes.gd"
## La pausa y el salto tienen que funcionar antes y después de pasar a primera persona.


func _initialize():
	# Sigue atada a El Desvío: fija su campaña mientras conviven los dos directores y queda a la vista.
	print("PENDIENTE corte3: el plano de apertura de El Desvío; lo reemplaza el plano de la casa del martes")
	set_meta(&"tn_campana", "desvio")
	super()


func probar():
	for hasta in [2., 8., 16.]:
		await escena()
		d.empezar()
		j.ui.instantaneo = false
		d.seguir()
		var n = j.nico
		ver(j.ui.modo == "plano" and not n.cam.current, "plano desde el campo")
		tiempo(minf(hasta, 8.))
		if hasta >= 8.:
			ver(n.cam.current and j.descanso.pitadas == 3, "última pitada en primera persona")
		var t: float = d.entrada.t
		tecla(KEY_ESCAPE)
		ver(j.pausa and j.hud.menu.is_visible_in_tree(), "menú visible al pausar")
		tiempo(.8)
		ver(d.entrada.t == t, "la pausa congela la cámara")
		j.poner_pausa(false)
		if hasta < 16.:
			tecla(KEY_SPACE)
		else:
			tiempo(8.)
		ver(not d.entrada and n.cam.current and j.ui.modo == "", "el control vuelve a Nico")
		ver(not j.descanso.pitadas and not j.gente._actores.nico.raiz.visible, "sin cigarrillo ni doble")
		ver(not j.adentro and n.position.z < -5., "arranca en la vereda")
		ver(d.paso == "sergio" and d.segundos < 1., "el turno espera")
		if hasta == 16.:
			await entrar()
		await j.apagar_audio_de_prueba()
	await escena()
	empezar(true)
	ver(not d.entrada and not j.adentro, "continuar no repite la entrada")
	await j.apagar_audio_de_prueba()
	print("ENTRADA | fallos ", fallos)
	quit(int(fallos > 0))


func entrar():
	var n = j.nico
	await physics_frame
	for i in 40:
		n._desplazar(1. / 60., Vector3.FORWARD, 2.04)
	j.blanco = n.apuntar()
	ver(j.blanco != null and j.blanco.get_meta("id", "") == "frente", "un paso hacia la puerta")
	if not j.blanco or j.blanco.get_meta("id", "") != "frente":
		return
	tecla(KEY_E)
	await create_timer(1.).timeout
	ver(j.edificio.puertas.frente.abierta, "abrir desde la vereda")
	for destino in [Vector3(0, 0, -4.62), Vector3(0, 0, -2.9)]:
		for i in 90:
			var dir: Vector3 = destino - n.position
			dir.y = 0.
			if dir.length() < .055:
				break
			n.move_and_collide(dir.limit_length(.04))
	ver(j.interior(n.position), "cruzar el umbral")
