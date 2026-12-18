extends SceneTree
## De la ventanilla a la planilla y de vuelta a la camioneta, con la puerta real.
const Actores = preload("res://desvio_actores.gd")
const DT := 1. / 30.
var j
var elenco
var a
var fallos := 0
var caso := ""
var pie: Vector3
var libre: bool


func _initialize():
	# Prueba de El Desvío: fija su campaña mientras conviven los dos directores.
	set_meta(&"tn_campana", "desvio")
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://asedio_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("probar")


func ver(ok: bool, texto: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", caso, " ", texto, " ", a.estado, " ", elenco.estado)


func paso():
	j.gente._process(DT)
	elenco._process(DT)
	var punto: Vector3 = j.gente.posicion("hombre")
	if punto.distance_to(pie) > .14:
		if libre and not j.gente._pisable(pie, punto):
			print("Colisión ", caso, " ", pie, " -> ", punto, " ", a.estado)
			libre = false
		pie = punto


func tirar_lata():
	var o = j.objetos
	var lata = o.nuevo(
		"lata_de_prueba", "lata", Vector3(-2.72, .8, -2.48), "lata", Vector3(.035, .12, .035), "#aa1111", .1, "lata"
	)
	j.nico.rotation.y = -PI / 2.
	j.nico.cam.rotation.x = -.33
	o.agarrar(lata)
	o.carga = .74
	o.tirar()
	ver(not a.distraido, "el lanzamiento no se oye desde el depósito")
	for i in 70:
		await physics_frame
		if a.distraido:
			break
	ver(a.distraido and a._sonido.x > -1. and a._sonido.z < -1.8, "reaccionó donde cayó la lata")
	j.nico.rotation.y = 0.
	j.nico.cam.rotation.x = 0.


func recorrer(nombre: String, abierta: bool, esperado: String):
	caso = nombre
	j.nico.position = Vector3(-2., 0, -2.47)
	j.nico.velocity = Vector3.ZERO
	j.nico.cam.position.y = j.nico.altura
	if abierta != j.edificio.puertas.servicio.abierta:
		j.accion_puerta("servicio")
		await create_timer(.7).timeout
	elenco.fase("decision", true)
	libre = true
	pie = j.gente.posicion("hombre")
	elenco.presionar()
	for i in 125:
		paso()
	elenco.rodear()
	for i in 400:
		paso()
		if elenco.en_lateral:
			break
	ver(elenco.en_lateral, "llegada a la puerta de servicio")
	if caso in ["visto", "corta"] or (caso == "viajero" and abierta):
		j.nico.position = Vector3(6.7, 0, 3.4)
	if caso == "pasos":
		j.nico.position = Vector3(3.3, 0, -.8)
		j.nico.velocity = Vector3(3., 0., 0.)
	var tecla := InputEventKey.new()
	tecla.physical_keycode = KEY_CTRL
	tecla.keycode = KEY_CTRL
	if caso in ["oculto", "lata", "deposito", "desvio", "de_pie"]:
		j.nico.position = Vector3(-3.35, 0, -2.48 if caso == "lata" else -.53)
		tecla.pressed = caso != "de_pie"
		Input.parse_input_event(tecla.duplicate())
		Input.flush_buffered_events()
	var lanzo := false
	var reviso := false
	var detras := false
	var frente := false
	var agachado := false
	var entro := false
	var segundos := 0.
	var resultado := ""
	for i in 1100:
		paso()
		segundos += DT
		resultado = a.avanzar(
			DT,
			caso == "cerrojo",
			(
				(caso == "telefono" and segundos > 4.)
				or (caso == "tarde" and a._robo)
				or (caso == "corta" and a.encaro)
				or (caso == "vuelta" and a.estado == "busca")
			),
			caso == "patrulla",
			caso in ["viajero", "desvio", "testigo"]
		)
		if caso in ["oculto", "lata", "deposito", "desvio"]:
			j.nico.caminar(DT)
			agachado = agachado or j.nico.cam.position.y < 1.1
		if caso == "lata" and a.estado == "escucha" and not lanzo:
			lanzo = true
			await tirar_lata()
		if caso in ["deposito", "desvio"] and a.estado == "escucha" and not a.distraido:
			j.objetos._reaccion(j.nico.position, 2.5)
			ver(not a.distraido, "soltar no delata el escondite")
			var impacto := Vector3(7, .05, 2) if caso == "deposito" else Vector3(1, .05, -2.5)
			j.objetos._reaccion(impacto, 4.85)
			j.objetos._reaccion(Vector3(0, 0, 0), 3.5)
			ver(a.distraido and a._sonido == impacto, "el rebote no reemplaza el primer ruido")
		if a.estado == "mira":
			reviso = true
			detras = pie.x > 6.5
			frente = pie.z < -2.
		entro = entro or a.dentro
		if j.edificio.puertas.servicio.moviendo:
			await create_timer(.7).timeout
		if resultado != "":
			break
	tecla.pressed = false
	Input.parse_input_event(tecla.duplicate())
	Input.flush_buffered_events()
	print(nombre, " ", snappedf(segundos, .01), "s ", resultado, " vio ", a.detectado, " oyó ", a.escucho)
	ver(resultado == esperado, "resultado")
	ver(not abierta or segundos < 35., "el robo no se estanca")
	ver(a.avanzar(DT, false, false, true, true) == resultado, "mantiene resultado si hay una lectura")
	ver(entro == (caso != "cerrojo"), "cruza la hoja sólo si la puerta quedó sin traba")
	ver(a._hoja.visible == (resultado == "salvo"), "las hojas quedan donde corresponde")
	if caso == "visto":
		ver(a.detectado and a.encaro, "encara a Nico al entrar")
	if caso == "pasos":
		ver(a.escucho, "oye los pasos")
	if caso == "de_pie":
		ver(a.detectado, "ve a Nico de pie en el mismo punto")
	if caso == "oculto":
		j.nico.caminar(DT)
		ver(agachado and not j.nico.agachado, "se agacha y recupera altura")
		ver(reviso and not a.detectado and not a.encaro, "la góndola tapa a Nico mientras registra el salón")
	if caso == "lata":
		ver(frente and segundos > 23., "sigue el ruido hacia el frente y demora el robo")
	if caso == "deposito":
		ver(detras, "vuelve a buscar el ruido en el depósito")
	if caso == "cerrojo":
		ver(not j.edificio.puertas.servicio.abierta, "la traba aguanta")
	if caso == "forzar":
		ver(j.edificio.puertas.servicio.abierta and segundos > 6.2, "fuerza la puerta si nadie actúa")
	elenco.fase("salida")
	var salida := 0.
	for i in 1100:
		salida += DT
		paso()
		if elenco.estado == "sube":
			break
	ver(libre and not a.dentro and elenco.estado == "sube", "vuelve hasta la camioneta")
	for i in 650:
		salida += DT
		paso()
		if not elenco.auto_actual:
			break
	ver(elenco.estado == "" and not a.dentro, "sale del playón")
	ver(salida < 18., "retirada corta, demoró %.2f s" % salida)
	elenco.fase("amanecer")
	ver(not j.objetos.impacto_en_el_shop.has_connections(), "deja de escuchar al salir")
	ver(a._hoja.visible and not a._objeto.visible, "parte de la mañana disponible")


func probar_postura():
	var tecla := InputEventKey.new()
	tecla.physical_keycode = j.nico.tecla_agacharse()
	tecla.keycode = tecla.physical_keycode
	tecla.pressed = true
	Input.parse_input_event(tecla.duplicate())
	Input.flush_buffered_events()
	for i in 18:
		j.nico.caminar(DT)
	ver(j.nico.agachado and j.nico.cam.position.y < 1.1, "se agacha antes del asedio")
	j.nico.sentado = true
	j.nico.caminar(DT)
	ver(not j.nico.agachado, "respeta la silla")
	j.nico.sentado = false
	j.nico.subiendo_bici = true
	j.nico.caminar(DT)
	ver(not j.nico.agachado, "respeta el acceso a la bici")
	j.nico.subiendo_bici = false
	tecla.pressed = false
	Input.parse_input_event(tecla.duplicate())
	Input.flush_buffered_events()
	j.nico.inicio()


func probar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	j.prueba = true
	j.historia.jugar()
	j.poner_pausa(false)
	elenco = Actores.new()
	j.mundo.add_child(elenco)
	elenco.montar(j)
	a = elenco.asedio
	elenco.set_process(false)
	j.gente.set_process(false)
	probar_postura()
	await recorrer("abierta", true, "robo")
	await recorrer("forzar", false, "robo")
	await recorrer("cerrojo", false, "salvo")
	await recorrer("telefono", true, "salvo")
	await recorrer("patrulla", false, "salvo")
	await recorrer("viajero", false, "salvo")
	await recorrer("viajero", true, "robo")
	await recorrer("tarde", true, "robo")
	await recorrer("visto", true, "robo")
	await recorrer("corta", true, "salvo")
	await recorrer("vuelta", true, "salvo")
	await recorrer("testigo", true, "salvo")
	await recorrer("pasos", true, "robo")
	j.nico.acciones.correr = KEY_CTRL
	ver(j.nico.tecla_agacharse() == KEY_V, "respeta Ctrl reasignado")
	j.nico.acciones.correr = KEY_SHIFT
	await recorrer("de_pie", true, "robo")
	await recorrer("oculto", true, "robo")
	await recorrer("lata", true, "robo")
	await recorrer("deposito", true, "robo")
	await recorrer("desvio", true, "salvo")
	print("ASEDIO | fallos ", fallos)
	await j.apagar_audio_de_prueba()
	quit(int(fallos > 0))
