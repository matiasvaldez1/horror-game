extends SceneTree
## Darle la pelota al perro en el clímax (modo oculto / inquieto) lo pasa a "libre".
const E = preload("res://escenas_dev.gd")
var j
var p

func _initialize():
	call_deferred("correr")

func cuadros(n):
	for i in n:
		await physics_frame

func correr():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	p = j.perro
	j.historia.partida = "user://tmp_qa_afuera_%d.cfg" % OS.get_process_id()
	for idx in [16, 10]:  # golpes (oculto tras espera), monitor (inquieto)
		var nombre = E.ESCENAS[idx][0]
		E.iniciar(j, idx, true, false)
		await cuadros(5)
		j.poner_pausa(false)
		if idx == 16:
			p.esconderse()
		else:
			p.modo("inquieto")
		await cuadros(90)
		print("[", nombre, "] etapa=", j.historia.etapa, " modo=", p._modo, " estado=", p.estado, " perro=", p.raiz.position)
		# Nico agarra la pelota y va al lado del perro
		var pel = p.pelota
		j.objetos.agarrar(pel)
		var pos: Vector3 = p.raiz.position + Vector3(1.2, 0, 0)
		j.nico.position = pos + Vector3.UP * .02
		await cuadros(3)
		var r = j.usar(p.area)
		await cuadros(3)
		print("[", nombre, "] tras darle la pelota: modo=", p._modo, " estado=", p.estado, " aviso='", j.hud.texto.text, "' en_boca=", p._en_boca)
		await cuadros(30 * 8)
		print("[", nombre, "] 8 s despues: modo=", p._modo, " estado=", p.estado, " animo=", p.animo, " pos=", p.raiz.position)
		# Caricia sin pelota en modo libre forzado: ya no tiembla
		j.usar(p.area)
		await cuadros(2)
		print("[", nombre, "] caricia: aviso='", j.hud.texto.text, "'")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(j.historia.partida))
	await j.apagar_audio_de_prueba()
	quit(0)
