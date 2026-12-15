extends SceneTree
## Encuadre, vuelta al juego y capturas durante una conversación y la pausa.
const Copy = preload("res://copy.gd")
const Escenas = preload("res://escenas_dev.gd")
var j
var fallos := 0
var grafica := false


func _initialize():
	grafica = DisplayServer.get_name() != "headless"
	set_meta(&"tn_archivo_ajustes", "user://prueba_dialogos_%d.cfg" % OS.get_process_id())
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if ok:
		return
	printerr("FALLÓ ", detalle)
	fallos += 1


func foto(con_interfaz: bool):
	if not grafica:
		return
	var d = j.dev
	var carpeta: String = d.carpeta_capturas
	var antes := DirAccess.get_files_at(carpeta)
	var e := InputEventKey.new()
	e.keycode = KEY_F4
	e.shift_pressed = con_interfaz
	e.pressed = true
	root.push_input(e, true)
	e.pressed = false
	root.push_input(e, true)
	await RenderingServer.frame_post_draw
	await process_frame
	var archivos := DirAccess.get_files_at(carpeta)
	for nombre in antes:
		archivos.erase(nombre)
	verificar(archivos.size() == 1, "F4 guarda un solo PNG")
	if archivos.size() != 1:
		return
	var ruta := carpeta.path_join(archivos[0])
	var imagen := Image.load_from_file(ruta)
	verificar(imagen != null and not imagen.is_empty(), "PNG legible")
	if not con_interfaz and imagen:
		verificar(imagen.get_size() == j.vista.size * 2, "captura limpia al doble de resolución")
		var mundo: Image = j.vista.get_texture().get_image()
		verificar(imagen.get_pixel(576, 324) == mundo.get_pixel(288, 162), "sin menú de pausa en el centro")
	print("  captura ", ruta)


## La caja de diálogo entra en pantalla: el texto cabe en su lugar, no pisa el nombre ni las respuestas,
## y las respuestas no se pisan entre sí.
func revisar_caja(caso: String):
	var ui = j.ui
	var t: Label = ui.texto
	var renglones := t.get_line_count()
	var alto := renglones * t.get_line_height() + (renglones - 1) * t.get_theme_constant("line_spacing")
	var pantalla := Rect2(0, 0, 1152, 648)
	var caja := Rect2(t.global_position, t.size)
	verificar(alto <= t.size.y + 1, caso + ": el texto cabe en su caja (%d > %d)" % [alto, t.size.y])
	verificar(pantalla.encloses(caja), caso + ": el texto queda en pantalla " + str(caja))
	if renglones > 1:
		verificar(t.text.length() / float(renglones) <= 76.0, caso + ": renglones de lectura cómoda")
	var nombre := Rect2(ui.cabecera.global_position, ui.cabecera.size)
	verificar(nombre.end.y <= caja.position.y, caso + ": el nombre va arriba del texto")
	verificar(pantalla.encloses(nombre), caso + ": el nombre queda en pantalla")
	var antes := caja
	for b in ui.botones:
		var r := Rect2(b.global_position, b.size)
		verificar(pantalla.encloses(r), caso + ": respuesta en pantalla " + str(r))
		verificar(r.position.y >= antes.end.y, caso + ": respuestas sin pisarse " + b.text)
		var texto_b: Vector2 = b.get_theme_font("font").get_string_size(
			b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")
		)
		verificar(texto_b.y <= r.size.y, caso + ": la respuesta cabe en su renglón")
		antes = r
	verificar(ui.velo.global_position.y < nombre.position.y, caso + ": el velo empieza arriba del nombre")


## Letra Grande a 1152x648 con la línea más larga y tres respuestas, y el cambio de letra con la charla abierta.
func letra_grande():
	var h = j.historia
	var larga: String = Copy.t("relevo.rel_caja") + " " + Copy.t("relevo.rel_lista") + " " + Copy.t("relevo.rel_mate")
	var tres := [Copy.t("madrugada.agua.r1"), Copy.t("madrugada.agua.r2"), Copy.t("madrugada.agua.r3")]
	for letra in ["Chico", "Normal", "Grande"]:
		j.hud.reescalar(j, j.hud.ESCALAS[letra])
		h.hablar("prueba_caja", Copy.t("quien.voz_otro_lado_chapa"), larga, tres)
		j.ui.completar()
		await process_frame
		verificar(j.ui.texto.get_line_count() >= 3, letra + ": la línea larga ocupa varios renglones")
		revisar_caja(letra)
	# Con la charla abierta, pasar de Grande a Chico rearma la caja sin cortar la frase.
	var texto: Label = j.ui.texto
	j.hud.reescalar(j, j.hud.ESCALAS["Chico"])
	await process_frame
	verificar(j.ui.texto == texto, "la frase sigue al cambiar la letra")
	revisar_caja("Grande a Chico")
	j.hud.reescalar(j, j.hud.ESCALAS["Normal"])
	h.jugar()
	await process_frame


## La cabeza de quien habla queda dentro del cuadro (entre el 10 y el 90 % de la vista, delante de la
## lente) y el lente no atraviesa paredes: el rayo de la cabeza de Nico a la cámara no toca la capa 1.
func encuadre(paso: String, actor: String):
	await despausado(0.0)
	verificar(j.ui.modo == "dialogo" and j.conversacion.actor == actor, paso + ": charla abierta con " + actor)
	await despausado(.85)
	j.ui.completar()
	await process_frame
	var cam: Camera3D = j.nico.cam
	var cabeza: Vector3 = j.gente.cabeza_global(actor)
	var lugar := cam.unproject_position(cabeza) / Vector2(j.vista.size)
	var adentro := lugar.x >= .1 and lugar.x <= .9 and lugar.y >= .1 and lugar.y <= .9
	print("  ", paso, "  cabeza ", lugar, "  campo ", cam.fov)
	verificar(not cam.is_position_behind(cabeza) and adentro, paso + ": la cabeza de " + actor + " en cuadro " + str(lugar))
	var origen: Vector3 = j.nico.to_global(Vector3.UP * cam.position.y)
	var rayo := PhysicsRayQueryParameters3D.create(origen, cam.global_position, 1, [j.nico.get_rid()])
	var choque: Dictionary = j.nico.get_world_3d().direct_space_state.intersect_ray(rayo)
	verificar(choque.is_empty(), paso + ": el lente no atraviesa paredes " + str(choque.get("position", "")))
	revisar_caja(paso)


## Espera sin que la pausa por perder el foco de la ventana (otra ventana adelante) congele la escena.
func despausado(segundos: float):
	var fin := Time.get_ticks_msec() + int(segundos * 1000.0)
	while true:
		if j.pausa:
			j.poner_pausa(false)
		await process_frame
		if Time.get_ticks_msec() >= fin:
			break


## Responde y revisa el encuadre de la frase que sigue.
func seguir_charla(i: int, paso: String, actor: String):
	j.historia.responder(i)
	verificar(j.historia.pendiente == paso, "después viene " + paso + " (" + j.historia.pendiente + ")")
	await encuadre(paso, actor)


func cerrar_charla():
	if j.ui.modo == "dialogo":
		j.historia.jugar()
	await despausado(.6)
	verificar(not j.conversacion.activo, "charla cerrada")


## Mariana en el mostrador: el favor, la promesa, el viaje y su madre.
func charlas_mariana():
	var h = j.historia
	Escenas.iniciar(j, 5, true, false)
	await process_frame
	h.hablar(
		"favor", Copy.t("quien.mariana"), Copy.t("mariana.favor"), [Copy.t("mariana.favor.r1")], "mariana"
	)
	await encuadre("favor", "mariana")
	await seguir_charla(0, "promesa", "mariana")
	await seguir_charla(1, "viaje", "mariana")
	await seguir_charla(0, "madre", "mariana")
	await cerrar_charla()
	j.gente.ocultar("mariana")


## Rubén en la chapa del depósito.
func charla_ruben():
	var h = j.historia
	Escenas.iniciar(j, 6, true, false)
	Escenas.abrir(j, "servicio")
	h.cambio("envases")
	await process_frame
	h.accion("ruben")
	await encuadre("envases", "ruben")
	await cerrar_charla()
	j.gente.ocultar("ruben")


## El hombre del otro lado del vidrio: el agua, el termo, la ronda por el paño y el duplicado del vale.
func charlas_hombre():
	var h = j.historia
	Escenas.iniciar(j, 11, true, false)
	await process_frame
	h.accion("hombre")
	verificar(h.pendiente == "agua", "el hombre pide agua")
	await encuadre("agua", "hombre")
	await seguir_charla(0, "buscar", "hombre")
	h.responder(0)
	h.cambio("termo")
	await process_frame
	h.accion("hombre")
	await encuadre("termo", "hombre")
	h.responder(0)
	# Deja el termo y se va al paño: Nico lo encara ahí.
	var tope := Time.get_ticks_msec() + 30000
	while not (h.tramo >= 3 and not j.gente.en_camino("hombre")) and Time.get_ticks_msec() < tope:
		await despausado(0.0)
	verificar(
		h.tramo >= 3,
		(
			"el hombre llega al paño (etapa %s, tramo %d, reloj %.1f, menú «%s», lectura «%s»)"
			% [h.etapa, h.tramo, h.reloj, j.ui.modo, j.lectura]
		)
	)
	j.nico.position = Vector3(h.PANO.x, .02, h.PANO.z + 1.25)
	j.nico.velocity = Vector3.ZERO
	var rumbo: Vector3 = h.PANO + Vector3.UP * 1.5 - (j.nico.position + Vector3.UP * j.nico.cam.position.y)
	j.nico.rotation.y = atan2(-rumbo.x, -rumbo.z)
	j.nico.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	await physics_frame
	h.accion("hombre")
	verificar(h.pendiente == "ronda", "pregunta en la ronda (" + h.pendiente + ")")
	await encuadre("ronda", "hombre")
	await seguir_charla(0, "ronda_auto", "hombre")
	await cerrar_charla()
	Escenas.iniciar(j, 14, true, false)
	await process_frame
	h.accion("hombre")
	verificar(h.pendiente == "duda", "la duda en la ventanilla")
	await encuadre("duda", "hombre")
	await seguir_charla(0, "duplicado", "hombre")
	await seguir_charla(0, "insiste", "hombre")
	await seguir_charla(0, "soltar_vale", "hombre")
	await cerrar_charla()
	j.gente.ocultar("hombre")


func charla(id: String):
	var cam: Camera3D = j.nico.cam
	var origen: Vector3 = j.nico.position
	var h = j.historia
	h.accion(id)
	verificar(j.ui.modo == "dialogo" and j.conversacion.actor == id, "hablar con " + id)
	await create_timer(.85).timeout
	j.ui.completar()
	await process_frame
	var ojos: Vector3 = j.gente.cabeza_global(id)
	var lugar := cam.unproject_position(ojos) / Vector2(j.vista.size)
	print(id, "  ojos ", lugar, "  campo ", cam.fov, "  lado ", cam.position.x)
	verificar(absf(lugar.x - .5) < .12 and lugar.y > .25 and lugar.y < .49, "ojos por encima del diálogo de " + id)
	verificar(cam.fov <= j.nico.campo_visual and cam.fov >= 36.0, "campo de visión de " + id)
	verificar(origen.distance_to(j.nico.position) < .05, "Nico se queda en su lugar")
	var cabeza: Vector3 = j.gente.cabeza_global(id)
	var desde_nico: Vector3 = j.nico.to_global(Vector3.UP * cam.position.y)
	var rayo := PhysicsRayQueryParameters3D.create(desde_nico, cam.global_position, 1, [j.nico.get_rid()])
	verificar(
		j.nico.get_world_3d().direct_space_state.intersect_ray(rayo).is_empty(),
		id + ": el lente no atraviesa paredes"
	)
	verificar(not cam.is_position_behind(cabeza), id + ": la cabeza delante de la lente")
	revisar_caja(id)
	await foto(true)
	var antes := cam.fov
	h.responder(0)
	verificar(j.conversacion.foco > .99 and is_equal_approx(cam.fov, antes), "siguiente frase sin reiniciar el plano")
	await create_timer(.14).timeout
	var letras: int = j.ui.texto.visible_characters
	j.poner_pausa(true)
	var tiempo: float = h.reloj
	await create_timer(.16).timeout
	await foto(false)
	verificar(j.pausa and h.reloj == tiempo, "captura sin reanudar la partida")
	verificar(letras >= 0 and letras == j.ui.texto.visible_characters, "se pausa la frase")
	j.poner_pausa(false)
	await create_timer(.14).timeout
	verificar(j.ui.texto.visible_characters > letras, "la frase continúa al volver")
	h.jugar()
	await create_timer(.5).timeout
	verificar(
		(
			is_zero_approx(cam.position.x)
			and is_zero_approx(cam.position.z)
			and is_equal_approx(cam.fov, j.nico.campo_visual)
		),
		"vista restaurada al cerrar " + id
	)
	verificar(not j.conversacion.activo, "charla cerrada")


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	j.dev.carpeta_capturas = OS.get_temp_dir().path_join("turno_dialogos_%d" % OS.get_process_id())
	if grafica:
		DirAccess.make_dir_recursive_absolute(j.dev.carpeta_capturas)
	Escenas.iniciar(j, 1, true, false)
	j.nico.position = Vector3(.1, .02, 2.9)
	await charla("sergio")
	j.gente.ocultar("sergio")
	Escenas.iniciar(j, 2, true, false)
	await charla("mariana")
	await letra_grande()
	j.gente.ocultar("mariana")
	await charlas_mariana()
	await charla_ruben()
	await charlas_hombre()
	Escenas.iniciar(j, 2, true, false)
	j.conversacion.empezar("mariana")
	await create_timer(.15).timeout
	j.conversacion.cortar()
	verificar(
		is_zero_approx(j.nico.cam.position.x) and is_equal_approx(j.nico.cam.fov, j.nico.campo_visual),
		"corte sin arrastrar la cámara"
	)
	# A un paso de una pared, el costado del visor no hace que Nico la atraviese.
	j.nico.position = Vector3(-4.64, 0.0, 2.5)
	j.nico.rotation.y = 0.0
	await physics_frame
	j.conversacion._asomarse(Vector2(-.42, 0))
	verificar(j.nico.cam.position.x > -.25 and j.nico.cam.position.x < -.1, "la pared limita la asomada")
	j.conversacion.cortar()
	await j.apagar_audio_de_prueba()
	print("DIÁLOGOS | fallos=", fallos)
	quit(fallos)
