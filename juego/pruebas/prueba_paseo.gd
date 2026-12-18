extends SceneTree
## Del pedido de Laura a la foto. Con ventana comprueba también el revelado y guarda /tmp/paseo_*.
var j
var p
var fallos := 0


func _initialize():
	for k in [&"tn_partida", &"tn_ritmo", &"tn_archivo_ajustes"]:
		set_meta(k, "user://paseo_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("probar")


func verificar(ok: bool, mensaje: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", mensaje)


func vista(desde: Vector3, hacia: Vector3):
	j.nico.position = desde
	j.nico.velocity = Vector3.ZERO
	j.nico.cam.position.y = 1.7
	var d: Vector3 = hacia - j.nico.cam.global_position
	j.nico.rotation.y = atan2(-d.x, -d.z)
	j.nico.cam.rotation = Vector3(atan2(d.y, Vector2(d.x, d.z).length()), 0, 0)
	await physics_frame
	await physics_frame
	await process_frame
	await process_frame


func tecla(k: Key):
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = true
	j._input(e)
	e.pressed = false
	j._input(e)


func usar(id: String):
	j.blanco = j.nico.apuntar()
	var elegido: String = str(j.blanco.get_meta("id", "")) if j.blanco else ""
	verificar(elegido == id, "rayo a " + id + " encontró " + elegido)
	if elegido == id:
		tecla(KEY_E)


func contestar(id: String, opcion := 0):
	verificar(j.ui.modo == "dialogo" and j.historia.pendiente == id, "falta diálogo " + id)
	if j.ui.modo == "dialogo" and opcion < j.ui.opciones.size():
		j.ui.completar()
		j.ui.aceptada.emit(opcion)
	await process_frame
	await process_frame


func captura(nombre: String):
	if DisplayServer.get_name() == "headless":
		return
	for i in 4:
		await process_frame
		RenderingServer.force_draw(false)
	root.get_texture().get_image().save_png("/tmp/paseo_" + nombre + ".png")


func bolsillo(k: Key):
	tecla(KEY_I)
	verificar(j.lectura == "bolsillos", "I abre los bolsillos")
	tecla(k)
	verificar(j.lectura == "", "vuelve a jugar al usar el bolsillo")


func clic_bolso(pos: Vector2):
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = pos
	j._input(e)
	e.pressed = false
	j._input(e)


func inventario():
	await vista(Vector3(.88, 0, 3.36), Vector3(.88, 1.7, 1))
	var vista_bolso = p.inventario_ui
	tecla(KEY_I)
	await captura("vacio")
	clic_bolso(vista_bolso.position + vista_bolso.ZONAS[0].get_center())
	verificar(j.lectura == "bolsillos" and vista_bolso.aviso != "", "un bolsillo vacío no cierra la vista")
	tecla(KEY_RIGHT)
	verificar(vista_bolso.elegido == 1, "seleccionar con flechas")
	j.poner_pausa(true)
	j.poner_pausa(false)
	verificar(
		j.lectura == "bolsillos" and Input.mouse_mode in [Input.MOUSE_MODE_VISIBLE, Input.MOUSE_MODE_HIDDEN],
		"pausa conserva inventario"
	)
	clic_bolso(vista_bolso.position + vista_bolso.salir.get_center())
	verificar(j.lectura == "" and not vista_bolso.visible and j.hud.volver.visible, "cerrar con clic")
	j.objetos.agarrar(j.mate.mate)
	tecla(KEY_I)
	tecla(KEY_1)
	verificar(j.lectura == "bolsillos" and j.objetos.mano == j.mate.mate and not p.bolsillos[0], "no guarda el mate")
	tecla(KEY_ESCAPE)
	j.objetos.soltar(false)
	j.objetos.reponer(j.mate.mate)
	var elegidos: Array[RigidBody3D] = []
	for b in j.objetos.lista:
		if b.get_meta("id") in ["encendedor", "encendedor2"] and p.chico(b):
			elegidos.append(b)
	verificar(elegidos.size() == 2, "faltan encendedores")
	if elegidos.size() != 2:
		return
	for i in 2:
		var b := elegidos[i]
		j.objetos.agarrar(b)
		bolsillo(KEY_1 if i == 0 else KEY_2)
		verificar(p.bolsillos[i] == b and not j.objetos.mano, "guardar en el bolsillo %d" % i)
		verificar(not b.visible and b.freeze and b.collision_layer == 0, "el contenido sigue en la mesa")
	var datos: Dictionary = p.guardar()
	verificar(datos.ids == [elegidos[0].get_meta("id"), elegidos[1].get_meta("id")], "persisten ambos objetos")
	bolsillo(KEY_2)
	verificar(j.objetos.mano == elegidos[1] and not p.bolsillos[1], "recuperar del segundo")
	tecla(KEY_I)
	await captura("cambiar")
	clic_bolso(vista_bolso.position + vista_bolso.ZONAS[0].get_center())
	verificar(
		j.objetos.mano == elegidos[0] and p.bolsillos[0] == elegidos[1] and j.lectura == "", "intercambio con clic"
	)
	tecla(KEY_I)
	tecla(KEY_LEFT)
	tecla(KEY_ENTER)
	verificar(j.objetos.mano == elegidos[1] and p.bolsillos[0] == elegidos[0], "intercambio con teclado")
	tecla(KEY_Q)
	await physics_frame
	await physics_frame
	bolsillo(KEY_1)
	verificar(j.objetos.mano == elegidos[0] and not p.bolsillos[0], "recuperar del primero")
	tecla(KEY_Q)
	await physics_frame
	await physics_frame
	p.restaurar(datos)
	verificar(p.bolsillos == elegidos and not elegidos[1].visible, "reponer objetos al cargar")


func llamada():
	await vista(Vector3(1.18, 0, 3.22), j.historia.FIJO)
	p.paso(23.0)
	verificar(not p.atiende(), "llamada anticipada")
	p.paso(1.1)
	verificar(p.atiende() and p.timbres == 1, "no sonó el fijo")
	j.historia.llama = "ocupado"
	verificar(not p.atiende(), "pisa una llamada de la historia")
	j.historia.llama = ""
	usar("fijo")
	await contestar("paseo_llamada", 1)
	verificar(p.estado == "manana" and j.ui.modo == "" and p.sobre.visible, "rechazar bloqueó la partida")
	p.restaurar({"estado": "llama"})
	usar("fijo")
	await contestar("paseo_llamada")
	await contestar("paseo_direccion")
	verificar(p.estado == "pedido" and j.ui.modo == "", "aceptar el pedido")
	# El paquete de yerba solía ocultar el sobre si Nico venía desde el mate.
	for x in [1.18, .66]:
		await vista(Vector3(x, 0, 3.14), p.sobre.global_position)
		var blanco = j.nico.apuntar()
		verificar(blanco == p.zona, "sobre tapado desde x=%s" % x)
	await vista(Vector3(p.sobre.position.x, 0, 3.14), p.sobre.global_position)
	await captura("sobre")
	usar("sobre_fotos")
	verificar(p.estado == "llevando" and not p.sobre.visible and p.zona.collision_layer == 0, "retirar sobre")
	verificar(p.guardar().estado == "llevando", "no guarda el encargo en curso")


func pedalear():
	var bici = p.bici
	await vista(Vector3(3.43, 0, -6.1), bici.area.global_position)
	usar("bici")
	verificar(bici.montado and is_equal_approx(j.nico.velocidad_bici, 6.5) and bici.luz.visible, "subir con luz")
	tecla(KEY_SPACE)
	verificar(not bici.luz.visible, "apagar faro")
	tecla(KEY_SPACE)
	verificar(bici.luz.visible, "prender faro")
	tecla(KEY_I)
	tecla(KEY_1)
	verificar(j.lectura == "bolsillos" and p.inventario_ui.aviso != "", "explica bajar de la bici")
	tecla(KEY_ESCAPE)
	verificar(not j.objetos.mano and p.bolsillos[0] != null, "sacó un objeto al pedalear")
	for i in 60:
		await physics_frame
		j.nico.caminar(1.0 / 60)
		p.paso(1.0 / 60)
	j.nico.rotation.y = 0.0
	j.nico.cam.rotation.x = -.32
	var desde: Vector3 = j.nico.position
	var w := InputEventKey.new()
	w.physical_keycode = KEY_W
	w.keycode = KEY_W
	w.pressed = true
	Input.parse_input_event(w.duplicate())
	for i in 60:
		await physics_frame
		j.nico.caminar(1.0 / 60)
		p.paso(1.0 / 60)
	w.pressed = false
	Input.parse_input_event(w.duplicate())
	verificar(bici.montado and j.nico.position.z < desde.z - .7, "la bici no avanzó con W")
	verificar(absf(bici.ruedas[0].rotation.x) > .03 and absf(bici.pedales.rotation.x) > .03, "ruedas o pedales quietos")
	var reloj: float = j.historia.reloj
	j.historia.avanzar(200.0)
	verificar(j.historia.reloj == reloj, "el reloj no espera al ciclista")
	await captura("faro")
	# Soltar W deja rodar las ruedas sin mover los pedales. Una frenada corta
	# detiene la bici sin que arranque marcha atrás.
	var angulo: float = bici.pedales.rotation.x
	await physics_frame
	j.nico.caminar(1. / 60.)
	p.paso(1. / 60.)
	verificar(is_equal_approx(angulo, bici.pedales.rotation.x) and j.nico.velocity.z < 0., "rueda libre")
	for i in 36:
		await physics_frame
		j.nico._desplazar(1. / 60., Vector3.BACK, 0.)
		p.paso(1. / 60.)
	verificar(absf(j.nico.velocity.z) < .01, "frenar sin retroceder")
	for i in 12:
		await physics_frame
		j.nico._desplazar(1. / 60., Vector3.RIGHT, 0.)
		p.paso(1. / 60.)
	verificar(bici._direccion.rotation.y < -.2 and absf(j.nico.rotation.y) < .01, "doblar el manubrio en parado")
	j.nico.centrar_bici()
	if DisplayServer.get_name() == "headless":
		# Pedalear por la banquina sin saltos. El viejo tope lateral cortaba el camino
		# en x=18 y obligaba a invadir el carril de los camiones.
		w.pressed = true
		Input.parse_input_event(w.duplicate())
		for destino in [
			Vector2(1, -7.4), Vector2(1, -17.94), Vector2(50.4, -17.94), Vector2(50.4, 60.8), Vector2(46.5, 60.8)
		]:
			j.nico.velocity = Vector3.ZERO
			for i in 1200:
				var pos: Vector3 = j.nico.position
				var d: Vector2 = destino - Vector2(pos.x, pos.z)
				if d.length() < .15:
					break
				j.nico.rotation.y = atan2(-d.x, -d.y)
				await physics_frame
				j.nico.caminar(1.0 / 60)
				p.paso(1.0 / 60)
				if i == 1199:
					verificar(false, "se trabó la bici en %s camino a %s" % [pos, destino])
			verificar(bici.montado, "se bajó sola camino al kiosco")
		w.pressed = false
		Input.parse_input_event(w.duplicate())
	tecla(KEY_E)
	verificar(not bici.montado and not bici.luz.visible and is_zero_approx(j.nico.velocidad_bici), "bajar y apagar")
	verificar(
		bici.area.collision_layer == 2 and bici.position.distance_to(j.nico.position) > .6, "bici mal estacionada"
	)


func entregar():
	await vista(Vector3(46.55, 0, 60.8), j.vecinos.KIOSCO + Vector3.UP * 1.44)
	verificar(p.fuera(), "El Tala fuera de la estación")
	usar("vec_kiosquera")
	await contestar("paseo_entrega")
	await contestar("paseo_revelado")
	verificar(p.estado == "entregado" and j.ui.modo == "" and j.vecinos._foto, "entregar sin dejar abierto el diálogo")
	tecla(KEY_0)
	verificar(j.lectura == "bolsillos", "atajo alternativo de inventario")
	clic_bolso(p.inventario_ui.ZONAS[2].get_center())
	verificar(j.lectura == "foto", "ver la foto en el tercer espacio")
	await captura("foto")
	if DisplayServer.get_name() != "headless":
		verificar(p.foto != null and j.hud.video.visible and j.hud.video.texture == p.foto, "no reveló la foto")
		if p.foto:
			var imagen: Image = p.foto.get_image()
			verificar(imagen.get_size() == Vector2i(384, 288) and not imagen.is_empty(), "formato de foto")
			var oscuro := 1.0
			var claro := 0.0
			for x in range(0, imagen.get_width(), 12):
				for y in range(0, imagen.get_height(), 12):
					var brillo := imagen.get_pixel(x, y).get_luminance()
					oscuro = minf(oscuro, brillo)
					claro = maxf(claro, brillo)
			verificar(claro - oscuro > .15, "foto uniforme o negra")
			imagen.save_png("/tmp/paseo_negativo.png")
	tecla(KEY_ESCAPE)
	verificar(j.lectura == "" and not j.pausa, "cerrar foto")
	var copia = p.foto
	tecla(KEY_I)
	tecla(KEY_3)
	verificar(j.lectura == "foto" and copia == p.foto, "volver a consultar la misma foto")
	tecla(KEY_E)
	await vista(Vector3(.88, 0, 3.36), j.historia.FIJO)
	p.paso(.01)
	verificar(p.regreso and p.guardar().regreso, "Nico vuelve al turno")


func probar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	j.prueba = true
	j.historia.jugar()
	j.poner_pausa(false)
	p = j.paseo
	await inventario()
	if DisplayServer.get_name() != "headless":
		var prev: Array = p.bolsillos.duplicate()
		var escala: float = j.hud.escala
		for par in [["atado", "lata5"], ["alfajor0", "chicles4"]]:
			for objeto in j.objetos.lista:
				var indice: int = par.find(objeto.get_meta("id"))
				if indice >= 0:
					p.bolsillos[indice] = objeto
			j.hud.escala = 1.35
			tecla(KEY_I)
			await captura(par[0])
			tecla(KEY_ESCAPE)
		j.hud.escala = escala
		p.bolsillos.assign(prev)
	await llamada()
	tecla(KEY_I)
	await captura("encargo")
	tecla(KEY_I)
	for tarea in ["basura", "reponer", "trapear"]:
		j.tareas.resolver(tarea)
	await pedalear()
	await entregar()
	j.objetos.reiniciar()
	verificar(p.bolsillos == [null, null], "el reinicio deja copias en los bolsillos")
	await j.apagar_audio_de_prueba()
	for k in [&"tn_partida", &"tn_ritmo", &"tn_archivo_ajustes"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(get_meta(k)))
	print("PASEO | fallos ", fallos)
	quit(int(fallos > 0))
