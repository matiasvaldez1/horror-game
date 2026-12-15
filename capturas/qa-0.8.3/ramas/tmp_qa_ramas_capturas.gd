extends SceneTree
## QA ramas: capturas de pausa en cortes, pantalla final, vuelta al título y partida nueva.
const Escenas = preload("res://escenas_dev.gd")
var j
var h
var a := {}
const DIR := "/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/qa/ramas/"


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


func foto(n: String):
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(DIR + "cap_" + n + ".png")
	log_("captura " + n)


func enlazar():
	j = current_scene
	h = j.historia
	a.clear()
	for zona in get_nodes_in_group("interactivos"):
		a[zona.get_meta("id")] = zona
	h.partida = "user://tmp_qa_ramas_c_%d.cfg" % OS.get_process_id()
	h.ritmo = ""


func recargar_con(f: Callable):
	var viejo = current_scene
	f.call()
	for k in 300:
		await process_frame
		if current_scene != viejo and current_scene != null and current_scene.is_node_ready():
			break
	await process_frame
	await physics_frame
	enlazar()


func usar(id: String, x: float, z: float):
	j.nico.position = Vector3(x, 0.02, z)
	j.nico.velocity = Vector3.ZERO
	j.nico.cam.look_at(a[id].global_position)
	j.blanco = a[id]
	tecla(KEY_E)


func esperar(s: float):
	var t0: float = h.jugado
	var n := 0
	while h.jugado < t0 + s and n < 20000:
		await physics_frame
		n += 1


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
	Escenas.iniciar(j, idx("cierre"), true, false)
	h.ensayo = false
	await esperar(.3)
	usar("servicio", 7.62, 1.96)
	await esperar(1.0)
	usar("frente", .03, -2.61)
	await esperar(1.0)
	usar("cafe", -3.2, 3.65)
	await foto("salto_corte")
	tecla(KEY_ESCAPE)
	await foto("salto_pausa")
	tecla(KEY_ESCAPE)
	await esperar(1.0)
	# Arqueo -> seguir
	Escenas.iniciar(j, idx("arqueo"), false, true)
	await esperar(.5)
	usar("caja", -.16, 3.45)
	tecla(KEY_1)
	await esperar(1.0)
	await foto("fin_carta0")
	tecla(KEY_ESCAPE)
	await foto("fin_carta0_pausa")
	tecla(KEY_ESCAPE)
	log_("tras despausar carta: pausa=%s modo=%s etapa=%s jugado=%.1f reloj=%.1f activo=%s" % [j.pausa, j.ui.modo, h.etapa, h.jugado, h.reloj, h.activo])
	await esperar(1.0)
	log_("1s despues: pausa=%s modo=%s etapa=%s jugado=%.1f reloj=%.1f tramo=%d" % [j.pausa, j.ui.modo, h.etapa, h.jugado, h.reloj, h.tramo])
	for k in 40:
		if j.ui.modo == "final":
			break
		if j.ui.modo == "diario":
			await foto("fin_diario")
			tecla(KEY_ESCAPE)
			await foto("fin_diario_pausa")
			tecla(KEY_ESCAPE)
		await esperar(3.0)
		log_("  loop modo=%s tramo=%d reloj=%.1f pausa=%s" % [j.ui.modo, h.tramo, h.reloj, j.pausa])
	await foto("final")
	tecla(KEY_ESCAPE)
	await foto("final_pausa")
	tecla(KEY_ESCAPE)
	await foto("final_despausa")
	await recargar_con(func(): tecla(KEY_1))
	await esperar(.5)
	await foto("titulo_tras_final")
	tecla(KEY_1)
	await esperar(2.0)
	await foto("nueva_intro")
	if FileAccess.file_exists(h.partida):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(h.partida))
	quit(0)
