extends Node3D
const Copy = preload("res://copy.gd")
## El mate de Nico. Se arma, se ceba, se toma y se lava sin depender de la historia.
## La mesada está detrás del mostrador, contra la pared del calendario.

const ANAFE = Vector3(.95, .97, 4.68)
const PILETA = Vector3(1.95, .93, 4.66)
const TACHO = Vector3(2.62, 0, 4.68)
## La bombilla del mate prestado aparece en el piso del baño, al pie del lavabo: sobre la pileta la tapaba el área de la canilla.
const LAVABO = Vector3(10.14, .03, -1.9)
## Al vaciar el mate, la bombilla queda sobre la mesada y no en el hueco junto al tacho.
const BOMBILLA_MESADA = Vector3(2.29, .97, 4.62)
const MESADA_Y := .9472
## Fracción de pava por segundo que se va mientras hierve a borbotones.
const GASTO_HERVOR := .005
var RICO := [
	Copy.t("mate.sorbo.gusto"),
	Copy.t("mate.sorbo.punto_justo"),
	Copy.t("mate.sorbo.ruta"),
	Copy.t("mate.sorbo.frio"),
	Copy.t("mate.sorbo.volver_a_caja")
]
## Cebadas que aguanta la yerba antes de quedar lavada.
const LAVADO := 12
## Sorbos que da cada cebada, entre el mínimo y el máximo.
const SORBOS := Vector2i(3, 5)
## Radio de la boca por dentro: la yerba y el agua llegan hasta la pared.
const BOCA := .0305
## Verde de la yerba nueva y el verde amarronado pálido de la yerba lavada.
const VERDE := Color("#6f9a2c")
const LAVADA := Color("#9c9468")
var j
var g
var o
var mate: RigidBody3D
var pava: RigidBody3D
var termo: RigidBody3D
var yerba: RigidBody3D
var bombilla: RigidBody3D
var _yerba_vis: MeshInstance3D
var _interior: MeshInstance3D
var _mat_seca: StandardMaterial3D
var _mat_mojada: StandardMaterial3D
var _bombilla_vis: Node3D
var _agua_vis: MeshInstance3D
var _bobina: MeshInstance3D
var _chorro: MeshInstance3D
var _vapor: CPUParticles3D
var _vapor_mate: CPUParticles3D
var _vapor_fuerte: CPUParticles3D
var _gotas: CPUParticles3D
var _gotas_tapa: CPUParticles3D
var _charco: MeshInstance3D
var _hervor: AudioStreamPlayer3D
var _silbido: AudioStreamPlayer3D
var _borbotones: AudioStreamPlayer3D
var _seca: AudioStreamPlayer3D
var _burbujeo := 0.0
var _chirrido_t := 0.0
var _revisar := 0.0
## La bombilla que se cae con el mate aparece al lado cuando el mate se queda quieto.
var _bombilla_pendiente := false
var _canilla: AudioStreamPlayer3D
var _canilla_t := 0.0
# Estado del mate.
var cargado := true
var montana := true
var puesta := true
var cebado := false
var cebado_temp := 0.0
var sucio := false
var tapada := false
var quemado := false
var cebadas := 2
## Sorbos que le quedan a la cebada y los que tenía al cebarla (para el nivel del agua).
var sorbos := 0
var sorbos_cebada := 0
## La yerba se secó en la hora que pasó: ya no brilla, pero sigue igual de lavada.
var seco := false
var _agua_y := 0.0
var _sorbo_n := 0
## Un sorbo en camino a la boca: el agua baja mientras se sostiene y en el último se ve hasta el final.
var _tragando := false
var movido := 0.0
# Agua.
var pava_agua := 0.0
var pava_temp := 18.0
var termo_agua := .5
var termo_temp := 71.0
var anafe := false
var en_anafe := true
## Al retomar la pava arranca en el anafe: si se guardó en otro lado, el anafe no la calentó.
var _pava_afuera := false
var _vacia_avisada := false
var derramado := 0.0
var secada := false
var prestado := false
var _rico := 0


func build(juego, objetos):
	j = juego
	g = juego.g
	o = objetos
	# Mesada, pileta, anafe y tacho.
	g.box(self, Vector3(1.45, .465, 4.68), Vector3(1.8, .93, .5), "#6a4a33", true)
	# La tapa de la mesada también es sólida: lo que se apoya no se hunde en la fórmica.
	g.box(self, Vector3(1.45, .93, 4.68), Vector3(1.84, .03, .54), "#c9c0a8", true)
	for x in [.8, 1.45, 2.1]:
		g.box(self, Vector3(x, .5, 4.425), Vector3(.6, .8, .012), "#5a3d2a")
		g.box(self, Vector3(x + .22, .75, 4.415), Vector3(.02, .1, .02), "#c8c2b0")
	# La pileta y el anafe también son sólidos: lo que cae ahí no se mete adentro de la chapa.
	g.box(self, Vector3(1.95, .947, 4.66), Vector3(.5, .012, .38), "#9fa4a6", true)
	g.box(self, Vector3(1.95, .952, 4.66), Vector3(.42, .012, .3), "#4a4e50", true)
	g.cyl(self, Vector3(1.95, 1.03, 4.87), .013, .17, "#c8c8c2", 6)
	g.box(self, Vector3(1.95, 1.11, 4.8), Vector3(.022, .022, .16), "#c8c8c2")
	g.box(self, Vector3(2.04, 1.03, 4.87), Vector3(.05, .02, .02), "#b6362a")
	_chorro = g.cyl(self, Vector3(1.95, 1.03, 4.73), .007, .16, "#94ccde", 5)
	_chorro.hide()
	g.action(self, PILETA + Vector3(0, .08, 0), Vector3(.52, .24, .42), "pileta", Copy.t("mate.accion.abrir_canilla"))
	g.box(self, Vector3(.95, .95, 4.68), Vector3(.34, .04, .32), "#2b2b2b", true)
	_bobina = g.cyl(self, Vector3(.95, .972, 4.68), .1, .006, "#3a2a22", 12)
	g.box(self, Vector3(.95, .95, 4.52), Vector3(.05, .03, .02), "#d8d2c2")
	g.action(self, ANAFE + Vector3(0, .02, 0), Vector3(.36, .08, .34), "anafe", Copy.t("mate.accion.prender_anafe"))
	var tacho := StaticBody3D.new()
	add_child(tacho)
	tacho.position = TACHO + Vector3.UP * .23
	g.shape(tacho, Vector3(.34, .46, .34))
	g.cyl(self, TACHO + Vector3.UP * .23, .17, .46, "#3d4a3f", 10)
	g.cyl(self, TACHO + Vector3.UP * .455, .15, .01, "#151715", 10)
	g.action(self, TACHO + Vector3.UP * .5, Vector3(.36, .14, .36), "tacho", Copy.t("mate.accion.tacho"))
	# Mate, termo y yerba quedan sobre el mostrador, juntos y a la derecha: al lado de la caja no hay nada.
	mate = o.nuevo(
		"mate", "mate", Vector3(.37, 1.014, 2.58), "simple", Vector3(.045, .095, .045), "#71381f", .15, "madera"
	)
	_calabaza()
	_bombilla_vis = Node3D.new()
	mate.add_child(_bombilla_vis)
	_bombilla_vis.position = Vector3(.02, .075, 0)
	_bombilla_vis.rotation.z = -.32
	# Alpaca: de cerca, en la boca, se tiene que leer metal y no un palito claro.
	var cana: MeshInstance3D = g.cyl(_bombilla_vis, Vector3.ZERO, .0045, .2, "#d6d2c4", 6)
	var alpaca := StandardMaterial3D.new()
	alpaca.albedo_color = Color("#a6a49d")
	alpaca.metallic_specular = .8
	alpaca.roughness = .4
	cana.material_override = alpaca
	g.cyl(_bombilla_vis, Vector3(0, .1, 0), .006, .012, "#b49a55", 6)
	# Un hilo de vapor al llevarlo a la boca, si el agua está caliente.
	_vapor_mate = _particulas(
		mate, Vector3(-.008, .04, 0), 6, .9, Color(.93, .95, .96, .1), .011, Vector3.UP * .05, Vector3.UP, 18, .03, .08
	)
	termo = o.nuevo(
		"termo", "termo", Vector3(.5, 1.014, 2.46), "simple", Vector3(.045, .3, .045), "#a19d8d", .8, "plastico"
	)
	g.cyl(termo, Vector3(0, -.13, 0), .048, .05, "#292320", 12)
	g.cyl(termo, Vector3(0, .12, 0), .047, .04, "#c4bda5", 12)
	g.cyl(termo, Vector3(0, .16, 0), .04, .05, "#252220", 12)
	g.box(termo, Vector3(.065, .02, 0), Vector3(.022, .24, .035), "#232223")
	yerba = o.nuevo(
		"yerba",
		Copy.t("objeto.paquete_yerba"),
		Vector3(.27, 1.014, 2.33),
		"caja",
		Vector3(.11, .2, .07),
		"#d8c85a",
		.5,
		"carton"
	)
	g.box(yerba, Vector3(0, -.02, .0365), Vector3(.09, .05, .002), "#2d5a2a")
	g.box(yerba, Vector3(0, .08, .0365), Vector3(.1, .025, .002), "#b8262a")
	bombilla = o.nuevo(
		"bombilla", "bombilla", Vector3(.2, 1.014, 2.8), "caja", Vector3(.012, .012, .2), "#d6d2c4", .03, "lata"
	)
	g.box(bombilla, Vector3(0, 0, -.09), Vector3(.028, .006, .03), "#c9c4b4")
	# Si se pierde o se cae del mapa, vuelve a la mesada como al vaciar el mate.
	o._inicio[bombilla] = Transform3D(Basis.IDENTITY, BOMBILLA_MESADA + Vector3.UP * .01)
	pava = o.nuevo("pava", "pava", ANAFE, "simple", Vector3(.085, .15, .085), "#9b9d99", .9, "lata")
	g.cyl(pava, Vector3(0, .078, 0), .062, .012, "#7d7f7b", 12)
	g.cyl(pava, Vector3(0, .094, 0), .012, .02, "#222222", 6)
	var pico: MeshInstance3D = g.box(pava, Vector3(.1, .025, 0), Vector3(.09, .024, .024), "#9b9d99")
	pico.rotation.z = .65
	for x in [-.05, .05]:
		g.box(pava, Vector3(x, .115, 0), Vector3(.012, .05, .012), "#1d1d1d")
	g.box(pava, Vector3(0, .142, 0), Vector3(.13, .016, .02), "#1d1d1d")
	_vapor = _particulas(
		pava,
		Vector3(.14, .06, 0),
		14,
		1.3,
		Color(.92, .94, .95, .16),
		.02,
		Vector3.UP * .06,
		Vector3(.3, 1, 0),
		14,
		.18,
		.32
	)
	# Hervor fuerte: más vapor por el pico y la tapa, y gotas que saltan.
	_vapor_fuerte = _particulas(
		pava,
		Vector3(.07, .1, 0),
		30,
		1.6,
		Color(.93, .95, .96, .22),
		.028,
		Vector3.UP * .1,
		Vector3(.2, 1, 0),
		28,
		.25,
		.5
	)
	_vapor_fuerte.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_vapor_fuerte.emission_box_extents = Vector3(.07, .01, .04)
	_gotas = _particulas(
		pava,
		Vector3(.145, .065, 0),
		10,
		.45,
		Color(.75, .86, .92, .75),
		.0045,
		Vector3.DOWN * 9.8,
		Vector3(.6, .5, 0),
		30,
		.5,
		.95
	)
	_gotas_tapa = _particulas(
		pava, Vector3(0, .1, 0), 6, .4, Color(.75, .86, .92, .75), .004, Vector3.DOWN * 9.8, Vector3.UP, 60, .45, .8
	)
	_hervor = j.sonido.bucle("pava_hervor", pava, -40.0, 2.2)
	_silbido = j.sonido.bucle("pava_silbido", pava, -14.0, 3.5)
	_borbotones = j.sonido.bucle(
		"pava_borbotones", pava, j.sonido.GAIN.pava_borbotones, j.sonido.RADIOS.pava_borbotones
	)
	_seca = j.sonido.bucle("pava_seca", pava, j.sonido.GAIN.pava_seca, j.sonido.RADIOS.pava_seca)
	for b in [mate, termo, pava, yerba]:
		b.set_meta("parado", true)
	_canilla = j.sonido.bucle("canilla_chorro", self, -12.0, 1.8)
	_canilla.position = PILETA
	reiniciar()


## La calabaza abierta: el cilindro de objetos.nuevo() queda solo como colisión. Por la boca
## se ven la virola, la yerba armada en montañita y el agua cuando está cebado.
func _calabaza():
	for c in mate.get_children():
		if c is MeshInstance3D:
			c.queue_free()
	var afuera := _torno(
		PackedVector2Array(
			[
				Vector2(0, -.0475),
				Vector2(.026, -.0475),
				Vector2(.034, -.044),
				Vector2(.041, -.036),
				Vector2(.046, -.022),
				Vector2(.047, -.008),
				Vector2(.045, .008),
				Vector2(.041, .021),
				Vector2(.037, .031),
				Vector2(.0345, .039)
			]
		),
		20
	)
	_pieza(afuera, _material(Color("#71381f"), .8))
	_interior = _pieza(
		_torno(
			PackedVector2Array(
				[
					Vector2(.0345, .039),
					Vector2(.031, .034),
					Vector2(BOCA, .015),
					Vector2(.029, .004),
					Vector2(.02, -.003),
					Vector2(0, -.005)
				]
			),
			20
		),
		_material(Color("#3a2416"), .9)
	)
	g.cyl(mate, Vector3(0, -.043, 0), .03, .009, "#4c2c20", 12)
	# La virola de alpaca sobre el borde.
	var virola := TorusMesh.new()
	virola.inner_radius = .0305
	virola.outer_radius = .0375
	virola.rings = 20
	virola.ring_segments = 6
	var anillo := _pieza(virola, _material(Color("#c4beb0"), .35, .6))
	anillo.position.y = .039
	_mat_seca = _material(VERDE, .95)
	_mat_seca.albedo_texture = _textura_yerba()
	_mat_mojada = _material(VERDE.darkened(.45), .38)
	_mat_mojada.albedo_texture = _mat_seca.albedo_texture
	_mat_mojada.metallic_specular = .7
	_yerba_vis = _pieza(ArrayMesh.new(), null)
	# El agua: un disco que llega a la pared y deja asomar la montañita.
	var disco := CylinderMesh.new()
	disco.top_radius = BOCA
	disco.bottom_radius = BOCA
	disco.height = .0012
	disco.radial_segments = 20
	disco.rings = 0
	var agua := _material(Color(.36, .4, .16, .82), .06, .15, true)
	agua.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	agua.metallic_specular = 1.0
	_agua_vis = _pieza(disco, agua)


func _pieza(malla: Mesh, m: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = malla
	n.material_override = m
	mate.add_child(n)
	return n


## Las caras miran hacia afuera (la calabaza, la virola) o hacia arriba (la montañita): con una sola cara, el
## sombreador es el de cualquier pieza lisa. `dos_caras`, para el agua, que es el de la niebla de la laguna.
func _material(color: Color, aspereza: float, metal := 0.0, dos_caras := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = aspereza
	m.metallic = metal
	if dos_caras:
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## Superficie de revolución con el perfil (radio, altura). Las normales salen del perfil:
## hacia afuera mientras sube y hacia el eje cuando baja por dentro.
func _torno(perfil: PackedVector2Array, lados: int) -> ArrayMesh:
	var normales := PackedVector2Array()
	for i in perfil.size():
		var a := perfil[maxi(i - 1, 0)]
		var b := perfil[mini(i + 1, perfil.size() - 1)]
		var d := (b - a).normalized()
		normales.append(Vector2(d.y, -d.x))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in perfil.size() - 1:
		for k in lados:
			# gancho de aspecto.gd: las caras miran hacia afuera (al revés, el mate se alumbraba por dentro y quedaba negro)
			var esquinas := [[i, k], [i + 1, k + 1], [i + 1, k], [i, k], [i, k + 1], [i + 1, k + 1]]
			for e in esquinas:
				var p := perfil[e[0]]
				var n := normales[e[0]]
				var t := TAU * float(e[1]) / lados
				st.set_normal(Vector3(cos(t) * n.x, n.y, sin(t) * n.x).normalized())
				st.add_vertex(Vector3(cos(t) * p.x, p.y, sin(t) * p.x))
	return st.commit()


## Hojas, palitos y polvo de yerba en gris: el color lo pone el material según lo lavada que esté.
static var _grano: ImageTexture


func _textura_yerba() -> ImageTexture:
	if _grano:
		return _grano
	var img := Image.create_empty(128, 128, false, Image.FORMAT_RGB8)
	var azar := RandomNumberGenerator.new()
	azar.seed = 1406
	for y in 128:
		for x in 128:
			var v := azar.randf_range(.66, .9)
			img.set_pixel(x, y, Color(v, v, v * .95))
	for i in 1400:
		var x := azar.randi_range(0, 126)
		var y := azar.randi_range(0, 126)
		var v := azar.randf_range(.3, .5)
		for d in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1)]:
			if azar.randf() < .8:
				img.set_pixelv(Vector2i(x, y) + d, Color(v, v * 1.05, v * .85))
	# Palitos claros, más amarillos.
	for i in 170:
		var p := Vector2(azar.randf_range(4, 124), azar.randf_range(4, 124))
		var rumbo := Vector2.RIGHT.rotated(azar.randf() * TAU)
		var v := azar.randf_range(1.0, 1.15)
		for l in azar.randi_range(3, 7):
			var q := Vector2i(p + rumbo * l)
			img.set_pixelv(
				q.clamp(Vector2i.ZERO, Vector2i(127, 127)), Color(minf(1.0, v * 1.08), minf(1.0, v), v * .62)
			)
	img.generate_mipmaps()
	_grano = ImageTexture.create_from_image(img)
	return _grano


## Alto de la yerba en el punto (x, z) de la boca. Armada, la montañita sube del lado contrario
## a la bombilla (+x) y deja un pocito donde entra el agua.
func _alto_yerba(x: float, z: float) -> float:
	var grano := (
		sin(x * 1300.0 + z * 410.0) * sin(z * 1150.0 - x * 520.0) * .0009 + sin(x * 2900.0 - z * 2300.0) * .0004
	)
	if not montana:
		return .027 + grano
	var s := smoothstep(-BOCA, BOCA, x)
	var pozo := .006 * exp(-(pow(x - .013, 2) + z * z) / .00009)
	return lerpf(.0372, .011, s) - pozo + grano * 1.4


## La montañita como malla: lo que el agua ya tocó va en otra superficie, más oscura y brillante.
func _armar_yerba():
	var hasta := -1.0
	if cebadas > 0 and not seco:
		hasta = .021 + .0011 * cebadas
	if cebado:
		hasta = maxf(hasta, _agua_y + .002)
	var partes := [SurfaceTool.new(), SurfaceTool.new()]
	var usadas := [0, 0]
	for st in partes:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var anillos := 9
	var lados := 28
	var punto := func(i: int, k: int) -> Vector3:
		var r := BOCA * float(i) / anillos
		var t := TAU * float(k) / lados
		var x := cos(t) * r
		var z := sin(t) * r
		return Vector3(x, _alto_yerba(x, z), z)
	for i in anillos:
		for k in lados:
			var tris := [[punto.call(i, k), punto.call(i + 1, k), punto.call(i + 1, k + 1)]]
			if i > 0:
				tris.append([punto.call(i, k), punto.call(i + 1, k + 1), punto.call(i, k + 1)])
			for tri in tris:
				var medio: float = (tri[0].y + tri[1].y + tri[2].y) / 3.0
				var cual := 1 if medio < hasta + sin(tri[0].x * 900.0) * .0012 else 0
				usadas[cual] += 1
				for v in tri:
					var d := .0006
					var n := (
						Vector3(
							_alto_yerba(v.x - d, v.z) - _alto_yerba(v.x + d, v.z),
							2.0 * d,
							_alto_yerba(v.x, v.z - d) - _alto_yerba(v.x, v.z + d)
						)
						. normalized()
					)
					partes[cual].set_normal(n)
					partes[cual].set_uv(Vector2(v.x, v.z) / (BOCA * 2.0) + Vector2(.5, .5))
					partes[cual].add_vertex(v)
	var malla := ArrayMesh.new()
	for c in 2:
		if usadas[c] == 0:
			continue
		partes[c].commit(malla)
		malla.surface_set_material(malla.get_surface_count() - 1, _mat_mojada if c == 1 else _mat_seca)
	_yerba_vis.mesh = malla


func _particulas(
	padre: Node3D,
	pos: Vector3,
	cantidad: int,
	vida: float,
	color: Color,
	radio: float,
	gravedad: Vector3,
	rumbo: Vector3,
	abre: float,
	vel_min: float,
	vel_max: float
) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	padre.add_child(p)
	p.position = pos
	p.amount = cantidad
	p.lifetime = vida
	p.direction = rumbo
	p.spread = abre
	p.initial_velocity_min = vel_min
	p.initial_velocity_max = vel_max
	p.gravity = gravedad
	p.scale_amount_min = .7
	p.scale_amount_max = 1.6
	var bola := SphereMesh.new()
	bola.radius = radio
	bola.height = radio * 2.0
	bola.radial_segments = 6
	bola.rings = 3
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = color
	bola.material = m
	p.mesh = bola
	p.emitting = false
	return p


func reiniciar():
	# Prestado o en la mano, el mate vuelve al mostrador entero y con colisión.
	if o.mano in [mate, pava, termo, yerba, bombilla]:
		o.soltar(false)
	mate.show()
	mate.freeze = false
	mate.collision_layer = o.CAPA
	mate.collision_mask = 1 | o.CAPA
	o.reponer(mate)
	movido = 0.0
	_bombilla_pendiente = false
	derramado = 0.0
	secada = false
	_burbujeo = 0.0
	if _charco:
		_charco.queue_free()
		_charco = null
	cargado = true
	montana = true
	puesta = true
	cebado = false
	sucio = false
	tapada = false
	quemado = false
	prestado = false
	_tragando = false
	# Sergio dejó el mate armado y con un par de cebadas: se puede tomar apenas se ceba.
	cebadas = 2
	sorbos = 0
	sorbos_cebada = 0
	seco = false
	_agua_y = 0.0
	pava_agua = 0.0
	pava_temp = 18.0
	termo_agua = .5
	termo_temp = 71.0
	anafe = false
	_pava_afuera = false
	_vacia_avisada = false
	mate.show()
	_apoyar_pava()
	_guardar_bombilla()
	_mostrar()


func _apoyar_pava(rumbo := -.4):
	pava.linear_velocity = Vector3.ZERO
	pava.angular_velocity = Vector3.ZERO
	pava.global_transform = Transform3D(Basis(Vector3.UP, rumbo), ANAFE + Vector3.UP * .079)
	pava.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	pava.freeze = true
	en_anafe = true


func _guardar_bombilla():
	bombilla.hide()
	bombilla.freeze = true
	bombilla.collision_layer = 0
	bombilla.collision_mask = 0


func _soltar_bombilla(pos: Vector3):
	# En la mano ya está suelta: no se la saca de ahí.
	if bombilla == o.mano:
		return
	bombilla.show()
	bombilla.collision_layer = o.CAPA
	bombilla.collision_mask = 1 | o.CAPA
	bombilla.freeze = false
	bombilla.global_transform = Transform3D(Basis.IDENTITY, _lugar_bombilla(pos))
	bombilla.linear_velocity = Vector3.ZERO
	bombilla.angular_velocity = Vector3.ZERO
	bombilla.sleeping = false
	bombilla.set_meta("perdido", 0.0)


## Un lugar cerca de `centro` donde la bombilla entra sin meterse en un mueble, en el mate ni en
## otro objeto, y sin una pared en el medio. Si no hay ninguno, la mesada.
func _lugar_bombilla(centro: Vector3) -> Vector3:
	for d in [
		Vector3.ZERO,
		Vector3(.1, 0, 0),
		Vector3(-.1, 0, 0),
		Vector3(0, 0, .12),
		Vector3(0, 0, -.12),
		Vector3(.1, 0, .12),
		Vector3(-.1, 0, -.12),
		Vector3(.1, 0, -.12),
		Vector3(-.1, 0, .12),
		Vector3(0, .1, 0)
	]:
		var p: Vector3 = centro + d
		if _cabe_bombilla(p) and a_la_vista(centro, p):
			return p
	if centro.distance_to(BOMBILLA_MESADA) > .01:
		return _lugar_bombilla(BOMBILLA_MESADA)
	return BOMBILLA_MESADA + Vector3.UP * .12


func _cabe_bombilla(p: Vector3) -> bool:
	var consulta := PhysicsShapeQueryParameters3D.new()
	var forma := BoxShape3D.new()
	forma.size = Vector3(.03, .016, .21)
	consulta.shape = forma
	consulta.transform = Transform3D(Basis.IDENTITY, p)
	consulta.collision_mask = 1 | o.CAPA
	consulta.exclude = [bombilla.get_rid()]
	return get_world_3d().direct_space_state.intersect_shape(consulta, 1).is_empty()


func a_la_vista(desde: Vector3, hasta: Vector3) -> bool:
	if desde.distance_to(hasta) < .001:
		return true
	var rayo := PhysicsRayQueryParameters3D.create(desde, hasta, 1)
	return get_world_3d().direct_space_state.intersect_ray(rayo).is_empty()


## La bombilla siempre está en un solo lugar: puesta en el mate (oculta, sin física) o suelta,
## a la vista y agarrable. Si quedó a mitad de camino, se acomoda.
func _cuidar_bombilla():
	if puesta:
		_bombilla_pendiente = false
		if bombilla == o.mano:
			o.soltar(false)
		if bombilla.visible or bombilla.collision_layer != 0 or not bombilla.freeze:
			_guardar_bombilla()
		if not _bombilla_vis.visible:
			_mostrar()
	elif _bombilla_pendiente:
		# El mate que se llevaron no la puede soltar al lado: vuelve a la mesada.
		if not mate.visible:
			_bombilla_pendiente = false
			_soltar_bombilla(BOMBILLA_MESADA)
	elif bombilla != o.mano and (not bombilla.visible or bombilla.collision_layer != o.CAPA):
		_soltar_bombilla(BOMBILLA_MESADA)
		if j.dev:
			j.dev.anotar("Mate  /  vuelve la bombilla")
	if not puesta and _bombilla_vis.visible:
		_mostrar()


func _mostrar():
	_yerba_vis.visible = cargado
	if cargado:
		_armar_yerba()
	_bombilla_vis.visible = puesta
	_agua_vis.visible = (cebado or _tragando) and cargado
	_agua_vis.position.y = _agua_y
	_bobina.material_override = g.material("#d4431b", 1.5) if anafe else g.material("#3a2a22")
	# De verde vivo a verde amarronado pálido con cada cebada. Quemada, más oscura; seca, opaca.
	var tono := VERDE.lerp(LAVADA, clampf(float(cebadas) / LAVADO, 0.0, 1.0))
	if quemado:
		tono = tono.darkened(.25)
	if seco:
		tono = tono.lerp(Color("#a8a27c"), .25)
	_mat_seca.albedo_color = tono
	_mat_mojada.albedo_color = tono.darkened(.48)
	# Sin yerba, la calabaza por dentro: oscura, verdosa si quedó sucia.
	_interior.material_override.albedo_color = Color("#3b3a1e") if sucio else Color("#3a2416")


func lavado() -> bool:
	return cargado and cebadas >= LAVADO


func _id(n) -> String:
	return str(n.get_meta("id")) if is_instance_valid(n) and n.has_meta("id") else ""


## La bolsa del tacho del shop según la lista de Sergio: «lleno», «vacio» (sin bolsa) o «nuevo».
func _tacho() -> String:
	var t: Dictionary = j.tareas.tachos.get("tacho", {})
	return str(t.get("estado", "lleno"))


## Texto para [E] según lo que hay en la mano y lo que se mira.
func accion(mano: RigidBody3D, blanco) -> String:
	var id := _id(blanco)
	if mano == null:
		match id:
			"anafe":
				return Copy.t("mate.accion.apagar_anafe") if anafe else Copy.t("mate.accion.prender_anafe")
			"pileta":
				return Copy.t("mate.accion.abrir_canilla")
			"tacho":
				return Copy.t("mate.accion.tacho") if _tacho() == "lleno" else ""
		return ""
	# Con el mate en la boca no se ceba ni se vacía: primero baja.
	if mano == mate and o.sorbiendo():
		return ""
	var tengo := _id(mano)
	if id == "pava" and en_anafe and tengo == "mate":
		return Copy.t("mate.accion.cebar_pava")
	match tengo + ">" + id:
		"pava>pileta":
			return Copy.t("mate.accion.llenar_pava")
		"pava>anafe":
			return Copy.t("mate.accion.poner_pava_anafe")
		"pava>termo":
			return Copy.t("mate.accion.pasar_agua_termo")
		"pava>mate", "termo>mate", "mate>termo", "mate>pava":
			return Copy.t("mate.accion.cebar")
		"yerba>mate", "mate>yerba":
			return Copy.t("mate.accion.echar_yerba")
		"bombilla>mate", "mate>bombilla":
			return Copy.t("mate.accion.poner_bombilla")
		"mate>tacho":
			return Copy.t("mate.accion.vaciar_yerba") if _tacho() != "vacio" else ""
		"mate>pileta":
			return Copy.t("mate.accion.enjuagar_mate")
		"mate>ruben", "mate>hombre":
			return Copy.t("mate.accion.convidar_mate") if cebado else ""
	return ""


## Texto para [R], lo que se hace con el objeto en la mano.
func uso(mano: RigidBody3D) -> String:
	if mano != mate:
		return ""
	if tapada:
		return Copy.t("mate.accion.acomodar_bombilla")
	if cebado and puesta:
		return Copy.t("mate.accion.tomar")
	if cargado and not puesta and not montana:
		return Copy.t("mate.accion.tapar_sacudir")
	return ""


## Con el mate en la mano y sin [R], lo que le falta para tomar. Desde las 03:12 no se guía.
func indicio(mano: RigidBody3D) -> String:
	if mano != mate or uso(mano) != "":
		return ""
	if j.historia.activo and j.historia.sin_aviso():
		return ""
	if not cargado:
		return Copy.t("mate.accion.sucio_enjuagalo_pileta") if sucio else Copy.t("mate.accion.vacio_echale_yerba")
	if lavado():
		return Copy.t("mate.accion.lavado_tira_yerba")
	if not puesta:
		return Copy.t("mate.accion.sin_bombilla")
	return Copy.t("mate.accion.sin_agua_cebalo")


func ejecutar(mano: RigidBody3D, blanco):
	var id := _id(blanco)
	var tengo := _id(mano) if mano else ""
	if mano == null:
		match id:
			"anafe":
				anafe = not anafe
				j.sonido.play_fx("clic", ANAFE)
				_mostrar()
			"pileta":
				_correr_agua(1.6)
				j.hud.aviso(Copy.t("mate.agua_salia_helada"))
			"tacho":
				if _tacho() == "lleno":
					j.hud.aviso(Copy.t("mate.puchos_tickets_yerba"))
		return
	if mano == mate and o.sorbiendo():
		return
	if id == "pava" and en_anafe and tengo == "mate":
		_cebar("pava")
		return
	match tengo + ">" + id:
		"pava>pileta":
			if pava_agua > .95:
				j.hud.aviso(Copy.t("mate.pava.ya_llena"))
				return
			_correr_agua(2.2)
			pava_agua = 1.0
			pava_temp = minf(pava_temp, 16.0)
			_vacia_avisada = false
			secada = false
			j.hud.aviso(Copy.t("mate.pava.llena") if en_anafe or not anafe else Copy.t("mate.pava.llevar_al_anafe"))
		"pava>anafe":
			o.soltar(false)
			_apoyar_pava()
			j.sonido.play_fx("soltar", ANAFE)
			if not anafe:
				j.hud.aviso(Copy.t("mate.pava.prender_anafe"))
		"pava>termo":
			if pava_agua < .05:
				j.hud.aviso(Copy.t("mate.pava.vacia"))
				return
			var total := minf(1.0, termo_agua + pava_agua)
			termo_temp = (termo_temp * termo_agua + pava_temp * (total - termo_agua)) / maxf(total, .01)
			pava_agua -= total - termo_agua
			termo_agua = total
			j.sonido.play_fx("cebar", termo.global_position)
			j.hud.aviso(Copy.t("mate.termo.lleno") if pava_temp > 65 else Copy.t("mate.termo.agua_tibia"))
		"pava>mate", "mate>pava":
			_cebar("pava")
		"termo>mate", "mate>termo":
			_cebar("termo")
		"yerba>mate", "mate>yerba":
			_echar_yerba()
		"bombilla>mate", "mate>bombilla":
			_poner_bombilla(tengo == "bombilla")
		"mate>tacho":
			if _tacho() == "vacio":
				return
			if not cargado:
				j.hud.aviso(Copy.t("mate.estaba_vacio"))
				return
			var con_bombilla := puesta
			_vaciar(BOMBILLA_MESADA)
			j.sonido.play_fx("vaciar", TACHO + Vector3.UP * .4)
			j.hud.aviso(
				Copy.t("mate.limpieza.dejar_bombilla") if con_bombilla else Copy.t("mate.limpieza.cambiar_yerba")
			)
		"mate>pileta":
			if cargado:
				j.hud.aviso(Copy.t("mate.limpieza.vaciar_antes_de_lavar"))
				return
			_correr_agua(1.5)
			sucio = false
			j.sonido.play_fx("enjuagar", PILETA)
			j.hud.aviso(Copy.t("mate.limpieza.enjuague_completo"))
		"mate>ruben":
			if not cebado:
				return
			cebado = false
			sorbos = 0
			j.hud.aviso(Copy.t("mate.convidar.ruben"), 5.5)
		"mate>hombre":
			if not cebado:
				return
			_prestar()
	_mostrar()


func _echar_yerba():
	if cargado:
		j.hud.aviso(Copy.t("mate.preparacion.ya_tiene_yerba"))
	elif sucio:
		j.hud.aviso(Copy.t("mate.preparacion.falta_enjuagar"))
	else:
		cargado = true
		montana = false
		cebadas = 0
		sorbos = 0
		seco = false
		quemado = false
		j.sonido.play_fx("yerba", mate.global_position)
		j.hud.aviso(Copy.t("mate.preparacion.cantidad_yerba"))


func _poner_bombilla(en_mano: bool):
	if not cargado:
		j.hud.aviso(Copy.t("mate.preparacion.primero_yerba"))
	elif puesta:
		j.hud.aviso(Copy.t("mate.bombilla.ya_colocada"))
	else:
		if en_mano:
			o.soltar(false)
		_guardar_bombilla()
		puesta = true
		tapada = false
		movido = 0.0
		j.sonido.play_fx("bombilla", mate.global_position)
		if cebado:
			j.hud.aviso(Copy.t("mate.bombilla.lista_para_tomar"))
		else:
			j.hud.aviso(Copy.t("mate.bombilla.lado_bajo") if montana else Copy.t("mate.preparacion.sin_sacudir"))


func usar(mano: RigidBody3D):
	if mano != mate:
		return
	if tapada:
		tapada = false
		movido = 0.0
		j.sonido.play_fx("bombilla", mate.global_position)
		j.hud.aviso(Copy.t("mate.bombilla.destapada"))
	elif cebado and not puesta:
		j.hud.aviso(Copy.t("mate.sorbo.sin_bombilla"))
	elif cebado and not o.sorbiendo():
		_tomar()
	elif lavado():
		j.hud.aviso(Copy.t("mate.sorbo.renovar_yerba"))
	elif cargado and puesta:
		j.hud.aviso(Copy.t("mate.sorbo.falta_cebar"))
	elif cargado and not puesta and not montana:
		montana = true
		o.sacudir(.8)
		j.sonido.play_fx("sacudir", mate.global_position)
		j.hud.aviso(Copy.t("mate.preparacion.sacudido"))
	_mostrar()


func _cebar(fuente: String):
	if not puesta:
		j.hud.aviso(Copy.t("mate.cebada.sin_bombilla") if cargado else Copy.t("mate.cebada.sin_yerba"))
		return
	if cebado:
		j.hud.aviso(Copy.t("mate.cebada.ya_tiene_agua"))
		return
	if lavado():
		j.hud.aviso(Copy.t("mate.sorbo.renovar_yerba"))
		return
	var agua := pava_agua if fuente == "pava" else termo_agua
	var temp := pava_temp if fuente == "pava" else termo_temp
	if agua < .04:
		j.hud.aviso(Copy.t("mate.cebada.llenar_pava") if fuente == "pava" else Copy.t("mate.cebada.llenar_termo"))
		return
	if fuente == "pava":
		pava_agua = maxf(0.0, pava_agua - .04)
	else:
		termo_agua = maxf(0.0, termo_agua - .04)
	cebado = true
	cebado_temp = temp
	cebadas += 1
	sorbos = randi_range(SORBOS.x, SORBOS.y)
	sorbos_cebada = sorbos
	seco = false
	# El agua llega al borde y en un momento la yerba la chupa.
	_agua_y = .0345
	j.sonido.play_fx("cebar", mate.global_position)
	if temp >= 93.0 and not quemado:
		quemado = true
		j.hud.aviso(Copy.t("mate.cebada.agua_hirviendo"), 4.0)
	elif temp < 55.0:
		j.hud.aviso(Copy.t("mate.cebada.agua_tibia"))
	if not montana and randf() < .4:
		tapada = true


## Un sorbo. El agua baja; el último suena a mate vacío y Nico, a veces, dice algo.
## Se cuenta recién cuando la bombilla toca los labios: un sorbo cortado antes no se tomó.
func _tomar():
	if tapada:
		_sorbo("sorbo", false, func(): return Copy.t("mate.sorbo.bombilla_tapada"))
		return
	# El panel de desarrollo marca cebado sin sorbos: alcanza para uno.
	var ultimo := maxi(sorbos, 1) <= 1
	_sorbo("mate_vacio" if ultimo else "mate_sorbo%d" % _sorbo_n, ultimo, _tragar)


## Lo que pasa al tocar los labios: baja un sorbo y, en el último, el mate queda vacío. Devuelve
## lo que dice Nico al bajarlo.
func _tragar() -> String:
	if not cebado:
		return ""
	# En la boca, el agua baja mientras se sostiene; sin la mano baja de una.
	_tragando = o.sorbiendo()
	sorbos = maxi(sorbos, 1) - 1
	if sorbos > 0:
		_sorbo_n = (_sorbo_n + 1) % 4
		return ""
	cebado = false
	var frase := ""
	if quemado:
		frase = Copy.t("mate.sorbo.yerba_quemada")
	elif cebado_temp < 55.0:
		frase = Copy.t("mate.sorbo.tibio")
	elif cebadas == 1:
		frase = Copy.t("mate.sorbo.primero_amargo")
	elif cebadas >= LAVADO:
		frase = Copy.t("mate.sorbo.lavado")
	elif cebadas == LAVADO - 2:
		frase = Copy.t("mate.sorbo.perdiendo_sabor")
	elif cebadas % 3 == 0:
		frase = RICO[_rico % RICO.size()]
		_rico += 1
	return frase


## Con el mate en la mano sube a la boca: al tocar los labios se toma y suena, se sostiene lo que
## dura el sonido y Nico habla al bajarlo. Cortado antes de llegar, no se tomó ni se dice nada.
## Sin la mano (panel, pruebas), todo en el momento.
func _sorbo(id: String, ultimo: bool, tragar: Callable):
	var frase := [""]
	var tocar := func():
		frase[0] = tragar.call()
		j.sonido.play_fx(id, mate.global_position)
	var avisar := func():
		if frase[0] != "":
			j.hud.aviso(frase[0])
	var clip: AudioStream = j.sonido._clip(id)
	var largo := clip.get_length() if clip else .7
	if o.tomar_sorbo(mate, largo - .2, ultimo, tocar, avisar):
		_vapor_mate.restart()
		_vapor_mate.emitting = cebado_temp >= 60.0
	else:
		tocar.call()
		avisar.call()


func _vaciar(salida: Vector3):
	cargado = false
	montana = false
	cebado = false
	tapada = false
	quemado = false
	sucio = true
	cebadas = 0
	sorbos = 0
	seco = false
	_tragando = false
	if puesta:
		puesta = false
		if salida == Vector3.INF:
			_bombilla_pendiente = true
		else:
			_soltar_bombilla(salida)


func _prestar():
	prestado = true
	o.soltar(false)
	mate.hide()
	mate.freeze = true
	mate.collision_layer = 0
	j.hud.aviso(Copy.t("mate.convidar.hombre"), 3.0)
	await j.temporizador(7.0)
	if not prestado:
		return
	prestado = false
	var cam: Camera3D = j.nico.cam
	mate.collision_layer = o.CAPA
	mate.collision_mask = 1 | o.CAPA
	mate.freeze = false
	mate.show()
	puesta = false
	_bombilla_pendiente = false
	_soltar_bombilla(LAVABO)
	_mostrar()
	# Me lo pone en la mano. Si la tengo ocupada, lo deja derecho en el mostrador.
	if o.mano == null:
		mate.global_transform = Transform3D(
			Basis.IDENTITY, cam.global_position - cam.global_basis.z * .6 + Vector3.DOWN * .15
		)
		o.agarrar(mate)
	else:
		o.reponer(mate)
	j.sonido.play_fx("soltar", mate.global_position)
	j.hud.aviso(Copy.t("mate.convidar.devuelto"), 5.5)


func _correr_agua(segundos: float):
	_canilla_t = segundos
	_chorro.show()
	if not _canilla.playing:
		_canilla.play()


## Llamado por los objetos cuando el mate se mueve en la mano o choca.
func al_rotar(delta: Vector2):
	if not puesta or not cargado:
		return
	movido += delta.length() * .0085
	if movido > 4.0 and not tapada:
		tapada = true
		j.hud.aviso(Copy.t("mate.bombilla.movida"))


func al_golpear(fuerza: float):
	if fuerza > 2.5 and cargado:
		_vaciar(Vector3.INF)
		j.hud.aviso(Copy.t("mate.derrame.yerba"))
		_mostrar()


# Un mate acostado no puede seguir lleno: se vuelca la yerba.
func _volcado():
	# La bombilla que se cayó con el mate aparece al lado cuando se queda quieto, o enseguida si lo
	# agarré en el aire: si no, el mate se rearmaba sin bombilla a la vista en ningún lado.
	if _bombilla_pendiente and mate.visible and (mate == o.mano or mate.linear_velocity.length() <= .25):
		_bombilla_pendiente = false
		_soltar_bombilla(mate.global_position + Vector3.UP * .04)
	if mate == o.mano or mate.freeze or not mate.visible or mate.linear_velocity.length() > .25:
		return
	if cargado and mate.global_basis.y.y < .34:
		_vaciar(Vector3.INF)
		j.hud.aviso(Copy.t("mate.derrame.mate"))
		_mostrar()


## Lo que se pierde (bajo el piso, metido en un mueble o arriba del techo) vuelve a su lugar.
func _rescatar(paso: float):
	var cosas: Array[RigidBody3D] = [mate, termo, yerba, pava]
	if not puesta:
		cosas.append(bombilla)
	for b in cosas:
		if b == o.mano or b.freeze or not b.visible:
			continue
		var y := b.global_position.y
		# El campo del oeste se camina (el lomo llega a seis metros y la vega queda a ochenta): no es perderse.
		var campo: bool = b.global_position.x < o.OESTE_PLAYON
		var lejos: bool = not campo and Vector2(b.global_position.x, b.global_position.z).length() > 60.0
		if y < -.3 or (y > 3.3 and not campo) or lejos or _dentro(b) or _bajo_mueble(b):
			b.set_meta("perdido", float(b.get_meta("perdido", 0.0)) + paso)
		else:
			b.set_meta("perdido", 0.0)
			continue
		if y < -.3 or lejos or float(b.get_meta("perdido")) >= 1.5:
			volver(b)
	_cuidar_bombilla()


## Una pieza quieta bajo la silla está apoyada, pero la mira siempre toma el
## asiento. Comprobar desde abajo conserva los objetos que quedaron arriba.
func _bajo_mueble(b: RigidBody3D) -> bool:
	if b.global_position.y > .2 or b.linear_velocity.length_squared() > .01:
		return false
	var desde := b.global_position
	var rayo := PhysicsRayQueryParameters3D.create(desde, desde + Vector3.UP * .65, 1, [j.nico.get_rid()])
	return not get_world_3d().direct_space_state.intersect_ray(rayo).is_empty()


## Metido en un mueble, o adentro de otro objeto (la bombilla que quedó dentro del paquete de yerba).
func _dentro(b: RigidBody3D) -> bool:
	var consulta := PhysicsPointQueryParameters3D.new()
	consulta.position = b.global_position
	consulta.collision_mask = 1 | o.CAPA
	consulta.exclude = [b.get_rid()]
	return not get_world_3d().direct_space_state.intersect_point(consulta, 1).is_empty()


func volver(b: RigidBody3D):
	b.set_meta("perdido", 0.0)
	if b == pava:
		_apoyar_pava()
	elif b == bombilla and not puesta:
		_soltar_bombilla(BOMBILLA_MESADA)
	else:
		o.reponer(b)
	if j.dev:
		j.dev.anotar("Mate  /  vuelve " + o.nombre(b))


func _physics_process(dt: float):
	if en_anafe and not pava.freeze:
		en_anafe = false
	if not en_anafe and pava != o.mano:
		_pava_sobre_anafe()
	var hirviendo := en_anafe and anafe
	if hirviendo and pava_agua > 0.0:
		pava_temp = minf(100.0, pava_temp + dt * 2.4)
	else:
		pava_temp = move_toward(pava_temp, 18.0, dt * .12)
	var rebalsa := hirviendo and pava_temp >= 99.0 and pava_agua > 0.0
	if rebalsa:
		_rebalsar(dt)
	if hirviendo and pava_agua <= 0.0 and not _vacia_avisada:
		_vacia_avisada = true
		if secada:
			j.sonido.play_fx("pava_chirrido", ANAFE + Vector3.UP * .05)
			j.hud.aviso(Copy.t("mate.pava.seco_al_fuego"), 4.5)
		else:
			j.hud.aviso(Copy.t("mate.pava.vacia_al_fuego"))
	termo_temp = move_toward(termo_temp, 18.0, dt * .012)
	# El burbujeo depende del fuego: sacada del anafe, la pava se calma en unos segundos.
	var meta := clampf((pava_temp - 55.0) / 40.0, 0.0, 1.0) if hirviendo and pava_agua > 0.0 else 0.0
	_burbujeo = move_toward(_burbujeo, meta, dt * (.5 if meta > _burbujeo else .3))
	_bucle(_hervor, _burbujeo > .01, lerpf(-34.0, -9.0, _burbujeo))
	_bucle(_borbotones, rebalsa, j.sonido.GAIN.pava_borbotones)
	_bucle(_silbido, hirviendo and pava_temp >= 96.0 and pava_agua > 0.0, -14.0)
	_bucle(_seca, hirviendo and pava_agua <= 0.0, j.sonido.GAIN.pava_seca)
	_vapor.emitting = pava_temp > 70.0 and pava_agua > 0.0
	_vapor_fuerte.emitting = hirviendo and pava_temp >= 96.0 and pava_agua > 0.0
	_gotas.emitting = rebalsa
	_gotas_tapa.emitting = rebalsa
	if _canilla_t > 0.0:
		_canilla_t -= dt
		if _canilla_t <= 0.0:
			_canilla.stop()
			_chorro.hide()
	# El vapor sale mientras sube a la boca; con la bombilla en los labios ya no.
	if _vapor_mate.emitting and o.fase != "subir":
		_vapor_mate.emitting = false
	if cebado or _tragando:
		# Cada sorbo baja el agua mientras se sostiene en la boca; recién cebado, la yerba la chupa en un momento.
		var pendiente: float = 1.0 - o.trago() if _tragando else 0.0
		var nivel := lerpf(.017, .026, (float(sorbos) + pendiente) / maxf(sorbos_cebada, 1.0))
		# El último se va hasta el fondo de la yerba.
		if not cebado:
			nivel = lerpf(.012, .017 + .009 / maxf(sorbos_cebada, 1.0), pendiente)
		_agua_y = move_toward(_agua_y, nivel, dt * .012)
		_agua_vis.position.y = _agua_y
		if _tragando and o.trago() >= 1.0:
			_tragando = false
			if not cebado:
				_mostrar()
	_volcado()
	_revisar -= dt
	if _revisar <= 0.0:
		_revisar = .5
		_rescatar(.5)


func _bucle(sonido: AudioStreamPlayer3D, suena: bool, db: float):
	if suena:
		if not sonido.playing:
			sonido.play()
		sonido.volume_db = db
	elif sonido.playing:
		sonido.stop()


# Hierve a borbotones: escupe agua por el pico y la tapa, chirría en el anafe y deja un charco.
func _rebalsar(dt: float):
	var antes := pava_agua
	pava_agua = maxf(0.0, pava_agua - dt * GASTO_HERVOR)
	derramado += antes - pava_agua
	if pava_agua <= 0.0:
		secada = true
	if not _charco:
		var pico := pava.global_position + pava.global_basis.x * .17
		var lugar := Vector3(clampf(pico.x, .62, 2.28), MESADA_Y, clampf(pico.z, 4.48, 4.88))
		_charco = g.mancha(self, lugar, Vector2.ONE, "#4f6670", "barro", 3, randf() * TAU)
	var r := minf(.36, .07 + derramado * 1.1)
	_charco.scale = Vector3(r, 1.0, r)
	_chirrido_t -= dt
	if _chirrido_t <= 0.0:
		_chirrido_t = randf_range(1.1, 2.8)
		j.sonido.play_fx("pava_chirrido", ANAFE + Vector3.UP * .03)


# La pava dejada con Q sobre el anafe queda puesta, igual que con E.
func _pava_sobre_anafe():
	if pava.freeze or not pava.visible:
		return
	var p := pava.global_position
	if Vector2(p.x - ANAFE.x, p.z - ANAFE.z).length() > .17 or p.y < ANAFE.y or p.y > ANAFE.y + .22:
		return
	if pava.linear_velocity.length() > .4 or pava.global_basis.y.y < .9:
		return
	_apoyar_pava(o._yaw(pava.global_basis))


func resumen() -> String:
	var estado := "vacío"
	if cargado:
		estado = "con yerba" + (", montañita" if montana else "") + (", bombilla" if puesta else "")
	if sucio:
		estado = "sucio"
	if cebado:
		estado += ", cebado (%d sorbos)" % sorbos
	if lavado():
		estado += ", LAVADO"
	elif seco:
		estado += ", seco"
	if tapada:
		estado += ", TAPADO"
	if quemado:
		estado += ", quemado"
	if not puesta and cargado:
		estado += ", sin bombilla"
	return (
		"Mate  %s  ·  cebadas %d\nPava  %d %%  %.0f °C%s%s  ·  Anafe %s\nTermo  %d %%  %.0f °C"
		% [
			estado,
			cebadas,
			roundi(pava_agua * 100),
			pava_temp,
			" en el anafe" if en_anafe else "",
			", seca" if secada and pava_agua <= 0.0 else "",
			"prendido" if anafe else "apagado",
			roundi(termo_agua * 100),
			termo_temp
		]
	)


func calentar():
	pava_agua = maxf(pava_agua, 1.0)
	secada = false
	_vacia_avisada = false
	pava_temp = 82.0
	termo_agua = 1.0
	termo_temp = 82.0


## Pasó una hora con Nico tomando café atrás del mostrador. El anafe se apagó (lo apagó él,
## medio dormido), la pava quedó tibia y por la mitad, el termo se enfrió y el mate se secó.
## Devuelve true si el anafe estaba prendido, para que Nico lo recuerde.
func envejecer() -> bool:
	var prendido := anafe
	anafe = false
	if prendido and en_anafe and not _pava_afuera:
		pava_agua = minf(pava_agua, .5)
		pava_temp = 41.0
	else:
		pava_temp = 18.0
	_pava_afuera = false
	_vacia_avisada = false
	secada = secada and pava_agua <= 0.0
	_burbujeo = 0.0
	termo_temp = maxf(18.0, termo_temp - 30.0)
	# El mate cebado se secó: no quedan sorbos y la yerba pierde el brillo, igual de lavada.
	if cebado:
		cebado = false
		cebado_temp = 0.0
	sorbos = 0
	if cargado and cebadas > 0:
		seco = true
	_mostrar()
	return prendido


## Lo que se guarda para retomar a las 03:12.
func estado() -> Dictionary:
	return {
		"cargado": cargado,
		"montana": montana,
		"puesta": puesta,
		"cebado": cebado,
		"sorbos": sorbos,
		"sorbos_cebada": sorbos_cebada,
		"cebadas": cebadas,
		"sucio": sucio,
		"quemado": quemado,
		"seco": seco,
		"cebado_temp": cebado_temp,
		"pava_agua": pava_agua,
		"pava_temp": pava_temp,
		"anafe": anafe,
		"en_anafe": en_anafe,
		"termo_agua": termo_agua,
		"termo_temp": termo_temp
	}


func restaurar(d: Dictionary):
	if d.is_empty():
		return
	cargado = bool(d.get("cargado", cargado))
	montana = bool(d.get("montana", montana))
	puesta = bool(d.get("puesta", puesta))
	cebado = bool(d.get("cebado", false))
	sorbos = int(d.get("sorbos", 0))
	sorbos_cebada = int(d.get("sorbos_cebada", sorbos))
	cebadas = int(d.get("cebadas", cebadas))
	sucio = bool(d.get("sucio", false))
	quemado = bool(d.get("quemado", false))
	seco = bool(d.get("seco", false))
	cebado_temp = float(d.get("cebado_temp", 0.0))
	pava_agua = float(d.get("pava_agua", pava_agua))
	pava_temp = float(d.get("pava_temp", pava_temp))
	# Los guardados de antes de la 0.8.4 no tienen el anafe: queda apagado.
	anafe = bool(d.get("anafe", false))
	_pava_afuera = not bool(d.get("en_anafe", true))
	termo_agua = float(d.get("termo_agua", termo_agua))
	termo_temp = float(d.get("termo_temp", termo_temp))
	tapada = false
	_tragando = false
	_agua_y = .026 if cebado else 0.0
	_bombilla_pendiente = false
	# Retomando de cero, la bombilla está guardada en el mate: si no estaba puesta, queda en la mesada.
	# Con la bombilla en la mano y guardada como puesta, se suelta para que no haya dos.
	if puesta and bombilla == o.mano:
		o.soltar(false)
	if puesta:
		_guardar_bombilla()
	elif not puesta and not bombilla.visible:
		_soltar_bombilla(BOMBILLA_MESADA)
	_mostrar()
