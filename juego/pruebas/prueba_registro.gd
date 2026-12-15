extends SceneTree
## Prueba local, sin archivos del jugador.
var fallos := 0


func _initialize():
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle)


func ultimo(h) -> String:
	return h.marcas_ritmo[-1][3] if h.marcas_ritmo else ""


func eventos(h) -> Array:
	return h.marcas_ritmo.map(func(m): return m[3])


## La cabecera de la sesión: versión, calidad, resolución, letra y teclas, sin comas ni dos puntos.
func cabecera(j, r):
	var c: String = r.cabecera(j)
	for campo in ["version=", "calidad=", "resolucion=", "letra=", "teclas="]:
		verificar(campo in c, "cabecera con " + campo + ": " + c)
	verificar(not "," in c and not ":" in c, "la cabecera no rompe el CSV: " + c)
	verificar(
		("version=" + str(ProjectSettings.get_setting("application/config/version"))) in c, "versión del proyecto"
	)


## El mayor intervalo sin avanzar en cada tramo y los segundos quieto, al dejar el tramo.
func sin_progreso(j, h):
	h.marcas_ritmo.clear()
	h.etapa = "turno"
	h.jugado = 100.0
	h.medir("etapa")
	h.jugado = 120.0
	h.medir("tarea:basura")
	h.jugado = 210.0
	h.medir("tarea:trapear")
	h.jugado = 230.0
	h.etapa = "llega"
	h.medir("etapa")
	verificar(eventos(h).has("sin_progreso:turno:90:0"), "tiempo sin progresar del turno: " + str(eventos(h)))
	h.jugado = 233.0
	h.etapa = "saludo"
	h.medir("etapa")
	verificar(not str(eventos(h)).contains("sin_progreso:llega"), "un tramo de segundos no deja fila")


## Con algo en la mano sobre un blanco que no lo acepta, lo que nadie atiende y lo repetido.
func fallidas(j, h, r):
	h.marcas_ritmo.clear()
	r.fallida(h, "balde", "caja")
	r.fallida(h, "balde", "caja")
	verificar(eventos(h).count("fallida:balde:caja") == 1 and r.fallidas == 2, "fallidas con objeto: una fila")
	var a := Area3D.new()
	a.set_meta("id", "cosa_muda")
	j.mundo.add_child(a)
	for i in 3:
		j.usar(a)
	verificar(eventos(h).has("rechazo:cosa_muda") and r.rechazados == 3, "el uso que nadie atiende: " + str(eventos(h)))
	verificar(eventos(h).has("repite:cosa_muda"), "tres usos seguidos del mismo blanco")
	a.queue_free()
	r.segundos = 1.0
	r.latir(h)
	verificar(
		ultimo(h).begins_with("latido:") and ultimo(h).split(":")[5] == "2", "fallidas en el latido: " + ultimo(h)
	)


## Al salir: el tiempo por lugar.
func zonas(j, h, r):
	j.nico.position = Vector3(7.0, 0, 2.0)
	for i in 100:
		r.cuadro(j, .05)
	r.resumir(h)
	var fila: String = ultimo(h)
	verificar(fila.begins_with("zonas:") and "shop=" in fila and "deposito=5" in fila, "tiempo por lugar: " + fila)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	var j = current_scene
	var h = j.historia
	h.ritmo = ""
	h.sesion = "aislada"
	h.activo = true
	var r = j.registro
	j.nico.position = Vector3(0, 0, 2)
	j.nico.velocity = Vector3.ZERO
	j.ui.modo = ""
	for i in 600:
		r.cuadro(j, .05)
	verificar(h.marcas_ritmo.size() == 2, "una zona y un latido")
	verificar(h.marcas_ritmo[0][3] == "zona:shop", "primera visita")
	# fps:lentos:intentos:vacíos:fallidas:rechazados:quieto:zona
	verificar(
		h.marcas_ritmo[1][3] == "latido:20:0:0:0:0:0:30:shop", "latido sin datos personales: " + h.marcas_ritmo[1][3]
	)
	j.pausa = true
	r.cuadro(j, 60.0)
	j.pausa = false
	h.ensayo = true
	r.cuadro(j, 60.0)
	verificar(h.marcas_ritmo.size() == 2, "sin latidos durante pausa o ensayo")
	h.ensayo = false
	cabecera(j, r)
	sin_progreso(j, h)
	fallidas(j, h, r)
	zonas(j, h, r)
	var s = j.sonido
	j.nico.position = Vector3(7.5, 0, 2)
	s.set_inside(true)
	s._process(1.0)
	var cerrada: float = s._wet_mix
	j.edificio.puertas.servicio.abierta = true
	s._process(1.0)
	verificar(s._wet_mix > cerrada, "entra lluvia por la puerta abierta")
	j.edificio.puertas.servicio.abierta = false
	s._process(1.0)
	verificar(is_equal_approx(s._wet_mix, cerrada), "se atenúa al cerrar")
	j.edificio.puertas.bano.abierta = true
	s._process(1.0)
	verificar(is_equal_approx(s._wet_mix, cerrada), "el baño no abre el depósito a la lluvia")
	s.lluvia_db = 4.0
	s._process(1.0)
	var lluvia: float = s._window.volume_db
	s.escucha("espera")
	s._process(4.0)
	verificar(not s.compresor.playing, "la heladera corta antes de los pasos")
	verificar(s._window.volume_db < lluvia - 8, "cede la lluvia incluso en tormenta")
	for etapa in ["espera", "golpes"]:
		verificar(h.CLIMA[etapa][0] == "" and h.CLIMA[etapa][1] == "", "sin música ni acento en " + etapa)
	s.escucha("planilla")
	s._process(2.0)
	verificar(s.compresor.playing and is_equal_approx(s._window.volume_db, lluvia), "se recupera el ambiente")
	await j.apagar_audio_de_prueba()
	print("REGISTRO | fallos ", fallos)
	quit(int(fallos > 0))
