extends SceneTree
## La línea existe de día y el cable colgante se encuentra de noche con la misma E.
var fallos := 0


func _initialize():
	# Prueba de El Desvío: fija su campaña mientras conviven los dos directores.
	set_meta(&"tn_campana", "desvio")
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://auxilio_%d_%s.tmp" % [OS.get_process_id(), clave])
	call_deferred("ejecutar")


func revisar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	var j = current_scene
	j.prueba = true
	j.historia.jugar()
	j.poner_pausa(false)
	var a = preload("res://desvio_auxilio.gd").new()
	j.mundo.add_child(a)
	a.montar(j)
	a.fase("pueblo")
	await physics_frame
	j.nico.position = Vector3(112.7, 0, 34.1)
	var dir: Vector3 = a.zona.global_position - j.nico.cam.global_position
	j.nico.rotation.y = atan2(-dir.x, -dir.z)
	j.nico.cam.rotation = Vector3(atan2(dir.y, Vector2(dir.x, dir.z).length()), 0, 0)
	revisar(j.nico.apuntar() == a.zona, "la cabina se alcanza desde el camino")
	revisar(not a.descolgado and a.tubo.position == a.SOPORTE, "tubo en la horquilla de día")
	revisar(a.accion("desvio_auxilio"), "probar la línea")
	a.fase("regreso")
	await create_timer(.56).timeout
	revisar(a.grabacion.playing and a.tubo.position.is_equal_approx(a.ESCUCHA), "se oye el tono")
	revisar(a.accion("desvio_auxilio"), "no se reinicia el audio")
	await create_timer(.74).timeout
	revisar("marque cero" in j.hud.texto.text, "subtítulo de la locución")
	await create_timer(4.4).timeout
	revisar(not a.grabacion.playing and a.tubo.position.is_equal_approx(a.SOPORTE), "devuelve el auricular")
	a.accion("desvio_auxilio")
	await create_timer(.5).timeout
	a.fase("llamada")
	revisar(not a.grabacion.playing and a.descolgado, "la llamada interrumpe la prueba")
	a.fase("buscar")
	await create_timer(.3).timeout
	revisar(a.tubo.position.y < 1 and a.tubo.rotation.z > 2.8, "colgado del cable")
	for c in a._cable:
		revisar(c.transform.is_finite() and c.scale.z > 0, "cable continuo")
	revisar(a.accion("desvio_auxilio"), "probar la línea antes de revisar el auto")
	await create_timer(5.7).timeout
	revisar(a.descolgado and a.tubo.position.y < 1 and not a.grabacion.playing, "la pista sigue colgando")
	a.accion("desvio_auxilio")
	await create_timer(.5).timeout
	a.descolgar(true)
	revisar(not a.grabacion.playing, "pedir ayuda interrumpe la locución")
	await create_timer(.53).timeout
	revisar(a.tubo.position.is_equal_approx(a.ESCUCHA), "Nico levanta el tubo del cable")
	a.descolgar(false)
	await create_timer(.53).timeout
	revisar(a.tubo.position.is_equal_approx(a.SOPORTE), "Nico cuelga")
	a.fase("")
	revisar(a.zona.collision_layer == 0 and not a.accion("desvio_auxilio"), "cabina fuera de escena")
	print("AUXILIO | fallos ", fallos)
	await j.apagar_audio_de_prueba()
	quit(int(fallos > 0))
