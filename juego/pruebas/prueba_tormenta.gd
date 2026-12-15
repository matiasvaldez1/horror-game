extends SceneTree
## La misma caminata con llovizna y tormenta. Abrir la libreta no deja el shop a oscuras.
var fallos := 0
const DT := 1.0 / 60.0


func _initialize():
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://tormenta_%d_%s.tmp" % [OS.get_process_id(), clave])
	call_deferred("ejecutar")


func verificar(ok: bool, mensaje: String):
	if not ok:
		printerr("FALLÓ ", mensaje)
		fallos += 1


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	var j = current_scene
	var h = j.historia
	var g = j.gente
	var a = g._actores.mariana
	j.prueba = true
	h.jugar()
	j.poner_pausa(false)
	h.activo = true
	h.ensayo = false
	h.cambio("turno")
	h.reloj = 35.0
	h.hora_muerta(DT)
	verificar(j.sonido._capa_meta.tension_drone > 0, "presagio durante la rutina")
	h.reloj = 48.0
	h.hora_muerta(DT)
	verificar(j.sonido._capa_meta.tension_drone == 0, "vuelve el ambiente")
	g.ubicar("mariana", h.PUERTA_RENAULT, PI * .8)
	g.andar("mariana", h.AL_VIDRIO, 1.05, 0.0, .06)
	for i in 120:
		g._process(DT)
	verificar(a.cubierta == 0 and a.rapidez <= 1.1, "con llovizna camina")
	g.ocultar("mariana")
	j.playa.estacionar("descanso")
	for id in j.tareas.faltan():
		j.tareas.resolver(id)
	h.cambio("tareas")
	h.cliente = "listo"
	h.llamadas["equivocado"] = 1
	h.calma = 0
	j.nico.position = Vector3(-1.58, 0, -1.95)
	j.clima.intensidad = .8
	var energias = j.edificio.luces_shop.map(func(l): return l.light_energy)
	var corre := false
	var oscuro := 0
	for i in 720:
		g._process(DT)
		if j.edificio.sin_luz:
			j.lectura = "prueba"
			h.avanzar(DT)
		else:
			h.vida_mariana(DT)
		if a.rapidez > 2.3 and a.cubierta > .95:
			corre = a.munecas.all(func(m): return a.cabeza.to_local(m.global_position).y > .18)
		if j.edificio.sin_luz:
			oscuro += 1
			if oscuro == 1:
				verificar(j.pantalla.modulate.r < .3, "penumbra desde el shop")
				verificar(j.edificio.luces_shop.all(func(l): return l.light_energy == 0), "tubos apagados")
				verificar(j.playa.luces_marquesina.all(func(l): return not l.visible), "playón apagado")
				verificar(j.sonido.sin_corriente and j.sonido._capa_meta.tension_cuerdas > 0, "cuerdas")
		if h.vida == "ventanilla":
			break
	verificar(j.pantalla.modulate == Color.WHITE, "se recupera el brillo")
	verificar(corre, "corre con ambas manos sobre la cabeza")
	verificar(oscuro > 30 and oscuro < 300, "apagón breve %d cuadros" % oscuro)
	verificar(h.vida == "ventanilla" and a.cubierta < .15, "baja las manos al llegar")
	verificar(j.edificio.luces_shop.map(func(l): return l.light_energy) == energias, "vuelven los tubos")
	verificar(j.playa.luces_marquesina.all(func(l): return l.visible), "vuelve la marquesina")
	verificar(not j.sonido.sin_corriente and j.sonido._capa_meta.tension_cuerdas == 0, "vuelve el zumbido")
	j.lectura = ""
	h.corte_shop(true)
	h.cambio("cierre")
	verificar(not j.edificio.sin_luz and not j.sonido.sin_corriente, "salto durante el corte")
	print("Tormenta · ", fallos, " fallos")
	await j.apagar_audio_de_prueba()
	quit(int(fallos > 0))
