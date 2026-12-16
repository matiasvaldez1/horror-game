extends SceneTree
## Reacciones ambientales sin cambiar el comportamiento narrativo de Chiquito.
var fallos := 0


func _initialize():
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://perro_entorno_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("probar")


func ver(bien: bool, detalle: String):
	if not bien:
		fallos += 1
		printerr("FALLÓ ", detalle)


func probar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	var j = current_scene
	while j.carga:
		await process_frame
	j.historia.jugar()
	j.poner_pausa(false)
	var p = j.perro
	p.modo("libre")
	p.oidas.clear()
	j.nico.position = p.raiz.position + Vector3.RIGHT * 2.
	j.lectura = "ronda"
	j.clima.truenos += 1
	p._entorno(.1)
	j.lectura = ""
	p._entorno(.1)
	ver(p._sobresalto == 0. and p.oidas.is_empty(), "un trueno durante la lectura no se arrastra")
	var estado: String = p.estado
	j.clima.truenos += 1
	p._entorno(.1)
	ver(p._sobresalto > 0. and p.estado == estado and p.oidas.count("gemido") == 1, "se encoge sin cambiar de estado")
	p._tiempo += 8.
	j.clima.truenos += 1
	p._entorno(8.)
	ver(p._sobresalto == 0. and p.oidas.count("gemido") == 1, "sin coro en truenos consecutivos")
	p._tiempo += 120.
	j.desvio.activo = true
	j.desvio.fase = "amenaza"
	j.clima.truenos += 1
	p._entorno(.1)
	ver(p._sobresalto == 0., "no interrumpir al hombre")
	j.nico.position = Vector3(50., 0., 23.)
	j.nico.velocity = Vector3.BACK * 5.
	j.paseo.bici.montado = true
	p._entorno(.1)
	ver(p.oidas.count("vecino") == 0, "sin otro ladrido en el clímax")
	j.desvio.fase = "pueblo"
	for i in 2:
		j.nico.position.z = 1.
		p._entorno(.1)
		j.nico.position.z = 23.
		p._entorno(.1)
		p._tiempo += 7.
	ver(p.oidas.count("vecino") == 1, "una sola vez al pasar y volver")
	p._tiempo += 120.
	p._entorno(.1)
	ver(p.oidas.count("vecino") == 1, "no vuelve a ladrar si sigo ahí")
	j.paseo.bici.montado = false
	j.desvio.activo = false
	print("Perro y entorno · %d fallos" % fallos)
	await j.apagar_audio_de_prueba()
	quit(fallos)
