extends SceneTree
var j
func _initialize():
	call_deferred("ejecutar")
func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await create_timer(2.0).timeout
	var space = j.nico.get_world_3d().direct_space_state
	for p in [Vector3(0, 10, -10), Vector3(3, 10, -9), Vector3(-5, 10, -11)]:
		var q := PhysicsRayQueryParameters3D.create(p, p + Vector3.DOWN * 12, 0xFFFFFFFF)
		var r = space.intersect_ray(q)
		print("rayo desde ", p, ": ", r.get("position"), " ", r.get("collider"))
	var lata: RigidBody3D = null
	for b in j.objetos.lista:
		if b.get_meta("id") == "lata_vacia":
			lata = b
			break
	print("lata: ", lata, " capa ", lata.collision_layer, " mascara ", lata.collision_mask)
	lata.freeze = false
	lata.global_position = Vector3(0, 6, -10)
	lata.linear_velocity = Vector3.ZERO
	var miny := 99.0
	for i in 90:
		await physics_frame
		miny = min(miny, lata.global_position.y)
	print("lata tras 3s: ", lata.global_position, " min y ", miny)
	quit(0)
