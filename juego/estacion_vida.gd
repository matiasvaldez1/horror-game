extends Node3D
## La vida de la estación (4.1): lo verde y lo cuidado del playón, sin tocar su planta, sus colisiones de
## paso, las rutas de la gente y de los autos ni las vistas que importan. Sergio riega: un paraíso en flor
## con su mesa de cemento, su banco y el bicicletero en el patio del este, la parra entre el shop y el baño con el sillón,
## el bebedero y la manguera, malvones en la jardinera del muro ciego y en latas, cubiertas pintadas de
## blanco y un aguaribay junto al alambrado, la madreselva del cerco, una santa rita en la pared del
## baño, yuyos en los bordes del hormigón, hojas que caen y torcazas en el cable.
##
## Costo: todo lo sólido son seis mallas con color por vértice (el mismo programa de las «Fundidas»: los
## dos árboles y una por zona), cuatro de manchas de apoyo y una que no se ve y es la única que proyecta
## sombra (la moteada de las copas). Todo lo que es hoja, flor o yuyo son cartas de un solo material, en
## un MultiMesh por sector. Sin luces. Ninguna malla queda al alcance del foco de la caja. Nada cuelga de las raíces que funde turno._fundir_quietos(): las piezas ya nacen
## juntas. Medido: entre 10 y 22 llamadas de dibujo más por vista en Alta (docs/auditorias/4.1).
##
##   montar(juego)        arma todo (con `-- --sin-vida` o TN_SIN_VIDA=1 no arma nada: el playón de antes;
##                        con `-- --sin-relieve` tampoco: es el mundo entero de la 4.0.3)
##   accion(id)           el bebedero y la manguera (el banco y el sillón son asientos de descanso.gd)
##   calidad(fila)        menos cartas y menos alcance en los perfiles bajos (turno.aplicar_calidad)
##   piezas, puntos()     qué ocupa cada cosa, para pruebas/prueba_estacion_vida.gd
const Copy = preload("res://copy.gd")
const Titulo = preload("res://titulo.gd")
const PlanoFinal = preload("res://plano_final.gd")
const Relieve = preload("res://relieve.gd")

# --- Dónde va cada cosa. X crece al este, Z al sur; el norte (la ruta) es -Z. ---
## El patio del este: entre el baño, el auto de Nico y el alambrado.
const PARAISO := Vector3(14.1, 0, 1.0)
const MESA := Vector3(16.0, 0, 3.6)
const BANCO := Vector3(15.6, 0, 8.3)
const TACHO := Vector3(17.15, 0, 5.6)
## Contra el alambrado: entre los dos no queda un hueco por donde meterse, y del lado del banco se pasa.
const CHULENGO := Vector3(17.52, 0, 7.5)
## La vereda baja que une el playón, la puerta del baño y el patio (en planta). Empieza al este de las
## últimas pisadas del baño (tareas.gd), que se pintan en el pavimento, y bordea el auto de Nico.
const VEREDA := [
	Rect2(12.1, -4.7, 1.15, 3.78),
	Rect2(10.19, -.92, 3.06, 1.86),
	Rect2(12.45, .94, .8, 5.06),
	Rect2(12.45, 6.0, 2.75, 1.0)
]
const VEREDA_ALTO := .02
## El bicicletero, contra el alambrado, a la sombra del paraíso.
const BICICLETERO := Vector3(17.45, 0, 1.2)
## El cerco verde: el tramo del alambrado del este que da al patio (de qué Z a qué Z).
const CERCO := Vector2(-1.6, 9.7)
## La entrada del este: las cubiertas y el aguaribay, contra el alambrado y lejos de la esquina por
## donde se sale caminando a la banquina.
const AGUARIBAY := Vector3(17.4, 0, -7.6)
const CUBIERTAS := [-15.4, -13.9, -12.4, -10.9, -9.5]
const CUBIERTAS_X := 17.25
## El rincón de la parra: el hueco entre el shop y el baño, del lado del baño (el lado del shop entra en
## el plano 3 de la portada y queda pelado).
const PARRA := [Vector3(6.45, 0, -3.75), Vector3(8.72, 0, -3.75), Vector3(6.45, 0, .59), Vector3(8.48, 0, .59)]
const PARRA_ALTO := 2.45
const SILLON := Vector3(7.15, 0, -1.28)
const SILLON_MIRA := Vector3(-1.0, 0, -14.3)
const BEBEDERO := Vector3(8.62, 0, -2.35)
const CANILLA := Vector3(6.95, 0, .61)
## La vereda: la jardinera contra el muro ciego (entre la esquina y la silla; debajo de los paños no va
## nada: ahí se para la gente) y una lata a la vuelta de la esquina, contra la pared del oeste.
const JARDINERA := Rect2(-4.97, -4.42, .72, .3)
const LATA := Vector3(-5.23, 0, -3.7)
## La pared del baño que da al playón: la santa rita (de qué X a qué X). Ahí no la alcanza el foco de la
## caja (una luz con sombra que toca una malla es otra pasada de esa malla) y al pie queda libre el paso
## a la rejilla.
const SANTA_RITA := Vector2(9.1, 11.9)
const PARED_BANO := -4.07

# --- Los pájaros ---
## Torcazas: dónde se posan. La primera percha de cada bandada es la suya; las otras, adonde se van.
## El cable es el de la calle de postes (playa.gd, z -29 a -31): el tramo del poste de x 0 al de x 16.
const PERCHAS := {
	"cable": [Vector3(5.0, 0, -29.0), Vector3(12.5, 0, -29.0)],
	"cable_este": [Vector3(20.0, 0, -30.0), Vector3(28.0, 0, -30.0)],
	"techo_bano": [Vector3(9.4, 3.5, -3.95), Vector3(11.7, 3.5, -3.95)],
	"marquesina": [Vector3(2.5, 4.57, -13.2), Vector3(7.2, 4.57, -13.2)],
	# Adonde se van a dormir: lejos y alto, del otro lado de la ruta. Ahí dejan de dibujarse.
	"lejos": [Vector3(64.0, 15.0, -52.0), Vector3(72.0, 17.0, -58.0)],
}
## [percha, adónde se van, cuántas, a cuántos metros (en planta) de Nico se vuelan]. Las del cable se van
## cuando él cruza a la banquina de enfrente; las del techo del baño, recién cuando les pasa por debajo.
const BANDADAS := [["cable", "cable_este", 5, 9.5], ["techo_bano", "marquesina", 3, 4.5]]
## Cuánto tardan en volver a su percha, con Nico lejos.
const VUELTA := 45.0
## Cuántas hojas del paraíso están siempre cayendo.
const CAEN := 6
## De noche duermen en otro lado (las mismas horas de animales.gd).
const NOCHE := Vector2(1230.0, 390.0)

# --- Colores ---
const CEMENTO := "#aaa79b"
const CEMENTO_VIEJO := "#97948a"
const CAL := "#dcd9cd"
const CORTEZA := "#7a6853"
const QUEBRACHO := "#5a4636"
const TIERRA := "#4f3f2d"
const LADRILLO := "#9c5a3c"
const HIERRO := "#3a3f41"
const ALAMBRE := "#6f7273"
const VERDE_BANCO := "#2f5d46"
const VERDES := ["#5c8a3a", "#6b9a42", "#78a84a", "#528036"]
const VERDES_GRISES := ["#6f8a5c", "#7c9866", "#648052"]
const LILAS := ["#b9a4cf", "#a892c4", "#cbb9dc"]
const MALVONES := ["#c9342b", "#d8463a", "#e07a8f", "#c2378a"]
const MAGENTAS := ["#c2378a", "#d4569c", "#b02f7c"]
const CREMAS := ["#e9dfb0", "#f1ead0"]
const SECOS := ["#8a8a48", "#6f7f3e", "#9a8f55", "#7b8a45"]
## Las celdas del atlas de cartas (4 x 2): qué dibujo lleva cada una.
enum { RACIMO, HOJA_PARRA, ENREDADERA, FLOR, MATA, LAZO, RAMITA, HOJA }
## Desde acá al sur la cámara ya está en el fondo: lo que tapa el edificio no se dibuja (cercania.gd).
const SUR_OCULTA := 24.0
const SUR_MUESTRA := 20.0
## Hasta dónde se dibuja cada cosa, en Alta.
const RANGO_CARTAS := 62.0
const RANGO_SOLIDO := 85.0
const RANGO_COPAS := 125.0

static var activo := true

var j
var g
var azar := RandomNumberGenerator.new()
## Lo que ocupa cada cosa: [nombre, AABB, si frena]. Para la prueba y para el plano.
var piezas: Array = []
## Los cuerpos (capa 1): un solo StaticBody3D con una caja por cosa.
var cuerpo := StaticBody3D.new()
## Las mallas por zona y los MultiMesh de cartas por sector, con nombre: nadie más las toca.
var mallas := {}
var verdes := {}
## Lo que no se ve desde el fondo (lo tapa el edificio): la vereda, el rincón y la entrada.
var norte := Node3D.new()
var patio := Node3D.new()
var _lotes := {}
var _cartas := {}
var _sombras := {}
var _cubo: Array
var _bola_base: Array
var _mat_liso: StandardMaterial3D
var _mat_verde: ShaderMaterial
var _mat_sombra: StandardMaterial3D
## Las hojas que caen: [{t, dura, desde, deriva, giro}], y si están cayendo.
var _caen: Array = []
var caen := false
var _aves: Array = []
var _bandadas: Array = []
var _multi_aves: MultiMesh
var _nodo_aves: MultiMeshInstance3D
var _areas := {}
var _tomo := false
var _vuelta_t := 0.0
var _t := 0.0
var _reloj := 0.0
var _densidad := 1.0
var _alcance := 1.0
## Las muestras de sus materiales bajo cada combinación de luces: sólo se dibujan detrás de una carga.
var _muestras := Node3D.new()
var _cargando := false
var _suspendidas := false
var _turno := 0
## Para la prueba: cuántas veces se volaron.
var vuelos := 0


func montar(juego) -> void:
	j = juego
	g = j.g
	name = "Verde"
	# Sin relieve tampoco: `--sin-relieve` deja el mundo entero de la 4.0.3, para comparar.
	activo = (Relieve.activo and not ("--sin-vida" in OS.get_cmdline_user_args() or OS.has_environment("TN_SIN_VIDA")))
	# Los contenedores entran al árbol siempre (vacíos, si está apagada): un nodo suelto se pierde al salir.
	cuerpo.name = "vida_cuerpos"
	add_child(cuerpo)
	norte.name = "al_norte"
	add_child(norte)
	patio.name = "patio"
	add_child(patio)
	_muestras.name = "muestras"
	_muestras.visible = false
	add_child(_muestras)
	if not activo:
		set_process(false)
		return
	azar.seed = 41118
	_cubo = BoxMesh.new().get_mesh_arrays()
	var esfera := SphereMesh.new()
	esfera.radius = 1.0
	esfera.height = 2.0
	esfera.radial_segments = 8
	esfera.rings = 4
	_bola_base = esfera.get_mesh_arrays()
	_materiales()
	_patio()
	_vereda_este()
	_cerco()
	_entrada()
	_rincon()
	_vereda()
	_bano()
	_yuyos()
	_hojas_que_caen()
	_cerrar()
	_guardar_hojas()
	_pajaros()
	_armar_muestras()


# --- Materiales ---


func _materiales() -> void:
	# El mismo programa de las piezas fundidas (taller.fundir_todo): nada nuevo que compilar.
	_mat_liso = StandardMaterial3D.new()
	_mat_liso.vertex_color_use_as_albedo = true
	_mat_liso.vertex_color_is_srgb = true
	_mat_liso.roughness = .92
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode cull_disabled, world_vertex_coords, specular_disabled;
// Las cartas de lo verde: un atlas de 4 x 2 dibujos (rojo: claridad; verde: cuánto queda blanco sin
// teñir), el color de cada instancia y, en sus datos, [celda, fase, cuánto la mueve el viento, si está
// plantada (se mueve la punta) o cuelga entera].
uniform sampler2D atlas : filter_linear_mipmap, repeat_disable;
uniform vec2 viento = vec2(0.0);
varying vec3 tinte;
void vertex() {
	float alto = 1.0 - UV.y;
	float celda = floor(INSTANCE_CUSTOM.r + 0.5);
	UV = (UV + vec2(mod(celda, 4.0), floor(celda / 4.0))) * vec2(0.25, 0.5);
	// El color de la instancia llega tal cual: un punto de contraste y nada más (con 2,2 queda negro).
	tinte = pow(COLOR.rgb, vec3(1.3));
	float fase = INSTANCE_CUSTOM.g * 6.283 + dot(VERTEX.xz, vec2(0.37, 0.21));
	float vaiven = sin(TIME * 1.6 + fase) * 0.6 + sin(TIME * 3.7 + fase * 1.7) * 0.25;
	float peso = INSTANCE_CUSTOM.b * mix(1.0, alto * alto, INSTANCE_CUSTOM.a);
	vec2 empuje = viento * (0.75 + 0.35 * vaiven) + vec2(0.02 * vaiven);
	VERTEX.xz += empuje * peso;
	VERTEX.y += 0.012 * vaiven * peso * (1.0 - INSTANCE_CUSTOM.a);
}
void fragment() {
	vec4 t = texture(atlas, UV);
	ALBEDO = mix(tinte * t.r, vec3(t.r), t.g);
	// La hoja recibe la luz de arriba por las dos caras: una carta vista de atrás no queda negra.
	NORMAL = normalize(NORMAL * 0.3 + (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	ROUGHNESS = 1.0;
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.45;
}
"""
	_mat_verde = ShaderMaterial.new()
	_mat_verde.shader = sh
	_mat_verde.set_shader_parameter("atlas", ImageTexture.create_from_image(_atlas()))
	# La mancha de apoyo debajo de cada cosa: un óvalo oscuro pegado al piso, sin luz. Las mismas banderas
	# que las huellas del playón (playa._huella): comparten programa, nada nuevo que compilar.
	var mancha := GradientTexture2D.new()
	mancha.fill = GradientTexture2D.FILL_RADIAL
	mancha.fill_from = Vector2(.5, .5)
	mancha.fill_to = Vector2(1.0, .5)
	mancha.width = 32
	mancha.height = 32
	var caida := Gradient.new()
	caida.set_color(0, Color(0, 0, 0, .45))
	caida.set_color(1, Color(0, 0, 0, 0))
	caida.add_point(.6, Color(0, 0, 0, .25))
	mancha.gradient = caida
	_mat_sombra = StandardMaterial3D.new()
	_mat_sombra.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_sombra.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_sombra.albedo_texture = mancha


## Un óvalo girado en la imagen: `claro` es la claridad (canal rojo) y `blanco`, cuánto queda sin teñir.
func _ovalo(img: Image, origen: Vector2i, c: Vector2, r: Vector2, giro: float, claro: float, blanco := 0.0) -> void:
	var tope := ceili(maxf(r.x, r.y)) + 1
	var cs := cos(giro)
	var sn := sin(giro)
	for y in range(maxi(0, floori(c.y) - tope), mini(64, ceili(c.y) + tope + 1)):
		for x in range(maxi(0, floori(c.x) - tope), mini(64, ceili(c.x) + tope + 1)):
			var d := Vector2(x + .5, y + .5) - c
			var q := Vector2(d.x * cs + d.y * sn, -d.x * sn + d.y * cs) / r
			var m := q.length_squared()
			if m <= 1.0:
				# El borde, un punto más oscuro: la hoja se recorta contra la de atrás.
				var v := claro * (1.0 - .22 * m)
				img.set_pixel(origen.x + x, origen.y + y, Color(v, blanco, v, 1.0))


## Una hoja finita y curva que sale de `pie` (yuyos, lazos de amor).
func _brizna(
	img: Image, origen: Vector2i, pie: Vector2, punta: Vector2, ancho: float, claro: float, raya := 0.0
) -> void:
	var pasos := int(pie.distance_to(punta) * 1.5) + 2
	var lado := (punta - pie).orthogonal().normalized()
	for k in pasos + 1:
		var f := float(k) / pasos
		var comba := lado * sin(f * PI) * (punta.x - pie.x) * .18
		var p := pie.lerp(punta, f) + comba
		var medio := maxf(ancho * (1.0 - f * .85), .55)
		for dx in range(-ceili(medio), ceili(medio) + 1):
			var x := int(p.x) + dx
			var y := int(p.y)
			if x < 0 or x > 63 or y < 0 or y > 63 or absf(dx) > medio:
				continue
			var centro := 1.0 - absf(dx) / maxf(medio, .6)
			var blanco := raya if centro > .55 else 0.0
			img.set_pixel(origen.x + x, origen.y + y, Color(claro * lerpf(.72, 1.0, f), blanco, claro, 1.0))


## El atlas de cartas, pintado una vez: ocho dibujos de 64 x 64 en gris, que cada instancia tiñe.
func _atlas() -> Image:
	var img := Image.create(256, 128, false, Image.FORMAT_RGBA8)
	img.fill(Color(.6, 0, .6, 0))
	var r := RandomNumberGenerator.new()
	r.seed = 2006
	var o := Vector2i.ZERO
	# 0 · Racimo: folíolos del paraíso a los dos lados de tres raquis.
	for raquis in 5:
		var a := -1.1 + raquis * .55 + r.randf_range(-.12, .12)
		var dir := Vector2(sin(a), -cos(a))
		var base := Vector2(32, 44) + dir * 4.0
		for k in 6:
			var p := base + dir * (4.0 + k * 5.6)
			for lado in [-1.0, 1.0]:
				var q: Vector2 = p + dir.orthogonal() * lado * 4.6
				_ovalo(img, o, q, Vector2(5.2, 2.5), a + lado * .95 + PI * .5, r.randf_range(.66, 1.0))
	# 1 · Hojas de parra: tres hojas de cinco lóbulos.
	o = Vector2i(64, 0)
	for hoja in [[Vector2(21, 24), 15.0, .2], [Vector2(43, 38), 16.0, -.5], [Vector2(22, 47), 12.0, 1.1]]:
		var c: Vector2 = hoja[0]
		var radio: float = hoja[1]
		var claro := r.randf_range(.78, 1.0)
		for l in 5:
			var a: float = hoja[2] + (l - 2) * .62
			var punta := c + Vector2(sin(a), -cos(a)) * radio * .55
			_ovalo(img, o, punta, Vector2(radio * .34, radio * .56), a, claro * (.9 if l % 2 else 1.0))
		_ovalo(img, o, c, Vector2(radio * .5, radio * .5), 0.0, claro)
	# 2 · Enredadera: hojas redondas apretadas, con huecos.
	o = Vector2i(128, 0)
	for k in 30:
		var p := Vector2(r.randf_range(6, 58), r.randf_range(6, 58))
		if (p - Vector2(32, 32)).length() > 29.0:
			continue
		_ovalo(
			img,
			o,
			p,
			Vector2(r.randf_range(4.4, 6.6), r.randf_range(3.6, 5.2)),
			r.randf() * TAU,
			r.randf_range(.6, 1.0)
		)
	# 3 · Flores: un manojo de flores chicas, con el centro apenas más oscuro.
	o = Vector2i(192, 0)
	for k in 11:
		var a := k * 2.4
		var p := Vector2(32, 32) + Vector2(cos(a), sin(a)) * (4.0 + k * 1.9)
		var claro := r.randf_range(.86, 1.0)
		for petalo in 5:
			var b := petalo * TAU / 5.0 + k
			_ovalo(img, o, p + Vector2(cos(b), sin(b)) * 3.1, Vector2(3.0, 3.0), 0.0, claro)
		_ovalo(img, o, p, Vector2(1.6, 1.6), 0.0, claro * .62)
	# 4 · Mata: briznas en abanico desde el pie.
	o = Vector2i(0, 64)
	for k in 16:
		var x := r.randf_range(-24, 24)
		_brizna(
			img,
			o,
			Vector2(32 + x * .22, 63),
			Vector2(32 + x, r.randf_range(4, 34)),
			r.randf_range(1.1, 2.0),
			r.randf_range(.7, 1.0)
		)
	# 5 · Lazo de amor: cintas que se arquean, con la raya clara al medio.
	o = Vector2i(64, 64)
	for k in 11:
		var x := -28.0 + k * 5.6 + r.randf_range(-1.5, 1.5)
		_brizna(img, o, Vector2(32 + x * .12, 60), Vector2(32 + x, r.randf_range(8, 30) + absf(x) * .7), 2.6, .95, .75)
	# 6 · Ramita: hebras que cuelgan, con hojitas a los dos lados (el aguaribay).
	o = Vector2i(128, 64)
	for k in 6:
		var x := 8.0 + k * 9.6 + r.randf_range(-2, 2)
		var largo := r.randf_range(40, 60)
		for paso in int(largo / 4.0):
			var p := Vector2(x + sin(paso * .5 + k) * 1.6, 2.0 + paso * 4.0)
			for lado in [-1.0, 1.0]:
				_ovalo(img, o, p + Vector2(lado * 3.0, 1.0), Vector2(3.4, 1.5), lado * .5, r.randf_range(.68, 1.0))
	# 7 · Una hoja sola: las que caen y las que quedaron en el piso.
	o = Vector2i(192, 64)
	_ovalo(img, o, Vector2(32, 32), Vector2(23, 10.5), .35, 1.0)
	_ovalo(img, o, Vector2(32, 32), Vector2(22, 1.4), .35, .7)
	img.generate_mipmaps()
	return img


# --- Constructores: cajas, caños y bolas que van a la malla de su zona ---


func _st(lote: String) -> SurfaceTool:
	if not _lotes.has(lote):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_lotes[lote] = st
	return _lotes[lote]


func _malla_a(lote: String, arr: Array, t: Transform3D, color: String) -> void:
	var st := _st(lote)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var nr: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var normales := t.basis.inverse().transposed()
	var tinte := Color(color)
	for i in arr[Mesh.ARRAY_INDEX]:
		st.set_color(tinte)
		st.set_normal((normales * nr[i]).normalized())
		st.add_vertex(t * v[i])


func _caja(lote: String, pos: Vector3, tam: Vector3, color: String, base := Basis.IDENTITY) -> void:
	_malla_a(lote, _cubo, Transform3D(base.scaled_local(tam), pos), color)


## Una varilla de sección `d` entre dos puntos.
func _tramo(lote: String, a: Vector3, b: Vector3, d: float, color: String) -> void:
	var eje := (b - a).normalized()
	var ref := Vector3.UP if absf(eje.y) < .97 else Vector3.FORWARD
	_caja(lote, (a + b) * .5, Vector3(d, d, a.distance_to(b)), color, Basis.looking_at(eje, ref))


## Un caño de `lados` caras entre dos puntos, con un radio en cada punta (un tronco, una pata, un tacho).
func _tubo(lote: String, a: Vector3, b: Vector3, ra: float, rb: float, color: String, lados := 6, tapa := true) -> void:
	var st := _st(lote)
	var eje := (b - a).normalized()
	var ref := Vector3.UP if absf(eje.y) < .97 else Vector3.RIGHT
	var u := eje.cross(ref).normalized()
	var w := eje.cross(u).normalized()
	var tinte := Color(color)
	for i in lados:
		var a0 := TAU * i / lados
		var a1 := TAU * (i + 1) / lados
		var d0 := u * cos(a0) + w * sin(a0)
		var d1 := u * cos(a1) + w * sin(a1)
		var cara := [[a + d0 * ra, d0], [b + d0 * rb, d0], [b + d1 * rb, d1], [a + d1 * ra, d1]]
		for k in [0, 1, 2, 0, 2, 3]:
			st.set_color(tinte)
			st.set_normal(cara[k][1])
			st.add_vertex(cara[k][0])
		if tapa:
			for k in [[b, b + d1 * rb, b + d0 * rb, eje], [a, a + d0 * ra, a + d1 * ra, -eje]]:
				for p in 3:
					st.set_color(tinte)
					st.set_normal(k[3])
					st.add_vertex(k[p])


func _bola(lote: String, c: Vector3, radios: Vector3, color: String, base := Basis.IDENTITY) -> void:
	_malla_a(lote, _bola_base, Transform3D(base.scaled_local(radios), c), color)


## La mancha de apoyo en el piso, debajo de algo. Van en una malla por zona, así cada
## una se recorta sola y ninguna queda al alcance del foco de la caja (una luz con sombra que toca una
## malla es otra pasada de esa malla).
func _apoyo(c: Vector3, tam: Vector2, _fuerza := .5, yaw := 0.0) -> void:
	var zona := "rincon"
	if c.x < -3.0:
		zona = "vereda"
	elif c.x > 12.3:
		zona = "patio" if c.z > -4.2 else "entrada"
	if not _sombras.has(zona):
		var nueva := SurfaceTool.new()
		nueva.begin(Mesh.PRIMITIVE_TRIANGLES)
		_sombras[zona] = nueva
	var st: SurfaceTool = _sombras[zona]
	var base := Basis(Vector3.UP, yaw)
	var esquinas := [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	for k in [0, 1, 2, 0, 2, 3]:
		var e: Vector2 = esquinas[k]
		st.set_uv(e * .5 + Vector2(.5, .5))
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3(c.x, .006, c.z) + base * Vector3(e.x * tam.x * .5, 0, e.y * tam.y * .5))


## Anota lo que ocupa una cosa (para la prueba y el plano) y, si frena, le pone su caja en el cuerpo.
func _ocupa(nombre: String, centro: Vector3, tam: Vector3, solido := false, yaw := 0.0) -> void:
	var caja := Transform3D(Basis(Vector3.UP, yaw), centro) * AABB(-tam * .5, tam)
	piezas.append([nombre, caja, solido])
	if not solido:
		return
	var col := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = tam
	col.shape = forma
	col.position = centro
	col.rotation.y = yaw
	cuerpo.add_child(col)


# --- Las cartas ---


## Una carta del atlas: `tam` en metros, `base` su giro, `flex` cuánto la mueve el viento. Con `pie`, el
## borde de abajo queda en `pos` y se mueve la punta; sin él, la carta va centrada y se mueve entera.
## `resto` de 0 a 1: las de resto alto son las primeras que se dejan de dibujar en los perfiles bajos.
func _carta(
	sector: String,
	celda: int,
	pos: Vector3,
	tam: Vector2,
	base: Basis,
	color: Color,
	flex := .5,
	pie := false,
	resto := 0.0
) -> void:
	if not _cartas.has(sector):
		_cartas[sector] = []
	var t := Transform3D(base.scaled_local(Vector3(tam.x, tam.y, 1.0)), pos)
	if pie:
		t = t * Transform3D(Basis.IDENTITY, Vector3(0, .5, 0))
	_cartas[sector].append([t, color, Color(celda, azar.randf(), flex, 1.0 if pie else 0.0), resto])


func _tono(lista: Array, variar := .1) -> Color:
	var c := Color(lista[azar.randi_range(0, lista.size() - 1)])
	var f := azar.randf_range(1.0 - variar, 1.0 + variar)
	return Color(c.r * f, c.g * f, c.b * f)


## Un giro cualquiera con el frente más o menos hacia `normal`.
func _giro_hacia(normal: Vector3, desorden := .6) -> Basis:
	var n := (normal + _al_azar() * desorden).normalized()
	var ref := Vector3.UP if absf(n.y) < .9 else Vector3.RIGHT
	return Basis.looking_at(-n, ref).rotated(n, azar.randf() * TAU)


func _al_azar() -> Vector3:
	return Vector3(azar.randf_range(-1, 1), azar.randf_range(-1, 1), azar.randf_range(-1, 1)).normalized()


## Una planta de maceta: hojas plantadas en ronda y, arriba, sus flores.
func _planta(
	sector: String, pie: Vector3, alto: float, ancho: float, hojas: Array, flores: Array, celda := ENREDADERA
) -> void:
	for k in 3:
		var giro := Basis(Vector3.UP, k * PI / 3.0 + azar.randf_range(-.3, .3))
		_carta(sector, celda, pie, Vector2(ancho, alto), giro, _tono(hojas), .25, true)
	if flores.is_empty():
		return
	for k in 4:
		var a := azar.randf() * TAU
		var p := pie + Vector3(cos(a) * ancho * .28, alto * azar.randf_range(.72, 1.02), sin(a) * ancho * .28)
		var lado := ancho * azar.randf_range(.42, .6)
		_carta(sector, FLOR, p, Vector2(lado, lado), _giro_hacia(Vector3(cos(a), .9, sin(a)), .3), _tono(flores), .2)


# --- El árbol ---


## Un árbol de copa redonda: el tronco encalado, las ramas y las bolas de la copa (todo a la malla de los
## árboles), su sombra moteada (la malla que no se ve) y, encima, las cartas. `bolas`: [centro, radios]
## desde el pie.
func _arbol(sector: String, pie: Vector3, tronco: Vector3, grueso: float, bolas: Array, opciones: Dictionary) -> void:
	var lote := "arboles"
	var horqueta := pie + tronco
	_tubo(lote, pie + Vector3(0, -.05, 0), pie + Vector3(0, .32, 0), grueso * 1.45, grueso * 1.05, CAL, 8, false)
	var corte: float = opciones.get("cal", .9)
	var medio := pie.lerp(horqueta, corte / tronco.y)
	_tubo(lote, pie + Vector3(0, .3, 0), medio, grueso * 1.05, grueso * .9, CAL, 8, false)
	_tubo(lote, medio, horqueta, grueso * .9, grueso * .72, CORTEZA, 8, false)
	var verdes_copa: Array = opciones.get("verdes", VERDES)
	var k := 0
	for bola in bolas:
		var c: Vector3 = pie + bola[0]
		var radios: Vector3 = bola[1]
		# La rama llega hasta adentro de su bola.
		var codo := horqueta.lerp(c, .55) + Vector3(0, -radios.y * .2, 0)
		_tubo(lote, horqueta, codo, grueso * .5, grueso * .32, CORTEZA, 5, false)
		_tubo(lote, codo, c, grueso * .32, grueso * .16, CORTEZA, 5, false)
		# Las de abajo, más oscuras: la copa tiene volumen aunque no le dé el sol.
		var sombra := lerpf(.8, 1.0, clampf((bola[0].y - tronco.y) / 3.0, 0.0, 1.0))
		var tono := Color(verdes_copa[k % verdes_copa.size()]) * sombra
		_bola("arboles", c, radios, "#" + tono.to_html(false), Basis(Vector3.UP, azar.randf() * TAU))
		# La sombra no es la de la copa entera: tres manchas por bola, para que abajo quede sol entre las hojas.
		for mancha in 3:
			var corrida := _al_azar() * radios * .55
			_bola("sombra_copas", c + corrida, radios * azar.randf_range(.36, .5), "#000000")
		_hojas_de(sector, c, radios, pie + Vector3(0, tronco.y + 1.6, 0), opciones)
		k += 1
	var radio: float = opciones.get("cantero", .8)
	_cantero_redondo(pie, radio)
	_ocupa(opciones.get("nombre", "arbol"), pie + Vector3(0, 1.5, 0), Vector3(grueso * 2.2, 3.0, grueso * 2.2), true)
	var copa := AABB(pie + bolas[0][0], Vector3.ZERO)
	for bola in bolas:
		copa = copa.merge(AABB(pie + bola[0] - bola[1], bola[1] * 2.0))
	piezas.append([opciones.get("nombre", "arbol") + "_copa", copa.grow(.3), false])


## Las cartas de una bola de la copa: pegadas a la cáscara, más arriba que abajo, y las flores afuera.
func _hojas_de(sector: String, c: Vector3, radios: Vector3, centro: Vector3, opciones: Dictionary) -> void:
	var cuantas: int = opciones.get("cartas", 22)
	var celda: int = opciones.get("celda", RACIMO)
	var tam: Vector2 = opciones.get("tam", Vector2(.95, 1.3))
	var cuelga: bool = opciones.get("cuelga", false)
	for i in cuantas:
		var d := _al_azar()
		# Hacia afuera del árbol y hacia arriba: adentro de la copa no se ven.
		d = (d + (c - centro).normalized() * .7 + Vector3(0, .25, 0)).normalized()
		var p := c + d * radios * azar.randf_range(.9, 1.1)
		var lado := azar.randf_range(tam.x, tam.y)
		var normal := (d / radios).normalized()
		if cuelga:
			# Hebras que caen: cartas paradas, mirando para cualquier lado.
			var giro := Basis(Vector3.UP, azar.randf() * TAU)
			# Nunca más abajo que una cabeza: debajo del aguaribay se pasa caminando.
			p.y = maxf(p.y - lado * .25, 1.85 + lado * .5)
			_carta(sector, celda, p, Vector2(lado * .5, lado), giro, _tono(opciones.verdes, .12), .8, false, i % 3 * .3)
		else:
			_carta(
				sector,
				celda,
				p,
				Vector2(lado, lado),
				_giro_hacia(normal, .9),
				_tono(opciones.verdes, .14),
				.6,
				false,
				i % 3 * .3
			)
	var flores: Array = opciones.get("flores", [])
	for i in opciones.get("cuantas_flores", 0):
		var d := (_al_azar() + Vector3(0, .9, 0) + (c - centro).normalized() * .5).normalized()
		var p := c + d * radios * azar.randf_range(1.0, 1.12)
		var lado := azar.randf_range(.5, .78)
		_carta(sector, FLOR, p, Vector2(lado, lado), _giro_hacia((d / radios).normalized(), .5), _tono(flores, .08), .5)


## El cantero al pie de un árbol: tierra y un cordón de ladrillos de canto.
func _cantero_redondo(pie: Vector3, radio: float) -> void:
	_tubo("arboles", pie + Vector3(0, -.02, 0), pie + Vector3(0, .035, 0), radio, radio, TIERRA, 12)
	for k in 14:
		var a := TAU * k / 14.0
		var p := pie + Vector3(cos(a) * radio, .05, sin(a) * radio)
		_caja("arboles", p, Vector3(.2, .12, .09), LADRILLO if k % 2 else "#8a4f36", Basis(Vector3.UP, -a + PI * .5))
	_apoyo(pie, Vector2(radio * 2.7, radio * 2.7), .35)


# --- El patio del este ---


func _patio() -> void:
	# El paraíso: copa de sombrilla, en flor (noviembre), con el tronco encalado.
	_arbol(
		"patio",
		PARAISO,
		Vector3(.06, 2.35, 0),
		.24,
		[
			[Vector3(0, 5.0, 0), Vector3(2.0, 1.15, 1.9)],
			[Vector3(1.6, 4.6, .6), Vector3(1.7, 1.0, 1.5)],
			[Vector3(-1.5, 4.7, -.5), Vector3(1.6, 1.0, 1.6)],
			[Vector3(.4, 4.5, -1.7), Vector3(1.6, .95, 1.4)],
			[Vector3(-.5, 4.6, 1.7), Vector3(1.7, 1.0, 1.4)],
			[Vector3(.3, 5.65, .2), Vector3(1.4, .8, 1.4)],
			[Vector3(2.3, 4.1, -1.0), Vector3(1.1, .75, 1.1)],
			[Vector3(-2.2, 4.0, 1.1), Vector3(1.1, .7, 1.2)],
		],
		{"nombre": "paraiso", "verdes": VERDES, "flores": LILAS, "cuantas_flores": 10, "cartas": 24}
	)
	_mesa()
	_banco()
	# El tacho de 200 litros que hace de cesto: azul, con la faja blanca y el óxido en el zuncho.
	_tubo("patio", TACHO, TACHO + Vector3(0, .88, 0), .29, .29, "#234a86", 10)
	_tubo("patio", TACHO + Vector3(0, .3, 0), TACHO + Vector3(0, .36, 0), .3, .3, "#6e4a34", 10, false)
	_tubo("patio", TACHO + Vector3(0, .58, 0), TACHO + Vector3(0, .7, 0), .297, .297, CAL, 10, false)
	_tubo("patio", TACHO + Vector3(0, .82, 0), TACHO + Vector3(0, .885, 0), .25, .25, "#17181a", 10)
	_ocupa("tacho", TACHO + Vector3(0, .44, 0), Vector3(.6, .88, .6), true)
	_apoyo(TACHO, Vector2(1.0, 1.0), .5)
	# El chulengo: medio tambor acostado sobre cuatro patas, con la parrilla.
	var c := CHULENGO
	for lado in [-1.0, 1.0]:
		for punta in [-1.0, 1.0]:
			_tramo(
				"patio", c + Vector3(.2 * lado, 0, .34 * punta), c + Vector3(.14 * lado, .6, .3 * punta), .035, HIERRO
			)
	_caja("patio", c + Vector3(0, .68, 0), Vector3(.56, .2, .86), "#2c2b29")
	_caja("patio", c + Vector3(0, .79, 0), Vector3(.5, .02, .8), "#141414")
	for k in 6:
		_caja("patio", c + Vector3(0, .81, -.33 + k * .132), Vector3(.52, .012, .014), "#6d6f6c")
	_tramo("patio", c + Vector3(-.28, .7, 0), c + Vector3(-.42, .74, 0), .03, HIERRO)
	_ocupa("chulengo", c + Vector3(0, .42, 0), Vector3(.6, .84, .9), true)
	_apoyo(c, Vector2(.9, 1.2), .4)
	# El bicicletero: tres horquillas de caño amarillo, descascarado.
	var b := BICICLETERO
	for k in 3:
		var z := b.z - .6 + k * .6
		_tramo("patio", Vector3(b.x - .22, 0, z), Vector3(b.x - .22, .72, z), .035, "#c9a52c")
		_tramo("patio", Vector3(b.x + .22, 0, z), Vector3(b.x + .22, .72, z), .035, "#c9a52c")
		var color := "#b8962a" if k != 1 else "#8a7a3a"
		_tramo("patio", Vector3(b.x - .22, .72, z), Vector3(b.x + .22, .72, z), .035, color)
	_caja("patio", b + Vector3(0, .015, 0), Vector3(.6, .03, 1.5), CEMENTO_VIEJO)
	_ocupa("bicicletero", b + Vector3(0, .37, 0), Vector3(.5, .74, 1.3), true)
	_apoyo(b, Vector2(.9, 1.8), .3)
	# Hojas del paraíso en el piso: amarillas, del lado que barre el viento.
	for k in 46:
		var a := azar.randf() * TAU
		var d := sqrt(azar.randf()) * 3.4
		var p := PARAISO + Vector3(cos(a) * d + .6, .013 + azar.randf() * .004, sin(a) * d + .5)
		if absf(p.x) > 17.7 or _libre_de_paso(p) < .3:
			continue
		# Sobre la vereda, la hoja queda arriba de la losa.
		if VEREDA.any(func(r): return r.grow(.12).has_point(Vector2(p.x, p.z))):
			p.y += VEREDA_ALTO
		var lado := azar.randf_range(.1, .16)
		var giro := Basis(Vector3.UP, azar.randf() * TAU) * Basis(Vector3.RIGHT, -PI * .5)
		_carta(
			"patio",
			HOJA,
			p,
			Vector2(lado * 1.5, lado),
			giro,
			_tono(["#b59a3e", "#9a8a40", "#6f7f3e", "#c2a64a"]),
			0.0,
			false,
			.6
		)


## La vereda baja: losas de un metro con la junta abierta y el cordón amarillo gastado del lado de los autos.
## Todo a la malla del patio. El azar es propio: el de la estación siembra las plantas.
func _vereda_este() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 662
	for tramo: Rect2 in VEREDA:
		var filas := maxi(1, roundi(tramo.size.y))
		var columnas := maxi(1, roundi(tramo.size.x))
		var paso := Vector2(tramo.size.x / columnas, tramo.size.y / filas)
		for f in filas:
			for c in columnas:
				var p := tramo.position + Vector2((c + .5) * paso.x, (f + .5) * paso.y)
				var tono := Color(CEMENTO_VIEJO) * r.randf_range(.86, 1.0)
				_caja(
					"patio",
					Vector3(p.x, VEREDA_ALTO * .5, p.y),
					Vector3(paso.x - .015, VEREDA_ALTO, paso.y - .015),
					"#" + tono.to_html(false)
				)
		# Dos centímetros: se sube sin saltar, y lo que se cae queda apoyado arriba y no adentro.
		var col := CollisionShape3D.new()
		var forma := BoxShape3D.new()
		forma.size = Vector3(tramo.size.x, VEREDA_ALTO, tramo.size.y)
		col.shape = forma
		col.position = Vector3(tramo.get_center().x, VEREDA_ALTO * .5, tramo.get_center().y)
		cuerpo.add_child(col)
	# El cordón, en los bordes que dan al pavimento: tramos desparejos, con pedazos que ya no están.
	for borde in [
		[Vector2(13.2, -4.65), Vector2(13.2, 5.95)],
		[Vector2(10.24, .89), Vector2(12.4, .89)],
		[Vector2(12.5, .99), Vector2(12.5, 6.95)],
		[Vector2(13.3, 6.05), Vector2(15.15, 6.05)],
		[Vector2(12.6, 6.95), Vector2(15.15, 6.95)],
	]:
		var a: Vector2 = borde[0]
		var largo: float = a.distance_to(borde[1])
		var eje: Vector2 = (borde[1] - a) / largo
		var t := 0.0
		while t < largo:
			var tira := minf(r.randf_range(.12, .6), largo - t)
			if r.randf() < .72:
				var m := a + eje * (t + tira * .5)
				var ancho := r.randf_range(.045, .08)
				var tam := Vector3(
					absf(eje.x) * tira + absf(eje.y) * ancho, .004, absf(eje.y) * tira + absf(eje.x) * ancho
				)
				var color: String = ["#b8962a", "#a88d3a", "#958450"][r.randi_range(0, 2)]
				_caja("patio", Vector3(m.x, VEREDA_ALTO + .002, m.y), tam, color)
			t += tira + r.randf_range(.02, .14)


## La mesa de cemento de plaza, con el tablero de damas de azulejos y sus dos bancos.
func _mesa() -> void:
	var c := MESA
	_caja("patio", c + Vector3(0, .745, 0), Vector3(.78, .07, 1.7), CEMENTO)
	_caja("patio", c + Vector3(0, .7, 0), Vector3(.7, .03, 1.6), CEMENTO_VIEJO)
	for punta in [-1.0, 1.0]:
		_caja("patio", c + Vector3(0, .35, .52 * punta), Vector3(.5, .7, .14), CEMENTO_VIEJO)
		_caja("patio", c + Vector3(0, .03, .52 * punta), Vector3(.62, .06, .26), CEMENTO_VIEJO)
	# El tablero: ocho por ocho, los oscuros en bordó.
	_caja("patio", c + Vector3(0, .7815, -.36), Vector3(.47, .004, .47), "#d9d2bd")
	for fila in 8:
		for col in 8:
			if (fila + col) % 2 == 0:
				continue
			_caja(
				"patio",
				c + Vector3(-.19 + col * .0543, .7845, -.55 + fila * .0543),
				Vector3(.054, .003, .054),
				"#6b2a2a"
			)
	for lado in [-1.0, 1.0]:
		var b := c + Vector3(.78 * lado, 0, 0)
		_caja("patio", b + Vector3(0, .44, 0), Vector3(.34, .07, 1.5), CEMENTO)
		for punta in [-1.0, 1.0]:
			_caja("patio", b + Vector3(0, .2, .5 * punta), Vector3(.26, .41, .12), CEMENTO_VIEJO)
		_ocupa("banco_mesa", b + Vector3(0, .24, 0), Vector3(.34, .48, 1.5), true)
	_ocupa("mesa", c + Vector3(0, .39, 0), Vector3(.78, .78, 1.7), true)
	_apoyo(c, Vector2(2.5, 2.2), .45)


## El banco de listones verdes, en la punta sur del patio: mira la mesa, el paraíso y, al fondo, la ruta.
## Es un asiento de descanso.gd.
func _banco() -> void:
	var c := BANCO
	for lado in [-1.0, 1.0]:
		var x: float = .66 * lado
		_caja("patio", c + Vector3(x, .22, .02), Vector3(.05, .44, .4), HIERRO)
		_tramo("patio", c + Vector3(x, .42, .2), c + Vector3(x, .86, .3), .05, HIERRO)
		_caja("patio", c + Vector3(x, .02, .02), Vector3(.07, .04, .5), HIERRO)
	for k in 4:
		_caja("patio", c + Vector3(0, .455, -.15 + k * .105), Vector3(1.5, .035, .085), VERDE_BANCO)
	for k in 3:
		_caja(
			"patio",
			c + Vector3(0, .58 + k * .12, .235 + k * .027),
			Vector3(1.5, .085, .03),
			VERDE_BANCO if k != 1 else "#356851",
			Basis(Vector3.RIGHT, .22)
		)
	_ocupa("banco", c + Vector3(0, .24, .03), Vector3(1.5, .48, .46), true)
	_ocupa("banco_respaldo", c + Vector3(0, .7, .27), Vector3(1.5, .44, .08), true)
	_apoyo(c, Vector2(1.9, .9), .45)
	_areas["ev_banco"] = g.action(
		self, c + Vector3(0, .62, .04), Vector3(1.5, .7, .5), "ev_banco", Copy.t("vida.banco.accion")
	)
	j.descanso.sumar("ev_banco", c + Vector3(0, 0, -.02), 0.0, 1.24, -.04, _areas["ev_banco"])


# --- El cerco verde: la madreselva sobre el alambrado del este ---


func _cerco() -> void:
	var largo := CERCO.y - CERCO.x
	var cuantas := int(largo * 11.0)
	for i in cuantas:
		var z := CERCO.x + largo * (i + azar.randf()) / cuantas
		# Más cargada abajo y con la cresta despareja, apenas por encima del último hilo.
		var tope := 1.25 + .3 * sin(z * 1.3) + .16 * sin(z * 3.1 + 1.0)
		var y := azar.randf_range(.12, tope)
		var x := 18.0 + azar.randf_range(-.16, .12)
		# Detrás del chulengo la planta está podada: las hojas no caen sobre la parrilla.
		if absf(z - CHULENGO.z) < .8:
			x += .2
		var lado := azar.randf_range(.5, .8)
		var giro := (
			Basis(Vector3.UP, PI * .5 + azar.randf_range(-.6, .6)) * Basis(Vector3.RIGHT, azar.randf_range(-.4, .4))
		)
		_carta(
			"patio",
			ENREDADERA,
			Vector3(x, y, z),
			Vector2(lado, lado),
			giro,
			_tono(VERDES, .13),
			.35,
			false,
			i % 4 * .25
		)
		if i % 6 == 0:
			var f := azar.randf_range(.26, .36)
			var donde := Vector3(17.86 + azar.randf_range(-.05, .05), minf(y + .2, tope), z)
			_carta("patio", FLOR, donde, Vector2(f, f), _giro_hacia(Vector3(-1, .3, 0), .4), _tono(CREMAS, .05), .3)
	# Los troncos de la planta, al pie de dos postes.
	for z in [1.0, 4.0, 7.0]:
		_tramo("patio", Vector3(17.93, 0, z + .12), Vector3(17.97, .9, z - .1), .035, "#5b4a35")
		_tramo("patio", Vector3(17.97, .9, z - .1), Vector3(17.95, 1.3, z + .3), .025, "#5b4a35")
	piezas.append(["cerco", AABB(Vector3(17.7, 0, CERCO.x), Vector3(.5, 1.75, largo)), false])


# --- La entrada del este: las cubiertas y el aguaribay ---


func _entrada() -> void:
	_arbol(
		"entrada",
		AGUARIBAY,
		Vector3(.22, 1.95, .08),
		.15,
		[
			[Vector3(.2, 3.3, .1), Vector3(1.5, .9, 1.4)],
			[Vector3(1.0, 3.0, .7), Vector3(1.1, .8, 1.0)],
			[Vector3(-.6, 2.95, -.5), Vector3(1.1, .75, 1.1)],
			[Vector3(.3, 3.85, 0), Vector3(1.0, .6, 1.0)],
		],
		{
			"nombre": "aguaribay",
			"verdes": VERDES_GRISES,
			"celda": RAMITA,
			"cuelga": true,
			"cartas": 32,
			"tam": Vector2(1.0, 1.6),
			"cal": .8,
			"cantero": .5
		}
	)
	var k := 0
	for z in CUBIERTAS:
		var c := Vector3(CUBIERTAS_X + .06 * sin(z * 2.0), 0, z)
		# La cubierta acostada, pintada a la cal, con la tierra adentro.
		_tubo("entrada", c, c + Vector3(0, .2, 0), .35, .35, CAL, 10)
		_tubo("entrada", c + Vector3(0, .06, 0), c + Vector3(0, .14, 0), .362, .362, "#c9c6ba", 10, false)
		_tubo("entrada", c + Vector3(0, .19, 0), c + Vector3(0, .212, 0), .22, .22, TIERRA, 10)
		_ocupa("cubierta", c + Vector3(0, .11, 0), Vector3(.62, .22, .62), true)
		_apoyo(c, Vector2(1.05, 1.05), .45)
		var pie := c + Vector3(0, .2, 0)
		if k % 2 == 0:
			_planta("entrada", pie, .42, .56, ["#4f7a3c", "#5a8644"], [MALVONES[k % MALVONES.size()]])
		else:
			# Lazo de amor: las cintas rayadas, que rebalsan la cubierta.
			for giro in 3:
				_carta(
					"entrada",
					LAZO,
					pie,
					Vector2(.75, .46),
					Basis(Vector3.UP, giro * PI / 3.0 + .2),
					_tono(["#5f8a45", "#6a9650"], .06),
					.35,
					true
				)
		k += 1


# --- El rincón de la parra ---


func _rincon() -> void:
	var alto := PARRA_ALTO
	# El fondo apoya sobre el muro del depósito. El poste suelto tapaba el paso al baño.
	for p in [PARRA[0], PARRA[1]]:
		_caja("rincon", p + Vector3(0, alto * .5, 0), Vector3(.1, alto, .1), QUEBRACHO)
		_ocupa("poste_parra", p + Vector3(0, alto * .5, 0), Vector3(.14, alto, .14), true)
	# Los dos largueros y los alambres de lado a lado.
	for par in [[0, 2], [1, 3], [0, 1], [2, 3]]:
		_tramo("rincon", PARRA[par[0]] + Vector3(0, alto, 0), PARRA[par[1]] + Vector3(0, alto, 0), .07, QUEBRACHO)
	for k in range(1, 7):
		var f := k / 7.0
		var a: Vector3 = PARRA[0].lerp(PARRA[2], f) + Vector3(0, alto + .03, 0)
		var b: Vector3 = PARRA[1].lerp(PARRA[3], f) + Vector3(0, alto + .03, 0)
		_tramo("rincon", a, b, .012, ALAMBRE)
	# La vid: el tronco retorcido sube por el poste del frente y se abre sobre los alambres.
	var pie: Vector3 = PARRA[1] + Vector3(-.16, 0, .12)
	var codos := [Vector3(0, 0, 0), Vector3(.07, .7, -.05), Vector3(-.03, 1.5, .04), Vector3(.1, alto, 0)]
	for i in codos.size() - 1:
		_tubo("rincon", pie + codos[i], pie + codos[i + 1], .05 - i * .008, .042 - i * .008, "#4b3b2b", 5, false)
	for brazo in [Vector3(-1.9, .04, .3), Vector3(-1.2, .04, 2.2), Vector3(-.3, .04, 3.1)]:
		_tramo("rincon", pie + Vector3(.1, alto, 0), pie + Vector3(.1, alto, 0) + brazo, .028, "#4b3b2b")
	# Las hojas: un techo desparejo, con huecos, y una cenefa que cuelga al frente.
	for i in 120:
		var fz := azar.randf()
		var fx := azar.randf()
		var izq: Vector3 = PARRA[0].lerp(PARRA[2], fz)
		var der: Vector3 = PARRA[1].lerp(PARRA[3], fz)
		var p := izq.lerp(der, fx) + Vector3(azar.randf_range(-.15, .15), alto + azar.randf_range(.02, .2), 0)
		if sin(p.x * 5.1) * sin(p.z * 4.3) > .62:
			continue
		var lado := azar.randf_range(.5, .78)
		_carta(
			"rincon",
			HOJA_PARRA,
			p,
			Vector2(lado, lado),
			_giro_hacia(Vector3.UP, .45),
			_tono(VERDES, .15),
			.45,
			false,
			i % 3 * .3
		)
	for i in 16:
		var p: Vector3 = PARRA[0].lerp(PARRA[1], azar.randf()) + Vector3(0, alto - azar.randf_range(.05, .32), -.05)
		var lado := azar.randf_range(.42, .6)
		_carta(
			"rincon",
			HOJA_PARRA,
			p,
			Vector2(lado, lado),
			Basis(Vector3.UP, azar.randf_range(-.5, .5)),
			_tono(VERDES, .15),
			.7
		)
	# Los racimos, todavía verdes.
	for i in 9:
		var fz := azar.randf_range(.1, .9)
		var izq: Vector3 = PARRA[0].lerp(PARRA[2], fz)
		var der: Vector3 = PARRA[1].lerp(PARRA[3], fz)
		var p := izq.lerp(der, azar.randf_range(.15, .9)) + Vector3(0, alto - .2, 0)
		_carta("rincon", FLOR, p, Vector2(.17, .26), Basis(Vector3.UP, azar.randf() * TAU), Color("#93a85c"), .3)
	piezas.append(["parra", AABB(Vector3(6.3, alto - .4, -3.95), Vector3(2.6, .8, 4.6)), false])
	_sillon()
	_bebedero()
	_canilla()
	# Dos latas junto al poste de la vid y el lazo de amor colgado del larguero.
	_lata("rincon", "rincon", Vector3(8.71, 0, -3.26), .15, .34, "#1d3f86", ["#4f7a3c", "#5a8644"], [MALVONES[2]])
	_lata("rincon", "rincon", Vector3(8.78, 0, -2.91), .11, .24, "#a33a2c", ["#4f7a3c"], [MALVONES[0]])
	var cuelga: Vector3 = PARRA[0].lerp(PARRA[1], .42) + Vector3(0, alto - .5, 0)
	_tramo("rincon", cuelga + Vector3(0, .5, 0), cuelga + Vector3(0, .1, 0), .008, ALAMBRE)
	_tubo("rincon", cuelga + Vector3(0, -.06, 0), cuelga + Vector3(0, .1, 0), .09, .12, "#8d4b34", 8)
	for giro in 3:
		_carta(
			"rincon",
			LAZO,
			cuelga + Vector3(0, .08, 0),
			Vector2(.62, .44),
			Basis(Vector3.UP, giro * PI / 3.0) * Basis(Vector3.RIGHT, PI),
			_tono(["#5f8a45", "#6a9650"], .06),
			.6
		)
	piezas.append(["lazo_colgado", AABB(cuelga + Vector3(-.3, -.45, -.3), Vector3(.6, .6, .6)), false])


## El sillón de caño y tiras de plástico, bajo la parra: mira a los surtidores y, entre el poste y la
## esquina del shop, a la banquina de enfrente. Asiento de descanso.gd.
func _sillon() -> void:
	var rumbo := SILLON_MIRA - SILLON
	var yaw := atan2(-rumbo.x, -rumbo.z)
	var t := Transform3D(Basis(Vector3.UP, yaw), SILLON)
	var cano := "#d8d6cc"
	for lado in [-1.0, 1.0]:
		var x: float = .29 * lado
		_tramo("rincon", t * Vector3(x, 0, -.3), t * Vector3(x, .38, -.26), .028, cano)
		_tramo("rincon", t * Vector3(x, 0, .34), t * Vector3(x, .34, .2), .028, cano)
		_tramo("rincon", t * Vector3(x, .38, -.26), t * Vector3(x, .34, .2), .028, cano)
		_tramo("rincon", t * Vector3(x, .34, .2), t * Vector3(x, .92, .44), .028, cano)
		_tramo("rincon", t * Vector3(x, .56, -.24), t * Vector3(x, .54, .28), .026, cano)
		_tramo("rincon", t * Vector3(x, .38, -.26), t * Vector3(x, .56, -.24), .026, cano)
	_tramo("rincon", t * Vector3(-.29, .92, .44), t * Vector3(.29, .92, .44), .028, cano)
	_tramo("rincon", t * Vector3(-.29, .38, -.26), t * Vector3(.29, .38, -.26), .028, cano)
	# Las tiras, verdes y blancas.
	for k in 7:
		var z := -.22 + k * .066
		_caja(
			"rincon",
			t * Vector3(0, .372 - k * .006, z),
			Vector3(.56, .008, .045),
			"#3f7d5a" if k % 2 else "#e2e0d4",
			t.basis
		)
	for k in 8:
		var f := k / 7.0
		var p := Vector3(0, .38, .215).lerp(Vector3(0, .88, .425), f)
		var tira := t.basis * Basis(Vector3.RIGHT, -1.18)
		_caja("rincon", t * p, Vector3(.56, .008, .05), "#3f7d5a" if k % 2 else "#e2e0d4", tira)
	_ocupa("sillon", SILLON + Vector3(0, .3, 0), Vector3(.64, .6, .7), true, yaw)
	_apoyo(SILLON, Vector2(.95, 1.0), .4, yaw)
	_areas["ev_sillon"] = g.action(
		self, SILLON + Vector3(0, .55, 0), Vector3(.7, .8, .75), "ev_sillon", Copy.t("vida.sillon.accion")
	)
	_areas["ev_sillon"].rotation.y = yaw
	j.descanso.sumar("ev_sillon", SILLON, yaw, 1.13, -.02, _areas["ev_sillon"])


## El bebedero: un pilar de cemento con la pileta de acero y el pico.
func _bebedero() -> void:
	var c := BEBEDERO
	_caja("rincon", c + Vector3(0, .41, 0), Vector3(.3, .82, .3), CEMENTO)
	_caja("rincon", c + Vector3(0, .03, 0), Vector3(.42, .06, .42), CEMENTO_VIEJO)
	_caja("rincon", c + Vector3(0, .85, 0), Vector3(.4, .07, .4), CAL)
	_tubo("rincon", c + Vector3(0, .875, 0), c + Vector3(0, .892, 0), .15, .15, "#9aa3a3", 10)
	_tubo("rincon", c + Vector3(0, .89, 0), c + Vector3(0, .896, 0), .11, .11, "#6f7879", 10)
	_tramo("rincon", c + Vector3(.1, .89, .1), c + Vector3(.1, .98, .1), .022, "#b8beba")
	_tramo("rincon", c + Vector3(.1, .98, .1), c + Vector3(.05, 1.0, .05), .02, "#b8beba")
	_caja("rincon", c + Vector3(-.12, .915, .12), Vector3(.05, .05, .05), "#8e9695")
	_ocupa("bebedero", c + Vector3(0, .45, 0), Vector3(.4, .9, .4), true)
	_apoyo(c, Vector2(.8, .8), .45)
	_areas["ev_bebedero"] = g.action(
		self, c + Vector3(0, .92, 0), Vector3(.5, .4, .5), "ev_bebedero", Copy.t("vida.bebedero.accion")
	)


## La canilla de servicio en la pared del depósito, con la manguera enrollada en su gancho y el balde.
func _canilla() -> void:
	var c := CANILLA
	# La cara de la pared, con su guardapolvo: todo va un dedo afuera.
	var pared := c.z - .02
	_tramo("rincon", Vector3(c.x, 0, pared - .03), Vector3(c.x, .56, pared - .03), .028, "#8e9695")
	_tramo("rincon", Vector3(c.x, .56, pared - .03), Vector3(c.x, .56, pared - .13), .03, "#b08a3c")
	_caja("rincon", Vector3(c.x, .6, pared - .1), Vector3(.075, .02, .03), "#a33a2c")
	_caja("rincon", Vector3(c.x - .32, 1.2, pared - .04), Vector3(.05, .05, .1), HIERRO)
	# El rollo: dos vueltas de manguera verde colgadas del gancho, planas contra la pared.
	var centro := Vector3(c.x - .32, .98, pared - .07)
	for vuelta in 2:
		var radio := .23 - vuelta * .035
		var antes := centro + Vector3(radio, 0, -vuelta * .03)
		for k in range(1, 13):
			var a := TAU * k / 12.0
			var p := centro + Vector3(cos(a) * radio, sin(a) * radio * 1.08, -vuelta * .03)
			_tramo("rincon", antes, p, .034, "#3c7a4a" if vuelta == 0 else "#356d42")
			antes = p
	_tramo("rincon", centro + Vector3(.23, 0, 0), Vector3(c.x, .52, pared - .12), .032, "#3c7a4a")
	var balde := Vector3(c.x + .38, 0, pared - .3)
	_tubo("rincon", balde, balde + Vector3(0, .27, 0), .12, .15, "#3b6fb0", 9)
	_tubo("rincon", balde + Vector3(0, .255, 0), balde + Vector3(0, .272, 0), .135, .135, "#1b2430", 9)
	_ocupa("canilla", Vector3(c.x - .1, .65, pared - .09), Vector3(.75, 1.3, .18), false)
	_ocupa("balde", balde + Vector3(0, .14, 0), Vector3(.3, .28, .3), true)
	_apoyo(balde, Vector2(.5, .5), .4)
	_areas["ev_canilla"] = g.action(
		self, Vector3(c.x - .16, .9, pared - .12), Vector3(.75, .85, .28), "ev_canilla", Copy.t("vida.canilla.accion")
	)


## Una lata con su planta: `r` el radio y `alto` el de la lata.
func _lata(
	lote: String, sector: String, pie: Vector3, r: float, alto: float, color: String, hojas: Array, flores: Array
) -> void:
	_tubo(lote, pie, pie + Vector3(0, alto, 0), r, r, color, 8)
	_tubo(
		lote, pie + Vector3(0, alto * .62, 0), pie + Vector3(0, alto * .74, 0), r + .004, r + .004, "#e3c24a", 8, false
	)
	_tubo(lote, pie + Vector3(0, alto - .02, 0), pie + Vector3(0, alto + .004, 0), r * .86, r * .86, TIERRA, 8)
	_planta(sector, pie + Vector3(0, alto, 0), r * 2.6, r * 3.4, hojas, flores)
	_ocupa("lata", pie + Vector3(0, alto * .5, 0), Vector3(r * 2.0, alto, r * 2.0), true)
	_apoyo(pie, Vector2(r * 3.6, r * 3.6), .4)


# --- La vereda ---


func _vereda() -> void:
	# La jardinera de cemento encalada, contra el muro ciego: los malvones al sol de la tarde. Debajo de
	# los paños no va nada: ahí se para el pasajero a reparo, entra doña Irma y atiende la ventanilla.
	var r := JARDINERA
	var c := Vector3(r.get_center().x, 0, r.get_center().y)
	_caja("vereda", c + Vector3(0, .17, 0), Vector3(r.size.x, .34, r.size.y), CAL)
	_caja("vereda", c + Vector3(0, .32, 0), Vector3(r.size.x + .03, .04, r.size.y + .03), "#c9c6ba")
	_caja("vereda", c + Vector3(0, .345, 0), Vector3(r.size.x - .08, .012, r.size.y - .08), TIERRA)
	_ocupa("jardinera", c + Vector3(0, .18, 0), Vector3(r.size.x + .03, .36, r.size.y + .03), true)
	_apoyo(c + Vector3(0, 0, -.1), Vector2(r.size.x + .5, r.size.y + .5), .45)
	for k in 4:
		var pie := Vector3(r.position.x + .12 + k * .16, .35, c.z + azar.randf_range(-.03, .03))
		for giro in [-.3, .3]:
			_carta(
				"vereda",
				ENREDADERA,
				pie,
				Vector2(.34, azar.randf_range(.28, .38)),
				Basis(Vector3.UP, giro),
				_tono(["#4f7a3c", "#5a8644", "#466f36"]),
				.2,
				true
			)
		for flor in 3:
			var p := pie + Vector3(azar.randf_range(-.1, .1), azar.randf_range(.24, .44), azar.randf_range(-.1, .02))
			var lado := azar.randf_range(.14, .2)
			var tono := _tono([MALVONES[0], MALVONES[1], MALVONES[2]], .06)
			_carta("vereda", FLOR, p, Vector2(lado, lado), _giro_hacia(Vector3(0, .5, -1), .3), tono, .15)
	piezas.append(
		["malvones", AABB(Vector3(r.position.x, .34, r.position.y - .1), Vector3(r.size.x, .5, r.size.y + .1)), false]
	)
	# A la vuelta de la esquina, contra la pared del oeste: la lata de aceite de veinte litros con el lazo
	# de amor.
	_caja("vereda", LATA + Vector3(0, .17, 0), Vector3(.25, .34, .25), "#1d3f86")
	_caja("vereda", LATA + Vector3(0, .2, 0), Vector3(.254, .05, .254), "#e3c24a")
	_caja("vereda", LATA + Vector3(0, .336, 0), Vector3(.21, .012, .21), TIERRA)
	_ocupa("lata", LATA + Vector3(0, .17, 0), Vector3(.25, .34, .25), true)
	_apoyo(LATA, Vector2(.6, .6), .4)
	for giro in 3:
		_carta(
			"vereda",
			LAZO,
			LATA + Vector3(0, .34, 0),
			Vector2(.66, .42),
			Basis(Vector3.UP, giro * PI / 3.0),
			_tono(["#5f8a45", "#6a9650"], .06),
			.3,
			true
		)


# --- La pared del baño ---


func _bano() -> void:
	# La santa rita: nace en la esquina del baño que da al rincón, sube pegada a la pared del norte atada
	# a tres alambres y corre por arriba de la rejilla hasta la otra punta, rebalsando hacia el techo.
	var cara := PARED_BANO - .07
	var pie := Vector3(SANTA_RITA.x + .2, 0, cara - .08)
	_tubo("rincon", pie, pie + Vector3(.2, 1.1, .02), .045, .035, "#5b4a35", 5, false)
	_tubo("rincon", pie + Vector3(.2, 1.1, .02), pie + Vector3(.5, 2.3, 0), .035, .025, "#5b4a35", 5, false)
	_tubo("rincon", pie + Vector3(.5, 2.3, 0), pie + Vector3(2.2, 2.95, .02), .025, .018, "#5b4a35", 5, false)
	for y in [1.0, 1.9, 2.8]:
		_tramo("rincon", Vector3(SANTA_RITA.x, y, cara - .03), Vector3(SANTA_RITA.y, y, cara - .03), .01, ALAMBRE)
	var largo := SANTA_RITA.y - SANTA_RITA.x
	for i in 230:
		var f := azar.randf()
		var x := SANTA_RITA.x + largo * f
		# Una columna desde el piso en la punta donde nace y, de ahí, una banda arriba hasta la otra punta.
		var piso := lerpf(.35, 2.45, smoothstep(.3, .5, f))
		var y := azar.randf_range(piso, 3.62)
		var gordo := .14 + .3 * sin(clampf((y - piso) / (3.7 - piso), 0.0, 1.0) * PI)
		var p := Vector3(x, y, cara - azar.randf_range(.03, gordo))
		var lado := azar.randf_range(.42, .66)
		if i % 5 < 2:
			_carta(
				"rincon",
				ENREDADERA,
				p,
				Vector2(lado, lado),
				_giro_hacia(Vector3(0, .2, -1), .7),
				_tono(VERDES, .12),
				.4,
				false,
				i % 3 * .3
			)
		else:
			# Las brácteas magenta, que son lo que se ve de lejos.
			p.z -= .05
			_carta(
				"rincon",
				FLOR,
				p,
				Vector2(lado * .8, lado * .8),
				_giro_hacia(Vector3(0, .35, -1), .8),
				_tono(MAGENTAS, .1),
				.45,
				false,
				i % 3 * .3
			)
	piezas.append(["santa_rita", AABB(Vector3(SANTA_RITA.x - .2, .3, cara - .55), Vector3(largo + .4, 3.5, .6)), false])
	_apoyo(Vector3(SANTA_RITA.x + .6, 0, cara - .2), Vector2(1.9, .9), .3)


# --- Los yuyos del borde ---


## Las cámaras fijas que no pueden ganar nada en primer plano: los planos de la portada, la entrada y los
## finales que se filman en el playón. [desde, hacia, campo en grados].
static func planos_fijos() -> Array:
	var lista := []
	for p in Titulo.PLANOS + [Titulo.ENTRADA]:
		if p.get("adentro", false):
			continue
		lista.append([p.id, p.desde[0], p.desde[1], p.fov])
		lista.append([p.id, p.hasta[0], p.hasta[1], p.fov])
	var e: Dictionary = PlanoFinal.PLANOS.entrega
	var rumbo: Vector3 = PlanoFinal.MOVIL_MIRA - PlanoFinal.MOVIL
	var movil := Transform3D(Basis(Vector3.UP, atan2(-rumbo.x, -rumbo.z)), PlanoFinal.MOVIL)
	lista.append(["entrega", movil * e.desde[0], movil * e.desde[1], e.fov])
	lista.append(["entrega", movil * e.hasta[0], movil * e.hasta[1], e.fov])
	return lista


## El punto cae en el cuadro de un plano fijo, a menos de `hasta` metros de su cámara. Devuelve cuál.
static func en_plano(p: Vector3, hasta: float, margen := 0.0) -> String:
	for plano in planos_fijos():
		var desde: Vector3 = plano[1]
		var rumbo: Vector3 = p - desde
		var d := rumbo.length()
		if d > hasta or d < .01:
			continue
		var eje: Vector3 = (plano[2] - desde).normalized()
		var derecha := eje.cross(Vector3.UP).normalized()
		var arriba := derecha.cross(eje)
		var hondo := rumbo.dot(eje)
		if hondo <= 0.0:
			continue
		var medio := tan(deg_to_rad(plano[3]) * .5)
		if (
			absf(rumbo.dot(arriba)) <= hondo * medio + margen
			and absf(rumbo.dot(derecha)) <= hondo * medio * 16.0 / 9.0 + margen
		):
			return plano[0]
	return ""


## Metros que separan a `p` de los pasos que no se pisan: el pasillo del baño, la puerta del shop, la
## ventanilla y el auto de Nico (para lo que se siembra al voleo: hojas en el piso y yuyos).
func _libre_de_paso(p: Vector3) -> float:
	var q := Vector2(p.x, p.z)
	var d := INF
	for zona in [
		Rect2(12.1, -5.6, 1.3, 6.0), Rect2(9.9, -1.0, 2.6, 6.0), Rect2(-1.0, -5.6, 3.4, 1.6), Rect2(8.6, -.9, 1.4, 4.0)
	]:
		var r: Rect2 = zona
		var dx := maxf(maxf(r.position.x - q.x, q.x - r.end.x), 0.0)
		var dz := maxf(maxf(r.position.y - q.y, q.y - r.end.y), 0.0)
		d = minf(d, Vector2(dx, dz).length())
	return d


func _yuyos() -> void:
	# [sector, desde, hasta, cuántos, ancho de la franja]
	var franjas := [
		["entrada", Vector2(17.78, -16.3), Vector2(17.8, -8.4), 22, .22],
		["entrada", Vector2(8.6, -18.72), Vector2(17.6, -18.8), 17, .3],
		["entrada", Vector2(3.2, -18.7), Vector2(8.6, -18.72), 6, .25],
		["entrada", Vector2(10.05, -16.95), Vector2(10.75, -16.45), 6, .5],
		["entrada", Vector2(14.8, -4.25), Vector2(16.15, -4.3), 5, .3],
		["patio", Vector2(17.72, -1.4), Vector2(17.74, 9.6), 20, .2],
		["rincon", Vector2(7.25, -.3), Vector2(8.55, -.3), 4, .14],
		["rincon", Vector2(5.25, -.28), Vector2(5.2, -3.6), 5, .12],
	]
	for franja in franjas:
		var a: Vector2 = franja[1]
		var b: Vector2 = franja[2]
		var normal := (b - a).orthogonal().normalized()
		for i in franja[3]:
			var q: Vector2 = a.lerp(b, (i + azar.randf()) / franja[3]) + normal * azar.randf_range(-.5, .5) * franja[4]
			var p := Vector3(q.x, 0, q.y)
			# Nada en primer plano de una cámara fija ni donde se camina.
			if en_plano(p + Vector3.UP * .15, 14.0, .4) != "" or _libre_de_paso(p) < .25:
				continue
			var alto := azar.randf_range(.16, .36)
			var giro := Basis(Vector3.UP, azar.randf() * TAU)
			var tono := _tono(SECOS, .12)
			_carta(franja[0], MATA, p, Vector2(alto * 1.5, alto), giro, tono, .5, true, .5 + azar.randf() * .5)
			if i % 2 == 0:
				_carta(
					franja[0],
					MATA,
					p,
					Vector2(alto * 1.3, alto * .9),
					giro * Basis(Vector3.UP, PI * .5),
					tono,
					.5,
					true,
					.9
				)


# --- Cierre: de las listas a las mallas ---


func _cerrar() -> void:
	for lote in _lotes:
		var m := MeshInstance3D.new()
		m.name = "vida_" + lote
		var st: SurfaceTool = _lotes[lote]
		st.index()
		m.mesh = st.commit()
		m.material_override = _mat_liso
		# Sólo proyecta la sombra moteada de las copas (una malla que no se ve): lo demás lleva su mancha
		# de apoyo pintada.
		var proyecta: bool = lote == "sombra_copas"
		m.cast_shadow = (
			GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			if proyecta
			else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		)
		m.set_meta("rango", RANGO_COPAS if lote in ["arboles", "sombra_copas"] else RANGO_SOLIDO)
		(patio if lote in ["arboles", "sombra_copas", "patio"] else norte).add_child(m)
		mallas[lote] = m
	_lotes.clear()
	for zona in _sombras:
		var apoyo := MeshInstance3D.new()
		apoyo.name = "vida_apoyo_" + zona
		apoyo.mesh = _sombras[zona].commit()
		apoyo.material_override = _mat_sombra
		apoyo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		apoyo.set_meta("rango", 40.0)
		(patio if zona == "patio" else norte).add_child(apoyo)
		mallas["apoyo_" + zona] = apoyo
	_sombras.clear()
	var carta := QuadMesh.new()
	carta.size = Vector2.ONE
	for sector in _cartas:
		var lista: Array = _cartas[sector]
		# Las prescindibles al final: los perfiles bajos dibujan sólo las primeras.
		lista.sort_custom(func(a, b): return a[3] < b[3])
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = carta
		mm.instance_count = lista.size()
		for i in lista.size():
			mm.set_instance_transform(i, lista[i][0])
			mm.set_instance_color(i, lista[i][1])
			mm.set_instance_custom_data(i, lista[i][2])
		var n := MultiMeshInstance3D.new()
		n.name = "verde_" + sector
		n.multimesh = mm
		n.material_override = _mat_verde
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Las cartas de los dos árboles llegan tan lejos como sus copas.
		n.set_meta("rango", RANGO_COPAS if sector in ["patio", "entrada"] else RANGO_CARTAS)
		n.set_meta("fijas", lista.filter(func(c): return c[3] < .45).size())
		(patio if sector == "patio" else norte).add_child(n)
		verdes[sector] = n
	_cartas.clear()
	calidad([0, 1.0, true, 1.0, 1.0, 1.0])


## La fila de calidad de turno.aplicar_calidad: [multimuestreo, escala, sombras, lluvia, pasto, distancia].
## En Baja y Mínima se dibujan menos cartas (las prescindibles se sembraron al final) y todo llega menos lejos.
func calidad(fila: Array) -> void:
	if not activo:
		return
	_densidad = 1.0 if fila[4] >= .6 else (.7 if fila[4] >= .3 else .5)
	_alcance = clampf(fila[5], .45, 1.0)
	for sector in verdes:
		var n: MultiMeshInstance3D = verdes[sector]
		var mm := n.multimesh
		var fijas: int = n.get_meta("fijas")
		var resto := mm.instance_count - fijas
		mm.visible_instance_count = -1 if _densidad >= 1.0 else fijas + int(resto * (_densidad - .4))
		n.visibility_range_end = n.get_meta("rango") * _alcance
	for lote in mallas:
		var m: MeshInstance3D = mallas[lote]
		m.visibility_range_end = m.get_meta("rango") * _alcance
	if _nodo_aves:
		_nodo_aves.visibility_range_end = 80.0 * _alcance


# --- Las hojas que caen ---


## Seis cartas del sector del patio (las primeras: los perfiles bajos no las recortan) que bajan de la
## copa girando. Sin partículas ni material propio: el mismo MultiMesh del paraíso.
func _hojas_que_caen() -> void:
	for i in CAEN:
		var hoja := {"t": azar.randf(), "dura": azar.randf_range(6.0, 9.0), "giro": azar.randf() * TAU}
		hoja["desde"] = _copa_al_azar()
		hoja["deriva"] = Vector3(azar.randf_range(.3, 1.1), 0, azar.randf_range(-.2, .6))
		_caen.append(hoja)
		var tono := _tono(["#c2a64a", "#b59a3e", "#7b8a45"])
		_carta("patio", HOJA, hoja.desde, Vector2(.14, .1), Basis.IDENTITY, tono, 0.0, false, -1.0)


func _copa_al_azar() -> Vector3:
	return PARAISO + Vector3(azar.randf_range(-2.6, 2.6), azar.randf_range(3.4, 4.2), azar.randf_range(-2.4, 2.4))


## Cada hoja baja meciéndose y vuelve a salir de la copa cuando toca el piso. Sólo se mueven si caen
## (de día y sin lluvia) y si alguien puede verlas; si no, quedan guardadas adentro de la copa.
func _mover_hojas(dt: float) -> void:
	var mm: MultiMesh = verdes["patio"].multimesh
	for i in CAEN:
		var hoja: Dictionary = _caen[i]
		hoja.t += dt / hoja.dura
		if hoja.t >= 1.0:
			hoja.t = 0.0
			hoja.desde = _copa_al_azar()
		var f: float = hoja.t
		var p: Vector3 = hoja.desde + hoja.deriva * f
		p.y = lerpf(hoja.desde.y, .03, f)
		p += Vector3(sin(f * 9.0 + hoja.giro), 0, cos(f * 7.0 + hoja.giro)) * .22
		var vuelta: float = 1.1 + sin(f * 11.0 + hoja.giro) * .7
		var base := Basis(Vector3.UP, hoja.giro + f * 5.0) * Basis(Vector3.RIGHT, vuelta)
		mm.set_instance_transform(i, Transform3D(base.scaled_local(Vector3(.14, .1, 1.0)), p))


func _guardar_hojas() -> void:
	var mm: MultiMesh = verdes["patio"].multimesh
	for i in CAEN:
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * .001), PARAISO + Vector3(0, 4.8, 0)))


# --- Los pájaros ---


func _punto_de(percha: String, f: float) -> Vector3:
	var tramo: Array = PERCHAS[percha]
	var p: Vector3 = tramo[0].lerp(tramo[1], f)
	if percha.begins_with("cable"):
		# La comba del cable entre dos postes (playa._ruta): 6,88 m en el poste y 39 cm menos al medio.
		var u := fposmod(p.x, 16.0) / 16.0
		p.y = 6.88 - 1.56 * u * (1.0 - u) + .012
	return p


func _pajaros() -> void:
	var total := 0
	for b in BANDADAS:
		total += b[2]
	_multi_aves = MultiMesh.new()
	_multi_aves.transform_format = MultiMesh.TRANSFORM_3D
	# El color va en la instancia y el material es el liso de siempre (como las cotorras de animales.gd).
	_multi_aves.use_colors = true
	_multi_aves.mesh = BoxMesh.new()
	# Cuatro cajas por torcaza: el cuerpo, la cabeza y las dos alas.
	_multi_aves.instance_count = total * 4
	for i in total * 4:
		_multi_aves.set_instance_color(i, Color("#8a7f73") if i % 4 < 2 else Color("#6d6257"))
	_nodo_aves = MultiMeshInstance3D.new()
	_nodo_aves.name = "torcazas"
	_nodo_aves.multimesh = _multi_aves
	_nodo_aves.material_override = _mat_liso
	_nodo_aves.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_nodo_aves.visibility_range_end = 80.0
	# Vuelan lejos de donde nacen: la caja de recorte cubre todo el playón y la ruta.
	_nodo_aves.custom_aabb = AABB(Vector3(-30, 0, -45), Vector3(75, 22, 62))
	add_child(_nodo_aves)
	for k in BANDADAS.size():
		var fila: Array = BANDADAS[k]
		var bandada := {
			"percha": fila[0], "casa": fila[0], "otra": fila[1], "vuela": false, "t": 0.0, "dura": 0.0, "lejos": 0.0
		}
		bandada["espanto"] = fila[3]
		bandada["desde"] = _aves.size()
		for i in fila[2]:
			var f: float = (i + azar.randf_range(.2, .8)) / fila[2]
			var p := _punto_de(fila[0], f)
			_aves.append(
				{"p": p, "desde": p, "hasta": p, "f": f, "rumbo": azar.randf() * TAU, "demora": 0.0, "bandada": k}
			)
		bandada["hasta"] = _aves.size()
		_bandadas.append(bandada)
	_pintar_aves()


func _de_noche() -> bool:
	var m: float = j.historia.minutos
	return m >= NOCHE.x or m < NOCHE.y


## Las torcazas no están: de noche, con lluvia fuerte o mientras el día las quiera lejos.
func _sin_aves() -> bool:
	return _de_noche() or j.clima.intensidad > .5


## La cámara de Nico, en el mundo: Vector3.INF si la que dibuja es otra (la portada, un plano fijo).
func _nico() -> Vector3:
	var cam: Camera3D = j.vista.get_camera_3d()
	if cam == null or cam != j.nico.cam or not j.nico.is_inside_tree():
		return Vector3.INF
	return j.nico.global_position


func _volar(k: int, destino: String, callado := false) -> void:
	var b: Dictionary = _bandadas[k]
	b.vuela = true
	b.t = 0.0
	b.lejos = 0.0
	var origen: Vector3 = _aves[b.desde].p
	for i in range(b.desde, b.hasta):
		var ave: Dictionary = _aves[i]
		ave.desde = ave.p
		ave.hasta = _punto_de(destino, ave.f)
		ave.demora = azar.randf_range(0.0, .5)
	var largo: float = origen.distance_to(_aves[b.desde].hasta)
	b.dura = clampf(largo / 8.0, 3.0, 9.0) + .8
	b.percha = destino
	vuelos += 1
	var campo = j.sonido.campo if j.sonido else null
	if not callado and (campo == null or not campo.callado()):
		j.sonido.play_fx("animal_aleteo", origen)


## Deja a todas posadas en su percha de siempre, sin vuelo (cuando vuelven sin que nadie las vea llegar).
func _posar_en_casa() -> void:
	for b in _bandadas:
		b.vuela = false
		b.percha = b.casa
		b.lejos = 0.0
		for i in range(b.desde, b.hasta):
			var ave: Dictionary = _aves[i]
			ave.p = _punto_de(b.casa, ave.f)
			ave.hasta = ave.p
			ave.rumbo = azar.randf_range(-.5, .5) + (PI if i % 2 else 0.0)


## Las torcazas, cada cuadro mientras vuelan y cuatro veces por segundo (`lento`) para decidir.
func _mover_aves(dt: float, lento: bool) -> void:
	var nico := _nico()
	var ausentes := _sin_aves()
	var algo := false
	for k in _bandadas.size():
		var b: Dictionary = _bandadas[k]
		if not b.vuela:
			if lento and _nodo_aves.visible:
				_decidir(k, nico, ausentes)
			continue
		algo = true
		b.t += dt
		for i in range(b.desde, b.hasta):
			var ave: Dictionary = _aves[i]
			var u := clampf((b.t - ave.demora) / (b.dura - .5), 0.0, 1.0)
			var a: Vector3 = ave.desde
			var z: Vector3 = ave.hasta
			var alto := maxf(a.y, z.y) + 3.5 + 1.2 * sin(i * 1.7)
			var c1 := a + Vector3(0, alto - a.y, 0) + (z - a) * .2
			var c2 := z + Vector3(0, alto - z.y, 0) - (z - a) * .2
			var s := 1.0 - u
			var p := s * s * s * a + 3.0 * s * s * u * c1 + 3.0 * s * u * u * c2 + u * u * u * z
			p += Vector3(sin(b.t * 2.1 + i), sin(b.t * 3.3 + i * 2.0) * .4, cos(b.t * 1.7 + i * 1.3)) * .8 * sin(u * PI)
			var d: Vector3 = p - ave.p
			if d.length_squared() > .00001:
				ave.rumbo = atan2(d.x, d.z)
			ave.p = p
		if b.t >= b.dura:
			b.vuela = false
			for i in range(b.desde, b.hasta):
				_aves[i].p = _aves[i].hasta
				_aves[i].rumbo = azar.randf_range(-.5, .5) + (PI if i % 2 else 0.0)
	if algo or lento:
		_pintar_aves()
	if not lento:
		return
	# De noche y con lluvia fuerte no están. Se van volando (sin ruido) y dejan de dibujarse cuando la
	# última llegó lejos; vuelven posadas, cuando nadie mira su percha.
	if _nodo_aves.visible and ausentes and not algo:
		if _bandadas.all(func(b): return b.percha == "lejos"):
			_nodo_aves.hide()
	elif not _nodo_aves.visible and not ausentes:
		_vuelta_t += .25
		var cam: Camera3D = j.vista.get_camera_3d()
		var casa := _punto_de(_bandadas[0].casa, .5)
		if cam == null or _vuelta_t > 20.0 or not j.en_cuadro(cam, casa, 0.0):
			_vuelta_t = 0.0
			_posar_en_casa()
			_pintar_aves()
			_nodo_aves.show()


## Qué hace una bandada posada: se vuela si Nico se le arrima, vuelve cuando él lleva un rato lejos de su
## percha y se va a dormir cuando cae la noche o se larga a llover.
func _decidir(k: int, nico: Vector3, ausentes: bool) -> void:
	var b: Dictionary = _bandadas[k]
	if b.percha == "lejos":
		return
	# La culpa no mueve nada del mundo: mientras Nico la ve, las torcazas no se enteran de nada. Tampoco
	# en medio de una charla o de un plano fijo.
	if j.culpa.activa() != "" or j.ui.modo != "":
		return
	if ausentes:
		_volar(k, "lejos", true)
		return
	var centro: Vector3 = (_aves[b.desde].p + _aves[b.hasta - 1].p) * .5
	if nico != Vector3.INF and Vector2(centro.x - nico.x, centro.z - nico.z).length() < b.espanto:
		_volar(k, b.otra if b.percha == b.casa else b.casa)
	elif b.percha != b.casa:
		var casa := _punto_de(b.casa, .5)
		var lejos: bool = nico == Vector3.INF or Vector2(casa.x - nico.x, casa.z - nico.z).length() > b.espanto * 1.8
		b.lejos = b.lejos + .25 if lejos else 0.0
		if b.lejos > VUELTA:
			_volar(k, b.casa)


func _pintar_aves() -> void:
	for i in _aves.size():
		var ave: Dictionary = _aves[i]
		var b: Dictionary = _bandadas[ave.bandada]
		var vuela: bool = b.vuela and b.t > ave.demora and b.t < b.dura
		var base := Transform3D(Basis(Vector3.UP, ave.rumbo), ave.p + Vector3(0, .07, 0))
		if not vuela:
			# Posada: cada tanto gira la cabeza.
			base = base.rotated_local(Vector3.UP, .35 * sin(_reloj * .7 + i * 2.0))
		_multi_aves.set_instance_transform(
			i * 4, base * Transform3D(Basis.from_scale(Vector3(.1, .1, .24)), Vector3.ZERO)
		)
		var cabeza := Transform3D(Basis.from_scale(Vector3(.065, .065, .075)), Vector3(0, .075, .12))
		_multi_aves.set_instance_transform(i * 4 + 1, base * cabeza)
		var batir := sin(_reloj * 24.0 + i) * .95 if vuela else 1.42
		for k in 2:
			var lado := -1.0 if k == 0 else 1.0
			var ala := Transform3D(
				Basis(Vector3.BACK, lado * batir * (1.0 if vuela else -1.0)), Vector3(.04 * lado, .02, 0)
			)
			ala = ala * Transform3D(Basis.from_scale(Vector3(.24, .015, .13)), Vector3(.12 * lado, 0, 0))
			_multi_aves.set_instance_transform(i * 4 + 2 + k, base * ala)


# --- Las muestras: que ningún sombreador se compile en pleno juego ---


## En Compatibility un material compila una variante por cada combinación de tipos de luz que tocan la
## malla donde se dibuja (ninguna, lámpara, foco, las dos, y aparte si proyectan sombra), y otra según
## haya sol, rayo o niebla. Los miradores de la carga (cercania.gd) dibujan lo que cada uno ve con cada
## ánimo de luz (por eso lo verde no suma miradores propios), pero a lo verde lo alcanzan luces que ningún ánimo trae (el generador, la tele, la
## linterna desde cualquier lado): la primera vez eran cuadros de 60 a 80 ms. Cinco muestras diminutas de
## cada material, cada una con su combinación de luces de mentira (sin energía y de centímetros de
## alcance), van pegadas a la cámara mientras dura una carga: de Empezar, de Continuar o de un día. Así
## cada ánimo deja compiladas las cinco variantes. Fuera de una carga no existen para nadie.
func _armar_muestras() -> void:
	var carta := QuadMesh.new()
	# Dónde va cada muestra: sin luz, con la lámpara, con el foco, con los dos y con el foco con sombra.
	# La lámpara (5 cm de alcance, en el origen) toca la segunda y la cuarta; el foco (8 cm, mirando hacia
	# adelante desde 7 cm atrás y 3 abajo), la tercera y la cuarta.
	var sitios := [
		Vector3(.25, 0, 0), Vector3(0, .03, 0), Vector3(0, -.03, .06), Vector3(0, -.03, 0), Vector3(-.25, 0, 0)
	]
	# Lo que tiene sombreador propio en el relieve (lo plantado, el agua del arroyo) va en las mismas
	# muestras: [malla, material, si va en un MultiMesh].
	var relieve = j.afueras.get("relieve") if j.afueras else null
	var ajenas: Array = relieve.muestras() if relieve else []
	for lugar in sitios:
		var sitio := Node3D.new()
		sitio.position = lugar
		_muestras.add_child(sitio)
		var copias: Array = []
		for lote in ["vereda", "apoyo_vereda"]:
			var m := MeshInstance3D.new()
			m.mesh = mallas[lote].mesh
			m.material_override = mallas[lote].material_override
			copias.append(m)
		# Las cartas y las torcazas: una instancia de cada MultiMesh.
		for fila in [[carta, _mat_verde, true], [_multi_aves.mesh, _mat_liso, false]]:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = true
			mm.use_custom_data = fila[2]
			mm.mesh = fila[0]
			mm.instance_count = 1
			var n := MultiMeshInstance3D.new()
			n.multimesh = mm
			n.material_override = fila[1]
			copias.append(n)
		for fila in ajenas:
			var n: GeometryInstance3D
			if fila[2]:
				var mm := MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.use_colors = true
				mm.use_custom_data = true
				mm.mesh = fila[0]
				mm.instance_count = 1
				n = MultiMeshInstance3D.new()
				n.multimesh = mm
			else:
				n = MeshInstance3D.new()
				n.mesh = fila[0]
			n.material_override = fila[1]
			copias.append(n)
		for copia: GeometryInstance3D in copias:
			copia.scale = Vector3.ONE * .0004
			copia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			copia.extra_cull_margin = 1.0
			sitio.add_child(copia)
	# Una sola lámpara: el tope de luces omni del mundo es corto (luces.TOPE_GLOBAL). Con sombra sólo el
	# foco: ninguna malla de lo verde queda al alcance de una lámpara que proyecte.
	var lampara := OmniLight3D.new()
	lampara.omni_range = .05
	var foco := SpotLight3D.new()
	foco.spot_range = .08
	foco.spot_angle = 20.0
	foco.position = Vector3(0, -.03, .07)
	var con_sombra := SpotLight3D.new()
	con_sombra.spot_range = .08
	con_sombra.spot_angle = 20.0
	con_sombra.position = Vector3(-.25, 0, .05)
	con_sombra.shadow_enabled = true
	for l: Light3D in [lampara, foco, con_sombra]:
		l.light_energy = 0.0
		_muestras.add_child(l)
	# La carga deja sin proceso al turno entero: las muestras siguen a la cámara con la señal del árbol.
	get_tree().process_frame.connect(_seguir_carga)
	tree_exiting.connect(func(): get_tree().process_frame.disconnect(_seguir_carga))


## Una vista que prepara las luces reales no debe recibir las de las muestras.
func suspender_muestras(valor: bool) -> void:
	if activo and valor != _suspendidas:
		_suspendidas = valor
		_seguir_carga()


func _seguir_carga() -> void:
	var cargando: bool = not _suspendidas and (j.carga != null or get_tree().get_meta(&"carga_dia", false))
	if cargando:
		var cam: Camera3D = j.vista.get_camera_3d()
		if cam and cam.is_inside_tree():
			_muestras.global_transform = cam.global_transform.translated_local(Vector3(0, 0, -.4))
			# De a un sitio por cuadro: lo que haya que compilar se reparte y ningún cuadro de la carga
			# deja la ventana sin responder.
			_turno = (_turno + 1) % 5
			for i in 5:
				_muestras.get_child(i).visible = i == _turno
	if cargando != _cargando:
		_cargando = cargando
		_muestras.visible = cargando


# --- El cuadro ---


func _process(dt: float) -> void:
	if not activo or j == null:
		return
	_reloj += dt
	_t -= dt
	var lento := _t <= 0.0
	if lento:
		_t = .25
		var cam: Camera3D = j.vista.get_camera_3d()
		if cam and cam.is_inside_tree():
			# Desde el fondo, lo que queda del otro lado del edificio no se dibuja.
			var z := cam.global_position.z
			if norte.visible and z > SUR_OCULTA:
				norte.hide()
			elif not norte.visible and z < SUR_MUESTRA:
				norte.show()
		var v: Vector3 = j.clima.viento if j.clima else Vector3.ZERO
		_mat_verde.set_shader_parameter("viento", Vector2(v.x, v.z) * .011)
		# Las hojas caen de día y sin lluvia, y sólo se mueven si alguien puede verlas.
		var a_la_vista: bool = j.a_la_vista(PARAISO + Vector3(0, 3, 0), 26.0)
		var cayendo: bool = not _de_noche() and j.clima.intensidad < .4 and a_la_vista
		if caen and not cayendo:
			_guardar_hojas()
		caen = cayendo
	if caen:
		_mover_hojas(dt)
	_mover_aves(dt, lento)


# --- Lo que se usa ---


## El bebedero y la manguera. El banco y el sillón los atiende descanso.gd (son asientos suyos).
func accion(id: String) -> bool:
	if not activo or not _areas.has(id):
		return false
	var donde: Vector3 = _areas[id].global_position
	match id:
		"ev_bebedero":
			j.sonido.play_fx("sorbo", donde)
			j.hud.aviso(Copy.t("vida.bebedero.otra") if _tomo else Copy.t("vida.bebedero"))
			_tomo = true
		"ev_canilla":
			j.sonido.play_fx("clic", donde)
			j.hud.aviso(Copy.t("vida.canilla"))
		_:
			return false
	# En la persecución cualquier ruido avisa (persecucion.gd).
	if j.persecucion.activa:
		j.persecucion.ruido(donde, .6)
	return true


# --- Para las pruebas, las capturas y el panel ---


## Dónde está cada carta, por sector: lo que la prueba coteja con los planos fijos.
func puntos() -> Dictionary:
	var hecho := {}
	for sector in verdes:
		var mm: MultiMesh = verdes[sector].multimesh
		var lista := PackedVector3Array()
		for i in mm.instance_count:
			lista.append(mm.get_instance_transform(i).origin)
		hecho[sector] = lista
	return hecho


func cuenta() -> Dictionary:
	var cartas := {}
	var total := 0
	for sector in verdes:
		cartas[sector] = verdes[sector].multimesh.instance_count
		total += cartas[sector]
	var triangulos := 0
	for lote in mallas:
		triangulos += mallas[lote].mesh.get_faces().size() / 3
	return {
		"mallas": mallas.size(),
		"multimallas": verdes.size() + 1,
		"cartas": cartas,
		"cartas_total": total,
		"triangulos": triangulos,
		"cuerpos": cuerpo.get_child_count(),
		"piezas": piezas.size(),
		"torcazas": _aves.size(),
	}


## Para rotular el plano (herramientas/estacion_lamina.py): nombre y rectángulo en planta de cada cosa.
func plano() -> Array:
	var lista := []
	for pieza in piezas:
		var caja: AABB = pieza[1]
		lista.append([pieza[0], caja.position.x, caja.position.z, caja.size.x, caja.size.z, caja.end.y, pieza[2]])
	return lista
