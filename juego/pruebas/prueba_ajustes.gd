extends SceneTree
## Prueba con entradas reales y preferencias aisladas de las del jugador.
const Copy = preload("res://copy.gd")
const Nico = preload("res://nico.gd")
const Arnes = preload("res://pruebas/arnes.gd")
var fallos := 0
var j
var archivo := "user://prueba_ajustes_%s.cfg" % OS.get_process_id()


func _initialize():
	set_meta(&"tn_partida", "user://qa_ajustes_%d.cfg" % OS.get_process_id())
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


func boton_mouse(indice: MouseButton):
	var evento := InputEventMouseButton.new()
	evento.button_index = indice
	evento.pressed = true
	root.push_input(evento, true)
	evento.pressed = false
	root.push_input(evento, true)


func ficha(a, nombre: String):
	clic(a.pestanas[nombre])
	await process_frame


func evento_tecla(k: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = true
	return e


## Un ajustes.cfg de la 1.0 (sin teclas) y uno del trabajo en curso (con teclas, sin acciones) se leen
## sin perder nada; lo nuevo queda de fábrica.
func migracion(a):
	a.valores = a.INICIAL.duplicate()
	a.leer("res://pruebas/datos/ajustes_1_0.cfg")
	var v: Dictionary = a.valores
	verificar(
		(
			v.Master == 33
			and v.Radio == 41
			and v.campo == 72
			and v.lineas
			and v.movimiento == "WASD + IJKL"
			and v.letra == "Grande"
			and v.calidad == "Media"
			and not v.balanceo
		),
		"migración 1.0: conserva lo guardado"
	)
	verificar(
		v.teclas == a.INICIAL.teclas and v.acciones == Nico.ACCIONES and v.subtitulos and v.estetica == "PS2",
		"migración 1.0: lo nuevo de fábrica"
	)
	verificar(
		v.aviso_version == 0 and j.ui._pide_aviso(Copy.t("menu.continuar")), "migración 1.0: vuelve a ver el aviso"
	)
	a.valores = a.INICIAL.duplicate()
	a.leer("res://pruebas/datos/ajustes_1_0_1_wip.cfg")
	v = a.valores
	verificar(
		(
			v.Master == 48
			and v.movimiento == "personal"
			and v.teclas == [KEY_UP, KEY_J, KEY_K, KEY_L]
			and v.letra == "Chico"
			and v.calidad == "Baja"
			and v.acciones == Nico.ACCIONES
		),
		"migración del trabajo en curso"
	)
	a.valores = a.iniciales()
	a.aplicar()


func boton_menu(texto: String) -> Button:
	for b in j.hud.menu.get_children():
		if b is Button and b.text.to_lower() == texto.to_lower():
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
	verificar(j.ui.ficha == "aviso" and a.valores.aviso_version == 0, "el aviso de contenido antes de empezar")
	await foto("aviso")
	tecla(KEY_ENTER)
	await process_frame
	verificar(j.ui.ficha == "brillo" and a.valores.aviso_version == j.ui.AVISO, "después del aviso, el brillo")
	var visto := ConfigFile.new()
	verificar(
		visto.load(archivo) == OK and visto.get_value("ajustes", "aviso_version", 0) == j.ui.AVISO,
		"el aviso visto se guarda"
	)
	await foto("calibrar")
	tecla(KEY_RIGHT)
	verificar(a.valores.brillo == 52 and j.pantalla.material != null, "flechas en la calibración")
	esc()
	await process_frame
	verificar(a.valores.brillo == 50 and not a.valores.calibrado and j.pantalla.material == null, "cancelar el brillo")
	clic(j.ui.botones[j.ui.opciones.find("Ajustes")])
	await process_frame
	verificar(a.visible and not j.ui.visible, "abrir desde portada")
	verificar(a.ficha == "sonido" and a.controles.Master.is_visible_in_tree(), "abre en la ficha de sonido")
	verificar(not a.controles.calidad.is_visible_in_tree(), "lo de otra ficha no se ve")
	await foto("ajustes")
	tecla(KEY_LEFT)
	verificar(a.ficha == "texto" and a.pestanas.texto.has_focus(), "desde Sonido a Texto con izquierda")
	tecla(KEY_RIGHT)
	tecla(KEY_DOWN)
	verificar(a.controles.Master.has_focus(), "bajar al primer volumen")
	tecla(KEY_UP)
	verificar(a.pestanas.sonido.has_focus(), "volver a la pestaña activa")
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
	clic(a.controles.salida)
	verificar(a.valores.salida == "auriculares", "salida de audio en auriculares")
	await ficha(a, "controles")
	verificar(
		a.controles.movimiento.is_visible_in_tree() and not a.controles.Master.is_visible_in_tree(), "ficha controles"
	)
	await foto("ajustes_controles")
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
	verificar(not a.teclas_validas([KEY_W, KEY_E, KEY_S, KEY_D]), "una tecla de acción no camina")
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
	# Las acciones también se reasignan: dejar pasa a la G, inspeccionar al clic del medio.
	clic(a.acciones_botones.dejar)
	verificar(a.capturando_accion == "dejar", "esperar la tecla de dejar")
	tecla(KEY_G)
	verificar(j.nico.acciones.dejar == KEY_G and a.capturando_accion == "", "dejar con la G")
	verificar(Copy.t("ayuda.dejar") == "[G]  Dejar", "la ayuda lee la tecla nueva: " + Copy.t("ayuda.dejar"))
	verificar(j.hud.tecla("dejar") == "[G]  ", "el formato de la ayuda con la tecla nueva")
	clic(a.acciones_botones.inspeccionar)
	boton_mouse(MOUSE_BUTTON_MIDDLE)
	verificar(j.nico.acciones.inspeccionar == -MOUSE_BUTTON_MIDDLE, "inspeccionar con el clic del medio")
	verificar("Clic medio" in Copy.t("ayuda.inspeccionar"), "el botón del mouse con nombre")
	clic(a.acciones_botones.usar)
	tecla(KEY_G)
	verificar(j.nico.acciones.usar == KEY_E and a.capturando_accion == "usar", "usar no le saca la G a dejar")
	tecla(KEY_J)
	verificar(j.nico.acciones.usar == KEY_E, "usar no toma una tecla de caminar")
	tecla(KEY_ENTER)
	verificar(j.nico.acciones.usar == KEY_E, "Enter no se asigna")
	esc()
	verificar(a.capturando_accion == "" and a.panel_teclas.visible, "Esc cancela la acción")
	clic(a.acciones_botones.correr)
	tecla(KEY_CTRL)
	verificar(j.nico.acciones.correr == KEY_CTRL, "apurar con Ctrl")
	# Lo que se aprieta llega al juego con la tecla de fábrica; lo que quedó libre no hace nada.
	var traducida = j.nico.traducir(evento_tecla(KEY_G))
	verificar(traducida is InputEventKey and traducida.keycode == KEY_Q, "la G deja")
	traducida = j.nico.traducir(evento_tecla(KEY_Q))
	verificar(traducida is InputEventKey and traducida.keycode == KEY_NONE, "la Q ya no deja")
	traducida = j.nico.traducir(evento_tecla(KEY_K))
	verificar(traducida is InputEventKey and traducida.keycode == KEY_DOWN, "retroceder llega como flecha")
	var medio := InputEventMouseButton.new()
	medio.button_index = MOUSE_BUTTON_MIDDLE
	medio.pressed = true
	traducida = j.nico.traducir(medio)
	verificar(
		traducida is InputEventMouseButton and traducida.button_index == MOUSE_BUTTON_RIGHT, "el medio inspecciona"
	)
	var derecho := medio.duplicate() as InputEventMouseButton
	derecho.button_index = MOUSE_BUTTON_RIGHT
	traducida = j.nico.traducir(derecho)
	verificar(
		not (traducida is InputEventMouseButton and traducida.button_index == MOUSE_BUTTON_RIGHT), "el derecho ya no"
	)
	# Rótulos de teclas: la posición física se lee con la letra del teclado de quien juega.
	verificar(Nico.nombre(KEY_SHIFT) == "Shift" and Nico.nombre(-MOUSE_BUTTON_RIGHT) == "Clic der.", "nombres fijos")
	var esperado := "WASD"
	if DisplayServer.get_name() != "headless":
		esperado = ""
		for k in [KEY_W, KEY_A, KEY_S, KEY_D]:
			var leida := DisplayServer.keyboard_get_label_from_physical(k)
			esperado += OS.get_keycode_string(leida if leida != KEY_NONE else k)
	verificar(j.nico.rotular_esquema("WASD") == esperado, "WASD con las letras del teclado: " + esperado)
	verificar(a.esquemas[0].text.ends_with(esperado), "el esquema rápido con las letras del teclado")
	await foto("teclas")
	esc()
	verificar(a.visible and not a.panel_teclas.visible and a.controles.movimiento.has_focus(), "volver a Ajustes")
	verificar("Ctrl" in a.resumen_teclas.text and "↑ J K L" in a.resumen_teclas.text, "resumen de teclas")
	# Mouse: eje invertido y suavizado.
	clic(a.controles.invertir_y)
	var pitch: float = j.nico.cam.rotation.x
	j.nico.mirar(Vector2(0, 10))
	verificar(j.nico.cam.rotation.x > pitch, "eje vertical invertido")
	j.nico.mirar(Vector2(0, -10))
	clic(a.controles.invertir_y)
	clic(a.controles.suavizado, .6)
	verificar(j.nico.suavizado > .3, "suavizado del mouse")
	var yaw: float = j.nico.rotation.y
	j.nico.mirar(Vector2(100, 0))
	verificar(is_equal_approx(j.nico.rotation.y, yaw), "con suavizado la mirada no salta")
	j.nico._process(.05)
	verificar(j.nico.rotation.y < yaw and j.nico.rotation.y > yaw - 100 * j.nico.sensibilidad, "llega de a poco")
	for i in 60:
		j.nico._process(.05)
	verificar(is_equal_approx(j.nico.rotation.y, yaw - 100 * j.nico.sensibilidad), "y llega entera")
	clic(a.controles.suavizado, 0)
	verificar(j.nico.suavizado == 0.0, "sin suavizado")
	clic(a.controles.sensibilidad, .8)
	verificar(j.nico.sensibilidad > .004, "sensibilidad")
	await ficha(a, "imagen")
	verificar(a.controles.calidad.is_visible_in_tree(), "ficha imagen")
	await foto("ajustes_imagen")
	clic(a.controles.intensidad, .4)
	verificar(j.nico.intensidad_balanceo > .25 and j.nico.intensidad_balanceo < .55, "balanceo graduable")
	clic(a.controles.lineas)
	verificar(j.pantalla.material != null and j.pantalla.material.get_shader_parameter("trama") > 0, "efecto de TV")
	clic(a.controles.balanceo)
	clic(a.controles.campo, .85)
	verificar(not j.nico.balanceo and j.nico.cam.fov > 75 and j.nico.cabeceo < 1.0, "cámara")
	# De fábrica la calidad es Automática (equipo.gd); el primer clic la deja a mano en Alta.
	verificar(a.valores.automatica and a.controles.calidad.text == "Automática", "calidad automática de fábrica")
	clic(a.controles.calidad)
	verificar(a.valores.calidad == "Alta" and not a.valores.automatica, "de automática a alta")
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
	# Efectos retro: sin la estética del paquete de arte, la vista y su filtro.
	clic(a.controles.estetica)
	verificar(a.valores.estetica == "Suave", "estética suave")
	if not (j.luces and j.luces.has_method("estetica")):
		verificar(j.pantalla.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR, "suave filtra la vista")
		clic(a.controles.estetica)
		verificar(j.vista.size == Vector2i(864, 486), "nítida dibuja al doble: " + str(j.vista.size))
		clic(a.controles.estetica)
		verificar(
			j.pantalla.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST and j.vista.size == Vector2i(432, 243),
			"vuelve a PS2"
		)
	else:
		a.cambiar("estetica", "PS2")
	# Menos destellos: relámpagos tenues, alertas sin picos, menos cabeceo.
	clic(a.controles.destellos)
	var alertas := AudioServer.get_bus_index("Alertas")
	verificar(
		j.clima.tenue < .5 and j.nico.cabeceo < .5 and AudioServer.get_bus_effect_count(alertas) > 0, "menos destellos"
	)
	j.clima.relampago(true)
	for i in 6:
		j.clima._process(.016)
	verificar(j.clima.destello * j.clima.tenue < .35, "el fogonazo llega tenue")
	clic(a.controles.destellos)
	verificar(j.clima.tenue == 1.0 and AudioServer.get_bus_effect_count(alertas) == 0, "destellos de vuelta")
	# Texto: subtítulos, fondo, velocidad, rótulos y Muy grande.
	await ficha(a, "texto")
	await foto("ajustes_texto")
	clic(a.controles.subtitulos)
	verificar(not j.hud.subtitulos and not a.controles.fondo.editable, "subtítulos apagados")
	clic(a.controles.subtitulos)
	clic(a.controles.fondo, .5)
	verificar(j.hud.opacidad > .3 and j.hud.opacidad < .7, "fondo de los subtítulos")
	clic(a.controles.velocidad)
	clic(a.controles.velocidad)
	verificar(a.valores.velocidad == "instante" and j.hud.velocidad_texto == 0.0, "texto al instante")
	clic(a.controles.rotulos)
	verificar(j.hud.rotulos_sonido, "rótulos de sonido")
	for i in 2:
		clic(a.controles.letra)
	verificar(a.valores.letra == "Muy grande" and is_equal_approx(j.hud.escala, 1.35), "Muy grande")
	verificar(j.hud.prompt.get_theme_font_size("font_size") >= 18 and j.nico.lupa < 37.0, "la ayuda y la lupa crecen")
	await foto("ajustes_muy_grande")
	for escala in j.hud.ESCALAS:
		a.cambiar("letra", escala)
		for nombre in a.FICHAS:
			await ficha(a, nombre)
			if nombre == "sonido" and escala == "Muy grande":
				await foto("ajustes_sonido_grande")
			for c in a.de_ficha[nombre]:
				if c is Label:
					verificar(c.get_rect().end.x <= 1072, "texto fuera de pantalla en " + nombre + ": " + c.text)
				if c is Button:
					var letra: Font = c.get_theme_font("font")
					var px: int = c.get_theme_font_size("font_size")
					var ancho := letra.get_string_size(c.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
					verificar(ancho <= c.size.x, "botón recortado en " + nombre + ": " + c.text)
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
	verificar(
		(
			j.nico.acciones.dejar == KEY_G
			and j.nico.acciones.inspeccionar == -MOUSE_BUTTON_MIDDLE
			and j.nico.acciones.correr == KEY_CTRL
			and Copy.t("ayuda.dejar") == "[G]  Dejar"
		),
		"persistencia de las acciones"
	)
	verificar(
		(
			a.valores.letra == "Muy grande"
			and is_equal_approx(j.hud.escala, 1.35)
			and a.valores.rotulos
			and a.valores.velocidad == "instante"
			and a.valores.salida == "auriculares"
		),
		"persistencia de lectura y sonido"
	)
	# Las ayudas aprendidas se recuerdan entre partidas.
	for i in 3:
		j.hud.usado("dejar")
	verificar(j.hud.conoce("dejar") and not j.hud.conoce("tirar"), "la ayuda aprende")
	verificar(AudioServer.bus_count == j.sonido.buses(), "sin duplicar canales")
	j.historia.ritmo = ""
	verificar(a.valores.aviso_version == j.ui.AVISO, "persistencia del aviso visto")
	clic(j.ui.botones[0])
	await process_frame
	# Una partida nueva muestra el aviso siempre, aunque ya se haya visto.
	verificar(j.ui.ficha == "aviso", "partida nueva: el aviso otra vez")
	tecla(KEY_ENTER)
	await process_frame
	verificar(j.ui.ficha == "brillo", "sin calibrar, sigue el brillo")
	tecla(KEY_LEFT)
	tecla(KEY_ENTER)
	await process_frame
	verificar(a.valores.calibrado and a.valores.brillo == 48, "confirmar brillo")
	var cfg := ConfigFile.new()
	verificar(cfg.load(archivo) == OK and cfg.get_value("ajustes", "calibrado", false), "calibración guardada")
	esc()
	await process_frame
	verificar(j.pausa, "pausa durante la intro")
	# Con el esquema propio la pausa se recorre con las teclas de caminar: ↑ y K. La S ya no hace nada.
	j.hud.seguir.grab_focus()
	tecla(KEY_K)
	verificar(j.hud.boton_ajustes.has_focus(), "retroceder (K) baja en la pausa")
	tecla(KEY_S)
	verificar(j.hud.boton_ajustes.has_focus(), "la S libre no mueve la pausa")
	tecla(KEY_UP)
	verificar(j.hud.seguir.has_focus(), "avanzar (↑) sube en la pausa")
	verificar("[G]  Dejar" in j.hud.controles_pausa.text, "la pausa muestra la tecla de dejar")
	verificar("[Esc]  Pausa" in j.hud.controles_atajos.text, "los atajos van en otra columna")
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
	await ficha(a, "imagen")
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
	# El aviso de contenido ya visto no es una preferencia: restablecer no lo trae de vuelta.
	var de_fabrica: Dictionary = a.iniciales()
	de_fabrica.aviso_version = j.ui.AVISO
	verificar(a.valores == de_fabrica and not AudioServer.is_bus_mute(0), "restablecer")
	verificar(j.nico.acciones == Nico.ACCIONES and Copy.t("ayuda.dejar") == "[Q]  Dejar", "restablecer las acciones")
	verificar(not j.hud.conoce("dejar") and is_equal_approx(j.hud.escala, 1.0), "restablecer las ayudas y la letra")
	verificar(j.vista.size == Vector2i(576, 324) and j.clima._rayo.shadow_enabled, "restablecer la calidad")
	verificar(j.luces.nivel == "alto" or a.valores.calidad != "Alta", "restablecer las luces")
	verificar(a.valores.automatica, "restablecer deja la calidad en automática")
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
	verificar(
		(
			not j.pausa
			and j.ui.visible
			and j.desvio.activo
			and Arnes.en_momento(j, Arnes.PRIMERO)
			and j.ui.modo == "corte"
		),
		"seguir"
	)
	# En una charla, «Volver a la caja» no saca a Nico de la escena.
	j.ui.limpiar()
	j.conversacion.activo = true
	j.poner_pausa(true)
	verificar(j.hud.boton_caja.disabled, "«Volver a la caja» en medio de una charla")
	j.poner_pausa(false)
	j.conversacion.activo = false
	j.poner_pausa(true)
	verificar(not j.hud.boton_caja.disabled, "«Volver a la caja» en el turno")
	j.poner_pausa(false)
	# Al cambiar de ventana durante el epílogo, la pausa deja a la vista el mismo recorte.
	var hechos := PackedStringArray()
	for fila in j.finales.epilogo("huida"):
		hechos.append(fila[1])
	j.ui.regional(hechos)
	var nota: Label = j.ui.base.get_node("Hechos")
	j.poner_pausa(true)
	verificar(j.ui.visible and j.hud.boton_caja.disabled, "el diario sigue debajo de la pausa")
	a.abrir()
	verificar(j.ui.visible, "Ajustes no destapa el mundo detrás del diario")
	for letra in ["Chico", "Muy grande", "Normal"]:
		a.cambiar("letra", letra)
		verificar(nota.position.y + nota.get_minimum_size().y < 502, "el diario entra al cambiar la letra a " + letra)
	a.cerrar()
	verificar(j.ui.visible and j.pausa, "la nota sigue detrás del menú al volver de Ajustes")
	j.poner_pausa(false)
	verificar(j.ui.modo == "regional" and j.ui.base.get_node("Hechos") == nota, "reanudar conserva el recorte")
	migracion(a)
	await j.apagar_audio_de_prueba()
	await create_timer(.15).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(archivo))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(j.desvio.archivo()))
	print("Ajustes · fallos ", fallos)
	quit(1 if fallos else 0)
