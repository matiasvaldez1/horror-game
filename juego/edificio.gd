extends Node3D
const Copy = preload("res://copy.gd")

## Una puerta cambió de lugar o de traba: lo que depende de eso (utileria.gd) se pone al día.
signal puerta_movida(id: String)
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
## Límites del vidrio entre el revoque y la entrada. El neón cuelga de este paño.
const VIDRIO_NEON := [-2.24, -.98]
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
## La tecla del salón (utileria.gd): con los tubos apagados a mano, la corriente no los prende.
var tubos_prendidos := true
## Lo que se trabaja con las manos en las puertas (lo maneja utileria.gd): el pasador y el candado de la
## de servicio, la cerradura de la del depósito y la del baño. Cada una con sus piezas y su área.
var trancas := {}
## El cartel caballete de la vereda, la lona de la leña y la gotera del baño (lista de la tormenta, tareas.gd).
var caballete := {}
var lona := {}
var gotera := {}
## Dónde gotea el techo del baño, la leña de atrás del depósito y el cartel caballete, afuera y adentro.
const GOTERA := Vector3(11.3, 0, -3.2)
## Las capas de dibujo del depósito y del baño (turno.CAPA_DEPOSITO y turno.CAPA_BANO): lo que sólo se ve
## desde adentro las lleva puestas y no se dibuja desde el playón ni desde la portada.
const CAPA_DEPOSITO := 18
const CAPA_BANO := 19
const LENA := Vector3(7.05, 0, 5.5)
const CABALLETE := Vector3(-2.65, 0, -4.78)
const CABALLETE_ADENTRO := Vector3(-1.62, 0, -3.72)
## El cartel de chapa que manda al baño, en la pared del norte: a la derecha de la columna de la santa rita
## (estacion_vida.gd), entre dos de sus alambres. Centro y tamaño.
const CARTEL_BANOS := Vector3(11.2, 1.46, -4.11)
const CARTEL_BANOS_TAM := Vector2(1.24, .34)
## El farol del costado del baño: alumbra la vereda que va del playón a la puerta y al patio.
const FAROL := Vector3(12.07, 2.5, -1.7)
var farol := {}
var _corriente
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
	sala(Vector3(6.8, .002, 2.84), 3.6, 4.44)
	sala(Vector3(10.5, 0, -2.5), 3.14, 3.14)
	muro(0, 5, 10.1, false)
	muro(-5, .5, 9.12, true)
	muro(5, -1.27, 5.46, true)
	muro(5, 4.15, 1.7, true)
	# La pared se retira 68 cm para dejar paso desde la parra con el baño abierto.
	muro(6.8, .68, 3.6, false)
	muro(6.8, 5, 3.6, false)
	muro(8.55, .87, .38, true)
	muro(8.55, 3.96, 2.08, true)
	muro(9, -2.5, 3, true)
	muro(12, -2.5, 3, true)
	muro(10.5, -4, 3.1, false)
	# El vano del baño va de la tecla de luz (utileria.gd) a la cara de adentro de la pared del este: el
	# retazo del muro sólo cierra la esquina, 5 mm adentro del revoque.
	muro(9.61, -1, 1.28, false)
	muro(11.99, -1, .11, false)
	muro(-3.62, -4, 2.83, false)
	frente()
	# La hoja del frente corre hacia la izquierda: el paño de la derecha tiene la ventanilla y su bandeja.
	# Abierta deja 16 cm asomando con el tirador: el paso es el ancho menos eso (1,55 m acá, 1,52 en el baño).
	puerta("frente", Vector3(VIDRIO_NEON[1], 0, -4), 1.71, 0, "vidrio", Copy.t("mundo.puerta.entrada"), -1)
	puerta("servicio", Vector3(8.55, 0, 2.92), 1.86, PI / 2, "chapa", Copy.t("mundo.puerta.servicio"), -1)
	puerta("bano", Vector3(10.25, 0, -1), 1.68, 0, "madera", Copy.t("mundo.puerta.bano"), -1)
	# La del depósito corre del lado del salón, hacia el fondo: de día queda abierta, guardada contra la pared.
	puerta("deposito", Vector3(5, 0, 3.3), 1.84, PI / 2, "madera", Copy.t("mundo.puerta.deposito"), -1)
	abrir_de_una("deposito", true)
	# Placa de la red sobre la puerta del depósito, la caja de luz de los baños y el esténcil de la puerta
	# de chapa: herramientas/carteles.py.
	g.bastidor(self, Vector3(4.916, 2.58, 2.38), g.tam_cartel("deposito"), -PI / 2, "#c9ccc8", .012, .012, false)
	g.letrero(self, "deposito", Vector3(4.916, 2.58, 2.38), -PI / 2)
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
	# Aplique sobre la chapa, por encima del esténcil (que llega a 2,75): caja contra el dintel y visera
	# sobre el vidrio ámbar.
	g.box(self, Vector3(8.663, 2.9, 2.1), Vector3(.084, .21, .29), "#454740")
	g.box(self, Vector3(8.762, 2.992, 2.1), Vector3(.24, .038, .32), "#384039")
	g.box(self, Vector3(8.76, 2.9, 2.1), Vector3(.18, .15, .23), "#ffd281", false, 1.6)
	_cartel_banos()
	_farol()
	_bano_gastado()
	_deposito_gastado()
	_vidriera_gastada()
	_gotera()
	_lena()
	_caballete()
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
	for tramo in [VIDRIO_NEON, [.73, 2.94], [2.94, 5.06]]:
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
	# Pintado del lado de afuera: es para el que llega de noche al playón.
	g.label(self, Copy.t("cartel.ventanilla"), Vector3(VENTANILLA_X, 1.03, -4.04), .84, "#f2d4af", PI)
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
	# El dintel del depósito va apenas más angosto: su cara no queda en el plano del canto de la losa.
	g.box(base, Vector3(centro, 2.83, 0), Vector3(ancho, .96, .144 if id == "deposito" else .15), REVOQUE, true)
	g.box(base, Vector3(centro, 2.35, 0), Vector3(ancho, .08, .23), MARCO)
	var hoja := Node3D.new()
	base.add_child(hoja)
	hoja.position.z = -.142 if id == "frente" else (-.15 if id == "deposito" else .15)
	var extra := {}
	if tipo == "vidrio":
		# Dos paños: el de arriba del travesaño y el de abajo, que se puede romper (vidrio_bajo).
		var v = g.box(hoja, Vector3(centro, 1.711, 0), Vector3(ancho - .02, 1.228, .036), AZUL, true)
		v.material_override = vidrio
		v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		extra = _vidrio_bajo(base, hoja, ancho)
		for x in [.045, ancho - .045]:
			g.box(hoja, Vector3(x, 1.17, 0), Vector3(.09, 2.34, .085), MARCO)
		for y in [.11, 2.26]:
			g.box(hoja, Vector3(centro, y, 0), Vector3(ancho, .17, .085), MARCO)
		g.box(hoja, Vector3(centro, 1.13, 0), Vector3(ancho - .02, .066, .046), NARANJA)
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
	_herrajes(id, hoja, ancho, tirador)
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
		# La del depósito descansa abierta: frena antes, con el tirador fuera de la jamba.
		"destino": sentido * (ancho - (.22 if id == "deposito" else .16)),
		"titulo": titulo,
		"tipo": tipo,
		"trabada": false
	}
	puertas[id].merge(extra)
	# El dintel, el marco y los burletes son cuatro cajas quietas: una sola malla por puerta.
	g.fundir(base)
	if id == "deposito":
		# Queda al borde del tubo de la caja, que es la única luz con sombra del salón: sin esto cada pieza
		# se dibujaba otra vez por cada cara del mapa de sombra.
		for n in base.find_children("*", "GeometryInstance3D", true, false):
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Abierta, el centro de la hoja queda detrás del espejo o los armarios.
## Del lado de adentro se cierra por el tirador que queda en la jamba.
func _zona_de_puerta(id: String, d: Dictionary):
	if id not in ["bano", "servicio"]:
		return
	var forma: CollisionShape3D = d.area.get_child(0)
	forma.shape.size.x = .58 if d.abierta else d.ancho + .1
	d.area.position.x = d.ancho - .24 if d.abierta else d.ancho * .5


func mover(id: String, jugador: Vector3, objetos = null) -> String:
	var d: Dictionary = puertas[id]
	if d.moviendo:
		return ""
	# Con llave, con candado o trabada por el guion: cerrada no se mueve y dice por qué.
	if d.trabada and not d.abierta:
		return trabada_dice(id)
	var p: Vector3 = d.base.to_local(jugador)
	if d.abierta and absf(p.z) < .53 and p.x > -.27 and p.x < d.ancho + .27:
		return Copy.t("mundo.puerta.paso_atras")
	if d.abierta and objetos and not _despejar(d, p.z, objetos):
		return Copy.t("mundo.puerta.paso_atras")
	d.abierta = not d.abierta
	d.moviendo = true
	_zona_de_puerta(id, d)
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
	puerta_movida.emit(id)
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


## Deja una puerta abierta o cerrada sin animar ni sonar (al armar, al reponer el día).
func abrir_de_una(id: String, abierta: bool):
	var d: Dictionary = puertas[id]
	d.abierta = abierta
	d.moviendo = false
	d.hoja.position.x = d.destino if abierta else 0.0
	_zona_de_puerta(id, d)
	d.area.set_meta(
		"prompt",
		(
			Copy.t("mundo.puerta.cerrar", {"puerta": d.titulo})
			if abierta
			else Copy.t("mundo.puerta.abrir", {"puerta": d.titulo})
		)
	)
	puerta_movida.emit(id)


## Traba una puerta: cerrada no se mueve hasta que la destraben (la llave, el candado, el guion).
func trabar(id: String, valor: bool):
	puertas[id].trabada = valor


## Lo que se lee al probar una puerta trabada.
func trabada_dice(id: String) -> String:
	match id:
		"bano":
			return Copy.t("mundo.puerta.bano_con_llave")
		"servicio":
			return Copy.t("mundo.puerta.servicio_con_candado")
	return Copy.t("mundo.puerta.con_llave", {"puerta": puertas[id].titulo})


## El paño de abajo de la puerta del frente: el vidrio, su cuerpo, las astillas que quedan en el marco y
## en el piso (ocultas hasta que se rompe) y el área para mirarlo roto.
func _vidrio_bajo(base: Node3D, hoja: Node3D, ancho: float) -> Dictionary:
	var centro := ancho * .5
	var tam := Vector3(ancho - .02, 1.082, .036)
	var bajo: MeshInstance3D = g.box(hoja, Vector3(centro, .556, 0), tam, AZUL)
	bajo.material_override = vidrio
	bajo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cuerpo := StaticBody3D.new()
	hoja.add_child(cuerpo)
	cuerpo.position = bajo.position
	g.shape(cuerpo, tam)
	var filo := StandardMaterial3D.new()
	filo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	filo.albedo_color = Color(.62, .78, .8, .42)
	filo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var astillas := Node3D.new()
	hoja.add_child(astillas)
	var r := RandomNumberGenerator.new()
	r.seed = 1811
	# Dientes que quedaron agarrados al marco: abajo, a los costados y colgando del travesaño.
	for i in 9:
		var x := .12 + i * (ancho - .24) / 8.0
		var alto := r.randf_range(.05, .19)
		var abajo: MeshInstance3D = g.box(astillas, Vector3(x, .195 + alto * .5, 0), Vector3(.1, alto, .006), AZUL)
		abajo.rotation.z = r.randf_range(-.5, .5)
		if i % 2 == 0:
			var cuelga := r.randf_range(.06, .22)
			var arriba: MeshInstance3D = g.box(
				astillas, Vector3(x + .05, 1.097 - cuelga * .5, 0), Vector3(.09, cuelga, .006), AZUL
			)
			arriba.rotation.z = r.randf_range(-.4, .4)
	for lado in [.1, ancho - .1]:
		for y in [.42, .78]:
			var costado: MeshInstance3D = g.box(astillas, Vector3(lado, y, 0), Vector3(.13, .09, .006), AZUL)
			costado.rotation.z = r.randf_range(-.9, .9)
	# Lo que cayó para adentro del salón.
	var piso_roto := Node3D.new()
	base.add_child(piso_roto)
	for i in 11:
		var trozo: MeshInstance3D = g.box(
			piso_roto,
			Vector3(r.randf_range(.1, ancho - .1), .004, r.randf_range(.02, .62)),
			Vector3(r.randf_range(.04, .13), .005, r.randf_range(.03, .1)),
			AZUL
		)
		trozo.rotation.y = r.randf_range(0, PI)
	for grupo in [astillas, piso_roto]:
		for trozo in grupo.get_children():
			trozo.material_override = filo
			trozo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		grupo.hide()
	var a: Area3D = g.action(
		hoja, Vector3(centro, .62, .2), Vector3(ancho, .9, .34), "vidrio_bajo", Copy.t("mundo.vidrio_bajo.accion")
	)
	a.collision_layer = 0
	return {"bajo": bajo, "cuerpo_bajo": cuerpo, "astillas": astillas, "piso_roto": piso_roto, "area_bajo": a}


## Rompe (o repone) el paño de abajo de la puerta del frente. No suena: el ruido lo pone utileria.gd.
func vidrio_bajo(roto: bool):
	var d: Dictionary = puertas.frente
	d.bajo.visible = not roto
	d.cuerpo_bajo.collision_layer = 0 if roto else 1
	d.astillas.visible = roto
	d.piso_roto.visible = roto
	d.area_bajo.collision_layer = 2 if roto else 0


func vidrio_roto() -> bool:
	return not puertas.frente.bajo.visible


## Cerraduras y pasadores. Lo quieto va en la hoja antes de fundirla; lo que se mueve queda en `trancas`
## con su área, para utileria.gd. En las coordenadas de la hoja, +Z es la cara de afuera del muro.
func _herrajes(id: String, hoja: Node3D, ancho: float, tirador: float):
	match id:
		"bano":
			# Cerradura de embutir del lado de afuera: el baño se cierra con la llave del gancho.
			g.box(hoja, Vector3(tirador - .115, 1.09, .053), Vector3(.06, .14, .014), "#8b8a82")
			g.box(hoja, Vector3(tirador - .115, 1.07, .061), Vector3(.012, .032, .004), "#1c1c1c")
			var a: Area3D = g.action(
				hoja,
				Vector3(tirador - .1, 1.1, .3),
				Vector3(.32, .36, .24),
				"bano_llave",
				Copy.t("mundo.tranca.bano_cerrar")
			)
			a.collision_layer = 0
			trancas[id] = {"area": a}
		"deposito":
			# Cerradura vieja del lado del salón, al lado del tirador.
			g.box(hoja, Vector3(tirador - .195, 1.09, -.059), Vector3(.07, .15, .014), "#8b8a82")
			g.box(hoja, Vector3(tirador - .195, 1.07, -.068), Vector3(.014, .036, .004), "#1c1c1c")
			var a: Area3D = g.action(
				hoja,
				Vector3(tirador - .12, 1.1, -.25),
				Vector3(.36, .4, .26),
				"deposito_cerradura",
				Copy.t("mundo.tranca.deposito_abrir")
			)
			a.collision_layer = 0
			trancas[id] = {"area": a}
		"servicio":
			# Del lado de adentro: dos grampas en la hoja, el pasador que corre hacia la jamba y el candado.
			var y := 1.42
			for x in [.12, .3]:
				g.box(hoja, Vector3(x, y, -.066), Vector3(.03, .064, .024), "#5d5f5a")
			var pasador := Node3D.new()
			hoja.add_child(pasador)
			g.box(pasador, Vector3(.2, y, -.085), Vector3(.36, .034, .03), "#c9c4b4")
			g.box(pasador, Vector3(.33, y, -.115), Vector3(.03, .034, .07), "#c9c4b4")
			g.fundir(pasador)
			var candado := Node3D.new()
			hoja.add_child(candado)
			candado.position = Vector3(.33, y - .075, -.115)
			g.box(candado, Vector3(0, -.03, 0), Vector3(.05, .06, .026), "#b8973f")
			for x in [-.016, .016]:
				g.box(candado, Vector3(x, .022, 0), Vector3(.008, .05, .008), "#8d8b82")
			g.box(candado, Vector3(0, .046, 0), Vector3(.04, .008, .008), "#8d8b82")
			g.fundir(candado)
			for pieza in [pasador, candado]:
				for n in pieza.find_children("*", "GeometryInstance3D", true, false):
					n.layers = 1 << (CAPA_DEPOSITO - 1)
			var a: Area3D = g.action(
				hoja,
				Vector3(.25, y - .02, -.21),
				Vector3(.5, .4, .26),
				"servicio_pasador",
				Copy.t("mundo.tranca.candado_poner")
			)
			trancas[id] = {"area": a, "pasador": pasador, "candado": candado}


## Cómo se ven el pasador y el candado de la puerta de servicio: `avance` de 0 (puestos) a 1 (abiertos).
## El pasador corre en el primer tercio; el candado cuelga abierto recién al final.
func pasador_servicio(avance: float):
	var t: Dictionary = trancas.servicio
	t.pasador.position.x = lerpf(-.106, 0.0, clampf(avance * 3.0, 0.0, 1.0))
	var abierto := avance >= 1.0
	t.candado.position.x = .33 + t.pasador.position.x * (0.0 if abierto else 1.0)
	t.candado.rotation.z = .5 if abierto else 0.0
	t.candado.position.y = 1.42 - (.11 if abierto else .075)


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
	# Una mesada baja de limpieza enfrenta a la única estantería de mercadería.
	# Se guardan los útiles arriba sin ocupar la salida al patio.
	g.box(self, Vector3(6.88, .43, 1.03), Vector3(2.16, .86, .49), "#526260", true)
	g.box(self, Vector3(6.88, .885, 1.03), Vector3(2.22, .05, .54), "#a09b87", true)
	for x in [6.17, 6.88, 7.59]:
		g.box(self, Vector3(x, .45, 1.287), Vector3(.68, .73, .02), "#687c76")
		g.box(self, Vector3(x, .72, 1.31), Vector3(.16, .024, .03), "#303b39")
	var z := 4.55
	g.box(self, Vector3(6.8, 1.01, z), Vector3(2.83, 2.02, .68), MARCO, true)
	for nivel in range(3):
		var y := .17 + .64 * nivel
		for i in range(4):
			if (nivel == 2 and i in [0, 2]) or (nivel == 1 and i == 3):
				continue
			var x := 5.79 + i * .67
			var color: String = ["#946039", "#b48c5b", "#91673b", "#aa7443"][azar.randi_range(0, 3)]
			g.box(self, Vector3(x, y + .239, z), Vector3(.60, .463, .748), color)
			g.box(self, Vector3(x, y + .239, z), Vector3(.065, .474, .756), "#c19b65")
			if i % 2 == 0:
				g.label(self, Copy.t("cartel.ypn"), Vector3(x, y + .219, z - .38), .34, "#302820", PI)
		g.box(self, Vector3(6.8, y, z), Vector3(2.93, .055, .787), "#4b5b55")
	g.box(self, Vector3(5.16, 1.4, 1.0), Vector3(.19, .48, .39), "#465656")
	g.letrero(self, "luz", Vector3(5.258, 1.53, 1.0), PI / 2)
	g.box(self, Vector3(5.27, 1.34, 1.0), Vector3(.08, .11, .09), HUESO)
	g.letrero(self, "envases", Vector3(6.87, 2.19, 4.916), PI)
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
	g.box(self, Vector3(9.94, .85, -3.78), Vector3(.49, .53, .26), HUESO, true)
	g.cyl(self, Vector3(9.94, .245, -3.37), .29, .45, HUESO, 10)
	g.cyl(self, Vector3(9.94, .493, -3.37), .31, .055, "#b6ae9a", 10)
	g.box(self, Vector3(9.94, .24, -3.44), Vector3(.43, .46, .59), HUESO, true)
	g.box(self, Vector3(9.94, .98, -3.64), Vector3(.115, .054, .034), MARCO)
	# Baño individual con llave. El centro queda libre para girar con el balde.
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
	_corriente = red
	farol.foco.add_to_group("red")
	red.registrar("shop", func(_hay: bool): alumbrar_farol())


## El farol tiene fotocélula: sigue la hora de la marquesina del playón, y sin corriente no prende. El plafón
## avisa en el mismo cuadro; mirar la hora cubre el cambio que llega con el playón sin corriente.
func _process(_dt: float):
	if not _corriente:
		return
	var playa = _corriente.j.playa
	if not playa.luces_marquesina.is_empty():
		var plafon: Node3D = playa.luces_marquesina[0]
		if not plafon.visibility_changed.is_connected(alumbrar_farol):
			plafon.visibility_changed.connect(alumbrar_farol)
	if farol.pide != playa.marquesina:
		alumbrar_farol()


func alumbrar_farol():
	farol.pide = _corriente.j.playa.marquesina
	var hay: bool = farol.pide and _corriente.hay("shop")
	farol.foco.visible = hay
	farol.vidrio.material_override = farol.material if hay else g.material("#8f8468")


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
	_alumbrar_shop()


## La tecla del salón: apagados a mano, los tubos no vuelven aunque haya corriente.
func tubos(prendidos: bool):
	tubos_prendidos = prendidos
	_alumbrar_shop()


func _alumbrar_shop():
	var hay := tubos_prendidos and not sin_luz
	for par in tubos_shop:
		par.foco.visible = hay
		for tubo in par.tubos:
			tubo.material_override = par.material if hay else g.material("#555956")


func noche():
	for foco in luces_shop:
		foco.light_energy = 1.28 if foco.position.z > 1 else .72
		if foco.position.x < -1:
			foco.light_color = Color("#afc6cb")


## La flecha apunta al este, por donde se da la vuelta: mirando la pared desde el playón, a la izquierda.
func _cartel_banos():
	var c := CARTEL_BANOS
	var t := CARTEL_BANOS_TAM
	g.box(self, c, Vector3(t.x + .05, t.y + .05, .03), "#c9ccc8")
	g.box(self, c + Vector3(0, 0, -.008), Vector3(t.x, t.y, .03), AZUL_YPN)
	g.label(self, Copy.t("cartel.banos"), c + Vector3(-.17, 0, -.0305), .72, "#e8e6da", PI)
	var punta := c + Vector3(.5, 0, -.022)
	g.box(self, punta + Vector3(-.1, 0, 0), Vector3(.2, .035, .012), AMARILLO_YPN)
	for lado in [-1, 1]:
		var ala: MeshInstance3D = g.box(
			self, punta + Vector3(-.035, lado * .035, -.002), Vector3(.12, .035, .012), AMARILLO_YPN
		)
		ala.rotation.z = -lado * PI / 4
	# La pintura saltada en los bordes y alrededor de los bulones.
	for x in [-.57, .57]:
		g.box(self, c + Vector3(x, .115, -.024), Vector3(.022, .022, .008), "#8b8a82")
		g.box(self, c + Vector3(x, .08, -.0245), Vector3(.012, .05, .004), "#844827")
	g.box(self, c + Vector3(.31, -.153, -.0245), Vector3(.17, .024, .004), "#a9aba4")
	g.box(self, c + Vector3(-.46, .158, -.0245), Vector3(.09, .016, .004), "#a9aba4")


## Tortuga ámbar con su visera, el mismo color que la de la puerta de servicio. Una sola luz, sin sombra.
func _farol():
	var p := FAROL
	g.box(self, p + Vector3(.02, 0, 0), Vector3(.06, .23, .3), "#454740")
	g.box(self, p + Vector3(.12, .11, 0), Vector3(.25, .035, .33), "#384039")
	var tortuga: MeshInstance3D = g.box(self, p + Vector3(.115, 0, 0), Vector3(.13, .15, .23), "#ffd281", false, 1.6)
	var foco: OmniLight3D = g.light(self, p + Vector3(.45, -.15, 0), "#ffaf60", 1.25, 4.8)
	farol = {"vidrio": tortuga, "material": tortuga.material_override, "foco": foco, "pide": true}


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
		[Vector3(9.66, y, -1.07 - e * .5), Vector3(1.18, h, e)],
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
	g.ensuciar(Vector3(9.95, 0, -3.0), Vector2(.7, .5), "#37352a90", "barro", 2, 1.1)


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
	var aureola: MeshInstance3D = g.mancha(self, Vector3(5.087, .06, 4.35), Vector2(.95, 1.1), "#c4c0a2", "barro", 2)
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
	for p in [Vector3(1.05, 1.28, 0), Vector3(2.35, 1.2, 0), Vector3(-1.95, 1.22, 0), Vector3(-1.2, 1.3, 0)]:
		var palma: MeshInstance3D = g.mancha(
			self, Vector3(p.x, p.y, -4.0205), Vector2(.13, .17), "#d8d2c2", "mano", int(p.x * 10)
		)
		palma.material_override.albedo_color.a = .2
		palma.rotation = Vector3(-PI / 2, 0, 0)
	# Adentro, 2 mm detrás del vidrio (cara a -3,9825): el rectángulo de un afiche de 42 x 60.
	for x in [3.35, 3.77]:
		for y in [.86 + .62, .86]:
			g.box(self, Vector3(x, y, -3.979), Vector3(.05, .022, .002), "#cdb67a")


## La gotera del pasillo del baño: una aureola en el techo, el hilo de agua (sólo cuando llueve fuerte) y
## el charco de siempre en el piso. El balde va debajo (tareas.gd).
func _gotera():
	var techo_bano: MeshInstance3D = g.mancha(
		self, GOTERA + Vector3.UP * 3.296, Vector2(.7, .55), "#4a4334", "barro", 3, .6
	)
	techo_bano.material_override.albedo_color.a = .55
	techo_bano.rotation.x = PI
	g.ensuciar(GOTERA, Vector2(.52, .44), "#3a3a3090", "barro", 3, .7)
	var hilo: MeshInstance3D = g.cyl(self, GOTERA + Vector3.UP * 1.65, .004, 3.3, "#94ccde", 5)
	hilo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hilo.hide()
	for n in [techo_bano, hilo]:
		n.layers = 1 << (CAPA_BANO - 1)
	var a: Area3D = g.action(
		self, GOTERA + Vector3.UP * .2, Vector3(.6, .4, .6), "gotera", Copy.t("lista.tormenta.gotera")
	)
	a.collision_layer = 0
	gotera = {"hilo": hilo, "area": a}


## La leña de atrás del depósito, contra la pared, con su lona: atada (como queda siempre) o suelta, que
## es como la deja el viento el martes. Las dos lonas están armadas desde la carga; se muestra una.
func _lena():
	var r := RandomNumberGenerator.new()
	r.seed = 1806
	for lado in [-1, 1]:
		g.box(self, LENA + Vector3(lado * .9, .5, 0), Vector3(.07, 1.0, .07), "#4b3a2a")
	for fila in 3:
		for i in 7 - fila:
			var x: float = -.72 + i * .24 + fila * .12 + r.randf_range(-.02, .02)
			var tronco: MeshInstance3D = g.box(
				self,
				LENA + Vector3(x, .1 + fila * .2, r.randf_range(-.03, .03)),
				Vector3(.2, .19, r.randf_range(.5, .62)),
				["#6b4a2e", "#7a5636", "#5c4029", "#84603c"][r.randi_range(0, 3)]
			)
			tronco.rotation.z = r.randf_range(-.35, .35)
	var cuerpo := StaticBody3D.new()
	add_child(cuerpo)
	cuerpo.position = LENA + Vector3.UP * .36
	g.shape(cuerpo, Vector3(1.9, .72, .66))
	var tela := "#3e5a52"
	var atada := Node3D.new()
	add_child(atada)
	atada.position = LENA
	g.box(atada, Vector3(0, .72, 0), Vector3(1.96, .03, .76), tela)
	g.box(atada, Vector3(0, .5, .385), Vector3(1.96, .45, .02), tela)
	for lado in [-1, 1]:
		g.box(atada, Vector3(lado * .985, .5, 0), Vector3(.02, .45, .76), tela)
		g.box(atada, Vector3(lado * .5, .5, .398), Vector3(.02, .5, .012), "#c9b98a")
	g.box(atada, Vector3(0, .3, .398), Vector3(1.98, .02, .012), "#c9b98a")
	g.fundir(atada)
	var suelta := Node3D.new()
	add_child(suelta)
	suelta.position = LENA
	var cae: MeshInstance3D = g.box(suelta, Vector3(-.55, .62, .1), Vector3(1.0, .03, .76), tela)
	cae.rotation.z = .22
	var vuela: MeshInstance3D = g.box(suelta, Vector3(.42, .92, .16), Vector3(1.05, .025, .8), tela)
	vuela.rotation = Vector3(.2, .1, .75)
	var punta: MeshInstance3D = g.box(suelta, Vector3(-1.02, .28, .3), Vector3(.03, .6, .5), tela)
	punta.rotation.x = -.3
	g.box(suelta, Vector3(.5, .03, .62), Vector3(.02, .012, .9), "#c9b98a").rotation.y = .5
	g.fundir(suelta)
	suelta.hide()
	var a: Area3D = g.action(
		self, LENA + Vector3(0, .6, .3), Vector3(2.0, 1.2, .9), "lona", Copy.t("lista.tormenta.lona_mirar")
	)
	lona = {"atada": atada, "suelta": suelta, "area": a}


## Muestra la lona atada o suelta.
func atar_lona(atada: bool):
	lona.atada.visible = atada
	lona.suelta.visible = not atada


## El cartel caballete: en la vereda, contra el paño ciego del frente, y su copia plegada adentro, al lado
## de la puerta. Se muestra uno de los dos.
func _caballete():
	var afuera := Node3D.new()
	add_child(afuera)
	afuera.position = CABALLETE
	afuera.rotation.y = PI
	for lado in [-1, 1]:
		var hoja: MeshInstance3D = g.box(afuera, Vector3(0, .5, lado * .16), Vector3(.56, 1.0, .025), "#f1ead4")
		hoja.rotation.x = -lado * .3
		for x in [-.25, .25]:
			g.box(afuera, Vector3(x, .5, lado * .168), Vector3(.045, 1.04, .03), "#6b5038").rotation.x = -lado * .3
	g.box(afuera, Vector3(0, .25, 0), Vector3(.02, .012, .3), "#8d8b82")
	g.fundir(afuera)
	var pizarra: Label3D = g.label(
		afuera, Copy.t("mundo.caballete.pizarra"), Vector3(0, .56, .162), .44, "#a2331a", 0.0, g.mano
	)
	pizarra.rotation.x = -.3
	var cuerpo := StaticBody3D.new()
	afuera.add_child(cuerpo)
	cuerpo.position.y = .5
	g.shape(cuerpo, Vector3(.56, 1.0, .5))
	var a_afuera: Area3D = g.action(
		afuera, Vector3(0, .55, 0), Vector3(.7, 1.15, .7), "caballete", Copy.t("lista.tormenta.cartel_entrar")
	)
	var adentro := Node3D.new()
	add_child(adentro)
	adentro.position = CABALLETE_ADENTRO
	g.box(adentro, Vector3(0, .5, -.02), Vector3(.56, 1.0, .05), "#f1ead4").rotation.x = -.1
	for x in [-.25, .25]:
		g.box(adentro, Vector3(x, .5, .012), Vector3(.045, 1.04, .03), "#6b5038").rotation.x = -.1
	g.fundir(adentro)
	var a_adentro: Area3D = g.action(
		adentro, Vector3(0, .55, .1), Vector3(.7, 1.15, .4), "caballete", Copy.t("lista.tormenta.cartel_sacar")
	)
	caballete = {"afuera": afuera, "adentro": adentro, "cuerpo": cuerpo, "areas": [a_afuera, a_adentro]}
	entrar_caballete(false)


## El cartel caballete, adentro (true) o en la vereda.
func entrar_caballete(adentro: bool):
	caballete.afuera.visible = not adentro
	caballete.adentro.visible = adentro
	caballete.cuerpo.collision_layer = 0 if adentro else 1
	caballete.areas[0].collision_layer = 0 if adentro else 2
	caballete.areas[1].collision_layer = 2 if adentro else 0


func caballete_adentro() -> bool:
	return caballete.adentro.visible
