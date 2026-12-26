extends Node
const Copy = preload("res://copy.gd")

const Taller = preload("res://taller.gd")
const Marca = preload("res://marca.gd")
const Relieve = preload("res://relieve.gd")
const Carga = preload("res://carga.gd")
## Capas de dibujo por habitación (número de capa, de 1 a 20): lo de adentro de la gomería, el baño y el
## depósito. La cámara que dibuja la vista apaga la capa cuando está donde las paredes lo tapan entero
## (habitaciones()). La 13 a la 17 las usa personas.gd para la luz de las caras.
const CAPA_GOMERIA := 20
const CAPA_BANO := 19
const CAPA_DEPOSITO := 18
## Lo que entra en el baño y en el depósito: cajas apenas metidas adentro de las paredes, así las paredes
## (que también se ven desde afuera) y las mallas fundidas por celda quedan en la capa de siempre.
const BANO := Rect2(9.15, -3.85, 2.7, 2.7)
const DEPOSITO := Rect2(5.1, .83, 3.3, 4.02)
## Un clic más corto que esto, con algo en la mano y un [E] a la vista, usa en vez de revolear.
const CLIC_CORTO := .15
var g := Taller.new()
var edificio = preload("res://edificio.gd").new()
var registro = preload("res://registro.gd").new()
var vecinos = preload("res://vecinos.gd").new()
var paseo = preload("res://paseo.gd").new()
var descanso = preload("res://descanso.gd").new()
var local = preload("res://interior.gd").new()
var playa = preload("res://playa.gd").new()
var nico = preload("res://nico.gd").new()
var sonido = preload("res://audio.gd").new()
var musica = preload("res://musica.gd").new()
var vista := SubViewport.new()
## La vista 3D escalada en la ventana.
var pantalla: TextureRect
var mundo := Node3D.new()
var hud = preload("res://hud.gd").new()
var celular
var libreta
## El director de la campaña «Ahora no» (dias.gd). Conserva el nombre que ya usan los demás sistemas.
var desvio = preload("res://dias.gd").new()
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
## Las manos de Nico en primera persona (manos.gd) y el facón del padre (facon.gd).
var manos = preload("res://manos.gd").new()
var facon = preload("res://facon.gd").new()
## Sectores, actores y miradores por cercanía a la cámara (cercania.gd, reglas en docs/Rendimiento.md).
var cercania = preload("res://cercania.gd").new()
## Los sistemas de «Ahora no». El corte los deja montados y en el reloj único, con el cuerpo mínimo; cada
## uno lo llena su paquete. La corriente es el único dueño de las luces de red (corriente.gd).
var corriente = preload("res://corriente.gd").new()
var linterna = preload("res://linterna.gd").new()
var tele = preload("res://tele.gd").new()
var fondo = preload("res://fondo.gd").new()
var tajamar = preload("res://tajamar.gd").new()
var cosas_nico = preload("res://cosas_nico.gd").new()
var generador = preload("res://generador.gd").new()
var culpa = preload("res://culpa.gd").new()
var acecho = preload("res://acecho.gd").new()
var sustos = preload("res://sustos.gd").new()
var persecucion = preload("res://persecucion.gd").new()
var finales = preload("res://finales.gd").new()
var verde = preload("res://estacion_vida.gd").new()
var afueras
## Caballos, vacas, cotorras, conejos, gallinas sueltas y gatos (animales.gd). Null sin afueras.
var animales
## Glow, tono, neón, charcos y reflejos (luces.gd). Null con --sin-luces.
var luces
var dev
var blanco: CollisionObject3D
var radio := false
var adentro := true
var leidas := {}
var lectura := ""
var pausa := false
var prueba := false
var _giro_contado := false
var carga: CanvasLayer
## El reloj único (registrar y tick): filas [orden, sistema], de menor a mayor.
var _reloj: Array = []
## Con true, una interfaz abierta (el Nokio) no frena a Nico: tick() sigue hasta el final.
var sin_congelar := false
## Lo que pide el perfil del equipo además de la calidad (equipo.PERFILES): una sola luz con sombra a la
## vez, y a cuántos metros deja de dibujarse lo chico de adentro (0: nunca).
var una_sombra := false
var _detalle := 0.0
var _detalle_pedido := 0.0
var _fundido_hecho := false
## Las lámparas que traen sombra (ni el sol ni el rayo) y las que la perdieron porque el sol está proyectando.
var _lamparas: Array = []
var _sin_sombra_de_dia := {}
var _sin_ventana := DisplayServer.get_name() == "headless"
## El campo visual con el que se calculó el cono de en_cuadro() y el coseno de su medio ángulo.
var _cono_fov := -1.0
var _cono_cos := 0.0
## Piezas que fundió _fundir_quietos() y en cuántas mallas quedaron.
var fundidas := Vector2i.ZERO
## La sincronización vertical y el tope de cuadros de antes de la primera carga (_soltar_cuadros()).
var _cuadros_previos: Array = []


func abrir_carga():
	process_mode = Node.PROCESS_MODE_DISABLED
	carga = Carga.new()
	add_child(carga)


## Detrás de la primera carga los cuadros no esperan al refresco de la pantalla: cada uno sólo tiene que
## dibujar las muestras del precalentado. Lo de Ajustes vuelve con equipo.arrancar().
func _soltar_cuadros():
	if _cuadros_previos.is_empty():
		_cuadros_previos = [DisplayServer.window_get_vsync_mode(), Engine.max_fps]
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0


func _devolver_cuadros():
	if _cuadros_previos.is_empty():
		return
	DisplayServer.window_set_vsync_mode(_cuadros_previos[0])
	Engine.max_fps = _cuadros_previos[1]
	_cuadros_previos.clear()


func cerrar_carga():
	carga.cerrar()
	carga = null
	process_mode = Node.PROCESS_MODE_INHERIT


func _ready():
	Carga.anotar("turno")
	get_tree().auto_accept_quit = false
	Marca.titular_ventana(get_window())
	prueba = depurar("--prueba")
	# El relieve de la 4.1 (relieve.gd). Con --sin-relieve (o TN_SIN_RELIEVE=1, para correr la batería)
	# queda el mundo llano de antes, para comparar.
	Relieve.activo = not ("--sin-relieve" in OS.get_cmdline_user_args() or OS.has_environment("TN_SIN_RELIEVE"))
	if not prueba and DisplayServer.get_name() != "headless":
		abrir_carga()
		_soltar_cuadros()
		await carga.tramo(Copy.t("carga.estacion"), .08)
	vista.size = Vector2i(576, 324)
	vista.own_world_3d = true
	vista.render_target_update_mode = SubViewport.UPDATE_DISABLED if carga else SubViewport.UPDATE_ALWAYS
	# La vista es chica y se agranda sin filtrar: sin multimuestreo, los cantos finos (zócalos, marcos,
	# filetes) saltan de un píxel a otro con el balanceo de la cámara. A 576x324 el 4x casi no cuesta.
	vista.msaa_3d = Viewport.MSAA_4X
	add_child(vista)
	vista.add_child(mundo)
	add_child(cercania)
	cercania.montar(self)
	ambiente()
	# La corriente va primero: lo que tiene luces de red se anota en ella al armarse.
	add_child(corriente)
	corriente.montar(self)
	registrar(corriente, -50)
	for bloque in [edificio, playa]:
		mundo.add_child(bloque)
		bloque.build(g)
		bloque.enchufar(corriente)
		if carga:
			await carga.paso(.11 if bloque == edificio else .13)
	mundo.add_child(local)
	await local.build(g, carga)
	local.enchufar(corriente)
	mundo.add_child(nico)
	mundo.add_child(sonido)
	mundo.add_child(musica)
	sonido.preparar_canales()
	ajustes.cargar(self)
	if carga:
		await carga.tramo(Copy.t("carga.audio"), .18)
		await sonido.precargar(carga)
	sonido.build(nico)
	sonido.enchufar(corriente)
	sonido.puertas = edificio.puertas
	nico.pisada.connect(func(): sonido.step(nico.position, adentro))
	if carga:
		await carga.tramo(Copy.t("carga.estacion"), .31)
	mundo.add_child(objetos)
	objetos.build(self)
	mundo.add_child(mate)
	mate.build(self, objetos)
	if carga:
		await carga.paso(0.34)
	mundo.add_child(tareas)
	tareas.build(self, objetos)
	if carga:
		await carga.paso(0.38)
	# Cigarrera, heladeras, bandeja de la ventanilla y cajón de la caja.
	mundo.add_child(mostrador)
	mostrador.build(self)
	mundo.add_child(gomeria)
	gomeria.build(self)
	if carga:
		await carga.paso(0.41)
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
		await afueras.build(self)
		# Los animales necesitan las afueras (las copas, lo caminable), el clima y el perro.
		animales = preload("res://animales.gd").new()
		mundo.add_child(animales)
		animales.montar(self)
	if carga:
		await carga.paso(0.63)
	# Lo que parece que se usa y no es de ningún sistema: teclas de luz, cajones, inodoro, café servido.
	mundo.add_child(utileria)
	utileria.build(self)
	mundo.add_child(descanso)
	manos.montar(self)
	mundo.add_child(facon)
	facon.montar(self)
	descanso.montar(self)
	# gancho de estacion_vida.gd: lo verde y lo cuidado del playón (4.1). Suma dos asientos a descanso.
	mundo.add_child(verde)
	verde.montar(self)
	pantalla = TextureRect.new()
	# Los microeventos de la hora muerta: necesitan el edificio, los objetos, la radio y el perro.
	mundo.add_child(inquietud)
	inquietud.build(self)
	if carga:
		await carga.paso(0.65)
	pantalla.texture = vista.get_texture()
	pantalla.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pantalla.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pantalla.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(pantalla)
	add_child(hud)
	hud.montar(self)
	celular = preload("res://celular.gd").new()
	celular.montar(self)
	libreta = preload("res://libreta.gd").new()
	hud.panel.add_child(libreta)
	libreta.hide()
	local.reloj_hud = hud.reloj
	add_child(conversacion)
	conversacion.montar(self)
	add_child(ui)
	ui.montar(hud)
	ui.instantaneo = prueba
	if carga:
		await carga.paso(0.67)
	add_child(ajustes)
	hud.menu.z_index = 10
	add_child(desvio)
	desvio.j = self
	add_child(historia)
	mundo.add_child(gente)
	gente.j = self
	# El reloj único, en el orden de siempre: la gente, el director y los avisos.
	registrar(gente, -40)
	registrar(historia)
	registrar(hud, 10)
	# Los sistemas de la campaña nueva, después del director: todavía vacíos, ya en el reloj.
	# Las cosas de Nico van antes del tajamar, que al reponerse les pregunta dónde está el celular de ella.
	for sistema in [linterna, tele, cosas_nico, fondo, tajamar, generador, culpa, acecho, sustos, persecucion, finales]:
		mundo.add_child(sistema)
		sistema.montar(self)
		registrar(sistema, 5)
	mundo.add_child(titulo)
	titulo.montar(self)
	mundo.add_child(direccion)
	direccion.montar(self)
	mundo.add_child(plano_final)
	plano_final.montar(self)
	clima.montar(self)
	if carga:
		await carga.paso(0.68)
	if not "--sin-luces" in OS.get_cmdline_user_args():
		luces = preload("res://luces.gd").new()
		mundo.add_child(luces)
		luces.build(self)
	# Ajustes ya cargó la calidad, pero el rayo, las afueras y las gotas de la portada se arman después.
	ajustes.equipo.aplicar()  # gancho de equipo.gd: antes, aplicar_calidad(ajustes.CALIDADES[...])
	if carga:
		_soltar_cuadros()
		await carga.paso(0.71)
	if not prueba:
		gente.build(g)
		historia.preparar(self, gente, ui)
	if carga:
		await carga.paso(0.73)
	mundo.add_child(paseo)
	paseo.montar(self)
	if carga:
		await carga.paso(0.75)
	if afueras and not prueba:
		mundo.add_child(vecinos)
		vecinos.montar(self)
	else:
		vecinos.free()
		vecinos = null
	if carga:
		await carga.paso(0.77)
	if not prueba:
		ajustes.montar()
		if not get_tree().has_meta(&"tn_ensayo"):
			historia.portada()
	else:
		call_deferred("probar")
	objetos.preparar_vistas()
	preload("res://aspecto.gd").new().montar(self)  # gancho de aspecto.gd: la capa de aspecto, antes de precalentar
	if carga:
		await carga.paso(.79)
	_separar_habitaciones()
	_acortar_letras()
	_fundir_quietos()
	Carga.anotar("fundido")
	if carga:
		await carga.tramo(Copy.t("carga.luces"), .81)
		await precalentar()
		Carga.anotar("titulo.calentar")
		await titulo.calentar(carga)
		Carga.anotar("equipo.arrancar")
		_devolver_cuadros()
		await ajustes.equipo.arrancar(carga)  # gancho de equipo.gd: mide el equipo una vez, detrás de la carga
		await carga.tramo(Copy.t("carga.lista"), 1.)
		cerrar_carga()
	# Los ensayos arrancan en forma sincrónica con el mundo listo.
	if not prueba and OS.is_debug_build() and ResourceLoader.exists("res://dev.gd"):
		# Con load: el export deja afuera dev.gd, escenas_dev.gd y areas_dev.gd.
		dev = load("res://dev.gd").new()
		add_child(dev)
		dev.montar(self)


## Las cámaras que muestran lo que ve Nico: la suya y la de las charlas. Son las únicas que dibujan la
## capa de la culpa.
func camaras_de_nico() -> Array:
	var lista: Array = [nico.cam]
	if conversacion.get("cam") is Camera3D:
		lista.append(conversacion.cam)
	return lista


## Todas las demás, una por una: las del monitor, el espejo de los charcos y los planos fijos. Ninguna
## puede dibujar la capa de la culpa: lo que ve una cámara ajena es lo que hay en el mundo.
func camaras_ajenas() -> Array:
	var lista: Array = local.camaras()
	if luces:
		lista.append_array(luces.camaras())
	for sistema in [titulo, plano_final]:
		if sistema.get("cam") is Camera3D:
			lista.append(sistema.cam)
	return lista


## Los argumentos de prueba (--prueba) solo cuentan en el editor y en los builds de depuración:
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


## Con todo armado, las piezas lisas que quedaron sueltas en lo que no se anima se funden contenedor por
## contenedor (taller.fundir_todo): cada una era una llamada de dibujo, otra en el mapa de sombras y otra
## más por la segunda luz con sombra que la toque. Los rigs (gente, perro, animales, manos, vehículos)
## no entran.
func _fundir_quietos():
	# Para comparar con y sin esta pasada (medicion/perfil_dibujo.gd --fotos).
	if depurar("--sin-fundir-quietos"):
		_fundido_hecho = true
		actualizar_detalle()
		return
	var deposito := Node3D.new()
	deposito.name = "Retirados"
	deposito.visible = false
	deposito.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(deposito)
	var raices: Array = [edificio, playa, local, tareas, mostrador, gomeria, mate, utileria, descanso, objetos, perro]
	for id in ["generador", "pilar"]:
		if cercania.sectores.has(id):
			raices.append(cercania.sectores[id].raiz)
	fundidas = g.fundir_todo(self, raices, deposito)
	_fundido_hecho = true
	actualizar_detalle()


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
	if una_sombra and not _lamparas.is_empty():
		repartir_sombras()


## Una sola colección de muestras, fuera del pueblo. Cada combinación de luz se
## dibuja en un cuadro distinto para atender la ventana entre compilaciones.
func precalentar():
	if DisplayServer.get_name() == "headless":
		return
	var cam := vista.get_camera_3d()
	vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	if cam == null:
		local._crt.render_target_update_mode = SubViewport.UPDATE_ONCE
		return
	pantalla.visible = false
	var previa := Camera3D.new()
	mundo.add_child(previa)
	previa.position = Vector3(0, 500, 0)
	previa.far = 1.
	previa.make_current()
	Carga.anotar("precalentar.muestras")
	var muestras: Node3D = g.calentar(mundo, previa)
	var luz := OmniLight3D.new()
	luz.omni_range = .03
	luz.light_energy = 0.
	previa.add_child(luz)
	luz.position = muestras.position
	# Dos pasadas con luz local. La sombra puntual y el espejo se preparan
	# en los encuadres reales, sin multiplicar todos los materiales por seis.
	var lista := muestras.get_children()
	for m in lista:
		m.hide()
	# TN_MEDIR_SOMBREADORES=1: de a una muestra, anotando cuánto tardó cada firma y de dónde sale.
	var medir := OS.has_environment("TN_MEDIR_SOMBREADORES")
	for pasada in 2:
		Carga.anotar("precalentar.pasada%d" % pasada)
		clima.calentar_rayo(pasada == 1)
		var lote := 1 if medir else (2 if pasada == 0 else 5)
		for a in range(0, lista.size(), lote):
			carga.avance(.82 + .05 * (pasada + float(a) / lista.size()))
			var fin := mini(a + lote, lista.size())
			for i in range(a, fin):
				lista[i].show()
			var desde := Time.get_ticks_usec()
			await RenderingServer.frame_post_draw
			if medir:
				var firma: String = lista[a].get_meta(&"firma", "?")
				var de: Array = g.origenes.get(firma, [])
				print(
					(
						"SOMBREADOR\t%d\t%d\t%s\t%d\t%s"
						% [pasada, (Time.get_ticks_usec() - desde) / 1000, firma, de.size(), de.slice(0, 6)]
					)
				)
			for i in range(a, fin):
				lista[i].hide()
	clima.calentar_rayo(false)
	muestras.free()
	luz.free()
	if luces:
		Carga.anotar("luces.preparar_vistas")
		await luces.preparar_vistas(carga)
	# Variantes concretas de la calle y de la cámara de seguridad.
	previa.far = cam.far
	previa.look_at_from_position(Vector3(3.63, 1.7, -5.66), Vector3(4.01, 1.34, -7.08))
	carga.avance(.98)
	await RenderingServer.frame_post_draw
	Carga.anotar("preparar_faro")
	await preparar_faro(previa)
	Carga.anotar("precalentar.fin")
	local._crt.render_target_update_mode = SubViewport.UPDATE_ONCE
	cam.make_current()
	previa.queue_free()
	await RenderingServer.frame_post_draw
	pantalla.visible = true


func preparar_faro(previa: Camera3D):
	# Alumbrar el asfalto una vez con la óptica real, sin subirse ni tocar su interruptor.
	var faro: SpotLight3D = paseo.bici.luz.duplicate()
	mundo.add_child(faro)
	faro.position = Vector3(4.85, .91, -6.57)
	faro.show()
	previa.look_at_from_position(Vector3(4.85, 1.48, -6.), Vector3(4.85, 1.24, -7.))
	for alcance in [1., 2., 3., 4., 6., 9., 12., previa.far]:
		previa.far = alcance
		await RenderingServer.frame_post_draw
	if luces and luces.espejo and luces.nivel == "alto":
		luces._reflejar(previa)
		luces.espejo.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
	faro.free()


## Aplica una fila de ajustes.CALIDADES: [multimuestreo, escala de la vista, sombras, lluvia, pasto,
## distancia]. Lo que no se toca en Alta queda igual que siempre.
func aplicar_calidad(c: Array):
	vista.msaa_3d = c[0]
	vista.size = Vector2i((Vector2(576, 324) * float(c[1])).round())
	# Solo el foco de la caja y el rayo proyectan sombra: se guarda cuál la tenía para poder volver.
	_lamparas.clear()
	_sin_sombra_de_dia.clear()
	for l in mundo.find_children("*", "Light3D", true, false):
		if not l.has_meta("sombra"):
			l.set_meta("sombra", l.shadow_enabled)
		l.shadow_enabled = l.get_meta("sombra") and c[2]
		if l.get_meta("sombra") and c[2] and not l is DirectionalLight3D:
			_lamparas.append(l)
	# Lo que el perfil del equipo pide además de la fila de calidad (equipo.PERFILES).
	var perfil: Dictionary = ajustes.equipo.vigente() if ajustes.equipo != null and ajustes.equipo.a != null else {}
	una_sombra = perfil.get("una_sombra", false)
	repartir_sombras()
	_detalle_pedido = perfil.get("detalle", 0.0)
	# Antes de fundir no: una pieza con rango y meta propios ya no se junta con sus hermanas.
	actualizar_detalle()
	clima.densidad(c[3])
	verde.calidad(c)  # gancho de estacion_vida.gd: menos cartas y menos alcance en los perfiles bajos
	if afueras:
		for n in afueras.get_children():
			if n is MultiMeshInstance3D and n.name.begins_with("pasto"):
				var mm: MultiMesh = n.multimesh
				mm.visible_instance_count = -1 if c[4] >= 1.0 else int(mm.instance_count * c[4])
		# Las matas del relieve ralean con el pasto (relieve.gd).
		if afueras.relieve:
			afueras.relieve.densidad(c[4])
		# Y las del monte del fondo, que además se cortan antes (fondo_monte.gd).
		if fondo.monte:
			fondo.monte.calidad(c[4], c[5])
		if fondo.techo:
			fondo.techo.calidad(c[4], c[5])
		for n in afueras.find_children("*", "GeometryInstance3D", true, false):
			if not n.has_meta("rango"):
				n.set_meta("rango", n.visibility_range_end)
			n.visibility_range_end = n.get_meta("rango") * c[5]
	# Glow, neón, charcos y reflejos siguen la misma calidad (Alta, Media o Baja).
	if luces:
		luces.calidad(ajustes.valores.calidad)


## Con un perfil de una sola sombra a la vez (`una_sombra`), mientras el sol proyecta no proyecta ninguna
## lámpara de las que traían sombra al aplicar la calidad (el foco de la caja), y cuando se va la
## recuperan. Se mira en cada cuadro (_process): son una o dos luces, y varios dueños prenden y apagan el
## sol sin avisar (la luz del día, el precalentado de cercanía). Sólo devuelve la sombra que ella misma
## sacó: la emergencia del corte y las linternas siguen con su propia regla.
func repartir_sombras():
	var sol: Light3D = desvio.luz.sol if desvio.get("luz") != null else null
	var de_dia: bool = una_sombra and sol != null and sol.visible and sol.shadow_enabled
	for l: Light3D in _lamparas:
		if not is_instance_valid(l):
			continue
		if de_dia and l.shadow_enabled:
			l.shadow_enabled = false
			_sin_sombra_de_dia[l] = true
		elif not de_dia and _sin_sombra_de_dia.has(l):
			_sin_sombra_de_dia.erase(l)
			l.shadow_enabled = l.get_meta("sombra", false)


## En el plano desde la ruta los objetos chicos quedan tras el vidrio, a más de
## 28 m. Las tomas cercanas siguen mostrando la caja y el mate completos.
func actualizar_detalle():
	if not _fundido_hecho:
		return
	_detallar(22.0 if titulo.activo and _detalle_pedido == 0.0 else _detalle_pedido)


## En los perfiles bajos, lo chico de adentro (lo que se agarra, la utilería del mostrador, del mate y de
## las tareas) deja de dibujarse a `metros` de la cámara; con 0, nunca. No toca lo que emite luz, las
## letras (tienen su propio rango) ni lo que ya traía un rango de otro dueño. Lo suelto comparte el rango
## con afueras._ocultar_interior(), que lee la meta `detalle`.
func _detallar(metros: float):
	if is_equal_approx(metros, _detalle):
		return
	_detalle = metros
	for raiz in [mostrador, mate, utileria, tareas, descanso, objetos]:
		for n: GeometryInstance3D in raiz.find_children("*", "GeometryInstance3D", true, false):
			if n is Label3D:
				continue
			if not n.has_meta("detalle"):
				if (n.visibility_range_end != 0.0 and raiz != objetos) or not _chico(n):
					continue
			if metros > 0.0:
				n.set_meta("detalle", metros)
			else:
				n.remove_meta("detalle")
			n.visibility_range_end = metros
			n.visibility_range_end_margin = 1.0 if metros > 0.0 else 0.0
	if afueras:
		afueras._ocultar_interior(afueras._lejos)


## Una malla de menos de setenta centímetros que no emite luz.
func _chico(n: GeometryInstance3D) -> bool:
	var m: Material = n.material_override
	if m is BaseMaterial3D and m.emission_enabled:
		return false
	var caja: AABB = n.global_transform * n.get_aabb() if n.is_inside_tree() else n.get_aabb()
	return caja.size.length() < .7


func ambiente():
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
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
		Vector4(6.94, -1.66, 3.55, 4.28),
		Vector4(10.4, 2.46, 3.34, 6.75),
		Vector4(0, 7.9, 19, 4.5)
	]:
		lluvia(zona)


# Las gotas las arma clima.gd en capas, para que la lluvia pueda subir y bajar. Las del playón son un
# sector: en el pueblo no se simulan (son partículas de CPU) ni se dibujan.
func lluvia(zona: Vector4):
	clima.zona(cercania.sector("lluvia_estacion", Rect2(-36, -32, 72, 60), 45.0), zona)


func interior(p: Vector3) -> bool:
	return (
		(absf(p.x) < 5 and p.z > -4 and p.z < 5)
		or (p.x >= 5 and p.x < 8.55 and p.z > .68 and p.z < 5)
		or (p.x > 9 and p.x < 12 and p.z > -4 and p.z < -1)
		or preload("res://hogar.gd").PLANTA.has_point(Vector2(p.x, p.z))
		or preload("res://casa_lito.gd").PLANTA.has_point(Vector2(p.x, p.z))
		or gomeria.interior(p)
	)


## Alguien puede estar viendo lo que hay en `p`: entra en el cuadro (en_cuadro) o el monitor de la caja
## está en pantalla y refrescando (ahí aparece cualquier cosa del playón). Sin ventana no hay cuadro: todo
## cuenta como visto, así las pruebas siguen midiendo la animación entera.
## Sirve para bajarle el ritmo a una animación que nadie ve; nunca para decidir algo de la historia.
func a_la_vista(p: Vector3, cerca := 12.0) -> bool:
	if _sin_ventana:
		return true
	var cam := vista.get_camera_3d()
	if cam == null or en_cuadro(cam, p, cerca):
		return true
	return local.monitor_a_la_vista(cam)


## `p` está a menos de `cerca` metros de la cámara (de cerca la sombra entra al cuadro aunque el cuerpo no)
## o adentro de su cono, con quince grados de margen.
func en_cuadro(cam: Camera3D, p: Vector3, cerca := 12.0) -> bool:
	var hacia := p - cam.global_position
	var d2 := hacia.length_squared()
	if d2 < cerca * cerca:
		return true
	if cam.fov != _cono_fov:
		_cono_fov = cam.fov
		var aspecto := float(vista.size.x) / maxf(vista.size.y, 1.0)
		var medio := atan(tan(deg_to_rad(cam.fov) * .5) * sqrt(1.0 + aspecto * aspecto))
		_cono_cos = cos(minf(medio + deg_to_rad(15.0), PI))
	return hacia.dot(-cam.global_basis.z) > _cono_cos * sqrt(d2)


## Suma un sistema al reloj único: algo con avanzar(dt) o, si no lo tiene, un nodo con su _process(dt).
## Un nodo que tiene los dos (su avanzar lo llama otro, con otra firma) registra su _process a mano:
## j.registrar(nodo._process). Entre los de igual orden corre primero el que se registró antes;
## registrarlo de nuevo lo cambia de lugar.
func registrar(sistema, orden := 0):
	quitar(sistema)
	var i := _reloj.size()
	while i > 0 and _reloj[i - 1][0] > orden:
		i -= 1
	_reloj.insert(i, [orden, sistema])


func quitar(sistema):
	for i in _reloj.size():
		if is_same(_reloj[i][1], sistema):
			_reloj.remove_at(i)
			return


func registrado(sistema) -> bool:
	for fila in _reloj:
		if is_same(fila[1], sistema):
			return true
	return false


## Un paso del reloj del juego. Lo llaman _physics_process y el arnés de las pruebas (j.tick(DT)): así una
## prueba ve correr lo mismo que el juego. Primero lo registrado, en orden; después, si no hay nada abierto
## en pantalla (o con sin_congelar), Nico y lo que cuelga de su mirada.
## Un sistema con avanzar(dt) no tiene otro reloj: si no está registrado, no corre. Un nodo que entra por
## su _process (la gente, el elenco, el HUD) lo mueve el motor cuadro a cuadro mientras no lo apague con
## set_process(false); acá sólo avanza cuando el motor no lo está haciendo (motor en false: los arneses).
func tick(dt: float, motor := false):
	for fila in _reloj.duplicate():
		var sistema = fila[1]
		if sistema is Callable:
			if not sistema.is_valid():
				quitar(sistema)
			elif not motor and sistema.get_object().is_processing():
				sistema.call(dt)
		elif not is_instance_valid(sistema):
			quitar(sistema)
		elif sistema.has_method("avanzar"):
			sistema.avanzar(dt)
		elif not motor and sistema.is_processing():
			sistema._process(dt)
	if (lectura != "" or ui.modo != "") and not sin_congelar:
		return
	nico.caminar(dt)
	paseo.paso(dt)
	adentro = interior(nico.position)
	sonido.set_inside(adentro)
	blanco = nico.apuntar(objetos.mano)
	# pista() termina siempre en hud.ayuda(): pasar antes por hud.foco() era medir el texto dos veces.
	pista()


func _physics_process(dt):
	if pausa or prueba:
		return
	tick(dt, true)


## El prompt de lo que se mira. Un cuerpo sin meta (o con null) no ofrece nada: nunca «null» en pantalla.
func rotulo(b) -> String:
	var con_facon: String = facon.rotulo(b)
	if con_facon != "":
		return con_facon
	if not is_instance_valid(b) or not b.has_meta("prompt"):
		return ""
	if b.get_meta("id", "") == "fijo" and desvio.activo and desvio.llamadas.linea_atendida == "fijo":
		return ""
	if b.get_meta("id", "") == "tajamar_agua" and not tajamar.decide_celular():
		return ""
	# El jueves Sergio escucha a Irma. El actor conserva el rótulo genérico de otros turnos.
	if desvio.activo and desvio.fase == "jue_turno" and b.get_meta("id", "") == "sergio":
		return ""
	# El sábado el camionero espera el surtidor: lo que se le puede hacer lo dice el día.
	if desvio.activo and desvio.fase == "sab_turno" and b.get_meta("id", "") == "cliente":
		return ""
	# Con Julián atrás las puertas las maneja la persecución; las trancas tienen su propia zona.
	if persecucion.activa and edificio.puertas.has(str(b.get_meta("id", ""))):
		return ""
	# Con Cacho se habla sólo cuando el día o la calle le dan un tema.
	if desvio.activo and b.get_meta("id", "") == "vec_borracho":
		return ""
	var r = b.get_meta("prompt")
	return "" if r == null else str(r).strip_edges()


# Arma la línea de ayuda con lo que se mira y lo que hay en la mano. Lo que es siempre igual (dejar,
# tirar, inspeccionar, girar) se deja de nombrar cuando ya se usó unas veces: queda lo de este momento.
func pista():
	var mano = objetos.mano
	var texto := ""
	var usar: String = hud.tecla("usar")
	if desvio.activo and tajamar.decide_celular():
		hud.ayuda(Copy.t("cosas.celular_cami.nombre").to_upper() + "\n" + usar + tajamar.texto("tajamar_agua"), true)
		return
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
		if r == "":
			r = manos.trago(mano)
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
	texto = facon.pista(paseo.pista(descanso.pista(texto)), blanco)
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
		Input.MOUSE_MODE_VISIBLE
		if valor or ui.modo != "" or lectura in ["bolsillos", "sms", "ronda", "diario", "desvio_mapa", "charlas"]
		else Input.MOUSE_MODE_CAPTURED
	)
	# También se detienen la máquina de escribir y la entrada de los subtítulos.
	ui.process_mode = mundo.process_mode
	ui.visible = not valor or ui.sobre_negro()
	# «Volver a la caja» destraba a Nico en el turno; en una charla, el celular o un cartel lo sacaría de
	# la escena.
	hud.boton_caja.disabled = ui.modo != "" or conversacion.activo or (historia.activo and historia.etapa == "fin")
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
	if lectura not in ["bolsillos", "sms", "ronda", "diario", "desvio_mapa", "charlas"] or not event is InputEventMouse:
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
	if lectura == "sms":
		celular.entrada(event)
		get_viewport().set_input_as_handled()
		return
	if libreta.entrada(event):
		get_viewport().set_input_as_handled()
		return
	if desvio.activo and tecla and lectura in ["ronda", "diario"] and event.keycode in [KEY_LEFT, KEY_RIGHT]:
		if lectura == "ronda":
			desvio.diario()
		else:
			desvio.ronda()
		get_viewport().set_input_as_handled()
		return
	if (
		desvio.activo
		and tecla
		and event.keycode in [KEY_M, KEY_F6]
		and lectura in ["", "ronda", "diario", "desvio_mapa", "charlas"]
	):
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
		if (
			click
			or (tecla and event.keycode in [KEY_E, KEY_TAB, KEY_SPACE, KEY_ENTER])
			or (lectura == "sms" and tecla and event.keycode == KEY_C)
		):
			cerrar()
		return
	if desvio.activo and tajamar.decide_celular():
		objetos.carga = -1.0
		tareas.frotando = false
		if objetos.mirando:
			objetos.inspeccionar(false)
		if event is InputEventMouseButton:
			nico.enfocar = false
			return
		if tecla:
			if event.keycode == KEY_E:
				tajamar.tirar_celular()
				return
			if event.keycode == KEY_C:
				historia.celular()
				return
			if event.keycode in [KEY_R, KEY_Q, KEY_T, KEY_Z, KEY_X]:
				return
	if descanso.entrada(event):
		return
	if facon.entrada(event):
		get_viewport().set_input_as_handled()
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
			if not utileria.tomar(mano) and not manos.tomar(mano):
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
		if tareas.accion(mano, blanco) == Copy.t("tareas.accion.reponer"):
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
	libreta.cerrar()
	if lectura == "sms":
		celular.cerrar()
	if lectura == "desvio_mapa":
		desvio.mapa.cerrar()
	if lectura == "bolsillos":
		paseo.cerrar()
	lectura = ""
	hud.cerrar()


func ver(id: String, titulo: String, contenido: String, textura = null):
	if lectura == "sms" and id != "sms":
		celular.cerrar()
	lectura = id
	tareas.frotando = false
	nico.enfocar = false
	hud.leer(titulo, contenido, textura)
	libreta.mostrar(self, id, contenido)


func ronda_completa() -> bool:
	return leidas.has_all(["auto", "lavabo", "ticket"])


func ver_ronda():
	var texto := Copy.t("exploracion.sergio_dejo_anotado") + "\n\n"
	for i in [
		["ticket", Copy.t("exploracion.leer_duplicado_caja")],
		["auto", Copy.t("exploracion.comparar_patente_renault")],
		["lavabo", Copy.t("exploracion.cerrar_canilla_bano")]
	]:
		texto += ("[ x ]    " if leidas.has(i[0]) else "[    ]    ") + i[1] + "\n"
	texto += (
		"\n"
		+ (Copy.t("exploracion.fin_ronda_podes") if ronda_completa() else Copy.t("exploracion.bano_llega_deposito"))
	)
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
	if id == "fijo" and desvio.activo and desvio.llamadas.linea_atendida == "fijo":
		return
	registro.usar(historia, id)
	if dev:
		dev.anotar("Usar  /  " + id)
	if facon.usar(a):
		return
	manos.al_usar(a)
	if desvio.activo and desvio.accion(id):
		return
	if paseo.accion(id) or (vecinos and vecinos.accion(id)):
		return
	if animales and animales.accion(id):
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
	if gomeria.accion(id):
		return
	if afueras and afueras.accion(id):
		return
	if verde.accion(id):
		return
	if utileria.usar(a):
		return
	if edificio.puertas.has(id):
		accion_puerta(id)
		return
	leidas[id] = true
	match id:
		"caja":
			sonido.play_fx("caja", pos)
			hud.aviso(Copy.t("mundo.caja.treinta_super") if local.papel.visible else Copy.t("mundo.caja.sin_venta"))
		"ticket":
			sonido.play_fx("papel", pos)
			ver(
				id,
				Copy.t("mundo.ticket.titulo"),
				Copy.t("mundo.ticket.cuerpo", {"hora": "01:17", "pie": Copy.t("mundo.ticket.pie")})
			)
		"monitor":
			if local._crt:
				ver(id, Copy.t("mundo.monitor.camara_01_playon"), "", local._crt.get_texture())
			else:
				hud.aviso(Copy.t("mundo.monitor.desde_aca_veia"))
		"auto":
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
			# Sólo en exploración hay un relevo a las seis. La campaña cierra antes de medianoche.
			var falta := 360 - int(historia.minutos)
			if desvio.activo or falta < 60 or falta >= 360:
				hud.aviso(Copy.t("mundo.cafe.doble"))
			else:
				var horas := Copy.t("mundo.cafe.numeros").split(",")
				var n := int(falta / 60)
				if falta % 60 >= 30:
					hud.aviso(Copy.t("mundo.cafe.casi_horas", {"n": horas[n]}))
				elif n > 1:
					hud.aviso(Copy.t("mundo.cafe.mas_horas", {"n": horas[n - 1]}))
				else:
					hud.aviso(Copy.t("mundo.cafe.una_hora"))
		"fijo":
			sonido.play_fx("clic", pos)
			hud.aviso(Copy.t("exploracion.habia_tono_deje"))
		"lavabo":
			# La primera vez cierra la gotera de la ronda; después la canilla abre y cierra de verdad.
			var dice: String = utileria.lavabo(a)
			if dice != "":
				hud.aviso(dice)
		"rejilla":
			hud.aviso(Copy.t("mundo.rejilla.desde_bano_escuchaba"))
		"ventana":
			hud.aviso(Copy.t("mundo.ventana.bandeja"))
		"ruta":
			hud.aviso(Copy.t("mundo.ruta.kilometro"))
		"surtidor1", "surtidor2":
			sonido.play_fx("surtidor", pos)
			if id == "surtidor1":
				hud.aviso(Copy.t("mundo.surtidor1.este_no_habia"))
			else:
				hud.aviso(Copy.t("mundo.surtidor1.carga_super"))
		_:
			# Telemetría: nada respondió a la E sobre este blanco.
			registro.rechazo(historia, id)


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
	# La portada que sigue no toma la E de quien venía pasando carteles.
	get_tree().set_meta(&"tn_gracia_portada", reiniciar)
	if not reiniciar:
		await _apagar_audio()
		get_tree().quit()
		return
	sonido.apagar()
	if DisplayServer.get_name() != "headless":
		abrir_carga()
		await carga.tramo(Copy.t("carga.titulo"), .04)
	else:
		await get_tree().create_timer(.12).timeout
	get_tree().reload_current_scene()


func apagar_audio_de_prueba():
	await _apagar_audio()


func _apagar_audio():
	# Evita que el clima o el perro generen otra voz mientras se vacía el audio.
	process_mode = Node.PROCESS_MODE_DISABLED
	sonido.apagar()
	# Lo que no es de sonido (la música, la tele, la inquietud, el generador) también se calla: un
	# reproductor sonando al salir deja recursos sin liberar y Godot lo anota como error.
	if get("musica"):
		musica.callar()
	for tipo in ["AudioStreamPlayer", "AudioStreamPlayer3D"]:
		for fuente in get_tree().root.find_children("*", tipo, true, false):
			fuente.stop()
	# El reloj acelerado de las pruebas no acelera el hilo de audio.
	var limite := Time.get_ticks_msec() + 230
	while Time.get_ticks_msec() < limite:
		await get_tree().process_frame
		if DisplayServer.get_name() == "headless":
			OS.delay_msec(6)


func probar():
	await get_tree().physics_frame
	await get_tree().physics_frame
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
