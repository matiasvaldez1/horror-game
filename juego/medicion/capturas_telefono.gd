extends SceneTree
## El Nokio de verdad, en el juego: arranca la campaña y saca una captura por pantalla del aparato, manejado
## con sus teclas como quien juega. Es lo que se mira para aprobar el teléfono conectado (el muestrario del
## kit, con datos de ejemplo y sin el juego, es medicion/capturas_nokio_aspecto.gd).
## Desde la raíz, con ventana:
## "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --script res://medicion/capturas_telefono.gd
## Cambiar el destino con -- --salida carpeta (por defecto, capturas/4.0/nokio/juego).
## Los mensajes son la muestra de prueba_bandeja, que trae los de la madre y el aviso de la red tal como están
## en el guion; el hilo, la casilla y el borrador son los del guion cuando su día ya los escribió.
const Copy = preload("res://copy.gd")
const Muestra = preload("res://pruebas/prueba_bandeja.gd")
var salida := "res://../capturas/4.0/nokio/juego"
var fallos := 0
var j
var c


func _initialize():
	if DisplayServer.get_name() == "headless":
		printerr("Las capturas requieren un dispositivo gráfico")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	var i := args.find("--salida")
	if i >= 0 and i + 1 < args.size():
		salida = args[i + 1]
	salida = ProjectSettings.globalize_path(salida).simplify_path()
	DirAccess.make_dir_recursive_absolute(salida)
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://capturas_telefono_%d_%s.tmp" % [OS.get_process_id(), clave])
	call_deferred("ejecutar")


func foto(nombre: String):
	for i in 4:
		await process_frame
		RenderingServer.force_draw(false)
	var imagen := root.get_texture().get_image()
	if imagen == null or imagen.is_empty() or imagen.save_png(salida.path_join(nombre + ".png")) != OK:
		fallos += 1
		printerr("FALLÓ ", nombre)


func tecla(k: Key):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j._input(e)


## Va del reposo a una opción del menú y la abre.
func menu(id: String):
	if c.modo == "reposo":
		tecla(KEY_E)
	# Con mensajes sin leer, el reposo lleva derecho a la bandeja: de ahí se vuelve al menú.
	if c.modo == "inicio":
		tecla(KEY_LEFT)
	for n in c.lineas.size():
		if c.lineas[c.seleccion][1] == id:
			break
		tecla(KEY_DOWN)
	tecla(KEY_E)


func fila(id: String):
	for n in c.lineas.size():
		if str(c.lineas[c.seleccion][1]) == id:
			return
		tecla(KEY_DOWN)


## Deja pasar el tiempo del aparato sin esperar: la luz de fondo, las teclas que suben, el arranque.
func pasar(segundos: float):
	for n in ceili(segundos * 30.0):
		c._process(1.0 / 30.0)


func ejecutar():
	create_timer(150.0).timeout.connect(func(): quit(1))
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	j = current_scene
	while j.carga:
		await process_frame
	# La pantalla de carga se va con un fundido: que no quede debajo de la primera captura.
	await create_timer(1.5).timeout
	j.ui.portada()
	j.prueba = true
	j.ui.instantaneo = true
	var d = j.desvio
	d.empezar(false, true)
	d.seguir()
	Muestra.sembrar(j, false)
	d.llamadas.tabla = Muestra.LLAMADAS + [["p_privado", "", -1.0, "", "nokio"]]
	c = j.celular
	var b = d.bandeja

	# Apagado al empezar, el arranque y el reposo.
	tecla(KEY_C)
	await foto("01_apagado")
	tecla(KEY_E)
	pasar(c.ARRANQUE * .7)
	await foto("02_encendiendo")
	pasar(c.ARRANQUE)
	for n in 6:
		b.entrar_pendiente()
	c.nokio.lcd.tocar()
	pasar(.3)
	await foto("03_reposo")

	# La bandeja con lo acumulado y la fila de Cami sin abrir (con mensajes sin leer, la tecla izquierda
	# del reposo dice «Leer» y lleva derecho ahí), y el menú, al que se vuelve desde la bandeja.
	tecla(KEY_E)
	tecla(KEY_LEFT)
	pasar(.05)
	await foto("04_menu")
	pasar(.3)
	tecla(KEY_E)
	for n in 4:
		tecla(KEY_DOWN)
	pasar(.3)
	await foto("05_bandeja_cami_3")

	# Un SMS de la madre, en dos pantallas.
	fila("p_domingo")
	tecla(KEY_E)
	pasar(.3)
	await foto("06_sms_madre_1")
	tecla(KEY_DOWN)
	pasar(.05)
	await foto("06_sms_madre_2")
	pasar(.3)
	tecla(KEY_LEFT)

	# El aviso de la red, con de quién es cada número, y la lista para usar uno.
	fila("p_buscaron")
	tecla(KEY_E)
	tecla(KEY_DOWN)
	pasar(.3)
	await foto("07_aviso_de_la_red")
	tecla(KEY_E)
	pasar(.3)
	await foto("08_usar_numero")
	j.cerrar()

	# Responder: una respuesta por pantalla, y la que está tachada.
	b.llegar("p_viernes")
	c.presentar("p_viernes", "leer")
	tecla(KEY_E)
	c._cuadro = 0
	pasar(.3)
	await foto("09_responder")
	tecla(KEY_UP)
	pasar(.3)
	await foto("10_respuesta_tachada")
	j.cerrar()

	# Borradores: la carpeta, el borrador guardado y el cursor que lo sigue escribiendo solo.
	tecla(KEY_C)
	menu("borradores")
	pasar(.3)
	await foto("11_borradores")
	tecla(KEY_E)
	c._cuadro = 0
	pasar(.3)
	await foto("12_borrador")
	c.animar_borrador()
	pasar(2.6)
	await foto("13_borrador_se_escribe_solo")
	c._cortar_cursor()
	d.datos.erase("nokio_cursor")

	# Una llamada de número privado con el aparato en la mano; cortada, queda en Perdidas.
	d.llamadas.llamar("p_privado")
	pasar(.6)
	await foto("14_llamada_numero_privado")
	tecla(KEY_BACKSPACE)
	pasar(.3)
	tecla(KEY_E)
	menu("historial")
	pasar(.3)
	await foto("15_perdidas")
	tecla(KEY_LEFT)

	# Contactos y lo que contesta el teléfono de Cami.
	menu("agenda")
	fila("cami")
	pasar(.3)
	await foto("16_contactos")
	tecla(KEY_E)
	pasar(.6)
	await foto("17_llamando_a_cami")
	pasar(c.MARCA)
	await foto("18_operadora")
	tecla(KEY_LEFT)
	tecla(KEY_LEFT)

	# La fila de Cami cuando un día la presenta, y la confirmación de borrar.
	c.presentar(b.CAMI, "opciones")
	pasar(.3)
	await foto("19_cami_opciones")
	tecla(KEY_DOWN)
	tecla(KEY_E)
	pasar(.3)
	await foto("20_cami_confirmar")
	tecla(KEY_LEFT)
	tecla(KEY_LEFT)
	tecla(KEY_LEFT)

	# Tono, linterna y viborita.
	menu("tono")
	pasar(.3)
	await foto("21_tono")
	tecla(KEY_LEFT)
	menu("viborita")
	c.comida = Vector2i(18, 3)
	for n in 6:
		c.avanzar_vibora()
	tecla(KEY_2)
	c.avanzar_vibora()
	tecla(KEY_6)
	for n in 3:
		c.avanzar_vibora()
	pasar(.3)
	# El 2 hundido: en la viborita mueven las flechas y también 2 4 6 8.
	tecla(KEY_2)
	c.avanzar_vibora()
	await foto("22_viborita")
	c.comida = Vector2i(-1, -1)
	for n in 20:
		c.avanzar_vibora()
	pasar(.3)
	await foto("23_viborita_fin")
	j.cerrar()

	# Con la letra más grande de Ajustes el aparato se agranda.
	j.hud.reescalar(j, j.hud.ESCALAS["Muy grande"])
	tecla(KEY_C)
	pasar(.3)
	await foto("24_letra_muy_grande")
	j.cerrar()
	j.hud.reescalar(j, 1.0)

	# Sin señal en el sendero del fondo.
	var estaba: Vector3 = j.nico.global_position
	j.nico.global_position = Vector3(-10, 0, 40)
	tecla(KEY_C)
	pasar(.3)
	await foto("30_sin_senal_en_el_sendero")
	c.presentar("p_viernes", "leer")
	tecla(KEY_E)
	tecla(KEY_E)
	pasar(.3)
	await foto("31_sin_senal_no_manda")
	j.cerrar()
	j.nico.global_position = estaba

	# De noche, afuera: con la luz de fondo recién prendida y cuando se apagó sola.
	d.ir("mie_noche", true)
	j.nico.global_position = Vector3(3, 0, -9)
	await create_timer(.6).timeout
	c.presentar("p_lunes", "leer")
	pasar(.4)
	await create_timer(.3).timeout
	await foto("40_de_noche_con_luz")
	pasar(c.nokio.lcd.LUZ_DURA + 1.5)
	await create_timer(.3).timeout
	await foto("41_de_noche_sin_luz")
	tecla(KEY_LEFT)
	tecla(KEY_LEFT)
	tecla(KEY_LEFT)
	pasar(.4)
	await create_timer(.3).timeout
	await foto("42_de_noche_reposo")
	j.cerrar()
	print("Capturas en ", salida, " · ", fallos, " fallos")
	await j.apagar_audio_de_prueba()
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		var ruta: String = get_meta(clave)
		for sufijo in ["", ".tmp", ".dias", ".dias.tmp"]:
			if FileAccess.file_exists(ruta + sufijo):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta + sufijo))
	quit(1 if fallos else 0)
