extends Node3D
## Casa baja de chapa frente a la plaza. El frente (+Z local) mira al este.
const Copy = preload("res://copy.gd")
## La planta de la casa en el mundo: lo que queda adentro cuenta como interior (turno, afueras y audio).
const PLANTA := Rect2(37., 71.5, 8., 7.)
const AZUL := "#416964"
const CREMA := "#dfce9d"
const MADERA := "#68422f"
const OCRE := "#b58453"
const NEGRO := "#282329"
var g
var j
var gira := false
var aspas := Node3D.new()
var fideos := Node3D.new()
var puerta := Node3D.new()
var tope := StaticBody3D.new()
var entrar: Area3D
var tv := Node3D.new()
var adentro := Node3D.new()
var notas := {}


func montar(af):
	g = af.g
	j = af.j
	af.add_child(self)
	position = Vector3(41, 0, 75)
	rotation.y = PI / 2
	add_child(adentro)
	_fachada()
	_comedor()
	_mesa()
	_cuarto()
	g.fundir(self, [], 16.)
	g.fundir(adentro, [], 16.)
	for pieza in find_children("*", "GeometryInstance3D", true, false):
		pieza.visibility_range_end = 23. if pieza is Label3D else (38. if adentro.is_ancestor_of(pieza) else 81.)
	abrir(false, false)
	set_process(false)


func _c(x, y, z, a, h, f, color, solido := false, raiz: Node3D = null):
	return g.box(raiz if raiz else adentro, Vector3(x, y, z), Vector3(a, h, f), color, solido)


func _nota(id: String, p: Vector3, tam: Vector3, titulo: String, texto: String):
	notas[id] = [titulo, texto]
	g.action(adentro, p, tam, id, titulo)


func _fachada():
	# El vano y los dos ventanales son huecos reales. El umbral queda al ras.
	for lado in [-1, 1]:
		_c(3.41 * lado, 1.31, 0, .18, 2.82, 7.64, "#d1bd92", true, self)
		_c(1.94 * lado, .4, 3.91, 2.78, 1., .18, "#b69b76", true, self)
		_c(1.94 * lado, 1.5, 3.91, 2.78, 1.2, .06, "#77695c", true, self)
		_c(1.94 * lado, 1.5, 3.98, 1.92, 1.3, .08, AZUL, false, self)
		for a in [-1, 1]:
			_c(1.94 * lado + .45 * a, 1.5, 4.025, .84, 1.17, .022, "#344143", false, self)
			_c(1.94 * lado + .45 * a, 1.5, 3.837, .86, 1.15, .025, "#d9c18b")
		for i in 7:
			_c(1.94 * lado + (i - 3) * .28, 1.5, 4.08, .023, 1.26, .038, NEGRO, false, self)
		for y in [1.06, 1.96]:
			_c(1.94 * lado, y, 4.08, 1.86, .025, .024, NEGRO, false, self)
		_c(1.94 * lado, .855, 4.04, 2.14, .085, .24, "#efe2bd", false, self)
		_c(1.94 * lado, .17, 4., 2.766, .53, .025, AZUL, false, self)
		_c(1.94 * lado, 2.23, 3.76, 2.16, .04, .04, MADERA)
		for a in [-1, 1]:
			for i in 5:
				_c(
					1.94 * lado + (.61 + i * .092) * a,
					1.48,
					3.736 + (i % 2) * .04,
					.091,
					1.47,
					.052,
					"#b78a5e" if i % 2 else "#d7b57e"
				)
		_c(.56 * lado, 1.04, 3.9, .07, 2.27, .24, AZUL, false, self)
	_c(0, 2.42, 3.91, 6.65, .63, .18, "#b69b76", true, self)
	_c(0, 1.31, -3.91, 6.65, 2.82, .18, "#c3ae8a", true, self)
	_c(0, 2.71, 0, 7.38, .13, 8.55, "#625e59", true, self)
	for i in 33:
		_c((i - 16) * .22, 2.79, 0, .046, .046, 8.524, "#857d71", false, self)
	_c(0, 2.7, 4.26, 7.45, .19, .09, AZUL, false, self)
	_c(0, 2.11, 3.9, 1.1, .09, .26, AZUL, false, self)
	_c(0, 2.32, 4.21, 2.25, .095, .75, "#5f7669", false, self).rotation.x = .13
	for i in 10:
		_c((i - 4.5) * .216, 2.22, 4.59, .21, .12, .037, CREMA if i % 2 else AZUL, false, self)
	_c(-.93, 1.54, 4.06, .39, .19, .05, "#23485a", false, self)
	g.label(self, Copy.t("casa.numero"), Vector3(-.93, 1.54, 4.09), .31)
	add_child(puerta)
	puerta.position = Vector3(-.52, 0, 3.88)
	_c(.52, 1., 0, 1.04, 2.16, .07, AZUL, false, puerta)
	for i in 4:
		_c(.52, .25 + .50 * i, .04, .84, .4, .03, "#55796c", false, puerta)
	_c(.88, .97, .092, .15, .049, .08, "#d6b36b", false, puerta)
	add_child(tope)
	tope.position = Vector3(0, 1., 3.88)
	g.shape(tope, Vector3(1.1, 2.2, .073))
	entrar = g.action(self, Vector3(0, 1., 3.99), Vector3(1.04, 2.05, .14), "casa_puerta", Copy.t("casa.accion_puerta"))
	_c(0, -.052, 3.46, 1.04, .018, .54, "#845737")
	# Baldosas calcáreas y dormitorio de piso de pino al fondo.
	for z in 8:
		for x in 14:
			_c((x - 6.5) * .475, -.085, .24 + z * .475, .474, .028, .474, "#9e896f" if (x + z) % 2 else "#c4b393")
	for i in 22:
		_c((i - 10.5) * .302, -.085, -1.91, .301, .028, 3.82, "#966947" if i % 3 else "#825837")
	_c(-1.18, 1.28, 0, 4.3, 2.76, .14, "#a4aa8a", true)
	_c(2.82, 1.28, 0, 1.02, 2.76, .14, "#a4aa8a", true)
	_c(1.64, 2.4, 0, 1.34, .56, .14, "#a4aa8a", true)
	for x in [1., 2.29]:
		_c(x, 1.03, 0, .072, 2.24, .2, MADERA)
	_c(1.64, 2.11, 0, 1.33, .075, .2, MADERA)
	for z in [-1.65, 2.]:
		var foco = g.light(adentro, Vector3(-.18, 2., z), "#ffdfac" if z > 0 else "#ffe4c7", 1.24 if z > 0 else .81, 4.)
		foco.distance_fade_enabled = true
		foco.distance_fade_begin = 11.
		foco.distance_fade_length = 5.
		_c(-.18, 2.46, z, .015, .45, .016, NEGRO)
		g.cyl(adentro, Vector3(-.18, 2.2, z), .225, .12, AZUL, 12)
		g.cyl(adentro, Vector3(-.18, 2.135, z), .201, .017, CREMA, 12)


func _comedor():
	# Bajo mesada, azulejos, cocina a gas y olla enlozada.
	_c(-1.2, .35, .416, 3.94, .86, .67, MADERA, true)
	_c(-1.2, .802, .416, 4., .07, .73, "#938c7d")
	for i in 7:
		var x := -2.88 + i * .56
		_c(x, .365, .76, .538, .737, .032, AZUL)
		_c(x, .646, .79, .184, .027, .039, CREMA)
	for x in 14:
		for y in 3:
			_c(-3.16 + x * .286, .974 + y * .286, .093, .28, .28, .027, "#c5c9a7" if y != 1 else "#738b74")
	for x in [-2.75, -2.36]:
		for z in [.27, .58]:
			g.cyl(adentro, Vector3(x, .85, z), .146, .024, NEGRO, 9)
	g.cyl(adentro, Vector3(-2.75, .997, .58), .175, .259, "#9a3d32", 11)
	g.cyl(adentro, Vector3(-2.75, 1.13, .58), .186, .026, "#cac0aa", 11)
	_c(-2.75, 1.16, .58, .083, .053, .073, NEGRO)
	_c(-2.75, 1.042, .58, .478, .032, .056, NEGRO)
	for i in 3:
		_c(.02 + i * .225, .966, .23, .19, .25, .18, CREMA)
		_c(.02 + i * .225, 1.106, .23, .195, .034, .186, AZUL)
	_c(-.52, .84, .43, .77, .02, .47, "#c3bba3")
	_c(-.52, .854, .43, .715, .018, .42, "#545754")
	_c(-.52, 1.01, .17, .036, .35, .038, "#aeb4ae")
	_c(-.52, 1.176, .275, .036, .033, .246, "#aeb4ae")
	# Heladera con imanes del delivery y foto de las vacaciones.
	_c(-2.89, .816, 2.22, .79, 1.76, .85, "#cabf9e", true)
	g.cyl(adentro, Vector3(-2.69, 1.816, 2.04), .102, .24, "#aa7141", 10)
	g.cyl(adentro, Vector3(-2.69, 1.951, 2.04), .106, .03, "#c89a41", 10)
	_c(-2.588, 1.82, 2.04, .006, .08, .123, CREMA)
	_c(-2.47, 1.23, 2.22, .05, .03, .85, NEGRO)
	_c(-2.42, 1., 2.54, .077, .288, .041, MADERA)
	_c(-2.474, 1.425, 2.31, .065, .26, .315, "#e9d8bc")
	_c(-2.436, 1.446, 2.31, .017, .17, .266, "#6f9fa5")
	for i in 3:
		_c(-2.421, 1.417, 2.23 + i * .079, .021, .101, .062, ["#b35040", "#443935", "#f4df9e"][i])
		_c(-2.415, 1.488, 2.23 + i * .079, .02, .049, .044, "#c28c67")
	_c(-2.424, 1.56, 2.25, .026, .056, .119, "#c2462b")
	_nota(
		"casa_foto", Vector3(-2.395, 1.43, 2.3), Vector3(.11, .35, .46), Copy.t("casa.foto"), Copy.t("casa.foto_nota")
	)
	# TV de tubo sobre carrito. La cancha y el tanteador son de tamaño de píxel.
	_c(2.86, .28, 2.26, .71, .706, 1.48, MADERA, true)
	_c(2.79, .975, 2.24, .63, .678, .962, NEGRO)
	_c(2.46, 1., 2.31, .044, .519, .706, "#475747")
	adentro.add_child(tv)
	for i in 7:
		_c(2.429, 1., 2.016 + i * .096, .03, .46, .0958, "#62814c" if i % 2 else "#547442", false, tv)
	for z in [2.029, 2.311, 2.595]:
		_c(2.411, 1., z, .014, .465, .012, CREMA, false, tv)
	for i in 12:
		_c(
			2.404,
			.87 + sin(i * 1.43) * .1 + .12 * (i % 2),
			2.033 + i * .05,
			.017,
			.042,
			.016,
			CREMA if i % 2 else "#3661a0",
			false,
			tv
		)
	_c(2.401, 1.18, 2.531, .019, .041, .156, "#213353", false, tv)
	_c(2.46, .82, 1.861, .059, .05, .058, "#74372c")
	_nota("casa_tele", Vector3(2.42, 1., 2.23), Vector3(.235, .66, 1.), Copy.t("casa.tele"), Copy.t("casa.tele_nota"))
	# Ventilador sin tapa trasera.
	_c(2.81, .035, .74, .61, .19, .56, "#527378", true)
	_c(2.81, .69, .74, .068, 1.23, .071, "#bbc3ae")
	_c(2.81, 1.32, .74, .27, .194, .217, "#527378")
	adentro.add_child(aspas)
	aspas.position = Vector3(2.657, 1.32, .74)
	for i in 3:
		var a = i * TAU / 3.
		_c(0, .146 * cos(a), .146 * sin(a), .045, .28, .13, "#bd9056", false, aspas).rotation.x = a
	for i in 8:
		var a = i * PI / 8.
		_c(2.606, 1.32, .74, .018, .67, .011, "#a9aba0").rotation.x = a
	_c(2.58, 1.32, .74, .082, .103, .105, AZUL)
	_nota(
		"casa_ventilador",
		Vector3(2.67, 1.26, .74),
		Vector3(.36, .7, .67),
		Copy.t("casa.ventilador"),
		Copy.t("casa.ventilador_nota")
	)


func _mesa():
	_c(-1.31, .727, 2.36, 1.77, .077, 1.02, MADERA)
	var base = StaticBody3D.new()
	adentro.add_child(base)
	base.position = Vector3(-1.31, .32, 2.36)
	g.shape(base, Vector3(1.77, .881, 1.02))
	for x in [-2.09, -.53]:
		for z in [1.96, 2.76]:
			_c(x, .296, z, .062, .79, .062, MADERA)
	# Mantel a cuadros, cenefa y caída corta.
	for x in 14:
		for z in 8:
			var tinte = ["#ddc7a3", "#b67764", "#a34035"][(x % 2) + (z % 2)]
			_c(-2.155 + x * .13, .773, 1.905 + z * .13, .1295, .014, .1295, tinte)
			if z == 7 or z == 0:
				_c(-2.155 + x * .13, .673, 1.837 if not z else 2.886, .1295, .205, .018, tinte)
	for x in [-1.74, -.91]:
		g.cyl(adentro, Vector3(x, .79, 2.37), .173, .018, "#eee2c8", 16)
		g.cyl(adentro, Vector3(x, .804, 2.37), .153, .012, "#70918f", 16)
		g.cyl(adentro, Vector3(x, .813, 2.37), .146, .009, CREMA, 16)
		_c(x + .207, .794, 2.37, .019, .022, .234, "#b4ac8a")
		g.cyl(adentro, Vector3(x - .22, .86, 2.1), .049, .16, "#668878", 9)
	adentro.add_child(fideos)
	g.cyl(fideos, Vector3(-.91, .824, 2.37), .136, .012, "#a84930", 13)
	for i in 9:
		_c(-.91 + .058 * cos(i), .845 + .002 * i, 2.37 + .067 * sin(i), .113, .017, .036, "#e2b980", false, fideos).rotation.y = (
			i * 1.96
		)
	g.action(adentro, Vector3(-.91, .893, 2.37), Vector3(.63, .184, .62), "casa_plato", Copy.t("casa.plato"))
	g.cyl(adentro, Vector3(-1.36, .947, 2.), .066, .33, "#357155", 10)
	g.cyl(adentro, Vector3(-1.36, 1.15, 2.), .029, .124, "#357155", 9)
	_c(-1.36, .952, 2., .13, .108, .128, CREMA)
	_c(-1.78, .39, 3.36, .443, .084, .435, MADERA, true)
	for x in [-1.955, -1.605]:
		for z in [3.18, 3.54]:
			_c(x, .135, z, .041, .49, .043, MADERA)
		_c(x, .67, 3.54, .044, .519, .052, MADERA)
	_c(-1.78, .85, 3.54, .425, .16, .046, MADERA)


func _cuarto():
	# Una cama desarmable con frazada a rayas y el bolso abierto a los pies.
	_c(-2.35, .113, -2.46, 1.31, .351, 2.22, MADERA, true)
	_c(-2.35, .49, -3.577, 1.36, 1.09, .092, MADERA)
	_c(-2.35, .389, -2.46, 1.28, .246, 2.16, "#d7ceb4")
	_c(-2.35, .55, -3.212, 1.03, .155, .486, "#efe0cb").rotation.y = -.063
	_c(-2.35, .521, -2.07, 1.305, .055, 1.47, "#335068")
	for a in [-1, 1]:
		_c(-2.35 + a * .655, .415, -2.07, .022, .269, 1.47, "#335068")
	for i in 4:
		_c(-2.35, .555, -2.44 + i * .081, 1.31, .018, .042, "#8babad" if i % 2 else CREMA)
	_c(-2.3, .67, -1.785, .846, .24, .495, "#1b2f3f")
	_c(-2.3, .8, -1.785, .808, .043, .457, "#13151c")
	_c(-2.39, .839, -1.72, .484, .082, .335, "#355498")
	_c(-2.39, .883, -1.72, .072, .015, .324, "#d39346")
	_c(-2.13, .867, -1.9, .17, .043, .104, CREMA).rotation.y = .4
	for x in [-2.54, -2.03]:
		_c(x, .689, -1.529, .05, .249, .024, "#a57c59")
	_nota(
		"casa_bolso",
		Vector3(-2.3, .759, -1.785),
		Vector3(.91, .346, .55),
		Copy.t("casa.bolso"),
		Copy.t("casa.bolso_nota")
	)
	# La carta documento del Ruso, doblada en cuatro, se salió del bolsillo del costado.
	_c(-2.62, .553, -2.11, .2, .006, .13, "#ece3cc").rotation.y = .3
	_c(-2.62, .557, -2.11, .19, .002, .006, "#b9ae95").rotation.y = .3
	_nota(
		"casa_intimacion",
		Vector3(-2.62, .6, -2.11),
		Vector3(.3, .12, .2),
		Copy.t("casa.intimacion"),
		Copy.t("casa.intimacion_nota")
	)
	# Ventana del patio. Persianas de madera y escudo albiceleste despegándose.
	_c(-1.39, 1.661, -3.776, 1.73, 1.39, .07, MADERA)
	_c(-1.39, 1.685, -3.715, 1.58, 1.19, .06, "#546569")
	for i in 6:
		_c(-1.39, 2.231 - i * .084, -3.665, 1.59, .072, .051, "#967151")
	_c(-1.39, 1.659, -3.617, .07, 1.25, .057, MADERA)
	_c(-1.39, 1.044, -3.654, 1.85, .087, .204, MADERA)
	for i in 7:
		var parte := .13 - absf(i - 3) * .013
		_c(-1.062 + i * .03, 1.458 - parte * .5, -3.668, .03, parte, .012, "#60b4cd" if i % 2 else "#e3dec8")
	_c(-.972, 1.481, -3.668, .21, .045, .014, "#e6e9ce")
	for i in 6:
		_c(-1.048 + i * .031, 1.481, -3.656, .018, .021, .006, "#379ac4")
	_nota(
		"casa_racing",
		Vector3(-.966, 1.39, -3.627),
		Vector3(.52, .47, .139),
		Copy.t("casa.racing"),
		Copy.t("casa.racing_nota")
	)
	# Escritorio contra la ventana. Las cuentas a mano, dos talonarios, un mate de lata.
	_c(.382, .331, -3.369, 1.985, .817, .719, MADERA, true)
	_c(.382, .746, -3.369, 2.04, .06, .778, OCRE)
	_c(.204, .786, -3.3, .334, .018, .397, "#efe2b8")
	for i in 5:
		_c(.169, .797, -3.421 + i * .045, .192 - i * .012, .003, .008, "#35508c")
		_c(.317, .797, -3.421 + i * .045, .047, .003, .008, "#35508c")
	_c(.448, .793, -3.305, .026, .027, .196, "#153466").rotation.y = -.21
	_nota(
		"casa_carta",
		Vector3(.205, .82, -3.289),
		Vector3(.527, .109, .444),
		Copy.t("casa.carta"),
		Copy.t("casa.carta_nota")
	)
	for i in 4:
		_c(1., .806 + i * .067, -3.377, .373, .066, .491, "#754234" if i % 2 else "#3b6555").rotation.y = i * .048
		_c(1., .817 + i * .067, -3.369, .362, .036, .488, "#d4be93").rotation.y = i * .048
	_c(1., 1.043, -3.377, .21, .009, .086, CREMA)
	_nota(
		"casa_cuaderno",
		Vector3(1., .933, -3.367),
		Vector3(.48, .331, .567),
		Copy.t("casa.cuaderno"),
		Copy.t("casa.cuaderno_nota")
	)
	g.cyl(adentro, Vector3(-.349, .853, -3.337), .072, .154, "#496045", 10)
	g.cyl(adentro, Vector3(-.349, .934, -3.337), .067, .011, "#443b24", 10)
	_c(-.322, 1.015, -3.337, .016, .191, .016, "#afac9e").rotation.z = -.45
	# Placard y caja de tubos con el hueco del trece.
	_c(2.776, .992, -2.89, .922, 2.175, 1.701, MADERA, true)
	for z in [-3.291, -2.481]:
		_c(2.282, 1., z, .071, 2.066, .797, "#825434")
		_c(2.215, .982, -2.887 + .41 * signf(z + 2.89), .095, .157, .024, "#c39956")
	_c(2.858, .198, -1.119, .758, .57, 1.043, MADERA, true)
	_c(2.821, .53, -1.124, .489, .118, .802, "#94402e")
	_c(2.819, .595, -1.124, .452, .017, .772, "#292328")
	_c(3.091, .744, -1.124, .048, .436, .789, "#93462e").rotation.z = -.236
	for i in 8:
		if i == 4:
			continue
		g.cyl(adentro, Vector3(2.899, .643, -1.422 + i * .088), .03, .088, "#b3ada1", 8)
		g.cyl(adentro, Vector3(2.899, .69, -1.422 + i * .088), .018, .008, NEGRO, 6)
	_c(2.695, .636, -1.113, .061, .062, .614, "#a9a497")
	_c(2.695, .636, -.908, .078, .078, .24, "#492f2a")
	_nota(
		"casa_taller",
		Vector3(2.818, .643, -1.124),
		Vector3(.562, .265, .816),
		Copy.t("casa.herramientas"),
		Copy.t("casa.taller_nota")
	)


func abrir(si: bool, almuerzo: bool):
	puerta.rotation.y = 1.57 if si else 0.
	tope.collision_layer = 0 if si else 1
	entrar.collision_layer = 0 if si else 2
	# Con la puerta cerrada no debe haber áreas seleccionables detrás del muro.
	for zona in adentro.find_children("*", "Area3D", true, false):
		zona.collision_layer = 2 if si else 0
	plato(almuerzo)


func plato(lleno: bool):
	fideos.visible = lleno


func examinar(id: String) -> bool:
	if not notas.has(id):
		return false
	if id == "casa_tele":
		tv.visible = not tv.visible
		j.sonido.play_fx("clic", to_global(Vector3(2.41, 1., 2.2)))
	if id == "casa_ventilador":
		gira = not gira
		set_process(gira)
		j.sonido.play_fx("clic", aspas.global_position)
		if not gira:
			return true
	if id in ["casa_foto", "casa_taller", "casa_carta", "casa_bolso", "casa_intimacion"]:
		j.sonido.play_fx("papel", j.nico.position + Vector3.UP)
	j.ver(id, notas[id][0], notas[id][1])
	return true


func _process(dt: float):
	if j.nico.position.distance_squared_to(global_position) < 144.:
		aspas.rotation.x += dt * 12.
