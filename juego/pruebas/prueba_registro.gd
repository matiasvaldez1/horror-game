extends SceneTree
## Prueba local, sin archivos del jugador.
var fallos := 0


func _initialize():
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	var j = current_scene
	var h = j.historia
	h.ritmo = ""
	h.sesion = "aislada"
	h.activo = true
	var r = j.registro
	j.nico.position = Vector3(0, 0, 2)
	for i in 600:
		r.cuadro(j, .05)
	verificar(h.marcas_ritmo.size() == 2, "una zona y una muestra")
	verificar(h.marcas_ritmo[0][3] == "zona:shop", "primera visita")
	verificar(h.marcas_ritmo[1][3] == "muestra:20:0:0:0", "resumen sin datos personales")
	j.pausa = true
	r.cuadro(j, 60.0)
	j.pausa = false
	h.ensayo = true
	r.cuadro(j, 60.0)
	verificar(h.marcas_ritmo.size() == 2, "sin muestras durante pausa o ensayo")
	var s = j.sonido
	j.nico.position = Vector3(7.5, 0, 2)
	s.set_inside(true)
	s._process(1.0)
	var cerrada: float = s._wet_mix
	j.edificio.puertas.servicio.abierta = true
	s._process(1.0)
	verificar(s._wet_mix > cerrada, "entra lluvia por la puerta abierta")
	j.edificio.puertas.servicio.abierta = false
	s._process(1.0)
	verificar(is_equal_approx(s._wet_mix, cerrada), "se atenúa al cerrar")
	await j.apagar_audio_de_prueba()
	print("REGISTRO | fallos ", fallos)
	quit(int(fallos > 0))
