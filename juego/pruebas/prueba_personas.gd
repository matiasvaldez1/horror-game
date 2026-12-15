extends SceneTree
## Ensayo de los personajes. Se ejecuta con --script res://pruebas/prueba_personas.gd
var fallos := 0
var gente
var imagen := false
var cam: Camera3D


class Falso:
	func action(padre: Node3D, pos: Vector3, tam: Vector3, id: String, texto: String) -> Area3D:
		var area := Area3D.new()
		padre.add_child(area)
		area.position = pos
		area.set_meta("id", id)
		return area


func _initialize():
	imagen = DisplayServer.get_name() != "headless"
	call_deferred("ejecutar")


func validar(b: bool, mensaje: String):
	if not b:
		fallos += 1
		printerr("FALLÓ ", mensaje)


func sano(n: Node3D) -> bool:
	var t := n.global_transform
	for v in [t.origin, t.basis.x, t.basis.y, t.basis.z]:
		if not v.is_finite():
			return false
	return true


func revisar(id: String) -> bool:
	for n in gente.find_child(id.capitalize(), false, false).find_children("*", "Node3D", true, false):
		if not sano(n):
			return false
	return true


func cuadros(n: int, dt: float = 1.0 / 30.0):
	for i in n:
		gente._process(dt)
		await process_frame


func llegar(id: String, limite: float = 30.0) -> bool:
	var t := 0.0
	while gente.en_camino(id) and t < limite:
		gente._process(1.0 / 30.0)
		t += 1.0 / 30.0
		validar(revisar(id), "transformadas finitas de " + id)
		if fallos > 20:
			return false
	return not gente.en_camino(id)


func foto(nombre: String):
	if not imagen:
		return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/turno_personas_" + nombre + ".png")


func ejecutar():
	var mundo := Node3D.new()
	root.add_child(mundo)
	gente = preload("res://personas.gd").new()
	gente.set_process(false)
	mundo.add_child(gente)
	gente.build(Falso.new())
	if imagen:
		var luz := DirectionalLight3D.new()
		mundo.add_child(luz)
		luz.rotation = Vector3(-.9, .5, 0)
		cam = Camera3D.new()
		mundo.add_child(cam)
		cam.position = Vector3(.4, 1.3, 4.2)
		cam.look_at(Vector3(0, 1.0, 0))
	# El secador de la portada roza el piso incluso cuando Nico cambia de apoyo.
	gente.ubicar("nico", Vector3.ZERO, 0)
	gente.reposo("nico", "trapear")
	var mopa: Node3D = gente._actores.nico.mopa
	var minimo := 1.0
	var maximo := -1.0
	var agarre := 0.0
	for i in 100:
		gente._process(1.0 / 30.0)
		if i > 20:
			for mano: Node3D in gente._actores.nico.munecas:
				var palma := mopa.to_local(mano.to_global(Vector3.DOWN * .08))
				var punto := Geometry3D.get_closest_point_to_segment(palma, gente.MANGO_ARRIBA, gente.MANGO_ABAJO)
				agarre = maxf(agarre, palma.distance_to(punto))
		for lado in [-.22, .22]:
			var y := mopa.to_global(Vector3(lado, -.87, .92)).y
			minimo = minf(minimo, y)
			maximo = maxf(maximo, y)
	validar(minimo >= 0.0 and maximo < .003, "secador a ras del piso")
	validar(agarre < .005, "ambas manos en el mango, error máximo %.4f m" % agarre)
	gente.ocultar("nico")
	# Ubicar es instantáneo.
	gente.ubicar("mariana", Vector3(1, 0, 2), .7)
	validar(gente.posicion("mariana") == Vector3(1, 0, 2), "ubicar posición")
	validar(is_equal_approx(gente.find_child("Mariana", false, false).rotation.y, .7), "ubicar yaw")
	validar(not gente.en_camino("mariana"), "ubicar sin camino")
	# Recorrido con esquinas cerradas y una vuelta en U.
	var destino := Vector3(-2.3, 0, 4.1)
	gente.andar(
		"mariana", [Vector3(1, 0, 4), Vector3(3, 0, 4), Vector3(3, 0, 6), Vector3(-1, 0, 5.2), destino], 1.58, -PI / 2
	)
	validar(gente.en_camino("mariana"), "andar inicia camino")
	validar(await llegar("mariana"), "mariana llega")
	validar(gente.posicion("mariana") == destino, "punto final exacto " + str(gente.posicion("mariana")))
	await cuadros(60)
	var yaw: float = gente.find_child("Mariana", false, false).rotation.y
	validar(absf(wrapf(yaw + PI / 2, -PI, PI)) < .05, "giro final " + str(yaw))
	# Giro en el lugar: debe quedarse quieto un rato antes de avanzar.
	gente.ubicar("ruben", Vector3.ZERO, 0.0)
	gente.andar("ruben", [Vector3(0, 0, -3)], 1.4, PI)
	gente._process(.2)
	validar(gente.posicion("ruben").length() < .05, "gira antes de caminar")
	validar(await llegar("ruben"), "ruben llega")
	validar(gente.posicion("ruben") == Vector3(0, 0, -3), "ruben exacto")
	# Cuadros largos como con time_scale alto.
	gente.ubicar("hombre", Vector3(0, 0, 0), 0.0)
	gente.andar("hombre", [Vector3(2, 0, 1), Vector3(2, 0, 3), Vector3(0, 0, 3)], 1.58, 1.0)
	var t := 0.0
	while gente.en_camino("hombre") and t < 30.0:
		gente._process(.1)
		t += .1
	validar(gente.posicion("hombre") == Vector3(0, 0, 3) and revisar("hombre"), "hombre con cuadros de .1")
	# Puntos repetidos o iguales al origen.
	gente.andar("hombre", [Vector3(0, 0, 3)], 1.4)
	validar(await llegar("hombre", 2.0), "camino nulo")
	gente.andar("hombre", [Vector3(0, 0, 3.005), Vector3(0, 0, 3.005)], 1.4)
	validar(await llegar("hombre", 2.0) and gente.posicion("hombre") == Vector3(0, 0, 3.005), "camino mínimo")
	# Mirar a un punto, a un nodo y dejar de mirar.
	gente.ocultar("hombre")
	gente.ocultar("ruben")
	gente.ubicar("mariana", Vector3.ZERO, 0.0)
	var marca := Node3D.new()
	mundo.add_child(marca)
	marca.position = Vector3(2, 1.6, 1)
	gente.mirar("mariana", marca)
	await cuadros(45)
	var ojos: Vector3 = gente.cabeza_global("mariana")
	validar(ojos.y > 1.3 and ojos.y < 1.7, "altura de los ojos " + str(ojos))
	var a = gente._actores["mariana"]
	var total: float = a.cabeza.rotation.y + a.cuerpo.rotation.y
	validar(total > .6 and a.cabeza.rotation.y <= 1.25, "mira al nodo " + str(total))
	marca.position = Vector3(-2, 1.6, 1)
	await cuadros(45)
	validar(a.cabeza.rotation.y + a.cuerpo.rotation.y < -.6, "sigue al nodo")
	marca.queue_free()
	await cuadros(10)
	validar(revisar("mariana"), "nodo liberado")
	gente.mirar("mariana", Vector3(0, 3, -5))
	await cuadros(45)
	validar(absf(a.cabeza.rotation.y) <= 1.3 and absf(a.cuerpo.rotation.y) < .6, "punto detrás con límite")
	validar(a.cabeza.rotation.x >= -.75, "límite de pitch " + str(a.cabeza.rotation.x))
	gente.mirar("mariana", null)
	await cuadros(30)
	await foto("mirar")
	# Gestos.
	for g in ["hombros", "senalar", "negar", "asentir", "manos"]:
		gente.gesto("mariana", g, Vector3(-3, 1, 2) if g == "senalar" else null)
		await cuadros(12)
		validar(revisar("mariana"), "gesto " + g)
		await foto("gesto_" + g)
		await cuadros(60)
		validar(a.gesto == "", "gesto " + g + " termina")
	gente.gesto("ruben", "senalar", gente.find_child("Mariana", false, false))
	gente.gesto("ruben", "inexistente")
	await cuadros(70)
	# Reposo largo: deben aparecer variaciones y nada se rompe.
	var vistos := {}
	for id in ["mariana", "hombre", "ruben"]:
		gente.ubicar(id, Vector3(float(["mariana", "hombre", "ruben"].find(id)) - 1.0, 0, 0), 0.0)
	for i in 900:
		gente._process(1.0 / 30.0)
		for id in ["mariana", "hombre", "ruben"]:
			var q: String = gente._actores[id].quieto
			if q != "":
				vistos[id + ":" + q] = true
		if i % 300 == 150:
			await foto("reposo_%d" % i)
	for id in ["mariana", "hombre", "ruben"]:
		validar(revisar(id), "reposo " + id)
		var alguno := false
		for k in vistos:
			if k.begins_with(id):
				alguno = true
		validar(alguno, "variaciones de " + id)
	# Hablar corta el reposo.
	gente.hablando("ruben", true)
	await cuadros(30)
	validar(gente._actores["ruben"].quieto == "", "hablar corta el reposo")
	gente.hablando("ruben", false)
	gente.ocultar("ruben")
	for id in ["mariana", "hombre"]:
		gente.ocultar(id)
	# Sergio: oculto de entrada, camina, señala y gira para señalar lo que tiene atrás.
	var s = gente._actores["sergio"]
	validar(not s.raiz.visible, "sergio arranca oculto")
	validar(s.termo != null and s.llavero != null, "sergio con termo y llavero")
	gente.ubicar("sergio", Vector3(0, 0, 0), 0.0)
	gente.andar("sergio", [Vector3(0, 0, 2), Vector3(2, 0, 3.5)], 1.3, PI / 2)
	validar(await llegar("sergio"), "sergio llega")
	validar(gente.posicion("sergio") == Vector3(2, 0, 3.5), "sergio exacto")
	await cuadros(40)
	gente.gesto("sergio", "senalar", Vector3(4, 1.2, 4.5))
	await cuadros(15)
	validar(s.gesto_brazo == 1, "sergio señala con la derecha")
	validar(revisar("sergio"), "sergio señalando")
	await foto("sergio_senala")
	await cuadros(60)
	validar(s.gesto == "", "sergio termina de señalar")
	# A la espalda: primero gira en el lugar.
	var antes: float = s.raiz.rotation.y
	gente.gesto("sergio", "senalar", Vector3(-2, 1.2, 3.5))
	await cuadros(20)
	validar(absf(wrapf(s.raiz.rotation.y - antes, -PI, PI)) > .8, "sergio gira para señalar atrás")
	await cuadros(70)
	validar(revisar("sergio") and s.gesto == "", "sergio vuelve del giro")
	# Un gesto que pisa a otro se funde, no salta.
	gente.gesto("sergio", "manos")
	await cuadros(18)
	var codo: Vector3 = s.codos[1].rotation
	gente.gesto("sergio", "hombros")
	var salto := 0.0
	for i in 12:
		await cuadros(1)
		salto = maxf(salto, (s.codos[1].rotation - codo).length())
		codo = s.codos[1].rotation
	validar(salto < .25, "gesto encadenado sin salto " + str(salto))
	gente.hablando("sergio", true)
	await cuadros(40)
	validar(revisar("sergio"), "sergio hablando")
	gente.hablando("sergio", false)
	# El pie apoyado no patina, ni a paso normal ni a paso lento.
	for vel in [1.4, .42]:
		gente.ubicar("sergio", Vector3(0, 0, 0), 0.0)
		gente.andar("sergio", [Vector3(0, 0, 9)], vel, 0.0)
		var previo := [null, null]
		var patina := 0.0
		var tiempo := 0.0
		while gente.en_camino("sergio") and tiempo < 30.0:
			gente._process(1.0 / 30.0)
			tiempo += 1.0 / 30.0
			var z: float = gente.posicion("sergio").z
			for i in 2:
				var ciclo := fposmod(s.paso + .5 * i, 1.0)
				var p: Vector3 = s.pies[i].global_position
				if z > 1.5 and z < 7.5 and ciclo > .05 and ciclo < .45 and previo[i] != null:
					patina = maxf(patina, Vector2(p.x - previo[i].x, p.z - previo[i].z).length())
				previo[i] = p if ciclo > .05 and ciclo < .45 else null
		validar(patina < .002, "pie sin patinar a %.2f m/s: %.4f" % [vel, patina])
	gente.ocultar("sergio")
	# Vigilar: con una columna en el medio, el hombre se reacomoda hasta volver a ver.
	var piso := StaticBody3D.new()
	mundo.add_child(piso)
	piso.position = Vector3(0, -.1, 0)
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = Vector3(40, .2, 40)
	piso.add_child(forma)
	var columna := StaticBody3D.new()
	mundo.add_child(columna)
	columna.position = Vector3(0, 1.3, -4)
	forma = CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = Vector3(.9, 2.6, .3)
	columna.add_child(forma)
	var vidrio := StaticBody3D.new()
	mundo.add_child(vidrio)
	vidrio.position = Vector3(6, 1.2, -4)
	vidrio.set_meta("vidrio", true)
	forma = CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = Vector3(3, 2.4, .04)
	vidrio.add_child(forma)
	await physics_frame
	await physics_frame
	var ojo := Node3D.new()
	mundo.add_child(ojo)
	ojo.position = Vector3(0, 1.6, -1.5)
	var h = gente._actores["hombre"]
	gente.ubicar("hombre", Vector3(0, 0, -6.2), 0.0)
	gente.vigilar("hombre", ojo, true)
	validar(not gente._ve(h.ojos.global_position, ojo.global_position), "la columna tapa la vista")
	var t2 := 0.0
	var arranco := -1.0
	while t2 < 16.0:
		gente._process(1.0 / 30.0)
		t2 += 1.0 / 30.0
		if arranco < 0.0 and gente.posicion("hombre").distance_to(Vector3(0, 0, -6.2)) > .45:
			arranco = t2
		if t2 > 4.0 and not gente.en_camino("hombre") and gente._ve(h.ojos.global_position, ojo.global_position):
			break
	var corrido: float = gente.posicion("hombre").distance_to(Vector3(0, 0, -6.2))
	validar(arranco > 2.9, "espera unos segundos antes de reacomodarse " + str(arranco))
	validar(gente._ve(h.ojos.global_position, ojo.global_position), "vuelve a ver al objetivo")
	validar(corrido > .3 and corrido < 2.95, "se corre poco: " + str(corrido))
	validar(h.ladeo < 1.0 and revisar("hombre"), "hombre sano vigilando")
	print("Personas · vigilar se corrió %.2f m en %.1f s" % [corrido, t2])
	await cuadros(90)
	var mira: float = h.cabeza.rotation.y + h.cuerpo.rotation.y + h.raiz.rotation.y
	var hacia: Vector3 = ojo.global_position - h.ojos.global_position
	validar(absf(wrapf(mira - atan2(hacia.x, hacia.z), -PI, PI)) < .3, "lo sigue mirando")
	validar(h.quieto == "", "vigilando no se distrae")
	# Detrás de un vidrio lo ve igual: no se mueve.
	gente.ubicar("hombre", Vector3(6, 0, -6), 0.0)
	ojo.position = Vector3(6, 1.6, -2)
	for i in 200:
		gente._process(1.0 / 30.0)
	validar(gente.posicion("hombre") == Vector3(6, 0, -6), "a través del vidrio no se mueve")
	# Pegarse al vidrio: termina a un palmo, de frente, quieto y con los brazos abajo.
	gente.acercarse_vidrio("hombre", Vector3(6.4, 0, -5.1))
	validar(await llegar("hombre", 20.0), "llega al vidrio")
	await cuadros(60)
	var pos: Vector3 = gente.posicion("hombre")
	validar(absf(pos.z - (-4.02 - .24)) < .03 and absf(pos.x - 6.4) < .05, "pegado al vidrio " + str(pos))
	validar(absf(wrapf(h.raiz.rotation.y, -PI, PI)) < .1, "de frente al vidrio " + str(h.raiz.rotation.y))
	validar(h.quieto == "vidrio", "pose del vidrio")
	validar(h.brazos[0].rotation.x > -.15 and h.brazos[1].rotation.x > -.15, "brazos al costado")
	await foto("hombre_vidrio")
	for i in 150:
		gente._process(1.0 / 30.0)
	validar(gente.posicion("hombre") == pos and h.quieto == "vidrio", "sigue pegado")
	gente.vigilar("hombre", null, false)
	gente.andar("hombre", [Vector3(6, 0, -7)], 1.0, PI)
	await cuadros(30)
	validar(h.quieto == "" or h.quieto_dur < h.quieto_t + .7, "se despega al caminar")
	gente.ocultar("hombre")
	await capas(mundo)
	print("Personas · reposos ", vistos.keys())
	print("PERSONAS | errores=", fallos)
	quit(1 if fallos else 0)


func pasar(segundos: float, ids: Array = []):
	var t := 0.0
	while t < segundos:
		gente._process(1.0 / 30.0)
		t += 1.0 / 30.0
		for id in ids:
			if not revisar(id):
				validar(false, "pose finita de " + id)
				return


## Capas de la 0.9: la API sigue igual, la boca sigue la voz, parpadeo con desfase, vistazos y proximidad.
func capas(mundo: Node3D):
	for m in ["vigilar", "acercarse_vidrio", "mirar", "ubicar", "andar", "gesto", "hablando", "silaba", "atento"]:
		validar(gente.has_method(m), "API: " + m)
	# La boca sigue las sílabas: abre con cada una, distinto, y se cierra cuando dejan de llegar.
	var s = gente._actores["sergio"]
	gente.ubicar("sergio", Vector3(-6, 0, 0), 0.0)
	gente.hablando("sergio", true, "¿Y vos quién sos?")
	validar(s.tono == "pregunta", "tono de pregunta")
	var alturas := {}
	var maximo := 0.0
	for i in 45:
		if i % 3 == 0:
			gente.silaba("sergio")
		gente._process(1.0 / 30.0)
		maximo = maxf(maximo, s.boca.scale.y)
		alturas[snappedf(s.boca.scale.y, .05)] = true
	validar(maximo > 1.6, "la boca abre con la voz " + str(maximo))
	validar(alturas.size() > 5, "la boca no abre parejo " + str(alturas.size()))
	pasar(.8, ["sergio"])
	validar(s.boca.scale.y < 1.03, "sin sílabas la boca se cierra aunque siga el turno " + str(s.boca.scale.y))
	gente.hablando("sergio", false)
	validar(not gente._actores["sergio"].habla, "hablando(id, false) sigue andando")
	# Las sílabas del hombre llegan tarde (RAREZA.labios).
	var h = gente._actores["hombre"]
	gente.ubicar("hombre", Vector3(-8, 0, 0), 0.0)
	gente.hablando("hombre", true)
	gente.silaba("hombre")
	var arranca := -1.0
	for i in 15:
		gente._process(1.0 / 30.0)
		if arranca < 0.0 and h.abre > .05:
			arranca = (i + 1) / 30.0
	validar(arranca > .15 and arranca < .3, "la boca del hombre arranca tarde " + str(arranca))
	gente.hablando("hombre", false)
	# Sin sílabas (una charla sin texto) queda el vaivén de siempre.
	var r = gente._actores["ruben"]
	gente.ubicar("ruben", Vector3(-10, 0, 0), 0.0)
	gente.hablando("ruben", true)
	var vaiven := 0.0
	for i in 45:
		gente._process(1.0 / 30.0)
		vaiven = maxf(vaiven, r.boca.scale.y)
	validar(vaiven > 1.3, "vaivén sin voz " + str(vaiven))
	gente.hablando("ruben", false)
	gente.silaba("nadie")
	gente.silaba("")
	# Parpadeo: el párpado derecho del hombre baja un instante después que el izquierdo.
	if h.foto:
		h.parpadeo = 0.0
		gente._process(.02)
		validar(h.parpados[0].visible and not h.parpados[1].visible, "desfase del parpadeo")
		pasar(.5)
		validar(not h.parpados[0].visible and not h.parpados[1].visible, "el parpadeo termina")
	# Vistazos: mirando a Nico, los ojos se van a la boca, a la mano o a un costado, y saltan de a poco.
	var cam := Node3D.new()
	mundo.add_child(cam)
	var mano := Node3D.new()
	mundo.add_child(mano)
	gente.atento(cam, func(): return mano)
	cam.position = Vector3(-10, 1.6, 1.6)
	mano.position = Vector3(-9.8, 1.0, 1.4)
	gente.mirar("ruben", cam)
	var tipos := {}
	var miradas := {}
	for i in 600:
		gente._process(1.0 / 30.0)
		tipos[r.vistazo] = true
		miradas[snappedf(r.mirada_antes.x, .0002) if r.cara else snappedf(r.pupilas.position.x, .0002)] = true
	validar(tipos.size() >= 3, "vistazos de Rubén " + str(tipos.keys()))
	validar(miradas.size() > 4, "los ojos no quedan quietos " + str(miradas.size()))
	validar(revisar("ruben"), "Rubén sano mirando")
	gente.mirar("ruben", null)
	await cuadros(30)
	# Proximidad: si Nico se le viene encima, da un paso atrás, lo mira y lo dice una vez.
	var dichos := []
	gente.reaccion.connect(func(id, texto): dichos.append([id, texto]))
	for id in ["hombre", "ruben", "mariana"]:
		gente.ocultar(id)
	gente.ubicar("sergio", Vector3(-6, 0, 6), 0.0)
	await cuadros(5)
	cam.position = Vector3(-6, 1.6, 6.5)
	cam.rotation = Vector3(0, 0, 0)
	pasar(.6, ["sergio"])
	validar(dichos.size() == 1 and dichos[0][0] == "sergio", "sergio reacciona " + str(dichos))
	validar(dichos.size() > 0 and dichos[0][1] != "", "con texto del guion")
	validar(s.reojo > 0.0, "lo mira")
	pasar(2.5, ["sergio"])
	var paso: Vector3 = gente.posicion("sergio")
	validar(paso.z < 5.8 and paso.z > 5.5, "paso atrás " + str(paso))
	validar(absf(wrapf(s.raiz.rotation.y, -PI, PI)) < .25, "retrocede de frente " + str(s.raiz.rotation.y))
	cam.position = Vector3(-6, 1.6, paso.z + .45)
	pasar(3.0, ["sergio"])
	validar(dichos.size() == 1, "cooldown de la reacción " + str(dichos.size()))
	s.enfriar = 0.0
	pasar(.6, ["sergio"])
	validar(dichos.size() == 2, "pasado el cooldown reacciona otra vez")
	gente.ocultar("sergio")
	# El hombre no retrocede ni dice nada: se queda y le sostiene la mirada, sin parpadear.
	gente.ubicar("hombre", Vector3(-8, 0, 6), 0.0)
	cam.position = Vector3(-8, 1.6, 6.45)
	pasar(.6, ["hombre"])
	validar(h.reojo > 0.0 and h.parpadeo > 3.0, "el hombre sostiene la mirada")
	pasar(3.0, ["hombre"])
	validar(gente.posicion("hombre") == Vector3(-8, 0, 6), "el hombre no retrocede")
	validar(dichos.size() == 2, "el hombre no dice nada")
	gente.ocultar("hombre")
	# Mirarlo fijo mucho rato también molesta.
	var mar = gente._actores["mariana"]
	gente.ubicar("mariana", Vector3(-6, 0, -1), 0.0)
	cam.position = Vector3(-6, 1.6, 1.6)
	await cuadros(2)
	cam.look_at(mar.ojos.global_position)
	pasar(6.0, ["mariana"])
	validar(dichos.size() == 3 and dichos[-1][0] == "mariana", "mariana reacciona a la mirada " + str(dichos))
	validar(gente.posicion("mariana") == Vector3(-6, 0, -1), "por una mirada no se mueve")
	# La frase de la reacción mueve la boca, sílaba por sílaba.
	gente.murmurar("mariana", dichos[-1][1])
	validar(mar.silabas.size() > 3, "la queja mueve la boca " + str(mar.silabas.size()))
	pasar(1.5, ["mariana"])
	validar(mar.silabas.is_empty(), "y termina")
	gente.ocultar("mariana")
	# Si el juego no lo permite (clímax, Nico trabajando, la inquietud), ni el paso atrás ni la frase.
	var permitido := [false]
	gente.atento(cam, func(): return mano, func(_id): return permitido[0])
	s.enfriar = 0.0
	gente.ubicar("sergio", Vector3(-6, 0, 6), 0.0)
	await cuadros(5)
	cam.rotation = Vector3.ZERO
	cam.position = Vector3(-6, 1.6, 6.5)
	pasar(1.5, ["sergio"])
	validar(dichos.size() == 3, "sin permiso no dice nada " + str(dichos.size()))
	validar(gente.posicion("sergio") == Vector3(-6, 0, 6), "sin permiso no retrocede")
	permitido[0] = true
	var chapa := StaticBody3D.new()
	var barrera := CollisionShape3D.new()
	barrera.shape = BoxShape3D.new()
	barrera.shape.size = Vector3(1.0, 2.4, .06)
	chapa.add_child(barrera)
	mundo.add_child(chapa)
	chapa.position = Vector3(-6, 1.2, 6.3)
	await physics_frame
	pasar(1.2, ["sergio"])
	validar(dichos.size() == 3 and s.reojo == 0.0, "Sergio no reacciona a través de la chapa")
	chapa.queue_free()
	await process_frame
	await physics_frame
	pasar(.6, ["sergio"])
	validar(dichos.size() == 4 and dichos[-1][0] == "sergio", "con permiso vuelve a reaccionar")
	gente.ocultar("sergio")
	gente.atento(null)
	cam.queue_free()
	mano.queue_free()
