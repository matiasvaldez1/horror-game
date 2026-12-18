extends SceneTree
## Desde adentro, apuntar con la cámara arriba y abajo de la misma ventanilla.
## Comprobar E con la mano ocupada y vacía, antes de una venta y en el asedio.
const Copy = preload("res://copy.gd")
var j
var d
var fallos := 0


func _initialize():
	# Sigue atada a El Desvío: fija su campaña mientras conviven los dos directores y queda a la vista.
	print(
		"PENDIENTE corte3: las charlas de las visitas de El Desvío por la bandeja; la adapta el paquete de la estación"
	)
	set_meta(&"tn_campana", "desvio")
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://ventanilla_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("probar")


func ver(bien: bool, motivo: String):
	if not bien:
		fallos += 1
		printerr("FALLÓ ", motivo, " / ", d.fase, " / ", d.paso, " / ", j.ui.modo)


func apuntar(id: String):
	var n = j.nico
	n.position = Vector3(j.edificio.VENTANILLA_X, 0., -2.64)
	n.velocity = Vector3.ZERO
	var punto: Vector3 = j.mostrador.BANDEJA if id == "bandeja" else Vector3(j.edificio.VENTANILLA_X, 1.57, -4.)
	n.rotation.y = 0.
	n.cam.rotation.x = atan2(punto.y - n.cam.global_position.y, n.position.z - punto.z)
	j.blanco = n.apuntar(j.objetos.mano)
	var visto: String = j.blanco.get_meta("id", "") if j.blanco else ""
	ver(visto == id, "al apuntar a " + id + " vi " + visto)
	j.pista()


func usar():
	var e := InputEventKey.new()
	e.keycode = KEY_E
	e.pressed = true
	j._input(e)


func probar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	j = current_scene
	while j.carga:
		await process_frame
	j.prueba = true
	j.ui.instantaneo = true
	d = j.desvio
	d.empezar(false, true)
	d.seguir()
	d.ir("turno", "limpiar", true)
	for i in 4:
		await physics_frame
	ver(d.texto("ventana") != Copy.t("ventanilla.pendiente"), "sin cliente no hay pedido")
	var lata = j.tareas._objeto("lata_vacia")
	for id in ["bandeja", "ventana"]:
		j.objetos.agarrar(lata)
		apuntar(id)
		ver(j.mostrador.accion(lata, j.blanco) == Copy.t("mostrador.accion.dejar_bandeja"), "recibe objeto")
		usar()
		for i in 24:
			await physics_frame
		ver(not j.objetos.mano and lata in j.mostrador.en_bandeja(), "la lata queda apoyada")
		lata.global_position = Vector3(-3., .2, -2.)
		await physics_frame
	d.ir("matrimonio", "cliente", false)
	ver(d.texto("bandeja") == Copy.t("ventanilla.llegando"), "avisa la llegada antes de atender")
	apuntar("bandeja")
	usar()
	ver(j.ui.modo == "" and d.paso == "cliente", "no salta la caminata")
	d.ir("matrimonio", "cliente", true)
	ver(
		d.texto("bandeja") == d.texto("ventana") and d.texto("ventana") == Copy.t("accion.atender_persona"),
		"Oscar espera"
	)
	apuntar("bandeja")
	usar()
	ver(j.ui.modo == "dialogo" and j.historia.pendiente == "d/oscar", "Oscar responde por la bandeja")
	j.ui.aceptada.emit(0)
	ver(d.paso == "radio" and d.texto("ventana") == Copy.t("ventanilla.pendiente"), "falta el parte radial")
	d.objetivo("dar_parte")
	ver(d.texto("bandeja") == Copy.t("ventanilla.parte"), "pasarle el parte")
	apuntar("ventana")
	usar()
	ver(j.historia.pendiente == "d/ruta_oscar", "Oscar responde por el vidrio")
	j.ui.aceptada.emit(0)
	d.ir("ruben", "volver_ruben", true)
	ver(d.texto("bandeja") == Copy.t("ventanilla.ruben"), "volver con Rubén")
	d.ir("clio", "cliente", true)
	apuntar("bandeja")
	usar()
	ver(j.ui.modo == "" and d.paso == "cliente", "Mariana se atiende en la playa")
	d.ir("amanecer", "reencuentro", true)
	ver(d.texto("bandeja") == Copy.t("parte_manana.accion_hablar"), "Sergio también por la bandeja")
	d.ir("decision", "entrega_copia", true)
	j.objetos.agarrar(lata)
	for id in ["ventana", "bandeja"]:
		apuntar(id)
		ver(j.mostrador.accion(lata, j.blanco) == Copy.t("decision.accion_entregar_original"), "priorizar el original")
	usar()
	ver(j.objetos.mano == lata and j.historia.pendiente == "d/original", "sin soltar lo que Nico llevaba")
	await j.apagar_audio_de_prueba()
	print("Ventanilla · %d fallos" % fallos)
	quit(fallos)
