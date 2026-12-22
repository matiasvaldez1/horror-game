extends SceneTree
## Chiquito: paseo dentro del alambrado, pies que no patinan, la pelota ida y vuelta,
## dejarla en el piso, pelota perdida y la API de la historia.
## Ejecutar con --headless --script res://pruebas/prueba_perro.gd
var fallos := 0
var j
var p
var o
## Atrás del shop, a más de siete metros de la cucha.
const LEJOS_ATRAS := Vector3(-7, 0, 7.5)


func _initialize():
	call_deferred("ejecutar")


func verificar(bien: bool, detalle: String):
	if not bien:
		fallos += 1
		print("FALLÓ  ", detalle)


func dentro(pos: Vector3) -> bool:
	return absf(pos.x) < 17.6 and pos.z > -16.7 and pos.z < 9.8 and not j.interior(pos)


func pararse(pos: Vector3, mira: Vector3):
	j.nico.position = pos + Vector3.UP * .002
	j.nico.velocity = Vector3.ZERO
	var rumbo: Vector3 = mira - (pos + Vector3.UP * j.nico.altura)
	j.nico.rotation.y = atan2(-rumbo.x, -rumbo.z)
	j.nico.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)


## Simula a mano, sin esperar cuadros: el paseo largo y la medición de los pies.
func simular(segundos: float, revisar := true) -> Dictionary:
	var dt := 1.0 / 60.0
	var r := {"fuera": 0, "recorrido": 0.0, "deriva": 0.0, "forzados": 0}
	var antes: Vector3 = p.raiz.position
	var apoyos := {}
	var forzados0: int = p.forzados
	for i in int(segundos / dt):
		p.simular(dt)
		var pos: Vector3 = p.raiz.position
		r.recorrido += pos.distance_to(antes)
		antes = pos
		if revisar and not dentro(pos):
			r.fuera += 1
			if r.fuera == 1:
				printerr("  fuera en ", pos, " estado ", p.estado)
		# Pie apoyado: la almohadilla no se mueve mientras su apoyo no cambie.
		for k in 4:
			var pata = p.patas[k]
			if pata.vuela or not p._quieto_pose():
				apoyos.erase(k)
				continue
			var ahora: Vector3 = pata.pata.global_position
			if apoyos.has(k) and apoyos[k][0] == pata.pie:
				r.deriva = maxf(r.deriva, ahora.distance_to(apoyos[k][1]))
			else:
				apoyos[k] = [pata.pie, ahora]
	r.forzados = p.forzados - forzados0
	return r


func cuadros(n: int):
	for i in n:
		await physics_frame


## Espera en tiempo de juego real hasta que se cumpla la condición.
func hasta(cond: Callable, segundos: float) -> bool:
	var limite := Time.get_ticks_msec() + int(segundos * 1000.0 / Engine.time_scale) + 500
	while Time.get_ticks_msec() < limite:
		if cond.call():
			return true
		await physics_frame
	return cond.call()


func tirar(direccion: Vector3, fuerza: float):
	var desde: Vector3 = j.nico.position
	pararse(desde, desde + Vector3.UP * 1.9 + direccion.normalized() * 5.0)
	await cuadros(2)
	o.carga = fuerza * .8
	o.tirar()


## Atrás del shop y fuera del paso: ni en el playón, ni en el camino de la puerta de servicio a la
## tranquerita, ni contra la leña. Todo entra entre la pared y el alambrado.
func _sitio_de_la_cucha():
	const Edificio = preload("res://edificio.gd")
	const Fondo = preload("res://fondo.gd")
	verificar(p.CUCHA.z > 5.5 and p.CUCHA.z < 9.0, "la cucha no está atrás del shop: " + str(p.CUCHA))
	var caja := AABB(p.CUCHA + p.CASITA, Vector3.ZERO)
	for pieza in p._cosas.casita.get_parent().find_children("*", "MeshInstance3D", true, false):
		caja = caja.merge(pieza.global_transform * pieza.get_aabb())
	verificar(caja.position.z > 5.07, "la casita se mete en la pared del fondo: " + str(caja))
	verificar(caja.end.x < p.CUCHA.x - .1, "el techo de la casita tapa la manta: " + str(caja))
	verificar(p.PLATO.x + .15 < Edificio.LENA.x - 1.0 - .6, "el plato queda contra la leña")
	var paso := [p.PUERTAS[1], Vector3(9.0, 0, 6.6), Vector3(Fondo.BOCA.x, 0, 9.3)]
	for i in paso.size() - 1:
		verificar(p._recta(paso[i], paso[i + 1]), "tapado el paso a la tranquerita en %s" % paso[i])
		for cosa in [p.CUCHA, p.PLATO, p.CUCHA + p.CASITA]:
			var cerca := Geometry3D.get_closest_point_to_segment(cosa, paso[i], paso[i + 1])
			verificar(cerca.distance_to(cosa) > 2.0, "la cucha invade el paso a la tranquerita: %s" % cosa)
	# Por atrás del edificio se sigue pasando de punta a punta, también a pie.
	verificar(p._recta(Vector3(-8.5, 0, 8), Vector3(9, 0, 8)), "tapado el fondo de punta a punta")
	for lugar in p.RINCONES + p.PUERTAS + p.BAJO_TECHO + p.ESCONDITES + [p.PLATO]:
		var ida: Array = p._astar.get_id_path(p._celda(p.CUCHA), p._cerca_libre(lugar, 3))
		verificar(not ida.is_empty(), "desde la cucha no llega a " + str(lugar))


## Echado en la manta, ningún hueso toca la pared del fondo ni la casita.
func _echado_en_la_manta(detalle: String):
	var frente: float = p.CUCHA.x + p.CASITA.x + .54
	for n in [p.cabeza, p.boca, p.grupa, p.cola[2]]:
		var q: Vector3 = n.global_position
		verificar(q.z > 5.15 and q.x > frente, "%s: %s atraviesa la cucha o la pared" % [detalle, str(q)])


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	p = j.perro
	o = j.objetos
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await create_timer(1.0).timeout
	j.poner_pausa(false)
	await cuadros(2)
	verificar(p._grilla, "la grilla no se armó")
	verificar(p.libre(p.CUCHA), "la cucha quedó en una celda ocupada")
	_sitio_de_la_cucha()
	for e in p.ESCONDITES + p.PUERTAS + p.BAJO_TECHO:
		verificar(p._cerca_libre(e, 3).x >= 0, "punto sin celda libre cerca: " + str(e))
	var ids := 0
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id") == "perro":
			ids += 1
	verificar(ids == 1, "un solo uso del perro, hay " + str(ids))
	# Nada de lo que toca el rayo de la vista (áreas y objetos) se queda sin prompt: la cama decía «null».
	var mudos: Array[String] = []
	for a in get_nodes_in_group("interactivos"):
		if a.collision_layer != 0 and j.rotulo(a) == "":
			mudos.append(str(a.get_meta("id", "?")))
	verificar(mudos.is_empty(), "áreas sin prompt: " + str(mudos))
	mudos.clear()
	for c in j.find_children("*", "CollisionObject3D", true, false):
		if c.collision_layer & (2 | 4) and c.has_meta("id") and j.rotulo(c) == "":
			mudos.append(str(c.get_meta("id")))
	for cama in p._camas:
		if j.rotulo(cama) == "":
			mudos.append("cama " + str(cama.name))
	verificar(mudos.is_empty(), "cosas del perro o del rayo sin prompt: " + str(mudos))
	verificar(
		(
			j.rotulo(p._cosas.cucha) == "Cucha del perro"
			and j.rotulo(p._cosas.manta) == "Manta del perro"
			and j.rotulo(p._cosas.plato) == "Plato del perro"
		),
		"prompts de la cucha antes del nombre"
	)

	# El pasajero se controla a mano durante esta prueba para poder probar también
	# varias devoluciones sin que coincidan con el micro de la una.
	j.vecinos._espera = 9999.0
	# 1. Paseo libre de 120 s con Nico adentro del shop: dentro del alambrado y sin patinar.
	p.set_physics_process(false)
	pararse(Vector3(-.2, 0, 3.6), Vector3(-.2, 1.6, 0))
	p._ganas = 999.0
	var r := simular(120.0)
	print(
		(
			"  paseo: recorrió %.1f m, deriva %.4f m, forzados %d, aterrizajes %d"
			% [r.recorrido, r.deriva, r.forzados, p.aterrizajes]
		)
	)
	verificar(r.fuera == 0, "salió del área caminable %d cuadros" % r.fuera)
	verificar(r.recorrido > 25.0, "casi no se movió en dos minutos (%.1f m)" % r.recorrido)
	verificar(r.deriva < .012, "un pie apoyado se corrió %.3f m" % r.deriva)
	verificar(p.deriva_max < .012, "la IK no llegó al pie apoyado (%.3f m)" % p.deriva_max)
	verificar(r.forzados <= p.aterrizajes * .05 + 2, "demasiados pasos de emergencia: %d" % r.forzados)
	# Trote y galope también sin patinar: ir y volver de punta a punta.
	p._cambiar("quieto")
	p._modo = "quieto"
	for meta in [[Vector3(-12, 0, -14), 6.0], [Vector3(12, 0, -14), 2.2], [Vector3(12.5, 0, -3), 1.1]]:
		p._ir(meta[0], meta[1])
		r = simular(14.0)
		verificar(r.deriva < .015, "rapidez %.1f: un pie apoyado se corrió %.3f m" % [meta[1], r.deriva])
		verificar(
			p.raiz.position.distance_to(meta[0]) < 1.0,
			"no llegó a " + str(meta[0]) + ", quedó en " + str(p.raiz.position)
		)
	p.set_physics_process(true)
	p.modo("libre")

	# Al sentarse con la devolución ya en marcha, Chiquito se lleva la pelota a su cama.
	for silla in ["silla_afuera", "silla_caja"]:
		var pie := Vector3(-3.33, 0, -5.7) if silla == "silla_afuera" else Vector3(-1.74, .01, 3.36)
		pararse(pie, j.descanso.ASIENTOS[silla])
		p.raiz.position = Vector3(-3, 0, -6.5)
		p._antes = p.raiz.position
		p._tomar()
		p._cambiar("ofrecer")
		j.descanso.accion(silla)
		await cuadros(3)
		verificar(j.nico.sentado and p.estado == "descansar" and p._en_boca, silla + " interrumpe la entrega")
		# La cucha está atrás del shop: desde el frente da la vuelta entera al edificio.
		verificar(
			await hasta(func(): return p._llego() and p._pose == "echado" and p._w >= 1.0, 30.0),
			silla + ": no llegó a echarse, quedó en " + str(p.raiz.position)
		)
		await cuadros(60)
		_echado_en_la_manta(silla)
		verificar(p.raiz.position.distance_to(p.CUCHA) < .6 and p._pose == "echado", silla + " descansa en la cucha")
		verificar(
			not p._en_boca and p.pelota.global_position.distance_to(p.CUCHA) < 2,
			silla + " deja la pelota lejos de la silla"
		)
		p._ganas = 0.0
		await cuadros(60)
		verificar(p.estado == "descansar", silla + " no vuelve a jugar mientras Nico sigue sentado")
		j.descanso.reiniciar()
		await cuadros(3)
		verificar(p.estado == "pasear" and p._ganas > 0.0, silla + " vuelve a pasear sin insistir")

	# Un pasajero se acerca mientras Chiquito trae la pelota. Encara hacia la
	# cucha y no ofrece otra mientras la ventanilla siga ocupada.
	j.vecinos._estado = "viene"
	p._tomar()
	p._cambiar("traer")
	await cuadros(2)
	verificar(p.estado == "descansar", "corta la devolución cuando viene el pasajero")
	j.vecinos._estado = "esperando"
	j.vecinos._vuelta = 55.0
	await cuadros(100)
	var ventanilla := Vector3(1.75, 0, -4.75)
	verificar(p.raiz.position.distance_to(ventanilla) > 3.0, "deja libre la ventanilla")
	verificar(await hasta(func(): return not p._en_boca, 30.0), "no deja la pelota en la cucha")
	verificar(
		p.estado == "descansar" and p.pelota.global_position.distance_to(p.CUCHA) < 2.0,
		"la dejó lejos de la cucha: " + str(p.pelota.global_position)
	)
	j.vecinos._estado = "espera"
	await cuadros(5)
	verificar(p.estado == "pasear" and p._ganas > 0.0, "no insiste al irse el pasajero")
	p.iniciativas = 1
	# 2. La pelota: la trae, la deja, Nico la tira y vuelve. Tres vueltas.
	Engine.time_scale = 2.0
	o.reponer(p.pelota)
	p.raiz.position = Vector3(-3, 0, -6.5)
	p._antes = p.raiz.position
	p._poner("parado", .01)
	pararse(Vector3(-.5, 0, -6.2), Vector3(-6, 1.2, -6.2))
	p._afuera_t = 10.0
	p._ganas = 0.0
	verificar(
		await hasta(func(): return p.estado == "ofrecer" and p._sub >= 1, 40.0),
		"no trajo la pelota (estado " + p.estado + ")"
	)
	verificar(
		p.pelota.global_position.distance_to(j.nico.position) < 1.7,
		"dejó la pelota lejos de Nico: " + str(p.pelota.global_position)
	)
	verificar(p.iniciativas == 2, "la segunda invitación agota el cupo")
	var direcciones := [Vector3(-1, 0, .15), Vector3(1, 0, .35), Vector3(-1, 0, -.6), Vector3(.2, 0, 1)]
	for vuelta in 3:
		await hasta(func(): return o.mano == null and p.pelota.linear_velocity.length() < .3, 3.0)
		o.agarrar(p.pelota)
		verificar(
			await hasta(func(): return p.estado == "espera_tiro", 2.0),
			"no espera el tiro con la pelota en la mano (estado " + p.estado + ")"
		)
		await cuadros(20)
		var antes: int = p.ciclos
		await tirar(direcciones[vuelta], .55)
		verificar(
			await hasta(func(): return p.estado == "perseguir", 1.0), "no salió a buscarla (estado " + p.estado + ")"
		)
		var volvio: bool = await hasta(func(): return p.ciclos > antes, 35.0)
		verificar(
			volvio,
			"vuelta %d: no la devolvió (estado %s, pelota en %s)" % [vuelta, p.estado, str(p.pelota.global_position)]
		)
		if volvio:
			verificar(p.pelota.global_position.distance_to(j.nico.position) < 1.8, "vuelta %d: la dejó lejos" % vuelta)
		print("  vuelta %d: devuelta (%s)" % [vuelta, str(p.pelota.global_position)])
	verificar(p.ciclos >= 4, "menos de tres vueltas completas")
	verificar(p.iniciativas == 2, "los tiros de Nico no cuentan como invitaciones")
	verificar("juego" in p.oidas, "no ladró jugando con la pelota: " + str(p.oidas))
	verificar("pata" in p.oidas, "no se oyen las patas")

	# 3. Dejarla en el piso con Q corta el juego: se echa al lado.
	await hasta(func(): return o.mano == null and p.pelota.linear_velocity.length() < .3, 3.0)
	o.agarrar(p.pelota)
	await cuadros(30)
	o.soltar()
	verificar(
		await hasta(func(): return p.estado == "echado_pelota", 1.0), "soltarla no lo echa (estado " + p.estado + ")"
	)
	verificar(
		await hasta(func(): return p._pose == "echado" or p._pose == "dormido", 12.0),
		(
			"no se echó (sub %d, en %s, pelota %s, camino %s)"
			% [p._sub, str(p.raiz.position), str(p.pelota.global_position), str(p._camino)]
		)
	)
	verificar(p.raiz.position.distance_to(p._plano(p.pelota.global_position)) < 1.3, "no se echó al lado de la pelota")
	var ciclos: int = p.ciclos
	await create_timer(4.0).timeout
	verificar(p.ciclos == ciclos and p.estado == "echado_pelota", "siguió jugando después de dejarla")

	# 4. Pelota perdida: contra el alambrado de la ruta se rinde, gime y la pelota vuelve a la cucha.
	o.agarrar(p.pelota)
	await cuadros(5)
	pararse(Vector3(1, 0, -15.4), Vector3(1, 1, -20))
	await cuadros(5)
	await tirar(Vector3(0, 0, -1), 1.0)
	verificar(await hasta(func(): return p.estado == "perseguir", 1.0), "no la persigue hacia la ruta")
	verificar(
		await hasta(func(): return p.estado == "rendido", 20.0),
		"no se rinde con la pelota en la ruta (estado %s, pelota %s)" % [p.estado, str(p.pelota.global_position)]
	)
	verificar(dentro(p.raiz.position), "salió a la ruta: " + str(p.raiz.position))
	# Con la ruta abierta la pelota cae en el asfalto, lejos: camina hasta el borde y recién ahí gime.
	verificar(await hasta(func(): return "gemido" in p.oidas, 20.0), "no gime con la pelota perdida")
	verificar(await hasta(func(): return p.estado == "pasear", 20.0), "no vuelve a pasear después de rendirse")
	# Desde la otra punta del fondo, mirándola, tiene la cucha a la vista: no la repone delante de él.
	pararse(LEJOS_ATRAS, p.CUCHA)
	p._reponer = .1
	await cuadros(10)
	verificar(
		p.pelota.global_position.distance_to(p.CUCHA) > 3.0,
		"la pelota apareció en la cucha a la vista de Nico: " + str(p.pelota.global_position)
	)
	pararse(LEJOS_ATRAS, LEJOS_ATRAS + Vector3(-6, 1.6, 0))
	p._reponer = .1
	await cuadros(10)
	verificar(
		p.pelota.global_position.distance_to(p.CUCHA) < 1.2,
		"la pelota no volvió a la cucha: " + str(p.pelota.global_position)
	)
	verificar(p._alcanzable(p.pelota.global_position) == "si", "la pelota repuesta no se alcanza")
	# Desde la caja la pared del fondo tapa la cucha, aunque esté a menos de siete metros. Afuera, no.
	pararse(Vector3(-1.7, 0, 3.4), p.CUCHA)
	verificar(not p._cucha_a_la_vista(), "desde la caja la cucha cuenta como vista a través de la pared")
	pararse(p.CUCHA + Vector3(3, 0, 1.5), p.CUCHA + Vector3(9, 0, 1.5))
	verificar(p._cucha_a_la_vista(), "a tres metros, de espaldas, la pelota puede aparecer")
	pararse(LEJOS_ATRAS, LEJOS_ATRAS + Vector3(-6, 1.6, 0))
	# Tirada lejos sin que estuviera jugando (en el pueblo): también vuelve sola a la cucha.
	var ganas: float = p._ganas
	p._ganas = 999.0
	p._reponer = -1.0
	p.pelota.global_position = Vector3(50, .3, 36)
	p.pelota.linear_velocity = Vector3.ZERO
	verificar(
		await hasta(func(): return p._reponer > 0.0, 6.0),
		"la pelota tirada lejos no vuelve nunca (estado %s, pelota %s)" % [p.estado, str(p.pelota.global_position)]
	)
	p._reponer = .1
	await cuadros(10)
	verificar(
		p.pelota.global_position.distance_to(p.CUCHA) < 1.2,
		"la pelota del pueblo no volvió a la cucha: " + str(p.pelota.global_position)
	)
	# Arriba del mostrador, adentro del shop: no cuenta como perdida ni se mueve sola.
	pararse(Vector3(0, 0, 3.4), Vector3(1, 1, 2.0))
	p._reponer = -1.0
	p.pelota.global_position = Vector3(1, 1.05, 2.05)
	p.pelota.linear_velocity = Vector3.ZERO
	await cuadros(180)
	verificar(p._quieta > 2.0, "la pelota del mostrador no se quedó quieta")
	verificar(p._reponer < 0.0, "la pelota del mostrador quedó para reponer")
	pararse(LEJOS_ATRAS, LEJOS_ATRAS + Vector3(-6, 1.6, 0))
	var sobre: Vector3 = p.pelota.global_position
	p._reponer = .1
	await cuadros(10)
	verificar(
		p.pelota.global_position.distance_to(sobre) < .3,
		"la pelota del mostrador se fue sola a la cucha: " + str(p.pelota.global_position)
	)
	# Dormida arriba del surtidor 1 o del techo del shop: el rescate por altura de objetos no la manda
	# a la cucha delante de Nico. La repone el perro cuando nadie mira.
	for arriba in [Vector3(-3, 4.2, -10.95), Vector3(-4.5, 3.8, -3.5)]:
		pararse(Vector3(-3.5, 0, -6), p.CUCHA + Vector3.UP * .3)
		await cuadros(2)
		verificar(p.a_la_vista(p.CUCHA), "la cucha no queda a la vista para la prueba del techo")
		p._reponer = -1.0
		p.pelota.global_position = arriba
		p.pelota.linear_velocity = Vector3.ZERO
		p.pelota.angular_velocity = Vector3.ZERO
		p.pelota.sleeping = false
		verificar(await hasta(func(): return p.pelota.sleeping, 6.0), "la pelota no se duerme arriba en " + str(arriba))
		await cuadros(90)
		verificar(
			p.pelota.global_position.y > 3.0,
			"la pelota de arriba apareció en la cucha a la vista de Nico: " + str(p.pelota.global_position)
		)
		pararse(LEJOS_ATRAS, LEJOS_ATRAS + Vector3(-6, 1.6, 0))
		await cuadros(2)
		p._reponer = .1
		await cuadros(10)
		verificar(
			p.pelota.global_position.distance_to(p.CUCHA) < 1.2,
			"la pelota de arriba no volvió a la cucha sin nadie mirando: " + str(p.pelota.global_position)
		)
	p._ganas = ganas
	# En el techo no se alcanza; adentro del shop lo espera en la puerta.
	verificar(p._alcanzable(Vector3(0, 3.6, 0)) == "no", "el techo cuenta como alcanzable")
	verificar(p._alcanzable(Vector3(0, .04, -20)) == "no", "la ruta cuenta como alcanzable")
	p.pelota.global_position = Vector3(1.5, .1, 1.0)
	p.pelota.linear_velocity = Vector3.ZERO
	p._cambiar("perseguir")
	verificar(
		await hasta(func(): return p.estado == "puerta", 3.0),
		"con la pelota adentro no va a la puerta (estado " + p.estado + ")"
	)
	verificar(await hasta(func(): return p._pose == "sentado" and p._sub == 2, 25.0), "no se sienta en la puerta")
	verificar(
		p.raiz.position.distance_to(p.PUERTAS[0]) < 1.5, "no espera en la puerta del frente: " + str(p.raiz.position)
	)
	o.reponer(p.pelota)

	# Sin más iniciativas, ni aunque la pelota esté a mano y Nico se quede al lado.
	p._cambiar("pasear")
	p._ganas = 0.0
	p._afuera_t = 30.0
	pararse(p.CUCHA + Vector3(2.3, 0, 1.8), p.CUCHA)
	await cuadros(300)
	verificar(p.estado == "pasear", "no se acerca por tercera vez")
	# 5. API de la historia. En una simulación acelerada los tres ladridos pueden
	# ocupar todos los canales antes de que el audio real termine el primero.
	p._callar()
	p.oidas.clear()
	var acompasar := func():
		if p.estado == "ladrar":
			OS.delay_msec(16)
	physics_frame.connect(acompasar)
	# Se mide la voz, no la vuelta al edificio desde la cucha.
	p.raiz.position = Vector3(-3, 0, -6.5)
	p._antes = p.raiz.position
	p._parar()
	p.ladrar_hacia(Vector3(-1, 1.6, -4.2), 3)
	verificar(p.estado == "ladrar", "ladrar_hacia no ladra")
	verificar(await hasta(func(): return p.estado != "ladrar", 15.0), "no termina de ladrar")
	physics_frame.disconnect(acompasar)
	verificar(p._ladridos == 0, "le quedaron ladridos")
	verificar("alerta" in p.oidas and "grunido" in p.oidas, "ladrar_hacia no suena a alerta y gruñido: " + str(p.oidas))
	p.ladrar_hacia(Vector3(5, 1, -4), 0)
	verificar(await hasta(func(): return p.estado != "ladrar", 8.0), "no termina de gruñir")
	p.modo("inquieto")
	await create_timer(3.0).timeout
	verificar(p.estado == "inquieto" and p.animo == "alerta", "modo inquieto")
	# Inquieto no juega: darle la pelota no lo saca del modo de la historia.
	o.agarrar(p.pelota)
	await cuadros(3)
	p.accion("perro")
	verificar(p._modo == "inquieto" and p.estado == "inquieto", "inquieto, la pelota lo pone a jugar: " + p._modo)
	o.soltar(false)
	o.reponer(p.pelota)
	p.oidas.clear()
	# Lo que se prueba es la voz, no la caminata: si el paseo lo dejó del otro lado del edificio (depende de
	# qué haya en el playón), ladra desde la marquesina.
	if p.raiz.position.distance_to(Vector3(0, 0, -8)) > 8.0:
		p.raiz.position = Vector3(-3, 0, -6.5)
		p._camino.clear()
	p.ladrar_hacia(Vector3(0, 1, -8), 2)
	verificar(await hasta(func(): return "amenaza" in p.oidas, 4.0), "inquieto no ladra grave: " + str(p.oidas))
	var cortada = p._sonar("perro_grunido", p.cabeza.global_position)
	verificar(cortada != null and cortada.playing, "no suena el gruñido antes de esconderse")
	p.esconderse()
	verificar(p.estado == "oculto" and p._voces.is_empty(), "esconderse no corta los ladridos")
	await cuadros(2)
	verificar(not is_instance_valid(cortada), "la voz cortada al esconderse no se libera")
	verificar(
		await hasta(func(): return p._pose == "echado" and p._llego(), 25.0),
		(
			"no se echó en el escondite (estado %s, pose %s, en %s, camino %s, meta %s)"
			% [p.estado, p._pose, str(p.raiz.position), str(p._camino), str(p._meta)]
		)
	)
	var escondido := false
	for e in p.ESCONDITES:
		escondido = escondido or p.raiz.position.distance_to(e) < 1.2
	verificar(escondido, "no está en un escondite: " + str(p.raiz.position))
	verificar(p.animo == "miedo", "escondido sin miedo")
	# Escondido tampoco: con la pelota en la mano sigue temblando en su lugar.
	o.agarrar(p.pelota)
	await cuadros(3)
	p.accion("perro")
	verificar(p._modo == "oculto" and p.estado == "oculto", "escondido, la pelota lo pone a jugar: " + p._modo)
	o.soltar(false)
	o.reponer(p.pelota)
	p.modo("quieto")
	p.ir_a(Vector3(-4, 0, -6))
	verificar(
		await hasta(func(): return p._llego() and p.raiz.position.distance_to(Vector3(-4, 0, -6)) < .8, 25.0),
		"ir_a no llega: " + str(p.raiz.position)
	)
	await create_timer(3.0).timeout
	verificar(
		p.raiz.position.distance_to(Vector3(-4, 0, -6)) < .8 and p.estado == "quieto", "no se quedó donde lo mandaron"
	)
	p.visible_en_historia = false
	await cuadros(10)
	verificar(not p.raiz.visible and p.area.collision_layer == 0, "visible_en_historia=false no lo saca")
	p.visible_en_historia = true
	verificar(p.raiz.visible and p.area.collision_layer == 2, "visible_en_historia=true no lo devuelve")
	p.modo("libre")
	# Caricia: la primera vez aparece la chapita.
	pararse(p.raiz.position + Vector3(1.0, 0, 0), p.raiz.position + Vector3.UP * .4)
	j.usar(p.area)
	verificar("CHIQUITO" in j.hud.texto.text, "la primera caricia no muestra la chapita")
	verificar(p.area.get_meta("prompt") == "Acariciar a Chiquito", "el prompt no cambia al nombre")
	verificar(
		j.rotulo(p._cosas.cucha) == "Cucha de Chiquito" and j.rotulo(p._cosas.plato) == "Plato de Chiquito",
		"la cucha no toma el nombre"
	)
	verificar(
		"contento" in p.oidas and p._caricia > 0.0 and p._feliz > 0.0,
		"la caricia no suena ni se mueve: " + str(p.oidas)
	)
	# Otra caricia enseguida: sonido y cola, pero sin otro texto.
	j.hud.texto.text = ""
	await create_timer(3.0).timeout
	pararse(p.raiz.position + Vector3(1.0, 0, 0), p.raiz.position + Vector3.UP * .4)
	p._poner("sentado", .01)
	p.oidas.clear()
	# Sin ventana los tres segundos pasan en décimas de reloj y el audio corre en tiempo real: lo que
	# sonaba de la primera caricia todavía ocupa lugares y a veces dejaba afuera el golpe de la cola.
	for voz in p._voces:
		if is_instance_valid(voz):
			voz.stop()
	j.usar(p.area)
	verificar(j.hud.texto.text == "", "la segunda caricia seguida repite texto")
	verificar(
		"contento" in p.oidas and "cola" in p.oidas,
		"sentado, la caricia no mueve la cola contra el piso: " + str(p.oidas)
	)

	# 6. Voces de cada evento, con Nico al lado.
	p.modo("quieto")
	pararse(p.raiz.position + Vector3(1.2, 0, .4), p.raiz.position + Vector3.UP * .4)
	p.oidas.clear()
	p._callar()
	p._ultima_voz.clear()
	p.raiz.position = p.PLATO + (p.PLATO - p.CUCHA).normalized() * .55
	p._antes = p.raiz.position
	pararse(p.PLATO + Vector3(.6, 0, .9), p.PLATO)
	p._tomar_agua()
	verificar("agua" in p.oidas, "tomar agua no suena")
	p._callar()
	p._sacudirse()
	verificar("sacudida" in p.oidas, "sacudirse no suena")
	p._callar()
	p._poner("parado", .01)
	p._poner("echado", .4)
	verificar("suspiro" in p.oidas, "echarse no suspira")
	p._callar()
	# Olfatea al llegar a un rincón descubierto (bajo techo prefiere echarse).
	p.raiz.position = Vector3(3.6, 0, 8.0)
	pararse(Vector3(4.6, 0, 7.4), Vector3(3.6, .4, 8.0))
	for i in 30:
		p._ultima_voz.erase("olfateo")
		p._poner("parado", .01)
		p._actividad()
		if "olfateo" in p.oidas:
			break
	verificar("olfateo" in p.oidas, "olfatear no suena")
	p._cambiar("quieto")
	p._poner("dormido", .01)
	pararse(p.raiz.position + Vector3(1.0, 0, .6), p.raiz.position + Vector3.UP * .3)
	verificar(await hasta(func(): return "ronquido" in p.oidas, 8.0), "dormido no ronca")
	# Mojado y entrando bajo la marquesina: se sacude.
	p.modo("libre")
	p._ganas = 999.0
	p._poner("parado", .01)
	p.raiz.position = Vector3(-1.3, 0, -8.0)
	p._antes = p.raiz.position
	pararse(Vector3(-1.3, 0, -6.6), Vector3(-1.3, .5, -8.0))
	await cuadros(3)
	p._parar()
	p._cambiar("pasear")
	p._espera = 5.0
	p._mojado = 30.0
	p._techo_antes = false
	p._ultima_voz.erase("sacudida")
	verificar(
		await hasta(func(): return p._sacudir > 0.0 or p._mojado < 1.0, 2.0),
		(
			"mojado bajo techo no se sacude (estado %s, pose %s, w %.2f, v %.2f, camino %d, pend %s, mojado %.1f)"
			% [p.estado, p._pose, p._w, p._v, p._camino.size(), p._sacudir_pend, p._mojado]
		)
	)
	verificar("sacudida" in p.oidas, "la sacudida bajo techo no suena")
	# Espera por tipo y prioridad por distancia.
	p._ultima_voz.clear()
	p._callar()
	verificar(p._voz("lamida", j.nico.global_position) != null, "la lamida de cerca no suena")
	verificar(p._voz("lamida", j.nico.global_position) == null, "la lamida no respeta su espera")
	verificar(p._voz("olfateo", j.nico.global_position + Vector3(30, 0, 0)) == null, "el olfateo lejano suena igual")
	verificar(p._voz("alerta", j.nico.global_position + Vector3(30, 0, 0)) != null, "el ladrido lejano no suena")
	var ids_voz := {}
	for tipo in p.VOCES:
		for id in p.VOCES[tipo][0]:
			verificar(j.sonido.GAIN.has(id) and j.sonido.RADIOS.has(id), "sin GAIN o RADIOS: " + id)
			verificar(ResourceLoader.exists("res://sonidos/" + id + ".wav"), "falta el wav " + id)
			ids_voz[id] = true

	# 7. La cucha, la manta y el plato con el rayo de la vista: nunca «null».
	o.reponer(p.pelota)
	p.ir_a(Vector3(8, 0, 4))
	var cosas := {"manta": p.CUCHA + Vector3(.05, .03, -.03), "plato": p.PLATO + Vector3.UP * .05}
	var desde := {"manta": p.CUCHA + Vector3(-.9, 0, 1.1), "plato": p.PLATO + Vector3(.6, 0, .8)}
	for id in cosas:
		pararse(desde[id], cosas[id])
		await cuadros(2)
		j.blanco = j.nico.apuntar(null)
		j.pista()
		verificar(
			is_instance_valid(j.blanco) and j.blanco.get_meta("id", "") == id,
			(
				"mirando la %s el blanco es %s"
				% [id, str(j.blanco.get_meta("id", "—")) if is_instance_valid(j.blanco) else "nada"]
			)
		)
		verificar(
			j.hud.prompt.text.begins_with("[E]") and not "null" in j.hud.prompt.text,
			"prompt de la %s: «%s»" % [id, j.hud.prompt.text]
		)
		if is_instance_valid(j.blanco):
			j.usar(j.blanco)
	# Un cuerpo cualquiera sin meta en la capa de objetos: la ayuda queda vacía, no «null».
	var suelto := StaticBody3D.new()
	suelto.collision_layer = o.CAPA
	p.add_child(suelto)
	j.g.shape(suelto, Vector3(.4, .4, .4))
	suelto.global_position = j.nico.cam.global_position - j.nico.cam.global_basis.z * .7
	await cuadros(2)
	j.blanco = j.nico.apuntar(null)
	if j.blanco != suelto:
		print("  el rayo tocó ", j.blanco, " ", j.blanco.get_meta("id", "") if is_instance_valid(j.blanco) else "")
	j.pista()
	j.hud.foco(j.blanco)
	verificar(j.blanco == suelto, "el rayo no toca el cuerpo sin meta")
	verificar(j.hud.prompt.text == "", "un cuerpo sin prompt muestra «%s»" % j.hud.prompt.text)
	j.usar(suelto)
	suelto.queue_free()
	Engine.time_scale = 1.0
	print("PERRO | fallos ", fallos)
	await j.apagar_audio_de_prueba()
	quit(0 if fallos == 0 else 1)
