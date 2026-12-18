extends SceneTree
## Objetos sueltos, ciclo completo del mate y cámara de charla, con la escena real.
var fallos := 0
var j
var o
var m
var pips := 0


func _initialize():
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle)


func tecla(k: Key):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j._input(e)


func boton(b: MouseButton, apretado: bool):
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = apretado
	j._input(e)


func cuadros(n: int):
	for i in n:
		await physics_frame


func segundos(t: float):
	await create_timer(t).timeout


func mirar(desde: Vector3, hacia: Vector3):
	var n = j.nico
	n.position = desde
	n.velocity = Vector3.ZERO
	var rumbo: Vector3 = hacia - (desde + Vector3.UP * n.altura)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	await cuadros(2)
	j.blanco = n.apuntar(o.mano)


func foto(nombre: String):
	if DisplayServer.get_name() == "headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/tn03_" + nombre + ".png")


func area(id: String) -> Area3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id") == id:
			return a
	return null


## Cuánto se mete una forma en el escenario (capa 1), en metros.
func hundido(b: CollisionObject3D, c: CollisionShape3D) -> float:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = c.shape
	q.transform = c.global_transform
	q.collision_mask = 1
	q.exclude = [b.get_rid()]
	q.margin = 0.0
	var peor := 0.0
	var puntos: Array = b.get_world_3d().direct_space_state.collide_shape(q, 16)
	for i in range(0, puntos.size(), 2):
		peor = maxf(peor, (puntos[i] as Vector3).distance_to(puntos[i + 1]))
	return peor


## Barrido de colisiones: latas que caen sobre cada mueble y Nico caminando contra paredes, muebles y esquinas.
func colisiones():
	# Una lluvia de latas sobre el shop, el depósito, el baño y la gomería: ninguna se hunde, atraviesa el piso
	# ni queda temblando parada.
	var latas: Array[RigidBody3D] = []
	for zona in [
		Rect2(-4.9, -3.9, 9.8, 8.8), Rect2(5.1, .1, 3.4, 4.8), Rect2(9.1, -3.9, 2.8, 2.8), Rect2(-15.7, 3.7, 6.4, 4.8)
	]:
		var x: float = zona.position.x + .1
		while x < zona.end.x:
			var z: float = zona.position.y + .1
			while z < zona.end.y:
				var b := RigidBody3D.new()
				b.collision_layer = 0
				b.collision_mask = 1
				b.continuous_cd = true
				b.mass = .35
				var c := CollisionShape3D.new()
				var forma := CylinderShape3D.new()
				forma.radius = .033
				forma.height = .12
				c.shape = forma
				b.add_child(c)
				j.mundo.add_child(b)
				b.global_position = Vector3(x, 2.5 if zona.position.x > -10 else 2.1, z)
				latas.append(b)
				z += .3
			x += .3
	await segundos(4.0)
	var malas: Array[String] = []
	for b in latas:
		var p := b.global_position
		# Una lata acostada rueda (por el piso o por la fórmica): eso no es temblar.
		var rueda := absf(b.global_basis.y.normalized().y) < .5 and b.linear_velocity.length() < 1.5
		if p.y < -.1 or hundido(b, b.get_child(0)) > .02 or (not rueda and b.linear_velocity.length() > .05):
			malas.append("%.2f,%.2f,%.2f" % [p.x, p.y, p.z])
		b.queue_free()
	verificar(
		malas.is_empty(),
		"latas hundidas, caídas o temblando (%d de %d): %s" % [malas.size(), latas.size(), str(malas.slice(0, 8))]
	)

	# Nico contra todo: desde cada punto libre del shop, el depósito, el baño y la vereda camina en ocho
	# direcciones. Donde no hay nada adelante avanza; nunca trepa a un mueble ni se cae.
	j.prueba = true
	var n = j.nico
	var capsula: Shape3D
	for c in n.get_children():
		if c is CollisionShape3D:
			capsula = c.shape
	var mundo: PhysicsDirectSpaceState3D = n.get_world_3d().direct_space_state
	var problemas: Array[String] = []
	var puntos := 0
	for zona in [
		Rect2(-4.7, -3.7, 9.4, 8.4), Rect2(5.3, .3, 3.0, 4.4), Rect2(9.3, -3.7, 2.4, 2.4), Rect2(-6, -9, 12, 4.5)
	]:
		var x: float = zona.position.x
		while x < zona.end.x:
			var z: float = zona.position.y
			while z < zona.end.y:
				var p := Vector3(x, .02, z)
				var q := PhysicsShapeQueryParameters3D.new()
				q.shape = capsula
				q.transform = Transform3D(Basis.IDENTITY, p + Vector3.UP * .92)
				q.collision_mask = 1
				if mundo.intersect_shape(q, 1).is_empty():
					puntos += 1
					for k in 8:
						var dir := Vector3(cos(k * TAU / 8), 0, sin(k * TAU / 8))
						n.position = p
						n.velocity = Vector3.ZERO
						for f in 12:
							n.velocity = Vector3(
								dir.x * 2.04, -1.4 if n.is_on_floor() else n.velocity.y - .27, dir.z * 2.04
							)
							n.move_and_slide()
						var mov := PhysicsShapeQueryParameters3D.new()
						mov.shape = capsula
						mov.transform = Transform3D(Basis.IDENTITY, p + Vector3.UP * .93)
						mov.motion = dir * .4
						mov.collision_mask = 1
						mov.exclude = [n.get_rid()]
						var libre: bool = mundo.cast_motion(mov)[0] > .95
						var avance := Vector2(n.position.x - p.x, n.position.z - p.z).length()
						if n.position.y > .3:
							problemas.append("trepa en %.1f,%.1f" % [x, z])
						elif n.position.y < -.3:
							problemas.append("se cae en %.1f,%.1f" % [x, z])
						elif libre and avance < .07:
							problemas.append("trabado en %.1f,%.1f hacia %d" % [x, z, k])
				z += .5
			x += .5
	j.prueba = false
	n.inicio()
	verificar(puntos > 150, "puntos libres para caminar: %d" % puntos)
	verificar(problemas.is_empty(), "Nico contra paredes y muebles: " + str(problemas.slice(0, 10)))


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	o = j.objetos
	m = j.mate
	j.ui.pip.connect(func(_v): pips += 1)
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await segundos(2.2)

	# Las ofertas siguen a mano sin ocupar el paso hacia el depósito.
	verificar(
		not j.nico.test_move(Transform3D(Basis.IDENTITY, Vector3(2.4, .025, 1.31)), Vector3(1.45, 0, 0)),
		"pasillo del exhibidor libre"
	)
	for producto in o.lista:
		if producto.get_meta("id") in ["alfajor0", "alfajor1", "papas2", "galletitas3", "chicles4", "lata5", "lata6"]:
			verificar(
				producto.position.y > .925 and producto.position.x > 4.3,
				"oferta apoyada junto a la pared " + str(producto.get_meta("id"))
			)
	# Nada tiembla solo: con la cámara quieta, lo apoyado en el mostrador y las latas no se mueven en dos segundos y duermen.
	var quietos: Array[RigidBody3D] = []
	for b in o.lista:
		var id: String = b.get_meta("id")
		if (
			b.visible
			and not b.freeze
			and (
				(
					id
					in [
						"mate",
						"termo",
						"yerba",
						"bombilla",
						"atado",
						"encendedor",
						"encendedor2",
						"birome",
						"cuaderno",
						"calculadora"
					]
				)
				or b.get_meta("material") == "lata"
			)
		):
			quietos.append(b)
	var nombres: Array = quietos.map(func(b): return b.get_meta("id"))
	verificar(
		nombres.has("mate") and nombres.has("termo") and nombres.has("yerba") and quietos.size() >= 8,
		"objetos del mostrador para medir el temblor: " + str(nombres)
	)
	await segundos(1.0)
	var fotos := {}
	for b in quietos:
		fotos[b] = b.global_transform
	await segundos(2.0)
	for b in quietos:
		var t0: Transform3D = fotos[b]
		var corrido: float = t0.origin.distance_to(b.global_position)
		var giro: float = rad_to_deg(
			(
				(t0.basis.orthonormalized().inverse() * b.global_basis.orthonormalized())
				. get_rotation_quaternion()
				. get_angle()
			)
		)
		verificar(
			corrido < .0002 and giro < .02 and b.sleeping,
			(
				"%s quieto y dormido (%.5f m, %.3f°, %s)"
				% [b.get_meta("id"), corrido, giro, "duerme" if b.sleeping else "despierto"]
			)
		)

	# Agarrar el mate mirándolo desde atrás del mostrador.
	await mirar(Vector3(.37, .02, 3.25), m.mate.global_position)
	verificar(j.blanco == m.mate, "mirar el mate, vi " + str(j.blanco))
	tecla(KEY_E)
	verificar(o.mano == m.mate, "agarrar el mate")
	await cuadros(20)
	var cerca: float = m.mate.global_position.distance_to(j.nico.cam.global_position)
	verificar(cerca < .95, "el mate sigue a la mano (%.2f m)" % cerca)
	# Mirarlo de cerca y girarlo.
	var antes: Basis = m.mate.global_basis
	boton(MOUSE_BUTTON_RIGHT, true)
	verificar(o.mirando, "inspeccionar")
	for i in 10:
		var mov := InputEventMouseMotion.new()
		mov.screen_relative = Vector2(25, 0)
		j._input(mov)
		await physics_frame
	await cuadros(10)
	verificar(not m.mate.global_basis.is_equal_approx(antes), "girar el mate")
	await foto("inspeccion")
	boton(MOUSE_BUTTON_RIGHT, false)
	verificar(o.mirando, "soltar el botón conserva la inspección")
	verificar(o._acercamiento > .95, "la inspección acercó el mate")
	boton(MOUSE_BUTTON_RIGHT, true)
	boton(MOUSE_BUTTON_RIGHT, false)
	verificar(not o.mirando, "otro clic devuelve la mano")

	# Yerba vieja al tacho, enjuagar, yerba nueva, sacudir y bombilla.
	await mirar(Vector3(2.62, .02, 3.75), m.TACHO + Vector3.UP * .5)
	verificar(m.accion(o.mano, j.blanco) == "Vaciar la yerba", "ofrecer vaciar, vi " + str(j.blanco))
	tecla(KEY_E)
	verificar(not m.cargado and m.sucio and m.bombilla.visible, "vaciar el mate")
	await mirar(Vector3(1.95, .02, 3.75), m.PILETA + Vector3.UP * .08)
	verificar(m.accion(o.mano, j.blanco) == "Enjuagar el mate", "ofrecer enjuagar")
	tecla(KEY_E)
	verificar(not m.sucio, "enjuagar")
	tecla(KEY_Q)
	verificar(o.mano == null, "dejar el mate")
	await cuadros(30)
	o.agarrar(m.yerba)
	m.ejecutar(m.yerba, m.mate)
	verificar(m.cargado and not m.montana, "echar yerba")
	o.agarrar(m.mate)
	verificar(m.uso(o.mano) == "Tapar y sacudir", "ofrecer sacudir")
	tecla(KEY_R)
	verificar(m.montana, "sacudir")
	o.soltar()
	o.agarrar(m.bombilla)
	m.ejecutar(m.bombilla, m.mate)
	verificar(m.puesta and not m.bombilla.visible, "poner la bombilla")

	# Pava: llenar, anafe, hervir, termo.
	o.agarrar(m.pava)
	await cuadros(2)
	verificar(not m.en_anafe, "sacar la pava del anafe")
	m.ejecutar(m.pava, area("pileta"))
	verificar(m.pava_agua > .9, "llenar la pava")
	m.ejecutar(m.pava, area("anafe"))
	verificar(m.en_anafe and o.mano == null, "apoyar la pava")
	m.ejecutar(null, area("anafe"))
	verificar(m.anafe, "prender el anafe")
	for i in 40:
		m._physics_process(1.0)
	verificar(m.pava_temp >= 96.0, "hervir (%.0f °C)" % m.pava_temp)
	await mirar(Vector3(1.3, .02, 3.55), m.ANAFE + Vector3(.4, 0, 0))
	await segundos(1.2)
	await foto("mesada")
	await cuadros(2)
	verificar(m._silbido.playing, "silba la pava")
	o.agarrar(m.pava)
	m.ejecutar(m.pava, m.termo)
	verificar(m.termo_agua > .95 and m.termo_temp > 80.0, "pasar al termo (%.0f °C)" % m.termo_temp)
	o.soltar()
	# Cebar con agua hervida quema la yerba. Cebar cuenta la cebada y los sorbos la vacían.
	o.agarrar(m.mate)
	m.ejecutar(m.mate, m.pava)
	verificar(m.cebado and m.quemado and m.cebadas == 1, "cebar con agua hervida")
	m.tapada = false
	verificar(m.uso(o.mano) == "Tomar", "ofrecer tomar")
	# Cada sorbo sube a la boca y baja: hasta que termina, R no empieza otro.
	for i in m.sorbos_cebada:
		tecla(KEY_R)
		o.terminar_sorbo()
	verificar(not m.cebado and m.sorbos == 0 and m.cebadas == 1, "tomar hasta vaciarlo")
	await segundos(1.4)
	tecla(KEY_Q)

	# Tirar una lata con fuerza.
	var lata: RigidBody3D = o.lista.filter(func(b): return b.get_meta("id") == "lata_vacia")[0]
	await mirar(Vector3(1.25, .02, -4.6), lata.global_position)
	verificar(j.blanco == lata, "mirar la lata, vi " + str(j.blanco))
	tecla(KEY_E)
	verificar(o.mano == lata, "agarrar la lata")
	await cuadros(10)
	await foto("mano")
	boton(MOUSE_BUTTON_LEFT, true)
	await segundos(.9)
	boton(MOUSE_BUTTON_LEFT, false)
	verificar(
		o.mano == null and lata.linear_velocity.length() > 5.0,
		"tirar la lata (%.1f m/s)" % lata.linear_velocity.length()
	)
	await segundos(1.5)
	verificar(lata.global_position.y > -.5, "la lata no atraviesa el piso")

	# Algo que atraviesa el piso cae sin contactos: igual vuelve a su lugar.
	var piedra: RigidBody3D = o.lista.filter(func(b): return b.get_meta("id") == "piedra1")[0]
	piedra.global_position = Vector3(-2.75, -3.0, -7.55)
	piedra.linear_velocity = Vector3.DOWN * 6.0
	await cuadros(3)
	verificar(piedra.global_position.y > -.5, "rescatar lo que cae del mapa (%.1f)" % piedra.global_position.y)
	# Lo que estaba apoyado sobre algo que se agarra no queda dormido en el aire.
	var agua: RigidBody3D = o.lista.filter(func(b): return b.get_meta("id") == "agua")[0]
	var arriba: RigidBody3D = o.lista.filter(func(b): return b.get_meta("id") == "chicles4")[0]
	arriba.global_position = agua.global_position + Vector3.UP * .4
	arriba.linear_velocity = Vector3.ZERO
	arriba.sleeping = true
	await cuadros(2)
	o.agarrar(agua)
	verificar(not arriba.sleeping, "despertar lo que tenía encima")
	await segundos(.6)
	verificar(arriba.global_position.y < .2, "lo de arriba cae al piso (%.2f)" % arriba.global_position.y)
	o.soltar()

	# Una botella que cae fuerte se rompe. Reiniciar la repone.
	var botella: RigidBody3D = o.lista.filter(func(b): return b.get_meta("id") == "botella0")[0]
	botella.global_position += Vector3.UP * .4
	botella.linear_velocity = Vector3(0, -9, 0)
	await segundos(.6)
	verificar(not botella.visible, "romper la botella")
	o.reiniciar()
	m.reiniciar()
	await cuadros(2)
	verificar(botella.visible and m.cargado and m.en_anafe, "reiniciar objetos y mate")

	# Escoba y trapeador soltados con Q frente al estante del depósito, mirando derecho: no quedan
	# en la ranura entre el estante y la pared y se pueden volver a agarrar.
	for id in ["trapeador", "escoba"]:
		var h: RigidBody3D = o.lista.filter(func(b): return b.get_meta("id") == id)[0]
		for paso in 6:
			var x := 6.0 + paso * .17
			var z := 1.07 + (paso % 3) * .07
			o.agarrar(h)
			await mirar(Vector3(x, .02, z), Vector3(x, 1.6, -1.0))
			await cuadros(20)
			tecla(KEY_Q)
			await segundos(2.0)
			verificar(
				(
					h.global_position.z > .81
					or h.global_position.z < .07
					or h.global_position.x < 5.3
					or h.global_position.x > 8.3
				),
				(
					"%s fuera de la ranura del estante (%.2f, %.2f, %.2f)"
					% [id, h.global_position.x, h.global_position.y, h.global_position.z]
				)
			)
			# Si cayó para atrás, a los pies, Nico da un paso atrás para verla (como cualquiera).
			await mirar(Vector3(x, .02, maxf(1.75, h.global_position.z + .6)), h.global_position)
			verificar(j.blanco == h, "%s se vuelve a apuntar desde el frente, vi %s" % [id, str(j.blanco)])
			tecla(KEY_E)
			verificar(o.mano == h, "volver a agarrar %s" % id)
			o.soltar()
			o.reponer(h)
			await cuadros(5)

	# Con algo en la mano y una [E] a la vista, el clic corto usa (la pava al anafe) y no revolea.
	o.agarrar(m.pava)
	await cuadros(10)
	m.ejecutar(m.pava, area("pileta"))
	await mirar(Vector3(2.3, .02, 3.75), area("anafe").global_position)
	verificar(m.accion(o.mano, j.blanco) != "", "ofrecer la pava al anafe, vi " + str(j.blanco))
	boton(MOUSE_BUTTON_LEFT, true)
	await cuadros(1)
	boton(MOUSE_BUTTON_LEFT, false)
	verificar(m.en_anafe and o.mano == null, "el clic corto apoya la pava en el anafe")
	# Sostenido, carga y revolea igual.
	var suelta: RigidBody3D = o.lista.filter(func(b): return b.get_meta("material") == "lata" and b.visible and not b.freeze)[0]
	o.agarrar(suelta)
	await mirar(Vector3(2.3, .02, 3.75), area("anafe").global_position)
	boton(MOUSE_BUTTON_LEFT, true)
	await segundos(.4)
	boton(MOUSE_BUTTON_LEFT, false)
	verificar(
		o.mano == null and suelta.linear_velocity.length() > 2.0,
		"el clic sostenido revolea (%.1f m/s)" % suelta.linear_velocity.length()
	)
	await segundos(.5)
	o.reiniciar()
	m.reiniciar()
	await cuadros(2)

	# Una botella que estuvo en la mano se rompe igual: la vista vuelve al cuerpo y saltan los vidrios.
	var otra: RigidBody3D = o.lista.filter(func(b): return b.get_meta("id") == "botella1")[0]
	var vista_botella: Node3D = otra.get_meta(&"vista_mano")
	for i in 2:
		o.agarrar(otra)
		await cuadros(5)
		verificar(o._vista == vista_botella, "la botella reutiliza la vista preparada al cargar")
		o.soltar(false)
		await cuadros(5)
		verificar(vista_botella.transform.is_equal_approx(Transform3D.IDENTITY), "vista alineada al soltar")
		verificar(vista_botella.get_child(0) is MeshInstance3D, "la botella conserva las piezas")
	var vidrios: int = o._restos.size()
	# Después de reiniciar los golpes callan un rato.
	o._silencio = 0.0
	otra.global_position += Vector3.UP * .4
	otra.linear_velocity = Vector3(0, -9, 0)
	await segundos(.6)
	verificar(
		not otra.visible and o._restos.size() == vidrios + 8,
		"romper una botella que estuvo en la mano (%d vidrios)" % (o._restos.size() - vidrios)
	)

	# La losa de la marquesina es sólida, y lo que queda arriba de ella o del techo del shop vuelve a su lugar.
	var arriba_lata: RigidBody3D = o.lista.filter(func(b): return b.get_meta("id") == "lata_vacia")[0]
	var escoba: RigidBody3D = o.lista.filter(func(b): return b.get_meta("id") == "escoba")[0]
	for b in [arriba_lata, escoba]:
		b.global_position = Vector3(0, 6, -10) if b == arriba_lata else Vector3(2.8, 3.8, .75)
		b.linear_velocity = Vector3.ZERO
		b.sleeping = false
	var mas_bajo := 99.0
	for i in 45:
		await physics_frame
		mas_bajo = minf(mas_bajo, arriba_lata.global_position.y)
	verificar(mas_bajo > 4.0, "la lata atraviesa la losa de la marquesina (%.2f)" % mas_bajo)
	await segundos(2.5)
	verificar(arriba_lata.global_position.y < 3.3, "la lata vuelve de arriba de la marquesina")
	verificar(escoba.global_position.y < 3.3, "la escoba vuelve del techo del shop")

	# Las corredizas no cierran a través de lo suelto: lo corren fuera del vano. Con algo en la mano en el vano, no cierran.
	var frente: Dictionary = j.edificio.puertas["frente"]
	preload("res://escenas_dev.gd").abrir(j, "frente")
	await cuadros(3)
	var cajon: RigidBody3D = o.lista.filter(func(b): return b.get_meta("id") == "cajon")[0]
	cajon.global_position = frente.base.to_global(Vector3(frente.ancho * .5, .25, frente.hoja.position.z))
	cajon.linear_velocity = Vector3.ZERO
	await segundos(1.0)
	j.nico.position = frente.base.to_global(Vector3(frente.ancho * .5, 0, 1.4))
	j.accion_puerta("frente")
	await segundos(1.0)
	var en_vano: Vector3 = frente.base.to_local(cajon.global_position)
	verificar(
		not frente.abierta and absf(en_vano.z - frente.hoja.position.z) > .25,
		"la puerta cierra a través del cajón (z %.2f, hoja %.2f)" % [en_vano.z, frente.hoja.position.z]
	)
	o.reponer(cajon)
	preload("res://escenas_dev.gd").abrir(j, "frente")
	var bidon: RigidBody3D = o.lista.filter(func(b): return b.get_meta("id") == "bidon")[0]
	await mirar(Vector3(0, .02, -3.3), Vector3(0, 1.0, -4.3))
	var distancia: float = o.distancia
	o.agarrar(bidon)
	o.distancia = 1.0
	await cuadros(20)
	j.accion_puerta("frente")
	await segundos(.6)
	verificar(frente.abierta and o.mano == bidon, "la puerta cierra a través de lo que Nico tiene en la mano")
	o.soltar(false)
	o.reponer(bidon)
	o.distancia = distancia
	await cuadros(5)

	# Los clics soltados con la pausa o un papel abiertos no dejan prendida la inspección ni la carga.
	var en_mano: RigidBody3D = o.lista.filter(func(b): return b.get_meta("material") == "lata" and b.visible and not b.freeze)[0]
	o.agarrar(en_mano)
	await cuadros(5)
	boton(MOUSE_BUTTON_RIGHT, true)
	tecla(KEY_ESCAPE)
	boton(MOUSE_BUTTON_RIGHT, false)
	tecla(KEY_ESCAPE)
	verificar(not j.pausa and not o.mirando, "el clic derecho soltado en la pausa deja la inspección prendida")
	boton(MOUSE_BUTTON_LEFT, true)
	tecla(KEY_ESCAPE)
	boton(MOUSE_BUTTON_LEFT, false)
	tecla(KEY_ESCAPE)
	await segundos(.3)
	verificar(o.mano == en_mano and o.carga < 0.0, "el clic soltado en la pausa sigue cargando (%.2f)" % o.carga)
	boton(MOUSE_BUTTON_LEFT, true)
	j.ver("prueba", "Prueba", "Un papel.")
	boton(MOUSE_BUTTON_LEFT, false)
	j.cerrar()
	await segundos(.3)
	verificar(o.mano == en_mano and o.carga < 0.0, "el clic soltado con un papel sigue cargando (%.2f)" % o.carga)
	o.soltar()
	o.reiniciar()
	await cuadros(2)

	# Charla: entra suave, encuadra la cara, escribe letra por letra y sale.
	j.nico.position = Vector3(-.17, .02, 4.27)
	j.gente.ubicar("sergio", Vector3(-.2, 0, 1.05), 0.0)
	j.nico.rotation.y = 2.4
	await cuadros(2)
	(
		j
		. historia
		. hablar(
			"prueba",
			"Sergio",
			"Hola. ¿Esto se escucha bien desde ahí atrás? Te lo pregunto porque con la lluvia y el ruido de la heladera no te escucho ni la mitad de lo que decís, y no quiero que me cobres de más.",
			["Sí, perfecto."],
			"sergio"
		)
	)
	verificar(j.ui.escribiendo and not j.ui.botones[0].visible, "texto letra por letra")
	await segundos(.15)
	verificar(
		absf(angle_difference(j.nico.rotation.y, 2.4)) > .05 and absf(angle_difference(j.nico.rotation.y, 2.4)) < 2.2,
		"la cámara gira de a poco"
	)
	await segundos(.9)
	var cara: Vector3 = j.gente.posicion("sergio") + Vector3.UP * 1.4 - j.nico.cam.global_position
	var desvio := rad_to_deg((-j.nico.cam.global_basis.z).angle_to(cara))
	verificar(desvio < 14.0, "encuadrar la cara de quien habla (%.1f°)" % desvio)
	# Desde la 0.6.1 el lente depende de la distancia (36° a 60°), siempre más cerrado que el de Nico.
	verificar(
		j.nico.cam.fov >= 35.0 and j.nico.cam.fov < j.nico.campo_visual - 2.0,
		"cerrar el campo visual (%.1f°)" % j.nico.cam.fov
	)
	verificar(pips > 0, "voces al escribir")
	await foto("charla")
	tecla(KEY_E)
	await process_frame
	verificar(not j.ui.escribiendo and j.ui.botones[0].visible, "completar el texto con E")
	tecla(KEY_E)
	await segundos(.7)
	verificar(j.ui.modo == "" and not j.conversacion.activo, "salir de la charla")
	verificar(absf(j.nico.cam.fov - j.nico.campo_visual) < 1.5, "volver al campo visual")

	# Un golpe cerca del hombre lo da vuelta a mirar a Nico, pero después lo suelta: la historia manda.
	j.gente.ubicar("hombre", Vector3(1.46, 0, -4.61), 0.0)
	var hombre = j.gente._actores["hombre"]
	o._reaccion(Vector3(-1.4, 1.5, -4.0), 1.0)
	await segundos(3.2)
	verificar(hombre.mira == j.nico.cam, "el golpe no da vuelta al hombre hacia Nico")
	await segundos(4.0)
	verificar(hombre.mira == null, "el hombre se queda mirando a Nico después del golpe: %s" % str(hombre.mira))
	j.gente.ocultar("hombre")

	await colisiones()

	print("Objetos · fallos ", fallos)
	await j.apagar_audio_de_prueba()
	await segundos(.2)
	quit(0 if fallos == 0 else 1)
