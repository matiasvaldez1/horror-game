extends SceneTree
## Rayos desde adentro del shop: los que salen sin tocar nada por fuera de las puertas son huecos.

var j


func _initialize():
	set_meta(&"tn_archivo_ajustes", "user://huecos_%d.cfg" % OS.get_process_id())
	call_deferred("ejecutar")


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await process_frame
	j = current_scene
	await create_timer(1.0).timeout
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	while j.carga:
		await process_frame
	await create_timer(1.0).timeout
	for i in 5:
		await physics_frame
	var espacio: PhysicsDirectSpaceState3D = j.nico.get_world_3d().direct_space_state
	var cuenta := {}
	for px in range(-45, 46, 9):
		for pz in range(-35, 46, 8):
			for py in [.2, .9, 1.7, 2.6, 3.2]:
				var o := Vector3(px / 10.0, py, pz / 10.0)
				for k in 96:
					for el in [-.6, -.2, 0., .2, .6]:
						var a := TAU * k / 96.0
						var d := Vector3(cos(a) * cos(el), sin(el), sin(a) * cos(el)).normalized()
						var q := PhysicsRayQueryParameters3D.create(o, o + d * 14.0, 1)
						var r := espacio.intersect_ray(q)
						var p: Vector3 = r.position if r else o + d * 14.0
						if absf(p.x) < 5.15 and p.z > -4.15 and p.z < 5.15 and p.y > -.2 and p.y < 3.5:
							continue
						# Dónde cruza la envolvente.
						var t := 99.0
						var cruce := Vector3.ZERO
						for eje in [[0, 5.0], [0, -5.0], [2, 5.0], [2, -4.0], [1, 0.0], [1, 3.3]]:
							var dv: float = d[eje[0]]
							if absf(dv) < 1e-5:
								continue
							var tt: float = (eje[1] - o[eje[0]]) / dv
							if tt > 0 and tt < t:
								t = tt
						cruce = o + d * t
						# Puertas conocidas: frente, depósito y vidrios del frente no son huecos.
						if cruce.z < -3.9 and cruce.x > -.8 and cruce.x < .8 and cruce.y < 2.4:
							continue
						if cruce.x > 4.9 and cruce.z > 1.75 and cruce.z < 3.45 and cruce.y < 2.4:
							continue
						var clave := (
							"%s,%s,%s" % [snappedf(cruce.x, .25), snappedf(cruce.y, .25), snappedf(cruce.z, .25)]
						)
						cuenta[clave] = cuenta.get(clave, 0) + 1
	var lista := cuenta.keys()
	lista.sort_custom(func(a, b): return cuenta[a] > cuenta[b])
	for c in lista.slice(0, 60):
		print("HUECO ", c, "  ", cuenta[c])
	print("HUECOS ", lista.size())
	await j.apagar_audio_de_prueba()
	quit(0)
