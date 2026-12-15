extends SceneTree
## El cierre temprano y la pausa no saltean ni repiten la pasada frente al vidrio.
var fallos := 0


func _initialize():
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr(detalle)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	var j = current_scene
	j.historia.ritmo = ""
	j.historia.jugar()
	j.historia.activo = true
	var c = j.circuito
	for abierta in [false, true]:
		j.edificio.puertas.servicio.abierta = abierta
		j.historia.cambio_etapa.emit("regresa")
		verificar(c.activo, "falta la figura")
		j.lectura = "monitor"
		j.poner_pausa(true)
		var inicio: float = c.tiempo
		for i in 6:
			await process_frame
		verificar(c.tiempo == inicio, "el video avanza en pausa")
		j.poner_pausa(false)
		var limite := 650
		var fotos := [0.7, 3.7, 5.2, 7.2, 10.0]
		while c.tiempo < 12.1 and limite > 0:
			await process_frame
			limite -= 1
			if c.salida and j.local._elapsed == 0.0:
				RenderingServer.force_draw(false)
			if j.pausa:
				j.poner_pausa(false)
			if abierta and c.salida and not fotos.is_empty() and c.tiempo >= fotos.front():
				var nombre := str(fotos.pop_front())
				print(nombre, " ", j.gente.posicion("mariana"), " cuadros ", c.cuadros.size())
				c.salida.get_image().save_png("/tmp/monitor_" + nombre + ".png")
				j.local._crt.get_texture().get_image().save_png("/tmp/vivo_" + nombre + ".png")
			if c.tiempo > 2.0 and not abierta:
				j.lectura = ""
			if not c.activo:
				break
		verificar(c.llego and c.salio, "recorrido incompleto")
		verificar(c.activo == abierta, "monitor cerrado o abierto")
		verificar(c.cuadros.size() < 23, "cola de imágenes crece sin límite")
		verificar(
			j.historia.marcas_ritmo.any(func(m): return m[3] == ("camara:abierta" if abierta else "camara:cerrada")),
			"falta eco"
		)
		j.lectura = ""
		await process_frame
		await process_frame
		verificar(not c.activo and c.cuadros.is_empty(), "quedaron cuadros")
	await j.apagar_audio_de_prueba()
	print("CIRCUITO | fallos ", fallos)
	quit(int(fallos > 0))
