extends SceneTree
## Cercanía (cercania.gd): sectores, carga diferida, actores, niveles de detalle y el recorrido del
## precalentado. Además de los casos armados, un jugador que no sabe adónde ir camina al azar por todo lo
## caminable (y se sube a la bici): nada de lo que tiene cerca puede quedar apagado, oculto o sin armar.
const Cercania = preload("res://cercania.gd")
var fallos := 0
var j
var c


func _initialize():
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://cercania_%d_%s.tmp" % [OS.get_process_id(), clave])
	call_deferred("probar")


func verificar(bien: bool, detalle: String):
	if not bien:
		fallos += 1
		printerr("FALLÓ ", detalle)


## Lleva a Nico (y a la cámara que dibuja) a `p` y deja que la cercanía decida.
func ir(p: Vector3):
	j.nico.position = Vector3(p.x, 0, p.z)
	j.nico.velocity = Vector3.ZERO
	if j.vista.get_camera_3d() != j.nico.cam:
		j.nico.cam.make_current()
	c.barrer()


## ¿El cuerpo en `p` está en el espacio físico?
func hay_cuerpo(p: Vector3) -> bool:
	var q := PhysicsPointQueryParameters3D.new()
	q.position = p
	q.collision_mask = 1 << 9
	return not j.mundo.get_world_3d().direct_space_state.intersect_point(q, 1).is_empty()


func probar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	j.prueba = true
	c = j.cercania
	verificar(c != null and c.get_parent() == j, "turno arma la cercanía")
	verificar(c.sectores.has("lluvia_estacion"), "la lluvia del playón es un sector")
	for capa in j.clima._capas:
		verificar(c.sectores.lluvia_estacion.raiz.is_ancestor_of(capa.nodo), "las gotas del playón van en su sector")
	ir(Vector3(0, 0, 0))
	verificar(c.activo("lluvia_estacion"), "en la estación llueve sobre el playón")

	# --- Sector: oculto, sin proceso y sin cuerpos lejos; se prende antes de llegar ---
	var zona := Rect2(200, 200, 10, 10)
	var raiz: Node3D = c.sector("prueba", zona, 20.0)
	verificar(c.sector("prueba", zona, 20.0) == raiz, "registrar dos veces devuelve la misma raíz")
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = 1 << 9
	raiz.add_child(cuerpo)
	cuerpo.position = Vector3(205, 1, 205)
	j.g.shape(cuerpo, Vector3(1, 1, 1))
	var reloj := Timer.new()
	raiz.add_child(reloj)
	ir(Vector3(0, 0, 0))
	await physics_frame
	await physics_frame
	verificar(not c.activo("prueba") and not raiz.visible, "lejos, el sector se apaga")
	verificar(not raiz.can_process(), "lejos, el sector no procesa")
	verificar(not hay_cuerpo(Vector3(205, 1, 205)), "lejos, sus cuerpos salen del espacio físico")
	ir(Vector3(205, 0, 185))
	await physics_frame
	await physics_frame
	verificar(c.activo("prueba") and raiz.visible and raiz.can_process(), "a 15 m (margen 20) se prende")
	verificar(hay_cuerpo(Vector3(205, 1, 205)), "cerca, el cuerpo vuelve")
	ir(Vector3(205, 0, 175))
	verificar(c.activo("prueba"), "a 25 m sigue prendido: histéresis")
	ir(Vector3(205, 0, 165))
	verificar(not c.activo("prueba"), "a 35 m se apaga")
	var cambios: int = c.cambios
	for i in 10:
		c.barrer()
	verificar(c.cambios == cambios, "barrer quieto no cambia nada")

	# --- Diferido: se arma una sola vez, al acercarse o al Empezar ---
	var armados := {"granja": 0, "lejana": 0}
	var armar := func(r: Node3D, id: String):
		armados[id] += 1
		var m := MeshInstance3D.new()
		m.mesh = BoxMesh.new()
		r.add_child(m)
	ir(Vector3(0, 0, 0))
	var granja: Node3D = c.diferir("granja", Rect2(300, 0, 20, 20), armar.bind("granja"), 30.0)
	c.diferir("lejana", Rect2(900, 900, 10, 10), armar.bind("lejana"), 30.0)
	verificar(armados.granja == 0 and granja.get_child_count() == 0, "lejos no se arma")
	ir(Vector3(310, 0, -55))
	verificar(armados.granja == 1 and granja.get_child_count() == 1, "se arma antes de entrar al margen")
	verificar(not c.activo("granja"), "armado pero todavía apagado")
	ir(Vector3(310, 0, -20))
	ir(Vector3(310, 0, 10))
	verificar(armados.granja == 1 and c.activo("granja"), "una sola vez")
	verificar(c.armar_pendientes() == 1 and armados.lejana == 1, "armar_pendientes arma lo que faltaba")
	verificar(c.armar_pendientes() == 0, "y después no queda nada")

	# --- Actor: sin proceso lejos, con su modo de antes cerca; la visibilidad es de la historia ---
	var caballo := Node3D.new()
	caballo.process_mode = Node.PROCESS_MODE_PAUSABLE
	j.mundo.add_child(caballo)
	caballo.position = Vector3(400, 0, 0)
	var avisos := []
	c.actor(caballo, 30.0, func(cerca: bool): avisos.append(cerca))
	ir(Vector3(0, 0, 0))
	verificar(caballo.process_mode == Node.PROCESS_MODE_DISABLED and not c.cerca(caballo), "actor lejos sin proceso")
	verificar(caballo.visible, "la cercanía no oculta actores")
	ir(Vector3(380, 0, 0))
	verificar(caballo.process_mode == Node.PROCESS_MODE_PAUSABLE and c.cerca(caballo), "actor cerca con su modo")
	verificar(avisos == [false, true], "al_cambiar avisa cada cruce: %s" % [avisos])
	c.soltar(caballo)
	ir(Vector3(0, 0, 0))
	verificar(caballo.process_mode == Node.PROCESS_MODE_PAUSABLE, "soltado, vuelve a procesar siempre")
	var perdido := Node3D.new()
	j.mundo.add_child(perdido)
	c.actor(perdido, 10.0)
	perdido.free()
	c.barrer()
	verificar(c.actores.all(func(a): return is_instance_valid(a.nodo)), "un actor liberado sale de la lista")

	# --- Niveles de detalle ---
	var cerca := MeshInstance3D.new()
	var lejos := MeshInstance3D.new()
	j.mundo.add_child(cerca)
	j.mundo.add_child(lejos)
	Cercania.niveles(cerca, lejos, 25.0)
	verificar(cerca.visibility_range_end == 25.0 and lejos.visibility_range_begin == 25.0, "niveles cerca y lejos")
	var cartel := Node3D.new()
	var letra := Label3D.new()
	var marco := MeshInstance3D.new()
	marco.visibility_range_end = 80.0
	cartel.add_child(letra)
	cartel.add_child(marco)
	Cercania.detalle(cartel, 30.0)
	verificar(letra.visibility_range_end == 30.0, "detalle pone el rango")
	verificar(marco.visibility_range_end == 80.0, "detalle no pisa un rango propio")
	cartel.free()

	# --- Miradores: donde puede pararse el jugador ---
	if j.afueras:
		for id in c.miradores:
			var m: Array = c.miradores[id]
			verificar(j.afueras.dentro(m[0]) or j.interior(m[0]), "mirador %s en lo caminable" % id)

	# --- Un jugador que no sabe adónde ir: pasea al azar, a pie y en bici, entre los miradores ---
	await deambular()

	# --- El recorrido del precalentado deja todo como estaba ---
	await j.desvio.empezar(false, true)
	var luz = j.desvio.luz
	verificar(luz != null and luz.sol != null, "el desvío arma su luz")
	if luz and luz.sol:
		var sol: bool = luz.sol.visible
		var alumbrado: float = luz._alumbrado
		var lluvia: float = j.clima.intensidad
		var giro: Vector3 = j.clima._rayo.rotation
		var previa := Camera3D.new()
		j.mundo.add_child(previa)
		previa.far = 77.0
		previa.make_current()
		var lejana: Node3D = c.sectores.prueba.raiz
		await c.recorrer(previa, null, 0.0, 1.0)
		verificar(c.ultimo_recorrido >= 0 and not c.forzado, "el recorrido termina y suelta el forzado")
		verificar(
			luz.sol.visible == sol and is_equal_approx(luz._alumbrado, alumbrado), "vuelven el sol y el alumbrado"
		)
		verificar(is_equal_approx(j.clima.intensidad, lluvia), "vuelve la lluvia")
		verificar(j.clima._rayo.rotation.is_equal_approx(giro) and not j.clima._rayo.visible, "el rayo vuelve apagado")
		verificar(previa.far == 77.0 and previa.get_child_count() == 0, "la cámara previa queda como estaba")
		verificar(not lejana.visible, "lo lejano se vuelve a apagar después del recorrido")
		previa.free()
	await j.apagar_audio_de_prueba()
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		for sufijo in ["", ".dias", ".dias.tmp"]:
			var ruta: String = get_meta(clave) + sufijo
			if FileAccess.file_exists(ruta):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
	if fallos == 0:
		print("CERCANÍA OK")
	quit(fallos)


## Sin rumbo: elige al azar un mirador o un punto caminable, va (a veces en bici) y mira. En cada parada,
## todo sector cuya zona lo contiene está prendido y armado, y todo actor a menos de su radio procesa.
func deambular():
	var azar := RandomNumberGenerator.new()
	azar.seed = 31206
	var puntos: Array = c.miradores.values().map(func(m): return m[0])
	puntos.append_array([Vector3(0, 0, 2), Vector3(205, 0, 205), Vector3(310, 0, 10), Vector3(-14, 0, 2)])
	var bici = j.paseo.bici
	for paso in 60:
		var p: Vector3 = puntos[azar.randi() % puntos.size()]
		p += Vector3(azar.randf_range(-6, 6), 0, azar.randf_range(-6, 6))
		ir(p)
		if paso % 7 == 3 and not bici.montado:
			bici.position = j.nico.position + Vector3.RIGHT
			bici.subir()
		elif bici.montado and paso % 5 == 0:
			bici.bajar()
		await process_frame
		var cam: Vector3 = j.vista.get_camera_3d().global_position
		for s in c.sectores.values():
			if s.zona.has_point(Vector2(cam.x, cam.z)):
				verificar(
					s.activo and s.armado and s.raiz.visible, "parado en %s está prendido (paso %d)" % [s.id, paso]
				)
		for a in c.actores:
			if a.nodo.global_position.distance_to(cam) < a.radio:
				verificar(a.cerca and a.nodo.can_process(), "actor cercano procesa (paso %d)" % paso)
	if bici.montado:
		bici.bajar()
	ir(Vector3(0, 0, 2))
	verificar(c.activo("lluvia_estacion"), "de vuelta en la estación vuelve la lluvia del playón")
	# Lo de adentro del edificio no se dibuja desde el fondo: lo tapa la pared. Vuelve al acercarse.
	var adentro := []
	for hijo in j.objetos.get_children():
		if hijo is Node3D and c._bajo_techo(hijo.global_position):
			adentro.append_array(hijo.find_children("*", "GeometryInstance3D", true, false))
	verificar(adentro.size() > 20 and not c.sin_interior, "en la estación lo de adentro se dibuja")
	var capas := adentro.map(func(m): return m.layers)
	var visibles := adentro.map(func(m): return m.visible)
	ir(Vector3(-6, 0, 44))
	verificar(c.sin_interior, "en el claro el interior deja de dibujarse")
	verificar(adentro.all(func(m): return m.layers == 0), "las mallas de adentro quedan sin capa de dibujo")
	verificar(adentro.map(func(m): return m.visible) == visibles, "sin tocar `visible`, que es de cada sistema")
	ir(Vector3(3, 0, 22))
	verificar(c.sin_interior, "volviendo, sigue apagado hasta acercarse: histéresis")
	ir(Vector3(6, 0, 12))
	verificar(not c.sin_interior and c._apagadas.is_empty(), "cerca de la tranquerita vuelve")
	verificar(adentro.map(func(m): return m.layers) == capas, "cada malla recupera su capa")
	verificar(adentro.all(func(m): return not m.has_meta(c.CAPAS_GUARDADAS)), "y no queda marca")
	ir(Vector3(-6, 0, 44))
	c.forzar(true)
	verificar(not c.sin_interior, "el precalentado lo ve todo")
	c.forzar(false)
	ir(Vector3(0, 0, 2))
