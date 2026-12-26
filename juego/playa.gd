extends Node3D
const Copy = preload("res://copy.gd")
const Relieve = preload("res://relieve.gd")

# Exterior. El norte es -Z y la vereda del shop termina en Z=-4.
# Paleta YPN, calcada de la imagen de bandera de los años 2000: azul profundo, blanco y un filete amarillo.
const AZUL := "#17377f"
const BLANCO := "#e3e6e3"
const AMARILLO := "#f0b21e"
const METAL := "#424849"
const GOMA := "#181b20"
const AMBAR := "#ffc458"
## Pesos por litro, referencia de 2006. El surtidor cobra hasta completar el importe.
const PRECIO_SUPER := 1.889
const PRECIO_GASOIL := 1.439
const CARGA_SUPER := 30.0


## Cifra para el visor de siete segmentos: enteros rellenos con dígitos apagados ("!" en DSEG)
## y el punto decimal pegado al dígito anterior, así el ancho no cambia mientras corre la carga.
static func _visor(v: float, enteros: int) -> String:
	var centavos := int(round(v * 100.0))
	var txt := "%d.%02d" % [centavos / 100, centavos % 100]
	return "!".repeat(maxi(0, enteros - str(centavos / 100).length())) + txt


# Tres milímetros debajo del piso de los locales: coincide con el piso físico y no parpadea.
const PISO := -0.003
## Junto al surtidor 2: entre la isla y el camión, que es el más ancho, pasa el que baja (prueba_transito).
const POS_DOS := Vector3(6.4, 0, -9.4)
## El pico en uso, en los ejes del surtidor 2: la punta entra en la boca del tanque (desvio_auto.BOCA) de lo
## que esté parado en POS_DOS.
const PICO_MANGO := Vector3(1.976, .73, 1.317)
const PICO_PUNTA := Vector3(2.35, .66, 1.428)
const POS_DESCANSO := Vector3(-10.8, 0, -1.62)
const POS_RUTA := Vector3(39, 0, -21)
## La boca del fondo en el alambrado sur (Fondo.BOCA): el centro en X y el medio ancho del hueco.
const BOCA_X := 6.0
const BOCA_MEDIO := .7
const ANG_DOS := -0.29
## Los puntos de paso (X, Z, rumbo, tangente) de quien llega al pico: por dónde entra según de qué lado de la
## ruta viene, y la vuelta entre la vereda y la isla. Los usan el Renault y las visitas (desvio_actores.gd).
const ENTRA_OESTE := Vector4(11.46, -11.54, -PI, 4.32)
const ENTRA_ESTE := Vector4(11.5, -11.4, 2.9, 2.8)
const SALIDA_DOS := Vector4(8.3, -17, -.57, 2.3)
const AL_PICO := [Vector4(8.35, -6.94, 1.6, 1.51), Vector4(POS_DOS.x, POS_DOS.z, ANG_DOS, 1.23)]
## El acceso al taller: del borde oeste al este, a los costados de la persiana (gomeria.gd EJE y ANCHO).
const ACCESO_TALLER := Vector2(-15.62, -12.48)
## Dónde se parte la losa del pavimento: la franja del oeste (descanso y taller) es otra malla.
const CORTE_LOSA := -5.7
const CAL := "#aea995"
const AMARILLO_VIAL := "#b8973c"
const ASFALTO := "#5b5f60"
var luces_marquesina: Array[Node3D] = []
var luces_columnas: Array[Node3D] = []
## Lo que pide la hora para la marquesina y si hay corriente en el playón.
var marquesina := true
var con_red := true
var coche: Node3D
var moviendo := false
var _estado := "dos"
var _trayecto: Tween
var _jean := Node3D.new()
var _dormida := Node3D.new()
var _faros := Node3D.new()
var _pilotos := Node3D.new()
var _accion_auto: Area3D
var _ruedas: Array[MeshInstance3D] = []
var _importe: Label3D
var _litros: Label3D
var _en_soporte := Node3D.new()
var _en_uso := Node3D.new()
var g
## Pavimento que se ensucia (taller.gd Piso): también lleva los reflejos horneados.
var _pavimento
var azar := RandomNumberGenerator.new()
# Agrupar las piezas decorativas por nodo para no enviar una llamada por poste o cable.
var lotes := {}
var puntos := BoxMesh.new().get_mesh_arrays()
## Paredes invisibles del playón: afueras.gd abre la de la ruta y la vuelve a cerrar en el clímax.
var topes: Array[StaticBody3D] = []
## Los números que prende la corriente: los visores de los surtidores y los precios del tótem.
var con_luz_propia: Array = []
## Las ventanas prendidas de los ranchos del otro lado de la ruta: son del pueblo.
var ventanas_ranchos: Array = []


func build(helper) -> void:
	g = helper
	azar.seed = 41203
	_suelo()
	_reflejos()
	_marquesina()
	_surtidor(-3, 1)
	_surtidor(3, 2)
	_auto()
	_playon()
	_ruta()
	_campo()
	_unir_detalles()
	g.fundir(self)
	estacionar("dos")
	carga(1.0)


func _pieza(n: Node3D, pos: Vector3, size: Vector3, color: String, base := Basis.IDENTITY) -> void:
	if not lotes.has(n):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		lotes[n] = st
	var st: SurfaceTool = lotes[n]
	var vertices: PackedVector3Array = puntos[Mesh.ARRAY_VERTEX]
	var normales: PackedVector3Array = puntos[Mesh.ARRAY_NORMAL]
	var tinte := Color(color)
	for i in puntos[Mesh.ARRAY_INDEX]:
		st.set_color(tinte)
		st.set_normal(base * normales[i])
		st.add_vertex(pos + base * (vertices[i] * size))


func _tramo(n: Node3D, a: Vector3, b: Vector3, d: float, color: String) -> void:
	var eje := (b - a).normalized()
	var ref := Vector3.UP if absf(eje.y) < 0.97 else Vector3.FORWARD
	_pieza(n, (a + b) * 0.5, Vector3(d, d, a.distance_to(b)), color, Basis.looking_at(eje, ref))


func _unir_detalles() -> void:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 0.81
	for n in lotes:
		var st: SurfaceTool = lotes[n]
		var m := MeshInstance3D.new()
		m.name = "Detalles"
		m.mesh = st.commit()
		m.material_override = mat
		n.add_child(m)
	lotes.clear()


func _tope(pos: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	add_child(body)
	body.position = pos
	# El tope no se ve: lo que se revolea contra él cae ahí y no rebota de vuelta desde el aire.
	var sordo := PhysicsMaterial.new()
	sordo.bounce = 1.0
	sordo.absorbent = true
	body.physics_material_override = sordo
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	topes.append(body)


func _suelo() -> void:
	# Pavimento húmedo con áridos, remiendos y juntas cada tres metros.
	var img := Image.create(128, 128, false, Image.FORMAT_RGB8)
	var grano := FastNoiseLite.new()
	grano.seed = 412
	grano.frequency = 0.047
	for y in 128:
		for x in 128:
			var v := 0.385 + grano.get_noise_2d(x, y) * 0.083 + azar.randf_range(-0.065, 0.065)
			if x % 64 == 0 or y % 64 == 0:
				v *= 0.72
			if azar.randf() < 0.024:
				v *= 0.63
			img.set_pixel(x, y, Color(v * 0.93, v * 0.98, v))
	img.generate_mipmaps()
	var pav := StandardMaterial3D.new()
	pav.albedo_texture = ImageTexture.create_from_image(img)
	pav.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	pav.uv1_scale = Vector3(6, 5, 1)
	pav.roughness = 0.39
	var piso: MeshInstance3D = g.box(self, Vector3(0, PISO - 0.12, -4), Vector3(36, 0.24, 30), "#656868", true)
	# El barro se pinta en el mismo pavimento, en la franja que va de la marquesina al frente y al baño.
	_pavimento = g.piso(piso, pav, Rect2(-4, -13, 16, 13), PISO, 56.0)
	# clima.gd sube y baja el brillo de los reflejos con la lluvia.
	piso.add_to_group("charcos")
	# Compatibility alumbra cada malla con ocho luces: con la losa entera, las de la gomería no llegaban nunca al
	# suelo. La franja del oeste va aparte, con el mismo material; el cuerpo sigue siendo uno solo.
	var corte := (CORTE_LOSA + 18.0) / 36.0
	var oeste := MeshInstance3D.new()
	oeste.name = "PavimentoOeste"
	oeste.mesh = _tajada(piso.mesh, 0.0, corte)
	oeste.transform = piso.transform
	oeste.material_override = piso.material_override
	oeste.cast_shadow = piso.cast_shadow
	add_child(oeste)
	oeste.add_to_group("charcos")
	piso.mesh = _tajada(piso.mesh, corte, 1.0)
	_pieza(self, Vector3(0, -0.23, 0), Vector3(240, 0.28, 175), "#353e2a")
	for lado in [-1, 1]:
		_tope(Vector3(lado * 18.1, 1.5, -4), Vector3(0.2, 4, 29))
	# El tope sur va en dos: entre uno y otro queda la boca del fondo, que cierra la tranquerita (fondo.gd).
	for tramo in [[-18.0, BOCA_X - BOCA_MEDIO], [BOCA_X + BOCA_MEDIO, 18.0]]:
		_tope(Vector3((tramo[0] + tramo[1]) * .5, 1.5, 10.1), Vector3(tramo[1] - tramo[0], 4, 0.2))
	_tope(Vector3(0, 1.5, -18.1), Vector3(36, 4, 0.2))


## La caja unidad `caja` entre dos fracciones de su ancho, con la textura en el mismo lugar que en la entera.
func _tajada(caja: Mesh, desde: float, hasta: float) -> ArrayMesh:
	var partes := caja.surface_get_arrays(0)
	var vertices: PackedVector3Array = partes[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = partes[Mesh.ARRAY_TEX_UV]
	var uvs_enteras := uvs.duplicate()
	for i in vertices.size():
		var v := vertices[i]
		var u := lerpf(desde, hasta, v.x + .5)
		# El vértice de enfrente en la misma cara (BoxMesh arma cada una con cuatro seguidos).
		for k in range(i - i % 4, i - i % 4 + 4):
			var w := vertices[k]
			if k != i and is_equal_approx(w.y, v.y) and is_equal_approx(w.z, v.z) and not is_equal_approx(w.x, v.x):
				uvs[i] = uvs_enteras[i].lerp(uvs_enteras[k], absf(u - .5 - v.x))
				break
		partes[Mesh.ARRAY_VERTEX][i].x = u - .5
	partes[Mesh.ARRAY_TEX_UV] = uvs
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, partes)
	return malla


# Manchas de luz de baja resolución sobre el piso, como en una textura horneada.
# Se pintan en el mismo material del pavimento: un plano encima titilaba con lo que estaba tirado en el piso.
func _reflejos() -> void:
	var img := Image.create(192, 112, false, Image.FORMAT_RGBA8)
	var luces := [
		[Vector2(0, -6.77), Vector2(0.91, 1.58), Color("#98dcda"), 0.24],
		[Vector2(-5.32, -7.27), Vector2(0.7, 1.8), Color("#8ad2dd"), 0.22],
		[Vector2(5.2, -7.27), Vector2(0.8, 1.65), Color("#89dbd6"), 0.17],
		[Vector2(-3, -10), Vector2(1.44, 2.21), Color("#06070a"), 0.69],
		[Vector2(3, -10), Vector2(1.44, 2.21), Color("#06070a"), 0.69]
	]
	for y in img.get_height():
		var ondulacion := azar.randf_range(-0.23, 0.23)
		var brillo := azar.randf_range(0.12, 1.0)
		for x in img.get_width():
			var pos := Vector2(x / 12.0 - 8.0, y / 11.2 - 14.0)
			var pixel := Color.TRANSPARENT
			for item in luces:
				var p: Vector2 = pos - item[0]
				var sombra: bool = item[3] > 0.6
				if not sombra:
					p.x += ondulacion
				var dist: float = (p / item[1]).length_squared()
				if dist < 1.0:
					var alpha: float = (1.0 - dist) * item[3]
					if not sombra:
						alpha *= brillo * azar.randf_range(0.52, 1.0)
					pixel = pixel.blend(Color(item[2], alpha))
			img.set_pixel(x, y, pixel)
	img.generate_mipmaps()
	_pavimento.reflejos(ImageTexture.create_from_image(img), Rect2(-8, -14, 16, 10))


## La marquesina prendida o apagada por la hora (de día no hace falta). Que alumbre depende además de
## que haya corriente: eso lo avisa la corriente y nadie más.
func corriente(encendida: bool):
	marquesina = encendida
	_alumbrar()


func _alumbrar():
	for luz in luces_marquesina:
		luz.visible = marquesina and con_red
	# Las columnas del playón y la de sodio de la entrada no tienen hora: van con la red.
	for luz in luces_columnas:
		luz.visible = con_red


## Las luces de red del playón entran al grupo «red» y se anotan en la corriente (corriente.gd).
func enchufar(red):
	for luz in luces_marquesina + luces_columnas:
		if luz is Light3D:
			luz.add_to_group("red")
	red.registrar("playon", _red)
	red.registrar("pueblo", _red_pueblo)


func _red(hay: bool):
	con_red = hay
	_alumbrar()
	for pieza in con_luz_propia:
		pieza.visible = hay


func _red_pueblo(hay: bool):
	for v in ventanas_ranchos:
		v.visible = hay


func _marquesina() -> void:
	# Losa de la marquesina con el cielorraso de chapa blanca. Es sólida: lo que se revolea choca con ella.
	g.box(self, Vector3(0, 3.91, -10), Vector3(15.8, 0.43, 6.4), BLANCO, true)
	_pieza(self, Vector3(0, 3.69, -10), Vector3(15.6, 0.07, 6.2), "#c9ccc8")
	for j in range(-7, 8):
		_pieza(self, Vector3(j, 3.645, -10), Vector3(0.025, 0.022, 6.17), "#9aa3a3")
	# Frente de casi un metro: blanco arriba, filete amarillo y banda azul abajo, todo retroiluminado.
	var largo := {"x": 15.92, "z": 6.52}
	for lado in [
		[Vector3(0, 0, 3.26), largo.x, 0.0],
		[Vector3(0, 0, -3.26), largo.x, PI],
		[Vector3(7.96, 0, 0), largo.z, PI / 2],
		[Vector3(-7.96, 0, 0), largo.z, -PI / 2]
	]:
		var c: Vector3 = Vector3(0, 0, -10) + lado[0]
		var ancho: float = lado[1]
		var yaw: float = lado[2]
		var normal := Vector3(sin(yaw), 0, cos(yaw))
		var giro := Basis(Vector3.UP, yaw)
		g.box(self, c + Vector3(0, 4.26, 0), Vector3(ancho, 0.52, 0.08), BLANCO, false, 0.42, yaw)
		g.box(
			self,
			c + Vector3(0, 3.98, 0) + normal * 0.007,
			Vector3(ancho + 0.006, 0.07, 0.08),
			AMARILLO,
			false,
			0.55,
			yaw
		)
		g.box(self, c + Vector3(0, 3.78, 0) + normal * 0.004, Vector3(ancho, 0.34, 0.08), AZUL, false, 0.32, yaw)
		_pieza(self, c + Vector3(0, 4.54, 0), Vector3(ancho + 0.04, 0.05, 0.1), "#b9bdbb", giro)
		_pieza(self, c + Vector3(0, 3.6, 0), Vector3(ancho + 0.04, 0.04, 0.1), "#b9bdbb", giro)
		if ancho > 10.0:
			_logo(self, c + Vector3(0, 4.03, 0) + normal * 0.05, 1.0, yaw)
			g.label(
				self,
				Copy.t("cartel.yacimientos_petroliferos_nacionales"),
				c + Vector3(-4.3 * cos(yaw), 3.78, 0) + normal * 0.03,
				3.4,
				"#e8eef7",
				yaw
			)
			g.label(
				self,
				Copy.t("cartel.ruta_km"),
				c + Vector3(4.6 * cos(yaw), 3.78, 0) + normal * 0.03,
				1.9,
				"#e8eef7",
				yaw
			)
		else:
			_logo(self, c + Vector3(0, 4.03, 0) + normal * 0.05, 0.78, yaw)
	# Plafones cuadrados embutidos en el cielorraso, dos hileras sobre cada isla.
	for x in [-5.3, -1.75, 1.75, 5.3]:
		for z in [-11.6, -8.4]:
			_pieza(self, Vector3(x, 3.645, z), Vector3(0.78, 0.04, 0.78), "#8e9696")
			luces_marquesina.append(g.box(self, Vector3(x, 3.62, z), Vector3(0.62, 0.03, 0.62), "#e6fbff", false, 1.9))
	for x in [-4.1, 3.8]:
		luces_marquesina.append(g.light(self, Vector3(x, 3.08, -9.35), "#c8f2ff", 2.25, 6.4))


## Isologo YPN: rectángulo azul con borde blanco y la sigla calada, iluminado desde adentro.
func _logo(n: Node3D, pos: Vector3, escala: float, yaw: float) -> void:
	var normal := Vector3(sin(yaw), 0, cos(yaw))
	var tam := Vector3(1.86, 0.92, 0.1) * escala
	var caja: MeshInstance3D = g.box(
		n, pos, Vector3(tam.x + 0.08 * escala, tam.y + 0.08 * escala, tam.z), BLANCO, false, 0.6, yaw
	)
	caja.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.box(n, pos + normal * 0.006, Vector3(tam.x, tam.y, tam.z), AZUL, false, 0.45, yaw)
	g.box(
		n,
		pos + normal * 0.006 - Vector3.UP * 0.33 * escala,
		Vector3(tam.x + 0.006, 0.05 * escala, tam.z + 0.006),
		AMARILLO,
		false,
		0.7,
		yaw
	)
	var sigla: Label3D = g.label(
		n,
		Copy.t("cartel.ypn"),
		pos + normal * (tam.z * 0.5 + 0.012) + Vector3.UP * 0.03 * escala,
		1.5 * escala,
		"#ffffff",
		yaw
	)
	sigla.modulate = Color(1.3, 1.3, 1.35)


func _surtidor(x: float, num: int) -> void:
	var n := Node3D.new()
	n.name = "Surtidor%d" % num
	add_child(n)
	n.position = Vector3(x, 0, -10)
	# Isla con cordón pintado: amarillo arriba y narices a rayas negras en las puntas.
	g.box(n, Vector3(0, 0.054, -0.28), Vector3(1.47, 0.148, 2.54), "#8a8679", true)
	_pieza(n, Vector3(0, 0.1, -0.28), Vector3(1.482, 0.065, 2.555), "#d9d6cc")
	for punta in [-1.555, 0.995]:
		for k in 5:
			_pieza(
				n, Vector3(-0.59 + k * 0.295, 0.07, punta), Vector3(0.15, 0.13, 0.012), GOMA if k % 2 == 0 else AMARILLO
			)
	# Columna revestida en blanco, zócalo azul con filete y el número de la isla en una caja de luz.
	g.box(n, Vector3(0, 1.88, -0.95), Vector3(0.42, 3.6, 0.42), BLANCO, true)
	_pieza(n, Vector3(0, 0.62, -0.95), Vector3(0.44, 1.1, 0.44), AZUL)
	_pieza(n, Vector3(0, 1.2, -0.95), Vector3(0.445, 0.05, 0.445), AMARILLO)
	g.box(n, Vector3(0, 2.6, -0.95), Vector3(0.6, 0.6, 0.46), AZUL, false, 0.35)
	_pieza(n, Vector3(0, 2.27, -0.95), Vector3(0.62, 0.05, 0.48), AMARILLO)
	g.label(n, str(num), Vector3(0, 2.62, -0.715), 0.25, "#ffffff")
	g.label(n, str(num), Vector3(0, 2.62, -1.185), 0.25, "#ffffff", PI)
	# Surtidor de gabinete blanco: zócalo gris, cuerpo con puertas, cabezal azul y visor de cristal líquido.
	g.box(n, Vector3(0, 0.95, 0), Vector3(0.87, 1.67, 0.56), BLANCO, true)
	_pieza(n, Vector3(0, 0.21, 0), Vector3(0.94, 0.15, 0.62), "#5a5f60")
	_pieza(n, Vector3(0, 1.43, 0), Vector3(0.93, 0.74, 0.6), "#d7dad6")
	_pieza(n, Vector3(0, 1.83, 0), Vector3(0.95, 0.16, 0.62), AZUL)
	_pieza(n, Vector3(0, 1.745, 0), Vector3(0.952, 0.025, 0.622), AMARILLO)
	g.label(n, Copy.t("cartel.ypn"), Vector3(0, 1.83, 0.315), 0.22, "#ffffff")
	g.label(n, Copy.t("cartel.ypn"), Vector3(0, 1.83, -0.315), 0.22, "#ffffff", PI)
	_pieza(n, Vector3(0, 1.05, 0.282), Vector3(0.006, 0.62, 0.02), "#9da29e")
	_pieza(n, Vector3(0, 1.47, 0.31), Vector3(0.76, 0.4, 0.02), "#2b2f31")
	# El visor queda 2,5 mm detrás de los segmentos apagados: a esa distancia ya no titilan.
	g.box(n, Vector3(0, 1.47, 0.3205), Vector3(0.7, 0.34, 0.01), "#a7bf86", false, 0.55)
	for fila in [[1.555, Copy.t("cartel.importe")], [1.4, Copy.t("cartel.litros")]]:
		var tam := 0.11 if fila[1] == Copy.t("cartel.litros") else 0.15
		con_luz_propia.append(g.label(n, fila[1], Vector3(-0.27, fila[0], 0.329), tam, "#2c3a24"))
		con_luz_propia.append(g.label(n, "88888888", Vector3(0.07, fila[0], 0.328), 0.44, "#9bb37e", 0.0, g.visor))
	var importe: Label3D = g.label(n, _visor(CARGA_SUPER, 6), Vector3(0.07, 1.555, 0.33), 0.44, "#1b2414", 0.0, g.visor)
	var litros: Label3D = g.label(
		n, _visor(CARGA_SUPER / PRECIO_SUPER, 6), Vector3(0.07, 1.4, 0.33), 0.44, "#1b2414", 0.0, g.visor
	)
	# Los segmentos encendidos se dibujan después de los apagados aunque estén casi en el mismo plano.
	importe.render_priority = 1
	litros.render_priority = 1
	con_luz_propia.append_array([importe, litros])
	g.label(
		n,
		Copy.t(
			"cartel.surtidor_precio",
			{"precio": ("%.3f" % (PRECIO_SUPER if num == 2 else PRECIO_GASOIL)).replace(".", ",")}
		),
		Vector3(0, 1.3, 0.329),
		0.36,
		"#2c3a24"
	)
	if num == 2:
		_importe = importe
		_litros = litros
		n.add_child(_en_soporte)
		n.add_child(_en_uso)
		# La manguera llega a la tapa del tanque, detrás de la puerta trasera.
		var ultimo := Vector3(.46, 1.66, -.07)
		for punto in [
			Vector3(.61, 1.53, .07),
			Vector3(.78, .98, .30),
			Vector3(.95, .50, .60),
			Vector3(1.18, .20, .84),
			Vector3(1.45, .13, 1.02),
			Vector3(1.72, .27, 1.17),
			Vector3(1.90, .55, 1.29)
		]:
			_tramo(_en_uso, ultimo, punto, .039, GOMA)
			ultimo = punto
		_tramo(_en_uso, ultimo, PICO_MANGO, .088, "#187443")
		_tramo(_en_uso, PICO_MANGO, PICO_PUNTA, .042, "#8a9393")
	else:
		importe.text = _visor(0.0, 6)
		litros.text = _visor(0.0, 6)
	# Faja del producto: verde para la súper y negra con amarillo para el gasoil.
	_pieza(n, Vector3(0, 0.76, 0.285), Vector3(0.8, 0.2, 0.02), "#1e7a46" if num == 2 else "#1d1f22")
	g.label(
		n,
		Copy.t("cartel.super") if num == 2 else Copy.t("cartel.gasoil"),
		Vector3(0, 0.76, 0.297),
		0.5,
		"#ffffff" if num == 2 else AMARILLO
	)
	for i in 4:
		_pieza(n, Vector3(0, 0.38 + 0.046 * i, 0.285), Vector3(0.65, 0.018, 0.02), "#8f9592")
	for d in [-1, 1]:
		var pico := _en_soporte if num == 2 and d == 1 else n
		var prev := Vector3(0.46 * d, 1.66, -0.07)
		for p in [
			Vector3(0.63, 1.46, -0.09),
			Vector3(0.73, 0.46, -0.2),
			Vector3(0.7, 0.27, -0.13),
			Vector3(0.61, 0.23, 0.06),
			Vector3(0.57, 0.3, 0.27),
			Vector3(0.53, 1.03, 0.27)
		]:
			p.x *= d
			_tramo(pico, prev, p, 0.039, GOMA)
			prev = p
		_tramo(pico, prev, Vector3(0.55 * d, 1.21, 0.22), 0.078, "#156440" if num == 2 else "#35383b")
		_tramo(pico, Vector3(0.55 * d, 1.21, 0.22), Vector3(0.44 * d, 1.28, 0.13), 0.042, "#8a9393")
		for z in [-1.31, 0.8]:
			_pieza(n, Vector3(0.56 * d, 0.34, z), Vector3(0.08, 0.44, 0.08), "#edbe49")
			_pieza(n, Vector3(0.56 * d, 0.41, z), Vector3(0.084, 0.077, 0.084), GOMA)
	g.action(
		n,
		Vector3(0, 1.04, 0),
		Vector3(1.33, 1.82, 0.84),
		"surtidor%d" % num,
		Copy.t("mundo.accion.revisar_surtidor", {"n": num})
	)


func _auto() -> void:
	var n := Node3D.new()
	n.name = "Renault"
	add_child(n)
	coche = n
	n.position = POS_DOS
	n.rotation.y = ANG_DOS
	n.add_child(_faros)
	n.add_child(_pilotos)
	var blanco := "#ddd9cb"
	var vidrio := "#182632"
	# Silueta de tres volúmenes, con luneta y parabrisas inclinados.
	g.box(n, Vector3(0, 0.637, 0), Vector3(1.615, 0.574, 3.96), blanco, true)
	_pieza(n, Vector3(0, 0.925, 0.05), Vector3(1.60, 0.087, 3.82), blanco)
	_pieza(n, Vector3(0, 0.32, 0), Vector3(1.45, 0.16, 3.28), GOMA)
	_cabina()
	_pieza(n, Vector3(0, 1.394, 0.14), Vector3(1.475, 0.063, 1.71), blanco)
	# La parte delantera del tablero queda bajo el parabrisas.
	_pieza(n, Vector3(0, 1.009, -.77), Vector3(1.44, .133, .48), vidrio)
	for lado in [-1, 1]:
		for eje in [-1.29, 1.225]:
			var goma: MeshInstance3D = g.cyl(n, Vector3(0.752 * lado, 0.293, eje), 0.312, 0.207, GOMA, 12)
			goma.rotation.z = PI / 2
			var llanta: MeshInstance3D = g.cyl(n, Vector3(0.863 * lado, 0.293, eje), 0.185, 0.03, "#a5a4a1", 10)
			llanta.rotation.z = PI / 2
			var tapa: MeshInstance3D = g.cyl(n, Vector3(0.884 * lado, 0.293, eje), 0.083, 0.032, METAL)
			tapa.rotation.z = PI / 2
			_ruedas.append_array([goma, llanta, tapa])
		_tramo(n, Vector3(0.738 * lado, 1.395, -0.674), Vector3(0.759 * lado, 0.956, -1.11), 0.061, blanco)
		_tramo(n, Vector3(0.721 * lado, 1.362, 0.959), Vector3(0.752 * lado, 0.952, 1.339), 0.122, blanco)
		_pieza(n, Vector3(0.727 * lado, 1.16, 0.11), Vector3(0.044, 0.407, 0.095), GOMA)
		_pieza(n, Vector3(0.809 * lado, 0.71, 0), Vector3(0.022, 0.064, 3.94), GOMA)
		_pieza(n, Vector3(0.809 * lado, 0.937, 0.1), Vector3(0.024, 0.038, 2.33), METAL)
		_pieza(n, Vector3(0.831 * lado, 1.029, -0.866), Vector3(0.21, 0.11, 0.11), METAL)
		for z in [0.132, 0.994]:
			_pieza(n, Vector3(0.809 * lado, 0.685, z), Vector3(0.01, 0.51, 0.011), "#837e73")
			_pieza(n, Vector3(0.819 * lado, 0.835, z - 0.13), Vector3(0.03, 0.035, 0.141), GOMA)
		_pieza(n, Vector3(0.58 * lado, 0.733, -1.994), Vector3(0.384, 0.175, 0.056), "#aeada5")
		# Óptica acanalada y guiño ámbar junto a la parrilla.
		_pieza(n, Vector3(.735 * lado, .734, -2.033), Vector3(.078, .156, .023), "#d78020")
		for fila in 3:
			_pieza(n, Vector3(.548 * lado, .69 + fila * .044, -2.023), Vector3(.272, .012, .01), "#dbdac9")
		_pieza(n, Vector3(.787 * lado, .739, -1.965), Vector3(.052, .155, .11), "#cd7820")
		_pieza(n, Vector3(0.579 * lado, 0.739, 1.984), Vector3(0.467, 0.22, 0.055), GOMA)
		g.box(_faros, Vector3(.542 * lado, .733, -2.032), Vector3(.295, .156, .013), "#fff2b8", false, 2.0)
		var haz := SpotLight3D.new()
		_faros.add_child(haz)
		haz.position = Vector3(.58 * lado, .73, -2.045)
		haz.rotation.x = -.13
		haz.spot_range = 12
		haz.spot_angle = 24
		haz.light_energy = 4.3
		haz.light_color = Color("#fff2c6")
		_pieza(n, Vector3(.57 * lado, .74, 2.015), Vector3(.404, .162, .033), "#711e15")
		g.box(
			_pilotos,
			Vector3(0.57 * lado, 0.74, 2.021),
			Vector3(0.396, 0.152, 0.04),
			"#ff2619",
			false,
			1.55 if lado < 0 else 0.53
		)
		_pieza(n, Vector3(0.594 * lado, 0.748, 2.039), Vector3(0.418, 0.018, 0.015), "#671916")
		_pieza(n, Vector3(0.76 * lado, 0.741, 2.042), Vector3(0.072, 0.161, 0.011), "#be691c")
	_pieza(n, Vector3(0, 0.727, -1.99), Vector3(0.773, 0.195, 0.04), GOMA)
	for fila in 4:
		_pieza(n, Vector3(0, .666 + .041 * fila, -2.016), Vector3(.751, .012, .022), "#565d61")
	for lado in [-1, 1]:
		for mitad in [-1, 1]:
			_tramo(n, Vector3(0, .727 + .082 * mitad, -2.044), Vector3(.055 * lado, .727, -2.044), .016, "#cbcbc7")
		_pieza(n, Vector3(.56 * lado, .451, -2.063), Vector3(.47, .028, .016), GOMA)
	_pieza(n, Vector3(0, 0.454, -1.99), Vector3(1.694, 0.168, 0.146), METAL)
	_pieza(n, Vector3(-0.19, 0.454, 1.99), Vector3(1.32, 0.168, 0.146), METAL)
	_pieza(n, Vector3(0.67, 0.417, 2.002), Vector3(0.357, 0.155, 0.142), METAL, Basis(Vector3.BACK, -0.108))
	_pieza(n, Vector3(0, 0.707, 1.987), Vector3(0.548, 0.186, 0.04), GOMA)
	g.label(n, Copy.t("cartel.patente"), Vector3(0, 0.707, 2.014), 0.476, "#e4e6d8")
	g.label(n, Copy.t("cartel.patente"), Vector3(0, 0.45, -2.07), 0.448, "#e4e6d8", PI)
	g.label(n, Copy.t("cartel.r_9"), Vector3(0.56, 0.885, 1.986), 0.131, "#454549")
	g.light(_pilotos, Vector3(-0.46, 0.49, 2.46), "#ff3321", 0.72, 2.34)
	# La sombra del auto pasa por encima de las tapas de los tanques: va más alta que ellas.
	_huella(n, Vector3(0, PISO + .015, 0), Vector2(2.8, 5.0), Color("#070809"), .93)
	for lado in [-1, 1]:
		_huella(
			_pilotos,
			Vector3(lado * .57, PISO + .012, 2.35),
			Vector2(.59, 1.98),
			Color("#f32a13"),
			.54 if lado < 0 else .32
		)
	_accion_auto = g.action(
		n, Vector3(0, 0.755, 0), Vector3(1.805, 1.385, 4.25), "auto", Copy.t("mundo.accion.mirar_renault")
	)


## Señalización del suelo: amarilla en el taller y en las islas, de cal en las flechas del sentido de circulación.
## Dos mallas, una por zona, para que cada una reciba las luces que tiene cerca.
func _demarcacion() -> void:
	var gasto := FastNoiseLite.new()
	gasto.seed = 662
	gasto.frequency = .9
	# El acceso al taller: el borde del oeste entero y, delante de la persiana, los dos costados y el rayado
	# de «no estacionar». Del lado de las plazas el borde es la raya de cal.
	var taller := _pintura_nueva()
	var borde := ACCESO_TALLER
	_raya(taller, Vector2(borde.x, -4.1), Vector2(borde.x, 3.3), .1, AMARILLO_VIAL, gasto)
	_raya(taller, Vector2(borde.y, 1.7), Vector2(borde.y, 3.3), .1, AMARILLO_VIAL, gasto)
	for i in 4:
		var x := borde.x + .12 + i * .72
		_raya(taller, Vector2(x, 3.2), Vector2(x + .72, 2.1), .1, AMARILLO_VIAL, gasto)
	_cerrar_pintura(taller, "PinturaTaller")
	# Las islas: una raya a cada lado, con las puntas dobladas hacia el cordón.
	var islas := _pintura_nueva()
	for x in [-3.0, 3.0]:
		for lado in [-1, 1]:
			var a := Vector2(x + 1.12 * lado, -12.0)
			var b := Vector2(x + 1.12 * lado, -8.55)
			_raya(islas, a, b, .08, AMARILLO_VIAL, gasto)
			for p in [a, b]:
				_raya(islas, p - Vector2(.04 * lado, 0), p - Vector2(.4 * lado, 0), .08, AMARILLO_VIAL, gasto)
	# Las flechas van sobre lo que recorren los autos (desvio_actores.gd _entrar y _salir): entran desde la
	# ruta, doblan hacia el surtidor 2 y vuelven a salir. Cada una, a qué altura de su tramo.
	for flecha in [
		[Vector4(2, -21.5, -PI / 2, 5), ENTRA_OESTE, .8],
		[ENTRA_OESTE, AL_PICO[0], .45],
		[Vector4(POS_DOS.x, POS_DOS.z, ANG_DOS, 2), SALIDA_DOS, .68]
	]:
		var de: Vector4 = flecha[0]
		var a: Vector4 = flecha[1]
		var salida := Vector2(de.x, de.y) - Vector2(sin(de.z), cos(de.z)) * de.w
		var llegada := Vector2(a.x, a.y) + Vector2(sin(a.z), cos(a.z)) * a.w
		var centro := Vector2(de.x, de.y).bezier_interpolate(salida, llegada, Vector2(a.x, a.y), flecha[2])
		var rumbo := Vector2(de.x, de.y).bezier_derivative(salida, llegada, Vector2(a.x, a.y), flecha[2])
		_flecha(islas, centro, rumbo, gasto)
	_cerrar_pintura(islas, "PinturaPlayon")


func _pintura_nueva() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _cerrar_pintura(st: SurfaceTool, nombre: String) -> void:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = .81
	var m := MeshInstance3D.new()
	m.name = nombre
	m.mesh = st.commit()
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)


func _raya(st: SurfaceTool, a: Vector2, b: Vector2, ancho: float, color: String, gasto: FastNoiseLite) -> void:
	var canto := (b - a).normalized().orthogonal() * ancho * .5
	_pintar(st, [a - canto, a + canto, b + canto, b - canto], color, gasto)


## Dos metros de flecha con el centro en `centro`; `rumbo` es hacia dónde va el auto, en XZ.
func _flecha(st: SurfaceTool, centro: Vector2, rumbo: Vector2, gasto: FastNoiseLite) -> void:
	var dir := rumbo.normalized()
	var punta := centro + dir
	var cuello := centro + dir * .3
	var ala := dir.orthogonal() * .29
	_raya(st, centro - dir, cuello, .15, CAL, gasto)
	_pintar(st, [cuello - ala, cuello + ala, punta, punta], CAL, gasto)


## Un paño de pintura a ras del pavimento, de cuatro esquinas (con dos iguales, un triángulo). Va en celdas
## chicas: donde el ruido dice que se gastó se funde con el asfalto y donde más, falta.
func _pintar(st: SurfaceTool, esquinas: Array, color: String, gasto: FastNoiseLite) -> void:
	var a: Vector2 = esquinas[0]
	var b: Vector2 = esquinas[1]
	var c: Vector2 = esquinas[2]
	var d: Vector2 = esquinas[3]
	var a_lo_ancho := maxi(2, ceili(a.distance_to(b) / .07))
	var a_lo_largo := maxi(2, ceili(((a + b) * .5).distance_to((c + d) * .5) / .12))
	var punto := func(i: int, k: int) -> Vector2:
		var u := float(i) / a_lo_ancho
		var v := float(k) / a_lo_largo
		return a.lerp(b, u).lerp(d.lerp(c, u), v)
	var falta := func(p: Vector2) -> float: return .5 + .9 * gasto.get_noise_2d(p.x * 3.0, p.y * 3.0)
	st.set_normal(Vector3.UP)
	for k in a_lo_largo:
		for i in a_lo_ancho:
			var celda := [punto.call(i, k), punto.call(i + 1, k), punto.call(i + 1, k + 1), punto.call(i, k + 1)]
			if falta.call((celda[0] + celda[2]) * .5) > .76:
				continue
			for tri in [[0, 1, 2], [0, 2, 3]]:
				var p: Vector2 = celda[tri[0]]
				var q: Vector2 = celda[tri[1]]
				var r: Vector2 = celda[tri[2]]
				var vuelta := (q - p).cross(r - p)
				if absf(vuelta) < .000001:
					continue
				# Godot dibuja de frente lo que gira como las agujas del reloj visto desde arriba.
				for v in [p, q, r] if vuelta > 0.0 else [p, r, q]:
					st.set_color(Color(color).lerp(Color(ASFALTO), smoothstep(.3, .8, falta.call(v)) * .8))
					st.add_vertex(Vector3(v.x, PISO + .005, v.y))


func _playon() -> void:
	_demarcacion()
	# Descanso: dos plazas con rayas de cal y topes. Donde estaba la tercera pasa el acceso al taller.
	# Dejar un pasillo libre detrás de los edificios.
	for i in 3:
		var x := -12.3 + 3.0 * i
		_pieza(self, Vector3(x, PISO + 0.002, -1.35), Vector3(0.086, 0.004, 5.49), CAL)
		if i < 2:
			g.box(self, Vector3(x + 1.48, 0.083, 1.06), Vector3(2.075, 0.196, 0.29), "#a58b56", true)
	# El caño llega hasta abajo de la caja: antes la atravesaba y partía el cartel al medio.
	g.box(self, Vector3(-10.72, 0.81, 1.33), Vector3(0.11, 1.62, 0.11), METAL, true)
	# Caja de luz de dos caras, apagada hace rato y con el acrílico roto (herramientas/carteles.py).
	g.box(self, Vector3(-10.72, 1.92, 1.33), Vector3(2.14, 0.6, 0.13), "#4f5558")
	_pieza(self, Vector3(-10.72, 2.235, 1.33), Vector3(2.18, 0.035, 0.15), METAL)
	g.letrero(self, "descanso", Vector3(-10.72, 1.92, 1.263), PI)
	g.letrero(self, "descanso", Vector3(-10.72, 1.92, 1.397))
	for x in [-16, 15]:
		g.box(self, Vector3(x, 2.52, -4.5), Vector3(0.135, 5.18, 0.135), METAL, true)
		_tramo(self, Vector3(x, 4.88, -4.5), Vector3(x - 1.15, 5.41, -4.5), 0.062, METAL)
		_pieza(self, Vector3(x - 1.32, 5.39, -4.5), Vector3(0.65, 0.153, 0.285), METAL)
		g.box(self, Vector3(x - 1.32, 5.303, -4.5), Vector3(0.48, 0.066, 0.19), "#ffb461", false, 2.1)
		luces_columnas.append(g.light(self, Vector3(x - 1.32, 4.77, -4.5), "#ffae5f", 2.5, 9))
	# Tótem sobre la entrada: pilar azul angosto, cabezal blanco con el isologo y precios en led.
	var p := Node3D.new()
	add_child(p)
	p.position = Vector3(-12, 0, -15)
	p.rotation.y = 0.43
	g.box(p, Vector3(0, 2.59, 0), Vector3(0.44, 5.2, 0.23), METAL, true)
	g.box(p, Vector3(0, 3.46, 0), Vector3(2.62, 2.99, 0.27), AZUL, true)
	_pieza(p, Vector3(0, 0.3, 0), Vector3(1.1, 0.6, 0.5), "#5b5e5c")
	_pieza(p, Vector3(0, 1.27, 0), Vector3(0.9, 1.34, 0.3), AZUL)
	g.box(p, Vector3(0, 5.38, 0), Vector3(2.626, 1.46, 0.29), BLANCO, false, 0.42)
	g.box(p, Vector3(0, 4.62, 0), Vector3(2.64, 0.06, 0.3), AMARILLO, false, 0.6)
	_pieza(p, Vector3(0, 6.13, 0), Vector3(2.68, 0.05, 0.33), "#b9bdbb")
	_pieza(p, Vector3(0, 1.95, 0), Vector3(2.68, 0.05, 0.33), "#b9bdbb")
	for d in [-1, 1]:
		var yaw := PI if d < 0 else 0.0
		var cara := Vector3(0, 0, 0.15 * d)
		_logo(p, Vector3(0, 5.43, 0.15 * d), 0.82, yaw)
		for fila in [
			[3.97, Copy.t("cartel.super"), "#1e7a46", PRECIO_SUPER],
			[3.17, Copy.t("cartel.gasoil"), "#1d1f22", PRECIO_GASOIL]
		]:
			var y: float = fila[0]
			g.box(p, Vector3(-0.68 * d, y, 0.143 * d), Vector3(1.0, 0.56, 0.02), fila[2], false, 0.25)
			g.label(p, fila[1], Vector3(-0.68 * d, y, 0.156 * d), 0.78, "#ffffff", yaw)
			g.box(p, Vector3(0.52 * d, y, 0.143 * d), Vector3(1.3, 0.62, 0.02), "#0b0c0d")
			con_luz_propia.append(g.label(p, "8888", Vector3(0.52 * d, y, 0.155 * d), 1.12, "#3a120c", yaw, g.visor))
			var precio: Label3D = g.label(
				p, "%.3f" % fila[3], Vector3(0.52 * d, y, 0.157 * d), 1.12, "#ff3a1c", yaw, g.visor
			)
			precio.modulate = Color(1.6, 0.45, 0.25)
			precio.render_priority = 1
			con_luz_propia.append(precio)
		g.label(p, Copy.t("cartel.precio_litro"), cara * 1.04 + Vector3(0, 2.6, 0), 1.6, "#c9d6f2", yaw)
		g.label(p, Copy.t("cartel.lleno"), cara * 1.04 + Vector3(0, 2.24, 0), 0.9, "#ffffff", yaw)
		g.label(p, Copy.t("cartel.servicios"), cara * 1.04 + Vector3(0, 1.27, 0), 0.74, "#c9d6f2", yaw)


func _ruta() -> void:
	_pieza(self, Vector3(0, -0.082, -23), Vector3(192, 0.101, 8.8), "#43464a")
	for z in [-19.67, -26.33]:
		_pieza(self, Vector3(0, -0.024, z), Vector3(192, 0.007, 0.111), "#dad6cb")
	for x in range(-65, 66, 8):
		_pieza(self, Vector3(x, -0.024, -23), Vector3(3.44, 0.007, 0.15), "#d0c47b")
	for x in range(-42, 43, 6):
		_pieza(self, Vector3(x, 0.33, -27.9), Vector3(0.127, 0.86, 0.132), "#bbb5a0")
		_pieza(self, Vector3(x, 0.613, -27.9), Vector3(0.134, 0.13, 0.136), GOMA)
	# Mojón de la vialidad: placa reflectiva sobre chapa galvanizada, abrazada a un caño.
	g.box(self, Vector3(-7, 0.65, -17.07), Vector3(0.09, 1.34, 0.09), "#8d8b82", true)
	_pieza(self, Vector3(-7, 0.04, -17.07), Vector3(0.3, 0.1, 0.3), "#7e7a70")
	for y in [1.1, 1.7]:
		_pieza(self, Vector3(-7, y, -17.056), Vector3(0.14, 0.045, 0.1), "#5d5f5a")
	g.box(self, Vector3(-7, 1.39, -17.008), Vector3(0.87, 0.97, 0.016), "#9a9d97", true)
	g.letrero(self, "ruta_km", Vector3(-7, 1.39, -16.998))
	g.action(self, Vector3(-7, 1.38, -17), Vector3(1.06, 1.14, 0.25), "ruta", Copy.t("mundo.accion.leer_cartel_ruta"))
	#_columna_sodio(Vector3(-9.6, 0, -17.55))
	# Postes y cables de baja tensión.
	for x in range(-48, 66, 16):
		_pieza(self, Vector3(x, 3.5, -30), Vector3(0.18, 7.35, 0.18), "#594939")
		_pieza(self, Vector3(x, 6.8, -30), Vector3(0.097, 0.12, 2.28), "#554638")
		for z in [-31, -30, -29]:
			var a := Vector3(x, 6.88, z)
			for i in range(1, 7):
				var f := i / 6.0
				var b := Vector3(x + 16 * f, 6.88 - 1.56 * f * (1.0 - f), z)
				_tramo(self, a, b, 0.025, "#181d23")
				a = b


## La columna de la vialidad en el acceso: el único charco de sodio sobre la ruta. Contra los tubos
## fríos del shop y del playón, marca dónde termina la estación y empieza la noche.
func _columna_sodio(pie: Vector3) -> void:
	g.box(self, pie + Vector3(0, 3.6, 0), Vector3(.15, 7.2, .15), METAL, true)
	_tramo(self, pie + Vector3(0, 6.9, 0), pie + Vector3(0, 7.25, -1.5), .05, METAL)
	_pieza(self, pie + Vector3(0, 7.22, -1.62), Vector3(.3, .13, .58), "#3d4042")
	g.box(self, pie + Vector3(0, 7.14, -1.62), Vector3(.22, .04, .42), "#ffc982", false, 2.0)
	var l: OmniLight3D = g.light(self, pie + Vector3(0, 6.7, -1.7), "#ffb766", 2.8, 13.5)
	l.distance_fade_enabled = true
	l.distance_fade_begin = 45.0
	l.distance_fade_length = 15.0
	luces_columnas.append(l)


func _campo() -> void:
	for x in [-18, 18]:
		for z in range(-17, 11, 3):
			_pieza(self, Vector3(x, 0.689, z), Vector3(0.113, 1.51, 0.113), "#635741")
		# El del oeste se abre en el portillo del lomo (relieve.gd).
		for hilo in Relieve.hilos(x):
			for y in [0.31, 0.74, 1.13]:
				_tramo(self, Vector3(x, y, hilo.x), Vector3(x, y, hilo.y), 0.022, METAL)
	# El alambrado del sur se abre en la boca del fondo: ahí no hay poste ni hilos (los pone la tranquerita).
	for x in range(-18, 19, 3):
		if absf(x - BOCA_X) > BOCA_MEDIO:
			_pieza(self, Vector3(x, 0.689, 10), Vector3(0.113, 1.51, 0.113), "#635741")
	for y in [0.31, 0.74, 1.13]:
		_tramo(self, Vector3(-18, y, 10), Vector3(BOCA_X - BOCA_MEDIO, y, 10), 0.022, METAL)
		_tramo(self, Vector3(BOCA_X + BOCA_MEDIO, y, 10), Vector3(18, y, 10), 0.022, METAL)
	# Grupos de álamos entre claros, con un horizonte bajo y luces de estancias. Los dos del sudoeste se
	# corrieron: caían sobre la boca del fondo y sobre el monte del sendero.
	for centro in [
		Vector3(-31, 0, -36), Vector3(17, 0, -47), Vector3(25, 0, 1), Vector3(-46, 0, 6), Vector3(12, 0, 29)
	]:
		for i in 7:
			var pos: Vector3 = centro + Vector3(azar.randf_range(-6, 6), 0, azar.randf_range(-4, 4))
			pos.y = Relieve.altura(pos.x, pos.z)
			var h := azar.randf_range(5, 10)
			_pieza(self, pos + Vector3.UP * h * 0.27, Vector3(0.196, h * 0.611, 0.196), "#322f29")
			var crown: MeshInstance3D = g.cyl(
				self, pos + Vector3.UP * h * 0.685, azar.randf_range(0.8, 1.41), h * 0.675, "#243529", 6
			)
			crown.mesh = crown.mesh.duplicate()
			crown.mesh.top_radius = 0.32
			crown.rotation.z = azar.randf_range(-0.2, 0.19)
			crown.add_to_group("copas")
	# Las dos ventanas de la derecha quedan a un costado del saludo en el surtidor 2.
	for x in [-17.3, -15.4, 21.0, 22.28]:
		ventanas_ranchos.append(g.box(self, Vector3(x, 1.79, -41), Vector3(0.38, 0.28, 0.2), AMBAR, false, 1.4))


func carga(fraccion: float, pico_afuera := false) -> void:
	var f := clampf(fraccion, 0.0, 1.0)
	var cargando := pico_afuera or (f > 0.0 and f < 1.0)
	_importe.text = _visor(CARGA_SUPER * f, 6)
	_litros.text = _visor(CARGA_SUPER * f / PRECIO_SUPER, 6)
	_en_soporte.visible = not cargando
	_en_uso.visible = cargando


## El visor del surtidor 2 con un monto cualquiera: los pesos cargados a ese precio por litro, y el pico
## afuera o colgado. Para los días de «Ahora no» (carga() es siempre treinta de súper).
func despacho(pesos: float, precio: float, pico_afuera: bool) -> void:
	_importe.text = _visor(maxf(pesos, 0.0), 6)
	_litros.text = _visor(maxf(pesos, 0.0) / maxf(precio, .01), 6)
	_en_soporte.visible = not pico_afuera
	_en_uso.visible = pico_afuera


func campera(visible: bool) -> void:
	_jean.visible = visible


func _huella(padre: Node3D, pos: Vector3, ancho: Vector2, tinte: Color, opacidad: float) -> void:
	var img := Image.create(32, 48, false, Image.FORMAT_RGBA8)
	for y in 48:
		var reflejo := azar.randf_range(.18, 1.0) if opacidad < .65 else 1.0
		for x in 32:
			var a := maxf(0.0, 1.0 - Vector2(x / 16.0 - 1.0, y / 24.0 - 1.0).length_squared())
			img.set_pixel(x, y, Color(tinte, a * opacidad * reflejo))
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = ImageTexture.create_from_image(img)
	var plano := PlaneMesh.new()
	plano.size = ancho
	var huella := MeshInstance3D.new()
	huella.material_override = mat
	huella.mesh = plano
	huella.position = pos
	huella.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(huella)


## El vidrio refleja la marquesina y los tubos del shop por proyección sobre sus
## planos reales. No necesita otra cámara. La luna de atrás deja ver la campera.
var _vidrio_autos: ShaderMaterial


func _cristal() -> ShaderMaterial:
	# Mismos uniformes para todas las visitas. Los reflejos usan la posición mundial.
	if _vidrio_autos:
		return _vidrio_autos
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix;
void fragment() {
	vec3 p = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 dir = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, NORMAL);
	float sesgo = pow(1.0 - clamp(abs(dot(VIEW,NORMAL)), 0.0, 1.0), 3.0);
	vec3 color = mix(vec3(.062,.119,.173), vec3(.24,.35,.44), smoothstep(-.18,.73,dir.y));
	float brillo = 0.0;
	if (dir.y > .05) {
		vec2 c = p.xz + (3.62 - p.y) * dir.xz / dir.y;
		vec2 techo = abs(c - vec2(0., -10.));
		float borde = max(techo.x - 7.9, techo.y - 3.2);
		float losa = 1. - smoothstep(-.06,.06,borde);
		vec2 distancia = abs(vec2(abs(techo.x - 3.525) - 1.775, techo.y - 1.6));
		float tubo = max(distancia.x, distancia.y);
		brillo = losa * (.055 + .74*(1.-smoothstep(.21,.41,tubo)) + .12*(1.-smoothstep(.38,.85,tubo)));
	}
	if (dir.z > .05) {
		vec2 c = p.xy + (-4. - p.z) * dir.xy / dir.z;
		float frente = 1. - smoothstep(4.9,5.1,abs(c.x));
		float linea = abs(c.y - 3.44);
		brillo += frente * (.42*(1.-smoothstep(.18,.33,linea)) + .16*(1.-smoothstep(.78,1.,abs(c.y-1.5))));
	}
	// Dos brillos sesgados de baja resolución, como en los vidrios polarizados de época.
	float banda = fract((dir.x + dir.z * .8 - .43*dir.y)*1.45 + .08);
	float reflejo = (1.-smoothstep(.047,.079, abs(banda-.42))) * .16;
	reflejo += (1.-smoothstep(.012,.029, abs(banda-.53))) * .1;
	brillo += reflejo;
	// Salpicaduras fijas al cristal. La luz cambia al rodear el auto.
	vec2 trama = UV * vec2(134.,50.);
	vec2 celda = floor(trama);
	float azar = fract(sin(dot(celda,vec2(14.13,73.57)))*387.13);
	vec2 uv = fract(trama)-vec2(.5, .3+.4*azar);
	float gota = step(.87,azar)*(1.-smoothstep(.12,.3,length(uv)));
	color += vec3(.77,.94,1.) * (brillo + .18*sesgo + .24*gota);
	ALBEDO = color;
	ALPHA = clamp(.41 + .37*sesgo + .42*brillo + .25*gota, .28,.88);
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = shader
	_vidrio_autos = mat
	return mat


## Una sola superficie por cristal, con ventanillas trapezoidales hasta los parantes.
func _vidrio(nombre: String, cristal: Material, p: Vector3, giro: Basis, base: Vector2, abajo: Vector2):
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ancho := base.x
	var alto := base.y
	var vertices := [
		Vector3(-ancho * .5, alto * .5, 0),
		Vector3(ancho * .5, alto * .5, 0),
		Vector3(abajo.x, -alto * .5, 0),
		Vector3(abajo.y, -alto * .5, 0)
	]
	var uvs := [Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN, Vector2.ONE]
	for i in [0, 1, 2, 2, 1, 3]:
		st.set_normal(Vector3.BACK)
		st.set_uv(uvs[i])
		st.add_vertex(vertices[i])
	var vidrio := MeshInstance3D.new()
	vidrio.name = nombre
	coche.add_child(vidrio)
	vidrio.transform = Transform3D(giro, p)
	vidrio.mesh = st.commit()
	vidrio.material_override = cristal
	vidrio.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _cabina() -> void:
	var cristal := _cristal()
	_vidrio(
		"Luneta",
		cristal,
		Vector3(0, 1.148, 1.154),
		Basis(Vector3.RIGHT, -.733),
		Vector2(1.48, .606),
		Vector2(-.74, .74)
	)
	_vidrio(
		"Parabrisas",
		cristal,
		Vector3(0, 1.15, -.89),
		Basis(Vector3.RIGHT, .796),
		Vector2(1.49, .647),
		Vector2(-.745, .745)
	)
	# Alfombra oscura sobre la chapa y los bajos de las butacas.
	_pieza(coche, Vector3(0, .967, .109), Vector3(1.47, .029, 2.256), "#23242b")
	# Burletes de goma, escobillas, espejo y volante.
	_pieza(coche, Vector3(0, 1.355, -.698), Vector3(1.46, .037, .041), GOMA)
	_pieza(coche, Vector3(0, 1.35, .949), Vector3(1.45, .028, .034), GOMA)
	_pieza(coche, Vector3(0, 1.302, -.602), Vector3(.028, .13, .026), GOMA)
	_pieza(coche, Vector3(0, 1.261, -.6), Vector3(.246, .078, .041), GOMA)
	_pieza(coche, Vector3(0, 1.261, -.577), Vector3(.21, .058, .012), "#7a8d93")
	for x in [-.35, .35]:
		_tramo(coche, Vector3(x - .235, .984, -1.093), Vector3(x + .099, 1.024, -1.054), .014, METAL)
		_tramo(coche, Vector3(x - .243, 1.004, -1.077), Vector3(x + .29, 1.04, -1.043), .019, GOMA)
	var volante := MeshInstance3D.new()
	var aro := TorusMesh.new()
	aro.inner_radius = .15
	aro.outer_radius = .174
	aro.rings = 16
	aro.ring_segments = 5
	volante.mesh = aro
	volante.material_override = g.material(GOMA)
	volante.rotation.x = 1.16
	volante.position = Vector3(-.35, 1.054, -.604)
	coche.add_child(volante)
	_pieza(coche, volante.position, Vector3(.335, .045, .035), GOMA)
	_pieza(coche, volante.position, Vector3(.104, .072, .063), METAL)
	# Calco de la selección en la esquina derecha de la luneta, fuera de la pista.
	var calco := Basis(Vector3.RIGHT, -.733)
	var centro := Vector3(.534, 1.051, 1.248)
	for i in [-1, 0, 1]:
		_pieza(
			coche,
			centro + calco * Vector3(0, i * .031, 0),
			Vector3(.163, .031, .003),
			"#72b3d8" if i else "#efe7ce",
			calco
		)
	_pieza(coche, centro + calco * Vector3(0, 0, .003), Vector3(.024, .023, .003), "#efb632", calco)
	for lado in [-1, 1]:
		var borde := Vector2(-1.223, 1.186) if lado < 0 else Vector2(-1.186, 1.223)
		_vidrio(
			"Ventanilla" + str(lado),
			cristal,
			Vector3(.728 * lado, 1.154, .127),
			Basis(Vector3.UP, lado * PI / 2),
			Vector2(1.65, .426),
			borde
		)
		_pieza(coche, Vector3(.837 * lado, 1.029, -.809), Vector3(.155, .076, .011), "#7c9095")
		_pieza(coche, Vector3(.34 * lado, .986, -.387), Vector3(.53, .062, .43), "#343338")
		_pieza(coche, Vector3(.728 * lado, 1.314, .108), Vector3(.026, .03, 1.77), GOMA)
		_pieza(coche, Vector3(.34 * lado, 1.065, -.19), Vector3(.55, .35, .15), "#3a3a3b")
		_pieza(coche, Vector3(.34 * lado, 1.267, -.19), Vector3(.33, .14, .12), "#2b2d31")
		_pieza(coche, Vector3(.75 * lado, 1.346, .084), Vector3(.045, .039, 1.695), "#d8d0b7")
	_pieza(coche, Vector3(0, 1.015, .67), Vector3(1.38, .2, .18), "#303030")
	_pieza(coche, Vector3(0, .947, 1.03), Vector3(1.42, .042, .66), "#292926")
	# Acurrucada en el asiento de atrás, de espaldas a la luneta. Del lado del shop
	# se ve el pelo sobre el brazo. A las 03:12 sólo queda la campera con el mismo sol.
	coche.add_child(_dormida)
	_dormida.name = "Dormida"
	_dormida.hide()
	# Las piernas quedan quietas; el torso, la cabeza y el pelo cuelgan de la cadera para respirar y
	# acomodarse (personas.gd los mueve). El pivote es la cadera, sobre el asiento.
	var cuerpo := Node3D.new()
	cuerpo.name = "Cuerpo"
	cuerpo.position = Vector3(.12, 1.09, .46)
	_dormida.add_child(cuerpo)
	var o := cuerpo.position
	_pieza(cuerpo, Vector3(-.12, 1.104, .47) - o, Vector3(.56, .28, .34), "#41638d", Basis(Vector3.BACK, -.13))
	_pieza(_dormida, Vector3(.29, 1.076, .43), Vector3(.35, .22, .35), "#303442")
	_tramo(_dormida, Vector3(.17, 1.1, .48), Vector3(.48, 1.15, .21), .195, "#333949")
	_tramo(_dormida, Vector3(.48, 1.15, .21), Vector3(.47, .99, -.01), .15, "#303442")
	_tramo(cuerpo, Vector3(-.24, 1.19, .46) - o, Vector3(-.55, 1.04, .35) - o, .135, "#53759a")
	_pieza(cuerpo, Vector3(-.48, 1.154, .36) - o, Vector3(.162, .154, .18), "#b47e64")
	var pelo: MeshInstance3D = g.cyl(cuerpo, Vector3(-.47, 1.173, .446) - o, .136, .204, "#30201d", 10)
	pelo.rotation.z = 1.17
	_tramo(cuerpo, Vector3(-.41, 1.17, .53) - o, Vector3(-.53, 1.06, .61) - o, .087, "#37231f")
	var sol_dormida: MeshInstance3D = g.cyl(cuerpo, Vector3(-.17, 1.122, .648) - o, .054, .015, "#ffb334", 10)
	sol_dormida.rotation.x = PI / 2
	# Un repasador a cuadros metido en el filo de la ventanilla de atrás, del lado del shop: tapa la cara
	# desde cerca y deja ver el pelo sobre el brazo desde la caja.
	var repasador := Node3D.new()
	repasador.name = "Repasador"
	_dormida.add_child(repasador)
	_pieza(repasador, Vector3(-.705, 1.27, .42), Vector3(.012, .19, .5), "#c9c2ae")
	for k in 4:
		_pieza(repasador, Vector3(-.712, 1.27, .21 + k * .14), Vector3(.008, .19, .035), "#a5463f")
	for k in 3:
		_pieza(repasador, Vector3(-.712, 1.2 + k * .06, .42), Vector3(.008, .018, .5), "#a5463f")
	_pieza(repasador, Vector3(-.7, 1.37, .42), Vector3(.03, .016, .5), "#b8b19d")
	# Sol bordado en la espalda. Se reconoce a través de la luneta al acercarse.
	coche.add_child(_jean)
	_jean.position = Vector3(-.175, 1.001, .85)
	_jean.visible = false
	const TELA := "#41638d"
	const COSTURA := "#7c94ac"
	_pieza(_jean, Vector3.ZERO, Vector3(.58, .47, .18), TELA)
	_pieza(_jean, Vector3(0, .25, -.018), Vector3(.289, .059, .135), "#53759a")
	_pieza(_jean, Vector3(0, .193, .098), Vector3(.57, .014, .012), COSTURA)
	for lado in [-1, 1]:
		_pieza(_jean, Vector3(lado * .29, .127, 0), Vector3(.146, .15, .182), TELA, Basis(Vector3.BACK, -.37 * lado))
		_tramo(_jean, Vector3(lado * .31, .114, 0), Vector3(lado * .44, -.02, -.008), .119, "#32506f")
	_pieza(_jean, Vector3(-.43, -.022, -.177), Vector3(.118, .145, .43), TELA)
	_pieza(_jean, Vector3(-.43, -.02, -.412), Vector3(.128, .152, .056), COSTURA)
	var sol: MeshInstance3D = g.cyl(_jean, Vector3(0, .077, .101), .063, .017, "#ffb334", 12)
	sol.rotation.x = PI / 2
	sol.material_override = g.material("#ffc150", .46)
	for i in 12:
		var d := TAU * i / 12.0
		var pieza: MeshInstance3D = g.box(
			_jean, Vector3(.088 * sin(d), .077 + .088 * cos(d), .104), Vector3(.011, .039, .01), "#ffbf48", false, .46
		)
		pieza.rotation.z = -d


func _colision(auto_activo: bool) -> void:
	for pieza in coche.get_children():
		if pieza is StaticBody3D:
			pieza.collision_layer = 1 if auto_activo else 0
	_accion_auto.collision_layer = 2 if auto_activo else 0


func estacionar(estado: String) -> void:
	if _trayecto and _trayecto.is_valid():
		_trayecto.kill()
	moviendo = false
	_estado = estado
	_dormida.visible = estado == "descanso"
	coche.visible = estado != "ruta"
	_faros.visible = false
	_pilotos.visible = estado == "dos"
	_colision(coche.visible)
	match estado:
		"ruta":
			coche.position = POS_RUTA
			coche.rotation.y = PI / 2
		"dos":
			coche.position = POS_DOS
			coche.rotation.y = ANG_DOS
		"descanso":
			coche.position = POS_DESCANSO
			coche.rotation.y = PI


# Cada punto contiene X, Z, dirección de marcha y longitud de su tangente.
func _recorrido(puntos_de_paso: Array, segundos: float, reversa := false, frenar := true) -> void:
	var camino := Curve3D.new()
	camino.bake_interval = .08
	for paso in puntos_de_paso:
		var dir: Vector3 = Vector3(-sin(paso.z), 0, -cos(paso.z)) * paso.w
		camino.add_point(Vector3(paso.x, 0, paso.y), -dir, dir)
	var interpolador := _trayecto.tween_method(_rodar.bind(camino, reversa), 0.0, camino.get_baked_length(), segundos)
	interpolador.set_trans(Tween.TRANS_SINE)
	interpolador.set_ease(Tween.EASE_IN_OUT if frenar else Tween.EASE_IN)


func _rodar(distancia: float, curva: Curve3D, reversa: bool) -> void:
	var pos := curva.sample_baked(distancia, true)
	var avance := coche.position.distance_to(pos)
	var rumbo := curva.sample_baked(distancia + .075) - curva.sample_baked(distancia - .075)
	coche.position = pos
	coche.rotation.y = atan2(-rumbo.x, -rumbo.z) + (PI if reversa else 0.0)
	for rueda in _ruedas:
		rueda.rotate_object_local(Vector3.UP, (-1.0 if reversa else 1.0) * avance / .312)


func trasladar(estado: String) -> void:
	if _estado == estado and not moviendo:
		return
	if _trayecto and _trayecto.is_valid():
		_trayecto.kill()
	_trayecto = create_tween()
	moviendo = true
	_colision(false)
	coche.visible = true
	_faros.visible = true
	_pilotos.visible = true
	match _estado + "-" + estado:
		"ruta-dos":
			_recorrido([Vector4(39, -21, PI / 2, 6), Vector4(15.5, -20.8, 1.75, 3), ENTRA_ESTE] + AL_PICO, 5.0)
		"dos-descanso":
			_recorrido(
				[
					Vector4(POS_DOS.x, POS_DOS.z, ANG_DOS, 1.16),
					Vector4(6.55, -12.1, .29, 1.56),
					Vector4(.9, -14.6, PI / 2, 3),
					Vector4(-6.5, -14.47, 1.75, 2.19),
					Vector4(-10.8, -8.27, PI, 3),
					Vector4(-10.8, -1.62, PI, 2)
				],
				5.8
			)
		"descanso-ruta":
			_recorrido(
				[Vector4(-10.8, -1.62, 0, 2), Vector4(-10.8, -5.62, 0, 1.32), Vector4(-14.27, -9.01, PI / 2, 1.97)],
				2.0,
				true
			)
			_trayecto.tween_interval(.23)
			_recorrido(
				[
					Vector4(-14.27, -9.01, -PI / 2, 3.12),
					Vector4(-9.04, -14.75, 0, 3.37),
					Vector4(-15.3, -21, PI / 2, 4.74),
					Vector4(-39, -21, PI / 2, 6)
				],
				3.27,
				false,
				false
			)
		_:
			estacionar(estado)
			return
	_trayecto.tween_callback(estacionar.bind(estado))
