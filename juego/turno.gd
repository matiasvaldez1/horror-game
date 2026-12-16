extends Node
const Copy = preload("res://copy.gd")

const Taller = preload("res://taller.gd")
const Marca = preload("res://marca.gd")
## Capas de dibujo por habitación (número de capa, de 1 a 20): lo de adentro de la gomería, el baño y el
## depósito. La cámara que dibuja la vista apaga la capa cuando está donde las paredes lo tapan entero
## (habitaciones()). La 13 a la 17 las usa personas.gd para la luz de las caras.
const CAPA_GOMERIA := 20
const CAPA_BANO := 19
const CAPA_DEPOSITO := 18
## Lo que entra en el baño y en el depósito: cajas apenas metidas adentro de las paredes, así las paredes
## (que también se ven desde afuera) y las mallas fundidas por celda quedan en la capa de siempre.
const BANO := Rect2(9.15, -3.85, 2.7, 2.7)
const DEPOSITO := Rect2(5.1, .15, 3.3, 4.7)
## Un clic más corto que esto, con algo en la mano y un [E] a la vista, usa en vez de revolear.
const CLIC_CORTO := .15
var g := Taller.new()
var edificio = preload("res://edificio.gd").new()
var registro = preload("res://registro.gd").new()
var circuito = preload("res://circuito.gd").new()
var vecinos = preload("res://vecinos.gd").new()
var paseo = preload("res://paseo.gd").new()
var descanso = preload("res://descanso.gd").new()
var local = preload("res://interior.gd").new()
var playa = preload("res://playa.gd").new()
var nico = preload("res://nico.gd").new()
var sonido = preload("res://audio.gd").new()
var vista := SubViewport.new()
## La vista 3D escalada en la ventana.
var pantalla: TextureRect
var mundo := Node3D.new()
var hud = preload("res://hud.gd").new()
var desvio = preload("res://desvio.gd").new()
var historia = preload("res://episodio.gd").new()
var ui = preload("res://pantallas.gd").new()
var gente = preload("res://personas.gd").new()
var ajustes = preload("res://ajustes.gd").new()
var objetos = preload("res://objetos.gd").new()
var mate = preload("res://mate.gd").new()
var tareas = preload("res://tareas.gd").new()
var mostrador = preload("res://mostrador.gd").new()
var conversacion = preload("res://conversacion.gd").new()
var titulo = preload("res://titulo.gd").new()
## Fundidos entre tramos y la cámara de los últimos cinco minutos (direccion.gd); el plano antes de los
## carteles de cada final (plano_final.gd).
var direccion = preload("res://direccion.gd").new()
var plano_final = preload("res://plano_final.gd").new()
var gomeria = preload("res://gomeria.gd").new()
var clima = preload("res://clima.gd").new()
var perro = preload("res://perro.gd").new()
var utileria = preload("res://utileria.gd").new()
var inquietud = preload("res://inquietud.gd").new()
var afueras
## Glow, tono, neón, charcos y reflejos (luces.gd). Null con --sin-luces.
var luces
var dev
var blanco: CollisionObject3D
var radio := false
var adentro := true
var leidas := {}
var llamada := false
var final := false
var lectura := ""
var espera := .0
var pausa := false
var prueba := false
var _giro_contado := false
var carga: CanvasLayer


func abrir_carga():
	process_mode = Node.PROCESS_MODE_DISABLED
	carga = preload("res://carga.gd").new()
	add_child(carga)


func cerrar_carga():
	carga.cerrar()
	carga = null
	process_mode = Node.PROCESS_MODE_INHERIT


func _ready():
	get_tree().auto_accept_quit = false
	Marca.titular_ventana(get_window())
	prueba = depurar("--prueba") or depurar("--historia")
	if not prueba and DisplayServer.get_name() != "headless" and not get_tree().has_meta(&"tn_ensayo"):
		abrir_carga()
		await carga.tramo(Copy.t("carga.estacion"), .08)
	vista.size = Vector2i(576, 324)
	vista.own_world_3d = true
	vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	# La vista es chica y se agranda sin filtrar: sin multimuestreo, los cantos finos (zócalos, marcos,
	# filetes) saltan de un píxel a otro con el balanceo de la cámara. A 576x324 el 4x casi no cuesta.
	vista.msaa_3d = Viewport.MSAA_4X
	add_child(vista)
	vista.add_child(mundo)
	ambiente()
	for bloque in [edificio, playa, local]:
		mundo.add_child(bloque)
		bloque.build(g)
	mundo.add_child(nico)
	mundo.add_child(sonido)
	sonido.preparar_canales()
	ajustes.cargar(self)
	sonido.build(nico)
	sonido.puertas = edificio.puertas
	nico.pisada.connect(func(): sonido.step(nico.position, adentro))
	mundo.add_child(objetos)
	objetos.build(self)
	mundo.add_child(mate)
	mate.build(self, objetos)
	mundo.add_child(tareas)
	tareas.build(self, objetos)
	# Cigarrera, heladeras, bandeja de la ventanilla y cajón de la caja.
	mundo.add_child(mostrador)
	mostrador.build(self)
	mundo.add_child(gomeria)
	gomeria.build(self)
	mundo.add_child(clima)
	# Chiquito, el perro del playón. Necesita los objetos (la pelota) y el auto ya armados.
	mundo.add_child(perro)
	perro.build(self)
	if carga:
		await carga.tramo(Copy.t("carga.pueblo"), .43)
	# El campo de enfrente, la ruta y el Paraje El Tala. Con --sin-afueras queda el mundo de antes (para medir).
	if not "--sin-afueras" in OS.get_cmdline_user_args():
		afueras = preload("res://afueras.gd").new()
		mundo.add_child(afueras)
		afueras._evitar.append(Rect2(52, 30.4, 71, 5.2))
		afueras._evitar.append(Rect2(100.7, 22.1, 16.6, 8.3))
		afueras.build(self)
	# Lo que parece que se usa y no es de ningún sistema: teclas de luz, cajones, inodoro, café servido.
	mundo.add_child(utileria)
	utileria.build(self)
	mundo.add_child(descanso)
	descanso.montar(self)
	pantalla = TextureRect.new()
	# Los microeventos de la hora muerta: necesitan el edificio, los objetos, la radio y el perro.
	mundo.add_child(inquietud)
	inquietud.build(self)
	pantalla.texture = vista.get_texture()
	pantalla.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pantalla.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pantalla.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(pantalla)
	add_child(hud)
	hud.montar(self)
	local.reloj_hud = hud.reloj
	add_child(conversacion)
	conversacion.montar(self)
	add_child(ui)
	ui.montar(hud)
	ui.instantaneo = prueba
	add_child(ajustes)
	hud.menu.z_index = 10
	add_child(desvio)
	desvio.j = self
	add_child(historia)
	mundo.add_child(gente)
	mundo.add_child(titulo)
	titulo.montar(self)
	mundo.add_child(direccion)
	direccion.montar(self)
	mundo.add_child(plano_final)
	plano_final.montar(self)
	clima.montar(self)
	if not "--sin-luces" in OS.get_cmdline_user_args():
		luces = preload("res://luces.gd").new()
		mundo.add_child(luces)
		luces.build(self)
	# Ajustes ya cargó la calidad, pero el rayo, las afueras y las gotas de la portada se arman después.
	aplicar_calidad(ajustes.CALIDADES[ajustes.valores.calidad])
	if not prueba or depurar("--historia"):
		gente.build(g)
		historia.preparar(self, gente, ui)
	mundo.add_child(paseo)
	paseo.montar(self)
	if afueras and (not prueba or depurar("--historia")):
		mundo.add_child(vecinos)
		vecinos.montar(self)
	else:
		vecinos.free()
		vecinos = null
	mundo.add_child(circuito)
	circuito.montar(self)
	if not prueba:
		ajustes.montar()
		if not get_tree().has_meta(&"tn_ensayo"):
			historia.portada()
		if OS.is_debug_build() and ResourceLoader.exists("res://dev.gd"):
			# Con load: el export deja afuera dev.gd, escenas_dev.gd y areas_dev.gd.
			dev = load("res://dev.gd").new()
			add_child(dev)
			dev.montar(self)
	else:
		call_deferred("probar")
	_separar_habitaciones()
	_acortar_letras()
	if carga:
		await carga.tramo(Copy.t("carga.luces"), .81)
		await precalentar()
		await carga.tramo(Copy.t("carga.lista"), 1.)
		cerrar_carga()
	else:
		precalentar()


## Los argumentos de prueba (--prueba, --historia) solo cuentan en el editor y en los builds de depuración:
## el release no trae pruebas/ ni medicion/ y arranca siempre por la portada.
func depurar(argumento: String) -> bool:
	return OS.is_debug_build() and argumento in OS.get_cmdline_user_args()


## Pasa a su capa lo que está adentro de cada habitación. Solo mallas quietas: nada que cuelgue de un
## cuerpo, de la gente, del perro o de los objetos sueltos (se mueven de habitación).
func _separar_habitaciones():
	for n in gomeria.find_children("*", "GeometryInstance3D", true, false):
		n.layers = 1 << (CAPA_GOMERIA - 1)
	for raiz in [edificio, local, mostrador, tareas, mate]:
		for n in raiz.find_children("*", "GeometryInstance3D", true, false):
			if not n.is_inside_tree() or _se_mueve(n, raiz) or n.layers != 1:
				continue
			var caja: AABB = n.global_transform * n.get_aabb()
			for h in [[BANO, CAPA_BANO], [DEPOSITO, CAPA_DEPOSITO]]:
				var r: Rect2 = h[0]
				if r.encloses(Rect2(caja.position.x, caja.position.z, caja.size.x, caja.size.z)) and caja.end.y < 2.7:
					n.layers = 1 << (h[1] - 1)


## Cada Label3D es una llamada de dibujo. En la vista de 576x324 una letra de 4 cm a más de 250 veces su
## alto ocupa menos de un píxel: ahí se deja de dibujar. Lo que ya trae su rango (afueras) no se toca.
func _acortar_letras():
	for raiz in [edificio, playa, local, mostrador, tareas, gomeria, mate]:
		for n in raiz.find_children("*", "Label3D", true, false):
			if n.visibility_range_end == 0.0:
				n.visibility_range_end = maxf(n.font_size * n.pixel_size * n.global_basis.get_scale().y * 250.0, 4.0)


func _se_mueve(n: Node, raiz: Node) -> bool:
	var p := n.get_parent()
	while p and p != raiz:
		if p is PhysicsBody3D and not p is StaticBody3D:
			return true
		p = p.get_parent()
	return false


## Prende y apaga las capas de habitación de la cámara que dibuja, según dónde está. La gomería no se ve
## desde adentro del shop, el depósito, el pasillo o el baño; el baño, solo desde el depósito, el pasillo
## o él mismo; el depósito, desde adentro (o desde muy cerca, por la ventana).
func habitaciones():
	var cam := vista.get_camera_3d()
	if cam == null:
		return
	var c := cam.global_position
	var adentro_de_algo := interior(c) and not gomeria.interior(c)
	cam.set_cull_mask_value(CAPA_GOMERIA, not adentro_de_algo)
	cam.set_cull_mask_value(CAPA_BANO, c.x > 4.9 and c.x < 12.5 and c.z > -4.5 and c.z < 5.5)
	var cerca := Vector2(c.x, c.z).distance_to(DEPOSITO.get_center()) < 6.0
	cam.set_cull_mask_value(CAPA_DEPOSITO, adentro_de_algo or cerca)


func _process(dt):
	habitaciones()
	registro.cuadro(self, dt)


## Dibuja durante la carga una copia diminuta de cada material del mundo (también de lo oculto y de lo
## anotado con g.precalentar): así nada compila su sombreador en pleno juego. Compatibility arma una
## variante por situación de luz, así que hay tres juegos de copias (sin luces, con una omni y con una omni
## con sombra) y dos cuadros más, con los tres, con el rayo (la sombra direccional del relámpago). La vista queda tapada
## esos cuadros: la compilación es parte de la carga y no congela la portada.
func precalentar():
	if DisplayServer.get_name() == "headless":
		return
	await get_tree().process_frame
	var cam := vista.get_camera_3d()
	if cam == null or not is_inside_tree():
		return
	pantalla.visible = false
	var juegos: Array[Node3D] = []
	for k in 3:
		var lado := (k - 1) * .08
		var juego: Node3D = g.calentar(mundo, cam, lado)
		juegos.append(juego)
		if k > 0:
			var luz := OmniLight3D.new()
			luz.omni_range = .03
			luz.light_energy = 0.0
			luz.shadow_enabled = k == 2
			luz.position = juego.position
			juego.add_sibling(luz)
			juegos.append(luz)
	clima.calentar_rayo(false)
	await RenderingServer.frame_post_draw
	# El rayo con los tres juegos: el relámpago de la visita (03:17) cae sobre el shop con la omni con
	# sombra de la caja prendida, y esa variante (sombra direccional más omni con sombra) costaba ~35 ms
	# la primera vez. El cuadro de carga tarda el doble, detrás de la portada.
	clima.calentar_rayo(true)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	for n in juegos:
		n.queue_free()
	# El cruce de luces del surtidor se compila en la primera vista a nivel de calle.
	# Prepararlo bajo el fundido, sin mover al jugador ni a los actores.
	if cam.is_current():
		var previa := Camera3D.new()
		mundo.add_child(previa)
		previa.global_position = Vector3(3.63, 1.7, -5.66)
		previa.look_at(Vector3(4.01, 1.34, -7.08))
		previa.make_current()
		await RenderingServer.frame_post_draw
		if previa.is_current():
			cam.make_current()
		previa.queue_free()
		await RenderingServer.frame_post_draw
	pantalla.visible = true


## Aplica una fila de ajustes.CALIDADES: [multimuestreo, escala de la vista, sombras, lluvia, pasto,
## distancia]. Lo que no se toca en Alta queda igual que siempre.
func aplicar_calidad(c: Array):
	vista.msaa_3d = c[0]
	vista.size = Vector2i((Vector2(576, 324) * float(c[1])).round())
	# Solo el foco de la caja y el rayo proyectan sombra: se guarda cuál la tenía para poder volver.
	for l in mundo.find_children("*", "Light3D", true, false):
		if not l.has_meta("sombra"):
			l.set_meta("sombra", l.shadow_enabled)
		l.shadow_enabled = l.get_meta("sombra") and c[2]
	clima.densidad(c[3])
	if afueras:
		for n in afueras.get_children():
			if n is MultiMeshInstance3D and n.name.begins_with("pasto"):
				var mm: MultiMesh = n.multimesh
				mm.visible_instance_count = -1 if c[4] >= 1.0 else int(mm.instance_count * c[4])
		for n in afueras.find_children("*", "GeometryInstance3D", true, false):
			if not n.has_meta("rango"):
				n.set_meta("rango", n.visibility_range_end)
			n.visibility_range_end = n.get_meta("rango") * c[5]
	# Glow, neón, charcos y reflejos siguen la misma calidad (Alta, Media o Baja).
	if luces:
		luces.calidad(ajustes.valores.calidad)


func ambiente():
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#101925")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#8799bd")
	env.ambient_light_energy = .30
	env.fog_enabled = true
	env.fog_light_color = Color("#1c3140")
	env.fog_density = .017
	env.fog_sky_affect = .15
	var atmosfera := WorldEnvironment.new()
	atmosfera.environment = env
	mundo.add_child(atmosfera)
	# Cobertura horizontal continua en los umbrales. Evita el escalón de dos centímetros.
	# Va a la altura del asfalto (los locales tienen su losa): lo del playón no flota sobre el pavimento.
	var suelo := StaticBody3D.new()
	mundo.add_child(suelo)
	suelo.position = Vector3(0, -.053, -4)
	g.shape(suelo, Vector3(36, .1, 28))
	for zona in [
		Vector4(0, -15.5, 34, 4.6),
		Vector4(-12.1, -1, 9.2, 22),
		Vector4(14.8, -2, 5.4, 23),
		Vector4(0, -5.75, 15.8, 2.9),
		Vector4(6.94, -2, 3.55, 3.6),
		Vector4(10.4, 2.46, 3.34, 6.75),
		Vector4(0, 7.9, 19, 4.5)
	]:
		lluvia(zona)


# Las gotas las arma clima.gd en capas, para que la lluvia pueda subir y bajar.
func lluvia(zona: Vector4):
	clima.zona(mundo, zona)


func interior(p: Vector3) -> bool:
	return (
		(absf(p.x) < 5 and p.z > -4 and p.z < 5)
		or (p.x >= 5 and p.x < 8.55 and p.z > 0 and p.z < 5)
		or (p.x > 9 and p.x < 12 and p.z > -4 and p.z < -1)
		or preload("res://casa_lito.gd").PLANTA.has_point(Vector2(p.x, p.z))
		or gomeria.interior(p)
	)


func _physics_process(dt):
	if pausa or prueba:
		return
	espera = maxf(0, espera - dt)
	historia.avanzar(dt)
	if lectura != "" or ui.modo != "":
		return
	nico.caminar(dt)
	paseo.paso(dt)
	adentro = interior(nico.position)
	sonido.set_inside(adentro)
	blanco = nico.apuntar(objetos.mano)
	hud.foco(blanco)
	pista()
	if historia.activo:
		return
	if llamada and not final and nico.position.distance_to(Vector3(1, 1, 2)) < 3.75 and espera <= 0:
		sonido.play_fx("fijo", Vector3(1.18, 1.15, 2.24))
		hud.aviso(Copy.t("exploracion.suena_fijo"), 2.8)
		espera = 7


## El prompt de lo que se mira. Un cuerpo sin meta (o con null) no ofrece nada: nunca «null» en pantalla.
func rotulo(b) -> String:
	if not is_instance_valid(b) or not b.has_meta("prompt"):
		return ""
	var r = b.get_meta("prompt")
	return "" if r == null else str(r).strip_edges()


# Arma la línea de ayuda con lo que se mira y lo que hay en la mano. Lo que es siempre igual (dejar,
# tirar, inspeccionar, girar) se deja de nombrar cuando ya se usó unas veces: queda lo de este momento.
func pista():
	var mano = objetos.mano
	var texto := ""
	var usar: String = hud.tecla("usar")
	if historia.activo and blanco and not mano:
		var guion: String = historia.texto_accion(str(blanco.get_meta("id", "")))
		if guion != "":
			texto = usar + guion
	var junto: String = tareas.accion(mano, blanco)
	if junto == "":
		junto = mate.accion(mano, blanco)
	if junto == "":
		junto = mostrador.accion(mano, blanco)
	if junto == "":
		junto = utileria.accion(mano, blanco)
	if junto != "" and blanco and (not mano or not objetos.es_objeto(blanco) or blanco != mano):
		texto = usar + junto
	# Lo que la lista muestra sin [E]: blancos de herramientas o cosas que esperan otro objeto.
	var indicio: String = tareas.indicio(mano, blanco) if texto == "" else ""
	if indicio == "" and texto == "":
		indicio = mostrador.indicio(mano, blanco)
	if mano:
		var partes: Array[String] = []
		# Un área que con esto en la mano no hace nada no ofrece [E].
		var muda: bool = tareas.bloquea(mano, blanco) or mostrador.bloquea(mano, blanco)
		if texto != "":
			partes.append(texto)
		elif indicio != "":
			partes.append(indicio)
		elif blanco is Area3D and not muda and rotulo(blanco) != "":
			partes.append(usar + rotulo(blanco))
		var r: String = mate.uso(mano) if mate.uso(mano) != "" else utileria.uso(mano)
		if r != "":
			partes.append(hud.tecla("tomar") + r)
		elif texto == "" and mate.indicio(mano) != "":
			partes.append(mate.indicio(mano))
		var generales: Array[String] = []
		if mano == tareas.caja and not tareas.hecho.reponer:
			partes.append(tareas.guia_caja())
			partes.append(hud.ayuda_general("dejar"))
		elif tareas.clic(mano) != "":
			# Con herramienta, una sola instrucción: el clic sostenido o el paso que falta.
			var herramienta: String = tareas.instruccion(mano, blanco)
			if herramienta != "":
				partes.append(herramienta)
			if not (muda and indicio == ""):
				generales.append("dejar")
		elif objetos.carga >= 0.0:
			var n := clampi(roundi(objetos.carga / .8 * 8), 0, 8)
			partes.append(Copy.t("ayuda.fuerza", {"barra": "▮".repeat(n) + "▯".repeat(8 - n)}))
		elif objetos.mirando:
			generales.append_array(["girar", "acercar", "enderezar"])
		else:
			generales.append_array(["dejar", "inspeccionar", "tirar"])
		for accion in generales:
			if not hud.conoce(accion):
				partes.append(hud.ayuda_general(accion))
		texto = "    ".join(partes)
	elif texto == "" and blanco:
		if indicio != "":
			texto = indicio
		elif rotulo(blanco) != "":
			texto = usar + rotulo(blanco)
	if desvio.activo and blanco and not mano:
		var especial: String = desvio.texto(str(blanco.get_meta("id", "")))
		if especial != "":
			texto = usar + especial
	texto = paseo.pista(descanso.pista(texto))
	hud.ayuda(texto, mano != null)


func _notification(what):
	if carga:
		if what == NOTIFICATION_WM_CLOSE_REQUEST:
			get_tree().quit()
		return
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		# Telemetría: cerró la ventana con la historia en curso (abandono, no fin).
		if historia.activo and not historia.ensayo and historia.sesion != "":
			historia.medir("cierre:ventana")
		salir()
	if (
		what == NOTIFICATION_APPLICATION_FOCUS_OUT
		and is_node_ready()
		and not prueba
		and not pausa
		and ui.modo != "inicio"
		and not (dev and dev.panel.visible)
	):
		poner_pausa(true)


func poner_pausa(valor: bool):
	if valor:
		tareas.frotando = false
		# El sorbo a medias baja solo al volver de la pausa.
		objetos.cortar_sorbo(false)
		# Un botón que se suelta fuera de la ventana no llega nunca: ni inspección ni carga quedan prendidas.
		objetos.mirando = false
		objetos.carga = -1.0
	pausa = valor
	nico.enfocar = false
	hud.menu.visible = valor
	mundo.process_mode = Node.PROCESS_MODE_DISABLED if valor else Node.PROCESS_MODE_INHERIT
	Input.mouse_mode = (
		Input.MOUSE_MODE_VISIBLE if valor or ui.modo != "" or lectura == "bolsillos" else Input.MOUSE_MODE_CAPTURED
	)
	# También se detienen la máquina de escribir y la entrada de los subtítulos.
	ui.process_mode = mundo.process_mode
	# Los carteles y la pantalla final quedan de fondo negro: el menú no destapa la tienda.
	ui.visible = not valor or ui.modo in ["corte", "final"]
	# «Volver a la caja» destraba a Nico en el turno; en una charla, el celular, un cartel o encerrado
	# con Mariana lo sacaría de la escena.
	hud.boton_caja.disabled = (
		ui.modo != "" or conversacion.activo or (historia.activo and historia.etapa in ["refugio", "fin"])
	)
	if valor:
		hud.seguir.grab_focus()


## Un temporizador que se detiene con la pausa: el de SceneTree sigue corriendo con el menú abierto.
func temporizador(segundos: float) -> Signal:
	var t := Timer.new()
	t.one_shot = true
	t.wait_time = segundos
	t.timeout.connect(t.queue_free)
	mundo.add_child(t)
	t.start()
	return t.timeout


func _input(event):
	if not is_node_ready():
		return
	# Las teclas que eligió quien juega vuelven a las de fábrica: de acá para abajo E es usar, Q dejar,
	# Tab la ronda y caminar llega como flechas (los menús las siguen).
	var inventario: bool = (
		event is InputEventKey
		and event.pressed
		and not event.echo
		and (event.keycode == KEY_0 or (event.keycode == KEY_I and paseo.tecla() == "I"))
	)
	if lectura != "bolsillos" or not event is InputEventMouse:
		event = nico.traducir(event)
	# Soltar Z o X corta el giro aunque la tecla se suelte en pausa o en una charla.
	if event is InputEventKey and event.keycode in [KEY_Z, KEY_X] and not event.pressed:
		if objetos.girando == (1.0 if event.keycode == KEY_Z else -1.0):
			objetos.girando = 0.0
	# Soltar el clic corta la inspección y la carga del revoleo aunque se suelte en pausa, con un papel,
	# en una charla o con un menú: ahí la suelta no llega a la mano.
	if (
		event is InputEventMouseButton
		and not event.pressed
		and (
			pausa
			or lectura != ""
			or ui.modo != ""
			or hud.confirma.visible
			or ajustes.visible
			or (dev and dev.panel.visible)
		)
	):
		if event.button_index == MOUSE_BUTTON_RIGHT:
			objetos.mirando = false
		elif event.button_index == MOUSE_BUTTON_LEFT:
			objetos.carga = -1.0
	if dev and dev.panel.visible:
		return
	var tecla: bool = event is InputEventKey and event.pressed and not event.echo
	if hud.confirma.visible:
		if tecla:
			hud.tecla_confirma(event.keycode)
			get_viewport().set_input_as_handled()
		return
	var click: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if tecla and event.keycode == KEY_F11:
		ajustes.alternar_pantalla()
		get_viewport().set_input_as_handled()
		return
	if ajustes.visible:
		if tecla and event.keycode == KEY_ESCAPE:
			ajustes.cerrar()
			get_viewport().set_input_as_handled()
		return
	if tecla and event.keycode == KEY_ESCAPE and ui.modo == "corte" and not pausa:
		poner_pausa(true)
		get_viewport().set_input_as_handled()
		return
	if not pausa and ui.modo != "":
		ui.entrada(event)
		if tecla:
			get_viewport().set_input_as_handled()
		return
	if tecla and event.keycode == KEY_ESCAPE:
		if pausa and is_instance_valid(hud.creditos_pausa):
			hud.cerrar_creditos()
		elif lectura != "" and not pausa:
			cerrar()
		else:
			poner_pausa(not pausa)
		get_viewport().set_input_as_handled()
		return
	if pausa:
		if tecla and hud.tecla_menu(event.keycode):
			get_viewport().set_input_as_handled()
		return
	if desvio.activo and tecla and lectura == "monitor" and desvio.paso != "presion" and desvio.hay_cinta() and event.keycode in [KEY_R, KEY_LEFT, KEY_RIGHT]:
		desvio.mostrar_monitor(not desvio.cinta_en_pantalla)
		get_viewport().set_input_as_handled()
		return
	if desvio.activo and tecla and lectura in ["ronda", "diario"] and event.keycode in [KEY_LEFT, KEY_RIGHT]:
		if lectura == "ronda":
			desvio.diario()
		else:
			desvio.ronda()
		get_viewport().set_input_as_handled()
		return
	if desvio.activo and tecla and event.keycode in [KEY_M, KEY_F6] and lectura in ["", "ronda", "diario", "desvio_mapa"]:
		if lectura == "desvio_mapa":
			cerrar()
		else:
			desvio.croquis()
		get_viewport().set_input_as_handled()
		return
	if paseo.entrada(event, inventario):
		get_viewport().set_input_as_handled()
		return
	if lectura != "":
		if click or (tecla and event.keycode in [KEY_E, KEY_TAB, KEY_SPACE, KEY_ENTER]) or (lectura == "sms" and tecla and event.keycode == KEY_C):
			cerrar()
		return
	if descanso.entrada(event):
		return
	var mano = objetos.mano
	if event is InputEventMouseMotion:
		if mano and objetos.mirando:
			objetos.rotar(event.screen_relative)
			# Girar con el mouse cuenta una vez por inspección para la ayuda.
			if not _giro_contado:
				_giro_contado = true
				hud.usado("girar")
		else:
			nico.mirar(event.screen_relative)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		if mano:
			nico.enfocar = false
			if event.pressed:
				objetos.inspeccionar(not objetos.mirando)
				hud.usado("inspeccionar")
				_giro_contado = false
		else:
			nico.enfocar = event.pressed
	# Con las manos libres, la rueda y Z X sobre la radio giran sus perillas.
	if not mano and is_instance_valid(blanco) and str(blanco.get_meta("id", "")).begins_with("radio"):
		var giro := 0
		if (
			event is InputEventMouseButton
			and event.pressed
			and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]
		):
			giro = 1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1
		elif event is InputEventKey and event.pressed and event.keycode in [KEY_Z, KEY_X]:
			giro = 1 if event.keycode == KEY_X else -1
		if giro != 0:
			if blanco.get_meta("id") == "radio_dial":
				var llega: int = sonido.radio.sintonizar(giro * .01)
				if llega >= 0 and sonido.radio.encendida:
					hud.aviso(sonido.radio.rotulo(llega))
			else:
				sonido.radio.volumen(sonido.radio.nivel + giro * .05)
			return
	if mano:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if mano == tareas.caja and not tareas.hecho.reponer:
				if event.pressed and _accion_con_mano(mano):
					_usar_con_mano(mano)
				return
			if tareas.clic(mano) != "":
				tareas.frotando = event.pressed
				return
			# Un clic corto hace lo mismo que la E si hay algo para hacer. Sostenido, carga y revolea.
			if event.pressed:
				objetos.carga = 0.0
			elif objetos.carga >= 0.0:
				if objetos.carga < CLIC_CORTO and _accion_con_mano(mano):
					objetos.carga = -1.0
					_usar_con_mano(mano)
				elif objetos.carga < CLIC_CORTO:
					objetos.carga = -1.0
				else:
					objetos.tirar()
					hud.usado("tirar")
			return
		if (
			event is InputEventMouseButton
			and event.pressed
			and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]
		):
			# Con Shift la rueda gira de a quince grados. Sola, acerca o aleja.
			if event.shift_pressed:
				objetos.girar(PI / 12 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -PI / 12)
				hud.usado("girar")
			else:
				objetos.acercar(-.04 if event.button_index == MOUSE_BUTTON_WHEEL_UP else .04)
				hud.usado("acercar")
			return
		if tecla and event.keycode in [KEY_Z, KEY_X]:
			objetos.girando = 1.0 if event.keycode == KEY_Z else -1.0
			hud.usado("girar")
			return
		if tecla and event.keycode == KEY_T:
			objetos.enderezar()
			hud.usado("enderezar")
			return
		if tecla and event.keycode == KEY_Q:
			objetos.soltar()
			hud.usado("dejar")
			return
		if tecla and event.keycode == KEY_R:
			if not utileria.tomar(mano):
				mate.usar(mano)
			return
	if tecla and event.keycode == KEY_C and historia.activo:
		historia.celular()
		hud.usado("celular")
	elif tecla and event.keycode == KEY_TAB:
		hud.usado("ronda")
		if historia.activo:
			historia.ronda()
		else:
			ver_ronda()
	elif tecla and event.keycode == KEY_E and mano:
		# Con el mate en la boca la E no hace nada: ni ceba ni lo suelta. Para soltarlo está la Q.
		if objetos.sorbiendo():
			return
		if tareas.accion(mano, blanco) == Copy.t("tareas.prompt.reponer"):
			hud.usado("reponer")
		if not _usar_con_mano(mano):
			# Telemetría: con algo en la mano, E sobre un blanco que no lo acepta.
			if is_instance_valid(blanco) and blanco != mano and blanco.has_meta("id"):
				registro.fallida(historia, str(mano.get_meta("id", "")), str(blanco.get_meta("id")))
			if (mano != tareas.caja or tareas.hecho.reponer) and not tareas.bloquea(mano, blanco):
				objetos.soltar()
				hud.usado("dejar")
	elif click or (tecla and event.keycode == KEY_E):
		registro.intentos += 1
		if is_instance_valid(blanco):
			usar(blanco)
		else:
			registro.vacios += 1


## Lo que la E hace con algo en la mano sobre el blanco: tareas, mate, mostrador o el área que se mira.
## Falso si no había nada de eso (la E entonces deja lo que se lleva).
func _usar_con_mano(mano: RigidBody3D) -> bool:
	if tareas.accion(mano, blanco) != "":
		tareas.ejecutar(mano, blanco)
	elif mate.accion(mano, blanco) != "":
		mate.ejecutar(mano, blanco)
	elif mostrador.accion(mano, blanco) != "":
		mostrador.ejecutar(mano, blanco)
	elif utileria.accion(mano, blanco) != "":
		utileria.ejecutar(mano, blanco)
	elif blanco is Area3D:
		if not tareas.bloquea(mano, blanco) and not mostrador.bloquea(mano, blanco):
			usar(blanco)
	else:
		return false
	return true


## Hay un [E] en la ayuda con esto en la mano (las mismas condiciones que pista()).
func _accion_con_mano(mano: RigidBody3D) -> bool:
	if not is_instance_valid(blanco) or blanco == mano:
		return false
	if (
		tareas.accion(mano, blanco) != ""
		or mate.accion(mano, blanco) != ""
		or mostrador.accion(mano, blanco) != ""
		or utileria.accion(mano, blanco) != ""
	):
		return true
	return (
		blanco is Area3D
		and not tareas.bloquea(mano, blanco)
		and not mostrador.bloquea(mano, blanco)
		and rotulo(blanco) != ""
	)


func dejar_asiento():
	descanso.reiniciar()
	paseo.bici.bajar()


func cerrar():
	if lectura == "desvio_mapa":
		desvio.mapa.cerrar()
	if lectura == "bolsillos":
		paseo.cerrar()
	lectura = ""
	hud.cerrar()


func ver(id: String, titulo: String, contenido: String, textura = null):
	lectura = id
	tareas.frotando = false
	nico.enfocar = false
	hud.leer(titulo, contenido, textura)


func ver_ronda():
	var texto := Copy.t("exploracion.sergio_dejo_anotado") + "\n\n"
	for i in [
		["ticket", Copy.t("exploracion.leer_duplicado_caja")],
		["auto", Copy.t("exploracion.comparar_patente_renault")],
		["lavabo", Copy.t("exploracion.cerrar_canilla_bano")]
	]:
		texto += ("[ x ]    " if leidas.has(i[0]) else "[    ]    ") + i[1] + "\n"
	if llamada:
		texto += ("[ x ]    " if final else "[    ]    ") + Copy.t("exploracion.atender_fijo_mostrador") + "\n"
	texto += "\n" + (Copy.t("exploracion.fin_ronda_podes") if final else Copy.t("exploracion.bano_llega_deposito"))
	ver("ronda", Copy.t("exploracion.ypn_ronda_madrugada"), texto)


func accion_puerta(id: String):
	var pos: Vector3 = edificio.puertas[id].area.global_position
	var fx: String = edificio.mover(id, nico.position, objetos)
	if fx.length() > 10:
		hud.aviso(fx)
	elif fx != "":
		sonido.play_fx(fx, pos)


func usar(a: CollisionObject3D):
	if not a.has_meta("id"):
		return
	var id: String = a.get_meta("id")
	registro.usar(historia, id)
	if dev:
		dev.anotar("Usar  /  " + id)
	if desvio.activo and desvio.accion(id):
		return
	if paseo.accion(id) or (vecinos and vecinos.accion(id)):
		return
	if descanso.accion(id):
		return
	if perro.accion(id):
		return
	var pos := a.global_position
	if objetos.es_objeto(a):
		objetos.agarrar(a)
		return
	if tareas.accion(null, a) != "":
		tareas.ejecutar(null, a)
		return
	if id in ["pileta", "anafe", "tacho"]:
		mate.ejecutar(null, a)
		return
	if mostrador.accion(objetos.mano, a) != "":
		mostrador.ejecutar(objetos.mano, a)
		return
	if historia.accion(id):
		return
	if gomeria.accion(id):
		return
	if afueras and afueras.accion(id):
		return
	if utileria.usar(a):
		return
	if edificio.puertas.has(id):
		accion_puerta(id)
		return
	leidas[id] = true
	# Con la historia en curso, las respuestas de la ronda libre no pueden adelantar
	# la venta, el ticket ni el regreso del Renault: cada objeto dice lo que hay a esa hora.
	var etapa: String = historia.etapa if historia.activo else "fin"
	var cargado: bool = etapa not in ["inicio", "intro", "relevo", "turno", "llega", "saludo", "importe", "cargando"]
	var vendido: bool = cargado and etapa not in ["pico", "patente", "caja"]
	var pidio: bool = vendido and etapa != "ticket"
	var volvio: bool = (
		etapa
		in [
			"regresa",
			"visita",
			"agua",
			"termo",
			"llamada",
			"perdida",
			"duda",
			"espera",
			"alarma",
			"golpes",
			"entrada",
			"refugio",
			"fin"
		]
	)
	match id:
		"caja":
			sonido.play_fx("caja", pos)
			hud.aviso(Copy.t("mundo.caja.treinta_super") if vendido else Copy.t("mundo.caja.caja_estaba_cero"))
		"ticket":
			if not vendido:
				hud.aviso(Copy.t("mundo.ticket.todavia_no_habia"))
				return
			sonido.play_fx("papel", pos)
			# En la historia el vale sale a las 01:21; la hora de Mariana aparece recién cuando la pide.
			var hora := "01:21" if historia.activo else "01:17"
			var pie := Copy.t("mundo.ticket.pie_alarma") if pidio else Copy.t("mundo.ticket.pie")
			ver(id, Copy.t("mundo.ticket.titulo"), Copy.t("mundo.ticket.cuerpo", {"hora": hora, "pie": pie}))
		"monitor":
			if local._crt:
				ver(
					id,
					Copy.t("mundo.monitor.camara_01_playon"),
					"",
					circuito.salida if circuito.salida else local._crt.get_texture()
				)
			else:
				hud.aviso(Copy.t("mundo.monitor.desde_aca_veia"))
		"auto":
			if volvio:
				hud.aviso(Copy.t("mundo.auto.bxr_406_era"), 4.3)
			elif etapa == "llega":
				hud.aviso(Copy.t("mundo.auto.recien_entraba_espere"))
			else:
				hud.aviso(Copy.t("mundo.auto.renault_9_blanco"))
		"radio", "radio_volumen":
			sonido.radio.prendida(not sonido.radio.encendida)
			radio = sonido.radio.encendida
			hud.aviso(sonido.radio.rotulo(sonido.radio.actual()) if radio else Copy.t("mundo.radio.apague_radio"))
		"radio_dial":
			sonido.radio.prendida(true)
			radio = true
			hud.aviso(sonido.radio.rotulo(sonido.radio.siguiente()))
		"cafe":
			# Un vasito por vez: con uno lleno servido, la máquina no hace otro.
			if not utileria.servir_cafe():
				return
			sonido.play_fx("cafe", pos)
			# El relevo es a las seis: la frase sale del reloj de pantalla.
			var partes: PackedStringArray = hud.reloj.text.split(":")
			var falta: int = 360 - (int(partes[0]) * 60 + int(partes[1])) if partes.size() == 2 else 163
			var horas := Copy.t("mundo.cafe.numeros").split(",")
			var n := clampi(falta / 60, 1, 5)
			var resto: String = (
				Copy.t("mundo.cafe.casi_horas", {"n": horas[n]})
				if falta % 60 >= 30
				else (
					Copy.t("mundo.cafe.mas_horas", {"n": horas[n - 1]})
					if n > 1
					else Copy.t("mundo.cafe.mas_hora", {"n": horas[n - 1]})
				)
			)
			hud.aviso(Copy.t("mundo.cafe.doble", {"resto": resto}))
		"fijo":
			sonido.play_fx("clic", pos)
			if llamada:
				final = true
				ver(id, Copy.t("exploracion.llamada_entrante"), Copy.t("exploracion.hola_estacion_soy"))
			else:
				hud.aviso(Copy.t("exploracion.habia_tono_deje"))
		"lavabo":
			# La primera vez cierra la gotera de la ronda; después la canilla abre y cierra de verdad.
			var dice: String = utileria.lavabo(a)
			if dice != "":
				hud.aviso(dice)
		"rejilla":
			hud.aviso(Copy.t("mundo.rejilla.desde_bano_escuchaba"))
		"tablero":
			hud.aviso(Copy.t("mundo.tablero.sergio_habia_marcado"))
		"ventana":
			hud.aviso(Copy.t("mundo.ventana.despues_dos_atendiamos"))
		"ruta":
			hud.aviso(Copy.t("mundo.ruta.ruta_3_kilometro"))
		"surtidor1", "surtidor2":
			sonido.play_fx("surtidor", pos)
			if id == "surtidor1":
				hud.aviso(Copy.t("mundo.surtidor1.este_no_habia"))
			elif cargado:
				hud.aviso(Copy.t("mundo.surtidor1.carga_super"))
			else:
				hud.aviso(Copy.t("mundo.surtidor1.visor_dos_estaba"))
		_:
			# Telemetría: nada respondió a la E sobre este blanco.
			registro.rechazo(historia, id)
	if not historia.activo and not llamada and leidas.has("auto") and leidas.has("lavabo") and leidas.has("ticket"):
		llamada = true
		espera = 4.4
		hud.reloj.text = "03:18"
		hud.aviso(Copy.t("mundo.termine_ronda_tocaba"), 4.1)


func salir(reiniciar := false):
	if historia.activo and not historia.ensayo and historia.sesion != "":
		registro.resumir(historia)
		historia.medir("salida:titulo" if reiniciar else "salida:juego")
	ajustes.al_salir()
	if dev:
		dev.bloqueado = true
		dev.cerrar()
	set_process_input(false)
	set_physics_process(false)
	sonido.apagar()
	# La portada que sigue no toma la E de quien venía pasando carteles.
	get_tree().set_meta(&"tn_gracia_portada", reiniciar)
	if reiniciar and DisplayServer.get_name() != "headless":
		abrir_carga()
		await carga.tramo(Copy.t("carga.titulo"), .04)
	else:
		await get_tree().create_timer(.12).timeout
	if reiniciar:
		get_tree().reload_current_scene()
	else:
		get_tree().quit()


func apagar_audio_de_prueba():
	# Evita que el clima o el perro generen otra voz mientras se vacía el audio.
	process_mode = Node.PROCESS_MODE_DISABLED
	sonido.apagar()
	# El reloj acelerado de las pruebas no acelera el hilo de audio.
	var limite := Time.get_ticks_msec() + 230
	while Time.get_ticks_msec() < limite:
		await get_tree().process_frame
		OS.delay_msec(6)


func probar():
	await get_tree().physics_frame
	await get_tree().physics_frame
	if depurar("--historia"):
		var prueba_historia = load("res://pruebas/prueba_historia.gd").new()
		var resultado: bool = await prueba_historia.ejecutar(self)
		await apagar_audio_de_prueba()
		get_tree().quit(0 if resultado else 1)
		return
	print("INTERACCIONES ", get_tree().get_nodes_in_group("interactivos").size())
	if DisplayServer.get_name() == "headless":
		var ensayo = load("res://pruebas/ensayo.gd").new()
		var ok: bool = await ensayo.ejecutar(self)
		await apagar_audio_de_prueba()
		get_tree().quit(0 if ok else 1)
		return
	else:
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/turno_inicio.png")
		ver_ronda()
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/turno_ronda.png")
		cerrar()
		for a in get_tree().get_nodes_in_group("interactivos"):
			if a.get_meta("id") in ["ticket", "monitor"]:
				usar(a)
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("/tmp/turno_" + a.get_meta("id") + ".png")
				cerrar()
		for punto in [
			[Vector3(-.17, 0, 4.27), Vector3(-.52, 1.1, -.62), "caja"],
			[Vector3(.35, 0, -5.6), Vector3(4.3, 1.55, -10), "playa"],
			[Vector3(3.07, 0, -6.26), Vector3(-.3, 1.63, -1), "frente"],
			[Vector3(8.94, 0, 3.5), Vector3(10.6, 1.56, -1.4), "bano"]
		]:
			nico.position = punto[0]
			nico.cam.look_at(punto[1])
			for i in 6:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			vista.get_texture().get_image().save_png("/tmp/turno_" + punto[2] + ".png")
	salir()
