extends SceneTree
## Luces y reflejos (luces.gd): cada nivel de calidad aplica lo suyo, el reflejo plano se prende solo
## cerca de un charco grande y en Alto, el neón parpadea y sigue a los tubos del shop.
## Con ventana también cubre los faros de la portada, que comparten el cupo del neón.
const Copy = preload("res://copy.gd")
var fallos := 0
var j
var l


func _initialize():
	call_deferred("ejecutar")


func verificar(bien: bool, detalle: String):
	if not bien:
		fallos += 1
		printerr("FALLÓ  ", detalle)


func cuadros(n: int):
	for i in n:
		await process_frame


func camara(desde: Vector3, hacia: Vector3):
	var n = j.nico
	n.position = Vector3(desde.x, 0, desde.z)
	n.velocity = Vector3.ZERO
	n.altura = desde.y
	n.cam.position = Vector3.UP * desde.y
	var rumbo: Vector3 = hacia - desde
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	while j.carga:
		await process_frame
	l = j.luces
	verificar(l != null, "turno sin luces.gd")
	if l == null:
		quit(1)
		return
	j.ui.aceptada.emit(j.ui.opciones.find(Copy.t("portada.explorar_estacion")))
	while j.carga:
		await process_frame
	await create_timer(1.0).timeout
	j.prueba = true
	j.poner_pausa(false)
	verificar(j.vista.get_camera_3d() == j.nico.cam, "la cámara de Nico no quedó al frente")

	# Lo que se arma una vez.
	verificar(l.env.tonemap_mode == Environment.TONE_MAPPER_AGX, "sin curva de tono AgX")
	verificar(l.env.glow_hdr_threshold >= 1.0, "umbral de glow bajo: brillaría todo")
	verificar(l.piso_mat != null, "sin material del playón")
	verificar("charcos_mascara" in l.piso_mat.shader.code, "el agua no entró en el sombreador del piso")
	verificar("espejo_activo" in l.piso_mat.shader.code, "sin reflejo plano en el sombreador")
	verificar(l.find_children("*", "ReflectionProbe", true, false).is_empty(), "volvieron las sondas")
	verificar(l.luces_extra.size() <= l.TOPE_LUCES, "luces de más: %d" % l.luces_extra.size())
	var omni := 0
	for n in j.mundo.find_children("*", "OmniLight3D", true, false):
		omni += 1
	verificar(omni <= l.TOPE_GLOBAL, "tope global de luces omni pasado: %d" % omni)
	verificar(l._luz_neon != null, "el neón se quedó sin luz propia")
	verificar(l.tramos.size() == 3, "tramos del neón: %d" % l.tramos.size())
	var reflejables := 0
	for n in j.mundo.find_children("*", "GeometryInstance3D", true, false):
		if n.layers & l.CAPA_ESPEJO:
			reflejables += 1
			verificar(not n.is_in_group("charcos"), "el piso del playón se refleja a sí mismo")
	verificar(reflejables > 20 and reflejables < 400, "piezas reflejables: %d" % reflejables)

	# Alto: todo prendido. Cerca de un charco grande y mirándolo, el reflejo se dibuja.
	l.calidad("alto")
	verificar(l.env.glow_enabled, "alto sin glow")
	verificar(l.luces_extra.all(func(x): return x.visible), "alto sin las luces del neón y la salida")
	verificar(l.piso_mat.get_shader_parameter("ondas") == 1.0, "alto sin gotas en los charcos")
	camara(Vector3(.3, 1.7, -4.6), Vector3(1.4, 0, -7.5))
	await cuadros(3)
	verificar(l.reflejo_activo, "alto: el charco está a la vista y no se refleja")
	verificar(l.espejo.render_target_update_mode == SubViewport.UPDATE_ALWAYS, "alto: el espejo no se dibuja")
	verificar(l.piso_mat.get_shader_parameter("espejo_activo") == 1.0, "alto: el piso no lee el espejo")
	# La cámara espejada queda abajo del piso, a la misma distancia, y sigue siendo una rotación.
	var cam: Camera3D = j.nico.cam
	var e: Camera3D = l.cam_espejo
	verificar(absf(e.global_position.y - (2.0 * l.PISO - cam.global_position.y)) < .01, "espejo a otra altura")
	verificar(absf(e.global_transform.basis.determinant() - 1.0) < .01, "la base del espejo no es una rotación")
	verificar(
		signf(e.global_transform.basis.z.y) == -signf(cam.global_transform.basis.z.y), "el espejo no mira al revés"
	)
	# Lejos (la gomería) o de espaldas al charco: el espejo se apaga.
	camara(Vector3(-14.3, 1.7, 1.9), Vector3(-13.6, 1.2, 7.6))
	await cuadros(3)
	verificar(not l.reflejo_activo, "lejos del charco el espejo sigue prendido")
	verificar(l.espejo.render_target_update_mode == SubViewport.UPDATE_DISABLED, "lejos el espejo sigue dibujando")
	camara(Vector3(.3, 1.7, -4.6), Vector3(0, 1.4, 4))
	await cuadros(3)
	verificar(not l.reflejo_activo, "de espaldas al charco el espejo sigue prendido")
	# Desde la caja el charco queda a más de DIST_ESPEJO: el shop no paga el reflejo.
	camara(Vector3(-.2, 1.7, 4.2), Vector3(0, 1.0, -4))
	await cuadros(3)
	verificar(not l.reflejo_activo, "desde la caja se dibuja el espejo")

	# El refresco del monitor proyectaba manchas de luz sobre el km 662.
	# El reloj se reinicia incluso cuando se omite el dibujo. Comprobar la orden efectiva al
	# viewport antes de que el render consuma UPDATE_ONCE, tanto de espaldas como desde la caja.
	if j.local._crt:
		camara(Vector3(-7.91, 1.69, -15.55), Vector3(-7, 1.39, -17))
		var crt: SubViewport = j.local._crt
		crt.render_target_update_mode = SubViewport.UPDATE_DISABLED
		for i in 3:
			j.local._process(1.0 / j.local.CUADROS_CAMARA)
			verificar(crt.render_target_update_mode == SubViewport.UPDATE_DISABLED, "el monitor dibuja en el km 662")
		camara(Vector3(-.35, 1.7, 3.5), j.historia.MONITOR)
		j.local._process(1.0 / j.local.CUADROS_CAMARA)
		verificar(
			crt.render_target_update_mode == SubViewport.UPDATE_ONCE, "el monitor no volvió al regresar a la caja"
		)

	# Medio: glow, charcos con gotas, sin reflejo plano aunque se mire el charco.
	l.calidad("medio")
	camara(Vector3(.3, 1.7, -4.6), Vector3(1.4, 0, -7.5))
	await cuadros(3)
	verificar(l.env.glow_enabled, "medio sin glow")
	verificar(not l.reflejo_activo, "medio con reflejo plano")
	verificar(l.espejo.render_target_update_mode == SubViewport.UPDATE_DISABLED, "medio: el espejo dibuja")
	verificar(l.piso_mat.get_shader_parameter("espejo_activo") == 0.0, "medio: el piso lee el espejo")
	verificar(l.piso_mat.get_shader_parameter("ondas") == 1.0, "medio sin gotas")

	# Bajo: sin glow, sin reflejo, sin gotas y sin las luces de color agregadas.
	l.calidad("bajo")
	await cuadros(3)
	verificar(not l.env.glow_enabled, "bajo con glow")
	verificar(l.luces_extra.all(func(x): return not x.visible), "bajo con luces agregadas")
	verificar(not l.reflejo_activo, "bajo con reflejo plano")
	verificar(l.piso_mat.get_shader_parameter("ondas") == 0.0, "bajo con gotas")
	verificar(l.vidrio_mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED, "bajo: el vidrio sigue con brillo")

	# Los nombres del selector («Alta», «Media», «Baja») también valen; uno desconocido no cambia nada.
	l.calidad("Alta")
	verificar(l.nivel == "alto", "«Alta» no es alto")
	l.calidad("ultra")
	verificar(l.nivel == "alto", "una calidad desconocida cambió el nivel")
	verificar(l.vidrio_mat.shading_mode == BaseMaterial3D.SHADING_MODE_PER_PIXEL, "alto: el vidrio sin brillo")

	# El marco de tubo debe verse completo desde afuera, sin que lo muerda el revoque.
	var bordes: Array = j.edificio.VIDRIO_NEON
	for tubo in l.tramos[1][0].get_children():
		var caja: AABB = tubo.global_transform * tubo.get_aabb()
		verificar(caja.position.x > bordes[0] + .07 and caja.end.x < bordes[1] - .07, "neón fuera del vidrio")
	# Neón: el tramo del horario chisporrotea solo y vuelve; con los tubos del shop cortados se apaga.
	l.set_process(false)
	l._prox_parpadeo = 0.0
	var vio_apagado := false
	for i in 40:
		l._neon_paso(.05)
		if not l._tramo_actual():
			vio_apagado = true
	verificar(vio_apagado, "el neón no parpadeó")
	l._neon_paso(3.0)
	l._neon_paso(.05)
	verificar(l._tramo_actual(), "el tramo quedó apagado después del parpadeo")
	verificar(l._prox_parpadeo > 20.0, "el próximo parpadeo es demasiado pronto")
	var focos: Array = j.edificio.luces_shop
	var antes: Array = focos.map(func(f): return f.light_energy)
	for f in focos:
		f.light_energy = .05
	l._neon_paso(.05)
	verificar(l.tramos.all(func(t): return not t[0].get_meta("prendido", true)), "corte de luz y el neón sigue")
	verificar(l._luz_neon != null and not l._luz_neon.visible, "corte de luz y la luz del neón sigue")
	for i in focos.size():
		focos[i].light_energy = antes[i]
	l._neon_paso(.05)
	verificar(l.tramos.all(func(t): return t[0].get_meta("prendido", true)), "volvió la luz y el neón no")
	l.set_process(true)

	await j.apagar_audio_de_prueba()
	print("LUCES | fallos ", fallos)
	quit(0 if fallos == 0 else 1)
