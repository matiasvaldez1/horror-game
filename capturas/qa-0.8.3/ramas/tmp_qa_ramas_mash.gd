extends SceneTree
## QA ramas: saltar los carteles del final con E repetida (como un jugador apurado).
const Escenas = preload("res://escenas_dev.gd")
var j
var h
var a := {}


func _initialize():
	call_deferred("ejecutar")


func log_(s):
	print("QA| ", s)


func tecla(k):
	if j.ui.modo == "dialogo" and j.ui.escribiendo:
		j.ui.completar()
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j._input(e)
	var u := InputEventKey.new()
	u.keycode = k
	u.pressed = false
	j._input(u)


func enlazar():
	j = current_scene
	h = j.historia
	a.clear()
	for zona in get_nodes_in_group("interactivos"):
		a[zona.get_meta("id")] = zona
	h.partida = "user://tmp_qa_ramas_m_%d.cfg" % OS.get_process_id()
	h.ritmo = ""


func usar(id: String, x: float, z: float):
	j.nico.position = Vector3(x, 0.02, z)
	j.nico.velocity = Vector3.ZERO
	j.nico.cam.look_at(a[id].global_position)
	j.blanco = a[id]
	tecla(KEY_E)


func idx(id: String) -> int:
	for i in Escenas.ESCENAS.size():
		if Escenas.ESCENAS[i][0] == id:
			return i
	return -1


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	enlazar()
	var cada := int(OS.get_cmdline_user_args()[0]) if OS.get_cmdline_user_args().size() > 0 else 5
	Escenas.iniciar(j, idx("planilla"), false, false)
	for i in 10:
		await physics_frame
	usar("planilla_relevo", .8, 3.5)
	tecla(KEY_E)
	log_("firmó: etapa=%s modo=%s cartas=%d" % [h.etapa, j.ui.modo, h.cartas.size()])
	var escena = current_scene
	var vio_final := -1
	for k in 60:
		for f in cada:
			await physics_frame
		if current_scene != escena:
			log_("pulsación %d: la escena se recargó (volvió al título)" % k)
			break
		var antes: String = j.ui.modo
		if antes == "final" and vio_final < 0:
			vio_final = k
			log_("pulsación %d: aparece la pantalla final '%s'" % [k, h.final_nombre])
		tecla(KEY_E)
		log_("pulsación %d: modo antes=%s tramo=%d -> E" % [k, antes, h.tramo])
	await process_frame
	await process_frame
	if current_scene != escena and current_scene != null:
		await physics_frame
		enlazar()
		log_("ahora: modo=%s opciones=%s" % [j.ui.modo, str(j.ui.opciones)])
		for f in cada:
			await physics_frame
		tecla(KEY_E)
		await physics_frame
		log_("una E más en el título: etapa=%s modo=%s" % [h.etapa, j.ui.modo])
	quit(0)
