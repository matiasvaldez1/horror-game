extends "res://medicion/capturas_estacion.gd"
## La camioneta, la rural y el camión junto al surtidor 2 con el pico puesto, el camión en la vuelta y el
## pilar de luz. Con ventana:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy
##     --fixed-fps 30 --script res://medicion/capturas_transito.gd -- --sin-presentar --salida <carpeta>
## Guarda <salida>/con/transito_*.png.
const PILAR := preload("res://generador.gd").PILAR


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	j = current_scene
	while j.carga:
		await process_frame
	process_frame.connect(_sostener)
	await hora("tarde")
	var e = j.desvio.elenco
	for modelo in ["feria", "rural", "camion"]:
		e.visitar({"quien": "cliente", "auto": modelo}, true)
		j.playa.carga(.5, true)
		await tomar(modelo, Vector3(3.1, 1.6, -6.4), Vector3(5.4, .7, -9.2))
		await tomar(modelo + "_lejos", Vector3(-.5, 2.6, -5.2), Vector3(5.6, .6, -9.2))
		j.gente.ocultar("cliente")
		await tomar(modelo + "_boca", Vector3(4.0, 1.5, -7.6), Vector3(5.2, .65, -8.6))
	j.playa.carga(0)
	# La vuelta entre la vereda y la isla, donde el camión pasa más cerca.
	e.visitar({"quien": "cliente", "auto": "camion"})
	e.set_process(false)
	var cerca := 0.0
	var falta := INF
	for i in int(e._largo / .1):
		var p: Vector3 = e._curva.sample_baked(i * .1)
		if p.distance_to(Vector3(6.8, 0, -7.6)) < falta:
			falta = p.distance_to(Vector3(6.8, 0, -7.6))
			cerca = i * .1
	e.auto_actual.transform = e._curva.sample_baked_with_rotation(cerca, true)
	await tomar("camion_vuelta", Vector3(-.5, 2.6, -5.2), Vector3(5.6, .6, -8.6))
	e._limpiar()
	await tomar("pilar", PILAR + Vector3(-3.2, 1.6, 4.2), PILAR + Vector3(0, 1.1, 0))
	await tomar("entrada", Vector3(6, 3.0, -7), Vector3(12.5, .4, -18))
	quit()


func tomar(nombre: String, desde: Vector3, hacia: Vector3):
	camara(desde, hacia)
	await cuadros(20)
	guardar(salida.path_join("con/transito_%s.png" % nombre))
