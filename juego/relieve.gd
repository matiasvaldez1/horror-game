extends Node3D
## El relieve de la 4.1, en maqueta gris (docs/diseno/RELIEVE-4.1.md): la estación al pie de la sierra.
## Todo lo que hoy se pisa o se recorre sigue exactamente llano (LLANO). El relieve nace afuera: tres cerros
## de fondo sin cuerpo (la loma del Puesto al norte, la Aguada al noroeste y el morro del oeste), un lomo
## caminable en el campo del oeste con el mirador arriba, y el arroyo que baja por la quebrada, cruza la
## ruta por una alcantarilla y termina en el tajamar.
## La única fuente de altura es Relieve.altura(x, z): los paños, la colisión, lo plantado y las pruebas
## salen de ahí. Con `-- --sin-relieve` vale cero en todos lados y el mundo queda como en la 4.0.3.
## Es una maqueta: volúmenes grises, sin texturas, sin especies, sin sonido y sin textos. El mundo de hoy
## queda con sus colores, para que se lea qué es nuevo.
## Convención: X crece al este, Z crece al sur (el norte es -Z), alturas en metros sobre el piso de hoy.

## Lo llano: ahí la altura es exactamente cero. La ruta de punta a punta, el campo de enfrente, la estación
## con el pueblo y la laguna, y el fondo de la persecución con todo su monte.
const LLANO: Array[Rect2] = [
	Rect2(-320, -34, 700, 22), Rect2(-96, -76, 268, 42), Rect2(-19.5, -12, 340, 400), Rect2(-102, 11.4, 84, 300)
]
## Pendiente máxima con la que el relieve se despega de lo llano (0,75 son 37°) y metros de arranque suave.
const TALUD := .75
const ARRANQUE := 3.0
## Los lomos: la cresta como polilínea de (x, z, alto, medio ancho).
const LOMOS := {
	"puesto":
	[
		Vector4(-52, -98, 5, 24),
		Vector4(-30, -104, 7.5, 28),
		Vector4(0, -107, 9, 30),
		Vector4(30, -106, 10, 30),
		Vector4(62, -100, 8, 25),
		Vector4(100, -96, 6, 20),
		Vector4(140, -94, 4.5, 18),
		Vector4(172, -94, 3.5, 18),
	],
	"aguada":
	[
		Vector4(-114, -44, 3, 14),
		Vector4(-118, -54, 8, 20),
		Vector4(-120, -64, 11.5, 23),
		Vector4(-117, -82, 11, 23),
		Vector4(-106, -100, 9.5, 22),
		Vector4(-92, -116, 8, 20),
		Vector4(-84, -128, 7, 20),
	],
	"morro":
	[
		Vector4(-110, -5, 3, 14),
		Vector4(-113, 0, 7.5, 20),
		Vector4(-115, 6, 11, 22),
		Vector4(-117, 14, 8.5, 19),
		Vector4(-119, 24, 6.5, 16),
		Vector4(-120, 36, 5.5, 15),
		Vector4(-120, 48, 5, 15),
		Vector4(-120, 62, 4.5, 15),
		Vector4(-120, 86, 3.5, 15),
	],
	# El collado de la quebrada: une la Aguada con el Puesto y hace subir el cauce.
	"collado":
	[Vector4(-78, -82, 0, 12), Vector4(-72, -96, 1.8, 18), Vector4(-66, -110, 3.2, 22), Vector4(-62, -124, 4.2, 22)],
	"lomo":
	[
		Vector4(-22, 0, 0, 9),
		Vector4(-30, .2, 1.1, 9),
		Vector4(-40, .4, 2.6, 8.6),
		Vector4(-50, .6, 3.9, 10.2),
		Vector4(-60, .6, 5.2, 11.5),
		Vector4(-63, .6, 5.5, 11.5),
		Vector4(-67, .6, 5.5, 11.5),
		Vector4(-71.5, .7, 4.0, 10.5),
		Vector4(-76, .8, 2.5, 9.5),
		Vector4(-80.5, .9, 1.0, 8),
		Vector4(-83, 1.0, .2, 6),
	],
}
## El arroyo, de la quebrada al tajamar.
const CAUCE: Array[Vector2] = [
	Vector2(-62, -124),
	Vector2(-66, -110),
	Vector2(-72, -96),
	Vector2(-77, -84),
	Vector2(-79, -75),
	Vector2(-80, -68),
	Vector2(-82, -58),
	Vector2(-86, -48),
	Vector2(-83, -38),
	Vector2(-84, -29.4),
	Vector2(-84, -17),
	Vector2(-86, -11),
	Vector2(-88.5, -4),
	Vector2(-89.5, 3),
	Vector2(-88.5, 8),
	Vector2(-86, 11.4),
	Vector2(-84, 20),
	Vector2(-80, 30),
	Vector2(-77, 38),
	Vector2(-74.5, 45),
	Vector2(-73, 48),
]
## Entre estas dos Z el arroyo pasa por la alcantarilla, debajo de la ruta: ahí no hay agua a la vista.
const ALCANTARILLA := Vector2(-29.4, -17.0)
## El portillo en el alambrado oeste del playón y el mirador: (x, z, alto).
const PORTILLO := Vector3(-18.1, -.5, 0)
const MIRADOR := Vector3(-65, .6, 5.5)
## El hueco del portillo sobre el alambrado (de qué Z a qué Z).
const PORTILLO_Z := Vector2(-2.0, 1.0)
## Los paseos: (x, z, alto). La huella manda: el terreno se talla al perfil de la subida y de la bajada.
const SUBIDA: Array[Vector3] = [
	PORTILLO,
	Vector3(-19.8, -.45, 0),
	Vector3(-24, .2, .25),
	Vector3(-30, .2, 1.0),
	Vector3(-40, .4, 2.5),
	Vector3(-50, .6, 3.9),
	Vector3(-60, .6, 5.1),
	Vector3(-63, .6, 5.5),
	MIRADOR,
	Vector3(-67, .6, 5.5),
]
const BAJADA: Array[Vector3] = [
	Vector3(-67, .6, 5.5),
	Vector3(-71.5, .7, 4.1),
	Vector3(-76, .8, 2.7),
	Vector3(-80.5, .9, 1.3),
	Vector3(-84.5, 1.6, 0)
]
const ORILLA: Array[Vector3] = [
	Vector3(-86, 7.5, 0), Vector3(-84.5, 1.6, 0), Vector3(-84, -4, 0), Vector3(-82.5, -10, 0), Vector3(-81, -13.8, 0)
]
const VUELTA: Array[Vector3] = [
	Vector3(-81, -13.8, 0),
	Vector3(-60, -14, 0),
	Vector3(-40, -14, 0),
	Vector3(-28, -12.6, 0),
	Vector3(-24, -6, .1),
	Vector3(-24, .2, .25),
	PORTILLO,
]
## El arroyo de enfrente: llano, sobre el piso que ya existe.
const ENFRENTE: Array[Vector3] = [
	Vector3(-22, -33, 0),
	Vector3(-30, -35, 0),
	Vector3(-50, -33.5, 0),
	Vector3(-66, -33.5, 0),
	Vector3(-78, -36, 0),
	Vector3(-80, -45, 0),
	Vector3(-83.5, -52, 0),
	Vector3(-88, -52, 0),
	Vector3(-88, -66, 0),
	Vector3(-84, -73, 0),
]
## El campo del oeste: lo único nuevo que se pisa. Lo cierran el alambrado de la banquina, el del playón
## (con el portillo), la pirca del filo de la barranca, el alambrado del sur y la piedra del morro.
const CAMPO := Rect2(-93.5, -16.6, 75.4, 27.6)
## El cierre del sur, de este a oeste: [desde, hasta, qué es]. La pirca rodea el mirador en media luna.
const CIERRE_SUR := [
	[Vector2(-18.1, 10.6), Vector2(-34, 10.6), "alambrado"],
	[Vector2(-34, 10.6), Vector2(-34, 3.0), "alambrado"],
	[Vector2(-34, 3.0), Vector2(-60, 3.0), "pirca"],
	[Vector2(-60, 3.0), Vector2(-62, 3.5), "pirca"],
	[Vector2(-62, 3.5), Vector2(-64.5, 3.9), "pirca"],
	[Vector2(-64.5, 3.9), Vector2(-67.5, 3.6), "pirca"],
	[Vector2(-67.5, 3.6), Vector2(-69.4, 2.6), "pirca"],
	[Vector2(-69.4, 2.6), Vector2(-70, 4.0), "pirca"],
	[Vector2(-70, 4.0), Vector2(-70, 10.8), "pirca"],
	[Vector2(-70, 10.8), Vector2(-89.5, 10.8), "alambrado"],
]
## El cierre del oeste: la barranca de piedra al pie del morro, del otro lado del arroyo.
const CIERRE_OESTE: Array[Vector2] = [
	Vector2(-89.5, 10.8),
	Vector2(-91.8, 8),
	Vector2(-92.8, 3),
	Vector2(-91.8, -4),
	Vector2(-89.3, -11),
	Vector2(-87.3, -16.6),
]
## Las visuales que no se negocian: [nombre, desde, hasta]. Nada de lo plantado las corta y el terreno las
## deja pasar (prueba_relieve). La caja y el playón miran al auto gris (acecho.ENFRENTE) y a su fuga.
const AUTO_GRIS := Vector3(-9.0, .7, -26.78)
const VISUALES := [
	["caja → auto gris", Vector3(-.16, 1.6, 3.72), AUTO_GRIS],
	["playón (-9, 2,5) → auto gris", Vector3(-9, 1.6, 2.5), AUTO_GRIS],
	["surtidores → auto gris", Vector3(2, 1.6, -14), AUTO_GRIS],
	["playón → la fuga hasta x -114", Vector3(-9, 1.6, -2), Vector3(-114, .7, -24.8)],
	["playón (-16, -1,8) → la fuga hasta x -159", Vector3(-16, 1.6, -1.8), Vector3(-159, .7, -24.8)],
	["plano «entrega» → puerta de Irma", Vector3(-8.5, 1.2, -7.5), Vector3(-55.2, 1.0, -35.2)],
	["galería de Irma → playón", Vector3(-56, 1.6, -36), Vector3(-14.5, 1.0, -15.4)],
	["mirador → auto gris", Vector3(-65, 7.1, .6), AUTO_GRIS],
	["mirador → vidriera del shop", Vector3(-65, 7.1, .6), Vector3(0, 2.0, -4)],
	["mirador → surtidores", Vector3(-65, 7.1, .6), Vector3(0, 1.0, -10)],
	["mirador → ruta al oeste", Vector3(-65, 7.1, .6), Vector3(-114, .7, -24.8)],
	["mirador → ruta al este", Vector3(-65, 7.1, .6), Vector3(60, .5, -23)],
	["mirador → alcantarilla", Vector3(-65, 7.1, .6), Vector3(-84, .4, -17.2)],
	["mirador → casa de Irma", Vector3(-65, 7.1, .6), Vector3(-54, 1.5, -40)],
]
## Los paños de malla: [nombre, zona, metros de grilla, si se pisa]. Los que se pisan salen enteros y dan
## la colisión; a los demás no se les emiten los triángulos que caen en lo llano.
const PANOS := [
	["relieve_norte_c", Rect2(-50, -136, 125, 60), 4.0, false],
	["relieve_norte_e", Rect2(75, -124, 117, 48), 4.0, false],
	["relieve_noroeste", Rect2(-146, -148, 96, 114), 4.0, false],
	["relieve_morro", Rect2(-144, -12, 42, 114), 3.0, false],
	["relieve_bajo_o", Rect2(-102, -16.6, 58, 28), 1.0, true],
	["relieve_bajo_e", Rect2(-44, -16.6, 26, 28), 1.0, true],
]
## Con la cámara al sur de esta Z lo del norte deja de dibujarse; vuelve al norte de SUR_MUESTRA (los
## mismos números que usa cercania.gd con el interior de la estación).
const SUR_OCULTA := 24.0
const SUR_MUESTRA := 20.0
## La malla va cinco centímetros debajo de la altura: al ras del piso físico de afueras.
const HUNDIDO := .05
## Los grises de la maqueta.
const GRIS := Color(.44, .44, .42)
const PIEDRA := Color(.31, .31, .3)
const HUELLA := Color(.68, .67, .62)
const LECHO := Color(.33, .38, .4)
const PLAYITA := Color(.58, .57, .52)
const MURO := "#64625d"
const HORMIGON := "#8f8d86"
const PALO := "#4f4c47"
const HILO := "#6f7070"
const AGUA := Color("#587f96")
const CIELO_AGUA := Color("#a9c0cf")
## Siluetas de lo plantado: [tronco, copa] en gris. Cada especie es un volumen con su alto y su ancho.
const SILUETAS := ["eucalipto", "alamo", "sauce", "chato", "mata"]

## Con --sin-relieve queda apagado: altura() devuelve cero y nadie arma nada.
static var activo := true
## Para probar la maqueta con los cerros de fondo más altos o más bajos (el lomo y el morro no cambian:
## al lomo lo mide el paseo y al morro, lo que se ve desde el tajamar). Lo pone capturas_relieve.gd.
static var cerros := 1.0
static var _tramos: Array = []
static var _huellas: Array = []

var j
var af
var azar := RandomNumberGenerator.new()
## Lo que se plantó: [pie, alto, radio, silueta, zona]. Lo leen la prueba y el plano.
var plantados: Array = []
## Metros de pirca, de alambrado nuevo y de agua a la vista.
var metros := {"pirca": 0.0, "alambrado": 0.0, "agua": 0.0}
var paños := {}
var triangulos := 0
var _grillas := {}
var _plantas := {}
var _troncos: Array = []
var _sector_bajo: Node3D
var _sector_enfrente: Node3D
var _cuerpo: StaticBody3D
## Las paredes invisibles de los límites, en un cuerpo aparte: frenan pero no tapan (inquietud.a_la_vista).
var paredes: StaticBody3D
var _mat_plantas: StandardMaterial3D
## Lo del norte (la loma del Puesto, la Aguada, lo de enfrente): desde el fondo queda a más de cien metros
## y detrás del monte y de la estación. Con la cámara al sur de SUR_OCULTA no se dibuja.
var _norte := Node3D.new()
var _t := 0.0
var _mat_agua: ShaderMaterial

# --- La altura ---


static func _preparar() -> void:
	for nombre in LOMOS:
		var cresta: Array = LOMOS[nombre]
		for i in cresta.size() - 1:
			var a: Vector4 = cresta[i]
			var b: Vector4 = cresta[i + 1]
			var medio := maxf(a.w, b.w)
			var caja := Rect2(minf(a.x, b.x), minf(a.y, b.y), absf(a.x - b.x), absf(a.y - b.y)).grow(medio)
			_tramos.append([a, b, caja, nombre in ["puesto", "aguada", "collado"]])
	for huella in [SUBIDA, BAJADA]:
		for i in huella.size() - 1:
			_huellas.append([huella[i], huella[i + 1]])


## Distancia del punto al tramo a-b (en el plano) y por dónde cae (0 en a, 1 en b).
static func _a_tramo(x: float, z: float, ax: float, az: float, bx: float, bz: float) -> Vector2:
	var vx := bx - ax
	var vz := bz - az
	var t := clampf(((x - ax) * vx + (z - az) * vz) / (vx * vx + vz * vz), 0.0, 1.0)
	return Vector2(Vector2(x - ax - vx * t, z - az - vz * t).length(), t)


## Distancia a una polilínea de Vector2 o de Vector3 (x, z, alto).
static func a_linea(x: float, z: float, puntos: Array) -> float:
	var d := INF
	for i in puntos.size() - 1:
		d = minf(d, _a_tramo(x, z, puntos[i].x, puntos[i].y, puntos[i + 1].x, puntos[i + 1].y).x)
	return d


## Metros hasta lo llano (cero adentro).
static func a_lo_llano(x: float, z: float) -> float:
	var d := INF
	for r in LLANO:
		var dx := maxf(maxf(r.position.x - x, x - r.end.x), 0.0)
		var dz := maxf(maxf(r.position.y - z, z - r.end.y), 0.0)
		if dx == 0.0 and dz == 0.0:
			return 0.0
		d = minf(d, sqrt(dx * dx + dz * dz))
	return d


static func _campana(u: float) -> float:
	u = absf(u)
	return (1.0 - u * u) * (1.0 - u * u) if u < 1.0 else 0.0


static func _minimo_suave(a: float, b: float, k := 1.0) -> float:
	var h := maxf(k - absf(a - b), 0.0) / k
	return minf(a, b) - h * h * k / 4.0


static func _forma(x: float, z: float) -> float:
	var h := 0.0
	var q := Vector2(x, z)
	for tramo in _tramos:
		if not (tramo[2] as Rect2).has_point(q):
			continue
		var a: Vector4 = tramo[0]
		var b: Vector4 = tramo[1]
		var dt := _a_tramo(x, z, a.x, a.y, b.x, b.y)
		var alto := lerpf(a.z, b.z, dt.y) * (cerros if tramo[3] else 1.0)
		h = maxf(h, alto * _campana(dt.x / lerpf(a.w, b.w, dt.y)))
	return h


## La altura del terreno en metros. Cero exacto en LLANO y con el relieve apagado.
static func altura(x: float, z: float) -> float:
	if not activo:
		return 0.0
	var llano := a_lo_llano(x, z)
	if llano <= 0.0:
		return 0.0
	if _tramos.is_empty():
		_preparar()
	var h := maxf(0.0, _minimo_suave(_forma(x, z), TALUD * llano * llano / (llano + ARRANQUE)))
	# El arroyo no se cava: el relieve se aparta de él. En la quebrada sube con el collado, en una muesca.
	if h > 0.0 and x > -97.0 and x < -55.0:
		var cauce := a_linea(x, z, CAUCE)
		h *= (.75 + .25 * smoothstep(1.5, 6.0, cauce)) if z < -76.0 else smoothstep(2.0, 6.5, cauce)
	# La huella manda: a menos de 1,5 m vale su perfil; se funde con el terreno hasta los 4,5 m.
	if x < -89.5 or z < -5.5 or z > 6.5:
		return h
	var cerca := 4.5
	var perfil := h
	for tramo in _huellas:
		var a: Vector3 = tramo[0]
		var b: Vector3 = tramo[1]
		var dt := _a_tramo(x, z, a.x, a.y, b.x, b.y)
		if dt.x < cerca:
			cerca = dt.x
			perfil = lerpf(a.z, b.z, dt.y)
	return h + (perfil - h) * (1.0 - smoothstep(1.5, 4.5, cerca))


## Dónde se apoya algo: la altura menos lo que se hunde la malla.
static func pie(x: float, z: float) -> Vector3:
	return Vector3(x, altura(x, z) - HUNDIDO, z)


static func normal(x: float, z: float, e := .5) -> Vector3:
	var gx := (altura(x + e, z) - altura(x - e, z)) / (2.0 * e)
	var gz := (altura(x, z + e) - altura(x, z - e)) / (2.0 * e)
	return Vector3(-gx, 1.0, -gz).normalized()


## Grados de pendiente del terreno en el punto.
static func pendiente(x: float, z: float) -> float:
	return rad_to_deg(acos(clampf(normal(x, z).y, -1.0, 1.0)))


## Medio ancho del agua en cada punto del cauce: la quebrada, enfrente, el bajo con su olla y el monte.
static func medio_cauce(z: float) -> float:
	if z < -75.0:
		return .75
	if z < ALCANTARILLA.x:
		return 1.25
	if z < 11.4:
		return 1.5 + 1.0 * (1.0 - smoothstep(0.0, 4.0, absf(z - 3.0)))
	return 1.0


## El punto cae en el cauce del arroyo, con `medio_ancho` metros a cada lado del eje.
static func en_cauce(p: Vector3, medio_ancho := 2.5) -> bool:
	if not activo or p.x > -55.0 or p.x < -97.0:
		return false
	return a_linea(p.x, p.z, CAUCE) < medio_ancho


## El punto está en el agua del arroyo (en el plano): no debajo de la ruta.
static func en_agua(p: Vector3) -> bool:
	if p.z > ALCANTARILLA.x and p.z < ALCANTARILLA.y:
		return false
	return en_cauce(p, medio_cauce(p.z))


## Lo que queda de la velocidad de Nico con el agua a los tobillos: el arroyo se vadea, despacio.
static func frenar(pos: Vector3, v: Vector3) -> Vector3:
	if not en_agua(pos):
		return v
	var plano := Vector2(v.x, v.z).limit_length(1.2)
	return Vector3(plano.x, v.y, plano.y)


## Ahí no crece el pasto de afueras: el agua y las huellas de los paseos nuevos.
static func sin_pasto(q: Vector2) -> bool:
	if not activo or q.x > -17.0 or q.x < -97.0:
		return false
	if a_linea(q.x, q.y, CAUCE) < medio_cauce(q.y) + .4:
		return true
	if not CAMPO.has_point(q):
		return false
	for paseo in [SUBIDA, BAJADA, ORILLA, VUELTA]:
		if a_linea(q.x, q.y, paseo) < 1.0:
			return true
	# Ni donde una mata de un metro cortaría una de las visuales que no se negocian.
	var punta := altura(q.x, q.y) + 1.1
	if punta < 1.2:
		return false
	for visual in VISUALES:
		var a: Vector3 = visual[1]
		var b: Vector3 = visual[2]
		var dt := _a_tramo(q.x, q.y, a.x, a.z, b.x, b.z)
		if dt.x < .8 and punta > lerpf(a.y, b.y, dt.y) - .15:
			return true
	return false


## Los hilos del alambrado del playón en `x`, de qué Z a qué Z: el del oeste se abre en el portillo.
static func hilos(x: float) -> Array:
	if not activo or x > 0.0:
		return [Vector2(-17, 10)]
	return [Vector2(-17, PORTILLO_Z.x), Vector2(PORTILLO_Z.y, 10)]


## Qué corta la visual de `a` a `b`: el terreno, con `despeje` metros de luz. Devuelve el despeje mínimo.
static func despeje(a: Vector3, b: Vector3, pasos := 400) -> float:
	var peor := INF
	for k in range(1, pasos):
		var p := a.lerp(b, float(k) / pasos)
		peor = minf(peor, p.y - altura(p.x, p.z))
	return peor


# --- El armado ---


func montar(afueras) -> void:
	af = afueras
	j = af.j
	name = "relieve"
	if not activo:
		return
	azar.seed = 4101
	_norte.name = "relieve_norte"
	add_child(_norte)
	_sector_bajo = j.cercania.sector("bajo", Rect2(-96, -17, 78, 29), 55.0)
	_sector_enfrente = j.cercania.sector("arroyo_enfrente", Rect2(-94, -76, 26, 48), 60.0)
	_cuerpo = StaticBody3D.new()
	_cuerpo.name = "relieve_piso"
	_sector_bajo.add_child(_cuerpo)
	paredes = StaticBody3D.new()
	paredes.name = "relieve_paredes"
	_sector_bajo.add_child(paredes)
	_recortar_lote("arado_-93_-13")
	_recortar_lote("maiz_-56_-12")
	_armar_paños()
	_armar_arroyo()
	_alcantarilla()
	_cierres()
	_portillo()
	_trazo_enfrente()
	_plantar_todo()
	_pircas_sueltas()
	_miradores()


## Los dos lotes del campo del oeste quedan debajo del lomo: se les saca lo que cae al norte del monte del
## fondo (z 11,4). Lo que tienen debajo de los talas queda como estaba.
func _recortar_lote(nombre: String) -> void:
	var lote: MeshInstance3D = af.get_node_or_null(nombre)
	if lote == null:
		return
	var corte := LLANO[3].position.y
	var arr := lote.mesh.surface_get_arrays(0)
	var material := lote.mesh.surface_get_material(0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var nuevo := []
	nuevo.resize(Mesh.ARRAY_MAX)
	var quedan := PackedInt32Array()
	for i in range(0, v.size(), 3):
		var centro: Vector3 = lote.transform * ((v[i] + v[i + 1] + v[i + 2]) / 3.0)
		if centro.z >= corte:
			quedan.append_array([i, i + 1, i + 2])
	for tipo in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV]:
		if arr[tipo] == null:
			continue
		var fuente = arr[tipo]
		var destino = fuente.duplicate()
		destino.resize(quedan.size())
		for k in quedan.size():
			destino[k] = fuente[quedan[k]]
		nuevo[tipo] = destino
	var malla := ArrayMesh.new()
	if not quedan.is_empty():
		malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, nuevo)
		malla.surface_set_material(0, material)
	lote.mesh = malla
	for hijo in lote.get_children():
		if not hijo is MultiMeshInstance3D:
			continue
		var viejo: MultiMesh = hijo.multimesh
		var lugares: Array[Transform3D] = []
		for i in viejo.instance_count:
			var t := viejo.get_instance_transform(i)
			if (lote.transform * t.origin).z >= corte:
				lugares.append(t)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = viejo.mesh
		mm.instance_count = lugares.size()
		for i in lugares.size():
			mm.set_instance_transform(i, lugares[i])
		hijo.multimesh = mm


## Las líneas de una grilla de `desde` a `hasta`: pasan por las forzadas y entre una y otra no hay más
## de `paso` metros. Así los bordes de lo llano y los de los paños vecinos caen siempre en un vértice.
static func _lineas(desde: float, hasta: float, paso: float, forzadas: Array) -> PackedFloat32Array:
	var cortes: Array = [desde, hasta]
	for f in forzadas:
		if f > desde + .01 and f < hasta - .01:
			cortes.append(f)
	cortes.sort()
	var lineas := PackedFloat32Array([desde])
	for i in cortes.size() - 1:
		var a: float = cortes[i]
		var b: float = cortes[i + 1]
		if b - a < .01:
			continue
		var n := ceili((b - a) / paso - .001)
		for k in range(1, n + 1):
			lineas.append(lerpf(a, b, float(k) / n))
	return lineas


func _armar_paños() -> void:
	var material: ShaderMaterial = af._material_pueblo()
	var bordes_x := []
	var bordes_z := []
	for r in LLANO:
		bordes_x.append_array([r.position.x, r.end.x])
		bordes_z.append_array([r.position.y, r.end.y])
	# Los paños que se pisan van primero: el del morro copia sus líneas para no dejar rendijas en la junta.
	var orden := PANOS.duplicate()
	orden.sort_custom(func(a, b): return a[3] and not b[3])
	var finas_z := []
	var caras := PackedVector3Array()
	for fila in orden:
		var nombre: String = fila[0]
		var zona: Rect2 = fila[1]
		var xs := _lineas(zona.position.x, zona.end.x, fila[2], bordes_x)
		var zs := _lineas(zona.position.y, zona.end.y, fila[2], bordes_z + finas_z)
		if fila[3] and finas_z.is_empty():
			finas_z = Array(zs)
		var nx := xs.size()
		var nz := zs.size()
		var alturas := PackedFloat32Array()
		alturas.resize(nx * nz)
		var llanos := PackedByteArray()
		llanos.resize(nx * nz)
		for k in nz:
			for i in nx:
				alturas[k * nx + i] = altura(xs[i], zs[k])
				llanos[k * nx + i] = 1 if a_lo_llano(xs[i], zs[k]) <= 0.0 else 0
		_grillas[nombre] = {"zona": zona, "xs": xs, "zs": zs, "alturas": alturas}
		var v := PackedVector3Array()
		var nr := PackedVector3Array()
		var co := PackedColorArray()
		v.resize(nx * nz)
		nr.resize(nx * nz)
		co.resize(nx * nz)
		for k in nz:
			for i in nx:
				var c := k * nx + i
				v[c] = Vector3(xs[i], alturas[c] - HUNDIDO, zs[k])
				var i0 := maxi(i - 1, 0)
				var i1 := mini(i + 1, nx - 1)
				var k0 := maxi(k - 1, 0)
				var k1 := mini(k + 1, nz - 1)
				var gx := (alturas[k * nx + i1] - alturas[k * nx + i0]) / (xs[i1] - xs[i0])
				var gz := (alturas[k1 * nx + i] - alturas[k0 * nx + i]) / (zs[k1] - zs[k0])
				nr[c] = Vector3(-gx, 1.0, -gz).normalized()
				co[c] = _tinte(xs[i], zs[k], nr[c].y, fila[3])
		var indices := PackedInt32Array()
		for k in nz - 1:
			for i in nx - 1:
				var a := k * nx + i
				var b := a + 1
				var d := a + nx
				var c := d + 1
				for tri in [[a, b, c], [a, c, d]]:
					if not fila[3] and llanos[tri[0]] and llanos[tri[1]] and llanos[tri[2]]:
						continue
					indices.append_array(tri)
					if fila[3]:
						caras.append_array([v[tri[0]], v[tri[1]], v[tri[2]]])
		if indices.is_empty():
			continue
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = nr
		arr[Mesh.ARRAY_COLOR] = co
		arr[Mesh.ARRAY_INDEX] = indices
		var malla := ArrayMesh.new()
		malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var m := MeshInstance3D.new()
		m.name = nombre
		m.mesh = malla
		m.material_override = material
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		(_norte if nombre.begins_with("relieve_nor") else self).add_child(m)
		paños[nombre] = m
		triangulos += indices.size() / 3
	# Lo que se pisa es lo que se ve: la colisión son los mismos triángulos de los dos paños del bajo.
	var forma := ConcavePolygonShape3D.new()
	forma.backface_collision = true
	forma.set_faces(caras)
	var col := CollisionShape3D.new()
	col.name = "suelo"
	col.shape = forma
	_cuerpo.add_child(col)
	# Y un piso de seguridad llano, más abajo: nada cae al vacío.
	var red := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(86, .2, 30)
	red.shape = caja
	red.position = Vector3(-60, -.45, -2.6)
	_cuerpo.add_child(red)


## El gris de cada vértice: la piedra donde el terreno se empina y, en lo que se pisa, la huella de los
## paseos, el lecho del arroyo y la playita de la orilla.
func _tinte(x: float, z: float, plano: float, pisable: bool) -> Color:
	var tono := GRIS.lerp(PIEDRA, smoothstep(.2, .42, 1.0 - plano))
	if not pisable:
		return tono
	var cauce := a_linea(x, z, CAUCE)
	if cauce < 5.0 and z > -16.0:
		tono = tono.lerp(PLAYITA, 1.0 - smoothstep(2.4, 5.0, cauce))
		tono = tono.lerp(LECHO, 1.0 - smoothstep(medio_cauce(z) - .4, medio_cauce(z) + .5, cauce))
	var huella := INF
	for paseo in [SUBIDA, BAJADA, ORILLA, VUELTA]:
		huella = minf(huella, a_linea(x, z, paseo))
	return tono.lerp(HUELLA, 1.0 - smoothstep(.5, 1.5, huella))


## La altura de la malla en el punto (lo que se ve y se pisa), interpolada en su triángulo. Fuera de los
## paños vale la altura de la función.
func suelo(x: float, z: float) -> float:
	var q := Vector2(x, z)
	for nombre in _grillas:
		var g: Dictionary = _grillas[nombre]
		if not (g.zona as Rect2).has_point(q):
			continue
		var xs: PackedFloat32Array = g.xs
		var zs: PackedFloat32Array = g.zs
		var i := clampi(xs.bsearch(x, false) - 1, 0, xs.size() - 2)
		var k := clampi(zs.bsearch(z, false) - 1, 0, zs.size() - 2)
		var u := clampf((x - xs[i]) / (xs[i + 1] - xs[i]), 0.0, 1.0)
		var w := clampf((z - zs[k]) / (zs[k + 1] - zs[k]), 0.0, 1.0)
		var al: PackedFloat32Array = g.alturas
		var nx := xs.size()
		var ha := al[k * nx + i]
		var hb := al[k * nx + i + 1]
		var hd := al[(k + 1) * nx + i]
		var hc := al[(k + 1) * nx + i + 1]
		if u >= w:
			return ha + u * (hb - ha) + w * (hc - hb)
		return ha + u * (hc - hd) + w * (hd - ha)
	return altura(x, z)


## Una polilínea suavizada: puntos cada `paso` metros, como mucho.
static func _suave(puntos: Array, paso: float) -> PackedVector2Array:
	var salida := PackedVector2Array()
	for i in puntos.size() - 1:
		var a: Vector2 = puntos[i]
		var b: Vector2 = puntos[i + 1]
		var antes: Vector2 = puntos[maxi(i - 1, 0)]
		var despues: Vector2 = puntos[mini(i + 2, puntos.size() - 1)]
		var n := maxi(1, ceili(a.distance_to(b) / paso))
		for k in n:
			salida.append(a.cubic_interpolate(b, antes, despues, float(k) / n))
	salida.append(puntos[-1])
	return salida


# --- El arroyo ---


## El agua provisoria: una cinta por tramo, con el sombreador de la laguna (el mismo programa). No se dibuja
## debajo de la ruta. La de la quebrada sigue al terreno; la de enfrente va sobre el piso de siempre; la
## del bajo y la del monte van en el sector del bajo y llegan a la punta oeste del tajamar. En el monte del
## fondo el agua pasa entre los troncos: no se saca ni se corre un solo árbol.
func _armar_arroyo() -> void:
	_mat_agua = ShaderMaterial.new()
	_mat_agua.shader = load("res://laguna.gd").sombreador_agua()
	_mat_agua.set_shader_parameter("color", AGUA)
	_mat_agua.set_shader_parameter("cielo", CIELO_AGUA)
	var eje := _suave(CAUCE, 1.2)
	# [nombre, desde qué Z, hasta qué Z, padre, nivel fijo (NAN: sigue al terreno)]
	for tramo in [
		["agua_quebrada", -INF, -75.0, _norte, NAN],
		["agua_enfrente", -75.0, ALCANTARILLA.x, _sector_enfrente, .02],
		["agua_bajo", ALCANTARILLA.y, 11.4, _sector_bajo, 0.0],
		["agua_monte", 11.4, INF, _sector_bajo, -.03],
	]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var antes := []
		for i in eje.size():
			var p := eje[i]
			if p.y < tramo[1] - .01 or p.y > tramo[2] + .01:
				antes = []
				continue
			var rumbo := (eje[mini(i + 1, eje.size() - 1)] - eje[maxi(i - 1, 0)]).normalized()
			var lado := rumbo.orthogonal() * medio_cauce(p.y)
			var orillas := []
			for q in [p - lado, p + lado]:
				var y: float = tramo[4]
				if is_nan(y):
					y = maxf(suelo(q.x, q.y), suelo(p.x, p.y)) + .08
				orillas.append(Vector3(q.x, y, q.y))
			if not antes.is_empty():
				for v in [antes[0], orillas[0], orillas[1], antes[0], orillas[1], antes[1]]:
					st.set_normal(Vector3.UP)
					st.add_vertex(v)
				metros.agua += (orillas[0] + orillas[1]).distance_to(antes[0] + antes[1]) * .5
			antes = orillas
		var m := MeshInstance3D.new()
		m.name = tramo[0]
		m.mesh = st.commit()
		m.material_override = _mat_agua
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tramo[3].add_child(m)
	# El vado de enfrente: cinco piedras chatas para cruzar sin mojarse.
	for k in 5:
		var p := Vector2(-82.6 - k * .95, -52.0 + sin(k * 1.7) * .35)
		af._p(Vector3(p.x, .03, p.y), Vector3(.7, .16, .6), MURO, Basis(Vector3.UP, k * 1.3))


## Dos cabeceras de hormigón con la boca oscura, una en cada banquina, y dos guardarraíles bajos.
func _alcantarilla() -> void:
	var x := CAUCE[9].x
	for lado in [-1.0, 1.0]:
		var z := ALCANTARILLA.x + .5 if lado < 0 else ALCANTARILLA.y - .5
		af._p(Vector3(x, .4, z), Vector3(4.2, .9, .35), HORMIGON)
		af._p(Vector3(x, .22, z - lado * .2), Vector3(1.9, .62, .1), "#2a2c2d")
		for ala in [-1.0, 1.0]:
			af._p(
				Vector3(x + ala * 2.6, .28, z - lado * .75),
				Vector3(1.8, .66, .3),
				HORMIGON,
				Basis(Vector3.UP, ala * lado * .9)
			)
		var borde := -27.9 if lado < 0 else -18.1
		for poste in [-3.0, -1.0, 1.0, 3.0]:
			af._p(Vector3(x + poste, .28, borde), Vector3(.12, .66, .12), PALO)
		af._p(Vector3(x, .5, borde), Vector3(7.0, .26, .06), "#a5a49c")


# --- Los límites ---


## Pared invisible de A a B a la altura del terreno, en pedazos cortos, en el cuerpo del sector.
func _pared(a: Vector2, b: Vector2) -> void:
	var n := maxi(1, ceili(a.distance_to(b) / 2.5))
	var d := b - a
	for k in n:
		var p := a.lerp(b, (k + .5) / n)
		var col := CollisionShape3D.new()
		var forma := BoxShape3D.new()
		forma.size = Vector3(.4, 5.0, d.length() / n + .5)
		col.shape = forma
		col.position = Vector3(p.x, suelo(p.x, p.y) + 1.6, p.y)
		col.rotation.y = atan2(d.x, d.y)
		paredes.add_child(col)


## Una pirca de piedra seca de A a B: cajas de sesenta a ochenta centímetros apoyadas en el terreno.
func _pirca(a: Vector2, b: Vector2) -> void:
	var largo := a.distance_to(b)
	var n := maxi(1, roundi(largo / 1.1))
	var yaw := atan2((b - a).x, (b - a).y)
	for k in n:
		var p := a.lerp(b, (k + .5) / n) + Vector2(azar.randf_range(-.08, .08), azar.randf_range(-.08, .08))
		var alto := azar.randf_range(.6, .8)
		var gris := Color(MURO) * azar.randf_range(.88, 1.08)
		af._p(
			Vector3(p.x, suelo(p.x, p.y) - HUNDIDO + alto * .5 - .08, p.y),
			Vector3(azar.randf_range(.5, .62), alto, largo / n + .12),
			"#" + gris.to_html(false),
			Basis(Vector3.UP, yaw + azar.randf_range(-.09, .09))
		)
	metros.pirca += largo


## Un alambrado de A a B con cada poste bajado a su altura y cuatro hilos que siguen al terreno.
func _alambrado(a: Vector2, b: Vector2) -> void:
	var largo := a.distance_to(b)
	var n := maxi(1, roundi(largo / 3.0))
	var puntas: Array[Vector3] = []
	for k in n + 1:
		var p := a.lerp(b, float(k) / n)
		var base := Vector3(p.x, suelo(p.x, p.y) - HUNDIDO, p.y)
		var torcido := (
			Basis(Vector3(1, 0, 0), azar.randf_range(-.1, .1)) * Basis(Vector3(0, 0, 1), azar.randf_range(-.1, .1))
		)
		af._p(base + torcido * Vector3(0, .65, 0), Vector3(.13, 1.45, .13), PALO, torcido)
		puntas.append(base)
	for k in n:
		for alto in [.32, .62, .92, 1.22]:
			af._t3(puntas[k] + Vector3.UP * alto, puntas[k + 1] + Vector3.UP * alto, .014, HILO)
	metros.alambrado += largo


func _cierres() -> void:
	for tramo in CIERRE_SUR:
		if tramo[2] == "pirca":
			_pirca(tramo[0], tramo[1])
		else:
			_alambrado(tramo[0], tramo[1])
		_pared(tramo[0], tramo[1])
	# La piedra grande del mirador, para apoyarse.
	af._p(
		Vector3(-66.3, suelo(-66.3, 2.7) + .3, 2.7),
		Vector3(1.3, .9, .85),
		"#5c5a56",
		Basis(Vector3.UP, .4) * Basis(Vector3(1, 0, 0), .12)
	)
	# La barranca de piedra del morro: peñas de uno a dos metros y medio contra la orilla oeste del arroyo.
	var orilla := _suave(CIERRE_OESTE, 1.4)
	for i in orilla.size() - 1:
		_pared(orilla[i], orilla[i + 1])
		for fila in 2:
			var p := orilla[i] + Vector2(-.9 - fila * 1.3 + azar.randf_range(-.3, .3), azar.randf_range(-.4, .4))
			var alto := azar.randf_range(1.2, 2.6) + fila * .6
			var gris := PIEDRA * azar.randf_range(.86, 1.06)
			af._p(
				Vector3(p.x, suelo(p.x, p.y) + alto * .5 - .3, p.y),
				Vector3(azar.randf_range(1.5, 2.4), alto, azar.randf_range(1.5, 2.3)),
				"#" + gris.to_html(false),
				Basis(Vector3.UP, azar.randf() * TAU) * Basis(Vector3(1, 0, 0), azar.randf_range(-.14, .14))
			)


## El portillo: dos postes más altos, la hoja abierta hacia el campo y la huella pisada de los dos lados.
func _portillo() -> void:
	for z in [PORTILLO_Z.x, PORTILLO_Z.y]:
		af._p(Vector3(-18, .95, z), Vector3(.2, 2.0, .2), PALO)
	af._p(Vector3(-18, 1.95, PORTILLO.y), Vector3(.14, .14, 3.2), PALO)
	var hoja := Basis(Vector3.UP, -1.15)
	for alto in [.35, .75, 1.15]:
		af._p(Vector3(-18.9, alto, PORTILLO_Z.x - 1.1), Vector3(.06, .09, 2.5), "#77756f", hoja)
	af._p(Vector3(-17.2, -.03, PORTILLO.y), Vector3(1.8, .05, 2.2), "#" + HUELLA.to_html(false))


## Saca la pared invisible del lado oeste del playón en el hueco del portillo: queda en dos pedazos.
func abrir_portillo() -> void:
	if not activo:
		return
	for t in j.playa.get("topes"):
		if absf(t.position.x + 18.1) > .05:
			continue
		var lateral: CollisionShape3D = t.get_child(0)
		var desde: float = t.position.z + lateral.position.z - lateral.shape.size.z * .5
		var hasta: float = t.position.z + lateral.position.z + lateral.shape.size.z * .5
		var norte := PORTILLO_Z.x + .15
		var sur := PORTILLO_Z.y - .15
		lateral.shape.size.z = norte - desde
		lateral.position.z = (desde + norte) * .5 - t.position.z
		var otro := CollisionShape3D.new()
		var forma := BoxShape3D.new()
		forma.size = Vector3(lateral.shape.size.x, lateral.shape.size.y, hasta - sur)
		otro.shape = forma
		otro.position = Vector3(0, lateral.position.y, (sur + hasta) * .5 - t.position.z)
		t.add_child(otro)


func _process(dt: float) -> void:
	_t -= dt
	if _t > 0.0 or j == null:
		return
	_t = .2
	var cam: Camera3D = j.vista.get_camera_3d()
	if cam == null or not cam.is_inside_tree():
		return
	var z := cam.global_position.z
	if _norte.visible and z > SUR_OCULTA:
		_norte.hide()
	elif not _norte.visible and z < SUR_MUESTRA:
		_norte.show()


## Lo que Nico suelta en el campo del oeste se queda ahí.
func dentro(q: Vector2) -> bool:
	return activo and CAMPO.has_point(q)


## El paseo del arroyo de enfrente: el trazo, sobre el piso de siempre.
func _trazo_enfrente() -> void:
	var puntos := []
	for p in ENFRENTE:
		puntos.append(Vector2(p.x, p.y))
	var linea := _suave(puntos, 1.6)
	for i in linea.size() - 1:
		var a := linea[i]
		var b := linea[i + 1]
		var c := (a + b) * .5
		if a_linea(c.x, c.y, CAUCE) < medio_cauce(c.y):
			continue
		af._p(
			Vector3(c.x, -.012, c.y),
			Vector3(1.3, .03, a.distance_to(b) + .1),
			"#" + HUELLA.to_html(false),
			Basis(Vector3.UP, atan2((b - a).x, (b - a).y))
		)


# --- Lo plantado ---


## La malla de una silueta, de un metro de alto y un metro de ancho: el tronco y la copa en grises.
func _silueta(tipo: String) -> ArrayMesh:
	var tronco := Color(.27, .27, .26)
	var copa := Color(.45, .46, .44)
	# [malla, dónde, color]: cilindros para los troncos, elipsoides y conos para las copas.
	var piezas := []
	match tipo:
		"eucalipto":
			piezas = [
				[_cilindro(.03, .05, 6), _en(Vector3(0, .26, 0), Vector3(1, .52, 1)), tronco],
				[_esfera(), _en(Vector3(0, .62, 0), Vector3(.36, .19, .36)), copa * 1.04],
				[_esfera(), _en(Vector3(.12, .84, .05), Vector3(.3, .16, .3)), copa * 1.1],
				[_esfera(), _en(Vector3(-.15, .74, -.1), Vector3(.26, .14, .26)), copa],
				[_esfera(), _en(Vector3(-.2, .49, .12), Vector3(.2, .09, .2)), copa * .94],
			]
		"alamo":
			piezas = [
				[_cilindro(.05, .07, 5), _en(Vector3(0, .1, 0), Vector3(1, .2, 1)), tronco],
				[_cilindro(.1, .5, 7), _en(Vector3(0, .57, 0), Vector3(1, .86, 1)), copa * 1.02],
			]
		"sauce":
			piezas = [
				[_cilindro(.045, .07, 6), _en(Vector3(0, .2, 0), Vector3(1, .4, 1)), tronco],
				[_esfera(), _en(Vector3(0, .64, 0), Vector3(.47, .32, .47)), copa * .98],
				[_esfera(), _en(Vector3(.06, .48, 0), Vector3(.5, .19, .5)), copa * .9],
			]
		"chato":
			piezas = [
				[_cilindro(.035, .055, 5), _en(Vector3(0, .26, 0), Vector3(1, .52, 1)), tronco],
				[_esfera(), _en(Vector3(0, .72, 0), Vector3(.5, .2, .5)), copa],
				[_esfera(), _en(Vector3(.2, .84, .08), Vector3(.33, .15, .33)), copa * 1.06],
				[_esfera(), _en(Vector3(-.22, .66, -.1), Vector3(.3, .15, .3)), copa * .93],
			]
		"mata":
			piezas = [
				[_esfera(), _en(Vector3(0, .46, 0), Vector3(.46, .52, .46)), copa * .96],
				[_esfera(), _en(Vector3(.26, .3, .1), Vector3(.28, .32, .28)), copa * .88],
			]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for pieza in piezas:
		var arr: Array = pieza[0]
		var t: Transform3D = pieza[1]
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var nr: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var normales := t.basis.inverse().transposed()
		for i in arr[Mesh.ARRAY_INDEX]:
			st.set_color(pieza[2])
			st.set_normal((normales * nr[i]).normalized())
			st.add_vertex(t * v[i])
	return st.commit()


static func _en(centro: Vector3, escala: Vector3) -> Transform3D:
	return Transform3D(Basis.from_scale(escala), centro)


func _cilindro(arriba: float, abajo: float, lados: int) -> Array:
	var c := CylinderMesh.new()
	c.top_radius = arriba
	c.bottom_radius = abajo
	c.height = 1.0
	c.radial_segments = lados
	c.rings = 0
	return c.get_mesh_arrays()


func _esfera() -> Array:
	var e := SphereMesh.new()
	e.radius = 1.0
	e.height = 2.0
	e.radial_segments = 8
	e.rings = 4
	return e.get_mesh_arrays()


## Lo plantado corta alguna de las visuales que no se negocian.
func tapa(p: Vector2, alto: float, radio: float) -> String:
	var punta := suelo(p.x, p.y) + alto
	for visual in VISUALES:
		var a: Vector3 = visual[1]
		var b: Vector3 = visual[2]
		var dt := _a_tramo(p.x, p.y, a.x, a.z, b.x, b.z)
		if dt.x < radio + .6 and punta > lerpf(a.y, b.y, dt.y) - .4:
			return visual[0]
	return ""


## Planta uno: lo anota para su MultiMesh. Devuelve falso si corta una visual o cae donde no debe.
func _planta(zona: String, tipo: String, p: Vector2, alto: float, ancho: float, solido := false) -> bool:
	if tapa(p, alto, ancho * .5) != "":
		return false
	var clave := zona + "/" + tipo
	if not _plantas.has(clave):
		_plantas[clave] = []
	var y := suelo(p.x, p.y) - .1
	var base := Basis(Vector3.UP, azar.randf() * TAU).scaled(Vector3(ancho, alto, ancho))
	var gris := azar.randf_range(.9, 1.08)
	_plantas[clave].append([Transform3D(base, Vector3(p.x, y, p.y)), Color(gris, gris, gris)])
	plantados.append([Vector3(p.x, y, p.y), alto, ancho * .5, tipo, zona])
	if solido:
		_troncos.append([Vector3(p.x, y, p.y), ancho * .08, zona])
	return true


## Hasta `cuantos` lugares en `zona`, separados `aparte` metros entre sí y de lo ya plantado, que cumplan
## con `acepta`.
func _lugares(cuantos: int, zona: Rect2, aparte: float, acepta: Callable) -> Array[Vector2]:
	var lista: Array[Vector2] = []
	for intento in cuantos * 60:
		if lista.size() >= cuantos:
			break
		var p := Vector2(azar.randf_range(zona.position.x, zona.end.x), azar.randf_range(zona.position.y, zona.end.y))
		if not acepta.call(p):
			continue
		var libre := true
		for q in lista:
			if q.distance_to(p) < aparte:
				libre = false
				break
		if libre:
			lista.append(p)
	return lista


func _a_un_paseo(p: Vector2) -> float:
	var d := INF
	for paseo in [SUBIDA, BAJADA, ORILLA, VUELTA, ENFRENTE]:
		d = minf(d, a_linea(p.x, p.y, paseo))
	return d


func _plantar_todo() -> void:
	# Los eucaliptos de la gomería, en dos filas: lo más alto que hay cerca de la estación, marcan el portillo.
	for fila in 2:
		for k in 4:
			var p := Vector2(
				-21.6 - k * 3.0 - fila * 1.2 + azar.randf_range(-.5, .5), 5.0 + fila * 3.6 + azar.randf_range(-.5, .5)
			)
			_planta("oeste", "eucalipto", p, azar.randf_range(11, 13.5), azar.randf_range(5, 6.5), true)
	# La cresta del lomo: molles y talas del lado sur de la huella, pasando la pirca.
	for p in _lugares(9, Rect2(-61, 5.6, 25, 3.2), 2.6, func(_q): return true):
		_planta("oeste", "chato", p, azar.randf_range(4, 6), azar.randf_range(3.6, 5.0))
	# La cara norte: espinillos sueltos, por debajo de la línea del mirador a la banquina, y pajonal.
	for p in _lugares(10, Rect2(-60, -10, 34, 8), 3.5, func(q): return _a_un_paseo(q) > 2.5):
		_planta("oeste", "chato", p, azar.randf_range(1.5, 2.5), azar.randf_range(2.2, 3.4), true)
	for p in _lugares(26, Rect2(-62, -11, 40, 9), 1.2, func(q): return _a_un_paseo(q) > 1.6):
		_planta("bajo", "mata", p, azar.randf_range(.5, 1.0), azar.randf_range(.8, 1.4))
	# El bajo: sauces sobre las dos orillas (los altos, al sur de z -2), álamos en fila al pie del morro
	# y matas contra el agua. Nada de más de un metro al norte de z -9.
	var orilla := func(q: Vector2):
		var d := a_linea(q.x, q.y, CAUCE)
		if q.distance_to(Vector2(-85.2, 5.5)) < 5.5 or q.x < -92.0 or _a_un_paseo(q) < 1.8:
			return false
		return d > medio_cauce(q.y) + .8 and d < medio_cauce(q.y) + 3.4
	for p in _lugares(12, Rect2(-93, -8.6, 13, 19), 3.6, orilla):
		var alto := azar.randf_range(7, 9) if p.y > -2.0 else azar.randf_range(4.6, 6.0)
		_planta("oeste", "sauce", p, alto, alto * azar.randf_range(.85, 1.0), true)
	for k in 6:
		var z := -5.5 + k * 3.0 + azar.randf_range(-.5, .5)
		var x := -93.2
		for i in CIERRE_OESTE.size() - 1:
			if z <= CIERRE_OESTE[i].y and z >= CIERRE_OESTE[i + 1].y:
				x = lerpf(
					CIERRE_OESTE[i].x, CIERRE_OESTE[i + 1].x, inverse_lerp(CIERRE_OESTE[i].y, CIERRE_OESTE[i + 1].y, z)
				)
		_planta("oeste", "alamo", Vector2(x - .6, z), azar.randf_range(8.5, 11), azar.randf_range(2.4, 3.2))
	var junto := func(q: Vector2):
		var d := a_linea(q.x, q.y, CAUCE)
		if q.distance_to(Vector2(-85.2, 5.5)) < 3.6 or _a_un_paseo(q) < 1.4:
			return false
		return d > medio_cauce(q.y) + .15 and d < medio_cauce(q.y) + 2.2
	for p in _lugares(30, Rect2(-93, -9, 13, 20), .9, junto):
		_planta("bajo", "mata", p, azar.randf_range(.6, 1.2), azar.randf_range(.8, 1.4))
	# La falda del morro: monte serrano cerrado, del otro lado de la piedra.
	var falda := func(q: Vector2): return altura(q.x, q.y) > .8
	for p in _lugares(35, Rect2(-106, -10, 13, 21), 2.4, falda):
		_planta("oeste", "chato", p, azar.randf_range(4, 7), azar.randf_range(4, 6.5))
	# La falda del Puesto: el monte de arriba y la cresta. Completa hacia arriba la tira de monte viejo.
	for p in _lugares(110, Rect2(-60, -114, 170, 16), 3.4, func(q): return altura(q.x, q.y) > 2.5):
		_planta("norte", "chato", p, azar.randf_range(4, 6), azar.randf_range(4.2, 6.4))
	# La Aguada.
	for p in _lugares(40, Rect2(-125, -95, 27, 55), 3.4, func(q): return altura(q.x, q.y) > 2.0):
		_planta("noroeste", "chato", p, azar.randf_range(4, 6), azar.randf_range(4.2, 6.4))
	# El arroyo de enfrente y el pie de la quebrada: sauces en dos grupos y matas contra el agua.
	var orilla_enfrente := func(q: Vector2):
		var d := a_linea(q.x, q.y, CAUCE)
		return d > medio_cauce(q.y) + 1.0 and d < medio_cauce(q.y) + 3.6 and _a_un_paseo(q) > 1.8 and q.x <= -70.0
	for grupo in [Rect2(-90, -50, 12, 11), Rect2(-88, -73, 14, 11)]:
		for p in _lugares(4, grupo, 3.4, orilla_enfrente):
			var alto := azar.randf_range(6, 8)
			_planta("noroeste", "sauce", p, alto, alto * azar.randf_range(.85, 1.0), true)
	var junto_enfrente := func(q: Vector2):
		var d := a_linea(q.x, q.y, CAUCE)
		return d > medio_cauce(q.y) + .15 and d < medio_cauce(q.y) + 2.0 and _a_un_paseo(q) > 1.2
	for p in _lugares(25, Rect2(-93, -74, 23, 37), 1.0, junto_enfrente):
		_planta("enfrente_o", "mata", p, azar.randf_range(.7, 1.4), azar.randf_range(.9, 1.6))
	# Enfrente, la franja de la banquina: pajonal corto y cardos al pie del alambrado. Nada de más de un
	# metro, ningún cuerpo, y nada nuevo donde para el auto gris.
	var vedado := Rect2(-17, -33, 14, 15)
	var bajo := func(q: Vector2):
		if vedado.has_point(q) or absf(q.y + 31.5) < .25 or _a_un_paseo(q) < 1.4:
			return false
		for e: Rect2 in af._evitar:
			if e.grow(.6).has_point(q):
				return false
		return true
	for p in _lugares(40, Rect2(-34, -45, 50, 16), 1.1, bajo):
		_planta("enfrente", "mata", p, azar.randf_range(.45, .95), azar.randf_range(.8, 1.5))
	# Enfrente, el monte ralo del este: espinillos en las cabeceras de los lotes y contra el alambrado
	# del fondo. Fuera del potrero, del corral y del arado.
	var cercos: Array = [Rect2(23, -72, 19, 22), Rect2(89, -70, 22, 36)]
	cercos.append_array(af._evitar)
	var cabecera := func(q: Vector2):
		for e: Rect2 in cercos:
			if e.grow(1.2).has_point(q):
				return false
		return true
	for p in _lugares(18, Rect2(44, -74.2, 104, 34), 5.0, cabecera):
		_planta("enfrente", "chato", p, azar.randf_range(2.5, 4), azar.randf_range(3, 4.6))
	_cerrar_plantas()


## Un MultiMesh por silueta y por zona, con el material de las copas del monte (comparte programa). Los
## que hacen horizonte quedan siempre prendidos; las matas, en su sector o con un corte por distancia.
func _cerrar_plantas() -> void:
	_mat_plantas = StandardMaterial3D.new()
	_mat_plantas.vertex_color_use_as_albedo = true
	_mat_plantas.roughness = 1.0
	_mat_plantas.metallic_specular = 0.0
	var mallas := {}
	for tipo in SILUETAS:
		mallas[tipo] = _silueta(tipo)
		mallas[tipo].surface_set_material(0, _mat_plantas)
	for clave in _plantas:
		var lista: Array = _plantas[clave]
		var zona: String = clave.get_slice("/", 0)
		var tipo: String = clave.get_slice("/", 1)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = mallas[tipo]
		mm.instance_count = lista.size()
		for i in lista.size():
			mm.set_instance_transform(i, lista[i][0])
			mm.set_instance_color(i, lista[i][1])
		var n := MultiMeshInstance3D.new()
		n.name = "plantas_%s_%s" % [zona, tipo]
		n.multimesh = mm
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		match zona:
			"bajo":
				_sector_bajo.add_child(n)
			"enfrente_o":
				_sector_enfrente.add_child(n)
			_:
				if tipo == "mata":
					n.visibility_range_end = 70.0
				(self if zona == "oeste" else _norte).add_child(n)
	# Los troncos que caen donde se camina frenan: una caja fina cada uno, en el cuerpo de su sector.
	var cuerpo_enfrente := StaticBody3D.new()
	cuerpo_enfrente.name = "troncos"
	_sector_enfrente.add_child(cuerpo_enfrente)
	for t in _troncos:
		var col := CollisionShape3D.new()
		var forma := BoxShape3D.new()
		var grueso: float = maxf(t[1] * 1.6, .3)
		forma.size = Vector3(grueso, 3.0, grueso)
		col.shape = forma
		col.position = t[0] + Vector3.UP * 1.4
		(cuerpo_enfrente if t[2] == "noroeste" else _cuerpo).add_child(col)


## Pircas detrás de los ranchos del Puesto (con cuerpo) y sueltas en la falda de la loma.
func _pircas_sueltas() -> void:
	for tramo in [[Vector2(-27, -49.6), Vector2(-11, -49.6)], [Vector2(16, -49.6), Vector2(31, -49.6)]]:
		_pirca(tramo[0], tramo[1])
		af._muro(tramo[0], tramo[1])
	for tramo in [
		[Vector2(-38, -80), Vector2(-22, -83)],
		[Vector2(6, -81), Vector2(24, -79.5)],
		[Vector2(52, -82), Vector2(66, -80)],
		[Vector2(-112, -47), Vector2(-104, -58)],
	]:
		_pirca(tramo[0], tramo[1])


## Los miradores del precalentado: lo nuevo se dibuja con cada ánimo de luz detrás de la carga.
func _miradores() -> void:
	for fila in [
		["lomo_pie", Vector2(-21, -.4), Vector3(-45, 4.5, .5)],
		["lomo_mirador", Vector2(MIRADOR.x, MIRADOR.y), Vector3(0, 2, -6)],
		["bajo_arroyo", Vector2(-85, 6), Vector3(-87, .5, -8)],
		["arroyo_enfrente", Vector2(-82, -50), Vector3(-72, 3, -96)],
	]:
		var p: Vector2 = fila[1]
		j.cercania.mirador(fila[0], Vector3(p.x, suelo(p.x, p.y) + 1.6, p.y), fila[2])


## Para la prueba y el plano: cuánto hay de cada cosa.
func cuenta() -> Dictionary:
	var por_tipo := {}
	for p in plantados:
		por_tipo[p[3]] = por_tipo.get(p[3], 0) + 1
	return {"triangulos": triangulos, "plantados": por_tipo, "metros": metros}
