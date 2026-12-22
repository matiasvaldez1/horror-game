extends SceneTree
## El martes entero, con ventana, por el camino directo y con la entrada de verdad: las teclas entran por
## Input.parse_input_event (caminar, usar, contestar, el celular) y la mirada se apunta como la apunta el
## mouse. Saca una captura de la ventana del juego en cada momento del guion y al final dice cuánto duró.
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy
##     --script res://medicion/recorrido_martes.gd -- [--velocidad 6] [--salida <carpeta>] [--calidad Media]
##     [--ritmo humano|experto] [--desde mar_tormenta]
## --ritmo dice cuánto tarda el jugador en lo que no es caminar. «experto» no tarda nada: sabe dónde está
## todo y contesta apenas termina de escribirse la línea. «humano» (lo que mide el recorrido) va derecho
## pero es una persona: PAUSAS dice cuánto se toma para leer, elegir, ubicar lo que busca y mirar el
## resultado. No da vueltas de más ni se equivoca.
## --velocidad acelera el reloj del motor: cada paso de física vale más segundos de juego (a x6, una décima,
## lo mismo que usan las pruebas). La duración que informa es de juego.
## Lo que el jugador automático no pudo hacer con la entrada (no vio la zona, no encontró camino) lo hace
## por el sistema y queda anotado como ATAJO: el informe los lista todos. Sale con 1 si el día no cierra,
## si Godot dejó un error o si la duración queda fuera de MINUTOS.
const Copy = preload("res://copy.gd")
const Dia = preload("res://dia_martes.gd")
const Entrada = preload("res://desvio_entrada.gd")
const DiasDev = preload("res://medicion/dias_dev.gd")
## El primer turno de un solo cliente, en minutos de juego, con el prólogo y ambas llamadas.
const MINUTOS := Vector2(3.0, 7.0)
const CELDA := .5
## Dónde se busca camino: la estación con su playón y el fondo del depósito.
const ZONA := Rect2(-22, -24, 46, 40)
## Lo que se toma una persona en cada cosa, en segundos de juego.
##   leer      después de que la línea terminó de escribirse, antes de contestar
##   opcion    por cada respuesta que tiene para elegir, si hay más de una
##   ubicar    para encontrar con la vista lo que va a usar
##   resultado para ver qué pasó después de usarlo
##   objetivo  para leer el objetivo nuevo y decidir a dónde ir
##   giro      para darse vuelta y encarar cada tramo del camino (el recorrido gira de golpe)
const PAUSAS := {
	"humano": {"leer": 1.6, "opcion": 1.3, "ubicar": 1.5, "resultado": .8, "objetivo": 2.5, "giro": .8},
	"experto":
	{
		"leer": .4,
		"opcion": 0.0,
		"ubicar": 0.0,
		"resultado": .4,
		"objetivo": 0.0,
		"giro": 0.0,
	},
}
## El nodo de diálogo de cada clave, cuando no es la clave sin su prefijo.
const NODOS := {"martes.mama_resp_medias": "mama_medias"}
const FOTOS := {"sergio_inicio": "sergio_inicio", "anibal_saluda": "pedido", "mama_pregunta": "mama_pregunta"}
var j
var d
var dia
## Los diálogos contestados, en orden.
var atendidos: Array[String] = []
var salida := "../capturas/4.0/martes"
var velocidad := 6.0
var calidad := ""
## Para ajustar el recorrido: arranca en un tramo, como ensayo (sin apertura y sin guardar).
var desde := ""
var ritmo := "humano"
var pausa: Dictionary = PAUSAS.humano
var _objetivo_visto := ""
var t_juego := 0.0
var atajos: Array[String] = []
var fallos: Array[String] = []
var marcas: Array = []
var _capturas := 0
var _teclas := {}
var _tick := 1.0 / 60.0


func _initialize():
	var args := OS.get_cmdline_user_args()
	for i in args.size() - 1:
		match args[i]:
			"--salida":
				salida = args[i + 1]
			"--velocidad":
				velocidad = float(args[i + 1])
			"--calidad":
				calidad = args[i + 1]
			"--desde":
				desde = args[i + 1]
			"--ritmo":
				ritmo = args[i + 1]
	pausa = PAUSAS.get(ritmo, PAUSAS.humano)
	if not salida.is_absolute_path():
		salida = ProjectSettings.globalize_path("res://").path_join(salida).simplify_path()
	DirAccess.make_dir_recursive_absolute(salida)
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://recorrido_martes_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("ejecutar")


# --- El reloj y las teclas ---------------------------------------------------


## Un paso del juego. El tiempo que cuenta es el del juego, no el de la ventana.
func paso():
	await physics_frame
	t_juego += _tick


func esperar(segundos: float):
	var hasta := t_juego + segundos
	while t_juego < hasta:
		await paso()


## Espera a que se cumpla algo. Devuelve si se cumplió antes del tope (en segundos de juego).
func hasta(que: Callable, tope := 60.0) -> bool:
	var fin := t_juego + tope
	while t_juego < fin and not que.call():
		await paso()
	return que.call()


func apretar(k: Key, valor: bool):
	if _teclas.get(k, false) == valor:
		return
	_teclas[k] = valor
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = valor
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func tocar(k: Key):
	apretar(k, true)
	for i in 3:
		await paso()
	apretar(k, false)
	for i in 2:
		await paso()


func soltar_teclas():
	for k in _teclas.keys():
		apretar(k, false)


func libre() -> bool:
	return j.ui.modo == "" and j.lectura == ""


func anotar(texto: String):
	marcas.append([t_juego, texto])
	print("  %5.1f min  %s / %s  %s" % [t_juego / 60.0, d.fase, d.paso, texto])


func atajo(texto: String):
	atajos.append("%s / %s: %s" % [d.fase, d.paso, texto])
	print("  ATAJO  %s / %s: %s" % [d.fase, d.paso, texto])


func falla(texto: String):
	fallos.append("%s / %s: %s" % [d.fase, d.paso, texto])
	printerr("FALLÓ ", d.fase, " / ", d.paso, ": ", texto)


func captura(nombre: String):
	await process_frame
	await RenderingServer.frame_post_draw
	_capturas += 1
	var img: Image = root.get_texture().get_image()
	if img.get_width() != 1152:
		img.resize(1152, 648, Image.INTERPOLATE_BILINEAR)
	var ruta := salida.path_join("%02d_%s.jpg" % [_capturas, nombre])
	img.save_jpg(ruta, .82)
	anotar("captura " + ruta.get_file())


# --- Caminar: un camino por celdas pisables, con la tecla de avanzar ---------


func _piso(q: Vector2) -> float:
	var espacio: PhysicsDirectSpaceState3D = j.nico.get_world_3d().direct_space_state
	var desde := Vector3(q.x, 2.2, q.y)
	var piso := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(desde, desde + Vector3.DOWN * 3.0, 1))
	return piso.position.y if not piso.is_empty() and piso.normal.y > .8 else INF


func _celda(p: Vector3) -> Vector2i:
	return Vector2i(roundi(p.x / CELDA), roundi(p.z / CELDA))


## Las celdas a las que se llega caminando desde donde está Nico: {celda: [altura, celda anterior]}.
func _inundar() -> Dictionary:
	var n: Vector3 = j.nico.position
	var inicio := _celda(n)
	var vistas := {}
	# La celda de Nico puede caer contra un mueble: se prueba ella y sus vecinas.
	for paso_celda in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var c: Vector2i = inicio + paso_celda
		var alto := _piso(Vector2(c) * CELDA)
		if (
			alto != INF
			and (paso_celda == Vector2i.ZERO or j.gente._pisable(n, Vector3(c.x * CELDA, alto, c.y * CELDA)))
		):
			vistas[c] = [alto, c]
	var cola: Array = vistas.keys()
	var i := 0
	while i < cola.size():
		var c: Vector2i = cola[i]
		i += 1
		var a := Vector3(c.x * CELDA, vistas[c][0], c.y * CELDA)
		for paso_celda in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var v: Vector2i = c + paso_celda
			var q := Vector2(v) * CELDA
			if vistas.has(v) or not ZONA.has_point(q):
				continue
			var alto := _piso(q)
			if alto == INF or not j.gente._pisable(a, Vector3(q.x, alto, q.y)):
				continue
			vistas[v] = [alto, c]
			cola.append(v)
	return vistas


func _camino(vistas: Dictionary, meta: Vector2i) -> Array:
	var puntos := []
	var c := meta
	while vistas.has(c):
		puntos.push_front(Vector3(c.x * CELDA, vistas[c][0], c.y * CELDA))
		if vistas[c][1] == c:
			break
		c = vistas[c][1]
	return puntos


## Camina hasta el punto pisable más cercano a `destino` (o a la celda `meta` ya elegida).
func caminar(destino: Vector3, cerca := 1.2, meta_dada = null, reintento := false) -> bool:
	var n = j.nico
	await atender_todo()
	# Un objetivo nuevo se lee antes de salir caminando.
	var objetivo: String = d.fase + "/" + d.paso
	if objetivo != _objetivo_visto:
		_objetivo_visto = objetivo
		await esperar(pausa.objetivo)
	var vistas := _inundar()
	var meta = meta_dada
	if meta == null:
		var mejor := INF
		for c in vistas:
			var m: float = Vector2(c.x * CELDA - destino.x, c.y * CELDA - destino.z).length()
			if m < mejor:
				mejor = m
				meta = c
		if meta == null or mejor > cerca:
			atajo("sin camino a %s (lo más cerca, %.1f m): salto" % [destino, mejor])
			n.position = Vector3(destino.x, .02, destino.z)
			n.velocity = Vector3.ZERO
			await esperar(.2)
			return false
	var puntos := _camino(vistas, meta)
	if puntos.size() > 2 and not reintento:
		await esperar(pausa.giro)
	var k := 0
	var quieto := 0.0
	var antes: Vector3 = n.position
	while k < puntos.size():
		if not libre():
			# Alguien le habló por el camino: lo atiende y sigue desde donde quedó.
			apretar(n.teclas[0], false)
			await atender_todo()
			return await caminar(destino, cerca, meta_dada)
		# Se saltea lo que ya se ve derecho.
		while (
			k + 1 < puntos.size()
			and j.gente._pisable(Vector3(n.position.x, puntos[k + 1].y, n.position.z), puntos[k + 1])
		):
			k += 1
		var hacia: Vector3 = puntos[k] - n.position
		hacia.y = 0.0
		if hacia.length() < .22:
			k += 1
			continue
		n.rotation.y = atan2(-hacia.x, -hacia.z)
		n.cam.rotation.x = move_toward(n.cam.rotation.x, -.06, .05)
		apretar(n.teclas[0], true)
		await paso()
		quieto = quieto + _tick if n.position.distance_to(antes) < .004 else 0.0
		antes = n.position
		if quieto > 1.6:
			apretar(n.teclas[0], false)
			# Algo se cruzó (un auto que entra): se busca camino de nuevo una vez.
			if not reintento:
				await esperar(1.0)
				return await caminar(destino, cerca, null if meta_dada == null else _celda(destino), true)
			atajo("trabado en %s yendo a %s: salto" % [n.position.snappedf(.1), destino.snappedf(.1)])
			n.position = puntos[-1] + Vector3.UP * .02
			n.velocity = Vector3.ZERO
			break
	apretar(n.teclas[0], false)
	await esperar(.15)
	return true


func mirar(punto: Vector3):
	var n = j.nico
	var rumbo: Vector3 = punto - n.cam.global_position
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation.x = clampf(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), -1.4, 1.4)


func zona(id: String) -> Area3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == id and a.is_inside_tree() and a.collision_layer != 0:
			return a
	return null


func _centro(z: CollisionObject3D) -> Vector3:
	for hijo in z.get_children():
		if hijo is CollisionShape3D:
			return hijo.global_position
	return z.global_position


## La celda pisable desde la que se ve la zona sin nada en el medio, lo más cerca que se pueda sin pegarse.
func _mirador(vistas: Dictionary, z: CollisionObject3D, alcance: float):
	var espacio: PhysicsDirectSpaceState3D = j.nico.get_world_3d().direct_space_state
	var centro := _centro(z)
	var mejor = null
	var puntaje := INF
	for c in vistas:
		var pie := Vector3(c.x * CELDA, vistas[c][0], c.y * CELDA)
		var m := Vector2(pie.x - centro.x, pie.z - centro.z).length()
		if m > alcance or m < .45:
			continue
		var ojos: Vector3 = pie + Vector3.UP * j.nico.altura
		var rayo := PhysicsRayQueryParameters3D.create(ojos, ojos + (centro - ojos) * 1.05, 1 | 2 | 4)
		rayo.collide_with_areas = true
		rayo.exclude = [j.nico.get_rid()]
		var golpe := espacio.intersect_ray(rayo)
		# La zona puede estar metida en lo que la sostiene (un pasador en su puerta): vale si lo primero que
		# toca la mirada está pegado a ella.
		if golpe.is_empty() or (golpe.collider != z and golpe.position.distance_to(centro) > .22):
			continue
		var p: float = absf(m - .95) + j.nico.position.distance_to(pie) * .02
		if p < puntaje:
			puntaje = p
			mejor = c
	return mejor


## Va hasta donde se la ve, la mira y aprieta la tecla de usar. Si no la ve, la usa por el sistema (atajo).
func usar(id: String, alcance := 1.6) -> bool:
	var z = zona(id)
	if z == null:
		falla("no está la zona «%s»" % id)
		return false
	return await usar_cosa(z, id, alcance)


## Con «desde_aca» no camina: la mira desde donde está parado (una puerta que se cierra desde adentro).
func usar_cosa(z: CollisionObject3D, nombre: String, alcance := 1.6, desde_aca := false) -> bool:
	await atender_todo()
	var vistas := {} if desde_aca else _inundar()
	var lugar = _celda(j.nico.position) if desde_aca else _mirador(vistas, z, alcance)
	if lugar == null:
		atajo("no hay desde dónde mirar «%s»: se usa por el sistema" % nombre)
		await caminar(_centro(z), 2.5)
		j.blanco = z
		j.usar(z)
		await esperar(pausa.resultado)
		return false
	if not desde_aca:
		await caminar(_centro(z), 9.0, lugar)
	await atender_todo()
	await esperar(pausa.ubicar)
	for intento in 3:
		mirar(_centro(z) + Vector3.UP * (.0 if intento == 0 else (.06 if intento == 1 else -.06)))
		for i in 4:
			await paso()
		if _es(j.blanco, z):
			break
	var visto: bool = _es(j.blanco, z)
	if visto:
		await tocar(j.nico.acciones.usar)
	else:
		atajo("«%s» no quedó en la mira (veía %s): se usa por el sistema" % [nombre, _id(j.blanco)])
		j.blanco = z
		j.usar(z)
	await esperar(pausa.resultado)
	return visto


## Lo que quedó en la mira es esa zona (o la otra mitad de la misma: la bandeja tiene dos áreas).
func _es(blanco, z: CollisionObject3D) -> bool:
	return is_instance_valid(blanco) and (blanco == z or (z.has_meta("id") and _id(blanco) == _id(z)))


func _id(n) -> String:
	return str(n.get_meta("id", n.name)) if is_instance_valid(n) else "nada"


func abrir_puerta(id: String):
	var p: Dictionary = j.edificio.puertas[id]
	if p.abierta:
		return
	await usar_cosa(p.area, "puerta " + id, 1.9)
	await esperar(.8)
	if not p.abierta:
		atajo("la puerta %s no abrió con la tecla" % id)
		j.accion_puerta(id)
		await esperar(.8)


# --- Hablar ------------------------------------------------------------------


func en_dialogo() -> bool:
	return j.ui.modo == "dialogo"


## Lee el diálogo que está abierto y lo contesta con la tecla: la del número si hay varias respuestas, la
## de usar si hay una sola. El camino directo elige siempre la primera. Un papel abierto, lo baja.
func atender():
	if not en_dialogo():
		if j.lectura != "":
			await tocar(j.nico.acciones.usar)
			if j.lectura != "":
				j.cerrar()
		await paso()
		return
	var nodo: String = j.historia.pendiente.trim_prefix("d/")
	await hasta(func(): return not j.ui.escribiendo, 40.0)
	if FOTOS.has(nodo) and not nodo in atendidos:
		await captura(FOTOS[nodo])
	await esperar(pausa.leer + (pausa.opcion * j.ui.opciones.size() if j.ui.opciones.size() > 1 else 0.0))
	var antes: String = j.historia.pendiente + j.ui.texto.text
	await tocar(KEY_1 if j.ui.opciones.size() > 1 else j.nico.acciones.usar)
	if en_dialogo() and j.historia.pendiente + j.ui.texto.text == antes:
		atajo("«%s» no tomó la tecla: se contesta por la señal" % nodo)
		j.ui.aceptada.emit(0)
	for i in 4:
		await paso()
	atendidos.append(nodo)
	anotar("«%s»" % nodo)


## Contesta lo que haya abierto hasta quedar con el control.
func atender_todo():
	var vueltas := 0
	while not libre() and vueltas < 8:
		vueltas += 1
		await atender()


## Espera una línea del guion y la contesta. Si alguien habló antes por el camino, también lo atiende; si
## la línea ya se había dicho, sigue.
func contestar(clave: String, tope := 25.0) -> bool:
	var nodo: String = NODOS.get(clave, clave.trim_prefix("martes."))
	if not en_dialogo() and nodo in atendidos:
		return true
	var fin_espera := t_juego + tope
	while t_juego < fin_espera:
		if en_dialogo():
			var es: bool = j.ui.texto.text == Copy.t(clave)
			await atender()
			if es:
				return true
		else:
			await paso()
	if nodo in atendidos:
		return true
	falla("no se dijo «%s»" % clave)
	return false


# --- El recorrido ------------------------------------------------------------


func _sin_pausa():
	if j and j.pausa and not j.hud.confirma.visible:
		j.poner_pausa(false)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await process_frame
	j = current_scene
	process_frame.connect(_despausar)
	d = j.desvio
	if calidad != "":
		j.ajustes.calidad(calidad)
	# Sin foco la ventana pausa el juego: acá no.
	process_frame.connect(_sin_pausa)
	_tick = 1.0 / Engine.physics_ticks_per_second
	for i in 20:
		await process_frame
	await captura("portada")
	j.historia.elegir_modo(Copy.t("menu.inicio"))
	await process_frame
	while j.carga:
		await process_frame
	dia = d._dias[0]
	# El motor da la misma cantidad de pasos por segundo y cada uno vale más: eso es lo que cuenta el reloj.
	Engine.time_scale = velocidad
	_tick = velocidad / Engine.physics_ticks_per_second
	t_juego = 0.0
	print("RECORRIDO MARTES | velocidad x%.0f  salida %s" % [velocidad, salida])
	var etapas := [
		["mar_surtidor", [apertura, llegada, surtidor]],
		["mar_caja", [caja]],
		["mar_tormenta", [despedida]],
		["mar_ventanilla", [madre]],
		["mar_fijo", [fijo, cierre]],
	]
	var corre := desde == ""
	for etapa in etapas:
		if etapa[0] == desde:
			corre = true
			DiasDev.iniciar(j, DiasDev.fila(desde))
			await esperar(1.0)
		if corre:
			for parte in etapa[1]:
				await parte.call()
	soltar_teclas()
	Engine.time_scale = 1.0
	await j.apagar_audio_de_prueba()
	informe()


func apertura():
	# La placa del día, el relato de Nico y el plano de la casa: se leen enteros, sin pasarlos.
	if not await hasta(func(): return j.ui.modo == "corte" and is_instance_valid(j.ui._relato), 20.0):
		falla("no entró el relato del prólogo")
	await hasta(func(): return j.ui.relato_listo, 120.0)
	await captura("prologo")
	await esperar(2.0)
	await tocar(j.nico.acciones.usar)
	if not await hasta(func(): return j.ui.modo == "plano", 10.0):
		falla("no entró el plano de la casa")
	await esperar(Entrada.TEXTO_CAMA + 1.5)
	await captura("casa_cama")
	await esperar(Entrada.MESA + 1.0 - Entrada.TEXTO_CAMA - 1.5)
	await captura("casa_telefono")
	await esperar(Entrada.SILLA + 1.6 - Entrada.MESA - 1.0)
	await captura("casa_mochila")
	if not await hasta(func(): return j.ui.modo == "", 15.0):
		falla("el plano no devolvió el control")
	await esperar(1.6)
	await captura("llegada_auto")
	anotar("control de Nico")


func llegada():
	await caminar(Vector3(12.8, 0, 4.0))
	await caminar(Vector3(12.8, 0, -5.4))
	await caminar(Vector3(4.0, 0, -5.8))
	await abrir_puerta("frente")
	await caminar(Vector3(0, 0, -1.0), .65)
	await usar("sergio")
	await contestar("martes.sergio_inicio")
	anotar("fin de la llegada")


func surtidor():
	await abrir_puerta("frente")
	await caminar(Vector3(3.3, 0, -8.2))
	await contestar("martes.anibal_saluda", 55.0)
	await usar("surtidor2")
	await esperar(2.0)
	await captura("surtidor_cargando")
	if not await hasta(func(): return d.fase == "mar_caja", 8.0):
		falla("no pasó a la caja después de cargar")


func caja():
	await abrir_puerta("frente")
	await caminar(Vector3(0, 0, -2.0))
	await caminar(Vector3(-.16, 0, 3.72))
	if not await hasta(func(): return j.mostrador.pago_en_caja, 15.0):
		falla("Aníbal no llegó al mostrador")
	mirar(j.mostrador.billete.global_position + Vector3(.35, .24, 0))
	await esperar(.5)
	await captura("anibal_paga")
	await usar("caja")
	if not await hasta(func(): return d.paso == "sergio_se_va", 6.0):
		falla("no terminó el cobro")


func despedida():
	await contestar("martes.sergio_fijo")
	if not await hasta(func(): return d.paso == "madre", 30.0):
		falla("Sergio no salió")


func madre():
	if not await hasta(func(): return d.llamadas.sonando == "madre_martes", Dia.MADRE_LLAMA + 20.0):
		falla("no llamó la madre")
		return
	await esperar(3.0)
	await captura("llama_mama")
	await tocar(j.nico.acciones.celular)
	if not await hasta(en_dialogo, 4.0):
		atajo("la llamada no se atendió con la tecla")
		j.celular.abrir()
	await contestar("martes.mama_atiende")
	await contestar("martes.mama_pregunta")
	await contestar("martes.mama_resp_medias")
	if d.decision("madre") != "medias":
		falla("la decisión de la madre no quedó: " + d.decision("madre"))
	if not await hasta(func(): return d.fase == "mar_fijo", 20.0):
		falla("no entró el tramo del fijo")


func fijo():
	if not await hasta(func(): return d.llamadas.sonando == "fijo_martes", Dia.FIJO_SUENA + 6.0):
		falla("no sonó el fijo")
		return
	await esperar(2.0)
	await usar("fijo", 1.9)
	if not await hasta(en_dialogo, 3.0):
		atajo("el fijo no se atendió con la tecla")
		d.llamadas.atender("fijo")
	await contestar("martes.fijo_atiende")
	await esperar(2.0)
	await captura("fijo_respiracion")
	await contestar("martes.fijo_hola", 8.0)
	await esperar(.6)
	await captura("fijo_cortaron")
	if not d.sustos.hecho("fijo_corta"):
		falla("el fijo no quedó anotado")
	if not await hasta(func(): return d.paso == "cerrar", Dia.FIJO_SILENCIO + 8.0):
		falla("no entró el cierre")


func cierre():
	var t = j.tareas
	await usar("caja")
	await esperar(1.0)
	if not t.cierre_listo():
		falla("la caja no se contó con la tecla")
	await caminar(Vector3(0, 0, -3.0))
	await abrir_puerta("frente")
	await caminar(Vector3(4.0, 0, -5.8))
	await caminar(Vector3(12.8, 0, -5.4))
	await caminar(Vector3(12.9, 0, 3.2))
	mirar(j.perro.cabeza.global_position)
	await captura("chiquito_hasta_el_auto")
	await usar("auto_nico", 2.0)
	if not await hasta(func(): return j.ui.modo == "corte" and is_instance_valid(j.ui._relato), 6.0):
		falla("subir al auto no cerró el día")
		return
	anotar("cierre del día")
	var total := t_juego
	await hasta(func(): return j.ui.relato_listo, 120.0)
	await captura("cierre_relato")
	marcas.append([total, "TOTAL"])
	await esperar(2.0)
	await tocar(j.nico.acciones.usar)
	if not await hasta(func(): return d.dia == 1, 15.0):
		falla("no abrió el miércoles")
	if not d.guardada():
		falla("el día no guardó")
	await esperar(1.0)
	await captura("placa_miercoles")


func informe():
	var total := 0.0
	for m in marcas:
		if m[1] == "TOTAL":
			total = m[0]
	var minutos := total / 60.0
	var lineas := PackedStringArray()
	lineas.append("Recorrido del martes con ventana · camino directo")
	lineas.append(
		"Duración: %.1f min de juego (de la placa al auto), ritmo %s, a velocidad x%.0f" % [minutos, ritmo, velocidad]
	)
	lineas.append("Capturas: %d en %s" % [_capturas, salida])
	lineas.append("Atajos (lo que no entró por la tecla): %d" % atajos.size())
	for a in atajos:
		lineas.append("  · " + a)
	lineas.append("Fallos: %d" % fallos.size())
	for f in fallos:
		lineas.append("  · " + f)
	lineas.append("")
	for m in marcas:
		lineas.append("%5.1f  %s" % [m[0] / 60.0, m[1]])
	var texto := "\n".join(lineas)
	var archivo := FileAccess.open(salida.path_join("recorrido.txt"), FileAccess.WRITE)
	if archivo:
		archivo.store_string(texto + "\n")
	print(texto)
	# El rango es para una persona que va derecho: el experto mide el piso, no el día.
	var en_rango := ritmo != "humano" or (minutos >= MINUTOS.x and minutos <= MINUTOS.y)
	print(
		"RECORRIDO MARTES | minutos=%.1f" % minutos,
		" en_rango=",
		en_rango,
		" atajos=",
		atajos.size(),
		" fallos=",
		fallos.size()
	)
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		var ruta: String = get_meta(k)
		for sufijo in ["", ".tmp", ".dias", ".dias.tmp"]:
			if FileAccess.file_exists(ruta + sufijo):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta + sufijo))
	quit(0 if fallos.is_empty() and en_rango and total > 0.0 else 1)


## Otra ventana que toma el foco pausa el juego (turno.gd): el recorrido lo despausa en cada cuadro en vez de
## quedarse colgado esperando un reloj que no corre.
func _despausar():
	if j and j.pausa:
		j.poner_pausa(false)
