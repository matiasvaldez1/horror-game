extends Node
## Cercanía: lo que está lejos de la cámara no gasta, y lo que se va a ver ya está compilado.
## Vive en turno.gd como `j.cercania`. Las reglas para quien agrega contenido están en docs/Rendimiento.md.
##
##   var raiz: Node3D = j.cercania.sector("feria", Rect2(40, 50, 20, 12))   # armar adentro de raiz
##   j.cercania.diferir("granja", Rect2(70, 10, 30, 20), _armar_granja)     # se arma al acercarse o al Empezar
##   j.cercania.actor(caballo, 45.0)                                        # sin proceso ni física lejos
##   j.cercania.mirador("granja", Vector3(68, 1.6, 8), Vector3(80, 1.2, 18)) # el precalentado pasa por acá
##   j.cercania.detalle(cartel, 30.0)                                       # deja de dibujarse a 30 m
##   j.cercania.niveles(caballo_entero, caballo_bulto, 25.0)                # dos versiones según la distancia
##
## Un sector apagado queda oculto y con PROCESS_MODE_DISABLED: no dibuja, no procesa y sus cuerpos salen del
## espacio físico (CollisionObject3D.DISABLE_MODE_REMOVE). Se prende `margen` metros antes de llegar a su
## zona y se apaga `HISTERESIS` metros después, así no titila en el borde.
## Un actor sólo pierde el proceso (y la física de sus cuerpos): su visibilidad sigue siendo de la historia.

## Segundos entre barridos: con veinte sectores y cincuenta actores cuesta menos de 0,05 ms por barrido.
const PASO := .2
## Metros de más para apagar lo que se prendió: evita prender y apagar en el borde.
const HISTERESIS := 10.0
## Margen de los sectores diferidos: se arman bastante antes de que se puedan ver.
const ADELANTO := 30.0
## Puntos de vista del precalentado de Empezar y Continuar: [desde, hacia]. Lo que se ve desde acá con cada
## ánimo de luz (ANIMOS) compila antes de soltar el control. Lo nuevo se suma con mirador().
const MIRADORES := {
	"playon": [Vector3(3.6, 1.6, -5.6), Vector3(4.4, 1.25, -7.0)],
	"ruta_este": [Vector3(8.2, 1.6, -16.0), Vector3(30.0, 1.2, -19.0)],
	"ruta_oeste": [Vector3(0.0, 1.6, -20.0), Vector3(-40.0, 1.2, -23.0)],
	"campo": [Vector3(2.0, 1.7, -30.0), Vector3(10.0, 1.2, -50.0)],
	"gomeria": [Vector3(-9.0, 1.6, -7.0), Vector3(-14.0, 1.2, 2.0)],
	"gomeria_adentro": [Vector3(-14.34, 1.7, 1.9), Vector3(-13.6, 1.2, 7.6)],
	"deposito": [Vector3(7.28, 1.7, 2.12), Vector3(8.55, 1.24, 2.05)],
	"camino": [Vector3(26.0, 1.6, -19.0), Vector3(52.0, 1.2, 20.0)],
	"puestos": [Vector3(46.0, 1.6, 4.0), Vector3(58.0, 1.0, 16.0)],
	"acceso": [Vector3(40.0, 1.6, 10.0), Vector3(52.0, 1.2, 40.0)],
	"cruce": [Vector3(52.0, 1.6, 31.0), Vector3(80.0, 1.2, 33.0)],
	"casilla": [Vector3(88.0, 1.6, 30.0), Vector3(96.0, 1.2, 26.0)],
	"cabina": [Vector3(108.0, 1.6, 33.0), Vector3(113.0, 1.2, 35.0)],
	"pueblo": [Vector3(50.0, 1.7, 40.0), Vector3(62.0, 1.5, 80.0)],
	"kiosco": [Vector3(48.0, 1.6, 55.0), Vector3(44.85, 1.4, 62.0)],
	"casas": [Vector3(48.0, 1.6, 74.0), Vector3(39.0, 1.4, 76.0)],
	"remis": [Vector3(56.0, 1.6, 80.0), Vector3(52.1, 1.2, 83.35)],
	"plaza": [Vector3(66.0, 1.6, 66.0), Vector3(82.0, 1.3, 70.0)],
}
## Ánimos de luz del recorrido: [sol, alumbrado, faro de la bici, rayo, corriente]. Compatibility compila un
## programa por material y por combinación de luces la primera vez que se dibuja: la noche en bici por el
## pueblo, el primer relámpago lejos de la estación y la siesta lejos de los faroles congelaban 50-280 ms
## (mucho más en las placas de Windows que compilan lento). El atardecer (sol y alumbrado a la vez) y el
## corte del jueves (la estación a oscuras con el pueblo prendido) congelaban 140-380 ms al entrar al tramo.
const ANIMOS := [
	[true, false, false, false, "red"],
	[true, true, false, false, "red"],
	[false, true, true, false, "red"],
	[false, true, false, false, "red"],
	[false, true, true, true, "red"],
	[false, true, false, false, "corte"],
]
## Giros de la cámara en cada mirador (radianes sobre el rumbo), con 90° de campo.
const GIROS := [0.0, PI]
## Distancias (metros) con las que se abre la primera vista de cada ánimo, antes de la completa.
const ESCALONES := [4.0, 12.0, 30.0]


## Una zona con lo que se arma adentro de `raiz`.
class Sector:
	var id := ""
	var zona := Rect2()
	var margen := 40.0
	var raiz: Node3D
	var activo := true
	var armar := Callable()
	var armado := true


## Un nodo que se queda sin proceso lejos de la cámara.
class Seguido:
	var nodo: Node3D
	var radio := 45.0
	var modo := Node.PROCESS_MODE_INHERIT
	var cerca := true
	var al_cambiar := Callable()


var j
var sectores := {}
var actores: Array[Seguido] = []
var miradores := MIRADORES.duplicate()
## Mientras está prendido (el recorrido del precalentado) todo queda activo.
var forzado := false
## Sectores y actores que cambiaron de estado: lo leen las pruebas y el panel F1.
var cambios := 0
## Milisegundos que tardó el último recorrido del precalentado y su cuadro más largo (los informa la medición).
var ultimo_recorrido := 0
var peor_recorrido := 0
var _t := 0.0


func montar(juego):
	j = juego
	name = "cercania"


## Registra una zona y devuelve el nodo donde se arma lo suyo. Lo que va adentro se prende y apaga junto.
func sector(id: String, zona: Rect2, margen := 40.0) -> Node3D:
	if sectores.has(id):
		return sectores[id].raiz
	var s := Sector.new()
	s.id = id
	s.zona = zona
	s.margen = margen
	s.raiz = Node3D.new()
	s.raiz.name = "sector_" + id
	j.mundo.add_child(s.raiz)
	sectores[id] = s
	_evaluar_sector(s, _punto())
	return s.raiz


## Como sector(), pero `armar(raiz)` corre recién cuando la cámara se acerca a `margen + ADELANTO` o en el
## precalentado de Empezar y Continuar (armar_pendientes): la carga hasta el título no lo paga.
func diferir(id: String, zona: Rect2, armar: Callable, margen := 40.0) -> Node3D:
	var raiz := sector(id, zona, margen)
	var s: Sector = sectores[id]
	if s.armado and s.raiz.get_child_count() == 0:
		s.armado = false
		s.armar = armar
	_evaluar_sector(s, _punto())
	return raiz


## Arma ya todos los sectores diferidos. Devuelve cuántos armó.
func armar_pendientes() -> int:
	var k := 0
	for s: Sector in sectores.values():
		if not s.armado:
			_armar(s)
			k += 1
	return k


## Un NPC o un animal que no procesa (ni tiene cuerpos en el espacio físico) a más de `radio` metros.
## `al_cambiar(cerca: bool)` se llama al cruzar el radio, por si el script quiere bajar su ritmo.
func actor(nodo: Node3D, radio := 45.0, al_cambiar := Callable()) -> void:
	for a in actores:
		if a.nodo == nodo:
			return
	var a := Seguido.new()
	a.nodo = nodo
	a.radio = radio
	a.modo = nodo.process_mode
	a.al_cambiar = al_cambiar
	actores.append(a)
	_evaluar_actor(a, _punto())


## Saca un actor del seguimiento y le devuelve su proceso (por ejemplo, si la historia lo necesita lejos).
func soltar(nodo: Node3D) -> void:
	for a in actores:
		if a.nodo == nodo:
			if is_instance_valid(nodo):
				nodo.process_mode = a.modo
			actores.erase(a)
			return


## Un punto de vista más para el precalentado de Empezar y Continuar.
func mirador(id: String, desde: Vector3, hacia: Vector3) -> void:
	miradores[id] = [desde, hacia]


## Lo que hay bajo `raiz` deja de dibujarse a `distancia` metros (sin fundido: el fundido pasa la malla
## al dibujo transparente). No pisa el rango de lo que ya trae uno.
static func detalle(raiz: Node, distancia: float) -> void:
	for n: GeometryInstance3D in _geometrias(raiz):
		if n.visibility_range_end == 0.0:
			n.visibility_range_end = distancia
			n.visibility_range_end_margin = minf(2.0, distancia * .1)


## Dos versiones de lo mismo: `cerca` hasta `distancia` y `lejos` (más simple, una malla) desde ahí.
static func niveles(cerca: Node, lejos: Node, distancia: float) -> void:
	for n: GeometryInstance3D in _geometrias(cerca):
		n.visibility_range_end = distancia
		n.visibility_range_end_margin = 1.0
	for n: GeometryInstance3D in _geometrias(lejos):
		n.visibility_range_begin = distancia
		n.visibility_range_begin_margin = 1.0


static func _geometrias(raiz: Node) -> Array:
	var lista: Array = raiz.find_children("*", "GeometryInstance3D", true, false)
	if raiz is GeometryInstance3D:
		lista.append(raiz)
	return lista


## Un cuadro dibujado. Sin ventana no se dibuja nunca (frame_post_draw no llega): ahí alcanza con un
## cuadro de proceso, para que las pruebas recorran lo mismo y comprueben que todo vuelve a su lugar.
func _cuadro() -> void:
	if DisplayServer.get_name() == "headless":
		await get_tree().process_frame
	else:
		await RenderingServer.frame_post_draw


## Para el panel F1: [sectores prendidos, sectores, sin armar, actores cerca, actores].
func cuenta() -> Array[int]:
	return [
		sectores.values().filter(func(s): return s.activo).size(),
		sectores.size(),
		sectores.values().filter(func(s): return not s.armado).size(),
		actores.filter(func(a): return a.cerca).size(),
		actores.size(),
	]


func activo(id: String) -> bool:
	return sectores.has(id) and sectores[id].activo


func cerca(nodo: Node3D) -> bool:
	for a in actores:
		if a.nodo == nodo:
			return a.cerca
	return true


## Prende todo (el recorrido del precalentado tiene que ver lo que hay) o vuelve a decidir por distancia.
func forzar(valor: bool) -> void:
	forzado = valor
	barrer()


func _process(dt: float) -> void:
	_t -= dt
	if _t > 0.0:
		return
	_t = PASO
	barrer()


func barrer() -> void:
	var p := _punto()
	for s: Sector in sectores.values():
		_evaluar_sector(s, p)
	for i in range(actores.size() - 1, -1, -1):
		if not is_instance_valid(actores[i].nodo):
			actores.remove_at(i)
			continue
		_evaluar_actor(actores[i], p)


## Dónde mira el jugador: la cámara que dibuja (en las charlas y la portada puede no ser la de Nico).
func _punto() -> Vector3:
	if j == null:
		return Vector3.ZERO
	var cam: Camera3D = j.vista.get_camera_3d()
	if cam and cam.is_inside_tree():
		return cam.global_position
	return j.nico.global_position if j.nico.is_inside_tree() else Vector3.ZERO


func _distancia(zona: Rect2, p: Vector3) -> float:
	var x := clampf(p.x, zona.position.x, zona.end.x)
	var z := clampf(p.z, zona.position.y, zona.end.y)
	return Vector2(p.x - x, p.z - z).length()


func _evaluar_sector(s: Sector, p: Vector3) -> void:
	var d := _distancia(s.zona, p)
	if not s.armado and (forzado or d <= s.margen + ADELANTO):
		_armar(s)
	var prender := forzado or d <= (s.margen + (HISTERESIS if s.activo else 0.0))
	if prender == s.activo:
		return
	s.activo = prender
	s.raiz.visible = prender
	s.raiz.process_mode = Node.PROCESS_MODE_INHERIT if prender else Node.PROCESS_MODE_DISABLED
	cambios += 1


func _armar(s: Sector) -> void:
	s.armado = true
	if s.armar.is_valid():
		s.armar.call(s.raiz)
	s.armar = Callable()


func _evaluar_actor(a: Seguido, p: Vector3) -> void:
	var d := a.nodo.global_position.distance_to(p) if a.nodo.is_inside_tree() else INF
	var prender := forzado or d <= a.radio + (HISTERESIS if a.cerca else 0.0)
	if prender == a.cerca:
		return
	a.cerca = prender
	a.nodo.process_mode = a.modo if prender else Node.PROCESS_MODE_DISABLED
	cambios += 1
	if a.al_cambiar.is_valid():
		a.al_cambiar.call(prender)


## El recorrido del precalentado: cada mirador con cada ánimo de luz, detrás de la pantalla de carga de
## Empezar y Continuar. Lo llama desvio.preparar_entrada con su cámara previa. Deja todo como estaba.
func recorrer(previa: Camera3D, carga, desde: float, hasta: float) -> void:
	if j.desvio.luz == null or j.desvio.luz.sol == null:
		return
	armar_pendientes()
	forzar(true)
	var luz = j.desvio.luz
	var clima = j.clima
	var antes := {
		"sol": luz.sol.visible,
		"alumbrado": luz._alumbrado,
		"lluvia": clima.intensidad,
		"giro": clima._rayo.rotation,
		"far": previa.far,
		"fov": previa.fov,
		"corriente": j.corriente.estado,
	}
	previa.fov = 90.0
	# El faro de la bici va con la cámara, a la altura del manubrio, como cuando Nico pedalea.
	var faro: SpotLight3D = j.paseo.bici.luz.duplicate()
	previa.add_child(faro)
	faro.position = Vector3(0, -.6, -.3)
	faro.rotation = Vector3(-.155, 0, 0)
	clima._rayo.rotation = Vector3(-.85, .55, 0.)
	var lista: Array = miradores.values()
	var total := ANIMOS.size() * lista.size() * GIROS.size()
	var t0 := Time.get_ticks_msec()
	peor_recorrido = 0
	var hecho := 0
	for animo: Array in ANIMOS:
		luz.sol.visible = animo[0]
		luz._luces(1.0 if animo[1] else 0.0)
		faro.visible = animo[2]
		clima.intensidad = 1.0 if animo[1] else antes.lluvia
		clima._pintar()
		clima.calentar_rayo(animo[3])
		j.corriente.reponer({"corriente": animo[4]})
		for m: Array in lista:
			for giro: float in GIROS:
				var rumbo: Vector3 = (m[1] - m[0]).rotated(Vector3.UP, giro)
				previa.look_at_from_position(m[0], m[0] + rumbo)
				# El primer mirador (el playón y la tienda) compila casi todo junto con cada ánimo: se abre por
				# distancias (ESCALONES) para que ningún cuadro de la carga deje la ventana sin responder.
				if m == lista[0]:
					for distancia: float in ESCALONES:
						previa.far = minf(distancia, antes.far)
						var t2 := Time.get_ticks_msec()
						await _cuadro()
						peor_recorrido = maxi(peor_recorrido, Time.get_ticks_msec() - t2)
					previa.far = antes.far
				hecho += 1
				if carga:
					carga.avance(lerpf(desde, hasta, float(hecho) / total))
				var t1 := Time.get_ticks_msec()
				await _cuadro()
				peor_recorrido = maxi(peor_recorrido, Time.get_ticks_msec() - t1)
	j.corriente.reponer({"corriente": antes.corriente})
	clima.calentar_rayo(false)
	clima._rayo.rotation = antes.giro
	clima.intensidad = antes.lluvia
	clima._pintar()
	luz._luces(antes.alumbrado)
	luz.sol.visible = antes.sol
	faro.free()
	previa.far = antes.far
	previa.fov = antes.fov
	forzar(false)
	ultimo_recorrido = Time.get_ticks_msec() - t0
