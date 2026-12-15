extends SceneTree
## Servicio de los dos vehículos con el encuadre y el rayo reales. No se toca la partida.
const Actores = preload("res://desvio_actores.gd")
const Lavado = preload("res://desvio_parabrisas.gd")
var j
var actores
var lavado
var fallos := 0


func _initialize():
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://lavado_%d_%s.tmp" % [OS.get_process_id(), clave])
	call_deferred("ejecutar")


func revisar(ok: bool, mensaje: String):
	if not ok:
		printerr("FALLÓ ", mensaje, " ", actores.etapa)
		fallos += 1


func apuntar(pie: Vector3, zona: Area3D) -> String:
	j.nico.position = actores.auto_actual.to_global(pie)
	var dir: Vector3 = zona.global_position - j.nico.cam.global_position
	j.nico.rotation.y = atan2(-dir.x, -dir.z)
	j.nico.cam.rotation = Vector3(atan2(dir.y, Vector2(dir.x, dir.z).length()), 0, 0)
	j.blanco = j.nico.apuntar()
	return j.blanco.get_meta("id", "") if j.blanco else ""


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	j.prueba = true
	j.historia.jugar()
	j.poner_pausa(false)
	actores = Actores.new()
	lavado = Lavado.new()
	for parte in [actores, lavado]:
		j.mundo.add_child(parte)
		parte.montar(j)
	for tipo in ["familia", "clio"]:
		actores.fase(tipo, true)
		var auto: Node3D = actores.auto_actual
		lavado.preparar(auto)
		await physics_frame
		await physics_frame
		revisar(auto.has_node("Delfin") == (tipo == "clio"), "delfín sólo en el Clio")
		revisar(not lavado.accion("surtidor2"), "el pico lo maneja el director")
		for i in 3:
			var id := apuntar(Vector3(-1.26, 0, -2.34), lavado._zonas[i])
			revisar(id == lavado.ZONAS[i], "vidrio desde la esquina " + str(i) + " apunté a " + id)
		var id := apuntar(Vector3(-1.38, 0, -.28), lavado._balde)
		revisar(id == lavado.BALDE, "balde desde el lado del surtidor " + id)
		revisar(lavado.accion(lavado.ZONAS[1]) and not lavado.en_mano, "mirar antes de buscar el secador")
		revisar(lavado.accion(id) and lavado.en_mano, "agarrar secador")
		for i in 3:
			id = apuntar(Vector3(.13, 0, -2.96), lavado._zonas[i])
			revisar(id == lavado.ZONAS[i], "apuntar desde adelante " + str(i))
			if tipo == "familia":
				lavado._frotar(.38, id, true)
				var p: float = lavado._progreso[i]
				revisar(p > .45 and p < .6, "pasada parcial")
				lavado._frotar(.38, id, false)
				revisar(lavado._progreso[i] == p, "al soltar se conserva el avance")
				lavado._frotar(.4, id, true)
			else:
				if i == 2:
					id = apuntar(Vector3(-1.38, 0, -.28), lavado._balde)
				revisar(lavado.accion(id), "E en el vidrio o en balde")
				for k in 24:
					lavado._process(1. / 30.)
			revisar(lavado._progreso[i] == 1., "se limpió la zona " + str(i))
			revisar(lavado._suciedad[i].get_children().all(func(m): return not m.visible), "no quedó barro")
		revisar(lavado.listo and not lavado.en_mano and lavado._secador.visible, "vuelve al balde")
		revisar(lavado._zonas.all(func(z): return z.collision_layer == 0), "no tapa otros usos")
		lavado.limpiar()
		revisar(not lavado.activo and not lavado.listo and not lavado.visible, "se limpia al cambiar de fase")
	lavado.preparar(null)
	revisar(lavado.listo, "no bloquear si no quedó vehículo")
	actores.fase("")
	print("PARABRISAS | fallos ", fallos)
	await j.apagar_audio_de_prueba()
	quit(int(fallos > 0))
