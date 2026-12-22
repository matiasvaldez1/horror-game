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
	gente.ubicar("cliente", Vector3.ZERO, 0.0)
	gente.andar("cliente", [Vector3(0, 0, -3)], 1.4, PI)
	gente._process(.2)
	validar(gente.posicion("cliente").length() < .05, "gira antes de caminar")
	validar(await llegar("cliente"), "el camionero llega")
	validar(gente.posicion("cliente") == Vector3(0, 0, -3), "el camionero exacto")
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
	gente.ocultar("cliente")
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
	for g in gente.GESTOS:
		gente.gesto("mariana", g, Vector3(-3, 1, 2) if g == "senalar" else null)
		await cuadros(12)
		validar(revisar("mariana"), "gesto " + g)
		await foto("gesto_" + g)
		await cuadros(ceili(gente.GESTOS[g] * 30))
		validar(a.gesto == "", "gesto " + g + " termina")
	gente.gesto("cliente", "senalar", gente.find_child("Mariana", false, false))
	gente.gesto("cliente", "inexistente")
	await cuadros(70)
	# Reposo largo: deben aparecer variaciones y nada se rompe.
	var vistos := {}
	for id in ["mariana", "hombre", "cliente"]:
		gente.ubicar(id, Vector3(float(["mariana", "hombre", "cliente"].find(id)) - 1.0, 0, 0), 0.0)
	for i in 900:
		gente._process(1.0 / 30.0)
		for id in ["mariana", "hombre", "cliente"]:
			var q: String = gente._actores[id].quieto
			if q != "":
				vistos[id + ":" + q] = true
		if i % 300 == 150:
			await foto("reposo_%d" % i)
	for id in ["mariana", "hombre", "cliente"]:
		validar(revisar(id), "reposo " + id)
		var alguno := false
		for k in vistos:
			if k.begins_with(id):
				alguno = true
		validar(alguno, "variaciones de " + id)
	# Hablar corta el reposo.
	gente.hablando("cliente", true)
	await cuadros(30)
	validar(gente._actores["cliente"].quieto == "", "hablar corta el reposo")
	gente.hablando("cliente", false)
	gente.ocultar("cliente")
	for id in ["mariana", "hombre"]:
		gente.ocultar(id)
	# Sergio: oculto de entrada, camina, señala y gira para señalar lo que tiene atrás.
	var s = gente._actores["sergio"]
	validar(not s.raiz.visible, "sergio arranca oculto")
	validar(s.termo != null and s.colgante != null, "sergio con termo y llaves")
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
	await pisadas()
	gestos_del_playon()
	await actuacion(mundo)
	mundo.queue_free()
	await process_frame
	await mundo_real()
	print("PERSONAS | errores=", fallos)
	quit(1 if fallos else 0)


func gestos_del_playon():
	var h = gente._actores.hombre
	var marca := Vector3(.21, 1.47, .52)
	gente.ubicar("hombre", Vector3.ZERO, 0.)
	gente.gesto("hombre", "doble_toque", marca)
	for cuadro in range(1, 97):
		gente._process(1. / 60.)
		var dedos: Vector3 = h.munecas[1].to_global(Vector3.DOWN * .158)
		if cuadro in [33, 53]:
			validar(dedos.distance_to(marca) < .003, "contacto con el vidrio a los %.2f s" % (cuadro / 60.))
		if cuadro == 43:
			validar(dedos.z < marca.z - .1, "retira la mano entre los dos toques")
	validar(h.gesto == "", "el golpe termina antes de ir a la ventanilla")
	gente.ocultar("hombre")
	gente.ubicar("mariana", Vector3.ZERO, 0.)
	var m = gente._actores.mariana
	gente.gesto("mariana", "sin_senal")
	pasar(1.)
	var baja: float = m.celular.global_position.y
	validar(m.celular.visible and baja > 1.2, "saca el teléfono para ver la señal")
	pasar(1.3)
	validar(m.celular.global_position.y > baja + .17, "levanta el teléfono")
	gente.gesto("mariana", "retrovisor")
	pasar(.5)
	validar(not m.celular.visible, "guarda el teléfono aunque se adelante el diálogo")
	gente.ocultar("mariana")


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
	# Julián no tiene nada raro: la boca le arranca con la voz (RAREZA.labios en cero). Al camionero le
	# llega un instante tarde.
	var h = gente._actores["hombre"]
	var r = gente._actores["cliente"]
	for caso in [["hombre", h, 0.0, .1], ["cliente", r, .06, .2]]:
		gente.ubicar(caso[0], Vector3(-8, 0, 0), 0.0)
		gente.hablando(caso[0], true)
		gente.silaba(caso[0])
		var arranca := -1.0
		for i in 15:
			gente._process(1.0 / 30.0)
			if arranca < 0.0 and caso[1].abre > .05:
				arranca = (i + 1) / 30.0
		validar(arranca > caso[2] and arranca < caso[3], "la boca de %s arranca a tiempo: %s" % [caso[0], arranca])
		gente.hablando(caso[0], false)
		gente.ocultar(caso[0])
	gente.ubicar("hombre", Vector3(-8, 0, 0), 0.0)
	# Sin sílabas (una charla sin texto) queda el vaivén de siempre.
	gente.ubicar("cliente", Vector3(-10, 0, 0), 0.0)
	gente.hablando("cliente", true)
	var vaiven := 0.0
	for i in 45:
		gente._process(1.0 / 30.0)
		vaiven = maxf(vaiven, r.boca.scale.y)
	validar(vaiven > 1.3, "vaivén sin voz " + str(vaiven))
	gente.hablando("cliente", false)
	gente.ocultar("cliente")
	gente.silaba("nadie")
	gente.silaba("")
	# Parpadeo: los dos párpados de Julián bajan juntos y vuelven a subir.
	if h.foto:
		h.parpadeo = 0.0
		gente._process(.02)
		validar(h.parpados[0].visible and h.parpados[1].visible, "parpadea con los dos ojos")
		pasar(.5)
		validar(not h.parpados[0].visible and not h.parpados[1].visible, "el parpadeo termina")
	r = h
	# Vistazos: mirando a Nico, los ojos se van a la boca, a la mano o a un costado, y saltan de a poco.
	var cam := Node3D.new()
	mundo.add_child(cam)
	var mano := Node3D.new()
	mundo.add_child(mano)
	gente.atento(cam, func(): return mano)
	cam.position = Vector3(-10, 1.6, 1.6)
	mano.position = Vector3(-9.8, 1.0, 1.4)
	gente.mirar("hombre", cam)
	var tipos := {}
	var miradas := {}
	for i in 600:
		gente._process(1.0 / 30.0)
		tipos[r.vistazo] = true
		miradas[snappedf(r.mirada_antes.x, .0002) if r.cara else snappedf(r.pupilas.position.x, .0002)] = true
	validar(tipos.size() >= 3, "vistazos de Julián " + str(tipos.keys()))
	validar(miradas.size() > 4, "los ojos no quedan quietos " + str(miradas.size()))
	validar(revisar("hombre"), "Julián sano mirando")
	gente.mirar("hombre", null)
	await cuadros(30)
	# Proximidad: si Nico se le viene encima, da un paso atrás, lo mira y lo dice una vez.
	var dichos := []
	gente.reaccion.connect(func(id, texto): dichos.append([id, texto]))
	for id in ["hombre", "cliente", "mariana"]:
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
	# La manera impasible (hoy sin dueño: se prueba el mecanismo): no retrocede ni dice nada, se queda y
	# le sostiene la mirada, sin parpadear.
	gente.impasibles.assign(["hombre"])
	gente.ubicar("hombre", Vector3(-8, 0, 6), 0.0)
	cam.position = Vector3(-8, 1.6, 6.45)
	pasar(.6, ["hombre"])
	validar(h.reojo > 0.0 and h.parpadeo > 3.0, "el hombre sostiene la mirada")
	pasar(3.0, ["hombre"])
	validar(gente.posicion("hombre") == Vector3(-8, 0, 6), "el hombre no retrocede")
	validar(dichos.size() == 2, "el hombre no dice nada")
	gente.ocultar("hombre")
	gente.impasibles.clear()
	# Julián, sin esa manera, es uno más: si Nico se le viene encima da un paso atrás. No dice nada (no
	# le habla a Nico hasta el sábado).
	h.enfriar = 0.0
	gente.ubicar("hombre", Vector3(-8, 0, 6), 0.0)
	await cuadros(5)
	cam.position = Vector3(-8, 1.6, 6.45)
	pasar(3.0, ["hombre"])
	validar(gente.posicion("hombre").z < 5.9, "Julián retrocede " + str(gente.posicion("hombre")))
	validar(dichos.size() == 2, "Julián no dice nada")
	gente.ocultar("hombre")
	# Mirar fijo mucho rato también molesta: al camionero sí.
	gente.ubicar("cliente", Vector3(-6, 0, -1), 0.0)
	cam.position = Vector3(-6, 1.6, 1.6)
	await cuadros(2)
	r = gente._actores["cliente"]
	cam.look_at(r.ojos.global_position)
	pasar(6.0, ["cliente"])
	validar(dichos.size() == 3 and dichos[-1][0] == "cliente", "el camionero reacciona a la mirada " + str(dichos))
	validar(gente.posicion("cliente") == Vector3(-6, 0, -1), "por una mirada no se mueve")
	# La frase de la reacción mueve la boca, sílaba por sílaba.
	gente.murmurar("cliente", dichos[-1][1])
	validar(r.silabas.size() > 3, "la queja mueve la boca " + str(r.silabas.size()))
	pasar(1.5, ["cliente"])
	validar(r.silabas.is_empty(), "y termina")
	gente.ocultar("cliente")
	# Camila no reacciona a nada: ni a la mirada ni a que Nico se le venga encima. No es nadie con quien
	# hablar: su zona de [E] no existe para el rayo.
	var mar = gente._actores["mariana"]
	gente.ubicar("mariana", Vector3(-6, 0, -1), 0.0)
	await cuadros(2)
	cam.look_at(mar.ojos.global_position)
	pasar(6.0, ["mariana"])
	cam.position = Vector3(-6, 1.6, -.55)
	pasar(3.0, ["mariana"])
	validar(dichos.size() == 3, "Camila no dice nada " + str(dichos))
	validar(gente.posicion("mariana") == Vector3(-6, 0, -1), "Camila no se mueve")
	validar(mar.area.collision_layer == 0 and not mar.area.is_in_group("interactivos"), "con Camila no se habla")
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


## Lo más que se corre en un cuadro un pie apoyado (fase de apoyo del ciclo), en metros, durante `segundos`.
func patina(id: String, segundos: float) -> float:
	var a = gente._actores[id]
	var previo := [null, null]
	var peor := 0.0
	var t := 0.0
	while t < segundos:
		gente._process(1.0 / 30.0)
		t += 1.0 / 30.0
		for i in 2:
			var ciclo := fposmod(a.paso + .5 * i, 1.0)
			var apoyado := ciclo > .05 and ciclo < .45
			var p: Vector3 = a.pies[i].global_position
			if apoyado and previo[i] != null:
				peor = maxf(peor, Vector2(p.x - previo[i].x, p.z - previo[i].z).length())
			previo[i] = p if apoyado else null
	return peor


## Sin deslizamiento: el pie que pisa queda clavado en giros en el lugar, curvas, arranques, frenadas, al
## recular, al ubicar a mitad de un paso y al bajar del auto.
func pisadas():
	var s = gente._actores["sergio"]
	gente.ubicar("sergio", Vector3.ZERO, 0.0)
	gente.andar("sergio", [Vector3(0, 0, -.01)], 1.4, PI)
	var giro := patina("sergio", 3.0)
	validar(giro < .003, "pie clavado girando en el lugar: %.4f" % giro)
	validar(absf(wrapf(s.raiz.rotation.y - PI, -PI, PI)) < .1, "termina de girar en el lugar")
	gente.ubicar("sergio", Vector3.ZERO, 0.0)
	gente.andar("sergio", [Vector3(0, 0, 3), Vector3(3, 0, 3), Vector3(3, 0, 0)], 1.4, 0.0)
	var curva := patina("sergio", 8.0)
	validar(curva < .004, "pie clavado en las curvas: %.4f" % curva)
	gente.ubicar("sergio", Vector3.ZERO, 0.0)
	gente.andar("sergio", [Vector3(0, 0, 1.2)], 1.4, 0.0)
	var arranque := patina("sergio", 3.0)
	validar(arranque < .002, "pie clavado al arrancar y frenar: %.4f" % arranque)
	gente.ubicar("sergio", Vector3.ZERO, 0.0)
	gente.andar("sergio", [Vector3(0, 0, -.32)], .55, 0.0)
	s.reculando = true
	var atras := patina("sergio", 2.0)
	validar(atras < .002, "pie clavado reculando: %.4f" % atras)
	gente.ubicar("sergio", Vector3.ZERO, 0.0)
	gente.andar("sergio", [Vector3(0, 0, 5)], 1.4, 0.0)
	pasar(.65)
	gente.ubicar("sergio", Vector3(2, 0, 0), 0.0)
	validar(
		s.ancla.all(func(x): return x != null and Vector2(x.x - 2.0, x.z).length() < .5),
		"ubicar suelta los pies clavados " + str(s.ancla)
	)
	var mitad := patina("sergio", 2.0)
	validar(mitad < .002, "pie clavado después de ubicar a mitad de un paso: %.4f" % mitad)
	gente.ocultar("sergio")
	# Bajar del auto: arranca agachada, no camina hasta enderezarse y los pies no se arrastran.
	var m = gente._actores["mariana"]
	gente.ubicar("mariana", Vector3.ZERO, 0.0)
	gente.transicion("mariana", "bajar_auto")
	gente.andar("mariana", [Vector3(0, 0, 2)], 1.58, 0.0)
	validar(m.pelvis.position.y < .7, "baja del auto agachada " + str(m.pelvis.position.y))
	pasar(.4, ["mariana"])
	validar(gente.posicion("mariana").length() < .02, "no camina agachada")
	var bajar := patina("mariana", 3.0)
	validar(bajar < .002, "pie clavado al bajar del auto: %.4f" % bajar)
	validar(not gente.en_camino("mariana") and gente.posicion("mariana") == Vector3(0, 0, 2), "baja y llega")
	validar(absf(m.pelvis.position.y - .887) < .03, "derecha al llegar " + str(m.pelvis.position.y))
	gente.ocultar("mariana")


## Transiciones de postura, expresiones, las dos Camilas, Julián que llora, el que se distrae cuando nadie le
## habla, la pisada para el sonido y la figura dormida.
func actuacion(mundo: Node3D):
	var m = gente._actores["mariana"]
	# Subir al auto al llegar: se agacha y, mientras tanto, sigue "en camino".
	gente.ubicar("mariana", Vector3.ZERO, 0.0)
	gente.andar("mariana", [Vector3(0, 0, 1)], 1.58, PI / 2)
	gente.al_llegar("mariana", "subir_auto")
	validar(await llegar("mariana"), "sube al auto")
	validar(m.transicion == "subir_auto" and m.pelvis.position.y < .7, "agachada para subir")
	gente.ocultar("mariana")
	# Acurrucada y pararse: la cadera baja, los pies quedan en el piso y no camina hasta enderezarse.
	gente.ubicar("mariana", Vector3.ZERO, 0.0)
	pasar(.3)
	var piso: float = m.pies[0].global_position.y
	gente.reposo("mariana", "agachada")
	pasar(1.5, ["mariana"])
	validar(m.pelvis.position.y < .6, "acurrucada " + str(m.pelvis.position.y))
	validar(absf(m.pies[0].global_position.y - piso) < .02, "los pies siguen en el piso al agacharse")
	gente.andar("mariana", [Vector3(0, 0, 1.5)], 1.58, 0.0)
	pasar(.2, ["mariana"])
	validar(gente.posicion("mariana").length() < .02, "se para antes de caminar")
	var pararse := patina("mariana", 2.5)
	validar(pararse < .002, "pie clavado al pararse y salir: %.4f" % pararse)
	for pose in ["recoger", "sentada"]:
		gente.ubicar("mariana", Vector3.ZERO, 0.0)
		gente.reposo("mariana", pose, 2.0)
		pasar(1.0, ["mariana"])
		validar(m.pelvis.position.y < .7 and revisar("mariana"), "pose " + pose)
		await foto("pose_" + pose)
	gente.ocultar("mariana")
	await variantes()
	# Julián llora: la cabeza caída, las dos manos a la cara y nada se rompe.
	var jul = gente._actores["hombre"]
	gente.ubicar("hombre", Vector3.ZERO, 0.0)
	gente.reposo("hombre", "llorar", 6.0)
	pasar(2.0, ["hombre"])
	validar(
		jul.quieto == "llorar" and jul.cabeza.rotation.x > .3, "llora con la cabeza caída %.2f" % jul.cabeza.rotation.x
	)
	var cara_jul: Vector3 = jul.cabeza.global_position + Vector3(0, .1, .1)
	for i in 2:
		var mano: Vector3 = jul.munecas[i].to_global(Vector3.DOWN * .1)
		validar(mano.distance_to(cara_jul) < .3, "la mano %d a la cara: %.2f m" % [i, mano.distance_to(cara_jul)])
	await foto("julian_llora")
	gente.ocultar("hombre")
	# Expresiones del guion: el miedo sube las cejas, la bronca las baja; una expresión fija no cede ni
	# por una pregunta. A Camila no se le mueve la cara.
	var h = gente._actores["hombre"]
	gente.ubicar("hombre", Vector3(4, 0, 0), 0.0)
	gente.expresion("hombre", .0007, .0017)
	pasar(1.0)
	validar(h.cejas > .001 and h.ceno > .0005, "miedo de Julián %.4f %.4f" % [h.cejas, h.ceno])
	gente.expresion("hombre", .0016, -.0005)
	pasar(1.0)
	validar(h.ceno > .0012 and h.cejas < h.ceno, "bronca de Julián")
	gente.ubicar("mariana", Vector3.ZERO, 0.0)
	gente.expresion("mariana", .0007, .0017)
	pasar(1.0)
	validar(absf(m.cejas) < .0001 and absf(m.ceno) < .0001, "a Camila no se le mueve la cara")
	gente.ocultar("mariana")
	gente.ubicar("hombre", Vector3(4, 0, 0), 0.0)
	gente.hablando("hombre", true, "¿Quién era?")
	gente.expresion("hombre", 0.0, 0.0, true)
	pasar(1.0)
	validar(absf(h.cejas) < .0001 and absf(h.ceno) < .0001, "el hombre, la misma cara")
	gente.hablando("hombre", false)
	# El hombre cuando nadie le habla: si Nico no lo mira, mira el baño, el auto, las llaves o la manga;
	# si Nico lo mira, ya lo está mirando.
	var nico := Node3D.new()
	mundo.add_child(nico)
	var auto := Node3D.new()
	mundo.add_child(auto)
	auto.position = Vector3(8, 1.0, -3)
	gente.atento(nico)
	gente.ubicar("hombre", Vector3(4, 0, 0), 0.0)
	nico.position = Vector3(4, 1.6, 2.5)
	nico.look_at(Vector3(4, 1.6, 9))
	gente.vigilar("hombre", nico, true)
	# La mirada y el parpadeo también consumen azar. Aislar la secuencia de elecciones
	# para que un cuadro extra de animación no cambie las distracciones que se prueban.
	var elecciones := RandomNumberGenerator.new()
	elecciones.seed = 412
	h.azar.seed = elecciones.seed
	gente.distraer("hombre", {"bano": Vector3(7, 1.9, 1), "renault": auto})
	var ajenos := {}
	var mira_a_nico := 0.0
	var llaves := false
	var t := 0.0
	while t < 24.0:
		if h.suelto_t + 1.0 / 30.0 >= .35 and (h.ajeno == "" or h.ajeno_t <= 1.0 / 30.0):
			h.azar.state = elecciones.state
			elecciones.randi()
			elecciones.randf_range(3.0, 6.0)
		gente._process(1.0 / 30.0)
		t += 1.0 / 30.0
		if h.ajeno != "":
			ajenos[h.ajeno] = true
		llaves = llaves or h.llaves.visible
		var hacia: Vector3 = (nico.global_position - h.ojos.global_position).normalized()
		var vista: Vector3 = h.ojos.global_basis.z.normalized()
		if t > 1.0:
			mira_a_nico = maxf(mira_a_nico, hacia.dot(vista))
	validar(ajenos.size() >= 3, "se ocupa de otra cosa " + str(ajenos.keys()))
	validar(llaves, "revisa las llaves")
	validar(mira_a_nico < .95, "no mira a Nico si Nico no lo mira: %.3f" % mira_a_nico)
	nico.look_at(h.ojos.global_position)
	gente._process(1.0 / 30.0)
	validar(h.ajeno == "", "si Nico lo mira, deja lo que hacía")
	pasar(1.5, ["hombre"])
	var cara: Vector3 = (nico.global_position - h.ojos.global_position).normalized()
	validar(cara.dot(h.ojos.global_basis.z.normalized()) > .9, "y lo está mirando")
	await foto("hombre_mira")
	gente.vigilar("hombre", null, false)
	gente.ocultar("hombre")
	gente.atento(null)
	# Cada pisada avisa dónde fue, para el sonido.
	var pisadas_oidas := []
	gente.paso.connect(func(id, pos): pisadas_oidas.append([id, pos]))
	gente.ubicar("cliente", Vector3.ZERO, 0.0)
	gente.andar("cliente", [Vector3(0, 0, 4)], 1.4, 0.0)
	validar(await llegar("cliente"), "el camionero llega")
	validar(
		pisadas_oidas.size() >= 5 and pisadas_oidas.all(func(x): return x[0] == "cliente"),
		"pisadas " + str(pisadas_oidas.size())
	)
	validar(
		pisadas_oidas.all(func(x): return absf(x[1].y) < .01 and x[1].z > -.4 and x[1].z < 4.4), "pisadas en el piso"
	)
	gente.ocultar("cliente")
	# La figura dormida: respira apenas y, si Nico la mira de cerca, se acomoda una sola vez.
	var dormida := Node3D.new()
	mundo.add_child(dormida)
	var cuerpo := Node3D.new()
	cuerpo.name = "Cuerpo"
	cuerpo.position = Vector3(10, 1.1, 0)
	dormida.add_child(cuerpo)
	gente.acostar(dormida)
	gente.atento(nico)
	nico.position = Vector3(10, 1.6, 8)
	nico.look_at(Vector3(10, 1.6, 20))
	var alturas := []
	for i in 150:
		gente._process(1.0 / 30.0)
		alturas.append(cuerpo.position.y)
	validar(alturas.max() - alturas.min() > .004 and alturas.max() - alturas.min() < .01, "respira, apenas")
	validar(absf(alturas.min() - 1.1) < .01, "respira sin moverse del asiento")
	validar(gente.dormida_acomodo < 0.0, "sin mirarla no se mueve")
	nico.position = Vector3(10, 1.6, 2.5)
	nico.look_at(cuerpo.global_position)
	pasar(4.0)
	validar(gente.dormida_acomodo > 0.0 and cuerpo.rotation.z < -.08, "se acomoda una vez")
	var acomodo: float = cuerpo.rotation.z
	nico.look_at(Vector3(10, 1.6, 20))
	pasar(1.0)
	nico.look_at(cuerpo.global_position)
	pasar(4.0)
	validar(is_equal_approx(cuerpo.rotation.z, acomodo), "una sola vez")
	gente.atento(null)
	dormida.queue_free()
	nico.queue_free()
	auto.queue_free()


## Las dos Camilas: la misma cara y el mismo cuerpo; cambia lo que llevaba el jueves 9. Están las dos
## armadas desde el principio: cambiar de variante no crea ni libera un solo nodo.
func variantes():
	var m = gente._actores["mariana"]
	var piezas := {}
	for n: MeshInstance3D in m.raiz.find_children("*", "MeshInstance3D", true, false):
		if n.has_meta("variante"):
			piezas[n.get_meta("variante")] = piezas.get(n.get_meta("variante"), []) + [n]
	validar(piezas.get("seca", []).size() == 1, "el pañuelo es de la seca")
	validar(piezas.get("empapada", []).size() == 2, "las marcas y el pelo pegado son de la empapada")
	validar(m.variante == "seca" and piezas.seca[0].visible, "arranca seca, con el pañuelo")
	validar(piezas.empapada.all(func(n): return not n.visible), "sin marcas ni pelo pegado")
	var nodos: int = m.raiz.find_children("*", "", true, false).size()
	gente.ubicar("mariana", Vector3.ZERO, 0.0)
	await foto("camila_seca")
	gente.variante("mariana", "empapada")
	validar(not piezas.seca[0].visible, "empapada: sin pañuelo")
	validar(piezas.empapada.all(func(n): return n.visible), "empapada: las marcas en el cuello y el pelo pegado")
	var prendas: Array = m.cuerpo.get_children().filter(func(n): return n is MeshInstance3D and n.name == "Prenda")
	validar(not prendas.is_empty() and prendas[0].material_override == gente._mojado, "la ropa, oscura y con brillo")
	validar(gente._mojado.roughness < gente._material.roughness * .5, "el material mojado brilla")
	validar(gente._mojado.albedo_color.v < .7, "y es más oscuro")
	if m.foto:
		validar(m.fotos.has("empapada"), "la cara mojada está cargada")
		validar(m.cara.get_shader_parameter("foto") == m.fotos.get("empapada"), "y es la que se ve")
	pasar(1.0, ["mariana"])
	await foto("camila_empapada")
	# Las marcas quedan sobre el cuello, a la vista, no adentro.
	var marcas: MeshInstance3D = piezas.empapada.filter(func(n): return n.get_parent() == m.cuerpo)[0]
	var caja: AABB = marcas.get_aabb()
	validar(caja.position.y > .57 and caja.end.y < .66, "las marcas a la altura del cuello " + str(caja))
	validar(caja.end.z > .064 and caja.size.x > .1, "afuera de la piel, de un lado al otro " + str(caja))
	gente.variante("mariana", "nada que exista")
	validar(m.variante == "empapada", "una variante que no existe no cambia nada")
	gente.variante("mariana", "seca")
	validar(piezas.seca[0].visible and prendas[0].material_override == gente._material, "vuelve a la seca")
	validar(m.raiz.find_children("*", "", true, false).size() == nodos, "sin crear ni liberar nodos")
	# Quieta: en diez segundos no elige otro reposo que estar parada.
	var reposos := {}
	for i in 300:
		gente._process(1.0 / 30.0)
		reposos[m.quieto] = true
	validar(reposos.keys().all(func(q): return q in ["", "nada"]), "Camila está quieta " + str(reposos.keys()))
	gente.ocultar("mariana")


## Contra el mundo de verdad: nadie atraviesa el mostrador, el surtidor, el Renault, la chapa corrida ni
## los vidrios en los caminos de la historia. La figura dormida queda adentro del auto.
func mundo_real():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	var j = current_scene
	j.historia.activo = false
	j.gente.ocultar("nico")
	Engine.time_scale = 3.0
	var g = j.gente
	if not j.edificio.puertas.frente.abierta:
		j.accion_puerta("frente")
	j.playa.estacionar("dos")
	await create_timer(.8).timeout
	await physics_frame
	await physics_frame
	# Mariana del mostrador al surtidor (despedida), por la puerta abierta.
	g.ubicar("mariana", Vector3(.08, 0, 1.43), PI)
	g.andar("mariana", [Vector3(0, 0, -2.3), Vector3(0, 0, -5.3), Vector3(4.12, 0, -6.65)], 1.58, PI / 2)
	validar(await sin_chocar(j, "mariana"), "Mariana entre el mostrador y el surtidor")
	g.ocultar("mariana")
	# El hombre rodea el Renault por delante de la vidriera hasta la rejilla del baño.
	g.ubicar("hombre", Vector3(4.12, 0, -6.65), 0.0)
	g.andar("hombre", [Vector3(4.8, 0, -5.4), Vector3(10.9, 0, -5.4), Vector3(11.13, 0, -4.5)], .73, 0.0)
	validar(await sin_chocar(j, "hombre"), "el hombre rodeando el Renault hasta la rejilla")
	g.ocultar("hombre")
	# Julián en el vano de la chapa con la hoja corrida, y su salida por el fondo.
	if not j.edificio.puertas.servicio.abierta:
		j.accion_puerta("servicio")
	await create_timer(.8).timeout
	await physics_frame
	await physics_frame
	g.ubicar("hombre", Vector3(9.32, 0, 2.05), -PI / 2)
	validar(await sin_chocar(j, "hombre", .5), "Julián en el vano con la hoja corrida")
	g.andar("hombre", [Vector3(9.35, 0, 5.75), Vector3(13.0, 0, 5.7)], 1.58, PI / 2)
	validar(await sin_chocar(j, "hombre"), "Julián sale por el fondo")
	g.ocultar("hombre")
	# La figura dormida, entera adentro del Renault y detrás del repasador.
	j.playa.estacionar("descanso")
	await process_frame
	var auto: Node3D = j.playa.coche
	var adentro := AABB(Vector3(-.72, .9, -.95), Vector3(1.44, .5, 1.95))
	for n: GeometryInstance3D in j.playa._dormida.find_children("*", "GeometryInstance3D", true, false):
		var caja: AABB = auto.global_transform.affine_inverse() * n.global_transform * n.get_aabb()
		validar(adentro.encloses(caja), "la figura dormida sale del auto: %s %s" % [n.get_parent().name, caja])
	validar(j.playa._dormida.get_node_or_null("Repasador") != null, "repasador en la ventanilla")
	j.playa.estacionar("dos")
	Engine.time_scale = 1.0
	await j.apagar_audio_de_prueba()


## Camina (o espera `quieto` segundos) y revisa con esferas a la altura de rodillas, cadera y pecho que el
## cuerpo no se meta en lo sólido del mundo.
func sin_chocar(j, id: String, quieto: float = 0.0) -> bool:
	var a = j.gente._actores[id]
	var espacio: PhysicsDirectSpaceState3D = j.gente.get_world_3d().direct_space_state
	var bola := SphereShape3D.new()
	bola.radius = .16
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = bola
	consulta.collision_mask = 1
	var tope := Time.get_ticks_msec() + 60000
	var limpio := true
	var hasta := Time.get_ticks_msec() + int(quieto * 1000.0)
	while (j.gente.en_camino(id) or Time.get_ticks_msec() < hasta) and Time.get_ticks_msec() < tope:
		await physics_frame
		for alto in [.45, .95, 1.4]:
			consulta.transform = Transform3D(Basis(), a.raiz.global_position + Vector3.UP * alto)
			var r := espacio.intersect_shape(consulta, 1)
			if not r.is_empty():
				printerr("  %s choca con %s en %s" % [id, r[0].collider.get_parent().name, a.raiz.global_position])
				limpio = false
				break
		if not limpio:
			break
	return limpio and not j.gente.en_camino(id)
