extends SceneTree
## Reacciones ambientales sin cambiar el comportamiento narrativo de Chiquito.
const Arnes = preload("res://pruebas/arnes.gd")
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
	j.desvio.fase = Arnes.tramo("climax")
	j.clima.truenos += 1
	p._entorno(.1)
	ver(p._sobresalto == 0., "no interrumpir el momento más tenso")
	j.nico.position = Vector3(50., 0., 23.)
	j.nico.velocity = Vector3.BACK * 5.
	j.paseo.bici.montado = true
	p._entorno(.1)
	ver(p.oidas.count("vecino") == 0, "sin otro ladrido en el clímax")
	j.desvio.fase = Arnes.tramo("dia")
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
	await pelota_al_inicio(j)
	print("Perro y entorno · %d fallos" % fallos)
	await j.apagar_audio_de_prueba()
	quit(fallos)


## En la mañana de la historia, antes de hablar con Sergio. La exploración libre
## no activa el director del episodio y por sí sola no detecta este bloqueo.
func pelota_al_inicio(j):
	j.ui.instantaneo = true
	await Arnes.campana(j)
	var p = j.perro
	var o = j.objetos
	ver(Arnes.en_momento(j, Arnes.PRIMERO) and not p._hay_visita(), "playón libre al empezar")
	j.nico.position = p.CUCHA + Vector3(.4, .02, 1.4)
	j.nico.rotation.y = PI
	j.nico.cam.rotation.x = -.1
	for i in 10:
		await physics_frame
	o.agarrar(p.pelota)
	for i in 30:
		await physics_frame
	ver(p.estado == "espera_tiro", "espera la pelota al inicio, estado " + p.estado)
	var antes: int = p.ciclos
	o.carga = .30
	o.tirar()
	for i in 6:
		await physics_frame
	ver(p.estado == "perseguir", "sale a buscarla al inicio, estado " + p.estado)
	if p.estado == "perseguir":
		for i in 1200:
			if p.ciclos > antes:
				break
			await physics_frame
		ver(
			p.ciclos > antes and p.pelota.global_position.distance_to(j.nico.position) < 1.8,
			"devuelve la pelota antes de hablar con Sergio, estado " + p.estado
		)
	Arnes.momento(j, "visita")
	if j.heredada:
		ver(p._hay_visita(), "una visita tiene prioridad sobre la pelota")
	else:
		# En «Ahora no» todavía no entra ningún auto al playón: las visitas las trae cada día.
		print("PENDIENTE elenco: falta una visita con auto en la campaña nueva para probar que le gana a la pelota")
		ver(not p._hay_visita(), "sin visita en el esqueleto")
