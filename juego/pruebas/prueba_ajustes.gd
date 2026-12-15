extends SceneTree
## Prueba con entradas reales y preferencias aisladas de las del jugador.
var fallos := 0
var j
var archivo := "user://prueba_ajustes_%s.cfg" % OS.get_process_id()


func _initialize():
	set_meta(&"tn_archivo_ajustes", archivo)
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle)


func clic(control: Control, fraccion := .5):
	var evento := InputEventMouseButton.new()
	evento.position = control.global_position + control.size * Vector2(fraccion, .5)
	var mover := InputEventMouseMotion.new()
	mover.position = evento.position
	root.push_input(mover, true)
	evento.button_index = MOUSE_BUTTON_LEFT
	evento.pressed = true
	root.push_input(evento, true)
	evento.pressed = false
	root.push_input(evento, true)


func esc():
	var evento := InputEventKey.new()
	evento.keycode = KEY_ESCAPE
	evento.pressed = true
	root.push_input(evento, true)
	evento.pressed = false
	root.push_input(evento, true)


func tecla(k: Key):
	var evento := InputEventKey.new()
	evento.keycode = k
	evento.pressed = true
	root.push_input(evento, true)
	evento.pressed = false
	root.push_input(evento, true)


func boton_menu(texto: String) -> Button:
	for b in j.hud.menu.get_children():
		if b is Button and b.text == texto:
			return b
	return null


func foto(nombre: String):
	if DisplayServer.get_name() == "headless":
		return
	if nombre == "portada_ajustes":
		# Esperar al precalentamiento de luces y al fundido de la portada.
		await create_timer(1.8).timeout
	await process_frame
	RenderingServer.force_draw(false)
	root.get_texture().get_image().save_png("/tmp/turno_" + nombre + ".png")


func escena():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene


func ejecutar():
	await escena()
	var a = j.ajustes
	verificar(is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(0)), .75), "volumen al iniciar")
	verificar(
		(
			j.sonido._rain.bus == "Ambiente"
			and j.sonido.radio.fuentes[0].bus == "Radio"
			and j.sonido.radio.estatica.bus == "Radio"
			and j.sonido._alarma.bus == "Alertas"
			and j.sonido._motor.bus == "Efectos"
		),
		"canales"
	)
	verificar(j.sonido.canal_de("baldosa1") == "Pasos", "pisadas")
	await foto("portada_ajustes")
	clic(j.ui.botones[j.ui.opciones.find("Créditos")])
	await process_frame
	verificar(j.ui.ficha == "creditos", "créditos desde la portada")
	await foto("creditos")
	tecla(KEY_DOWN)
	tecla(KEY_ENTER)
	await process_frame
	verificar(
		(
			j.ui.ficha == "licencias"
			and "Barlow Project" in j.ui.avisos_legales.text
			and "Godot Engine contributors" in j.ui.avisos_legales.text
		),
		"atribuciones de fuentes y motor"
	)
	tecla(KEY_PAGEDOWN)
	verificar(j.ui.avisos_legales.get_v_scroll_bar().value > 0, "leer las licencias con teclado")
	esc()
	await process_frame
	verificar(j.ui.ficha == "creditos" and j.ui.seleccion == 1, "volver de las licencias")
	esc()
	await process_frame
	verificar(j.ui.ficha == "" and j.ui.opciones[j.ui.seleccion] == "Créditos", "volver desde créditos")
	clic(j.ui.botones[0])
	await process_frame
	verificar(j.ui.ficha == "brillo", "antes del primer turno")
	await foto("calibrar")
	tecla(KEY_RIGHT)
	verificar(a.valores.brillo == 52 and j.pantalla.material != null, "flechas en la calibración")
	esc()
	await process_frame
	verificar(a.valores.brillo == 50 and not a.valores.calibrado and j.pantalla.material == null, "cancelar el brillo")
	clic(j.ui.botones[j.ui.opciones.find("Ajustes")])
	await process_frame
	verificar(a.visible and not j.ui.visible, "abrir desde portada")
	await foto("ajustes")
	clic(a.controles.Master, .19)
	var nivel: int = a.valores.Master
	verificar(nivel < 25 and nivel > 10, "clic volumen general")
	clic(a.controles.Radio, 0)
	verificar(AudioServer.is_bus_mute(AudioServer.get_bus_index("Radio")), "radio al cero")
	clic(a.controles.Ambiente, .33)
	clic(a.probar)
	verificar(a.muestra.playing and a.muestra.bus == "Ambiente", "probar mezcla")
	clic(a.controles.silencio)
	verificar(AudioServer.is_bus_mute(0) and a.probar.disabled, "silenciar")
	clic(a.controles.movimiento)
	await process_frame
	verificar(a.panel_teclas.visible, "abrir editor de teclas")
	clic(a.esquemas[1])
	verificar(j.nico.movimiento == "WASD + IJKL" and "IJKL" in j.hud.controles_pausa.text, "controles alternativos")
	clic(a.teclas_botones[0])
	tecla(KEY_E)
	verificar(a.capturando == 0 and j.nico.teclas[0] == KEY_W, "E reservada para usar")
	tecla(KEY_A)
	verificar(a.capturando == 0 and j.nico.teclas[0] == KEY_W, "izquierda ya usa A")
	esc()
	verificar(a.capturando == -1 and a.panel_teclas.visible, "Esc cancela la captura")
	var asignar := [KEY_UP, KEY_J, KEY_K, KEY_L]
	for i in 4:
		clic(a.teclas_botones[i])
		tecla(asignar[i])
		verificar(j.nico.teclas[i] == asignar[i] and a.capturando == -1, "tecla individual %d" % i)
	verificar("↑ J K L" in j.hud.controles_pausa.text, "ayuda de pausa personalizada")
	verificar(not a.teclas_validas([KEY_B, KEY_B, KEY_K, KEY_DOWN]), "repetida en disco")
	verificar(not a.teclas_validas([KEY_W, KEY_E, KEY_S, KEY_D]), "reservada en disco")
	verificar(not a.teclas_validas([KEY_A]), "lista incompleta")
	var direcciones := [Vector3.FORWARD, Vector3.LEFT, Vector3.BACK, Vector3.RIGHT, Vector3.ZERO]
	var codigos := asignar + [KEY_W]
	for i in codigos.size():
		var evento := InputEventKey.new()
		evento.keycode = codigos[i]
		evento.physical_keycode = codigos[i]
		evento.pressed = true
		Input.parse_input_event(evento)
		Input.flush_buffered_events()
		verificar(j.nico.direccion_marcha() == direcciones[i], "marcha con %d" % codigos[i])
		verificar(j.nico.direccion_mirada() == Vector2.ZERO, "la tecla no mueve la cámara")
		var soltar := evento.duplicate() as InputEventKey
		soltar.pressed = false
		Input.parse_input_event(soltar)
		Input.flush_buffered_events()
	await foto("teclas")
	esc()
	verificar(a.visible and not a.panel_teclas.visible and a.controles.movimiento.has_focus(), "volver a Ajustes")
	clic(a.controles.intensidad, .4)
	verificar(j.nico.intensidad_balanceo > .25 and j.nico.intensidad_balanceo < .55, "balanceo graduable")
	clic(a.controles.lineas)
	verificar(j.pantalla.material != null and j.pantalla.material.get_shader_parameter("trama") > 0, "efecto de TV")
	clic(a.controles.balanceo)
	clic(a.controles.campo, .85)
	clic(a.controles.sensibilidad, .8)
	verificar(not j.nico.balanceo and j.nico.cam.fov > 75 and j.nico.sensibilidad > .004, "cámara")
	# Alta, Media, Baja: sin multimuestreo ni sombras y la vista al 75 %.
	clic(a.controles.calidad)
	verificar(a.valores.calidad == "Media" and j.vista.msaa_3d == Viewport.MSAA_2X, "calidad media")
	verificar(
		j.luces.nivel == "medio" and j.luces.env.glow_enabled and not j.luces.espejo_permitido(), "luces en media"
	)
	clic(a.controles.calidad)
	verificar(
		(
			a.valores.calidad == "Baja"
			and j.vista.size == Vector2i(432, 243)
			and j.vista.msaa_3d == Viewport.MSAA_DISABLED
			and not j.clima._rayo.shadow_enabled
		),
		"calidad baja"
	)
	verificar(j.luces.nivel == "bajo" and not j.luces.env.glow_enabled and not j.luces.reflejo_activo, "luces en baja")
	esc()
	verificar(not a.visible and j.ui.visible and j.ui.modo == "inicio" and not a.muestra.playing, "volver a portada")
	await j.apagar_audio_de_prueba()
	await create_timer(.12).timeout
	await escena()
	a = j.ajustes
	verificar(a.valores.Master == nivel and AudioServer.is_bus_mute(0) and not j.nico.balanceo, "persistencia")
	verificar(a.valores.calidad == "Baja" and j.vista.size == Vector2i(432, 243), "persistencia de la calidad")
	verificar(
		(
			j.nico.teclas == asignar
			and j.nico.movimiento == "↑ J K L"
			and a.valores.lineas
			and j.pantalla.material != null
		),
		"persistencia de controles y filtro"
	)
	verificar(j.luces.nivel == "bajo" and not j.luces.env.glow_enabled, "las luces arrancan con la calidad guardada")
	verificar(AudioServer.bus_count == j.sonido.buses(), "sin duplicar canales")
	j.historia.ritmo = ""
	clic(j.ui.botones[0])
	await process_frame
	tecla(KEY_LEFT)
	tecla(KEY_ENTER)
	await process_frame
	verificar(a.valores.calibrado and a.valores.brillo == 48, "confirmar brillo")
	var cfg := ConfigFile.new()
	verificar(cfg.load(archivo) == OK and cfg.get_value("ajustes", "calibrado", false), "calibración guardada")
	esc()
	await process_frame
	verificar(j.pausa, "pausa durante la intro")
	# Sobre un cartel el fondo sigue negro y no hay «Volver a la caja».
	verificar(j.ui.visible and j.ui.modo == "corte", "la pausa sobre el cartel destapa el mundo")
	verificar(j.hud.boton_caja.disabled, "«Volver a la caja» sobre un cartel")
	# Un doble clic en «Volver al título» no cae en el «Sí» de la confirmación.
	clic(boton_menu("Volver al título"))
	clic(boton_menu("Volver al título"))
	await process_frame
	verificar(j.hud.confirma.visible and j.is_processing_input(), "el doble clic se saltea «¿Seguro?»")
	esc()
	verificar(not j.hud.confirma.visible and j.pausa, "Esc cierra «¿Seguro?»")
	# Si se sale de pantalla completa desde el sistema, Ajustes lo muestra y otro ajuste no la vuelve a poner.
	a.valores.pantalla = true
	clic(j.hud.boton_ajustes)
	await process_frame
	verificar(a.visible and j.pausa, "abrir desde pausa")
	verificar(
		not a.valores.pantalla and a.controles.pantalla.text == "No", "salir de pantalla completa desde el sistema"
	)
	a.valores.pantalla = true
	a.cambiar("Radio", 40)
	verificar(not a.valores.pantalla, "otro ajuste vuelve a poner la pantalla completa")
	# El interruptor parte de lo que muestra la ventana, no del valor viejo.
	a.valores.pantalla = true
	clic(a.controles.pantalla)
	verificar(a.valores.pantalla, "el interruptor de pantalla completa invierte el valor viejo")
	a.valores.pantalla = false
	var reloj: float = j.historia.reloj
	await create_timer(.15).timeout
	verificar(j.historia.reloj == reloj, "historia en pausa")
	for b in a.get_children():
		if b is Button and b.text == "Restablecer":
			clic(b)
	verificar(
		j.nico.teclas == [KEY_W, KEY_A, KEY_S, KEY_D] and "WASD" in j.hud.controles_pausa.text, "restablecer movimiento"
	)
	verificar(a.valores == a.iniciales() and not AudioServer.is_bus_mute(0), "restablecer")
	verificar(j.vista.size == Vector2i(576, 324) and j.clima._rayo.shadow_enabled, "restablecer la calidad")
	verificar(j.luces.nivel == "alto" or a.valores.calidad != "Alta", "restablecer las luces")
	for b in a.get_children():
		if b is Button and b.text.begins_with("Volver"):
			clic(b)
	verificar(not a.visible and j.hud.menu.visible and j.pausa, "volver a pausa")
	verificar(j.ui.visible, "volver de Ajustes destapa el mundo detrás del cartel")
	# W y S recorren la pausa, E elige.
	tecla(KEY_W)
	verificar(j.hud.seguir.has_focus(), "W en la pausa")
	tecla(KEY_S)
	verificar(j.hud.boton_ajustes.has_focus(), "S en la pausa")
	tecla(KEY_W)
	tecla(KEY_E)
	verificar(not j.pausa and j.ui.visible and j.historia.etapa == "intro", "seguir")
	# En una charla o encerrado con Mariana, «Volver a la caja» no saca a Nico de la escena.
	j.ui.limpiar()
	j.conversacion.activo = true
	j.poner_pausa(true)
	verificar(j.hud.boton_caja.disabled, "«Volver a la caja» en medio de una charla")
	j.poner_pausa(false)
	j.conversacion.activo = false
	var etapa: String = j.historia.etapa
	j.historia.etapa = "refugio"
	j.poner_pausa(true)
	verificar(j.hud.boton_caja.disabled, "«Volver a la caja» en el refugio")
	j.historia.etapa = etapa
	j.poner_pausa(false)
	j.poner_pausa(true)
	verificar(not j.hud.boton_caja.disabled, "«Volver a la caja» en el turno")
	j.poner_pausa(false)
	await j.apagar_audio_de_prueba()
	await create_timer(.15).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(archivo))
	print("Ajustes · fallos ", fallos)
	quit(1 if fallos else 0)
