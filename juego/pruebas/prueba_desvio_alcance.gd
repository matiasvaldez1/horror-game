extends SceneTree
## Recorrido por puntos de trabajo de la campaña, con la cápsula, el rayo, el HUD y la tecla de Nico.
var j
var d
var n
var fallos := 0
var usos := 0


func _initialize():
	# Prueba de El Desvío: fija su campaña mientras conviven los dos directores.
	set_meta(&"tn_campana", "desvio")
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://alcance_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("probar")


func ver(ok: bool, motivo: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", motivo, " en ", d.fase, " / ", d.paso)


func tecla(k := KEY_E):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j._input(e)


func salir_dialogo():
	for k in 6:
		if j.ui.modo != "dialogo":
			break
		j.ui.completar()
		j.ui.aceptada.emit(0)
	await create_timer(.44).timeout


func zona(id: String):
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == id and a.collision_layer != 0 and a.is_inside_tree():
			return a
	return null


func usar(id: String, pie: Vector3):
	# Se prueba cada punto por separado. La posición inicial cae hasta el piso,
	# se avanza el último tramo con la cápsula real y recién entonces se apunta.
	n.position = pie + Vector3.UP * .14
	n.velocity = Vector3.ZERO
	j.vecinos._alrededor(n.position)
	await physics_frame
	await physics_frame
	var a = zona(id)
	if not a:
		ver(false, "sin área habilitada " + id)
		return
	var rumbo: Vector3 = a.global_position - pie
	rumbo.y = 0.
	var paso := rumbo.normalized() * .14
	n.position -= paso
	var suelo = n.move_and_collide(Vector3.DOWN * .6)
	ver(
		suelo != null and suelo.get_normal().y > .85 and absf(n.position.y - pie.y) < .14,
		"apoyo de " + id + " " + str(n.position)
	)
	var choque = n.move_and_collide(paso)
	ver(not choque or choque.get_normal().y > .85, "posición bloqueada " + id + " " + str(n.position))
	var dir: Vector3 = a.global_position - n.cam.global_position
	n.rotation.y = atan2(-dir.x, -dir.z)
	n.cam.rotation = Vector3(atan2(dir.y, Vector2(dir.x, dir.z).length()), 0., 0.)
	j.blanco = n.apuntar()
	var visto: String = j.blanco.get_meta("id", "") if j.blanco else ""
	if visto != id:
		ver(
			false,
			"apuntó a '%s' al buscar %s desde %s hacia %s" % [visto, id, n.cam.global_position, a.global_position]
		)
		return
	j.pista()
	ver(j.hud.prompt.text != "", "sin rótulo de " + id)
	ver(j.ui.modo == "" and j.lectura == "", "E libre para " + id)
	print("E ", id, " desde ", n.position, "  ", j.hud.prompt.text)
	tecla()
	usos += 1


func probar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	n = j.nico
	d = j.desvio
	j.prueba = true
	j.ui.instantaneo = true
	j.poner_pausa(false)
	d.empezar(false, true)
	d.seguir()
	await usar("sergio", Vector3(.1, 0, 2.99))
	ver(j.conversacion.actor == "sergio", "Sergio contesta")
	await salir_dialogo()
	await usar("sobre_fotos", Vector3(.82, 0, 3.19))
	ver(d.paso == "elvira", "llevar el sobre")
	await usar("frente", Vector3(0, 0, -2.8))
	ver(j.edificio.puertas.frente.abierta, "puerta abierta")
	await create_timer(1.1).timeout
	var golpe = n.move_and_collide(Vector3(0, 0, -2.62))
	ver(not golpe and n.position.z < -5.1, "salir por el frente")
	for sitio in [
		["af_miel", Vector3(46.9, 0, 12)], ["af_picada", Vector3(46.9, 0, 19)], ["af_fm", Vector3(72.87, 0, 51.6)]
	]:
		await usar(sitio[0], sitio[1])
		ver(j.lectura == sitio[0] and d.paso == "elvira", "lectura opcional " + sitio[0])
		j.cerrar()
	await usar("vec_kiosquera", Vector3(46.5, 0, 60.8))
	ver(j.conversacion.actor == "vec_kiosquera", "atención del kiosco")
	await salir_dialogo()
	await usar("vec_mecanico", Vector3(50.63, 0, 83.5))
	ver(j.conversacion.actor == "vec_mecanico", "mecánico")
	await salir_dialogo()
	d.ir("regreso", "libro", true)
	var gm = j.gomeria
	await usar("gom_persiana", gm.to_global(Vector3(gm.EJE, 0, -3.4)))
	await create_timer(1.9).timeout
	ver(gm.abierta and not n.move_and_collide(Vector3(0, 0, 2.33)), "entrar en la gomería")
	await usar("gom_libro", gm.to_global(Vector3(2., 0, -.15)))
	ver(j.lectura == "gom_libro" and d.paso == "devolver", "leer el libro")
	j.cerrar()
	d.ir("familia", "surtidor", true)
	await usar("surtidor2", Vector3(3.08, 0, -8.31))
	ver(d.paso == "cargando", "enganchar el pico")
	d.ir("familia", "caja", true)
	await usar("caja", Vector3(-.16, 0, 3.45))
	if j.historia.pendiente == "d/vuelto":
		await salir_dialogo()
	ver(d.paso == "ticket", "cobro")
	await usar("ticket", Vector3(-.16, 0, 3.45))
	ver(d.paso == "anotar_venta", "sacar el ticket")
	await usar("planilla_relevo", Vector3(.8, 0, 3.5))
	ver(d.paso == "indicar", "registrar la venta")
	d.ir("matrimonio", "cliente", true)
	await usar("ventana", Vector3(1.44, 0, -2.46))
	ver(j.conversacion.actor == "don_oscar", "atender en la ventanilla")
	await salir_dialogo()
	await usar("radio", Vector3(-2.44, 0, 3.41))
	ver(j.lectura == "radio" and d.paso == "dar_parte", "parte de radio")
	j.cerrar()
	d.ir("ruben", "registro", true)
	await usar("vec_tito", Vector3(79.5, 0, 101.8))
	ver(j.conversacion.actor == "vec_tito" and d.paso == "registro", "charla opcional en el club")
	await salir_dialogo()
	await usar("planilla_relevo", Vector3(.8, 0, 3.5))
	ver(j.lectura == "parte" and d.paso == "camara", "registro de ventas")
	j.cerrar()
	await usar("monitor", Vector3(-1.1, 0, 3.72))
	ver(j.lectura == "monitor" and d.paso == "camara", "abrir cámara")
	tecla(KEY_A)
	ver(j.hud.video.texture == d.MIRADA and d.paso == "camara", "recorrer cinta hacia atrás")
	tecla(KEY_A)
	ver(j.hud.video.texture == d.TIMBRE and d.paso == "volver_ruben", "revisar cámara")
	j.cerrar()
	d.datos.clio = true
	d.ir("llamada", "atender", true)
	await usar("fijo", Vector3(1.11, 0, 3.7))
	ver(j.ui.modo == "dialogo", "atender el fijo")
	await salir_dialogo()
	d.ir("decision", "presion", true)
	await usar("servicio", Vector3(7.38, 0, 2))
	ver(d.cerrojo and not j.edificio.puertas.servicio.abierta, "pasador desde el depósito")
	for caso in 3:
		d.datos = {
			"patrulla": caso == 0,
			"testigo": caso == 1,
			"robo": caso == 2,
			"casas": caso == 1,
			"prueba": caso != 2,
			"familia": true,
			"matrimonio": false,
			"clio": true
		}
		d.ir("amanecer", "umbral", true)
		await usar("servicio", Vector3(7.38, 0, 2.))
		await salir_dialogo()
		ver(d.paso == "noticias", "paso noticias")
		await usar("fijo", Vector3(1.11, 0, 3.7))
		await salir_dialogo()
		ver(d.paso == "reencuentro", "al teléfono")
		await usar("ventana", Vector3(1.44, 0, -2.46))
		ver(j.ui.modo == "", "deja llegar a Sergio")
		for i in 240:
			j.gente._process(1. / 30.)
			d.avanzar(1. / 30.)
		await usar("ventana", Vector3(1.44, 0, -2.46))
		ver(j.conversacion.actor == "sergio" and j.ui.modo == "dialogo", "Sergio real")
		await salir_dialogo()
		ver(d.paso == "firmar", "objetivo firmar")
		await usar("planilla_relevo", Vector3(.8, 0, 3.5))
		ver(not d.final.is_empty(), "fin")
		print("FINAL ", d.final)
		d.final = ""
		j.ui.limpiar()
	d.ir("amanecer", "reencuentro", true)
	await usar("ventana", Vector3(1.44, 0, -2.46))
	ver(j.conversacion.actor == "sergio" and j.ui.modo == "dialogo", "Sergio al retomar")
	await salir_dialogo()
	print("ALCANCE | usos ", usos, " | fallos ", fallos)
	await j.apagar_audio_de_prueba()
	quit(int(fallos > 0))
