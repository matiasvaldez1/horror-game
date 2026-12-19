extends SceneTree
## Rayos desde adentro del shop: los que salen sin tocar nada por fuera de las puertas son huecos.
## Con `-- --fondo` busca en el fondo y el tajamar: desde una grilla de puntos de Fondo.ZONAS, rayos a la
## altura del tobillo, de la cintura y de los ojos en todas las direcciones. Es un hueco el que sale de lo
## caminable (las zonas y el playón) sin que nada lo frene, y el punto de la grilla que no tiene piso.
const Fondo = preload("res://fondo.gd")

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
	if "--fondo" in OS.get_cmdline_user_args():
		await fondo()
		return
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


## Adentro de lo que se camina por atrás: las zonas del fondo o el playón (se entra y se sale por la boca).
func _caminable(p: Vector3) -> bool:
	return Fondo.en_fondo(p) or j.afueras.PLAYON.grow(.3).has_point(Vector2(p.x, p.z))


func fondo():
	# Con la tranquerita cerrada, como amanece: la boca también tiene que frenar.
	j.fondo.tranquera(false)
	j.nico.position = Fondo.BIFURCACION
	j.cercania.barrer()
	for i in 4:
		await physics_frame
	var espacio: PhysicsDirectSpaceState3D = j.nico.get_world_3d().direct_space_state
	var cuenta := {}
	var sin_piso := 0
	var puntos := 0
	var rayos := 0
	for zona: Rect2 in Fondo.ZONAS:
		var x := zona.position.x + .8
		while x < zona.end.x:
			var z := zona.position.y + .8
			while z < zona.end.y:
				puntos += 1
				var piso := espacio.intersect_ray(
					PhysicsRayQueryParameters3D.create(Vector3(x, .3, z), Vector3(x, -3, z), 1)
				)
				if piso.is_empty():
					sin_piso += 1
					print("SIN PISO ", Vector2(x, z))
				for alto in [.2, .9, 1.7]:
					var o := Vector3(x, alto, z)
					# Un punto de la grilla que cayó adentro de una pared o de un tronco no es un lugar.
					var aca := PhysicsPointQueryParameters3D.new()
					aca.position = o
					aca.collision_mask = 1
					if not espacio.intersect_point(aca, 1).is_empty():
						continue
					for k in 48:
						var a := TAU * k / 48.0
						var d := Vector3(cos(a), 0, sin(a))
						rayos += 1
						var r := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + d * 60.0, 1))
						var hasta: float = o.distance_to(r.position) if r else 60.0
						# Dónde sale el rayo de lo caminable, de a medio metro.
						var paso := .5
						while paso < hasta and _caminable(o + d * paso):
							paso += .5
						if paso < hasta - .6:
							var cruce := o + d * paso
							var clave := "%s,%s" % [snappedf(cruce.x, 1.0), snappedf(cruce.z, 1.0)]
							cuenta[clave] = cuenta.get(clave, 0) + 1
				z += 3.0
			x += 3.0
	var lista := cuenta.keys()
	lista.sort_custom(func(a, b): return cuenta[a] > cuenta[b])
	for c in lista.slice(0, 40):
		print("HUECO ", c, "  ", cuenta[c])
	print("FONDO: %d puntos, %d rayos, %d sin piso" % [puntos, rayos, sin_piso])
	print("HUECOS ", lista.size())
	await j.apagar_audio_de_prueba()
	quit(0 if lista.is_empty() and sin_piso == 0 else 1)
