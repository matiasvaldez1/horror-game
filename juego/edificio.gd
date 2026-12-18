extends Node3D
const Copy = preload("res://copy.gd")

const MARCO = "#404943"
const AZUL = "#26515b"
const REVOQUE = "#b0a383"
const NARANJA = "#ba5229"
const HUESO = "#dad1b4"
# Colores de bandera YPN, los mismos de la marquesina del playón.
const AZUL_YPN = "#17377f"
const BLANCO_YPN = "#e3e6e3"
const AMARILLO_YPN = "#f0b21e"
## Temperaturas de luz (luces.gd, LINEA): el tubo que se ve y la luz que echa son del mismo color.
const TUBO = "#e0fff2"
const LUZ_TUBO = "#bde3e2"
const TUBO_VIEJO = "#eef6e2"
const LUZ_VIEJA = "#cfe0d4"
## Centro de la ventanilla de atención nocturna (bandeja en mostrador.gd, actores en desvio_actores.gd).
const VENTANILLA_X := 1.48
var g
var sin_luz := false
var tubos_shop: Array[Dictionary] = []
var luces_shop: Array[OmniLight3D] = []
## Tubos del baño y del depósito, que tienen su tecla (utileria.gd): {"foco", "tubos", "material"}. El
## baño lleva además el aplique de afuera, sobre la puerta, en la misma tecla: {"afuera": {"foco", "tubo"…}}.
var luces_cuarto := {}
## El hilo de agua del lavabo es un cilindro: la escala es el radio y el alto. Gotea o corre abierta.
const CHORRO_GOTA := Vector3(.009, .19, .009)
const CHORRO_ABIERTO := Vector3(.03, .19, .03)
var chorro: MeshInstance3D
var puertas := {}
var azar := RandomNumberGenerator.new()
var techo: StandardMaterial3D
var piso: StandardMaterial3D
var pared: StandardMaterial3D
var vidrio := StandardMaterial3D.new()
## La pintura de la chapa se pinta una sola vez por proceso: la imagen y el material los comparten todas
## las hojas de chapa y los turnos que se rearman (volver a la portada, la medición).
static var _pintura_chapa: StandardMaterial3D
static var _azulejo: StandardMaterial3D
static var _luna: StandardMaterial3D


func textura(tipo: int) -> StandardMaterial3D:
	var img := Image.create(96, 96, false, Image.FORMAT_RGB8)
	for y in 96:
		for x in 96:
			var col := Color("#ada07e")
			var grano := azar.randf_range(-.045, .045)
			if tipo == 0:
				col = Color("#93846e") if (x < 48) == (y < 48) else Color("#655e53")
				if x % 48 < 2 or y % 48 < 2:
					col = Color("#3d3935")
				elif x % 48 == 2 or y % 48 == 2:
					grano += 0.075
			elif tipo == 1:
				col = Color("#908774")
				if x < 2 or y < 2:
					col = Color("#504b41")
			else:
				grano -= .08 * pow(y / 96.0, 4)
			img.set_pixel(x, y, Color(col.r + grano, col.g + grano, col.b + grano))
	img.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.roughness = .94
	return m


func build(helper):
	g = helper
	azar.seed = 14112006
	piso = textura(0)
	techo = textura(1)
	pared = textura(2)
	vidrio.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vidrio.albedo_color = Color(0.23, 0.39, 0.41, .12)
	vidrio.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	# La envolvente se divide en el vano de cada puerta, las colisiones no cruzan los accesos.
	sala(Vector3(0, 0, .5), 10.12, 9.12)
	# El depósito va 2 mm arriba: su losa pisa 6 cm la del shop y en el vano las dos caras titilaban (abajo
	# quedaba a 1 mm del pavimento del playón, que corre debajo de todo).
	sala(Vector3(6.8, .002, 2.5), 3.6, 5.12)
	sala(Vector3(10.5, 0, -2.5), 3.14, 3.14)
	muro(0, 5, 10.1, false)
	muro(-5, .5, 9.12, true)
	muro(5, -1.1, 5.8, true)
	muro(5, 4.2, 1.6, true)
	muro(6.8, 0, 3.6, false)
	muro(6.8, 5, 3.6, false)
	muro(8.55, .65, 1.3, true)
	muro(8.55, 3.85, 2.3, true)
	muro(9, -2.5, 3, true)
	muro(12, -2.5, 3, true)
	muro(10.5, -4, 3.1, false)
	muro(9.8, -1, 1.66, false)
	muro(11.94, -1, .2, false)
	muro(-3.62, -4, 2.83, false)
	frente()
	# La hoja del frente corre hacia la izquierda: el paño de la derecha tiene la ventanilla y su bandeja.
	puerta("frente", Vector3(-.73, 0, -4), 1.46, 0, "vidrio", Copy.t("mundo.puerta.entrada"), -1)
	puerta("servicio", Vector3(8.55, 0, 2.7), 1.4, PI / 2, "chapa", Copy.t("mundo.puerta.servicio"))
	puerta("bano", Vector3(10.63, 0, -1), 1.2, 0, "madera", Copy.t("mundo.puerta.bano"), -1)
	g.box(self, Vector3(5, 2.84, 2.6), Vector3(.19, .94, 1.6), REVOQUE, true)
	# Placa de la red sobre la puerta del depósito, la caja de luz de los baños y el esténcil de la puerta
	# de chapa: herramientas/carteles.py.
	g.bastidor(self, Vector3(4.896, 2.58, 2.6), g.tam_cartel("deposito"), -PI / 2, "#c9ccc8", .012, .012, false)
	g.letrero(self, "deposito", Vector3(4.896, 2.58, 2.6), -PI / 2)
	g.box(self, Vector3(10.5, 2.82, -.84), Vector3(2.3, .52, .12), "#8d9295")
	g.letrero(self, "banos", Vector3(10.5, 2.82, -.778))
	marquesina_shop()
	g.letrero(self, "servicio", Vector3(8.629, 2.58, 2), PI / 2)
	for p in [Vector3(.0, 3.2, 2.1), Vector3(-2.65, 3.2, -1.15), Vector3(2.33, 3.2, -2.1)]:
		tubos_shop.append(fluorescente(p))
	luces_cuarto["deposito"] = fluorescente(Vector3(6.77, 3.2, 2.65))
	luces_cuarto["bano"] = fluorescente(Vector3(10.55, 3.2, -2.41))
	servicio()
	sanitario()
	# El aplique del baño es un tubo como los de adentro: el vidrio y la luz verdosa coinciden.
	var aplique: MeshInstance3D = g.box(self, Vector3(9.74, 2.52, -.81), Vector3(.5, .11, .19), "#e8fff4", false, 1.6)
	var luz_aplique: OmniLight3D = g.light(self, Vector3(9.74, 2.36, -.44), "#a9daca", 1.4, 4.4)
	luces_cuarto["bano"]["afuera"] = {
		"foco": luz_aplique, "tubo": aplique, "energia": luz_aplique.light_energy, "material": aplique.material_override
	}
	g.light(self, Vector3(8.9, 2.42, 2.1), "#ffaf60", 1.1, 3.9)
	# Aplique sobre la chapa: caja contra el dintel y visera sobre el vidrio ámbar.
	g.box(self, Vector3(8.663, 2.83, 2.1), Vector3(.084, .21, .29), "#454740")
	g.box(self, Vector3(8.762, 2.922, 2.1), Vector3(.24, .038, .32), "#384039")
	g.box(self, Vector3(8.76, 2.83, 2.1), Vector3(.18, .15, .23), "#ffd281", false, 1.6)
	_bano_gastado()
	_deposito_gastado()
	_vidriera_gastada()
	g.fundir(self)


func sala(pos: Vector3, ancho: float, fondo: float):
	var losa = g.box(self, pos + Vector3.DOWN * .065, Vector3(ancho, .13, fondo), HUESO, true)
	# Cada local tiene su propia máscara de suciedad sobre las mismas baldosas.
	g.piso(losa, piso, Rect2(pos.x - ancho * .5, pos.z - fondo * .5, ancho, fondo), pos.y)
	var cubierta = g.box(self, pos + Vector3.UP * 3.39, Vector3(ancho + .15, .18, fondo + .15), HUESO, true)
	cubierta.material_override = techo


func muro(x: float, z: float, largo: float, lateral: bool):
	var ang := PI / 2 if lateral else 0.0
	var base = g.box(self, Vector3(x, 1.65, z), Vector3(largo, 3.3, .14), REVOQUE, true, 0.0, ang)
	base.material_override = pared
	# Zócalo, filete y guardapolvo sobresalen de la pared también en las puntas: si terminaran en el
	# mismo plano que el revoque, el canto del vano titilaría entre los dos colores.
	g.box(self, Vector3(x, .46, z), Vector3(largo + .013, .92, .153), AZUL, false, 0.0, ang)
	g.box(self, Vector3(x, .994, z), Vector3(largo + .015, .055, .155), NARANJA, false, 0.0, ang)
	g.box(self, Vector3(x, .07, z), Vector3(largo + .029, .14, .169), MARCO, false, 0.0, ang)


## Frente de la tienda LLENO: cenefa blanca retroiluminada con filete amarillo y banda azul,
## el isologo YPN centrado sobre la entrada y el nombre de la tienda al costado. Mismo volumen que la cenefa vieja.
func marquesina_shop():
	g.box(self, Vector3(0, 3.42, -4.25), Vector3(10.38, .56, .74), BLANCO_YPN, false, .38)
	g.box(self, Vector3(0, 3.16, -4.25), Vector3(10.4, .05, .752), AMARILLO_YPN, false, .5)
	g.box(self, Vector3(0, 3.07, -4.25), Vector3(10.4, .13, .752), AZUL_YPN, false, .25)
	g.box(self, Vector3(0, 3.715, -4.25), Vector3(10.42, .04, .77), "#b9bdbb")
	var caja := Vector3(0, 3.46, -4.67)
	g.box(self, caja, Vector3(2.36, .79, .09), BLANCO_YPN, false, .6)
	g.box(self, caja + Vector3(0, 0, -.01), Vector3(2.28, .72, .09), AZUL_YPN, false, .45)
	g.box(self, caja + Vector3(0, -.3, -.024), Vector3(2.276, .046, .09), AMARILLO_YPN, false, .7)
	g.label(self, Copy.t("cartel.ypn"), caja + Vector3(0, .04, -.063), 1.43, "#ffffff", PI)
	g.label(self, Copy.t("cartel.lleno"), Vector3(-3.27, 3.45, -4.628), 1.46, AZUL_YPN, PI)
	g.label(self, Copy.t("cartel.tienda_cafe_24"), Vector3(3.55, 3.42, -4.628), 2.4, "#2a3f73", PI)
	# El tramo ciego del frente lleva el mismo zócalo azul que los paños vidriados.
	g.box(self, Vector3(-3.62, .59, -4.083), Vector3(2.83, .9, .02), AZUL_YPN)
	g.box(self, Vector3(-3.62, 1.07, -4.083), Vector3(2.83, .06, .022), AMARILLO_YPN)


func frente():
	var bordes := {}
	for tramo in [[-2.24, -.73], [.73, 2.94], [2.94, 5.06]]:
		var ancho: float = tramo[1] - tramo[0]
		var x: float = (tramo[0] + tramo[1]) * .5
		# Más gruesos que la pared de al lado, su zócalo y los travesaños: sin caras en el mismo plano.
		g.box(self, Vector3(x, .22, -4), Vector3(ancho, .44, .18), AZUL_YPN, true)
		g.box(self, Vector3(x, 2.88, -4), Vector3(ancho, .84, .18), BLANCO_YPN, true)
		var paño = g.box(self, Vector3(x, 1.44, -4), Vector3(ancho, 2.04, .035), AZUL, true)
		paño.material_override = vidrio
		paño.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.box(self, Vector3(x, 1.13, -4), Vector3(ancho, .066, .046), AMARILLO_YPN)
		# Los travesaños son sólidos: lo que se apoya en el marco no se mete en el aluminio.
		for y in [.44, 2.42]:
			g.box(self, Vector3(x, y, -4), Vector3(ancho - .01, .086, .162), MARCO, true)
		# Dos tramos comparten el parante del medio: va una sola vez.
		for borde in tramo:
			if bordes.has(borde):
				continue
			bordes[borde] = true
			g.box(self, Vector3(borde, 1.44, -4), Vector3(.065, 2.14, .13), MARCO)
	# La ventanilla de la noche va en el paño de la derecha de la puerta, del lado del freezer.
	g.label(self, Copy.t("cartel.ventanilla"), Vector3(VENTANILLA_X, 1.03, -3.945), .84, "#f2d4af")
	g.box(self, Vector3(VENTANILLA_X, .92, -4), Vector3(1.34, .06, .45), MARCO)
	g.action(
		self,
		Vector3(VENTANILLA_X, 1.34, -4),
		Vector3(1.21, .8, .24),
		"ventana",
		Copy.t("mundo.accion.mirar_ventanilla")
	)


# Esmalte saltado al pie y óxido que baja de las nervaduras. La textura viaja con la hoja.
func _chapa() -> StandardMaterial3D:
	if _pintura_chapa:
		return _pintura_chapa
	var desgaste := RandomNumberGenerator.new()
	desgaste.seed = 412
	var img := Image.create(90, 150, false, Image.FORMAT_RGB8)
	var azul := Color(AZUL)
	var oxido := Color("#844827")
	for x in 90:
		var junta := absf(fmod(x + .5, 10.0) - 5.0)
		var chorreo := desgaste.randf_range(.0, .32) if junta < 2.0 else 0.0
		for y in 150:
			var suciedad := pow(y / 150.0, 6.0)
			var grano := desgaste.randf_range(-.05, .05)
			var base := azul.darkened(.33 * suciedad + grano)
			var mancha := chorreo * maxf(0, 1.0 - y / 110.0) + .64 * suciedad
			if y > 145 or desgaste.randf() < mancha:
				base = base.lerp(oxido, desgaste.randf_range(.3, .9))
			img.set_pixel(x, y, base)
	img.generate_mipmaps()
	var pintura := StandardMaterial3D.new()
	pintura.albedo_texture = ImageTexture.create_from_image(img)
	pintura.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	pintura.roughness = .8
	_pintura_chapa = pintura
	return pintura


func puerta(id: String, pivote: Vector3, ancho: float, ang: float, tipo: String, titulo: String, sentido: int = 1):
	var base := Node3D.new()
	add_child(base)
	base.position = pivote
	base.rotation.y = ang
	var centro := ancho * .5
	g.box(base, Vector3(centro, 2.83, 0), Vector3(ancho, .96, .15), REVOQUE, true)
	g.box(base, Vector3(centro, 2.35, 0), Vector3(ancho, .08, .23), MARCO)
	var hoja := Node3D.new()
	base.add_child(hoja)
	hoja.position.z = -.142 if id == "frente" else .15
	if tipo == "vidrio":
		var v = g.box(hoja, Vector3(centro, 1.17, 0), Vector3(ancho - .02, 2.31, .036), AZUL, true)
		v.material_override = vidrio
		v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for x in [.045, ancho - .045]:
			g.box(hoja, Vector3(x, 1.17, 0), Vector3(.09, 2.34, .085), MARCO)
		for y in [.11, 2.26]:
			g.box(hoja, Vector3(centro, y, 0), Vector3(ancho, .17, .085), MARCO)
		g.box(hoja, Vector3(centro, 1.13, 0), Vector3(ancho, .066, .046), NARANJA)
		g.box(hoja, Vector3(centro, 1.59, 0), Vector3(.42, .14, .061), AZUL)
		g.label(hoja, Copy.t("cartel.corrediza"), Vector3(centro, 1.59, .033), .36)
		g.label(hoja, Copy.t("cartel.correr"), Vector3(centro, 1.59, -.033), .31, "#ffffff", PI)
	else:
		var panel: MeshInstance3D = g.box(hoja, Vector3(centro, 1.17, 0), Vector3(ancho, 2.34, .09), "#764e34", true)
		if tipo == "chapa":
			panel.material_override = _chapa()
		for i in 9:
			g.box(
				hoja,
				Vector3(ancho * (i + .5) / 9, 1.17, 0),
				Vector3(.03, 2.28, .115),
				MARCO if tipo == "chapa" else "#583e29"
			)
	# Dos anclajes por tirador. Antes quedaba un espacio entre el herraje y el vidrio.
	var tirador := .16 if sentido == 1 else ancho - .16
	for lado in [-1, 1]:
		for y in [.947, 1.233]:
			g.box(hoja, Vector3(tirador, y, lado * .044), Vector3(.054, .038, .058), "#78684c")
		g.box(hoja, Vector3(tirador, 1.09, lado * .086), Vector3(.041, .37, .065), "#d9b982")
	# Chapa y herrajes viajan juntos. Las colisiones, el vidrio y el área quedan aparte.
	g.fundir(hoja)
	# Burletes en las dos jambas y umbral de aluminio: la hoja corre por fuera del muro y por la rendija
	# que quedaba entre su canto y el marco se veía la noche de costado (y el piso de afuera por abajo).
	# El burlete va del marco hasta medio milímetro adentro del canto de la hoja: con una luz de dos
	# milímetros, de costado se veía una raya de noche a todo lo alto de la jamba.
	var mitad := .0425 if tipo == "vidrio" else .0575
	var hasta := absf(hoja.position.z) - mitad + .0005
	var burlete := signf(hoja.position.z) * (hasta + .03) * .5
	for x in [0.0, ancho]:
		g.box(base, Vector3(x, 1.18, burlete), Vector3(.05, 2.3, hasta - .03), MARCO)
	if tipo == "vidrio":
		g.box(base, Vector3(centro, .011, hoja.position.z), Vector3(ancho + .04, .022, .2), "#8f948f")
	var a = g.action(
		hoja,
		Vector3(centro, 1.17, 0),
		Vector3(ancho + .1, 2.33, .35),
		id,
		Copy.t("mundo.puerta.abrir", {"puerta": titulo})
	)
	puertas[id] = {
		"hoja": hoja,
		"area": a,
		"abierta": false,
		"moviendo": false,
		"base": base,
		"ancho": ancho,
		"destino": sentido * (ancho - .16),
		"titulo": titulo,
		"tipo": tipo
	}


func mover(id: String, jugador: Vector3, objetos = null) -> String:
	var d: Dictionary = puertas[id]
	if d.moviendo:
		return ""
	var p: Vector3 = d.base.to_local(jugador)
	if d.abierta and absf(p.z) < .53 and p.x > -.27 and p.x < d.ancho + .27:
		return Copy.t("mundo.puerta.paso_atras")
	if d.abierta and objetos and not _despejar(d, p.z, objetos):
		return Copy.t("mundo.puerta.paso_atras")
	d.abierta = not d.abierta
	d.moviendo = true
	d.area.set_meta(
		"prompt",
		(
			Copy.t("mundo.puerta.cerrar", {"puerta": d.titulo})
			if d.abierta
			else Copy.t("mundo.puerta.abrir", {"puerta": d.titulo})
		)
	)
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(d.hoja, "position:x", d.destino if d.abierta else 0.0, .47)
	t.tween_callback(func(): d.moviendo = false)
	return d.tipo


## La hoja se teletransporta con el tween: lo suelto que quedó en el vano se corre antes al lado donde
## está (al de Nico si está justo en el medio) y no queda incrustado en el vidrio. Lo que Nico tiene en la
## mano no se corre: devuelve false y la puerta no cierra.
func _despejar(d: Dictionary, lado_jugador: float, objetos) -> bool:
	var hoja_z: float = d.hoja.position.z
	var forma := BoxShape3D.new()
	forma.size = Vector3(d.ancho, 2.34, .12)
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = forma
	consulta.transform = d.base.global_transform * Transform3D(Basis.IDENTITY, Vector3(d.ancho * .5, 1.17, hoja_z))
	consulta.collision_mask = objetos.CAPA
	var tocados: Array[RigidBody3D] = []
	for r in get_world_3d().direct_space_state.intersect_shape(consulta, 16):
		var b = r.collider
		if not objetos.es_objeto(b) or b.freeze:
			continue
		if b == objetos.mano:
			return false
		tocados.append(b)
	for b in tocados:
		var p: Vector3 = d.base.to_local(b.global_position)
		var lado := signf(p.z - hoja_z)
		if lado == 0.0:
			lado = 1.0 if lado_jugador > hoja_z else -1.0
		# Lo que mide el objeto en diagonal: corrido eso más medio espesor de hoja, ya no la toca.
		var radio := .0
		for c in b.get_children():
			if c is CollisionShape3D:
				radio = maxf(radio, c.shape.get_debug_mesh().get_aabb().size.length() * .5)
		var puesto := false
		for extra in [.0, .1, .2, .35]:
			# Dos centímetros más arriba: apoyado en el piso, la consulta tocaría las baldosas.
			var ahi: Vector3 = d.base.to_global(Vector3(p.x, p.y + .02, hoja_z + lado * (.07 + radio + extra)))
			if objetos._libre(b, ahi):
				b.global_position = ahi
				b.linear_velocity = Vector3.ZERO
				b.angular_velocity = Vector3.ZERO
				b.sleeping = false
				puesto = true
				break
		if not puesto:
			objetos.reponer(b)
	return true


## Devuelve el foco y los dos tubos, para la tecla de los cuartos que la tienen.
## Tubos fríos en todo el edificio: el shop, el depósito y el baño son luz de tubo, verdosa y pareja. El de
## la caja es un tubo viejo, apenas amarillento; el ámbar queda para los apliques de afuera y el contenedor.
func fluorescente(p: Vector3) -> Dictionary:
	g.box(self, p, Vector3(1.56, .094, .33), MARCO)
	var viejo: bool = p.z > 2 and p.x < 4
	var tubos: Array[MeshInstance3D] = []
	for j in [-.088, .088]:
		tubos.append(
			g.box(self, p + Vector3(0, -.073, j), Vector3(1.48, .051, .053), TUBO_VIEJO if viejo else TUBO, false, 1.5)
		)
	var foco = g.light(
		self,
		p + Vector3(0, -.4, 0),
		LUZ_VIEJA if viejo else LUZ_TUBO,
		(1.85 if p.z > 2 else 2.36) if p.x < 5 else 1.36,
		5.6 if p.x < 5 else 3.65
	)
	if p.z > 2.0 and p.x < 4:
		foco.shadow_enabled = true
	if p.x < 4:
		luces_shop.append(foco)
	return {"foco": foco, "tubos": tubos, "energia": foco.light_energy, "material": tubos[0].material_override}


func servicio():
	for z in [.47, 4.55]:
		g.box(self, Vector3(6.8, 1.01, z), Vector3(2.83, 2.02, .68), MARCO, true)
		for nivel in range(3):
			var y := .17 + .64 * nivel
			for i in range(4):
				var x := 5.79 + i * .67
				var color: String = ["#946039", "#b48c5b", "#91673b", "#aa7443"][azar.randi_range(0, 3)]
				g.box(self, Vector3(x, y + .239, z), Vector3(.60, .463, .748), color)
				g.box(self, Vector3(x, y + .239, z), Vector3(.065, .474, .756), "#c19b65")
				if i % 2 == 0:
					g.label(
						self,
						Copy.t("cartel.ypn"),
						Vector3(x, y + .219, z + (.38 if z < 2 else -.38)),
						.34,
						"#302820",
						0.0 if z < 2 else PI
					)
			g.box(self, Vector3(6.8, y, z), Vector3(2.93, .055, .787), "#4b5b55")
	g.box(self, Vector3(5.16, 1.4, 1.25), Vector3(.19, .48, .39), "#465656")
	g.letrero(self, "luz", Vector3(5.258, 1.53, 1.25), PI / 2)
	g.box(self, Vector3(5.27, 1.34, 1.25), Vector3(.08, .11, .09), HUESO)
	g.action(self, Vector3(5.28, 1.4, 1.25), Vector3(.29, .58, .5), "tablero", Copy.t("mundo.accion.revisar_tablero"))
	g.letrero(self, "envases", Vector3(6.87, 2.19, .076))
	g.box(self, Vector3(8.457, 2.59, 2), Vector3(.045, .32, .9), "#dfe2dc")
	g.letrero(self, "salida", Vector3(8.432, 2.59, 2), -PI / 2)


func sanitario():
	# El lavabo va amurado a la pared del espejo, con su pie de loza y el sifón a la vista.
	g.box(self, Vector3(9.55, .74, -1.37), Vector3(.84, .21, .58), HUESO, true)
	g.box(self, Vector3(9.55, .318, -1.25), Vector3(.2, .636, .24), HUESO, true)
	g.cyl(self, Vector3(9.55, .5, -1.42), .022, .27, MARCO)
	# La loza de arriba también es sólida: el jabón no se hunde en el lavabo.
	g.box(self, Vector3(9.54, .843, -1.4), Vector3(.56, .013, .36), "#766e5e", true)
	g.cyl(self, Vector3(9.54, .849, -1.37), .06, .018, MARCO)
	g.cyl(self, Vector3(9.54, .947, -1.14), .031, .245, MARCO)
	g.box(self, Vector3(9.54, 1.054, -1.22), Vector3(.067, .061, .22), "#a0a299")
	g.box(self, Vector3(9.55, 1.54, -1.111), Vector3(.7, .76, .06), MARCO)
	chorro = g.cyl(self, Vector3(9.54, .936, -1.305), .009, .19, "#94ccde", 5)
	g.action(self, Vector3(9.55, .96, -1.43), Vector3(.94, .52, .76), "lavabo", Copy.t("mundo.accion.cerrar_canilla"))
	g.box(self, Vector3(9.94, .85, -3.59), Vector3(.49, .53, .26), HUESO, true)
	g.cyl(self, Vector3(9.94, .245, -3.18), .29, .45, HUESO, 10)
	g.cyl(self, Vector3(9.94, .493, -3.18), .31, .055, "#b6ae9a", 10)
	g.box(self, Vector3(9.94, .24, -3.25), Vector3(.43, .46, .59), HUESO, true)
	g.box(self, Vector3(9.94, .98, -3.45), Vector3(.115, .054, .034), MARCO)
	g.box(self, Vector3(10.62, 1.17, -3.15), Vector3(.08, 2.34, 1.58), AZUL, true)
	g.box(self, Vector3(10.31, 1.2, -3.817), Vector3(.18, .18, .13), "#e6d6a4")
	g.box(self, Vector3(11.9, 1.42, -2.4), Vector3(.1, .57, .41), "#8d8c7b")
	g.letrero(self, "no_tirar_papeles", Vector3(11.847, 1.42, -2.40), -PI / 2)
	g.box(self, Vector3(11.12, 2.23, -3.88), Vector3(1.35, .45, .085), "#181d23")
	for i in 5:
		g.box(self, Vector3(11.12, 2.045 + i * .085, -3.8), Vector3(1.39, .026, .076), "#575853")
	g.action(
		self, Vector3(11.13, 2.23, -3.75), Vector3(1.38, .5, .3), "rejilla", Copy.t("mundo.accion.escuchar_rejilla")
	)


## Las luces de red del edificio entran al grupo «red» y el salón se anota en la corriente (corriente.gd).
## Las del depósito y el baño las maneja su tecla (utileria.gd), que se anota por ellas.
func enchufar(red):
	for par in tubos_shop:
		par.foco.add_to_group("red")
	for cuarto in luces_cuarto:
		luces_cuarto[cuarto].foco.add_to_group("red")
		if luces_cuarto[cuarto].has("afuera"):
			luces_cuarto[cuarto].afuera.foco.add_to_group("red")
	red.registrar("shop", func(hay: bool): corte_shop(not hay))


func corte_shop(cortar: bool):
	if sin_luz == cortar:
		return
	sin_luz = cortar
	# La luz de red se oculta, no se lleva a cero: una luz en cero puede seguir costando.
	for par in tubos_shop:
		if cortar:
			par.energia = par.foco.light_energy
		else:
			par.foco.light_energy = par.energia
		par.foco.visible = not cortar
		for tubo in par.tubos:
			tubo.material_override = g.material("#555956") if cortar else par.material


func noche():
	for foco in luces_shop:
		foco.light_energy = 1.28 if foco.position.z > 1 else .72
		if foco.position.x < -1:
			foco.light_color = Color("#afc6cb")


## El baño huele a lavandina vieja: azulejo blanco con la junta negra y sarro de abajo, el espejo picado
## en los bordes y el piso que nunca termina de secarse debajo del lavabo y al pie del inodoro.
func _bano_gastado():
	# Azulejo sobre el guardapolvo y hasta 1,62 m, 11,5 mm afuera del revoque: tapa el zócalo azul y el
	# filete (a 6,5 y 7,5 mm) sin quedar en su plano, y la tecla de luz (12 mm) sigue asomando.
	var alto := Vector2(.14, 1.62)
	var y := (alto.x + alto.y) * .5
	var h := alto.y - alto.x
	var e := .0115
	for pared in [
		[Vector3(9.07 + e * .5, y, -2.5), Vector3(e, h, 2.86)],
		[Vector3(11.93 - e * .5, y, -2.5), Vector3(e, h, 2.86)],
		[Vector3(10.5, y, -3.93 + e * .5), Vector3(2.86, h, e)],
		[Vector3(9.85, y, -1.07 - e * .5), Vector3(1.56, h, e)],
		[Vector3(11.88, y, -1.07 - e * .5), Vector3(.1, h, e)],
	]:
		var panel: MeshInstance3D = g.box(self, pared[0], pared[1], HUESO)
		panel.material_override = _azulejos()
	# El vidrio del espejo es una lámina sobre el marco, con la plata comida desde los bordes.
	var luna := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(.63, .69)
	luna.mesh = q
	luna.material_override = _espejo_picado()
	luna.position = Vector3(9.55, 1.54, -1.145)
	luna.rotation.y = PI
	add_child(luna)
	# Agua que no se seca: debajo del lavabo y al pie del inodoro. Brilla con el tubo, no se trapea.
	g.ensuciar(Vector3(9.6, 0, -1.78), Vector2(.9, .62), "#3a3a30a0", "barro", 1, .3)
	g.ensuciar(Vector3(9.95, 0, -2.78), Vector2(.7, .5), "#37352a90", "barro", 2, 1.1)


## Azulejo de 15 cm: junta negra de moho y el sarro que sube desde el piso. Se pinta
## una vez y va proyectado en coordenadas de mundo, así los paños siguen la misma grilla.
func _azulejos() -> StandardMaterial3D:
	if _azulejo:
		return _azulejo
	var r := RandomNumberGenerator.new()
	r.seed = 1411
	var ruido := FastNoiseLite.new()
	ruido.seed = 3
	ruido.frequency = .05
	var img := Image.create(64, 384, false, Image.FORMAT_RGB8)
	var tonos := []
	for i in 2 * 12:
		tonos.append(r.randf_range(-.04, .03))
	for y in 384:
		# La fila de arriba de la imagen es 1,80 m; la de abajo, el piso.
		var altura := (1.0 - (y + .5) / 384.0) * 1.8
		var sarro := clampf((.75 - altura) / .6, 0.0, 1.0)
		for x in 64:
			var tx := x % 32
			var ty := y % 32
			var celda: int = (y / 32) * 2 + x / 32
			var n := ruido.get_noise_2d(x * 2.0, y)
			var c := Color("#c9c6b4").lightened(tonos[celda]) * (1.0 + r.randf_range(-.025, .025))
			if tx == 0 or ty == 0:
				c = Color("#3a3a30").lerp(Color("#15160f"), .4 + .6 * sarro)
			elif tx == 1 or ty == 1 or tx == 31 or ty == 31:
				# El canto del azulejo: un poco más oscuro, así la junta no queda como una raya dibujada.
				c = c.darkened(.12 + .2 * sarro)
			else:
				# Chorreos de sarro amarillento, más cargados abajo y en vetas verticales.
				var veta := clampf(n * 1.6 + .3, 0.0, 1.0)
				c = c.lerp(Color("#8f7a4c"), sarro * (.3 + .5 * veta))
				c = c.darkened(.08 * clampf(-n * 2.0, 0.0, 1.0))
			img.set_pixel(x, y, c)
	img.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(1.0 / .3, 1.0 / 1.8, 1.0 / .3)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.roughness = .38
	_azulejo = m
	return m


## La luna del espejo: gris verdoso, con la plata picada en manchas que entran desde los bordes.
func _espejo_picado() -> StandardMaterial3D:
	if _luna:
		return _luna
	var r := RandomNumberGenerator.new()
	r.seed = 2006
	var ruido := FastNoiseLite.new()
	ruido.seed = 9
	ruido.frequency = .09
	var img := Image.create(63, 69, false, Image.FORMAT_RGB8)
	for y in 69:
		for x in 63:
			var borde := minf(minf(x, 62 - x), minf(y, 68 - y)) / 10.0
			var picado := clampf(ruido.get_noise_2d(x, y) * 1.4 + .55 - borde, 0.0, 1.0)
			var c := Color("#73888300").lerp(Color("#8a9e98"), y / 69.0)
			c = c.lerp(Color("#2d302b"), picado * .85)
			if r.randf() < .004:
				c = Color("#1c1d1a")
			img.set_pixel(x, y, Color(c, 1.0))
	img.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.roughness = .18
	m.metallic_specular = .9
	_luna = m
	return m


## El depósito huele a aceite y a cartón mojado: una mancha de aceite donde apoyan los bidones, la
## humedad que sube por el zócalo y cajas desarmadas contra la pared, al lado de la estantería.
func _deposito_gastado():
	g.ensuciar(Vector3(6.35, 0, 2.55), Vector2(.95, .62), "#17130ee0", "barro", 3, .4)
	g.ensuciar(Vector3(6.9, 0, 2.95), Vector2(.28, .2), "#17130ec0", "barro", 1, 1.9)
	# Humedad del zócalo: el salitre que sube desde el piso y blanquea la pintura, 2,5 mm afuera del guardapolvo.
	for z in [1.0, 4.35]:
		var aureola: MeshInstance3D = g.mancha(self, Vector3(5.087, .06, z), Vector2(.95, 1.1), "#c4c0a2", "barro", 2)
		aureola.material_override.albedo_color.a = .42
		aureola.rotation = Vector3(0, 0, -PI / 2)
	# Cajas desarmadas apoyadas contra la pared de la chapa, en el rincón que deja la estantería.
	var pila := Node3D.new()
	add_child(pila)
	pila.position = Vector3(8.47, 0, 4.58)
	for i in 3:
		var hoja: MeshInstance3D = g.box(
			pila,
			Vector3(-.035 - i * .018, .42, .03 * i - .03),
			Vector3(.012, .84, .56 - i * .05),
			["#a97b4b", "#8f6a42", "#b58a56"][i]
		)
		hoja.rotation.z = -.1 - i * .015
	g.box(pila, Vector3(-.19, .012, 0), Vector3(.16, .024, .5), "#6d5235")


## La vidriera del shop: palmas engrasadas donde la gente empuja o se apoya a mirar, y la cinta vieja
## de un afiche que ya no está, amarillenta en las cuatro esquinas.
func _vidriera_gastada():
	# Afuera, 3 mm delante del vidrio (cara a -4,0175) y mirando al playón.
	for p in [Vector3(1.05, 1.28, 0), Vector3(2.35, 1.2, 0), Vector3(-1.95, 1.22, 0), Vector3(-1.05, 1.3, 0)]:
		var palma: MeshInstance3D = g.mancha(
			self, Vector3(p.x, p.y, -4.0205), Vector2(.13, .17), "#d8d2c2", "mano", int(p.x * 10)
		)
		palma.material_override.albedo_color.a = .2
		palma.rotation = Vector3(-PI / 2, 0, 0)
	# Adentro, 2 mm detrás del vidrio (cara a -3,9825): el rectángulo de un afiche de 42 x 60.
	for x in [3.35, 3.77]:
		for y in [.86 + .62, .86]:
			g.box(self, Vector3(x, y, -3.979), Vector3(.05, .022, .002), "#cdb67a")
