extends SceneTree
## Entradas, objetos y continuidad de las dos ramas del sereno.
const Copy = preload("res://copy.gd")
var fallos := 0
var j
var r


func _initialize():
	# Prueba de El Desvío: fija su campaña mientras conviven los dos directores.
	set_meta(&"tn_campana", "desvio")
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://desvio_casilla_%d_%s.tmp" % [OS.get_process_id(), clave])
	call_deferred("ejecutar")


func revisar(ok: bool, mensaje: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", mensaje)


func a_pie(meta: Vector3) -> bool:
	for i in 1600:
		var dir: Vector3 = meta - j.nico.position
		dir.y = 0
		if dir.length() < .02:
			return true
		var golpe = j.nico.move_and_collide(dir.limit_length(.1))
		if golpe and golpe.get_normal().y < .5:
			return false
	return false


func apuntar(id: String, pie: Vector3):
	j.nico.position = pie
	var zona: Area3D = r._zonas[id]
	var dir := zona.global_position - (j.nico.cam.global_position as Vector3)
	j.nico.rotation.y = atan2(-dir.x, -dir.z)
	j.nico.cam.rotation = Vector3(atan2(dir.y, Vector2(dir.x, dir.z).length()), 0, 0)
	revisar(j.nico.apuntar() == zona, "rayo " + id)
	revisar(r.texto(id) != "" and zona.get_meta("prompt") == r.texto(id), "prompt de " + id)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	j.prueba = true
	j.ui.instantaneo = true
	# El modo sin pantalla no instancia partículas.
	if j.afueras._lluvia == null:
		j.afueras._lluvia = CPUParticles3D.new()
		j.afueras._lluvia_mat = StandardMaterial3D.new()
		j.afueras.add_child(j.afueras._lluvia)
	j.poner_pausa(false)
	var d = j.desvio
	d.empezar()
	d.seguir()
	r = d.ruta
	var c = r.casilla
	await physics_frame
	await physics_frame
	for id in [c.LIBRO, c.RADIO]:
		revisar(d.accion(id), "visita de día " + id)
		j.cerrar()
	revisar(not d.datos.has("casilla_radio") and not d.datos.has("casilla_libro"), "no anticipar las pistas")
	d.datos.advertida = true
	d.datos.familia = true
	d.datos.matrimonio = false
	d.datos.patrulla = false
	d.ir("buscar", "casilla", true)
	await physics_frame
	await physics_frame
	revisar(not r._autos.desvio_auto.visible and not r._objeto.visible, "no hay Clio ni llavero")
	for id in ["desvio_auto", "desvio_objeto"]:
		revisar(r._zonas[id].collision_layer == 0, "rayo desactivado " + id)
	revisar(r._autos.desvio_familia.visible and not r._autos.desvio_matrimonio.visible, "coches según decisiones")
	j.nico.position = Vector3(96, 0, 33)
	revisar(a_pie(Vector3(96, 0, 26)), "entrar desde la huella")
	c._process(.01)
	revisar(not j.afueras._lluvia.visible, "techo")
	apuntar(c.LIBRO, Vector3(94.5, 0, 26))
	revisar(d.accion(c.LIBRO), "talonario")
	revisar("CTP 219" in j.hud.parrafo.text and "RNV 058" not in j.hud.parrafo.text, "vales según decisiones")
	j.cerrar()
	revisar(d.leer().datos.get("casilla_libro", false) and d.paso == "casilla", "guardado parcial")
	revisar(c.indicacion() == Copy.t("casilla.falta_radio"), "falta radio")
	d.empezar(true)
	revisar(j.nico.position.distance_to(Vector3(96, 0, 30.4)) < .2, "retomar junto al portillo")
	revisar(d.datos.get("casilla_libro", false) and d.paso == "casilla", "retomar sin perder el talonario")
	await physics_frame
	apuntar(c.RADIO, Vector3(97.5, 0, 26))
	revisar(d.accion(c.RADIO), "sintonizar")
	revisar(d.leer().datos.get("evidencia", false) and d.paso == "auxilio", "evidencia y llamada")
	revisar(not c._estatica.playing, "apagado de la estática")
	c._process(1.)
	revisar(c._susto == 0., "no tapar la lectura")
	j.cerrar()
	c._process(.5)
	revisar(not c._lampara.visible, "golpes y corte")
	c._process(1.2)
	revisar(c._lampara.visible, "luz restablecida")
	c._process(2.)
	d.accion(c.LIBRO)
	j.cerrar()
	revisar(c._susto < 0., "no repetir el susto")
	for p in [
		Vector3(96, 0, 26), Vector3(96, 0, 22.2), Vector3(93.75, 0, 22.2), Vector3(56, 0, 14), Vector3(50, 0, 14)
	]:
		revisar(a_pie(p), "senda de regreso hasta %s, detenido en %s" % [p, j.nico.position])
	c._process(.01)
	revisar(j.afueras._lluvia.visible, "llueve al salir")
	if DisplayServer.get_name() == "headless":
		var bici = j.paseo.bici
		j.nico.position = Vector3(96, 0, 22.2)
		bici.position = Vector3(95.5, 0, 22.2)
		revisar(bici.subir(), "subir a la bici al salir de la casilla")
		var w := InputEventKey.new()
		w.keycode = KEY_W
		w.physical_keycode = KEY_W
		w.pressed = true
		Input.parse_input_event(w.duplicate())
		for destino in [Vector2(93.75, 22.2), Vector2(56, 14), Vector2(50, 14)]:
			j.nico.velocity = Vector3.ZERO
			for i in 800:
				var pos: Vector3 = j.nico.position
				var dir: Vector2 = destino - Vector2(pos.x, pos.z)
				if dir.length() < .15:
					break
				j.nico.rotation.y = atan2(-dir.x, -dir.y)
				await physics_frame
				j.nico.caminar(1.0 / 60)
				j.paseo.paso(1.0 / 60)
				revisar(i < 799, "bici detenida en %s hacia %s" % [pos, destino])
		revisar(bici.montado, "atajo completo en bici")
		w.pressed = false
		Input.parse_input_event(w.duplicate())
		bici.bajar()
	d.datos.clear()
	d.ir("buscar", "salir", true)
	revisar(r._autos.desvio_auto.visible and r._objeto.visible, "Clio sin aviso")
	d.accion(c.RADIO)
	j.cerrar()
	d.accion(c.LIBRO)
	j.cerrar()
	revisar(d.paso == "salir" and d.datos.get("evidencia", false), "exploración opcional en orden inverso")
	j.nico.position = Vector3(96, 0, 26)
	c._process(.01)
	r.fase("")
	revisar(j.afueras._lluvia.visible and not c._estatica.playing, "restaurar clima y silencio")
	revisar(not r.accion(c.LIBRO) and not r.accion(c.RADIO), "sin interacciones fuera del episodio")
	print("CASILLA DEL SERENO | fallos ", fallos)
	# La bici y los sonidos posicionales del recorrido viven fuera del nodo de mezcla.
	for reproductor in j.find_children("*", "AudioStreamPlayer3D", true, false):
		reproductor.stop()
	await j.apagar_audio_de_prueba()
	quit(int(fallos > 0))
