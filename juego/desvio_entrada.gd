extends RefCounted
## La casa del martes en tres planos. La persiana, el teléfono apagado y la silla.
## La salida ocurre fuera de cuadro. El portazo une la casa con el playón.
## La casa no se juega ni existe en el pueblo: es un decorado chico, lejos y bajo el piso, que se arma una
## vez (montar) y queda oculto. No tiene luz con sombra ni nada que corra fuera del plano.
const Copy = preload("res://copy.gd")
## Dónde queda Nico al cortar: junto a su auto, al costado del depósito, mirando la puerta de servicio.
const PIE := Vector3(10.6, .025, 6.4)
const MIRA := Vector3(8.6, 1.2, 2.7)
const TEXTO_CAMA := 1.6
const MESA := 6.2
const SILLA := 9.8
const TEXTO_MOCHILA := 10.25
const FUNDE := 14.1
const CORTE := 15.3
const FIN := 16.6
## El decorado, lejos de todo y bajo el piso: desde el mundo no se ve nunca.
const LUGAR := Vector3(150., -60., -150.)
const OJO := Vector3(1.55, 1.42, 2.25)
const MIRADA := Vector3(-.25, .78, -.7)
## El bordó de la mochila, un punto más claro que en el depósito: acá casi no hay luz.
const BORDO := "#93293b"
var t := 0.
var j
var campo: Camera3D
var ocultos: Array[CanvasItem] = []
var _casa: Node3D
var _mochila: Node3D
var _omitiendo := false
var _negro_al_saltar := 0.
var _luz: OmniLight3D
var _sol_antes := true
var _dicho := 0
var _saltar := false


static func ubicar(juego):
	var n = juego.nico
	n.position = PIE
	n.velocity = Vector3.ZERO
	var rumbo: Vector3 = MIRA - (PIE + Vector3.UP * n.altura)
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3.ZERO
	n.cam.position.y = n.altura
	juego.adentro = juego.interior(n.position)
	juego.sonido.set_inside(juego.adentro)


## Arma el decorado, oculto. Una sola vez, detrás de la carga.
func montar(juego):
	j = juego
	if _casa:
		return
	var g = j.g
	_casa = Node3D.new()
	_casa.name = "CasaAbuelos"
	j.mundo.add_child(_casa)
	_casa.position = LUGAR
	var fijo := Node3D.new()
	_casa.add_child(fijo)
	# El cuarto: piso de pinotea, paredes de revoque viejo y el cielorraso.
	g.box(fijo, Vector3(0, -.05, 0), Vector3(5.2, .1, 5.6), "#3b2d22")
	g.box(fijo, Vector3(0, 2.75, 0), Vector3(5.2, .1, 5.6), "#55524a")
	g.box(fijo, Vector3(0, 1.35, -2.4), Vector3(5.2, 2.8, .12), "#625c50")
	g.box(fijo, Vector3(-2.3, 1.35, 0), Vector3(.12, 2.8, 5.6), "#59544a")
	g.box(fijo, Vector3(2.5, 1.35, 0), Vector3(.12, 2.8, 5.6), "#59544a")
	g.box(fijo, Vector3(0, .07, -2.33), Vector3(5.0, .14, .03), "#2f251d")
	for k in 9:
		g.box(fijo, Vector3(-2.0 + k * .56, .001, 0), Vector3(.012, .004, 5.4), "#2c2119")
	# La ventana a la plaza, con la persiana baja: lo único que entra son las rendijas.
	g.box(fijo, Vector3(.45, 1.5, -2.33), Vector3(1.5, 1.34, .05), "#4a3a2b")
	g.box(fijo, Vector3(.45, 1.5, -2.3), Vector3(1.3, 1.16, .03), "#2a2822")
	for k in 13:
		g.box(fijo, Vector3(.45, .97 + k * .088, -2.28), Vector3(1.26, .012, .012), "#f0d8a4", false, 1.6)
	g.box(fijo, Vector3(1.02, 1.5, -2.27), Vector3(.03, 1.16, .02), "#6d5a45")
	# Los muebles tapados con sábanas: un aparador contra la pared y un sillón.
	for mueble in [
		[Vector3(-1.35, .62, -1.95), Vector3(1.6, 1.24, .62), "#b3ad9e"],
		[Vector3(-1.35, 1.27, -1.95), Vector3(1.7, .05, .7), "#bdb7a8"],
		[Vector3(-1.9, .45, .35), Vector3(.86, .9, .9), "#aaa497"],
		[Vector3(-2.02, .98, .35), Vector3(.5, .5, .86), "#b3ad9e"],
		[Vector3(2.05, .9, -1.4), Vector3(.7, 1.8, 1.0), "#a59f92"],
	]:
		g.box(fijo, mueble[0], mueble[1], mueble[2])
	for pliegue in [
		[Vector3(-.62, .5, -1.7), Vector3(.05, 1.0, .1), .2],
		[Vector3(-2.0, .4, -1.66), Vector3(.05, .8, .06), -.15],
		[Vector3(-1.5, .3, .78), Vector3(.5, .6, .05), .1],
		[Vector3(1.72, .7, -.95), Vector3(.05, 1.4, .08), .25],
	]:
		g.box(fijo, pliegue[0], pliegue[1], "#8f8a7d", false, 0.0, pliegue[2])
	# El colchón en el piso, sin sábanas; la frazada doblada y el bolso sin desarmar.
	g.box(fijo, Vector3(1.45, .1, .55), Vector3(.95, .2, 1.95), "#8c8676")
	for k in 6:
		g.box(fijo, Vector3(1.1 + k * .14, .202, .55), Vector3(.03, .004, 1.9), "#6f7c8c")
	g.box(fijo, Vector3(1.45, .26, 1.25), Vector3(.7, .12, .42), "#54566a")
	g.box(fijo, Vector3(1.5, .19, -.75), Vector3(.72, .38, .36), "#2b3038")
	g.box(fijo, Vector3(1.5, .4, -.75), Vector3(.5, .03, .05), "#1c1f24")
	# La mesa y la silla.
	g.box(fijo, Vector3(-.35, .75, -.55), Vector3(1.1, .04, .72), "#54402f")
	for pata in [Vector2(-.84, -.86), Vector2(.14, -.86), Vector2(-.84, -.24), Vector2(.14, -.24)]:
		g.box(fijo, Vector3(pata.x, .365, pata.y), Vector3(.05, .73, .05), "#463527")
	g.box(fijo, Vector3(.52, .45, -.2), Vector3(.42, .04, .42), "#4b3a2b")
	g.box(fijo, Vector3(.52, .78, -.4), Vector3(.42, .62, .04), "#4b3a2b")
	for pata in [Vector2(.33, -.39), Vector2(.71, -.39), Vector2(.33, -.01), Vector2(.71, -.01)]:
		g.box(fijo, Vector3(pata.x, .215, pata.y), Vector3(.04, .43, .04), "#3f3024")
	# En la mesa: el Nokio con la pantalla negra y las llaves del auto.
	var telefono := Transform3D(Basis(Vector3.UP, .35), Vector3(-.22, .791, -.42))
	g.box(fijo, telefono * Vector3(0, -.012, 0), Vector3(.047, .018, .108), "#2d3340", false, 0., .35)
	g.box(fijo, telefono * Vector3(0, -.002, -.022), Vector3(.034, .002, .033), "#050607", false, 0., .35)
	g.box(fijo, telefono * Vector3(0, -.002, .025), Vector3(.036, .002, .041), "#474e5c", false, 0., .35)
	for lado in [-1, 1]:
		g.box(fijo, telefono * Vector3(lado * .012, 0., .002), Vector3(.01, .002, .004), "#878997", false, 0., .35)
	for i in 12:
		var ang := TAU * i / 12.
		var centro := Vector3(-.5 + .025 * sin(ang), .774, -.36 + .025 * cos(ang))
		g.box(fijo, centro, Vector3(.014, .003, .004), "#a5a699", false, 0., ang)
	for k in 2:
		g.box(
			fijo,
			Vector3(-.462 - k * .047, .774, -.328 + k * .012),
			Vector3(.012, .003, .05),
			"#b9b6a8",
			false,
			0.,
			.5 - k
		)
	g.box(fijo, Vector3(-.527, .775, -.37), Vector3(.03, .006, .02), "#1f2226", false, 0.0, .8)
	# Botones gastados, parlante y dientes de las dos llaves para el plano de la mesa.
	for fila in 4:
		for columna in 3:
			var tecla := Vector3((columna - 1) * .011, 0, .012 + fila * .009)
			g.box(fijo, telefono * tecla, Vector3(.009, .002, .006), "#8b8980", false, 0., .35)
	g.box(fijo, telefono * Vector3(0, 0, -.044), Vector3(.014, .002, .003), "#101116", false, 0., .35)
	for k in 2:
		var llave := Transform3D(Basis(Vector3.UP, .5 - k), Vector3(-.462 - k * .047, .774, -.328 + k * .012))
		g.cyl(fijo, llave * Vector3(0, .002, -.022), .012, .004, "#b9b6a8", 8)
		for i in 3:
			g.box(
				fijo, llave * Vector3(.007, 0, .006 + .007 * i), Vector3(.007, .002, .004), "#b9b6a8", false, 0., .5 - k
			)
	# Las sombras de apoyo no requieren una luz adicional.
	g.box(fijo, Vector3(-.22, .7707, -.42), Vector3(.051, .001, .112), "#382921", false, 0., .35)
	# Luz de las rendijas sobre la madera.
	for i in 6:
		g.box(fijo, Vector3(-.34, .7704, -.8 + i * .063), Vector3(.95, .0005, .012), "#855c38", false, .12, -.12)
	g.fundir(fijo)
	# En la silla, la mochila bordó: la misma que después va al armario (cosas_nico.gd).
	_mochila = Node3D.new()
	_casa.add_child(_mochila)
	_mochila.position = Vector3(.52, .47, -.24)
	_mochila.rotation.y = -.35
	g.box(_mochila, Vector3(0, .19, 0), Vector3(.3, .38, .17), BORDO)
	# La tapa que después se levanta en el armario. El refuerzo de la base apoya en el asiento.
	g.box(_mochila, Vector3(0, .389, 0), Vector3(.302, .022, .172), BORDO)
	g.box(_mochila, Vector3(0, .362, .086), Vector3(.302, .06, .012), "#822031")
	g.box(_mochila, Vector3(0, .334, .093), Vector3(.296, .005, .003), "#461624")
	g.box(_mochila, Vector3(0, .015, 0), Vector3(.304, .03, .174), "#3c2525")
	g.box(_mochila, Vector3(0, .28, .086), Vector3(.066, .034, .005), "#7b5538")
	g.box(_mochila, Vector3(0, .28, .089), Vector3(.047, .018, .002), "#49352e")
	g.box(_mochila, Vector3(0, .13, .095), Vector3(.22, .2, .03), "#6e1f2b")
	g.box(_mochila, Vector3(0, .21, .112), Vector3(.2, .012, .006), "#8d8b82")
	for lado in [-1, 1]:
		g.box(_mochila, Vector3(lado * .14, .18, .085), Vector3(.005, .30, .005), "#521826")
		g.box(_mochila, Vector3(lado * .09, .22, -.09), Vector3(.04, .34, .012), "#3b1218")
	for lado in [-1, 1]:
		g.box(_mochila, Vector3(lado * .047, .419, 0), Vector3(.014, .04, .022), "#3b1218")
	g.box(_mochila, Vector3(0, .44, 0), Vector3(.107, .013, .022), "#451621")
	g.box(_mochila, Vector3(.078, .208, .115), Vector3(.018, .015, .007), "#635f53")
	g.box(_mochila, Vector3(.078, .191, .12), Vector3(.012, .035, .007), "#b6ab85")
	g.fundir(_mochila)
	for n in _casa.find_children("*", "GeometryInstance3D", true, false):
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# La claridad que entra por las rendijas. Sin sombra.
	_luz = g.light(_casa, Vector3(.45, 1.55, -1.75), "#ffdcaa", .85, 5.2)
	_luz.shadow_enabled = false
	# Y el rebote, apenas, del lado de la cámara: la mochila se tiene que leer.
	g.light(_casa, Vector3(1.3, 1.5, 1.2), "#b9c4dc", .3, 4.0).shadow_enabled = false
	campo = Camera3D.new()
	_casa.add_child(campo)
	campo.fov = 44.
	campo.far = 12.
	campo.position = OJO
	# Es una cámara ajena: lo que Nico cree ver no sale en ningún plano fijo (culpa.gd).
	campo.set_cull_mask_value(j.culpa.CAPA, false)
	_casa.hide()


func empezar(juego):
	montar(juego)
	t = 0.
	_dicho = 0
	_saltar = false
	ubicar(j)
	j.direccion.soltar()
	j.direccion.parar_fundidos()
	j.direccion.oscurecer(1.)
	j.direccion.volumen(-60.)
	j.hud.aviso("")
	j.ui.plano()
	# El plano deja la interfaz vacía, pero los dos textos van abajo, donde habla Nico.
	j.hud.texto.visible = true
	# El menú de pausa también es hijo del HUD.
	ocultos.clear()
	for elemento in [j.hud.reloj, j.hud.atajo]:
		if elemento.visible:
			elemento.hide()
			ocultos.append(elemento)
	if not j.ui.saltar_plano.is_connected(saltar):
		j.ui.saltar_plano.connect(saltar)
	# El sol de la tarde no entra a una casa cerrada: mientras dura el plano no alumbra.
	var sol = j.desvio.luz.sol if j.desvio.luz else null
	if sol:
		_sol_antes = sol.visible
		sol.hide()
	_casa.show()
	_omitiendo = false
	campo.look_at_from_position(LUGAR + OJO, LUGAR + MIRADA)
	campo.current = true
	avanzar(0.)


## Quien juega pasa el plano: va derecho al fundido.
func saltar():
	if j and j.ui.modo == "plano" and t < FUNDE:
		_saltar = true


## Devuelve true cuando el plano terminó y hay que cerrar().
func avanzar(dt: float) -> bool:
	var antes := t
	t += dt
	if _saltar:
		_saltar = false
		_omitiendo = true
		_negro_al_saltar = j.direccion.velo.color.a
		t = maxf(t, FUNDE)
		j.hud.aviso("")
	if t < CORTE:
		if not _omitiendo:
			_encuadrar()
			if _dicho == 0 and t >= TEXTO_CAMA and t < MESA:
				_dicho = 1
				j.hud.aviso(Copy.t("martes.casa_cama"), 4.2, 2)
			if _dicho < 2 and t >= TEXTO_MOCHILA and t < FUNDE:
				_dicho = 2
				j.hud.aviso(Copy.t("martes.casa_mochila"), 3.4, 2)
		var negro := _negro_al_saltar if _omitiendo else 1. - smoothstep(0., 1.2, t)
		j.direccion.oscurecer(lerpf(negro, 1., smoothstep(FUNDE, CORTE - .35, t)))
		j.direccion.volumen(lerpf(-60., -12., smoothstep(FUNDE, CORTE, t)))
		return false
	if antes < CORTE:
		_soltar_casa()
		j.nico.cam.current = true
		if not _omitiendo:
			j.sonido.cuerpo("portazo")
	j.direccion.volumen(lerpf(-12., 0., smoothstep(CORTE, FIN, t)))
	j.direccion.oscurecer(1. - smoothstep(CORTE + .12, FIN - .1, t))
	return t >= FIN


## Cada plano recorre unos centímetros. La curva depende de los segundos de la escena.
func _encuadrar():
	var ojo: Vector3
	var mira: Vector3
	if t < MESA:
		var u := smoothstep(0., MESA, t)
		ojo = OJO.lerp(Vector3(1.32, 1.33, 2.11), u)
		mira = MIRADA.lerp(Vector3(.37, .68, -.53), u)
		campo.fov = 50.
	elif t < SILLA:
		var u := smoothstep(MESA, SILLA, t)
		ojo = Vector3(-.40, 1.19, -.045).lerp(Vector3(-.34, 1.16, -.07), u)
		mira = Vector3(-.38, .78, -.38).lerp(Vector3(-.356, .78, -.38), u)
		campo.fov = 33.
	else:
		var u := smoothstep(SILLA, FUNDE, t)
		ojo = Vector3(.15, 1.08, .89).lerp(Vector3(.22, 1.005, .73), u)
		mira = Vector3(.44, .74, -.21)
		campo.fov = 36.
	campo.look_at_from_position(LUGAR + ojo, LUGAR + mira)


func _soltar_casa():
	_casa.hide()
	j.hud.aviso("")
	var sol = j.desvio.luz.sol if j.desvio.luz else null
	if sol:
		sol.visible = _sol_antes


func cerrar():
	if _casa.visible:
		_soltar_casa()
	j.nico.cam.current = true
	j.direccion.oscurecer(0.)
	j.direccion.volumen(0.)
	j.ui.limpiar()
	for elemento in ocultos:
		elemento.show()
	ocultos.clear()
	ubicar(j)
