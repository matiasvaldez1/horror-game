extends SceneTree
var j
var af
var pl

func _initialize():
	call_deferred("correr")

func caso(nombre: String, desde: String, hacia: String, nico: Vector3):
	pl.estacionar(desde)
	j.nico.position = nico + Vector3.UP * .02
	j.nico.velocity = Vector3.ZERO
	for i in 3:
		await physics_frame
	pl.trasladar(hacia)
	var peor := INF
	var info := ""
	var frenó := false
	var t := 0
	while pl.moviendo and t < 60 * 25:
		await physics_frame
		t += 1
		frenó = frenó or af._frenado
		var c: Vector3 = pl.coche.global_position
		var l: Vector3 = pl.coche.global_basis.orthonormalized().inverse() * (j.nico.global_position - c)
		# Caja aproximada del Renault 12: medio ancho .82, medio largo 2.2
		var dx := maxf(absf(l.x) - .82, 0.0)
		var dz := maxf(absf(l.z) - 2.2, 0.0)
		var d := Vector2(dx, dz).length() - .256
		if d < peor:
			peor = d
			info = "coche=%s nico=%s" % [str(c), str(j.nico.global_position)]
	print("[", nombre, "] separacion minima %.2f m (negativo = lo atraviesa) frenó=%s %s" % [peor, frenó, info])

func correr():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	af = j.afueras
	pl = j.playa
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await create_timer(1.0).timeout
	j.poner_pausa(false)
	process_frame.connect(func():
		if j.pausa:
			j.poner_pausa(false))
	await caso("ruta->dos, Nico en el playon (11.3,-11.4)", "ruta", "dos", Vector3(11.3, 0, -11.4))
	await caso("ruta->dos, Nico en la entrada (16,-17.5)", "ruta", "dos", Vector3(16, 0, -17.5))
	await caso("ruta->dos, Nico en la ruta (30,-20.6)", "ruta", "dos", Vector3(30, 0, -20.6))
	await caso("descanso->ruta, Nico atras del auto (-12,-9)", "descanso", "ruta", Vector3(-13.5, 0, -8.6))
	await caso("descanso->ruta, Nico en la salida (-9.04,-14.75)", "descanso", "ruta", Vector3(-9.04, 0, -14.75))
	await caso("descanso->ruta, Nico en la ruta (-25,-21)", "descanso", "ruta", Vector3(-25, 0, -21))
	await j.apagar_audio_de_prueba()
	quit(0)
