extends SceneTree
## Repro independiente: el director esconde al perro solo (espera) o lo pone inquieto (partida);
## darle la pelota por perro.accion() lo deja en "libre" hasta el próximo cambio de etapa.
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
	for idx in [15, 9]:
		var nombre = E.ESCENAS[idx][0]
		E.iniciar(j, idx, true, false)
		await cuadros(5)
		j.poner_pausa(false)
		await cuadros(30 * 5)
		print("[", nombre, "] natural: etapa=", j.historia.etapa, " modo=", p._modo, " estado=", p.estado, " visible=", p.visible_en_historia)
		print("[", nombre, "] pelota en arbol=", p.pelota.is_inside_tree(), " visible=", p.pelota.is_visible_in_tree(), " pos=", p.pelota.global_position)
		# caricia de control antes
		j.objetos.soltar(false) if j.objetos.mano else null
		p._frase_t = -100.0
		p.accion("perro")
		print("[", nombre, "] caricia antes: '", j.hud.texto.text, "'")
		await cuadros(10)
		j.objetos.agarrar(p.pelota)
		await cuadros(3)
		print("[", nombre, "] mano=", j.objetos.mano == p.pelota)
		p.accion("perro")
		await cuadros(3)
		print("[", nombre, "] tras pelota: modo=", p._modo, " estado=", p.estado, " aviso='", j.hud.texto.text, "'")
		await cuadros(30 * 10)
		print("[", nombre, "] 10 s: etapa=", j.historia.etapa, " modo=", p._modo, " estado=", p.estado)
		p._frase_t = -100.0
		p.accion("perro")
		print("[", nombre, "] caricia despues: '", j.hud.texto.text, "'")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(j.historia.partida))
	await j.apagar_audio_de_prueba()
	quit(0)
