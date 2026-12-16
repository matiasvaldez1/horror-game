extends SceneTree
## Cuánto se hunde (o flota) cada objeto suelto ya asentado: la base de su colisión contra la cara de
## arriba de la caja visual que tiene debajo y contra la colisión que lo sostiene.
## "--headless --fixed-fps 30 --script res://medicion/medir_apoyo.gd [-- --tolerancia 0.002]". Sale con 1 si alguno pasa la tolerancia.
var j
var o
var tolerancia := .002


func _initialize():
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--tolerancia" and i + 1 < args.size():
			tolerancia = float(args[i + 1])
	call_deferred("ejecutar")


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await process_frame
	await physics_frame
	j = current_scene
	o = j.objetos
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	while j.carga:
		await process_frame
	print(
		"Motor de física: ",
		ProjectSettings.get_setting("physics/3d/physics_engine"),
		" · penetración permitida ",
		ProjectSettings.get_setting("physics/3d/solver/contact_max_allowed_penetration")
	)
	for i in 150:
		await physics_frame
	var cajas := _cajas_visuales()
	var peor := 0.0
	var malos := 0
	print("%-28s %8s %8s %8s %8s %s" % ["objeto", "base", "visual", "hunde", "colisión", "sobre"])
	for b in o.lista:
		if not b.visible or b.freeze:
			continue
		var base := _base(b)
		var p: Vector3 = b.global_position
		var visual: Dictionary = _visual(cajas, p, base)
		var piso := _colision(b)
		var hunde: float = visual.y - base if visual.y > -INF else 0.0
		var sobre: String = visual.nombre if visual.y > -INF else "-"
		var marca := ""
		if absf(hunde) > tolerancia and visual.y > -INF:
			malos += 1
			marca = "  <<"
		peor = maxf(peor, absf(hunde) if visual.y > -INF else 0.0)
		print(
			(
				"%-28s %8.5f %8.4f %+8.5f %8.4f %s%s%s"
				% [
					str(b.get_meta("id")),
					base,
					visual.y,
					hunde,
					piso,
					sobre,
					"" if not b.sleeping else " (duerme)",
					marca
				]
			)
		)
	print("Apoyo · peor %.4f m · fuera de tolerancia %d" % [peor, malos])
	_superficies(cajas)
	quit(0 if malos == 0 else 1)


## Base de la colisión en el mundo, según la forma y cómo está girada.
func _base(b: RigidBody3D) -> float:
	for c in b.get_children():
		if not c is CollisionShape3D:
			continue
		var t: Transform3D = c.global_transform
		var arriba := Vector3.UP
		if c.shape is BoxShape3D:
			var m: Vector3 = c.shape.size * .5
			return t.origin.y - (absf(t.basis.x.y) * m.x + absf(t.basis.y.y) * m.y + absf(t.basis.z.y) * m.z)
		if c.shape is CylinderShape3D:
			var eje := t.basis.y.normalized()
			var cos_y := absf(eje.dot(arriba))
			return t.origin.y - (c.shape.height * .5 * cos_y + c.shape.radius * sqrt(maxf(0.0, 1.0 - cos_y * cos_y)))
		if c.shape is SphereShape3D:
			return t.origin.y - c.shape.radius
	return b.global_position.y


## Lo que se ve del escenario: cajas de malla que no son de objetos sueltos.
func _cajas_visuales() -> Array:
	var cajas := []
	var pila: Array[Node] = [j]
	while pila.size() > 0:
		var n: Node = pila.pop_back()
		if n is RigidBody3D:
			continue
		for c in n.get_children():
			pila.append(c)
		if n is MeshInstance3D and n.is_visible_in_tree() and n.mesh:
			var caja: AABB = n.global_transform * n.mesh.get_aabb()
			if caja.size.x > .05 and caja.size.z > .05:
				cajas.append({"caja": caja, "t": n.global_transform, "malla": n.mesh.get_aabb(), "nombre": _quien(n)})
	return cajas


## La cara de arriba más alta que queda debajo del objeto (con 3 cm de margen por si se hundió).
func _visual(cajas: Array, p: Vector3, base: float) -> Dictionary:
	var mejor := {"y": -INF, "nombre": ""}
	for c in cajas:
		var caja: AABB = c.caja
		if p.x < caja.position.x or p.x > caja.end.x or p.z < caja.position.z or p.z > caja.end.z:
			continue
		# La caja girada: el punto tiene que caer dentro de la malla, no solo de su AABB.
		var adentro: Vector3 = c.t.affine_inverse() * Vector3(p.x, caja.get_center().y, p.z)
		var m: AABB = c.malla
		if adentro.x < m.position.x or adentro.x > m.end.x or adentro.z < m.position.z or adentro.z > m.end.z:
			continue
		var arriba := caja.end.y
		if arriba > base + .03 or arriba < base - .15:
			continue
		if arriba > mejor.y:
			mejor = {"y": arriba, "nombre": c.nombre}
	return mejor


func _colision(b: RigidBody3D) -> float:
	var desde := b.global_position + Vector3.UP * .02
	var consulta := PhysicsRayQueryParameters3D.create(desde, desde + Vector3.DOWN * 2.0, 1, [b.get_rid()])
	var r := b.get_world_3d().direct_space_state.intersect_ray(consulta)
	return r.position.y if not r.is_empty() else -1.0


## Tapas que se ven más arriba que la colisión que tienen debajo: ahí lo apoyado se hunde.
func _superficies(cajas: Array):
	var mundo: PhysicsDirectSpaceState3D = o.get_world_3d().direct_space_state
	var vistas := {}
	var sueltos: Array[RID] = []
	for b in o.lista:
		sueltos.append(b.get_rid())
	for c in cajas:
		var caja: AABB = c.caja
		var arriba := caja.end.y
		if arriba < .005 or arriba > 2.2 or caja.size.x < .12 or caja.size.z < .12 or caja.size.y > .2:
			continue
		var centro := caja.get_center()
		var desde := Vector3(centro.x, arriba + .001, centro.z)
		# El escenario y lo que frena solo a los objetos (la bolsa del tacho), sin los objetos sueltos.
		var r: Dictionary = mundo.intersect_ray(
			PhysicsRayQueryParameters3D.create(desde, desde + Vector3.DOWN * .1, 1 | o.CAPA, sueltos)
		)
		if r.is_empty():
			continue
		var falta: float = arriba - r.position.y
		if falta < .003:
			continue
		var clave := "%.2f %.3f %.2f" % [centro.x, arriba, centro.z]
		if vistas.has(clave):
			continue
		vistas[clave] = true
		print(
			(
				"  tapa sin colisión: %s en (%.2f, %.3f, %.2f) %.2fx%.2f · colisión %.3f m más abajo"
				% [c.nombre, centro.x, arriba, centro.z, caja.size.x, caja.size.z, falta]
			)
		)


## Nombre legible de una malla: el script que la armó y su color.
func _quien(n: MeshInstance3D) -> String:
	var p: Node = n.get_parent()
	while p and not p.get_script():
		p = p.get_parent()
	var archivo: String = p.get_script().resource_path.get_file() if p else "?"
	var color := ""
	if n.material_override is StandardMaterial3D:
		color = "#" + n.material_override.albedo_color.to_html(false)
	return archivo + " " + str(n.name) + " " + color
