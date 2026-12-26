extends Node3D
## El fondo de la estación: la tranquerita, el sendero, la huella vieja, el tala caído y el claro.
## Es el croquis único del guion (docs/diseno/CINCO-DIAS.md §2) en coordenadas, y lo usan tres días: el
## miércoles (el perro), el jueves (el teléfono) y el sábado (la persecución). El mundo es plano: «bajar» y
## «el bajo» son nombres.
##
## Qué arma cada uno: afueras.gd pone el piso, los bordes, la tierra gastada (sendero.gd) y saca el pasto (Fondo.ZONAS,
## antes de cerrar sus lotes); acá va lo que vive en el sector «fondo» de j.cercania: el monte (dos
## MultiMesh, sin sombra), los troncos que frenan, las coberturas, el cerco del claro, la tranquerita, las
## tres tierras y el rastro de Chiquito. El tajamar es de tajamar.gd, con su sector.
##
## Coberturas: las únicas mallas del monte que proyectan sombra. Cada una es un cuerpo en la capa 64
## («tapas de vista»: la consultan Linterna.alumbra() y la persecución, no frena a nadie) con su malla de
## hija; las sólidas suman la capa 1. Están en `coberturas` y en el grupo «coberturas».
##
## El claro guarda una sola cosa: la tierra. «removida» (como está desde antes), «escarbada» (Chiquito, el
## miércoles) o «tapada» (tres paladas con la pala en la mano). Son tres mallas en el árbol desde la carga
## y nunca se ve nada debajo. El estado sale de datos.fondo_tierra y de nada más (reponer).
## Las tres tierras, la hoja de la tranquerita y el celular del tajamar todavía no están en el grupo
## «trama»: dias.volcado() arma la clave con la ruta del nodo, que cambia al recargar la escena.
##
## Acciones que se sostienen (la tranquerita acá, el candado en tajamar.gd): obra(). Soltarla a la mitad la
## deja a medio hacer; cada segundo de trabajo hace ruido para la persecución.
const Copy = preload("res://copy.gd")
## La tranquerita en el alambrado sur, detrás del depósito (cota 0).
const BOCA := Vector3(6.0, 0, 10.1)
const GENERADOR := Vector3(10.6, 0, 8.2)
## El sendero principal, de la boca al paredón: 70 m.
const SENDERO := [
	Vector3(6, 0, 10.1),
	Vector3(2, 0, 18),
	Vector3(-8, 0, 26),
	Vector3(-18, 0, 34),
	Vector3(-30, 0, 44),
	Vector3(-42, 0, 52),
	Vector3(-48, 0, 52)
]
## Cota 22.
const BIFURCACION := Vector3(-8.0, 0, 26.0)
## La huella vieja de la leña: a la izquierda bajando. 18 m.
const HUELLA_VIEJA := [Vector3(-8, 0, 26), Vector3(-7, 0, 34), Vector3(-6, 0, 44)]
## +8: se pasa agachado.
const TALA_CAIDO := Vector3(-7.0, 0, 34.0)
## +18: no se ve desde el sendero.
const CLARO := Vector3(-6.0, 0, 44.0)
## Cota 70: el tajamar empieza acá.
const PAREDON := Vector3(-48.0, 0, 52.0)
const ZONAS := [Rect2(-4, 10.1, 14, 12), Rect2(-36, 18, 38, 30), Rect2(-70, 36, 40, 26)]
## El sector de j.cercania (el del tajamar es de tajamar.gd) y su margen: se ve desde el depósito.
const SECTOR := Rect2(-38, 9, 50, 41)
const MARGEN := 60.0
## La tierra, corrida del eje de la huella vieja: desde la bifurcación, por el hueco del tala, no se alinea.
const TIERRA := Vector3(-3.6, 0, 45.2)
## Paladas que lleva tapar.
const PALADAS := 3
## Segundos de trabajo para sacar el alambre y el pasador de la tranquerita.
const TRANCA := 3.0
## [id, centro, tamaño, giro, sólida]. Las cotas son las del prototipo de la persecución (GRIS.md): matas
## de la boca y de la bifurcación, el tala caído y su ramazón, los troncos gruesos de la cota 35, las matas
## del bajo y el pajonal de la orilla (los dos últimos los cuelga tajamar.gd de su sector). Tres se
## corrieron al costado, porque en el prototipo pisaban la huella: mata_bif_a, mata_bif_b y tronco_c.
const COBERTURAS := [
	["mata_boca", Vector3(-.9, .6, 16.4), Vector3(2.0, 1.2, 1.2), .5, false],
	["mata_bif_a", Vector3(-6.0, .58, 21.8), Vector3(1.9, 1.15, 1.1), .7, false],
	["mata_bif_b", Vector3(-12.4, .58, 27.1), Vector3(1.9, 1.15, 1.1), .7, false],
	["tala_caido", Vector3(-7.0, 1.17, 34.0), Vector3(6.4, .5, .7), 0.0, false],
	["tala_ramas", Vector3(-9.4, .55, 34.5), Vector3(1.6, 1.1, 1.3), 0.0, false],
	["tronco_a", Vector3(-16.3, 1.3, 36.4), Vector3(.8, 2.6, .8), 0.0, true],
	["tronco_b", Vector3(-19.8, 1.3, 31.7), Vector3(.8, 2.6, .8), 0.0, true],
	["tronco_c", Vector3(-21.05, 1.3, 38.6), Vector3(.9, 2.6, .9), 0.0, true],
	["mata_bajo_a", Vector3(-28.2, .6, 46.6), Vector3(2.0, 1.2, 1.2), .65, false],
	["mata_bajo_b", Vector3(-32.2, .6, 42.0), Vector3(2.0, 1.2, 1.2), .65, false],
	["pajonal_a", Vector3(-44.2, .65, 57.6), Vector3(3.2, 1.3, 1.4), 0.0, false],
	["pajonal_b", Vector3(-40.4, .65, 56.0), Vector3(2.4, 1.3, 1.2), .4, false],
]
## Las que cuelga tajamar.gd.
const DEL_TAJAMAR := ["pajonal_a", "pajonal_b"]
## El hueco por donde se pasa agachado, a lo largo del tronco: medio ancho alrededor de TALA_CAIDO.x.
const PASO_TALA := .7
## El cerco del claro: monte cerrado que no se atraviesa, del tala caído para el sur. Dos tiras de puntos.
const CERCO_CLARO := [
	[Vector2(-10.3, 34.2), Vector2(-11.9, 38.4), Vector2(-12.0, 43.5), Vector2(-11.4, 47.9)],
	[Vector2(-3.7, 34.2), Vector2(-1.3, 38.2), Vector2(-.5, 43.0), Vector2(-.6, 47.9)],
]
## Dónde nace el monte nuevo: [zona, metros entre árboles]. El viejo (caserio.MONTE) lo rodea y no se toca.
const MONTE := [[Rect2(-102, 11.4, 104, 54.6), 2.9], [Rect2(2, 11.4, 16, 18.6), 3.3]]
## Lo que el monte deja libre además del sendero: la entrada, y el tajamar con su orilla.
const ENTRADA := Rect2(1.5, 10.1, 8.5, 5.4)
const ABRA_TAJAMAR := Rect2(-74.5, 38.6, 32.3, 22.4)
## Medio ancho libre de troncos sobre el sendero y sobre la huella vieja, y de matas (ahí las únicas matas
## son las coberturas: lo que parece escondite, lo es).
const LIBRE_SENDERO := 2.4
const LIBRE_HUELLA := 1.5
const SIN_MATAS := 5.5
const VERDES := ["#28331f", "#2f3b24", "#364227", "#3f462a", "#4a4a31"]
const CORTEZA := "#2a231c"

signal tranquera_cedio
signal tierra_cambio(estado: String)

var j
var g
var raiz: Node3D
var coberturas: Array[StaticBody3D] = []
## Cuántos árboles tiene el monte nuevo y dónde quedó cada tronco con cuerpo (lo leen las pruebas).
var arboles := 0
var troncos_solidos := PackedVector2Array()
var _azar := RandomNumberGenerator.new()
var _mat: StandardMaterial3D
var _formas := {}
var _tierras := {}
var _estado := "removida"
var _paladas := 0
var _area_tierra: Area3D
var _hoja: Node3D
var _tope_tranquera: CollisionShape3D
var _area_tranquera: Area3D
var _abierta := false
var _avance_tranca := 0.0
var _giro: Tween
var _tala_tope: CollisionShape3D
var _rastro: MultiMeshInstance3D
var _rastro_mat: ShaderMaterial
var _con_rastro := false
## Cuántas patas son de la ida: la vuelta por la huella vieja se ve recién cuando toca buscarla.
var _rastro_ida := 0
## La obra en curso: {area, segundos, hecho, paso (Callable), fin (Callable), tic}. Vacío si no hay.
var _obra := {}
## El monte vestido con lo plantado del relieve (fondo_monte.gd). Nulo con `--sin-relieve`: queda el de antes.
var monte
## El techo de ramas sobre el camino (fondo_techo.gd). Nulo sin relieve.
var techo
## Para las pruebas: da por apretada la tecla de usar.
var sostener := false


func montar(juego):
	j = juego
	g = j.g
	name = "fondo"
	_azar.seed = 151106
	_mat = material()
	raiz = j.cercania.sector("fondo", SECTOR, MARGEN)
	_monte()
	_cerco_claro()
	for fila in COBERTURAS:
		if fila[0] not in DEL_TAJAMAR:
			cubrir(raiz, fila)
	_tala()
	_claro()
	_tranquerita()
	_rastro_armar()
	# Cada día la tranquerita amanece cerrada: la deje como la deje, alguien le vuelve a poner el alambre.
	# Se saca el dato al cerrar el día, antes de que el director guarde y reponga el mundo detrás de la placa.
	if j.desvio and j.desvio.has_signal("dia_cerrado"):
		j.desvio.dia_cerrado.connect(func(_n): _datos().erase("fondo_tranquera"))
	j.cercania.mirador("fondo_boca", Vector3(6.6, 1.6, 8.6), Vector3(2.0, 1.2, 18.0), "afuera")
	j.cercania.mirador("fondo_claro", Vector3(-6.6, 1.6, 40.5), Vector3(TIERRA.x, .2, TIERRA.z), "afuera")
	reponer({})


# --- Lo que usan los días ---


func tierra() -> String:
	return _estado


## Chiquito escarbó: la tierra queda abierta. Sólo desde «removida».
func escarbar():
	if _estado == "removida":
		_poner_tierra("escarbada", 0)


## Una palada. Hace falta la pala en la mano y que la tierra no esté ya tapada. Devuelve true cuando la
## tercera la deja tapada.
func tapar() -> bool:
	if _estado == "tapada" or not tiene_pala():
		return false
	_paladas += 1
	j.sonido.play_fx("pala_tierra", TIERRA + Vector3.UP * .1)
	_ruido(TIERRA)
	if _paladas >= PALADAS:
		_poner_tierra("tapada", 0)
		return true
	_datos()["fondo_paladas"] = _paladas
	_rotular()
	return false


func tiene_pala() -> bool:
	var mano = j.objetos.mano
	return mano != null and str(mano.get_meta("id", "")) == "pala"


## Paladas que ya tiene encima (0 a PALADAS - 1; al taparse vuelve a 0).
func paladas() -> int:
	return _paladas


## El punto está en el fondo (el sendero, el claro o el tajamar): ahí el Nokio no tiene señal.
static func en_fondo(punto: Vector3) -> bool:
	var q := Vector2(punto.x, punto.z)
	for z: Rect2 in ZONAS:
		if z.has_point(q):
			return true
	return false


## Metros de `punto` al sendero principal o a la huella vieja, lo que quede más cerca (en el plano).
static func al_sendero(punto: Vector3, con_huella := true) -> float:
	var q := Vector2(punto.x, punto.z)
	var d := _a_tira(q, SENDERO)
	return minf(d, _a_tira(q, HUELLA_VIEJA)) if con_huella else d


static func _a_tira(q: Vector2, puntos: Array) -> float:
	var cerca := INF
	for i in puntos.size() - 1:
		var a := Vector2(puntos[i].x, puntos[i].z)
		var b := Vector2(puntos[i + 1].x, puntos[i + 1].z)
		cerca = minf(cerca, q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, b)))
	return cerca


## Deja la tranquerita abierta o cerrada, sin trabajo ni sonido (el director, la retoma).
func tranquera(abierta: bool):
	_abierta = abierta
	_avance_tranca = 0.0
	_datos()["fondo_tranquera"] = abierta
	_plantar_tranquera()


func tranquera_abierta() -> bool:
	return _abierta


## Las patas de Chiquito en el barro del sendero: sólo levantan con una luz de mano encima.
func rastro(valor: bool, vuelta := true):
	_con_rastro = valor
	_datos()["fondo_rastro"] = valor
	_rastro_mat.set_shader_parameter("fuerza", 1.0 if valor else 0.0)
	_rastro.multimesh.visible_instance_count = -1 if vuelta else _rastro_ida


func con_rastro() -> bool:
	return _con_rastro


## Deja su parte del mundo como dicen los datos de la partida, y de nada más: lo usan el cierre de día,
## la retoma y el salto del panel.
func reponer(datos: Dictionary):
	_obra = {}
	_estado = str(datos.get("fondo_tierra", "removida"))
	if not _tierras.has(_estado):
		_estado = "removida"
	_paladas = clampi(int(datos.get("fondo_paladas", 0)), 0, PALADAS - 1) if _estado != "tapada" else 0
	for id in _tierras:
		_tierras[id].visible = id == _estado
	_abierta = bool(datos.get("fondo_tranquera", false))
	_avance_tranca = 0.0
	_plantar_tranquera()
	_con_rastro = bool(datos.get("fondo_rastro", false))
	_rastro_mat.set_shader_parameter("fuerza", 1.0 if _con_rastro else 0.0)
	_rotular()


func avanzar(dt: float):
	if not _obra.is_empty():
		_trabajar(dt)
	if not j.cercania.activo("fondo"):
		return
	var n: Vector3 = j.nico.position
	# El tala caído: de pie frena, agachado se pasa. No vuelve a frenar con Nico todavía abajo del tronco.
	if absf(n.x - TALA_CAIDO.x) < 6.0 and absf(n.z - TALA_CAIDO.z) < 6.0:
		var abajo := absf(n.z - TALA_CAIDO.z) < .75 and absf(n.x - TALA_CAIDO.x) < PASO_TALA + .3
		var agachado: bool = j.nico.agachado and j.nico._bajar > .55
		if agachado != _tala_tope.disabled and (agachado or not abajo):
			_tala_tope.disabled = agachado
	# La tierra ofrece taparla sólo con la pala en la mano.
	if absf(n.x - TIERRA.x) < 7.0 and absf(n.z - TIERRA.z) < 7.0:
		_rotular()


## El prompt de [E] de una zona suya. "" si no es suya.
func texto(id: String) -> String:
	match id:
		"fondo_tranquera":
			return str(_area_tranquera.get_meta("prompt"))
		"fondo_tierra":
			return ofrecido(_area_tierra)
	return ""


## true si se quedó con la acción.
func accion(id: String) -> bool:
	match id:
		"fondo_tranquera":
			if _abierta:
				_cerrar_tranquera()
			else:
				obra(_area_tranquera, TRANCA, _avance_tranca, _tirar_alambre, _abrir_tranquera)
			return true
		"fondo_tierra":
			if _estado != "tapada" and tiene_pala():
				tapar()
			return true
	return false


## Pone el prompt de una zona. Sin nada que ofrecer la zona sale del rayo de la vista: nada de lo que
## Nico puede mirar se queda sin texto.
static func ofrecer(area: Area3D, prompt: String):
	var capa := 2 if prompt != "" else 0
	if area.collision_layer != capa:
		area.collision_layer = capa
	if prompt != "" and area.get_meta("prompt") != prompt:
		area.set_meta("prompt", prompt)


static func ofrecido(area: Area3D) -> String:
	return str(area.get_meta("prompt")) if area.collision_layer != 0 else ""


# --- Trabajo sostenido ---


## Empieza (o retoma) una acción que hay que sostener mirando `area`: `segundos` de trabajo, de los que
## `hecho` ya están. `paso(avance)` corre mientras se trabaja (el prompt, el sonido); `fin()`, al terminar.
## Soltar la tecla o dejar de mirar la corta y lo hecho queda (lo guarda quien la pidió, en paso()).
func obra(area: Area3D, segundos: float, hecho: float, paso: Callable, fin: Callable):
	_obra = {"area": area, "segundos": segundos, "hecho": clampf(hecho, 0.0, segundos), "paso": paso, "fin": fin}
	_obra.tic = 0.0


func en_obra() -> bool:
	return not _obra.is_empty()


func _sostiene() -> bool:
	if sostener:
		return true
	return j.nico.apretada("usar") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)


func _trabajar(dt: float):
	var area: Area3D = _obra.area
	var cerca: bool = area.global_position.distance_to(j.nico.cam.global_position) < 3.2
	if not _sostiene() or not cerca or (not sostener and j.blanco != area):
		_obra = {}
		return
	_obra.hecho += dt
	_obra.tic -= dt
	var suena: bool = _obra.tic <= 0.0
	if suena:
		_obra.tic = 1.0
		_ruido(area.global_position)
	_obra.paso.call(_obra.hecho, suena)
	if _obra.hecho >= _obra.segundos:
		var fin: Callable = _obra.fin
		_obra = {}
		fin.call()


## Barra de avance para un prompt: «Sacar el alambre  ▮▮▮▯▯▯».
static func barra(parte: float) -> String:
	var n := clampi(roundi(parte * 6.0), 0, 6)
	return "▮".repeat(n) + "▯".repeat(6 - n)


## Un ruido que la persecución puede oír (si ya está montada).
func _ruido(pos: Vector3, fuerza := 1.0):
	if j.persecucion and j.persecucion.has_method("ruido"):
		j.persecucion.ruido(pos, fuerza)


func _datos() -> Dictionary:
	return j.desvio.datos if j.desvio else {}


# --- Malla a mano: cajas, tubos y matas con color por vértice ---


## El material de todo lo que se arma acá y en el tajamar: color por vértice, opaco y mate.
func material() -> StandardMaterial3D:
	if _mat:
		return _mat
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = .95
	m.metallic_specular = .1
	return m


func lote() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _forma(nombre: String) -> Array:
	if not _formas.has(nombre):
		var m: PrimitiveMesh
		match nombre:
			"bola":
				var b := SphereMesh.new()
				b.radius = 1.0
				b.height = 2.0
				b.radial_segments = 7
				b.rings = 3
				m = b
			"tubo":
				var c := CylinderMesh.new()
				c.top_radius = 1.0
				c.bottom_radius = 1.0
				c.height = 1.0
				c.radial_segments = 7
				c.rings = 0
				m = c
			_:
				m = BoxMesh.new()
		_formas[nombre] = m.get_mesh_arrays()
	return _formas[nombre]


## Suma al lote una forma («caja», «tubo» de alto 1 y radio 1, «bola» de radio 1) con su transform y color.
func pieza(st: SurfaceTool, nombre: String, t: Transform3D, color) -> void:
	var a := _forma(nombre)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var nr: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var tinte := Color(color) if color is String else (color as Color)
	var giro := t.basis.inverse().transposed()
	for i in a[Mesh.ARRAY_INDEX]:
		st.set_color(tinte)
		st.set_normal((giro * nr[i]).normalized())
		st.add_vertex(t * v[i])


func caja(st: SurfaceTool, pos: Vector3, tam: Vector3, color, base := Basis.IDENTITY) -> void:
	pieza(st, "caja", Transform3D(base.scaled_local(tam), pos), color)


## Un palo de sección cuadrada `d` entre dos puntos.
func palo(st: SurfaceTool, a: Vector3, b: Vector3, d: float, color) -> void:
	var eje := (b - a).normalized()
	var ref := Vector3.UP if absf(eje.y) < .97 else Vector3.FORWARD
	caja(st, (a + b) * .5, Vector3(d, d, a.distance_to(b)), color, Basis.looking_at(eje, ref))


## Un tronco redondo entre dos puntos, de radio `r`.
func tubo(st: SurfaceTool, a: Vector3, b: Vector3, r: float, color) -> void:
	var eje := (b - a).normalized()
	var ref := Vector3.UP if absf(eje.y) < .97 else Vector3.FORWARD
	# El tubo nace parado: su eje Y va de `a` a `b`.
	var mira := Basis.looking_at(eje, ref)
	var base := Basis(mira.x, -mira.z, mira.y)
	pieza(st, "tubo", Transform3D(base.scaled_local(Vector3(r, a.distance_to(b), r)), (a + b) * .5), color)


## Cierra el lote en una malla con el material de acá.
func malla(st: SurfaceTool, nombre: String, padre: Node3D, sombra := false) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.name = nombre
	m.mesh = st.commit()
	m.material_override = _mat
	m.cast_shadow = (
		GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sombra else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	)
	padre.add_child(m)
	return m


# --- Coberturas ---


## Arma una cobertura de la tabla bajo `padre`: el cuerpo en la capa 64 (más la 1 si es sólida) con la
## caja de la tabla, y la malla de hija, con sombra. Lo usa también tajamar.gd para el pajonal.
func cubrir(padre: Node3D, fila: Array) -> StaticBody3D:
	var id: String = fila[0]
	var centro: Vector3 = fila[1]
	var tam: Vector3 = fila[2]
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "cob_" + id
	cuerpo.collision_layer = 64 | (1 if fila[4] else 0)
	cuerpo.collision_mask = 0
	cuerpo.position = centro
	cuerpo.rotation.y = fila[3]
	cuerpo.set_meta("id", id)
	cuerpo.add_to_group("coberturas")
	padre.add_child(cuerpo)
	g.shape(cuerpo, tam)
	var st := lote()
	if id.begins_with("tronco"):
		_malla_tronco(st, tam)
	elif id == "tala_caido":
		_malla_tala(st, tam)
		# La ramazón que le quedó parada tapa por arriba del tronco; a los lados del paso, las ramas llegan al piso.
		_caja_de_vista(cuerpo, Vector3(0, 1.05, 0), Vector3(tam.x, 1.6, .5))
		for lado in [-1.0, 1.0]:
			var ancho := tam.x * .5 - PASO_TALA
			_caja_de_vista(cuerpo, Vector3(lado * (PASO_TALA + ancho * .5), -.71, 0), Vector3(ancho, .92, .6), 1 | 64)
	elif id.begins_with("pajonal"):
		_malla_pajonal(st, tam)
	else:
		_malla_mata(st, tam, id == "tala_ramas")
	malla(st, "malla", cuerpo, true)
	coberturas.append(cuerpo)
	return cuerpo


func _caja_de_vista(cuerpo: StaticBody3D, pos: Vector3, tam: Vector3, capas := 0):
	var destino: CollisionObject3D = cuerpo
	if capas != 0:
		# Otra capa pide otro cuerpo: va de hijo, en el mismo lugar.
		destino = StaticBody3D.new()
		destino.collision_layer = capas
		destino.collision_mask = 0
		cuerpo.add_child(destino)
	var col := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = tam
	col.shape = forma
	col.position = pos
	destino.add_child(col)


## Una mata cerrada: bolas encimadas que llenan la caja, con ramas secas asomando.
func _malla_mata(st: SurfaceTool, tam: Vector3, seca: bool):
	var n := 7
	for i in n:
		var f := (i + .5) / n - .5
		var c := Vector3(f * tam.x * .78, _azar.randf_range(-.18, .12) * tam.y, _azar.randf_range(-.22, .22) * tam.z)
		var r := Vector3(
			tam.x * _azar.randf_range(.2, .27), tam.y * _azar.randf_range(.42, .56), tam.z * _azar.randf_range(.4, .52)
		)
		var tono := Color(VERDES[_azar.randi_range(0, 2)]) * _azar.randf_range(.8, 1.0)
		if seca:
			tono = Color("#3d3626").lerp(Color("#4a452e"), _azar.randf())
		pieza(st, "bola", Transform3D(Basis(Vector3.UP, _azar.randf() * TAU).scaled_local(r), c), tono)
	for i in 9:
		var pie := Vector3(_azar.randf_range(-.42, .42) * tam.x, -tam.y * .5, _azar.randf_range(-.3, .3) * tam.z)
		var punta := (
			pie + Vector3(_azar.randf_range(-.3, .3), tam.y * _azar.randf_range(.8, 1.12), _azar.randf_range(-.3, .3))
		)
		palo(st, pie, punta, .035, CORTEZA)


## Un tala viejo: tronco grueso que se abre en dos brazos, con la base ensanchada.
func _malla_tronco(st: SurfaceTool, tam: Vector3):
	var r := tam.x * .46
	var pie := Vector3(0, -tam.y * .5 - .12, 0)
	tubo(st, pie, pie + Vector3(0, .62, 0), r * 1.18, "#241e18")
	tubo(st, pie + Vector3(0, .35, 0), pie + Vector3(.05, tam.y * .82, -.04), r, CORTEZA)
	var horqueta := pie + Vector3(.05, tam.y * .8, -.04)
	for lado in [-1.0, 1.0]:
		var brazo := horqueta + Vector3(lado * .9, 1.9, lado * .35)
		tubo(st, horqueta, brazo, r * .62, CORTEZA)
		tubo(st, brazo, brazo + Vector3(lado * .8, 1.3, -lado * .5), r * .38, "#2e261e")
	# Costillas de corteza, para que no sea un caño.
	for k in 5:
		var a := TAU * k / 5.0 + .3
		var d := Vector3(cos(a), 0, sin(a)) * r * .92
		palo(st, pie + d + Vector3(0, .1, 0), pie + d * .9 + Vector3(0, tam.y * .7, 0), .09, "#221c16")


## El tala caído, atravesado sobre la huella: el tronco a un metro del piso, la champa de raíces de un
## lado, la copa seca del otro y la ramazón que le quedó parada. El hueco para pasar queda en el medio.
func _malla_tala(st: SurfaceTool, tam: Vector3):
	var medio := tam.x * .5
	tubo(st, Vector3(-medio, .02, 0), Vector3(medio, -.04, .1), tam.y * .5, CORTEZA)
	# La champa de raíces, del lado del oeste.
	for k in 7:
		var a := TAU * k / 7.0
		var punta := Vector3(-medio - .25, cos(a) * .95 - .2, sin(a) * .95)
		tubo(st, Vector3(-medio + .1, 0, 0), punta, .07, "#2b2118")
	caja(st, Vector3(-medio - .1, -.35, 0), Vector3(.3, 1.5, 1.6), "#2f2519", Basis(Vector3.UP, .1))
	# Ramas que le quedaron paradas, a lo largo, y las que cuelgan hasta el piso a los lados del paso.
	for k in 13:
		var x := lerpf(-medio + .4, medio - .2, k / 12.0)
		var alto := _azar.randf_range(.9, 1.7)
		var punta := Vector3(x + _azar.randf_range(-.4, .4), alto, _azar.randf_range(-.25, .25))
		tubo(st, Vector3(x, .15, 0), punta, _azar.randf_range(.035, .06), "#2e261e")
		for r in 2:
			var nace := Vector3(x, .15, 0).lerp(punta, _azar.randf_range(.4, .8))
			palo(
				st,
				nace,
				nace + Vector3(_azar.randf_range(-.6, .6), _azar.randf_range(.1, .5), _azar.randf_range(-.4, .4)),
				.03,
				"#342b21"
			)
		if absf(x) > PASO_TALA + .15:
			var baja := Vector3(x + _azar.randf_range(-.2, .2), -1.17, _azar.randf_range(-.3, .3))
			tubo(st, Vector3(x, -.15, 0), baja, .04, "#2e261e")
			palo(
				st,
				baja + Vector3(0, .5, 0),
				baja + Vector3(_azar.randf_range(-.5, .5), .05, _azar.randf_range(-.4, .4)),
				.03,
				"#342b21"
			)
	# Lo que queda de la copa, seca, del lado del este.
	for k in 4:
		var c := Vector3(
			medio - .3 + _azar.randf_range(-.5, .4), _azar.randf_range(-.6, .5), _azar.randf_range(-.6, .6)
		)
		var r := Vector3(_azar.randf_range(.5, .8), _azar.randf_range(.45, .7), _azar.randf_range(.5, .8))
		pieza(st, "bola", Transform3D(Basis(Vector3.UP, _azar.randf() * TAU).scaled_local(r), c), "#39331f")
	# Y a los lados del paso, hojarasca y ramas cerradas hasta el piso.
	for lado in [-1.0, 1.0]:
		for k in 7:
			var x: float = lado * lerpf(PASO_TALA + .3, medio - .4, k / 6.0)
			var r := Vector3(_azar.randf_range(.3, .46), _azar.randf_range(.28, .52), _azar.randf_range(.24, .36))
			var c := Vector3(x, -1.17 + r.y * .7, _azar.randf_range(-.16, .16))
			var tono := Color("#2b2619").lerp(Color("#3a3421"), _azar.randf())
			pieza(st, "bola", Transform3D(Basis(Vector3.UP, _azar.randf() * TAU).scaled_local(r), c), tono)
			palo(
				st,
				c + Vector3(0, r.y * .5, 0),
				c + Vector3(_azar.randf_range(-.4, .4), _azar.randf_range(.5, .9), _azar.randf_range(-.3, .3)),
				.028,
				"#342b21"
			)


## El pajonal: cortaderas en matas altas, cerradas abajo.
func _malla_pajonal(st: SurfaceTool, tam: Vector3):
	var n := int(tam.x * 2.6)
	for i in n:
		var f := (i + .5) / n - .5
		var c := Vector3(f * tam.x * .9, -tam.y * .5, _azar.randf_range(-.3, .3) * tam.z)
		var tono := Color("#6b6a3c").lerp(Color("#857f4c"), _azar.randf()) * _azar.randf_range(.7, .95)
		pieza(
			st,
			"bola",
			Transform3D(Basis.IDENTITY.scaled_local(Vector3(.34, tam.y * .55, .32)), c + Vector3(0, tam.y * .42, 0)),
			tono
		)
		for k in 7:
			var a := TAU * k / 7.0 + _azar.randf()
			var abre := _azar.randf_range(.25, .6)
			var punta := c + Vector3(cos(a) * abre, tam.y * _azar.randf_range(.95, 1.25), sin(a) * abre)
			palo(st, c + Vector3(cos(a), 0, sin(a)) * .12, punta, .05, tono * 1.12)


# --- El monte ---


## Dónde va cada tala y cada mata del monte. Los troncos que caen adentro de lo caminable frenan (una caja
## fina cada uno, en un solo cuerpo); las copas quedan por encima de la cabeza. Lo dibuja fondo_monte.gd con
## las especies del relieve; sin relieve, dos MultiMesh (copas y troncos) sin sombra, como en la 4.0.3.
func _monte():
	var copa := SphereMesh.new()
	copa.radius = 1.0
	copa.height = 2.0
	copa.radial_segments = 7
	copa.rings = 3
	var tronco := CylinderMesh.new()
	tronco.top_radius = .65
	tronco.bottom_radius = 1.0
	tronco.height = 1.0
	tronco.radial_segments = 5
	tronco.rings = 0
	var hojas := StandardMaterial3D.new()
	hojas.vertex_color_use_as_albedo = true
	hojas.roughness = 1.0
	hojas.metallic_specular = 0.0
	var corteza := StandardMaterial3D.new()
	corteza.albedo_color = Color(CORTEZA)
	corteza.roughness = 1.0
	corteza.metallic_specular = 0.0
	copa.material = hojas
	tronco.material = corteza
	var copas: Array = []
	var troncos: Array[Transform3D] = []
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "troncos"
	raiz.add_child(cuerpo)
	var verdes: Array[Color] = []
	for v in VERDES:
		verdes.append(Color(v))
	# Para fondo_monte.gd: [pie, alto, radio, adentro] y [pie, alto, radio].
	var arbolado: Array = []
	var matorral: Array = []
	for franja in MONTE:
		var zona: Rect2 = franja[0]
		var paso: float = franja[1]
		var x := zona.position.x
		while x < zona.end.x:
			var z := zona.position.y
			while z < zona.end.y:
				var p := Vector2(x + _azar.randf_range(-.4, .4) * paso, z + _azar.randf_range(-.4, .4) * paso)
				z += paso * _azar.randf_range(.8, 1.2)
				var mata := _azar.randf() < .34
				var h := _azar.randf_range(1.1, 1.9) if mata else _azar.randf_range(3.4, 5.6)
				var r := _azar.randf_range(.8, 1.4) if mata else _azar.randf_range(1.8, 2.9)
				var tono: Color = verdes[_azar.randi_range(0, verdes.size() - 1)] * _azar.randf_range(.86, 1.06)
				var giro := Basis(Vector3.UP, _azar.randf() * TAU)
				var grueso := _azar.randf_range(.14, .25)
				var alto := _azar.randf_range(.6, .82)
				var ralo := _azar.randf() < .1
				if not zona.has_point(p) or ralo or _despejado(p, mata):
					continue
				var pie := Vector3(p.x, -.1, p.y)
				var adentro := en_fondo(pie)
				var centro := pie + Vector3.UP * (h * .5 if mata else h - r * .25)
				if not mata:
					# Adentro de lo que se camina la copa no baja a la altura de los ojos.
					if adentro:
						centro.y = maxf(centro.y, 2.35 + r * alto)
					troncos.append(
						Transform3D(
							giro.scaled_local(Vector3(grueso, centro.y, grueso)), pie + Vector3.UP * centro.y * .5
						)
					)
					if adentro:
						var col := CollisionShape3D.new()
						var forma := BoxShape3D.new()
						forma.size = Vector3(grueso * 1.7, 2.6, grueso * 1.7)
						col.shape = forma
						col.position = Vector3(p.x, 1.25, p.y)
						col.rotation.y = giro.get_euler().y
						cuerpo.add_child(col)
						troncos_solidos.append(p)
				copas.append([Transform3D(giro.scaled_local(Vector3(r, r * alto, r)), centro), tono])
				if mata:
					matorral.append([pie, h, r])
				else:
					arbolado.append([pie, h, r, adentro])
				if not mata and _azar.randf() < .7:
					var lado := giro * Vector3(r * .75, -r * .22, 0)
					var chica := Vector3.ONE * r * _azar.randf_range(.5, .68) * Vector3(1, alto, 1)
					copas.append([Transform3D(giro.scaled_local(chica), centro + lado), tono * .92])
			x += paso * _azar.randf_range(.85, 1.1)
	arboles = troncos.size()
	var sueltas := copas.size()
	# El cerco del claro va en las mismas copas: matas grandes, cerradas, en dos filas a cada lado.
	for tira in CERCO_CLARO:
		for i in tira.size() - 1:
			_cerrar(copas, verdes, tira[i], tira[i + 1], .95, 0.0)
			_cerrar(copas, verdes, tira[i], tira[i + 1], 1.1, .9 if tira == CERCO_CLARO[1] else -.9)
	# Y el contorno del fondo: donde no se pasa, el monte se ve cerrado.
	if j.afueras:
		for b in j.afueras.BORDES:
			if b[2] != "borde_monte":
				continue
			var medio: Vector2 = (b[0] + b[1]) * .5
			var normal: Vector2 = (b[1] - b[0]).normalized().orthogonal()
			var afuera := -.7 if en_fondo(Vector3(medio.x + normal.x * 1.5, 0, medio.y + normal.y * 1.5)) else .7
			_cerrar(copas, verdes, b[0], b[1], 1.05, afuera)
			_cerrar(copas, verdes, b[0], b[1], 1.3, afuera * 2.6)
	if j.afueras and j.afueras.relieve and j.afueras.relieve.plantas:
		var setos: Array = []
		for c in copas.slice(sueltas):
			var t: Transform3D = c[0]
			setos.append([t.origin, t.basis.get_scale().x])
		monte = preload("res://fondo_monte.gd").new()
		raiz.add_child(monte)
		monte.vestir(self, arbolado, matorral, setos)
		var t_techo := Time.get_ticks_usec()
		techo = preload("res://fondo_techo.gd").techar(self)
		monte.tiempos.techo = (Time.get_ticks_usec() - t_techo) / 1000.0
		return
	_multimalla("copas", copa, copas.map(func(c): return c[0]), copas.map(func(c): return c[1]))
	_multimalla("troncos", tronco, troncos, [])


## Una fila de matas cerradas de `a` a `b`, cada `paso` metros, corrida `lado` metros a la izquierda.
func _cerrar(copas: Array, verdes: Array[Color], a: Vector2, b: Vector2, paso: float, lado: float):
	var costado := (b - a).normalized().orthogonal() * lado
	var n := ceili(a.distance_to(b) / paso)
	for k in n:
		var p := a.lerp(b, (k + .5) / n) + costado + Vector2(_azar.randf_range(-.3, .3), _azar.randf_range(-.3, .3))
		var r := _azar.randf_range(1.15, 1.55)
		var tono: Color = verdes[_azar.randi_range(0, 2)] * _azar.randf_range(.8, .98)
		var forma := Vector3(r, _azar.randf_range(.95, 1.12), r)
		copas.append(
			[Transform3D(Basis(Vector3.UP, _azar.randf() * TAU).scaled_local(forma), Vector3(p.x, .88, p.y)), tono]
		)


## Ahí no nace nada: el sendero, la huella vieja, el claro, la entrada, el tajamar, las coberturas y los
## pasillos hasta cada borde. Las matas además no nacen cerca del sendero.
func _despejado(p: Vector2, mata: bool) -> bool:
	var p3 := Vector3(p.x, 0, p.y)
	if ENTRADA.has_point(p) or ABRA_TAJAMAR.has_point(p):
		return true
	# Donde el monte se abre sobre el tajamar y el camino llega a la orilla.
	if p.distance_to(Vector2(-42.5, 53.5)) < 4.2:
		return true
	if _a_tira(p, SENDERO) < LIBRE_SENDERO or _a_tira(p, HUELLA_VIEJA) < LIBRE_HUELLA:
		return true
	if _en_claro(p, 1.2):
		return true
	if mata and en_fondo(p3) and al_sendero(p3) < SIN_MATAS:
		return true
	for fila in COBERTURAS:
		var c: Vector3 = fila[1]
		if p.distance_to(Vector2(c.x, c.z)) < maxf(fila[2].x, fila[2].z) * .5 + 1.4:
			return true
	# Detrás del alambrado del playón no crece nada pegado a los hilos.
	if p.y < 11.6 and absf(p.x) < 19.0:
		return true
	return not mata and _en_pasillo(p)


## Adentro del cerco del claro (con `margen` metros de más hacia afuera).
func _en_claro(p: Vector2, margen := 0.0) -> bool:
	if p.y < TALA_CAIDO.z - margen or p.y > 48.0 + margen:
		return false
	var oeste: Array = CERCO_CLARO[0]
	var este: Array = CERCO_CLARO[1]
	return p.x > _x_de_tira(oeste, p.y) - margen and p.x < _x_de_tira(este, p.y) + margen


func _x_de_tira(tira: Array, z: float) -> float:
	for i in tira.size() - 1:
		var a: Vector2 = tira[i]
		var b: Vector2 = tira[i + 1]
		if z <= b.y or i == tira.size() - 2:
			return lerpf(a.x, b.x, clampf((z - a.y) / (b.y - a.y), 0.0, 1.0))
	return tira[-1].x


## Un pasillo sin troncos del medio de cada borde hacia adentro: Nico llega al borde y lo dice.
func _en_pasillo(p: Vector2) -> bool:
	if not j.afueras:
		return false
	for b in j.afueras.BORDES:
		if not str(b[2]).begins_with("borde_monte") and b[2] != "borde_agua":
			continue
		var a: Vector2 = b[0]
		var c: Vector2 = b[1]
		var medio := (a + c) * .5
		var largo := (c - a).normalized()
		var d := p - medio
		if absf(d.dot(largo)) < 1.0 and absf(d.dot(largo.orthogonal())) < 4.6:
			return true
	return false


func _multimalla(nombre: String, forma: Mesh, lugares: Array, tonos: Array) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = not tonos.is_empty()
	mm.mesh = forma
	mm.instance_count = lugares.size()
	for i in lugares.size():
		mm.set_instance_transform(i, lugares[i])
		if mm.use_colors:
			mm.set_instance_color(i, tonos[i])
	var n := MultiMeshInstance3D.new()
	n.name = nombre
	n.multimesh = mm
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	raiz.add_child(n)
	return n


## Las paredes del cerco del claro: por ahí no se pasa ni se ve (capas 1 y 64). Lo que se ve son las matas
## cerradas que _monte() puso encima.
func _cerco_claro():
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "cerco_claro"
	cuerpo.collision_layer = 1 | 64
	cuerpo.collision_mask = 0
	raiz.add_child(cuerpo)
	for tira in CERCO_CLARO:
		for i in tira.size() - 1:
			var a: Vector2 = tira[i]
			var b: Vector2 = tira[i + 1]
			var col := CollisionShape3D.new()
			var forma := BoxShape3D.new()
			forma.size = Vector3(1.5, 3.0, a.distance_to(b) + 1.2)
			col.shape = forma
			col.position = Vector3((a.x + b.x) * .5, 1.4, (a.y + b.y) * .5)
			col.rotation.y = atan2(b.x - a.x, b.y - a.y)
			cuerpo.add_child(col)


# --- El tala caído ---


## Lo que frena a Nico de pie en el hueco del tala: una caja en la capa 1 que avanzar() saca cuando se agacha.
func _tala():
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "tala_tope"
	cuerpo.position = TALA_CAIDO
	raiz.add_child(cuerpo)
	_tala_tope = CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = Vector3(PASO_TALA * 2.0 + .1, 1.6, .5)
	_tala_tope.shape = forma
	_tala_tope.position = Vector3(0, .8, 0)
	cuerpo.add_child(_tala_tope)


## Con true el hueco queda libre (como con Nico agachado); con false, frena. Para las pruebas y para quien
## mueva a alguien por la huella vieja.
func paso_tala(libre: bool):
	_tala_tope.disabled = libre


# --- El claro ---


func _claro():
	var nodo := Node3D.new()
	nodo.name = "claro"
	nodo.position = TIERRA
	nodo.rotation.y = .32
	raiz.add_child(nodo)
	for id in ["removida", "escarbada", "tapada"]:
		var st := lote()
		_malla_tierra(st, id)
		var m := malla(st, "tierra_" + id, nodo)
		m.visible = id == _estado
		_tierras[id] = m
	_area_tierra = g.action(nodo, Vector3(0, .25, 0), Vector3(2.5, .7, 1.5), "fondo_tierra", "")


## La tierra del claro en cada estado. Tierra y nada más: terrones, un hueco raspado, la marca de la pala.
func _malla_tierra(st: SurfaceTool, id: String):
	var oscura := Color("#2a2117")
	var fresca := Color("#35281b")
	var r := RandomNumberGenerator.new()
	r.seed = 1811
	match id:
		"removida":
			# Un manchón apenas levantado, más oscuro que el resto, ya asentado por la lluvia.
			for k in 9:
				var p := Vector3(r.randf_range(-.8, .8), -.055 + k * .003, r.randf_range(-.32, .32))
				var tam := Vector3(r.randf_range(.5, .9), .05, r.randf_range(.35, .6))
				caja(st, p, tam, oscura.lerp(fresca, r.randf() * .5), Basis(Vector3.UP, r.randf_range(-.5, .5)))
			for k in 10:
				var p := Vector3(r.randf_range(-1.0, 1.0), -.03, r.randf_range(-.45, .45))
				caja(st, p, Vector3(.09, .05, .08), oscura * .9, Basis(Vector3.UP, r.randf() * 3.0))
		"escarbada":
			# Chiquito escarbó de una punta: un hueco raspado y la tierra tirada hacia atrás, en abanico.
			for k in 7:
				var p := Vector3(r.randf_range(-.2, .85), -.055 + k * .003, r.randf_range(-.32, .32))
				var tam := Vector3(r.randf_range(.5, .9), .05, r.randf_range(.35, .6))
				caja(st, p, tam, oscura.lerp(fresca, r.randf() * .5), Basis(Vector3.UP, r.randf_range(-.5, .5)))
			caja(st, Vector3(-.62, -.062, 0), Vector3(.7, .05, .55), "#17110b", Basis(Vector3.UP, .2))
			caja(st, Vector3(-.5, -.058, .05), Vector3(.42, .05, .34), "#120d08", Basis(Vector3.UP, -.3))
			for k in 26:
				var a := r.randf_range(-.9, .9)
				var d := r.randf_range(.5, 1.7)
				var p := Vector3(-.75 - cos(a) * d, -.04, sin(a) * d)
				var t := r.randf_range(.05, .16)
				caja(st, p, Vector3(t, t * .6, t), fresca.lerp(oscura, r.randf()), Basis(Vector3.UP, r.randf() * 3.0))
			for k in 5:
				var p := Vector3(-1.2 - r.randf() * .5, -.058 + k * .002, r.randf_range(-.5, .5))
				caja(
					st,
					p,
					Vector3(r.randf_range(.3, .5), .04, r.randf_range(.25, .4)),
					fresca,
					Basis(Vector3.UP, r.randf())
				)
		_:
			# Vuelta a tapar: pareja, apisonada, más ancha que antes y con la marca del canto de la pala.
			for k in 8:
				var p := Vector3(r.randf_range(-.95, .85), -.056 + k * .002, r.randf_range(-.4, .4))
				var tam := Vector3(r.randf_range(.6, 1.0), .04, r.randf_range(.45, .7))
				caja(st, p, tam, fresca.lerp(oscura, r.randf() * .4), Basis(Vector3.UP, r.randf_range(-.3, .3)))
			for k in 6:
				var p := Vector3(-.9 + k * .34, -.03, r.randf_range(-.2, .2))
				caja(st, p, Vector3(.02, .012, .19), "#1d1610", Basis(Vector3.UP, r.randf_range(-.25, .25)))


func _poner_tierra(estado: String, paladas_hechas: int):
	_estado = estado
	_paladas = paladas_hechas
	for id in _tierras:
		_tierras[id].visible = id == estado
	var datos := _datos()
	datos["fondo_tierra"] = estado
	datos["fondo_paladas"] = paladas_hechas
	_rotular()
	tierra_cambio.emit(estado)


## Lo que ofrece [E] sobre la tierra: taparla, y sólo con la pala en la mano.
func _rotular():
	var se_tapa := _estado != "tapada" and tiene_pala()
	var prompt := ""
	if se_tapa:
		prompt = Copy.t("fondo.accion.tapar", {"barra": barra(float(_paladas) / PALADAS)})
	ofrecer(_area_tierra, prompt)


# --- La tranquerita ---


## Dos postes, la hoja de varillas y alambre con la bisagra al oeste, el pasador y la vuelta de alambre.
func _tranquerita():
	var nodo := Node3D.new()
	nodo.name = "tranquerita"
	nodo.position = Vector3(BOCA.x, 0, 10.0)
	raiz.add_child(nodo)
	var fijo := lote()
	for lado in [-1.0, 1.0]:
		caja(fijo, Vector3(lado * .72, .78, 0), Vector3(.15, 1.72, .15), "#5a4a37", Basis(Vector3.UP, .1 * lado))
		caja(fijo, Vector3(lado * .72, 1.66, 0), Vector3(.17, .05, .17), "#4b3d2d")
	# El ojal del pasador y la vuelta de alambre, en el poste del este.
	caja(fijo, Vector3(.63, .86, .04), Vector3(.05, .09, .03), "#3f4143")
	malla(fijo, "postes", nodo, true)
	_hoja = Node3D.new()
	_hoja.name = "hoja"
	_hoja.position = Vector3(-.63, 0, 0)
	nodo.add_child(_hoja)
	var st := lote()
	# Marco de varillas con una diagonal, hilos de alambre y el pasador.
	for x in [.03, 1.22]:
		caja(st, Vector3(x, .74, 0), Vector3(.05, 1.32, .045), "#6b5a45")
	for y in [.12, 1.36]:
		caja(st, Vector3(.625, y, 0), Vector3(1.24, .05, .045), "#6b5a45")
	palo(st, Vector3(.05, .14, 0), Vector3(1.2, 1.34, 0), .04, "#5f503d")
	for y in [.36, .6, .84, 1.08]:
		palo(st, Vector3(.04, y, .01), Vector3(1.21, y, .01), .012, "#5d6366")
	caja(st, Vector3(1.14, .86, .04), Vector3(.2, .03, .03), "#45484a")
	caja(st, Vector3(1.06, .9, .04), Vector3(.03, .07, .03), "#45484a")
	for k in 3:
		palo(st, Vector3(1.2, .98 + k * .012, -.03), Vector3(1.3, 1.0 + k * .012, .03), .01, "#70767a")
	malla(st, "malla", _hoja, true)
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "tope_tranquera"
	cuerpo.position = Vector3(0, 1.5, .1)
	nodo.add_child(cuerpo)
	_tope_tranquera = CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = Vector3(1.5, 4.0, .2)
	_tope_tranquera.shape = forma
	cuerpo.add_child(_tope_tranquera)
	_area_tranquera = g.action(nodo, Vector3(0, .88, .02), Vector3(1.5, 1.4, .45), "fondo_tranquera", "")


func _plantar_tranquera():
	if _giro and _giro.is_valid():
		_giro.kill()
	_hoja.rotation.y = -1.75 if _abierta else 0.0
	_tope_tranquera.set_deferred("disabled", _abierta)
	_rotular_tranquera()


func _rotular_tranquera():
	var prompt: String
	if _abierta:
		prompt = Copy.t("fondo.accion.tranquera_cerrar")
	else:
		prompt = Copy.t("fondo.accion.tranquera_abrir", {"barra": barra(_avance_tranca / TRANCA)})
	_area_tranquera.set_meta("prompt", prompt)


func _tirar_alambre(hecho: float, suena: bool):
	_avance_tranca = hecho
	if suena:
		j.sonido.play_fx("alambre", _area_tranquera.global_position)
	_rotular_tranquera()


func _abrir_tranquera():
	_abierta = true
	_avance_tranca = 0.0
	_datos()["fondo_tranquera"] = true
	_tope_tranquera.set_deferred("disabled", true)
	j.sonido.play_fx("tranquera_pasador", _area_tranquera.global_position)
	_girar(-1.75)
	_rotular_tranquera()
	tranquera_cedio.emit()


func _cerrar_tranquera():
	_abierta = false
	_avance_tranca = 0.0
	_datos()["fondo_tranquera"] = false
	_tope_tranquera.set_deferred("disabled", false)
	j.sonido.play_fx("tranquera_pasador", _area_tranquera.global_position)
	_girar(0.0)
	_rotular_tranquera()


func _girar(hasta: float):
	if _giro and _giro.is_valid():
		_giro.kill()
	if j.prueba:
		_hoja.rotation.y = hasta
		return
	_giro = create_tween()
	_giro.tween_property(_hoja, "rotation:y", hasta, .7).set_trans(Tween.TRANS_SINE)


# --- El rastro de Chiquito ---


## Las patas en el barro: del portón al agua y de vuelta, y por la huella vieja hasta la tierra. Una sola
## MultiMesh aditiva que no devuelve nada del ambiente ni del sol: sólo brilla con una luz de mano encima.
## Está siempre en el árbol; rastro() le sube o le baja la fuerza.
func _rastro_armar():
	var img := Image.create(32, 32, false, Image.FORMAT_L8)
	for y in 32:
		for x in 32:
			var p := Vector2(x + .5, y + .5) / 32.0
			# La almohadilla y cuatro dedos, con la punta hacia -V.
			var a := clampf((1.0 - (p - Vector2(.5, .66)).length() / .24) * 3.0, 0.0, 1.0)
			for dedo in [Vector2(.2, .38), Vector2(.39, .2), Vector2(.61, .2), Vector2(.8, .38)]:
				a = maxf(a, clampf((1.0 - (p - dedo).length() / .12) * 3.0, 0.0, 1.0))
			img.set_pixel(x, y, Color(a, a, a))
	img.generate_mipmaps()
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode blend_add, depth_draw_never, specular_disabled, shadows_disabled, ambient_light_disabled, fog_disabled;
uniform sampler2D pata : filter_linear_mipmap, repeat_disable;
uniform float fuerza = 0.0;
void fragment() {
	ALBEDO = vec3(0.42, 0.38, 0.31) * texture(pata, UV).r * COLOR.r * fuerza;
	ROUGHNESS = 1.0;
}
void light() {
	if (!LIGHT_IS_DIRECTIONAL) {
		DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * ATTENUATION * clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	}
}"""
	_rastro_mat = ShaderMaterial.new()
	_rastro_mat.shader = sh
	_rastro_mat.set_shader_parameter("pata", ImageTexture.create_from_image(img))
	var cuadro := QuadMesh.new()
	# Más grandes que la pata de verdad: a la resolución de la vista, menos que esto es un punto.
	cuadro.size = Vector2(.15, .17)
	cuadro.orientation = PlaneMesh.FACE_Y
	var lugares: Array[Transform3D] = []
	var r := RandomNumberGenerator.new()
	r.seed = 1511
	# Baja derecho hasta el barro de la orilla (pasa de largo la bifurcación), vuelve y dobla por la huella vieja.
	var ida: Array = SENDERO.slice(0, SENDERO.size() - 1) + [Vector3(-48.6, 0, 52.6), Vector3(-49.6, 0, 53.4)]
	var vuelta: Array = [Vector3(-49.4, 0, 53.9), Vector3(-47.5, 0, 53.0)]
	for i in range(SENDERO.size() - 2, 1, -1):
		vuelta.append(SENDERO[i])
	vuelta.append(HUELLA_VIEJA[1])
	vuelta.append(Vector3(-6.4, 0, 41.5))
	vuelta.append(TIERRA + Vector3(-.9, 0, -.5))
	_pisar_tira(lugares, ida, .34, r)
	_rastro_ida = lugares.size()
	_pisar_tira(lugares, vuelta, -.3, r)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = cuadro
	mm.instance_count = lugares.size()
	for i in lugares.size():
		mm.set_instance_transform(i, lugares[i])
		var v := r.randf_range(.55, 1.0)
		mm.set_instance_color(i, Color(v, v, v))
	_rastro = MultiMeshInstance3D.new()
	_rastro.name = "rastro"
	_rastro.multimesh = mm
	_rastro.material_override = _rastro_mat
	_rastro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	raiz.add_child(_rastro)


## Patas de a pares a lo largo de una tira de puntos, corridas `lado` metros del eje.
func _pisar_tira(lugares: Array[Transform3D], puntos: Array, lado: float, r: RandomNumberGenerator):
	for i in puntos.size() - 1:
		var a: Vector3 = puntos[i]
		var b: Vector3 = puntos[i + 1]
		var largo := a.distance_to(b)
		var dir := (b - a) / largo
		var costado := Vector3(-dir.z, 0, dir.x)
		var rumbo := atan2(-dir.x, -dir.z)
		var s := r.randf_range(0.0, .3)
		var k := 0
		while s < largo:
			# Cada tanto se pierden: pasto, hojas, piedra.
			if r.randf() > .16:
				var pie: float = lado + (.1 if k % 2 else -.1) + r.randf_range(-.04, .04)
				var p := a + dir * s + costado * pie
				lugares.append(
					Transform3D(Basis(Vector3.UP, rumbo + r.randf_range(-.25, .25)), Vector3(p.x, -.068, p.z))
				)
			s += r.randf_range(.26, .42)
			k += 1
