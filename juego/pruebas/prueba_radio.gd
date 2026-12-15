extends SceneTree
## La radio del mostrador: prender y apagar, volumen, todas las estaciones, la frecuencia muerta,
## la interferencia de la historia y que el dial recuerde todo entre una vuelta y otra.
var fallos := 0
var j
var r


func _initialize():
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle)


func tecla(k: Key):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j._input(e)


func rueda(arriba: bool):
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_WHEEL_UP if arriba else MOUSE_BUTTON_WHEEL_DOWN
	e.pressed = true
	j._input(e)


func cuadros(n: int):
	for i in n:
		await physics_frame


func segundos(t: float):
	await create_timer(t).timeout


func mirar(hacia: Vector3, desde := Vector3(-2.3, .02, 3.55)):
	var n = j.nico
	n.position = desde
	n.velocity = Vector3.ZERO
	var rumbo: Vector3 = hacia - (desde + Vector3.UP * n.altura)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	await cuadros(2)
	j.blanco = n.apuntar(j.objetos.mano)


func aviso() -> String:
	return j.hud.texto.text


## Índices de las estaciones que suenan ahora.
func sonando() -> Array:
	var lista := []
	for i in r.fuentes.size():
		if r.fuentes[i].playing:
			lista.append(i)
	return lista


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	r = j.sonido.radio
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await segundos(2.2)
	j.poner_pausa(false)

	verificar(r != null and r.fuentes.size() == 6, "seis estaciones con su fuente")
	verificar(not r.encendida and sonando().is_empty() and not r.estatica.playing, "arranca apagada y en silencio")
	for f in r.fuentes + [r.estatica]:
		verificar(
			f.bus == "Radio" and f.stream != null and f.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD,
			"fuente en bucle por el bus Radio: " + str(f.stream)
		)
		verificar(f.stream.get_length() >= 6.0, "bucle con largo: %.1f s" % f.stream.get_length())
	for i in 5:
		verificar(
			r.fuentes[i].stream.get_length() >= 20.0 and r.fuentes[i].stream.get_length() <= 40.0,
			"la estación %d dura entre 20 y 40 s" % i
		)

	# Prender desde el gabinete: AM 740, como siempre.
	await mirar(r.area.global_position)
	verificar(j.blanco == r.area, "la mira toma el gabinete: " + str(j.blanco))
	tecla(KEY_E)
	verificar(r.encendida and aviso().begins_with("AM 740"), "prender dice AM 740: " + aviso())
	await segundos(.6)
	verificar(sonando() == [0], "suena Radio Ruta: " + str(sonando()))
	verificar(r.estatica.playing and r._g_estatica < .2, "en la estación casi no hay ruido")

	# Perilla del volumen: rueda y Z X, con la perilla que gira y la ayuda que muestra el número.
	await mirar(r.area_volumen.global_position)
	verificar(j.blanco == r.area_volumen, "la mira toma la perilla del volumen: " + str(j.blanco))
	var giro: float = r.perilla_volumen.rotation.z
	for i in 4:
		rueda(true)
	verificar(is_equal_approx(r.nivel, .8), "la rueda sube el volumen: %.2f" % r.nivel)
	verificar(r.perilla_volumen.rotation.z < giro, "la perilla gira al subir")
	tecla(KEY_Z)
	verificar(is_equal_approx(r.nivel, .75), "Z baja el volumen: %.2f" % r.nivel)
	tecla(KEY_X)
	tecla(KEY_X)
	verificar(is_equal_approx(r.nivel, .85), "X sube el volumen: %.2f" % r.nivel)
	j.pista()
	verificar(
		"85 %" in j.hud.prompt.text and "Apagar la radio" in j.hud.prompt.text,
		"la ayuda muestra el volumen: " + j.hud.prompt.text
	)
	for i in 30:
		rueda(false)
	verificar(r.nivel == 0.0, "el volumen baja hasta cero")
	for i in 30:
		rueda(true)
	verificar(r.nivel == 1.0, "el volumen sube hasta cien")
	for i in 8:
		rueda(false)
	await segundos(.3)
	verificar(
		r.fuentes[0].volume_db < -12.0 and r.fuentes[0].volume_db > -30.0,
		"el volumen llega a la fuente: %.1f dB" % r.fuentes[0].volume_db
	)
	# Con algo en la mano, la rueda y Z X son del objeto, no de la radio.
	var nivel: float = r.nivel
	var algo = j.mate.mate
	# Agarrarlo desde la radio lo arrastraba casi tres metros en dos cuadros. El golpe
	# al soltarlo tapaba el aviso de la emisora. Solo simulamos la perilla bajo la mira.
	var junto_al_mate := Vector3(.37, .02, 3.25)
	var apoyo: Vector3 = algo.global_position
	await mirar(apoyo, junto_al_mate)
	tecla(KEY_E)
	await cuadros(10)
	verificar(j.objetos.mano == algo, "agarrar el mate en el mostrador")
	j.blanco = r.area_volumen
	rueda(true)
	tecla(KEY_X)
	verificar(is_equal_approx(r.nivel, nivel), "con el mate en la mano la radio no cambia")
	await mirar(apoyo, junto_al_mate)
	await process_frame
	tecla(KEY_Q)
	await cuadros(10)
	verificar(j.objetos.mano == null and j.mate.cargado, "dejar el mate sin volcar la yerba")

	# Perilla del dial: E pasa por el ruido hasta la próxima estación con nombre.
	await mirar(r.area_dial.global_position)
	verificar(j.blanco == r.area_dial, "la mira toma la perilla del dial: " + str(j.blanco))
	var vistas := {}
	var aguja: float = r.aguja.position.x
	for paso in 5:
		tecla(KEY_E)
		await cuadros(6)
		verificar(r._g_estatica > .3, "en el camino suena estática: %.2f" % r._g_estatica)
		await segundos(1.3)
		var i: int = r.actual()
		vistas[i] = true
		verificar(i >= 0 and aviso() == r.rotulo(i), "el aviso nombra la estación: " + aviso())
		verificar(sonando() == [i], "suena solo la estación %d: %s" % [i, str(sonando())])
	verificar(
		vistas.size() == 5 and not vistas.has(5), "E recorre las cinco estaciones con nombre: " + str(vistas.keys())
	)
	if r.actual() != 0 or absf(r.aguja.position.x - aguja) > .002:
		await segundos(1.0)
	verificar(r.actual() == 0 and absf(r.aguja.position.x - aguja) <= .002, "después de la vuelta vuelve a AM 740")
	# La rueda gira de a poco: entre estaciones solo ruido y la muerta aparece al fondo del dial.
	rueda(true)
	rueda(true)
	rueda(true)
	rueda(true)
	rueda(true)
	verificar(r.actual() == -1, "entre estaciones no hay ninguna")
	await segundos(.5)
	verificar(sonando().is_empty() and r._g_estatica > .5, "entre estaciones suena estática")
	var llego := -1
	for i in 100:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_WHEEL_UP
		e.pressed = true
		j._input(e)
		if r.actual() == 5:
			llego = 5
	verificar(llego == 5 and r.dial == 1.0, "la rueda llega a la frecuencia muerta")
	verificar(aviso() == r.rotulo(5) or "1580" in aviso(), "el aviso marca AM 1580: " + aviso())
	await segundos(.6)
	verificar(sonando() == [5], "suena la frecuencia muerta: " + str(sonando()))

	# Todas las estaciones desde la API de la historia.
	for i in r.ESTACIONES.size():
		r.estacion(i)
		await segundos(1.3)
		verificar(r.actual() == i and sonando() == [i], "estacion(%d) suena sola: %s" % [i, str(sonando())])
		verificar(r.fuentes[i].get_playback_position() >= 0.0, "reproduce la estación %d" % i)

	# Interferencia: la historia corta a estática y la devuelve.
	r.estacion(3)
	await segundos(1.3)
	r.interferencia(1.0)
	await segundos(.6)
	verificar(sonando().is_empty() and r._g_estatica > .5, "la interferencia deja solo ruido")
	r.interferencia(0.0)
	await segundos(.6)
	verificar(sonando() == [3], "sin interferencia vuelve la estación")

	# Apagar y prender: el dial y el volumen quedan donde estaban.
	r.volumen(.35)
	await mirar(r.area_volumen.global_position)
	tecla(KEY_E)
	verificar(not r.encendida and aviso() == "Apagué la radio.", "la perilla apaga")
	await segundos(.6)
	verificar(sonando().is_empty() and not r.estatica.playing, "apagada no suena nada")
	tecla(KEY_E)
	verificar(
		r.encendida and r.actual() == 3 and is_equal_approx(r.nivel, .35), "al prender sigue en Pampa Adentro y al 35 %"
	)
	verificar(aviso().begins_with("FM 97.3"), "el aviso dice la estación de antes: " + aviso())
	await segundos(.6)
	verificar(sonando() == [3], "vuelve a sonar Pampa Adentro")
	# El dial apagado también prende la radio.
	r.prendida(false)
	await mirar(r.area_dial.global_position)
	tecla(KEY_E)
	verificar(r.encendida, "el dial prende la radio")

	# Al cerrar el juego la radio no vuelve a arrancar sola.
	await j.apagar_audio_de_prueba()
	await cuadros(10)
	verificar(sonando().is_empty() and not r.estatica.playing, "apagar el audio calla la radio")

	print("RADIO | fallos ", fallos)
	await segundos(.2)
	quit(0 if fallos == 0 else 1)
