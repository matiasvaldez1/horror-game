extends Node3D
const Copy = preload("res://copy.gd")
## Utilería: lo que parece que se puede usar y no es de la lista, del mate, del mostrador ni de la historia.
## Cada cosa tiene un área `ut_*` con su prompt (verbo + objeto). Al usarla hace algo de verdad cuando es
## barato (las teclas de luz, la canilla del baño, la cadena, el café de la máquina) y, si no, Nico dice
## por qué no. Los textos están en copy/textos.md, sección Utilería.

## Matafuego y botiquín, en la pared del depósito que da a la salida.
const EXTINTOR := Vector3(8.39, .55, 3.2)
const BOTIQUIN := Vector3(8.44, 1.55, 3.95)
## Teléfono público de la estación, afuera, en la pared oeste del shop cerca de la esquina del frente (el
## amarillo es el del pueblo, en la cantera). Pie del aparato contra el revoque; el frente mira al oeste.
const TELEFONO := Vector3(-5.085, 0, -2.85)
## Lo que solo se mira o se prueba: id → [posición, tamaño]. Los que se repiten llevan varias áreas.
const COSAS := {
	"ut_gondola":
	[[Vector3(-1.24, .75, .392), Vector3(.06, 1.3, .7)], [Vector3(-1.24, .75, -1.401), Vector3(.06, 1.3, .7)]],
	"ut_freezer": [[Vector3(4.286, 1.13, -1.997), Vector3(1.2, .06, 2.45)]],
	"ut_arbolitos": [[Vector3(1.48, 1.47, 1.75), Vector3(.1, .22, .42)]],
	"ut_golosinas": [[Vector3(.16, 1.155, 1.77), Vector3(.64, .08, .27)]],
	# Solo el último paño: la hoja del frente se guarda detrás del de la izquierda y el primero de la derecha
	# tiene la ventanilla.
	"ut_vidriera": [[Vector3(3.575, 1.44, -4), Vector3(2.85, 1.9, .3)]],
	"ut_cajas": [[Vector3(6.8, 1.1, .86), Vector3(2.9, 1.9, .06)], [Vector3(6.8, 1.1, 4.17), Vector3(2.9, 1.9, .06)]],
	"ut_extintor": [[EXTINTOR + Vector3(-.02, .1, 0), Vector3(.24, .7, .24)]],
	"ut_botiquin": [[BOTIQUIN + Vector3(-.05, 0, 0), Vector3(.14, .34, .42)]],
	"ut_inodoro":
	[[Vector3(9.94, .5, -3.15), Vector3(.64, .22, .64)], [Vector3(9.94, .87, -3.45), Vector3(.51, .34, .08)]],
	"ut_portarrollo": [[Vector3(10.31, 1.15, -3.76), Vector3(.2, .2, .16)]],
	"ut_cartel_bano": [[Vector3(11.85, 1.42, -2.4), Vector3(.1, .6, .45)]],
}
## Gomería: coordenadas locales al centro del galpón (gomeria.CENTRO), que no está girado.
const GOMERIA := {
	"ut_gom_radio": [Vector3(3.02, .86, -.1), Vector3(.2, .26, .36)],
	"ut_gom_mate": [Vector3(2.98, .84, .66), Vector3(.14, .16, .14)],
	"ut_gom_velador": [Vector3(3.0, 1.03, .32), Vector3(.22, .14, .22)],
	"ut_gom_batea": [Vector3(-.35, .42, .95), Vector3(.72, .12, .72)],
	"ut_gom_herramientas": [Vector3(.6, 1.92, 2.33), Vector3(1.8, 1.0, .1)],
	"ut_gom_pizarra": [Vector3(-1.2, 2.1, 2.33), Vector3(1.2, .8, .08)],
}
const TECLAS := {
	"bano": [Vector3(10.48, 1.25, -1.085), 0.0],
	"deposito": [Vector3(5.085, 1.3, 1.64), -PI / 2],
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
		var a := _area(self, "ut_cajon", Vector3(j.local.cajon_x(n), .55, 2.665), Vector3(.7, .62, .08))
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
	g.fundir(self)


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
	g.box(self, b, Vector3(.08, .3, .38), "#e4e1d6", true)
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
	g.box(n, Vector3.ZERO, Vector3(.08, .12, .012), "#dcd6c4")
	var tecla: MeshInstance3D = g.box(n, Vector3(0, 0, -.009), Vector3(.03, .05, .012), "#efe9d8")
	tecla.rotation.x = -.25
	var a := _area(n, "ut_luz_" + cuarto, Vector3(0, 0, -.04), Vector3(.18, .22, .12))
	a.set_meta("cuarto", cuarto)
	luces[cuarto] = {"prendida": true, "tecla": tecla, "area": a}
	_prompt_luz(cuarto)


func _prompt_luz(cuarto: String):
	var l: Dictionary = luces[cuarto]
	l.area.set_meta("prompt", Copy.t("utileria.luz.apagar") if l.prendida else Copy.t("utileria.luz.prender"))


func luz(cuarto: String, prendida: bool):
	var l: Dictionary = luces[cuarto]
	var tubo: Dictionary = j.edificio.luces_cuarto[cuarto]
	l.prendida = prendida
	l.tecla.rotation.x = -.25 if prendida else .25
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
	if not id.begins_with("ut_"):
		return false
	if id != "ut_inodoro":
		_usos[id] = veces(id) + 1
	var vez := veces(id)
	var pos: Vector3 = a.global_position
	var dice: Array = TEXTOS.get(id, [])
	match id:
		"ut_luz_bano", "ut_luz_deposito":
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
			_decir(dice[mini(vez, 3)])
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
