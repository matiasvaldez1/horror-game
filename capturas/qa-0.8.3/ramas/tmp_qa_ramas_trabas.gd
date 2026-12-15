extends SceneTree
## QA ramas: etapas del clímax en las que Nico no hace nada. ¿El mundo insiste o la noche se congela?
const Escenas = preload("res://escenas_dev.gd")
var j
var h
var a := {}
var vistos := []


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


func enlazar():
	j = current_scene
	h = j.historia
	a.clear()
	for zona in get_nodes_in_group("interactivos"):
		a[zona.get_meta("id")] = zona
	h.partida = "user://tmp_qa_ramas_tr_%d.cfg" % OS.get_process_id()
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


func esperar(s: float):
	var t0: float = h.jugado
	var n := 0
	var ultimo := ""
	while h.jugado < t0 + s and n < 40000:
		await physics_frame
		n += 1
		var t: String = j.hud.texto.text
		if j.hud.texto.visible and t != "" and t != ultimo:
			ultimo = t
			log_("   %5.1fs [%s %s] %s" % [h.jugado - t0, h.etapa, j.hud.reloj.text, t.replace("\n", " ")])


func quedarse(id: String, segundos: float, preparar: Callable = Callable()):
	Escenas.iniciar(j, idx(id), true, false)
	h.ensayo = true
	if preparar.is_valid():
		await preparar.call()
	var desde: String = h.etapa
	log_("== %s: quieto en la caja %d s (etapa=%s)" % [id, segundos, desde])
	Escenas.mover(j, "Caja")
	await esperar(segundos)
	log_("   resultado: etapa=%s hora=%s" % [h.etapa, j.hud.reloj.text])


func ejecutar():
	Engine.time_scale = 3.0
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	enlazar()
	Engine.time_scale = 3.0
	await quedarse("perdida", 240.0)
	await quedarse("golpes", 240.0)
	await quedarse(
		"golpes",
		240.0,
		func():
			usar("servicio", 7.3, 2.13)
			tecla(KEY_1)
			await esperar(6.0)
			log_("   abrió: etapa=%s" % h.etapa)
	)
	quit(0)
