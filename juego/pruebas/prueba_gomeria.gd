extends SceneTree
## Recorre la gomería: persiana, tubo, libro de trabajos y los cambios de las 03:12.
## Ejecutar con --headless --script res://pruebas/prueba_gomeria.gd
var fallos := 0
var j
var gm
var areas := {}


func _initialize():
	call_deferred("ejecutar")


func verificar(bien: bool, detalle: String):
	if not bien:
		fallos += 1
		printerr("FALLÓ  ", detalle)


func pararse(local: Vector3):
	j.nico.position = gm.to_global(local) + Vector3.UP * .002
	j.nico.velocity = Vector3.ZERO
	await physics_frame
	await physics_frame


func mirar(id: String) -> bool:
	var a: Area3D = areas[id]
	var desde: Vector3 = j.nico.cam.global_position
	var rumbo: Vector3 = a.global_position - desde
	j.nico.rotation.y = atan2(-rumbo.x, -rumbo.z)
	j.nico.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	await physics_frame
	var visto = j.nico.apuntar()
	verificar(visto == a, "desde " + str(j.nico.position) + " esperaba " + id + ", recibió " + str(visto))
	return visto == a


func usar(id: String):
	if await mirar(id):
		j.usar(areas[id])


# Camina en línea recta con la cápsula de Nico. Devuelve false si algo lo frena.
func caminar(local: Vector3) -> bool:
	var meta: Vector3 = gm.to_global(local)
	for i in 400:
		var falta: Vector3 = meta - j.nico.position
		falta.y = 0
		if falta.length() < .05:
			return true
		var hit = j.nico.move_and_collide(falta.limit_length(.05))
		if hit and hit.get_normal().y < .5:
			return false
	return false


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await create_timer(1.0).timeout
	j.poner_pausa(false)
	gm = j.gomeria
	for a in j.get_tree().get_nodes_in_group("interactivos"):
		var id: String = a.get_meta("id")
		if id.begins_with("gom_"):
			verificar(not areas.has(id), "id repetido " + id)
			areas[id] = a
	verificar(areas.size() == 6, "seis usos en la gomería, hay " + str(areas.size()))
	verificar(not gm.pista and not gm.abierta and not gm.encendida, "estado inicial")
	verificar(
		not gm.interior(gm.to_global(Vector3(0, 0, -3.2))) and gm.interior(gm.to_global(Vector3.ZERO)), "interior()"
	)
	verificar(j.interior(gm.to_global(Vector3(1, 0, 1))), "turno.interior() incluye la gomería")
	var frente := Vector3(gm.EJE, 0, -3.4)
	var adentro := Vector3(gm.EJE, 0, -1.0)

	# Un auto llega derecho hasta la persiana: ni topes ni postes en el acceso, y el vano queda entre sus rayas.
	var acceso: Vector2 = j.playa.ACCESO_TALLER
	var oeste: float = gm.to_global(Vector3(gm.EJE - gm.ANCHO * .5, 0, 0)).x
	var este: float = gm.to_global(Vector3(gm.EJE + gm.ANCHO * .5, 0, 0)).x
	verificar(gm.ANCHO >= 2.8 and acceso.x < oeste and acceso.y > este, "la persiana no da al acceso pintado")
	var auto := BoxShape3D.new()
	auto.size = Vector3(1.9, 1.3, 9.0)
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = auto
	consulta.collision_mask = 1
	consulta.transform.origin = Vector3((oeste + este) * .5, .8, gm.to_global(Vector3(0, 0, gm.FRENTE)).z - 4.7)
	var choques: Array = gm.get_world_3d().direct_space_state.intersect_shape(consulta)
	verificar(choques.is_empty(), "algo tapa el acceso al taller: " + str(choques))
	# Quedan las dos plazas del descanso, cada una con su tope.
	for x in [-10.8, -7.8]:
		auto.size = Vector3(1.9, .1, .4)
		consulta.transform.origin = Vector3(x, .1, 1.06)
		verificar(
			gm.get_world_3d().direct_space_state.intersect_shape(consulta).size() > 0, "falta el tope en x " + str(x)
		)

	# La persiana cerrada no deja pasar.
	await pararse(frente)
	verificar(not caminar(adentro), "la persiana cerrada no frena a Nico")
	await pararse(frente)
	verificar(areas.gom_persiana.get_meta("prompt") == "Levantar la persiana", "prompt cerrada")
	await usar("gom_persiana")
	verificar(gm.abierta, "la persiana no empezó a subir")
	await create_timer(.5).timeout
	verificar(gm._altura > .1 and gm._altura < gm.ALTO - .05, "la persiana sube de a poco (" + str(gm._altura) + ")")
	await create_timer(1.3).timeout
	verificar(is_equal_approx(gm._altura, gm.ALTO), "la persiana terminó arriba")
	verificar(areas.gom_persiana.get_meta("prompt") == "Bajar la persiana", "prompt abierta")
	await physics_frame
	verificar(caminar(adentro), "no se puede entrar con la persiana arriba")
	verificar(j.interior(j.nico.position), "adentro no cuenta como interior")

	# El auto entero pasa bajo la persiana y cabe delante del banco y las cubiertas.
	auto.size = Vector3(1.9, 1.5, 3.86)
	consulta.transform.origin = gm.to_global(Vector3(gm.EJE, .85, -.45))
	verificar(gm.get_world_3d().direct_space_state.intersect_shape(consulta).is_empty(), "carril del taller ocupado")
	consulta.motion = Vector3(0, 0, -5.0)
	var libre: float = gm.get_world_3d().direct_space_state.cast_motion(consulta)[0]
	verificar(libre == 1.0, "el auto no puede salir derecho del taller")
	# El vano está libre de punta a punta, no solo al medio.
	for lado in [-1, 1]:
		await pararse(frente + Vector3(lado * 1.05, 0, 0))
		verificar(caminar(Vector3(gm.EJE + lado * 1.05, 0, -1.7)), "el vano se traba del lado " + str(lado))

	# Tubo fluorescente.
	await pararse(Vector3(-2.6, 0, -1.6))
	await usar("gom_luz")
	verificar(gm.encendida, "el tubo no prendió")
	await create_timer(1.2).timeout
	verificar(gm._luz.light_energy > 1.0, "el tubo quedó oscuro")
	verificar(areas.gom_luz.get_meta("prompt") == "Apagar el tubo", "prompt del tubo")

	# Libro de trabajos: la pista.
	await pararse(Vector3(2.0, 0, -.15))
	await usar("gom_libro")
	verificar(gm.pista, "leer el libro no marca la pista")
	verificar(j.lectura == "gom_libro", "el libro no se abrió como papel")
	verificar("Chata de Aníbal" in j.hud.parrafo.text and not "F-100" in j.hud.parrafo.text, "texto del libro")
	j.cerrar()
	verificar(areas.gom_libro.get_meta("prompt") == "Volver a leer el libro de trabajos", "prompt del libro leído")

	# El resto de los usos responden algo.
	for datos in [
		["gom_calendario", Vector3(2.4, 0, .3)],
		["gom_compresor", Vector3(1.7, 0, -1.5)],
		["gom_rueda", Vector3(.51, 0, -.45)]
	]:
		await pararse(datos[1])
		j.hud.texto.text = ""
		await usar(datos[0])
		verificar(j.hud.texto.text != "", "sin respuesta en " + datos[0])

	# Con algo en el vano la persiana no baja encima; si cae mientras baja, vuelve a subir.
	var balde: RigidBody3D = j.objetos.lista.filter(func(b): return b.get_meta("id") == "balde")[0]
	var en_vano := func():
		balde.global_position = gm.to_global(Vector3(gm.EJE, .05, gm.FRENTE))
		balde.rotation = Vector3.ZERO
		balde.linear_velocity = Vector3.ZERO
		balde.freeze = false
	en_vano.call()
	await create_timer(1.0).timeout
	await pararse(Vector3(-2.5, 0, -1.4))
	j.hud.texto.text = ""
	await usar("gom_persiana")
	verificar(gm.abierta and j.hud.texto.text != "", "la persiana baja sobre el balde")
	await create_timer(1.6).timeout
	verificar(is_equal_approx(gm._altura, gm.ALTO), "la persiana no quedó arriba con el balde abajo")
	j.objetos.reponer(balde)
	await create_timer(.3).timeout
	await usar("gom_persiana")
	verificar(not gm.abierta, "sin el balde la persiana no empezó a bajar")
	await create_timer(.3).timeout
	en_vano.call()
	await create_timer(1.8).timeout
	verificar(gm.abierta and is_equal_approx(gm._altura, gm.ALTO), "la persiana siguió bajando sobre el balde")
	j.objetos.reponer(balde)
	await create_timer(.3).timeout

	# Lo que Nico tiene en la mano no cuenta como algo abajo, ni al pedirla ni mientras baja.
	var lata: RigidBody3D = j.objetos.lista.filter(func(b): return str(b.get_meta("id")).begins_with("lata"))[0]
	# Mirando de frente al vano, a 0,8 m: la lata queda dentro de la chapa.
	await pararse(Vector3(gm.EJE, 0, gm.FRENTE + .8))
	j.nico.rotation.y = gm.global_rotation.y
	j.nico.cam.rotation = Vector3.ZERO
	j.objetos.agarrar(lata)
	await create_timer(.4).timeout
	verificar(j.objetos.mano == lata, "no agarró la lata")
	verificar(not gm._obstruida(), "la lata en la mano tapa la persiana")
	j.hud.texto.text = ""
	j.usar(areas.gom_persiana)
	verificar(not gm.abierta and j.hud.texto.text == "", "con la lata en la mano la persiana no empezó a bajar")
	await create_timer(1.6).timeout
	verificar(is_equal_approx(gm._altura, 0.0), "con la lata en la mano la persiana volvió a subir")
	j.objetos.soltar(false)
	j.objetos.reponer(lata)
	await usar("gom_persiana")
	await create_timer(1.6).timeout
	verificar(gm.abierta and is_equal_approx(gm._altura, gm.ALTO), "la persiana no volvió a subir")

	# Bajar la persiana desde adentro, por la cadena.
	await pararse(Vector3(-2.5, 0, -1.4))
	await usar("gom_persiana")
	verificar(not gm.abierta, "la persiana no empezó a bajar")
	await create_timer(1.6).timeout
	verificar(is_equal_approx(gm._altura, 0.0), "la persiana no terminó abajo")

	# Después de las 03:12.
	await pararse(Vector3(0, 0, -5))
	gm.madrugada()
	gm.madrugada()
	await physics_frame
	verificar(gm._rastros[0].fuerza == 1.0, "faltan las huellas mojadas")
	verificar(gm.encendida, "el tubo no quedó prendido")
	verificar(is_equal_approx(gm._altura, gm.MEDIA), "la persiana no quedó a media altura")
	verificar(gm.pista, "madrugada borró la pista")
	gm.reiniciar()
	verificar(not gm.pista and gm._rastros[0].fuerza == 0.0 and not gm.encendida and gm._altura == 0.0, "reiniciar")
	print("GOMERIA | fallos ", fallos)
	await j.apagar_audio_de_prueba()
	quit(0 if fallos == 0 else 1)
