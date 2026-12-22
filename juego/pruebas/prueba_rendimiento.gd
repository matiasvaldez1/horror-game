extends SceneTree
## Lo que la optimización de la 4.0 no puede romper: el fundido de piezas quietas (taller.fundir_todo),
## la regla de «a la vista» que baja el ritmo de lo que nadie ve, la ayuda que no vuelve a medir el mismo
## texto y lo que cada perfil del equipo apaga (una sombra a la vez, lo chico de adentro a lo lejos).
const Taller = preload("res://taller.gd")
var fallos := 0
var j


func _initialize():
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://rendimiento_%d_%s.tmp" % [OS.get_process_id(), clave])
	call_deferred("probar")


func verificar(bien: bool, detalle: String):
	if not bien:
		fallos += 1
		printerr("FALLÓ ", detalle)


func _mallas(n: Node) -> Array:
	return n.find_children("*", "MeshInstance3D", true, false)


func probar():
	_fundir_en_chico()
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	j.prueba = true
	_fundido_del_mundo()
	_a_la_vista()
	_ayuda()
	await _perfiles()
	await j.apagar_audio_de_prueba()
	print("RENDIMIENTO OK" if fallos == 0 else "RENDIMIENTO CON %d FALLOS" % fallos)
	quit(1 if fallos else 0)


## Un árbol armado a mano: qué se funde, qué no y dónde queda la malla.
func _fundir_en_chico():
	var g := Taller.new()
	var raiz := Node3D.new()
	raiz.name = "raiz"
	root.add_child(raiz)
	var deposito := Node3D.new()
	deposito.visible = false
	root.add_child(deposito)
	# Un script que guarda una pieza en una variable: esa no se toca.
	var guion := GDScript.new()
	guion.source_code = "extends Node3D\nvar guardada: Node\nvar varias := []\n"
	guion.reload()
	var duena := Node3D.new()
	duena.set_script(guion)
	duena.name = "duena"
	raiz.add_child(duena)
	var a := g.box(duena, Vector3(0, 0, 0), Vector3(.2, .2, .2), "#aa0000")
	var b := g.box(duena, Vector3(.3, 0, 0), Vector3(.2, .2, .2), "#00aa00")
	var c := g.cyl(duena, Vector3(.6, 0, 0), .1, .3, "#0000aa")
	var guardada := g.box(duena, Vector3(.9, 0, 0), Vector3(.2, .2, .2), "#aaaaaa")
	duena.guardada = guardada
	var en_lista := g.box(duena, Vector3(1.2, 0, 0), Vector3(.2, .2, .2), "#aaaaaa")
	duena.varias = [{"pieza": en_lista}]
	var nombrada := g.box(duena, Vector3(1.5, 0, 0), Vector3(.2, .2, .2), "#aaaaaa")
	nombrada.name = "Tapa"
	var con_meta := g.box(duena, Vector3(1.8, 0, 0), Vector3(.2, .2, .2), "#aaaaaa")
	con_meta.set_meta("id", "x")
	var oculta := g.box(duena, Vector3(2.1, 0, 0), Vector3(.2, .2, .2), "#aaaaaa")
	oculta.hide()
	# Un armado suelto (un Node3D pelado): sus piezas suben al contenedor de arriba.
	var suelto := Node3D.new()
	duena.add_child(suelto)
	suelto.position = Vector3(0, 1, 0)
	var d := g.box(suelto, Vector3(0, 0, 0), Vector3(.2, .2, .2), "#aa00aa")
	# Una pieza espejada: su cara de adelante tiene que seguir mirando para afuera.
	var espejada := g.box(duena, Vector3(.1, .5, 0), Vector3(-.2, .2, .2), "#aaaa00")
	# Las que emiten sólo se juntan con las de su mismo material.
	var luz_1 := g.box(duena, Vector3(2.4, 0, 0), Vector3(.2, .2, .2), "#ffffff", false, 2.0)
	var luz_2 := g.box(duena, Vector3(2.7, 0, 0), Vector3(.2, .2, .2), "#ffffff", false, 2.0)
	var luz_otra := g.box(duena, Vector3(3.0, 0, 0), Vector3(.2, .2, .2), "#ff0000", false, 2.0)
	# Un contenedor con nombre propio conserva lo suyo adentro.
	var puerta := Node3D.new()
	puerta.name = "Puerta"
	duena.add_child(puerta)
	var e := g.box(puerta, Vector3(0, 0, 0), Vector3(.2, .2, .2), "#111111")
	var f := g.box(puerta, Vector3(.3, 0, 0), Vector3(.2, .2, .2), "#222222")
	var triangulos := 0
	for n in [a, b, c, d, espejada]:
		triangulos += n.mesh.get_faces().size() / 3
	var cuenta: Vector2i = g.fundir_todo(root, [raiz], deposito)
	verificar(cuenta == Vector2i(9, 3), "funde nueve piezas en tres mallas (dio %s)" % cuenta)
	# Con TN_FUNDIR_ESTRICTO las piezas fundidas se liberan en vez de retirarse (taller.fundir_todo).
	var estricto := OS.get_environment("TN_FUNDIR_ESTRICTO") != ""
	for n in [a, b, c, d, espejada, luz_1, luz_2, e, f]:
		if estricto:
			verificar(n.is_queued_for_deletion(), "en estricto, la pieza fundida se libera")
		else:
			verificar(n.get_parent() == deposito, "la pieza fundida pasa al depósito")
	for n in [guardada, en_lista, nombrada, con_meta, oculta, luz_otra]:
		verificar(n.get_parent() == duena, "lo guardado, nombrado, con meta, oculto o sin par queda donde estaba")
	var juntas: Array = duena.get_children().filter(func(n): return str(n.name).begins_with("Fundidas"))
	verificar(
		juntas.size() == 2,
		(
			"las lisas y las que emiten quedan en dos mallas del mismo contenedor (%s)"
			% [duena.get_children().map(func(n): return n.name)]
		)
	)
	var lisa: MeshInstance3D
	for n in juntas:
		if n.material_override.vertex_color_use_as_albedo:
			lisa = n
		else:
			verificar(n.material_override == luz_1.material_override, "las que emiten conservan su material")
	verificar(lisa != null, "las lisas llevan el color en los vértices")
	if lisa:
		verificar(lisa.mesh.get_faces().size() / 3 == triangulos, "la malla trae todos los triángulos")
		var caja: AABB = lisa.get_aabb()
		verificar(caja.end.y > 1.05, "la pieza del armado suelto quedó en su lugar (un metro arriba)")
		# La normal de cada triángulo coincide con la que sale del orden de sus vértices: nada quedó al revés.
		var arreglos: Array = lisa.mesh.surface_get_arrays(0)
		var v: PackedVector3Array = arreglos[Mesh.ARRAY_VERTEX]
		var nor: PackedVector3Array = arreglos[Mesh.ARRAY_NORMAL]
		var idx := PackedInt32Array()
		if arreglos[Mesh.ARRAY_INDEX] != null:
			idx = arreglos[Mesh.ARRAY_INDEX]
		var invertidos := 0
		var total: int = (idx.size() if not idx.is_empty() else v.size()) / 3
		for t in total:
			var i0: int = idx[t * 3] if not idx.is_empty() else t * 3
			var i1: int = idx[t * 3 + 1] if not idx.is_empty() else t * 3 + 1
			var i2: int = idx[t * 3 + 2] if not idx.is_empty() else t * 3 + 2
			# En Godot la cara de adelante va en sentido horario: su normal es (c - a) x (b - a).
			var cara := (v[i2] - v[i0]).cross(v[i1] - v[i0])
			if cara.length() > 1e-9 and cara.normalized().dot(nor[i0]) < 0.0:
				invertidos += 1
		verificar(invertidos == 0, "%d triángulos quedaron con la cara al revés" % invertidos)
	var en_puerta: Array = puerta.get_children().filter(func(n): return str(n.name).begins_with("Fundidas"))
	verificar(en_puerta.size() == 1, "lo de un contenedor con nombre se funde adentro de él")
	raiz.queue_free()
	deposito.queue_free()


func _fundido_del_mundo():
	verificar(j.fundidas.x > 300, "el mundo funde más de trescientas piezas sueltas (dio %s)" % j.fundidas)
	verificar(j.fundidas.y * 3 < j.fundidas.x, "quedan en menos de un tercio de mallas (dio %s)" % j.fundidas)
	var deposito: Node = j.get_node_or_null("Retirados")
	var retiradas: int = 0 if OS.get_environment("TN_FUNDIR_ESTRICTO") != "" else j.fundidas.x
	verificar(
		deposito != null and deposito.get_child_count() == retiradas, "las piezas fundidas quedan retiradas, vivas"
	)
	verificar(deposito != null and not deposito.visible, "y no se dibujan")
	# Los rigs no entran: nada de la gente ni de los vehículos quedó retirado.
	for b in j.objetos.lista:
		verificar(b.has_meta(&"color"), "%s guarda el color del cuerpo para los pedazos" % b.name)
	# Un objeto que se agarra queda en pocas mallas, y se sigue pudiendo agarrar y romper.
	var botella: RigidBody3D
	for b in j.objetos.lista:
		if b.get_meta("fragil", false) and b.visible:
			botella = b
			break
	verificar(botella != null, "hay algo frágil para romper")
	if botella:
		var color: Color = botella.get_meta(&"color")
		var restos: int = j.objetos._restos.size()
		j.objetos.romper(botella)
		verificar(j.objetos._restos.size() == restos + 8, "romper deja ocho pedazos")
		var pedazo: MeshInstance3D = _mallas(j.objetos._restos[-1])[0]
		verificar(
			pedazo.material_override.albedo_color.is_equal_approx(Color("#" + color.lightened(.15).to_html(false))),
			"los pedazos salen del color del cuerpo"
		)


func _a_la_vista():
	var cam: Camera3D = j.nico.cam
	cam.make_current()
	j.nico.position = Vector3(0, 0, 0)
	j.nico.rotation = Vector3.ZERO
	cam.rotation = Vector3.ZERO
	var ojo := cam.global_position
	var adelante := -cam.global_basis.z
	verificar(j.en_cuadro(cam, ojo + adelante * 40.0), "lo que está adelante está en cuadro")
	verificar(not j.en_cuadro(cam, ojo - adelante * 40.0), "lo que está atrás y lejos, no")
	verificar(j.en_cuadro(cam, ojo - adelante * 8.0), "lo que está atrás pero cerca cuenta (la sombra entra al cuadro)")
	var costado := adelante.rotated(Vector3.UP, deg_to_rad(88.0))
	verificar(not j.en_cuadro(cam, ojo + costado * 40.0), "lo que queda a noventa grados, no")
	var borde := adelante.rotated(Vector3.UP, deg_to_rad(cam.fov * .5 + 8.0))
	verificar(j.en_cuadro(cam, ojo + borde * 40.0), "el margen cubre lo que está por entrar")
	# Sin ventana no hay cuadro: todo se anima como si se viera.
	verificar(j.a_la_vista(ojo - adelante * 40.0), "sin ventana, todo cuenta como visto")


func _ayuda():
	var hud = j.hud
	hud.ayuda("[E]  Abrir", false)
	var alto: float = hud.prompt.size.y
	var y: float = hud.prompt.position.y
	hud.ayuda("[E]  Abrir", false)
	verificar(
		hud.prompt.text == "[E]  Abrir" and hud.prompt.size.y == alto and hud.prompt.position.y == y,
		"repetir la ayuda no cambia nada"
	)
	hud.ayuda("[E]  Abrir", true)
	verificar(hud.prompt.position.y != y, "con algo en la mano la ayuda baja")
	hud.ayuda("", false)
	verificar(hud.prompt.text == "" and hud.cruz.color == hud.crema, "la ayuda vacía apaga la cruz")
	hud.ayuda("[E]  Abrir", false)
	verificar(hud.prompt.text == "[E]  Abrir" and hud.cruz.color == hud.naranja, "y vuelve")
	# El reloj termina siempre con lo que arma pista(), mire lo que mire Nico.
	j.tick(1.0 / 30.0)
	var puesto: String = hud.prompt.text
	j.tick(1.0 / 30.0)
	verificar(hud.prompt.text == puesto, "dos pasos seguidos dejan la misma ayuda")


func _perfiles():
	var e = j.ajustes.equipo
	for nombre in e.PERFILES:
		verificar(
			e.PERFILES[nombre].has("una_sombra") and e.PERFILES[nombre].has("detalle"),
			"%s dice sus sombras y su detalle" % nombre
		)
	verificar(not e.PERFILES["Alta"].una_sombra and e.PERFILES["Alta"].detalle == 0.0, "Alta se ve como se diseñó")
	verificar(e.PERFILES["Media"].detalle == 0.0, "Media dibuja todo lo de adentro")
	verificar(
		e.PERFILES["Baja"].detalle > 13.0 and e.PERFILES["Mínima"].detalle > 13.0,
		"lo chico no desaparece adentro del salón (trece metros de punta a punta)"
	)
	# Lo chico de adentro: con rango en Baja, sin rango de vuelta en Alta. Lo fundido en celdas no es chico.
	j.ajustes.calidad("Baja")
	var suelto: GeometryInstance3D = _mallas(j.objetos.lista[0])[0]
	verificar(
		is_equal_approx(suelto.visibility_range_end, e.PERFILES["Baja"].detalle),
		"en Baja lo suelto se corta a lo lejos"
	)
	var con_rango := 0
	for raiz in [j.mostrador, j.mate, j.utileria, j.tareas, j.descanso]:
		for n in raiz.find_children("*", "GeometryInstance3D", true, false):
			if n.has_meta("detalle"):
				con_rango += 1
				verificar((n.global_transform * n.get_aabb()).size.length() < .7, "sólo lo chico lleva corte")
	verificar(con_rango > 20, "la utilería chica del mostrador, el mate y las tareas lleva corte (%d)" % con_rango)
	if j.afueras:
		j.afueras._ocultar_interior(true)
		verificar(
			is_equal_approx(suelto.visibility_range_end, e.PERFILES["Baja"].detalle),
			"lejos de la estación manda el corte más corto"
		)
		j.afueras._ocultar_interior(false)
		verificar(is_equal_approx(suelto.visibility_range_end, e.PERFILES["Baja"].detalle), "y al volver sigue puesto")
	j.ajustes.calidad("Alta")
	verificar(
		suelto.visibility_range_end == 0.0 and not suelto.has_meta("detalle"), "en Alta lo suelto se dibuja siempre"
	)
	j.titulo.activo = true
	j.actualizar_detalle()
	verificar(suelto.visibility_range_end > 13.0 and suelto.visibility_range_end < 28.0, "detalle de portada")
	j.ajustes.calidad("Baja")
	verificar(is_equal_approx(suelto.visibility_range_end, e.PERFILES["Baja"].detalle), "Baja en portada")
	j.ajustes.calidad("Alta")
	j.titulo.activo = false
	j.actualizar_detalle()
	verificar(suelto.visibility_range_end == 0.0 and not suelto.has_meta("detalle"), "entrar recupera el detalle")
	if j.afueras:
		j.afueras._ocultar_interior(true)
		verificar(suelto.visibility_range_end == j.afueras.RANGO_SUELTOS, "lejos de la estación, el corte de siempre")
		j.afueras._ocultar_interior(false)
		verificar(suelto.visibility_range_end == 0.0, "y de vuelta, ninguno")
	# Una sombra a la vez: con el sol proyectando, el foco de la caja no proyecta; de noche, sí.
	j.ajustes.calidad("Media")
	verificar(j.una_sombra, "Media pide una sola sombra a la vez")
	var foco: Light3D
	for l in j.edificio.luces_shop:
		if l.get_meta("sombra", false):
			foco = l
	verificar(foco != null and foco.shadow_enabled, "el foco de la caja proyecta")
	if not j.desvio.luz:
		# La luz del día sola, como la arma el director (sin la gente, que esta prueba no carga).
		var luz = preload("res://desvio_luz.gd").new()
		j.mundo.add_child(luz)
		luz.montar(j)
		j.desvio.luz = luz
	j.desvio.luz.aspecto("tarde", 0.)
	var sol: Light3D = j.desvio.luz.sol
	verificar(sol.visible and sol.shadow_enabled, "a la tarde el sol proyecta")
	j._process(0.016)
	verificar(foco != null and not foco.shadow_enabled, "y el foco de la caja deja de proyectar")
	j.desvio.luz.aspecto("noche", 0.)
	j._process(0.016)
	verificar(not sol.visible, "de noche no hay sol")
	verificar(foco != null and foco.shadow_enabled, "y el foco de la caja vuelve a proyectar")
	j.ajustes.calidad("Alta")
	j.desvio.luz.aspecto("tarde", 0.)
	j._process(0.016)
	verificar(not j.una_sombra and foco != null and foco.shadow_enabled, "en Alta proyectan los dos")
	j.desvio.luz.fase("")
	await process_frame
