extends SceneTree
## QA adversarial: romper el mundo a propósito no tiene que romper la ficción ni trabar la noche.
## Sondas de trabas en el clímax (quedarse quieto o escondido en cada etapa), apilar cosas para trepar,
## revolear objetos contra los bordes de las afueras, el camión y el Renault encima de Nico, pausa, Esc,
## celular y F11 en medio de gestos, puertas, charlas y la escucha de las 03:29, tareas a medias cuando
## cambia la etapa, el duplicado del vale, la ronda del hombre y los controles cambiados en pleno juego.
## Se ejecuta con --headless --fixed-fps 30 --script res://pruebas/prueba_romper.gd
const Escenas = preload("res://escenas_dev.gd")
var fallos := 0
var j
var h
var o
var ajustes := "user://prueba_romper_ajustes_%d.cfg" % OS.get_process_id()


func _initialize():
	set_meta(&"tn_archivo_ajustes", ajustes)
	set_meta(&"tn_partida", "user://prueba_romper_%d.cfg" % OS.get_process_id())
	set_meta(&"tn_ritmo", "user://prueba_romper_ritmo_%d.csv" % OS.get_process_id())
	call_deferred("ejecutar")


func revisar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle, "  etapa=", h.etapa if h else "", "  menú=", j.ui.modo if j else "")


func escena(id: String) -> int:
	for i in Escenas.ESCENAS.size():
		if Escenas.ESCENAS[i][0] == id:
			return i
	return -1


func saltar(id: String, alarma := true):
	if j.pausa:
		j.poner_pausa(false)
	if j.lectura != "":
		j.cerrar()
	Escenas.iniciar(j, escena(id), alarma, false)
	await cuadros(2)


func cuadros(n: int):
	for i in n:
		await physics_frame


func tecla(k: int, apretada := true):
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = apretada
	j._input(e)


## Deja pasar `segundos` de juego sin tocar nada (el director corre solo y además se lo apura).
## Para antes si `hasta` da true.
func esperar(segundos: float, hasta := Callable()) -> float:
	var t := 0.0
	while t < segundos:
		if hasta.is_valid() and hasta.call():
			break
		await physics_frame
		var paso: float = Engine.time_scale / float(Engine.physics_ticks_per_second)
		h.avanzar(.25)
		t += paso + .25
	return t


func ir(p: Vector3):
	j.nico.position = p + Vector3.UP * .02
	j.nico.velocity = Vector3.ZERO


func mirar_a(p: Vector3):
	var rumbo: Vector3 = p - j.nico.cam.global_position
	j.nico.rotation.y = atan2(-rumbo.x, -rumbo.z)
	j.nico.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)


func objeto(id: String) -> RigidBody3D:
	for b in o.lista:
		if b.get_meta("id") == id:
			return b
	return null


## Donde el jugador puede alcanzar algo: caminable, sin caer del mapa y por debajo de los techos.
func alcanzable(b: RigidBody3D) -> bool:
	var p := b.global_position
	if p.y < -1.0 or p.y > 3.3:
		return false
	return j.afueras == null or j.afueras.dentro(p)


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	h = j.historia
	o = j.objetos
	Engine.time_scale = 4.0

	await trabas()
	await apilar()
	await revolear()
	await vehiculos()
	await interrumpir()
	await tareas_a_medias()
	await charlas()
	await controles()

	Engine.time_scale = 1.0
	for f in [ajustes, get_meta(&"tn_partida"), get_meta(&"tn_ritmo")]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	await j.apagar_audio_de_prueba()
	print("ROMPER | fallos %d" % fallos)
	quit(1 if fallos else 0)


# --- 1. Trabas del clímax: sin hacer nada, la noche sigue -------------------------------------------


func trabas():
	print("  trabas")
	# 03:27, «¿Quién era?»: con salto F1 a la duda y 300 s quieto, a las 03:29 sigue la historia.
	await saltar("duda")
	var t := await esperar(300.0, func(): return h.etapa not in ["duda"])
	revisar(h.etapa in ["espera", "alarma", "golpes"], "la duda sigue sola (%.0f s): %s" % [t, h.etapa])
	revisar(t <= h.DUDA_RED + 5.0, "el hombre se cansa a los %.0f s" % t)
	await esperar(60.0, func(): return h.etapa != "espera")
	revisar(h.etapa in ["alarma", "golpes"], "después de la duda llega la alarma: " + h.etapa)
	revisar(j.hud.reloj.text >= "03:29", "la hora llega a las 03:29: " + j.hud.reloj.text)

	# Escondido en el depósito, se cansa antes.
	await saltar("duda")
	ir(Vector3(6.2, 0, 3.6))
	t = await esperar(120.0, func(): return h.etapa != "duda")
	revisar(h.etapa == "espera" and t < h.DUDA_ESCONDIDO + 6.0, "escondido en el depósito, sigue a los %.0f s" % t)
	revisar(h.reloj < 30.0 and j.hud.reloj.text == "03:29", "a las 03:29")

	# El arqueo no espera para siempre: aclara solo.
	await saltar("arqueo")
	t = await esperar(300.0, func(): return h.etapa == "fin")
	revisar(h.etapa == "fin" and h.final_nombre != "", "el arqueo termina solo (%.0f s)" % t)
	await esperar(80.0, func(): return j.ui.modo == "final")
	revisar(j.ui.modo == "final", "los carteles del final llegan a la pantalla de cierre")

	# Las otras etapas que esperan a Nico.
	for caso in [
		["visita", ["llamada", "perdida", "duda", "espera", "alarma", "golpes", "arqueo"]],
		["perdida", ["duda", "espera", "alarma", "golpes", "arqueo"]],
		["golpes", ["arqueo", "fin"]]
	]:
		await saltar(caso[0])
		ir(Vector3(6.2, 0, 3.6))
		t = await esperar(300.0, func(): return h.etapa != caso[0])
		revisar(h.etapa in caso[1], "%s no se traba quieto (%.0f s): %s" % [caso[0], t, h.etapa])

	# Mariana adentro y la chapa abierta: si Nico no cierra, cierra ella; si no le habla, le habla ella.
	await saltar("golpes")
	ir(Vector3(6.2, 0, 3.6))
	h.responder_puerta()
	await esperar(240.0, func(): return h.etapa != "entrada")
	revisar(h.etapa == "refugio" and not j.edificio.puertas.servicio.abierta, "la chapa se cierra sola: " + h.etapa)
	ir(Vector3(6.2, 0, 3.6))
	await esperar(200.0, func(): return j.ui.modo == "dialogo")
	revisar(j.ui.modo == "dialogo" and h.pendiente == "protegida", "Mariana le habla a Nico: " + h.pendiente)
	h.responder(0)
	h.responder(0)
	revisar(h.etapa == "ayuda", "después de la charla, la ayuda")


# --- 2. Apilar para trepar ----------------------------------------------------------------------------


func apilar():
	print("  apilar")
	await saltar("tareas")
	revisar(j.nico.collision_mask & o.CAPA == 0, "Nico no se apoya en lo suelto (máscara %d)" % j.nico.collision_mask)
	# Balde, conos y cajas en torre contra la columna de la marquesina y contra la pared del shop.
	for base in [Vector3(-.2, 0, -10.6), Vector3(4.8, 0, -4.3)]:
		var altura := 0.0
		for id in ["balde", "escoba"]:
			var b := objeto(id)
			if b:
				b.global_position = base + Vector3.UP * (altura + .2)
				altura += .4
		for b in o.lista:
			if str(b.get_meta("id")).begins_with("cono") and altura < 2.4:
				b.global_position = base + Vector3.UP * (altura + .25)
				b.linear_velocity = Vector3.ZERO
				altura += .5
		ir(base + Vector3(0, 0, .8))
		mirar_a(base + Vector3(0, 1.0, 0))
		var arriba := 0.0
		var e := InputEventKey.new()
		e.physical_keycode = j.nico.teclas[0]
		e.pressed = true
		Input.parse_input_event(e)
		for k in 60:
			await physics_frame
			j.nico.caminar(1.0 / 30.0)
			arriba = maxf(arriba, j.nico.position.y)
		e.pressed = false
		Input.parse_input_event(e)
		revisar(arriba < .3, "Nico no trepa la pila en %s (y=%.2f)" % [base, arriba])
	for b in o.lista:
		o.reponer(b)


# --- 3. Revolear contra los bordes ---------------------------------------------------------------------


func revolear():
	print("  revolear")
	await saltar("tareas")
	# [dónde se para Nico, hacia dónde revolea]. Alambrado del campo, borde de la ruta, banquina,
	# borde del pueblo y el costado del playón.
	var tiros := [
		[Vector3(0, 0, -73.6), Vector3(0, 2.6, -80)],
		[Vector3(148.6, 0, -24), Vector3(156, 2.6, -24)],
		[Vector3(20, 0, -27.8), Vector3(20, 2.6, -40)],
		[Vector3(128.6, 0, 60), Vector3(136, 2.6, 60)],
		[Vector3(-93.6, 0, -50), Vector3(-100, 2.6, -50)],
		[Vector3(19.0, 0, 30), Vector3(10, 2.6, 30)],
		[Vector3(-16.5, 0, -5), Vector3(-24, 2.6, -5)],
	]
	var cosas := ["balde", "escoba"]
	for b in o.lista:
		if str(b.get_meta("id")) in ["trapeador", "varilla", "rejilla"] or str(b.get_meta("id")).begins_with("lata"):
			cosas.append(str(b.get_meta("id")))
	for tiro in tiros:
		for id in cosas.slice(0, 4):
			var b := objeto(id)
			if not b:
				continue
			o.reponer(b)
			ir(tiro[0])
			await cuadros(2)
			o.agarrar(b)
			mirar_a(tiro[1])
			o.carga = .8
			o.tirar()
			for k in 300:
				await physics_frame
				if b.sleeping or not b.visible or b.freeze:
					break
			await cuadros(30)
			var lejos: float = Vector2(b.global_position.x - tiro[0].x, b.global_position.z - tiro[0].z).length()
			var rescatado: bool = b.global_transform.origin.distance_to(o._inicio[b].origin) < .05
			revisar(lejos > 1.5 or rescatado, "%s se revoleó desde %s (%.1f m)" % [id, tiro[0], lejos])
			if OS.get_cmdline_user_args().has("--detalle"):
				print("    %s desde %s -> %s %s" % [id, tiro[0], b.global_position, "rescatado" if rescatado else ""])
			revisar(
				alcanzable(b), "%s revoleado desde %s se puede volver a agarrar: %s" % [id, tiro[0], b.global_position]
			)
			o.reponer(b)
	revisar(o.mano == null, "las manos quedan libres")
	# Ningún objeto arranca fuera de lo caminable: si no, el rescate lo devolvería para siempre al mismo lugar.
	for b in o.lista:
		revisar(j.afueras == null or j.afueras.dentro(o._inicio[b].origin), "%s arranca a mano" % b.get_meta("id"))
	# Lo que pasa por arriba de la pared invisible y queda justo del otro lado del alambrado, en el borde
	# del piso de las afueras: no se alcanza desde ningún lado, tiene que volver.
	for p in [Vector3(0, .4, -75.8), Vector3(150.8, .4, -24), Vector3(130.8, .4, 60), Vector3(-95.8, .4, -50)]:
		var b := objeto("balde")
		o.reponer(b)
		b.global_position = p
		b.linear_velocity = Vector3.ZERO
		await cuadros(150)
		revisar(alcanzable(b), "el balde caído detrás del borde %s vuelve: %s" % [p, b.global_position])
		o.reponer(b)


# --- 4. El camión y el Renault encima de Nico ----------------------------------------------------------


func vehiculos():
	print("  vehículos")
	await saltar("tareas")
	var af = j.afueras
	if af == null:
		return
	var tr: AudioStreamPlayer3D = j.sonido._truck
	for z in [-21.2, -23.0, -25.0]:
		tr.stop()
		ir(Vector3(20, 0, z))
		tr.global_position.x = 20.0 - 30.0
		tr.play()
		var peor := INF
		for i in 30 * 6:
			await physics_frame
			j.nico.caminar(1.0 / 30.0)
			var n: Vector3 = j.nico.position
			revisar(is_finite(n.x) and n.y > -.3 and n.y < .6, "el camión no tira a Nico fuera del piso: %s" % n)
			revisar(af.dentro(n), "el camión no saca a Nico del mapa: %s" % n)
			if tr.global_position.x > 40.0:
				break
			peor = minf(peor, n.distance_to(Vector3(20, 0, z)))
		tr.stop()
	# El Renault que vuelve a las 03:17 con Nico parado en su lugar de estacionar.
	var pl = j.playa
	pl.estacionar("ruta")
	ir(h.CONDUCTOR)
	pl.trasladar("dos")
	var cerca := INF
	for i in 30 * 12:
		await physics_frame
		cerca = minf(cerca, pl.coche.global_position.distance_to(j.nico.position))
		if i == 30 * 6:
			# Nico se corre: el auto termina de estacionar.
			ir(Vector3(1.0, 0, -6.0))
		if not pl.moviendo and i > 30 * 6:
			break
	revisar(cerca > 1.2, "el Renault no le pasa por encima a Nico (%.2f m)" % cerca)
	revisar(not pl.moviendo and pl._estado == "dos", "el Renault termina de estacionar cuando Nico se corre")


# --- 5. Interrupciones: pausa, Esc, celular y F11 en medio de algo -------------------------------------


func pausar_y_volver(n := 20):
	tecla(KEY_ESCAPE)
	await cuadros(n)
	revisar(j.pausa, "Esc pausa")
	tecla(KEY_ESCAPE)
	await cuadros(2)
	revisar(not j.pausa, "Esc vuelve")


func interrumpir():
	print("  interrumpir")
	# Un gesto de Sergio a medias.
	await saltar("relevo")
	j.gente.gesto("sergio", "manos")
	await cuadros(3)
	await pausar_y_volver()
	tecla(KEY_F11)
	await cuadros(3)
	tecla(KEY_F11)
	await esperar(15.0, func(): return h.tramo >= 1)
	revisar(h.etapa == "relevo", "el relevo sigue después del gesto interrumpido")

	# Una puerta a medio abrir.
	await saltar("tareas")
	ir(Vector3(0, 0, -1.5))
	var puerta: Dictionary = j.edificio.puertas.frente
	var antes: bool = puerta.abierta
	j.accion_puerta("frente")
	await cuadros(3)
	j.poner_pausa(true)
	await cuadros(40)
	j.poner_pausa(false)
	await esperar(3.0, func(): return not puerta.moviendo)
	revisar(not puerta.moviendo and puerta.abierta != antes, "la puerta termina de moverse después de la pausa")
	var lleno: float = puerta.destino if puerta.abierta else 0.0
	revisar(absf(puerta.hoja.position.x - lleno) < .01, "la hoja queda donde dice la puerta")

	# La escucha de las 03:29: pausa, celular y F11 en el silencio; la alarma suena igual a las 03:30.
	await saltar("espera")
	revisar(j.sonido.get("_espera") == true, "la escucha antes de la alarma")
	await esperar(8.0)
	await pausar_y_volver()
	tecla(KEY_C)
	await cuadros(2)
	revisar(j.ui.modo == "celular", "el celular abre en la escucha")
	tecla(KEY_ESCAPE)
	await cuadros(2)
	revisar(j.ui.modo == "", "el celular se cierra")
	tecla(KEY_F11)
	await cuadros(2)
	tecla(KEY_F11)
	await esperar(30.0, func(): return h.etapa != "espera")
	revisar(h.etapa == "alarma" and h.tocando, "la alarma suena después de la escucha interrumpida")
	revisar(j.sonido.get("_espera") == false, "la escucha termina con la alarma")
	# Silenciarla apenas suena: él igual la escuchó.
	tecla(KEY_C)
	await cuadros(2)
	revisar(not h.tocando and h.sono, "silenciar la alarma enseguida")
	await esperar(20.0, func(): return h.etapa != "alarma")
	revisar(h.etapa == "golpes", "los golpes llegan con la alarma silenciada")

	# La cámara de charla: pausa, celular y F11 con Mariana hablando.
	await saltar("saludo")
	h.accion("mariana")
	revisar(j.ui.modo == "dialogo", "charla con Mariana")
	await cuadros(10)
	await pausar_y_volver()
	tecla(KEY_C)
	tecla(KEY_F11)
	tecla(KEY_F11)
	await cuadros(5)
	revisar(j.ui.modo == "dialogo", "la charla sigue después de la pausa")
	h.responder(0)
	h.responder(0)
	await esperar(3.0)
	revisar(h.etapa == "importe" and not j.conversacion.activo, "la cámara de charla vuelve a Nico")
	revisar(j.nico.cam.current, "la cámara de Nico queda activa")

	# La portada: elegir empezar con el título andando y pausar enseguida.
	h.activo = false
	j.ui.limpiar()
	h.portada()
	await cuadros(20)
	h.responder(j.ui.opciones.find("Empezar la historia"))
	tecla(KEY_ESCAPE)
	await cuadros(10)
	if j.pausa:
		tecla(KEY_ESCAPE)
	await cuadros(5)
	revisar(not j.titulo.activo and j.nico.cam.current, "la transición del título no deja la cámara del título")
	revisar(h.etapa == "intro", "la historia arranca aunque se pause en la transición")


# --- 6. Tareas a medias cuando cambia la etapa ----------------------------------------------------------


func tareas_a_medias():
	print("  tareas a medias")
	# La bolsa de basura en la mano cuando llega Mariana: la noche no la espera para siempre.
	await saltar("relevo")
	h.cambio("turno")
	j.tareas.dar_por_hechas(["basura", "trapear", "reponer"])
	var bolsa: RigidBody3D = null
	for b in o.lista:
		if b.has_meta("pose") or b.get_meta("id") == "balde":
			bolsa = b
			break
	o.agarrar(bolsa)
	var t := await esperar(800.0, func(): return h.etapa != "turno")
	revisar(h.etapa == "llega", "Mariana llega con algo en la mano de Nico (%.0f s)" % t)
	await esperar(60.0, func(): return h.etapa == "saludo")
	h.accion("mariana")
	revisar(j.ui.modo == "dialogo", "se le puede hablar con algo en la mano")
	h.responder(0)
	h.responder(0)
	o.soltar(false)
	o.reponer(bolsa)

	# El trapeador soltado en el vano de la chapa cuando el viento la corre.
	await saltar("favor")
	# El panel no limpia lo que dejó sonar la alarma de una sonda anterior.
	h.programada = false
	h.sono = false
	h.celular()
	for c in ["0", "3", "3", "0", "OK"]:
		h.teclear(c)
	h.responder(0)
	revisar(h.etapa == "descanso", "descanso")
	Escenas.abrir(j, "servicio")
	var trapeador := objeto("trapeador")
	var chapa: Dictionary = j.edificio.puertas.servicio
	if trapeador:
		o.reponer(trapeador)
		trapeador.global_position = Vector3(8.55, .4, 2.0)
		trapeador.sleeping = false
	ir(Vector3(6.2, 0, 3.6))
	await esperar(400.0, func(): return h.etapa != "descanso")
	revisar(h.etapa in ["ruben", "envases"], "Rubén golpea aunque el trapeador haya quedado en el vano: " + h.etapa)
	if trapeador:
		var local: Vector3 = chapa.base.to_local(trapeador.global_position)
		revisar(
			chapa.abierta or absf(local.z) > .05 or local.x > chapa.ancho,
			"la chapa no se cierra sobre el trapeador: %s" % local
		)
		revisar(alcanzable(trapeador), "el trapeador queda a mano: %s" % trapeador.global_position)
	# Rubén con el balde en la mano de Nico: se le abre, se le habla y se va.
	var balde := objeto("balde")
	o.reponer(balde)
	ir(Vector3(6.4, 0, 3.6))
	o.agarrar(balde)
	if h.etapa == "ruben":
		h.accion("servicio")
	await esperar(3.0)
	h.accion("ruben")
	revisar(j.ui.modo == "dialogo" and h.pendiente == "envases", "Rubén habla con el balde en la mano de Nico")
	h.responder(0)
	revisar(h.etapa == "tareas", "Rubén se va y sigue la lista")
	o.soltar(false)
	o.reponer(balde)

	# La caja de la reposición en la mano al cierre: cruza las 03:12 sin Nico y vuelve a su lugar.
	await saltar("cierre")
	var caja: RigidBody3D = null
	for b in o.lista:
		if b.has_meta("pose") and not b.get_meta("id") in ["trapeador", "escoba", "varilla"]:
			caja = b
	if caja == null:
		caja = objeto("balde")
	o.agarrar(caja)
	ir(Vector3(-.16, 0, 3.45))
	j.accion_puerta("servicio")
	j.accion_puerta("frente")
	await esperar(2.0)
	revisar(not h.abierta("servicio") and not h.abierta("frente"), "las puertas se cierran con algo en la mano")
	ir(Vector3(-3.2, 0, 3.65))
	h.accion("cafe")
	revisar(h.etapa == "salto", "el café con algo en la mano")
	await esperar(20.0, func(): return h.etapa == "partida")
	revisar(h.etapa == "partida" and o.mano == null, "a las 03:12 Nico tiene las manos libres")
	revisar(alcanzable(caja), "lo que tenía en la mano queda a mano: %s" % caja.global_position)


# --- 7. El duplicado del vale y la ronda del hombre, interrumpidos ---------------------------------------


func charlas():
	print("  charlas")
	await saltar("duda")
	h.accion("ventana")
	revisar(h.pendiente == "duda", "el hombre pregunta quién era")
	h.responder(1)
	revisar(h.pendiente == "duplicado" and h.anuncie_relevo, "pide el duplicado")
	await pausar_y_volver()
	tecla(KEY_C)
	revisar(j.ui.modo == "dialogo", "el celular no corta la charla del duplicado")
	h.responder(1)
	revisar(h.protegi_vale and h.pendiente == "insiste", "Nico protege el vale")
	h.responder(0)
	h.responder(0)
	revisar(h.etapa == "espera", "el duplicado termina en la espera")

	# La ronda: el hombre deja el termo, se pega al paño y vuelve. Nico pausa, se va y pregunta.
	await saltar("visita")
	h.accion("ventana")
	h.responder(0)
	h.responder(0)
	revisar(h.etapa == "agua", "agua")
	h.accion("cafe")
	revisar(h.etapa == "termo", "termo")
	h.accion("ventana")
	h.responder(0)
	revisar(h.tramo == 1, "empieza la ronda")
	await esperar(10.0)
	await pausar_y_volver()
	ir(Vector3(6.2, 0, 3.6))
	await esperar(30.0, func(): return h.tramo >= 3)
	ir(Vector3(-1.44, 0, -2.46))
	h.accion("ventana")
	if j.ui.modo == "dialogo":
		h.responder(1)
		revisar(h.pendiente == "ronda_encargado", "contesta por el encargado")
		h.responder(0)
	await esperar(120.0, func(): return h.etapa != "termo")
	revisar(h.etapa == "llamada", "la ronda termina en la llamada: " + h.etapa)


# --- 8. Controles cambiados en pleno juego ----------------------------------------------------------------


func controles():
	print("  controles")
	await saltar("tareas")
	var a = j.ajustes
	a.valores.teclas = [KEY_I, KEY_J, KEY_K, KEY_L]
	a.cambiar("movimiento", a.PERSONAL)
	revisar(j.nico.teclas == [KEY_I, KEY_J, KEY_K, KEY_L], "las teclas nuevas llegan a Nico")
	ir(Vector3(0, 0, 1.0))
	j.nico.rotation.y = 0.0
	var e := InputEventKey.new()
	e.physical_keycode = KEY_I
	e.pressed = true
	Input.parse_input_event(e)
	for k in 30:
		await physics_frame
		j.nico.caminar(1.0 / 30.0)
	e.pressed = false
	Input.parse_input_event(e)
	for k in 10:
		await physics_frame
		j.nico.caminar(1.0 / 30.0)
	revisar(j.nico.position.z < .6, "Nico camina con la tecla nueva: %s" % j.nico.position)
	var w := InputEventKey.new()
	w.physical_keycode = KEY_W
	w.pressed = true
	Input.parse_input_event(w)
	var antes: Vector3 = j.nico.position
	for k in 20:
		await physics_frame
		j.nico.caminar(1.0 / 30.0)
	w.pressed = false
	Input.parse_input_event(w)
	revisar(j.nico.position.distance_to(antes) < .05, "la W vieja ya no lo mueve")
	a.cambiar("movimiento", "WASD")
