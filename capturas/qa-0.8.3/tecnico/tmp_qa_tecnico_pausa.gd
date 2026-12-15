extends SceneTree
const Escenas = preload("res://escenas_dev.gd")
var j
const Q := "/private/tmp/claude-501/-Users-matiasezequielvaldez--t3-scratch-2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c/4f93af9d-1d21-4967-9cb9-16d390b5b67a/scratchpad/qa/tecnico/"

func _initialize():
	call_deferred("ejecutar")

func seg(s: float):
	await create_timer(s).timeout

func escena(id: String) -> int:
	for i in Escenas.ESCENAS.size():
		if Escenas.ESCENAS[i][0] == id:
			return i
	return -1

func foto(nombre: String):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(Q + nombre)

func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await seg(.5)
	j = current_scene
	j.historia.partida = "user://tmp_qa_tecnico_pausa_%d.cfg" % OS.get_process_id()
	Escenas.iniciar(j, escena("planilla"), true, false)
	j.poner_pausa(false)
	j.sonido.radio.prendida(true)
	await seg(.5)
	j.hud.aviso("", 0.0)
	j.mate.cebadas = 4
	j.mate.diego = false
	j.mate.cebado = true
	j.mate.sorbos = 1
	j.mate.cebado_temp = 70.0
	print("TRAGAR ", j.mate._tragar())
	j.hud.aviso("", 0.0)
	j.poner_pausa(true)
	print("PAUSA t0 aviso='%s' etapa=%s" % [j.hud.texto.text, j.historia.etapa])
	await seg(8.0)
	print("PAUSA t8 aviso='%s' alfa=%.2f visible=%s" % [j.hud.texto.text, j.hud.texto.modulate.a, j.hud.texto.is_visible_in_tree()])
	for n in j.sonido.get_children():
		if n is AudioStreamPlayer3D and n.stream == j.sonido._clip("sms"):
			print("SMS playing=%s paused=%s pos=%.2f" % [n.playing, n.stream_paused, n.get_playback_position()])
	await foto("pausa_aviso.png")
	j.poner_pausa(false)
	await seg(.2)
	await foto("tras_pausa.png")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(j.historia.partida))
	j.salir()
