extends Node3D
## Lo que rodea a la estación y hace que El Tala parezca habitado (3.0): las casas de enfrente con gente
## detrás de las cortinas, el poste de tablas frente a la estación (El Tala, el kiosco, la miel, las
## picadas), el cartel de la granja, las tablas de algarrobo del puesto de picadas, el campanario de la
## capilla, la luz roja de la antena de la FM, los caminos de tierra, el monte que cierra el campo y el
## lugar guardado para la laguna. Las sierras de Comechingones van pintadas en el cielo (desvio_luz.gd):
## no cuestan geometría ni pasan por la niebla.
##
## Lo quieto va a los lotes por celda de afueras.gd; lo que se mueve, en sectores de j.cercania (ver
## docs/Rendimiento.md). Coordenadas del mundo: el norte es -Z y la ruta corre en Z = -23.
const Copy = preload("res://copy.gd")
const Tramos = preload("res://tramos.gd")
const Relieve = preload("res://relieve.gd")

## La laguna con muelle (la arma la tanda C): al sur del pueblo, pasando el último alambrado, por la huella
## que sale de Los Talas. El monte la rodea y deja libre la boca del camino. Ver docs/diseno/GUION-3.0.md.
const LAGUNA := Rect2(60, 146, 48, 32)
const MUELLE := Vector3(80, 0, 147)
## Casas de enfrente nuevas, del otro lado de la ruta: [centro, ancho, fondo, color, techo de tejas].
## El frente mira a la ruta (+Z). La del oeste tiene la tele prendida hasta tarde; la del molino se acuesta.
const CASAS := [
	[Vector3(-54, 0, -40), 7.0, 5.6, "#8e8670", false],
	[Vector3(77, 0, -40.5), 6.4, 5.6, "#7c8478", true],
]
## Ventanas de los ranchos de la estancia (la luz ámbar la pone playa.gd), con el vidrio en Z = -40.9.
const RANCHOS := [-17.3, -15.4, 21.0, 22.28]
## Puertas de los ranchos (afueras._galeria), para golpear.
const PUERTAS_RANCHO := [Vector3(-18.46, 1.0, -41.0), Vector3(19.91, 1.0, -41.0)]
## Poste de tablas frente a la estación, sobre la banquina norte, mirando al playón.
const POSTE := Vector3(8, 0, -29.7)
const GRANJA := Vector3(53.8, 0, 12.2)
## Caballete con las tablas de algarrobo, al costado del puesto de picadas (chacra.gd, z = 19).
const TABLAS := Vector3(45.25, 0, 21.15)
## Campanario pegado al costado sur de la capilla (afueras._plaza, centro 86, 70).
const CAMPANARIO := Vector3(83.4, 0, 74.6)
const ANTENA := Vector3(70, 11.0, 47.5)
## Franjas del monte (talas y algún caldén) detrás del alambrado del perímetro: [zona, metros entre árboles].
const MONTE := [
	[Rect2(-114, -98, 286, 16), 4.2],
	[Rect2(-116, -82, 14, 49), 3.4],
	[Rect2(156, -82, 16, 49), 3.4],
	[Rect2(-116, -13, 14, 95), 3.4],
	[Rect2(-102, 66, 104, 14), 3.6],
	[Rect2(2, 30, 13, 182), 3.4],
	[Rect2(152, -13, 16, 225), 3.4],
	[Rect2(14, 194, 140, 16), 3.2],
	[Rect2(14, 140, 28, 54), 4.4],
	[Rect2(114, 140, 38, 54), 4.0],
]
## Bocas que el monte deja libres: la ruta, el camino de tierra hacia el sur y la laguna con su orilla.
const BOCAS := [Rect2(-130, -34, 320, 22), Rect2(44, 135, 12, 90)]
const SILUETA := "#120d0a"


## Una ventana con alguien adentro: dos paños de cortina, una silueta que cruza o se asoma y, en las
## casas nuevas, la luz propia (los ranchos usan la de playa.gd).
class Ventana:
	var raiz: Node3D
	var sector := ""
	## Medio ancho y medio alto del hueco libre (sin el marco).
	var hueco := Vector2(.49, .4)
	var luz: MeshInstance3D
	var cortinas: Array[MeshInstance3D] = []
	var silueta: MeshInstance3D
	var ancho_cortina := .3
	var trasnoche := false
	var tele := false
	var prendida := true
	var espera := 6.0
	var modo := ""
	var t := 0.0
	var dura := 1.0
	var lado := 1.0
	## Segundos que queda apagada después de golpear de noche.
	var callada := 0.0


var j
var af
var g
var azar := RandomNumberGenerator.new()
var ventanas: Array[Ventana] = []
var campana_nodo: Node3D
var antena: MeshInstance3D
var al_aire: MeshInstance3D
var ropa: Array[Node3D] = []
var arboles := 0
## Para quien quiera un silencio en el pueblo (terror): apaga la baliza roja de la antena hasta que vuelva a false.
var baliza_apagada := false
## El pueblo sin corriente (un apagón): lo avisa la corriente y nadie más lo cambia.
var sin_red := false
## Dónde quedó cada copa y cada tronco del monte (las pruebas lo leen: sin pantalla, la MultiMesh no guarda nada).
var monte_puntos := PackedVector2Array()
var _campana_t := INF
var _golpes := {}
var _luz_casa: StandardMaterial3D
var _luz_tele: StandardMaterial3D
var _apagada: StandardMaterial3D
var _cortina: StandardMaterial3D
var _t := 0.0
var _tele_t := 0.0


## Antes de cerrar el mapa de alumbrado de afueras: el resplandor de las ventanas nuevas en el piso.
## Las fachadas de las casas nuevas van acá porque su farolito de la galería pinta ese mapa.
func reservar(afueras) -> void:
	for i in CASAS.size():
		var c: Array = CASAS[i]
		var centro: Vector3 = c[0]
		var fondo: float = c[2]
		afueras._fachada(Transform3D(Basis.IDENTITY, centro), c[1], fondo, 2.7, _variante(i))
		afueras._manchon(centro + Vector3(c[1] * .18, 0, fondo * .5 + .8), Vector2(3.6, 3.6), Color(.3, .21, .1))


func _variante(casa: int) -> int:
	return 2 if casa == 0 else 0


func montar(afueras) -> void:
	af = afueras
	j = af.j
	g = af.g
	name = "caserio"
	azar.seed = 662
	j.corriente.registrar("pueblo", func(hay: bool): sin_red = not hay)
	_materiales()
	af.TEXTOS["af_frente"] = [Copy.t("afueras.frente.accion"), Copy.t("afueras.frente")]
	af.TEXTOS["af_granja"] = [Copy.t("afueras.granja.accion"), Copy.t("afueras.granja")]
	af.TEXTOS["af_tablas"] = [Copy.t("afueras.tablas.accion"), Copy.t("afueras.tablas")]
	af.TEXTOS["af_campanario"] = [Copy.t("afueras.campanario.accion"), Copy.t("afueras.campanario")]
	_poste_frente()
	_granja()
	_tablas()
	_campanario()
	_antena()
	_caminos()
	for i in CASAS.size():
		_casa(i)
	_ranchos()
	_monte()
	j.cercania.mirador("enfrente", Vector3(2.0, 1.6, -14.0), Vector3(4.0, 1.8, -40.0))
	j.cercania.mirador("campanario", Vector3(70.0, 1.6, 79.0), Vector3(83.4, 6.0, 74.6))


func _materiales() -> void:
	_luz_casa = StandardMaterial3D.new()
	_luz_casa.emission_enabled = true
	_luz_casa.roughness = .92
	_luz_tele = _luz_casa.duplicate()
	_apagada = g.material(af.VIDRIO)
	_cortina = StandardMaterial3D.new()
	_cortina.albedo_color = Color("#b79466")
	_cortina.emission_enabled = true
	_cortina.emission = Color("#d29a55")
	_cortina.roughness = .92
	for m in [_luz_casa, _luz_tele, _cortina]:
		g.precalentar(m)


# --- Carteles ---


## Dos postes de quebracho con la tabla del pueblo arriba y tres flechas que apuntan al camino de tierra.
func _poste_frente() -> void:
	var t := Transform3D(Basis.IDENTITY, POSTE)
	for x in [-1.25, 1.25]:
		af._pt(t, Vector3(x, 2.05, -.08), Vector3(.14, 4.1, .14), af.QUEBRACHO)
		af._solido(t * Vector3(x, 1, -.08), Vector3(.25, 2, .25))
	# Travesaño de arriba con dos riendas de alambre: el poste ya se venció una vez.
	af._pt(t, Vector3(0, 4.0, -.08), Vector3(2.9, .09, .09), af.QUEBRACHO)
	for x in [-1.25, 1.25]:
		af._t3(t * Vector3(x, 3.6, -.08), t * Vector3(x * 1.4, 0, -1.6), .012, af.ALAMBRE)
	af._letrero("frente_tala", t * Vector3(0, 3.42, .0), 0.0)
	var flechas := [
		["frente_kiosco", 2.62, .12, .012], ["frente_miel", 2.08, -.08, -.02], ["frente_picadas", 1.52, .05, .025]
	]
	_respaldo(t, Vector3(0, 3.42, 0), g.tam_cartel("frente_tala"), false)
	for f in flechas:
		var tabla: MeshInstance3D = af._letrero(f[0], t * Vector3(f[2], f[1], .0), 0.0)
		tabla.rotation.z = f[3]
		_respaldo(t, Vector3(f[2], f[1], 0), g.tam_cartel(f[0]), true, f[3])
	g.action(af, t * Vector3(0, 2.4, .25), Vector3(2.8, 2.6, .5), "af_frente", af.TEXTOS.af_frente[0])


func _granja() -> void:
	var yaw := -PI / 2
	var t := Transform3D(Basis(Vector3.UP, yaw), GRANJA)
	for x in [-.7, .7]:
		af._pt(t, Vector3(x, .95, -.05), Vector3(.1, 1.9, .1), af.QUEBRACHO)
	af._solido(GRANJA + Vector3.UP, Vector3(1.7, 2, .3), yaw)
	af._letrero("granja_tala", t * Vector3(0, 1.42, .0), yaw)
	_respaldo(t, Vector3(0, 1.42, 0), g.tam_cartel("granja_tala"), false)
	# Debajo, la lata de los huevos con la tapa atada.
	af._pt(t, Vector3(.45, .5, .12), Vector3(.28, .32, .28), "#9a9a8e")
	af._pt(t, Vector3(.45, .675, .12), Vector3(.3, .03, .3), "#6f6a5e")
	var area: Area3D = g.action(af, t * Vector3(0, 1.3, .2), Vector3(1.9, 1.4, .4), "af_granja", af.TEXTOS.af_granja[0])
	area.rotation.y = yaw
	af._evitar.append(Rect2(GRANJA.x - .6, GRANJA.z - 1.0, 1.2, 2.0))


## Caballete de palos con las tablas de picar paradas, para vender. Mira a la calle (+X).
func _tablas() -> void:
	var t := Transform3D(Basis(Vector3.UP, PI / 2), TABLAS)
	for x in [-.55, .55]:
		af._t3(t * Vector3(x, 0, -.35), t * Vector3(x, 1.05, -.05), .05, "#5a3d27")
		af._t3(t * Vector3(x, 0, .25), t * Vector3(x, 1.05, -.05), .05, "#5a3d27")
	af._pt(t, Vector3(0, .36, .12), Vector3(1.25, .05, .06), "#5a3d27")
	var tonos := ["#8c5a36", "#7a4a2c", "#94643d", "#6f4128", "#86553a"]
	for i in 5:
		var x := -.46 + i * .23
		var alto := .44 + .06 * (i % 3)
		var giro := Basis(Vector3.RIGHT, -.3) * Basis(Vector3.FORWARD, .03 * (i - 2))
		af._pt(t, Vector3(x, .38 + alto * .5, .19 - .02 * i), Vector3(.2, alto, .022), tonos[i], giro)
		af._pt(t, Vector3(x, .4 + alto + .05, .19 - .02 * i - .03), Vector3(.07, .1, .022), tonos[i], giro)
	af._letrero("tablas_precio", t * Vector3(0, 1.0, .03), PI / 2)
	af._solido(TABLAS + Vector3.UP * .5, Vector3(.7, 1, 1.3))
	af._evitar.append(Rect2(TABLAS.x - .5, TABLAS.z - .8, 1.0, 1.6))
	g.action(af, TABLAS + Vector3(.3, .8, 0), Vector3(.7, .9, 1.4), "af_tablas", af.TEXTOS.af_tablas[0])


## El revés de una tabla pintada: madera sin pintar, un poco más chica para que no asome por la punta.
func _respaldo(t: Transform3D, centro: Vector3, tam: Vector2, punta: bool, giro := 0.0) -> void:
	var corte := minf(.45 * tam.y, .25 * tam.x) if punta else 0.0
	var ancho := tam.x - corte - .04
	var p := centro + Vector3(-corte * .5, 0, -.014)
	af._pt(t, p, Vector3(ancho, tam.y - .04, .022), "#5f4630", Basis(Vector3.BACK, giro))


# --- Campanario y antena ---


## Torre de ladrillo revocado con cuatro pilares, techito a cuatro aguas y la campana colgada de un
## travesaño. La campana se hamaca cuando la capilla toca (campo_sonoro llama a campana()).
func _campanario() -> void:
	var c := CAMPANARIO
	var lado := 1.8
	af._p(c + Vector3(0, 3.3, 0), Vector3(lado, 6.6, lado), "#aea692")
	af._p(c + Vector3(0, .3, 0), Vector3(lado + .08, .6, lado + .08), "#7f7766")
	af._p(c + Vector3(0, 6.66, 0), Vector3(lado + .2, .14, lado + .2), "#c3ad8c")
	for x in [-1, 1]:
		for z in [-1, 1]:
			af._p(c + Vector3(x * .74, 7.6, z * .74), Vector3(.32, 1.8, .32), "#aea692")
	af._p(c + Vector3(0, 8.56, 0), Vector3(lado + .2, .14, lado + .2), "#c3ad8c")
	# Techo a cuatro aguas: dos cajas giradas que de lejos hacen la pirámide.
	for giro in [0.0, PI / 4]:
		af._p(c + Vector3(0, 8.95, 0), Vector3(1.3, .65, 1.3), "#6a3426", Basis(Vector3.UP, giro))
	af._p(c + Vector3(0, 9.45, 0), Vector3(.5, .4, .5), "#6a3426")
	af._p(c + Vector3(0, 10.0, 0), Vector3(.07, .8, .07), "#2c2c2c")
	af._p(c + Vector3(0, 10.15, 0), Vector3(.4, .07, .07), "#2c2c2c")
	af._p(c + Vector3(0, 8.32, 0), Vector3(1.5, .1, .1), "#3a2d22")
	# La puertita de abajo, con candado, y la soga atada a un clavo.
	af._p(c + Vector3(-lado * .5 - .02, 1.0, 0), Vector3(.04, 1.9, .8), "#4a3424")
	af._p(c + Vector3(-lado * .5 - .06, 1.0, .3), Vector3(.04, .09, .06), "#8b8a82")
	af._solido(c + Vector3(0, 2, 0), Vector3(lado, 4, lado))
	var raiz: Node3D = j.cercania.sector("campanario", Rect2(c.x - 2, c.z - 2, 4, 4), 90.0)
	campana_nodo = Node3D.new()
	campana_nodo.name = "campana"
	raiz.add_child(campana_nodo)
	campana_nodo.position = c + Vector3(0, 8.24, 0)
	var bronce := "#6b5a35"
	var cuerpo: MeshInstance3D = g.cyl(campana_nodo, Vector3(0, -.36, 0), .28, .5, bronce, 10)
	cuerpo.mesh = cuerpo.mesh.duplicate()
	cuerpo.mesh.top_radius = .55
	g.cyl(campana_nodo, Vector3(0, -.62, 0), .31, .06, bronce, 10)
	g.cyl(campana_nodo, Vector3(0, -.08, 0), .14, .1, bronce, 8)
	g.box(campana_nodo, Vector3(0, -.62, 0), Vector3(.05, .22, .05), "#2e2a24")
	# La soga baja por adentro de la torre hasta la puertita.
	var soga: MeshInstance3D = g.box(campana_nodo, Vector3(.1, -1.5, 0), Vector3(.025, 1.8, .025), "#8f7a55")
	soga.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.action(af, c + Vector3(-lado * .5 - .3, 1.2, 0), Vector3(.5, 2, 1.6), "af_campanario", af.TEXTOS.af_campanario[0])
	af._evitar.append(Rect2(c.x - 1.1, c.z - 1.1, 2.2, 2.2))


## La capilla toca: la campana se hamaca unos segundos y se queda quieta.
func campana() -> void:
	_campana_t = 0.0


## Luz roja de balizamiento arriba de la antena de la FM (se ve desde el playón de noche) y la lamparita
## de «al aire» al lado de la puerta, que se apaga cuando la radio deja de transmitir.
func _antena() -> void:
	# Sin niebla: de noche, desde el playón, es lo único del pueblo que se ve entre la lluvia.
	var baliza := StandardMaterial3D.new()
	baliza.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	baliza.disable_fog = true
	baliza.albedo_color = Color("#ff3a22")
	g.precalentar(baliza)
	antena = g.box(self, ANTENA, Vector3(.32, .32, .32), "#ff2a1a")
	antena.material_override = baliza
	antena.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	antena.visible = false
	al_aire = g.box(self, Vector3(68.9, 2.05, 50.18), Vector3(.12, .08, .04), "#ff4a2a", false, 1.6)
	al_aire.visibility_range_end = 30.0


# --- Caminos de tierra ---


## Una huella de tierra entre `puntos` (en el plano), a pedazos un poco torcidos. `surcos` agrega las dos
## marcas de las ruedas; `quitar` saca el pasto de encima.
func huella(puntos: Array, ancho: float, surcos := false, quitar := true) -> void:
	for k in puntos.size() - 1:
		var a: Vector2 = puntos[k]
		var b: Vector2 = puntos[k + 1]
		var largo := a.distance_to(b)
		var n := maxi(1, ceili(largo / 1.3))
		var rumbo := atan2(b.x - a.x, b.y - a.y)
		for i in n:
			var p := a.lerp(b, (i + .5) / n)
			var giro := Basis(Vector3.UP, rumbo + azar.randf_range(-.08, .08))
			var w := ancho * azar.randf_range(.8, 1.15)
			var tono: String = af.TIERRA if i % 3 else "#463b2c"
			af._p(Vector3(p.x, -.088, p.y), Vector3(w, .03, largo / n + .2), tono, giro, "suelo")
			if surcos:
				for d in [-1, 1]:
					var q: Vector3 = Vector3(p.x, -.07, p.y) + giro * Vector3(d * w * .28, 0, 0)
					af._p(q, Vector3(.22, .01, largo / n + .1), "#2f281f", giro, "suelo")
		if quitar:
			var caja := Rect2(a, Vector2.ZERO).expand(b).grow(ancho * .6)
			af._evitar.append(caja)


func _caminos() -> void:
	# El atajo de los que vienen a pie: del alambrado caído frente al playón a la espalda de los puestos.
	huella([Vector2(31, -16), Vector2(35.5, -6.5), Vector2(40.5, 3.5), Vector2(43.2, 9.6)], .9)
	# Enfrente, por el tramo de alambrado volteado, hasta la casa del molino.
	huella([Vector2(66, -32.6), Vector2(71, -34.6), Vector2(75.6, -37.4)], 1.0)
	# De la senda de la estancia a la casa del oeste, bordeando el arado.
	huella([Vector2(-21.6, -38), Vector2(-36, -34.6), Vector2(-56.1, -37.6)], 1.0)
	# Huella de los tambos: de la calle del fondo hacia el este, hasta el monte.
	huella([Vector2(98, 101), Vector2(114, 103.5), Vector2(129.6, 104.8)], 2.6, true)
	huella([Vector2(130.4, 104.8), Vector2(141, 106.5), Vector2(153, 108)], 2.6, true, false)
	# Huella de la laguna: sale del camino de tierra pasando el último alambrado y baja al muelle.
	huella(
		[Vector2(50, 139), Vector2(60, 141.5), Vector2(71, 144), Vector2(MUELLE.x, MUELLE.z - 1.5)], 2.8, true, false
	)


# --- Casas de enfrente ---


func _casa(i: int) -> void:
	var datos: Array = CASAS[i]
	var c: Vector3 = datos[0]
	var ancho: float = datos[1]
	var fondo: float = datos[2]
	var color: String = datos[3]
	var tejas: bool = datos[4]
	var t := Transform3D(Basis.IDENTITY, c)
	var alto := 2.7
	af._pt(t, Vector3(0, alto * .5, 0), Vector3(ancho, alto, fondo), color)
	af._pt(t, Vector3(0, .3, fondo * .5 + .01), Vector3(ancho + .02, .6, .02), "#4f4a42")
	af._solido(t * Vector3(0, 1.4, 0), Vector3(ancho, 2.8, fondo))
	if tejas:
		for d in [-1, 1]:
			af._pt(
				t,
				Vector3(0, alto + .615, d * fondo * .26),
				Vector3(ancho + .5, .1, fondo * .6),
				"#6a3426",
				Basis(Vector3.RIGHT, .4 * d)
			)
			var corte := Basis.IDENTITY
			corte.z.y = -tan(.4) * d
			var medio := fondo * .5
			for lado in [-1, 1]:
				af._pt(
					t,
					Vector3(lado * (ancho * .5 - .075), alto - .01, d * medio * .5),
					Vector3(.13, tan(.4) * medio + .06, medio),
					color,
					corte
				)
		af._pt(t, Vector3(0, alto + 1.29, 0), Vector3(ancho + .58, .115, .19), "#894531")
	else:
		af._pt(t, Vector3(0, alto + .08, .1), Vector3(ancho + .5, .08, fondo + .5), af.CHAPA, Basis(Vector3.RIGHT, .05))
	var puerta := -ancho * .3
	af._puerta(t, Vector3(puerta, 1.0, fondo * .5 + .02), "#3a2b20" if i == 0 else "#2f3a33")
	af._azotea(t, ancho, alto + (1.05 if tejas else .1), _variante(i))
	var hueco := Vector3(ancho * .18, 1.45, fondo * .5 + .025)
	af._abertura(t, hueco, false, af.LUZ)
	af._evitar.append(Rect2(c.x - ancho * .5 - 1.5, c.z - fondo * .5 - 1.5, ancho + 3, fondo + 4.5))
	var a: Area3D = g.action(
		af,
		t * Vector3(puerta, 1.0, fondo * .5 + .15),
		Vector3(1.0, 2.0, .3),
		"enfrente_puerta",
		Copy.t("enfrente.puerta.accion")
	)
	a.set_meta("casa", i)
	var zona := Rect2(c.x - ancho * .5 - 6, c.z - fondo * .5, ancho + 12, fondo + 8)
	var id := "enfrente_%d" % i
	var raiz: Node3D = j.cercania.sector(id, zona, 120.0)
	var v := _ventana(raiz, t * Transform3D(Basis.IDENTITY, hueco), Vector2(.49, .4), .3, true)
	v.sector = id
	v.trasnoche = i == 0
	v.tele = i == 0
	if i == 0:
		_tendedero(raiz, c + Vector3(ancho * .5 + 1.6, 0, -1.6))
		# La bici de alguien apoyada en la pared y la garrafa al lado de la puerta.
		af._pt(t, Vector3(ancho * .5 + .2, .45, .8), Vector3(.06, .62, 1.55), "#3b4f6a", Basis(Vector3.FORWARD, .25))
		for z in [.15, 1.45]:
			af._pt(t, Vector3(ancho * .5 + .2, .33, z), Vector3(.05, .62, .62), "#1c1c1c")
		af._pt(t, Vector3(puerta + .85, .3, fondo * .5 + .3), Vector3(.32, .6, .32), "#c4422f")
	else:
		# Un banco de cemento y un tacho de 200 litros cortado como parrilla.
		af._pt(t, Vector3(ancho * .26, .4, fondo * .5 + 1.1), Vector3(1.4, .08, .38), "#8d887d")
		for x in [-.55, .55]:
			af._pt(t, Vector3(ancho * .26 + x, .2, fondo * .5 + 1.1), Vector3(.14, .4, .32), "#8d887d")
		af._pt(t, Vector3(-ancho * .5 - .9, .45, 1.2), Vector3(.6, .9, .6), af.OXIDO)


## Alambre entre dos palos con ropa colgada que se mueve con el viento (en el sector de la casa).
func _tendedero(raiz: Node3D, desde: Vector3) -> void:
	var largo := 4.6
	for z in [0.0, largo]:
		af._p(desde + Vector3(0, .95, z), Vector3(.08, 1.9, .08), af.QUEBRACHO)
	af._p(desde + Vector3(0, 1.82, largo * .5), Vector3(.012, .012, largo), af.ALAMBRE)
	var prendas := [
		[.5, Vector2(.55, .7), "#b8b2a2"],
		[1.25, Vector2(.42, .5), "#7d2f2a"],
		[1.95, Vector2(.75, .45), "#d9d6cc"],
		[2.8, Vector2(.4, .78), "#2f3d57"],
		[3.55, Vector2(.48, .38), "#c9a24b"],
	]
	for p in prendas:
		var pivote := Node3D.new()
		raiz.add_child(pivote)
		pivote.position = desde + Vector3(0, 1.82, p[0])
		var tam: Vector2 = p[1]
		var tela: MeshInstance3D = g.box(pivote, Vector3(0, -tam.y * .5, 0), Vector3(.02, tam.y, tam.x), p[2])
		tela.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ropa.append(pivote)


## Arma una ventana habitada en `marco` (origen en el vidrio, +Z hacia afuera).
func _ventana(raiz: Node3D, marco: Transform3D, hueco: Vector2, ancho_cortina: float, con_luz: bool) -> Ventana:
	var v := Ventana.new()
	v.raiz = Node3D.new()
	raiz.add_child(v.raiz)
	v.raiz.transform = marco
	v.hueco = hueco
	v.ancho_cortina = ancho_cortina
	var paso := .006 if con_luz else .004
	if con_luz:
		v.luz = g.box(v.raiz, Vector3(0, 0, paso * 3.3), Vector3(hueco.x * 2, hueco.y * 2, .004), af.LUZ)
		v.luz.material_override = _luz_casa
		v.luz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var silueta_alto := hueco.y * 1.5
	v.silueta = g.box(
		v.raiz, Vector3(0, -hueco.y + silueta_alto * .5, paso * 4.3), Vector3(hueco.x * .6, silueta_alto, .003), SILUETA
	)
	v.silueta.visible = false
	for d in [-1.0, 1.0]:
		var paño: MeshInstance3D = g.box(
			v.raiz,
			Vector3(d * (hueco.x - ancho_cortina * .5), 0, paso * 5.3),
			Vector3(ancho_cortina, hueco.y * 2, .004),
			"#b79466"
		)
		paño.material_override = _cortina
		paño.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		v.cortinas.append(paño)
	for n in v.raiz.get_children():
		n.visibility_range_end = 70.0
	v.espera = azar.randf_range(4, 14)
	ventanas.append(v)
	return v


func _ranchos() -> void:
	var raiz: Node3D = j.cercania.sector("ranchos", Rect2(-20, -47, 45, 6), 90.0)
	for x in RANCHOS:
		var v := _ventana(raiz, Transform3D(Basis.IDENTITY, Vector3(x, 1.79, -40.9)), Vector2(.19, .14), .09, false)
		v.sector = "ranchos"
	for k in PUERTAS_RANCHO.size():
		var a: Area3D = g.action(
			af,
			PUERTAS_RANCHO[k] + Vector3(0, 0, .25),
			Vector3(1.0, 2.0, .3),
			"enfrente_puerta",
			Copy.t("enfrente.puerta.accion")
		)
		a.set_meta("casa", CASAS.size() + k)


# --- Monte ---


## Talas y caldenes en MultiMesh: una malla de copas y otra de troncos por franja, sin sombra ni cuerpos
## (todo queda del otro lado de los alambrados y de los muros de afueras).
func _monte() -> void:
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
	corteza.albedo_color = Color("#2a231c")
	corteza.roughness = 1.0
	corteza.metallic_specular = 0.0
	copa.material = hojas
	tronco.material = corteza
	var verdes := [Color("#2d3a24"), Color("#34422a"), Color("#3c4a2c"), Color("#474f30"), Color("#55543a")]
	for franja in MONTE:
		var zona: Rect2 = franja[0]
		var paso: float = franja[1]
		var copas: Array = []
		var troncos: Array[Transform3D] = []
		var x := zona.position.x
		while x < zona.end.x:
			var z := zona.position.y
			while z < zona.end.y:
				var p := Vector2(x + azar.randf_range(-.4, .4) * paso, z + azar.randf_range(-.4, .4) * paso)
				z += paso * azar.randf_range(.8, 1.2)
				if not zona.has_point(p) or _libre(p) or azar.randf() < .12:
					continue
				var mata := azar.randf() < .38
				var h := azar.randf_range(1.0, 1.8) if mata else azar.randf_range(3.2, 5.4)
				var r := azar.randf_range(.8, 1.4) if mata else azar.randf_range(1.8, 3.0)
				var tono: Color = verdes[azar.randi_range(0, verdes.size() - 1)] * azar.randf_range(.88, 1.08)
				var pie := Vector3(p.x, Relieve.altura(p.x, p.y) - .1, p.y)
				# En las crestas y las faldas del relieve el monte no sube (relieve.gd): se tiran los mismos
				# dados y el árbol no se planta, así el resto del monte queda sembrado igual.
				var pelado := Relieve.pelado(p.x, p.y)
				# Y el de enfrente toma el verde de noviembre (relieve.verdor): los dados son los mismos.
				tono *= Relieve.verdor(p)
				var giro := Basis(Vector3.UP, azar.randf() * TAU)
				if not mata:
					var eje := Vector3(azar.randf_range(-1, 1), 0, azar.randf_range(-1, 1)).normalized()
					var inclina := Basis(eje, azar.randf_range(.02, .14))
					var grueso := azar.randf_range(.13, .24)
					if not pelado:
						troncos.append(
							Transform3D(
								(inclina * giro).scaled(Vector3(grueso, h * .6, grueso)), pie + Vector3.UP * h * .3
							)
						)
				var alto := azar.randf_range(.6, .85)
				var centro := pie + Vector3.UP * (h - r * .25 if not mata else h * .5)
				var forma := Vector3(r, r * alto, r * azar.randf_range(.8, 1.1))
				if not pelado:
					copas.append([Transform3D(giro.scaled(forma), centro), tono])
				if not mata and azar.randf() < .75:
					var lado := giro * Vector3(r * .75, -r * .3, azar.randf_range(-.5, .5))
					var chica := Vector3.ONE * r * azar.randf_range(.5, .7) * Vector3(1, alto, 1)
					if not pelado:
						copas.append([Transform3D(giro.scaled(chica), centro + lado), tono * .92])
			x += paso * azar.randf_range(.85, 1.1)
		# El pasto de abajo: sin esto, lo que queda fuera del suelo de afueras flota sobre el cielo.
		var centro_zona := zona.get_center()
		af._p(
			Vector3(centro_zona.x, -.25, centro_zona.y),
			Vector3(zona.size.x + 6, .2, zona.size.y + 6),
			"#2c3422",
			Basis.IDENTITY,
			"suelo"
		)
		_multimalla(copa, copas.map(func(c): return c[0]), copas.map(func(c): return c[1]))
		_multimalla(tronco, troncos, [])
		arboles += troncos.size()


func _libre(p: Vector2) -> bool:
	if LAGUNA.grow(8).has_point(p):
		return true
	for b in BOCAS:
		if b.has_point(p):
			return true
	return false


func _multimalla(malla: Mesh, lugares: Array, tonos: Array) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = not tonos.is_empty()
	mm.mesh = malla
	mm.instance_count = lugares.size()
	for i in lugares.size():
		mm.set_instance_transform(i, lugares[i])
		monte_puntos.append(Vector2(lugares[i].origin.x, lugares[i].origin.z))
		if mm.use_colors:
			mm.set_instance_color(i, tonos[i])
	var n := MultiMeshInstance3D.new()
	n.name = "monte_%d" % get_child_count()
	n.multimesh = mm
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	return n


# --- Vida ---


## Cuánto del alumbrado está prendido (0 de día, 1 de noche). Fuera de la campaña, de noche.
func _noche() -> float:
	if j.desvio and j.desvio.activo and j.desvio.luz.etapa != "":
		return clampf(j.desvio.luz._alumbrado, 0.0, 1.0)
	return 1.0


## La gente de enfrente ya se acostó (salvo la de la tele): lo dice la tabla de tramos.
func _dormido(etapa: String) -> bool:
	return Tramos.existe(etapa) and Tramos.rasgo(etapa, "dormido")


func _etapa() -> String:
	if j.desvio and j.desvio.activo:
		return j.desvio.luz.etapa
	return ""


## El vidrio de una ventana de día y la luz de adentro (la de afueras.LUZ), ya como colores.
const VENTANA_DE_DIA := Color("39434b")
const LUZ_CASA := Color("#e9b468")
## El alumbrado con el que se escribieron por última vez los materiales de las ventanas.
var _noche_puesta := -1.0


func _process(dt: float) -> void:
	if not j or j.pausa:
		return
	_t += dt
	var noche := _noche()
	var etapa := _etapa()
	# Los materiales de las ventanas siguen al alumbrado: se vuelven a escribir sólo cuando cambia.
	if noche != _noche_puesta:
		_noche_puesta = noche
		_luz_casa.albedo_color = VENTANA_DE_DIA.lerp(LUZ_CASA, noche)
		_luz_casa.emission = LUZ_CASA * noche
		_luz_casa.emission_energy_multiplier = 1.3
		_cortina.emission_energy_multiplier = .15 + .55 * noche
	# La tele de la casa del oeste: el azul que salta de una escena a otra.
	_tele_t -= dt
	if _tele_t <= 0.0:
		_tele_t = azar.randf_range(.12, .6)
		var b := azar.randf_range(.55, 1.0)
		var tono := LUZ_CASA.lerp(Color(.48, .62, 1.0), azar.randf_range(.35, .8)) * b
		_luz_tele.albedo_color = VENTANA_DE_DIA.lerp(tono, noche)
		_luz_tele.emission = tono * noche
		_luz_tele.emission_energy_multiplier = 1.5
	antena.visible = noche > .5 and fmod(_t, 1.6) < .55 and not baliza_apagada and not sin_red
	al_aire.visible = not _dormido(etapa)
	if _campana_t < 14.0:
		_campana_t += dt
		campana_nodo.rotation.x = .5 * sin(_campana_t * 3.4) * exp(-_campana_t * .3)
	var c = j.clima
	var v: Vector3 = c.viento if c else Vector3.ZERO
	var rafaga: float = c.rafaga if c else 0.0
	if j.cercania.activo("enfrente_0"):
		for i in ropa.size():
			ropa[i].rotation.z = sin(_t * (1.7 + i * .23) + i) * .12 * (.4 + rafaga) + v.x * .03
			ropa[i].rotation.x = sin(_t * 1.1 + i * 2.0) * .05 * (.4 + rafaga)
	for w in ventanas:
		if j.cercania.activo(w.sector):
			_vivir(w, dt, noche, etapa)


## Lo que pasa detrás de una ventana: alguien que cruza, alguien que corre la cortina para mirar, una luz
## que se apaga. De día casi nada; de madrugada, casi nunca, y cada tanto la casa del molino se despierta.
func _vivir(v: Ventana, dt: float, noche: float, etapa: String) -> void:
	var dormida := _dormido(etapa) and not v.trasnoche
	if v.luz:
		v.callada = maxf(v.callada - dt, 0.0)
		var prender := noche > .5 and not dormida and v.callada <= 0.0
		if dormida and v.modo == "desvelo" and v.callada <= 0.0:
			prender = true
		# Sin corriente en el pueblo no hay ventana prendida: la decide la corriente y nadie más.
		if sin_red:
			prender = false
		v.prendida = prender
		v.luz.material_override = (_luz_tele if v.tele else _luz_casa) if prender else _apagada
		for p in v.cortinas:
			p.visible = prender or noche < .5
	if v.modo == "":
		v.espera -= dt
		if v.espera > 0.0:
			return
		v.espera = azar.randf_range(9, 26) if noche > .5 else azar.randf_range(30, 70)
		if v.luz and not v.prendida:
			# La casa del molino se desvela una vez cada tanto a la madrugada.
			if dormida and azar.randf() < .18:
				_empezar(v, "desvelo", azar.randf_range(25, 45))
			return
		_empezar(v, "asoma" if azar.randf() < .3 else "pasa", azar.randf_range(2.2, 3.6))
		return
	v.t += dt
	var s := clampf(v.t / v.dura, 0.0, 1.0)
	var limite := v.hueco.x - v.silueta.scale.x * .5
	match v.modo:
		"pasa":
			v.silueta.visible = true
			v.silueta.position.x = lerpf(-limite, limite, s) * v.lado
			v.silueta.scale.x = v.hueco.x * .6 * clampf(minf(s, 1.0 - s) * 6.0, .05, 1.0)
		"asoma":
			# La cortina de un lado se corre hasta la mitad y aparece medio cuerpo en el hueco.
			var abre := smoothstep(0.0, .25, s) * (1.0 - smoothstep(.75, 1.0, s))
			var paño: MeshInstance3D = v.cortinas[0 if v.lado < 0 else 1]
			var w := v.ancho_cortina * (1.0 - .55 * abre)
			paño.scale.x = w
			paño.position.x = v.lado * (v.hueco.x - w * .5)
			v.silueta.visible = abre > .2
			v.silueta.scale.x = v.ancho_cortina * .55 * abre
			v.silueta.position.x = v.lado * (v.hueco.x - v.ancho_cortina * .75)
		"desvelo":
			v.silueta.visible = s > .3 and s < .45
	if v.t >= v.dura:
		v.modo = ""
		v.silueta.visible = false
		for k in v.cortinas.size():
			var d := -1.0 if k == 0 else 1.0
			v.cortinas[k].scale.x = v.ancho_cortina
			v.cortinas[k].position.x = d * (v.hueco.x - v.ancho_cortina * .5)


func _empezar(v: Ventana, modo: String, dura: float) -> void:
	v.modo = modo
	v.t = 0.0
	v.dura = dura
	v.lado = -1.0 if azar.randf() < .5 else 1.0
	if modo == "pasa":
		v.silueta.scale.x = v.hueco.x * .6


# --- Puertas ---


func accion(id: String) -> bool:
	if id != "enfrente_puerta":
		return false
	var a: CollisionObject3D = j.blanco
	var casa: int = a.get_meta("casa") if is_instance_valid(a) and a.has_meta("casa") else _casa_cerca()
	golpear(casa)
	return true


## Golpear una puerta de enfrente. De día contesta alguien sin abrir; de noche, la luz de adentro se apaga.
func golpear(casa: int) -> void:
	var pos := _puerta(casa)
	j.sonido.play_fx("nudillos", pos)
	var veces: int = _golpes.get(casa, 0) + 1
	_golpes[casa] = veces
	var noche := _noche() > .5
	var texto := ""
	if veces > 2:
		texto = Copy.t("enfrente.puerta_otra")
	elif casa == 0:
		texto = Copy.t("enfrente.rancho_noche")
	elif casa >= CASAS.size():
		texto = Copy.t("enfrente.rancho_noche") if noche else Copy.t("enfrente.rancho_dia")
	elif noche:
		texto = Copy.t("enfrente.rancho_noche")
		for v in ventanas:
			if v.sector == "enfrente_%d" % casa:
				# Sólo si había una luz para apagar.
				if v.luz and v.prendida:
					texto = Copy.t("enfrente.puerta_noche")
				v.callada = 90.0
	else:
		texto = Copy.t("enfrente.puerta_dia")
	j.hud.aviso(texto, 4.5)


func _puerta(casa: int) -> Vector3:
	if casa >= CASAS.size():
		return PUERTAS_RANCHO[casa - CASAS.size()]
	var c: Vector3 = CASAS[casa][0]
	return c + Vector3(-CASAS[casa][1] * .3, 1.0, CASAS[casa][2] * .5)


func _casa_cerca() -> int:
	var mejor := 0
	var n: Vector3 = j.nico.position
	for k in CASAS.size() + PUERTAS_RANCHO.size():
		if n.distance_to(_puerta(k)) < n.distance_to(_puerta(mejor)):
			mejor = k
	return mejor
