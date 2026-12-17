extends Node3D
const Copy = preload("res://copy.gd")
const CHICOS := ["atado", "encendedor", "encendedor2", "alfajor", "chicles", "lata"]
var j
var bici = preload("res://bicicleta.gd").new()
var bolsillos: Array[RigidBody3D] = [null, null]
var estado := "pendiente"
var sobre := Node3D.new()
var zona: Area3D
var tiempo := 0.0
var timbres := 0
var regreso := false
var foto: ImageTexture
var inventario_ui = preload("res://bolsillos.gd").new()


func montar(juego):
	j = juego
	j.hud.panel.add_child(inventario_ui)
	inventario_ui.hide()
	add_child(bici)
	bici.montar(j)
	if not j.afueras:
		bici.hide()
		bici.area.collision_layer = 0
	add_child(sobre)
	# Al lado del fijo, en el tramo del mostrador que dejan libre las golosinas: amarillo fuerte sobre la
	# fórmica marrón, con la franja roja del laboratorio, para que se vea desde la puerta.
	sobre.position = Vector3(.82, 1.021, 2.2)
	sobre.rotation.y = PI / 2 - .12
	j.g.box(sobre, Vector3.ZERO, Vector3(.29, .012, .18), "#f2c014")
	j.g.box(sobre, Vector3(-.02, .008, 0), Vector3(.17, .004, .075), "#f7f0dc")
	j.g.label(sobre, Copy.t("paseo.rotulo"), Vector3(-.02, .014, 0), .142, "#26324c").rotation.x = -PI / 2
	j.g.box(sobre, Vector3(.12, .007, 0), Vector3(.026, .002, .178), "#c8321e")
	# El área es más grande que el sobre: chato sobre la fórmica, se apuntaba de casualidad.
	zona = j.g.action(sobre, Vector3(0, .05, 0), Vector3(.38, .13, .27), "sobre_fotos", Copy.t("paseo.sobre"))
	_actualizar()


func libre() -> bool:
	var h = j.historia
	return j.desvio.activo or not h.activo or h.etapa in ["turno", "tareas"] or (h.etapa == "descanso" and h.tramo == 2)


func fuera() -> bool:
	return j.afueras != null and j.afueras.afuera_del_playon(j.nico.position) > 1.0


func _actualizar():
	sobre.visible = j.afueras != null and estado in ["pendiente", "llama", "pedido", "manana"]
	zona.collision_layer = 2 if sobre.visible else 0


func paso(dt: float):
	if not j.afueras:
		return
	bici.paso(dt)
	if j.desvio.activo:
		return
	if estado == "entregado" and not regreso and not fuera():
		regreso = true
		j.hud.aviso(Copy.t("paseo.regreso"), 5)
	if not libre() or fuera() or j.historia.llama != "" or j.historia.ensayo:
		return
	if estado not in ["pendiente", "llama"] or (j.historia.activo and j.historia.etapa != "turno"):
		return
	tiempo += dt
	if tiempo < 24.0 + timbres * 5.0 or timbres >= 3 or j.nico.position.distance_to(j.historia.FIJO) > 10:
		return
	estado = "llama"
	if timbres == 0:
		j.hud.aviso(Copy.t("paseo.llama"), 4)
	j.sonido.play_fx("fijo", j.historia.FIJO)
	timbres += 1


func tecla() -> String:
	return (
		"0" if KEY_I in j.nico.teclas or KEY_I in j.nico.acciones.values() or j.nico.esquema == "WASD + IJKL" else "I"
	)


func pista(texto: String) -> String:
	if bici.montado:
		return Copy.t("paseo.bajar", {"bolso": tecla()})
	if is_instance_valid(j.blanco):
		var id: String = str(j.blanco.get_meta("id", ""))
		if id == "vec_kiosquera" and estado == "llevando":
			return j.hud.tecla("usar") + Copy.t("paseo.entregar")
		if id == "fijo" and atiende():
			return j.hud.tecla("usar") + Copy.t("paseo.atender")
	if chico(j.objetos.mano) and not j.objetos.mirando:
		return texto + "    " + Copy.t("paseo.atajo", {"bolso": tecla()})
	return texto


func atiende() -> bool:
	return (
		estado == "llama"
		and (not j.historia.activo or j.historia.etapa == "turno")
		and j.historia.llama == ""
	)


func accion(id: String) -> bool:
	if not j.afueras:
		return false
	if id == "bici":
		if j.historia.activo and j.historia.etapa == "descanso" and not libre():
			j.hud.aviso(Copy.t("objetivo.descanso"))
		elif not libre() or j.nico.sentado or j.interior(j.nico.position):
			j.hud.aviso(Copy.t("paseo.ahora_no"))
		elif j.objetos.mano:
			j.hud.aviso(Copy.t("paseo.manos"))
		elif bici.position.distance_to(j.nico.position) > 2.25 or not bici.subir():
			j.hud.aviso(Copy.t("paseo.cerca"))
		else:
			j.hud.aviso(Copy.t("paseo.bici"))
		return true
	if id == "fijo" and atiende():
		j.historia.hablar(
			"paseo_llamada", Copy.t("paseo.laura"), Copy.t("paseo.telefono"), [Copy.t("paseo.si"), Copy.t("paseo.no")]
		)
		return true
	if id == "sobre_fotos" and sobre.visible:
		if not libre():
			j.hud.aviso(Copy.t("paseo.ahora_no"))
		else:
			estado = "llevando"
			_actualizar()
			j.sonido.play_fx("papel", sobre.position)
			j.hud.aviso(Copy.t("paseo.agenda", {"bolso": tecla()}), 6)
		return true
	if id == "vec_kiosquera" and estado == "llevando":
		j.vecinos.entregar()
		j.historia.hablar(
			"paseo_entrega", Copy.t("vecinos.elvira"), Copy.t("paseo.entrega"), [Copy.t("paseo.ver")], "vec_kiosquera"
		)
		return true
	return false


func responder(id: String, i: int) -> bool:
	match id:
		"paseo_llamada":
			estado = "pedido" if i == 0 else "manana"
			if i == 0:
				j.historia.hablar(
					"paseo_direccion", Copy.t("paseo.laura"), Copy.t("paseo.direccion"), [Copy.t("paseo.voy")]
				)
		"paseo_entrega":
			estado = "entregado"
			j.historia.hablar(
				"paseo_revelado",
				Copy.t("vecinos.elvira"),
				Copy.t("paseo.revelado"),
				[Copy.t("paseo.volver")],
				"vec_kiosquera"
			)
		"paseo_revelado":
			j.hud.aviso(Copy.t("paseo.guardada", {"bolso": tecla()}), 6)
		"paseo_direccion":
			j.hud.aviso(Copy.t("paseo.disponible"), 5)
		_:
			return false
	return true


func chico(b) -> bool:
	if not is_instance_valid(b) or b.has_meta("mostrador"):
		return false
	for prefijo in CHICOS:
		if str(b.get_meta("id", "")).begins_with(prefijo):
			return true
	return false


func nombre(b) -> String:
	match str(b.get_meta("id")):
		"encendedor":
			return Copy.t("bolsillos.rojo")
		"encendedor2":
			return Copy.t("bolsillos.azul")
	return j.objetos.nombre(b)


func ver():
	j.objetos.carga = -1.0
	j.objetos.inspeccionar(false)
	j.ver("bolsillos", "", "")
	j.historia.cursor(true)
	inventario_ui.abrir(self)


func cerrar():
	inventario_ui.cerrar()
	j.historia.cursor(j.pausa or j.ui.modo != "")


func bloqueo(i: int) -> String:
	if i == 2:
		return ""
	if bici.montado:
		return Copy.t("bolsillos.bici")
	if j.descanso.pitadas > 0:
		return Copy.t("bolsillos.pucho")
	if j.objetos.mano and not chico(j.objetos.mano):
		return Copy.t("paseo.grande")
	return ""


func intercambiar(i: int):
	if i == 2 and estado == "entregado":
		j.cerrar()
		mirar_foto()
		return
	if i not in [0, 1]:
		return
	var motivo := bloqueo(i)
	if motivo != "":
		inventario_ui.error(motivo)
		return
	var o = j.objetos
	var b = bolsillos[i]
	var mano = o.mano
	if not b and not mano:
		inventario_ui.error(Copy.t("bolsillos.vacio"))
		return
	# Validar antes de guardar para que un intercambio fallido conserve ambos objetos.
	var pos: Vector3 = j.nico.cam.global_position - j.nico.cam.global_basis.z * .49
	if b and not o._libre(b, pos):
		inventario_ui.error(Copy.t("paseo.sitio"))
		return
	j.cerrar()
	if mano:
		o.soltar(false)
		mano.freeze = true
		mano.linear_velocity = Vector3.ZERO
		mano.angular_velocity = Vector3.ZERO
		mano.collision_mask = 0
		mano.collision_layer = 0
		mano.hide()
		if not b:
			j.sonido.play_fx("agarrar", j.nico.position)
	bolsillos[i] = mano
	if b:
		b.global_position = pos
		b.collision_layer = o.CAPA
		b.collision_mask = 1 | o.CAPA
		b.show()
		o.agarrar(b)


func entrada(e: InputEvent, inventario: bool) -> bool:
	var k: int = e.keycode if e is InputEventKey and e.pressed and not e.echo else -1
	if j.lectura == "bolsillos":
		inventario_ui.entrada(e, inventario)
		return true
	if j.lectura != "":
		return false
	if inventario:
		ver()
		return true
	if not bici.montado:
		return false
	if j.desvio.activo and k == KEY_TAB:
		j.desvio.ronda()
		return true
	if k == KEY_E or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		bici.bajar()
	elif k == KEY_R or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT):
		bici.tocar_timbre()
	elif k == KEY_SPACE:
		bici.alternar_faro()
	elif e is InputEventMouseMotion:
		j.nico.mirar(e.screen_relative)
	return true


func mirar_foto():
	if not foto and DisplayServer.get_name() != "headless":
		var vista := SubViewport.new()
		vista.size = Vector2i(384, 288)
		vista.world_3d = j.vista.find_world_3d()
		vista.render_target_update_mode = SubViewport.UPDATE_ONCE
		var cam := Camera3D.new()
		vista.add_child(cam)
		add_child(vista)
		cam.look_at_from_position(Vector3(-8.7, 1.5, -29), Vector3(0, 1.55, -4))
		cam.fov = 32
		cam.current = true
		j.ver("foto", Copy.t("paseo.dorso"), "")
		await get_tree().process_frame
		RenderingServer.force_draw(false)
		var img := vista.get_texture().get_image()
		vista.queue_free()
		if img and not img.is_empty():
			img.adjust_bcs(1.35, 1.06, .21)
			foto = ImageTexture.create_from_image(img)
		if j.lectura != "foto":
			return
	j.ver("foto", Copy.t("paseo.dorso"), "", foto)


func guardar() -> Dictionary:
	var ids: Array = []
	for b in bolsillos:
		ids.append(b.get_meta("id") if b else "")
	return {"estado": estado, "regreso": regreso, "ids": ids}


func restaurar(datos: Dictionary):
	estado = datos.get("estado", "pendiente")
	regreso = datos.get("regreso", false)
	if estado == "entregado" and j.vecinos:
		j.vecinos._foto = true
	_actualizar()
	var ids = datos.get("ids", [])
	if not ids is Array:
		return
	for i in mini(ids.size(), 2):
		if ids[i] == "" or bolsillos[i]:
			continue
		for b in j.objetos.lista:
			if chico(b) and b.get_meta("id") == ids[i] and not b in bolsillos:
				b.freeze = true
				b.collision_layer = 0
				b.collision_mask = 0
				b.hide()
				bolsillos[i] = b
				break
