extends Node3D
const Copy = preload("res://copy.gd")
## Gomería El Cruce: el galpón de Tito, detrás del descanso y al costado del shop.
## Las coordenadas del mobiliario son locales al centro del galpón. El frente mira a la ruta (-z).
const CENTRO := Vector3(-12.5, 0, 6.1)
const ROJO := "#993a26"
const HUESO := "#dfd3a9"
const HIERRO := "#384144"
const VERDE := "#2d514d"
const GOMA := "#191b20"
const MADERA := "#6b5038"
const ALTO := 2.4
## El vano de la persiana, del ancho de un auto con aire a los costados: da al acceso pintado del playón
## (playa.gd ACCESO_TALLER).
const ANCHO := 2.9
const EJE := -1.55
const BATEA := Vector3(.04, 0, .95)
const FRENTE := -2.5
## El cartón de Tito, en el paño que queda entre el vano y la ventana.
const CARTON := .48
const MEDIA := .92
var j
var g
var pista := false
var abierta := false
var encendida := false
## Sin corriente en la gomería: lo avisa la corriente.
var sin_red := false
var _tarde := false
var _altura := 0.0
var _motor: Tween
var _giro: Tween
var _parpadeo: Tween
var _puerta: StaticBody3D
var _accion: Area3D
var _lamas: Array[MeshInstance3D] = []
var _cadena: MeshInstance3D
var _rueda := Node3D.new()
var _llave: MeshInstance3D
var _luz: OmniLight3D
var _tubo: MeshInstance3D
var _zumbido: AudioStreamPlayer3D
var _velador: OmniLight3D
## Botas mojadas pintadas en el piso del galpón: aparecen (fuerza 1) recién a las 03:12.
var _rastros: Array = []
var _usos := {}


func build(juego):
	j = juego
	g = j.g
	position = CENTRO
	_galpon()
	_persiana()
	_banco()
	_escritorio()
	_balanceadora()
	_compresor()
	_cubiertas()
	_piso()
	_luces()
	_lluvia()
	_huellas()
	g.fundir(self)


func interior(p: Vector3) -> bool:
	var local := p - CENTRO
	return absf(local.x) < 3.3 and absf(local.z) < 2.5


func _uso(id: String, txt: String, pos: Vector3, tam: Vector3) -> Area3D:
	var a: Area3D = g.action(self, pos, tam, id, txt)
	_usos[id] = a
	return a


func _galpon():
	# El piso pintado queda cuatro milímetros arriba del playón. No se nota el escalón.
	var piso: MeshInstance3D = g.box(self, Vector3(0, -.014, 0), Vector3(6.6, .036, 5), "#6e675a")
	var liso := StandardMaterial3D.new()
	liso.albedo_color = Color("#6e675a")
	liso.roughness = .92
	g.piso(piso, liso, Rect2(CENTRO.x - 3.3, CENTRO.z - 2.5, 6.6, 5), CENTRO.y + .004)
	g.box(self, Vector3(0, 3.21, 0), Vector3(7, .18, 5.45), HIERRO, true)
	g.box(self, Vector3(0, 3.105, 0), Vector3(6.46, .03, 4.86), "#5b5f5c")
	g.box(self, Vector3(0, 1.56, 2.5), Vector3(6.68, 3.12, .14), HUESO, true).material_override = j.edificio.pared
	for x in [-3.3, 3.3]:
		g.box(self, Vector3(x, 1.56, 0), Vector3(.14, 3.12, 5.1), HUESO, true).material_override = j.edificio.pared
		g.box(self, Vector3(x, .55, 0), Vector3(.158, 1.1, 5.11), VERDE)
		g.box(self, Vector3(x, 1.18, 0), Vector3(.158, .068, 5.11), ROJO)
	g.box(self, Vector3(0, .55, 2.5), Vector3(6.61, 1.1, .158), VERDE)
	g.box(self, Vector3(0, 1.18, 2.5), Vector3(6.61, .068, .158), ROJO)
	for z in [-1.5, .0, 1.5]:
		g.box(self, Vector3(0, 3.0, z), Vector3(6.46, .18, .1), HIERRO)
	# Frente: un paño ciego, la ventana que da al descanso, otro paño y el vano de la persiana.
	for datos in [[2.97, .66], [.49, 1.18], [-3.15, .3]]:
		g.box(self, Vector3(datos[0], 1.56, FRENTE), Vector3(datos[1], 3.12, .14), VERDE, true)
	g.box(self, Vector3(1.86, .59, FRENTE), Vector3(1.56, 1.18, .14), VERDE, true)
	g.box(self, Vector3(0, 2.76, FRENTE), Vector3(6.65, .72, .15), HIERRO, true)
	var vidrio: MeshInstance3D = g.box(self, Vector3(1.86, 1.79, FRENTE), Vector3(1.56, 1.22, .02), HIERRO, true)
	vidrio.material_override = j.edificio.vidrio
	vidrio.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for x in [1.08, 1.86, 2.64]:
		g.box(self, Vector3(x, 1.79, FRENTE), Vector3(.055, 1.23, .17), HIERRO)
	for y in [1.18, 1.81, 2.39]:
		g.box(self, Vector3(1.86, y, FRENTE), Vector3(1.69, .05, .17), HIERRO)
	# El alféizar sobresale 3 mm del paño de abajo: con la tapa en el mismo plano titilaban.
	g.box(self, Vector3(1.86, 1.153, -2.59), Vector3(1.76, .06, .2), "#8c8062")
	# Chapa pintada a mano bajo el alero, en su bastidor de hierro ángulo, y el costado que se ve desde el
	# shop pintado directo sobre el revoque (herramientas/carteles.py).
	g.bastidor(self, Vector3(0, 2.78, -2.64), g.tam_cartel("gomeria_frente"), PI, HIERRO, .03, .06)
	g.letrero(self, "gomeria_frente", Vector3(0, 2.78, -2.64), PI)
	g.letrero(self, "gomeria_costado", Vector3(3.376, 1.99, 0), PI / 2)
	# El cartón de Tito, colgado de un clavo con alambre.
	g.box(self, Vector3(CARTON, 1.64, -2.574), Vector3(1.12, .5, .008), "#7a5c3a")
	g.letrero(self, "gomeria_cerrado", Vector3(CARTON, 1.64, -2.581), PI)
	g.box(self, Vector3(CARTON, 2.05, -2.58), Vector3(.02, .02, .02), HIERRO)
	for s in [-1, 1]:
		var alambre: MeshInstance3D = g.box(
			self, Vector3(CARTON + s * .2575, 1.95, -2.586), Vector3(.005, .55, .005), "#9a988e"
		)
		alambre.rotation.z = s * 1.2
	# El del lado del shop va casi en la esquina y alcanza más: es lo que alumbra la vuelta al local de noche.
	for x in [EJE, 2.4]:
		g.box(self, Vector3(x, 3.33, -2.86), Vector3(.04, .05, .5), HIERRO)
		g.box(self, Vector3(x, 3.27, -3.1), Vector3(.4, .1, .17), HIERRO)
		g.box(self, Vector3(x, 3.212, -3.1), Vector3(.34, .02, .13), "#ffd7a0", false, 1.35)
		g.light(self, Vector3(x, 2.98, -3.18), "#ffd096", 1.1 if x == EJE else 1.3, 3.4 if x == EJE else 5.4)


func _persiana():
	_puerta = StaticBody3D.new()
	add_child(_puerta)
	g.shape(_puerta, Vector3(ANCHO, ALTO, .1))
	for i in 15:
		var chapa: MeshInstance3D = g.box(
			self, Vector3(EJE, 0, FRENTE), Vector3(ANCHO, .158, .074), HIERRO if i == 0 else "#687272"
		)
		_lamas.append(chapa)
	# Guías laterales, cajón del rollo y la cadena del lado de adentro.
	for x in [EJE - ANCHO * .5 - .02, EJE + ANCHO * .5 + .02]:
		g.box(self, Vector3(x, ALTO * .5, FRENTE), Vector3(.05, ALTO, .12), HIERRO)
	g.box(self, Vector3(EJE, 2.58, -2.33), Vector3(ANCHO + .1, .34, .3), HIERRO)
	g.box(self, Vector3(-3.07, 2.4, -2.3), Vector3(.06, .04, .06), HIERRO)
	_cadena = g.box(self, Vector3(-3.07, 1.82, -2.3), Vector3(.022, 1.1, .022), "#b3ac8b")
	g.box(self, Vector3(EJE, ALTO + .01, FRENTE), Vector3(ANCHO + .1, .02, .16), HIERRO)
	_accion = _uso("gom_persiana", Copy.t("gomeria.accion.levantar_persiana"), Vector3.ZERO, Vector3.ONE)
	_mover(0.0)
	_ajustar_uso()


func _ajustar_uso():
	# Arriba solo queda la cadena. Nada intercepta el rayo al cruzar.
	var forma: BoxShape3D = _accion.get_child(0).shape
	if abierta:
		_accion.position = Vector3(-3.09, 1.6, -2.3)
		forma.size = Vector3(.3, 1.3, .36)
	else:
		_accion.position = Vector3(EJE, 1.2, FRENTE)
		forma.size = Vector3(ANCHO + .2, ALTO, .36)
	_accion.set_meta(
		"prompt", Copy.t("gomeria.accion.bajar_persiana") if abierta else Copy.t("gomeria.accion.levantar_persiana")
	)


func _mover(y: float):
	_altura = y
	_puerta.position = Vector3(EJE, ALTO * .5 + y, FRENTE)
	_cadena.position.y = 1.82 - .12 * sin(PI * y / ALTO)
	for i in _lamas.size():
		var base := y + i * .16
		var alto := minf(.158, ALTO - base)
		var lama := _lamas[i]
		lama.visible = alto > .01
		if lama.visible:
			lama.scale.y = alto
			lama.position.y = base + alto * .5


func _en_paso() -> bool:
	var p: Vector3 = j.nico.position - CENTRO
	return absf(p.z - FRENTE) < .58 and absf(p.x - EJE) < ANCHO * .5 + .3


## Algo suelto en el vano (un balde, un cono): la persiana no baja encima ni lo deja metido en la chapa.
func _obstruida() -> bool:
	var forma := BoxShape3D.new()
	forma.size = Vector3(ANCHO, ALTO, .3)
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = forma
	consulta.transform = Transform3D(global_basis, to_global(Vector3(EJE, ALTO * .5, FRENTE)))
	consulta.collision_mask = 4
	# Lo que Nico tiene en la mano no cuenta: va con él y no choca con la chapa.
	if j.objetos.mano:
		consulta.exclude = [j.objetos.mano.get_rid()]
	return not get_world_3d().direct_space_state.intersect_shape(consulta, 1).is_empty()


func _correr(abrir: bool, hasta: float = -1.0):
	abierta = abrir
	_ajustar_uso()
	if _motor and _motor.is_valid():
		_motor.kill()
	j.sonido.play_fx("persiana", to_global(Vector3(EJE, 2.2, FRENTE)))
	if hasta < 0:
		hasta = ALTO if abrir else 0.0
	_motor = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_motor.tween_method(_mover, _altura, hasta, 1.2 * absf(hasta - _altura) / ALTO + .15).set_trans(Tween.TRANS_SINE)


func _physics_process(_dt: float):
	# Si alguien cruza (o algo cae) mientras baja, vuelve a subir en vez de atraparlo.
	if not abierta and _motor and _motor.is_running() and (_en_paso() or _obstruida()):
		_correr(true)


func _banco():
	g.box(self, Vector3(.99, .49, 2.0), Vector3(3.8, .98, .83), "#514131", true)
	g.box(self, Vector3(.99, 1.025, 2.0), Vector3(3.92, .09, .89), "#ab8860")
	for x in [-.3, .97, 2.23]:
		g.box(self, Vector3(x, .53, 1.578), Vector3(1.18, .76, .02), VERDE)
		g.box(self, Vector3(x, .75, 1.56), Vector3(.33, .037, .03), "#a5977a")
	# Panel de herramientas: llaves combinadas, una cruz y la pistola de aire.
	g.box(self, Vector3(.6, 1.92, 2.39), Vector3(1.78, 1.0, .06), "#5a4a36")
	for i in 6:
		var x := -.07 + i * .2
		var tam := .26 + .035 * i
		g.box(self, Vector3(x, 2.3 - tam * .5, 2.345), Vector3(.036, tam, .02), "#979893")
		g.cyl(self, Vector3(x, 2.3, 2.335), .045, .02, "#babbaa").rotation.x = PI / 2
		g.cyl(self, Vector3(x, 2.3 - tam, 2.335), .04, .02, "#babbaa").rotation.x = PI / 2
	for yaw in [0.0, PI / 2]:
		g.box(self, Vector3(1.38, 1.78, 2.345), Vector3(.5, .03, .02), HIERRO).rotation.z = yaw + PI / 4
	g.box(self, Vector3(1.02, 1.62, 2.33), Vector3(.09, .24, .05), ROJO)
	g.box(self, Vector3(1.02, 1.76, 2.31), Vector3(.24, .08, .08), ROJO)
	# Arriba del banco: latas de solución, parches, un gato carrito al pie.
	for i in 4:
		var p := Vector3(-.64 + i * .19, 1.175, 2.1 - .05 * (i % 2))
		g.cyl(self, p, .07, .21, ROJO if i % 2 else "#c39231", 10)
		g.cyl(self, p + Vector3.UP * .11, .072, .012, "#b7b99e", 10)
	g.box(self, Vector3(.2, 1.09, 1.86), Vector3(.32, .04, .2), "#7e6f4d")
	g.label(self, Copy.t("cartel.parches"), Vector3(.2, 1.112, 1.86), .24, "#2b2620", 0.0).rotation.x = -PI / 2
	var llanta: MeshInstance3D = g.cyl(self, Vector3(1.75, 1.153, 2.0), .21, .165, "#a7aca8", 16)
	g.cyl(self, Vector3(1.75, 1.238, 2.0), .06, .006, HIERRO, 8)
	llanta.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for x in [2.35, 2.58]:
		g.box(self, Vector3(x, 1.075, 1.9), Vector3(.05, .01, .32), HIERRO).rotation.y = .4
	# Batea con agua turbia para buscar la pinchadura.
	g.cyl(self, BATEA + Vector3.UP * .21, .36, .42, "#4b5257", 12)
	var agua: MeshInstance3D = g.cyl(self, BATEA + Vector3.UP * .37, .33, .01, "#1d2a2c", 12)
	agua.material_override = g.material("#22343a")
	var batea := StaticBody3D.new()
	add_child(batea)
	batea.position = BATEA + Vector3.UP * .21
	g.shape(batea, Vector3(.66, .42, .66))
	# Gato carrito bajo el banco, con la palanca hacia afuera.
	g.box(self, Vector3(2.55, .09, 1.2), Vector3(.3, .14, .62), ROJO)
	g.box(self, Vector3(2.55, .25, .84), Vector3(.03, .03, .5), HIERRO).rotation.x = .6


func _escritorio():
	# Escritorio chico contra el costado del shop, con el libro de trabajos abierto.
	var c := Vector3(2.88, 0, .3)
	g.box(self, c + Vector3(0, .745, 0), Vector3(.62, .04, 1.12), MADERA, true)
	for dx in [-.27, .27]:
		for dz in [-.52, .52]:
			g.box(self, c + Vector3(dx, .36, dz), Vector3(.04, .725, .04), "#3c2e22")
	g.box(self, c + Vector3(0, .6, .3), Vector3(.56, .2, .46), "#5a432f")
	g.box(self, c + Vector3(-.29, .6, .3), Vector3(.012, .03, .12), "#b7a77f")
	# Silla de caño.
	g.box(self, c + Vector3(-.62, .44, -.05), Vector3(.4, .04, .4), "#2a3133")
	g.box(self, c + Vector3(-.82, .72, -.05), Vector3(.03, .42, .38), "#2a3133")
	for dx in [-.18, .18]:
		for dz in [-.18, .18]:
			g.box(self, c + Vector3(-.62 + dx, .21, -.05 + dz), Vector3(.022, .42, .022), "#9aa0a0")
	# Libro de trabajos, birome y un mate frío.
	var libro := c + Vector3(-.06, .768, -.12)
	g.box(self, libro, Vector3(.3, .008, .44), "#3e2a2a")
	for dz in [-.105, .105]:
		g.box(self, libro + Vector3(0, .009, dz), Vector3(.28, .008, .2), "#e3dbc0")
		for i in 6:
			g.box(self, libro + Vector3(.09 - i * .035, .0137, dz), Vector3(.004, .001, .15 - .03 * (i % 2)), "#4a4f6b")
	g.box(self, libro + Vector3(-.05, .018, .24), Vector3(.13, .008, .008), "#1b3d79").rotation.y = .3
	_uso("gom_libro", Copy.t("gomeria.accion.leer_libro_trabajos"), libro + Vector3(0, .07, 0), Vector3(.42, .2, .52))
	g.cyl(self, c + Vector3(.1, .81, .36), .04, .09, "#6c4a2a", 10)
	g.cyl(self, c + Vector3(.1, .858, .36), .031, .006, "#4d6b2a", 10)
	g.box(self, c + Vector3(.11, .9, .35), Vector3(.006, .14, .006), "#c9c9c0").rotation.z = .25
	# Radio portátil apagada y el velador que Tito deja prendido.
	g.box(self, c + Vector3(.14, .86, -.4), Vector3(.12, .19, .3), "#26282a")
	g.box(self, c + Vector3(.075, .88, -.4), Vector3(.006, .07, .2), "#8d8a7d")
	g.box(self, c + Vector3(.17, 1.1, -.46), Vector3(.006, .3, .006), "#babbaa").rotation.x = -.3
	g.cyl(self, c + Vector3(.18, .775, .02), .07, .02, HIERRO, 10)
	g.box(self, c + Vector3(.18, .92, .02), Vector3(.015, .28, .015), HIERRO)
	g.cyl(self, c + Vector3(.12, 1.04, .02), .09, .1, "#3b5d4f", 10).rotation.z = .5
	_velador = g.light(self, c + Vector3(-.02, .95, .02), "#ffcf8e", .65, 1.5)
	# Almanaque de la casa de repuestos, noviembre de 2006.
	# El 1 de noviembre de 2006 cayó miércoles; la grilla y los días tachados están en la pintura.
	g.box(self, Vector3(3.222, 1.62, .3), Vector3(.004, .67, .47), "#5a4a36")
	g.letrero(self, "gomeria_almanaque", Vector3(3.217, 1.62, .3), -PI / 2)
	var marcado: Vector2 = g.punto_cartel("gomeria_almanaque", "dia_marcado")
	var aro := MeshInstance3D.new()
	var birome := TorusMesh.new()
	birome.inner_radius = .021
	birome.outer_radius = .026
	birome.rings = 12
	birome.ring_segments = 4
	aro.mesh = birome
	aro.material_override = g.material("#2a3fa0")
	aro.position = Vector3(3.212, 1.62 + marcado.y, .3 + marcado.x)
	aro.rotation.z = PI / 2
	add_child(aro)
	_uso("gom_calendario", Copy.t("gomeria.accion.mirar_almanaque"), Vector3(3.17, 1.62, .3), Vector3(.12, .7, .5))
	# Afiche del Mundial pegado con cinta, ya amarillento.
	g.letrero(self, "gomeria_mundial", Vector3(-3.224, 1.85, 1.45), PI / 2).rotation.z = .018


func _balanceadora():
	# De espaldas al cartel de cerrado, del lado del compresor. Dejar libre el carril.
	var base := Vector3(.51, 0, -1.88)
	g.box(self, base + Vector3.UP * .49, Vector3(.98, .98, .93), ROJO, true)
	g.box(self, base + Vector3(0, .985, 0), Vector3(1.02, .03, .97), "#7a2f20")
	g.box(self, base + Vector3(0, 1.48, -.29), Vector3(.71, .96, .32), HIERRO)
	g.box(self, base + Vector3(0, 1.86, -.08), Vector3(.98, .36, .3), VERDE)
	g.letrero(self, "gomeria_balansur", base + Vector3(0, 1.86, .074), 0.0)
	g.cyl(self, base + Vector3(0, 1.25, .03), .05, .34, "#99978c", 8).rotation.x = PI / 2
	add_child(_rueda)
	_rueda.position = base + Vector3(0, 1.25, .3)
	_rueda.rotation.y = PI
	var rueda := MeshInstance3D.new()
	rueda.mesh = _aro()
	rueda.material_override = g.material(GOMA)
	rueda.rotation.x = PI / 2
	_rueda.add_child(rueda)
	for lado in [-1, 1]:
		g.cyl(_rueda, Vector3(0, 0, .07 * lado), .2, .016, "#99978c", 16).rotation.x = PI / 2
	for i in 6:
		var a := i * TAU / 6.0
		g.cyl(_rueda, Vector3(.13 * cos(a), .13 * sin(a), -.08), .03, .01, HIERRO, 8).rotation.x = PI / 2
	g.box(_rueda, Vector3(0, .37, -.11), Vector3(.03, .05, .008), "#d9b547")
	_uso("gom_rueda", Copy.t("gomeria.accion.hacer_girar_rueda"), _rueda.position, Vector3(.8, .8, .3))


func _aro() -> TorusMesh:
	var aro := TorusMesh.new()
	aro.rings = 16
	aro.ring_segments = 8
	aro.inner_radius = .173
	aro.outer_radius = .389
	return aro


func _compresor():
	# Compresor de pie contra la pared, al lado de la ventana.
	var c := Vector3(2.72, 0, -1.55)
	var tanque: MeshInstance3D = g.cyl(self, c + Vector3(0, .37, 0), .27, 1.0, ROJO, 14)
	tanque.rotation.x = PI / 2
	for dz in [-.36, .36]:
		g.box(self, c + Vector3(0, .05, dz), Vector3(.36, .1, .06), HIERRO)
	g.box(self, c + Vector3(0, .7, -.05), Vector3(.3, .1, .6), HIERRO)
	g.box(self, c + Vector3(0, .85, .12), Vector3(.24, .22, .24), "#2c3d44")
	g.cyl(self, c + Vector3(0, .84, -.2), .13, .06, "#8d8e86", 12).rotation.z = PI / 2
	g.cyl(self, c + Vector3(-.29, .5, .38), .05, .02, "#e8e4d6", 12).rotation.z = PI / 2
	g.cyl(self, c + Vector3(-.30, .5, .38), .04, .005, "#222222", 12).rotation.z = PI / 2
	var manguera := MeshInstance3D.new()
	var rollo := TorusMesh.new()
	rollo.inner_radius = .2
	rollo.outer_radius = .23
	manguera.mesh = rollo
	manguera.material_override = g.material("#c7b33a")
	manguera.position = c + Vector3(-.58, .016, .2)
	add_child(manguera)
	var cuerpo := StaticBody3D.new()
	add_child(cuerpo)
	cuerpo.position = c + Vector3(0, .48, 0)
	g.shape(cuerpo, Vector3(.6, .96, 1.1))
	_uso("gom_compresor", Copy.t("gomeria.accion.probar_compresor"), c + Vector3(0, .6, 0), Vector3(.66, .6, 1.12))


func _cubiertas():
	var aro := _aro()
	for p in [Vector3(-2.75, 0, 1.95), Vector3(-1.9, 0, 1.95), Vector3(3.0, 0, -3.1)]:
		var cantidad := 6 if p.z > 0 and p.x > -2.5 else 4
		var cuerpo := StaticBody3D.new()
		add_child(cuerpo)
		cuerpo.position = p + Vector3.UP * cantidad * .108
		g.shape(cuerpo, Vector3(.76, cantidad * .216, .76))
		for i in cantidad:
			var n := MeshInstance3D.new()
			n.mesh = aro
			n.material_override = g.material(GOMA)
			n.position = p + Vector3(.03 * (i % 2), .108 + i * .216, .02 * ((i + 1) % 2))
			add_child(n)
	# Una cubierta pintada de blanco en la vereda, como cartel.
	var pintada := MeshInstance3D.new()
	pintada.mesh = aro
	pintada.material_override = g.material("#d8d6cc")
	pintada.position = Vector3(3.0, .972, -3.1)
	add_child(pintada)
	# Llanta suelta apoyada contra la pared.
	var llanta: MeshInstance3D = g.cyl(self, Vector3(-3.1, .215, -.35), .2, .15, "#8f9491", 16)
	llanta.rotation.z = PI / 2 - .18
	# Pizarra de precios a mano.
	g.box(self, Vector3(-1.2, 2.1, 2.39), Vector3(1.1, .7, .05), "#1f2a24")
	g.box(self, Vector3(-1.2, 2.1, 2.42), Vector3(1.18, .78, .02), MADERA)
	g.letrero(self, "gomeria_pizarra", Vector3(-1.2, 2.1, 2.361), PI)


func _piso():
	# Manchas de aceite donde paran los autos y el surco de las cubiertas.
	for datos in [
		[Vector3(-1.6, 0, -1.0), .4, .55],
		[Vector3(-2.1, 0, -.1), .22, .5],
		[Vector3(-.8, 0, .2), .3, .7],
		[Vector3(1.2, 0, -.9), .18, .6]
	]:
		g.ensuciar(
			to_global(datos[0] + Vector3.UP * .004),
			Vector2(datos[1] * 2.4 * datos[2], datos[1] * 2.4),
			"#302e29",
			"barro",
			int(datos[1] * 10),
			datos[1] * 5.0
		)
	for x in [EJE - .94, EJE + .94]:
		g.box(self, Vector3(x, .006, -.9), Vector3(.05, .002, 3.0), "#bb9541")


func _luces():
	g.box(self, Vector3(-3.205, 1.42, -1.9), Vector3(.03, .13, .09), HUESO)
	_llave = g.box(self, Vector3(-3.18, 1.42, -1.9), Vector3(.025, .05, .03), HIERRO)
	_uso("gom_luz", Copy.t("gomeria.accion.prender_tubo"), Vector3(-3.15, 1.42, -1.9), Vector3(.2, .4, .35))
	g.box(self, Vector3(0, 2.88, 0), Vector3(1.56, .06, .2), HIERRO)
	_tubo = g.box(self, Vector3(0, 2.83, 0), Vector3(1.46, .045, .07), HUESO)
	_luz = g.light(self, Vector3(0, 2.6, 0), "#c4ded9", 0.0, 4.3)
	_luz.visible = false
	_luz.add_to_group("red")
	j.corriente.registrar("gomeria", _corriente)
	_zumbido = j.sonido._place("tubos", to_global(Vector3(0, 2.7, 0)), -30.0, 1.8, true, false)
	_interruptor(false, false)


## La corriente avisa (corriente.gd): sin red el tubo no prende aunque la llave quede arriba.
func _corriente(hay: bool):
	sin_red = not hay
	_interruptor(encendida, false)


func _interruptor(valor: bool, parpadear: bool = true):
	encendida = valor
	_llave.rotation.z = .4 if valor else -.4
	_usos.gom_luz.set_meta(
		"prompt", Copy.t("gomeria.accion.apagar_tubo") if valor else Copy.t("gomeria.accion.prender_tubo")
	)
	if _parpadeo and _parpadeo.is_valid():
		_parpadeo.kill()
	if valor and not sin_red:
		_zumbido.play()
		if parpadear:
			# El arrancador tarda: dos destellos y queda tenue.
			_brillo(0.0)
			_parpadeo = create_tween()
			for e in [1.0, 0.0, .6, 0.0, .35, 0.0]:
				_parpadeo.tween_callback(_brillo.bind(e))
				_parpadeo.tween_interval(.06 + .05 * randf())
			_parpadeo.tween_method(_brillo, .2, 1.0, .5)
		else:
			_brillo(1.0)
	else:
		_zumbido.stop()
		_brillo(0.0)


func _brillo(e: float):
	_luz.light_energy = 1.55 * e
	_luz.visible = e > 0.0
	_tubo.material_override = g.material("#eef7e4", 1.6) if e > .1 else g.material("#888870")


func _huellas():
	# Botas mojadas desde la persiana hasta el escritorio. Solo se ven después de las 03:12.
	var camino := [Vector3(EJE, 0, -3.1), Vector3(-1.5, 0, -1.4), Vector3(1.3, 0, -.4), Vector3(2.0, 0, -.05)]
	var lado := 1.0
	for i in camino.size() - 1:
		var a: Vector3 = camino[i]
		var b: Vector3 = camino[i + 1]
		var dir := (b - a).normalized()
		var normal := Vector3(-dir.z, 0, dir.x)
		var pasos := int(a.distance_to(b) / .38)
		for k in pasos:
			var p := a + dir * (k * .38) + normal * .08 * lado + Vector3.UP * .004
			_rastros.append(
				g.ensuciar(to_global(p), Vector2(.13, .3), "#2b3134", "pisada", k, atan2(dir.x, dir.z), self, 0.0)
			)
			lado = -lado
	_rastros.append(
		g.ensuciar(to_global(Vector3(1.85, .004, -.1)), Vector2(.26, .44), "#2b3134", "barro", 2, 0.0, self, 0.0)
	)


func _lluvia():
	# La lluvia del playón no debe caer adentro del galpón: se recorta la zona del descanso.
	for n in j.mundo.get_children():
		if n is CPUParticles3D and absf(n.position.x + 12.1) < .01 and absf(n.position.z + 1.0) < .01:
			n.position.z = -4.3
			n.emission_box_extents.z = 7.7
			n.amount = maxi(24, int(n.amount * 15.4 / 22.0))
	j.lluvia(Vector4(-8.25, 4.1, 1.5, 3.0))
	j.lluvia(Vector4(-13.1, 9.45, 7.2, 1.1))


## Lo que cambió después de las 03:12: la persiana a media asta, el tubo prendido y botas mojadas.
func madrugada():
	if _tarde:
		return
	_tarde = true
	for m in _rastros:
		m.fuerza = 1.0
	_velador.light_color = Color("#fbc085")
	_interruptor(true, false)
	if _en_paso():
		_correr(true)
	elif _altura < MEDIA - .01 or not abierta:
		if _motor and _motor.is_valid():
			_motor.kill()
		abierta = false
		_mover(MEDIA)
		_ajustar_uso()
	_usos.gom_libro.set_meta(
		"prompt", Copy.t("gomeria.accion.volver_leer_libro") if pista else Copy.t("gomeria.accion.leer_libro_trabajos")
	)


func reiniciar():
	_tarde = false
	pista = false
	for m in _rastros:
		m.fuerza = 0.0
	_velador.light_color = Color("#ffcf8e")
	if _motor and _motor.is_valid():
		_motor.kill()
	abierta = false
	_mover(0.0)
	_ajustar_uso()
	_interruptor(false, false)
	_usos.gom_libro.set_meta("prompt", Copy.t("gomeria.accion.leer_libro_trabajos"))


func accion(id: String) -> bool:
	match id:
		"gom_persiana":
			if _motor and _motor.is_running():
				return true
			if abierta and _en_paso():
				j.hud.aviso(Copy.t("gomeria.persiana_abajo"))
			elif abierta and _obstruida():
				j.hud.aviso(Copy.t("gomeria.persiana_algo_abajo"))
			else:
				_correr(not abierta)
		"gom_luz":
			_interruptor(not encendida)
			j.sonido.play_fx("clic", _llave.global_position)
		"gom_libro":
			pista = true
			_usos.gom_libro.set_meta("prompt", Copy.t("gomeria.accion.volver_leer_libro"))
			j.sonido.play_fx("papel", _usos.gom_libro.global_position)
			j.ver(id, Copy.t("gomeria.libro.titulo"), Copy.t("gomeria.sabado_11_mendez"))
		"gom_compresor":
			j.sonido.play_fx("compresor", _usos.gom_compresor.global_position)
			j.hud.aviso(Copy.t("gomeria.arranco_golpe_corto"))
		"gom_calendario":
			j.hud.aviso(Copy.t("gomeria.13_estaba_marcado"))
		"gom_rueda":
			if _giro and _giro.is_running():
				return true
			j.sonido.play_fx("estante", _rueda.global_position)
			_giro = create_tween()
			(
				_giro
				. tween_property(_rueda, "rotation:z", _rueda.rotation.z - TAU * 3.4, 3.4)
				. set_ease(Tween.EASE_OUT)
				. set_trans(Tween.TRANS_QUAD)
			)
			j.hud.aviso(Copy.t("gomeria.giro_rato_largo"))
		_:
			return false
	return true
