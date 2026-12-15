extends SceneTree
## Dirección de cámara sin ventana: el fundido de la intro, el de las 03:12, el plano antes de los carteles
## de cada final (y que se pueda saltar) y la cámara de los últimos cinco minutos, que al terminar deja la
## vista de Nico derecha y con su campo de visión.
const Copy = preload("res://copy.gd")
const Escenas = preload("res://escenas_dev.gd")
var j
var h
var d
var fallos := 0


func _initialize():
	set_meta(&"tn_archivo_ajustes", "user://prueba_camara_%d.cfg" % OS.get_process_id())
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if ok:
		return
	printerr("FALLÓ ", detalle, "  etapa=", h.etapa, "  menú=", j.ui.modo)
	fallos += 1


## Después del cuadro de física: la dirección descuenta lo suyo al empezar cada vuelta de física.
func esperar(segundos: float):
	await create_timer(segundos).timeout
	await physics_frame
	await process_frame


func hasta(condicion: Callable, tope: float) -> float:
	# El fundido usa tiempo de simulación, incluso con --fixed-fps.
	var transcurrido := 0.0
	while not condicion.call() and transcurrido < tope:
		await physics_frame
		transcurrido += root.get_physics_process_delta_time()
	return transcurrido


func derecha(detalle: String):
	var cam: Camera3D = j.nico.cam
	verificar(is_zero_approx(cam.rotation.z), detalle + ": la cámara queda derecha (%.4f)" % cam.rotation.z)
	verificar(absf(cam.fov - j.nico.campo_visual) < .05, detalle + ": campo de visión de Ajustes (%.2f)" % cam.fov)
	verificar(d.lente.modulate.a < .01, detalle + ": el lente se abre del todo")
	verificar(j.vista.get_camera_3d() == cam, detalle + ": la vista es la de Nico")


func intro():
	h.ensayo = true
	h.elegir_modo(Copy.t("portada.empezar_historia"))
	verificar(h.etapa == "intro" and j.ui.modo == "corte", "el relato abre la noche")
	j.ui._cerrar_relato()
	j.ui.relato_fin.emit()
	await hasta(func(): return h.etapa == "relevo", 3.0)
	verificar(h.etapa == "relevo", "del relato al relevo")
	verificar(d.velo.color.a > .9, "el relato se funde sobre negro (%.2f)" % d.velo.color.a)
	verificar(d.amplificador.volume_db < -10.0, "el sonido arranca bajo (%.1f)" % d.amplificador.volume_db)
	await esperar(.8)
	var medio: float = d.velo.color.a
	verificar(medio > .05 and medio < .98, "la caja aparece de a poco (%.2f)" % medio)
	await esperar(1.6)
	verificar(d.velo.color.a < .01 and not d.velo.visible, "el velo se levanta")
	verificar(absf(d.amplificador.volume_db) < .1, "el sonido vuelve entero")
	verificar(j.ui.modo == "", "sin pantalla encima después de la intro")


func salto():
	Escenas.iniciar(j, 8, true, false)
	h.cambio("salto")
	j.ui.corte("03:12", Copy.t("cierre.cafe_0312"))
	await esperar(1.9)
	verificar(d.amplificador.volume_db < -20.0, "el café apaga la estación (%.1f)" % d.amplificador.volume_db)
	await hasta(func(): return h.etapa == "partida", 8.0)
	verificar(h.etapa == "partida", "del cartel a las 03:12")
	verificar(d.velo.color.a > .9, "las 03:12 arrancan en negro")
	verificar(d.amplificador.volume_db < -5.0, "y con el sonido bajo (%.1f)" % d.amplificador.volume_db)
	await esperar(1.2)
	verificar(d.velo.color.a > .05 and d.velo.color.a < .99, "la imagen vuelve de a poco")
	await esperar(1.8)
	verificar(d.velo.color.a < .01, "las 03:12 se ven")
	verificar(absf(d.amplificador.volume_db) < .1, "el sonido de las 03:12 vuelve entero")


## Cada recorrido termina con su plano, entre 6 y 10 segundos de imagen antes del primer cartel.
func final(ruta: String, pidio: String, esperado: String, saltar: bool):
	Escenas.iniciar(j, 19 if ruta == "amanecer" else 20, true, false)
	await physics_frame
	h.pidio = pidio
	var entorno: Environment = j.plano_final._entorno
	var noche: Color = entorno.background_color
	h.terminar(ruta)
	var p = j.plano_final
	var detalle := ruta + "/" + esperado
	verificar(p.activo and p.id == esperado, detalle + ": el plano que corresponde (" + p.id + ")")
	verificar(j.ui.modo == "plano" and h.etapa == "fin", detalle + ": los carteles esperan")
	verificar(not j.hud.reloj.visible, detalle + ": sin reloj sobre el plano")
	await esperar(p.ENTRA + .3)
	verificar(j.vista.get_camera_3d() == p.cam, detalle + ": cámara propia")
	verificar(h.reloj < .01, detalle + ": la hora del final no corre durante el plano")
	if saltar:
		await esperar(1.0)
		j.ui.entrada(_tecla(KEY_E))
		var corto := await hasta(func(): return j.ui.modo == "corte", 4.0)
		verificar(j.ui.modo == "corte" and corto < p.CIERRA + .6, detalle + ": se salta (%.1f s)" % corto)
	else:
		await esperar(2.0)
		if p.plano.get("alba", false):
			verificar(entorno.background_color != noche, detalle + ": aclara")
		if p.plano.get("renault", false):
			verificar(j.playa.moviendo and not j.playa._faros.visible, detalle + ": el Renault se va sin luces")
		var resto := await hasta(func(): return j.ui.modo == "corte", 12.0)
		var imagen: float = p.ENTRA + .3 + 2.0 + resto
		verificar(
			imagen >= 6.0 + p.ENTRA and imagen <= 10.0 + p.ENTRA + .5,
			detalle + ": dura entre 6 y 10 segundos (%.1f)" % (imagen - p.ENTRA)
		)
	verificar(j.ui.modo == "corte", detalle + ": después vienen los carteles")
	if esperado == "amanecer":
		verificar(entorno.background_color == noche, detalle + ": la noche vuelve a su luz")
	verificar(j.vista.get_camera_3d() == j.nico.cam, detalle + ": vuelve la cámara de Nico")
	verificar(j.hud.reloj.visible, detalle + ": el reloj vuelve")
	if esperado == "renault":
		verificar(j.playa._estado == "ruta" and not j.playa.coche.visible, detalle + ": el Renault queda en la ruta")
	await esperar(3.0)
	verificar(d.velo.color.a < .01, detalle + ": el velo se levanta detrás del cartel")
	verificar(absf(d.amplificador.volume_db) < 1.5, detalle + ": el sonido vuelve (%.1f)" % d.amplificador.volume_db)


func _tecla(k: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	return e


## Golpes a la espalda de la mirada: la vista se ladea hacia la chapa sin llegar del todo.
func golpes(balanceo: bool) -> float:
	j.ajustes.valores.balanceo = balanceo
	Escenas.iniciar(j, 16, true, false)
	var cam: Camera3D = j.nico.cam
	var hacia: Vector3 = h.CHAPA - cam.global_position
	var a_chapa := atan2(-hacia.x, -hacia.z)
	j.nico.rotation.y = a_chapa + 1.0
	var antes: float = absf(angle_difference(j.nico.rotation.y, a_chapa))
	await esperar(2.0)
	var despues: float = absf(angle_difference(j.nico.rotation.y, a_chapa))
	var giro := antes - despues
	var lado := "con balanceo" if balanceo else "sin balanceo"
	verificar(despues > .2, lado + ": no le gira la cabeza entera (%.2f)" % despues)
	if balanceo:
		verificar(giro > .12, "los golpes ladean la mirada (%.2f rad)" % giro)
		verificar(cam.fov < j.nico.campo_visual - 2.0, "los golpes cierran el campo (%.1f)" % cam.fov)
		verificar(d.lente.modulate.a > .15, "los golpes cierran el lente (%.2f)" % d.lente.modulate.a)
	else:
		verificar(cam.fov > j.nico.campo_visual - 2.0, "sin balanceo casi no cierra el campo (%.1f)" % cam.fov)
	# Con la mirada en otro lado, el mouse sigue mandando: un giro a mano se suma al del golpe.
	return giro


func ultimos():
	var con: float = await golpes(true)
	var sin: float = await golpes(false)
	verificar(sin < con * .4, "sin balanceo el foco es mínimo (%.2f contra %.2f)" % [sin, con])
	j.ajustes.valores.balanceo = true
	# Refugio con Mariana: el lente se cierra y el cuadro se ladea apenas.
	Escenas.iniciar(j, 17, true, false)
	await esperar(3.0)
	verificar(absf(j.nico.cam.rotation.z) > .0005, "en el refugio el cuadro se ladea")
	verificar(j.nico.cam.fov < j.nico.campo_visual - 3.0, "en el refugio el lente se cierra")
	# Una charla en el medio: la cámara de la charla manda y al cerrarla no queda nada torcido.
	j.conversacion.empezar("mariana")
	await esperar(.3)
	j.conversacion.cortar()
	await physics_frame
	# Retirada: los nudillos en el paño y después la luz de la ruta.
	h.cambio("retirada")
	await hasta(func(): return h.tramo >= 1, 14.0)
	await esperar(.5)
	verificar(j.nico.cam.fov < j.nico.campo_visual - 2.0, "los nudillos del paño cierran el campo")
	# El final: todo vuelve a su lugar antes de los carteles.
	h.pidio = "comisaria"
	h.cambio("planilla", "03:41")
	await esperar(4.5)
	derecha("después de la retirada")
	h.terminar("amanecer")
	await hasta(func(): return j.ui.modo == "corte", 14.0)
	derecha("en los carteles")


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	h = j.historia
	d = j.direccion
	h.ritmo = ""
	h.partida = "user://prueba_camara_%d.cfg" % OS.get_process_id()
	Engine.time_scale = 2.0
	await intro()
	print("CÁMARA | intro")
	await salto()
	print("CÁMARA | 03:12")
	await final("seguir", "", "planilla", false)
	await final("amanecer", "comisaria", "amanecer", false)
	await final("amanecer", "mariana", "renault", false)
	await final("amanecer", "comisaria", "amanecer", true)
	print("CÁMARA | finales")
	await ultimos()
	print("CÁMARA | últimos cinco minutos")
	Engine.time_scale = 1.0
	DirAccess.remove_absolute(ProjectSettings.globalize_path(h.partida))
	await j.apagar_audio_de_prueba()
	print("CÁMARA | fallos=", fallos)
	quit(fallos)
