extends RefCounted
## Un fondo de cajas para probar la linterna y la persecución sin depender del fondo de verdad (fondo.gd,
## tajamar.gd): el piso del sendero y del tajamar, el paredón y las coberturas, con las cotas del croquis
## (CINCO-DIAS-TECNICO.md §3.9 y §3.10). No es una prueba: lo arman prueba_linterna y prueba_persecucion.
## Las coberturas son las del prototipo en gris: mallas con una caja en la capa 64 («tapas de vista»); las
## sólidas además frenan a Nico. [nombre, centro, tamaño, giro, sólida]
const CAPA_TAPA := 64
const COBERTURAS := [
	["mata_boca", Vector3(-.9, .6, 16.4), Vector3(2.0, 1.2, 1.2), .5, false],
	["mata_bif_a", Vector3(-5.4, .58, 22.6), Vector3(1.9, 1.15, 1.1), .7, false],
	["mata_bif_b", Vector3(-11.0, .58, 28.8), Vector3(1.9, 1.15, 1.1), .7, false],
	["tala_caido", Vector3(-7.0, 1.17, 34.0), Vector3(6.4, .5, .7), 0.0, false],
	["tala_ramas", Vector3(-9.4, .55, 34.5), Vector3(1.6, 1.1, 1.3), 0.0, false],
	["tronco_a", Vector3(-16.3, 1.3, 36.4), Vector3(.8, 2.6, .8), 0.0, true],
	["tronco_b", Vector3(-19.8, 1.3, 31.7), Vector3(.8, 2.6, .8), 0.0, true],
	["tronco_c", Vector3(-21.4, 1.3, 38.2), Vector3(.9, 2.6, .9), 0.0, true],
	["mata_bajo_a", Vector3(-28.2, .6, 46.6), Vector3(2.0, 1.2, 1.2), .65, false],
	["mata_bajo_b", Vector3(-32.2, .6, 42.0), Vector3(2.0, 1.2, 1.2), .65, false],
	["pajonal_a", Vector3(-44.2, .65, 57.6), Vector3(3.2, 1.3, 1.4), 0.0, false],
	["pajonal_b", Vector3(-40.4, .65, 56.0), Vector3(2.4, 1.3, 1.2), .4, false],
]


## Arma el fondo bajo `j.mundo` y devuelve el nodo (para borrarlo) con las coberturas en la meta `tapas`.
static func armar(j) -> Node3D:
	_apartar(j)
	var raiz := Node3D.new()
	raiz.name = "FondoGris"
	j.mundo.add_child(raiz)
	# El piso: una sola caja con la cara de arriba al ras del suelo de la estación.
	var piso := StaticBody3D.new()
	raiz.add_child(piso)
	piso.position = Vector3(-32.5, -.5, 40.4)
	j.g.shape(piso, Vector3(89, 1, 60))
	# El paredón, del lado del agua.
	_caja(j, raiz, Vector3(-52.6, 1.2, 52), Vector3(.8, 2.4, 14), 0.0, 1)
	var tapas := {}
	for c in COBERTURAS:
		tapas[c[0]] = _caja(j, raiz, c[1], c[2], c[3], CAPA_TAPA | (1 if c[4] else 0))
	raiz.set_meta("tapas", tapas)
	return raiz


## El fondo de verdad ocupa el mismo lugar con otras cotas (el paredón de tajamar.gd corre por x = -45,4 y el
## del croquis de las arenas por -52,6; tres coberturas se corrieron): se lo saca del mundo físico para que
## estas pruebas sigan siendo sobre cajas. Sus cuerpos y sus zonas dejan de chocar, de tapar y de ofrecer [E]
## (la tranquerita y el tala ya no frenan) y el agua no frena ni chapotea. Lo que se ve no cambia.
static func _apartar(j):
	for sistema in [j.get("fondo"), j.get("tajamar")]:
		if sistema == null or sistema.get("raiz") == null:
			continue
		for cuerpo in sistema.raiz.find_children("*", "CollisionObject3D", true, false):
			cuerpo.collision_layer = 0
			cuerpo.collision_mask = 0
	var tajamar = j.get("tajamar")
	if tajamar != null and j.nico.pisada.is_connected(tajamar._pisada):
		j.nico.pisada.disconnect(tajamar._pisada)
	# El freno del camino (afueras.frenar_en_la_punta) adentro del fondo sólo es el agua del tajamar.
	var freno: Callable = j.nico.limite_camino
	if freno.is_valid():
		j.nico.limite_camino = func(pos: Vector3, v: Vector3):
			return v if pos.z > 10.0 and pos.x < 12.0 else freno.call(pos, v)


static func _caja(j, raiz: Node3D, centro: Vector3, tam: Vector3, giro: float, capas: int) -> StaticBody3D:
	var malla: MeshInstance3D = j.g.box(raiz, centro, tam, "#3d4640", false, 0.0, giro)
	malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var cuerpo := StaticBody3D.new()
	raiz.add_child(cuerpo)
	cuerpo.position = centro
	cuerpo.rotation.y = giro
	cuerpo.collision_layer = capas
	cuerpo.collision_mask = 0
	j.g.shape(cuerpo, tam)
	return cuerpo
