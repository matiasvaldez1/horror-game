extends SceneTree
## Reloj de pared, pasajeros visibles tras el cristal y subida a la bici.
## Con ventana, -- --fotos-ambiente deja capturas en /tmp/ambiente_*.
var j
var fallos := 0


func _initialize():
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://ambiente_%d_%s.tmp" % [OS.get_process_id(), clave])
	call_deferred("ejecutar")


func verificar(ok: bool, mensaje: String):
	if not ok:
		printerr("FALLÓ ", mensaje)
		fallos += 1


func vista(desde: Vector3, hacia: Vector3):
	var n = j.nico
	n.position = Vector3(desde.x, 0, desde.z)
	n.velocity = Vector3.ZERO
	n.cam.position = Vector3.UP * desde.y
	var dir := hacia - desde
	n.rotation.y = atan2(-dir.x, -dir.z)
	n.cam.rotation = Vector3(atan2(dir.y, Vector2(dir.x, dir.z).length()), 0, 0)
	j.adentro = j.interior(n.position)


func foto(id: String):
	if DisplayServer.get_name() == "headless" or not "--fotos-ambiente" in OS.get_cmdline_user_args():
		return
	for i in 4:
		await process_frame
		RenderingServer.force_draw(false)
	root.get_texture().get_image().save_png("/tmp/ambiente_" + id + ".png")


func tecla(k: Key):
	var evento := InputEventKey.new()
	evento.keycode = k
	evento.physical_keycode = k
	evento.pressed = true
	j._input(evento)


func comprobar_asiento(b, inicio: Transform3D):
	var meta := inicio.origin + inicio.basis.z * .2
	meta.y = j.nico.global_position.y
	verificar(j.nico.global_position.distance_to(meta) < .025, "Nico llega al asiento")
	verificar(j.nico.global_basis.z.dot(inicio.basis.z) > .999, "respeta rumbo de la rueda")
	verificar(b.global_position.distance_to(inicio.origin) < .05, "no arrastra la bici")


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	j.prueba = true
	j.historia.jugar()
	j.poner_pausa(false)
	j.hud.hide()
	await create_timer(.6).timeout
	var local = j.local
	verificar(local.reloj_hud == j.hud.reloj, "reloj de pared conectado")
	var centro: Vector3 = local.get_node("Reloj").global_position
	for hora in ["00:00", "13:30", "03:12", "23:59"]:
		j.historia.fijar_hora(hora)
		await process_frame
		await process_frame
		var minutos: float = j.historia.minutos
		verificar(absf(angle_difference(-minutos * TAU / 720, local._horario.rotation.z)) < .001, "horario " + hora)
		verificar(absf(angle_difference(-minutos * TAU / 60, local._minutero.rotation.z)) < .001, "minutero " + hora)
	j.historia.fijar_hora("03:12")
	vista(Vector3(-.35, 1.69, 3.53), centro)
	await foto("reloj")
	vista(Vector3(-.09, 1.69, -1.49), Vector3(0, 1.74, 4.9))
	await foto("shop")
	vista(Vector3(-.2, 1.7, 3.1), Vector3(-.56, 1.76, -4))
	await foto("vidrio")
	vista(Vector3(-1.46, 1.7, -1.95), Vector3(-1.51, 2.08, -4))
	await foto("banderas")
	var a: Node3D = j.playa.coche
	j.playa.estacionar("dos")
	for nombre in ["Luneta", "Parabrisas", "Ventanilla1", "Ventanilla-1"]:
		var v = a.get_node(nombre)
		verificar(v.visible and v.material_override is ShaderMaterial, "vidrio " + nombre)
	for pos in [
		Vector3(-2.1, 1.69, -3.75), Vector3(-2.36, 1.69, -.95), Vector3(.26, 1.69, 3.2), Vector3(-1.24, 1.69, 2.53)
	]:
		vista(a.to_global(pos), a.to_global(Vector3(0, 1.03, signf(pos.z) * .38)))
		await foto("auto%d" % roundi(pos.z * 10))
	j.playa.campera(true)
	vista(a.to_global(Vector3(.08, 1.69, 2.21)), a.to_global(Vector3(-.13, 1.11, .87)))
	await foto("campera")
	j.playa.campera(false)
	j.playa._dormida.show()
	vista(a.to_global(Vector3(-1.42, 1.65, 1.06)), a.to_global(Vector3(-.31, 1.1, .38)))
	await foto("dormida")
	var b = j.paseo.bici
	vista(Vector3(2.78, 1.7, -5.83), b.area.global_position)
	await foto("bici0")
	var inicio: Transform3D = b.global_transform
	var pitch: float = j.nico.cam.rotation.x
	verificar(b.subir(), "subida lateral")
	verificar(b.global_transform.is_equal_approx(inicio) and j.nico.cam.rotation.x == pitch, "salto al subirse")
	for i in 42:
		await physics_frame
		j.nico.caminar(1.0 / 60)
		b.paso(1.0 / 60)
		if i in [6, 17, 28, 41]:
			await foto("bici%d" % i)
		if i == 17:
			verificar(
				b._subida > .3 and b._subida < .6 and absf(b.rotation.z) > .02, "cuadro inclinado a mitad de subida"
			)
	verificar(
		b._subida == 1.0 and absf(j.nico.cam.rotation.x + .18) < .002 and absf(j.nico.cam.position.x) < .001,
		"encuadre estable"
	)
	comprobar_asiento(b, inicio)
	tecla(KEY_R)
	verificar(b._golpe > 0 and b._timbre.stream.get_length() > .7, "timbre conectado")
	b.paso(.1)
	verificar(b._palanca.rotation.y > .1, "golpe de la palanca")
	tecla(KEY_R)
	verificar(b._golpe < .2, "evita golpeteo duplicado")
	b.paso(.2)
	verificar(is_zero_approx(b._golpe) and is_zero_approx(b._palanca.rotation.y), "vuelve la palanca")
	b.bajar()
	b.position = Vector3(8, -.003, -15)
	b.rotation.y = .6
	inicio = b.global_transform
	vista(b.to_global(Vector3(0, 1.7, -1.55)), b.area.global_position)
	verificar(b.subir(), "subida frontal")
	for i in 42:
		await physics_frame
		j.nico.caminar(1.0 / 60)
		b.paso(1.0 / 60)
		if i in [10, 22, 41]:
			await foto("frente%d" % i)
	comprobar_asiento(b, inicio)
	b.bajar()
	verificar(b.subir(), "volver a subir")
	b.paso(.25)
	b.bajar()
	verificar(
		not b.montado and is_zero_approx(j.nico.cam.position.x) and is_zero_approx(b.rotation.z),
		"bajar antes de tiempo"
	)
	b.position = Vector3(8, -.003, -15)
	b.rotation = Vector3.ZERO
	vista(Vector3(8, 1.7, -16.5), b.area.global_position)
	var pared := StaticBody3D.new()
	j.mundo.add_child(pared)
	pared.position = Vector3(8, .8, -15.6)
	j.g.shape(pared, Vector3(1.8, 1.6, .1))
	await physics_frame
	await physics_frame
	var antes: Transform3D = j.nico.global_transform
	verificar(
		not b.subir() and not b.montado and j.nico.global_transform.is_equal_approx(antes), "no atraviesa una pared"
	)
	pared.queue_free()
	b._timbre.stop()
	await j.apagar_audio_de_prueba()
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(get_meta(clave)))
	print("AMBIENTE | fallos ", fallos)
	quit(int(fallos > 0))
