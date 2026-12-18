extends "res://pruebas/arnes.gd"


func _initialize():
	# Sigue atada a El Desvío: fija su campaña mientras conviven los dos directores y queda a la vista.
	print(
		"PENDIENTE corte3: las incidencias de cobro de las visitas de El Desvío; la rearma el martes sobre desvio_cobro"
	)
	set_meta(&"tn_campana", "desvio")
	super()


func probar():
	for fase in ["familia", "clio"]:
		await escena()
		j.gente.set_process(false)
		empezar(false)
		var paso: String = d.paso
		for id in ["ticket", "surtidor2", "caja"]:
			ver(d.accion(id), "acción de la campaña antes de cobrar")
			ver(d.paso == paso, "sin adelantar la venta al usar " + id)
			ver(j.lectura == ("" if id == "surtidor2" else "ronda"), "consulta previa al cobro " + id)
			if j.lectura != "":
				j.cerrar()
		d.datos.incidencia = fase
		d.ir(fase, "caja", true)
		usar("caja")
		ver(h.pendiente == ("d/vuelto" if fase == "familia" else "d/rollo"), "incidencia correcta")
		resp(1)
		ver(d.paso == "caja" and j.ui.opciones.size() == 1, "se puede corregir")
		await j.apagar_audio_de_prueba()
		await escena()
		j.gente.set_process(false)
		empezar(true)
		ver(d.datos.incidencia == fase and d.paso == "caja", "persiste al retomar")
		usar("caja")
		resp()
		ver(d.paso == "ticket" and j.local.ticket.collision_layer == 2, "ticket disponible")
		usar("ticket")
		usar("planilla_relevo")
		ver(d.paso == "indicar", "la planilla registra la venta")
		d.ir("clio", "caja", true)
		usar("caja")
		ver(d.paso == "ticket" and j.ui.modo == "", "una sola incidencia por turno")
		await j.apagar_audio_de_prueba()
	print("COBRO | fallos ", fallos)
	quit(int(fallos > 0))
