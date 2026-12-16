extends "res://pruebas/prueba_desvio.gd"
## Desde la raíz: godot --path juego --fixed-fps 30 --audio-driver Dummy --script ../herramientas/cinta_bici.gd
## Dos cuadros de la mañana anterior a la partida. La bici todavía está en
## su sitio. Filmar fuera de la partida evita mover actores o duplicar el mundo.


func probar():
	await escena()
	empezar(false)
	var bici = j.paseo.bici
	bici.position = bici.ORIGEN
	bici.show()
	d.elenco._chaleco.show()
	d.elenco._gorra.show()
	var timbre: Vector3 = bici._timbre.global_position
	j.gente.ubicar("hombre", timbre * Vector3(1, 0, 1) + Vector3(.24, 0, -.55), -.08)
	var actor = j.gente._actores.hombre
	var crt: SubViewport = j.local._crt
	var cam: Camera3D = crt.get_camera_3d()
	cam.global_position = Vector3(5.68, 2.87, -4.17)
	cam.look_at(Vector3(3.65, 1.08, -4.99))
	cam.fov = 46
	for i in 2:
		actor.cuerpo.rotation.x = .31 if i == 0 else .09
		actor.cabeza.rotation.x = .42 if i == 0 else -.48
		actor.cabeza.rotation.y = -.31 if i == 0 else 1.14
		var mano := timbre + Vector3(0, .04, 0)
		j.gente._alcanzar(actor, 0, 1., actor.cuerpo.to_local(mano), Vector3(-1, -.7, 0))
		crt.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		await process_frame
		await RenderingServer.frame_post_draw
		var imagen := crt.get_texture().get_image()
		var ruta := "res://texturas/cinta_%s.png" % ("timbre" if i == 0 else "mirada")
		ver(imagen.save_png(ruta) == OK, "guardar " + ruta)
	await j.apagar_audio_de_prueba()
	quit(int(fallos > 0))
