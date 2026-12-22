extends SceneTree
## Marca MADRUGADA y distribución: título de la ventana, logo en portada, créditos, pausa y final, el link
## de opinión vacío y configurado, la carpeta de datos, la imagen de arranque, el ícono y los presets.
## Se ejecuta con --script res://pruebas/prueba_marca.gd. No abre el navegador ni la carpeta.
const Copy = preload("res://copy.gd")
const Marca = preload("res://marca.gd")
const LINK := "https://ejemplo.invalid/madrugada/opinion"
var fallos := 0
var j
var archivo := "user://prueba_marca_%s.cfg" % OS.get_process_id()


func _initialize():
	set_meta(&"tn_archivo_ajustes", archivo)
	# Esta portada comprueba Empezar como primera opción, sin una partida previa.
	set_meta(&"tn_partida", archivo + ".partida")
	set_meta(&"tn_ritmo", "")
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle)


func tecla(k: Key):
	var evento := InputEventKey.new()
	evento.keycode = k
	evento.pressed = true
	root.push_input(evento, true)
	evento.pressed = false
	root.push_input(evento, true)


## Con ventana guarda la vista en /tmp/turno_marca_<nombre>.png.
func foto(nombre: String):
	if DisplayServer.get_name() == "headless":
		return
	await process_frame
	RenderingServer.force_draw(false)
	root.get_texture().get_image().save_png("/tmp/turno_marca_" + nombre + ".png")


func buscar(raiz: Node, nombre: String) -> Node:
	return raiz.find_child(nombre, true, false) if is_instance_valid(raiz) else null


func textos(raiz: Node) -> PackedStringArray:
	var t := PackedStringArray()
	for n in raiz.find_children("*", "Label", true, false):
		# El HUD entero puede estar oculto detrás de la portada: cuenta lo que se ve dentro de `raiz`.
		var visto: bool = n.visible
		var p := n.get_parent()
		while visto and p and p != raiz:
			visto = not p is CanvasItem or p.visible
			p = p.get_parent()
		if visto:
			t.append(n.text)
	return t


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	var opinion_original = ProjectSettings.get_setting(Marca.CLAVE_OPINION, "")

	# Ventana y nombre del proyecto: el título dice MADRUGADA, user:// sigue siendo el de Turno Noche.
	verificar(root.title == Copy.t("portada.ventana"), "título de la ventana: " + root.title)
	verificar(ProjectSettings.get_setting("application/config/name") == "Turno Noche", "config/name intacto")
	verificar(OS.get_user_data_dir().ends_with("Turno Noche"), "carpeta de datos de siempre")
	verificar(not j.depurar("--prueba") and not j.prueba, "sin argumentos de prueba no hay ensayo")

	var marca := buscar(j.ui.base, "LogoMadrugada") as TextureRect
	verificar(
		(
			j.ui.modo == "inicio"
			and marca
			and marca.texture == preload("res://logotipo.svg")
			and marca.accessibility_name == Copy.t("portada.marca")
		),
		"marca en la portada"
	)
	verificar(Copy.t("menu.episodio") in textos(j.ui.base), "episodio en portada")
	verificar(j.ui.botones[0].text == Copy.t("menu.empezar"), "acción principal")
	verificar(j.ui.botones[0].get_meta(&"seleccionado", false), "cursor inicial")
	tecla(KEY_DOWN)
	verificar(
		not j.ui.botones[0].get_meta(&"seleccionado", false) and j.ui.botones[1].get_meta(&"seleccionado", false),
		"cursor al navegar"
	)
	tecla(KEY_UP)
	await create_timer(1.5).timeout
	await foto("portada")

	# Créditos sin link: no aparece nada del bloque de opinión.
	ProjectSettings.set_setting(Marca.CLAVE_OPINION, "")
	var creditos: Button = j.ui.botones[j.ui.opciones.find(Copy.t("portada.creditos"))]
	var pos := creditos.get_global_rect().get_center()
	var movimiento := InputEventMouseMotion.new()
	movimiento.position = pos
	root.push_input(movimiento, true)
	await process_frame
	verificar(creditos.get_meta(&"seleccionado", false), "cursor con mouse")
	for presionado in [true, false]:
		var clic := InputEventMouseButton.new()
		clic.position = pos
		clic.button_index = MOUSE_BUTTON_LEFT
		clic.pressed = presionado
		root.push_input(clic, true)
	await process_frame
	verificar(j.ui.ficha == "creditos", "abrir créditos con mouse")
	var t := textos(j.ui.base)
	verificar(buscar(j.ui.base, "LogoMadrugada") != null, "logo en los créditos")
	verificar(Copy.t("creditos.sonido") in t and Copy.t("creditos.imagen") in t, "sonido y retratos en créditos")
	verificar(Copy.t("creditos.gracias") in t, "agradecimiento a quienes prueban")
	verificar(Copy.t("portada.autor") in t and Copy.t("portada.desarrollo") in t, "autoría sin cambios")
	verificar(buscar(j.ui.base, "Opinion") == null, "link vacío: sin bloque de opinión")
	verificar(not Copy.t("creditos.opinion_titulo") in t, "link vacío: sin título de opinión")

	# Créditos con link: botón con la URL, texto copiable y Copiar.
	ProjectSettings.set_setting(Marca.CLAVE_OPINION, "  " + LINK + " ")
	j.ui.creditos()
	await process_frame
	var abrir := buscar(j.ui.base, "AbrirOpinion") as Button
	verificar(abrir != null and abrir.get_meta(&"url", "") == LINK, "botón de opinión con el link")
	var link := buscar(j.ui.base, "LinkOpinion") as LineEdit
	verificar(link != null and link.text == LINK and not link.editable and link.selecting_enabled, "link copiable")
	var copiar := buscar(j.ui.base, "CopiarOpinion") as Button
	copiar.pressed.emit()
	verificar(copiar.text == Copy.t("creditos.copiado"), "copiar el link")
	await foto("creditos")
	tecla(KEY_DOWN)
	tecla(KEY_ENTER)
	await process_frame
	verificar(
		j.ui.ficha == "licencias" and j.ui.avisos_legales.text.begins_with(Copy.t("creditos.hecho_aca")),
		"licencias con lo hecho para el juego"
	)
	j.ui.volver_portada()
	await process_frame

	j.ui.limpiar()
	j.poner_pausa(true)
	var menu: Control = j.hud.menu
	verificar(buscar(menu, "TituloPausa") != null, "título en la pausa")
	verificar(buscar(menu, "SubtituloPausa") != null, "turno y hora")
	verificar(j.hud.boton_creditos and j.hud.boton_creditos.text == Copy.t("creditos.pausa"), "créditos en la pausa")
	j.hud.boton_creditos.pressed.emit()
	await process_frame
	verificar(is_instance_valid(j.hud.creditos_pausa), "abrir créditos desde la pausa")
	j.hud.visible = true
	await foto("pausa_creditos")
	verificar(not j.hud.seguir.visible, "los créditos tapan los botones de la pausa")
	var abrir_pausa := buscar(j.hud.creditos_pausa, "AbrirOpinion") as Button
	verificar(abrir_pausa != null and abrir_pausa.focus_mode == Control.FOCUS_ALL, "opinión con teclado en la pausa")
	tecla(KEY_ESCAPE)
	await process_frame
	verificar(j.pausa and not is_instance_valid(j.hud.creditos_pausa), "Esc vuelve a la pausa")
	verificar(j.hud.seguir.visible and j.hud.menu.visible, "botones de la pausa de vuelta")
	await foto("pausa")
	j.hud.boton_creditos.pressed.emit()
	j.poner_pausa(false)
	verificar(not is_instance_valid(j.hud.creditos_pausa), "salir de la pausa cierra los créditos")

	# Final de la demo: antología, opinión y carpeta de datos.
	j.ui.final("AMANECER", "Una frase.", [Copy.t("final.volver_titulo"), Copy.t("final.salir")])
	await process_frame
	t = textos(j.ui.base)
	verificar(buscar(j.ui.base, "LogoMadrugada") != null, "logo en el final")
	verificar(Copy.t("menu.episodio") in t, "título de la historia en el final")
	verificar(buscar(j.ui.base, "AbrirOpinion") != null, "opinión en el final")
	var carpeta := buscar(j.ui.base, "CarpetaDatos") as Button
	verificar(
		carpeta != null and carpeta.get_meta(&"ruta", "") == ProjectSettings.globalize_path("user://"),
		"carpeta de datos"
	)
	verificar(Copy.t("final.carpeta_texto") in t and "ritmo.csv" in Copy.t("final.carpeta_texto"), "explica ritmo.csv")
	verificar(j.ui.botones.size() == 2, "la lista del final sigue siendo la de siempre")
	await foto("final")
	ProjectSettings.set_setting(Marca.CLAVE_OPINION, "")
	j.ui.final("AMANECER", "Una frase.", [Copy.t("final.volver_titulo"), Copy.t("final.salir")])
	await process_frame
	verificar(buscar(j.ui.base, "Opinion") == null, "final sin link: sin opinión")
	verificar(buscar(j.ui.base, "CarpetaDatos") != null, "final sin link: carpeta igual")
	j.ui.limpiar()

	# Arranque, ícono y presets de exportación.
	# El export guarda la imagen de arranque tal cual (no importada): acá alcanza con que exista y sea PNG.
	var arranque: String = ProjectSettings.get_setting("application/boot_splash/image", "")
	var png := Image.new()
	verificar(
		arranque != "" and png.load_png_from_buffer(FileAccess.get_file_as_bytes(arranque)) == OK, "imagen de arranque"
	)
	verificar(ProjectSettings.get_setting("application/boot_splash/show_image", false), "se muestra el arranque")
	verificar(FileAccess.file_exists("res://madrugada.ico"), "ícono de Windows")
	var presets := ConfigFile.new()
	verificar(presets.load("res://export_presets.cfg") == OK, "presets")
	var version: String = ProjectSettings.get_setting("application/config/version")
	for i in 2:
		var s := "preset.%d" % i
		var fuera: String = presets.get_value(s, "exclude_filter", "")
		for patron in ["pruebas/*", "medicion/*", "dev.gd", "escenas_dev.gd", "areas_dev.gd"]:
			verificar(patron in fuera, "%s deja afuera %s" % [presets.get_value(s, "name"), patron])
		verificar("copy/textos.md" in presets.get_value(s, "include_filter", ""), "textos.md en el export")
	verificar(presets.get_value("preset.0.options", "application/icon", "") == "res://madrugada.ico", "ícono .exe")
	verificar(presets.get_value("preset.0.options", "application/modify_resources", false), "recursos del .exe")
	verificar(
		str(presets.get_value("preset.0.options", "application/product_version", "")).begins_with(version),
		"versión del .exe"
	)
	verificar(presets.get_value("preset.1.options", "application/short_version", "") == version, "versión del .app")

	ProjectSettings.set_setting(Marca.CLAVE_OPINION, opinion_original)
	await j.apagar_audio_de_prueba()
	await create_timer(.15).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(archivo))
	print("Marca · fallos ", fallos)
	quit(1 if fallos else 0)
