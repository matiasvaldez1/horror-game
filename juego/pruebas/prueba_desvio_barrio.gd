extends "res://pruebas/prueba_desvio.gd"


func apuntar(id: String):
	await physics_frame
	for zona in get_nodes_in_group("interactivos"):
		if zona.get_meta("id", "") != id or not zona.collision_layer:
			continue
		var n = j.nico
		var dir: Vector3 = zona.global_position - n.cam.global_position
		n.rotation.y = atan2(-dir.x, -dir.z)
		n.cam.rotation.x = atan2(dir.y, Vector2(dir.x, dir.z).length())
		ver(n.apuntar() == zona, "rayo hasta " + id)
		return
	ver(false, "sin zona " + id)


func probar():
	await escena()
	empezar(false)
	var n = j.nico
	var a = j.gente._actores.sergio
	for z in [3., -.5]:
		n.position = Vector3(.25, 0., z)
		tiempo(2.)
		ver(a.raiz.basis.z.dot((n.position - a.raiz.position).normalized()) > .88, "Sergio de frente")
	usar("sergio")
	resp(2)
	resp()
	ver(d.paso == "sobre", "mandado tras la pregunta extra")
	n.position = Vector3(59, 0, -17)
	d.vida._process(.1)
	await apuntar("vec_cliente")
	usar("vec_cliente")
	resp()
	resp()
	ver(d.datos.get("garita", false), "charla en la parada")
	n.position = Vector3(46.8, 0., 91.1)
	await physics_frame
	n.move_and_collide(Vector3.LEFT * 3.5)
	ver(n.position.x < 44. and j.interior(n.position), "acceso a la casa " + str(n.position))
	d.vida._process(.1)
	n.position = Vector3(42.8, 0., 89.5)
	await apuntar("vec_lito")
	usar("vec_lito")
	resp(1)
	resp()
	await apuntar("af_tubo")
	await apuntar("af_viajes")
	usar("af_viajes")
	ver(d.datos.get("charla_lito", false) and d.leer().datos.get("cuaderno_lito", false), "pista guardada")
	ver(d.paso == "sobre", "el paseo no altera el objetivo")
	n.position = Vector3(43.3, 0., 91.1)
	n.move_and_collide(Vector3.RIGHT * 3.5)
	ver(n.position.x > 46., "salida de casa")
	n.position = Vector3(60, 0., 72)
	var juego = d.vida.picadito
	var derecha := false
	var vuelta := false
	for i in 300:
		j.gente._process(DT)
		juego._process(DT)
		if juego.pelota.position.x > 63.:
			derecha = true
		if derecha and juego.pelota.position.x < 59.:
			vuelta = true
	ver(vuelta and juego.chico.raiz.visible, "dos pases completos")
	# Cuatro encuentros, dos ramas y una segunda visita. El reloj de la
	# historia y el objetivo no dependen del orden en que se hagan.
	var calle = d.vida.calle
	var saludos := []
	for id in ["vec_pibe", "vec_banco", "vec_ciclista", "vec_peaton"]:
		var actor = j.gente._actores[id]
		if id == "vec_ciclista":
			calle.recorrido = 21.
			n.position = Vector3(50, 0, 63)
		elif id == "vec_peaton":
			n.position = Vector3(54.6, 0, 55)
		calle._process(DT)
		n.position = actor.raiz.position + Vector3(1.35, 0, .34)
		await apuntar(id)
		usar(id)
		ver(h.quien == id and j.ui.opciones.size() == 3, "charla " + id)
		var pregunta: String = j.ui.opciones[0]
		ver(not saludos.has(pregunta), "preguntas propias")
		saludos.append(pregunta)
		resp()
		resp()
		ver(d.leer().datos.get(id, false), "recuerda " + id)
		usar(id)
		resp(1)
		resp()
		ver(d.paso == "sobre" and j.ui.modo == "", "se puede seguir después de " + id)
	n.position = Vector3(51, 0, 64)
	var inicio: Vector3 = calle.bici.position
	for i in 45:
		j.gente._process(DT)
		calle._process(DT)
	ver(calle.bici.position.distance_to(inicio) > 1., "retoma el pedaleo")
	ver(not calle.peaton.camino.is_empty(), "la vecina sigue caminando")
	d.ir("vial", "vial")
	ver(not calle.bici.visible and not calle.banco.raiz.visible and not calle.peaton.raiz.visible, "se vacía el pueblo")
	d.atender()
	ver(j.ui.opciones.has(Copy.t("visita_beto.nico_pregunta_por_remis")), "la pista habilita la pregunta a Beto")
	resp(2)
	ver(d.datos.get("desconfio", false), "Beto responde sin perder la conversación")
	d.vida.fase("amenaza")
	ver(not juego.visible and not juego.chico.raiz.visible and not d.vida.garita, "plaza de noche")
	await j.apagar_audio_de_prueba()
	print("BARRIO | fallos ", fallos)
	quit(int(fallos > 0))
