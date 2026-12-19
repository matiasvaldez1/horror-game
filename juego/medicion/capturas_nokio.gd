extends SceneTree
## Revisión visual del Nokio, la hoja de lectura, la libreta y lo que cambió de la interfaz en la 4.0 (las
## respuestas tachadas, la elección del final, el aviso de contenido, la línea de ayuda de la pausa).
## El aparato pantalla por pantalla, manejado con sus teclas, está en medicion/capturas_telefono.gd.
## Desde la raíz, con ventana:
## "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --script res://medicion/capturas_nokio.gd
## Cambiar el destino con -- --salida /tmp/nokio
## La hoja del hilo y el mensaje de voz salen en los cuatro tamaños de letra de Ajustes: ahí se mira que no
## haya texto recortado. La bandeja es la muestra de prueba_bandeja; el hilo, la casilla y el borrador, los
## del guion cuando ya estén escritos (y la muestra mientras tanto).
const Copy = preload("res://copy.gd")
const Muestra = preload("res://pruebas/prueba_bandeja.gd")
const Lector = preload("res://lectura.gd")
var salida := "/tmp/nokio"
var fallos := 0
var j


func _initialize():
	if DisplayServer.get_name() == "headless":
		printerr("Las capturas requieren un dispositivo gráfico")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	var i := args.find("--salida")
	if i >= 0 and i + 1 < args.size():
		salida = args[i + 1]
	DirAccess.make_dir_recursive_absolute(salida)
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://capturas_nokio_%d_%s.tmp" % [OS.get_process_id(), clave])
	call_deferred("ejecutar")


func foto(nombre: String):
	for i in 4:
		await process_frame
		RenderingServer.force_draw(false)
	var imagen := root.get_texture().get_image()
	if imagen == null or imagen.is_empty() or imagen.save_png(salida.path_join(nombre + ".png")) != OK:
		fallos += 1
		printerr("FALLÓ ", nombre)


func tecla(k: Key, apretada := true):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = apretada
	j._input(e)


func nombre_de(letra: String) -> String:
	return letra.replace(" ", "_").to_lower()


func ejecutar():
	create_timer(150.0).timeout.connect(func(): quit(1))
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	j = current_scene
	while j.carga:
		await process_frame
	# La pantalla de carga se va con un fundido: que no quede debajo de la primera captura.
	await create_timer(1.5).timeout
	var ui = j.ui
	# El aviso de contenido, como lo ve quien empieza: los dos niveles, en la letra normal y en la más grande.
	for letra in ["Normal", "Muy grande"]:
		j.hud.reescalar(j, j.hud.ESCALAS[letra])
		ui.aviso(false)
		await foto("01_aviso_%s" % nombre_de(letra))
		ui.aviso(true)
		await foto("02_aviso_detalle_%s" % nombre_de(letra))
	j.hud.reescalar(j, 1.0)
	ui.creditos()
	await foto("03_creditos")
	ui.portada()
	j.prueba = true
	ui.instantaneo = true
	var d = j.desvio
	d.empezar(false, true)
	d.seguir()
	Muestra.sembrar(j, false)
	var c = j.celular
	var b = d.bandeja

	# El aparato: apagado, el menú, la bandeja con lo acumulado y la fila de Cami.
	c.abrir()
	await foto("10_apagado")
	c.prender()
	for n in 6:
		b.entrar_pendiente()
	c._cambiar("menu")
	await foto("11_menu")
	c._cambiar("inicio")
	await foto("12_bandeja")
	c.presentar("p_buscaron", "leer")
	await foto("13_aviso_de_la_red")
	c._cambiar("numeros")
	await foto("14_usar_numero")
	b.llegar("p_viernes")
	c.presentar("p_viernes", "leer")
	c._cambiar("responder")
	# La tachada es la última: arriba, desde la primera, da la vuelta hasta ella.
	tecla(KEY_UP)
	await foto("15_respuesta_tachada")
	c._cambiar("agenda")
	await foto("16_agenda")
	c.llamar("cami")
	await foto("17_llamar_cami")
	c._cambiar("tono")
	await foto("18_tono")
	c._cambiar("viborita")
	for n in 12:
		c.avanzar_vibora()
	await foto("19_viborita")
	c.presentar("", "borradores")
	await foto("20_borrador")
	c.animar_borrador()
	for n in 110:
		c._process(1.0 / 30.0)
	await foto("21_borrador_cursor")
	c._cortar_cursor()
	c.presentar(b.CAMI, "opciones")
	await foto("22_cami_opciones")
	tecla(KEY_DOWN)
	tecla(KEY_E)
	await foto("23_cami_confirmar")
	tecla(KEY_LEFT)

	# La hoja del hilo, en los cuatro tamaños: el principio, el corte del 6/11 y el final con la casilla.
	var hoja = j.hud.lector
	for letra in j.hud.ESCALAS:
		j.hud.reescalar(j, j.hud.ESCALAS[letra])
		c.presentar(b.CAMI, "opciones")
		tecla(KEY_E)
		await foto("30_hilo_%s_a" % nombre_de(letra))
		for n in 40:
			if hoja.paso(b.hilo.corte):
				break
			tecla(KEY_DOWN)
		await foto("30_hilo_%s_b" % nombre_de(letra))
		for n in 80:
			tecla(KEY_PAGEDOWN)
		tecla(KEY_LEFT)
		hoja.avanzar(Lector.SOSTEN * .6)
		await foto("30_hilo_%s_c" % nombre_de(letra))
		tecla(KEY_LEFT, false)
		# El mensaje de voz: a mitad de camino y al final, cortado a mitad de palabra.
		d.datos.erase("cami_casilla")
		hoja.pie_accion = Copy.t("hilo.casilla_prompt")
		tecla(KEY_E)
		for n in 420:
			hoja.avanzar(1.0 / 30.0)
		await foto("31_casilla_%s_a" % nombre_de(letra))
		for n in 900:
			if hoja._cierre >= 0.0:
				break
			hoja.avanzar(1.0 / 30.0)
		await foto("31_casilla_%s_b" % nombre_de(letra))
		j.cerrar()
		d.datos.erase("cami_casilla")
	j.hud.reescalar(j, 1.0)

	# De noche, con la linterna del Nokio y con la sola luz de la pantalla.
	d.ir("mie_noche", true)
	j.nico.global_position = Vector3(3, 0, -9)
	d.datos.nokio_luz = true
	await create_timer(1.0).timeout
	await foto("40_linterna")
	d.datos.nokio_luz = false
	c.abrir()
	await create_timer(.4).timeout
	await foto("41_pantalla_de_noche")
	j.cerrar()

	# La libreta: el renglón tachado de la hoja Personal y Conversaciones de varios días.
	d.diario()
	j.libreta.paginas = []
	(
		j
		. libreta
		. _paginar(
			[
				["18:12", "Chiquito se mete al monte.\n~~Cami~~"],
				["21:00", "Generador: canilla, cebador, tirar.\n~~El teléfono~~"],
				["22:30", "Gomas: lunes.\n~~Decirle a mi vieja~~"],
			]
		)
	)
	j.libreta.queue_redraw()
	await foto("50_libreta_tachado")
	j.cerrar()
	d.datos.charlas_propias = {
		"dia.martes": ["21:40", "Sergio", 1300],
		"dia.miercoles": ["18:12", "Sergio", 1440 + 1092],
	}
	j.libreta.charlas(j)
	await foto("51_conversaciones")
	j.cerrar()

	# Las respuestas tachadas, la elección del final y la pausa con la línea de ayuda.
	ui.dialogo("Julián", "¿Qué le hiciste?", ["La maté yo.", "No la dejé irse.", "Perdoname.", "…"], "", false, [0, 2])
	await foto("60_tachadas")
	ui.dialogo("", "…", ["Entregarse.", "No sé de qué me hablás.", "La linterna."], "", false, [1], true)
	await foto("61_final_sin_apuntar")
	ui.limpiar()
	ui.instantaneo = false
	ui.relato("14/11/06", "Primer día.", Copy.t("dia.martes"))
	ui._placa_t = 2.0
	await foto("62_placa_de_dia")
	ui.instantaneo = true
	ui.limpiar()
	j.poner_pausa(true)
	await foto("63_pausa")
	j.hud.abrir_creditos()
	await foto("64_pausa_creditos")
	j.hud.cerrar_creditos()
	j.poner_pausa(false)
	print("Capturas en ", salida, " · ", fallos, " fallos")
	quit(int(fallos > 0))
