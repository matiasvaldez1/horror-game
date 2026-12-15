extends Control
## Proyecta las cajas de interacción usando la misma cámara que el raycast.
var j


func montar(juego):
	j = juego
	size = Vector2(1152, 648)
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()


func _process(_dt):
	if visible:
		queue_redraw()


func _draw():
	if j.pausa or j.lectura != "" or j.ui.modo != "":
		return
	var cam: Camera3D = j.nico.cam
	var escala := size / Vector2(cam.get_viewport().size)
	var zonas := get_tree().get_nodes_in_group("interactivos")
	for a in zonas:
		if a.collision_layer & 2 == 0 or not a.is_visible_in_tree():
			continue
		if cam.global_position.distance_to(a.global_position) > 5:
			continue
		var col: CollisionShape3D = a.get_child(0)
		if col.disabled or not col.shape is BoxShape3D:
			continue
		var mitad: Vector3 = col.shape.size * .5
		var caja := AABB(-mitad, mitad * 2)
		var puntos := PackedVector2Array()
		for i in 8:
			var p := col.to_global(caja.get_endpoint(i))
			if cam.is_position_behind(p):
				break
			puntos.append(cam.unproject_position(p) * escala)
		if puntos.size() < 8:
			continue
		var foco: bool = a == j.blanco
		var tono := Color("#ffb15e") if foco else Color("#7de5c894")
		for i in 8:
			for bit in [1, 2, 4]:
				if i & bit == 0:
					draw_line(puntos[i], puntos[i + bit], tono, 2 if foco else 1, true)
		var nombre: String = a.get_meta("id")
		var xy := cam.unproject_position(a.global_position) * escala
		xy.x -= nombre.length() * 4.3
		draw_rect(Rect2(xy - Vector2(4, 17), Vector2(9 * nombre.length() + 8, 21)), Color("#081012dd"))
		tono.a = 1
		draw_string(j.hud.letra, xy, nombre, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, tono)
