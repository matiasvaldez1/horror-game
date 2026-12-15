extends SceneTree
var j

func _initialize():
	call_deferred("correr")

func correr():
	j = load("res://turno.tscn").instantiate()
	root.add_child(j)
	for i in 20:
		await physics_frame
	var af = j.afueras
	var tr: AudioStreamPlayer3D = j.sonido._truck
	for z in [-27.0, -28.0, -28.3, -28.6, -19.0, -17.4]:
		tr.stop()
		for i in 3:
			await physics_frame
		af._bocinazo = false
		af._avisos.clear()
		j.ui.modo = ""
		j.nico.global_position = Vector3(30, 0.02, z)
		j.nico.velocity = Vector3.ZERO
		tr.global_position.x = 0.0
		tr.play()
		var minz := 0.0
		var avisos := ""
		for i in 30 * 3:
			await physics_frame
			j.nico.global_position = Vector3(30, 0.02, z)
			minz = af._camion_z
		print("nico z=%.1f bocina=%s camion_z=%.2f texto_hud=%s" % [z, af._bocinazo, minz, str(j.hud.get("_aviso_texto") if j.hud.get("_aviso_texto") != null else "")])
	tr.stop()
	quit()
