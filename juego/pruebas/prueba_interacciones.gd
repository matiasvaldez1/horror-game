extends SceneTree
## Recorre todo lo que el rayo de la vista puede apuntar: cada área tiene un prompt de verdad (nunca vacío
## ni «null»), la utilería (ut_*) se alcanza desde algún lugar donde Nico entra parado, usarla dice algo
## y no deja la mano, la lectura ni las pantallas trabadas. Después prueba las acciones reales: teclas de
## luz, canilla del baño, cadena, café de la máquina, espejo y la F-100, y que reiniciar lo deja todo como
## estaba. Ejecutar con --headless --script res://pruebas/prueba_interacciones.gd
const Copy = preload("res://copy.gd")
var fallos := 0
var j
var o
var u


## Metros de vano sin nada sólido, del piso al dintel, en el plano del muro y en el de la hoja.
func paso_libre(d: Dictionary) -> float:
	var forma := BoxShape3D.new()
	forma.size = Vector3(.01, 2.0, .2)
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = forma
	consulta.collision_mask = 1
	consulta.exclude = [j.nico.get_rid()]
	var libres := 0
	for i in int(d.ancho * 100.0):
		var p := Vector3((i + .5) * .01, 1.1, d.hoja.position.z * .5)
		consulta.transform = d.base.global_transform * Transform3D(Basis.IDENTITY, p)
		if j.edificio.get_world_3d().direct_space_state.intersect_shape(consulta, 1).is_empty():
			libres += 1
	return libres * .01


func _initialize():
	set_meta(&"tn_archivo_ajustes", "user://prueba_interacciones_%d.cfg" % OS.get_process_id())
	call_deferred("ejecutar")


func verificar(bien: bool, detalle: String):
	if not bien:
		fallos += 1
		printerr("FALLÓ  ", detalle)


func cuadros(n: int):
	for i in n:
		await physics_frame


func segundos(t: float):
	await create_timer(t).timeout


func tecla(k: Key):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j._input(e)


## Para a Nico en `desde` mirando a `hacia` y devuelve lo que apunta.
func mirar(desde: Vector3, hacia: Vector3) -> CollisionObject3D:
	var n = j.nico
	n.position = desde
	n.velocity = Vector3.ZERO
	var rumbo: Vector3 = hacia - (desde + Vector3.UP * n.altura)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	await cuadros(2)
	j.blanco = n.apuntar(o.mano)
	return j.blanco


## Nico entra parado en `p` sin tocar el escenario.
func cabe(p: Vector3) -> bool:
	var capsula := CapsuleShape3D.new()
	capsula.radius = .26
	capsula.height = 1.78
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = capsula
	q.transform = Transform3D(Basis.IDENTITY, p + Vector3.UP * .92)
	q.collision_mask = 1
	return j.nico.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func aviso() -> String:
	return str(j.hud.texto.text)


func limpiar():
	if j.lectura != "":
		j.cerrar()
	if o.mano:
		o.soltar()
	j.hud.texto.text = ""


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	o = j.objetos
	u = j.utileria
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await segundos(1.2)
	j.poner_pausa(false)
	process_frame.connect(
		func():
			if j.pausa:
				j.poner_pausa(false)
	)
	verificar(u != null and u.areas.size() > 0, "la utilería se armó")

	# 1. Inventario: todo lo que el rayo toca tiene prompt. La utilería, verbo + objeto.
	var todas: Array = get_nodes_in_group("interactivos")
	var utileria := {}
	var verbo := RegEx.create_from_string("^[A-ZÁÉÍÓÚ][a-záéíóúñ]+(r|rse)( |$)")
	for a in todas:
		var id := str(a.get_meta("id", ""))
		verificar(id != "", "área sin id: " + str(a.get_path()))
		if a.collision_layer == 0:
			continue
		var r: String = j.rotulo(a)
		verificar(r != "" and r != "null" and not "{" in r, "prompt vacío o roto: %s «%s»" % [id, r])
		if id.begins_with("ut_"):
			utileria[a] = id
			verificar(verbo.search(r) != null, "el prompt de %s no es verbo + objeto: «%s»" % [id, r])
	for id in u.TEXTOS:
		for t in u.TEXTOS[id]:
			verificar(str(t) != "" and not "{" in str(t), "texto vacío en " + id)
	var ids := {}
	for a in utileria:
		ids[utileria[a]] = true
	print("  utilería: %d áreas, %d cosas" % [utileria.size(), ids.size()])
	verificar(ids.size() >= 20, "al menos veinte cosas de utilería, hay %d" % ids.size())

	# 2. Lo suelto no queda tapado por un área de utilería: el rayo lo tiene que poder agarrar.
	for b in o.lista:
		for a in utileria:
			var caja := AABB(a.global_position - a.get_child(0).shape.size * .5, a.get_child(0).shape.size)
			if a.basis == Basis.IDENTITY and caja.grow(.05).has_point(b.global_position):
				verificar(false, "%s queda adentro del área %s" % [b.get_meta("id"), utileria[a]])

	# 3. Cada área de utilería se alcanza parado: desde algún punto cercano donde Nico entra, el rayo la elige.
	for a in utileria:
		var c: Vector3 = a.global_position
		var visto := false
		for dist in [.9, 1.3, 1.8]:
			for k in 12:
				var ang := k * TAU / 12
				var p := Vector3(c.x + cos(ang) * dist, 0.002, c.z + sin(ang) * dist)
				if not cabe(p):
					continue
				if await mirar(p, c) == a:
					visto = true
					break
			if visto:
				break
		verificar(visto, "no se alcanza %s en %s" % [utileria[a], str(c)])

	# 3a. El paso libre con la hoja abierta: lo que queda entre las jambas y el canto de la hoja.
	for fila in [["frente", 1.54], ["bano", 1.5], ["deposito", 1.6], ["servicio", 1.68]]:
		var d: Dictionary = j.edificio.puertas[fila[0]]
		j.edificio.abrir_de_una(fila[0], true)
		await physics_frame
		await physics_frame
		var ancho := paso_libre(d)
		verificar(ancho >= fila[1], "la puerta %s deja %.2f m de paso" % [fila[0], ancho])
		j.edificio.abrir_de_una(fila[0], false)
		await physics_frame
		await physics_frame
		verificar(paso_libre(d) == 0.0, "la puerta %s cierra todo el vano" % fila[0])

	# 3b. Las puertas se apuntan abiertas y cerradas, de los dos lados: la utilería no tapa la hoja corrida.
	for id in j.edificio.puertas:
		var d: Dictionary = j.edificio.puertas[id]
		for abierta in [false, true]:
			if d.abierta != abierta:
				j.edificio.mover(id, Vector3(100, 0, 100))
				await segundos(.6)
			for lado in [-1.6, 1.6]:
				var centro: Vector3 = d.area.global_position
				var p: Vector3 = d.base.to_global(Vector3(d.ancho * .5, 0, lado))
				p.y = .002
				var visto = await mirar(p, centro)
				verificar(
					visto == d.area,
					(
						"la puerta %s %s no se apunta desde %s: vi %s"
						% [
							id,
							"abierta" if abierta else "cerrada",
							str(p),
							str(visto.get_meta("id", "") if visto else "nada")
						]
					)
				)
		if d.abierta:
			j.edificio.mover(id, Vector3(100, 0, 100))
			await segundos(.6)

	# 4. Usar cada área (las de la historia en modo explorar): nada se traba ni queda a medias.
	var orden: Array = todas.duplicate()
	orden.sort_custom(func(x, y): return str(x.get_meta("id")) < str(y.get_meta("id")))
	for a in orden:
		if a.collision_layer == 0 or not is_instance_valid(a):
			continue
		var id := str(a.get_meta("id"))
		limpiar()
		j.usar(a)
		await cuadros(2)
		verificar(j.ui.modo == "", "%s deja una pantalla abierta: %s" % [id, j.ui.modo])
		verificar(not "null" in aviso(), "%s dice null" % id)
		if id.begins_with("ut_") and not id.begins_with("ut_luz"):
			verificar(aviso() != "", "%s no dice nada" % id)
		limpiar()
	# Lo que se prende o se abre se vuelve a cerrar: el anafe (con la pava hirviendo suena hasta el final) y
	# las puertas.
	if j.mate.anafe:
		for a in todas:
			if a.get_meta("id") == "anafe":
				j.usar(a)
	verificar(not j.mate.anafe, "el anafe se apaga con la misma E")
	for id in j.edificio.puertas:
		var d: Dictionary = j.edificio.puertas[id]
		if d.abierta:
			j.edificio.mover(id, Vector3(100, 0, 100))
	await segundos(.6)
	verificar(j.ui.modo == "" and j.lectura == "" and o.mano == null, "después de usar todo, Nico queda libre")
	u.reiniciar()
	await cuadros(2)

	# 5. Teclas de luz: apagan y prenden el tubo de verdad.
	for cuarto in ["bano", "deposito"]:
		var tubo: Dictionary = j.edificio.luces_cuarto[cuarto]
		var tecla_area: Area3D = u.luces[cuarto].area
		var energia: float = tubo.foco.light_energy
		verificar(
			energia > .5 and j.rotulo(tecla_area) == Copy.t("utileria.luz.apagar"),
			"la luz del %s arranca prendida" % cuarto
		)
		j.usar(tecla_area)
		verificar(
			not tubo.foco.visible and j.rotulo(tecla_area) == Copy.t("utileria.luz.prender"),
			"la tecla apaga el %s" % cuarto
		)
		verificar(aviso() != "", "la primera vez que apaga el %s, Nico dice algo" % cuarto)
		j.usar(tecla_area)
		verificar(
			tubo.foco.visible and absf(tubo.foco.light_energy - energia) < .001,
			"la tecla vuelve a prender el %s" % cuarto
		)
		verificar(tubo.tubos[0].material_override == tubo.material, "el tubo del %s vuelve a brillar" % cuarto)
		limpiar()
	# El aplique de afuera del baño va en la misma tecla.
	var afuera: Dictionary = j.edificio.luces_cuarto.bano.afuera
	u.luz("bano", false)
	verificar(not afuera.foco.visible and afuera.tubo.material_override != afuera.material, "la tecla apaga el aplique")
	u.luz("bano", true)
	verificar(
		afuera.foco.visible and afuera.foco.light_energy > .5 and afuera.tubo.material_override == afuera.material,
		"la tecla prende el aplique"
	)

	# 6. La canilla del baño: la primera vez cierra la gotera; después abre y cierra con chorro y sonido.
	var lavabo: Area3D
	for a in todas:
		if a.get_meta("id") == "lavabo":
			lavabo = a
	u.reiniciar()
	j.edificio.chorro.show()
	j.sonido.canilla.play()
	verificar(j.rotulo(lavabo) == Copy.t("mundo.accion.cerrar_canilla"), "la canilla gotea al empezar")
	j.usar(lavabo)
	verificar(
		u.canilla == "cerrada" and not j.edificio.chorro.visible and not j.sonido.canilla.playing, "cerrar la gotera"
	)
	verificar(aviso() == Copy.t("mundo.lavabo.cerre_bien_fin"), "la gotera se cierra con su frase")
	verificar(j.rotulo(lavabo) == Copy.t("utileria.lavabo.accion.abrir"), "después ofrece abrir")
	j.usar(lavabo)
	verificar(u.canilla == "abierta" and j.edificio.chorro.visible and u._chorro.playing, "abrir la canilla")
	# El chorro es un cilindro con el radio en la escala: abierto es un hilo, no un tanque.
	verificar(
		j.edificio.chorro.scale.is_equal_approx(j.edificio.CHORRO_ABIERTO),
		"el chorro abierto mide un hilo de agua: %s" % j.edificio.chorro.scale
	)
	verificar(j.rotulo(lavabo) == Copy.t("mundo.accion.cerrar_canilla"), "abierta ofrece cerrar")
	j.usar(lavabo)
	verificar(u.canilla == "cerrada" and not j.edificio.chorro.visible and not u._chorro.playing, "cerrar el chorro")
	j.usar(lavabo)
	# La historia al retomar esconde el chorro: el agua abierta se corta sola.
	j.edificio.chorro.hide()
	await cuadros(2)
	verificar(u.canilla == "cerrada" and not u._chorro.playing, "esconder el chorro corta el agua")
	limpiar()

	# 7. La cadena: suena una vez; enseguida la mochila está cargando.
	var inodoro: Area3D = u.areas.ut_inodoro[0]
	j.usar(inodoro)
	verificar(u.veces("ut_inodoro") == 1 and aviso() == u.TEXTOS.ut_inodoro[1], "tirar la cadena")
	j.usar(inodoro)
	verificar(u.veces("ut_inodoro") == 1 and aviso() == u.TEXTOS.ut_inodoro[2], "la mochila se está llenando")
	limpiar()

	# 8. El café: sale un vasito en la bandeja, se agarra, se toma con R y se tira al tacho.
	u.reiniciar()
	var cafe: Area3D
	for a in todas:
		if a.get_meta("id") == "cafe":
			cafe = a
	j.usar(cafe)
	verificar(u.vaso != null and u.vaso_lleno, "la máquina sirve un vasito")
	var servido: String = aviso()
	verificar(servido.begins_with("Me hice un café"), "el aviso del café: " + servido)
	await segundos(2.0)
	var v: RigidBody3D = u.vaso
	verificar(
		v.global_position.distance_to(u.VASO) < .12 and v.global_position.y > u.VASO.y,
		"el vasito queda en la bandeja: " + str(v.global_position)
	)
	verificar(v.sleeping or v.linear_velocity.length() < .02, "el vasito no tiembla en la bandeja")
	limpiar()
	j.usar(cafe)
	verificar(aviso() == Copy.t("utileria.cafe.ya_servido") and u.vaso == v, "con uno servido no hace otro")
	limpiar()
	# Parado delante de la estación de café (interior.gd ESTACION), del lado del salón.
	var blanco = await mirar(Vector3(3.75, .002, .72), v.global_position)
	verificar(
		blanco == v,
		"apuntar el vasito dentro de la máquina, vi " + str(blanco.get_meta("id", "") if blanco else "nada")
	)
	j.usar(v)
	verificar(o.mano == v, "agarrar el vasito")
	await cuadros(2)
	verificar(
		Copy.t("utileria.cafe.accion.tomar") in j.hud.prompt.text, "la ayuda ofrece [R] tomar: " + j.hud.prompt.text
	)
	for i in 3:
		tecla(KEY_R)
	verificar(not u.vaso_lleno and u.uso(v) == "", "tres sorbos y se termina")
	verificar(aviso() == Copy.t("utileria.cafe.vacio"), "el último sorbo lo dice")
	tecla(KEY_R)
	verificar(o.mano == v, "R con el vasito vacío no hace nada raro")
	# Con el vasito vacío en la mano, la máquina lo vuelve a llenar ahí.
	j.usar(cafe)
	verificar(u.vaso == v and u.vaso_lleno and o.mano == v, "rellenar el vasito en la mano")
	# Al tacho del shop (con bolsa) se tira.
	var tacho: Area3D
	for a in todas:
		if a.get_meta("id") == "tacho" and a is Area3D:
			tacho = a
	# El recorrido de arriba ya sacó la bolsa: se pone una nueva.
	j.tareas.tachos.tacho.estado = "nuevo"
	j.blanco = tacho
	verificar(u.accion(v, tacho) == Copy.t("utileria.cafe.accion.tirar"), "ofrecer tirar el vasito")
	var antes: int = o.lista.size()
	j._usar_con_mano(v)
	await cuadros(2)
	verificar(o.mano == null and u.vaso == null and o.lista.size() == antes - 1, "el vasito se tira")
	# Sin bolsa en el tacho, no.
	j.tareas.tachos.tacho.estado = "vacio"
	u.servir_cafe()
	verificar(u.accion(u.vaso, tacho) == "", "sin bolsa no se tira nada")
	j.tareas.tachos.tacho.estado = "nuevo"
	limpiar()

	# 9. El espejo: con las manos libres Nico se mira; a las 03:12, empañado.
	var espejo: Area3D = j.tareas._espejo_area
	verificar(j.tareas.accion(null, espejo) == Copy.t("tareas.accion.mirarse_espejo"), "mirarse al espejo")
	j.usar(espejo)
	verificar(aviso() == Copy.t("tareas.espejo.limpio"), "lo que dice el espejo limpio")
	j.tareas._espejo.show()
	verificar(j.tareas.accion(null, espejo) == Copy.t("tareas.accion.mirar_espejo_empanado"), "espejo empañado")
	j.usar(espejo)
	verificar(aviso() == Copy.t("tareas.espejo.empanado"), "lo que dice el espejo empañado")
	j.tareas._espejo.hide()
	limpiar()

	# 10. La F-100: solo se apunta mientras está en la banquina.
	var f100: Area3D = u.areas.ut_camioneta[0]
	await cuadros(2)
	verificar(f100.collision_layer == 0, "sin camioneta no hay área")
	j.tareas.camioneta.show()
	await cuadros(2)
	verificar(f100.collision_layer == 2, "con la camioneta, el área aparece")
	verificar(u._camioneta_cuerpo.collision_layer == 1, "con la camioneta, la caja es sólida")
	# Nico parado donde aparece: la caja espera a que se corra para no empujarlo.
	j.tareas.camioneta.hide()
	await cuadros(2)
	var donde_estaba: Vector3 = j.nico.position
	j.nico.position = j.tareas.camioneta.global_position + Vector3(.5, .02, .2)
	j.tareas.camioneta.show()
	await cuadros(2)
	verificar(u._camioneta_cuerpo.collision_layer == 0, "con Nico adentro de la caja, todavía no es sólida")
	j.nico.position = donde_estaba
	await cuadros(2)
	verificar(u._camioneta_cuerpo.collision_layer == 1, "con Nico afuera, la caja se vuelve sólida")
	j.tareas.camioneta.hide()
	await cuadros(2)
	verificar(u._camioneta_cuerpo.collision_layer == 0, "sin camioneta no hay caja")

	# 11. Reiniciar deja todo como lo dejó Sergio.
	u.luz("bano", false)
	u.servir_cafe()
	j.usar(lavabo)
	u.reiniciar()
	verificar(
		u.luces.bano.prendida and u.vaso == null and u.canilla == "gotea" and u.veces("ut_inodoro") == 0,
		"reiniciar la utilería"
	)

	print("Interacciones · fallos ", fallos)
	await j.apagar_audio_de_prueba()
	quit(0 if fallos == 0 else 1)
