extends SceneTree
## Llegada por la banquina, conversación opcional, elipsis y recarga en tareas.
const Arnes = preload("res://pruebas/arnes.gd")
var j
var v
var d
var vida
var fallos := 0


func _initialize():
	# Sigue atada a El Desvío: fija su campaña mientras conviven los dos directores y queda a la vista.
	print("PENDIENTE corte3: el pasajero del micro y la garita de El Desvío; la adapta el paquete del fondo")
	set_meta(&"tn_campana", "desvio")
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://vida24_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("probar")


func ver(b: bool, detalle: String):
	if not b:
		printerr("FALLÓ ", detalle)
		fallos += 1


func caminar(hasta: String):
	for i in 1600:
		j.gente._mover(v._pasajero, .05)
		v._paso_pasajero(.05, j.nico.position)
		vida._process(.05)
		if v._estado == hasta:
			return
	ver(false, "esperaba " + hasta + ", quedó en " + v._estado)


func probar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await physics_frame
	j = current_scene
	j.prueba = true
	j.poner_pausa(false)
	j.ui.instantaneo = true
	d = j.desvio
	await Arnes.campana(j)
	v = j.vecinos
	vida = d.vida
	j.gente.set_process(false)
	v.set_process(false)
	ver(not vida._luis, "la vereda no genera otro actor al empezar")
	j.nico.position = Vector3(46, 0, 73)
	vida._process(1.)
	ver(vida._tender.is_visible_in_tree() and vida._tender.get_child_count() == 4, "ropa al sol")
	var luis = vida._luis
	ver(luis.raiz.visible and luis.area.collision_layer == 2 and luis.quieto == "trapear", "barriendo la vereda")
	j.gente._process(.1)
	var x: float = luis.mopa.position.z
	j.gente._process(.1)
	ver(not is_equal_approx(luis.mopa.position.z, x), "escoba animada")
	ver(luis.mopa.get_child(0).scale.x < .02, "el mango conserva el diámetro al girar")
	j.usar(luis.area)
	ver(j.ui.modo == "dialogo" and j.conversacion.actor == vida.LUIS, "saludar al vecino")
	var frase: String = j.ui.texto.text
	j.ui.aceptada.emit(0)
	ver(v.accion(vida.LUIS) and frase != j.ui.texto.text, "segundo saludo")
	j.ui.aceptada.emit(0)
	vida._espera = .05
	vida._process(.1)
	ver(vida._silueta.visible, "vecino detrás de la ventana")
	vida._process(3.)
	ver(not vida._silueta.visible, "vecino salió del cuadro")
	Arnes.momento(j, "tarde")
	var paso: String = d.paso
	j.nico.position = Vector3(j.edificio.VENTANILLA_X, 0, -3.25)
	caminar("viene")
	ver(
		not luis.raiz.visible and not luis.area.collision_layer and not vida._hojas.visible,
		"sin actividad en la otra cuadra"
	)
	ver(not vida.atiende("ventana"), "no se atiende de lejos")
	ver(d.accion("vec_cliente"), "se puede saludar por la calle")
	ver(v._pasajero.camino.is_empty(), "frena al conversar")
	j.ui.aceptada.emit(0)
	caminar("esperando")
	ver(v._pasajero.raiz.position.distance_to(vida.VIDRIO) < .1, "llegó al vidrio")
	ver(vida.atiende("ventana") and d.texto("ventana") == vida.prompt(), "prompt correcto")
	j.nico.position = Vector3(j.edificio.VENTANILLA_X, 0., -2.65)
	var dir: Vector3 = Vector3(j.edificio.VENTANILLA_X, 1.34, -4.) - j.nico.cam.global_position
	j.nico.rotation.y = atan2(-dir.x, -dir.z)
	j.nico.cam.rotation.x = atan2(dir.y, Vector2(dir.x, dir.z).length())
	await physics_frame
	await physics_frame
	var zona = j.nico.apuntar()
	ver(zona and zona.get_meta("id", "") == "ventana", "rayo desde el mostrador")
	if zona:
		j.usar(zona)
	ver(j.ui.modo == "dialogo" and j.ui.opciones.size() == 2, "ofrece cambiar monedas")
	j.ui.aceptada.emit(0)
	await process_frame
	ver(j.ui.modo == "dialogo" and j.ui.opciones.size() == 1, "agradecimiento")
	j.ui.aceptada.emit(0)
	ver(d.leer().datos.get("monedas", false) and d.paso == paso, "registra el favor sin avanzar la historia")
	caminar("fin")
	ver(not v._pasajero.raiz.visible and not vida.atiende("ventana"), "libera el vidrio")
	Arnes.momento(j, "tarde")
	ver(v._estado == "fin", "no pide dos veces")
	d.datos.erase("monedas")
	Arnes.momento(j, "tarde")
	caminar("esperando")
	ver(d.accion("vec_cliente"), "se puede atender desde afuera")
	j.ui.aceptada.emit(1)
	await process_frame
	ver(d.datos.has("monedas") and not d.datos.monedas and j.ui.modo == "dialogo", "se puede negar el cambio")
	j.ui.aceptada.emit(0)
	d.datos.erase("monedas")
	Arnes.momento(j, "tarde")
	caminar("esperando")
	v._paso_pasajero(56., j.nico.position)
	ver(v._estado == "vuelve" and not d.datos.has("monedas"), "se va solo si nadie lo atiende")
	Arnes.momento(j, "atardecer")
	ver(not v._pasajero.raiz.visible and not vida.atiende("ventana"), "ventana libre para el resto")
	Arnes.momento(j, "noche")
	ver(not vida._tender.visible, "levantaron la ropa antes de llover")
	d.detener()
	ver(not vida.visible and not vida.is_processing(), "limpieza al salir")
	await j.apagar_audio_de_prueba()
	print("VIDA | fallos ", fallos)
	quit(int(fallos > 0))
