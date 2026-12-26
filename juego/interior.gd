extends Node3D
const Copy = preload("res://copy.gd")
const Tele = preload("res://tele.gd")
## Muebles del shop. Coordenadas en metros, con el frente de la tienda en -Z.

var g
var _rng := RandomNumberGenerator.new()
var _batches := {}
var _crt: SubViewport
## Las cámaras de seguridad por nombre de nodo, con su vista chica. CAMARAS dice cuál es cuál.
const CAMARAS := {"playon": "CamaraPlaya", "costado": "CamaraCostado"}
var vistas_camara := {}
## La pantalla del monitor y si los aparatos están sin corriente (lo avisa la corriente).
var _pantalla: MeshInstance3D
var sin_red := false
## Hasta dónde ven las cámaras de seguridad: la ruta queda a unos 15 m de la del playón.
const LEJOS_CAMARA := 40.0
## Cuadros por segundo del monitor (una cámara de seguridad de 2006). Cada uno vuelve a dibujar el playón
## entero con la sombra del sol: más que esto es un pico de llamadas de dibujo varias veces por segundo.
const CUADROS_CAMARA := 3.0
## Lo que se apaga con la pantalla del monitor (la luz de encendido y el rótulo de la cámara).
var _led: MeshInstance3D
var _rotulo_cam: Label3D
var cinta_crt
var _senal: ShaderMaterial
var _grabando := false
var _pos_monitor: Vector3
## Hacia dónde da la pantalla: de espaldas no hace falta refrescar la cámara.
var _cara_monitor := Vector3.BACK
var visor: Label3D
var papel: Node3D
var ticket: Area3D
var radio: Node3D
var _elapsed := 0.0
var reloj_hud: Label
var _hora_pintada := ""
var _horario := Node3D.new()
var _minutero := Node3D.new()
## Lugares de la cigarrera y las heladeras que se pueden vaciar uno por uno (mostrador.gd):
## zona, marca, centro del envase y las instancias de los lotes que lo dibujan.
var lugares: Array = []
var _mallas := {}
## El gancho de atrás de la caja con la llave y su tabla de madera (la mueve utileria.gd).
const GANCHO := Vector3(.38, 1.72, 4.93)
var llave_vis: Node3D
## El exhibidor de pilas del mostrador, al lado de los encendedores.
const PILAS := Vector3(.6, 1.014, 2.1)
## Los tres armarios del depósito, contra la pared de la chapa. El tercero es el de Nico (era de Rubén).
## Cada uno: {"puerta", "area", "abierto", "boca"}; «boca» es el centro del hueco, para lo que va adentro.
## Entre la jamba de servicio y el extremo de la estantería.
const ARMARIOS := Vector3(8.03, .05, 2.96)
const ARMARIO_ANCHO := .39
const ARMARIO_FONDO := .45
const ARMARIO_ALTO := 1.8
## La capa de dibujo del depósito (turno.CAPA_DEPOSITO): lo que se mueve ahí adentro la lleva puesta.
const CAPA_DEPOSITO := 18
const CAPA_BANO := 19
const CAPA_GOMERIA := 20
var armarios: Array = []
## El volante del viernes: ya pegado en la columna del surtidor 2 (debajo del calco del candidato) y oculto
## hasta que el día lo muestra con pegar_volante().
const VOLANTE := Vector3(3.0, 1.6, -10.734)
var volante: Node3D


func build(geometry, carga = null) -> void:
	g = geometry
	_rng.seed = 412
	_counter()
	_register()
	_monitor()
	if carga:
		_crt.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_phone()
	_radio()
	_cafe()
	_barra()
	if carga:
		await carga.paso(0.14)
	_drinks()
	if carga:
		await carga.paso(0.15)
	_gondolas()
	if carga:
		await carga.paso(0.16)
	_freezer()
	_cigarrera()
	_gancho()
	_pilas()
	_armarios()
	_posters()
	if carga:
		await carga.paso(0.17)
	await _afiches(carga)
	_reloj_redondo()
	_banderines()
	_finish_batches()
	if carga:
		await carga.paso(0.175)
	g.fundir(self)


func _b(x, y, z, w, h, d, color, solid = false, glow = 0.0, yaw = 0.0) -> MeshInstance3D:
	return g.box(self, Vector3(x, y, z), Vector3(w, h, d), color, solid, glow, yaw)


func _text(txt, x, y, z, width, color = "#fff1cd", yaw = 0.0) -> Label3D:
	return g.label(self, txt, Vector3(x, y, z), width, color, yaw)


func _c(x, y, z, radius, height, color, sides = 8) -> MeshInstance3D:
	return g.cyl(self, Vector3(x, y, z), radius, height, color, sides)


# Las teclas, botellas y golosinas comparten una llamada de dibujo por forma.
func _item(pos: Vector3, size: Vector3, color: String, bottle = false, yaw = 0.0) -> void:
	var id := "bottle" if bottle else "box"
	if not _batches.has(id):
		_batches[id] = []
	var basis := Basis(Vector3.UP, yaw) * Basis.from_scale(size)
	_batches[id].append([Transform3D(basis, pos), Color(color)])


# Las etiquetas impresas también van en lote: un plano o un tubo por producto y la celda
# del atlas en el dato propio de cada instancia.
func _etiqueta(pos: Vector3, tam: Vector2, marca: String, yaw := 0.0, inclinar := 0.0) -> void:
	_lote_etiqueta(
		"etiqueta",
		Transform3D(Basis.from_euler(Vector3(inclinar, yaw, 0)) * Basis.from_scale(Vector3(tam.x, tam.y, 1)), pos),
		marca
	)


func _etiqueta_tubo(pos: Vector3, radio: float, alto: float, marca: String) -> void:
	_lote_etiqueta(
		"tubo", Transform3D(Basis(Vector3.UP, -PI / 2) * Basis.from_scale(Vector3(radio, alto, radio)), pos), marca
	)


func _lote_etiqueta(id: String, t: Transform3D, marca: String) -> void:
	if not _batches.has(id):
		_batches[id] = []
	var r: Rect2 = g.celda(marca)
	_batches[id].append([t, Color(r.position.x, r.position.y, r.size.x, r.size.y)])


func _finish_batches() -> void:
	for key in _batches:
		var mesh: Mesh
		var impreso: bool = key == "etiqueta" or key == "tubo"
		if key == "bottle":
			var tube := CylinderMesh.new()
			tube.height = 1.0
			tube.radial_segments = 8
			tube.rings = 1
			mesh = tube
		elif key == "etiqueta":
			mesh = QuadMesh.new()
		elif key == "tubo":
			mesh = g.tubo()
		else:
			mesh = BoxMesh.new()
		if not impreso:
			var mat := StandardMaterial3D.new()
			mat.vertex_color_use_as_albedo = true
			mat.vertex_color_is_srgb = true
			mat.roughness = 0.89
			mesh.material = mat
		var mult := MultiMesh.new()
		mult.transform_format = MultiMesh.TRANSFORM_3D
		mult.use_colors = not impreso
		mult.use_custom_data = impreso
		mult.mesh = mesh
		mult.instance_count = _batches[key].size()
		for i in mult.instance_count:
			mult.set_instance_transform(i, _batches[key][i][0])
			if impreso:
				mult.set_instance_custom_data(i, _batches[key][i][1])
			else:
				mult.set_instance_color(i, _batches[key][i][1])
		_mallas[key] = mult
		var node := MultiMeshInstance3D.new()
		node.multimesh = mult
		if impreso:
			node.material_override = g.material_atlas()
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
	_batches.clear()


## Formato de cada producto en el estante: tamaño de un envase, cuántos se apilan y cuántos van de costado.
const FORMATO := {
	"exhibidor": {"tam": Vector3(0.135, 0.096, 0.1), "pila": 2, "lado": 1},
	"paquete": {"tam": Vector3(0.135, 0.062, 0.1), "pila": 3, "lado": 1},
	"bolsa": {"tam": Vector3(0.133, 0.235, 0.075), "pila": 1, "lado": 1},
	"yerba": {"tam": Vector3(0.063, 0.19, 0.056), "pila": 1, "lado": 2},
	"botella": {"tam": Vector3(0.102, 0.266, 0.102), "pila": 1, "lado": 1},
	"lata": {"tam": Vector3(0.062, 0.122, 0.066), "pila": 2, "lado": 2},
}
const FORMATO_MARCA := {
	"jorgelin": "exhibidor",
	"guaymayen": "exhibidor",
	"habana": "exhibidor",
	"fantochin": "exhibidor",
	"terrabuzzi": "exhibidor",
	"capitan": "exhibidor",
	"bueldent": "exhibidor",
	"toplain": "exhibidor",
	"mogol": "exhibidor",
	"roquetas": "exhibidor",
	"sugus": "exhibidor",
	"buter": "exhibidor",
	"jols": "exhibidor",
	"bazuca": "exhibidor",
	"tota": "exhibidor",
	"rodesio": "exhibidor",
	"bon_y_bon": "exhibidor",
	"mantequel": "exhibidor",
	"oreco": "paquete",
	"pepitas": "paquete",
	"rumbita": "paquete",
	"sonrisitas": "paquete",
	"criolladas": "paquete",
	"expres": "paquete",
	"traviatta": "paquete",
	"don_saturno": "paquete",
	"leis": "bolsa",
	"pejuamar": "bolsa",
	"cuatro_d": "bolsa",
	"chitos": "bolsa",
	"palitroques": "bolsa",
	"mani": "bolsa",
	"taragua": "yerba",
	"playerito": "yerba",
	"reunion": "yerba",
	"la_merce": "yerba",
	"mate_cocido": "yerba",
	"elaion": "yerba",
	"termidol": "yerba",
}
## Tapita de cada botella de la heladera.
const TAPA := {
	"cola_coca": "#c8141c",
	"esprait": "#1f8a46",
	"fanti": "#f07f15",
	"siete_op": "#1b8a3c",
	"toritos": "#e8c53a",
	"manaus": "#c4161c",
	"livite": "#e85a8a",
	"cepita": "#3fae3f",
	"villavicenzo": "#2a5fa8",
	"villa_norte": "#3aa0d8",
	"gatorrey": "#f47a20",
	"kilmes": "#c9a24a",
	"brama": "#c9a24a",
	"fernet": "#1a1a1a"
}


## Piezas de un lugar de estante: cajas de color y etiquetas. `base` es el centro del lugar
## apoyado en el estante y `cara` hacia dónde mira el frente (+1 o -1 en Z).
## Lo usan los lotes de la góndola y, pieza por pieza, la reposición de tareas.gd.
func piezas(marca: String, base: Vector3, cara: float, azar: RandomNumberGenerator) -> Array:
	var lista := []
	var esp: Dictionary = FORMATO[FORMATO_MARCA.get(marca, "botella") if not marca.begins_with("lata_") else "lata"]
	var tam: Vector3 = esp.tam
	var color: String = g.marca(marca).color
	var giro := 0.0 if cara > 0 else PI
	for l in esp.lado:
		var dx: float = (l - (esp.lado - 1) / 2.0) * (tam.x + 0.008)
		var y := base.y
		for k in esp.pila:
			var yaw := azar.randf_range(-0.05, 0.05)
			var c := (
				base
				+ Vector3(dx + azar.randf_range(-0.006, 0.006), y - base.y + tam.y / 2, azar.randf_range(-0.008, 0.008))
			)
			var frente := Basis(Vector3.UP, yaw) * Vector3(0, 0, cara * (tam.z / 2 + 0.002))
			lista.append(["caja", c, tam, color, yaw])
			lista.append(["etiqueta", c + frente, Vector2(tam.x * 0.97, tam.y * 0.96), marca, yaw + giro])
			y += tam.y + 0.002
	return lista


## Una botella o lata de la heladera, parada sobre `base`.
func piezas_botella(marca: String, base: Vector3) -> Array:
	var color: String = g.marca(marca).color
	if marca.begins_with("lata_"):
		var lista := []
		for l in 2:
			for k in 2:
				var c := base + Vector3((l - 0.5) * 0.058, 0.062 + k * 0.124, 0)
				lista.append(["cilindro", c, 0.029, 0.122, color])
				lista.append(["tubo", c, 0.0295, 0.118, marca])
				lista.append(["cilindro", c + Vector3(0, 0.062, 0), 0.026, 0.004, "#c9cbc8"])
		return lista
	return [
		["cilindro", base + Vector3(0, 0.149, 0), 0.051, 0.266, color],
		["tubo", base + Vector3(0, 0.155, 0), 0.0525, 0.111, marca],
		["cilindro", base + Vector3(0, 0.313, 0), 0.023, 0.063, color],
		["cilindro", base + Vector3(0, 0.346, 0), 0.0275, 0.025, TAPA.get(marca, "#d8d2c2")]
	]


const LOTE := {"caja": "box", "etiqueta": "etiqueta", "cilindro": "bottle", "tubo": "tubo"}


## Como _poner, pero anota qué instancias de cada lote son de este lugar para poder vaciarlo.
func _lugar(zona: String, marca: String, centro: Vector3, lista: Array) -> void:
	var piezas := []
	for p in lista:
		var lote: String = LOTE[p[0]]
		piezas.append([lote, _batches[lote].size() if _batches.has(lote) else 0])
		_poner([p])
	for pieza in piezas:
		pieza.append(_batches[pieza[0]][pieza[1]][0])
	lugares.append({"zona": zona, "marca": marca, "pos": centro, "piezas": piezas, "lleno": true})


## Muestra u oculta lo que dibuja un lugar. Oculto, cada instancia queda chiquita y bajo el piso.
func ver_lugar(i: int, ver: bool) -> void:
	var l: Dictionary = lugares[i]
	l.lleno = ver
	for pieza in l.piezas:
		var t: Transform3D = pieza[2]
		if not ver:
			t = Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), t.origin + Vector3.DOWN * 30.0)
		_mallas[pieza[0]].set_instance_transform(pieza[1], t)


func _poner(lista: Array) -> void:
	for p in lista:
		match p[0]:
			"caja":
				_item(p[1], p[2], p[3], false, p[4])
			"etiqueta":
				_etiqueta(p[1], p[2], p[3], p[4])
			"cilindro":
				_item(p[1], Vector3(p[2] * 2, p[3], p[2] * 2), p[4], true)
			"tubo":
				_etiqueta_tubo(p[1], p[2], p[3], p[4])


## Las mismas piezas como nodos sueltos dentro de `padre` (para lo que aparece al reponer).
func armar(padre: Node3D, lista: Array) -> void:
	for p in lista:
		match p[0]:
			"caja":
				g.box(padre, p[1], p[2], p[3], false, 0.0, p[4])
			"etiqueta":
				g.etiqueta(padre, p[1], p[2], p[3], p[4])
			"cilindro":
				g.cyl(padre, p[1], p[2], p[3], p[4], 8)
			"tubo":
				g.etiqueta_tubo(padre, p[1], p[2], p[3], p[4])


func _laminate() -> StandardMaterial3D:
	# Formica marcada, con aros de café en el lado de la cafetera.
	var image := Image.create(512, 96, false, Image.FORMAT_RGB8)
	var rings := [Vector2(54, 68), Vector2(76, 51), Vector2(340, 50)]
	for y in 96:
		var streak := _rng.randf_range(-0.016, 0.016)
		for x in 512:
			var grain := streak + _rng.randf_range(-0.048, 0.048)
			grain += sin(y * 0.54 + sin(x * 0.07)) * 0.017
			for center in rings:
				var dist := Vector2(x, y).distance_to(center)
				if absf(dist - 7.0) < 0.86 and _rng.randf() < 0.78:
					grain -= 0.10
			image.set_pixel(x, y, Color(0.61 + grain, 0.51 + grain, 0.41 + grain))
	image.generate_mipmaps()
	var material := StandardMaterial3D.new()
	material.albedo_texture = ImageTexture.create_from_image(image)
	material.roughness = 0.82
	return material


## Mostrador: de punta a punta en X. Más corto que antes del lado de las góndolas: la cafetera pasó a su
## estación y el monitor a la pared, y entre la punta y la pared oeste queda un paso de casi dos metros.
const MOSTRADOR_X := Vector2(-2.98, 1.535)
## Puertas de los cajones del lado de Nico (utileria.gd les pone un área a cada una).
const CAJONES := 6


## Centro en X de la puerta de cajón n, del lado de Nico.
func cajon_x(n: int) -> float:
	return MOSTRADOR_X.x + (MOSTRADOR_X.y - MOSTRADOR_X.x) / CAJONES * (n + .5)


## Centro del exhibidor de golosinas sobre la tapa del mostrador (utileria.gd ut_golosinas).
const GOLOSINAS := Vector3(.16, 1.07, 2.074)


func _counter() -> void:
	var cx := (MOSTRADOR_X.x + MOSTRADOR_X.y) * .5
	var largo := MOSTRADOR_X.y - MOSTRADOR_X.x
	_b(cx, 0.49, 2.43, largo, 0.98, 0.96, "#70412b", true)
	# La tapa laminada también es sólida: sin ella lo apoyado se hundía cuatro centímetros en la fórmica.
	_b(cx, 0.98, 2.43, largo + .14, 0.068, 1.0, "#9e8465", true).material_override = _laminate()
	_b(cx, 0.939, 2.43, largo + .1, 0.036, 0.985, "#432c22")
	_b(cx, 0.078, 2.43, largo + .05, 0.145, 0.984, "#392925")
	var paso := largo / CAJONES
	for k in CAJONES:
		var x := cajon_x(k)
		_b(x, 0.55, 2.919, paso - .04, 0.72, 0.016, "#84523b")
		_b(x, 0.82, 2.945, 0.22, 0.026, 0.042, "#ac9d84")
		_b(x, 0.52, 1.939, paso - .04, 0.72, 0.018, "#905536")
	# Frente visto por el cliente.
	_b(-0.45, 0.62, 1.918, 1.62, 0.32, 0.014, "#224858")
	_text(Copy.t("cartel.caja_efectivo"), -0.45, 0.62, 1.905, 1.42, "#ffe9a5", PI)
	# Exhibidor de golosinas, más corto y corrido hacia la caja: tiras de pastillas y obleas, con la marca
	# impresa arriba. Deja libre el tramo del fijo, donde queda el sobre de las fotos, y no lo tapa desde la
	# puerta.
	_b(GOLOSINAS.x, 1.07, GOLOSINAS.z, 0.6, 0.115, 0.252, "#782e20")
	var tiras := [
		"tira_bueldent",
		"tira_toplain",
		"tira_jols",
		"tira_sugus",
		"tira_buter",
		"tira_tota",
		"tira_rodesio",
		"tira_mogol"
	]
	for j in 9:
		var x := GOLOSINAS.x - 0.252 + j * 0.063
		var tira: String = tiras[(j * 3) % tiras.size()]
		_item(Vector3(x, 1.149, 2.07), Vector3(0.051, 0.057, 0.205), g.marca(tira).color)
		_etiqueta(Vector3(x, 1.1785, 2.07), Vector2(0.049, 0.2), tira, 0.0, -PI / 2)
	_arbolitos()
	for i in 5:
		_c(0.014 + 0.044 * i, 1.017, 2.657 + _rng.randf_range(-0.075, 0.08), 0.023, 0.009, "#b99455", 10)


## La registradora, más chica que la de antes. Se achica desde el canto de atrás, donde sale el cajón
## (mostrador.gd CAJON): el cajón y su ranura quedan donde estaban.
const CAJA_PIVOTE := Vector3(-0.42, 1.0125, 2.79)
const CAJA_ESCALA := .86


func _rp(x: float, y: float, z: float) -> Vector3:
	return CAJA_PIVOTE + (Vector3(x, y, z) - CAJA_PIVOTE) * CAJA_ESCALA


func _rb(x, y, z, w, h, d, color, solid = false) -> MeshInstance3D:
	return g.box(self, _rp(x, y, z), Vector3(w, h, d) * CAJA_ESCALA, color, solid)


# Los aparatos del mostrador son sólidos: lo que se revolea rebota y no queda escondido adentro
# (la bombilla se perdía metida en la base del teléfono).
func _register() -> void:
	_rb(-0.53, 1.09, 2.44, 0.82, 0.155, 0.695, "#bfaf8f", true)
	# Ranura del cajón: va a la medida del cajón, sin achicar.
	_b(-0.42, 1.095, 2.79, 0.515, 0.104, 0.018, "#453f33")
	_b(-0.42, 1.095, 2.802, 0.505, 0.081, 0.016, "#928770")
	_rb(-0.53, 1.226, 2.31, 0.78, 0.182, 0.37, "#d7c8a4", true)
	_rb(-0.53, 1.359, 2.238, 0.72, 0.223, 0.26, "#ccb88e", true)
	_rb(-0.47, 1.371, 2.373, 0.484, 0.142, 0.023, "#172119")
	# El ancho sale del importe más largo; el ticket y el surtidor lo dicen en pesos de 2006.
	visor = g.label(self, "30,00", _rp(-0.43, 1.374, 2.389), 0.36 * CAJA_ESCALA, "#adfc58")
	visor.shaded = false
	_rb(-0.441, 1.208, 2.6, 0.535, 0.04, 0.327, "#544c39").rotation.x = 0.31
	for j in 5:
		for i in 8:
			var col := "#d4c098"
			if i < 3:
				col = "#3b3731"
			if i == 7:
				col = "#b73720"
			_item(
				_rp(-0.656 + i * 0.062, 1.278 - j * 0.0177, 2.494 + j * 0.055),
				Vector3(0.053, 0.035, 0.047) * CAJA_ESCALA,
				col
			)
	_rb(-0.83, 1.304, 2.476, 0.163, 0.042, 0.052, "#483e2b")
	papel = Node3D.new()
	add_child(papel)
	var s := CAJA_ESCALA
	g.box(papel, _rp(-0.83, 1.252, 2.652), Vector3(0.168, 0.008, 0.359) * s, "#fff1d2").rotation.x = 0.36
	g.box(papel, _rp(-0.83, 1.075, 2.821), Vector3(0.168, 0.258, 0.005) * s, "#f2e7c5")
	for i in 6:
		g.box(papel, _rp(-0.83, 1.173 - i * 0.02, 2.826), Vector3(0.1 if i % 3 else 0.063, 0.006, 0.003) * s, "#776756")
	g.box(papel, _rp(-0.83, 0.96, 2.826), Vector3(0.126, 0.018, 0.004) * s, "#96351b")
	g.action(
		self, _rp(-0.482, 1.266, 2.522), Vector3(0.467, 0.396, 0.56) * s, "caja", Copy.t("mundo.accion.revisar_caja")
	)
	ticket = g.action(
		self, _rp(-0.84, 1.21, 2.72), Vector3(0.258, 0.455, 0.362) * s, "ticket", Copy.t("mundo.accion.leer_ticket")
	)


## Monitor de la cámara del playón, en una ménsula de la pared de atrás, detrás de la caja: mira a quien
## atiende y deja libre el mostrador. Las piezas se arman como si la pantalla diera a +Z local; el estante
## gira la base para que dé al salón.
const MONITOR := Vector3(-0.35, 1.4, 4.655)


func _monitor() -> void:
	# Estante de chapa y dos escuadras atornilladas a la pared.
	_b(MONITOR.x, MONITOR.y - .02, MONITOR.z, 0.82, 0.04, 0.54, "#3b3d3c", true)
	for lado in [-1, 1]:
		var x: float = MONITOR.x + lado * .33
		_b(x, MONITOR.y - .2, 4.905, 0.035, 0.34, 0.026, "#2f3130")
		var tirante := _b(x, MONITOR.y - .17, 4.74, 0.028, 0.026, 0.34, "#2f3130")
		tirante.rotation.x = -.72
	var base := Node3D.new()
	base.name = "Monitor"
	add_child(base)
	base.position = MONITOR
	base.rotation.y = PI
	g.box(base, Vector3(0, .3155, 0), Vector3(0.724, 0.58, 0.516), "#302f30", true)
	g.box(base, Vector3(0, .0235, 0), Vector3(0.611, 0.047, 0.471), "#19191a", true)
	g.box(base, Vector3(0, .3425, .265), Vector3(0.632, 0.45, 0.033), "#171b1b")
	_led = g.box(base, Vector3(.3, .0735, .268), Vector3(0.031, 0.019, 0.013), "#81de47", false, 0.7)
	for i in 5:
		g.box(base, Vector3(.066 + i * 0.041, .0715, .264), Vector3(0.027, 0.028, 0.024), "#57554e")
	g.label(base, Copy.t("cartel.texvision"), Vector3(-.212, .0725, .267), 0.172)
	for i in 8:
		g.box(base, Vector3(.367, .3565, -.105 + i * 0.029), Vector3(0.011, 0.21, 0.014), "#191b1b")
	var screen: MeshInstance3D = g.box(base, Vector3(0, .3425, .287), Vector3(0.562, 0.412, 0.013), "#678482")
	_connect_feed(screen)
	g.action(
		base, Vector3(0, .3445, .259), Vector3(0.725, 0.583, 0.147), "monitor", Copy.t("mundo.accion.mirar_monitor")
	)


func _phone() -> void:
	_b(1.18, 1.06, 2.54, 0.366, 0.09, 0.317, "#a59a85", true)
	_b(1.088, 1.168, 2.537, 0.056, 0.045, 0.279, "#424037")
	for z in [2.404, 2.67]:
		_b(1.088, 1.14, z, 0.084, 0.075, 0.093, "#43413c")
	for j in 4:
		for i in 3:
			_item(Vector3(1.182 + i * 0.045, 1.112, 2.514 + j * 0.042), Vector3(0.037, 0.017, 0.029), "#474641")
	for i in 25:
		_item(Vector3(0.985 + 0.023 * sin(i * 2.4), 1.03, 2.407 + i * 0.009), Vector3(0.031, 0.014, 0.009), "#393633")
	g.action(self, Vector3(1.18, 1.15, 2.54), Vector3(0.41, 0.274, 0.357), "fijo", Copy.t("mundo.accion.levantar_tubo"))


## Estación de café donde estaba la mesa de ofertas, contra la pared este y debajo del afiche de la promo.
## Mueble con la máquina de café al paso, los vasitos y el azúcar; en la otra mitad quedan las golosinas
## sueltas de la oferta (objetos.gd OFERTA). La máquina se arma como si mirara a +Z local.
const ESTACION := Vector3(4.61, 0, .35)
const CAFETERA := Vector3(4.745, .93, .72)


## De coordenadas de la máquina (la boca a +Z) al mundo: la base gira para dar al salón.
func en_cafetera(p: Vector3) -> Vector3:
	return CAFETERA + Basis(Vector3.UP, -PI / 2) * p


func _cafe() -> void:
	var e := ESTACION
	_b(e.x + .015, 0.43, e.z, 0.5, 0.86, 1.6, "#5b4636", true)
	_b(e.x, 0.895, e.z, 0.58, 0.07, 1.66, "#c9bc9c", true).material_override = _laminate()
	_b(e.x + .015, 0.07, e.z, 0.54, 0.14, 1.64, "#2b211b")
	for k in 3:
		var z: float = e.z - .54 + k * .54
		_b(e.x - .2365, 0.47, z, 0.012, 0.6, 0.5, "#6b5240")
		_b(e.x - .247, 0.66, z + .2, 0.012, 0.1, 0.022, "#b8ad94")
	# La tira de la oferta, del lado de las golosinas.
	_b(e.x - .276, 0.775, e.z - .4, 0.026, 0.147, 0.72, "#a2331a")
	_text(Copy.t("cartel.oferta"), e.x - .293, 0.78, e.z - .4, 0.47, "#ffe9a5", -PI / 2)
	var base := Node3D.new()
	base.name = "Cafetera"
	add_child(base)
	base.position = CAFETERA
	base.rotation.y = -PI / 2
	g.box(base, Vector3(0, .3475, 0), Vector3(0.67, 0.695, 0.338), "#753628", true)
	g.box(base, Vector3(0, .5945, .198), Vector3(0.686, 0.219, 0.209), "#9d291b")
	g.label(base, Copy.t("cartel.cafe_paso"), Vector3(0, .5975, .309), 0.573)
	g.box(base, Vector3(0, .0505, .288), Vector3(0.636, 0.1, 0.332), "#34322e", true)
	g.box(base, Vector3(0, .2985, .183), Vector3(0.564, 0.356, 0.044), "#383535")
	for x in [-.15, .14]:
		g.cyl(base, Vector3(x, .4465, .312), 0.036, 0.09, "#b8b6aa")
		g.cyl(base, Vector3(x, .1805, .312), 0.068, 0.157, "#e7d8b4")
		g.cyl(base, Vector3(x, .2595, .312), 0.064, 0.003, "#523325")
	g.action(base, Vector3(0, .3475, .237), Vector3(0.7, 0.689, 0.326), "cafe", Copy.t("mundo.accion.preparar_cafe"))
	# Vasitos apilados boca abajo y la azucarera de lata, entre la máquina y las golosinas.
	for i in 6:
		_c(e.x + .12, 0.93 + .012 + i * .016, e.z - .05, 0.038 - i * .0005, 0.014, "#efe9dc", 10)
	_c(e.x + .12, 1.035, e.z - .05, 0.04, 0.004, "#d9d2c2", 10)
	_c(e.x + .12, 0.93 + .055, e.z - .2, 0.045, 0.11, "#a7aaa6", 10)
	_c(e.x + .12, 1.045, e.z - .2, 0.047, 0.01, "#5e605d", 10)


## Barra corta contra el vidrio, entre la ventanilla y el freezer: el café se toma mirando el playón. La tapa
## queda por debajo de la franja amarilla del paño, y a la derecha se pasa al rincón de atrás del freezer.
const BARRA := Vector3(2.68, 1.0, -3.75)
const BARRA_TAM := Vector3(.92, .04, .3)
## Pie de cada banqueta y alto del asiento. Son asientos de descanso.gd.
const BANQUETAS := [Vector3(2.43, 0, -3.45), Vector3(2.84, 0, -3.45)]
const BANQUETA_ALTO := .73


func _barra() -> void:
	var b := BARRA
	var t := BARRA_TAM
	# Dos tablas de madera con la junta a la vista y un canto oscuro del lado de las banquetas.
	var tabla := (t.z - .008) * .5
	for lado in [-1, 1]:
		_b(b.x, b.y, b.z + lado * (tabla + .008) * .5, t.x, t.y, tabla, "#8d5b36" if lado > 0 else "#7f5030", true)
	_b(b.x, b.y - .004, b.z + t.z * .5 + .005, t.x - .012, .026, .012, "#4a2f1e")
	_b(b.x, b.y - .035, b.z, t.x - .1, .03, t.z - .08, "#5a3a25")
	# Dos marcos de hierro, con su refuerzo, y el caño para apoyar los pies.
	var alto := b.y - t.y * .5
	for lado in [-1, 1]:
		var x: float = b.x + lado * (t.x * .5 - .06)
		for z in [-.1, .1]:
			_b(x, alto * .5, b.z + z, .032, alto, .032, "#2c3134", true)
		_b(x, .025, b.z, .028, .03, .168, "#2c3134")
		_b(x, .62, b.z, .024, .024, .168, "#2c3134")
	_c(b.x, .22, b.z + .1, .014, t.x - .152, "#a7aaa6", 10).rotation.z = PI / 2
	var pies := StaticBody3D.new()
	add_child(pies)
	pies.position = Vector3(b.x, .22, b.z + .1)
	g.shape(pies, Vector3(t.x - .152, .028, .028))
	# Servilletero, azucarera de vidrio con tapa de lata y un cenicero.
	var y := b.y + t.y * .5
	_b(b.x, y + .05, b.z - .06, .11, .1, .06, "#a5aeb1")
	_b(b.x, y + .055, b.z - .06, .094, .104, .038, "#efece2")
	_c(b.x + .13, y + .045, b.z - .06, .03, .09, "#e4e6df", 10)
	_c(b.x + .13, y + .097, b.z - .06, .031, .014, "#8d9294", 10)
	_c(b.x - .14, y + .012, b.z - .05, .05, .024, "#6d4a2c", 10)
	_c(b.x - .14, y + .0245, b.z - .05, .04, .003, "#3a3631", 10)
	for p in BANQUETAS:
		_c(p.x, .012, p.z, .16, .024, "#8b9294", 14)
		_c(p.x, .35, p.z, .02, .66, "#a7aaa6", 8)
		_c(p.x, .27, p.z, .115, .012, "#8b9294", 14)
		_c(p.x, BANQUETA_ALTO - .053, p.z, .157, .022, "#b3b7b5", 14)
		_c(p.x, BANQUETA_ALTO - .021, p.z, .162, .042, "#8f2f28", 14)
		var cuerpo := StaticBody3D.new()
		add_child(cuerpo)
		cuerpo.position = Vector3(p.x, BANQUETA_ALTO * .5, p.z)
		g.shape(cuerpo, Vector3(.28, BANQUETA_ALTO, .28))


func _radio() -> void:
	_b(-2.47, 1.172, 2.442, 0.535, 0.314, 0.18, "#383434", true)
	_b(-2.57, 1.176, 2.538, 0.255, 0.244, 0.026, "#242524")
	for i in 11:
		_b(-2.572, 1.069 + 0.021 * i, 2.556, 0.241, 0.005, 0.014, "#5c5753")
	_c(-2.715, 1.52, 2.409, 0.005, 0.47, "#8d8b80").rotation.z = 0.19
	# El dial, las perillas y las estaciones están en radio.gd.
	radio = preload("res://radio.gd").new()
	radio.position = Vector3(-2.47, 1.19, 2.54)
	add_child(radio)
	radio.build(g)


## Heladeras: filas de abajo (j = 0) hacia arriba. Cada fila tiene tres marcas de a tres lugares.
const HELADERAS := [
	[
		["lata_spid", "lata_kilmes", "lata_cola"],
		["gatorrey", "cepita", "toritos"],
		["villavicenzo", "villa_norte", "livite"],
		["kilmes", "brama", "kilmes"]
	],
	[
		["lata_cola", "lata_fanti", "lata_esprait"],
		["toritos", "manaus", "cola_coca"],
		["cola_coca", "cola_coca", "manaus"],
		["esprait", "fanti", "siete_op"]
	],
]


func _drinks() -> void:
	var n := 0
	for x in [-4.24, -3.07]:
		_b(x, 1.125, -3.396, 1.16, 2.25, 0.728, "#242b2b", true)
		_b(x, 1.074, -3.023, 1.077, 1.757, 0.024, "#142735")
		_b(x, 2.069, -2.931, 1.093, 0.264, 0.241, "#b0211c", false, 0.34)
		_text(Copy.t("cartel.bien_fria"), x, 2.071, -2.797, 0.876)
		for side in [-1, 1]:
			_b(x + 0.549 * side, 1.067, -2.94, 0.044, 1.76, 0.266, "#465356")
			_b(x + 0.519 * side, 1.067, -2.835, 0.019, 1.686, 0.033, "#c3ffff", false, 1.4)
		_b(x, 0.102, -2.96, 1.126, 0.20, 0.321, "#393e40")
		for j in 4:
			var y := 0.237 + 0.413 * j
			_b(x, y, -2.934, 1.041, 0.035, 0.24, "#8b9998")
			for i in 8:
				if i == 3 and j == 2:
					continue
				# Hueco que la lista del turno manda a reponer (tareas.gd).
				if x > -3.5 and j == 1 and i >= 5 and i <= 7:
					continue
				var px: float = x - 0.424 + i * 0.12
				var marca: String = HELADERAS[n][j][floori(i / 3.0)]
				var envase := piezas_botella(marca, Vector3(px, y, -2.921))
				# Cada botella, y cada lata de la pila, se saca por separado.
				var paso := 3 if marca.begins_with("lata_") else 4
				for k in range(0, envase.size(), paso):
					_lugar("heladera" + str(n), marca, envase[k][1], envase.slice(k, k + paso))
				_item(Vector3(px, y + 0.03, -2.808), Vector3(0.067, 0.027, 0.006), "#f1ebcf")
		g.light(self, Vector3(x, 1.289, -2.417), "#a8daff", 0.58, 1.93)
		n += 1


## Góndolas: por cada una (z) y cada cara, filas de abajo (j = 0) hacia arriba con cinco marcas
## de a tres lugares. Los huecos de reposición tienen la misma marca que sale de la caja.
const GONDOLAS := {
	"-1.401/-1":
	[
		# Mira a las heladeras: almacén abajo, galletitas dulces y snacks arriba.
		["taragua", "playerito", "reunion", "la_merce", "mate_cocido"],
		["oreco", "pepitas", "rumbita", "sonrisitas", "oreco"],
		["mani", "leis", "pejuamar", "cuatro_d", "chitos"],
		["leis", "pejuamar", "cuatro_d", "chitos", "palitroques"]
	],
	"-1.401/1":
	[
		# Pasillo del medio, lado galletitas (hueco de Criolladas en la fila 2).
		["playerito", "taragua", "la_merce", "reunion", "mate_cocido"],
		["pepitas", "sonrisitas", "rumbita", "oreco", "pepitas"],
		["criolladas", "expres", "traviatta", "criolladas", "don_saturno"],
		["traviatta", "expres", "don_saturno", "criolladas", "traviatta"]
	],
	"0.392/-1":
	[
		# Pasillo del medio, lado alfajores (hueco de Jorgelín en la fila 1).
		["roquetas", "mogol", "sugus", "buter", "jols"],
		["guaymayen", "fantochin", "terrabuzzi", "jorgelin", "jorgelin"],
		["guaymayen", "jorgelin", "fantochin", "capitan", "guaymayen"],
		["habana", "terrabuzzi", "capitan", "fantochin", "habana"]
	],
	"0.392/1":
	[
		# Mira al mostrador: lo del auto abajo, golosinas y chocolates arriba.
		["elaion", "elaion", "termidol", "termidol", "elaion"],
		["leis", "pejuamar", "cuatro_d", "chitos", "mani"],
		["bueldent", "toplain", "mogol", "roquetas", "bazuca"],
		["tota", "rodesio", "bon_y_bon", "mantequel", "tota"]
	],
}

## Góndolas bajas y angostas: panel del medio, cuatro estantes por cara y la mercadería adentro del
## estante, no colgando del borde. GONDOLA_X es el centro del largo; la cabecera da al pasillo de la puerta.
## Del lado oeste quedan 1,42 m hasta la pared: se da la vuelta sin rozar.
const GONDOLA_X := -2.34
const GONDOLA_LARGO := 2.34
const GONDOLA_ALTO := 1.25
## Fondo total (las dos caras y el panel) y alto del eje de cada estante (de abajo hacia arriba).
const GONDOLA_FONDO := .54
const GONDOLA_ESTANTES := [.1, .4, .7, 1.0]
const GONDOLA_ESPESOR := .03
## Paso entre los quince lugares de un estante y distancia del centro del envase al eje de la góndola.
const GONDOLA_PASO := .15
const GONDOLA_ADENTRO := .165
## Punta de góndola (cabecera) que da al pasillo de la puerta: espesor, alto y fondo.
const CABECERA := .1
const FRENTE_GONDOLA := GONDOLA_X + GONDOLA_LARGO * .5 + CABECERA
const CABECERA_ALTO := 1.42
const CABECERA_FONDO := .56


## Base de un lugar de góndola (centro del envase apoyado en el estante): lugar i (0 a 14), estante j,
## eje z de la góndola y cara (+1 o -1). Lo usan los lotes de acá y la reposición de tareas.gd.
static func lugar_gondola(i: int, j: int, z: float, cara: float) -> Vector3:
	var x := GONDOLA_X - GONDOLA_PASO * 7.0 + i * GONDOLA_PASO
	return Vector3(x, GONDOLA_ESTANTES[j] + GONDOLA_ESPESOR * .5, z + cara * GONDOLA_ADENTRO)


func _gondolas() -> void:
	var largo := GONDOLA_LARGO
	var fondo := GONDOLA_FONDO
	var punta := GONDOLA_X + largo * .5
	for z in [-1.401, 0.392]:
		# Una sola caja de colisión para todo el mueble: lo que se revolea rebota en el frente.
		var cuerpo := StaticBody3D.new()
		add_child(cuerpo)
		cuerpo.position = Vector3(GONDOLA_X, GONDOLA_ALTO * .5, z)
		g.shape(cuerpo, Vector3(largo, GONDOLA_ALTO, fondo))
		# Zócalo, panel perforado del medio y los dos laterales.
		_b(GONDOLA_X, 0.045, z, largo - .02, 0.09, fondo - .04, "#2f2822")
		_b(GONDOLA_X, GONDOLA_ALTO * .5 + .01, z, largo - .04, GONDOLA_ALTO - .04, 0.04, "#5d5246")
		for lado in [-1, 1]:
			_b(GONDOLA_X + lado * (largo * .5 - .0125), GONDOLA_ALTO * .5, z, 0.025, GONDOLA_ALTO, fondo, "#473d31")
		_b(GONDOLA_X, GONDOLA_ALTO - .012, z, largo - .035, 0.024, 0.12, "#473d31")
		for j in 4:
			var y: float = GONDOLA_ESTANTES[j]
			# Los estantes terminan adentro de los laterales, no en su misma cara.
			_b(GONDOLA_X, y, z, largo - .045, GONDOLA_ESPESOR, fondo - .012, "#af9666")
			for face in [-1, 1]:
				var borde: float = z + face * (fondo * .5 - .001)
				# Cenefa de precios en el canto del estante.
				_b(GONDOLA_X, y - .004, borde, largo - .042, 0.042, 0.008, "#d8cfa8")
				var fila: Array = GONDOLAS["%s/%d" % [str(z), face]][j]
				for i in 15:
					var base := lugar_gondola(i, j, z, face)
					if i % 3 == 1:
						_item(Vector3(base.x, y - .004, borde + face * .007), Vector3(0.1, 0.032, 0.006), "#ffcc55")
						_item(Vector3(base.x, y - .004, borde + face * .0125), Vector3(0.062, 0.01, 0.003), "#362612")
					if i == 4 and j == 3:
						continue
					# Los dos estantes que la lista del turno manda a reponer (tareas.gd) arrancan vacíos.
					if (z > 0 and face == -1 and j == 1) or (z < 0 and face == 1 and j == 2):
						continue
					_poner(piezas(fila[floori(i / 3.0)], base, face, _rng))
		# Punta de góndola: más ancha que los estantes y con el copete de la oferta arriba. Tapa la vista a lo
		# largo del pasillo desde la punta del mostrador (desvio_asedio.gd: agachado entre las góndolas, el
		# hombre no lo ve).
		var cara := punta + CABECERA - .005
		_b(cara - CABECERA * .5, CABECERA_ALTO * .5, z, CABECERA, CABECERA_ALTO, CABECERA_FONDO, "#966637", true)
		# Cada cabecera con su oferta: la misma promo dos veces delata el decorado.
		var cartel: Array = (
			[Copy.t("cartel.papas_2_x"), "#b3391a", "#ffecae"]
			if z > 0
			else [Copy.t("cartel.galletitas_3_x"), "#1f5a96", "#fff4d6"]
		)
		_b(cara + .0105, 0.8, z, 0.021, 0.56, 0.5, cartel[1])
		_text(cartel[0], cara + .0305, 0.815, z, 0.44, cartel[2], PI / 2)
	# El cartel deja libre la esquina de la izquierda: ahí va la repisa de la tele (tele.gd).
	_b(-3.3475, 2.565, -3.69, 1.8, 0.423, 0.05, "#efb94c")
	_text(Copy.t("cartel.alfajores_2_x"), -3.3475, 2.57, -3.656, 1.6, "#9d2414")


func _freezer() -> void:
	_b(4.286, 0.512, -1.997, 1.168, 1.024, 2.452, "#a4aca4", true)
	_b(4.286, 0.124, -1.997, 1.18, 0.195, 2.461, "#2e475b")
	# El marco y las tapas de vidrio son sólidos: lo que se deja arriba (las botellas) no queda adentro.
	_b(4.286, 1.052, -1.997, 1.211, 0.076, 2.49, "#304d64", true)
	for z in [-2.585, -1.403]:
		_b(4.286, 1.095, z, 1.021, 0.029, 1.109, "#547984", true)
		_b(4.289, 1.131, z, 0.345, 0.039, 0.069, "#adc2ba")
	_b(3.693, 0.663, -1.997, 0.031, 0.424, 2.46, "#275477")
	_etiqueta(Vector3(3.674, 0.663, -1.997), Vector2(1.2, 0.4), "frigorin", -PI / 2)
	_b(4.286, 0.663, -0.758, 1.161, 0.424, 0.046, "#275477")
	_etiqueta(Vector3(4.286, 0.663, -0.732), Vector2(1.11, 0.37), "frigorin")


## Cigarrera colgada en la pared de atrás de la caja, con el fernet arriba.
func _cigarrera() -> void:
	var x0 := -1.33
	var z := 4.83
	_b(x0, 1.72, 4.905, 0.88, 0.88, 0.024, "#3a2a20")
	for lado in [-1, 1]:
		_b(x0 + lado * 0.43, 1.72, z, 0.024, 0.88, 0.17, "#5a4030")
	_b(x0, 2.17, z, 0.9, 0.03, 0.18, "#5a4030")
	_b(x0, 1.27, z, 0.9, 0.03, 0.18, "#5a4030")
	_b(x0, 2.12, 4.738, 0.88, 0.075, 0.012, "#b0211c")
	_text(Copy.t("cartel.cigarrillos"), x0, 2.12, 4.73, 0.4, "#fff1cd", PI)
	var atados := ["marlbro", "marlbro", "norris", "locky", "yoqui", "derbi", "marlbro"]
	for f in 5:
		var y := 1.3 + f * 0.155
		_b(x0, y, z, 0.84, 0.012, 0.16, "#7a5a40")
		for c in 12:
			var marca: String = atados[floori(c / 2.0 + f) % atados.size()]
			var px := x0 - 0.3575 + c * 0.065
			_lugar(
				"cigarrera",
				marca,
				Vector3(px, y + 0.05, z - 0.02),
				[
					["caja", Vector3(px, y + 0.05, z - 0.02), Vector3(0.055, 0.088, 0.023), g.marca(marca).color, 0.0],
					["etiqueta", Vector3(px, y + 0.05, z - 0.0325), Vector2(0.054, 0.087), marca, PI]
				]
			)
		_b(x0, y + 0.012, z - 0.0795, 0.84, 0.022, 0.006, "#d8cfa8")
	_b(x0, 1.215, 4.77, 0.84, 0.07, 0.006, "#f2ecd8")
	_text(Copy.t("cartel.fumar_perjudicial_para"), x0, 1.215, 4.765, 0.78, "#2a2018", PI)
	# El fernet va arriba, lejos del alcance del cliente.
	for i in 3:
		_poner(piezas_botella("fernet", Vector3(x0 - 0.2 + i * 0.2, 2.185, z)))


## El gancho de la llave: una tablita atornillada a la pared de atrás de la caja y la llave del baño y del
## depósito colgando, atada a su tabla de madera para que nadie se la lleve en el bolsillo.
func _gancho() -> void:
	var p := GANCHO
	_b(p.x, p.y, p.z - .009, 0.2, 0.09, 0.018, "#7a5a3c")
	_b(p.x, p.y - .012, p.z - .03, 0.012, 0.012, 0.03, "#8d8b82")
	_b(p.x, p.y - .002, p.z - .043, 0.012, 0.03, 0.008, "#8d8b82")
	llave_vis = Node3D.new()
	llave_vis.name = "Llave"
	add_child(llave_vis)
	llave_vis.position = Vector3(p.x, p.y - .02, p.z - .034)
	g.box(llave_vis, Vector3(0, -.012, 0), Vector3(.03, .03, .004), "#a5a699")
	g.box(llave_vis, Vector3(-.012, -.055, .002), Vector3(.012, .06, .004), "#c2b47a").rotation.z = .12
	g.box(llave_vis, Vector3(.01, -.05, -.002), Vector3(.01, .05, .004), "#a5a699").rotation.z = -.1
	g.box(llave_vis, Vector3(0, -.14, 0), Vector3(.07, .17, .012), "#b08a5a")
	g.box(llave_vis, Vector3(0, -.12, -.0065), Vector3(.05, .012, .002), "#4a3524")
	g.fundir(llave_vis)
	# Es del tamaño de una mano: de lejos no se dibuja.
	for n in llave_vis.find_children("*", "GeometryInstance3D", true, false):
		n.visibility_range_end = 14.0
	g.action(self, Vector3(p.x, p.y - .1, p.z - .09), Vector3(.3, .42, .18), "gancho", Copy.t("mundo.gancho.agarrar"))


## Exhibidor de pilas sobre el mostrador, entre las golosinas y el fijo: cartón amarillo con blísteres.
func _pilas() -> void:
	var p := PILAS
	_b(p.x, p.y + .01, p.z, 0.2, 0.02, 0.1, "#2b2b2b")
	_b(p.x, p.y + .17, p.z + .04, 0.2, 0.3, 0.012, "#e8c21a")
	_b(p.x, p.y + .295, p.z + .033, 0.2, 0.05, 0.006, "#b3241c")
	for fila in 2:
		for i in 3:
			var x: float = p.x - .062 + i * .062
			var y: float = p.y + .075 + fila * .11
			_b(x, y, p.z + .026, 0.05, 0.085, 0.014, "#1d1f22")
			_b(x, y + .034, p.z + .0185, 0.04, 0.012, 0.004, "#b87333")
	g.action(self, p + Vector3(0, .17, 0), Vector3(.24, .36, .16), "pilas", Copy.t("mundo.pilas.accion"))


## Tres armarios de chapa en el depósito, contra la pared de la salida. Las puertas abren hacia el cuarto;
## la del tercero lleva una cinta de papel con el nombre del que se fue, tachado.
func _armarios() -> void:
	var o := ARMARIOS
	var w := ARMARIO_ANCHO
	var f := ARMARIO_FONDO
	var h := ARMARIO_ALTO
	var chapa := "#5f6f73"
	var cx := o.x + f * .5
	var largo := w * 3
	# Fondo, tapa, piso y zócalo de los tres; cuatro costados y un estante por armario.
	# El fondo y los costados van metidos entre la tapa y el piso: ninguna cara queda en el plano de otra.
	_b(o.x + f - .013, o.y + h * .5, o.z + largo * .5, 0.02, h - .04, largo - .006, "#3f4a4d")
	_b(cx, o.y + h - .01, o.z + largo * .5, f, 0.02, largo, chapa)
	_b(cx, o.y + .01, o.z + largo * .5, f, 0.02, largo, chapa)
	_b(cx + .02, o.y * .5, o.z + largo * .5, f - .06, o.y, largo - .04, "#2c3336")
	for i in 4:
		_b(cx - .004, o.y + h * .5, o.z + w * i, f - .016, h - .04, 0.016, chapa)
	# El cuerpo es el fondo y los costados; el frente de cada uno existe mientras su puerta está cerrada,
	# así con la puerta abierta se llega con la mano a lo que hay adentro.
	var cuerpo := StaticBody3D.new()
	add_child(cuerpo)
	cuerpo.position = Vector3(o.x + f - .05, o.y + h * .5, o.z + largo * .5)
	g.shape(cuerpo, Vector3(.1, h, largo))
	for i in 4:
		var costado := StaticBody3D.new()
		add_child(costado)
		costado.position = Vector3(cx, o.y + h * .5, o.z + w * i)
		g.shape(costado, Vector3(f, h, .03))
	for i in 3:
		var z: float = o.z + w * i
		_b(cx + .01, o.y + 1.42, z + w * .5, f - .04, 0.014, w - .02, "#4c595c")
		var puerta := Node3D.new()
		puerta.name = "Armario%d" % (i + 1)
		add_child(puerta)
		puerta.position = Vector3(o.x, o.y, z + .008)
		var ancho := w - .016
		g.box(puerta, Vector3(-.008, h * .5, ancho * .5), Vector3(.016, h - .02, ancho), chapa)
		for k in 3:
			g.box(puerta, Vector3(-.017, h - .16 - k * .035, ancho * .5), Vector3(.004, .012, ancho * .55), "#2c3336")
		g.box(puerta, Vector3(-.026, h * .55, ancho - .05), Vector3(.022, .1, .02), "#a5a699")
		g.box(puerta, Vector3(-.018, h - .32, ancho * .5), Vector3(.004, .05, .09), "#d8d2c2")
		if i == 2:
			# La cinta de papel de Rubén: nadie la sacó, la tacharon.
			g.box(puerta, Vector3(-.0175, h - .46, ancho * .5), Vector3(.003, .05, .24), "#e6dcc0")
			g.box(puerta, Vector3(-.0265, h - .462, ancho * .5), Vector3(.001, .007, .2), "#27365f").rotation.x = .05
		g.fundir(puerta)
		if i == 2:
			var cinta: Label3D = g.label(
				puerta,
				Copy.t("mundo.armario.cinta"),
				Vector3(-.0225, h - .46, ancho * .5),
				.17,
				"#27365f",
				-PI / 2,
				g.mano
			)
			cinta.name = "Cinta"
		for n in puerta.find_children("*", "GeometryInstance3D", true, false):
			n.layers = 1 << (CAPA_DEPOSITO - 1)
		var id: String = "armario_nico" if i == 2 else "armario%d" % (i + 1)
		var a: Area3D = g.action(
			puerta,
			Vector3(-.07, h * .5, ancho * .5),
			Vector3(.14, h - .1, ancho - .04),
			id,
			Copy.t("mundo.armario.abrir")
		)
		var frente := StaticBody3D.new()
		add_child(frente)
		frente.position = Vector3(o.x + .02, o.y + h * .5, z + w * .5)
		g.shape(frente, Vector3(.04, h, w))
		armarios.append(
			{
				"puerta": puerta,
				"area": a,
				"abierto": false,
				"boca": Vector3(cx, o.y, z + w * .5),
				"giro": null,
				"frente": frente
			}
		)


## Muestra o saca el volante de la columna del surtidor 2.
func pegar_volante(valor: bool) -> void:
	volante.visible = valor
	volante.get_meta("area").collision_layer = 2 if valor else 0


func volante_pegado() -> bool:
	return volante.visible


## Abre o cierra la puerta de un armario (0, 1 o 2; el de Nico es el 2).
func abrir_armario(n: int, abierto: bool, animar := true) -> void:
	var a: Dictionary = armarios[n]
	a.abierto = abierto
	a.frente.collision_layer = 0 if abierto else 1
	a.area.set_meta("prompt", Copy.t("mundo.armario.cerrar") if abierto else Copy.t("mundo.armario.abrir"))
	if a.giro:
		a.giro.kill()
		a.giro = null
	var hasta := -1.78 if abierto else 0.0
	if not animar or not is_inside_tree():
		a.puerta.rotation.y = hasta
		return
	a.giro = create_tween().set_trans(Tween.TRANS_SINE)
	a.giro.tween_property(a.puerta, "rotation:y", hasta, .34)


## Aromatizantes Arbolito colgados de una varilla en la punta del mostrador.
func _arbolitos() -> void:
	_c(1.48, 1.32, 2.05, 0.006, 0.6, "#8d8b80")
	_b(1.48, 1.6, 2.05, 0.012, 0.012, 0.36, "#8d8b80")
	for i in 5:
		var zz := 1.9 + i * 0.075
		_b(1.48, 1.555, zz, 0.003, 0.07, 0.003, "#d8d2c2")
		g.etiqueta(self, Vector3(1.48, 1.47, zz), Vector2(0.07, 0.12), "arbolito", PI / 2 + _rng.randf_range(-0.3, 0.3))


## Reloj de cocina a cuerda, detrás de la caja. El eje local Z sale hacia el shop.
func _reloj_redondo():
	var base := Node3D.new()
	add_child(base)
	base.name = "Reloj"
	base.position = Vector3(-.27, 2.41, 4.91)
	base.rotation.y = PI
	for aro in [
		[.274, .06, .0, "#173670"],
		[.252, .011, .035, "#9d8b5a"],
		[.239, .008, .042, "#e8dfc1"],
		[.015, .021, .073, "#a83527"]
	]:
		var disco: MeshInstance3D = g.cyl(base, Vector3(0, 0, aro[2]), aro[0], aro[1], aro[3], 32)
		disco.rotation.x = PI / 2
		disco.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 60:
		var angulo := -TAU * i / 60.0
		var hora := i % 5 == 0
		var dir := Vector3.UP.rotated(Vector3.BACK, angulo)
		var marca := dir * (.207 if hora else .218)
		var largo := Vector3(.012, .033, .002) if hora else Vector3(.005, .012, .002)
		g.box(base, marca + Vector3.BACK * .049, largo, "#253446").rotation.z = angulo
		if i % 15 == 0:
			var numero := str(i / 5 if i else 12)
			g.label(base, numero, dir * .142 + Vector3.BACK * .053, .06 if i else .098, "#192f43")
	g.fundir(base)
	for aguja in [_horario, _minutero]:
		base.add_child(aguja)
		var hora: bool = aguja == _horario
		var largo := .133 if hora else .2
		g.box(
			aguja,
			Vector3(0, largo * .5 - .021, .055 if hora else .063),
			Vector3(.022 if hora else .013, largo, .005),
			"#101824" if hora else "#ac3022"
		)


func _sincronizar_reloj():
	if not reloj_hud or _hora_pintada == reloj_hud.text:
		return
	_hora_pintada = reloj_hud.text
	var partes := _hora_pintada.split(":")
	if partes.size() != 2:
		return
	var minutos := int(partes[1])
	_horario.rotation.z = -TAU * ((int(partes[0]) % 12) + minutos / 60.0) / 12.0
	_minutero.rotation.z = -TAU * minutos / 60.0


## Banderines de tela colgados de una piola en la ventanilla. Las dos caras
## quedan visibles desde el playón y desde la caja.
func _banderines():
	var desde := Vector3(.76, 2.45, -3.887)
	var anterior := desde
	for i in 8:
		var parte := (i + 1) / 8.0
		var extremo := desde + Vector3(1.45 * parte, -.11 * sin(PI * parte), 0)
		var entre := (anterior + extremo) * .5
		var giro := atan2(extremo.y - anterior.y, extremo.x - anterior.x)
		g.box(self, entre, Vector3(extremo.distance_to(anterior), .007, .007), "#b9a691").rotation.z = giro
		anterior = extremo
		if i % 2 == 0:
			continue
		var bandera := Node3D.new()
		add_child(bandera)
		bandera.name = "Banderin%d" % i
		bandera.position = entre
		bandera.rotation = Vector3(-.1, .035 * (i - 4), giro * .5)
		for k in 3:
			g.box(
				bandera, Vector3(0, -.022 - k * .043, 0), Vector3(.211, .043, .003), "#f5eee0" if k == 1 else "#6facd1"
			)
		var sol: MeshInstance3D = g.cyl(bandera, Vector3(0, -.065, 0), .018, .009, "#e39b29", 12)
		sol.rotation.x = PI / 2
		g.fundir(bandera)


func _posters() -> void:
	# La promo del café va arriba de la estación de café.
	afiche("promo_cafe", 4.924, 2.25, 0.45, ESTE, 0.978, 1.383)
	# Calendario de la gomería, con el 1 de noviembre de 2006 en miércoles.
	afiche("calendario", -2.32, 1.717, 4.924, FONDO, 0.821, 1.132)
	_b(2.41, 1.818, 4.9, 1.661, 0.483, 0.038, "#0d4a5a")
	afiche("pampa", 2.41, 1.818, 4.877, FONDO, 1.661, 0.483)


# Afiches, calcos y volantes de 2006, gastados por el sol. Cada uno es un papel plano pegado
# a la pared (+Z local mira al que lo lee), con un poco de giro. El dibujo, las esquinas rotas
# y los precios están en juego/afiches/<nombre>.svg, que se genera con herramientas/afiches.py.
const ESTE = -PI / 2
const OESTE = PI / 2
const FONDO = PI
const AFUERA = 0.0
var _papeles := {}


func _papel(nombre: String) -> StandardMaterial3D:
	if _papeles.has(nombre):
		return _papeles[nombre]
	var imagen := Image.new()
	imagen.load_svg_from_string(FileAccess.get_file_as_string("res://afiches/" + nombre + ".svg"))
	imagen.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(imagen)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	# Anisotrópico como los carteles recortados de taller.gd: se leen de costado y comparten sombreador.
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.roughness = 0.86
	_papeles[nombre] = m
	return m


func afiche(nombre, x, y, z, yaw, w, h, giro = 0.0) -> Node3D:
	var n := Node3D.new()
	n.position = Vector3(x, y, z)
	n.rotation = Vector3(0, yaw, giro)
	add_child(n)
	if w > 0.0:
		_hoja(n, nombre, w, h, 0.0)
	return n


func _hoja(n: Node3D, nombre: String, w: float, h: float, z: float) -> MeshInstance3D:
	var plano := QuadMesh.new()
	plano.size = Vector2(w, h)
	var m := MeshInstance3D.new()
	m.mesh = plano
	m.position.z = z
	m.material_override = _papel(nombre)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(m)
	return m


func _cinta(n: Node3D, x, y, giro) -> void:
	var c := g.box(n, Vector3(x, y, 0.002), Vector3(0.07, 0.024, 0.0015), "#d4cdaa") as MeshInstance3D
	c.rotation.z = giro


func _afiches(carga) -> void:
	var n: Node3D
	# Pared este, arriba de la heladera de helados.
	afiche("kilmes", 4.926, 1.86, -1.833, ESTE, 0.74, 1.0, 0.012)
	# Pared este, entre la heladera de helados y la estación de café: detrás del mostrador corre la puerta
	# del depósito.
	n = afiche("fernet", 4.926, 1.82, -0.62, ESTE, 0.56, 0.78, -0.02)
	_cinta(n, -0.25, 0.37, 0.5)
	_cinta(n, 0.25, 0.37, -0.4)
	if carga:
		await carga.paso(.171)
	# Pared oeste, sobre las góndolas.
	afiche("manaus", -4.926, 1.95, -1.25, OESTE, 0.84, 0.58, 0.015)
	afiche("playadita", -4.926, 1.9, 0.35, OESTE, 0.52, 0.72, -0.018)
	# Pared oeste, detrás del mostrador: donde se venden los cigarrillos.
	afiche("marlburro", -4.926, 1.86, 3.4, OESTE, 0.58, 0.82)
	if carga:
		await carga.paso(.172)
	# Pared del fondo, sobre la caja.
	n = afiche("no_se_fia", -0.55, 1.7, 4.926, FONDO, 0.5, 0.3, -0.03)
	_cinta(n, 0, 0.15, 0.0)
	afiche("bustamante", 0.32, 1.42, 4.926, FONDO, 0.3, 0.13, 0.08)
	n = afiche("camionero", 1.95, 2.62, 4.926, FONDO, 2.6, 0.34, 0.006)
	_cinta(n, -1.27, 0.15, 0.6)
	_cinta(n, 1.27, -0.15, 0.6)
	if carga:
		await carga.paso(.173)
	# Depósito: el afiche que alguien se trajo de un recital, arriba de la planilla de los tanques (en la
	# otra pared están los armarios).
	afiche("pulgas", 5.076, 2.2, 4.0, OESTE, 0.52, 0.74, 0.02)
	# Pared de afuera, al lado de la vidriera: la cartelera del pueblo.
	afiche("patricios", -4.4, 1.86, -4.074, FONDO, 0.64, 0.9, -0.01)
	n = afiche("callejeritos", -3.55, 1.95, -4.074, FONDO, 0.46, 0.64, 0.025)
	var tira := Node3D.new()
	tira.position = Vector3(0, -0.02, 0.002)
	tira.rotation.z = 0.42
	n.add_child(tira)
	_hoja(tira, "suspendido", 0.48, 0.09, 0.0)
	n = afiche("changas", -2.75, 1.5, -4.074, FONDO, 0.32, 0.42, 0.03)
	_cinta(n, 0, 0.2, 0.1)
	if carga:
		await carga.paso(.174)
	# Un volante de búsqueda que quedó tapado a medias por otro.
	afiche("se_busca", -3.0, 2.1, -4.074, FONDO, 0.36, 0.48, -0.015)
	n = afiche("falcon", -2.85, 1.96, -4.082, FONDO, 0.34, 0.42, 0.035)
	_cinta(n, -0.13, 0.2, -0.5)
	# Pared de afuera del baño, bajo el farol.
	afiche("damas", 9.55, 1.62, -0.926, AFUERA, 0.5, 0.7, -0.02)
	# El mismo candidato, pegado en la columna del surtidor 2.
	afiche("bustamante", 3.0, 1.98, -10.736, AFUERA, 0.3, 0.13, -0.05)
	# Y abajo, el volante: una fotocopia con cinta en dos puntas. Está desde la carga, oculto.
	volante = afiche("volante", VOLANTE.x, VOLANTE.y, VOLANTE.z, AFUERA, 0.21, 0.297, 0.03)
	_cinta(volante, -0.07, 0.14, 0.4)
	_cinta(volante, 0.07, -0.14, -0.3)
	g.fundir(volante)
	volante.set_meta(
		"area", g.action(volante, Vector3(0, 0, .08), Vector3(.3, .4, .16), "volante", Copy.t("mundo.volante.leer"))
	)
	pegar_volante(false)


## Una cámara de seguridad: su vista chica y su lente. Se crea siempre, también sin ventana; sin ventana
## sólo no dibuja. Queda en vistas_camara con su nombre.
func _camara(nombre: String, tam: Vector2i, desde: Vector3, hacia: Vector3, campo: float) -> SubViewport:
	var vista := SubViewport.new()
	vista.name = nombre
	vista.size = tam
	vista.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(vista)
	# Una cámara de seguridad ve el playón y la banquina, no el horizonte: con el lejos corto, la sombra del
	# sol de su vista (que se vuelve a dibujar en cada refresco del monitor) cubre sólo eso. Las sombras de
	# los focos no llegan a una imagen de 160x120.
	vista.positional_shadow_atlas_size = 0
	var lente := Camera3D.new()
	lente.fov = campo
	lente.far = LEJOS_CAMARA
	# Lo de adentro del depósito, el baño y la gomería no se ve desde ninguna de las dos.
	for capa in [CAPA_DEPOSITO, CAPA_BANO, CAPA_GOMERIA]:
		lente.set_cull_mask_value(capa, false)
	lente.position = desde
	vista.add_child(lente)
	lente.look_at(hacia)
	lente.current = true
	vistas_camara[nombre] = vista
	return vista


## Las cámaras de seguridad de la estación (ninguna es de Nico): la del playón y la del costado.
func camaras() -> Array:
	var lista := []
	for vista in vistas_camara.values():
		lista.append_array(vista.find_children("*", "Camera3D", false, false))
	return lista


## La imagen de una cámara de seguridad para mostrarla en el monitor ("playon" o "costado"). Pide un
## cuadro nuevo. Null sin ventana: ahí las cámaras existen y no dibujan.
func vista_camara(cual: String) -> Texture2D:
	if DisplayServer.get_name() == "headless":
		return null
	var vista: SubViewport = vistas_camara[CAMARAS[cual]]
	vista.render_target_update_mode = SubViewport.UPDATE_ONCE
	return vista.get_texture()


## El monitor y sus cámaras van enchufados: sin corriente en los aparatos la pantalla queda negra.
func enchufar(red) -> void:
	red.registrar("aparatos", _corriente_monitor)


func _corriente_monitor(hay: bool) -> void:
	sin_red = not hay
	if _pantalla and _senal:
		_pantalla.material_override = _senal if hay else g.material("#0b0d0c")
	# Con la pantalla negra se apagan también lo que se dibuja encima, la luz de encendido y el visor de la caja.
	for n in [_rotulo_cam, _led, visor]:
		if is_instance_valid(n):
			n.visible = hay


func _connect_feed(screen: MeshInstance3D) -> void:
	_pantalla = screen
	var playon := _camara(
		"CamaraPlaya", Vector2i(160, 120), Vector3(-3.77, 2.94, -6.2), Vector3(2.53, 0.86, -7.07), 59.0
	)
	# Cámara 2 · costado: mira el costado del depósito, donde queda el auto de Nico.
	_camara("CamaraCostado", Vector2i(240, 180), Vector3(11.2, 3.3, 3.6), Vector3(9., .9, .58), 65.0)
	if DisplayServer.get_name() == "headless":
		return
	_pos_monitor = screen.global_position
	_cara_monitor = screen.get_parent().global_basis.z.normalized()
	_crt = playon
	_crt.render_target_update_mode = SubViewport.UPDATE_ONCE
	# También se graba al rebobinar. La placa y los controles se dibujan aparte.
	cinta_crt = preload("res://cinta.gd").new()
	cinta_crt.montar(_crt, true)
	# El sombreador de la tele en su modo monitor: uno solo para las dos pantallas de tubo.
	var mat := ShaderMaterial.new()
	mat.shader = Tele.sombreador()
	mat.set_shader_parameter("modo", 4.0)
	_senal = mat
	senal(_crt.get_texture())
	screen.material_override = mat
	_rotulo_cam = g.label(screen.get_parent(), Copy.t("cartel.cam_01"), Vector3(-.216, .5065, .3), 0.102, "#bcddd4")
	_rotulo_cam.shaded = false
	_rotulo_cam.visible = not sin_red


func senal(textura: Texture2D):
	var costado := textura != _crt.get_texture()
	if costado != _grabando and _rotulo_cam:
		_rotulo_cam.text = Copy.t("cartel.cam_02") if costado else Copy.t("cartel.cam_01")
	_grabando = costado
	_senal.set_shader_parameter("cam", textura)


func _process(delta: float) -> void:
	_sincronizar_reloj()
	if not _crt or sin_red:
		return
	_elapsed += delta
	if _elapsed >= 1.0 / CUADROS_CAMARA:
		_elapsed = 0.0
		# En Compatibility, cada refresco del CRT puede proyectar las luces de su cámara
		# sobre el asfalto cuando la vista principal mira hacia el campo. La pantalla
		# apunta a +Z. Desde atrás, o con el monitor fuera de cuadro, sólo hace falta dibujar si estamos
		# grabando la visita.
		var cam := get_viewport().get_camera_3d()
		if not _grabando and cam and not (_monitor_cerca(cam) and cam.is_position_in_frustum(_pos_monitor)):
			return
		_crt.render_target_update_mode = SubViewport.UPDATE_ONCE


## La cámara está delante del monitor y a menos de nueve metros: ahí se refresca.
func _monitor_cerca(cam: Camera3D) -> bool:
	return not (
		cam.global_position.z < _pos_monitor.z - 1.0 or cam.global_position.distance_squared_to(_pos_monitor) > 81.0
	)


## El monitor está mostrando el playón a quien juega (o grabándolo para la cinta): lo que ande por ahí
## se puede ver aunque la cámara mire para otro lado.
func monitor_a_la_vista(cam: Camera3D) -> bool:
	if not _crt or sin_red:
		return false
	return _grabando or (_monitor_cerca(cam) and cam.is_position_in_frustum(_pos_monitor))


func venta(cobrada: bool, entregada: bool):
	visor.text = "30,00" if cobrada else "0,00"
	papel.visible = cobrada
	# Sin vale impreso no hay nada que leer: el área se apaga junto con el papel.
	ticket.collision_layer = 2 if cobrada else 0
	papel.position.y = -.04 if entregada else .0
