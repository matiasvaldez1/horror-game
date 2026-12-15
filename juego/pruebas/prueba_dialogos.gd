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
