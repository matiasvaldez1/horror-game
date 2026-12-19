extends SceneTree
## Desde adentro, apuntar con la cámara arriba y abajo de la misma ventanilla.
## Con algo en la mano, la bandeja y el vidrio lo reciben: queda apoyado en la bandeja.
const Copy = preload("res://copy.gd")
const Arnes = preload("res://pruebas/arnes.gd")
var j
var d
var fallos := 0


func _initialize():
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
	await d.empezar(false, true)
	d.seguir()
	Arnes.momento(j, "tarde")
	for i in 4:
		await physics_frame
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
	d.detener()
	await j.apagar_audio_de_prueba()
	print("Ventanilla · %d fallos" % fallos)
	quit(fallos)
