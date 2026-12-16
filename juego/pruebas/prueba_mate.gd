extends SceneTree
## El mate que no se traba: bombilla, tapada, préstamo, vuelcos, rescates, giro en la mano y la pava que hierve.
## Desde la 0.7 también se toma de verdad: sorbos, agua que baja, yerba que se lava, armar otro y guardado.
## En la 0.8.3 el sorbo se anima: sube a la boca, se sostiene, baja, se corta suave y la cámara vuelve.
var fallos := 0
var j
var o
var m


func _initialize():
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle)


func tecla(k: Key, apretada := true, shift := false):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = apretada
	e.shift_pressed = shift
	j._input(e)


func rueda(arriba: bool, shift: bool):
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_WHEEL_UP if arriba else MOUSE_BUTTON_WHEEL_DOWN
	e.pressed = true
	e.shift_pressed = shift
	j._input(e)


func boton(b: MouseButton, apretado: bool):
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = apretado
	j._input(e)


func cuadros(n: int):
	for i in n:
		await physics_frame


func segundos(t: float):
	await create_timer(t).timeout


func mirar(desde: Vector3, hacia: Vector3):
	var n = j.nico
	n.position = desde
	n.velocity = Vector3.ZERO
	var rumbo: Vector3 = hacia - (desde + Vector3.UP * n.altura)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	await cuadros(2)
	j.blanco = n.apuntar(o.mano)


func area(id: String) -> Area3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id") == id:
			return a
	return null


func inclinacion(b: Node3D) -> float:
	return rad_to_deg(b.global_basis.y.angle_to(Vector3.UP))


func rumbo(b: Node3D) -> float:
	return o._yaw(b.global_basis)


func de_nuevo():
	o.reiniciar()
	m.reiniciar()
	await cuadros(4)


func suena(id: String) -> bool:
	for n in j.sonido.get_children():
		if n is AudioStreamPlayer3D and n.playing and n.stream and n.stream.resource_path.ends_with(id + ".wav"):
			return true
	return false


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	o = j.objetos
	m = j.mate
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await segundos(2.2)

	# Al empezar nada está perdido ni metido en un mueble.
	for b in [m.mate, m.termo, m.yerba, m.pava]:
		verificar(not m._dentro(b), "%s no arranca dentro de un mueble" % o.nombre(b))

	# Bug: vaciar en el tacho tiraba la bombilla al hueco entre la mesada y el tacho, fuera de alcance.
	await mirar(Vector3(.37, .02, 3.25), m.mate.global_position)
	j.usar(m.mate)
	await mirar(Vector3(2.62, .02, 3.75), m.TACHO + Vector3.UP * .5)
	tecla(KEY_E)
	verificar(not m.cargado and m.bombilla.visible, "vaciar deja la bombilla suelta")
	await segundos(1.2)
	verificar(
		m.bombilla.global_position.y > .9, "la bombilla queda sobre la mesada (y %.2f)" % m.bombilla.global_position.y
	)
	tecla(KEY_Q)
	await cuadros(10)
	await mirar(Vector3(2.3, .02, 3.85), m.bombilla.global_position)
	verificar(j.blanco == m.bombilla, "la bombilla se alcanza desde el pasillo, vi " + str(j.blanco))
	# Con el mate en la mano también se puede poner la bombilla y echar yerba mirando el objeto.
	await de_nuevo()
	m._vaciar(m.BOMBILLA_MESADA)
	m.sucio = false
	o.agarrar(m.mate)
	verificar(m.accion(m.mate, m.yerba) == "Echar yerba", "con el mate en la mano, mirar la yerba ofrece echarla")
	m.ejecutar(m.mate, m.yerba)
	verificar(m.cargado, "echar yerba con el mate en la mano")
	verificar(
		m.accion(m.mate, m.bombilla) == "Poner la bombilla", "con el mate en la mano, mirar la bombilla ofrece ponerla"
	)
	m.ejecutar(m.mate, m.bombilla)
	verificar(m.puesta and not m.bombilla.visible and o.mano == m.mate, "poner la bombilla con el mate en la mano")
	# Cebar con la pava en el anafe siempre se ofrece; si falta algo, se explica.
	m.puesta = false
	verificar(m.accion(m.mate, m.pava) == "Cebar con la pava", "ofrecer cebar aunque falte la bombilla")
	m.puesta = true

	# Bug: destapar la bombilla no reiniciaba el movimiento y se volvía a tapar al primer giro.
	await de_nuevo()
	o.agarrar(m.mate)
	o.mirando = true
	for i in 30:
		o.rotar(Vector2(0, 20))
	verificar(m.tapada, "girar mucho tapa la bombilla")
	tecla(KEY_R)
	verificar(not m.tapada, "R destapa")
	o.rotar(Vector2(0, 20))
	verificar(not m.tapada, "un giro más no la vuelve a tapar")
	o.mirando = false

	# Cebar con la pava o el termo vacíos avisa y no ceba.
	m.pava_agua = 0.0
	m._cebar("pava")
	verificar(not m.cebado and j.hud.texto.text.contains("pileta"), "cebar con la pava vacía")
	m.termo_agua = 0.02
	m._cebar("termo")
	verificar(not m.cebado and j.hud.texto.text.contains("termo"), "cebar con el termo vacío")
	m.pava_agua = .05
	m._cebar("pava")
	verificar(m.cebado and m.pava_agua >= 0.0, "cebar con lo último de la pava (%.2f)" % m.pava_agua)

	# Bug: el mate prestado volvía sin bombilla pero ofrecía Tomar, y caía al piso.
	await de_nuevo()
	await mirar(Vector3(.37, .02, 3.25), m.mate.global_position)
	o.agarrar(m.mate)
	m.cebado = true
	m._prestar()
	verificar(not m.mate.visible and o.mano == null, "prestar el mate")
	await segundos(7.4)
	verificar(m.mate.visible and o.mano == m.mate, "me devuelve el mate en la mano")
	verificar(
		m.bombilla.visible and m.bombilla.global_position.distance_to(m.LAVABO) < .4, "la bombilla aparece en el baño"
	)
	verificar(m.uso(m.mate) != "Tomar", "sin bombilla no ofrece tomar")
	tecla(KEY_R)
	verificar(m.cebado, "R sin bombilla no toma")
	await mirar(Vector3(.37, .02, 3.25), Vector3(.37, .98, 2.3))
	tecla(KEY_Q)
	await segundos(.8)
	await mirar(Vector3(10.3, .02, -2.3), m.bombilla.global_position)
	verificar(
		j.blanco == m.bombilla,
		"la bombilla del baño se alcanza, vi " + str(j.blanco) + " en " + str(m.bombilla.global_position)
	)
	o.agarrar(m.bombilla)
	m.ejecutar(m.bombilla, m.mate)
	verificar(m.puesta and m.cebado, "poner la bombilla al mate devuelto: " + m.resumen() + " " + j.hud.texto.text)
	o.agarrar(m.mate)
	verificar(m.uso(m.mate) == "Tomar", "con bombilla vuelve a ofrecer tomar")
	# Bug: reiniciar con el mate prestado lo dejaba sin colisión ni física.
	m._prestar()
	m.reiniciar()
	await cuadros(3)
	verificar(
		m.mate.visible and m.mate.collision_layer == o.CAPA and not m.mate.freeze and not m.prestado,
		"reiniciar con el mate prestado"
	)
	await segundos(7.4)
	verificar(o.mano != m.mate, "el préstamo cortado no devuelve otro mate")

	# Bug: Q después de girarlo dejaba el mate acostado y rodaba del mostrador.
	await de_nuevo()
	await mirar(Vector3(.37, .02, 3.25), m.mate.global_position)
	tecla(KEY_E)
	boton(MOUSE_BUTTON_RIGHT, true)
	for i in 12:
		var mov := InputEventMouseMotion.new()
		mov.screen_relative = Vector2(14, 22)
		j._input(mov)
		await physics_frame
	boton(MOUSE_BUTTON_RIGHT, false)
	boton(MOUSE_BUTTON_RIGHT, true)
	boton(MOUSE_BUTTON_RIGHT, false)
	m.tapada = false
	await cuadros(10)
	verificar(inclinacion(m.mate) > 20.0, "girado en la mano (%.0f°)" % inclinacion(m.mate))
	await mirar(Vector3(.37, .02, 3.25), Vector3(.2, .98, 2.2))
	var antes := rumbo(m.mate)
	# Q llega en un cuadro de proceso, como en el juego, no dentro del paso de física.
	await process_frame
	tecla(KEY_Q)
	await segundos(1.0)
	verificar(inclinacion(m.mate) < 4.0, "Q deja el mate derecho (%.0f°)" % inclinacion(m.mate))
	verificar(
		m.mate.global_position.y > .98 and m.mate.global_position.z < 2.62,
		"Q lo apoya en el mostrador que miro (%s)" % str(m.mate.global_position)
	)
	verificar(absf(angle_difference(antes, rumbo(m.mate))) < .15, "Q respeta el rumbo")
	verificar(m.cargado and m.puesta, "dejarlo con cuidado no vuelca")

	# Un mate acostado no queda lleno: se vuelca y la bombilla aparece al lado.
	await de_nuevo()
	m.mate.global_transform = Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(.37, 1.05, 2.3))
	await segundos(1.2)
	verificar(not m.cargado and m.sucio, "el mate acostado se vuelca")
	verificar(
		m.bombilla.visible and m.bombilla.global_position.distance_to(m.mate.global_position) < .35,
		"la bombilla queda al lado del mate"
	)

	# La pava dejada con Q sobre el anafe queda puesta.
	await de_nuevo()
	o.agarrar(m.pava)
	await cuadros(3)
	verificar(not m.en_anafe, "levantar la pava")
	await mirar(Vector3(.95, .02, 3.6), m.ANAFE)
	m.pava.global_position = m.ANAFE + Vector3.UP * .16
	tecla(KEY_Q)
	await segundos(.8)
	verificar(m.en_anafe, "Q sobre el anafe apoya la pava")

	# Red de seguridad: lo perdido vuelve al mostrador.
	await de_nuevo()
	var inicio: Vector3 = o._inicio[m.mate].origin
	m.mate.global_position = Vector3(.37, -.6, 2.9)
	m.mate.linear_velocity = Vector3.ZERO
	await segundos(.8)
	verificar(m.mate.global_position.distance_to(inicio) < .2, "bajo el piso vuelve al mostrador")
	m.mate.global_position = Vector3(-1.0, .5, 2.13)
	m.mate.freeze = true
	await cuadros(2)
	m.mate.freeze = false
	verificar(m._dentro(m.mate), "metido en el mostrador cuenta como perdido")
	await segundos(2.4)
	verificar(
		not m._dentro(m.mate) and m.mate.global_position.y > -.1,
		"metido en un mueble no queda adentro " + str(m.mate.global_position)
	)
	m.bombilla.show()
	m.puesta = false
	m._soltar_bombilla(Vector3(1.0, -.8, 3.2))
	await segundos(.8)
	verificar(m.bombilla.global_position.y > .9, "la bombilla perdida vuelve")
	m.pava.freeze = false
	m.pava.global_position = Vector3(1.0, -.7, 3.3)
	await segundos(.8)
	verificar(m.en_anafe, "la pava perdida vuelve al anafe")

	# Bug: trabado detrás del mostrador, el mate se soltaba de golpe. Ahora vuelve a la mano.
	await de_nuevo()
	await mirar(Vector3(.37, .02, 3.25), m.mate.global_position)
	tecla(KEY_E)
	await cuadros(10)
	j.nico.rotation.y = 0.0
	j.nico.cam.rotation.x = 0.0
	m.mate.global_position = Vector3(.37, .45, 1.45)
	m.mate.linear_velocity = Vector3.ZERO
	await segundos(.8)
	verificar(o.mano == m.mate, "no se suelta trabado")
	verificar(
		m.mate.global_position.distance_to(j.nico.cam.global_position) < 1.0,
		"vuelve a la mano (%.2f m)" % m.mate.global_position.distance_to(j.nico.cam.global_position)
	)
	verificar(m.cargado, "trabado no vuelca la yerba")

	# Girar sin inspeccionar: Z y X sobre el eje vertical, Shift+Rueda de a quince grados, T endereza.
	await mirar(Vector3(.37, .02, 3.25), Vector3(.37, 1.0, 2.3))
	await cuadros(15)
	verificar(inclinacion(m.mate) < 5.0, "el mate se lleva derecho (%.0f°)" % inclinacion(m.mate))
	j.pista()
	verificar(j.hud.prompt.text.contains(j.hud.ayuda_general("inspeccionar")), "la ayuda explica cómo revisar el mate")
	o.inspeccionar(true)
	j.pista()
	verificar(
		j.hud.prompt.text.contains("Girar") and j.hud.prompt.text.contains("[T]  Enderezar"),
		"la ayuda muestra el giro: " + j.hud.prompt.text
	)
	o.inspeccionar(false)
	antes = rumbo(m.mate)
	tecla(KEY_Z)
	await segundos(.5)
	tecla(KEY_Z, false)
	await cuadros(15)
	var giro := angle_difference(antes, rumbo(m.mate))
	verificar(giro > .6, "Z gira a la izquierda (%.2f rad)" % giro)
	verificar(o.girando == 0.0, "soltar Z corta el giro")
	verificar(inclinacion(m.mate) < 5.0, "girando sigue derecho")
	antes = rumbo(m.mate)
	tecla(KEY_X)
	await segundos(.3)
	tecla(KEY_X, false)
	await cuadros(15)
	verificar(angle_difference(antes, rumbo(m.mate)) < -.3, "X gira a la derecha")
	antes = rumbo(m.mate)
	rueda(true, true)
	await cuadros(15)
	verificar(absf(angle_difference(antes, rumbo(m.mate)) - PI / 12) < .05, "Shift+Rueda gira quince grados")
	var lejos: float = o.distancia
	rueda(true, false)
	verificar(o.distancia < lejos, "la rueda sola sigue acercando")
	boton(MOUSE_BUTTON_RIGHT, true)
	for i in 10:
		var mov := InputEventMouseMotion.new()
		mov.screen_relative = Vector2(0, 25)
		j._input(mov)
		await physics_frame
	boton(MOUSE_BUTTON_RIGHT, false)
	boton(MOUSE_BUTTON_RIGHT, true)
	boton(MOUSE_BUTTON_RIGHT, false)
	m.tapada = false
	await cuadros(10)
	verificar(inclinacion(m.mate) > 20.0, "inclinado con el mouse")
	tecla(KEY_T)
	await cuadros(20)
	verificar(inclinacion(m.mate) < 5.0, "T lo endereza (%.0f°)" % inclinacion(m.mate))
	await foto("mate_girando")
	tecla(KEY_Q)
	await cuadros(5)
	# El termo y la pava también conservan el rumbo al dejarlos con Q.
	for b in [m.termo, m.pava]:
		await de_nuevo()
		await mirar(Vector3(b.global_position.x, .02, b.global_position.z + .95), b.global_position)
		o.agarrar(b)
		await cuadros(8)
		tecla(KEY_X)
		await segundos(.4)
		tecla(KEY_X, false)
		await cuadros(10)
		await mirar(j.nico.position, Vector3(b.global_position.x, .95, b.global_position.z - .3))
		await cuadros(8)
		antes = rumbo(b)
		await process_frame
		tecla(KEY_Q)
		await segundos(.8)
		verificar(
			inclinacion(b) < 4.0 and absf(angle_difference(antes, rumbo(b))) < .15,
			(
				"%s queda derecho y con su rumbo (%.0f°, %.2f rad)"
				% [o.nombre(b), inclinacion(b), angle_difference(antes, rumbo(b))]
			)
		)
	# Algo que no se para conserva el giro que le di.
	await de_nuevo()
	var atado: RigidBody3D = o.lista.filter(func(b): return b.get_meta("id") == "atado")[0]
	await mirar(Vector3(1.38, .02, 2.9), atado.global_position)
	o.agarrar(atado)
	await cuadros(8)
	tecla(KEY_Z)
	await segundos(.6)
	tecla(KEY_Z, false)
	await cuadros(12)
	antes = rumbo(atado)
	tecla(KEY_Q)
	await segundos(1.0)
	verificar(
		absf(angle_difference(antes, rumbo(atado))) < .3,
		"el atado conserva el giro (%.2f rad)" % angle_difference(antes, rumbo(atado))
	)
	# La ayuda de pausa menciona el giro.
	var ayuda := false
	for n in j.hud.menu.get_children():
		if n is Label and n.text.contains("Enderezar") and n.text.contains("Girar"):
			ayuda = true
	verificar(ayuda, "la pausa explica cómo girar")

	# La pava: hierve con sonido, escupe agua, deja un charco, pierde agua y se seca.
	await de_nuevo()
	verificar(
		j.sonido.GAIN.has("pava_borbotones") and j.sonido.RADIOS.has("pava_chirrido"), "sonidos de la pava registrados"
	)
	for s in [m._hervor, m._silbido, m._borbotones, m._seca]:
		verificar(
			s.stream != null and s.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD,
			"%s carga y hace bucle" % s.stream.resource_path if s.stream else "falta un bucle de la pava"
		)
	o.agarrar(m.pava)
	await cuadros(2)
	m.ejecutar(m.pava, area("pileta"))
	m.ejecutar(m.pava, area("anafe"))
	m.ejecutar(null, area("anafe"))
	verificar(m.en_anafe and m.anafe and m.pava_agua > .99, "pava llena en el anafe prendido")
	for i in 36:
		m._physics_process(1.0)
	verificar(m.pava_temp >= 99.0, "hierve (%.0f °C)" % m.pava_temp)
	await cuadros(4)
	verificar(m._hervor.playing and m._silbido.playing and m._borbotones.playing, "hervor, silbido y borbotones suenan")
	verificar(
		m._hervor.volume_db > -15.0 and m._hervor.unit_size >= 2.0,
		"el hervor se oye desde la caja (%.0f dB)" % m._hervor.volume_db
	)
	verificar(m._gotas.emitting and m._gotas_tapa.emitting and m._vapor_fuerte.emitting, "escupe gotas y más vapor")
	verificar(m._charco != null, "aparece el charco en la mesada")
	var chico: float = m._charco.scale.x
	var agua: float = m.pava_agua
	for i in 30:
		m._physics_process(1.0)
	verificar(m._charco.scale.x > chico + .05, "el charco crece (%.2f a %.2f)" % [chico, m._charco.scale.x])
	verificar(m.pava_agua < agua - .1, "baja el agua (%.2f)" % m.pava_agua)
	verificar(absf(m._charco.global_position.y - m.MESADA_Y) < .01, "el charco está sobre la mesada")
	await mirar(Vector3(1.3, .02, 3.55), m.ANAFE + Vector3(.3, 0, 0))
	j.poner_pausa(false)
	await segundos(1.0)
	m._chirrido_t = .01
	await cuadros(3)
	verificar(suena("pava_chirrido"), "chirría el agua en el anafe")
	verificar(m._chirrido_t > 1.0, "el chirrido se repite cada un rato")
	await foto("pava_hirviendo")
	# Sacada del fuego se calma en segundos, no en minutos.
	o.agarrar(m.pava)
	await cuadros(3)
	for i in 5:
		m._physics_process(1.0)
	await cuadros(2)
	verificar(
		not m._hervor.playing and not m._borbotones.playing and not m._silbido.playing, "fuera del fuego deja de hervir"
	)
	verificar(not m._gotas.emitting, "fuera del fuego no escupe")
	m.ejecutar(m.pava, area("anafe"))
	# Se seca: otro sonido y Nico lo comenta.
	m.pava_agua = .02
	m.pava_temp = 100.0
	for i in 8:
		m._physics_process(1.0)
	await cuadros(3)
	verificar(m.secada and m.pava_agua == 0.0, "la pava se seca")
	verificar(m._seca.playing and not m._hervor.playing and not m._borbotones.playing, "la pava seca suena distinto")
	verificar(j.hud.texto.text.contains("Se secó"), "Nico comenta la pava seca: " + j.hud.texto.text)
	verificar(m.resumen().contains("seca"), "el panel muestra la pava seca")
	m.ejecutar(null, area("anafe"))
	await cuadros(3)
	verificar(not m._seca.playing, "apagar el anafe calla la pava seca")
	m.reiniciar()
	verificar(m._charco == null and not m.secada and m.derramado == 0.0, "reiniciar limpia el charco")

	await tomar_y_lavar()
	await sorbo_animado()
	await bombilla_nunca_se_pierde()
	await sms_en_pausa()

	print("Mate · fallos ", fallos)
	await j.apagar_audio_de_prueba()
	await segundos(.2)
	quit(0 if fallos == 0 else 1)


## El mate de punta a punta: se toma de a sorbos, se lava, se tira y se arma otro.
func tomar_y_lavar():
	await de_nuevo()
	verificar(
		(
			j.sonido.GAIN.has("mate_vacio")
			and j.sonido.RADIOS.has("mate_sorbo0")
			and j.sonido.canal_de("mate_sorbo0") == "Efectos"
		),
		"sonidos del mate registrados"
	)
	for id in ["mate_sorbo0", "mate_sorbo1", "mate_sorbo2", "mate_sorbo3", "mate_vacio"]:
		verificar(ResourceLoader.exists("res://sonidos/" + id + ".wav"), "existe " + id)
	# El mate de Sergio arranca armado, sin tapa: se ve la yerba y se puede tomar apenas se ceba.
	verificar(
		m.cargado and m.puesta and not m.lavado() and not m.cebado, "el mate arranca listo para cebar: " + m.resumen()
	)
	verificar(m._yerba_vis.visible and m._yerba_vis.mesh.get_surface_count() > 0, "la yerba se ve por la boca")
	var cima := -1.0
	for v in m._yerba_vis.mesh.get_faces():
		cima = maxf(cima, v.y)
	verificar(cima < .039 and cima > .03, "la montañita no tapa la boca (%.3f)" % cima)
	for c in m.mate.get_meta(&"vista_mano").get_children():
		if c is MeshInstance3D and c.mesh is CylinderMesh and c.position.y > .03 and c != m._agua_vis:
			verificar(false, "sigue habiendo una tapa sobre la boca")
	# Sin cebar, R explica y la ayuda dice qué falta.
	await mirar(Vector3(.37, .02, 3.25), m.mate.global_position)
	tecla(KEY_E)
	await cuadros(3)
	verificar(o.mano == m.mate, "agarrar el mate")
	await mirar(Vector3(.37, .02, 3.25), Vector3(.37, .6, 1.2))
	j.pista()
	verificar(j.hud.prompt.text.contains("cebalo con el termo"), "la ayuda pide cebar: " + j.hud.prompt.text)
	tecla(KEY_R)
	verificar(j.hud.texto.text.contains("vacío") and not m.cebado, "R sin agua avisa: " + j.hud.texto.text)
	# Cebar con el termo mirándolo, con la tecla de siempre.
	var termo: float = m.termo_agua
	m.termo_temp = 80.0
	await mirar(Vector3(.6, .02, 3.0), m.termo.global_position)
	verificar(
		j.blanco == m.termo and j.hud.prompt.text.contains("[E]  Cebar"),
		"mirar el termo con el mate ofrece cebar: " + j.hud.prompt.text
	)
	tecla(KEY_E)
	verificar(m.cebado and m.cebadas == 3, "cebar con el termo: " + m.resumen())
	verificar(
		m.sorbos >= 3 and m.sorbos <= 5 and m.sorbos == m.sorbos_cebada,
		"cada cebada da de 3 a 5 sorbos (%d)" % m.sorbos
	)
	verificar(m.termo_agua < termo, "el termo se gasta (%.2f)" % m.termo_agua)
	verificar(m._agua_vis.visible and m._yerba_vis.mesh.get_surface_count() == 2, "se ve el agua y la yerba mojada")
	j.pista()
	verificar(j.hud.prompt.text.contains("[R]  Tomar"), "ofrece tomar: " + j.hud.prompt.text)
	await segundos(1.5)
	var nivel: float = m._agua_y
	verificar(nivel < .033, "la yerba chupa el agua recién cebada (%.3f)" % nivel)
	# Cada sorbo suena y baja el agua, sin avisos en el medio.
	var total: int = m.sorbos
	for i in total - 1:
		j.hud.texto.text = "-"
		tecla(KEY_R)
		await hasta_fase("sostener")
		verificar(suena("mate_sorbo%d" % i), "suena el sorbo %d" % i)
		verificar(j.hud.texto.text == "-", "un sorbo del medio no llena la pantalla de avisos")
		await fin_del_sorbo()
	verificar(m.cebado and m.sorbos == 1, "queda el último sorbo")
	verificar(m._agua_y < nivel - .004, "el agua baja con los sorbos (%.3f a %.3f)" % [nivel, m._agua_y])
	tecla(KEY_R)
	await hasta_fase("sostener")
	verificar(suena("mate_vacio"), "el último sorbo suena a mate vacío")
	verificar(not m.cebado and m.sorbos == 0 and m._agua_vis.visible, "en el último sorbo el agua se ve hasta bajarlo")
	await fin_del_sorbo()
	await cuadros(2)
	verificar(not m.cebado and m.sorbos == 0 and not m._agua_vis.visible, "el mate quedó vacío")
	verificar(m.uso(m.mate) == "", "vacío no ofrece tomar")
	await segundos(1.6)
	# Se lava: cebada tras cebada el verde se apaga y Nico lo dice.
	var verde: Color = m._mat_seca.albedo_color
	m.termo_agua = 1.0
	while m.cebadas < m.LAVADO:
		m.ejecutar(m.mate, m.termo)
		verificar(m.cebado, "cebar la cebada %d" % m.cebadas)
		while m.cebado:
			m.usar(m.mate)
			o.terminar_sorbo()
	verificar(m.lavado() and j.hud.texto.text.contains("Está lavado"), "Nico dice que está lavado: " + j.hud.texto.text)
	var lavada: Color = m._mat_seca.albedo_color
	verificar(
		lavada.s < verde.s - .2 and lavada.r > verde.r,
		"la yerba lavada pierde el verde (%s a %s)" % [verde.to_html(false), lavada.to_html(false)]
	)
	verificar(m.termo_agua < 1.0 - .04 * (m.LAVADO - 4), "el termo se fue gastando (%.2f)" % m.termo_agua)
	m.ejecutar(m.mate, m.termo)
	verificar(not m.cebado and j.hud.texto.text.contains("tacho"), "lavado no se ceba: " + j.hud.texto.text)
	await mirar(Vector3(.37, .02, 3.25), Vector3(.37, .6, 1.2))
	verificar(j.hud.prompt.text.contains("Lavado"), "la ayuda pide tirar la yerba: " + j.hud.prompt.text)
	# Vaciar en el tacho, enjuagar y armar otro con yerba nueva.
	await mirar(Vector3(2.62, .02, 3.75), m.TACHO + Vector3.UP * .5)
	verificar(j.hud.prompt.text.contains("Vaciar la yerba"), "el tacho ofrece vaciar: " + j.hud.prompt.text)
	tecla(KEY_E)
	verificar(not m.cargado and m.sucio and m.cebadas == 0 and not m._yerba_vis.visible, "vaciar el mate lavado")
	await mirar(Vector3(1.95, .02, 3.75), m.PILETA + Vector3.UP * .08)
	tecla(KEY_E)
	verificar(not m.sucio, "enjuagarlo")
	m.ejecutar(m.mate, m.yerba)
	verificar(m.cargado and not m.montana, "yerba nueva")
	tecla(KEY_R)
	verificar(m.montana, "tapar y sacudir")
	m.ejecutar(m.mate, m.bombilla)
	verificar(m.puesta, "la bombilla de nuevo")
	m.ejecutar(m.mate, m.termo)
	verificar(m.cebado and m.cebadas == 1 and not m.lavado(), "el mate nuevo se ceba: " + m.resumen())
	verificar(m._mat_seca.albedo_color.s > lavada.s + .2, "la yerba nueva vuelve a ser verde")
	tecla(KEY_R)
	# Con el mate en la boca no se ceba: el sorbo termina antes de guardar y de volver a cebar.
	await fin_del_sorbo()
	# Guardado: el estado vuelve igual y el salto de hora seca el mate cebado.
	var guardado: Dictionary = m.estado()
	m.reiniciar()
	verificar(m.cebadas == 2, "reiniciar vuelve al mate de Sergio")
	m.restaurar(guardado)
	verificar(
		m.cebado and m.cebadas == 1 and m.sorbos == guardado.sorbos and m.puesta and m.montana,
		"restaurar el mate: " + m.resumen()
	)
	verificar(m._agua_vis.visible, "restaurado cebado se ve el agua")
	m.envejecer()
	verificar(
		not m.cebado and m.sorbos == 0 and m.seco and m.cebadas == 1, "pasada la hora el mate se secó: " + m.resumen()
	)
	verificar(m._yerba_vis.mesh.get_surface_count() == 1, "seca, la yerba ya no brilla")
	m.ejecutar(m.mate, m.termo)
	verificar(m.cebado and not m.seco and m.cebadas == 2, "se vuelve a cebar después del salto")
	# Bug: el anafe no se guardaba: al retomar la pava aparecía llena y fría, y Nico no lo recordaba.
	var cebado_antes: Dictionary = m.estado()
	m.pava_agua = 1.0
	m.pava_temp = 90.0
	m.anafe = true
	guardado = m.estado()
	m.reiniciar()
	m.restaurar(guardado)
	var prendido: bool = m.envejecer()
	verificar(
		prendido and absf(m.pava_agua - .5) < .01 and absf(m.pava_temp - 41.0) < .1 and not m.anafe,
		"retomar con el anafe prendido deja la pava tibia y por la mitad: " + m.resumen()
	)
	m.restaurar(cebado_antes)
	# Un mate tirado sin bombilla se retoma con la bombilla en la mesada.
	m.reiniciar()
	m._vaciar(Vector3.INF)
	m._bombilla_pendiente = false
	guardado = m.estado()
	m.reiniciar()
	m.restaurar(guardado)
	verificar(
		(
			not m.cargado
			and m.sucio
			and m.bombilla.visible
			and m.bombilla.global_position.distance_to(m.BOMBILLA_MESADA) < .2
		),
		"retomar un mate vacío deja la bombilla en la mesada"
	)
	o.soltar(false)
	m.reiniciar()
	await cuadros(3)


## Desde algún lugar donde Nico puede pararse, la mira toma la bombilla con las manos vacías.
func alcanzable(b: RigidBody3D) -> bool:
	var mundo: PhysicsDirectSpaceState3D = o.get_world_3d().direct_space_state
	var n = j.nico
	var antes: Transform3D = n.global_transform
	var cabeza: Vector3 = n.cam.rotation
	var p: Vector3 = b.global_position
	var visto := false
	for dx in range(-7, 8):
		for dz in range(-7, 8):
			var pie := Vector3(p.x + dx * .22, 0, p.z + dz * .22)
			var libre := true
			for h in [.3, .9, 1.5]:
				var q := PhysicsPointQueryParameters3D.new()
				q.position = pie + Vector3.UP * h
				q.collision_mask = 1
				if not mundo.intersect_point(q, 1).is_empty():
					libre = false
			var ojo: Vector3 = pie + Vector3.UP * n.altura
			if not libre or ojo.distance_to(p) > 2.4:
				continue
			var rumbo: Vector3 = p - ojo
			n.position = pie
			n.rotation.y = atan2(-rumbo.x, -rumbo.z)
			n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
			if n.apuntar() == b:
				visto = true
				break
		if visto:
			break
	n.global_transform = antes
	n.cam.rotation = cabeza
	return visto


## Suelta, la bombilla descansa sobre algo: un poco más gruesa, toca lo que tiene abajo o al lado.
func apoyada(b: RigidBody3D) -> bool:
	var consulta := PhysicsShapeQueryParameters3D.new()
	var forma := BoxShape3D.new()
	forma.size = Vector3(.012, .012, .2) + Vector3.ONE * .006
	consulta.shape = forma
	consulta.transform = b.global_transform
	consulta.collision_mask = 1 | o.CAPA
	consulta.exclude = [b.get_rid()]
	return not o.get_world_3d().direct_space_state.intersect_shape(consulta, 1).is_empty()


## La bombilla está en un solo lugar: puesta en el mate (oculta y sin física), en la mano, o suelta,
## a la vista, con colisión y al alcance de la mira desde algún lado.
func bombilla_bien(detalle: String):
	var b: RigidBody3D = m.bombilla
	var ok := false
	if m.puesta:
		ok = not b.visible and b.freeze and b.collision_layer == 0 and m._bombilla_vis.visible and o.mano != b
	elif o.mano == b:
		ok = b.visible and not m._bombilla_vis.visible
	else:
		ok = (
			b.visible
			and not b.freeze
			and b.collision_layer == o.CAPA
			and not m._bombilla_vis.visible
			and not m._bombilla_pendiente
		)
		# Lo que cayó lejos tarda un poco más en asentarse o en volver a la mesada.
		if ok and not (alcanzable(b) and apoyada(b)):
			await segundos(2.5)
			ok = b.visible and not b.freeze and b.collision_layer == o.CAPA and alcanzable(b) and apoyada(b)
	verificar(
		ok,
		(
			"la bombilla se pierde: %s · puesta %s, visible %s, capa %d, congelada %s, en la mano %s, pendiente %s, en %s"
			% [
				detalle,
				m.puesta,
				b.visible,
				b.collision_layer,
				b.freeze,
				o.mano == b,
				m._bombilla_pendiente,
				str(b.global_position.snapped(Vector3.ONE * .01))
			]
		)
	)


## Bug: "se bugueó la bombilla y desapareció". Barrido de todo lo que le puede pasar a la bombilla.
func bombilla_nunca_se_pierde():
	await de_nuevo()
	await bombilla_bien("al empezar")
	# Vaciar en el tacho, también tapada: queda en la mesada.
	m.tapada = true
	o.agarrar(m.mate)
	m.ejecutar(m.mate, area("tacho"))
	o.soltar(false)
	await segundos(1.2)
	await bombilla_bien("vaciada tapada en el tacho")
	verificar(not m.tapada, "vaciar destapa")
	# Rearmar y volcar sobre el mostrador, acostado entre el termo y la yerba.
	m.sucio = false
	m.ejecutar(m.mate, m.yerba)
	m.usar(m.mate)
	m.ejecutar(m.mate, m.bombilla)
	await bombilla_bien("puesta de nuevo")
	o.reponer(m.mate)
	m.mate.global_transform = Transform3D(
		Basis(Vector3.RIGHT, PI / 2), m.termo.global_position + Vector3(-.09, .05, .12)
	)
	await segundos(2.0)
	verificar(not m.cargado, "acostado al lado del termo se vuelca")
	await bombilla_bien("volcado entre el termo y la yerba")
	# Revolear el mate armado contra la pared y las heladeras: se vuelca al golpear y la bombilla aparece.
	for hacia in [Vector3(.37, 1.3, 1.0), Vector3(3.0, 1.0, 4.6), Vector3(-1.0, 1.6, 5.2), Vector3(.37, .2, 2.9)]:
		await de_nuevo()
		await mirar(Vector3(.37, .02, 3.25), hacia)
		o.agarrar(m.mate)
		await cuadros(4)
		o.carga = .9
		o.tirar()
		await segundos(3.5)
		await bombilla_bien("mate revoleado hacia " + str(hacia))
	# Agarrar el mate en el aire después del golpe: la bombilla no puede quedar esperando.
	await de_nuevo()
	await mirar(Vector3(.37, .02, 3.25), Vector3(.37, 1.3, 1.0))
	o.agarrar(m.mate)
	await cuadros(4)
	o.carga = .9
	o.tirar()
	for i in 45:
		await physics_frame
		if m._bombilla_pendiente:
			break
	if not m._bombilla_pendiente:
		m._vaciar(Vector3.INF)
	o.agarrar(m.mate)
	await cuadros(3)
	verificar(
		m.bombilla.visible and not m._bombilla_pendiente, "con el mate en la mano, la bombilla pendiente se suelta"
	)
	o.soltar(false)
	await segundos(2.0)
	await bombilla_bien("mate agarrado en el aire")
	# Revolear la bombilla suelta para todos lados, fuerte y suave.
	await de_nuevo()
	m._vaciar(m.BOMBILLA_MESADA)
	for k in 12:
		var rumbo := TAU * k / 12.0
		var desde := Vector3(.4 + (k % 4) * .6, .02, 3.4)
		await mirar(desde, desde + Vector3(sin(rumbo), .35 if k % 2 else -.5, cos(rumbo)) * 2.0 + Vector3.UP * 1.3)
		m.bombilla.global_position = j.nico.cam.global_position - j.nico.cam.global_basis.z * .5
		o.agarrar(m.bombilla)
		await cuadros(3)
		o.carga = .9 if k % 3 else .2
		o.tirar()
		await segundos(4.0)
		await bombilla_bien("revoleada %d" % k)
	# Soltarla donde se escondía: la pileta, el anafe con la pava, el tacho lleno y vacío, el teléfono,
	# la caja, al pie de la radio, contra la pared de la mesada y adentro del paquete de yerba.
	await de_nuevo()
	m._vaciar(m.BOMBILLA_MESADA)
	for lugar in [
		# Entre las patas, sin tocar el asiento. La mira toma la silla desde todo el pasillo.
		j.descanso.ASIENTOS.silla_caja + Vector3(.08, .025, .16),
		j.descanso.ASIENTOS.silla_afuera + Vector3.UP * .025,
		Vector3(1.95, 1.02, 4.66),
		Vector3(1.04, 1.08, 4.6),
		Vector3(2.62, .75, 4.68),
		Vector3(1.18, 1.25, 2.24),
		Vector3(-.53, 1.62, 1.98),
		Vector3(-2.45, 1.04, 2.3),
		Vector3(1.3, 1.0, 4.93),
		Vector3(.2, 1.1, 2.5)
	]:
		m.bombilla.global_transform = Transform3D(Basis.IDENTITY, lugar)
		m.bombilla.linear_velocity = Vector3.ZERO
		m.bombilla.sleeping = false
		await segundos(1.5)
		await bombilla_bien("soltada en " + str(lugar))
	var tacho: Dictionary = j.tareas.tachos.tacho
	tacho.estado = "vacio"
	j.tareas._mostrar()
	m.bombilla.global_transform = Transform3D(Basis.IDENTITY, m.TACHO + Vector3.UP * .7)
	await segundos(1.5)
	await bombilla_bien("en el tacho sin bolsa")
	tacho.estado = "lleno"
	j.tareas._mostrar()
	m.bombilla.global_transform = Transform3D(Basis.IDENTITY, m.yerba.global_position)
	await segundos(2.5)
	await bombilla_bien("metida en el paquete de yerba")
	m.bombilla.global_position = Vector3(1.0, -.8, 3.2)
	await segundos(1.0)
	await bombilla_bien("bajo el piso")
	verificar(m.bombilla.global_position.distance_to(m.BOMBILLA_MESADA) < .3, "la bombilla perdida vuelve a la mesada")
	# Estados cruzados: oculta sin estar puesta, puesta con la bombilla en la mano, objetos reiniciados solos.
	m._guardar_bombilla()
	await segundos(.8)
	await bombilla_bien("oculta y sin estar puesta")
	o.agarrar(m.bombilla)
	m.puesta = true
	m._guardar_bombilla()
	await segundos(.8)
	await bombilla_bien("puesta desde el panel con la bombilla en la mano")
	o.reiniciar()
	await segundos(.8)
	await bombilla_bien("reiniciar solo los objetos")
	# El mate prestado con una bombilla pendiente: no queda esperando un mate que no está.
	await de_nuevo()
	m._vaciar(Vector3.INF)
	m.mate.hide()
	await segundos(.8)
	await bombilla_bien("pendiente con el mate fuera de la escena")
	m.mate.show()
	await de_nuevo()
	o.agarrar(m.mate)
	m.cebado = true
	m._prestar()
	await segundos(7.4)
	await bombilla_bien("después del préstamo")
	o.soltar(false)
	# Guardado y retomado: puesta guardada con la bombilla en la mano, y suelta guardada con la bombilla puesta.
	await de_nuevo()
	var guardado: Dictionary = m.estado()
	m._vaciar(m.BOMBILLA_MESADA)
	o.agarrar(m.bombilla)
	m.restaurar(guardado)
	await cuadros(2)
	await bombilla_bien("retomar puesta con la bombilla en la mano")
	verificar(m.puesta and o.mano == null, "no quedan dos bombillas")
	m._vaciar(m.BOMBILLA_MESADA)
	guardado = m.estado()
	m.sucio = false
	m.ejecutar(m.mate, m.yerba)
	m.ejecutar(m.mate, m.bombilla)
	m.restaurar(guardado)
	await cuadros(2)
	await bombilla_bien("retomar suelta con la bombilla puesta")
	# El salto de hora con la bombilla en la mano: vuelve a la mesada.
	o.agarrar(m.bombilla)
	m.restaurar(m.estado())
	m.envejecer()
	j.historia.manos_libres()
	await segundos(1.0)
	await bombilla_bien("salto de hora con la bombilla en la mano")
	verificar(
		m.bombilla.global_position.distance_to(m.BOMBILLA_MESADA) < .3,
		"después del salto la bombilla está en la mesada"
	)
	await de_nuevo()


func hasta_fase(f: String):
	var limite := Time.get_ticks_msec() + 4000
	while o.fase != f and Time.get_ticks_msec() < limite:
		await process_frame


func fin_del_sorbo():
	var limite := Time.get_ticks_msec() + 5000
	while o.sorbiendo() and Time.get_ticks_msec() < limite:
		await process_frame
	verificar(not o.sorbiendo(), "el sorbo termina")


## La cámara volvió a donde estaba (con lo que haya girado el mouse encima).
func camara_igual(pitch: float, yaw: float, giro: float, fov: float, detalle: String):
	var c: Camera3D = j.nico.cam
	verificar(
		(
			absf(c.rotation.x - pitch) < .0001
			and absf(c.rotation.y - giro) < .0001
			and absf(j.nico.rotation.y - yaw) < .0001
		),
		(
			"%s: la cámara vuelve a su rotación (%.5f / %.5f, %.5f / %.5f)"
			% [detalle, c.rotation.x, pitch, c.rotation.y, giro]
		)
	)
	verificar(absf(c.fov - fov) < .01, "%s: el lente vuelve (%.3f / %.3f)" % [detalle, c.fov, fov])
	verificar(
		j.nico.gesto == Vector3.ZERO and j.nico._gesto_puesto == Vector3.ZERO, "%s: no queda gesto puesto" % detalle
	)


func cebado_en_la_mano():
	if o.mano != m.mate:
		o.agarrar(m.mate)
	m.termo_agua = 1.0
	m.termo_temp = 82.0
	if not m.cebado:
		m._cebar("termo")
	m.tapada = false
	m.sorbos = maxi(m.sorbos, 3)
	m.sorbos_cebada = maxi(m.sorbos_cebada, m.sorbos)


## El sorbo animado: fases con easing, sin saltos, R que no reinicia, cortes suaves y la cámara que vuelve.
func sorbo_animado():
	await de_nuevo()
	await mirar(Vector3(.37, .02, 3.25), Vector3(.37, 1.5, 0))
	m.cebadas = 0
	cebado_en_la_mano()
	await segundos(2.0)
	var c: Camera3D = j.nico.cam
	var pitch := c.rotation.x
	var yaw: float = j.nico.rotation.y
	var fov := c.fov
	# Un sorbo del medio, cuadro a cuadro.
	var quedan: int = m.sorbos
	# La pose que se dibuja, medida desde la cámara: la física mueve el cuerpo entre cuadros.
	var antes: Vector3 = c.global_transform.affine_inverse() * o._pose_mano().origin
	verificar(antes.x > .09 and antes.y < -.06 and -antes.z < .5, "el mate deja libre el centro de la vista")
	var fases: Array[String] = []
	var salto := 0.0
	var minimo_pitch := pitch
	var minimo_fov := fov
	var agua_subida := 0.0
	var agua_sostenida := 0.0
	var agua_antes: float = m._agua_y
	var maximo := 0.0
	var reinicio := false
	tecla(KEY_R)
	verificar(
		o.fase == "subir" and m.sorbos == quedan, "R empieza a subir el mate y el sorbo se cuenta recién en los labios"
	)
	var limite := Time.get_ticks_msec() + 5000
	while o.sorbiendo() and Time.get_ticks_msec() < limite:
		var fase: String = o.fase
		var t: float = o._fase_t
		await process_frame
		# El paso real del sorbo en este cuadro (headless, los cuadros no van parejos).
		var dt: float = o._fase_t - t if o.fase == fase else -1.0
		if o.fase == fase and o._fase_t < t:
			reinicio = true
		if fase == "subir" and o.fase == "subir" and m.sorbos != quedan and o._fase_t / o.SUBIDA < o.TOCA - .05:
			reinicio = true
		if fases.is_empty() or fases[-1] != o.fase:
			fases.append(o.fase)
		if not o.sorbiendo():
			break
		var ahora: Vector3 = c.global_transform.affine_inverse() * o._pose_mano().origin
		if dt > .0001:
			salto = maxf(salto, ahora.distance_to(antes) / dt)
		antes = ahora
		maximo = maxf(maximo, o.sorbo)
		minimo_pitch = minf(minimo_pitch, c.rotation.x)
		minimo_fov = minf(minimo_fov, c.fov)
		var bajo: float = agua_antes - m._agua_y
		if o.fase == "subir":
			agua_subida += bajo
		elif o.fase == "sostener":
			agua_sostenida += bajo
		agua_antes = m._agua_y
		# R a mitad del sorbo no lo reinicia ni gasta otro.
		if o.fase == "sostener" and not reinicio and m.sorbos == quedan - 1 and o._fase_t > .1 and o._fase_t < .2:
			var t0: float = o._fase_t
			tecla(KEY_R)
			reinicio = o.fase != "sostener" or o._fase_t < t0 or m.sorbos != quedan - 1
	verificar(
		fases == ["subir", "sostener", "bajar", ""] or fases == ["sostener", "bajar", ""],
		"el sorbo va por fases en orden: " + str(fases)
	)
	verificar(not reinicio and m.sorbos == quedan - 1, "R durante el sorbo no lo reinicia ni gasta otro")
	verificar(maximo > .99, "el mate llega a la boca (%.2f)" % maximo)
	verificar(salto < 3.2, "el mate no salta entre cuadros (%.2f m/s)" % salto)
	var cabeceo := rad_to_deg(pitch - minimo_pitch)
	verificar(cabeceo > 3.0 and cabeceo < 6.5, "la cámara cabecea hacia abajo (%.1f°)" % cabeceo)
	verificar(
		fov - minimo_fov > 1.0 and fov - minimo_fov < 3.2, "el lente se cierra un poco (%.1f°)" % (fov - minimo_fov)
	)
	verificar(
		agua_sostenida > .001 and agua_sostenida > agua_subida * 3.0,
		"el agua baja mientras se sostiene (subiendo %.4f, sosteniendo %.4f)" % [agua_subida, agua_sostenida]
	)
	await cuadros(3)
	camara_igual(pitch, yaw, 0.0, fov, "sorbo entero")
	var pose: Transform3D = o._pose_mano()
	verificar(o._vista.global_position.distance_to(pose.origin) < .01, "el mate vuelve a la pose de la mano")
	# El último: la frase de Nico llega al bajar, no al subir, y el tirón antes de soltar la bombilla.
	m.sorbos = 1
	j.hud.texto.text = "-"
	tecla(KEY_R)
	var tiron := false
	var aviso_en := ""
	limite = Time.get_ticks_msec() + 6000
	while o.sorbiendo() and Time.get_ticks_msec() < limite:
		var fase: String = o.fase
		await process_frame
		if o._tiron > .5:
			tiron = true
		if aviso_en == "" and j.hud.texto.text != "-":
			aviso_en = fase + ">" + o.fase
	verificar(tiron, "el último sorbo da el tirón final")
	verificar(
		aviso_en.ends_with("bajar") and not aviso_en.begins_with("subir"),
		"Nico habla al bajar el mate, no al subir (%s, %s)" % [aviso_en, j.hud.texto.text]
	)
	verificar(j.hud.texto.text.contains("amargo"), "el primero es amargo: " + j.hud.texto.text)
	await cuadros(3)
	camara_igual(pitch, yaw, 0.0, fov, "último sorbo")
	# Bug: con el mate en la boca se podía cebar con el termo. En el último sorbo ya no está cebado,
	# así que sin el arreglo la E cebaba. Ahora no ceba ni lo suelta.
	cebado_en_la_mano()
	m.sorbos = 1
	tecla(KEY_R)
	await hasta_fase("sostener")
	verificar(not m.cebado, "en el último sorbo el mate ya no está cebado")
	verificar(m.accion(o.mano, m.termo) == "", "con el mate en la boca no se ofrece cebar")
	j.blanco = m.termo
	tecla(KEY_E)
	verificar(o.mano == m.mate and not m.cebado, "con el mate en la boca la E no ceba ni lo suelta")
	await fin_del_sorbo()
	await cuadros(3)
	camara_igual(pitch, yaw, 0.0, fov, "sorbo con la E apretada")
	# Con el mouse moviéndose durante el sorbo, los gestos se suman a la mirada y no la pisan.
	cebado_en_la_mano()
	tecla(KEY_R)
	await hasta_fase("sostener")
	var mueve := InputEventMouseMotion.new()
	mueve.screen_relative = Vector2(40, -25)
	j._input(mueve)
	var mirada_yaw: float = yaw - 40 * j.nico.sensibilidad
	var mirada_pitch: float = pitch + 25 * j.nico.sensibilidad
	await fin_del_sorbo()
	await cuadros(3)
	camara_igual(mirada_pitch, mirada_yaw, 0.0, fov, "con el mouse")
	j.nico.rotation.y = yaw
	c.rotation.x = pitch
	# Cortes: soltar, cambiar de objeto, una charla y la pausa bajan el mate suave desde donde estaba.
	for corte in ["soltar", "otro", "dialogo", "pausa"]:
		# Soltado a medias puede volcarse: cada corte empieza con el mate armado.
		await de_nuevo()
		await mirar(Vector3(.37, .02, 3.25), Vector3(.37, 1.5, 0))
		cebado_en_la_mano()
		await cuadros(3)
		pitch = c.rotation.x
		var antes_sorbos: int = m.sorbos
		tecla(KEY_R)
		verificar(
			o.fase == "subir",
			"%s: R empieza el sorbo (%s, modo «%s», mano %s, %s)" % [corte, o.fase, j.ui.modo, o.mano, m.resumen()]
		)
		await hasta_fase("sostener")
		match corte:
			"soltar":
				tecla(KEY_Q)
			"otro":
				o.agarrar(m.termo)
			"dialogo":
				j.ui.dialogo("Sergio", "—", ["Dale"])
			"pausa":
				j.poner_pausa(true)
		# La charla se nota en el cuadro siguiente.
		if corte == "dialogo":
			await process_frame
		verificar(o.fase == "bajar", "%s: el sorbo se corta y baja (%s)" % [corte, o.fase])
		if corte == "pausa":
			j.poner_pausa(false)
		var previo: float = o.sorbo
		var sube := false
		limite = Time.get_ticks_msec() + 3000
		while o.sorbiendo() and Time.get_ticks_msec() < limite:
			await process_frame
			if o.sorbo > previo + .0001:
				sube = true
			previo = o.sorbo
		verificar(not o.sorbiendo() and not sube, "%s: baja de a poco hasta terminar" % corte)
		verificar(m.sorbos == antes_sorbos - 1, "%s: el sorbo cortado cuenta una sola vez" % corte)
		if corte == "dialogo":
			j.ui.limpiar()
		await cuadros(3)
		camara_igual(pitch, yaw, 0.0, fov, corte)
		if o.mano:
			o.soltar(false)
	await sorbo_sin_llegar()
	# Sin el mate en la mano (panel de desarrollo) el sorbo es instantáneo, como antes.
	await de_nuevo()
	m.termo_temp = 82.0
	m._cebar("termo")
	var sin_mano: int = m.sorbos
	m.usar(m.mate)
	verificar(not o.sorbiendo() and m.sorbos == sin_mano - 1, "sin el mate en la mano no hay animación")
	await de_nuevo()


## Cortado antes de que la bombilla toque los labios no se tomó: no gasta, no suena, Nico no dice
## nada y el mate soltado a mitad de la subida cae desde donde se veía, sin saltar al cuerpo.
func sorbo_sin_llegar():
	# El audio previo corre en tiempo real incluso con --fixed-fps. Separarlo del nuevo intento.
	var fin_audio := Time.get_ticks_msec() + 3000
	while (suena("mate_vacio") or suena("mate_sorbo0")) and Time.get_ticks_msec() < fin_audio:
		OS.delay_msec(10)
		await process_frame
	for corte in ["soltar", "dialogo", "pausa"]:
		await de_nuevo()
		await mirar(Vector3(.37, .02, 3.25), Vector3(.37, 1.5, 0))
		cebado_en_la_mano()
		# El último: cortado antes no deja el mate vacío.
		m.sorbos = 1
		m.cebadas = 1
		await cuadros(3)
		j.hud.texto.text = "-"
		tecla(KEY_R)
		var limite := Time.get_ticks_msec() + 2000
		while o.sorbo < .5 and Time.get_ticks_msec() < limite:
			await process_frame
		verificar(
			o.fase == "subir" and o._al_tocar.is_valid(),
			"%s: a mitad de la subida todavía no toca los labios (%.2f)" % [corte, o.sorbo]
		)
		var visto: Vector3 = o._vista.global_position
		match corte:
			"soltar":
				o.soltar()
			"dialogo":
				j.ui.dialogo("Sergio", "—", ["Dale"])
				await process_frame
			"pausa":
				j.poner_pausa(true)
		if corte == "soltar":
			verificar(
				m.mate.global_position.distance_to(visto) < .02,
				"soltar: el mate cae desde donde se veía (%.3f m)" % m.mate.global_position.distance_to(visto)
			)
		if corte == "pausa":
			j.poner_pausa(false)
		await fin_del_sorbo()
		await cuadros(2)
		verificar(
			m.cebado and m.sorbos == 1, "%s: el sorbo cortado antes de llegar no cuenta (%s)" % [corte, m.resumen()]
		)
		verificar(not suena("mate_vacio") and not suena("mate_sorbo0"), "%s: sin llegar a la boca no suena" % corte)
		if corte == "dialogo":
			verificar(
				j.hud.texto.text == "-" or not j.hud.texto.visible,
				"dialogo: Nico no habla encima de la charla: " + j.hud.texto.text
			)
			j.ui.limpiar()
		else:
			verificar(j.hud.texto.text == "-", "%s: Nico no dice nada sin haber tomado: %s" % [corte, j.hud.texto.text])
		if o.mano:
			o.soltar(false)
	# Cortado por una charla después de tomar el último: se tomó, pero Nico no habla encima.
	await de_nuevo()
	await mirar(Vector3(.37, .02, 3.25), Vector3(.37, 1.5, 0))
	cebado_en_la_mano()
	m.sorbos = 1
	m.cebadas = 1
	await cuadros(3)
	j.hud.texto.text = "-"
	tecla(KEY_R)
	await hasta_fase("sostener")
	verificar(not m.cebado and m.sorbos == 0, "en los labios el último ya se tomó")
	j.ui.dialogo("Sergio", "—", ["Dale"])
	await process_frame
	await fin_del_sorbo()
	verificar(j.hud.texto.text == "-", "una charla que corta el sorbo no queda tapada por Nico: " + j.hud.texto.text)
	j.ui.limpiar()
	if o.mano:
		o.soltar(false)
	await de_nuevo()


func foto(nombre: String):
	if DisplayServer.get_name() == "headless":
		return
	j.poner_pausa(false)
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/tn_mate_" + nombre + ".png")


## El SMS de Diego (y los demás avisos con demora) esperan a que se cierre la pausa.
func sms_en_pausa():
	m.diego = false
	m.cebadas = 4
	m.cebado = true
	m.sorbos = 1
	m.cebado_temp = 70.0
	m._tragar()
	j.hud.aviso("", 0.0)
	j.poner_pausa(true)
	await segundos(4.5)
	verificar(j.hud.texto.text == "", "el SMS de Diego llega con la pausa abierta: «%s»" % j.hud.texto.text)
	j.poner_pausa(false)
	await segundos(4.5)
	verificar("Diego" in j.hud.texto.text, "el SMS de Diego no llega al volver de la pausa: «%s»" % j.hud.texto.text)
