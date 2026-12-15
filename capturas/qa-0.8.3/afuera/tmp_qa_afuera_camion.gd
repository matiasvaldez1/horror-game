extends SceneTree
var j
var af

func _initialize():
	call_deferred("correr")

func cuadros(n):
	for i in n:
		await physics_frame

func pasada(nombre: String, nico: Vector3, entra_a: float, x0 := -60.0):
	var tr: AudioStreamPlayer3D = j.sonido._truck
	tr.stop()
	await cuadros(2)
	j.nico.position = Vector3(nico.x, 0.02, -12)
	af._bocinazo = false
	af._avisos.clear()
	j.hud.aviso("", .01)
	tr.global_position.x = x0
	tr.play()
	var adentro := false
	var peor := INF
	var peor_info := ""
	for i in 30 * 8:
		await physics_frame
		var x: float = tr.global_position.x
		if not adentro and nico.x - x <= entra_a:
			adentro = true
			j.nico.position = nico + Vector3.UP * .02
			j.nico.velocity = Vector3.ZERO
		if not adentro:
			continue
		var c: Vector3 = af._camion.position
		var n: Vector3 = j.nico.position
		# Caja del camión: x de c-7.7 a c+5.6, z ±1.25 (con el giro chico, se ignora)
		var dx := maxf(maxf((c.x - 7.7) - n.x, n.x - (c.x + 5.6)), 0.0)
		var dz := maxf(absf(n.z - c.z) - 1.25, 0.0)
		var d := Vector2(dx, dz).length() - .256
		if af._camion.visible and d < peor:
			peor = d
			peor_info = "camion=(%.1f, z %.2f) nico=(%.1f, %.2f)" % [c.x, c.z, n.x, n.z]
		if x > nico.x + 20:
			break
	print("[", nombre, "] menor separacion cuerpo-camion: %.2f m  %s  bocina=%s  aviso='%s'" % [peor, peor_info, af._bocinazo, j.hud.texto.text])

func correr():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	af = j.afueras
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await create_timer(1.0).timeout
	j.poner_pausa(false)
	process_frame.connect(func():
		if j.pausa:
			j.poner_pausa(false))
	await pasada("banquina opuesta sola z=-27.5", Vector3(20, 0, -27.5), 999.0)
	await pasada("parado de antes en su carril", Vector3(20, 0, -21.2), 999.0)
	await pasada("se cruza a 25 m", Vector3(20, 0, -21.2), 25.0)
	await pasada("se cruza a 12 m", Vector3(20, 0, -21.2), 12.0)
	await pasada("se cruza a 6 m", Vector3(20, 0, -21.2), 6.0)
	await pasada("parado en el medio z=-23.5", Vector3(20, 0, -23.5), 999.0)
	await pasada("parado en el otro carril z=-25", Vector3(20, 0, -25), 999.0)
	await pasada("banquina z=-27.5", Vector3(20, 0, -27.5), 999.0)
	await j.apagar_audio_de_prueba()
	quit(0)
