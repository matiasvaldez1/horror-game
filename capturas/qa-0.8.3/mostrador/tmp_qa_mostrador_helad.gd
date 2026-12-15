extends "res://tmp_qa_mostrador_lib.gd"

func caso():
	await con_camionero()
	await pedir()
	# H1: cola de la heladera1 devuelta mirando la heladera0
	var i := await sacar("heladera1", "cola_coca")
	var b: RigidBody3D = o.mano
	# cerrar heladera1 a mano
	m.alternar(1)
	await cuadros(30)
	var p0: Vector3 = Vector3(m.HELADERAS[0].x, 1.2, -2.84)
	var t := await mirar(Vector3(p0.x, 0, -2.15), p0)
	qlog("H1 mirando heladera0 cerrada con cola de h1: [" + t + "]")
	tecla(KEY_E)
	await cuadros(30)
	t = await mirar(Vector3(p0.x, 0, -2.15), p0)
	qlog("H1 heladera0 abierta con cola de h1: [" + t + "] abierta0=" + str(m.abierta(0)) + " abierta1=" + str(m.abierta(1)))
	tecla(KEY_E)
	await cuadros(5)
	qlog("H1 mano=" + str(o.mano) + " lugar " + str(i) + " zona=" + j.local.lugares[i].zona + " lleno=" + str(j.local.lugares[i].lleno) + " heladera1 abierta=" + str(m.abierta(1)))
	# H1b: derbi devuelto a la heladera?
	await sacar("cigarrera", "derbi")
	t = await mirar(Vector3(p0.x, 0, -2.15), p0)
	qlog("H1b derbi mirando heladera0 abierta: [" + t + "]")
	# lata de canasto a la heladera
	o.soltar(false)
	# H2: auto cierre: abrir heladera0 y alejarse
	qlog("H2 abierta0=" + str(m.abierta(0)))
	j.nico.position = Vector3(-.16, .02, 3.72)
	var tt := 0.0
	while m.abierta(0) and tt < 30.0:
		await physics_frame
		tt += 1.0/30.0 * Engine.time_scale
	qlog("H2 se cerró sola tras ~" + str(snappedf(tt, .1)) + "s reales*escala abierta0=" + str(m.abierta(0)))
	# H3: cola en la mano lejos con la heladera abierta, se cierra; volver y devolver
	i = await sacar("heladera1", "cola_coca")
	j.nico.position = Vector3(-.16, .02, 3.72)
	tt = 0.0
	while m.abierta(1) and tt < 30.0:
		await physics_frame
		tt += 1.0/30.0 * Engine.time_scale
	qlog("H3 cerrada=" + str(not m.abierta(1)) + " mano=" + str(o.mano.get_meta("nombre") if o.mano else "null"))
	var pl: Vector3 = j.local.lugares[i].pos
	t = await mirar(desde_lugar(i), pl)
	qlog("H3 volver con cola, heladera cerrada: [" + t + "]")
	# H4: el cambio en el cajón abierto y cerrarlo
	o.soltar(false)
	await con_camionero()
	await pedir()
	await sacar("cigarrera", "derbi")
	await a_la_bandeja()
	await sacar("heladera1", "cola_coca")
	await a_la_bandeja()
	await correr(2.0)
	await mirar(CAJA_DESDE, j.local.visor.global_position + Vector3(0, -.11, .1))
	tecla(KEY_E)
	await cuadros(60)
	await mirar(CAJA_DESDE, m.cajon_area.global_position)
	tecla(KEY_E)
	qlog("H4 mano=" + str(o.mano.get_meta("nombre") if o.mano else "null"))
	var c: RigidBody3D = o.mano
	o.soltar(false)
	c.global_position = m.cajon.to_global(Vector3(0, .05, -.2))
	await cuadros(30)
	qlog("H4 cambio soltado en cajón pos=" + str(c.global_position) + " cajon=" + str(m.cajon.global_position))
	await mirar(CAJA_DESDE, m.cajon_area.global_position)
	qlog("H4 blanco=" + str(j.blanco) + " prompt=" + m.accion(o.mano, j.blanco))
	tecla(KEY_E)
	await cuadros(60)
	qlog("H4 tras E: abierto=" + str(m.cajon_abierto) + " mano=" + str(o.mano) + " cambio pos=" + str(c.global_position) + " vis=" + str(c.visible))
	if m.cajon_abierto:
		m.cerrar_cajon()
		await cuadros(60)
		qlog("H4 cerrado a la fuerza; cambio pos=" + str(c.global_position))
	await cuadros(90)
	qlog("H4 cambio final pos=" + str(c.global_position) + " vel=" + str(c.linear_velocity))
	t = await mirar(CAJA_DESDE, c.global_position)
	qlog("H4 mirando el cambio: blanco=" + str(j.blanco) + " es_cambio=" + str(j.blanco == c))
