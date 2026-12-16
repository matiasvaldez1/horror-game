extends "res://pruebas/prueba_desvio.gd"


func probar():
	for id in ["familia", "matrimonio", ""]:
		await escena()
		empezar(false)
		d.datos.familia = id == "familia"
		d.datos.matrimonio = id == "matrimonio"
		d.datos.advertida = id == "matrimonio"
		d.ir("amanecer", "firmar", true)
		j.ui.instantaneo = false
		var p = j.plano_final
		p.variante = 1 if id else 2
		p.rodar("colectivo")
		p.set_process(false)
		p._process(2.)
		ver(p.retiro.victima == id, "el plano respeta la decisión")
		if id:
			var coche = p.retiro.remolque.get_node("Coche")
			ver(coche.get_node("Ruedas").visible == d.datos.advertida, "coincide con las noticias")
			var x: float = p.retiro.remolque.position.x
			p._process(1.)
			ver(p.retiro.remolque.position.x < x, "la grúa avanza por la huella")
		else:
			ver(p.retiro.sergio != null, "sin víctimas queda Sergio")
		p._process(7. - p.t)
		ver(p.retiro == null and p.micro != null, "corte al micro")
		if not id:
			ver(p.micro.coche == null, "el auto azul sólo vuelve si hubo testigo")
			ver(d.ruta._chapa.visible and d.ruta._chapa.rotation.z < -1., "un tornillo suelto")
		else:
			ver(not d.ruta._chapa.visible, "la policía retiró la chapa")
		p.saltar()
		p._process(1.5)
		ver(not p.activo and p.micro == null and j.nico.cam.current, "saltar devuelve la cámara")
		ver(d.ruta._chapa.visible and d.ruta._chapa.rotation.z > 0., "restaurar el aviso al saltar")
		if not id:
			d.datos.testigo = true
			p.rodar("colectivo")
			p.set_process(false)
			p._process(8.)
			ver(p.micro.coche != null, "el viajero que avisamos vuelve")
			p._process(10.)
		await j.apagar_audio_de_prueba()
	print("RETIRO | fallos ", fallos)
	quit(int(fallos > 0))
