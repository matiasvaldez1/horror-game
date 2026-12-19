extends RefCounted
## El plano de apertura del martes: la casa de los abuelos, cerrada desde 2002. Plano fijo, no jugable, de
## unos veinte segundos: los muebles con sábanas, el colchón en el piso, la persiana baja; en la mesa, las
## llaves y el Nokio apagado; en la silla, la mochila bordó. Dos textos; en el segundo, la mano de Nico
## levanta la mochila. Corta al playón, con Nico parado junto al auto.
## La casa no se juega ni existe en el pueblo: es un decorado chico, lejos y bajo el piso, que se arma una
## vez (montar) y queda oculto. No tiene luz con sombra ni nada que corra fuera del plano.
const Copy = preload("res://copy.gd")
## Dónde queda Nico al cortar: junto a su auto, al costado del depósito, mirando la puerta de servicio.
const PIE := Vector3(10.6, .025, 6.4)
const MIRA := Vector3(8.6, 1.2, 2.7)
## Segundos: los dos textos, la mano, el fundido, el corte a la vista de Nico y el final.
const TEXTO_CAMA := 2.6
const TEXTO_MOCHILA := 10.4
const MANO := 12.2
const FUNDE := 17.6
const CORTE := 19.4
const FIN := 20.8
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
var _brazo: Node3D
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
	g.box(fijo, Vector3(-.22, .779, -.42), Vector3(.047, .018, .108), "#2d3340", false, 0.0, .35)
	g.box(fijo, Vector3(-.213, .789, -.44), Vector3(.034, .002, .036), "#050607", false, 0.0, .35)
	g.box(fijo, Vector3(-.229, .789, -.39), Vector3(.03, .002, .04), "#474e5c", false, 0.0, .35)
	g.cyl(fijo, Vector3(-.5, .773, -.36), .016, .004, "#a5a699", 10)
	for k in 2:
		g.box(
			fijo, Vector3(-.47 + k * .02, .774, -.33 + k * .012), Vector3(.012, .003, .05), "#b9b6a8", false, 0., .5 - k
		)
	g.box(fijo, Vector3(-.535, .775, -.375), Vector3(.03, .006, .02), "#1f2226", false, 0.0, .8)
	g.fundir(fijo)
	# En la silla, la mochila bordó: la misma que después va al armario (cosas_nico.gd).
	_mochila = Node3D.new()
	_casa.add_child(_mochila)
	_mochila.position = Vector3(.52, .47, -.24)
	_mochila.rotation.y = -.35
	g.box(_mochila, Vector3(0, .2, 0), Vector3(.3, .4, .17), BORDO)
	g.box(_mochila, Vector3(0, .13, .095), Vector3(.22, .2, .03), "#6e1f2b")
	g.box(_mochila, Vector3(0, .21, .112), Vector3(.2, .012, .006), "#8d8b82")
	for lado in [-1, 1]:
		g.box(_mochila, Vector3(lado * .09, .22, -.09), Vector3(.04, .34, .012), "#3b1218")
	g.box(_mochila, Vector3(0, .425, -.02), Vector3(.09, .05, .02), "#3b1218")
	g.fundir(_mochila)
	# El brazo de Nico: la manga de la campera y la mano. Entra de abajo, del lado de la cámara.
	_brazo = Node3D.new()
	_casa.add_child(_brazo)
	g.box(_brazo, Vector3(0, 0, .32), Vector3(.1, .09, .5), "#39404b")
	g.box(_brazo, Vector3(0, 0, .04), Vector3(.075, .06, .1), "#c39a7e")
	g.box(_brazo, Vector3(0, -.03, -.03), Vector3(.07, .03, .06), "#b88f74")
	g.fundir(_brazo)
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
	_mochila.position = Vector3(.52, .47, -.24)
	_mochila.rotation = Vector3(0, -.35, 0)
	_brazo.hide()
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
		t = maxf(t, FUNDE)
	if t < CORTE:
		if _dicho == 0 and t >= TEXTO_CAMA and t < FUNDE:
			_dicho = 1
			j.hud.aviso(Copy.t("martes.casa_cama"), 6.4, 2)
		if _dicho == 1 and t >= TEXTO_MOCHILA and t < FUNDE:
			_dicho = 2
			j.hud.aviso(Copy.t("martes.casa_mochila"), 5.6, 2)
		_levantar(clampf((t - MANO) / 3.4, 0., 1.))
		j.direccion.oscurecer(maxf(1. - smoothstep(0., 1.8, t), smoothstep(FUNDE, CORTE - .2, t)))
		return false
	if antes < CORTE:
		_soltar_casa()
		j.nico.cam.current = true
		j.direccion.volumen(0.)
	j.direccion.oscurecer(1. - smoothstep(CORTE, FIN - .1, t))
	return t >= FIN


## La mano entra, agarra la manija y se lleva la mochila para arriba, fuera del cuadro.
func _levantar(u: float):
	_brazo.visible = u > 0.
	if u <= 0.:
		return
	var manija := Vector3(.52, .93, -.26)
	var entra := smoothstep(0., .34, u)
	var sube := smoothstep(.42, 1., u)
	var desde := Vector3(1.15, .55, 1.3)
	var mano: Vector3 = desde.lerp(manija, entra) + Vector3(.25, .95, .75) * sube
	_brazo.position = mano
	_brazo.look_at(LUGAR + mano + (manija - desde), Vector3.UP)
	_mochila.position = Vector3(.52, .47, -.24) + Vector3(.25, .95, .75) * sube
	_mochila.rotation.z = -.5 * sube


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
