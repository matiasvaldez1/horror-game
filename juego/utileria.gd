extends Node3D
const Local = preload("res://interior.gd")
const Gomeria = preload("res://gomeria.gd")
const USO_GONDOLA := Local.FRENTE_GONDOLA + .02
const Copy = preload("res://copy.gd")
## Utilería: lo que parece que se puede usar y no es de la lista, del mate, del mostrador ni de la historia.
## Cada cosa tiene un área `ut_*` con su prompt (verbo + objeto). Al usarla hace algo de verdad cuando es
## barato (las teclas de luz, la canilla del baño, la cadena, el café de la máquina) y, si no, Nico dice
## por qué no. Los textos están en copy/textos.md, sección Utilería.

## Utilería de misión: lo que usan los días y no es decorado. La llave del gancho (`llave`, `llave_en`), la
## tecla del salón, las puertas con llave y las trancas que se trabajan sosteniendo la tecla de usar
## (`trancar`, `habilitar`, `trabajar`, señales `tranca_ruido` y `tranca_abierta`), el vidrio bajo de la
## puerta del frente (`vidrio_bajo`), los armarios del depósito, las pilas, la lona y el cartel caballete.
## Todo vuelve a su lugar con `reiniciar_mision()` (lo llama tareas.reiniciar al abrir cada día).

## Cada vez que una tranca hace ruido mientras se la trabaja (lo oye quien persigue) y cuando se abre.
signal tranca_ruido(id: String, pos: Vector3)
signal tranca_abierta(id: String)
## La llave cambió de lugar: "gancho" o "nico".
signal llave_movida(donde: String)
## Lo que se usa en un paso del guion y nadie más atendió (las pilas, la cinta del armario…).
signal usada(id: String)

## Matafuego y botiquín, en la pared del depósito que da a la salida, entre la estantería y la puerta.
const EXTINTOR := Vector3(8.39, .55, .87)
const BOTIQUIN := Vector3(8.44, 1.55, .87)
## Trancas: id de la acción → puerta de edificio.trancas, segundos sosteniendo, sonido y cada cuánto suena.
const TRANCAS := {
	"deposito_cerradura": {"puerta": "deposito", "segundos": 6.0, "sonido": "cerradura_dura", "cada": 1.9},
	"servicio_pasador": {"puerta": "servicio", "segundos": 8.0, "sonido": "candado", "cada": 1.3},
}
## Lo que atiende usar() sin ser un área `ut_`.
const MISION := [
	"gancho",
	"pilas",
	"armario1",
	"armario2",
	"armario_nico",
	"bano_llave",
	"deposito_cerradura",
	"servicio_pasador",
	"vidrio_bajo",
	"gotera",
	"lona",
	"caballete",
	"volante"
]
## Teléfono público de la estación, afuera, en la pared oeste del shop cerca de la esquina del frente (el
## amarillo es el del pueblo, en la cantera). Pie del aparato contra el revoque; el frente mira al oeste.
const TELEFONO := Vector3(-5.085, 0, -2.85)
## Lo que solo se mira o se prueba: id → [posición, tamaño]. Los que se repiten llevan varias áreas.
const COSAS := {
	"ut_gondola":
	[
		[Vector3(USO_GONDOLA, .75, .392), Vector3(.06, 1.3, .7)],
		[Vector3(USO_GONDOLA, .75, -1.401), Vector3(.06, 1.3, .7)]
	],
	"ut_freezer": [[Vector3(4.286, 1.13, -1.997), Vector3(1.2, .06, 2.45)]],
	"ut_arbolitos": [[Vector3(1.48, 1.47, 2.05), Vector3(.1, .22, .42)]],
	"ut_golosinas": [[Vector3(.16, 1.155, 2.07), Vector3(.64, .08, .27)]],
	# Solo el último paño: la hoja del frente se guarda detrás del de la izquierda y el primero de la derecha
	# tiene la ventanilla.
	"ut_vidriera": [[Vector3(3.575, 1.44, -4), Vector3(2.85, 1.9, .3)]],
	"ut_cajas": [[Vector3(6.8, 1.1, 4.17), Vector3(2.9, 1.9, .06)]],
	"ut_extintor": [[EXTINTOR + Vector3(-.02, .1, 0), Vector3(.24, .7, .24)]],
	"ut_botiquin": [[BOTIQUIN + Vector3(-.05, 0, 0), Vector3(.14, .34, .42)]],
	"ut_inodoro":
	[[Vector3(9.94, .5, -3.34), Vector3(.64, .22, .64)], [Vector3(9.94, .87, -3.64), Vector3(.51, .34, .08)]],
	"ut_portarrollo": [[Vector3(10.31, 1.15, -3.76), Vector3(.2, .2, .16)]],
	"ut_cartel_bano": [[Vector3(11.85, 1.42, -2.4), Vector3(.1, .6, .45)]],
}
## Gomería: coordenadas locales al centro del galpón (gomeria.CENTRO), que no está girado.
const GOMERIA := {
	"ut_gom_radio": [Vector3(3.02, .86, -.1), Vector3(.2, .26, .36)],
	"ut_gom_mate": [Vector3(2.98, .84, .66), Vector3(.14, .16, .14)],
	"ut_gom_velador": [Vector3(3.0, 1.03, .32), Vector3(.22, .14, .22)],
	"ut_gom_batea": [Gomeria.BATEA + Vector3.UP * .42, Vector3(.72, .12, .72)],
	"ut_gom_herramientas": [Vector3(.6, 1.92, 2.33), Vector3(1.8, 1.0, .1)],
	"ut_gom_pizarra": [Vector3(-1.2, 2.1, 2.33), Vector3(1.2, .8, .08)],
}
const TECLAS := {
	"bano": [Vector3(10.18, 1.25, -1.085), 0.0],
	"deposito": [Vector3(5.085, 1.3, 1.29), -PI / 2],
	# Los tubos del salón: en la pared de atrás de la caja, al lado del gancho de la llave.
	"shop": [Vector3(.68, 1.34, 4.915), 0.0],
}
## El vasito sale sobre la bandeja de la máquina de café (interior.gd en_cafetera).
const VASO := Vector3(4.498, 1.0305, .72)
## La caja sólida de la F-100 parada de tareas.gd (coordenadas de la camioneta, centrada a .85 del piso).
const CAMIONETA_CAJA := Vector3(4.9, 1.7, 1.8)
## Prompt y lo que dice Nico (copy/textos.md, sección Utilería). Lo que tiene varias respuestas las lleva
## en orden: la vidriera desde adentro y desde afuera, cada cajón, las veces que golpea una casa.
var TEXTOS := {
	"ut_gondola": [Copy.t("utileria.gondola.accion"), Copy.t("utileria.gondola")],
	"ut_freezer": [Copy.t("utileria.freezer.accion"), Copy.t("utileria.freezer")],
	"ut_arbolitos": [Copy.t("utileria.arbolitos.accion"), Copy.t("utileria.arbolitos")],
	"ut_golosinas": [Copy.t("utileria.golosinas.accion"), Copy.t("utileria.golosinas")],
	"ut_vidriera":
	[Copy.t("utileria.vidriera.accion"), Copy.t("utileria.vidriera.adentro"), Copy.t("utileria.vidriera.afuera")],
	"ut_cajas": [Copy.t("utileria.cajas.accion"), Copy.t("utileria.cajas")],
	"ut_extintor": [Copy.t("utileria.extintor.accion"), Copy.t("utileria.extintor")],
	"ut_botiquin": [Copy.t("utileria.botiquin.accion"), Copy.t("utileria.botiquin")],
	"ut_inodoro": [Copy.t("utileria.inodoro.accion"), Copy.t("utileria.inodoro"), Copy.t("utileria.inodoro.cargando")],
	"ut_portarrollo": [Copy.t("utileria.portarrollo.accion"), Copy.t("utileria.portarrollo")],
	"ut_cartel_bano": [Copy.t("utileria.cartel_bano.accion"), Copy.t("utileria.cartel_bano")],
	"ut_telefono": [Copy.t("utileria.telefono.accion"), Copy.t("utileria.telefono"), Copy.t("utileria.telefono.otra")],
	"ut_gom_radio": [Copy.t("utileria.gom_radio.accion"), Copy.t("utileria.gom_radio")],
	"ut_gom_mate": [Copy.t("utileria.gom_mate.accion"), Copy.t("utileria.gom_mate")],
	"ut_gom_velador": [Copy.t("utileria.gom_velador.accion"), Copy.t("utileria.gom_velador")],
	"ut_gom_batea": [Copy.t("utileria.gom_batea.accion"), Copy.t("utileria.gom_batea")],
	"ut_gom_herramientas": [Copy.t("utileria.gom_herramientas.accion"), Copy.t("utileria.gom_herramientas")],
	"ut_gom_pizarra": [Copy.t("utileria.gom_pizarra.accion"), Copy.t("utileria.gom_pizarra")],
	"ut_cajon":
	[
		Copy.t("utileria.cajon.accion"),
		Copy.t("utileria.cajon.vales"),
		Copy.t("utileria.cajon.facturas"),
		Copy.t("utileria.cajon.pilas"),
		Copy.t("utileria.cajon.biromes"),
		Copy.t("utileria.cajon.vacio"),
		Copy.t("utileria.cajon.llave"),
	],
	"ut_luz_bano": [Copy.t("utileria.luz.apagar"), Copy.t("utileria.luz_bano.apagada")],
	"ut_luz_deposito": [Copy.t("utileria.luz.apagar"), Copy.t("utileria.luz_deposito.apagada")],
	"ut_luz_shop": [Copy.t("utileria.luz.apagar"), Copy.t("utileria.luz_shop.apagada")],
	"ut_camioneta": [Copy.t("utileria.camioneta.accion"), Copy.t("utileria.camioneta")],
	"ut_casa":
	[
		Copy.t("utileria.casa.accion"),
		Copy.t("utileria.casa.primera"),
		Copy.t("utileria.casa.segunda"),
		Copy.t("utileria.casa.otra"),
	],
	"ut_capilla": [Copy.t("utileria.capilla.accion"), Copy.t("utileria.capilla")],
	"ut_almacen": [Copy.t("utileria.almacen.accion"), Copy.t("utileria.almacen")],
}
var j
var g
var areas := {}
var luces := {}
var canilla := "gotea"
var vaso: RigidBody3D
var vaso_lleno := false
var _sorbos := 0
var _cafe: MeshInstance3D
var _chorro: AudioStreamPlayer3D
var _cadena_t := -INF
var _usos := {}
var _camioneta: Area3D
var _camioneta_cuerpo: StaticBody3D
## La llave del baño y del depósito, con su tabla: "gancho" o "nico".
var llave := "gancho"
## Estado de cada tranca: {"puesta", "avance" (segundos trabajados), "habilitada", "t" (hasta el próximo ruido)}.
var trancas := {}
## La tranca que Nico está trabajando ("" si ninguna) y, para las pruebas, la tecla sostenida a mano.
var trabajando := ""
var sosten_forzado := false
var _gotera: AudioStreamPlayer3D
var _area_gancho: Area3D


func build(juego):
	j = juego
	g = j.g
	for id in COSAS:
		for datos in COSAS[id]:
			_area(self, id, datos[0], datos[1])
	for id in GOMERIA:
		var datos: Array = GOMERIA[id]
		_area(self, id, j.gomeria.CENTRO + datos[0], datos[1])
	# Cajones del mostrador, del lado de Nico (interior.gd CAJONES y cajon_x): cada uno con lo suyo.
	for n in j.local.CAJONES:
		var a := _area(self, "ut_cajon", Vector3(j.local.cajon_x(n), .55, 2.965), Vector3(.7, .62, .08))
		a.set_meta("n", n)
	_extintor()
	_botiquin()
	_telefono()
	for cuarto in TECLAS:
		_tecla(cuarto)
		# Cada cuarto se anota en la corriente: cuando cambia, el tubo queda como diga su tecla.
		j.corriente.registrar(cuarto, func(_hay: bool): luz(cuarto, luces[cuarto].prendida))
	_camioneta = _area(j.tareas.camioneta, "ut_camioneta", Vector3(0, .9, 0), Vector3(5.0, 1.3, 1.85))
	_camioneta.collision_layer = 0
	# La F-100 parada es sólida: Nico la rodea, no la atraviesa.
	_camioneta_cuerpo = StaticBody3D.new()
	_camioneta_cuerpo.collision_layer = 0
	j.tareas.camioneta.add_child(_camioneta_cuerpo)
	_camioneta_cuerpo.position = Vector3(0, .85, 0)
	g.shape(_camioneta_cuerpo, CAMIONETA_CAJA)
	_chorro = j.sonido.bucle("canilla_chorro", self, -13.0, 1.6)
	_chorro.position = Vector3(9.54, .94, -1.32)
	_gotera = j.sonido.bucle("gotera", self, -9.0, 1.8)
	_gotera.position = j.edificio.GOTERA + Vector3.UP * .1
	for id in TRANCAS:
		trancas[id] = {"puesta": false, "avance": 0.0, "habilitada": true, "t": 0.0}
	for a in get_tree().get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == "gancho":
			_area_gancho = a
	# Las puertas se mueven desde turno.gd: lo que depende de ellas se pone al día cuando cambian.
	j.edificio.puerta_movida.connect(func(_id: String): _prompts())
	g.fundir(self)
	# Las trancas corren en el reloj único: una prueba las ve avanzar igual que el juego.
	j.registrar(self, 5)
	reiniciar_mision()


func _area(padre: Node3D, id: String, pos: Vector3, tam: Vector3) -> Area3D:
	var a: Area3D = g.action(padre, pos, tam, id, TEXTOS[id][0])
	if not areas.has(id):
		areas[id] = []
	areas[id].append(a)
	return a


## Matafuego colgado en la pared del depósito, al lado de la salida.
func _extintor():
	var e := EXTINTOR
	g.box(self, e + Vector3(.07, .12, 0), Vector3(.02, .5, .1), "#3a3d3f")
	g.cyl(self, e, .085, .5, "#b3241c", 12)
	g.cyl(self, e + Vector3(0, .27, 0), .05, .04, "#2a2a2a", 10)
	g.box(self, e + Vector3(-.02, .33, 0), Vector3(.14, .03, .04), "#2a2a2a")
	g.box(self, e + Vector3(-.086, .0, 0), Vector3(.004, .16, .1), "#e8e1c8")
	var cuerpo := StaticBody3D.new()
	add_child(cuerpo)
	cuerpo.position = e + Vector3(0, .05, 0)
	g.shape(cuerpo, Vector3(.18, .6, .18))


## Botiquín de chapa blanca con la cruz, en la misma pared.
func _botiquin():
	var b := BOTIQUIN
	g.box(self, b, Vector3(.08, .3, .32), "#e4e1d6", true)
	g.box(self, b + Vector3(-.041, 0, 0), Vector3(.004, .14, .04), "#b3241c")
	g.box(self, b + Vector3(-.041, 0, 0), Vector3(.004, .04, .14), "#b3241c")


## Teléfono público con su casquete, atornillado a la pared de afuera. Se arma con el frente a +Z local.
func _telefono():
	var n := Node3D.new()
	n.name = "TelefonoPublico"
	add_child(n)
	n.position = TELEFONO
	n.rotation.y = -PI / 2
	g.box(n, Vector3(0, 1.4, .012), Vector3(.34, .66, .02), "#3c4448")
	g.box(n, Vector3(0, 1.36, .09), Vector3(.24, .44, .14), "#b9bab3", true)
	g.box(n, Vector3(0, 1.6, .09), Vector3(.26, .05, .155), "#1f4e8c")
	g.box(n, Vector3(0, 1.49, .1615), Vector3(.13, .036, .005), "#2f3d33")
	g.box(n, Vector3(.07, 1.545, .1615), Vector3(.05, .008, .005), "#262626")
	for f in 4:
		for c in 3:
			g.box(n, Vector3(-.035 + c * .035, 1.43 - f * .03, .1625), Vector3(.026, .02, .006), "#5c5f60")
	# El tubo colgado a la izquierda, con el cable en rulos hasta el aparato.
	g.box(n, Vector3(-.155, 1.36, .12), Vector3(.045, .24, .055), "#1d1d1d")
	for y in [1.25, 1.47]:
		g.box(n, Vector3(-.155, y, .135), Vector3(.06, .05, .07), "#1d1d1d")
	for i in 7:
		g.cyl(n, Vector3(-.135, 1.2 - i * .022, .1), .012, .012, "#1a1a1a", 6)
	# Casquete de acrílico ahumado sobre una chapa, con el cartel.
	g.box(n, Vector3(0, 1.86, .2), Vector3(.52, .035, .4), "#c9d0d3")
	for lado in [-1, 1]:
		g.box(n, Vector3(lado * .245, 1.62, .2), Vector3(.02, .46, .38), "#9eabb1")
	g.box(n, Vector3(0, 1.9, .41), Vector3(.5, .07, .012), "#1f4e8c")
	g.label(n, Copy.t("cartel.telefono_publico"), Vector3(0, 1.9, .418), .42, "#f1f3f0")
	g.fundir(n)
	_area(n, "ut_telefono", Vector3(0, 1.38, .12), Vector3(.34, .52, .22))


## Tecla de luz al lado de la puerta del cuarto: placa, la tecla que cambia de lado y el área.
func _tecla(cuarto: String):
	var pos: Vector3 = TECLAS[cuarto][0]
	var giro: float = TECLAS[cuarto][1]
	var n := Node3D.new()
	add_child(n)
	n.position = pos
	n.rotation.y = giro
	var placa: MeshInstance3D = g.box(n, Vector3.ZERO, Vector3(.08, .12, .012), "#dcd6c4")
	var tecla: MeshInstance3D = g.box(n, Vector3(0, 0, -.009), Vector3(.03, .05, .012), "#efe9d8")
	tecla.rotation.x = -.25
	# Una tecla de luz no se distingue a más de unos metros.
	placa.visibility_range_end = 14.0
	tecla.visibility_range_end = 14.0
	var a := _area(n, "ut_luz_" + cuarto, Vector3(0, 0, -.04), Vector3(.18, .22, .12))
	a.set_meta("cuarto", cuarto)
	luces[cuarto] = {"prendida": true, "tecla": tecla, "area": a}
	_prompt_luz(cuarto)


func _prompt_luz(cuarto: String):
	var l: Dictionary = luces[cuarto]
	l.area.set_meta("prompt", Copy.t("utileria.luz.apagar") if l.prendida else Copy.t("utileria.luz.prender"))


func luz(cuarto: String, prendida: bool):
	var l: Dictionary = luces[cuarto]
	l.prendida = prendida
	l.tecla.rotation.x = -.25 if prendida else .25
	if cuarto == "shop":
		# Los tubos del salón son del edificio: la tecla decide y la corriente manda (edificio.tubos).
		j.edificio.tubos(prendida)
		_prompt_luz(cuarto)
		j.tareas.revisar_cierre()
		return
	var tubo: Dictionary = j.edificio.luces_cuarto[cuarto]
	# La luz de red se oculta, no se lleva a cero. Sin corriente en el cuarto la tecla se mueve y no prende.
	var con_luz: bool = prendida and j.corriente.hay(cuarto)
	tubo.foco.light_energy = tubo.energia
	tubo.foco.visible = con_luz
	for t in tubo.tubos:
		t.material_override = tubo.material if con_luz else g.material("#77786c")
	# El aplique de afuera del baño va en la misma tecla: la que apaga la inquietud es esta.
	if tubo.has("afuera"):
		var afuera: Dictionary = tubo.afuera
		afuera.foco.light_energy = afuera.energia
		afuera.foco.visible = con_luz
		afuera.tubo.material_override = afuera.material if con_luz else g.material("#b9bbb1")
	_prompt_luz(cuarto)


func _physics_process(_dt: float):
	if not j:
		return
	# El área de la F-100 existe solo mientras la camioneta está en la banquina. La caja se vuelve sólida
	# cuando Nico no está parado donde aparece: si no, lo empujaría.
	var parada: bool = j.tareas.camioneta.visible
	_camioneta.collision_layer = 2 if parada else 0
	if not parada:
		_camioneta_cuerpo.collision_layer = 0
	elif _camioneta_cuerpo.collision_layer == 0:
		var local: Vector3 = _camioneta_cuerpo.global_transform.affine_inverse() * j.nico.global_position
		var borde := CAMIONETA_CAJA * .5 + Vector3(.4, 1.0, .4)
		if absf(local.x) > borde.x or absf(local.z) > borde.z:
			_camioneta_cuerpo.collision_layer = 1
	# Si la historia cierra la canilla al retomar, el chorro abierto también se corta.
	if canilla == "abierta" and not j.edificio.chorro.visible:
		_cerrar_canilla()


## Vuelve todo a como lo dejó Sergio: luces prendidas, sin café servido y la canilla del baño como
## corresponda (`gotea` al empezar, `cerrada` al retomar a las 03:12, cuando la historia ya la cerró).
func reiniciar(estado_canilla := "gotea"):
	for cuarto in luces:
		luz(cuarto, true)
	if canilla == "abierta":
		_cerrar_canilla()
	canilla = estado_canilla
	for a in get_tree().get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == "lavabo":
			a.set_meta(
				"prompt",
				Copy.t("mundo.accion.cerrar_canilla") if canilla == "gotea" else Copy.t("utileria.lavabo.accion.abrir")
			)
	_cadena_t = -INF
	_usos.clear()
	if vaso:
		_sacar_vaso()


func veces(id: String) -> int:
	return int(_usos.get(id, 0))


## Usa un área `ut_*` con las manos libres o con algo en la mano. Falso si no es de acá.
func usar(a: CollisionObject3D) -> bool:
	var id := str(a.get_meta("id", ""))
	if id in MISION:
		return _mision(id, a)
	# Una puerta con llave o con candado dice por qué no abre; probarla cuenta para la lista de cierre.
	if j.edificio.puertas.has(id) and j.edificio.puertas[id].trabada and not j.edificio.puertas[id].abierta:
		j.sonido.play_fx("clic", a.global_position)
		_decir(j.edificio.trabada_dice(id))
		j.tareas.probar_cierre(id)
		return true
	# Fuera de la campaña nadie más atiende lo de Nico ni la tele: acá responden igual.
	if not j.desvio.activo and (j.cosas_nico.accion(id) or j.tele.accion(id)):
		return true
	if not id.begins_with("ut_"):
		return false
	if id != "ut_inodoro":
		_usos[id] = veces(id) + 1
	var vez := veces(id)
	var pos: Vector3 = a.global_position
	var dice: Array = TEXTOS.get(id, [])
	match id:
		"ut_luz_bano", "ut_luz_deposito", "ut_luz_shop":
			var cuarto: String = a.get_meta("cuarto")
			j.sonido.play_fx("clic", pos)
			luz(cuarto, not luces[cuarto].prendida)
			# La primera vez que la apaga, Nico dice algo; después la tecla habla sola.
			if not luces[cuarto].prendida and vez == 1:
				_decir(dice[1])
		"ut_inodoro":
			cadena(pos)
		"ut_cajon":
			j.sonido.play_fx("mostrador_cajon", pos)
			_decir(dice[1 + int(a.get_meta("n"))])
		"ut_freezer":
			j.sonido.play_fx("mostrador_heladera_abre", pos)
			_decir(dice[1])
		"ut_telefono":
			j.sonido.play_fx("clic", pos)
			_decir(dice[mini(vez, 2)])
		"ut_vidriera":
			_decir(dice[1] if j.interior(j.nico.position) else dice[2])
		"ut_casa":
			j.sonido.play_fx("nudillos", pos)
			# Cada puerta lleva su cuenta.
			var casa := id + str(a.get_instance_id())
			_usos[casa] = veces(casa) + 1
			_decir(dice[mini(veces(casa), 3)])
		"ut_capilla", "ut_almacen":
			j.sonido.play_fx("nudillos" if id == "ut_capilla" else "chapa", pos)
			_decir(dice[1])
		"ut_gom_radio", "ut_gom_velador":
			j.sonido.play_fx("clic", pos)
			_decir(dice[1])
		_:
			if dice.size() < 2:
				return false
			_decir(dice[1])
	return true


func _decir(texto: String):
	j.hud.aviso(texto, 4.0)


# --- La canilla del lavabo del baño ---


## Primera vez cierra la gotera de la ronda; después abre y cierra el chorro de verdad.
func lavabo(a: Area3D) -> String:
	var pos := a.global_position
	j.sonido.play_fx("clic", pos)
	match canilla:
		"gotea":
			canilla = "cerrada"
			j.edificio.chorro.visible = false
			j.sonido.canilla.stop()
			a.set_meta("prompt", Copy.t("utileria.lavabo.accion.abrir"))
			return Copy.t("mundo.lavabo.cerre_bien_fin")
		"cerrada":
			canilla = "abierta"
			j.edificio.chorro.visible = true
			j.edificio.chorro.scale = j.edificio.CHORRO_ABIERTO
			_chorro.play()
			a.set_meta("prompt", Copy.t("mundo.accion.cerrar_canilla"))
			_usos["lavabo"] = veces("lavabo") + 1
			return Copy.t("utileria.lavabo.agua") if veces("lavabo") == 1 else ""
	_cerrar_canilla()
	return ""


func _cerrar_canilla():
	canilla = "cerrada"
	j.edificio.chorro.visible = false
	j.edificio.chorro.scale = j.edificio.CHORRO_GOTA
	_chorro.stop()
	for a in get_tree().get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == "lavabo":
			a.set_meta("prompt", Copy.t("utileria.lavabo.accion.abrir"))


# --- La cadena del inodoro ---


func cadena(pos: Vector3):
	var ahora := Time.get_ticks_msec() / 1000.0
	# La mochila tarda en cargar: tirar otra vez enseguida no descarga nada.
	if ahora - _cadena_t < 7.0:
		j.sonido.play_fx("clic", pos)
		_decir(TEXTOS.ut_inodoro[2])
		return
	_cadena_t = ahora
	j.sonido.play_fx("int_cadena", pos)
	_usos["ut_inodoro"] = veces("ut_inodoro") + 1
	if veces("ut_inodoro") == 1:
		_decir(TEXTOS.ut_inodoro[1])


# --- El café de la máquina ---


## La máquina sirve un vasito en la bandeja. Uno por vez: hasta que no se toma, no sirve otro.
func servir_cafe() -> bool:
	if vaso and vaso_lleno:
		_decir(Copy.t("utileria.cafe.ya_servido"))
		return false
	if vaso and is_instance_valid(vaso) and j.objetos.mano == vaso:
		# Con el vasito vacío en la mano, se vuelve a llenar ahí.
		_llenar(true)
		return true
	if vaso:
		_sacar_vaso()
	vaso = j.objetos.nuevo(
		"vaso_cafe", Copy.t("objeto.vaso_cafe"), VASO, "simple", Vector3(.034, .095, .034), "#efe9dc", .12, "plastico"
	)
	_cafe = g.cyl(vaso, Vector3(0, .038, 0), .031, .006, "#3b2412", 10)
	_llenar(true)
	return true


func _llenar(lleno: bool):
	vaso_lleno = lleno
	_sorbos = 0
	if is_instance_valid(_cafe):
		_cafe.visible = lleno


func _sacar_vaso():
	if is_instance_valid(vaso):
		# Sin cuidado: soltar con cuidado deja un apoyo para el próximo paso de física y el vaso ya no está.
		if j.objetos.mano == vaso:
			j.objetos.soltar(false)
		j.objetos.lista.erase(vaso)
		j.objetos._inicio.erase(vaso)
		vaso.queue_free()
	vaso = null
	vaso_lleno = false


## [R] con el vasito en la mano.
func uso(mano: RigidBody3D) -> String:
	if mano == null or mano != vaso or not vaso_lleno:
		return ""
	return Copy.t("utileria.cafe.accion.tomar")


func tomar(mano: RigidBody3D) -> bool:
	if uso(mano) == "":
		return false
	_sorbos += 1
	j.sonido.play_fx("sorbo", mano.global_position)
	# El vasito sube a la boca (objetos.gd). Si ya estaba subiendo, el sorbo cuenta igual.
	if not j.objetos.sorbiendo():
		j.objetos.tomar_sorbo(mano, .45, false, Callable(), Callable())
	if _sorbos >= 3:
		_llenar(false)
		_decir(Copy.t("utileria.cafe.vacio"))
	elif _sorbos == 1:
		_decir(Copy.t("utileria.cafe.sorbo"))
	return true


## Con algo en la mano: el vasito va al tacho (si tiene bolsa).
func accion(mano: RigidBody3D, blanco) -> String:
	if mano == null or mano != vaso or not is_instance_valid(blanco):
		return ""
	var id := str(blanco.get_meta("id", ""))
	var tachos: Dictionary = j.tareas.tachos
	if tachos.has(id) and tachos[id].estado != "vacio":
		return Copy.t("utileria.cafe.accion.tirar")
	return ""


func ejecutar(mano: RigidBody3D, blanco):
	if accion(mano, blanco) == "":
		return
	j.sonido.play_fx("bolsa", blanco.global_position)
	_sacar_vaso()


# --- Utilería de misión ---------------------------------------------------


## Deja la llave, las trancas, las puertas, los tubos, los armarios, la lona y el cartel como al empezar un
## día: la llave en el gancho, nada trabado, el depósito abierto, el vidrio entero.
func reiniciar_mision():
	trabajando = ""
	llave_en("gancho", false)
	for id in trancas:
		trancas[id].habilitada = true
		trancar(id, false)
	trabar_bano(false)
	var e = j.edificio
	e.abrir_de_una("deposito", true)
	e.vidrio_bajo(false)
	e.atar_lona(true)
	e.entrar_caballete(false)
	gotear(false)
	j.local.pegar_volante(false)
	for n in j.local.armarios.size():
		j.local.abrir_armario(n, false, false)
	if luces.has("shop") and not luces.shop.prendida:
		luz("shop", true)
	_prompts()


## Lo que guarda el punto de reanudación (tareas.estado lo lleva adentro).
func estado_mision() -> Dictionary:
	var puestas := {}
	for id in trancas:
		puestas[id] = [trancas[id].puesta, trancas[id].avance]
	return {
		"llave": llave,
		"trancas": puestas,
		"bano": j.edificio.puertas.bano.trabada,
		"deposito": j.edificio.puertas.deposito.abierta,
		"vidrio": j.edificio.vidrio_roto(),
		"lona": j.edificio.lona.atada.visible,
		"caballete": j.edificio.caballete_adentro(),
		"tubos": luces.shop.prendida,
	}


func restaurar_mision(d: Dictionary):
	reiniciar_mision()
	if d.is_empty():
		return
	var e = j.edificio
	e.abrir_de_una("deposito", bool(d.get("deposito", true)))
	var puestas: Dictionary = d.get("trancas", {})
	for id in trancas:
		var fila = puestas.get(id, [false, 0.0])
		if fila is Array and fila.size() == 2:
			trancar(id, bool(fila[0]))
			trancas[id].avance = float(fila[1]) if bool(fila[0]) else 0.0
			_ver_tranca(id)
	trabar_bano(bool(d.get("bano", false)))
	e.vidrio_bajo(bool(d.get("vidrio", false)))
	e.atar_lona(bool(d.get("lona", true)))
	e.entrar_caballete(bool(d.get("caballete", false)))
	llave_en(str(d.get("llave", "gancho")), false)
	if not bool(d.get("tubos", true)):
		luz("shop", false)
	_prompts()


## La llave va al gancho o al bolsillo de Nico.
func llave_en(donde: String, avisar := true):
	llave = "nico" if donde == "nico" else "gancho"
	j.local.llave_vis.visible = llave == "gancho"
	_prompts()
	if avisar:
		llave_movida.emit(llave)
		j.tareas.revisar_cierre()


## Cierra o abre el baño con llave (la puerta queda cerrada).
func trabar_bano(valor: bool):
	var e = j.edificio
	if valor and e.puertas.bano.abierta:
		e.abrir_de_una("bano", false)
	e.trabar("bano", valor)
	_prompts()


## Pone o saca una tranca de una: la cerradura del depósito ("deposito_cerradura") o el pasador con el
## candado de la puerta de servicio ("servicio_pasador"). Puesta, la puerta queda cerrada y trabada.
func trancar(id: String, valor: bool):
	var t: Dictionary = trancas[id]
	var puerta: String = TRANCAS[id].puerta
	t.puesta = valor
	t.avance = 0.0
	t.t = 0.0
	if trabajando == id:
		trabajando = ""
	var e = j.edificio
	if valor and e.puertas[puerta].abierta:
		e.abrir_de_una(puerta, false)
	e.trabar(puerta, valor)
	_ver_tranca(id)
	_prompts()


func trancada(id: String) -> bool:
	return trancas[id].puesta


## La acción de una tranca existe o no (la del pasador, recién cuando el guion lo dice).
func habilitar(id: String, valor: bool):
	trancas[id].habilitada = valor
	if not valor and trabajando == id:
		trabajando = ""
	_prompts()


## De 0 a 1: cuánto falta para que ceda una tranca puesta.
func avance_tranca(id: String) -> float:
	return clampf(trancas[id].avance / TRANCAS[id].segundos, 0.0, 1.0)


## Trabaja una tranca `dt` segundos, con su ruido. Devuelve true cuando cede. Lo llama avanzar() mientras
## Nico sostiene la tecla mirándola; un jugador automático puede llamarla directo.
func trabajar(id: String, dt: float) -> bool:
	var t: Dictionary = trancas[id]
	if not t.puesta:
		return true
	var area: Area3D = j.edificio.trancas[TRANCAS[id].puerta].area
	t.t -= dt
	if t.t <= 0.0:
		t.t = TRANCAS[id].cada
		var paso_pasador: bool = id == "servicio_pasador" and avance_tranca(id) < 1.0 / 3.0
		j.sonido.play_fx("tranquera_pasador" if paso_pasador else TRANCAS[id].sonido, area.global_position)
		tranca_ruido.emit(id, area.global_position)
	t.avance += dt
	_ver_tranca(id)
	if t.avance < TRANCAS[id].segundos:
		_prompts()
		return false
	trancar(id, false)
	trabajando = ""
	j.sonido.play_fx("candado" if id == "servicio_pasador" else "clic", area.global_position)
	tranca_abierta.emit(id)
	# La puerta ya no tiene nada: se abre con el mismo envión.
	if not j.edificio.puertas[TRANCAS[id].puerta].abierta:
		j.accion_puerta(TRANCAS[id].puerta)
	return true


func _ver_tranca(id: String):
	if id == "servicio_pasador":
		j.edificio.pasador_servicio(1.0 if not trancas[id].puesta else avance_tranca(id))


## El reloj de las trancas: avanza la que se está trabajando mientras Nico la mire y sostenga la tecla.
## Soltarla la deja a medio hacer.
func avanzar(dt: float):
	if trabajando == "":
		return
	var area: Area3D = j.edificio.trancas[TRANCAS[trabajando].puerta].area
	var sostiene: bool = sosten_forzado or j.nico.apretada("usar")
	# Con un papel o un diálogo abierto la mirada no se actualiza: ahí no se trabaja (salvo en la
	# persecución, que no congela nada).
	var tapado: bool = (j.ui.modo != "" or j.lectura != "") and not j.sin_congelar
	if j.blanco != area or not sostiene or j.pausa or tapado or not trancas[trabajando].puesta:
		trabajando = ""
		_prompts()
		return
	trabajar(trabajando, dt)


## Rompe (o repone) el paño de abajo de la puerta del frente, con su ruido.
func vidrio_bajo(roto: bool, sonar := true):
	if roto == j.edificio.vidrio_roto():
		return
	j.edificio.vidrio_bajo(roto)
	if roto and sonar:
		var pos: Vector3 = j.edificio.puertas.frente.area.global_position
		j.sonido.play_fx("vidrio_bajo", pos)
		j.objetos.impacto.emit(pos, 6.0)


## La gotera del baño gotea (con la tormenta) o no.
func gotear(valor: bool):
	var e = j.edificio
	e.gotera.hilo.visible = valor
	e.gotera.area.collision_layer = 2 if valor else 0
	if valor and not _gotera.playing:
		_gotera.play()
	elif not valor:
		_gotera.stop()


func _barra(verbo: String, parte: float) -> String:
	var n := clampi(roundi(parte * 8), 0, 8)
	return verbo + "  " + "▮".repeat(n) + "▯".repeat(8 - n)


## Pone al día los prompts y qué áreas existen, según la llave, las puertas y las trancas.
func _prompts():
	var e = j.edificio
	if trancas.is_empty() or _area_gancho == null:
		return
	_area_gancho.set_meta(
		"prompt", Copy.t("mundo.gancho.agarrar") if llave == "gancho" else Copy.t("mundo.gancho.colgar")
	)
	# El baño: la cerradura se ofrece con la llave en la mano y la puerta cerrada.
	var bano: Dictionary = e.puertas.bano
	var cerradura: Area3D = e.trancas.bano.area
	cerradura.collision_layer = 2 if llave == "nico" and not bano.abierta else 0
	cerradura.set_meta(
		"prompt", Copy.t("mundo.tranca.bano_abrir") if bano.trabada else Copy.t("mundo.tranca.bano_cerrar")
	)
	# El depósito: la cerradura aparece cuando está con llave.
	var dep: Dictionary = trancas.deposito_cerradura
	var area_dep: Area3D = e.trancas.deposito.area
	area_dep.collision_layer = 2 if dep.puesta and dep.habilitada else 0
	if llave != "nico":
		area_dep.set_meta("prompt", Copy.t("mundo.tranca.deposito_sin_llave"))
	else:
		area_dep.set_meta("prompt", _barra(Copy.t("mundo.tranca.deposito_abrir"), avance_tranca("deposito_cerradura")))
	# La de servicio: poner el candado es un gesto; abrirlo, ocho segundos.
	var ser: Dictionary = trancas.servicio_pasador
	var area_ser: Area3D = e.trancas.servicio.area
	area_ser.collision_layer = 2 if ser.habilitada and not e.puertas.servicio.abierta else 0
	if ser.puesta:
		area_ser.set_meta("prompt", _barra(Copy.t("mundo.tranca.candado_abrir"), avance_tranca("servicio_pasador")))
	else:
		area_ser.set_meta("prompt", Copy.t("mundo.tranca.candado_poner"))
	# La lona y el cartel dicen qué se puede hacer con ellos.
	e.lona.area.set_meta(
		"prompt", Copy.t("lista.tormenta.lona_mirar") if e.lona.atada.visible else Copy.t("lista.tormenta.lona_atar")
	)


func _mision(id: String, a: CollisionObject3D) -> bool:
	var pos: Vector3 = a.global_position
	var e = j.edificio
	match id:
		"gancho":
			j.sonido.play_fx("clic", pos)
			if llave == "gancho":
				llave_en("nico")
				if veces(id) == 0:
					_decir(Copy.t("mundo.gancho.tabla"))
				_usos[id] = veces(id) + 1
			else:
				llave_en("gancho")
		"pilas":
			j.sonido.play_fx("papel", pos)
			_decir(Copy.t("mundo.pilas"))
		"armario1", "armario2", "armario_nico":
			var n: int = ["armario1", "armario2", "armario_nico"].find(id)
			j.sonido.play_fx("chapa", pos)
			j.local.abrir_armario(n, not j.local.armarios[n].abierto)
		"bano_llave":
			j.sonido.play_fx("clic", pos)
			trabar_bano(not e.puertas.bano.trabada)
			j.tareas.probar_cierre("bano")
		"deposito_cerradura":
			if llave != "nico":
				_decir(Copy.t("mundo.tranca.falta_llave"))
			else:
				trabajando = id
		"servicio_pasador":
			if trancas[id].puesta:
				trabajando = id
			else:
				j.sonido.play_fx("candado", pos)
				trancar(id, true)
				j.tareas.revisar_cierre()
		"vidrio_bajo":
			_decir(Copy.t("mundo.vidrio_bajo"))
		"gotera":
			_decir(Copy.t("lista.tormenta.gotera_sin_balde"))
		"lona":
			if e.lona.atada.visible:
				_decir(Copy.t("lista.tormenta.lona_atada"))
			else:
				j.sonido.play_fx("bolsa", pos)
				e.atar_lona(true)
				_prompts()
				j.tareas.revisar_tormenta()
		"volante":
			# El papel, tal cual: lo que dice lo pone el día que lo pega.
			j.sonido.play_fx("papel", pos)
			j.ver("volante", "", "", j.local._papel("volante").albedo_texture)
		"caballete":
			j.sonido.play_fx("chapa", pos)
			e.entrar_caballete(not e.caballete_adentro())
			j.tareas.revisar_tormenta()
	usada.emit(id)
	return true
