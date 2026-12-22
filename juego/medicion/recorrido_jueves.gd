extends SceneTree
## Recorrido con ventana del jueves 16 («Ahora no»), de las 18:00 al cierre, jugado por un autómata que
## camina con la tecla de avanzar, mira cada zona antes de usarla y aprieta las teclas de verdad
## (Input.parse_input_event): usar, celular, tomar, dejar y las del diálogo. Saca una captura en cada beat.
## Desde la raíz:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy \
##     --script res://medicion/recorrido_jueves.gd -- [--salida /tmp/recorrido_jueves] [--escala 4] \
##     [--calidad Alta|Media|Baja] [--desde jue_corte] [--hasta jue_noticia] [--celular tiro|guardo|vuelta]
## Con --sin-fotos corre también sin ventana (--headless): sirve para repasar el camino, no para mirarlo.
## --escala acelera el reloj del motor (el juego corre los mismos pasos, más por segundo): la duración que
## informa es la del día en segundos de juego. --desde y --hasta recortan el recorrido a unos tramos (para
## mirar el corte y la niebla en otra calidad).
## Camino directo: contesta a la madre, escucha a doña Irma, saca el Nokio en el corte, atiende a Sergio,
## cambia las pilas, arranca el generador al tercer tirón, sube el volumen de la tele, abre el armario, baja
## al paredón, elige, hace la lista de cierre, apaga el generador, sube la llave del pilar y se va.
## Lo que el autómata no puede hacer con la entrada (un atasco, una zona que no logra mirar) lo resuelve a
## mano y lo cuenta: el informe final dice cuántas veces. No reemplaza a una persona: no dice si se
## entiende qué hacer, si asusta ni si se lee en una pantalla oscura.
const DiasDev = preload("res://medicion/dias_dev.gd")
const Tramos = preload("res://tramos.gd")
const Fondo = preload("res://fondo.gd")
const Generador = preload("res://generador.gd")
const Copy = preload("res://copy.gd")
## Dónde se busca camino: la estación con su playón, el costado del depósito y la tranquerita.
const ZONA := Rect2(-22, -24, 46, 40)
const CELDA := .5
const ALCANCE := 1.5
## Lo que tarda quien juega en terminar de leer una línea ya escrita (segundos por letra) y la pausa
## antes de apretar.
const LECTURA := 1.0 / 60.0
const DUDA := .6
var j
var d
var h
var salida := "/tmp/recorrido_jueves"
var escala := 1.0
var desde := "jue_turno"
var hasta_tramo := ""
var celular_cami := "guardo"
var fotos := 0
var sin_fotos := false
var atascos := 0
var a_mano := 0
var fallos := 0
var _grillas := {}
var _dt := 1.0 / 60.0
var _ajustes := "user://recorrido_jueves_%d.cfg" % OS.get_process_id()


func _initialize():
	set_meta(&"tn_archivo_ajustes", _ajustes)
	set_meta(&"tn_partida", _ajustes + ".partida")
	set_meta(&"tn_ritmo", _ajustes + ".ritmo")
	sin_fotos = "--sin-fotos" in OS.get_cmdline_user_args()
	if DisplayServer.get_name() == "headless" and not sin_fotos:
		printerr("El recorrido necesita una ventana (o --sin-fotos).")
		quit(1)
		return
	salida = _arg("--salida", salida)
	escala = maxf(1.0, float(_arg("--escala", "1")))
	desde = _arg("--desde", desde)
	hasta_tramo = _arg("--hasta", "")
	celular_cami = _arg("--celular", celular_cami)
	var calidad := _arg("--calidad", "")
	if calidad != "":
		var cfg := ConfigFile.new()
		cfg.set_value("ajustes", "calidad", calidad)
		cfg.save(_ajustes)
	DirAccess.make_dir_recursive_absolute(salida)
	call_deferred("ejecutar")


func _arg(nombre: String, defecto: String) -> String:
	var args := OS.get_cmdline_user_args()
	var i := args.find(nombre)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else defecto


func nota(texto: String):
	print("%6.0f s  %s  %s / %s  %s" % [h.jugado, j.hud.reloj.text, d.fase, d.paso, texto])


func falla(texto: String):
	fallos += 1
	printerr("FALLÓ ", texto, "  (", d.fase, " / ", d.paso, ")")


# --- Entrada y espera ----------------------------------------------------------------


## Un paso del juego. Si la ventana perdió el foco y el juego se pausó, lo despausa.
func cuadro():
	if j.pausa:
		j.poner_pausa(false)
	await physics_frame


## Segundos de juego.
func esperar(s: float):
	var cuadros := ceili(s / _dt)
	for n in cuadros:
		await cuadro()


## Espera a que se cumpla algo. Devuelve si se cumplió antes del tope (segundos de juego).
func hasta(condicion: Callable, tope := 60.0) -> bool:
	var cuadros := ceili(tope / _dt)
	for n in cuadros:
		if condicion.call():
			return true
		await cuadro()
	return condicion.call()


func apretar(k: Key, valor := true):
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = valor
	Input.parse_input_event(e)


func tecla(k: Key, sostenida := .08):
	apretar(k, true)
	await esperar(sostenida)
	apretar(k, false)
	await cuadro()
	await cuadro()


func foto(nombre: String):
	fotos += 1
	if sin_fotos:
		nota("(captura %s)" % nombre)
		return
	for i in 3:
		await process_frame
	var imagen := root.get_texture().get_image()
	var ruta := salida.path_join("%02d_%s.png" % [fotos, nombre])
	if imagen == null or imagen.is_empty() or imagen.save_png(ruta) != OK:
		falla("no se pudo guardar " + ruta)
	nota("captura " + ruta.get_file())


# --- Caminar --------------------------------------------------------------------------


func _piso(q: Vector2) -> float:
	var espacio: PhysicsDirectSpaceState3D = j.nico.get_world_3d().direct_space_state
	var arriba := Vector3(q.x, 2.2, q.y)
	var piso := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(arriba, arriba + Vector3.DOWN * 3.0, 1))
	return piso.position.y if not piso.is_empty() and piso.normal.y > .8 else INF


func _puerta(id: String, abierta: bool):
	var p: Dictionary = j.edificio.puertas[id]
	p.hoja.position.x = p.destino if abierta else 0.0


## Las celdas por las que se camina, con todas las puertas abiertas salvo las de `cerradas`: {celda: alto}.
## Las puertas se abren sólo para medir: vuelven a quedar como estaban.
func _grilla(cerradas: Array) -> Dictionary:
	var clave := ",".join(PackedStringArray(cerradas))
	if _grillas.has(clave):
		return _grillas[clave]
	var antes := {}
	for id in j.edificio.puertas:
		antes[id] = j.edificio.puertas[id].hoja.position.x
		_puerta(id, id not in cerradas)
	for n in 3:
		await physics_frame
	var celdas := {}
	for x in range(roundi(ZONA.position.x / CELDA), roundi(ZONA.end.x / CELDA) + 1):
		for z in range(roundi(ZONA.position.y / CELDA), roundi(ZONA.end.y / CELDA) + 1):
			var alto := _piso(Vector2(x, z) * CELDA)
			if alto != INF:
				celdas[Vector2i(x, z)] = alto
	# Sólo quedan las celdas con paso a alguna vecina (lo demás son techos y mesadas). El paso tiene que
	# valer para los dos lados: desde adentro de una pared siempre «se sale», y por ahí no se camina.
	var vecinas := {}
	for c in celdas:
		var a := Vector3(c.x * CELDA, celdas[c], c.y * CELDA)
		for paso in [Vector2i(1, 0), Vector2i(0, 1)]:
			var n: Vector2i = c + paso
			if not celdas.has(n):
				continue
			var b := Vector3(n.x * CELDA, celdas[n], n.y * CELDA)
			if j.gente._pisable(a, b) and j.gente._pisable(b, a):
				if not vecinas.has(c):
					vecinas[c] = []
				if not vecinas.has(n):
					vecinas[n] = []
				vecinas[c].append(n)
				vecinas[n].append(c)
	for id in antes:
		j.edificio.puertas[id].hoja.position.x = antes[id]
	for n in 2:
		await physics_frame
	# Lo caminable es lo que se alcanza desde donde Nico deja el auto: lo demás (el interior de un muro,
	# un techo) no cuenta aunque tenga vecinas.
	var semilla := Vector2i.ZERO
	var d2 := INF
	for c in vecinas:
		var m := Vector2(c.x * CELDA - 10.6, c.y * CELDA - 6.4).length_squared()
		if m < d2:
			d2 = m
			semilla = c
	var alcanzable := {semilla: true}
	var cola: Array[Vector2i] = [semilla]
	var i := 0
	while i < cola.size():
		for n in vecinas[cola[i]]:
			if not alcanzable.has(n):
				alcanzable[n] = true
				cola.append(n)
		i += 1
	for c in vecinas.keys():
		if not alcanzable.has(c):
			vecinas.erase(c)
	nota("grilla %s: %d celdas caminables" % ["sin " + clave if clave != "" else "abierta", vecinas.size()])
	_grillas[clave] = {"alto": celdas, "vecinas": vecinas}
	return _grillas[clave]


func _celda(p: Vector3) -> Vector2i:
	return Vector2i(roundi(p.x / CELDA), roundi(p.z / CELDA))


## La celda con vecinas más cercana a un punto.
func _cerca(g: Dictionary, p: Vector3) -> Vector2i:
	var mejor := Vector2i.ZERO
	var d2 := INF
	var c0 := _celda(p)
	for dx in range(-4, 5):
		for dz in range(-4, 5):
			var c := c0 + Vector2i(dx, dz)
			if g.vecinas.has(c):
				var m := Vector2(c.x * CELDA - p.x, c.y * CELDA - p.z).length_squared()
				if m < d2:
					d2 = m
					mejor = c
	return mejor


## Camino por la grilla (a lo ancho) entre dos celdas. Vacío si no hay.
func _camino(g: Dictionary, a: Vector2i, b: Vector2i) -> Array:
	var previo := {a: a}
	var cola: Array[Vector2i] = [a]
	var i := 0
	while i < cola.size():
		var c: Vector2i = cola[i]
		i += 1
		if c == b:
			break
		for n in g.vecinas.get(c, []):
			if not previo.has(n):
				previo[n] = c
				cola.append(n)
	if not previo.has(b):
		return []
	var lista := []
	var c := b
	while c != a:
		lista.append(Vector3(c.x * CELDA, g.alto[c], c.y * CELDA))
		c = previo[c]
	lista.reverse()
	return lista


func _mirar_hacia(punto: Vector3, con_altura := false):
	var ojos: Vector3 = j.nico.cam.global_position
	var rumbo := punto - ojos
	if Vector2(rumbo.x, rumbo.z).length() < .05:
		return
	j.nico.rotation.y = atan2(-rumbo.x, -rumbo.z)
	j.nico.cam.rotation.x = atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()) if con_altura else 0.0


## Gira de a poco hasta mirar un punto (la vista no pega saltos en las capturas).
func mirar(punto: Vector3, segundos := .35):
	var n := maxi(1, ceili(segundos / _dt))
	var yaw0: float = j.nico.rotation.y
	var pitch0: float = j.nico.cam.rotation.x
	var rumbo: Vector3 = punto - j.nico.cam.global_position
	var yaw1 := atan2(-rumbo.x, -rumbo.z)
	var pitch1 := atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length())
	for i in n:
		var t := float(i + 1) / n
		j.nico.rotation.y = lerp_angle(yaw0, yaw1, t)
		j.nico.cam.rotation.x = lerpf(pitch0, pitch1, t)
		await cuadro()


## Si hay una puerta cerrada adelante, la abre con la tecla de usar.
func _abrir_paso(destino: Vector3):
	for id in j.edificio.puertas:
		var p: Dictionary = j.edificio.puertas[id]
		if p.abierta or p.moviendo or p.trabada:
			continue
		# Acercarse a la cerradura no implica querer cruzar la puerta. Basta abrir
		# cuando el próximo paso alcanza el umbral o sigue hacia el otro lado.
		var lado: float = p.base.to_local(j.nico.position).z
		var meta: float = p.base.to_local(destino).z
		if lado * meta > 0 and absf(meta) > .4:
			continue
		var donde: Vector3 = p.area.global_position
		var a_puerta := Vector2(donde.x - j.nico.position.x, donde.z - j.nico.position.z)
		var a_destino := Vector2(destino.x - j.nico.position.x, destino.z - j.nico.position.z)
		if a_puerta.length() > 1.7 or a_puerta.dot(a_destino) <= 0.0:
			continue
		apretar(KEY_W, false)
		await mirar(donde, .25)
		await cuadro()
		await cuadro()
		if j.blanco != p.area:
			a_mano += 1
			j.blanco = p.area
		await tecla(KEY_E)
		await esperar(.6)


## Camina por los puntos con la tecla de avanzar. Si se traba dos segundos y medio, lo cuenta y sigue
## desde el punto.
func andar(puntos: Array, cerca := .3):
	for i in puntos.size():
		var meta: Vector3 = puntos[i]
		var quieto := 0.0
		var ultima: Vector3 = j.nico.position
		var puerta := 0.0
		while Vector2(meta.x - j.nico.position.x, meta.z - j.nico.position.z).length() > cerca:
			if j.ui.modo != "" or j.lectura != "":
				apretar(KEY_W, false)
				return
			puerta -= _dt
			if puerta <= 0.0:
				puerta = .3
				await _abrir_paso(meta)
			_mirar_hacia(Vector3(meta.x, j.nico.cam.global_position.y, meta.z))
			apretar(KEY_W, true)
			await cuadro()
			quieto += _dt
			if j.nico.position.distance_to(ultima) > .25:
				ultima = j.nico.position
				quieto = 0.0
			if quieto > 2.5:
				atascos += 1
				nota("atasco yendo a %s: sigue desde ahí" % meta)
				j.nico.position = Vector3(meta.x, j.nico.position.y, meta.z)
				j.nico.velocity = Vector3.ZERO
				break
	apretar(KEY_W, false)
	await cuadro()


## Va hasta un punto de la estación por la grilla.
func ir(punto: Vector3, cerradas: Array = []):
	var g: Dictionary = await _grilla(cerradas)
	var a := _cerca(g, j.nico.position)
	var b := _cerca(g, punto)
	var camino := _camino(g, a, b)
	if camino.is_empty() and a != b:
		atascos += 1
		nota("sin camino a %s: va derecho" % punto)
		camino = [punto]
	await andar(camino)
	# El último tramo, justo hasta el punto.
	if not camino.is_empty():
		await andar([camino[-1]], .1)


func zona(id: String) -> CollisionObject3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == id and a.is_inside_tree() and a.collision_layer != 0:
			return a
	return null


func _centro(z: CollisionObject3D) -> Vector3:
	if z.get_child_count() > 0 and z.get_child(0) is CollisionShape3D:
		return z.get_child(0).global_position
	return z.global_position


## Dónde pararse para usar una zona: la celda más cercana a Nico desde la que la mirada le llega. Con
## `lejos`, la que queda más de frente dentro de ese alcance (la tele se mira de frente, no desde abajo).
func _parada(g: Dictionary, z: CollisionObject3D, lejos := 0.0) -> Vector3:
	var espacio: PhysicsDirectSpaceState3D = j.nico.get_world_3d().direct_space_state
	var centro := _centro(z)
	var alcance := maxf(ALCANCE, lejos)
	var radio := ceili(alcance / CELDA)
	var medio := _celda(centro)
	var mejor := Vector3.INF
	var d2 := INF
	for dx in range(-radio, radio + 1):
		for dz in range(-radio, radio + 1):
			var c := medio + Vector2i(dx, dz)
			if not g.vecinas.has(c):
				continue
			var pie := Vector3(c.x * CELDA, g.alto[c], c.y * CELDA)
			if Vector2(pie.x - centro.x, pie.z - centro.z).length() > alcance:
				continue
			var ojos: Vector3 = pie + Vector3.UP * j.nico.altura
			var rayo := PhysicsRayQueryParameters3D.create(ojos, ojos + (centro - ojos) * 1.05, 1 | 2 | 4)
			rayo.collide_with_areas = true
			var golpe := espacio.intersect_ray(rayo)
			if golpe.is_empty() or golpe.collider != z:
				continue
			var m := pie.distance_squared_to(j.nico.position)
			if lejos > 0.0:
				var frente: Vector3 = z.global_basis.z
				m = -(Vector2(pie.x - centro.x, pie.z - centro.z).dot(Vector2(frente.x, frente.z)))
			if m < d2:
				d2 = m
				mejor = pie
	return mejor


## Camina hasta una zona, la mira y aprieta la tecla de usar (sosteniéndola si hace falta).
func usar(id: String, sostener := 0.0, cerradas: Array = [], en_estacion := true) -> bool:
	var z := zona(id)
	if z == null:
		falla("no está la zona " + id)
		return false
	return await usar_cosa(z, sostener, cerradas, en_estacion)


func usar_cosa(z: CollisionObject3D, sostener := 0.0, cerradas: Array = [], en_estacion := true) -> bool:
	if en_estacion:
		var g: Dictionary = await _grilla(cerradas)
		var parada := _parada(g, z)
		if parada == Vector3.INF:
			a_mano += 1
			nota("no hay desde dónde mirar %s: se arrima igual" % z.get_meta("id", ""))
			parada = _centro(z)
		await ir(parada, cerradas)
	await esperar(DUDA * .5)
	await mirar(_centro(z))
	for n in 3:
		await cuadro()
	if j.blanco != z:
		# Como quien busca el punto justo: prueba alrededor del centro.
		for corrimiento in [
			Vector3(0, .08, 0),
			Vector3(0, -.08, 0),
			Vector3(.08, 0, 0),
			Vector3(-.08, 0, 0),
			Vector3(0, 0, .08),
			Vector3(0, 0, -.08),
			Vector3(0, .15, 0),
			Vector3(0, -.15, 0)
		]:
			_mirar_hacia(_centro(z) + corrimiento, true)
			for n in 3:
				await cuadro()
			if j.blanco == z:
				break
	if j.blanco != z:
		a_mano += 1
		nota("no logra mirar %s (mira %s): la usa igual" % [z.get_meta("id", ""), j.blanco])
		j.blanco = z
		j.usar(z)
		await esperar(.3)
		return true
	await esperar(DUDA * .5)
	await tecla(KEY_E, maxf(.08, sostener))
	await esperar(.3)
	return true


## Lee la línea que está en pantalla y contesta: la opción `i` con su número, o la única con la de usar.
func contestar(i := 0):
	if not await hasta(func(): return j.ui.modo == "dialogo", 8.0):
		falla("no hay diálogo")
		return
	var letras: int = j.ui.texto.text.length() if j.ui.texto else 40
	await hasta(func(): return not j.ui.escribiendo, 20.0)
	await esperar(.8 + letras * LECTURA)
	if j.ui.opciones.size() > 1:
		await tecla(KEY_1 + i)
	else:
		await tecla(KEY_E)
	await esperar(.3)


## Todas las líneas seguidas de una charla, contestando siempre lo primero.
func charla(nombre: String, capturas := {}):
	var n := 0
	while j.ui.modo == "dialogo" and n < 8:
		if capturas.has(h.pendiente):
			await hasta(func(): return not j.ui.escribiendo, 20.0)
			await foto(capturas[h.pendiente])
		await contestar(0)
		n += 1
	nota("%s: %d líneas" % [nombre, n])


func llego(tramo: String) -> bool:
	return d.fase == tramo or Tramos.orden(d.fase) > Tramos.orden(tramo) or d.dia != 2


func corta(tramo: String) -> bool:
	return hasta_tramo != "" and Tramos.orden(tramo) > Tramos.orden(hasta_tramo)


# --- El día ------------------------------------------------------------------------------


func ejecutar():
	create_timer(1500.0, true, false, true).timeout.connect(_vencio)
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	j = current_scene
	process_frame.connect(_despausar)
	while j.carga:
		await process_frame
	await create_timer(1.0).timeout
	d = j.desvio
	h = j.historia
	h.ritmo = ""
	var fila := 0
	for i in DiasDev.ESCENAS.size():
		if DiasDev.ESCENAS[i][0] == desde:
			fila = i
			break
	DiasDev.iniciar(j, fila, "mixto")
	j.poner_pausa(false)
	_dt = 1.0 / Engine.physics_ticks_per_second
	Engine.time_scale = escala
	Engine.max_physics_steps_per_frame = maxi(8, ceili(escala) * 2)
	await esperar(1.0)
	print(
		"RECORRIDO JUEVES | calidad=",
		j.ajustes.valores.get("calidad", "-"),
		" escala=",
		escala,
		" desde=",
		desde,
		" salida=",
		salida
	)
	var inicio: float = h.jugado
	for tramo in [["jue_turno", turno], ["jue_corte", corte], ["jue_noticia", noticia], ["jue_mochila", mochila]]:
		if Tramos.orden(tramo[0]) < Tramos.orden(desde) or corta(tramo[0]):
			continue
		if d.dia != 2 or d.fase != tramo[0]:
			falla("al empezar %s el día está en %s" % [tramo[0], d.fase])
			break
		var t0: float = h.jugado
		await tramo[1].call()
		nota("=== %s: %.0f s" % [tramo[0], h.jugado - t0])
	Engine.time_scale = 1.0
	var total: float = h.jugado - inicio
	print(
		"RECORRIDO JUEVES | segundos=%.0f (%.1f min)" % [total, total / 60.0],
		" capturas=",
		fotos,
		" atascos=",
		atascos,
		" a_mano=",
		a_mano,
		" errores=",
		fallos
	)
	await j.apagar_audio_de_prueba()
	for sufijo in ["", ".partida", ".partida.dias", ".ritmo"]:
		if FileAccess.file_exists(_ajustes + sufijo):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(_ajustes + sufijo))
	quit(1 if fallos else 0)


func _vencio():
	printerr("FALLÓ el recorrido no terminó a tiempo")
	quit(1)


## 18:00. Entra al shop, lee el mensaje, contesta; doña Irma y Sergio; Sergio se va.
func turno():
	await foto("llegada")
	await ir(Vector3(-.16, 0, 3.72))
	await mirar(Vector3(.3, 1.5, 1.45))
	await foto("sergio_en_la_caja")
	if not await hasta(func(): return d.bandeja.estado("mama_jueves_dos") == "nuevo", 40.0):
		falla("no llegaron los mensajes de la madre")
	await esperar(2.0)
	# El Nokio: Mensajes, el de las 18:05, Responder, «Cortamos, si.».
	await tecla(KEY_C)
	await esperar(DUDA)
	await tecla(KEY_E)
	var filas: Array = j.celular.lineas
	var donde := 0
	for i in filas.size():
		if str(filas[i][1]) == "mama_jueves":
			donde = i
	for n in donde:
		await tecla(KEY_DOWN)
	await esperar(DUDA)
	await tecla(KEY_E)
	await esperar(.4)
	await foto("sms_de_la_madre")
	await esperar(3.5)
	await tecla(KEY_E)
	await esperar(DUDA)
	await foto("sms_respuestas")
	await tecla(KEY_E)
	await esperar(1.0)
	await tecla(KEY_C)
	if d.datos.get("jue_madre", "") != "cortamos":
		falla("la respuesta a la madre no quedó: %s" % d.datos.get("jue_madre", ""))
	# Los otros dos, leídos.
	await tecla(KEY_C)
	await tecla(KEY_E)
	await tecla(KEY_E)
	await esperar(3.0)
	await tecla(KEY_LEFT)
	await tecla(KEY_DOWN)
	await tecla(KEY_E)
	await esperar(3.0)
	await tecla(KEY_C)
	# Doña Irma.
	if not await hasta(func(): return d.paso == "irma", 80.0):
		falla("doña Irma no vino")
	await esperar(6.0)
	await mirar(Vector3(0, 1.4, -4.0))
	await foto("irma_entra")
	if not await hasta(func(): return j.ui.modo == "dialogo", 60.0):
		falla("doña Irma no habló")
	await charla(
		"doña Irma y Sergio", {"d/jue_irma_pregunto": "irma_pregunto", "d/jue_sergio_quien": "sergio_quien_te_busca"}
	)
	if not d.datos.get("jue_irma", false):
		falla("no quedó lo de doña Irma")
	await esperar(2.0)
	await foto("irma_se_va")
	if not await hasta(func(): return j.ui.modo == "dialogo" or d.fase != "jue_turno", 70.0):
		falla("Sergio no se despidió")
	await charla("Sergio se va", {"d/jue_sergio_se_va": "sergio_se_va"})
	if not await hasta(func(): return d.fase == "jue_corte", 40.0):
		falla("no empezó el corte")


## 20:50. El corte, el borrador, la llamada, las pilas, la casilla y el generador.
func corte():
	await esperar(3.0)
	await mirar(Vector3(0, 1.6, -4.0))
	await foto("antes_del_corte")
	if not await hasta(func(): return j.corriente.estado == "corte", 20.0):
		falla("no se cortó la luz")
	await esperar(2.5)
	await foto("corte")
	# Lo único con luz es el Nokio: al sacarlo está en Borradores.
	await tecla(KEY_C)
	await esperar(.6)
	if j.celular.modo != "borradores" or not j.celular.animando():
		falla("el Nokio no salió en Borradores: " + j.celular.modo)
	await foto("borrador")
	await esperar(2.4)
	await foto("borrador_cursor")
	await hasta(func(): return not j.celular.animando(), 8.0)
	await esperar(1.5)
	await tecla(KEY_C)
	await esperar(.5)
	await foto("eso_lo_escribi_yo")
	# Sergio llama al Nokio.
	if not await hasta(func(): return d.llamadas.sonando == "jue_sergio_corte", 40.0):
		falla("Sergio no llamó")
	await esperar(2.5)
	await foto("llama_sergio")
	await tecla(KEY_C)
	await charla("Sergio por el Nokio", {"d/jue_sergio_llama": "sergio_por_el_nokio"})
	if d.paso != "pilas":
		falla("después de la llamada no tocan las pilas: " + d.paso)
	# La linterna grande: está en el mostrador y no prende.
	await usar_cosa(j.linterna.cuerpo)
	if j.objetos.mano != j.linterna.cuerpo:
		a_mano += 1
		j.objetos.agarrar(j.linterna.cuerpo)
	await tecla(KEY_R)
	await esperar(1.5)
	await foto("linterna_sin_pilas")
	# Pilas.
	await usar("pilas")
	if j.linterna.pilas() < 1.0:
		falla("la linterna no quedó con pilas")
	await tecla(KEY_R)
	await esperar(.6)
	await foto("linterna_con_pilas")
	# A la casilla, por el depósito y la puerta de servicio.
	await usar("generador_puerta")
	await esperar(1.0)
	await foto("candado_abierto")
	if not await hasta(func(): return d.paso == "arrancar", 5.0):
		falla("no pasó a arrancar: " + d.paso)
	await usar("generador_canilla")
	await usar("generador_cebador")
	for n in 3:
		await usar("generador_piola")
		await esperar(Generador.ENTRE_TIRONES)
		if n == 0:
			await foto("tirando_de_la_piola")
	if j.corriente.estado != "generador" or d.datos.get("jue_generador", "") != "tercer":
		falla("el generador no arrancó al tercer tirón: %s" % d.datos.get("jue_generador", ""))
	await esperar(1.5)
	await foto("generador_andando")
	await mirar(Vector3(2, 1.6, 22))
	await foto("la_niebla_desde_la_casilla")
	if not await hasta(func(): return d.fase == "jue_noticia", 20.0):
		falla("no entró la noticia")


## 21:50. Vuelve al salón: la tele se prendió sola. Sube el volumen.
func noticia():
	# Derecho a la tele: los prompts duran cuarenta segundos desde que entra la placa.
	var g: Dictionary = await _grilla([])
	var parada := _parada(g, zona("tele"), 2.1)
	if parada == Vector3.INF:
		a_mano += 1
		nota("no hay desde dónde mirar la tele")
		parada = Vector3(-3.4, 0, -2.2)
	await ir(parada)
	await mirar(_centro(zona("tele")))
	if not await hasta(func(): return j.tele.en_ventana(), 20.0):
		falla("la placa no entró con Nico en el salón")
	await esperar(1.5)
	await foto("tele_placa")
	await hasta(func(): return j.tele.placa_puesta() == "paredon", 12.0)
	await esperar(1.0)
	await foto("tele_foto_del_paredon")
	await usar("tele", 0.0, [], false)
	if d.decision("noticia") != "escucho":
		falla("no quedó «escucho»: " + d.decision("noticia"))
	await charla(
		"el noticiero",
		{"d/jue_tele_locutor": "tele_locutor", "d/jue_tele_madre": "tele_madre", "d/jue_tele_cierre": "tele_cierre"}
	)
	await esperar(1.5)
	await foto("esa_foto_se_la_saque_yo")
	if not await hasta(func(): return d.bandeja.estado("mama_jueves_foto") == "nuevo", 30.0):
		falla("no llegó el mensaje de la foto")
	await esperar(2.0)
	await tecla(KEY_C)
	await tecla(KEY_E)
	await tecla(KEY_E)
	await esperar(.5)
	await foto("sms_de_la_foto")
	await esperar(3.0)
	await tecla(KEY_E)
	await esperar(DUDA)
	await tecla(KEY_E)
	await esperar(1.0)
	await tecla(KEY_C)
	if d.datos.get("jue_madre_foto", "") != "si":
		falla("no quedó la respuesta de la foto")
	await ir(Vector3(-.16, 0, 3.72))
	if not await hasta(func(): return d.fase == "jue_mochila", 70.0):
		falla("no llegó la hora de la alarma")


## 22:50. La alarma, el armario, la mochila, el paredón y el cierre.
func mochila():
	if not await hasta(func(): return j.cosas_nico.alarma_sonando(), 20.0):
		falla("no sonó la alarma")
	await esperar(3.0)
	await foto("suena_una_alarma")
	await usar("armario_nico")
	await esperar(.6)
	await foto("armario_abierto")
	await usar("mochila")
	await esperar(.8)
	if not j.cosas_nico.mochila_abierta():
		falla("la mochila no se abrió")
	await mirar(_centro(zona("mochila")), .3)
	await esperar(.6)
	await foto("el_telefono_de_ella")
	await esperar(6.0)
	await usar("mochila")
	await esperar(.5)
	if d.paso != "paredon" or j.cosas_nico.celular_cami() != "encima":
		falla("no se llevó el teléfono: %s / %s" % [d.paso, j.cosas_nico.celular_cami()])
	await foto("aca_no_puede_quedar")
	await esperar(5.0)
	# Con la linterna grande, a la tranquerita.
	if j.objetos.mano != j.linterna.cuerpo:
		await usar_cosa(j.linterna.cuerpo)
		if j.objetos.mano != j.linterna.cuerpo:
			a_mano += 1
			j.objetos.agarrar(j.linterna.cuerpo)
	if not j.linterna.prendida():
		await tecla(KEY_R)
	await usar("fondo_tranquera", Fondo.TRANCA + .4)
	if not j.fondo.tranquera_abierta():
		a_mano += 1
		nota("la tranquerita no cedió: se abre a mano")
		j.fondo.tranquera(true)
	await esperar(.8)
	await foto("tranquerita")
	# El sendero, derecho en la bifurcación.
	var bajada: Array = Fondo.SENDERO.slice(1)
	await andar([Vector3(6.0, 0, 9.2), Vector3(6.0, 0, 11.2), bajada[0]], .5)
	await mirar(Vector3(0, .1, 20))
	await esperar(1.0)
	await foto("pisadas_en_el_sendero")
	if not d.datos.get("jue_pisadas", false):
		falla("no vio las pisadas")
	await andar(bajada.slice(1, 3), .6)
	await foto("sendero_en_la_niebla")
	await andar(bajada.slice(3, 5), .6)
	await andar([Vector3(-47.6, 0, 52.6)], .5)
	await esperar(.5)
	if not d.datos.get("jue_bajo", false):
		falla("no llegó al borde")
	await mirar(Vector3(-47.4, .3, 49.0))
	await esperar(1.5)
	await foto("paredon_los_dos_prompts")
	await esperar(4.0)
	match celular_cami:
		"tiro":
			await tecla(KEY_E)
		"vuelta":
			await andar([Vector3(-36, 0, 48)], .6)
		_:
			await tecla(KEY_C)
	await esperar(.6)
	var espera := "tiro" if celular_cami == "tiro" else "guardo"
	if d.decision("celular_cami") != espera or d.paso != "cerrar":
		falla("la decisión quedó en %s / %s" % [d.decision("celular_cami"), d.paso])
	await foto("decidio_" + celular_cami)
	await esperar(3.0)
	# La vuelta.
	var subida: Array = Fondo.SENDERO.duplicate()
	subida.reverse()
	subida.append(Vector3(6.0, 0, 11.2))
	subida.append(Vector3(6.0, 0, 9.2))
	await andar(subida.slice(1), .6)
	await foto("de_vuelta")
	await cierre()


func cierre():
	# La lista: está pegada junto a la caja.
	await usar("lista_cierre")
	await esperar(.6)
	await foto("lista_de_cierre")
	await esperar(3.0)
	await tecla(KEY_E)
	await esperar(.4)
	if j.lectura != "":
		j.cerrar()
	await usar("caja")
	await usar("ut_luz_shop")
	await esperar(.5)
	await foto("tubos_apagados")
	await usar("gancho")
	# La cerradura está en la cara exterior. De costado el rayo da en la hoja.
	await ir(Vector3(11.5, 0, -.12))
	await usar("bano_llave", 0.0, [], false)
	await usar("gancho")
	# El generador, antes de poner el candado de la puerta de servicio.
	await usar("generador_apagar")
	await esperar(1.5)
	if j.corriente.estado != "corte" or not j.acecho.rastro("pilar"):
		falla("al apagar el generador la red tenía que seguir caída")
	await foto("la_luz_no_volvio")
	# De vuelta adentro: cierra la puerta de servicio desde el depósito y le pone el candado.
	# Dar un paso hacia adentro antes de cerrar para no quedar en el barrido de la hoja.
	await ir(Vector3(7.6, 0, 2.45))
	var servicio: Dictionary = j.edificio.puertas.servicio
	if servicio.abierta:
		await usar_cosa(servicio.area, 0.0, [], false)
		await esperar(.8)
	if servicio.abierta:
		a_mano += 1
		nota("la puerta de servicio no cerró: se cierra a mano")
		j.edificio.abrir_de_una("servicio", false)
		await esperar(.2)
	await usar("servicio_pasador", 0.0, [], false)
	await esperar(.5)
	var faltan: Array = j.tareas.faltan_cierre()
	if not faltan.is_empty():
		a_mano += faltan.size()
		nota("de la lista quedó sin hacer %s: se tilda a mano" % str(faltan))
		for id in faltan:
			j.tareas.tachar(id)
	# Con la lista hecha y la estación a oscuras, el auto no alcanza.
	await usar("auto_nico", 0.0, ["servicio"])
	await esperar(1.5)
	if d.dia != 2 or j.ui.modo != "":
		falla("se fue con la llave del pilar baja")
	await foto("asi_no_se_va")
	await usar("pilar_llave", 0.0, ["servicio"])
	await esperar(1.5)
	if j.corriente.estado != "red":
		falla("subir la llave no devolvió la red")
	await foto("la_llave_del_pilar")
	await mirar(Vector3(0, 2.5, -6))
	await foto("vuelve_la_red")
	await usar("auto_nico", 0.0, ["servicio"])
	if not await hasta(func(): return j.ui.modo == "corte", 5.0):
		falla("el día no cerró")
	await hasta(func(): return j.ui.relato_listo, 40.0)
	await foto("lo_que_piensa_nico")


## Otra ventana que toma el foco pausa el juego (turno.gd): el recorrido lo despausa en cada cuadro en vez de
## quedarse colgado esperando un reloj que no corre.
func _despausar():
	if j and j.pausa:
		j.poner_pausa(false)
