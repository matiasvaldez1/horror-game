extends SceneTree
const DesvioDev = preload("res://medicion/desvio_dev.gd")
var j


func _initialize():
	call_deferred("correr")


func correr():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	j = current_scene
	while j.carga:
		await process_frame
	j.prueba = true
	j.ui.instantaneo = true
	j.poner_pausa(false)
	var d = j.desvio
	d.empezar(false, true)
	d.seguir()
	DesvioDev.iniciar(j, 13, true, false)
	DesvioDev.mover(j, "Playa")
	j.nico.position = Vector3(-.5, 0, -1.5)
	var hacia: Vector3 = Vector3(5.6, 1, -9) - j.nico.cam.global_position
	j.nico.rotation.y = atan2(-hacia.x, -hacia.z)
	for i in 900:
		await process_frame
		if d.vigilia.estado == "espera":
			break
	for i in 30:
		await process_frame
	j.get_viewport().get_texture().get_image().save_png("/tmp/claude-501/vig_auto.png")
	d.objetivo("monitor_noche", false)
	j.nico.position = Vector3(-1.2, 0, 2.4)
	j.nico.rotation.y = PI
	for i in 20:
		await process_frame
	d.accion("monitor")
	for i in 40:
		await process_frame
	j.get_viewport().get_texture().get_image().save_png("/tmp/claude-501/vig_monitor.png")
	quit(0)
