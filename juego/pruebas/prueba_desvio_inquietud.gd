extends SceneTree
## La chata, los ruidos fuera de cuadro y la vuelta desde el portón.
const DT := 1.0 / 30.0
var fallos := 0
var j
var ambiente


func _initialize():
	# Prueba de El Desvío: fija su campaña mientras conviven los dos directores.
	set_meta(&"tn_campana", "desvio")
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
	ambiente.fase("familia")
	j.desvio.elenco.estado = "espera"
	j.nico.position = Vector3(3, 0, 2)
	j.nico.rotation.y = -PI / 2
	pasar(40)
	revisar(not ambiente._hecho("servicio"), "sin golpes a la vista de la puerta")
	j.nico.rotation.y = PI / 2
	pasar(.3)
	revisar(ambiente._hecho("servicio"), "ruido a espaldas de Nico")
	ambiente.fase("clio")
	j.desvio.paso = "cargando"
	j.desvio.demora = 5.9
	pasar(.2)
	revisar(not ambiente._hecho("bocina"), "espera los dos primeros segundos")
	j.desvio.demora = 4.0
	pasar(.2)
	revisar(ambiente._hecho("bocina") and ambiente._bocina.playing, "dos toques durante la carga pese al silencio")
	ambiente._bocina.stop()
	pasar(.2)
	revisar(not ambiente._bocina.playing, "una sola señal en la carga")
	j.desvio.paso = original
	j.desvio.elenco.estado = "sale"
	j.nico.position = Vector3(-.16, 0, 3.45)
	pasar(40)
	revisar(not ambiente._hecho("ripio"), "no se superpone al motor")
	j.desvio.elenco.estado = "espera"
	pasar(.2)
	revisar(ambiente._hecho("ripio"), "pasos detrás del mostrador")
	j.desvio.datos.observado_en = "clio"
	ambiente.al_cobrar()
	var hombre = j.gente._actores.hombre
	revisar(ambiente._espia == "llega" and hombre.area.collision_layer == 0, "observa sin interrumpir la venta")
	for i in 90:
		j.gente._process(DT)
		ambiente.avanzar(DT)
	revisar(ambiente._espia != "llega", "sale de detrás del muro")
	j.nico.position = Vector3(-1.8, 0, -2.6)
	for i in 160:
		j.gente._process(DT)
		ambiente.avanzar(DT)
	ambiente.al_cobrar()
	revisar(ambiente._espia == "" and not hombre.raiz.visible, "se va tras la esquina y no repite")
	ambiente.fase("ruben")
	pasar(60)
	revisar(ambiente._silencio == 0, "sin repetición del ruido con Rubén")
	revisar(j.desvio.paso == original and j.ui.modo == "", "no roba controles ni toca el objetivo")
	ambiente.fase("buscar")
	j.desvio.paso = "salir"
	j.nico.position = Vector3(92, 0, 33)
	j.nico.velocidad_bici = 6.0
	pasar(.4)
	revisar(j.desvio.datos.has("ruido") and not j.desvio.datos.has("pasos"), "portazo en bici")
	revisar(ambiente._chata.get_node("Puerta").rotation.y == 0.0, "la puerta se cierra de verdad")
	j.nico.position = Vector3(102, 0, 33)
	pasar(.4)
	revisar(not j.desvio.datos.has("pasos"), "separa los pasos del portazo")
	pasar(3)
	revisar(j.desvio.datos.has("pasos"), "pasos al alcanzar el apartadero")
	j.desvio.paso = "regresar"
	j.nico.position = Vector3(114, 0, 34)
	pasar(2)
	revisar(not ambiente._hecho("faros"), "el conductor aguanta mientras estamos en la cabina")
	j.nico.position = Vector3(106, 0, 33)
	j.desvio.croquis()
	pasar(2)
	revisar(not ambiente._hecho("faros"), "no se pierde la aparición bajo el mapa")
	j.cerrar()
	pasar(1.5)
	revisar(ambiente._chata.get_node("Faros").visible and ambiente._motor.playing, "se enciende detrás de Nico")
	revisar(ambiente._chata.position == ambiente.MANGA, "lo mira salir")
	j.nico.rotation.y = -PI / 2
	pasar(.5)
	revisar(ambiente._chata.position.x > ambiente.MANGA.x, "retrocede apenas la descubrimos")
	pasar(7)
	revisar(ambiente._chata.visible and not ambiente._motor.playing, "no desaparece delante de la cámara")
	j.nico.rotation.y = PI / 2
	pasar(.2)
	revisar(not ambiente._chata.visible and not ambiente._motor.playing, "se pierde en el campo")
	ambiente.fase("buscar", true)
	pasar(.2)
	revisar(not ambiente._chata.visible, "al reanudar no repite la aparición")
	j.desvio.datos = {"ruido": true, "pasos": true}
	ambiente.fase("buscar", true)
	j.nico.rotation.y = PI / 2
	pasar(5)
	revisar(ambiente._recular and ambiente._motor.playing, "si no nos damos vuelta, igual arranca")
	ambiente.fase("aviso")
	revisar(not ambiente._motor.playing and not ambiente._chata.visible, "sin superponer el motor al próximo visitante")
	j.nico.velocidad_bici = 0.0
	j.desvio.paso = original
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
