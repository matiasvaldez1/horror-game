extends "res://pruebas/arnes_dias.gd"
## La vida de la estación (estacion_vida.gd) no estorba. Lo que no se negocia:
##   · nada frena ni tapa los caminos de la gente y de los autos: los puntos y recorridos que los guiones
##     guardan en sus constantes (los cinco días, las rutinas, el elenco, el acecho, la portada, los
##     finales, el perro, la persecución), las curvas con que entra y sale cada visita, y dónde queda cada
##     actor y cada auto en todas las filas del panel;
##   · el perro llega a todos sus rincones;
##   · lo que se usa responde (el banco y el sillón sientan y sueltan, el bebedero y la manguera dicen lo
##     suyo) y se alcanza parado;
##   · nada entra en una vista crítica: del mostrador, la ventanilla y el playón al auto gris; el primer
##     plano y el sujeto de cada plano de la portada, de la entrada y del final «entrega»; el fondo;
##   · cuesta poco: sin luces, una sola malla con sombra, pocas mallas, y menos cartas en los perfiles bajos;
##   · las torcazas se vuelan si Nico se arrima, no si hay una aparición de culpa, y de noche no están.
## Con `-- --sin-vida` o TN_SIN_VIDA=1 comprueba que no queda nada armado.
const Vida = preload("res://estacion_vida.gd")
const Afueras = preload("res://afueras.gd")
const Fondo = preload("res://fondo.gd")
const Acecho = preload("res://acecho.gd")
const Arenas = preload("res://persecucion_arenas.gd")
const Perro = preload("res://perro.gd")
## Los guiones que guardan lugares y recorridos del playón en sus constantes.
const GUIONES := [
	"dia",
	"dia_martes",
	"dia_martes_datos",
	"dia_miercoles",
	"dia_jueves",
	"dia_jueves_datos",
	"dia_viernes",
	"dia_sabado",
	"rutinas",
	"desvio_actores",
	"desvio_vida",
	"desvio_sobresaltos",
	"desvio_entrada",
	"acecho",
	"titulo",
	"finales",
	"plano_final",
	"tareas",
	"cosas_nico",
	"perro",
	"inquietud",
	"culpa",
	"generador",
	"gomeria",
	"descanso",
	"persecucion_arenas",
	"paseo",
	"vecinos",
	"escenas_dev",
	"medicion/dias_dev",
]
## El playón con un metro de margen: lo que cae afuera no es asunto de esta prueba.
const ZONA := Rect2(-19, -19.2, 38, 30.4)
## Metros libres alrededor de alguien parado, de alguien que camina y de un auto (medio ancho más aire).
const PARADO := .45
const CAMINA := .4
const AUTO := 1.15
## Desde dónde se mira el auto gris: la caja (cinco lugares detrás del mostrador), la ventanilla por
## dentro, la puerta, los surtidores y el playón.
const OJOS := [
	Vector3(-.16, 1.6, 3.72),
	Vector3(.8, 1.6, 3.6),
	Vector3(-1.5, 1.6, 3.5),
	Vector3(1.0, 1.6, 3.7),
	Vector3(-.6, 1.6, 3.3),
	Vector3(1.48, 1.6, -3.3),
	Vector3(0, 1.6, -5.0),
	Vector3(-2.4, 1.6, -8.9),
	Vector3(3.2, 1.6, -8.3),
	Vector3(2, 1.6, -14),
	Vector3(-9, 1.6, 2.5),
	Vector3(-9, 1.6, -2),
	Vector3(9, 1.6, -15),
]
var vida
var solidos: Array = []
var todas: Array = []
var puntos_guion: Array = []
var tramos_guion: Array = []
var espacio: PhysicsDirectSpaceState3D


func cuadros(n: int):
	for i in n:
		await process_frame


func planta(caja: AABB) -> Rect2:
	return Rect2(caja.position.x, caja.position.z, caja.size.x, caja.size.z)


## Metros de `q` al rectángulo (cero adentro).
func a_rect(r: Rect2, q: Vector2) -> float:
	var dx := maxf(maxf(r.position.x - q.x, q.x - r.end.x), 0.0)
	var dz := maxf(maxf(r.position.y - q.y, q.y - r.end.y), 0.0)
	return Vector2(dx, dz).length()


## Qué cosa sólida queda a menos de `aire` metros de `p` (en planta). "" si ninguna.
func estorba(p: Vector3, aire: float) -> String:
	var q := Vector2(p.x, p.z)
	for s in solidos:
		if a_rect(s[1], q) < aire:
			return s[0]
	return ""


## Junta de las constantes de un guion los puntos a ras del piso y los recorridos (listas de puntos).
func juntar(valor, origen: String, hondo := 0):
	if hondo > 6:
		return
	match typeof(valor):
		TYPE_VECTOR3:
			if absf(valor.y) <= .35:
				puntos_guion.append([origen, valor])
		TYPE_ARRAY:
			var antes = null
			# Las listas del perro son lugares sueltos, no recorridos.
			var recorrido := not origen.begins_with("perro.")
			for x in valor:
				if recorrido and x is Vector3 and antes is Vector3 and absf(x.y) <= .35 and absf(antes.y) <= .35:
					tramos_guion.append([origen, antes, x])
				antes = x
				juntar(x, origen, hondo + 1)
		TYPE_DICTIONARY:
			for k in valor:
				juntar(valor[k], origen + "." + str(k), hondo + 1)


func en_zona(p: Vector3) -> bool:
	return ZONA.has_point(Vector2(p.x, p.z)) and not j.interior(p)


## Nico entra parado en `p` sin tocar nada.
func cabe(p: Vector3) -> bool:
	var capsula := CapsuleShape3D.new()
	capsula.radius = .26
	capsula.height = 1.7
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = capsula
	q.collision_mask = 1
	q.exclude = [j.nico.get_rid()]
	q.transform = Transform3D(Basis.IDENTITY, p + Vector3.UP * .95)
	return espacio.intersect_shape(q, 1).is_empty()


## Para a Nico en `desde` mirando a `hacia` y devuelve lo que apunta.
func mirar(desde: Vector3, hacia: Vector3) -> CollisionObject3D:
	var n = j.nico
	n.position = desde
	n.velocity = Vector3.ZERO
	var rumbo: Vector3 = hacia - (desde + Vector3.UP * n.altura)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	await physics_frame
	await physics_frame
	j.blanco = n.apuntar(j.objetos.mano)
	return j.blanco


func area(id: String) -> Area3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == id and a.is_inside_tree():
			return a
	return null


func probar():
	await escena()
	await campana(j)
	await physics_frame
	await physics_frame
	vida = j.verde
	espacio = j.nico.get_world_3d().direct_space_state
	if not Vida.activo:
		ver(vida.piezas.is_empty() and vida.mallas.is_empty() and vida.verdes.is_empty(), "apagada, no arma nada")
		ver(vida.cuerpo.get_child_count() == 0, "ni un cuerpo")
		ver(area("ev_banco") == null and area("ev_bebedero") == null, "ni una zona de uso")
		ver(not vida.accion("ev_bebedero"), "y no contesta")
		await _cerrar()
		return
	for pieza in vida.piezas:
		todas.append([pieza[0], pieza[1], pieza[2]])
		if pieza[2]:
			solidos.append([pieza[0], planta(pieza[1]), pieza[1]])
	ver(
		solidos.size() >= 20 and todas.size() >= 30,
		"las piezas están anotadas: %d, %d sólidas" % [todas.size(), solidos.size()]
	)
	_estructura()
	_caminos()
	_vereda_este()
	_autos()
	await _perro()
	_vistas()
	_fondo()
	await _usos()
	await _pajaros()
	await _filas()
	await _cerrar()


func _cerrar():
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print(
		"ESTACIÓN VIDA | ",
		vida.cuenta() if Vida.activo else "apagada",
		" puntos=",
		puntos_guion.size(),
		" tramos=",
		tramos_guion.size(),
		" errores=",
		fallos
	)
	quit(1 if fallos else 0)


# --- Lo que cuesta ---


func _estructura():
	var c: Dictionary = vida.cuenta()
	# Las únicas luces son las tres de las muestras de la carga: sin energía, de centímetros y ocultas.
	for l in vida.find_children("*", "Light3D", true, false):
		ver(vida._muestras.is_ancestor_of(l) and l.light_energy == 0.0, "no suma ninguna luz de verdad: %s" % l.name)
		ver(not l.is_visible_in_tree(), "y la de las muestras no existe fuera de una carga")
	ver(not vida._muestras.visible, "las muestras no se dibujan fuera de una carga")
	var proyectan := 0
	var visibles := 0
	for g in vida.find_children("*", "GeometryInstance3D", true, false):
		if vida._muestras.is_ancestor_of(g):
			continue
		ver(not str(g.name).begins_with("@"), "con nombre propio: %s" % g.name)
		if g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
			proyectan += 1
			continue
		ver(g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "%s no proyecta sombra" % g.name)
		visibles += 1
	ver(proyectan == 1, "una sola malla proyecta sombra (la de las copas): %d" % proyectan)
	# Cinco mallas con color por vértice, cuatro de manchas de apoyo, cuatro sectores de cartas, las hojas
	# que caen y las torcazas: nunca entran todas en un cuadro.
	ver(visibles <= 15, "pocas cosas que dibujar: %d" % visibles)
	ver(c.cartas_total <= 1400 and c.triangulos <= 9000, "cartas y triángulos acotados: %s" % c)
	# Nada cuelga de las raíces que funde turno._fundir_quietos(): las mallas siguen vivas y en su lugar.
	for lote in vida.mallas:
		var m: MeshInstance3D = vida.mallas[lote]
		ver(is_instance_valid(m) and m.is_inside_tree() and m.mesh != null, "la malla %s sigue en el árbol" % lote)
	for raiz in [
		j.edificio, j.playa, j.local, j.tareas, j.mostrador, j.gomeria, j.mate, j.utileria, j.descanso, j.objetos
	]:
		ver(not raiz.is_ancestor_of(vida), "no cuelga de %s" % raiz.name)
	# Los perfiles bajos: menos cartas y menos alcance; Alta, todo.
	vida.calidad([0, .75, false, .45, .35, .6])
	var todas_las_cartas := 0
	var dibujadas := 0
	for sector in vida.verdes:
		var n: MultiMeshInstance3D = vida.verdes[sector]
		var mm := n.multimesh
		todas_las_cartas += mm.instance_count
		dibujadas += mm.visible_instance_count
		ver(
			mm.visible_instance_count > 0 and mm.visible_instance_count <= mm.instance_count,
			"Baja deja cartas en " + sector
		)
		ver(is_equal_approx(n.visibility_range_end, n.get_meta("rango") * .6), "y lo deja de dibujar antes")
	ver(dibujadas < todas_las_cartas * .85, "Baja dibuja menos cartas: %d de %d" % [dibujadas, todas_las_cartas])
	vida.calidad([0, 1.0, true, 1.0, 1.0, 1.0])
	for sector in vida.verdes:
		ver(vida.verdes[sector].multimesh.visible_instance_count == -1, "Alta dibuja todo " + sector)


# --- Los caminos de la gente ---


func _caminos():
	for nombre in GUIONES:
		var ruta: String = "res://%s.gd" % nombre
		if not ResourceLoader.exists(ruta):
			continue
		var constantes: Dictionary = load(ruta).get_script_constant_map()
		for clave in constantes:
			juntar(constantes[clave], "%s.%s" % [nombre, clave])
	# La persecución: los nodos de cada arena y las aristas que los unen (Julián no sale de su grafo).
	for arena in Arenas.ARENAS:
		if not arena.has("nodos") or not arena.has("aristas"):
			continue
		for arista in arena.aristas:
			if arena.nodos.has(arista[0]) and arena.nodos.has(arista[1]):
				tramos_guion.append(
					["arena %s.%s" % [arena.id, arista[0]], arena.nodos[arista[0]], arena.nodos[arista[1]]]
				)
	ver(puntos_guion.size() > 150 and tramos_guion.size() > 60, "los guiones traen lugares y recorridos")
	var en_playon := 0
	for par in puntos_guion:
		var p: Vector3 = par[1]
		if not en_zona(p):
			continue
		en_playon += 1
		var que := estorba(p, PARADO)
		ver(que == "", "%s (%s) queda libre de %s" % [par[0], p, que])
	ver(en_playon > 40, "hay lugares del guion en el playón: %d" % en_playon)
	# Las cartas a la altura de una persona: nadie camina atravesando una planta.
	var bajas: Array[Vector3] = []
	var por_sector: Dictionary = vida.puntos()
	for sector in por_sector:
		for q in por_sector[sector]:
			if q.y > .05 and q.y < 1.9:
				bajas.append(q)
	var pasos := 0
	for tramo in tramos_guion:
		var a: Vector3 = tramo[1]
		var b: Vector3 = tramo[2]
		var largo := a.distance_to(b)
		if largo > 60.0:
			continue
		for k in int(largo / .2) + 1:
			var p := a.lerp(b, clampf(k * .2 / maxf(largo, .01), 0.0, 1.0))
			if not en_zona(p):
				continue
			pasos += 1
			var que := estorba(p, CAMINA)
			if que != "":
				ver(false, "el recorrido %s pasa libre de %s en %s" % [tramo[0], que, p])
				break
			var roza := false
			for q in bajas:
				if absf(q.x - p.x) < .3 and absf(q.z - p.z) < .3:
					roza = true
					break
			if roza:
				ver(false, "el recorrido %s no atraviesa una planta en %s" % [tramo[0], p])
				break
	ver(pasos > 400, "se caminaron los recorridos del playón: %d pasos" % pasos)
	# Nico llega caminando al patio y al rincón de la parra, y los pasillos de siempre siguen abiertos.
	for camino in [
		[Vector3(12.7, 0, -6.5), Vector3(12.75, 0, -.4), Vector3(13.1, 0, 3.2), Vector3(14.6, 0, 6.3)],
		[Vector3(12.75, 0, -.4), Vector3(10.8, 0, -.3)],
		[Vector3(14.6, 0, 6.3), Vector3(15.5, 0, 7.0)],
		[Vector3(14.6, 0, 6.3), Vector3(14.5, 0, 2.2), Vector3(15.2, 0, -.6), Vector3(16.6, 0, -.8)],
		[Vector3(16.6, 0, -.8), Vector3(16.9, 0, -3.0), Vector3(16.9, 0, -6.0), Vector3(16.5, 0, -7.6)],
		[Vector3(16.5, 0, -7.6), Vector3(16.3, 0, -9.0), Vector3(16.2, 0, -16.2), Vector3(17.5, 0, -17.4)],
		[Vector3(6.0, 0, -6.0), Vector3(5.9, 0, -3.0), Vector3(6.1, 0, -1.0)],
		[Vector3(8.0, 0, -6.0), Vector3(8.05, 0, -3.0), Vector3(8.05, 0, -1.3)],
		[Vector3(-6.2, 0, -5.4), Vector3(-6.2, 0, 4.6)],
		[Vector3(8.4, 0, -6.0), Vector3(12.6, 0, -5.6)],
		# El que va a escuchar por la rejilla del baño, rodeando el auto de la visita (prueba_personas).
		[Vector3(4.8, 0, -5.4), Vector3(10.9, 0, -5.4), Vector3(11.13, 0, -4.5)],
		[Vector3(-.2, 0, -5.2), Vector3(-6.0, 0, -5.5)],
	]:
		for i in camino.size() - 1:
			var a: Vector3 = camino[i]
			var b: Vector3 = camino[i + 1]
			var largo := a.distance_to(b)
			for k in int(largo / .2) + 1:
				var p := a.lerp(b, clampf(k * .2 / largo, 0.0, 1.0))
				if not cabe(p):
					ver(false, "Nico pasa por %s" % p)
					break


# --- La vereda del este y el patio ---


func _vereda_este():
	var tramos: Array = Vida.VEREDA
	for i in tramos.size() - 1:
		ver(tramos[i].grow(.01).intersects(tramos[i + 1]), "la vereda sigue del tramo %d al %d" % [i, i + 1])
	var puerta: Vector3 = j.edificio.puertas.bano.area.global_position
	ver(a_rect(tramos[1], Vector2(puerta.x, puerta.z)) < .1, "la vereda llega a la puerta del baño")
	for tramo: Rect2 in tramos:
		for s in solidos:
			ver(not tramo.intersects(s[1]), "la vereda queda libre de %s" % s[0])
		var auto: Vector3 = j.cosas_nico.AUTO
		ver(not tramo.intersects(Rect2(auto.x - 1.0, auto.z - 2.2, 2.0, 4.4)), "y no se mete abajo del auto de Nico")
	# El chulengo contra el alambrado: atrás no entra nadie; entre él y el banco se pasa de largo.
	for s in solidos:
		if s[0] == "chulengo":
			ver(18.0 - s[1].end.x < .3, "atrás del chulengo no hay paso: %.2f" % (18.0 - s[1].end.x))
	for k in 15:
		ver(cabe(Vector3(16.79, 0, 6.4 + k * .2)), "Nico pasa entre el banco y el chulengo (%d)" % k)
	# El cartel del baño queda a la vista: ninguna hoja de la santa rita lo pisa.
	var c: Vector3 = j.edificio.CARTEL_BANOS
	var t: Vector2 = j.edificio.CARTEL_BANOS_TAM
	var cartel := Rect2(c.x - t.x * .5, c.y - t.y * .5, t.x, t.y).grow(.2)
	for q in vida.puntos().rincon:
		if q.z < -4.0 and cartel.has_point(Vector2(q.x, q.y)):
			ver(false, "la santa rita tapa el cartel del baño en %s" % q)
			break


# --- Los autos ---


## Los puntos de una curva que caen en el playón, con la caja de un auto parado ahí: nada la toca.
func barrer(curva: Curve3D, rotulo: String, alto := 2.2):
	var hechos := 0
	for p in curva.get_baked_points():
		if not ZONA.has_point(Vector2(p.x, p.z)):
			continue
		hechos += 1
		var caja := AABB(Vector3(p.x - AUTO, .05, p.z - AUTO), Vector3(AUTO * 2.0, alto, AUTO * 2.0))
		for pieza in todas:
			if caja.intersects(pieza[1]):
				ver(false, "%s pasa libre de %s en %s" % [rotulo, pieza[0], p])
				return
	ver(hechos > 20, "%s cruza el playón: %d puntos" % [rotulo, hechos])


func _autos():
	var elenco = d.elenco
	ver(elenco != null, "hay elenco")
	if elenco == null:
		return
	for desde in ["oeste", "este"]:
		for modelo in ["rural", "camion"]:
			elenco.visitar({"desde": desde, "auto": modelo})
			barrer(
				elenco._curva, "la visita que llega del %s (%s)" % [desde, modelo], 3.6 if modelo == "camion" else 2.2
			)
			for hacia in ["este", "oeste", "pueblo"]:
				elenco.visita.hacia = hacia
				elenco._salir()
				barrer(
					elenco._curva, "la visita que sale al %s (%s)" % [hacia, modelo], 3.6 if modelo == "camion" else 2.2
				)
			elenco._limpiar()
	# Donde queda cada auto que se estaciona en el playón.
	for lugar in [j.playa.POS_DOS, j.playa.POS_DESCANSO, j.plano_final.MOVIL, j.cosas_nico.AUTO]:
		var caja := AABB(Vector3(lugar.x - 1.3, .05, lugar.z - 2.4), Vector3(2.6, 1.9, 4.8))
		for pieza in todas:
			ver(not caja.intersects(pieza[1]), "el auto de %s queda libre de %s" % [lugar, pieza[0]])


# --- El perro ---


func _perro():
	var perro = j.perro
	for i in 4:
		await physics_frame
	ver(perro._grilla, "la grilla del perro está armada")
	if not perro._grilla:
		return
	# Sus cuerpos están en la grilla: el perro rodea el banco, la mesa y las cubiertas.
	var tapadas := 0
	var bajas := 0
	for s in solidos:
		var caja: AABB = s[2]
		if caja.position.y > .6:
			continue
		bajas += 1
		var c: Vector2i = perro._celda(Vector3(caja.get_center().x, 0, caja.get_center().z))
		if perro._fijas[c.y * Perro.COLUMNAS + c.x] == 1:
			tapadas += 1
	ver(tapadas == bajas, "la grilla conoce lo nuevo: %d de %d" % [tapadas, bajas])
	var lugares: Array = Perro.RINCONES + Perro.ESCONDITES + Perro.PUERTAS + Perro.BAJO_TECHO
	var cucha: Vector2i = perro._cerca_libre(Perro.CUCHA, 3)
	for p in lugares:
		var c: Vector2i = perro._cerca_libre(p, 2)
		var centro: Vector3 = perro._centro(c)
		ver(Vector2(centro.x - p.x, centro.z - p.z).length() < .9, "el rincón del perro %s sigue libre" % p)
		ver(not perro._astar.get_id_path(cucha, c).is_empty(), "y llega desde la cucha a %s" % p)


# --- Las vistas críticas ---


func _vistas():
	var auto: Vector3 = Acecho.ENFRENTE + Vector3(0, .7, 0)
	# El auto gris, de punta a punta: la trompa, el medio y la cola, y el techo.
	var blancos := [auto, auto + Vector3(-1.9, 0, 0), auto + Vector3(1.9, 0, 0), auto + Vector3(0, .6, 0)]
	for ojo in OJOS:
		for blanco in blancos:
			for pieza in todas:
				var caja: AABB = pieza[1].grow(.25)
				ver(not caja.intersects_segment(ojo, blanco), "%s no tapa el auto gris desde %s" % [pieza[0], ojo])
			var choque := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(ojo, blanco, 1))
			ver(
				choque.is_empty() or choque.collider != vida.cuerpo,
				"ningún cuerpo nuevo corta la mirada desde %s" % ojo
			)
	# Las visuales del relieve (la fuga del auto, la puerta de Irma, el mirador), si el relieve está.
	if ResourceLoader.exists("res://relieve.gd"):
		for visual in load("res://relieve.gd").get_script_constant_map().get("VISUALES", []):
			for pieza in todas:
				var caja: AABB = pieza[1].grow(.25)
				ver(not caja.intersects_segment(visual[1], visual[2]), "%s no corta «%s»" % [pieza[0], visual[0]])
	# Nada pasea cerca del auto: todo lo que se usa queda bien afuera del radio en que se espanta.
	for id in ["ev_banco", "ev_sillon", "ev_bebedero", "ev_canilla"]:
		var a := area(id)
		ver(
			a != null and a.global_position.distance_to(Acecho.ENFRENTE) > Acecho.HUYE + 4.0,
			id + " lejos del auto gris"
		)
	# La vidriera: lo que se ve por los paños desde la caja queda contra el pavimento, nunca contra la ruta.
	var caja_ojo: Vector3 = OJOS[0]
	for pieza in todas:
		var caja: AABB = pieza[1]
		for k in 8:
			var punta: Vector3 = caja.get_endpoint(k)
			if punta.z > -4.05:
				continue
			var t := (caja_ojo.z + 4.0) / (caja_ojo.z - punta.z)
			var cruce := caja_ojo.lerp(punta, t)
			if cruce.x < -2.24 or cruce.x > 5.06 or cruce.y < .48 or cruce.y > 2.38:
				continue
			var lejos := caja_ojo.lerp(punta, (caja_ojo.z + 18.6) / (caja_ojo.z - punta.z))
			ver(lejos.y < 0.0, "%s se ve desde la caja contra el playón, no contra la ruta" % pieza[0])
	# Los planos fijos: nada en primer plano (a menos de seis metros, en cuadro) ni entre la cámara y lo que mira.
	var planos: Array = Vida.planos_fijos()
	ver(planos.size() >= 12, "hay planos fijos que cuidar: %d" % planos.size())
	var cartas: Dictionary = vida.puntos()
	for plano in planos:
		var desde: Vector3 = plano[1]
		var sujeto: float = desde.distance_to(plano[2])
		var uno: Array = [plano]
		for pieza in todas:
			var caja: AABB = pieza[1]
			for k in 9:
				var punta: Vector3 = caja.get_center() if k == 8 else caja.get_endpoint(k)
				ver(_en(uno, punta, 6.0, 0.0) == "", "%s fuera del primer plano de «%s»" % [pieza[0], plano[0]])
				ver(
					_en(uno, punta, sujeto, 0.0, .45) == "",
					"%s no se mete entre la cámara y el sujeto de «%s»" % [pieza[0], plano[0]]
				)
		for sector in cartas:
			var cerca := 0
			for q in cartas[sector]:
				if _en(uno, q, 6.0, .3) != "" or _en(uno, q, sujeto, .2, .45) != "":
					cerca += 1
			ver(cerca == 0, "las cartas de %s no entran en «%s»: %d" % [sector, plano[0], cerca])
	# Los dos planos que se filman pegados a la pared (Nico por la vidriera y los retornables): hasta su
	# sujeto, el cuadro entero queda como estaba.
	for plano in planos:
		if not plano[0] in ["nico", "retornables"]:
			continue
		var sujeto: float = plano[1].distance_to(plano[2]) + .6
		for pieza in todas:
			var caja: AABB = pieza[1]
			for k in 9:
				var punta: Vector3 = caja.get_center() if k == 8 else caja.get_endpoint(k)
				ver(_en([plano], punta, sujeto, 0.0) == "", "%s fuera del cuadro de «%s»" % [pieza[0], plano[0]])


## Como Vida.en_plano, sobre una lista de planos y, con `centro`, sólo en esa fracción del medio del cuadro.
func _en(planos: Array, p: Vector3, hasta: float, margen: float, centro := 1.0) -> String:
	for plano in planos:
		var desde: Vector3 = plano[1]
		var rumbo: Vector3 = p - desde
		var dist := rumbo.length()
		if dist > hasta or dist < .01:
			continue
		var eje: Vector3 = (plano[2] - desde).normalized()
		var derecha := eje.cross(Vector3.UP).normalized()
		var arriba := derecha.cross(eje)
		var hondo := rumbo.dot(eje)
		if hondo <= 0.0:
			continue
		var medio: float = tan(deg_to_rad(plano[3]) * .5) * centro
		if (
			absf(rumbo.dot(arriba)) <= hondo * medio + margen
			and absf(rumbo.dot(derecha)) <= hondo * medio * 16.0 / 9.0 + margen
		):
			return plano[0]
	return ""


# --- El fondo ---


func _fondo():
	for pieza in todas:
		var caja: AABB = pieza[1]
		ver(caja.end.z <= 9.95 and caja.position.z >= -19.0, "%s queda en el playón (z)" % pieza[0])
		# Sólo una copa pasa por arriba del alambrado.
		var tope := 19.9 if str(pieza[0]).ends_with("_copa") else 18.25
		ver(caja.position.x >= -18.0 and caja.end.x <= tope, "%s queda en el playón (x)" % pieza[0])
		for zona in Fondo.ZONAS:
			ver(not zona.intersects(planta(caja)), "%s no pisa el fondo" % pieza[0])
	# El alambrado del sur y la tranquerita, intactos: ninguna carta a menos de un metro.
	var cartas: Dictionary = vida.puntos()
	for sector in cartas:
		for q in cartas[sector]:
			if q.z > 9.9 or (q.z > 9.0 and absf(q.x - 6.0) < 3.0):
				ver(false, "una carta de %s en el borde del fondo: %s" % [sector, q])
				break


# --- Lo que se usa ---


func _usos():
	momento(j, "tarde")
	soltar_pantallas()
	for id in ["ev_banco", "ev_sillon", "ev_bebedero", "ev_canilla"]:
		var a := area(id)
		ver(a != null and a.collision_layer == 2, "la zona %s existe" % id)
		if a == null:
			return
		ver(str(a.get_meta("prompt", "")).length() > 3, "con su rótulo: " + id)
	# Cada una se alcanza con la mirada desde un lugar donde Nico entra parado.
	for fila in [
		["ev_banco", Vector3(15.5, .02, 7.0)],
		["ev_sillon", Vector3(7.0, .02, -2.9)],
		["ev_bebedero", Vector3(7.75, .02, -2.6)],
		["ev_canilla", Vector3(6.6, .02, -.8)],
	]:
		var a := area(fila[0])
		ver(cabe(fila[1]), "Nico entra frente a " + fila[0])
		var apunta = await mirar(fila[1], a.global_position)
		ver(apunta == a, "%s se apunta desde %s (%s)" % [fila[0], fila[1], apunta])
	# El bebedero: la primera vez dice una cosa, después otra. La manguera, la suya.
	j.nico.position = Vector3(7.75, .02, -2.6)
	usar("ev_bebedero")
	ver(j.hud.texto.text == Copy.t("vida.bebedero"), "el bebedero dice lo suyo: " + j.hud.texto.text)
	j.hud.aviso("")
	usar("ev_bebedero")
	ver(j.hud.texto.text == Copy.t("vida.bebedero.otra"), "y la segunda vez, lo corto")
	j.hud.aviso("")
	usar("ev_canilla")
	ver(j.hud.texto.text == Copy.t("vida.canilla"), "la manguera dice lo suyo")
	j.hud.aviso("")
	# Los asientos: de lejos pide arrimarse; de cerca sienta, y al levantarse Nico vuelve adonde estaba.
	for fila in [["ev_banco", Vector3(15.5, .02, 7.0)], ["ev_sillon", Vector3(7.0, .02, -2.9)]]:
		var id: String = fila[0]
		j.nico.position = Vector3(0, .02, -12)
		usar(id)
		ver(
			j.descanso.silla == "" and j.hud.texto.text == Copy.t("descanso.acercate"), "de lejos no se sienta en " + id
		)
		j.hud.aviso("")
		j.nico.position = fila[1]
		j.nico.velocity = Vector3.ZERO
		usar(id)
		ver(j.descanso.silla == id and j.nico.sentado, "se sienta en " + id)
		await cuadros(40)
		ver(j.descanso.silla == id, "y sigue sentado en " + id)
		var pie: Vector3 = j.descanso.extras[id][0]
		ver(j.nico.position.distance_to(pie) < .2, "queda sobre el asiento: %s" % j.nico.position)
		j.descanso._levantar()
		await cuadros(40)
		ver(j.descanso.silla == "" and not j.nico.sentado, "se levanta de " + id)
		ver(j.nico.position.distance_to(fila[1]) < .3 and sobre_piso(), "y queda parado donde estaba")
	ver(not vida.accion("ev_banco") and not vida.accion("cualquiera"), "lo que no es suyo, no lo atiende")


# --- Las torcazas y las hojas ---


func _pajaros():
	momento(j, "tarde")
	soltar_pantallas()
	var cable: Dictionary = vida._bandadas[0]
	j.nico.position = Vector3(0, .02, 3)
	await cuadros(20)
	ver(not vida._de_noche() and vida._nodo_aves.visible, "de tarde las torcazas están")
	ver(vida.caen, "y caen hojas")
	var antes: int = vida.vuelos
	await cuadros(30)
	ver(vida.vuelos == antes and cable.percha == "cable", "lejos de Nico se quedan en el cable")
	# Con una aparición de culpa en curso no se enteran de nada: lo que ve Nico no mueve el mundo.
	j.culpa._activa = "prueba"
	j.nico.position = Vector3(8.5, .02, -27.5)
	await cuadros(30)
	ver(vida.vuelos == antes, "la culpa no las espanta")
	j.culpa._activa = ""
	await cuadros(30)
	ver(vida.vuelos == antes + 1 and cable.percha == "cable_este" and cable.vuela, "Nico se arrima y se vuelan")
	await cuadros(330)
	ver(not cable.vuela, "se posan en el otro tramo")
	var ave: Dictionary = vida._aves[0]
	ver(ave.p.x > 19.0 and absf(ave.p.y - 6.6) < .5, "sobre el cable: %s" % ave.p)
	# Cuando Nico lleva un rato lejos, vuelven.
	j.nico.position = Vector3(0, .02, 3)
	cable.lejos = Vida.VUELTA - 1.0
	await cuadros(60)
	ver(cable.percha == "cable", "vuelven a su tramo")
	await cuadros(330)
	# De noche se van a dormir y no se dibujan; las hojas dejan de caer.
	momento(j, "noche")
	soltar_pantallas()
	await cuadros(30)
	ver(vida._de_noche(), "es de noche")
	ver(not vida.caen, "de noche no caen hojas")
	await cuadros(420)
	ver(not vida._nodo_aves.visible, "de noche las torcazas no están")
	# Desde el fondo no se dibuja lo que tapa el edificio.
	j.nico.position = Vector3(-6.0, .1, 40.0)
	await cuadros(20)
	ver(not vida.norte.visible and vida.patio.visible, "desde el fondo, sólo el patio")
	j.nico.position = Vector3(0, .02, -8)
	await cuadros(20)
	ver(vida.norte.visible, "de vuelta en el playón, todo")
	# A la tarde siguiente están otra vez en su percha.
	momento(j, "tarde")
	soltar_pantallas()
	# De espaldas al cable: vuelven cuando nadie mira su percha.
	j.nico.position = Vector3(0, .02, 3)
	j.nico.rotation.y = PI
	await cuadros(40)
	ver(vida._nodo_aves.visible and cable.percha == "cable" and not cable.vuela, "a la tarde volvieron")


# --- Fila por fila del panel ---


## La caja de un auto en el mundo: la de su casco.
func casco(auto: Node3D) -> AABB:
	var cuerpo_auto := auto.get_node_or_null("Casco")
	if cuerpo_auto == null:
		return AABB(auto.global_position - Vector3(1.0, 0, 2.2), Vector3(2.0, 1.6, 4.4))
	var caja := AABB()
	var primero := true
	for forma in cuerpo_auto.get_children():
		if not forma is CollisionShape3D or not forma.shape is BoxShape3D:
			continue
		var una: AABB = forma.global_transform * AABB(-forma.shape.size * .5, forma.shape.size)
		caja = una if primero else caja.merge(una)
		primero = false
	return caja


func _filas():
	var mirados := 0
	var autos_vistos := 0
	for i in DiasDev.ESCENAS.size():
		saltar(i)
		await physics_frame
		correr(1.0)
		var fila: Array = DiasDev.ESCENAS[i]
		for id in j.gente._actores:
			var a = j.gente._actores[id]
			if not a.raiz.visible or not a.raiz.is_inside_tree():
				continue
			var p: Vector3 = a.raiz.global_position
			if not en_zona(p):
				continue
			mirados += 1
			var que := estorba(p, .3)
			ver(que == "", "%s queda libre de %s en «%s» (%s)" % [id, que, fila[2], p])
		var autos: Array = [j.playa.coche, j.plano_final.movil]
		if d.elenco and d.elenco.auto_actual:
			autos.append(d.elenco.auto_actual)
		for nombre in ["_auto"]:
			for dueno in [j.acecho, j.cosas_nico]:
				if dueno.get(nombre) is Node3D:
					autos.append(dueno.get(nombre))
		for auto in autos:
			if auto == null or not auto.is_visible_in_tree():
				continue
			var caja := casco(auto)
			if not ZONA.intersects(planta(caja)):
				continue
			autos_vistos += 1
			for pieza in todas:
				ver(
					not caja.grow(.1).intersects(pieza[1]),
					"el auto %s no toca %s en «%s»" % [auto.name, pieza[0], fila[2]]
				)
		ver(estorba(j.nico.position, .3) == "", "Nico cae libre en «%s»" % fila[2])
	ver(
		mirados > 5 and autos_vistos > 40, "se miró gente y autos en todas las filas: %d y %d" % [mirados, autos_vistos]
	)
