extends SceneTree
const Escenas = preload("res://escenas_dev.gd")
var j

func _initialize():
	call_deferred("ejecutar")

func seg(s: float):
	await create_timer(s).timeout

func muertos() -> int:
	var k := 0
	for n in j.sonido.get_children():
		if n is AudioStreamPlayer3D and not n.playing:
			for c in n.get_signal_connection_list("finished"):
				if c.callable.get_method() == "queue_free":
					k += 1
	return k

func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await seg(.5)
	j = current_scene
	j.historia.partida = "user://tmp_qa_tecnico_perro_%d.cfg" % OS.get_process_id()
	Escenas.iniciar(j, 10, true, false)  # monitor
	j.poner_pausa(false)
	var p = j.perro
	for vuelta in 15:
		p._modo = "libre"
		p._tiempo += 100.0
		p._ultima_voz.clear()
		# Nico al lado del perro para que se oiga todo.
		j.nico.global_position = p.cabeza.global_position + Vector3(1, -0.5, 0)
		for t in ["alerta", "amenaza", "grunido", "gemido"]:
			if p.VOCES.has(t):
				p._ultima_voz.clear()
				p._voz(t, p.cabeza.global_position)
		await process_frame
		p.esconderse()
		await seg(.2)
		print("vuelta %d  detenidos sin liberar=%d  hijos de sonido=%d" % [vuelta, muertos(), j.sonido.get_child_count()])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(j.historia.partida))
	j.apagar_audio_de_prueba()
	await seg(.3)
	quit(0)
