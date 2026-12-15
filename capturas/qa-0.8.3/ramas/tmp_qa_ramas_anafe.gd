extends SceneTree
## QA ramas: anafe prendido al guardar. De corrido vs. cerrar y abrir el juego (Retomar).
const Escenas = preload("res://escenas_dev.gd")
var j
var h
var a := {}


func _initialize():
	call_deferred("ejecutar")


func log_(s):
	print("QA| ", s)


func tecla(k):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j._input(e)


func cargar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	h = j.historia
	a.clear()
	for zona in get_nodes_in_group("interactivos"):
		a[zona.get_meta("id")] = zona
	h.partida = "user://tmp_qa_ramas_an_%d.cfg" % OS.get_process_id()
	h.ritmo = ""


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
		if j.hud.texto.text != ultimo:
			ultimo = j.hud.texto.text
			log_("   aviso: " + ultimo)


func mate_str() -> String:
	var m = j.mate
	return "anafe=%s en_anafe=%s pava_agua=%.2f pava_temp=%.0f" % [m.anafe, m.en_anafe, m.pava_agua, m.pava_temp]


func ejecutar():
	for modo in ["de_corrido", "retomar"]:
		await cargar()
		Escenas.iniciar(j, idx("cierre"), true, false)
		h.ensayo = false
		h.sesion = "qa"
		await esperar(.3)
		var m = j.mate
		m.pava_agua = 1.0
		m.pava_temp = 90.0
		m.anafe = true
		await esperar(.3)
		log_("%s: antes de guardar %s" % [modo, mate_str()])
		h.guardar()
		if modo == "retomar":
			await cargar()
			h.portada()
			h.elegir_modo("Retomar a las 03:12")
		else:
			h.tarde()
		log_("%s: a las 03:12 %s etapa=%s" % [modo, mate_str(), h.etapa])
		await esperar(8.0)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(h.partida))
	quit(0)
