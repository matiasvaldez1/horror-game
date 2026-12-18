extends SceneTree
## Recorre las dos ramas desde la ruta. Usa el rayo del jugador, incluso sobre el llavero
## y la chapa, y comprueba que los cuerpos del episodio desaparezcan al salir.
const Ruta = preload("res://desvio_ruta.gd")
var fallos := 0
var j
var r


func _initialize():
	# Prueba de El Desvío: fija su campaña mientras conviven los dos directores.
	set_meta(&"tn_campana", "desvio")
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://desvio_ruta_%d_%s.tmp" % [OS.get_process_id(), clave])
	call_deferred("ejecutar")


func revisar(ok: bool, mensaje: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", mensaje)


func a_pie(meta: Vector3) -> bool:
	for i in 1600:
		var dir: Vector3 = meta - j.nico.position
		dir.y = 0
		if dir.length() < .02:
			return true
		var golpe = j.nico.move_and_collide(dir.limit_length(.1))
		if golpe and golpe.get_normal().y < .5:
			return false
	return false


func apuntar(id: String, pie: Vector3):
	j.nico.position = pie
	var zona: Area3D = r._zonas[id]
	var dir := zona.global_position - (j.nico.cam.global_position as Vector3)
	j.nico.rotation.y = atan2(-dir.x, -dir.z)
	j.nico.cam.rotation = Vector3(atan2(dir.y, Vector2(dir.x, dir.z).length()), 0, 0)
	revisar(j.nico.apuntar() == zona, "rayo " + id)
	revisar(r.texto(id) != "" and zona.get_meta("prompt") == r.texto(id), "prompt de " + id)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	j.prueba = true
	j.historia.jugar()
	j.poner_pausa(false)
	r = Ruta.new()
	j.mundo.add_child(r)
	r.montar(j)
	r.fase("manana")
	await physics_frame
	await physics_frame
	j.nico.position = Vector3(50, 0, -18)
	revisar(a_pie(Vector3(50, 0, 33)), "llegar al cruce")
	revisar(a_pie(Vector3(115, 0, 33)), "reconocer el camino de día")
	revisar(not a_pie(Vector3(119, 0, 33)), "la tranquera está cerrada")
	apuntar("desvio_tranquera", Vector3(116.5, 0, 33))
	revisar(r.accion("desvio_tranquera"), "probar el candado")
	apuntar("desvio_feria", Vector3(52.25, 0, 27.85))
	revisar(not r._chapa.visible, "se lee la dirección de día")
	r.fase("cartel")
	await physics_frame
	apuntar("desvio_cartel", Vector3(52.6, 0, 29.7))
	r.instalar()
	r.fase("relevo")
	await create_timer(.65).timeout
	revisar(r.colocado and is_zero_approx(r._flecha.rotation.z), "flecha al pueblo")
	j.nico.position = Vector3(50, 0, 25)
	revisar(a_pie(Vector3(50, 0, 62)), "el cartel deja paso al pueblo")
	r.fase("ruben")
	r.fase("comprobar")
	revisar(r._chapa.visible, "de noche taparon la dirección")
	await physics_frame
	revisar((r._flecha.global_basis * Vector3.UP).dot(Vector3.RIGHT) > .99, "la flecha apunta a la huella")
	apuntar("desvio_huellas", Vector3(58, 0, 31.6))
	apuntar("desvio_cartel", Vector3(51.1, 0, 31.7))
	r.orientar(true)
	r.fase("llamada")
	r.victimas(true, false)
	r.fase("buscar")
	await create_timer(.65).timeout
	revisar(is_zero_approx(r._flecha.rotation.z) and r.corregido, "corregir queda al cambiar de etapa")
	j.nico.position = Vector3(50, 0, 33)
	revisar(a_pie(Vector3(108, 0, 33)), "camino de noche transitable")
	revisar(not a_pie(Vector3(111, 0, 33)), "Clio sólido")
	apuntar("desvio_auto", Vector3(108, 0, 33))
	apuntar("desvio_objeto", Vector3(80.6, 0, 33))
	revisar(r.accion("desvio_objeto"), "recoger")
	r.fase("aviso")
	revisar(not r._objeto.visible and r.recogido and r._zonas.desvio_objeto.collision_layer == 0, "recogido")
	apuntar("desvio_familia", Vector3(113.5, 0, 26.4))
	revisar(
		not r._autos.desvio_matrimonio.visible and r._autos.desvio_matrimonio.get_node("Casco").collision_layer == 0,
		"el matrimonio se salvó"
	)
	r.victimas(false, true)
	await physics_frame
	apuntar("desvio_matrimonio", Vector3(106.5, 0, 28.6))
	r.fase("")
	for cuerpo in r._barreras:
		revisar(cuerpo.collision_layer == 0, "colisión fuera del episodio")
	r.fase("manana")
	revisar(not r.recogido and not r.corregido and not r.colocado, "reiniciar")
	print("RUTA DEL DESVÍO | fallos ", fallos)
	await j.apagar_audio_de_prueba()
	quit(int(fallos > 0))
