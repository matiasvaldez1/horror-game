extends SceneTree
## Recorrido de jugador: la partida entera desde la portada, con las entradas que tendría un jugador
## (WASD físicas, mouse hacia turno._input, E, clic, números) y sin saltos de escena ni atajos de tareas.
## La inquietud queda prendida. Registra la ayuda de pantalla, los avisos, los diálogos y la duración de
## cada etapa en /tmp/rec09/<perfil>.log y, con ventana, guarda capturas en capturas/1.0/recorrido/.
##   --perfil eficiente | explorador | lento     --escala 2 (Engine.time_scale)     --carpeta /tmp/rec09
## El eficiente hace la lista en orden y espera en la caja. El explorador recorre la estación entre tarea y
## tarea y se queda mirando. El lento hace lo del eficiente pero se queda quieto un 40 % del tiempo que pasa
## haciendo cosas (antes de cada acción): el director de ritmo tiene que comprimirle los tramos.
## Al final anota el pulso del director en el turno y en las tareas, y los microeventos presentes,
## perceptibles y vistos. Sale con 1 si hubo problemas o si no se cumple el criterio del perfil
## (eficiente de 25 a 30 min; lento hasta 40 min y con el turno comprimido).
##   --camino x1,z1,x2,z2  imprime el camino entre dos puntos y el plano de la zona del depósito y el baño.
const Copy = preload("res://copy.gd")
const CARPETA := "res://../capturas/1.0/recorrido/"
const CELDA := .25
var j
var h
var q
var perfil := "eficiente"
var carpeta := "/tmp/rec09"
## El lento: fracción del tiempo activo que se queda quieto y lo hecho desde la última pausa.
const QUIETO_LENTO := .4
var _hecho := 0.0
## El pulso del director en el último cuadro de cada tramo.
var pulsos := {}
var imagen := false
var registro: FileAccess
var t := 0.0
var t_etapa := 0.0
var etapa := ""
var tramos: Array = []
var fotos := 0
var a := {}
var ultimo := {"prompt": "", "aviso": "", "dialogo": "", "inquietud": 0, "lectura": ""}
var problemas: Array[String] = []
var azar := RandomNumberGenerator.new()
var espacio: PhysicsDirectSpaceState3D
var _forma: PhysicsShapeQueryParameters3D
var _excluir: Array[RID] = []
var _apretadas := {}
## Una puerta que la historia no deja abrir: el camino se abandona.
var _negada := false


func _initialize():
	var args := OS.get_cmdline_user_args()
	var i := args.find("--perfil")
	if i >= 0:
		perfil = args[i + 1]
	i = args.find("--escala")
	Engine.time_scale = float(args[i + 1]) if i >= 0 else 2.0
	i = args.find("--carpeta")
	if i >= 0:
		carpeta = args[i + 1]
	azar.seed = {"eficiente": 412, "explorador": 1406, "lento": 977}.get(perfil, 412)
	imagen = DisplayServer.get_name() != "headless"
	DirAccess.make_dir_recursive_absolute(carpeta)
	registro = FileAccess.open(carpeta.path_join(perfil + ".log"), FileAccess.WRITE)
	# Ajustes propios: no toca los del jugador.
	root.set_meta(&"tn_archivo_ajustes", "user://recorrido_ajustes.cfg")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://recorrido_ajustes.cfg"))
	call_deferred("ejecutar")


func anotar(texto: String):
	var linea := "[%6.1f s | %s] %s" % [t, "%02d:%02d" % [int(t) / 60, int(t) % 60], texto]
	print(linea)
	registro.store_line(linea)
	registro.flush()


func problema(texto: String):
	problemas.append("%.0f s (%s): %s" % [t, etapa, texto])
	anotar("!! " + texto)


# --- El reloj y lo que se ve -----------------------------------------------------------------


## Un cuadro de física: suma el tiempo de juego y anota lo que cambió en pantalla.
func cuadro():
	await physics_frame
	var dt: float = j.get_physics_process_delta_time()
	t += dt
	# Con ventana, si otra aplicación toma el foco el juego se pausa solo: el jugador vuelve.
	if j.pausa:
		j.poner_pausa(false)
	if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for k in _apretadas:
		if not Input.is_physical_key_pressed(k):
			_fisica(k, true)
	observar()


func esperar(seg: float):
	var fin := t + seg
	while t < fin:
		await cuadro()
		await atender_ui()


func observar():
	if h.etapa in ["turno", "tareas"]:
		pulsos[h.etapa] = h.pulso()
	if h.etapa != etapa:
		if etapa != "":
			tramos.append([etapa, t_etapa, t - t_etapa, j.hud.reloj.text])
		anotar("== ETAPA %s  (hora %s)" % [h.etapa, j.hud.reloj.text])
		etapa = h.etapa
		t_etapa = t
	var p: String = j.hud.prompt.text
	if p != ultimo.prompt and j.hud.prompt.visible:
		ultimo.prompt = p
		if p != "":
			anotar("   ayuda: " + p.replace("\n", " / "))
	var av: String = j.hud.texto.text
	if av != ultimo.aviso:
		ultimo.aviso = av
		if av != "" and j.hud.texto.visible:
			anotar("   aviso: " + av.replace("\n", " / "))
	if q.hechos.size() != ultimo.inquietud:
		ultimo.inquietud = q.hechos.size()
		anotar("   ~ inquietud: " + str(q.hechos.keys()) + "  vistos: " + str(q.vistos.keys()))
	if j.lectura != ultimo.lectura:
		ultimo.lectura = j.lectura
		if j.lectura != "":
			anotar("   papel [%s]: %s / %s" % [j.lectura, j.hud.titulo.text, j.hud.parrafo.text.replace("\n", " / ")])


func foto(nombre: String):
	fotos += 1
	if not imagen:
		return
	await process_frame
	await RenderingServer.frame_post_draw
	var ruta := ProjectSettings.globalize_path(CARPETA)
	DirAccess.make_dir_recursive_absolute(ruta)
	var archivo := "%s_%02d_%s.png" % [perfil.substr(0, 3), fotos, nombre]
	root.get_texture().get_image().save_png(ruta.path_join(archivo))
	anotar("   [captura " + archivo + "]")


# --- Entradas de jugador -----------------------------------------------------------------------


func tecla(k, apretada := true):
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = apretada
	j._input(e)


func pulsar(k):
	tecla(k, true)
	await cuadro()
	tecla(k, false)


func boton(b: MouseButton, apretado: bool):
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = apretado
	j._input(e)


func _fisica(k, apretada: bool):
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = apretada
	Input.parse_input_event(e)


func mantener(k, valor: bool):
	if valor:
		_apretadas[k] = true
	else:
		_apretadas.erase(k)
	_fisica(k, valor)


func mover_mouse(d: Vector2):
	var e := InputEventMouseMotion.new()
	e.relative = d
	e.screen_relative = d
	j._input(e)


## Gira la mirada hacia `p` con el mouse, a velocidad de mano (unos 300°/s).
func mirar(p: Vector3, rapido := false):
	var n = j.nico
	for i in 120:
		var rumbo: Vector3 = p - n.cam.global_position
		var yaw := atan2(-rumbo.x, -rumbo.z)
		var pitch := atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length())
		var dy := wrapf(yaw - n.rotation.y, -PI, PI)
		var dp: float = pitch - n.cam.rotation.x
		if absf(dy) < .01 and absf(dp) < .01:
			return
		var tope: float = (9.0 if rapido else 5.2) * j.get_physics_process_delta_time()
		var paso := Vector2(clampf(dy, -tope, tope), clampf(dp, -tope, tope))
		mover_mouse(Vector2(-paso.x, -paso.y) / n.sensibilidad)
		await cuadro()


# --- Diálogos, papeles y carteles --------------------------------------------------------------

## Respuesta por paso de diálogo (h.pendiente). Sin entrada, la primera.
var elecciones := {}
## Si es 0 o más, la respuesta para cualquier paso (el explorador detrás de la chapa).
var fija := -1


func atender_ui():
	var ui = j.ui
	if j.lectura != "" and ui.modo == "":
		# Un papel se lee: unas 15 letras por segundo.
		var largo: int = j.hud.parrafo.text.length() + j.hud.titulo.text.length()
		var fin := t + clampf(largo / 15.0, 1.5, 14.0)
		while t < fin and j.lectura != "":
			await cuadro()
		if j.lectura != "":
			await pulsar(KEY_E)
		return
	if ui.modo != "dialogo":
		return
	while ui.escribiendo:
		await cuadro()
	var linea: String = ui.texto.text
	var clave := "%s|%s" % [h.pendiente, linea.substr(0, 30)]
	if clave != ultimo.dialogo:
		ultimo.dialogo = clave
		anotar("   %s: «%s»  %s" % [ui.cabecera.text, linea.replace("\n", " / "), str(ui.opciones)])
		await foto_dialogo()
	var fin := t + clampf(linea.length() / 16.0, 1.2, 9.0)
	while t < fin and ui.modo == "dialogo":
		await cuadro()
	if ui.modo != "dialogo":
		return
	var paso: String = h.pendiente
	var elegida: int = elecciones.get(paso, 0) if fija < 0 else fija
	elegida = mini(elegida, ui.opciones.size() - 1)
	if ui.opciones.size() > 1:
		anotar("   > elige %d: %s" % [elegida + 1, ui.opciones[elegida]])
		await pulsar(KEY_1 + elegida)
	else:
		await pulsar(KEY_E)
	await cuadro()


var _fotos_dialogo := {}


func foto_dialogo():
	var paso: String = h.pendiente
	for clave in [
		"rel_caja", "pedido", "favor", "envases", "cli_pedido", "agua", "duda", "puerta", "protegida", "marcar"
	]:
		if paso == clave and not _fotos_dialogo.has(clave):
			_fotos_dialogo[clave] = true
			await foto("dialogo_" + clave)


## Espera una etapa atendiendo diálogos y papeles. Falso si se pasó el tope.
func esperar_etapa(e: Variant, tope := 240.0) -> bool:
	var lista: Array = e if e is Array else [e]
	var fin := t + tope
	while not h.etapa in lista:
		if t > fin:
			problema("no llegó a %s en %.0f s" % [str(lista), tope])
			return false
		await cuadro()
		await atender_ui()
	return true


# --- Caminar -----------------------------------------------------------------------------------


func preparar_espacio():
	espacio = j.nico.get_world_3d().direct_space_state
	var forma := CapsuleShape3D.new()
	forma.radius = .27
	forma.height = 1.68
	_forma = PhysicsShapeQueryParameters3D.new()
	_forma.shape = forma
	_forma.collision_mask = 1
	# Las hojas de las puertas no cuentan para el plano: se abren al llegar.
	_excluir = [j.nico.get_rid()]
	for id in j.edificio.puertas:
		for n in j.edificio.puertas[id].hoja.find_children("*", "CollisionObject3D", true, false):
			_excluir.append(n.get_rid())
	_forma.exclude = _excluir


## Altura del piso en (x, z), o NAN si no hay piso o el lugar está ocupado.
func piso(x: float, z: float) -> float:
	var r := PhysicsRayQueryParameters3D.create(Vector3(x, 2.4, z), Vector3(x, -3, z), 1, _excluir)
	var golpe := espacio.intersect_ray(r)
	if golpe.is_empty() or golpe.position.y > .12 or golpe.normal.y < .7:
		return NAN
	_forma.transform = Transform3D(Basis.IDENTITY, Vector3(x, golpe.position.y + .89, z))
	if not espacio.intersect_shape(_forma, 1).is_empty():
		return NAN
	return golpe.position.y


## Camino en celdas de 25 cm entre dos puntos (A* con ocho vecinos). Vacío si no hay.
func camino(desde: Vector3, hasta: Vector3) -> Array[Vector3]:
	var margen := clampf(9.0 + desde.distance_to(hasta) * .5, 9.0, 30.0)
	var lo := Vector2(minf(desde.x, hasta.x), minf(desde.z, hasta.z)) - Vector2(margen, margen)
	var hi := Vector2(maxf(desde.x, hasta.x), maxf(desde.z, hasta.z)) + Vector2(margen, margen)
	var w := int((hi.x - lo.x) / CELDA) + 1
	var alto := int((hi.y - lo.y) / CELDA) + 1
	var alturas := PackedFloat32Array()
	alturas.resize(w * alto)
	alturas.fill(-999.0)
	var celda := func(p: Vector3) -> Vector2i:
		return Vector2i(
			clampi(roundi((p.x - lo.x) / CELDA), 0, w - 1), clampi(roundi((p.z - lo.y) / CELDA), 0, alto - 1)
		)
	var y_de := func(c: Vector2i) -> float:
		var k := c.y * w + c.x
		if alturas[k] == -999.0:
			var v := piso(lo.x + c.x * CELDA, lo.y + c.y * CELDA)
			alturas[k] = 999.0 if is_nan(v) else v
		return alturas[k]
	var ini: Vector2i = celda.call(desde)
	var fin: Vector2i = celda.call(hasta)
	# Desde y hacia un lugar ocupado (al lado de un mueble), la celda libre más cercana.
	for extremo in [0, 1]:
		var c: Vector2i = ini if extremo == 0 else fin
		if y_de.call(c) < 900.0:
			continue
		var mejor := c
		for r in range(1, 7):
			var hallado := false
			for dx in range(-r, r + 1):
				for dz in range(-r, r + 1):
					var o := c + Vector2i(dx, dz)
					if o.x < 0 or o.y < 0 or o.x >= w or o.y >= alto:
						continue
					if y_de.call(o) < 900.0:
						mejor = o
						hallado = true
						break
				if hallado:
					break
			if hallado:
				break
		if extremo == 0:
			ini = mejor
		else:
			fin = mejor
	var abierto := [[0.0, ini]]
	var costo := {ini: 0.0}
	var previo := {}
	var vecinos := [
		Vector2i(1, 0),
		Vector2i(-1, 0),
		Vector2i(0, 1),
		Vector2i(0, -1),
		Vector2i(1, 1),
		Vector2i(1, -1),
		Vector2i(-1, 1),
		Vector2i(-1, -1)
	]
	var hallado := false
	var vueltas := 0
	while not abierto.is_empty() and vueltas < 400000:
		vueltas += 1
		var actual: Vector2i = _sacar_min(abierto)[1]
		if actual == fin:
			hallado = true
			break
		var ya: float = y_de.call(actual)
		for d in vecinos:
			var n: Vector2i = actual + d
			if n.x < 0 or n.y < 0 or n.x >= w or n.y >= alto:
				continue
			var yn: float = y_de.call(n)
			if yn > 900.0 or absf(yn - ya) > .3:
				continue
			# En diagonal, sin cortar esquinas.
			if d.x != 0 and d.y != 0:
				if y_de.call(actual + Vector2i(d.x, 0)) > 900.0 or y_de.call(actual + Vector2i(0, d.y)) > 900.0:
					continue
			var nuevo: float = costo[actual] + (1.414 if d.x != 0 and d.y != 0 else 1.0)
			if nuevo < costo.get(n, INF):
				costo[n] = nuevo
				previo[n] = actual
				_poner_min(abierto, [nuevo + Vector2(n - fin).length(), n])
	var puntos: Array[Vector3] = []
	if not hallado:
		return puntos
	var c := fin
	while c != ini:
		puntos.push_front(Vector3(lo.x + c.x * CELDA, 0, lo.y + c.y * CELDA))
		c = previo[c]
	# Tira de cuerda: se saltea lo que se ve en línea recta.
	var suave: Array[Vector3] = []
	var base := desde
	var i := 0
	while i < puntos.size():
		var k := i
		while (
			k + 1 < puntos.size() and recto(base, puntos[k + 1], y_de, celda) and base.distance_to(puntos[k + 1]) < 7.0
		):
			k += 1
		suave.append(puntos[k])
		base = puntos[k]
		i = k + 1
	return suave


func recto(p1: Vector3, p2: Vector3, y_de: Callable, celda: Callable) -> bool:
	var pasos := int(p1.distance_to(p2) / (CELDA * .5)) + 1
	var y0: float = y_de.call(celda.call(p1))
	for s in pasos + 1:
		var p := p1.lerp(p2, s / float(pasos))
		var y: float = y_de.call(celda.call(p))
		if y > 900.0 or absf(y - y0) > .3:
			return false
		y0 = y
	return true


func _poner_min(heap: Array, item: Array):
	heap.append(item)
	var i := heap.size() - 1
	while i > 0:
		var p := (i - 1) / 2
		if heap[p][0] <= heap[i][0]:
			break
		var x = heap[p]
		heap[p] = heap[i]
		heap[i] = x
		i = p


func _sacar_min(heap: Array) -> Array:
	var top: Array = heap[0]
	var ultimo_item: Array = heap.pop_back()
	if heap.is_empty():
		return top
	heap[0] = ultimo_item
	var i := 0
	while true:
		var l := i * 2 + 1
		var r := l + 1
		var m := i
		if l < heap.size() and heap[l][0] < heap[m][0]:
			m = l
		if r < heap.size() and heap[r][0] < heap[m][0]:
			m = r
		if m == i:
			break
		var x = heap[m]
		heap[m] = heap[i]
		heap[i] = x
		i = m
	return top


## Una puerta cerrada a menos de 1.4 m sobre el camino que sigue.
func puerta_en_el_camino(siguiente: Vector3) -> String:
	var n: Vector3 = j.nico.position
	for id in j.edificio.puertas:
		var d: Dictionary = j.edificio.puertas[id]
		if d.abierta or d.moviendo:
			continue
		var c: Vector3 = d.area.global_position
		c.y = 0
		var l1: Vector3 = d.base.to_local(n)
		var l2: Vector3 = d.base.to_local(siguiente)
		# Cruza el plano de la puerta dentro del vano.
		if signf(l1.z) != signf(l2.z) and n.distance_to(c) < 1.6:
			var f := l1.z / (l1.z - l2.z)
			var x := lerpf(l1.x, l2.x, f)
			if x > -.4 and x < d.ancho + .4:
				return id
	return ""


func abrir_puerta(id: String) -> bool:
	var d: Dictionary = j.edificio.puertas[id]
	mantener(KEY_W, false)
	mantener(KEY_SHIFT, false)
	await mirar(d.area.global_position)
	for intento in 3:
		await esperar(.25)
		if j.blanco == d.area:
			anotar("   abre %s (ayuda: %s)" % [id, j.hud.prompt.text])
			await pulsar(KEY_E)
			await esperar(.7)
			if d.abierta:
				return true
			problema("la puerta %s no abrió: %s" % [id, j.hud.texto.text])
			_negada = true
			return false
		# Un paso atrás para que la mira la tome.
		mantener(KEY_S, true)
		await esperar(.2)
		mantener(KEY_S, false)
		await mirar(d.area.global_position)
	problema("no pude apuntar a la puerta " + id)
	return false


## Camina hasta `destino` con W y la mirada, abriendo puertas. Corre afuera si el trecho es largo.
func ir(destino: Vector3, correr := false) -> bool:
	destino.y = 0
	for intento in 4:
		var ruta := camino(j.nico.position, destino)
		if ruta.is_empty():
			# A veces el plano no cierra desde un rincón: se prueba pasando por un punto abierto.
			for via in [Vector3(9.8, 0, -.4), Vector3(7.0, 0, 2.4), Vector3(0, 0, 1.0), Vector3(0, 0, -6.5)]:
				var ida := camino(j.nico.position, via)
				var vuelta := camino(via, destino)
				if not ida.is_empty() and not vuelta.is_empty():
					ruta = ida + vuelta
					anotar("   (camino por %s)" % str(via))
					break
		if ruta.is_empty():
			problema("sin camino a %s desde %s" % [str(destino), str(j.nico.position.snapped(Vector3.ONE * .1))])
			return false
		var trabado := 0.0
		var antes: Vector3 = j.nico.position
		var i := 0
		var ok := true
		while i < ruta.size():
			if j.ui.modo != "" or j.lectura != "":
				mantener(KEY_W, false)
				await atender_ui()
				await cuadro()
				continue
			var n: Vector3 = j.nico.position
			var p := ruta[i]
			var plano := Vector2(p.x - n.x, p.z - n.z)
			if plano.length() < (.35 if i < ruta.size() - 1 else .2):
				i += 1
				continue
			var puerta := puerta_en_el_camino(p)
			if puerta != "":
				if not await abrir_puerta(puerta):
					mantener(KEY_W, false)
					return false
				continue
			var yaw := atan2(-plano.x, -plano.y)
			var dy := wrapf(yaw - j.nico.rotation.y, -PI, PI)
			var tope: float = 6.0 * j.get_physics_process_delta_time()
			var giro := clampf(dy, -tope, tope)
			# La mirada vuelve al horizonte mientras camina.
			var dp: float = -.08 - j.nico.cam.rotation.x
			mover_mouse(Vector2(-giro, -clampf(dp, -tope, tope)) / j.nico.sensibilidad)
			mantener(KEY_W, absf(dy) < .7)
			mantener(KEY_SHIFT, correr and not j.adentro and plano.length() > 3.0)
			await cuadro()
			if n.distance_to(antes) > .3:
				antes = n
				trabado = 0.0
			else:
				trabado += j.get_physics_process_delta_time()
				if trabado > 2.5:
					ok = false
					break
		mantener(KEY_W, false)
		mantener(KEY_SHIFT, false)
		if ok:
			return true
		anotar("   (trabado en %s, vuelvo a planear)" % str(j.nico.position.snapped(Vector3.ONE * .1)))
		mantener(KEY_S, true)
		await esperar(.3)
		mantener(KEY_S, false)
	problema("no llegué a %s" % str(destino))
	return false


# --- Usar cosas --------------------------------------------------------------------------------


func area(id: String, cerca: Vector3 = Vector3.INF) -> Node3D:
	var mejor: Node3D = null
	for z in get_nodes_in_group("interactivos"):
		if z.get_meta("id") != id:
			continue
		if (
			mejor == null
			or (
				cerca != Vector3.INF and z.global_position.distance_to(cerca) < mejor.global_position.distance_to(cerca)
			)
		):
			mejor = z
	return mejor


func objeto(id: String) -> RigidBody3D:
	for b in j.objetos.lista:
		if b.get_meta("id") == id:
			return b
	return null


## En el recorrido de una puerta: ahí no se para nadie.
func en_vano(p: Vector3) -> bool:
	for id in j.edificio.puertas:
		var d: Dictionary = j.edificio.puertas[id]
		var l: Vector3 = d.base.to_local(p)
		if absf(l.z) < .6 and l.x > -.3 and l.x < d.ancho + .3:
			return true
	return false


## Lugares para pararse a usar algo: el dado primero, después alrededor.
func paradas(blanco: Vector3, desde: Vector3) -> Array[Vector3]:
	var lista: Array[Vector3] = []
	if desde != Vector3.INF:
		lista.append(desde)
	var alrededor: Array[Vector3] = []
	for r in [1.0, 1.4, .7]:
		for k in 12:
			var ang := k * TAU / 12
			var p := Vector3(blanco.x + cos(ang) * r, 0, blanco.z + sin(ang) * r)
			if not is_nan(piso(p.x, p.z)) and not en_vano(p):
				alrededor.append(p)
	var n: Vector3 = j.nico.position
	alrededor.sort_custom(func(x, y): return x.distance_to(n) < y.distance_to(n))
	lista.append_array(alrededor.slice(0, 8))
	return lista


## Va, mira y aprieta E sobre `nodo` (un área o un objeto). Anota la ayuda que vio.
## Cada acción: el lento primero se queda quieto, en proporción a lo que viene haciendo.
func usar(nodo: Node3D, desde := Vector3.INF, apuntar := Vector3.INF, tecla_uso := KEY_E) -> bool:
	if perfil == "lento" and _hecho > 1.0:
		var quieto := _hecho * QUIETO_LENTO / (1.0 - QUIETO_LENTO)
		_hecho = 0.0
		await esperar(quieto)
	var desde_t := t
	var ok: bool = await _usar(nodo, desde, apuntar, tecla_uso)
	_hecho += t - desde_t
	return ok


func _usar(nodo: Node3D, desde := Vector3.INF, apuntar := Vector3.INF, tecla_uso := KEY_E) -> bool:
	if nodo == null:
		problema("usar: no existe")
		return false
	var nombre := str(nodo.get_meta("id", nodo.name))
	_negada = false
	for ronda in 3:
		# Alguien que todavía camina no se puede usar: se espera a que llegue.
		var espera := t + 12.0
		while nodo is Area3D and nodo.collision_layer == 0 and t < espera:
			await esperar(.3)
		var blanco: Vector3 = nodo.global_position if apuntar == Vector3.INF else apuntar
		for p in paradas(blanco, desde if ronda == 0 else Vector3.INF):
			if j.nico.position.distance_to(p) > .3:
				if not await ir(p, j.nico.position.distance_to(p) > 8.0):
					if _negada:
						break
					continue
			blanco = nodo.global_position if apuntar == Vector3.INF else apuntar
			await mirar(blanco)
			await esperar(.15)
			if j.blanco == nodo:
				await esperar(azar.randf_range(.2, .6))
				# Chiquito puede llevarse la pelota mientras el jugador reacciona.
				if j.blanco != nodo:
					await mirar(nodo.global_position if apuntar == Vector3.INF else apuntar)
					await cuadro()
					if j.blanco != nodo:
						continue
				anotar("   usa %s  (ayuda: %s)" % [nombre, j.hud.prompt.text])
				if tecla_uso == KEY_E:
					await pulsar(KEY_E)
				elif tecla_uso == KEY_NONE:
					return true
				else:
					boton(MOUSE_BUTTON_LEFT, true)
					await cuadro()
					boton(MOUSE_BUTTON_LEFT, false)
				await esperar(.3)
				return true
		if _negada:
			_negada = false
			break
	problema("no pude usar %s (mira en %s)" % [nombre, str(j.blanco.get_meta("id", "?")) if j.blanco else "nada"])
	return false


func usar_id(id: String, desde := Vector3.INF) -> bool:
	return await usar(area(id, j.nico.position), desde)


## Agarra un objeto suelto con E. Verdadero si quedó en la mano.
func agarrar(id: String) -> bool:
	var b := objeto(id)
	if b == null:
		problema("no existe el objeto " + id)
		return false
	if j.objetos.mano == b:
		return true
	if j.objetos.mano:
		await pulsar(KEY_Q)
		await esperar(.3)
	await usar(b)
	if j.objetos.mano != b:
		problema("no quedó en la mano: " + id)
		return false
	return true


## Con algo en la mano, mira `nodo` y aprieta E (como usar, sin soltar lo que lleva).
func con_mano(nodo: Node3D, desde := Vector3.INF, apuntar := Vector3.INF) -> bool:
	return await usar(nodo, desde, apuntar)


func soltar():
	if j.objetos.mano:
		await pulsar(KEY_Q)
		await esperar(.4)


# --- La partida --------------------------------------------------------------------------------


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	h = j.historia
	q = j.inquietud
	# El mouse real no mueve la cámara: las entradas las manda este script a turno._input.
	j.set_process_input(false)
	# Partida y ritmo propios: sin «Retomar a las 03:12» de otra corrida, como un jugador nuevo.
	h.partida = "user://recorrido_%s.cfg" % perfil
	h.ritmo = carpeta.path_join("ritmo_%s.csv" % perfil)
	DirAccess.remove_absolute(h.ritmo)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(h.partida))
	h.portada()
	# La inquietud se apaga con --script; un jugador la tiene.
	q.activo = true
	preparar_espacio()
	var k := OS.get_cmdline_user_args().find("--camino")
	if k >= 0:
		var v := OS.get_cmdline_user_args()[k + 1].split_floats(",")
		var r := camino(Vector3(v[0], 0, v[1]), Vector3(v[2], 0, v[3]))
		print("CAMINO ", r)
		for z in range(-40, 50, 1):
			var linea := ""
			for x in range(60, 140, 1):
				linea += "." if not is_nan(piso(x / 10.0, z / 10.0)) else "#"
			print("%5.1f " % (z / 10.0), linea)
		quit()
		return
	anotar(
		(
			"RECORRIDO %s  escala=%.1f  ventana=%s  versión=%s"
			% [perfil, Engine.time_scale, imagen, ProjectSettings.get_setting("application/config/version")]
		)
	)
	await esperar(2.0)
	await foto("portada")
	anotar("portada: " + str(j.ui.opciones))
	await esperar(3.0 if perfil == "eficiente" else 9.0)
	await pulsar(KEY_ENTER)
	await esperar(1.0)
	if j.ui.ficha == "brillo":
		await pulsar(KEY_ENTER)
		await esperar(1.0)
	# El relato: se lee hasta el final y se sigue con E.
	var desde := t
	while not j.ui.relato_listo and t - desde < 90.0:
		await cuadro()
	await foto("relato")
	await esperar(4.0)
	await pulsar(KEY_E)
	await esperar_etapa("relevo", 30)
	await relevo()
	await turno()
	await mariana()
	await ruben()
	await tareas()
	await cierre()
	await madrugada()
	await final()
	terminar()


func terminar():
	tramos.append([etapa, t_etapa, t - t_etapa, j.hud.reloj.text])
	anotar("")
	anotar("=== TRAMOS (segundos de juego) ===")
	for tr in tramos:
		anotar("%-10s desde %6.0f  dura %6.0f  (%s)" % [tr[0], tr[1], tr[2], tr[3]])
	anotar("TOTAL %.0f s = %.1f min  (jugado según el episodio: %.1f min)" % [t, t / 60.0, h.jugado / 60.0])
	anotar("inquietud: " + str(q.hechos.keys()) + "  perceptibles: " + str(q.vistos.keys()))
	anotar(
		(
			"MICROEVENTOS presentes %d  perceptibles %d  vistos %d  ·  sin nivel 3: %s"
			% [q.hechos.size(), q.vistos.size(), q.mirados.size(), q.falta_remate()]
		)
	)
	anotar(
		(
			"PULSO turno %.2f  tareas %.2f  descanso %.2f"
			% [pulsos.get("turno", 1.0), pulsos.get("tareas", 1.0), h.pulso("descanso")]
		)
	)
	var minutos := t / 60.0
	if perfil == "eficiente" and (minutos < 25.0 or minutos > 30.0):
		problema("el eficiente tiene que durar de 25 a 30 min: %.1f" % minutos)
	if perfil == "lento":
		if minutos > 40.0:
			problema("el lento no puede pasar los 40 min: %.1f" % minutos)
		if pulsos.get("turno", 1.0) >= 1.0 and pulsos.get("tareas", 1.0) >= 1.0:
			problema("el director no comprimió al lento: %s" % [pulsos])
	anotar("=== PROBLEMAS (%d) ===" % problemas.size())
	for p in problemas:
		anotar(p)
	registro.close()
	Engine.time_scale = 1.0
	await j.apagar_audio_de_prueba()
	quit(int(not problemas.is_empty()))


func explora() -> bool:
	return perfil == "explorador"


## Se queda mirando alrededor un rato, como quien recorre.
func demorarse(seg: float):
	var fin := t + seg
	while t < fin:
		var giro := azar.randf_range(-1.2, 1.2)
		var n = j.nico
		var p: Vector3 = (
			n.cam.global_position
			+ Vector3(sin(n.rotation.y + giro) * -3, azar.randf_range(-.6, .4), cos(n.rotation.y + giro) * -3)
		)
		await mirar(p)
		await esperar(azar.randf_range(.8, 2.2))


func relevo():
	await esperar(1.5)
	await foto("relevo")
	if explora():
		# Primero mira el lugar: la caja, el surtidor, la radio.
		await usar_id("caja")
		await usar_id("radio")
		await demorarse(4.0)
	await usar(area("sergio"))
	await esperar_etapa("turno", 200)
	await esperar(1.0)
	await foto("solo")


## Lista de Sergio, basura y piso. Mariana llega sola cuando eso está.
func turno():
	await pulsar(KEY_TAB)
	await esperar(.2)
	await atender_ui()
	if explora():
		await mate()
		await usar_id("radio_dial")
	await basura()
	await trapear()
	if explora():
		await afuera_y_perro()
		await usar(area("ruta"))
		await atender_ui()
		await demorarse(12.0)
		# Con la lista del turno hecha, cruza a la gomería de Tito y se queda mirando la ruta.
		await gomeria()
		await demorarse(15.0)
	# Después de la lista: esperar a Mariana. El eficiente se queda en la caja.
	if not h.etapa in ["llega", "saludo"]:
		await ir(Vector3(-.16, 0, 3.45))
	while not h.etapa in ["llega", "saludo"]:
		await atender_telefono()
		await esperar(1.0)
		if t - t_etapa > 900:
			problema("Mariana no llega")
			return


func atender_telefono():
	if h.llama != "":
		anotar("   suena el fijo (%s)" % h.llama)
		await esperar(azar.randf_range(1.0, 3.0))
		await usar(area("fijo"), Vector3(1.11, 0, 3.7))
		await atender_dialogos()


func atender_dialogos():
	for i in 40:
		await esperar(.3)
		if j.ui.modo == "" and j.lectura == "":
			return


func basura():
	var parada := {"tacho": Vector3.INF, "tacho_bano": Vector3(11.0, 0, -2.1), "tacho_playon": Vector3.INF}
	for id in ["tacho", "tacho_bano", "tacho_playon"]:
		var tacho := area(id)
		if not await con_mano(tacho, parada[id]):
			continue
		if j.objetos.mano == null or not str(j.objetos.mano.get_meta("id")).begins_with("bolsa_"):
			problema("sacar la bolsa de " + id)
			continue
		# Con la bolsa en la mano se pone la nueva.
		await con_mano(tacho, parada[id])
		await con_mano(area("contenedor"))
		if id == "tacho":
			await foto("contenedor")
		await esperar(.5)
	anotar("   basura: hecha=%s  en contenedor=%d" % [j.tareas.hecho.basura, j.tareas.en_contenedor])


func trapear():
	if not await agarrar("balde"):
		return
	await con_mano(area("pileta"))
	# Lo deja cerca de las manchas.
	await ir(Vector3(.9, 0, -2.4))
	await soltar()
	if not await agarrar("trapeador"):
		return
	await con_mano(objeto("balde"))
	for m in j.tareas.manchas:
		if m.get_meta("p") >= 1.0:
			continue
		for intento in 3:
			if not await usar(m, Vector3.INF, Vector3.INF, KEY_NONE) and j.blanco != m:
				continue
			boton(MOUSE_BUTTON_LEFT, true)
			var fin := t + 4.0
			while t < fin and m.get_meta("p") < 1.0 and j.blanco == m:
				await cuadro()
			boton(MOUSE_BUTTON_LEFT, false)
			if j.tareas.humedo <= 0 and m.get_meta("p") < 1.0:
				await con_mano(objeto("balde"))
			if m.get_meta("p") >= 1.0:
				break
	await foto("trapear")
	await soltar()
	anotar("   trapear: hecha=%s" % j.tareas.hecho.trapear)


## El mate guiado por la ayuda de pantalla: hace lo que el [E] o el [R] dicen, hasta tomar.
func mate():
	anotar("   -- intenta el mate")
	var inicio := t
	if not await agarrar("mate"):
		return
	var tomas := 0
	while t - inicio < 150.0 and tomas < 2:
		await esperar(.3)
		var ayuda: String = j.hud.prompt.text
		if "[R]" in ayuda:
			await pulsar(KEY_R)
			await esperar(2.5)
			if "Tomar" in ayuda:
				tomas += 1
			continue
		var cosa := ""
		var low := ayuda.to_lower()
		if "yerba" in low:
			cosa = "yerba"
		elif "bombilla" in low:
			cosa = "bombilla"
		elif "enjuag" in low or "pileta" in low:
			cosa = "pileta"
		elif "tir" in low and "yerba" in low:
			cosa = "tacho"
		else:
			cosa = "termo"
		var nodo: Node3D = objeto(cosa) if objeto(cosa) else area(cosa)
		anotar("   mate: la ayuda dice «%s» → %s" % [ayuda, cosa])
		await con_mano(nodo)
	await foto("mate")
	await soltar()
	anotar("   mate: %d sorbos en %.0f s" % [tomas, t - inicio])


func afuera_y_perro():
	anotar("   -- sale al playón y al perro")
	await agarrar("pelota")
	await usar(area("perro", j.nico.position))
	await esperar(1.5)
	await foto("perro")
	await usar(area("perro", j.nico.position))
	await demorarse(5.0)


func mariana():
	await esperar_etapa("saludo", 120)
	await foto("mariana_llega")
	await usar(area("mariana", j.nico.position))
	await esperar_etapa("importe", 60)
	elecciones["importe"] = 1
	await usar(area("surtidor2"), Vector3(3.18, 0, -8.29))
	await esperar_etapa(["cargando", "pico"], 60)
	await esperar_etapa("pico", 30)
	await usar(area("surtidor2"), Vector3(3.18, 0, -8.29))
	await esperar_etapa("patente", 20)
	await usar(area("auto"), Vector3(4.95, 0, -6.27))
	await esperar_etapa("caja", 30)
	elecciones["chapa"] = 2
	# Cruzar derecho por el vano, sin cortar en diagonal desde el auto contra el marco.
	await ir(Vector3(0, 0, -5.15))
	await ir(Vector3(0, 0, -3.15))
	await usar(area("caja"), Vector3(-.16, 0, 3.45))
	await esperar_etapa("ticket", 60)
	await esperar(2.0)
	if explora():
		elecciones["promesa"] = 1
	await usar(area("ticket"), Vector3(-.16, 0, 3.45))
	await esperar_etapa("favor", 60)
	await atender_dialogos()
	await foto("favor")
	# Mariana pide que la despierte: el celular con C.
	await pulsar(KEY_C)
	await esperar(1.2)
	await foto("celular")
	for k in [KEY_0, KEY_3, KEY_3, KEY_0]:
		await pulsar(k)
		await esperar(.35)
	await pulsar(KEY_ENTER)
	await esperar(1.5)
	anotar("   alarma programada=%s  modo=%s" % [h.programada, j.ui.modo])
	if j.ui.modo == "celular":
		await pulsar(KEY_C)
	await atender_dialogos()


func ruben():
	if explora():
		await esperar(20.0)
		await usar(area("fijo"), Vector3(1.11, 0, 3.7))
		await atender_dialogos()
		await usar(area("auto"), Vector3(-9.23, 0, -1.95))
		await esperar(4.0)
	await esperar_etapa(["ruben", "envases"], 300)
	await esperar(2.0)
	if h.etapa == "ruben":
		await usar(area("servicio"), Vector3(7.3, 0, 2.13))
	await esperar_etapa("envases", 20)
	await esperar(1.0)
	await usar(area("ruben", j.nico.position), Vector3(7.79, 0, 1.93))
	await esperar_etapa("tareas", 60)
	await atender_dialogos()


func tareas():
	await esperar(1.0)
	await pulsar(KEY_TAB)
	await esperar(.2)
	await atender_ui()
	await reponer()
	await camionero_si_hace_falta()
	await tanques()
	await camionero_si_hace_falta()
	if explora():
		await demorarse(10.0)
		await camionero_si_hace_falta()
		await utileria()
	while h.etapa == "tareas":
		await camionero_si_hace_falta()
		await atender_telefono()
		await esperar(1.0)
		if t - t_etapa > 1200:
			problema("el cierre no llega")
			return


func reponer():
	for nombre in ["alfajores", "galletitas", "gaseosas"]:
		var id: String = "hueco_" + nombre
		for intento in 4:
			if j.tareas.huecos[id].filas >= j.tareas.cupos(id):
				break
			if not await agarrar("caja_" + nombre):
				break
			var hueco: Area3D = j.tareas.huecos[id].area
			if not await usar(hueco, Vector3.INF, Vector3.INF, KEY_NONE):
				continue
			if j.objetos.mano != objeto("caja_" + nombre):
				problema("se me cayó la caja de %s en el camino" % nombre)
				continue
			tecla(KEY_E, true)
			var fin := t + 8.0
			while t < fin and j.tareas.huecos[id].filas < j.tareas.cupos(id):
				await cuadro()
			tecla(KEY_E, false)
		await soltar()
		await camionero_si_hace_falta()
	await foto("reponer")
	anotar("   reponer: hecha=%s" % j.tareas.hecho.reponer)


func tanques():
	if not await agarrar("varilla"):
		return
	for boca in ["boca_super", "boca_gasoil"]:
		await con_mano(area(boca))
		await esperar(2.5)
		if j.objetos.mano == null:
			await agarrar("varilla")
	await foto("tanques")
	await soltar()
	elecciones["planilla/boca_super"] = 1
	elecciones["planilla/boca_gasoil"] = 2
	await usar(area("planilla"))
	await atender_dialogos()
	anotar("   tanques: hecha=%s" % j.tareas.hecho.tanques)


func camionero_si_hace_falta():
	await atender_telefono()
	if h.cliente != "espera":
		return
	anotar("   -- el camionero en la ventanilla")
	await foto("camionero")
	await usar(area("ventana"), Vector3(-1.44, 0, -2.46))
	await atender_dialogos()
	await a_la_bandeja("cigarrera", "derbi")
	await a_la_bandeja("heladera1", "cola_coca")
	await esperar(2.0)
	var m = j.mostrador
	if m.billete and m.billete.visible:
		await usar(m.billete, Vector3(-1.44, 0, -2.95))
		await con_mano(area("caja"), Vector3(-.16, 0, 3.45))
		await esperar(1.0)
		await con_mano(m.cajon_area, Vector3(-.3, 0, 3.4))
		await esperar(.5)
		await usar(m.cajon_area, Vector3(-.3, 0, 3.4))
		await con_mano(m.bandeja_area, Vector3(-1.44, 0, -2.95))
	await atender_dialogos()
	anotar("   camionero: %s" % h.cliente)


func a_la_bandeja(zona: String, marca: String):
	var i := -1
	for k in j.local.lugares.size():
		var l: Dictionary = j.local.lugares[k]
		if l.zona == zona and l.marca == marca and l.lleno:
			i = k
	if i < 0:
		problema("no hay %s en %s" % [marca, zona])
		return
	var p: Vector3 = j.local.lugares[i].pos
	var desde := Vector3(p.x, 0, 3.95) if zona == "cigarrera" else Vector3(p.x, 0, -2.15)
	var m = j.mostrador
	# Comprobar el burlete al llegar: la heladera puede cerrarse durante el viaje.
	await ir(desde)
	if zona != "cigarrera" and not m.abierta(int(zona.trim_prefix("heladera"))):
		await mirar(p)
		await esperar(.2)
		await pulsar(KEY_E)
		await esperar(.6)
	await mirar(p)
	await esperar(.3)
	anotar("   busca %s (ayuda: %s)" % [marca, j.hud.prompt.text])
	await pulsar(KEY_E)
	await esperar(.4)
	if j.objetos.mano == null or j.objetos.mano.get_meta("marca", "") != marca:
		problema("no agarré %s" % marca)
		return
	await con_mano(m.bandeja_area, Vector3(-1.44, 0, -2.95))


func gomeria():
	anotar("   -- la gomería de Tito")
	await usar(area("gom_persiana"))
	await esperar(1.0)
	await usar(area("gom_libro"))
	await atender_ui()
	await foto("gomeria")
	await usar(area("gom_calendario"))
	await usar(area("ut_gom_radio"))
	await demorarse(4.0)


func utileria():
	anotar("   -- utilería")
	for id in [
		"ut_freezer", "ut_arbolitos", "ut_cajon", "ut_vidriera", "ut_luz_deposito", "ut_extintor", "ut_botiquin"
	]:
		await usar(area(id, j.nico.position))
		await esperar(1.5)
		await atender_ui()
	await foto("utileria")
	# El baño y la canilla.
	await usar(area("ut_inodoro"), Vector3(10.13, 0, -2.48))
	await esperar(1.0)
	await usar(area("espejo"), Vector3(10.0, 0, -2.2))
	await usar(area("ut_cartel_bano"), Vector3(11.0, 0, -2.4))
	await atender_ui()
	await camionero_si_hace_falta()
	# Las afueras: el cartel del campo, cruzando la ruta.
	anotar("   -- las afueras")
	await usar(area("af_campo"))
	await atender_ui()
	await foto("afueras")
	await demorarse(8.0)
	await usar(area("af_colillas"))
	await atender_ui()
	await demorarse(6.0)
	await ir(Vector3(1.0, 0, -6.0), true)


func cierre():
	await esperar_etapa("cierre", 60)
	await atender_dialogos()
	await pulsar(KEY_TAB)
	await esperar(.2)
	await atender_ui()
	for id in ["servicio", "frente"]:
		var d: Dictionary = j.edificio.puertas[id]
		if d.abierta:
			var lado := Vector3(7.6, 0, 1.96) if id == "servicio" else Vector3(.03, 0, -2.61)
			await usar(d.area, lado)
	await usar(area("cafe"), Vector3(-3.2, 0, 3.65))
	await esperar_etapa("salto", 10)
	await esperar(1.0)
	await foto("0312")


func madrugada():
	await esperar_etapa("partida", 30)
	await esperar(2.0)
	await foto("partida")
	await esperar_etapa("monitor", 60)
	if explora():
		await demorarse(6.0)
	await usar(area("monitor"), Vector3(-1.1, 0, 3.72))
	await atender_ui()
	await esperar_etapa("visita", 90)
	await foto("visita")
	if explora():
		await demorarse(5.0)
	elecciones["agua"] = 2 if explora() else 1
	await usar(area("ventana"), Vector3(-1.44, 0, -2.46))
	await esperar_etapa("agua", 30)
	await atender_dialogos()
	await usar(area("cafe"), Vector3(-3.2, 0, 3.65))
	await esperar_etapa("termo", 20)
	await usar(area("ventana"), Vector3(-1.44, 0, -2.46))
	await esperar_etapa("llamada", 75)
	if explora():
		# Duda: deja sonar el fijo.
		await esperar_etapa("perdida", 40)
		await usar(area("servicio"), Vector3(7.3, 0, 2.13))
	else:
		await usar(area("fijo"), Vector3(1.11, 0, 3.7))
	await esperar_etapa("duda", 40)
	await atender_dialogos()
	if explora():
		await esperar(14.0)
		await foto("vidrio")
	elecciones["duda"] = 2 if explora() and j.gomeria.pista else 0
	await usar(area("ventana"), Vector3(-1.44, 0, -2.46))
	await atender_dialogos()
	await esperar_etapa("espera", 30)
	await foto("espera")
	await esperar_etapa("golpes", 60)
	if h.tocando:
		await pulsar(KEY_C)
		await esperar(.5)
		if j.ui.modo == "celular":
			await pulsar(KEY_C)
	if explora():
		# Se queda quieto detrás de la chapa.
		fija = 1
		await usar(area("servicio"), Vector3(7.3, 0, 2.13))
		await atender_dialogos()
		if h.etapa == "golpes":
			await usar(area("servicio"), Vector3(7.3, 0, 2.13))
			await atender_dialogos()
		fija = -1
		await esperar_etapa(["arqueo", "entrada", "retirada"], 60)
		if h.etapa == "arqueo":
			elecciones["arqueo"] = 1
			await usar(area("caja"), Vector3(-.16, 0, 3.45))
			await atender_dialogos()
			if h.etapa == "arqueo":
				elecciones["arqueo"] = 0
				await usar(area("caja"), Vector3(-.16, 0, 3.45))
				await atender_dialogos()
			return
	elecciones["puerta"] = 0
	await usar(area("servicio"), Vector3(7.3, 0, 2.13))
	await atender_dialogos()
	await esperar_etapa("entrada", 20)
	await esperar(3.0)
	await foto("entrada")
	var desde := t
	while h.etapa == "entrada" and t - desde < 30:
		if h.tramo >= 2:
			await usar(area("servicio"), Vector3(7.19, 0, 1.97))
		await esperar(1.0)
	await esperar_etapa("refugio", 20)
	await usar(area("mariana", j.nico.position))
	await atender_dialogos()
	await esperar_etapa("ayuda", 20)
	elecciones["marcar"] = 0
	await usar(area("fijo"), Vector3(1.11, 0, 3.7))
	await atender_dialogos()
	await esperar_etapa("planilla", 120)
	await foto("planilla")
	await usar(area("planilla_relevo"), Vector3(.8, 0, 3.5))
	await atender_dialogos()


func final():
	await esperar_etapa("fin", 60)
	var vistas := {}
	var desde := t
	while j.ui.modo != "final" and t - desde < 120:
		await cuadro()
		if j.ui.modo == "corte" and not vistas.has(h.tramo):
			vistas[h.tramo] = true
			await esperar(1.5)
			anotar("   cartel %d: %s" % [h.tramo, str(h.cartas[h.tramo]) if h.tramo < h.cartas.size() else ""])
			await foto("final_cartel%d" % h.tramo)
	await esperar(2.0)
	anotar("FINAL: %s — %s" % [h.final_nombre, h.final_frase])
	await foto("final")
