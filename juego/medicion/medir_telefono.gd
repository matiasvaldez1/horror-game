extends SceneTree
## Cuánto cuesta el Nokio: que sacarlo por primera vez no tire un cuadro (el sombreador del cristal se
## compila en la carga, celular._entibiar) y que abierto y quieto no se dibuje. Con ventana y sin vsync:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy \
##     --script res://medicion/medir_telefono.gd -- [--frio] [--tope 16]
## Entra a la campaña como quien juega, mide el cuadro de base con el teléfono guardado, lo saca (la primera
## vez y la segunda), aprieta teclas, lo deja quieto con la luz de fondo prendida, espera a que se apague
## sola y lo deja quieto otra vez. De cada tramo informa el peor cuadro y la mediana, cuántas veces se pintó
## una pantalla en el cristal (celular.pintar) y cuántas se dibujaron el cuerpo (cada una revela la lámina:
## unas cuatrocientas llamadas) y el cristal (la señal draw de cada nodo).
## Sale con 1 si sacarlo o apretar una tecla pasa del tope (ms sobre la mediana de base; por defecto 16, un
## cuadro a 60 por segundo: más que eso es un cuadro perdido), o si quieto y sin que la luz esté cambiando se
## dibuja algo. --frio saltea el precalentado, para ver cuánto ahorra. El peor cuadro de la base dice cuánto
## ruido tiene la corrida: conviene repetirla si pasa de unos 10 ms.
const Copy = preload("res://copy.gd")
const Muestra = preload("res://pruebas/prueba_bandeja.gd")
var tope := 16.0
var frio := false
var fallos := 0
var j
var c
var _cuerpo := 0
var _cristal := 0
var _pintadas := 0


func _initialize():
	if DisplayServer.get_name() == "headless":
		printerr("La medición requiere un dispositivo gráfico")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	frio = "--frio" in args
	var i := args.find("--tope")
	if i >= 0 and i + 1 < args.size():
		tope = float(args[i + 1])
	if frio:
		set_meta(&"tn_nokio_frio", true)
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(clave, "user://medir_telefono_%d_%s.tmp" % [OS.get_process_id(), clave])
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	call_deferred("ejecutar")


func tecla(k: Key):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j._input(e)


## Corre `segundos` de juego y devuelve [peor cuadro, mediana] en milisegundos. `antes` se llama al empezar,
## ya con el reloj andando: lo que cueste entra en el primer cuadro.
func medir(segundos: float, antes := Callable()) -> Array:
	await process_frame
	var tiempos := []
	var inicio := Time.get_ticks_usec()
	var marca := inicio
	if antes.is_valid():
		antes.call()
	while tiempos.size() < 5 or marca - inicio < segundos * 1000000.0:
		await process_frame
		var ahora := Time.get_ticks_usec()
		tiempos.append((ahora - marca) / 1000.0)
		marca = ahora
	var orden := tiempos.duplicate()
	orden.sort()
	return [orden[-1], orden[orden.size() / 2]]


func informar(nombre: String, t: Array, base: float, limite := -1.0, quieto := false):
	var dibujos := "pantallas pintadas %d, cuerpo dibujado %d, cristal %d" % [_pintadas, _cuerpo, _cristal]
	var mal := ""
	if limite >= 0.0 and t[0] - base > limite:
		mal = "  ← pasa el tope de %.0f ms" % limite
	if quieto and _pintadas + _cuerpo + _cristal > 0:
		mal += "  ← se dibuja estando quieto"
	if mal != "":
		fallos += 1
	print("%-34s peor %6.2f ms   mediana %5.2f ms   %s%s" % [nombre, t[0], t[1], dibujos, mal])
	_pintadas = 0
	_cuerpo = 0
	_cristal = 0


func ejecutar():
	create_timer(170.0).timeout.connect(func(): quit(1))
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	j = current_scene
	while j.carga:
		await process_frame
	await create_timer(1.5).timeout
	j.ui.portada()
	j.ui.instantaneo = true
	var d = j.desvio
	d.empezar(false, true)
	d.seguir()
	Muestra.sembrar(j, false)
	c = j.celular
	# Prendido y con lo acumulado ya en la bandeja, sin haberlo sacado nunca: sacarlo es lo que se mide.
	d.datos.nokio_prendido = true
	d.bandeja.prender()
	for n in 6:
		d.bandeja.entrar_pendiente()
	c.nokio.draw.connect(func(): _cuerpo += 1)
	c.nokio.lcd.draw.connect(func(): _cristal += 1)
	await create_timer(1.0).timeout
	print("Nokio · %s · tope %.0f ms sobre la base" % ["sin precalentar" if frio else "precalentado en la carga", tope])
	var base: Array = await medir(3.0)
	informar("guardado (base)", base, base[1])
	if base[0] - base[1] > 3.0:
		print(
			(
				"  (la base ya tiene cuadros %.1f ms por encima de su mediana: hay otra cosa corriendo; conviene repetir)"
				% (base[0] - base[1])
			)
		)
	var antes_de: int = c.pintadas
	var t: Array = await medir(.5, func(): tecla(KEY_C))
	_pintadas = c.pintadas - antes_de
	informar("sacarlo, la primera vez", t, base[1], tope)
	j.cerrar()
	await medir(.3)
	_cuerpo = 0
	_cristal = 0
	antes_de = c.pintadas
	t = await medir(.5, func(): tecla(KEY_C))
	_pintadas = c.pintadas - antes_de
	informar("sacarlo, la segunda", t, base[1], tope)
	# Teclas: la bandeja (hay mensajes sin leer), bajar y subir, leer uno, pasar de pantalla y volver.
	for paso in [
		["tecla: bandeja", KEY_E],
		["tecla: abajo", KEY_DOWN],
		["tecla: arriba", KEY_UP],
		["tecla: leer", KEY_E],
		["tecla: otra pantalla", KEY_DOWN],
		["tecla: atrás", KEY_LEFT],
		["tecla: al menú", KEY_LEFT],
		["tecla: al reposo", KEY_LEFT]
	]:
		antes_de = c.pintadas
		t = await medir(.4, func(): tecla(paso[1]))
		_pintadas = c.pintadas - antes_de
		informar(paso[0], t, base[1], tope)
	if not c.abierto or c.modo != "reposo":
		fallos += 1
		print("  ← el recorrido de teclas no terminó en reposo (%s)" % c.modo)
	# Quieto con la luz de fondo prendida: no tiene que dibujarse nada.
	c.nokio.lcd.tocar()
	await medir(.5)
	_cuerpo = 0
	_cristal = 0
	antes_de = c.pintadas
	t = await medir(4.0)
	_pintadas = c.pintadas - antes_de
	informar("abierto y quieto, con luz", t, base[1], -1.0, true)
	# La luz se apaga sola: ahí sí se dibuja, lo que dura el apagado.
	antes_de = c.pintadas
	c.nokio.lcd.fijar_luz(1.0, .05)
	t = await medir(1.5)
	_pintadas = c.pintadas - antes_de
	var se_apago: bool = c.nokio.lcd.luz == 0.0
	informar("la luz de fondo se apaga", t, base[1], tope)
	if not se_apago:
		fallos += 1
		print("  ← la luz no llegó a apagarse")
	await medir(.3)
	_cuerpo = 0
	_cristal = 0
	antes_de = c.pintadas
	t = await medir(4.0)
	_pintadas = c.pintadas - antes_de
	informar("abierto y quieto, sin luz", t, base[1], -1.0, true)
	j.cerrar()
	_cuerpo = 0
	_cristal = 0
	t = await medir(2.0)
	informar("guardado otra vez", t, base[1], -1.0, true)
	print("Nokio · ", "sin tirones" if fallos == 0 else "%d problemas" % fallos)
	await j.apagar_audio_de_prueba()
	for clave in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		var ruta: String = get_meta(clave)
		for sufijo in ["", ".tmp", ".dias", ".dias.tmp"]:
			if FileAccess.file_exists(ruta + sufijo):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta + sufijo))
	quit(1 if fallos else 0)
