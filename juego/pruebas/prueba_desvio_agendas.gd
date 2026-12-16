extends "res://pruebas/prueba_desvio.gd"


func callejear(s: float):
	for i in ceili(s / DT):
		j.gente._process(DT)
		d.vida._vecindario(DT)
		d.vida.picadito._process(DT)
		d.vida.calle._process(DT)


func probar():
	await escena()
	empezar(false)
	var c = d.vida.calle
	var plaza = d.vida.picadito
	j.nico.position = Vector3(59., 0., 71.)
	callejear(.3)
	plaza.mirar_ruta()
	callejear(2.)
	ver(plaza.atencion > 0. and not plaza.tiro, "el pibe escucha la ruta")
	callejear(3.3)
	ver(plaza.atencion == 0. and plaza.tiro, "vuelve al picadito")
	for id in ["vec_pibe", "vec_ciclista", "vec_banco", "vec_peaton"]:
		usar(id)
		var primera: String = j.ui.opciones[0]
		var segunda: String = j.ui.opciones[1]
		resp(1)
		resp()
		usar(id)
		ver(j.ui.opciones[0] == primera and j.ui.opciones[1] != segunda, "memoria por tema " + id)
		resp()
		resp()
		ver(d.leer().datos.get("temas_" + id, 0) == 3, "persistencia " + id)
	j.nico.position = Vector3(51., 0., 64.)
	c.recorrido = 2. * (c.CICLO + PI * c.RADIO) - .01
	callejear(15.)
	ver(c._parada > 0. and c.ciclista.raiz.position.distance_to(c.KIOSCO) < .16, "compra con la bici apoyada")
	ver(c.bici.position.distance_to(c.KIOSCO) > .6, "bici separada del ciclista")
	callejear(14.)
	ver(c._parada == 0. and c.velocidad > 2., "vuelve a pedalear")
	ver(c._circuito(c.CICLO + PI * c.RADIO + 18.).x < 50.2, "esquiva al remís")
	callejear(44.)
	ver(c.compra.visible, "la vecina vuelve con la compra")
	j.nico.position = Vector3(40.6, 0., 91.4)
	callejear(11.)
	ver(j.gente._actores.vec_lito.raiz.position.distance_to(c.RADIO_LITO) < .12, "Lito fue a la ventana")
	j.nico.position = Vector3(60., 0., 71.)
	d.ir("regreso", "libro")
	callejear(28.)
	ver(plaza.vuelta and plaza.chico.raiz.position.distance_to(plaza.DESTINO) < .2, "vuelve con la pelota")
	ver(c.banco.raiz.position.distance_to(plaza.DESTINO) < 1., "lo acompaña el abuelo")
	ver(plaza.pelota.position.y > .4, "pelota en la mano")
	d.vida.fase("vial")
	ver(not plaza.visible and not c.banco.raiz.visible, "salen juntos antes de la tormenta")
	await j.apagar_audio_de_prueba()
	print("AGENDAS | fallos ", fallos)
	quit(int(fallos > 0))
