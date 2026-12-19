extends SceneTree
## El mapa usa el eje X de la ruta y el Z de Los Talas. La punta roja sigue a la cámara.
const Mapa = preload("res://desvio_mapa.gd")
const Vecinos = preload("res://vecinos.gd")
const Fondo = preload("res://fondo.gd")
const Tajamar = preload("res://tajamar.gd")
var fallos := 0


func _initialize():
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://mapa_%d_%s.tmp" % [OS.get_process_id(), clave])
	call_deferred("probar")


func verificar(bien: bool, detalle: String):
	if not bien:
		fallos += 1
		printerr("FALLÓ ", detalle)


func probar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	var j = current_scene
	j.prueba = true
	var mapa := Mapa.new()
	j.desvio.mapa = mapa
	j.hud.panel.add_child(mapa)
	j.ver("desvio_mapa", "", "")
	j.nico.position = Vector3.ZERO
	j.nico.rotation = Vector3.ZERO
	j.nico.cam.rotation = Vector3.ZERO
	mapa.abrir(j)
	await process_frame
	verificar(mapa.visible and j.lectura == "desvio_mapa", "el croquis se abre")
	verificar(mapa.rumbo.is_equal_approx(Vector2.UP), "mirando hacia la ruta")
	var acceso := Mapa.punto(Vector3(50, 0, -23))
	var cruce := Mapa.punto(Vector3(50, 0, 33))
	verificar(mapa.aqui.x < acceso.x and mapa.aqui.y > acceso.y, "playón al sudoeste del acceso")
	verificar(Mapa.punto(Vecinos.KIOSCO).x < cruce.x and Mapa.punto(Vecinos.REMIS).x > cruce.x, "ambas veredas")
	mapa.cerrar()
	j.cerrar()
	verificar(not mapa.visible and not j.hud.panel.visible, "cerrar")
	j.ver("desvio_mapa", "", "")
	j.nico.position = Vector3(118, 0, 33)
	j.nico.rotation.y = -PI * .5
	mapa.abrir(j)
	await process_frame
	verificar(mapa.aqui.x > cruce.x and is_equal_approx(mapa.aqui.y, cruce.y), "la punta sigue a Nico por el camino")
	verificar(mapa.rumbo.is_equal_approx(Vector2.RIGHT), "rumbo al este")
	for p in [Vector3(-95, 0, -75), Vector3(150, 0, -75), Vector3(130, 0, 135), Vector3(18, 0, 135)]:
		verificar(Rect2(Vector2.ZERO, Mapa.MEDIDA).grow(-22).has_point(Mapa.punto(p)), "cabe la flecha en " + str(p))
	# El fondo y el tajamar entran en la hoja, al sudoeste de la estación; la senda baja hacia el agua.
	var hoja := Rect2(Vector2.ZERO, Mapa.MEDIDA).grow(-14)
	var boca := Mapa.punto(Fondo.BOCA)
	var paredon := Mapa.punto(Fondo.PAREDON)
	verificar(hoja.has_point(boca) and hoja.has_point(paredon), "el sendero entra en el croquis")
	verificar(paredon.x < boca.x and paredon.y > boca.y, "el paredón queda al sudoeste de la tranquerita")
	for q in Tajamar.CONTORNO:
		verificar(hoja.has_point(Mapa.punto(Vector3(q.x, 0, q.y))), "el tajamar entra en el croquis en " + str(q))
	j.ver("desvio_mapa", "", "")
	j.nico.position = Fondo.CLARO
	mapa.abrir(j)
	await process_frame
	verificar(hoja.has_point(mapa.aqui), "la punta entra con Nico en el claro")
	mapa.cerrar()
	j.cerrar()
	print("MAPA · ", fallos, " fallos")
	await j.apagar_audio_de_prueba()
	quit(int(fallos > 0))
