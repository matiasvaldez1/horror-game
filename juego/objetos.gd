extends Node3D
const Copy = preload("res://copy.gd")
## Objetos sueltos que Nico puede agarrar, mirar de cerca y revolear.
## Capas: 1 escenario, 2 áreas de uso, 4 objetos, 16 Nico, 32 vidrios rotos.

## Durante la búsqueda el hombre escucha el impacto, no dónde Nico soltó el objeto.
## Un golpe de algo que cayó o se revoleó, en cualquier lugar: dónde y con cuánta fuerza. Lo escucha quien
## persigue (un ruido lo distrae). impacto_en_el_shop queda como alias de los golpes fuertes.
signal impacto(pos: Vector3, fuerza: float)
signal impacto_en_el_shop(pos: Vector3)

const CAPA := 4
const ALCANCE := 2.3
## El alambrado oeste del playón: de ahí para el oeste lo alto es terreno que se camina, no un techo.
const OESTE_PLAYON := -18.0
## Las herramientas largas van un poco a la derecha y abajo: el mango no cruza la mira.
const COSTADO_HERRAMIENTA := Vector2(.16, .06)
var j
var g
var lista: Array[RigidBody3D] = []
var _inicio := {}
var _restos: Array[Node3D] = []
## Lo que dejó una botella rota en el piso (g.ensuciar).
var _charcos: Array = []
var mano: RigidBody3D
var _relativa := Basis.IDENTITY
var distancia := .72
var mirando := false
var _acercamiento := 0.0
var carga := -1.0
## Cuánto está el mate en la boca: 0 en la mano, 1 con la bombilla en los labios.
var sorbo := 0.0
## El sorbo va por fases: sube a la boca, se sostiene mientras suena y baja. Hasta que termina
## de bajar, R no empieza otro.
const SUBIDA := .4
const BAJADA := .36
## Parte de la subida en que la bombilla toca los labios: ahí arranca el sonido.
const TOCA := .82
## La punta de la bombilla en el mate (mate.gd) y dónde queda respecto de la cámara al tomar:
## centrada, abajo y lejos del lente. El mate se inclina hacia la cara con la bombilla hacia Nico.
const PUNTA_BOMBILLA := Vector3(.051, .17, 0)
const BOCA_PUNTA := Vector3(0, -.05, -.08)
const BOCA_INCLINA := .85
## Lo que cabecea y cierra el lente la cámara con el mate en la boca (grados).
const CABECEO := 4.5
const CIERRE := 2.0
## Un vaso, una lata o una botella se toman de otra manera: el pico a los labios y el fondo levantado hacia
## adelante, y la cabeza un poco para atrás (cabeceo negativo).
const BOCA_TRAGO := Vector3(0, -.06, -.1)
const TRAGO_INCLINA := 2.0
const TRAGO_CABECEO := -3.5
var _cabeceo := CABECEO
## Lo recién agarrado viaja desde donde estaba hasta la mano (0 a 1), y lo pesado sube con esfuerzo:
## `levante` arranca en 1 al agarrar y baja; la pose cae más cuanto más pesa (manos.peso).
var _toma := 1.0
var levante := 0.0
## La mirada que sigue lo pesado: gira un poco detrás de la cámara (solo el giro, no el paso).
var _giro_suave := Basis.IDENTITY
var fase := ""
var _fase_t := 0.0
var _sostiene := 0.0
var _ultimo := false
var _baja_desde := 0.0
var _tiron := 0.0
var _pulso := 0.0
var _sorbo_de: RigidBody3D
var _al_tocar := Callable()
var _al_bajar := Callable()
var _sacudir := 0.0
var _soltar_lejos := 0.0
## Giro con Z y X mientras se lleva algo: -1, 0 o 1.
var girando := 0.0
## Lo que se para (mate, termo, pava) se lleva derecho y sólo gira sobre su eje.
var _nivel := false
var _nivel_yaw := 0.0
var _silencio := 2.0
var _queja := 0.0
## Cuántos golpes se oyeron por actor: solo el último lo suelta.
var _golpes := {}
## Los cuerpos que recorre _physics_process: los despiertos, la mano y los que se acaban de dormir (una
## vuelta más, para el rescate del techo). Se llena con sleeping_state_changed y con un barrido corto cada
## BARRIDO ticks para lo que otro script despierta, descongela o muestra a mano: `sleeping = false` no
## emite la señal. Antes se recorrían los ~50 en cada tick, con metas incluso para los dormidos.
var _despiertos := {}
var _barrido := 0
const BARRIDO := 4
var _azar := RandomNumberGenerator.new()


func build(juego):
	j = juego
	g = juego.g
	_azar.seed = 2006
	# Mostrador: caja en -0,51 y radio en -2,47. El monitor está en la pared y el café en su estación.
	var m := 1.014
	nuevo("birome", "birome", Vector3(-2.02, m, 2.72), "birome", Vector3(.012, .012, .145), "#1d3b9a", .012, "plastico")
	nuevo(
		"cuaderno",
		Copy.t("objeto.cuaderno_turnos"),
		Vector3(-1.98, m, 2.23),
		"caja",
		Vector3(.21, .016, .29),
		"#2f5a3b",
		.25,
		"carton"
	)
	nuevo(
		"calculadora",
		"calculadora",
		Vector3(-1.76, m, 2.68),
		"caja",
		Vector3(.09, .02, .145),
		"#2a2a2c",
		.12,
		"plastico"
	)
	nuevo(
		"encendedor", "encendedor", Vector3(.09, m, 2.16), "caja", Vector3(.024, .08, .012), "#c5281c", .02, "plastico"
	)
	nuevo(
		"encendedor2", "encendedor", Vector3(.14, m, 2.22), "caja", Vector3(.024, .08, .012), "#2e7fbd", .02, "plastico"
	)
	_impreso(
		nuevo(
			"atado",
			g.marca("marlbro").nombre,
			Vector3(1.38, m, 2.02),
			"caja",
			Vector3(.056, .088, .023),
			"#e7e1d0",
			.03,
			"carton"
		),
		"marlbro"
	)
	# Golosinas de la oferta, en la mitad libre de la estación de café (interior.gd ESTACION), al lado del
	# freezer. La tapa está a .93 del piso, como la de la mesa de ofertas que había antes.
	var centro: Vector3 = j.local.ESTACION + Vector3(0, 0, -.45)
	# Cada golosina lleva la marca (parodia) que imprime su etiqueta y le da el nombre.
	var golosinas := [
		["alfajor", "unidad_jorgelin", "caja", Vector3(.092, .027, .072), .05, "carton"],
		["alfajor", "unidad_guaymayen", "caja", Vector3(.092, .027, .072), .05, "carton"],
		["papas", "leis", "caja", Vector3(.16, .21, .06), .06, "carton"],
		["galletitas", "criolladas", "caja", Vector3(.2, .05, .07), .18, "carton"],
		["chicles", "chicle_bueldent", "caja", Vector3(.06, .02, .11), .03, "carton"],
		["lata", "lata_cola", "lata", Vector3(.033, .122, .033), .36, "lata"],
		["lata", "lata_spid", "lata", Vector3(.033, .122, .033), .36, "lata"]
	]
	for i in golosinas.size():
		var o: Array = golosinas[i]
		var marca: Dictionary = g.marca(o[1])
		# Dos filas apoyadas en la fórmica, con las marcas orientadas al pasillo.
		var lugar := centro + Vector3(.115 if i >= 4 else -.119, .93, -.285 + (i % 4) * .19)
		var producto := nuevo(o[0] + str(i), marca.nombre, lugar, o[2], o[3], marca.color, o[4], o[5])
		producto.rotation.y -= PI / 2
		_inicio[producto] = producto.transform
		_impreso(producto, o[1])
	# Huecos de las góndolas (el quinto lugar del estante de arriba, interior.gd) y frente de la heladera.
	for z in [-1.401, .392]:
		for cara in [-1, 1]:
			var lata: String = ["lata_esprait", "lata_fanti"][(cara + 1) / 2]
			var b := nuevo(
				"lata_g" + str(z) + str(cara),
				g.marca(lata).nombre,
				j.local.lugar_gondola(4, 3, z, cara),
				"lata",
				Vector3(.033, .122, .033),
				g.marca(lata).color,
				.36,
				"lata"
			)
			_impreso(b, lata)
			# El estante no tiene colisión propia (queda adentro de la de la góndola): la lata espera
			# quieta en el hueco hasta que se agarra. Suelta, se caía al piso apenas arrancaba el turno.
			b.set_meta("estante", true)
			b.freeze = true
	_impreso(
		nuevo(
			"vino",
			Copy.t("objeto.vino_termidol_caja"),
			Vector3(-1.62, 0, -2.45),
			"caja",
			Vector3(.072, .19, .072),
			"#7b1f2a",
			1.05,
			"carton"
		),
		"termidol"
	)
	for i in 3:
		var envase: String = ["siete_op", "kilmes", "siete_op"][i]
		_impreso(
			nuevo(
				"botella" + str(i),
				Copy.t("objeto.botella_de", {"marca": g.marca(envase).nombre}),
				Vector3(3.95 + i * .2, 1.11, -2.55 + i * .35),
				"botella",
				Vector3(.042, .33, .042),
				["#355e33", "#6b3a1a", "#355e33"][i],
				1.1,
				"vidrio",
				true
			),
			envase
		)
	# Depósito.
	_impreso(
		nuevo(
			"bidon",
			Copy.t("objeto.bidon_aceite_elaion"),
			Vector3(5.62, 0, 3.86),
			"caja",
			Vector3(.2, .29, .12),
			"#dfe3e6",
			1.4,
			"plastico"
		),
		"elaion"
	)
	nuevo("balde", "balde", Vector3(5.55, 0, 1.39), "balde", Vector3(.14, .26, .14), "#2c66b1", .6, "plastico")
	nuevo(
		"cajon",
		Copy.t("objeto.cajon_envases"),
		Vector3(6.32, .91, 1.03),
		"caja",
		Vector3(.42, .27, .32),
		"#a52a1d",
		1.8,
		"plastico"
	)
	nuevo(
		"rollo",
		Copy.t("objeto.rollo_papel"),
		Vector3(7.7, .91, 1.03),
		"rollo",
		Vector3(.055, .11, .055),
		"#ece7d9",
		.1,
		"carton"
	)
	nuevo("escoba", "escoba", Vector3(8.15, .03, 1.12), "escoba", Vector3(.03, 1.2, .03), "#9b6b3b", .8, "madera")
	for i in 3:
		nuevo(
			"envase" + str(i),
			Copy.t("objeto.envase_vidrio"),
			Vector3(6.05 + i * .13, 0, 3.78),
			"botella",
			Vector3(.042, .33, .042),
			"#2b4f32",
			.9,
			"vidrio",
			true
		)
	# Playón.
	for p in [Vector3(-2.6, 0, -6.1), Vector3(-1.7, 0, -6.35)]:
		nuevo("cono" + str(p.x), "cono", p, "cono", Vector3(.15, .46, .15), "#e05d1d", .9, "plastico")
	nuevo(
		"lata_vacia",
		Copy.t("objeto.lata_vacia"),
		Vector3(1.25, 0, -5.45),
		"lata",
		Vector3(.033, .122, .033),
		"#9a9c9a",
		.02,
		"lata"
	)
	_impreso(
		nuevo(
			"agua",
			Copy.t("objeto.botella_agua_villa"),
			Vector3(2.05, 0, -5.6),
			"botella",
			Vector3(.038, .3, .038),
			"#8cc5dd",
			.45,
			"plastico"
		),
		"villa_norte"
	)
	for i in 3:
		nuevo(
			"piedra" + str(i),
			"piedra",
			Vector3(-3.1 + i * .35, 0, -7.55),
			"piedra",
			Vector3(.07, .06, .08),
			"#6f6a62",
			.45,
			"madera"
		)
	# Baño.
	nuevo(
		"jabon",
		Copy.t("objeto.jabon"),
		Vector3(9.78, .85, -1.51),
		"caja",
		Vector3(.08, .03, .05),
		"#e9b9c4",
		.1,
		"plastico"
	)
	nuevo(
		"rollo_bano",
		Copy.t("objeto.rollo_papel"),
		Vector3(10.45, 0, -3.5),
		"rollo",
		Vector3(.055, .11, .055),
		"#efece2",
		.1,
		"carton"
	)


## Etiqueta impresa de un producto suelto (marcas.gd): arriba si es chato, al frente si es caja
## y envolvente si es lata o botella. Solo se ve: no toca la colisión.
func _impreso(b: RigidBody3D, marca: String):
	b.set_meta("marca", marca)
	# El tamaño sale de la colisión que armó nuevo(): caja o cilindro.
	var forma: Shape3D = b.get_children().filter(func(n): return n is CollisionShape3D)[0].shape
	if forma is CylinderShape3D:
		var r: float = forma.radius
		var h: float = forma.height
		if b.get_meta("material") == "lata":
			g.etiqueta_tubo(b, Vector3.ZERO, r * 1.03, h * .9, marca)
		else:
			g.etiqueta_tubo(b, Vector3(0, -h * .12, 0), r * 1.03, h * .22, marca)
	else:
		var tam: Vector3 = forma.size
		if tam.y < tam.x * .5:
			g.etiqueta(b, Vector3(0, tam.y * .5 + .001, 0), Vector2(tam.x * .96, tam.z * .96), marca, 0.0, -PI / 2)
		else:
			for lado in [1, -1]:
				g.etiqueta(
					b,
					Vector3(0, 0, lado * (tam.z * .5 + .002)),
					Vector2(tam.x * .96, tam.y * .96),
					marca,
					0.0 if lado > 0 else PI
				)


## Arma un cuerpo con la base apoyada en `pos`.
func nuevo(
	id: String,
	nombre: String,
	pos: Vector3,
	forma: String,
	tam: Vector3,
	color: String,
	masa: float,
	material: String,
	fragil := false,
	trama := false
) -> RigidBody3D:
	var b := RigidBody3D.new()
	b.name = "Objeto_" + id
	# Lo que cuenta la historia persiste entre días: reiniciar() no lo toca y lo repone su dueño.
	if trama:
		b.set_meta("trama", true)
	b.collision_layer = CAPA
	b.collision_mask = 1 | CAPA
	b.mass = masa
	b.continuous_cd = true
	b.contact_monitor = true
	b.max_contacts_reported = 2
	b.can_sleep = true
	b.angular_damp = 1.2
	b.set_meta("id", id)
	b.set_meta("nombre", nombre)
	b.set_meta("material", material)
	b.set_meta("fragil", fragil)
	b.set_meta("prompt", Copy.t("objeto.agarrar", {"cosa": nombre}))
	add_child(b)
	var alto := tam.y
	var col := CollisionShape3D.new()
	match forma:
		"caja", "piedra":
			var s := BoxShape3D.new()
			s.size = tam
			col.shape = s
			g.box(b, Vector3.ZERO, tam, color)
			if forma == "caja" and tam.y > .05 and id != "caja_reposicion":
				g.box(b, Vector3(0, tam.y * .18, tam.z * .5 + .001), Vector3(tam.x * .82, tam.y * .3, .002), "#f3e6c2")
		"birome":
			var s := BoxShape3D.new()
			s.size = tam
			col.shape = s
			alto = tam.y
			var cuerpo: MeshInstance3D = g.cyl(b, Vector3.ZERO, .005, tam.z, "#f1efe6", 6)
			cuerpo.rotation.x = PI / 2
			var tapa: MeshInstance3D = g.cyl(b, Vector3(0, 0, tam.z * .4), .0055, .035, color, 6)
			tapa.rotation.x = PI / 2
		"lata", "rollo", "balde", "simple":
			var s := CylinderShape3D.new()
			s.radius = tam.x
			s.height = tam.y
			col.shape = s
			if forma == "balde":
				# El agua tiene que verse hasta el fondo. El collider es macizo,
				# pero la chapa tiene pared exterior, interior y labio enrollado.
				for adentro in [false, true]:
					var pared: MeshInstance3D = g.cyl(
						b, Vector3.ZERO, tam.x, tam.y, "#214d85" if adentro else color, 12
					)
					var chapa: CylinderMesh = pared.mesh.duplicate()
					chapa.cap_top = false
					chapa.flip_faces = adentro
					chapa.bottom_radius = .8
					pared.mesh = chapa
					if adentro:
						pared.scale *= .97
				var borde := MeshInstance3D.new()
				var aro := TorusMesh.new()
				aro.rings = 12
				aro.ring_segments = 6
				aro.inner_radius = tam.x - .011
				aro.outer_radius = tam.x + .008
				borde.mesh = aro
				borde.material_override = g.material("#5186c3")
				borde.position.y = tam.y * .49
				b.add_child(borde)
			else:
				g.cyl(b, Vector3.ZERO, tam.x, tam.y, color, 10)
			if forma == "lata":
				g.cyl(b, Vector3(0, tam.y * .5, 0), tam.x * .92, .004, "#c9cbc8", 10)
				g.cyl(b, Vector3(0, -tam.y * .1, 0), tam.x * 1.01, tam.y * .3, "#f0e8d2", 10)
			elif forma == "rollo":
				g.cyl(b, Vector3.ZERO, tam.x * .4, tam.y * 1.01, "#8d7a5e", 8)
		"botella":
			var s := CylinderShape3D.new()
			s.radius = tam.x
			s.height = tam.y
			col.shape = s
			g.cyl(b, Vector3(0, -tam.y * .15, 0), tam.x, tam.y * .7, color, 10)
			g.cyl(b, Vector3(0, tam.y * .27, 0), tam.x * .45, tam.y * .3, color, 8)
			g.cyl(b, Vector3(0, tam.y * .44, 0), tam.x * .5, tam.y * .07, "#c9b35a", 8)
			g.cyl(b, Vector3(0, -tam.y * .12, 0), tam.x * 1.01, tam.y * .22, "#efe2bf", 10)
		"cono":
			var s := CylinderShape3D.new()
			s.radius = tam.x * .8
			s.height = tam.y
			col.shape = s
			var m := MeshInstance3D.new()
			var cono := CylinderMesh.new()
			cono.top_radius = .025
			cono.bottom_radius = tam.x * .85
			cono.height = tam.y
			cono.radial_segments = 10
			cono.rings = 0
			m.mesh = cono
			m.material_override = g.material(color)
			b.add_child(m)
			g.box(b, Vector3(0, -tam.y * .48, 0), Vector3(tam.x * 2.1, .03, tam.x * 2.1), "#2b2b2b")
			g.cyl(b, Vector3(0, tam.y * .05, 0), tam.x * .55, .06, "#f2f2ea", 10)
		"escoba", "trapeador":
			# Acostada en el piso, el palo sobre X y la cabeza hacia -X.
			var largo := tam.y
			var s := BoxShape3D.new()
			s.size = Vector3(largo, .07, .26)
			col.shape = s
			alto = .07
			var palo: MeshInstance3D = g.cyl(b, Vector3(.1, 0, 0), .013, largo * .875, color, 6)
			palo.rotation.z = PI / 2
			if forma == "escoba":
				g.box(b, Vector3(-.53, 0, 0), Vector3(.07, .07, .26), "#c0392b")
				g.box(b, Vector3(-.58, 0, 0), Vector3(.06, .05, .25), "#d9c27a")
			elif forma == "trapeador":
				g.box(b, Vector3(-.52, 0, 0), Vector3(.05, .04, .22), "#3c3c3c")
				for k in 7:
					g.box(b, Vector3(-.58, 0, -.09 + k * .03), Vector3(.1, .025, .022), "#b9b3a2")
		"pelota":
			var s := SphereShape3D.new()
			s.radius = tam.x
			col.shape = s
			var m := MeshInstance3D.new()
			var esfera := SphereMesh.new()
			esfera.radius = tam.x
			esfera.height = tam.x * 2.0
			esfera.radial_segments = 8
			esfera.rings = 4
			m.mesh = esfera
			m.material_override = g.material(color)
			b.add_child(m)
			# La costura blanca, apenas una franja.
			var costura: MeshInstance3D = g.cyl(b, Vector3.ZERO, tam.x * 1.02, tam.x * .22, "#e8ecd8", 8)
			costura.rotation.z = .5
		"bolsa":
			var s := BoxShape3D.new()
			s.size = tam
			col.shape = s
			g.box(b, Vector3.ZERO, tam, color)
			g.box(b, Vector3(0, tam.y * .5 + .03, 0), Vector3(.07, .06, .05), color)
			g.box(b, Vector3(.02, tam.y * .5 + .07, 0), Vector3(.09, .025, .03), color)
	b.add_child(col)
	b.position = pos + Vector3.UP * (alto * .5 + .004)
	b.rotation.y = _azar.randf_range(-.3, .3) if forma != "birome" else .4
	lista.append(b)
	_despiertos[b] = true
	b.sleeping_state_changed.connect(func(): _despiertos[b] = true)
	_inicio[b] = b.transform
	return b


func es_objeto(n) -> bool:
	return n is RigidBody3D and n.collision_layer & CAPA != 0


func nombre(b: RigidBody3D) -> String:
	return str(b.get_meta("nombre"))


func agarrar(b: RigidBody3D):
	if mano:
		soltar(false)
	if b.freeze:
		b.freeze = false
	mano = b
	mano.gravity_scale = 0.0
	# Quieto en la mano se dormiría y, al soltarlo, quedaría flotando.
	mano.can_sleep = false
	mano.linear_damp = 6.0
	mano.angular_damp = 8.0
	mano.sleeping = false
	# Lo que estaba apoyado encima no puede quedar dormido en el aire.
	despertar(b.global_position, .6)
	_relativa = j.nico.cam.global_basis.inverse() * mano.global_basis.orthonormalized()
	_nivel = b.has_meta("parado")
	_nivel_yaw = angle_difference(_yaw(j.nico.cam.global_basis), _yaw(mano.global_basis))
	girando = 0.0
	distancia = clampf(j.nico.cam.global_position.distance_to(mano.global_position), .55, .8)
	if b.has_meta("reposicion"):
		_nivel_yaw = PI
	# Las herramientas largas se toman siempre igual y no chocan mientras se usan.
	if b.has_meta("pose"):
		_relativa = b.get_meta("pose")
		distancia = .9
		b.collision_mask = 0
	carga = -1.0
	_soltar_lejos = 0.0
	_toma = 0.0
	levante = 1.0
	_giro_suave = j.nico.cam.global_basis.orthonormalized()
	if j.manos:
		j.manos.al_agarrar(b)
	j.sonido.play_fx("agarrar", b.global_position)


func soltar(con_cuidado := true):
	if not mano:
		return
	j.tareas.frotando = false
	var b := mano
	mano = null
	mirando = false
	_acercamiento = 0.0
	girando = 0.0
	_nivel = false
	carga = -1.0
	# A mitad del sorbo el cuerpo viene atrás de lo que se ve: se suelta desde donde se dibujaba.
	if sorbo > 0.0 and _vista and _vista_de == b and _libre(b, _vista.global_position):
		b.global_transform = _vista.global_transform
		b.linear_velocity = Vector3.ZERO
		b.angular_velocity = Vector3.ZERO
	cortar_sorbo()
	b.gravity_scale = 1.0
	b.can_sleep = true
	b.sleeping = false
	if b.has_meta("pose"):
		b.collision_mask = 1 | CAPA
		_herramienta_a_mano(b)
	b.linear_damp = 0.0
	b.angular_damp = 1.2
	if con_cuidado:
		b.linear_velocity = b.linear_velocity.limit_length(.6)
		b.angular_velocity = Vector3.ZERO
		# Dejar con cuidado respeta el giro. Lo que se para queda derecho y se apoya sin caer.
		if b.has_meta("parado"):
			_derecho_y_apoyado(b)
			# Q llega desde _input: el paso de física pisaría la posición. Se repite al empezar el próximo.
			get_tree().physics_frame.connect(_derecho_y_apoyado.bind(b), CONNECT_ONE_SHOT)
		else:
			# Lo demás baja hasta lo que tiene abajo con el giro que traía: el atado parado que caía
			# quince centímetros se volcaba de canto y quedaba mirando para otro lado. Casi derecho (menos de
			# 25°), se escuadra sobre la cara que tiene abajo: no queda de canto, temblando.
			_escuadrar(b)
			_apoyar(b, false)
			get_tree().physics_frame.connect(_apoyado.bind(b), CONNECT_ONE_SHOT)
		j.sonido.play_fx("soltar", b.global_position)
	if j.manos:
		j.manos.al_soltar(b, con_cuidado)


## Escuadra lo que se deja casi apoyado sobre una cara: el eje que mira más hacia arriba queda vertical y
## se conserva el rumbo. Torcido de más, se respeta el giro (lo acostado a propósito queda acostado).
func _escuadrar(b: RigidBody3D):
	var base := b.global_basis.orthonormalized()
	var mejor := Vector3.UP
	var cerca := -1.0
	for eje: Vector3 in [base.x, base.y, base.z, -base.x, -base.y, -base.z]:
		if eje.y > cerca:
			cerca = eje.y
			mejor = eje
	if cerca < cos(deg_to_rad(25.0)) or cerca > .9999:
		return
	var nueva := Basis(Quaternion(mejor.normalized(), Vector3.UP)) * base
	if _libre(b, b.global_position + Vector3.UP * .01):
		b.global_basis = nueva.orthonormalized()
		b.angular_velocity = Vector3.ZERO


## Las herramientas largas se llevan sin chocar y al soltarlas pueden quedar adentro de un mueble: la física
## las empujaba a la ranura entre el estante del depósito y la pared, donde no se podían volver a agarrar.
## Si no hay lugar o la mira no llega, se corren hacia atrás; si tampoco, quedan acostadas en el piso a los
## pies de Nico, y como última opción vuelven a donde estaban.
func _herramienta_a_mano(b: RigidBody3D):
	var cam: Camera3D = j.nico.cam
	if not _herramienta_ok(b, b.global_position):
		var atras := cam.global_basis.z
		atras.y = 0.0
		atras = atras.normalized() if atras.length() > .01 else Vector3.BACK
		var lugares: Array[Transform3D] = []
		for d in [.2, .4, .6, .8, 1.0, 1.2]:
			lugares.append(Transform3D(b.global_basis, b.global_position + atras * d))
		# Acostada con el palo de costado, como quedaría si se cae, un poco delante o detrás de los pies.
		var piso := Basis(Vector3.UP, atan2(-atras.z, atras.x) + PI / 2)
		for d in [-.25, 0.0, .25]:
			lugares.append(
				Transform3D(
					piso,
					(
						Vector3(j.nico.global_position.x, j.nico.global_position.y + .04, j.nico.global_position.z)
						+ atras * d
					)
				)
			)
		var puesta := false
		for t in lugares:
			var antes := b.global_transform
			b.global_transform = t
			if _herramienta_ok(b, t.origin):
				b.linear_velocity = Vector3.ZERO
				b.angular_velocity = Vector3.ZERO
				puesta = true
				break
			b.global_transform = antes
		if not puesta:
			reponer(b)
	# Red: si igual terminó donde la mira no llega desde donde se soltó, vuelve a su lugar.
	get_tree().create_timer(1.5, false).timeout.connect(_herramienta_perdida.bind(b, cam.global_position))


func _herramienta_ok(b: RigidBody3D, pos: Vector3) -> bool:
	if not _libre(b, pos):
		return false
	var cam: Camera3D = j.nico.cam
	var rayo := PhysicsRayQueryParameters3D.create(cam.global_position, pos, 1)
	return get_world_3d().direct_space_state.intersect_ray(rayo).is_empty()


func _herramienta_perdida(b: RigidBody3D, desde: Vector3):
	if not is_instance_valid(b) or b == mano or not b.visible or not _inicio.has(b):
		return
	var rayo := PhysicsRayQueryParameters3D.create(desde, b.global_position, 1)
	if not get_world_3d().direct_space_state.intersect_ray(rayo).is_empty():
		reponer(b)


func _derecho_y_apoyado(b: RigidBody3D):
	if b == mano:
		return
	b.global_basis = Basis(Vector3.UP, _yaw(b.global_basis))
	b.angular_velocity = Vector3.ZERO
	_apoyar(b)


func _apoyado(b: RigidBody3D):
	if b == mano:
		return
	b.angular_velocity = Vector3.ZERO
	_apoyar(b, false)


## Lo apoya en la superficie que se mira, si está a mano. Si no, lo baja hasta lo que tiene abajo.
func _apoyar(b: RigidBody3D, mirada := true):
	var medio := _medio(b)
	var mundo := get_world_3d().direct_space_state
	var cam: Camera3D = j.nico.cam
	var mira := PhysicsRayQueryParameters3D.create(
		cam.global_position, cam.global_position - cam.global_basis.z * 1.6, 1
	)
	var punto := mundo.intersect_ray(mira) if mirada else {}
	if not punto.is_empty() and punto.normal.y > .7:
		var ahi: Vector3 = punto.position + Vector3.UP * (medio + .004)
		if _libre(b, ahi):
			b.global_position = ahi
			b.linear_velocity = Vector3.ZERO
			return
	var desde := b.global_position + Vector3.UP * medio
	var consulta := PhysicsRayQueryParameters3D.create(desde, desde + Vector3.DOWN * 1.4, 1 | CAPA, [b.get_rid()])
	var piso := mundo.intersect_ray(consulta)
	if piso.is_empty() or piso.normal.y < .7:
		return
	var destino := Vector3(b.global_position.x, piso.position.y + medio + .004, b.global_position.z)
	if destino.y < b.global_position.y and _libre(b, destino):
		b.global_position = destino
		b.linear_velocity = Vector3.ZERO


## Media altura en vertical con el giro que tiene: un atado acostado no mide lo mismo que parado.
func _medio(b: RigidBody3D) -> float:
	var base := b.global_basis.orthonormalized()
	for c in b.get_children():
		if c is CollisionShape3D:
			if c.shape is BoxShape3D:
				var t: Vector3 = c.shape.size * .5
				return absf(base.x.y) * t.x + absf(base.y.y) * t.y + absf(base.z.y) * t.z
			if c.shape is CylinderShape3D:
				var y := absf(base.y.y)
				return y * c.shape.height * .5 + sqrt(maxf(0.0, 1.0 - y * y)) * c.shape.radius
			if c.shape is SphereShape3D:
				return c.shape.radius
	return _alto(b) * .5


func _alto(b: RigidBody3D) -> float:
	for c in b.get_children():
		if c is CollisionShape3D:
			if c.shape is CylinderShape3D:
				return c.shape.height
			if c.shape is BoxShape3D:
				return c.shape.size.y
	return .1


## Hay lugar para el objeto en esa posición, sin meterse en el escenario.
func _libre(b: RigidBody3D, pos: Vector3) -> bool:
	for c in b.get_children():
		if c is CollisionShape3D:
			var consulta := PhysicsShapeQueryParameters3D.new()
			consulta.shape = c.shape
			consulta.transform = Transform3D(b.global_basis, pos)
			consulta.collision_mask = 1
			return get_world_3d().direct_space_state.intersect_shape(consulta, 1).is_empty()
	return true


## Rumbo horizontal de una base: el ángulo sobre el eje vertical.
func _yaw(base: Basis) -> float:
	var x := Vector2(base.x.x, base.x.z)
	if x.length() > .3:
		return atan2(-base.x.z, base.x.x)
	return atan2(base.z.x, base.z.z)


func tirar():
	if not mano:
		return
	var fuerza := clampf(carga / .8, 0.0, 1.0)
	var b := mano
	soltar(false)
	var cam: Camera3D = j.nico.cam
	var rapidez := lerpf(2.6, 10.5, fuerza) / maxf(1.0, sqrt(b.mass / .6))
	b.linear_velocity = -cam.global_basis.z * rapidez + Vector3.UP * (.6 + fuerza)
	b.angular_velocity = Vector3(_azar.randf_range(-6, 6), _azar.randf_range(-4, 4), _azar.randf_range(-6, 6)) * fuerza
	j.sonido.play_fx("tirar", b.global_position)
	if fuerza > .45:
		_reaccion(b.global_position, 2.5)


func inspeccionar(valor: bool):
	if not mano:
		return
	mirando = valor


func sacudir(segundos: float):
	_sacudir = segundos


func rotar(delta: Vector2):
	if mano and j.mate and mano == j.mate.mate:
		j.mate.al_rotar(delta)
	_suelto()
	var k := .0085
	_relativa = (Basis(Vector3.UP, delta.x * k) * Basis(Vector3.RIGHT, delta.y * k) * _relativa).orthonormalized()


## Gira lo que se lleva sobre el eje vertical del mundo, sin mirarlo de cerca.
func girar(angulo: float):
	if not mano or mano.has_meta("pose"):
		return
	if _nivel:
		_nivel_yaw = wrapf(_nivel_yaw + angulo, -PI, PI)
		return
	var base: Basis = j.nico.cam.global_basis
	_relativa = (base.inverse() * Basis(Vector3.UP, angulo) * base * _relativa).orthonormalized()


## Endereza lo que se lleva: queda parado y conserva el rumbo.
func enderezar():
	if not mano or mano.has_meta("pose"):
		return
	var base: Basis = j.nico.cam.global_basis
	_nivel_yaw = angle_difference(_yaw(base), _yaw(base * _relativa)) if not _nivel else _nivel_yaw
	_nivel = true
	j.sonido.play_fx("agarrar", mano.global_position)


func _derecho(base: Basis) -> Basis:
	return Basis(Vector3.UP, _yaw(base) + _nivel_yaw)


# Girar con el mouse suelta el nivel: desde ahí el giro es libre.
func _suelto():
	if not _nivel or not mano:
		return
	var base: Basis = j.nico.cam.global_basis
	_relativa = base.inverse() * _derecho(base)
	_nivel = false


func acercar(paso: float):
	distancia = clampf(distancia + paso, .32, 1.1)


func _physics_process(dt: float):
	_silencio = maxf(0.0, _silencio - dt)
	_queja = maxf(0.0, _queja - dt)
	if mano:
		_sostener(dt)
	if carga >= 0.0:
		carga += dt
	_barrido -= 1
	if _barrido <= 0:
		_barrido = BARRIDO
		for b in lista:
			if not b.sleeping and not b.freeze and b.visible:
				_despiertos[b] = true
	if mano:
		_despiertos[mano] = true
	# Sin tipo en el recorrido: lo que se liberó mientras estaba despierto (el vasito que va al tacho) no se
	# puede asignar a una variable tipada y cortaba el paso de física.
	for n in _despiertos.keys():
		# Lo que salió de la lista (las bolsas de basura las maneja tareas.gd) no se recorre.
		if not is_instance_valid(n) or not _inicio.has(n):
			_despiertos.erase(n)
			continue
		var b: RigidBody3D = n
		if b.sleeping or b.freeze or not b.visible:
			_despiertos.erase(b)
			b.set_meta("v", Vector3.ZERO)
			# Dormido arriba del techo del shop o de la marquesina no lo alcanza ninguna mira: vuelve a su
			# lugar (al oeste del alambrado del playón lo alto es el lomo, que se camina: ahí queda).
			# Como lo que cae del mapa. Lo del mate lo rescata mate.gd con la misma altura, y la pelota
			# del perro, perro.gd: su lugar es la cucha y la repone solo cuando Nico no la mira.
			if (
				b.sleeping
				and b != mano
				and not b.freeze
				and b.visible
				and b.global_position.y > 3.3
				and b.global_position.x > OESTE_PLAYON
				and not _del_mate(b)
				and b != j.perro.pelota
			):
				reponer(b)
				_despiertos[b] = true
			# Pasó por arriba de la pared invisible y quedó en el borde del piso, detrás del alambrado: no lo
			# alcanza nadie. Vuelve a su lugar (lo del mate, a la mesada).
			elif (
				b.sleeping
				and b != mano
				and not b.freeze
				and b.visible
				and j.afueras
				and not j.afueras.dentro(b.global_position)
				and b != j.perro.pelota
			):
				if _del_mate(b):
					j.mate.volver(b)
				else:
					reponer(b)
				_despiertos[b] = true
			continue
		# En caída libre no hay contactos: el rescate va antes de filtrar por golpes.
		if b.global_position.y < -2.0:
			reponer(b)
			continue
		# Lo que se movió a mano (reponer, la bombilla que aparece al lado del mate) vuelve a contar desde
		# cero: el primer cuadro todavía trae los contactos de donde estaba y se dormía en el aire.
		var donde: Vector3 = b.get_meta("donde", Vector3.INF)
		b.set_meta("donde", b.global_position)
		if donde.distance_to(b.global_position) > .02:
			b.set_meta("quieto", 0.0)
		# Latas, termo y balde tiemblan sin bajar nunca del umbral de reposo del motor. Quietos un
		# rato, se duermen: si no, la sombra del fluorescente se vuelve a dibujar en cada cuadro.
		# El contador no se reinicia al dormirlo: los que se tocan se duermen juntos o se despiertan entre sí.
		# Sin contactos no está apoyado: lo recién puesto con velocidad cero no se duerme en el aire.
		if (
			b != mano
			and b.get_contact_count() > 0
			and b.linear_velocity.length() < .08
			and b.angular_velocity.length() < .9
		):
			var quieto: float = b.get_meta("quieto", 0.0) + dt
			b.set_meta("quieto", quieto)
			# Se duerme sin velocidad: con la que traía del último balanceo, el motor lo volvía a
			# despertar en el cuadro siguiente y el cilindro cabeceaba de un canto al otro sin parar.
			if quieto > .8:
				b.linear_velocity = Vector3.ZERO
				b.angular_velocity = Vector3.ZERO
				b.sleeping = true
		else:
			b.set_meta("quieto", 0.0)
		var antes: Vector3 = b.get_meta("v", Vector3.ZERO)
		var cambio := (antes - b.linear_velocity).length()
		b.set_meta("v", b.linear_velocity)
		if b == mano or cambio < 1.0 or b.get_contact_count() == 0:
			continue
		if _silencio <= 0.0 and Time.get_ticks_msec() - int(b.get_meta("ultimo", 0)) > 90:
			b.set_meta("ultimo", Time.get_ticks_msec())
			if b.get_meta("fragil") and cambio > 4.2:
				romper(b)
				continue
			j.sonido.golpe(b.get_meta("material"), b.global_position, cambio)
			if j.mate and b == j.mate.mate:
				j.mate.al_golpear(cambio)
			if cambio > 3.0:
				_reaccion(b.global_position, cambio)


func _del_mate(b: RigidBody3D) -> bool:
	return j.mate != null and b in [j.mate.mate, j.mate.termo, j.mate.yerba, j.mate.pava, j.mate.bombilla]


## Dónde va lo que tengo en la mano según la cámara de este momento: delante, un poco abajo y con
## el giro que le di. La física lo persigue a sesenta cuadros; la vista lo dibuja acá en cada cuadro.
func _pose_mano() -> Transform3D:
	var cam: Camera3D = j.nico.cam
	var base := cam.global_basis
	var d := distancia
	var bajo := .1
	var lado := 0.0
	var es_mate: bool = mano == j.mate.mate
	if es_mate:
		# Al costado de la mirada, con la bombilla completa y la mira despejada.
		# Conservar el encuadre al cambiar el campo visual y al usar la rueda.
		d = clampf(distancia * .5, .31, .46)
		var medio_alto := d * tan(deg_to_rad(cam.fov * .5))
		lado = medio_alto * .98
		bajo = medio_alto * .65
	elif mano.has_meta("reposicion"):
		# Apoyada en el brazo izquierdo para que se vea a qué estante apuntamos.
		d = clampf(distancia * .73, .48, .65)
		var alto := d * tan(deg_to_rad(cam.fov * .5))
		lado = -alto * .88
		bajo = alto * .91
	# Lo pesado cuelga más bajo y al agarrarlo cuesta levantarlo: arranca abajo y sube.
	if j.manos and not es_mate:
		var kilos: float = j.manos.peso(mano)
		bajo += kilos * (.03 + .09 * smoothstep(0.0, 1.0, levante))
	if _acercamiento > 0.0:
		var t := smoothstep(0.0, 1.0, _acercamiento)
		lado *= 1.0 - t
		d = lerpf(d, .285 if es_mate else minf(distancia, .43), t)
		bajo = lerpf(bajo, .055 if es_mate else .02, t)
	if j.ui.modo == "dialogo":
		bajo = .55
	var meta := cam.global_position - base.z * d - base.y * bajo + base.x * lado
	if mano.has_meta("pose"):
		meta += (base.x * COSTADO_HERRAMIENTA.x - base.y * COSTADO_HERRAMIENTA.y) * (1.0 - _acercamiento)
	if mano.get_meta("herramienta", "") == "trapear" and j.tareas.avance_frote >= 0.0:
		# Tres pasadas completas. La cabeza recorre un arco y vuelve a la pose de descanso.
		var fase: float = TAU * 3.0 * j.tareas.avance_frote
		meta += base.x * sin(fase) * .135 - (base.z + base.y) * (1.0 - cos(fase)) * .056
	elif _sacudir > 0.0:
		meta += base.y * sin(_sacudir * 48.0) * .035
	var giro := _derecho(base) if _nivel else base * _relativa
	var pose := Transform3D(giro.orthonormalized(), meta)
	if sorbo > 0.0:
		pose = _hacia_la_boca(cam, pose)
	return pose


## Entre la mano y la boca, medido desde la cámara: el mouse sigue moviendo la mirada y el mate
## va con ella. Sube en un arco corto, respira mientras se sostiene y da el tirón del último.
func _hacia_la_boca(cam: Camera3D, pose: Transform3D) -> Transform3D:
	var ojo := cam.global_transform
	var desde := ojo.affine_inverse() * pose
	var inclina := Basis(Vector3.RIGHT, BOCA_INCLINA) * Basis(Vector3.UP, -PI / 2)
	var hasta := Transform3D(inclina, BOCA_PUNTA - inclina * PUNTA_BOMBILLA)
	if is_instance_valid(_sorbo_de) and not _del_mate(_sorbo_de):
		# El borde de arriba a los labios, el fondo inclinado hacia afuera.
		inclina = Basis(Vector3.RIGHT, TRAGO_INCLINA)
		hasta = Transform3D(inclina, BOCA_TRAGO - inclina * Vector3(0, _alto(_sorbo_de) * .5, 0))
	var q := desde.basis.get_rotation_quaternion().slerp(hasta.basis.get_rotation_quaternion(), sorbo)
	var lugar := desde.origin.lerp(hasta.origin, sorbo) + Vector3.UP * sin(PI * sorbo) * .03
	lugar += Vector3(0, sin(_pulso * TAU * .55) * .0018, 0) * sorbo + Vector3(0, .004, .009) * _tiron
	return ojo * Transform3D(Basis(q), lugar)


## Empieza un sorbo con lo que está en la mano. Suena al tocar los labios, dura lo que se pide en la
## boca y avisa al bajar. Falso si no está en la mano o si todavía no terminó el anterior.
func tomar_sorbo(b: RigidBody3D, sostiene: float, ultimo: bool, al_tocar: Callable, al_bajar: Callable) -> bool:
	if b != mano or fase != "":
		return false
	fase = "subir"
	_fase_t = 0.0
	_sostiene = maxf(sostiene, .2)
	_cabeceo = CABECEO if _del_mate(b) else TRAGO_CABECEO
	_ultimo = ultimo
	_sorbo_de = b
	_al_tocar = al_tocar
	_al_bajar = al_bajar
	return true


func sorbiendo() -> bool:
	return fase != ""


## Cuánto del trago ya pasó por la bombilla: 0 subiendo, crece mientras se sostiene, 1 al bajar.
func trago() -> float:
	match fase:
		"subir":
			return 0.0
		"sostener":
			return clampf(_fase_t / _sostiene, 0.0, 1.0)
	return 1.0


## Soltar, cambiar de objeto, una charla o la pausa: el mate baja suave desde donde estaba. Si ya
## había tomado, Nico dice lo suyo al bajarlo, salvo que se pida callar (pausa, charla).
func cortar_sorbo(hablar := true):
	if fase == "subir" or fase == "sostener":
		_bajar(hablar)


## De golpe, sin animación: suena y avisa lo pendiente (pruebas y panel de desarrollo).
func terminar_sorbo():
	if fase == "":
		return
	var tocar := _al_tocar
	_al_tocar = Callable()
	if tocar.is_valid():
		tocar.call()
	_bajar()
	fase = ""
	sorbo = 0.0
	_tiron = 0.0
	_sorbo_de = null
	_gesto()


## Sin llegar a los labios no se tomó: no suena ni se avisa nada.
func _bajar(hablar := true):
	var tomo := not _al_tocar.is_valid()
	_baja_desde = sorbo
	fase = "bajar"
	_fase_t = 0.0
	_tiron = 0.0
	_al_tocar = Callable()
	var avisar := _al_bajar
	_al_bajar = Callable()
	if avisar.is_valid() and tomo and hablar:
		avisar.call()


func _animar_sorbo(dt: float):
	if fase == "":
		return
	if fase != "bajar" and (mano != _sorbo_de or j.ui.modo != "" or j.lectura != ""):
		# Una charla o un papel que se abre no se tapan con lo que piensa Nico.
		_bajar(j.ui.modo == "" and j.lectura == "")
	_fase_t += dt
	_pulso += dt
	match fase:
		"subir":
			var u := minf(_fase_t / SUBIDA, 1.0)
			sorbo = ease(u, -2.2)
			if u >= TOCA and _al_tocar.is_valid():
				var tocar := _al_tocar
				_al_tocar = Callable()
				tocar.call()
			if u >= 1.0:
				fase = "sostener"
				_fase_t = 0.0
		"sostener":
			sorbo = 1.0
			# El último se termina de chupar con un tirón corto antes de bajar.
			var resto := _sostiene - _fase_t
			_tiron = sin(PI * clampf(1.0 - resto / .3, 0.0, 1.0)) if _ultimo and resto < .3 else 0.0
			if resto <= 0.0:
				_bajar()
		"bajar":
			var u := minf(_fase_t / (BAJADA * maxf(_baja_desde, .5)), 1.0)
			sorbo = _baja_desde * (1.0 - ease(u, -1.8))
			if u >= 1.0:
				fase = ""
				sorbo = 0.0
				_sorbo_de = null


## La cámara acompaña: cabecea y cierra un poco el lente, respira mientras sostiene y vuelve.
## Se suma a la mirada de Nico (nico.gesto), no la pisa.
func _gesto():
	var respira := (sin(_pulso * TAU * .55) * .0026 + sin(_pulso * 11.0) * .0007) * sorbo
	j.nico.gesto = Vector3(
		-deg_to_rad(_cabeceo) * sorbo + respira - .012 * _tiron, sin(_pulso * TAU * .31) * .0015 * sorbo, CIERRE * sorbo
	)
	j.nico.aplicar_gesto()


## Lo que se ve del objeto en la mano. El cuerpo se mueve con la física, a sesenta pasos por
## segundo, y la cámara gira con cada cuadro: dibujado donde está el cuerpo, el objeto temblaba
## delante de la cara. Las mallas cuelgan de una raíz fija por objeto y se dibujan en la pose
## exacta de cada cuadro. Si el cuerpo quedó trabado contra algo, se ven donde está el cuerpo.
var _vista: Node3D
var _vista_de: RigidBody3D
var _trabado := 0.0


## Agrupar una vez, antes de jugar. Cambiar de padre cada malla al levantar y soltar
## desregistraba y volvía a registrar todas las piezas en el escenario 3D.
func preparar_vistas():
	for b in get_children():
		if b is RigidBody3D and b.has_meta("id"):
			_vista_para(b)


func _vista_para(b: RigidBody3D) -> Node3D:
	# Los productos del mostrador se crean recién cuando se sacan de la heladera.
	if b.has_meta(&"vista_mano"):
		return b.get_meta(&"vista_mano")
	var raiz := Node3D.new()
	raiz.name = "Vista"
	b.add_child(raiz)
	for n in b.get_children():
		if (
			n is Node3D
			and n != raiz
			and not (n is CollisionShape3D or n is AudioStreamPlayer3D)
			and not n.is_queued_for_deletion()
		):
			n.reparent(raiz, false)
	b.set_meta(&"vista_mano", raiz)
	# El color de la primera pieza, para los pedazos si se rompe: después las piezas lisas se funden en
	# una malla (turno._fundir_quietos) y la primera ya no dice de qué color era el cuerpo.
	var color := Color.WHITE
	if raiz.get_child_count() > 0:
		var primera := raiz.get_child(0)
		if primera is MeshInstance3D and primera.material_override is BaseMaterial3D:
			color = primera.material_override.albedo_color
	b.set_meta(&"color", color)
	return raiz


func _process(_dt: float):
	_acercamiento = move_toward(_acercamiento, 1.0 if mirando else 0.0, _dt * 5.0)
	_toma = move_toward(_toma, 1.0, _dt / .26)
	if mano and j.manos:
		levante = move_toward(levante, 0.0, _dt / lerpf(.3, .95, j.manos.peso(mano)))
	_animar_sorbo(_dt)
	_gesto()
	if _vista_de != mano:
		_devolver_vista()
	if not mano or not is_instance_valid(mano):
		return
	if not _vista:
		_vista_de = mano
		_vista = _vista_para(mano)
		_trabado = 0.0
	var pose := _pose_mano()
	# Lo pesado se queda un poco atrás cuando se gira la mirada: el giro de la cámara llega con demora.
	var cam: Camera3D = j.nico.cam
	var kilos: float = j.manos.peso(mano) if j.manos else 0.0
	var giro := cam.global_basis.orthonormalized()
	_giro_suave = _giro_suave.slerp(giro, 1.0 - exp(-_dt * lerpf(40.0, 9.0, kilos))).orthonormalized()
	if kilos > 0.0 and sorbo == 0.0 and j.ui.modo == "":
		pose = Transform3D(_giro_suave, cam.global_position) * (cam.global_transform.affine_inverse() * pose)
	# Apoyado contra algo, la vista va volviendo al cuerpo: si no, se metería en la pared.
	var meta := 0.0 if mano.get_contact_count() == 0 else 1.0
	_trabado = move_toward(_trabado, meta, _dt * 8.0)
	pose = pose.interpolate_with(mano.global_transform, _trabado)
	# Recién agarrado viene desde donde estaba: la mano lo trae, no aparece pegado a la cara.
	if _toma < 1.0:
		var sigue := lerpf(1.0 - exp(-_dt * 13.0), 1.0, smoothstep(.65, 1.0, _toma))
		pose = _vista.global_transform.interpolate_with(pose, sigue)
	_vista.global_transform = pose


func _devolver_vista():
	if is_instance_valid(_vista):
		_vista.transform = Transform3D.IDENTITY
	_vista = null
	_vista_de = null


func _sostener(dt: float):
	var cam: Camera3D = j.nico.cam
	if _sacudir > 0.0:
		_sacudir = maxf(0.0, _sacudir - dt)
	if girando != 0.0:
		girar(girando * dt * 2.6)
	var pose := _pose_mano()
	var meta := pose.origin
	var giro := pose.basis
	var falta := meta - mano.global_position
	mano.linear_velocity = (falta / maxf(dt, .001) * .55).limit_length(9.0)
	var q := (giro.orthonormalized() * mano.global_basis.orthonormalized().inverse()).get_rotation_quaternion()
	var angulo := q.get_angle()
	if angulo > PI:
		angulo -= TAU
	var eje := q.get_axis() if absf(angulo) > .0001 else Vector3.ZERO
	mano.angular_velocity = (eje * angulo / maxf(dt, .001) * .5).limit_length(22.0)
	# Se suelta si quedó trabado detrás de un mueble.
	if falta.length() > .6:
		_soltar_lejos += dt
	else:
		_soltar_lejos = 0.0
	# Si Nico aparece en otro lado (panel de desarrollo), el objeto viaja con él.
	if cam.global_position.distance_to(mano.global_position) > ALCANCE:
		mano.global_position = meta
		_soltar_lejos = 0.0
	elif _soltar_lejos > .25:
		# Trabado detrás del mostrador: si en la mano hay lugar, vuelve a la mano. Si no, se deja con cuidado.
		# La mano puede quedar unos centímetros adentro del mueble (girarse con una caja al lado de la
		# góndola): se prueba un poco más arriba antes de soltarlo.
		_soltar_lejos = 0.0
		for alto in [0.0, .05, .1, .15, .2]:
			if _libre(mano, meta + Vector3.UP * alto):
				mano.global_position = meta + Vector3.UP * alto
				return
		soltar()


func romper(b: RigidBody3D):
	var pos := b.global_position
	j.sonido.play_fx("rotura_vidrio", pos)
	_reaccion(pos, 6.0)
	b.hide()
	b.freeze = true
	b.collision_layer = 0
	b.collision_mask = 0
	var r := .34 + _azar.randf() * .16
	_charcos.append(g.ensuciar(Vector3(pos.x, 0, pos.z), Vector2(r, r), "#2d2a1f", "barro", _azar.randi(), 0.0, self))
	_vista_para(b)
	var color: Color = b.get_meta(&"color")
	for i in 8:
		var a := RigidBody3D.new()
		a.collision_layer = 32
		a.collision_mask = 1
		a.mass = .02
		add_child(a)
		a.global_position = pos + Vector3(_azar.randf_range(-.05, .05), .05, _azar.randf_range(-.05, .05))
		var t := Vector3(_azar.randf_range(.015, .04), .004, _azar.randf_range(.015, .035))
		var m: MeshInstance3D = g.box(a, Vector3.ZERO, t, "#" + color.lightened(.15).to_html(false))
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var c := CollisionShape3D.new()
		var s := BoxShape3D.new()
		s.size = t
		c.shape = s
		a.add_child(c)
		a.linear_velocity = Vector3(
			_azar.randf_range(-1.6, 1.6), _azar.randf_range(.4, 1.4), _azar.randf_range(-1.6, 1.6)
		)
		a.angular_velocity = Vector3(_azar.randf_range(-9, 9), _azar.randf_range(-9, 9), _azar.randf_range(-9, 9))
		_restos.append(a)


func _reaccion(pos: Vector3, fuerza: float):
	impacto.emit(pos, fuerza)
	if not j.gente or not j.gente.is_inside_tree():
		return
	if fuerza > 3.0:
		impacto_en_el_shop.emit(pos)
	# Quien esté en el shop se da vuelta a mirar: Sergio y, si hay, la visita.
	var presentes := ["sergio"]
	if j.desvio.activo and j.desvio.elenco and j.desvio.elenco.visita.has("quien"):
		presentes.append(j.desvio.elenco.visita.quien)
	for id in presentes:
		var nodo: Node3D = j.gente.get_node_or_null(id.capitalize())
		if not nodo or not nodo.visible:
			continue
		var lejos := nodo.global_position.distance_to(pos)
		if lejos > 9.0:
			continue
		if j.gente.has_method("mirar"):
			_golpes[id] = _golpes.get(id, 0) + 1
			var golpe: int = _golpes[id]
			j.gente.mirar(id, pos + Vector3.UP * .1)
			get_tree().create_timer(2.6).timeout.connect(
				func():
					if golpe == _golpes[id] and j.gente.has_method("mirar"):
						j.gente.mirar(id, j.nico.cam)
			)
			# Después lo suelta: si no, la mirada le gana a lo que dicte la historia (salvo que estén charlando).
			get_tree().create_timer(5.6).timeout.connect(
				func():
					if golpe != _golpes[id] or not j.gente.has_method("mirar"):
						return
					if not (j.conversacion.activo and j.conversacion.actor == id):
						j.gente.mirar(id, null)
			)
		if id == "sergio" and _queja <= 0.0 and fuerza > 2.4:
			_queja = 14.0
			j.hud.aviso(
				[Copy.t("objeto.romper.sergio_1"), Copy.t("objeto.romper.sergio_2"), Copy.t("objeto.romper.sergio_3")][
					_azar.randi_range(0, 2)
				],
				3.2
			)


## Despierta los objetos cercanos, por si se quedaron sin apoyo.
func despertar(pos: Vector3, radio: float):
	for b in lista:
		if b != mano and not b.freeze and b.visible and b.global_position.distance_to(pos) < radio:
			b.sleeping = false


func reponer(b: RigidBody3D):
	# Lo de la cigarrera, la heladera y la plata del mostrador vuelve a su lugar (mostrador.gd).
	if b.has_meta("mostrador"):
		j.mostrador.rescatar(b)
		return
	b.transform = _inicio[b]
	b.linear_velocity = Vector3.ZERO
	b.angular_velocity = Vector3.ZERO
	b.sleeping = false
	if b.has_meta("estante"):
		b.freeze = true


func reiniciar():
	# El panel de desarrollo repone todos los objetos, incluidos los guardados.
	j.paseo.bolsillos.fill(null)
	if mano:
		soltar(false)
	for r in _restos:
		if is_instance_valid(r):
			r.queue_free()
	_restos.clear()
	for c in _charcos:
		g.limpiar(c)
	_charcos.clear()
	for b in lista:
		# Lo que cuenta la historia (meta «trama») no vuelve a su lugar: lo repone su dueño desde los datos.
		if b.has_meta("mostrador") or b.get_meta("trama", false):
			continue
		b.show()
		b.freeze = false
		b.collision_layer = CAPA
		b.collision_mask = 1 | CAPA
		reponer(b)
	j.mostrador.reiniciar()
	_silencio = 1.5
