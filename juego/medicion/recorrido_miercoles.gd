extends SceneTree
## El miércoles 15 jugado de punta a punta con ventana, con entrada de verdad (teclas por
## Input.parse_input_event) y capturas en los beats. Con ventana corta:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy
##     --script res://medicion/recorrido_miercoles.gd -- [--salida <carpeta>] [--ritmo 3] [--calidad Alta|Baja]
## Guarda <salida>/NN_<beat>.png (la ventana del juego, con el HUD) y al final imprime los minutos de juego,
## cuántas veces Nico quedó trabado contra algo (se lo destraba y se cuenta) y cuántas acciones hubo que
## forzar porque la mira no llegó a la zona. Sale con 1 si el día no cerró o si hubo trabas.
## --ritmo acelera el reloj del motor: el día dura lo mismo en tiempo de juego.
##
## Lo que este guion no juega con las manos y resuelve por código, a propósito: prender el Nokio (lo hace el
## martes), abrir el mensaje dentro del aparato, trapear y reponer, los renglones de la lista de cierre y la
## linterna del Nokio. Todo lo demás (caminar, agacharse, las puertas, la tranquerita, el collar, las charlas,
## el baúl, la pala, las tres paladas) va por teclado.
const Ruta = preload("res://medicion/dias_dev.gd")
const Dia = preload("res://dia_miercoles.gd")
const Fondo = preload("res://fondo.gd")
const Copy = preload("res://copy.gd")

var j
var d
var salida := "../capturas/4.0/miercoles"
var calidad := "Alta"
var ritmo := 1.0
var trabas := 0
var forzadas := 0
var fotos := 0
var apretadas := {}


func _initialize():
	var args := OS.get_cmdline_user_args()
	for i in args.size() - 1:
		if args[i] == "--salida":
			salida = args[i + 1]
		if args[i] == "--calidad":
			calidad = args[i + 1]
		if args[i] == "--ritmo":
			ritmo = maxf(1.0, float(args[i + 1]))
	if not salida.is_absolute_path():
		salida = ProjectSettings.globalize_path("res://").path_join(salida).simplify_path()
	DirAccess.make_dir_recursive_absolute(salida)
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://recorrido_mie_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("ejecutar")


# --- Manos ------------------------------------------------------------------------


func tecla(k: Key, abajo: bool):
	if apretadas.get(k, false) == abajo:
		return
	apretadas[k] = abajo
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = abajo
	Input.parse_input_event(e)


func soltar_todo():
	for k in apretadas.keys():
		tecla(k, false)


func pulsar(k: Key):
	tecla(k, true)
	await cuadros(3)
	tecla(k, false)
	await cuadros(3)


func cuadros(n: int):
	for i in n:
		await physics_frame


func esperar(segundos: float):
	var hasta_t: float = d.h.jugado + segundos
	while d.h.jugado < hasta_t and d.final == "" and j.ui.modo != "corte":
		if j.ui.modo == "dialogo" or j.lectura != "":
			return
		await physics_frame


## Espera hasta que se cumpla algo (segundos de juego). Devuelve si se cumplió.
func hasta(que: Callable, tope := 60.0) -> bool:
	var limite: float = d.h.jugado + tope
	var real := Time.get_ticks_msec() + int(tope * 1000.0 / ritmo) + 4000
	while not que.call() and d.h.jugado < limite and Time.get_ticks_msec() < real:
		await physics_frame
	return que.call()


func plano(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func mirar(punto: Vector3):
	var hacia: Vector3 = punto - j.nico.cam.global_position
	j.nico.rotation.y = atan2(-hacia.x, -hacia.z)
	j.nico.cam.rotation = Vector3(atan2(hacia.y, Vector2(hacia.x, hacia.z).length()), 0, 0)


## Camina de punto en punto con la tecla de avanzar. Si queda trabado contra algo, lo destraba y lo cuenta.
func andar(puntos: Array, corriendo := false, agachado := false):
	tecla(KEY_SHIFT, corriendo)
	tecla(KEY_CTRL, agachado)
	for meta in puntos:
		var quieto := 0
		var antes: Vector3 = j.nico.position
		while plano(j.nico.position, meta) > .4 and d.final == "" and j.ui.modo != "corte":
			if j.ui.modo == "dialogo" or j.lectura != "":
				tecla(KEY_W, false)
				return
			var hacia: Vector3 = meta - j.nico.position
			j.nico.rotation.y = atan2(-hacia.x, -hacia.z)
			j.nico.cam.rotation.x = -.12
			tecla(KEY_W, true)
			await physics_frame
			quieto = quieto + 1 if plano(j.nico.position, antes) < .003 else 0
			antes = j.nico.position
			if quieto > 150:
				trabas += 1
				print("  TRABADO en ", j.nico.position.snappedf(.1), " yendo a ", meta)
				j.nico.position = Vector3(meta.x, j.nico.position.y, meta.z)
				break
	tecla(KEY_W, false)
	tecla(KEY_SHIFT, false)


func zona(id: String) -> CollisionObject3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == id and a.is_inside_tree() and a.collision_layer != 0:
			return a
	return null


## Mira la zona y aprieta la tecla de usar. Si la mira no llega, la usa igual y lo cuenta.
func usar(id: String, sostener := 0.0) -> bool:
	var a := zona(id)
	if a == null:
		print("  NO HAY ZONA ", id, " en ", d.fase, " / ", d.paso)
		forzadas += 1
		return false
	var centro: Vector3 = a.global_position
	if a.get_child_count() > 0 and a.get_child(0) is CollisionShape3D:
		centro = a.get_child(0).global_position
	mirar(centro)
	await cuadros(4)
	if j.blanco != a:
		forzadas += 1
		print("  FORZADA ", id, " (la mira da en ", j.blanco.get_meta("id", "?") if j.blanco else "nada", ")")
		j.usar(a)
		return true
	if sostener > 0.0:
		tecla(KEY_E, true)
		await hasta(func(): return zona(id) == null or j.blanco != a, sostener)
		var fin: float = d.h.jugado + sostener
		while d.h.jugado < fin and j.fondo.en_obra():
			mirar(centro)
			await physics_frame
		tecla(KEY_E, false)
		await cuadros(3)
	else:
		await pulsar(KEY_E)
	return true


## Contesta la charla abierta con la respuesta i (o la única que hay).
func responder(i := 0, nodo := "") -> bool:
	var abierta := func(): return j.ui.modo == "dialogo" and (nodo == "" or d.h.pendiente == "d/" + nodo)
	if not await hasta(abierta, 30.0):
		print("  NO SE ABRIÓ la charla ", nodo, " en ", d.fase, " / ", d.paso)
		return false
	await hasta(func(): return not j.ui.escribiendo, 20.0)
	await cuadros(20)
	await pulsar((KEY_1 + i) as Key if j.ui.opciones.size() > 1 else KEY_E)
	await cuadros(4)
	return true


func foto(nombre: String):
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	fotos += 1
	var ruta := salida.path_join("%02d_%s.png" % [fotos, nombre])
	img.save_png(ruta)
	print("  [%s %5.1f min] %s  ·  %s / %s" % [j.hud.reloj.text, d.h.jugado / 60.0, ruta.get_file(), d.fase, d.paso])


func _sin_pausa():
	if j.pausa:
		j.poner_pausa(false)


# --- El día -----------------------------------------------------------------------


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await process_frame
	j = current_scene
	process_frame.connect(_despausar)
	d = j.desvio
	j.ajustes.calidad(calidad)
	process_frame.connect(_sin_pausa)
	for i in 30:
		await process_frame
	j.historia.elegir_modo(Copy.t("menu.inicio"))
	await process_frame
	while j.carga:
		await process_frame
	j.historia.jugar()
	for i in 5:
		await process_frame
	Ruta.iniciar(j, Ruta.fila("mie_turno"))
	# El Nokio lo prende el martes, cuando Sergio pide el número.
	j.celular.prender("sergio")
	await create_timer(1.0).timeout
	j.poner_pausa(false)
	Engine.time_scale = ritmo
	d.h.jugado = 0.0
	await turno()
	await perro()
	await vuelta()
	await noche()
	soltar_todo()
	Engine.time_scale = 1.0
	var cerro: bool = j.ui.modo == "corte" or d.dia == 2
	print(
		(
			"RECORRIDO MIÉRCOLES | minutos de juego=%.1f  capturas=%d  trabas=%d  forzadas=%d  cerró=%s  tapar=%s  sergio=%s"
			% [d.h.jugado / 60.0, fotos, trabas, forzadas, cerro, d.decision("tapar"), d.decision("sergio")]
		)
	)
	print("  sustos: ", d.datos.get("sustos", {}))
	process_frame.disconnect(_sin_pausa)
	await j.apagar_audio_de_prueba()
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		var ruta: String = get_meta(k)
		for sufijo in ["", ".dias", ".dias.tmp"]:
			if FileAccess.file_exists(ruta + sufijo):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta + sufijo))
	quit(0 if cerro and trabas == 0 else 1)


## 18:00. La mochila al armario, el mensaje de la madre, las tareas y el mate.
func turno():
	await foto("llegada")
	await andar([Vector3(10.0, 0, 2.0)])
	if not j.edificio.puertas.servicio.abierta:
		await usar("servicio")
		await esperar(1.2)
	await andar([Vector3(7.4, 0, 2.0)])
	var armario := zona("armario_nico")
	if armario:
		var frente: Vector3 = armario.global_position
		await andar([Vector3(frente.x - 1.05, 0, frente.z)])
	await usar("armario_nico")
	await esperar(1.0)
	await foto("mochila_guardada")
	print("  mochila: ", j.cosas_nico.mochila_lugar())
	await hasta(func(): return d.bandeja.estado("mama_miercoles") != "", 60.0)
	await esperar(2.0)
	await foto("vibra_el_nokio")
	j.celular.presentar("mama_miercoles", "leer")
	await esperar(4.0)
	await foto("sms_de_la_madre")
	d.bandeja.responder("mama_miercoles", 1)
	await esperar(1.0)
	if j.lectura != "":
		j.cerrar()
	await esperar(3.0)
	await foto("julian_no_es_amigo")
	await hasta(func(): return d.paso == "tareas", 20.0)
	await andar([Vector3(6.2, 0, 2.6), Vector3(4.0, 0, 2.6), Vector3(1.2, 0, 3.6)])
	await esperar(4.0)
	# Trapear y reponer no se juegan acá: quedan hechas.
	j.tareas.resolver("trapear")
	j.tareas.resolver("reponer")
	await hasta(func(): return d.paso == "mate", 20.0)
	await andar([Vector3(-.2, 0, 3.7)])
	mirar(Vector3(.3, 1.5, 1.45))
	await responder(0, "mie_mate")
	await foto("de_que_te_escapas")
	await responder(0, "mie_mate_resp")
	await hasta(func(): return d.fase == "mie_perro", 15.0)


## 19:40. La misión, en orden.
func perro():
	mirar(Vector3(-1.0, 1.4, -.5))
	await hasta(func(): return j.ui.modo == "dialogo", 20.0)
	await foto("dona_irma_pide")
	await responder(1, "mie_irma")
	await responder(0, "mie_cubre")
	await responder(0, "mie_monte")
	await esperar(1.0)
	if j.objetos.mano == j.linterna.cuerpo and not j.linterna.prendida():
		await pulsar(KEY_R)
	await foto("la_linterna_de_sergio")
	await andar([Vector3(4.0, 0, 2.6), Vector3(6.2, 0, 2.6), Vector3(7.4, 0, 2.0), Vector3(10.0, 0, 2.0)])
	await andar([Vector3(9.4, 0, 6.2), Vector3(7.4, 0, 7.4), Vector3(6.1, 0, 8.9)])
	await foto("tranquerita")
	await usar("fondo_tranquera", Fondo.TRANCA + 1.5)
	await hasta(func(): return d.paso == "huellas", 6.0)
	await esperar(1.0)
	await andar([Vector3(6.0, 0, 11.6), Fondo.SENDERO[1]])
	mirar(Fondo.SENDERO[1] + Vector3(-2.2, 0, 1.8))
	await esperar(1.5)
	await foto("huellas_con_el_haz")
	await andar([Fondo.SENDERO[2]])
	mirar(Fondo.TALA_CAIDO + Vector3.UP)
	await esperar(1.0)
	await foto("la_bifurcacion_de_largo")
	await andar([Fondo.SENDERO[3], Fondo.SENDERO[4], Fondo.SENDERO[5], Dia.ORILLA + Vector3(2.6, 0, -.2)])
	mirar(Vector3(-56, .6, 47))
	await esperar(2.0)
	await foto("el_tajamar")
	await hasta(func(): return d.paso == "huella_vieja", 10.0)
	await andar([Fondo.SENDERO[5], Fondo.SENDERO[4], Fondo.SENDERO[3], Fondo.BIFURCACION + Vector3(-1.2, 0, -.8)])
	mirar(Fondo.TALA_CAIDO + Vector3.UP * .8)
	await esperar(16.5)
	await foto("por_la_huella_vieja")
	await andar([Fondo.BIFURCACION + Vector3(.5, 0, 3.4), Fondo.TALA_CAIDO + Vector3(-.1, 0, -1.9)])
	await esperar(2.0)
	await foto("el_tala_caido")
	await andar([Fondo.TALA_CAIDO + Vector3(0, 0, -.9)])
	tecla(KEY_CTRL, true)
	await esperar(.8)
	await andar([Fondo.TALA_CAIDO, Fondo.TALA_CAIDO + Vector3(.2, 0, 1.7)], false, true)
	tecla(KEY_CTRL, false)
	await hasta(func(): return d.paso == "claro", 5.0)
	await andar([Vector3(-6.4, 0, 39.6)])
	mirar(Dia.HOYO + Vector3.UP * .3)
	await esperar(2.5)
	await foto("chiquito_escarba")
	await andar([Vector3(-5.7, 0, 42.9)])
	await usar("mie_collar")
	await hasta(func(): return j.culpa.activa() != "", 4.0)
	# Agachado del lado de la cabeza del perro, con el haz en el piso: mira o no mira.
	await esperar(1.0)
	await foto("el_haz_en_el_piso")
	print("  figura: activa=", j.culpa.activa(), " vista=", j.culpa.vista())
	mirar(Dia.FIGURA + Vector3.UP * 1.2)
	await esperar(.6)
	await foto("si_el_haz_sube")
	print("  con el haz encima: activa=", j.culpa.activa())
	await hasta(func(): return d.paso == "pasos", 12.0)
	await foto("dale_vamos")
	await andar([Vector3(-6.3, 0, 39.2)])
	await hasta(func(): return d._dia._e.get("escape", "") == "escarba", 20.0)
	mirar(Dia.HOYO + Vector3.UP * .3)
	await foto("se_suelta_y_vuelve")
	await andar([Vector3(-5.7, 0, 42.9)])
	await usar("mie_collar")
	await esperar(5.0)
	await andar([Vector3(-6.5, 0, 38.0), Fondo.TALA_CAIDO + Vector3(.1, 0, 1.5)])
	mirar(Fondo.TALA_CAIDO + Vector3(-.2, .6, -1.0))
	await foto("chiquito_se_planta")
	await hasta(func(): return d.segundos - d._dia._figura_t >= Dia.PASOS_DESDE - 1.0, 70.0)
	tecla(KEY_CTRL, true)
	await esperar(.6)
	await andar([Fondo.TALA_CAIDO + Vector3(0, 0, .15)], false, true)
	await hasta(func(): return d.datos.get("mie_pasos", false), 20.0)
	await esperar(1.0)
	await foto("pasos_atras")
	await andar([Fondo.TALA_CAIDO + Vector3(-.2, 0, -1.7)], false, true)
	tecla(KEY_CTRL, false)
	await esperar(.6)
	mirar(Dia.JULIAN_PASOS + Vector3.UP * 1.3)
	await esperar(.8)
	await foto("la_silueta")
	if zona("mie_quien"):
		await usar("mie_quien")
		await esperar(1.2)
		await foto("quien_anda")
	await hasta(func(): return d.paso == "luces", 10.0)
	await esperar(.5)
	await foto("volver_a_las_luces")
	await andar(
		[
			Fondo.BIFURCACION,
			Fondo.SENDERO[1],
			Vector3(6.0, 0, 11.6),
			Vector3(6.1, 0, 8.6),
			Vector3(8.6, 0, 6.2),
			Vector3(13.2, 0, 6.2),
			Vector3(13.2, 0, -6.6),
			Dia.LUCES + Vector3(5.5, 0, -1.0)
		],
		true
	)
	await hasta(func(): return d.fase == "mie_vuelta", 10.0)


## 20:30. «Si este nunca se mete ahí.»
func vuelta():
	await andar([Dia.IRMA_AFUERA + Vector3(2.6, 0, -1.4)])
	mirar(Dia.IRMA_AFUERA + Vector3.UP * 1.4)
	await hasta(func(): return j.ui.modo == "dialogo", 10.0)
	await foto("ahi_esta")
	await responder(0, "mie_vuelve")
	await responder(0, "mie_nunca")
	await responder(0, "mie_blanco")
	await foto("estas_blanco")
	await responder(0, "mie_blanco_resp")
	await responder(0, "mie_se_va")
	await esperar(3.0)
	await foto("sergio_se_va")
	await hasta(func(): return d.fase == "mie_noche", 20.0)
	await esperar(2.5)


## 21:30. El auto de enfrente, la clienta, el cierre, el baúl y la pala.
func noche():
	await foto("solo")
	if not j.edificio.puertas.frente.abierta:
		await andar([Vector3(0, 0, -5.4)])
		await usar("frente")
		await esperar(1.0)
	await andar([Vector3(0, 0, -5.4), Vector3(0, 0, -2.9), Vector3(1.44, 0, -2.5)])
	mirar(Vector3(1.4, 1.4, 3.0))
	await hasta(func(): return j.acecho.estado == "banquina", 70.0)
	await andar([Vector3(0, 0, -2.9), Vector3(0, 0, -5.4), Vector3(9.6, 0, -5.4)])
	mirar(j.acecho.auto().position + Vector3.UP)
	await esperar(2.0)
	await foto("el_auto_de_enfrente")
	await hasta(func(): return j.acecho.mirado >= 20.0, 40.0)
	await esperar(1.5)
	await foto("hace_un_rato_que_esta_ahi")
	await andar([Vector3(2.0, 0, -15.0), Vector3(-5.0, 0, -19.5)])
	await esperar(2.0)
	mirar(j.acecho.auto().position + Vector3.UP)
	await foto("arranca_sin_luces")
	var colilla: Vector3 = j.acecho.lugar("auto_enfrente")
	await andar([colilla + Vector3(1.6, 0, 3.2), colilla + Vector3(.3, 0, 2.0)])
	mirar(colilla)
	await esperar(2.0)
	await foto("la_colilla")
	await andar([Vector3(-5.0, 0, -19.5), Vector3(-4.6, 0, -7.0), Vector3(0, 0, -5.4), Vector3(0, 0, -2.9)])
	await andar([Vector3(1.44, 0, -2.5)])
	mirar(Vector3(1.46, 1.46, -4.61))
	await hasta(func(): return d.paso == "clienta", 90.0)
	await hasta(func(): return j.culpa.activa() != "", 15.0)
	mirar(Dia.CLIENTA_VIENE[1] + Vector3.UP * 1.3)
	await esperar(2.0)
	await foto("llega_caminando")
	mirar(Vector3(1.46, 1.46, -4.61))
	await hasta(func(): return j.hud.texto.text == Copy.t("miercoles.clienta_pide"), 50.0)
	await foto("es_un_minuto")
	var puertas_antes := var_to_str(
		[j.edificio.puertas.bano.abierta, j.edificio.puertas.bano.trabada, j.utileria.canilla]
	)
	await responder(1, "mie_clienta")
	await esperar(2.2)
	await foto("ni_la_llave_espero")
	mirar(Vector3(1.46, 1.46, -4.61))
	await esperar(1.0)
	await foto("ya_doblo_la_esquina")
	await andar([Vector3(0, 0, -2.9), Vector3(0, 0, -5.4), Vector3(8.0, 0, -5.4), Vector3(11.2, 0, -5.4)])
	mirar(Dia.PASILLO[1] + Vector3(0, .05, -1.5))
	await esperar(1.0)
	await foto("pisadas_mojadas")
	await andar([Vector3(12.9, 0, -5.0), Vector3(12.9, 0, .5), Vector3(11.0, 0, .7)])
	mirar(Dia.PUERTA_BANO + Vector3(0, 1.1, -.7))
	await esperar(1.5)
	await foto("no_pudo_entrar")
	print(
		"  el baño: trabado=",
		j.edificio.puertas.bano.trabada,
		" llave=",
		j.utileria.llave,
		" igual que antes=",
		(
			puertas_antes
			== var_to_str([j.edificio.puertas.bano.abierta, j.edificio.puertas.bano.trabada, j.utileria.canilla])
		)
	)
	await hasta(func(): return d.paso == "cerrar", 15.0)
	await esperar(2.0)
	# La lista de cierre no se juega acá: queda hecha.
	for id in j.tareas.faltan_cierre():
		j.tareas._resolver_renglon(id)
	await hasta(func(): return d.paso == "baul", 10.0)
	await andar([Vector3(12.9, 0, .6)])
	var baul: Vector3 = j.cosas_nico._area_baul.global_position
	mirar(baul)
	await esperar(2.0)
	await foto("el_baul_entreabierto")
	await usar("baul")
	await esperar(1.5)
	mirar(j.cosas_nico.pala_cuerpo.global_position)
	await esperar(1.0)
	await foto("la_pala_del_abuelo")
	if j.blanco == j.cosas_nico.pala_cuerpo:
		await pulsar(KEY_E)
	else:
		forzadas += 1
		print("  FORZADA pala")
		j.objetos.agarrar(j.cosas_nico.pala_cuerpo)
	await hasta(func(): return d.paso == "tapar", 5.0)
	await foto("diez_minutos")
	# La linterna del Nokio (la grande quedó sin pilas).
	d.datos.nokio_luz = true
	await andar([Vector3(13.2, 0, 2.6), Vector3(13.2, 0, 6.2), Vector3(8.6, 0, 6.2), Vector3(6.1, 0, 8.9)])
	if not j.fondo.tranquera_abierta():
		await usar("fondo_tranquera", Fondo.TRANCA + 1.5)
		await esperar(1.0)
	await andar([Vector3(6.0, 0, 11.6), Fondo.SENDERO[1], Fondo.BIFURCACION])
	await foto("el_sendero_de_noche")
	await andar([Fondo.BIFURCACION + Vector3(.5, 0, 3.4), Fondo.TALA_CAIDO + Vector3(0, 0, -.9)])
	tecla(KEY_CTRL, true)
	await esperar(.8)
	await andar([Fondo.TALA_CAIDO, Fondo.TALA_CAIDO + Vector3(.2, 0, 1.7)], false, true)
	tecla(KEY_CTRL, false)
	await andar([Vector3(-6.2, 0, 40.0), Fondo.TIERRA + Vector3(-.5, 0, -1.6)])
	mirar(Fondo.TIERRA + Vector3.UP * .2)
	await esperar(1.0)
	await foto("la_tierra_escarbada")
	for palada in Fondo.PALADAS:
		await usar("fondo_tierra")
		await esperar(1.2)
	await foto("tres_paladas")
	await andar([Vector3(-6.2, 0, 40.0), Fondo.TALA_CAIDO + Vector3(.2, 0, 1.2)])
	tecla(KEY_CTRL, true)
	await esperar(.8)
	await andar([Fondo.TALA_CAIDO, Fondo.TALA_CAIDO + Vector3(-.2, 0, -1.7)], false, true)
	tecla(KEY_CTRL, false)
	await andar([Fondo.BIFURCACION, Fondo.SENDERO[1], Vector3(6.0, 0, 12.4)])
	await hasta(func(): return d.datos.get("mie_flash", false), 6.0)
	await foto("eso_fue_un_flash")
	await andar([Vector3(6.0, 0, 11.4), Vector3(6.1, 0, 8.6), Vector3(8.6, 0, 6.2), Vector3(13.2, 0, 6.2)])
	await andar([Vector3(13.2, 0, 2.6), Vector3(12.9, 0, .6)])
	await usar("baul")
	await hasta(func(): return j.ui.modo == "corte", 12.0)
	await hasta(func(): return j.ui.relato_listo, 60.0)
	await foto("lo_que_piensa_nico")


## Otra ventana que toma el foco pausa el juego (turno.gd): el recorrido lo despausa en cada cuadro en vez de
## quedarse colgado esperando un reloj que no corre.
func _despausar():
	if j and j.pausa:
		j.poner_pausa(false)
