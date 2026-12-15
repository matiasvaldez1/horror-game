extends SceneTree
var j
var pl
var af

func _initialize():
	call_deferred("correr")

func caso(nombre: String, desde: String, hacia: String, nico: Vector3):
	pl.estacionar(desde)
	j.nico.position = nico + Vector3.UP * .02
	j.nico.velocity = Vector3.ZERO
	for i in 3:
		await physics_frame
	var ini: Vector3 = j.nico.global_position
	pl.trasladar(hacia)
	var dmin := INF
	var pausas := 0
	var frames := 0
	var capas := 0
	while pl.moviendo and frames < 30 * 30:
		await physics_frame
		frames += 1
		if af._frenado:
			pausas += 1
		for p in pl.coche.get_children():
			if p is StaticBody3D and p.collision_layer != 0:
				capas += 1
		var c: Vector3 = pl.coche.global_position
		var l: Vector3 = pl.coche.global_basis.orthonormalized().inverse() * (j.nico.global_position - c)
		dmin = minf(dmin, Vector2(l.x, l.z).length())
	print("[", nombre, "] dist centro-centro min %.2f m  frames_frenado=%d  frames_con_colision=%d  nico_desplazado=%.2f m  frames=%d" % [dmin, pausas, capas, ini.distance_to(j.nico.global_position), frames])

func correr():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	pl = j.playa
	af = j.afueras
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await create_timer(1.0).timeout
	j.poner_pausa(false)
	process_frame.connect(func():
		if j.pausa:
			j.poner_pausa(false))
	await caso("ruta->dos playon (11.3,-11.4)", "ruta", "dos", Vector3(11.3, 0, -11.4))
	await caso("ruta->dos playon (8,-6.52)", "ruta", "dos", Vector3(8, 0, -6.52))
	await caso("ruta->dos en la ruta (30,-20.6)", "ruta", "dos", Vector3(30, 0, -20.6))
	await caso("descanso->ruta salida (-9.04,-14.75)", "descanso", "ruta", Vector3(-9.04, 0, -14.75))
	await caso("dos->descanso (.9,-14.6)", "dos", "descanso", Vector3(.9, 0, -14.6))
	await j.apagar_audio_de_prueba()
	quit(0)
