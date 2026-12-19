extends CanvasLayer
## F1 controla el turno. F3 conserva la telemetría al volver al juego.
const Escenas = preload("res://escenas_dev.gd")
const DiasDev = preload("res://medicion/dias_dev.gd")
const Tramos = preload("res://tramos.gd")
const TINTA := Color("#10171af7")
const PAPEL := Color("#f3efdd")
const SUAVE := Color("#a2b6b6")
const MENTA := Color("#8bd4bd")
const NARANJA := Color("#f6b56d")
const META := &"tn_ensayo"
var j
var h
var panel: ColorRect
var visor: ColorRect
var lectura: Label
var resumen: Label
var estado: Label
var paginas: Array[Control] = []
var pestanas: Array[Button] = []
var destinos: Array[Button] = []
var botones_dia: Array[Button] = []
var dia_visto := 0
## «Ahora no»: las decisiones ya tomadas al llegar al salto (DiasDev.PERFILES).
var perfil := "mixto"
var informe_trama: Label
var botones_decision := {}
var velocidades: Array[Button] = []
var saltar: Button
var boton_perfil: Button
var aviso: Label
var informe_mate: Label
var informe_tareas: Label
var informe_inquietud: Label
var informe: Label
var registro: Label
var ver: Button
var eventos: Array = []
var elegida := 0
var pagina := 0
var abrimos_con := Input.MOUSE_MODE_VISIBLE
var ultimo := 0
var bloqueado := false
var aviso_hasta := 0
var marcas = preload("res://areas_dev.gd").new()
var boton_marcas: Button
var objetivo: Label
var restaurar_hud := false
var ultima_mira := "—"
var carpeta_capturas := OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS).path_join("MADRUGADA - Capturas")
var guardando := false
var aviso_foto: Label
var aviso_hasta_foto := 0


func montar(juego):
	j = juego
	h = j.historia
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(marcas)
	marcas.montar(j)
	construir()
	h.cambio_etapa.connect(func(nombre): anotar("Etapa  /  " + nombre))
	h.eleccion.connect(func(t): anotar(t))
	# El registro muestra lo que mide la telemetría, menos los cambios de etapa que ya anota.
	h.medida.connect(
		func(fila: String):
			if not fila.ends_with(",etapa"):
				anotar("Ritmo  /  " + fila.get_slice(",", 3) + "  (" + fila.get_slice(",", 0) + " s)")
	)
	if get_tree().has_meta(META):
		var salto: Dictionary = get_tree().get_meta(META)
		get_tree().remove_meta(META)
		elegida = salto.indice
		eventos = salto.log
		visor.visible = salto.visor
		marcas.visible = salto.marcas
		Engine.time_scale = salto.ritmo
		var anteriores := eventos.duplicate()
		perfil = salto.get("perfil", "mixto")
		DiasDev.iniciar(j, elegida, perfil)
		eventos = anteriores
		anotar("Salto  /  " + lista()[elegida][2])
		actualizar()
	else:
		anotar("Sesión iniciada")


func anotar(t: String):
	eventos.append("%s  %s" % [j.hud.reloj.text, t])
	if eventos.size() > 80:
		eventos.pop_front()


func _input(e: InputEvent):
	if not e is InputEventKey or not e.pressed or e.echo:
		return
	if e.keycode == KEY_F4 or (e.ctrl_pressed and e.keycode == KEY_P):
		get_viewport().set_input_as_handled()
		capturar(e.shift_pressed)
		return
	if j.ajustes.visible:
		return
	if e.keycode == KEY_F1 or (e.ctrl_pressed and e.keycode == KEY_D):
		get_viewport().set_input_as_handled()
		if panel.visible:
			cerrar()
		else:
			abrir()
	elif e.keycode == KEY_F2 or (e.ctrl_pressed and e.keycode == KEY_M):
		get_viewport().set_input_as_handled()
		toggle_marcas()
	elif e.keycode == KEY_F3 or (e.ctrl_pressed and e.keycode == KEY_I):
		get_viewport().set_input_as_handled()
		toggle_visor()
	elif panel.visible and e.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		cerrar()


## El SubViewport sigue mostrando el mundo con el menú abierto. La captura
## limpia no necesita esconder la interfaz ni reanudar la simulación.
func capturar(con_interfaz: bool):
	if guardando or DisplayServer.get_name() == "headless":
		return
	guardando = true
	aviso_foto.hide()
	await RenderingServer.frame_post_draw
	var pantalla: Viewport = get_viewport() if con_interfaz else j.vista
	var imagen := pantalla.get_texture().get_image()
	if not con_interfaz:
		imagen.resize(j.vista.size.x * 2, j.vista.size.y * 2, Image.INTERPOLATE_NEAREST)
	var fecha := Time.get_datetime_string_from_system().replace(":", "-").replace("T", " ")
	var base := carpeta_capturas.path_join("%s - %s" % [fecha, etapa()])
	var ruta := base + ".png"
	var numero := 2
	while FileAccess.file_exists(ruta):
		ruta = base + " (%d).png" % numero
		numero += 1
	var error := DirAccess.make_dir_recursive_absolute(carpeta_capturas)
	if error == OK:
		error = imagen.save_png(ruta)
	if error == OK:
		anotar("Captura  /  " + ruta.get_file())
		aviso_foto.text = "Captura guardada en Descargas / MADRUGADA - Capturas"
	else:
		aviso_foto.text = "No se pudo guardar la captura · " + error_string(error)
	aviso_foto.show()
	aviso_hasta_foto = Time.get_ticks_msec() + 2100
	guardando = false


func abrir():
	if bloqueado or panel.visible:
		return
	j.tareas.frotando = false
	abrimos_con = Input.mouse_mode
	j.nico.enfocar = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	restaurar_hud = j.hud.visible and not j.pausa and j.lectura == "" and j.ui.modo == ""
	if restaurar_hud:
		j.hud.hide()
	objetivo.visible = restaurar_hud
	if restaurar_hud:
		objetivo.text = j.desvio.meta() if j.desvio.activo else "Exploración libre"
	panel.show()
	get_tree().paused = true
	elegida = maxi(0, DiasDev.indice(j.desvio)) if j.desvio.activo else 0
	ver_dia(Tramos.dia(lista()[elegida][0]))
	cambiar_pagina(pagina)
	actualizar()


func cerrar():
	if not panel.visible:
		return
	panel.hide()
	if restaurar_hud:
		j.hud.show()
	get_tree().paused = false
	Input.mouse_mode = abrimos_con
	if j.pausa:
		j.hud.seguir.grab_focus()
	actualizar()


func _exit_tree():
	if panel and panel.visible:
		get_tree().paused = false
	if not j.prueba:
		Engine.time_scale = 1.0


func toggle_marcas():
	marcas.visible = not marcas.visible
	actualizar()


func toggle_visor():
	visor.visible = not visor.visible
	actualizar()


func _process(_delta):
	if aviso_foto.visible and Time.get_ticks_msec() >= aviso_hasta_foto:
		aviso_foto.hide()
	if not panel.visible and not visor.visible:
		return
	if Time.get_ticks_msec() - ultimo < 100:
		return
	ultimo = Time.get_ticks_msec()
	actualizar()


func etapa() -> String:
	if j.ui.modo == "inicio":
		return "título"
	if h.activo:
		return h.etapa
	return "exploración"


func estado_ruta() -> String:
	return (
		"%s   ·   %s   ·   Enfrenta %d de 6"
		% [j.desvio.paso, Tramos.DIAS[j.desvio.dia], j.desvio.conciencia.enfrenta()]
	)


func resumen_estado() -> String:
	var p: Vector3 = j.nico.position
	var vista: String = j.ui.modo if j.ui.modo != "" else j.lectura
	if vista == "":
		vista = "juego"
	if j.pausa:
		vista = "pausa"
	var puertas := PackedStringArray()
	for id in j.edificio.puertas:
		if h.abierta(id):
			puertas.append(id)
	var auto: String = "en marcha" if j.playa.moviendo else j.playa._estado
	return (
		"%s   ·   %s   ·   %.1f s\n%s   ·   %s   ·   %s FPS\nXYZ    %.2f   %.2f   %.2f\nMira   %s\n%s  ·  Afueras %s\nAuto   %s\nPuertas abiertas   %s\n%s"
		% [
			j.hud.reloj.text,
			etapa(),
			h.reloj,
			vista,
			"adentro" if j.interior(p) else "afuera",
			Engine.get_frames_per_second(),
			p.x,
			p.y,
			p.z,
			ultima_mira,
			estado_ruta() if j.desvio.activo else "Exploración libre",
			j.afueras.cuenta() if j.afueras else "—",
			auto,
			", ".join(puertas) if puertas.size() else "ninguna",
			"Cercanía   sectores %d/%d (sin armar %d)   ·   actores %d/%d" % j.cercania.cuenta()
		]
	)


func actualizar():
	ultima_mira = str(j.blanco.get_meta("id")) if is_instance_valid(j.blanco) else "—"
	if visor.visible:
		lectura.text = (
			"%s  ·  %s  +%.1fs   %s×  %d FPS\nXYZ  %.1f  %.1f  %.1f    Mira  %s\n%s%s"
			% [
				j.hud.reloj.text,
				etapa(),
				h.reloj,
				str(Engine.time_scale),
				Engine.get_frames_per_second(),
				j.nico.position.x,
				j.nico.position.y,
				j.nico.position.z,
				ultima_mira,
				estado_ruta() if j.desvio.activo else "Exploración libre",
				"   / PRUEBA" if h.ensayo else ""
			]
		)
	if not panel.visible:
		return
	resumen.text = (
		"%s   /   %s   +%.1fs     %d FPS" % [j.hud.reloj.text, etapa(), h.reloj, Engine.get_frames_per_second()]
	)
	estado.text = "PRUEBA" if h.ensayo else "EN PAUSA"
	boton_marcas.text = "F2  Áreas ✓" if marcas.visible else "F2  Áreas"
	ver.text = "F3  Visor ✓" if visor.visible else "F3  Visor"
	for i in velocidades.size():
		marcar(velocidades[i], is_equal_approx(Engine.time_scale, float([.25, 1, 2, 4][i])))
	if pagina == 0:
		var filas := lista()
		for i in destinos.size():
			destinos[i].text = Tramos.rasgo(filas[i][0], "hora") + "   " + filas[i][2]
			marcar(destinos[i], i == elegida)
		for n in botones_dia.size():
			marcar(botones_dia[n], n == dia_visto)
		boton_perfil.text = "Perfil   " + perfil
		saltar.disabled = not j.afueras
		saltar.text = "Ir a  " + destinos[elegida].text
	elif pagina == 1:
		informe.text = resumen_estado()
	elif pagina == 2:
		registro.text = "\n".join(eventos.slice(maxi(0, eventos.size() - 14)))
	elif pagina == 5:
		informe_inquietud.text = j.inquietud.resumen()
	elif pagina == 6:
		informe_trama.text = trama()
		for id in botones_decision:
			var valor: String = j.desvio.decision(id) if trama_activa() else ""
			botones_decision[id].text = id + "   " + (valor if valor != "" else "—")
	else:
		var en_mano: String = str(j.objetos.mano.get_meta("nombre")) if j.objetos.mano else "nada"
		informe_mate.text = j.mate.resumen() + "\nEn la mano  " + en_mano
		var lineas := ""
		for t in j.tareas.TAREAS:
			lineas += (
				("x  " if j.tareas.hecho[t[0]] else "·  ")
				+ j.tareas._corto(t[0]).rpad(9)
				+ j.tareas.avance(t[0])
				+ "\n"
			)
		var interior: Array[String] = j.tareas.faltan(true)
		var cierre: Array[String] = j.tareas.faltan()
		lineas += "Interior  " + (", ".join(interior) if interior else "listo") + "\n"
		lineas += "Turno completo  " + (", ".join(cierre) if cierre else "listo") + "\n"
		informe_tareas.text = lineas + "Sobresaltos  " + str(j.tareas.sustos)
	if Time.get_ticks_msec() > aviso_hasta:
		aviso.text = ""


func mate_listo():
	var m = j.mate
	m.cargado = true
	m.montana = true
	m.puesta = true
	m.sucio = false
	m.tapada = false
	m.quemado = false
	m.cebado = true
	m.cebado_temp = 80.0
	m.cebadas = 2
	m.sorbos = 4
	m.sorbos_cebada = 4
	m.seco = false
	m._agua_y = .026
	m._guardar_bombilla()
	m._mostrar()
	mensaje("Mate cebado. Agarralo y tomá con R.")


func cambiar_pagina(i: int):
	pagina = i
	for k in paginas.size():
		paginas[k].visible = i == k
		marcar(pestanas[k], i == k)
	actualizar()


func lista() -> Array:
	return DiasDev.ESCENAS


func trama_activa() -> bool:
	return j.desvio.activo


## Pestaña Trama: dónde está la campaña, lo decidido y lo que eso deja decir en la confesión.
func trama() -> String:
	if not j.desvio.activo:
		return "Sin campaña en curso."
	var d = j.desvio
	var c = d.conciencia
	var tachadas := PackedStringArray()
	for fila in c.opciones_confesion():
		if not fila[2]:
			tachadas.append(fila[0])
	return (
		"%s %s   ·   %s   ·   %s\nEnfrenta %d de 6   ·   Corriente %s\nConfesión tachada   %s\nSustos   %s"
		% [
			Tramos.DIAS[d.dia],
			d.fecha(),
			d.fase,
			d.paso,
			c.enfrenta(),
			j.corriente.estado,
			", ".join(tachadas) if tachadas.size() else "ninguna",
			", ".join(d.datos.get("sustos", {}).keys()) if d.datos.get("sustos", {}).size() else "ninguno"
		]
	)


## Cambia una decisión desde el panel: pasa por sus valores y vuelve a «sin decidir».
func rotar_decision(id: String):
	if not trama_activa():
		mensaje("Sin campaña en curso.")
		return
	var d = j.desvio
	var valores: Array = [""] + d.conciencia.valores(id)
	var hechas: Dictionary = d.datos.get("decisiones", {})
	var proximo: String = valores[(valores.find(d.decision(id)) + 1) % valores.size()]
	if proximo == "":
		hechas.erase(id)
	else:
		hechas[id] = proximo
	d.datos.decisiones = hechas
	actualizar()


## Los botones de la pestaña Trama que mueven la campaña o la corriente.
func accion_trama(cual: String):
	if not trama_activa():
		mensaje("Sin campaña en curso.")
		return
	var d = j.desvio
	match cual:
		"paso":
			d._dia.resolver()
		"tramo":
			var proximo: String = Tramos.siguiente(d.fase)
			if proximo != "":
				d.ir(proximo)
			else:
				mensaje("Es el último tramo del día.")
		"cierre":
			d.cerrar_dia()
		"corte":
			j.corriente.cortar("estacion")
		"apagon":
			j.corriente.cortar("pueblo")
		"generador":
			j.corriente.generar(j.corriente.estado != "generador")
		"red":
			j.corriente.volver()
		"susto_real":
			mensaje(forzar_susto(j.acecho.EVENTOS, "real"))
		"susto_culpa":
			mensaje(forzar_susto(j.culpa.EVENTOS, "culpa"))
		"arena", "alerta", "captura":
			if j.persecucion.activa:
				j.persecucion.forzar(cual)
			else:
				mensaje("Sin persecución en curso: saltá a una arena del sábado.")
	anotar("Trama  /  " + cual)
	actualizar()


## Fuerza el próximo susto de esa capa que le toca al tramo en curso (o al día, si el tramo no tiene) y
## todavía no pasó. Lo real deja su rastro; ella aparece ocho metros delante de Nico, mirándolo.
func forzar_susto(eventos: Dictionary, capa: String) -> String:
	var d = j.desvio
	var elegido := ""
	for del_tramo in [true, false]:
		for id in eventos:
			var tramo: String = eventos[id][0]
			if j.sustos.hecho(id) or elegido != "":
				continue
			if tramo == d.fase if del_tramo else Tramos.dia(tramo) == d.dia:
				elegido = id
	if elegido == "":
		return "No queda un susto de esa capa para hoy."
	if capa == "real":
		j.acecho.dejar(elegido)
		return "Real: " + elegido
	var frente: Vector3 = -j.nico.global_transform.basis.z
	var punto: Vector3 = j.nico.global_position + Vector3(frente.x, 0, frente.z).normalized() * 8.0
	punto.y = 0.0
	if not j.culpa.aparecer(elegido, punto, j.nico.global_position):
		return "Culpa: %s no puede aparecer ahí (hay un testigo o está cerca de la estación)." % elegido
	return "Culpa: " + elegido


func elegir(i: int):
	elegida = i
	actualizar()


## La hoja de escenas muestra las filas de un día, en dos columnas y en el orden de la tabla.
func ver_dia(n: int):
	dia_visto = n
	var k := 0
	for i in destinos.size():
		destinos[i].visible = Tramos.dia(lista()[i][0]) == n
		if destinos[i].visible:
			destinos[i].position = Vector2(k % 2 * 218, 54 + (k / 2) * 20)
			k += 1
	if is_inside_tree() and saltar:
		actualizar()


func salto():
	if bloqueado or not j.afueras:
		return
	bloqueado = true
	get_tree().set_meta(
		META,
		{
			"indice": elegida,
			"perfil": perfil,
			"log": eventos,
			"visor": visor.visible,
			"marcas": marcas.visible,
			"ritmo": Engine.time_scale
		}
	)
	cerrar()
	j.salir(true)


func viaje(sitio: String):
	if j.ui.modo != "" or j.lectura != "" or j.pausa:
		mensaje("Volvé al juego para moverte.")
		return
	if not h.ensayo and h.activo:
		h.ensayo = true
	if j.desvio.activo:
		DiasDev.mover(j, sitio)
	else:
		Escenas.mover(j, sitio)
	anotar("Mover  /  " + sitio)
	cerrar()


func copiar():
	var datos := (
		"MADRUGADA %s · Godot " % ProjectSettings.get_setting("application/config/version")
		+ str(Engine.get_version_info().string)
		+ "\n"
		+ resumen_estado()
	)
	datos += (
		"\nObjetivo  "
		+ (j.desvio.meta() if j.desvio.activo else "—")
		+ "\nDiálogo  "
		+ h.pendiente
		+ "\nEventos\n"
		+ "\n".join(eventos)
		+ "\nRitmo\n"
		+ h.resumen_ritmo()
	)
	if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
		DisplayServer.clipboard_set(datos)
		mensaje("Informe copiado al portapapeles.")
	else:
		mensaje("Portapapeles no disponible.")


func mensaje(t: String):
	aviso.text = t
	aviso_hasta = Time.get_ticks_msec() + 2800


func fondo(p: Node, x: int, y: int, w: int, alto: int, c: Color) -> ColorRect:
	return j.hud.rect(p, Vector2(x, y), Vector2(w, alto), c)


func texto(p: Node, t: String, x: int, y: int, w: int, alto: int, tam: int, color: Color = PAPEL) -> Label:
	var l: Label = j.hud.rotulo(p, t, Vector2(x, y), Vector2(w, alto), tam)
	# El panel de desarrollo queda fuera de la escala de texto del jugador.
	l.remove_meta(&"px")
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_constant_override("outline_size", 0)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.clip_text = true
	return l


func estilo(c: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(4)
	return s


func marcar(b: Button, activo: bool):
	if b.has_meta("marcado") and b.get_meta("marcado") == activo:
		return
	b.set_meta("marcado", activo)
	b.add_theme_stylebox_override("normal", estilo(Color("#37453f") if activo else Color("#243033")))
	b.add_theme_color_override("font_color", MENTA if activo else PAPEL)


func boton(p: Node, t: String, x: int, y: int, w: int, alto: int, fn: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.position = Vector2(x, y)
	b.size = Vector2(w, alto)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", j.hud.letra)
	b.add_theme_font_size_override("font_size", 14)
	b.add_theme_stylebox_override("hover", estilo(Color("#435354")))
	b.add_theme_stylebox_override("pressed", estilo(Color("#62503b")))
	b.add_theme_stylebox_override("disabled", estilo(Color("#202729")))
	b.add_theme_color_override("font_disabled_color", Color("#85908e"))
	marcar(b, false)
	b.pressed.connect(fn)
	p.add_child(b)
	return b


func construir():
	visor = fondo(self, 24, 63, 434, 82, Color("#0b1215de"))
	fondo(visor, 0, 0, 3, 82, MENTA)
	lectura = texto(visor, "", 12, 4, 416, 74, 13, MENTA)
	visor.hide()
	panel = fondo(self, 0, 0, 1152, 648, Color("#0104042b"))
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	objetivo = texto(panel, "", 28, 530, 602, 92, 15)
	objetivo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objetivo.add_theme_constant_override("outline_size", 5)
	var p := fondo(panel, 674, 10, 468, 628, TINTA)
	fondo(p, 0, 0, 468, 3, NARANJA)
	texto(p, "Control de turno", 20, 11, 268, 31, 18)
	estado = texto(p, "", 269, 11, 99, 31, 13, MENTA)
	boton(p, "F1  ×", 375, 11, 73, 30, cerrar)
	resumen = texto(p, "", 20, 43, 426, 25, 13, SUAVE)
	for i in 7:
		pestanas.append(
			boton(
				p,
				["Escenas", "Mundo", "Registro", "Mate", "Tareas", "Inquietud", "Trama"][i],
				20 + i * 61,
				79,
				59,
				34,
				cambiar_pagina.bind(i)
			)
		)
		pestanas[i].add_theme_font_size_override("font_size", 11)
		paginas.append(fondo(p, 20, 123, 428, 381, Color.TRANSPARENT))
	var s := paginas[0]
	texto(s, "Ahora no", 0, 0, 428, 26, 14)
	# Un día por vez: las filas de los cinco juntas no entran en la hoja.
	for n in DiasDev.ROTULOS.size():
		botones_dia.append(boton(s, DiasDev.ROTULOS[n], n * 86, 28, 84, 22, ver_dia.bind(n)))
		botones_dia[n].add_theme_font_size_override("font_size", 12)
	for i in lista().size():
		var info: Array = lista()[i]
		destinos.append(boton(s, info[1] + "   " + info[2], 0, 54, 210, 19, elegir.bind(i)))
		destinos[i].add_theme_font_size_override("font_size", 12)
		destinos[i].clip_text = true
	ver_dia(Tramos.dia(lista()[elegida][0]))
	boton_perfil = boton(
		s,
		"",
		0,
		280,
		428,
		31,
		func():
			var nombres: Array = DiasDev.PERFILES.keys()
			perfil = nombres[(nombres.find(perfil) + 1) % nombres.size()]
			actualizar()
	)
	saltar = boton(s, "", 0, 316, 428, 34, salto)
	saltar.add_theme_color_override("font_color", Color("#262019"))
	saltar.add_theme_stylebox_override("normal", estilo(NARANJA))
	texto(s, "Ensayo sin guardar. Reemplaza el turno en curso.", 0, 352, 428, 28, 13, SUAVE)
	var m := paginas[1]
	informe = texto(m, "", 0, 0, 428, 154, 14, MENTA)
	texto(m, "Mover a Nico", 0, 156, 428, 26, 14)
	var d := 0
	for sitio in Escenas.SITIOS:
		boton(m, sitio, d % 2 * 218, 184 + (d / 2) * 31, 210, 28, viaje.bind(sitio))
		d += 1
	boton(m, "Copiar estado", 218, 344, 210, 33, copiar)
	var l := paginas[2]
	texto(l, "Últimos eventos del recorrido", 0, 0, 428, 27, 14, SUAVE)
	registro = texto(l, "", 0, 32, 428, 302, 13)
	registro.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	boton(l, "Copiar informe", 0, 344, 210, 33, copiar)
	boton(
		l,
		"Limpiar registro",
		218,
		344,
		210,
		33,
		func():
			eventos.clear()
			actualizar()
	)
	var tm := paginas[6]
	informe_trama = texto(tm, "", 0, 0, 428, 96, 13, MENTA)
	informe_trama.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	texto(tm, "Decisiones (un clic pasa al valor siguiente)", 0, 100, 428, 24, 13, SUAVE)
	var decisiones: Array = preload("res://conciencia.gd").DECISIONES
	for i in decisiones.size():
		var decision: String = decisiones[i][0]
		botones_decision[decision] = boton(
			tm, decision, i % 2 * 218, 126 + (i / 2) * 30, 210, 27, rotar_decision.bind(decision)
		)
	var acciones := [
		["Paso siguiente", "paso"],
		["Tramo siguiente", "tramo"],
		["Cerrar el día", "cierre"],
		["Cortar la luz", "corte"],
		["Apagón", "apagon"],
		["Generador sí o no", "generador"],
		["Vuelve la red", "red"],
		["Susto real del tramo", "susto_real"],
		["Culpa del tramo", "susto_culpa"],
		["Arena siguiente", "arena"],
		["Alerta a 1", "alerta"],
		["Captura", "captura"],
	]
	for i in acciones.size():
		boton(tm, acciones[i][0], i % 2 * 218, 218 + (i / 2) * 27, 210, 25, accion_trama.bind(acciones[i][1]))
	var mt := paginas[3]
	informe_mate = texto(mt, "", 0, 0, 428, 120, 14, MENTA)
	informe_mate.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	boton(
		mt,
		"Agua caliente",
		0,
		140,
		210,
		33,
		func():
			j.mate.calentar()
			mensaje("Pava y termo a 82 °C.")
	)
	boton(mt, "Mate listo", 218, 140, 210, 33, mate_listo)
	boton(
		mt,
		"Reiniciar mate",
		0,
		181,
		210,
		33,
		func():
			j.mate.reiniciar()
			mensaje("Mate como al empezar el turno.")
	)
	boton(
		mt,
		"Reiniciar objetos",
		218,
		181,
		210,
		33,
		func():
			j.objetos.reiniciar()
			j.mate.reiniciar()
			j.tareas.reiniciar()
			mensaje("Objetos en su lugar.")
	)
	var tr := paginas[4]
	informe_tareas = texto(tr, "", 0, 0, 428, 150, 13, MENTA)
	informe_tareas.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var k := 0
	for t in j.tareas.TAREAS:
		var id: String = t[0]
		boton(
			tr,
			"Resolver  " + j.tareas._corto(id),
			k % 2 * 218,
			160 + (k / 2) * 36,
			210,
			32,
			func():
				j.tareas.resolver(id)
				mensaje("Tarea resuelta: " + j.tareas._corto(id) + ".")
		)
		k += 1
	boton(
		tr,
		"Reiniciar tareas",
		0,
		272,
		210,
		33,
		func():
			j.tareas.reiniciar()
			mensaje("Lista como al empezar.")
	)
	boton(
		tr,
		"Pistas de las 03:12",
		218,
		272,
		210,
		33,
		func():
			j.tareas.de_madrugada()
			mensaje("Huellas, espejo y camioneta.")
	)
	texto(
		tr,
		"Clic sostenido con trapeador, escoba o rejilla.\nBalde lleno en la pileta de atrás del mostrador.",
		0,
		316,
		428,
		60,
		13,
		SUAVE
	)
	texto(
		mt,
		"E agarrar   R usar en la mano   Q dejar\nClic tirar (mantener = más fuerza)\nClic derecho mirar y girar   Rueda acercar",
		0,
		232,
		428,
		90,
		13,
		SUAVE
	)
	# Inquietud: cada microevento se dispara al volver al juego, aunque ya haya pasado o no se cumpla
	# lo que pide (vista, distancia, radio prendida).
	var iq := paginas[5]
	informe_inquietud = texto(iq, "", 0, 0, 428, 150, 12, MENTA)
	informe_inquietud.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	informe_inquietud.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var n := 0
	for id in j.inquietud.EVENTOS:
		boton(
			iq,
			"%s  ·  %d" % [id, j.inquietud.EVENTOS[id]],
			n % 2 * 218,
			156 + (n / 2) * 30,
			210,
			27,
			func():
				j.inquietud.forzar(id)
				mensaje("Inquietud: " + id + " al volver al juego.")
		)
		n += 1
	boton(
		iq,
		"Reiniciar inquietud",
		0,
		344,
		428,
		33,
		func():
			j.inquietud.reiniciar()
			mensaje("Ningún microevento pasó todavía.")
	)
	fondo(p, 20, 513, 428, 1, Color("#48504c"))
	texto(p, "Ritmo", 20, 524, 72, 30, 14)
	for i in 4:
		var ritmo: float = [.25, 1, 2, 4][i]
		var cambiar := func():
			Engine.time_scale = ritmo
			actualizar()
		velocidades.append(boton(p, str(ritmo).trim_suffix(".0") + "×", 92 + i * 90, 523, 85, 32, cambiar))
	boton_marcas = boton(p, "", 20, 565, 137, 34, toggle_marcas)
	ver = boton(p, "", 165, 565, 137, 34, toggle_visor)
	boton(p, "Esc  Volver", 310, 565, 138, 34, cerrar)
	(
		texto(panel, "F4   Captura limpia      Shift + F4   Con interfaz", 28, 613, 615, 23, 13, PAPEL)
		. add_theme_constant_override("outline_size", 4)
	)
	aviso_foto = texto(self, "", 28, 153, 640, 30, 14, PAPEL)
	aviso_foto.add_theme_constant_override("outline_size", 5)
	aviso_foto.hide()
	aviso = texto(p, "", 20, 600, 440, 24, 12, NARANJA)
	preload("res://medicion/musica_dev.gd").montar(self)
	panel.hide()
