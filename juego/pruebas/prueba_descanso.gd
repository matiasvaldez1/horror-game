extends SceneTree
## La silla se alcanza apuntando, se puede fumar y tomar mate, y la salida deja el pasillo libre.
## Con ventana, -- --fotos-descanso deja capturas en /tmp.
var j
var fallos := 0


func _initialize():
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://descanso_%d_%s.tmp" % [OS.get_process_id(), clave])
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle)


func tecla(k: Key):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j._input(e)


func clic(b: MouseButton):
	for presionado in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = b
		e.pressed = presionado
		j._input(e)


func mirar(desde: Vector3, hacia: Vector3):
	j.nico.position = desde
	j.nico.velocity = Vector3.ZERO
	var dir: Vector3 = hacia - (desde + Vector3.UP * j.nico.altura)
	j.nico.rotation.y = atan2(-dir.x, -dir.z)
	j.nico.cam.rotation = Vector3(atan2(dir.y, Vector2(dir.x, dir.z).length()), 0, 0)
	for k in 4:
		await physics_frame
	j.blanco = j.nico.apuntar(j.objetos.mano)
	j.pista()


func foto(nombre: String):
	if DisplayServer.get_name() == "headless" or not "--fotos-descanso" in OS.get_cmdline_user_args():
		return
	RenderingServer.force_draw(false)
	RenderingServer.force_draw(false)
	root.get_texture().get_image().save_png("/tmp/descanso_" + nombre + ".png")


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	j = current_scene
	j.historia.jugar()
	j.prueba = true
	j.poner_pausa(false)
	var d = j.descanso
	var m = j.mate
	var o = j.objetos
	await create_timer(1.0).timeout
	for id in d.ASIENTOS:
		var inicio := Vector3(-1.74, .01, 3.36) if id == "silla_caja" else Vector3(-3.33, 0, -5.7)
		await mirar(inicio, d.ASIENTOS[id] + Vector3.UP * .5)
		verificar(j.blanco == d._zona[id], id + " no se alcanza: " + str(j.blanco))
		foto(id)
		clic(MOUSE_BUTTON_LEFT)
		await create_timer(.84).timeout
		verificar(d.silla == id and j.nico.sentado, id + " sentarse")
		verificar(absf(j.nico.cam.position.y - d.ALTURA) < .01, id + " altura")
		tecla(KEY_R)
		await create_timer(.78).timeout
		j.blanco = j.nico.apuntar()
		j.pista()
		await process_frame
		foto(id + "_pucho")
		verificar(d.pitadas == 1 and d._pucho.visible, id + " primera pitada")
		tecla(KEY_R)
		verificar(d.pitadas == 1, id + " no se superponen pitadas")
		j.poner_pausa(true)
		var antes: float = d._ciclo
		await create_timer(.2).timeout
		verificar(d._ciclo == antes, id + " el cigarrillo en pausa")
		j.poner_pausa(false)
		await create_timer(1.1).timeout
		foto(id + "_humo")
		if id == "silla_caja":
			tecla(KEY_Q)
		else:
			d._ciclo = 0
			d.pitadas = d.PITADAS - 1
			tecla(KEY_R)
			verificar(d.pitadas == d.PITADAS, "última pitada")
			await create_timer(2.8).timeout
		verificar(d.pitadas == 0 and not d._pucho.visible, id + " apagar")
		tecla(KEY_SPACE)
		await create_timer(.9).timeout
		verificar(not j.nico.sentado and inicio.distance_to(j.nico.position) < .02, id + " levantarse")
		m.reiniciar()
		m.termo_agua = .8
		m._cebar("termo")
		await mirar(Vector3(.37, .02, 3.25), m.mate.global_position)
		clic(MOUSE_BUTTON_LEFT)
		await create_timer(.3).timeout
		verificar(o.mano == m.mate, id + " agarrar y soltar el botón")
		j.blanco = null
		clic(MOUSE_BUTTON_LEFT)
		verificar(o.mano == m.mate, id + " un clic en el aire no revolea")
		clic(MOUSE_BUTTON_RIGHT)
		await create_timer(.3).timeout
		verificar(o.mirando and o._acercamiento > .99, id + " acercar")
		clic(MOUSE_BUTTON_RIGHT)
		verificar(not o.mirando, id + " alejar")
		await mirar(inicio, d.ASIENTOS[id] + Vector3.UP * .5)
		tecla(KEY_E)
		await create_timer(.84).timeout
		verificar(d.silla == id and o.mano == m.mate, id + " se sienta con mate")
		var sorbos: int = m.sorbos
		tecla(KEY_R)
		await create_timer(.55).timeout
		j.blanco = j.nico.apuntar(o.mano)
		j.pista()
		await process_frame
		foto(id + "_mate")
		verificar(sorbos > 0 and m.sorbos < sorbos and d.pitadas == 0, id + " tomar mate sentado")
		await create_timer(1.8).timeout
		tecla(KEY_SPACE)
		await create_timer(.9).timeout
		verificar(not j.nico.sentado and o.mano == m.mate, id + " conservar el mate")
		m.reiniciar()
	j.nico.velocidad_bici = 4.0
	verificar(d.accion("silla_afuera") and not j.nico.sentado, "no sentarse en bici")
	j.nico.velocidad_bici = 0.0
	await j.apagar_audio_de_prueba()
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		if FileAccess.file_exists(get_meta(clave)):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(get_meta(clave)))
	print("DESCANSO | fallos ", fallos)
	quit(int(fallos > 0))
