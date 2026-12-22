extends Node
## Cercanía: lo que está lejos de la cámara no gasta, y lo que se va a ver ya está compilado.
## Vive en turno.gd como `j.cercania`. Las reglas para quien agrega contenido están en docs/Rendimiento.md.
##
##   var raiz: Node3D = j.cercania.sector("feria", Rect2(40, 50, 20, 12))   # armar adentro de raiz
##   j.cercania.diferir("granja", Rect2(70, 10, 30, 20), _armar_granja)     # se arma al acercarse o al Empezar
##   j.cercania.actor(caballo, 45.0)                                        # sin proceso ni física lejos
##   j.cercania.mirador("granja", Vector3(68, 1.6, 8), Vector3(80, 1.2, 18)) # el precalentado pasa por acá
##   j.cercania.mirador("fondo_boca", desde, hacia, "afuera")                # y también con el apagón y los focos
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
	# Desde la caja hacia el salón: ningún otro mira el shop desde adentro, y es donde más compila el apagón.
	"caja": [Vector3(-.16, 1.6, 3.72), Vector3(-.5, 1.27, 2.5)],
}
## En qué zona está cada mirador, para los ánimos que no hace falta ver desde todos lados: «adentro» y
## «afuera» son la estación (donde llegan el corte y el apagón); «afuera» es además donde la linterna de
## Julián proyecta sombra (el playón, el depósito y el fondo; adentro del salón no: BASE.md §5). Lo que no
## figura es «pueblo»: el sábado Nico no sale del cerco.
const ZONAS := {
	"playon": "afuera",
	"ruta_este": "afuera",
	"ruta_oeste": "afuera",
	"gomeria": "afuera",
	"gomeria_adentro": "adentro",
	"deposito": "afuera",
	"caja": "adentro",
}
## Ánimos de luz del recorrido. Seis columnas de luces: [sol, alumbrado, faro de la bici, rayo, foco de
## mano, foco de mano con sombra]; después, la corriente, en qué miradores se mira («todos», «estacion» o
## «afuera») y en la carga de qué día (-1: en toda carga de Empezar y Continuar).
## Compatibility compila un programa por material y por combinación de luces la primera vez que se dibuja:
## la noche en bici por el pueblo, el primer relámpago lejos de la estación y la siesta lejos de los faroles
## congelaban 50-280 ms (mucho más en las placas de Windows que compilan lento). El atardecer (sol y
## alumbrado a la vez) y el corte del jueves (la estación a oscuras con el pueblo prendido) congelaban
## 140-380 ms al entrar al tramo.
## Lo que midió la línea de base (docs/auditorias/4.0/BASE.md §3 y §4): «alumbrado y foco» ya lo cubre el
## faro; el apagón solo, el apagón con un foco y cualquier cosa con el foco con sombra compilan aparte. Los
## de las linternas en el apagón son del sábado y se recorren en su carga de día, detrás de la placa:
## Empezar no los paga. El apagón sin linternas sí va en toda carga: son unos veinte cuadros y es lo que
## compilaría cualquier salto directo al sábado (el panel F1, las mediciones): 65 ms medidos al entrar.
const ANIMOS := [
	[true, false, false, false, false, false, "red", "todos", -1],
	[true, true, false, false, false, false, "red", "todos", -1],
	[false, true, true, false, false, false, "red", "todos", -1],
	[false, true, false, false, false, false, "red", "todos", -1],
	[false, true, true, true, false, false, "red", "todos", -1],
	# El corte del jueves, con la emergencia de la caja: solo y con la luz del Nokio.
	[false, true, false, false, false, false, "corte", "estacion", -1],
	[false, true, false, false, true, false, "corte", "estacion", -1],
	# Al buscar a Chiquito ya se apagó el sol. Quedan el farol y la luz del local.
	[false, true, false, false, false, false, "red", "tranquera", 1],
	# El apagón del sábado: sin nada (en toda carga), con la linterna de Nico, con la de Julián y con las dos.
	[false, false, false, false, false, false, "apagon", "estacion", -1],
	[false, false, false, false, true, false, "apagon", "estacion", 4],
	[false, false, false, false, false, true, "apagon", "afuera", 4],
	[false, false, false, false, true, true, "apagon", "afuera", 4],
]
## Lo de adentro del edificio y de la gomería (lo suelto, la mercadería, el mostrador, el mate, los muebles)
## no se ve desde el fondo ni desde el pueblo: los dos abren al norte y atrás son pared ciega. Con la cámara al sur
## de SUR_OCULTA deja de dibujarse y vuelve al acercarse a SUR_MUESTRA. Desde el claro, mirando hacia la
## estación, eran 1200 llamadas de dibujo de cosas que tapa una pared.
const SUR_OCULTA := 24.0
const SUR_MUESTRA := 20.0
const LEJOS_SUELTO := 25.0
const CAPAS_GUARDADAS := &"cercania_capas"
## Miradores que se abren por distancias (ESCALONES) antes de la vista completa: los que más compilan.
const ABRIR := ["playon", "caja"]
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
var zonas := ZONAS.duplicate()
## Días cuyos ánimos propios ya se recorrieron en esta sesión.
var dias_hechos := {}
## Mientras está prendido (el recorrido del precalentado) todo queda activo.
var forzado := false
## Sectores y actores que cambiaron de estado: lo leen las pruebas y el panel F1.
var cambios := 0
## Milisegundos que tardó el último recorrido del precalentado y su cuadro más largo (los informa la medición).
var ultimo_recorrido := 0
var peor_recorrido := 0
var _t := 0.0
## El interior de la estación está sin dibujar (la cámara anda por el fondo) y las mallas que se apagaron.
var sin_interior := false
var _apagadas: Array = []


func montar(juego):
	j = juego
	name = "cercania"
	# La carga de día: lo propio del día que empieza se recorre detrás de su placa.
	j.desvio.dia_abierto.connect(_dia_abierto)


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


## Un punto de vista más para el precalentado de Empezar y Continuar. `zona` dice con qué ánimos se mira:
## "pueblo" (los de siempre), "adentro" (además el corte y el apagón) o "afuera" (además, la linterna con
## sombra). Ver ZONAS.
func mirador(id: String, desde: Vector3, hacia: Vector3, zona := "pueblo") -> void:
	miradores[id] = [desde, hacia]
	if zona == "pueblo":
		zonas.erase(id)
	else:
		zonas[id] = zona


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
	# Lo de adentro del shop se oculta entero cuando Nico anda lejos (afueras._ocultar_interior, que mira a
	# Nico y no a la cámara): si la carga lo agarra así (Continuar desde el tajamar, Empezar después de
	# Explorar el pueblo), el recorrido no lo dibujaría y sus sombreadores compilarían al volver. Al
	# terminar no hace falta reponerlo: afueras lo vuelve a decidir en su próximo cuadro.
	if valor and j.afueras and j.afueras._lejos:
		j.afueras._ocultar_interior(false)
	barrer()


func _process(dt: float) -> void:
	_t -= dt
	if _t > 0.0:
		return
	_t = PASO
	barrer()


func barrer() -> void:
	var p := _punto()
	_evaluar_interior(p)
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


## Bajo el techo del shop, del depósito, del baño o de la gomería.
func _bajo_techo(p: Vector3) -> bool:
	return (
		(absf(p.x) < 5.6 and p.z > -4.6 and p.z < 5.6)
		or (p.x >= 5.0 and p.x < 9.0 and p.z > -.5 and p.z < 5.6)
		or (p.x > 9.0 and p.x < 12.2 and p.z > -4.2 and p.z < -.8)
		or _en_gomeria(p)
	)


## Adentro de la gomería, sin sus paredes: su frente da al playón y de atrás es un paño ciego.
func _en_gomeria(p: Vector3) -> bool:
	if j.get("gomeria") == null:
		return false
	var en_local: Vector3 = p - j.gomeria.CENTRO
	return absf(en_local.x) < 3.0 and absf(en_local.z) < 2.2


## No toca `visible`, que es de cada sistema: apaga las capas de dibujo de cada malla y después las devuelve.
## Lo que Nico lleva en la mano o dejó afuera no está bajo techo y sigue a la vista.
func _evaluar_interior(p: Vector3) -> void:
	var ocultar := not forzado and (p.z > SUR_OCULTA or (sin_interior and p.z > SUR_MUESTRA))
	if ocultar == sin_interior:
		return
	sin_interior = ocultar
	if not ocultar:
		for malla in _apagadas:
			if is_instance_valid(malla) and malla.has_meta(CAPAS_GUARDADAS):
				malla.layers = malla.get_meta(CAPAS_GUARDADAS)
				malla.remove_meta(CAPAS_GUARDADAS)
		_apagadas.clear()
		return
	for nombre in ["objetos", "local", "tareas", "mostrador", "mate", "gomeria"]:
		var raiz = j.get(nombre)
		if not raiz is Node:
			continue
		# Lo suelto y la mercadería son cosas de un palmo: a más de LEJOS_SUELTO tampoco se ven afuera.
		var chico: bool = nombre in ["objetos", "tareas"]
		for hijo in raiz.get_children():
			if not hijo is Node3D or not hijo.is_inside_tree() or hijo == j.objetos.mano:
				continue
			var donde: Vector3 = hijo.global_position
			var lejos: bool = chico and Vector2(donde.x - p.x, donde.z - p.z).length() > LEJOS_SUELTO
			if lejos or _bajo_techo(donde):
				_apagar(hijo)


func _apagar(n: Node) -> void:
	if n is GeometryInstance3D and n.layers != 0:
		n.set_meta(CAPAS_GUARDADAS, n.layers)
		n.layers = 0
		_apagadas.append(n)
	for hijo in n.get_children():
		_apagar(hijo)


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


## Los ánimos que tocan en una carga: los de siempre y, con `dia` >= 0, los propios de ese día. Con
## `solo_del_dia`, nada más que los propios. Los de foco con sombra sólo existen si la calidad tiene sombras.
func animos(dia: int, solo_del_dia := false) -> Array:
	var sombras: bool = j.clima._rayo != null and j.clima._rayo.shadow_enabled
	var lista := []
	for animo: Array in ANIMOS:
		if animo[8] != dia and (solo_del_dia or animo[8] != -1):
			continue
		if (animo[5] or animo[7] == "tranquera") and not sombras:
			continue
		lista.append(animo)
	return lista


## Los miradores desde los que se mira un ánimo: [id, [desde, hacia]].
func miradores_de(animo: Array) -> Array:
	if animo[7] == "tranquera":
		return [["tranquera", [Vector3(6.2, 1.69, 8.4), Vector3(6.0, .9, 10.1)]]]
	var lista := []
	for id in miradores:
		var zona: String = zonas.get(id, "pueblo")
		if animo[7] == "todos" or zona == animo[7] or (animo[7] == "estacion" and zona != "pueblo"):
			lista.append([id, miradores[id]])
	return lista


## El recorrido del precalentado: cada mirador con cada ánimo de luz, detrás de la pantalla de carga de
## Empezar y Continuar. Lo llama el director (preparar_entrada) con su cámara previa. Deja todo como estaba.
func recorrer(previa: Camera3D, carga, desde: float, hasta: float) -> void:
	if j.desvio.luz == null or j.desvio.luz.sol == null:
		return
	var dia: int = j.desvio.dia if j.desvio.activo else -1
	await _recorrer(previa, carga, desde, hasta, animos(dia), Callable())
	dias_hechos[dia] = true


## La carga de día: los ánimos propios del día `n`, con una cámara propia.
## En el juego corre sola detrás de la placa del día (la marca `carga_dia` del árbol sigue puesta) y se
## corta si la placa se va antes. Devuelve true si los recorrió todos.
func recorrer_dia(n: int, detras_de_la_placa := false) -> bool:
	var lista := animos(n, true) if n >= 0 else []
	if lista.is_empty() or dias_hechos.has(n) or j.desvio.luz == null or j.desvio.luz.sol == null:
		return false
	var original: Camera3D = j.vista.get_camera_3d()
	if original == null:
		return false
	var seguir := Callable()
	if detras_de_la_placa:
		seguir = _sostener
		# La placa todavía está apareciendo: se espera a que tape (o a que se vaya).
		for n_cuadro in 240:
			await _cuadro()
			if j.ui.modo != "corte" or _tapado():
				break
		if not _tapado():
			return false
	var previa := Camera3D.new()
	j.mundo.add_child(previa)
	previa.global_transform = original.global_transform
	previa.far = original.far
	previa.make_current()
	var entero: bool = await _recorrer(previa, null, 0.0, 1.0, lista, seguir)
	if is_instance_valid(original) and original.is_inside_tree():
		original.make_current()
	previa.queue_free()
	barrer()
	if entero:
		dias_hechos[n] = true
	return entero


func _dia_abierto(n: int) -> void:
	# Sin ventana no hay nada que compilar: las pruebas lo piden a mano si lo quieren ver.
	if DisplayServer.get_name() != "headless":
		recorrer_dia(n, true)


## La placa del día tapa toda la pantalla: lo que haga la cámara detrás no se ve.
func _tapado() -> bool:
	if j.ui.modo != "corte":
		return false
	return (is_instance_valid(j.ui.base) and j.ui.base.modulate.a > .99) or j.direccion.velo.color.a > .99


## Mientras dura el recorrido la placa no se va sola (si quien juega la pasa, se corta: devuelve false).
func _sostener() -> bool:
	if not _tapado():
		return false
	j.desvio.cartel = maxf(j.desvio.cartel, 1.0)
	return true


## `seguir` (opcional) se consulta en cada cuadro: si devuelve false, el recorrido se corta y repone todo.
func _recorrer(previa: Camera3D, carga, desde: float, hasta: float, lista: Array, seguir: Callable) -> bool:
	armar_pendientes()
	forzar(true)
	var luz = j.desvio.luz
	var clima = j.clima
	var antes := {
		"sol": luz.sol.visible,
		"alumbrado": luz._pedido,
		"lluvia": clima.intensidad,
		"giro": clima._rayo.rotation,
		"far": previa.far,
		"fov": previa.fov,
		"corriente": j.corriente.estado,
		"procesa": luz.is_processing(),
	}
	# Detrás de la placa de un día el mundo sigue andando: la luz por aspecto no repinta mientras tanto.
	luz.set_process(false)
	# El faro de la bici va con la cámara, a la altura del manubrio, como cuando Nico pedalea.
	var faro: SpotLight3D = j.paseo.bici.luz.duplicate()
	previa.add_child(faro)
	faro.position = Vector3(0, -.6, -.3)
	faro.rotation = Vector3(-.155, 0, 0)
	# Los dos focos de mano, como los midió la línea de base: el de Nico en la mano (sin sombra) y el de
	# Julián a un costado, cruzando lo que mira Nico (con sombra).
	var foco := _foco(previa, Vector3(.25, -.3, -.2), 14.0, 20.0, 3.4, false)
	var sombra := _foco(previa, Vector3(2.6, -.4, -.6), 11.0, 16.0, 4.2, true)
	sombra.rotation.y = .42
	# Y el de Julián de lejos, sin sombra, alumbrando hacia Nico, con su lente, su halo y su haz: cruza la
	# ruta hacia el salón antes de entrar (sab_apagon/cruza). Precalentados en la carga, igual compilaban
	# 13 ms cada uno la primera vez que se veían con la luz del apagón.
	var lejano: SpotLight3D
	if j.get("persecucion") and j.persecucion.get("foco"):
		lejano = j.persecucion.foco.duplicate()
		lejano.visible = false
		previa.add_child(lejano)
		lejano.position = Vector3(.8, -.5, -11.0)
	else:
		lejano = _foco(previa, Vector3(.8, -.5, -11.0), 11.0, 16.0, 4.2, false)
	lejano.rotation = Vector3(-.08, PI, 0)
	clima._rayo.rotation = Vector3(-.85, .55, 0.)
	var total := 0
	for animo: Array in lista:
		total += miradores_de(animo).size() * GIROS.size()
	var t0 := Time.get_ticks_msec()
	peor_recorrido = 0
	var hecho := 0
	var entero := true
	for animo: Array in lista:
		# En la tranquera las lámparas de muestra pegadas a la cámara cambian
		# la combinación de luces de las aves y el monte. Dibujar como Nico.
		var tranquera: bool = animo[7] == "tranquera"
		previa.fov = j.nico.cam.fov if tranquera else 90.0
		j.verde.suspender_muestras(tranquera)
		# La corriente primero: el alumbrado del pueblo depende de ella. Se viste, no se cambia: ni los
		# datos de la partida ni quien escucha `cambio` se enteran.
		j.corriente.vestir(animo[6])
		luz.sol.visible = animo[0]
		# Con el perfil de una sola sombra a la vez, cada ánimo se dibuja con las sombras que va a tener
		# en el juego: si no, la noche con el foco de la caja proyectando compilaría recién al caer el sol.
		j.repartir_sombras()
		luz._luces(1.0 if animo[1] else 0.0)
		faro.visible = animo[2]
		foco.visible = animo[4]
		lejano.visible = animo[4] and animo[6] == "apagon"
		sombra.visible = animo[5]
		clima.intensidad = 1.0 if animo[1] else antes.lluvia
		clima._pintar()
		clima.calentar_rayo(animo[3])
		for m: Array in miradores_de(animo):
			for giro: float in GIROS:
				var rumbo: Vector3 = (m[1][1] - m[1][0]).rotated(Vector3.UP, giro)
				previa.look_at_from_position(m[1][0], m[1][0] + rumbo)
				# Los miradores que más compilan (el playón con la tienda, el salón desde la caja) se abren
				# por distancias (ESCALONES) para que ningún cuadro de la carga deje la ventana sin responder.
				if m[0] in ABRIR:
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
				if seguir.is_valid() and not seguir.call():
					entero = false
					break
			if not entero:
				break
		if not entero:
			break
	j.verde.suspender_muestras(false)
	j.corriente.vestir(antes.corriente)
	clima.calentar_rayo(false)
	clima._rayo.rotation = antes.giro
	clima.intensidad = antes.lluvia
	clima._pintar()
	luz._luces(antes.alumbrado if antes.alumbrado >= 0. else 1.0)
	luz.sol.visible = antes.sol
	j.repartir_sombras()
	luz.set_process(antes.procesa)
	faro.free()
	foco.free()
	lejano.free()
	sombra.free()
	previa.far = antes.far
	previa.fov = antes.fov
	forzar(false)
	ultimo_recorrido = Time.get_ticks_msec() - t0
	return entero


## El precalentado de Explorar: ese modo no pasa por el director ni por sus ánimos, y el primer relámpago
## compilaba en pleno paseo (150 a 230 ms medidos, en cualquier vista). Con el rayo prendido a cero, mira
## desde cada mirador detrás de la pantalla de carga, con la luz que haya a esa hora.
func recorrer_rayo(carga, desde := .82, hasta := .995) -> void:
	var original: Camera3D = j.vista.get_camera_3d()
	if original == null or j.clima._rayo == null or DisplayServer.get_name() == "headless":
		return
	armar_pendientes()
	forzar(true)
	var previa := Camera3D.new()
	j.mundo.add_child(previa)
	previa.far = original.far
	previa.fov = 90.0
	previa.make_current()
	var giro_antes: Vector3 = j.clima._rayo.rotation
	j.clima._rayo.rotation = Vector3(-.85, .55, 0.)
	j.clima.calentar_rayo(true)
	var t0 := Time.get_ticks_msec()
	peor_recorrido = 0
	var hecho := 0
	var total := miradores.size() * GIROS.size()
	for id in miradores:
		for giro: float in GIROS:
			var rumbo: Vector3 = (miradores[id][1] - miradores[id][0]).rotated(Vector3.UP, giro)
			previa.look_at_from_position(miradores[id][0], miradores[id][0] + rumbo)
			if id in ABRIR:
				for distancia: float in ESCALONES:
					previa.far = minf(distancia, original.far)
					await _cuadro()
				previa.far = original.far
			hecho += 1
			if carga:
				carga.avance(lerpf(desde, hasta, float(hecho) / total))
			var t1 := Time.get_ticks_msec()
			await _cuadro()
			peor_recorrido = maxi(peor_recorrido, Time.get_ticks_msec() - t1)
	j.clima.calentar_rayo(false)
	j.clima._rayo.rotation = giro_antes
	if is_instance_valid(original) and original.is_inside_tree():
		original.make_current()
	previa.queue_free()
	forzar(false)
	ultimo_recorrido = Time.get_ticks_msec() - t0


func _foco(
	previa: Camera3D, pos: Vector3, alcance: float, angulo: float, energia: float, con_sombra: bool
) -> SpotLight3D:
	var l := SpotLight3D.new()
	l.spot_range = alcance
	l.spot_angle = angulo
	l.light_energy = energia
	l.light_color = Color("#fff1d0")
	l.shadow_enabled = con_sombra
	l.visible = false
	previa.add_child(l)
	l.position = pos
	return l
