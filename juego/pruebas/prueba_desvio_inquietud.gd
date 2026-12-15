extends SceneTree
## Un vistazo por la mañana, dos indicios a la tarde y el ruido detrás del shop.
const DT := 1.0 / 30.0
var fallos := 0
var j
var ambiente


func _initialize():
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://ambiente2_%d_%s.tmp" % [OS.get_process_id(), clave])
	call_deferred("ejecutar")


func revisar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle)


func pasar(segundos: float):
	for i in ceili(segundos / DT):
		ambiente.avanzar(DT)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	j.prueba = true
	j.historia.jugar()
	j.poner_pausa(false)
	j.desvio.elenco = preload("res://desvio_actores.gd").new()
	j.mundo.add_child(j.desvio.elenco)
	j.desvio.elenco.set_process(false)
	ambiente = preload("res://desvio_inquietud.gd").new()
	j.mundo.add_child(ambiente)
	ambiente.montar(j)
	var original: String = j.desvio.paso
	ambiente.fase("manana", true)
	j.nico.position = Vector3(-9, 0, -6.1)
	j.nico.rotation.y = 0
	j.nico.cam.rotation = Vector3.ZERO
	pasar(6.0)
	revisar(ambiente._vista and not ambiente._saliendo, "la camioneta espera mientras la miramos")
	revisar(ambiente._chata.get_node("Casco").collision_layer == 0, "sin colisión fantasma en la banquina")
	ambiente.fase("pueblo")
	j.nico.rotation.y = PI
	j.desvio.croquis()
	pasar(3)
	revisar(not ambiente._saliendo, "el mapa no dispara la salida")
	j.cerrar()
	pasar(2)
	revisar(ambiente._saliendo and ambiente._motor.playing, "arranca en cuanto dejamos de mirar")
	revisar(ambiente._chata.position.x < ambiente.BANQUINA.x, "sale hacia el oeste")
	pasar(14)
	revisar(not ambiente._chata.visible and not ambiente._motor.playing, "pasó de largo y se apagó")
	ambiente.fase("manana", true)
	revisar(not ambiente._chata.visible, "no reaparece en un guardado que ya la vio")
	ambiente.fase("turno")
	j.nico.position = Vector3(-2.9, 0, 1)
	j.tareas.frotando = true
	pasar(20)
	revisar(not ambiente._hecho("timbre"), "no interrumpe la limpieza")
	j.tareas.frotando = false
	pasar(.2)
	revisar(ambiente._hecho("timbre"), "un solo timbrazo")
	ambiente.fase("relevo")
	j.perro.modo("libre")
	j.nico.position = j.perro.raiz.position + Vector3.RIGHT
	pasar(17)
	revisar(not ambiente._hecho("perro"), "respeta el silencio entre avisos")
	j.desvio.elenco.estado = "sale"
	pasar(22)
	revisar(not ambiente._hecho("perro"), "no se mete con una visita en marcha")
	j.desvio.elenco.estado = ""
	pasar(.2)
	revisar(ambiente._hecho("perro") and j.perro.estado == "ladrar", "Chiquito oye algo en el cruce")
	ambiente.fase("clio")
	j.nico.position = Vector3(-.16, 0, 3.45)
	pasar(40)
	revisar(not ambiente._hecho("ripio"), "no se superpone al motor")
	j.desvio.elenco.estado = "espera"
	pasar(.2)
	revisar(ambiente._hecho("ripio"), "pasos detrás del mostrador")
	ambiente.fase("ruben")
	pasar(60)
	revisar(ambiente._silencio == 0, "sin repetición del ruido con Rubén")
	revisar(j.desvio.paso == original and j.ui.modo == "", "no roba controles ni toca el objetivo")
	j.desvio.datos = {}
	ambiente.fase("manana")
	j.nico.position = Vector3(-8, 0, -14)
	pasar(.2)
	revisar(ambiente._saliendo, "no espera a que Nico llegue a la puerta")
	ambiente.fase("")
	revisar(not ambiente._chata.visible and not ambiente._motor.playing, "al detener todo se apaga")
	await j.apagar_audio_de_prueba()
	print("DESVÍO INQUIETUD | fallos ", fallos)
	quit(int(fallos > 0))
