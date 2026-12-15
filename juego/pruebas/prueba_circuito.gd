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
	var grafica := DisplayServer.get_name() != "headless"
	for abierta in [false, true]:
		j.edificio.puertas.servicio.abierta = abierta
		j.historia.cambio_etapa.emit("regresa")
		var vivo: Array[Dictionary] = []
		var emitidos := {}
		var demoras: Array[float] = []
		if grafica:
			verificar(c.salida != null and j.local._senal.get_shader_parameter("cam") == c.salida, "sin señal diferida")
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
				# Comparar los píxeles del material del monitor con el viewport, sin consultar la cola interna.
				var directo: Image = j.local._crt.get_texture().get_image()
				vivo.append({"t": c.tiempo, "firma": hash(directo.get_data())})
				if c.tiempo >= 3.5:
					var imagen: Image = j.local._senal.get_shader_parameter("cam").get_image()
					var firma := hash(imagen.get_data())
					emitidos[firma] = true
					var demora := -1.0
					for muestra in vivo:
						var edad: float = c.tiempo - muestra.t
						if muestra.firma == firma and absf(edad - 3.0) < absf(demora - 3.0):
							demora = edad
					demoras.append(demora)
					verificar(demora >= 2.99 and demora <= 3.4, "demora de señal fuera de rango %s" % demora)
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
		if grafica:
			print(
				"Señal ",
				demoras.size(),
				" muestras, ",
				emitidos.size(),
				" distintas, ",
				demoras.min(),
				" a ",
				demoras.max(),
				" s"
			)
			verificar(demoras.size() >= 20 and emitidos.size() >= 4, "señal congelada o sin muestras")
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
		if grafica:
			verificar(j.local._senal.get_shader_parameter("cam") == j.local._crt.get_texture(), "no vuelve al vivo")
		verificar(not c.activo and c.cuadros.is_empty(), "quedaron cuadros")
	await j.apagar_audio_de_prueba()
	print("CIRCUITO | fallos ", fallos)
	quit(int(fallos > 0))
