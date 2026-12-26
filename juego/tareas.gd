extends Node3D
const Local = preload("res://interior.gd")
const Copy = preload("res://copy.gd")
signal hecha(id: String)
## Las tareas del local, el papel del turno y el cierre. Cada día decide qué hace avanzar la historia.
## El martes sólo pide contar la caja. La lista de tormenta se conserva para exploración y pruebas.
## La señal hecha avisa cada renglón y la lista completa. Las hojas se reconstruyen al retomar.

const CONTENEDOR = Vector3(14.6, 0, -5.25)
const LISTA = Vector3(-1.7, 1.016, 2.16)
## El papel de cierre, del lado de Nico, pegado a la caja.
const LISTA_CIERRE = Vector3(-1.1, 1.016, 2.71)
## Renglones de la lista de la tormenta y de la de cierre, en el orden del papel.
const TORMENTA := ["cartel", "balde", "lona"]
const CIERRE := ["contar", "tubos", "bano", "candado", "llave"]
## La planilla de los tanques, en la pared del depósito. Queda corrida de donde se guarda la hoja de la
## puerta del depósito (del otro lado del muro): así la hoja abierta se sigue apuntando desde adentro.
const PLANILLA = Vector3(5.09, 1.5, 4.02)
const TACHO_BANO = Vector3(9.35, 0, -3.51)
const TACHO_PLAYON = Vector3(-1.9, 0, -8.55)
const CAMIONETA = Vector3(-26, 0, -17.9)
## Contra el alambrado, con el lado de descarga libre hacia el patio.
const RETORNABLES := Vector3(12.32, 0, 9.34)
## Del lado de la isla 1, fuera del giro de los clientes de la 2.
const BOCAS := {"boca_super": Vector3(-6.85, 0, -10.55), "boca_gasoil": Vector3(-5.8, 0, -10.55)}
const RADIO_BOCA := .30
const NIVELES := {"boca_super": "1,38", "boca_gasoil": "0,92"}
var NOMBRE_BOCA := {"boca_super": Copy.t("tareas.tanque.super"), "boca_gasoil": "gasoil"}
## El barro que entró por la puerta del frente, en el camino a la caja. Ninguna en el pasillo de góndolas.
const MANCHAS := [Vector3(-.35, 0, -3.35), Vector3(.3, 0, -2.75), Vector3(-.15, 0, -2.15)]
## Dos estantes enteros de la góndola (quince lugares, las marcas de interior.gd GONDOLAS; "z" es el eje
## de la góndola y "fila" el estante, interior.gd lugar_gondola) y tres botellas en la heladera. La misma
## caja trae todo el pedido.
const HUECOS := {
	"hueco_alfajores":
	{
		"estante": true,
		"gondola": "0.392/-1",
		"fila": 1,
		"z": .392,
		"cara": -1.0,
		"area": Vector3(Local.GONDOLA_X, .565, .17),
		"marca": "jorgelin"
	},
	"hueco_galletitas":
	{
		"estante": true,
		"gondola": "-1.401/1",
		"fila": 2,
		"z": -1.401,
		"cara": 1.0,
		"area": Vector3(Local.GONDOLA_X, .865, -1.179),
		"marca": "criolladas"
	},
	"hueco_gaseosas":
	{"x": [-2.894, -2.774, -2.654], "y": .65, "z": -2.921, "area": Vector3(-2.774, .8, -2.7), "marca": "cola_coca"},
}
## Cada renglón: id, texto y si se hace adentro del salón. Qué tarea espera cada tramo lo dice el día.
var TAREAS := [
	["basura", Copy.t("lista.basura"), true],
	["trapear", Copy.t("lista.trapear"), true],
	["reponer", Copy.t("lista.reponer"), true],
	["tanques", Copy.t("lista.tanques"), false],
]
var LISTO := {
	"basura": Copy.t("tareas.listo.basura"),
	"trapear": Copy.t("tareas.listo.trapear"),
	"reponer": Copy.t("tareas.listo.reponer"),
	"tanques": Copy.t("tareas.listo.tanques"),
}
var j
var g
var o
var azar := RandomNumberGenerator.new()
var hecho := {}
var sustos := {}
var _asustado := {}
## El susto de la basura no sale en el primer viaje ni encima del ruido de la bolsa: desde el segundo viaje
## queda pendiente y sale cuando ese ruido pasó, con Nico todavía cerca del contenedor (o en el respiro,
## si vuelve). Segundos que faltan; negativo, nada pendiente.
const SUSTO_BASURA_DEMORA := 2.6
const SUSTO_BASURA_CERCA := 7.0
var _basura_pendiente := -1.0
var frotando := false
var _ruido := 0.0
var _seco_avisado := 0.0
var avance_frote := -1.0
var _papel_lista: Label3D
var _papel_cierre: Label3D
var _papel_extra: Label3D
## Las dos listas del guion: abiertas o no, qué renglón está tildado y los renglones que suma el día a la
## de cierre: [id, texto, de quién es la letra ("sergio" o "nico"), hecho].
var en_tormenta := false
var en_cierre := false
var _primer_turno := false
var tormenta := {}
var cierre := {}
var cierre_extras: Array = []
var _balde_gotera := false
## El clic completa el sector. La animación da tiempo a que se abra la heladera.
var _reponiendo := ""
var _tanda := 0.0
var _tapa_abierta := false
var _tapa_anim: Tween
var _medicion: Tween
## Cada reinicio invalida los avisos de sustos que todavía estaban por salir.
var _revision := 0
## Mientras restaura no hay sustos, avisos, sonidos ni minutos de más.
var _silencioso := false

var tachos := {}
var bolsas: Array[RigidBody3D] = []
var en_contenedor := 0
var _tapa: Node3D
var _foco_contenedor: OmniLight3D
var manchas: Array[Area3D] = []
var balde_agua := false
var humedo := 0
var _agua_balde: MeshInstance3D
var _oleaje: Tween
var huecos := {}
var caja: RigidBody3D
## Papeles del playón: decorado que arrastra el viento.
var papeles: Array[Node3D] = []
var _espejo: MeshInstance3D
var _espejo_area: Area3D
var medidas := {}
var anotadas := {}
var _bocas_vis := {}
var _renglones := {}
var _escritura: Tween
var _lapiz: Node3D
var camioneta: Node3D
var _faros: Array[MeshInstance3D] = []
var _huellas: Node3D
## Pisadas y barro de las 03:12 pintados en el piso (g.ensuciar). Las manos del vidrio van en _huellas.
var _rastro: Array = []
## Lo de las 03:12 que es caro de armar se prepara al cargar: pintar el vaho y las manos con set_pixel
## lleva unos 50 ms y el primer cuadro con el material de doble cara compilaba su sombreador (~110 ms).
var _vaho: ImageTexture
var _calentador: MeshInstance3D


func build(juego, objetos):
	j = juego
	g = juego.g
	o = objetos
	azar.randomize()
	for t in TAREAS:
		hecho[t[0]] = false
		sustos[t[0]] = azar.randi_range(0, 1)
	for id in TORMENTA:
		tormenta[id] = false
	for id in CIERRE:
		cierre[id] = false
	_lista()
	_lista_cierre()
	_basura()
	_piso()
	_reposicion()
	_playon()
	_bano()
	_tanques()
	_camioneta()
	_calentar()
	reiniciar()


# --- Armado ---------------------------------------------------------------


## Deja listo lo que usa de_madrugada(): las texturas y un plano invisible con el mismo material que
## las manos del vidrio, en el mismo lugar. Mientras viva, el sombreador queda compilado y no se pierde.
func _calentar():
	_vaho = _textura_vaho()
	for k in 3:
		g._textura_mancha("mano" if k < 2 else "barro", k)
	_calentador = g.mancha(self, Vector3(2.66, 1.5, -4.026), Vector2(.05, .05), "#c7ae86", "mano", 0)
	_calentador.rotation = Vector3(PI / 2, 0, 0)
	_calentador.material_override.albedo_color.a = 0.0


func _lista():
	g.box(self, LISTA, Vector3(.21, .003, .29), "#f1ead4")
	g.box(self, LISTA + Vector3(0, .002, -.13), Vector3(.08, .002, .03), "#c9c27a")
	_papel_lista = g.label(self, "", LISTA + Vector3(0, .004, 0), .19, "#2a2620")
	_papel_lista.rotation = Vector3(-PI / 2, PI, 0)
	_papel_lista.font_size = 10
	g.action(self, LISTA + Vector3.UP * .03, Vector3(.3, .08, .36), "lista", Copy.t("tareas.accion.lista_sergio"))
	# Portapapeles de plástico azul. La hoja queda a la altura de los ojos.
	g.box(self, PLANILLA, Vector3(.02, .39, .285), "#1448aa")
	g.label(self, Copy.t("relevo.cartel"), PLANILLA + Vector3(.014, .222, 0), .39, "#ede6bd", PI / 2)
	for id in BOCAS:
		var y := .012 if id == "boca_super" else -.062
		var tinta: Label3D = g.label(
			self,
			NIVELES[id],
			PLANILLA + Vector3(.016, y, -.052),
			.069,
			"#102e63",
			PI / 2,
			preload("res://fuentes/Caveat-Variable.ttf")
		)
		tinta.hide()
		_renglones[id] = tinta
	_lapiz = Node3D.new()
	add_child(_lapiz)
	g.cyl(_lapiz, Vector3.ZERO, .005, .15, "#254abd", 8)
	g.cyl(_lapiz, Vector3(0, -.078, 0), .003, .009, "#dadde3", 8)
	_lapiz.rotation.z = -1.3
	_lapiz.hide()
	g.letrero(self, "planilla_tanques", PLANILLA + Vector3(.0125, -.01, 0), PI / 2)
	g.box(self, PLANILLA + Vector3(.014, .15, 0), Vector3(.012, .04, .08), "#6b6b66")
	g.action(
		self,
		PLANILLA + Vector3(.05, 0, 0),
		Vector3(.14, .48, .39),
		"planilla",
		Copy.t("tareas.accion.planilla_tanques")
	)


## El papel de cierre: una hoja pegada con cinta al mostrador, al lado de la caja. Es el mismo los cinco
## días; lo que suma el día va abajo, con la letra de quien lo escribió.
func _lista_cierre():
	# La hoja y las dos cintas, en una sola malla.
	var hoja := Node3D.new()
	add_child(hoja)
	hoja.position = LISTA_CIERRE
	g.box(hoja, Vector3.ZERO, Vector3(.21, .003, .29), "#ece4c8")
	for x in [-.08, .08]:
		g.box(hoja, Vector3(x, .002, -.14), Vector3(.05, .002, .022), "#cfc48a")
	g.fundir(hoja)
	for n in hoja.find_children("*", "GeometryInstance3D", true, false):
		n.visibility_range_end = 14.0
	_papel_cierre = g.label(self, "", LISTA_CIERRE + Vector3(0, .004, -.128), .19, "#2a2620")
	_papel_cierre.rotation.x = -PI / 2
	_papel_cierre.font_size = 10
	_papel_cierre.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_papel_extra = g.label(self, "", LISTA_CIERRE + Vector3(0, .004, .132), .19, "#1d3b9a", 0.0, g.mano)
	_papel_extra.rotation.x = -PI / 2
	_papel_extra.font_size = 12
	_papel_extra.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_papel_extra.hide()
	g.action(
		self,
		LISTA_CIERRE + Vector3.UP * .03,
		Vector3(.3, .08, .36),
		"lista_cierre",
		Copy.t("tareas.accion.lista_cierre")
	)


func _tacho(id: String, pos: Vector3, propio: bool):
	if propio:
		# Sin cuerpo, una bolsa que se suelta arriba caía adentro del tacho y no se podía volver a agarrar.
		# Va en la capa de los objetos: los frena a ellos y no a Nico. La mira lo toma como el tacho.
		var cuerpo := StaticBody3D.new()
		add_child(cuerpo)
		cuerpo.position = pos + Vector3.UP * .23
		cuerpo.collision_layer = o.CAPA
		cuerpo.collision_mask = 0
		cuerpo.set_meta("id", id)
		cuerpo.set_meta("prompt", Copy.t("tareas.accion.tacho_basura"))
		g.shape(cuerpo, Vector3(.34, .46, .34))
		g.cyl(self, pos + Vector3.UP * .23, .17, .46, "#3d4a3f", 10)
		g.cyl(self, pos + Vector3.UP * .466, .15, .008, "#151715", 10)
		g.action(self, pos + Vector3.UP * .5, Vector3(.36, .14, .36), id, Copy.t("tareas.accion.tacho_basura"))
	var lleno: MeshInstance3D = g.cyl(self, pos + Vector3.UP * .5, .16, .06, "#18191b", 10)
	var nueva: MeshInstance3D = g.cyl(self, pos + Vector3.UP * .462, .172, .02, "#2c2f33", 10)
	# La bolsa llena asoma sobre el tacho: lo que cae encima se apoya en la bolsa y no queda escondido adentro.
	var bulto := StaticBody3D.new()
	add_child(bulto)
	bulto.position = pos + Vector3.UP * .49
	bulto.collision_layer = o.CAPA
	bulto.collision_mask = 0
	g.shape(bulto, Vector3(.3, .08, .3))
	var b: RigidBody3D = o.nuevo(
		"bolsa_" + id,
		Copy.t("objeto.bolsa_basura"),
		pos + Vector3.UP * .3,
		"bolsa",
		Vector3(.28, .36, .24),
		"#18191b",
		1.4,
		"plastico"
	)
	# La bolsa no vuelve con el resto de los objetos: la maneja esta lista.
	o.lista.erase(b)
	o._inicio.erase(b)
	bolsas.append(b)
	tachos[id] = {"pos": pos, "estado": "lleno", "lleno": lleno, "nueva": nueva, "bolsa": b, "bulto": bulto}


## Los cajones de vidrio que levanta el reparto a la mañana.
func _retornables():
	var base := Node3D.new()
	add_child(base)
	base.position = RETORNABLES
	for x in [-.65, 0., .65]:
		g.box(base, Vector3(x, .055, 0), Vector3(.11, .11, .98), "#63452e")
	for i in 7:
		g.box(base, Vector3(0, .128, -.426 + .142 * i), Vector3(1.57, .036, .128), "#99734c" if i % 2 else "#836040")
	for k in 6:
		var alto: int = [2, 3, 2, 1, 2, 1][k]
		var centro := Vector3((k % 3 - 1) * .5, .146, -.228 if k < 3 else .228)
		var cuerpo := StaticBody3D.new()
		base.add_child(cuerpo)
		cuerpo.position = centro + Vector3.UP * alto * .153
		g.shape(cuerpo, Vector3(.47, alto * .306, .42))
		for fila in alto:
			var p := centro + Vector3.UP * fila * .306
			var color: String = ["#924033", "#204d48", "#af7530"][(k + fila) % 3]
			g.box(base, p + Vector3.UP * .133, Vector3(.45, .266, .4), color)
			for y in [.026, .241, .29]:
				g.box(base, p + Vector3.UP * y, Vector3(.47, .032, .42), color)
			for lado in [-1., 1.]:
				g.box(base, p + Vector3(0, .21, .202 * lado), Vector3(.145, .04, .006), "#261f1c")
				for x in [-.205, -.14, .14, .205]:
					g.box(base, p + Vector3(x, .134, .202 * lado), Vector3(.019, .185, .013), color)
			if fila == alto - 1:
				g.box(base, p + Vector3.UP * .307, Vector3(.424, .006, .374), "#201f19")
				for i in 5 if k % 2 else 3:
					var b := p + Vector3((i % 3 - 1) * .13, .31, -.09 if i < 3 else .09)
					var vidrio := "#334538" if i % 2 else "#4d3520"
					g.box(base, b + Vector3.UP * .012, Vector3(.079, .024, .079), vidrio)
					g.box(base, b + Vector3.UP * .051, Vector3(.033, .06, .033), vidrio)
					g.box(base, b + Vector3.UP * .086, Vector3(.042, .011, .042), "#716249")
	g.fundir(base)


func _basura():
	_tacho("tacho", j.mate.TACHO, false)
	_tacho("tacho_bano", TACHO_BANO, true)
	_tacho("tacho_playon", TACHO_PLAYON, true)
	_retornables()
	var c := CONTENEDOR
	g.box(self, c + Vector3(0, .58, 0), Vector3(1.7, 1.04, 1.05), "#2f5a3a", true)
	g.box(self, c + Vector3(0, .09, 0), Vector3(1.74, .12, 1.09), "#203826")
	g.letrero(self, "contenedor", c + Vector3(0, .64, -.529), PI)
	_cinta_contenedor(c)
	for x in [-.7, .7]:
		for z in [-.4, .4]:
			g.cyl(self, c + Vector3(x, .06, z), .06, .05, "#151515", 8)
	_tapa = Node3D.new()
	add_child(_tapa)
	_tapa.position = c + Vector3(0, 1.11, .52)
	# La tapa es de otro contenedor: verde lavado por el sol, se recorta contra el cuerpo aun en la oscuridad.
	g.box(_tapa, Vector3(0, .02, -.52), Vector3(1.74, .04, 1.07), "#557f58")
	# La tapa frena lo que se le revolea encima y gira con ella. Solo a los objetos: abierta no empuja a Nico.
	var cierre := StaticBody3D.new()
	_tapa.add_child(cierre)
	cierre.position = Vector3(0, .02, -.52)
	cierre.collision_layer = o.CAPA
	cierre.collision_mask = 0
	g.shape(cierre, Vector3(1.74, .04, 1.07))
	g.action(self, c + Vector3(0, 1.22, 0), Vector3(1.7, .3, 1.05), "contenedor", Copy.t("tareas.accion.contenedor"))
	g.box(self, c + Vector3(1.4, 1.4, .7), Vector3(.09, 2.8, .09), "#424849", true)
	g.box(self, c + Vector3(1.2, 2.72, .7), Vector3(.4, .06, .06), "#424849")
	g.box(self, c + Vector3(1.03, 2.66, .7), Vector3(.12, .07, .12), "#ffd29a", false, 1.2)
	_foco_contenedor = g.light(self, c + Vector3(1.03, 2.55, .7), "#ffb873", .88, 5.1)


## Cinta reflectiva roja y blanca en las esquinas que miran a la chapa del depósito: con el foco de
## espaldas, es lo primero que se lee del contenedor al salir. 3 mm afuera de la chapa, por fuera del cartel.
func _cinta_contenedor(c: Vector3):
	var tramos := 5
	for i in tramos:
		var y := .27 + i * .15
		var color := "#e9e6da" if i % 2 == 0 else "#c2271d"
		for x in [-.8, .8]:
			g.box(self, c + Vector3(x, y, -.5285), Vector3(.06, .15, .002), color, false, .3)
		for z in [-.45, .45]:
			g.box(self, c + Vector3(-.8535, y, z), Vector3(.002, .15, .06), color, false, .3)


func _piso():
	for i in MANCHAS.size():
		var p: Vector3 = MANCHAS[i]
		var radio := .22 + .08 * ((i * 37) % 5) / 4.0
		var m = g.ensuciar(
			p, Vector2(radio * 2.3, radio * 2.3 * (.7 + .2 * (i % 2))), "#4a3a26", "barro", i, i * 1.3, self
		)
		var a: Area3D = g.action(
			self, p + Vector3.UP * .03, Vector3(.6, .06, .5), "mancha", Copy.t("tareas.accion.mancha_barro")
		)
		a.set_meta("p", 0.0)
		a.set_meta("vis", m)
		manchas.append(a)
	var tr: RigidBody3D = o.nuevo(
		"trapeador", "trapeador", Vector3(5.48, .03, .99), "trapeador", Vector3(.03, 1.2, .03), "#7b8a8f", .9, "madera"
	)
	tr.set_meta("herramienta", "trapear")
	_herramienta(tr)
	var balde: RigidBody3D = _objeto("balde")
	_agua_balde = g.cyl(balde, Vector3(0, .085, 0), .132, .009, "#78a9ae", 12)
	# Espuma que se junta contra un borde y se mueve con el agua.
	for i in 7:
		var angulo := -.8 + i * .24
		var radio := .064 + (i % 3) * .024
		var pos := Vector3(cos(angulo) * radio, .005, sin(angulo) * radio)
		var burbuja: MeshInstance3D = g.cyl(_agua_balde, Vector3.ZERO, .007 + (i % 3) * .002, .002, "#c4d9d1", 6)
		burbuja.transform = Transform3D(_agua_balde.basis.inverse(), Vector3.ZERO) * Transform3D(burbuja.basis, pos)


func _reposar_agua():
	if _oleaje:
		_oleaje.kill()
		_oleaje = null
	_agua_balde.position.y = .085
	_agua_balde.scale = Vector3(.132, .009, .132)
	_agua_balde.rotation = Vector3.ZERO


func _animar_agua(llenar: bool):
	_reposar_agua()
	_oleaje = create_tween()
	if llenar:
		_agua_balde.position.y = -.11
		_agua_balde.scale = Vector3(.107, .009, .107)
		_oleaje.tween_property(_agua_balde, "position:y", .085, 1.05)
		_oleaje.parallel().tween_property(_agua_balde, "scale", Vector3(.132, .009, .132), 1.05)
	_oleaje.set_trans(Tween.TRANS_SINE)
	for angulo in [.14, -.085, .048, 0.0]:
		_oleaje.tween_property(_agua_balde, "rotation:z", angulo, .12)


func _seco(pos: Vector3, balde := false):
	var ahora := Time.get_ticks_msec() / 1000.0
	if ahora < _seco_avisado:
		return
	_seco_avisado = ahora + 3.0
	o.sacudir(.18)
	j.sonido.golpe("plastico" if balde else "madera", pos, 2.5)
	if not j.ajustes.valores.guias:
		return
	if balde:
		j.hud.aviso(Copy.t("tutorial.sin_agua"), 2.5)
	else:
		j.hud.aviso(
			Copy.t("tareas.trapeador_estaba_seco") if balde_agua else Copy.t("tareas.primero_tenia_llenar"), 3.5
		)


func _reposicion():
	for id in HUECOS:
		var h: Dictionary = HUECOS[id]
		var a: Area3D = g.action(
			self,
			h.area,
			Vector3(Local.GONDOLA_LARGO - .04, .3, .14) if h.get("estante", false) else Vector3(.53, .43, .12),
			id,
			Copy.t("tareas.accion.estante_vacio") if h.get("estante", false) else Copy.t("tareas.accion.hueco_vacio")
		)
		var cartel := Node3D.new()
		add_child(cartel)
		cartel.position = h.area + Vector3(0, -.15 if id != "hueco_gaseosas" else -.17, 0)
		cartel.rotation.y = PI if id == "hueco_alfajores" else 0.0
		g.box(cartel, Vector3.ZERO, Vector3(.31, .103, .008), "#eeda9b")
		g.label(cartel, Copy.t("cartel.falta"), Vector3(0, 0, .007), .22, "#9a2318", 0.0, g.mano)
		huecos[id] = {"filas": 0, "nodos": [], "area": a, "cartel": cartel}
	caja = o.nuevo(
		"caja_reposicion",
		Copy.t("objeto.caja"),
		Vector3(6.81, .002, 3.88),
		"caja",
		Vector3(.44, .25, .31),
		"#b48c5b",
		2.2,
		"carton"
	)
	caja.set_meta("reposicion", true)
	caja.set_meta("parado", true)
	# Cinta de embalar y rótulo también arriba, visible desde la entrada al depósito.
	g.box(caja, Vector3(0, .126, 0), Vector3(.435, .003, .049), "#8b653c")
	g.box(caja, Vector3(0, .129, .066), Vector3(.31, .003, .112), "#efe2bd")
	g.label(caja, Copy.t("tareas.accion.reponer").to_upper(), Vector3(0, .133, .066), .25, "#3b2d20", PI, g.mano).rotation.x = (
		-PI / 2
	)
	for lado in [-1, 1]:
		var angulo := 0.0 if lado > 0 else PI
		g.box(caja, Vector3(0, 0, lado * .159), Vector3(.314, .127, .004), "#ede0bb")
		g.label(
			caja, Copy.t("tareas.accion.reponer").to_upper(), Vector3(0, 0, lado * .164), .25, "#3b2d20", angulo, g.mano
		)
		g.box(caja, Vector3(lado * .221, 0, 0), Vector3(.004, .25, .049), "#8b653c")


## Decorado: papeles que arrastra el viento, toalleros cargados en los surtidores y la escoba en el depósito.
## No es parte de la lista: nada de esto tiene [E] ni cuenta.
func _playon():
	for k in 6:
		var p := Vector3(
			-5.5 + k * 2.2 + azar.randf_range(-.5, .5),
			0,
			-5.6 - azar.randf_range(0, 2.2) - (1.6 if k in [1, 4] else 0.0)
		)
		var hoja := Node3D.new()
		add_child(hoja)
		hoja.position = p + Vector3.UP * .06
		var papel: MeshInstance3D = g.box(
			hoja, Vector3(0, -.0575, 0), Vector3(.13, .002, .1), ["#ece6d2", "#d8c9a3", "#e8e0c8"][k % 3]
		)
		papel.rotation.y = azar.randf() * TAU
		# El viento mueve el nodo entero: el origen es el del nodo, no el del piso.
		hoja.set_meta("origen", hoja.position)
		hoja.set_meta("fase", azar.randf() * TAU)
		papeles.append(hoja)
	for n in [1, 2]:
		var x := -3.0 if n == 1 else 3.0
		var pos := Vector3(x + .47, 1.25, -10)
		g.box(self, pos, Vector3(.07, .32, .26), "#5d6a6c")
		g.box(self, pos + Vector3(.045, -.12, 0), Vector3(.02, .12, .2), "#f2eee2")
	for k in 2:
		o.nuevo(
			"toallas" + str(k),
			Copy.t("objeto.rollo_toallas"),
			Vector3(7.2 + k * .2, .91, 1.03),
			"rollo",
			Vector3(.07, .2, .07),
			"#f4f0e4",
			.3,
			"carton"
		)
	_herramienta(_objeto("escoba"))


## Decorado: portarrollo y jabonera cargados y el espejo limpio. El espejo guarda su área
## porque a las 03:12 se empaña (de_madrugada) y se mira.
func _bano():
	_espejo = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(.62, .68)
	_espejo.mesh = q
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color("#dde4e2", .94)
	mat.roughness = 1.0
	_espejo.material_override = mat
	_espejo.position = Vector3(9.55, 1.54, -1.185)
	_espejo.rotation.y = PI
	_espejo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_espejo.hide()
	add_child(_espejo)
	_espejo_area = g.action(
		self, Vector3(9.55, 1.56, -1.22), Vector3(.66, .6, .06), "espejo", Copy.t("tareas.accion.espejo")
	)
	var rollo: MeshInstance3D = g.cyl(self, Vector3(10.31, 1.13, -3.74), .055, .11, "#efece2", 8)
	rollo.rotation.z = PI / 2
	g.box(self, Vector3(10.02, 1.3, -1.115), Vector3(.12, .2, .08), "#d7dad3")
	g.box(self, Vector3(10.02, 1.27, -1.157), Vector3(.08, .1, .005), "#e7a7bd")
	o.nuevo(
		"jabon_liquido",
		Copy.t("objeto.jabon_liquido"),
		Vector3(6.95, .91, 1.03),
		"botella",
		Vector3(.045, .26, .045),
		"#e7a7bd",
		.6,
		"plastico"
	)
	o.nuevo("rejilla", "rejilla", Vector3(9.94, 1.12, -3.78), "caja", Vector3(.2, .012, .16), "#d8c35a", .05, "carton")


func _tanques():
	for id in BOCAS:
		var p: Vector3 = BOCAS[id]
		var color := "#287353" if id == "boca_super" else "#ce8b2d"
		# Aro de fundición, junta, cuadrante de esmalte y escala de 0 a 2 metros.
		g.cyl(self, p + Vector3.UP * .004, RADIO_BOCA, .012, "#313738", 24)
		g.cyl(self, p + Vector3.UP * .012, .259, .012, "#161c1d", 24)
		g.cyl(self, p + Vector3.UP * .019, .203, .01, "#b7a984", 24)
		g.cyl(self, p + Vector3.UP * .025, .186, .008, "#e5dabb", 24)
		var dial := Node3D.new()
		add_child(dial)
		dial.position = p
		for i in 21:
			var giro := lerpf(2.1, -2.1, i / 20.)
			var largo := .036 if i % 5 == 0 else .019
			var centro := Vector3(0, .031, -.168 + largo / 2).rotated(Vector3.UP, giro)
			g.box(dial, centro, Vector3(.009, .002, largo), "#922f21" if i < 3 else "#2e3430", false, 0., giro)
		g.fundir(dial)
		for i in 8:
			var perno := Vector3(0, .014, .279).rotated(Vector3.UP, i * TAU / 8)
			g.cyl(self, p + perno, .013, .011, "#797365", 6)
		g.label(self, "m", p + Vector3(0, .032, .092), .038, "#362f2b").rotation.x = -PI / 2
		var aguja := Node3D.new()
		add_child(aguja)
		aguja.position = p + Vector3.UP * .039
		g.box(aguja, Vector3(0, 0, -.06), Vector3(.012, .006, .184), "#ac3020")
		g.cyl(aguja, Vector3.ZERO, .022, .014, "#332d26", 10)
		var bisagra := Node3D.new()
		add_child(bisagra)
		bisagra.position = p + Vector3(0, .059, -.234)
		g.cyl(bisagra, Vector3(0, 0, .234), .244, .021, color, 24)
		g.cyl(bisagra, Vector3(0, .011, .234), .197, .005, "#414542", 24)
		for x in [-.076, .076]:
			g.box(bisagra, Vector3(x, .03, .34), Vector3(.019, .041, .026), "#242728")
		g.box(bisagra, Vector3(0, .055, .34), Vector3(.17, .015, .026), "#969280")
		g.cyl(bisagra, Vector3.ZERO, .024, .16, "#6f7069", 10).rotation.z = PI / 2
		for i in 3:
			g.box(bisagra, Vector3(0, .017, .13 + i * .048), Vector3(.23, .009, .014), color)
		_bocas_vis[id] = {"tapa": bisagra, "aguja": aguja}
		g.letrero(self, id, p + Vector3(0, .004, .48), 0., -PI / 2)
		g.action(
			self,
			p + Vector3.UP * .08,
			Vector3(.61, .16, .61),
			id,
			Copy.t("tareas.accion.boca_tanque", {"tanque": NOMBRE_BOCA[id]})
		)


func _camioneta():
	camioneta = Node3D.new()
	add_child(camioneta)
	camioneta.position = CAMIONETA
	g.box(camioneta, Vector3(0, .62, 0), Vector3(4.9, .62, 1.75), "#23282a")
	g.box(camioneta, Vector3(.55, 1.22, 0), Vector3(1.8, .62, 1.66), "#1e2224")
	g.box(camioneta, Vector3(.55, 1.24, 0), Vector3(1.6, .42, 1.68), "#0d1114")
	g.box(camioneta, Vector3(-1.45, .98, 0), Vector3(1.9, .12, 1.75), "#23282a")
	for x in [-1.6, 1.6]:
		for z in [-.82, .82]:
			var r: MeshInstance3D = g.cyl(camioneta, Vector3(x, .36, z), .36, .24, "#0e0f10", 10)
			r.rotation.x = PI / 2
	for z in [-.6, .6]:
		_faros.append(g.box(camioneta, Vector3(2.46, .72, z), Vector3(.03, .14, .3), "#fff1c4", false, 3.0))
	for f in _faros:
		f.hide()
	camioneta.hide()


func _objeto(id: String) -> RigidBody3D:
	for b in o.lista:
		if b.get_meta("id") == id:
			return b
	return null


## Las herramientas largas se toman con la cabeza hacia abajo y adelante, y el mango
## sube hacia la derecha para no cruzar la mira (objetos.gd además las corre a un costado).
func _herramienta(b: RigidBody3D):
	var x := Vector3(.3, .75, .55).normalized()
	var z := Vector3(x.z, 0, -x.x).normalized()
	b.set_meta("pose", Basis(x, z.cross(x), z))


# --- Estado ---------------------------------------------------------------


func reiniciar():
	_revision += 1
	_reponiendo = ""
	if _tapa_anim:
		_tapa_anim.kill()
	if _medicion:
		_medicion.kill()
	_medicion = null
	_tapa_abierta = false
	frotando = false
	avance_frote = -1.0
	en_contenedor = 0
	balde_agua = false
	_reposar_agua()
	humedo = 0
	_seco_avisado = 0.0
	_asustado.clear()
	_basura_pendiente = -1.0
	for id in hecho:
		hecho[id] = false
	en_tormenta = false
	en_cierre = false
	_primer_turno = false
	_balde_gotera = false
	cierre_extras.clear()
	for id in tormenta:
		tormenta[id] = false
	for id in cierre:
		cierre[id] = false
	# La llave, las trancas, los tubos, la lona y el cartel (utileria.gd se arma después que la lista).
	if j.utileria.j:
		j.utileria.reiniciar_mision()
	for id in tachos:
		var t: Dictionary = tachos[id]
		t.estado = "lleno"
		_guardar(t.bolsa)
		t.bolsa.set_meta("tirada", false)
		t.bolsa.global_position = t.pos + Vector3.UP * .3
	_tapa.rotation.x = 0.0
	for a in manchas:
		a.set_meta("p", 0.0)
		a.get_meta("vis").fuerza = 1.0
		a.show()
		a.collision_layer = 2
	for id in huecos:
		var h: Dictionary = huecos[id]
		h.filas = 0
		for n in h.nodos:
			n.queue_free()
		h.nodos.clear()
		h.cartel.show()
		h.area.collision_layer = 2
	_rotular(caja, Copy.t("objeto.caja"))
	_espejo_area.set_meta("prompt", Copy.t("tareas.accion.espejo"))
	_espejo.material_override.albedo_texture = null
	_espejo.hide()
	medidas.clear()
	anotadas.clear()
	if _escritura:
		_escritura.kill()
	_lapiz.hide()
	for tinta in _renglones.values():
		tinta.hide()
	for medidor in _bocas_vis.values():
		medidor.tapa.rotation.x = 0.
		medidor.aguja.rotation.y = 2.1
	if _huellas:
		_huellas.queue_free()
	_huellas = null
	for m in _rastro:
		g.limpiar(m)
	_rastro.clear()
	for f in _faros:
		f.hide()
	_mostrar()


func _guardar(b: RigidBody3D):
	if o.mano == b:
		o.soltar(false)
	o.despertar(b.global_position, .6)
	b.hide()
	b.freeze = true
	b.collision_layer = 0
	b.collision_mask = 0


## Lo contrario de _guardar: el cuerpo vuelve a verse y a chocar.
func _sacar(b: RigidBody3D):
	if b == null:
		return
	b.show()
	b.freeze = false
	b.collision_layer = o.CAPA
	b.collision_mask = 1 | o.CAPA
	b.linear_velocity = Vector3.ZERO
	b.angular_velocity = Vector3.ZERO
	b.sleeping = false


func _rotular(caja: RigidBody3D, nombre: String):
	caja.set_meta("nombre", nombre)
	caja.set_meta("prompt", Copy.t("objeto.agarrar", {"cosa": nombre}))


## Las dos hojas del martes sólo muestran lo que Sergio le pidió a Nico.
func primer_turno(valor: bool):
	if _primer_turno != valor:
		_primer_turno = valor
		_mostrar()


func _renglones_cierre() -> Array:
	return ["contar"] if _primer_turno else CIERRE


func _mostrar():
	_agua_balde.visible = balde_agua
	for id in tachos:
		var t: Dictionary = tachos[id]
		t.lleno.visible = t.estado == "lleno"
		# Llena asoma la bolsa; nueva, el borde doblado sobre el tacho.
		t.bulto.collision_layer = 0 if t.estado == "vacio" else o.CAPA
		t.bulto.position = t.pos + Vector3.UP * (.49 if t.estado == "lleno" else .432)
		t.nueva.visible = t.estado == "nuevo"
	var texto := Copy.t("lista.papel.nico") + "\n"
	if en_tormenta:
		# Con la tormenta encima Sergio deja otra hoja: lo de siempre espera.
		texto += Copy.t("lista.tormenta.papel") + "\n"
		for id in TORMENTA:
			texto += ("x  " if tormenta[id] else "□  ") + _renglon(id, true) + "\n"
	else:
		for t in TAREAS:
			if t[0] == "tanques":
				texto += Copy.t("lista.papel.despues") + "\n"
			texto += ("x  " if hecho[t[0]] else "□  ") + _corto(t[0]) + "\n"
	if _primer_turno:
		texto = Copy.t("lista.primer_turno") + "\n"
	_papel_lista.text = texto + Copy.t("lista.papel.firma")
	g.ancho(_papel_lista, .095)
	var papel := Copy.t("lista.cierre.papel") + "\n"
	for id in _renglones_cierre():
		papel += ("x  " if cierre[id] else "□  ") + _renglon(id, true) + "\n"
	var de_nico := PackedStringArray()
	for extra in cierre_extras:
		if extra[2] == "nico":
			de_nico.append(("x  " if extra[3] else "□  ") + str(extra[1]))
		else:
			papel += ("x  " if extra[3] else "□  ") + str(extra[1]) + "\n"
	_papel_cierre.text = papel + Copy.t("lista.papel.firma")
	g.ancho(_papel_cierre, .15)
	_papel_extra.text = "\n".join(de_nico)
	_papel_extra.visible = not de_nico.is_empty()
	if _papel_extra.visible:
		g.ancho(_papel_extra, minf(.16, .05 + .012 * _papel_extra.text.length()))


func _corto(id: String) -> String:
	return {
		"basura": Copy.t("lista.corto.basura"),
		"trapear": Copy.t("lista.corto.trapear"),
		"reponer": Copy.t("tareas.accion.reponer"),
		"tanques": Copy.t("lista.corto.tanques")
	}[id]


func cuantas() -> int:
	return hecho.values().filter(func(v): return v).size()


## Lo que falta de la lista, en el orden del papel. Con `adentro`, sólo lo del salón (basura, piso y
## reposición).
func faltan(adentro := false) -> Array[String]:
	var lista: Array[String] = []
	for t in TAREAS:
		if adentro and not t[2]:
			continue
		if not hecho[t[0]]:
			lista.append(t[0])
	return lista


## Está hecha la lista entera o, con `adentro`, lo del salón.
func obligatorias(adentro := false) -> bool:
	return faltan(adentro).is_empty()


func _sucias() -> int:
	return manchas.filter(func(a): return a.get_meta("p") < 1.0).size()


func avance(id: String) -> String:
	match id:
		"basura":
			var nuevas := 0
			for t in tachos.values():
				if t.estado == "nuevo":
					nuevas += 1
			return Copy.t("lista.avance.basura", {"bolsas": en_contenedor, "nuevas": nuevas})
		"trapear":
			return Copy.t("lista.avance.trapear", {"limpias": manchas.size() - _sucias(), "total": manchas.size()})
		"reponer":
			return "%d/%d" % [_llenos(), huecos.size()]
		"tanques":
			return Copy.t("lista.avance.tanques", {"medidos": medidas.size(), "anotados": anotadas.size()})
	return ""


## El papel de Sergio. La ronda de Tab se arma en episodio.gd.
func leer():
	if _primer_turno:
		j.ver("lista", Copy.t("lista.titulo", {"hora": j.hud.reloj.text}), Copy.t("lista.primer_turno"))
		return
	if en_tormenta:
		var hoja := Copy.t("lista.tormenta.orden") + "\n\n"
		for id in TORMENTA:
			hoja += ("[ x ]  " if tormenta[id] else "[    ]  ") + _renglon(id, false) + "\n"
		j.ver("lista", Copy.t("lista.titulo", {"hora": j.hud.reloj.text}), hoja)
		return
	var texto := Copy.t("lista.orden") + "\n\n"
	for t in TAREAS:
		if t[0] == "tanques":
			texto += "\n" + Copy.t("lista.papel.despues") + "\n"
		texto += ("[ x ]  " if hecho[t[0]] else "[    ]  ") + t[1] + "\n"
	texto += "\n"
	# Notas de Sergio al pie: dónde está lo que no se ve desde la caja.
	texto += Copy.t("lista.nota_ojo") + "\n"
	texto += Copy.t("lista.nota_cierre")
	if not medidas.is_empty():
		var notas: Array[String] = []
		for id in medidas:
			notas.append(Copy.t("lista.anotado_tanque", {"tanque": NOMBRE_BOCA[id], "nivel": NIVELES[id]}))
		texto += "\n" + Copy.t("lista.anotado_mano", {"notas": "   ·   ".join(notas)})
	j.ver("lista", Copy.t("lista.titulo", {"hora": j.hud.reloj.text}), texto)


func completar(id: String):
	if hecho[id]:
		return
	hecho[id] = true
	_mostrar()
	if _silencioso:
		return
	hecha.emit(id)
	j.sonido.play_fx("papel", j.nico.cam.global_position)
	j.hud.aviso(LISTO[id], 4.0)
	# La hora la lleva el episodio: cada tarea hecha acerca la próxima visita y el reloj apura el paso, sin saltos.


## Para el panel y las pruebas: deja hecha una tarea como si se hubiera jugado.
func resolver(id: String):
	if tormenta.has(id) or cierre.has(id):
		_resolver_renglon(id)
		return
	# El atajo no asusta: la ráfaga del playón devolvía dos papeles a mitad de camino.
	_asustado[id] = true
	match id:
		"basura":
			for t in tachos.values():
				_guardar(t.bolsa)
				t.bolsa.set_meta("tirada", true)
				t.estado = "nuevo"
			en_contenedor = 3
		"trapear":
			for a in manchas:
				_limpiar(a)
		"reponer":
			for h in huecos:
				while huecos[h].filas < cupos(h):
					_reponer(h)
		"tanques":
			for b in BOCAS:
				medidas[b] = true
				anotadas[b] = true
				_renglones[b].show()
	_revisar()


## Un renglón de la tormenta o del cierre, hecho como si se hubiera jugado: deja el mundo así y lo tilda.
## Lo usan los días, el panel y las pruebas.
func _resolver_renglon(id: String):
	match id:
		"cartel":
			j.edificio.entrar_caballete(true)
		"balde":
			_poner_balde(_objeto("balde"), true)
		"lona":
			j.edificio.atar_lona(true)
			j.utileria._prompts()
		"tubos":
			j.utileria.luz("shop", false)
		"bano":
			j.utileria.trabar_bano(true)
		"candado":
			j.utileria.trancar("servicio_pasador", true)
		"llave":
			j.utileria.llave_en("gancho", false)
	tachar(id)


## Para los saltos del panel: la lista como la habría dejado quien llegó hasta ahí,
## sin avisos, sustos, calma ni telemetría.
func dar_por_hechas(ids: Array):
	_silencioso = true
	for id in ids:
		resolver(id)
	_silencioso = false
	_mostrar()


# --- La lista de la tormenta y la de cierre -------------------------------


## El texto de un renglón de las dos listas del guion: corto en el papel, entero en la hoja que se lee.
func _renglon(id: String, corto: bool) -> String:
	match id:
		"cartel":
			return Copy.t("lista.tormenta.corto.cartel") if corto else Copy.t("lista.tormenta.cartel")
		"balde":
			return Copy.t("lista.tormenta.corto.balde") if corto else Copy.t("lista.tormenta.balde")
		"lona":
			return Copy.t("lista.tormenta.corto.lona") if corto else Copy.t("lista.tormenta.lona")
		"contar":
			return Copy.t("lista.cierre.corto.contar") if corto else Copy.t("lista.cierre.contar")
		"tubos":
			return Copy.t("lista.cierre.corto.tubos") if corto else Copy.t("lista.cierre.tubos")
		"bano":
			return Copy.t("lista.cierre.corto.bano") if corto else Copy.t("lista.cierre.bano")
		"candado":
			return Copy.t("lista.cierre.corto.candado") if corto else Copy.t("lista.cierre.candado")
		"llave":
			return Copy.t("lista.cierre.corto.llave") if corto else Copy.t("lista.cierre.llave")
	return ""


## Con la tormenta encima: el papel de Sergio pasa a pedir el cartel, el balde y la lona; el
## viento suelta la lona y el techo del baño empieza a gotear. Con false vuelve la hoja de siempre.
func abrir_tormenta(valor := true, soltar_lona := true):
	en_tormenta = valor
	if valor:
		if soltar_lona:
			j.edificio.atar_lona(false)
		j.utileria.gotear(true)
		if _balde_gotera:
			j.edificio.gotera.area.collision_layer = 0
		j.utileria._prompts()
		revisar_tormenta()
	else:
		j.utileria.gotear(false)
	_mostrar()


## Abre la lista de cierre: desde acá lo que Nico hace se tilda. Lo que ya estaba hecho (los tubos
## apagados por un corte, el candado puesto o el baño con llave) se reconoce al abrir la lista.
func abrir_cierre(valor := true):
	en_cierre = valor
	if valor:
		revisar_cierre()
	_mostrar()


## Suma un renglón a la lista de cierre de hoy. `letra`: "sergio" (como los otros) o "nico" (a mano, abajo).
## Lo tilda el día con tachar(id).
func cierre_extra(id: String, texto: String, letra := "sergio"):
	for extra in cierre_extras:
		if extra[0] == id:
			return
	cierre_extras.append([id, texto, letra, false])
	_mostrar()


## Tilda un renglón de la tormenta, del cierre o de los que sumó el día, sin tocar el mundo.
func tachar(id: String, avisar := true):
	if tormenta.has(id):
		_tildar(tormenta, "tormenta", id, avisar)
	elif cierre.has(id):
		_tildar(cierre, "cierre", id, avisar)
	else:
		for extra in cierre_extras:
			if extra[0] == id and not extra[3]:
				extra[3] = true
				_mostrar()
				_avisar_renglon("cierre", id, avisar)


func _tildar(lista: Dictionary, cual: String, id: String, avisar := true):
	if lista[id]:
		return
	lista[id] = true
	_mostrar()
	_avisar_renglon(cual, id, avisar)


func _avisar_renglon(cual: String, id: String, avisar: bool):
	if _silencioso:
		return
	if avisar:
		j.sonido.play_fx("papel", j.nico.cam.global_position)
	hecha.emit(cual + "_" + id)
	var completa: bool = tormenta_lista() if cual == "tormenta" else cierre_listo()
	if completa:
		if avisar:
			var listo := Copy.t("lista.tormenta.completa") if cual == "tormenta" else Copy.t("lista.cierre.completa")
			j.hud.aviso(listo, 4.0)
		hecha.emit(cual)


func tormenta_lista() -> bool:
	return not tormenta.values().has(false)


## Lo que falta de la lista de cierre, en el orden del papel, con los renglones que sumó el día.
func faltan_cierre() -> Array[String]:
	var lista: Array[String] = []
	for id in _renglones_cierre():
		if not cierre[id]:
			lista.append(id)
	for extra in cierre_extras:
		if not extra[3]:
			lista.append(str(extra[0]))
	return lista


## Una indicación por vez. La luz queda para el final para no hacer el resto a oscuras.
func siguiente_cierre(respaldo: String, breve := false) -> String:
	if not en_cierre:
		return respaldo
	var falta := faltan_cierre()
	if "contar" in falta:
		return Copy.t("lista.breve.contar") if breve else Copy.t("lista.siguiente.contar")
	if "bano" in falta:
		if j.utileria.llave == "gancho":
			return Copy.t("lista.breve.buscar") if breve else Copy.t("lista.siguiente.buscar")
		return Copy.t("lista.breve.bano") if breve else Copy.t("lista.siguiente.bano")
	if "candado" in falta:
		return Copy.t("lista.breve.candado") if breve else Copy.t("lista.siguiente.candado")
	if "llave" in falta:
		return Copy.t("lista.breve.colgar") if breve else Copy.t("lista.siguiente.colgar")
	if "tubos" in falta:
		return Copy.t("lista.breve.tubos") if breve else Copy.t("lista.siguiente.tubos")
	if "generador" in falta:
		return Copy.t("lista.breve.generador") if breve else Copy.t("jueves.lista_generador")
	return respaldo


func cierre_listo() -> bool:
	return faltan_cierre().is_empty()


## Mira el mundo y tilda lo de la tormenta que ya está: el cartel adentro, el balde puesto, la lona atada.
func revisar_tormenta():
	if not en_tormenta:
		return
	if j.edificio.caballete_adentro():
		_tildar(tormenta, "tormenta", "cartel")
	if _balde_gotera:
		_tildar(tormenta, "tormenta", "balde")
	if j.edificio.lona.atada.visible:
		_tildar(tormenta, "tormenta", "lona")


## Si el baño ya está cerrado, no hace falta ir a probar el picaporte.
func revisar_cierre():
	if not en_cierre or _primer_turno or not j.utileria.j:
		return
	if not j.utileria.luces.shop.prendida:
		_tildar(cierre, "cierre", "tubos")
	if j.utileria.trancada("servicio_pasador"):
		_tildar(cierre, "cierre", "candado")
	if j.edificio.puertas.bano.trabada:
		_tildar(cierre, "cierre", "bano")
	if cierre.bano and j.utileria.llave == "gancho":
		_tildar(cierre, "cierre", "llave")


## Nico cerró con llave o probó una puerta que ya estaba trabada.
func probar_cierre(puerta: String):
	if not en_cierre:
		return
	if puerta == "bano" and j.edificio.puertas.bano.trabada:
		_tildar(cierre, "cierre", "bano")
	revisar_cierre()


## El papel de cierre, leído.
func leer_cierre():
	var texto := Copy.t("lista.cierre.orden") + "\n\n"
	for id in _renglones_cierre():
		texto += ("[ x ]  " if cierre[id] else "[    ]  ") + _renglon(id, false) + "\n"
	for extra in cierre_extras:
		texto += ("[ x ]  " if extra[3] else "[    ]  ") + str(extra[1]) + "\n"
	j.ver("lista_cierre", Copy.t("lista.cierre.titulo"), texto)


func _contar_caja():
	j.sonido.play_fx("caja", j.mostrador.CAJON)
	j.hud.aviso(Copy.t("lista.cierre.contada"), 4.0)
	_tildar(cierre, "cierre", "contar")


## El balde queda parado bajo la gotera del baño.
func _poner_balde(b: RigidBody3D, callado := false):
	if o.mano == b:
		o.soltar(false)
	b.global_transform = Transform3D(Basis.IDENTITY, j.edificio.GOTERA + Vector3.UP * .135)
	b.linear_velocity = Vector3.ZERO
	b.angular_velocity = Vector3.ZERO
	b.sleeping = false
	_balde_gotera = true
	j.edificio.gotera.area.collision_layer = 0
	if not callado:
		j.sonido.play_fx("enjuagar", b.global_position)
	revisar_tormenta()


# --- Guardar y retomar ----------------------------------------------------


## Foto de la lista para el punto de reanudación. Sólo tipos básicos (ConfigFile).
## Guarda tareas hechas, avance parcial, sustos ya ocurridos y si ya eran las 03:12.
func estado() -> Dictionary:
	var d := {}
	d["hecho"] = hecho.duplicate()
	d["sustos"] = sustos.duplicate()
	d["asustado"] = _asustado.keys()
	var estados := {}
	var tiradas := {}
	for id in tachos:
		estados[id] = tachos[id].estado
		tiradas[id] = bool(tachos[id].bolsa.get_meta("tirada", false))
	d["tachos"] = estados
	d["tiradas"] = tiradas
	d["en_contenedor"] = en_contenedor
	d["tapa"] = _tapa_abierta
	d["manchas"] = manchas.map(func(a): return float(a.get_meta("p")))
	d["balde_agua"] = balde_agua
	d["humedo"] = humedo
	var filas := {}
	for id in huecos:
		filas[id] = huecos[id].filas
	d["huecos"] = filas
	d["medidas"] = medidas.keys()
	d["anotadas"] = anotadas.keys()
	d["camioneta"] = camioneta.visible
	d["madrugada"] = _huellas != null
	d["tormenta"] = tormenta.duplicate()
	d["cierre"] = cierre.duplicate()
	d["en_tormenta"] = en_tormenta
	d["en_cierre"] = en_cierre
	d["extras"] = cierre_extras.duplicate(true)
	d["balde_gotera"] = _balde_gotera
	d["mision"] = j.utileria.estado_mision()
	return d


## Rearma el mundo desde estado(): tachos, bolsas, manchas, góndolas, tanques y tildes.
## No dispara sustos, avisos, sonidos ni la señal `hecha`, y no toca el reloj.
## Un diccionario vacío (guardado viejo) deja la lista como al empezar. Los guardados de antes
## de la 0.8.2 traen playón, baño, toallas y seis manchas: lo que ya no está en la lista se ignora.
func restaurar(d: Dictionary):
	reiniciar()
	if d.is_empty():
		return
	_silencioso = true
	var variantes: Dictionary = d.get("sustos", {})
	for id in variantes:
		if sustos.has(id):
			sustos[id] = int(variantes[id])
	for id in d.get("asustado", []):
		if hecho.has(str(id)):
			_asustado[str(id)] = true
	# Basura: las bolsas tiradas quedan guardadas; las sueltas, arriba de su tacho.
	var estados: Dictionary = d.get("tachos", {})
	var tiradas: Dictionary = d.get("tiradas", {})
	for id in tachos:
		var t: Dictionary = tachos[id]
		t.estado = str(estados.get(id, "lleno"))
		if t.estado == "lleno":
			continue
		if bool(tiradas.get(id, false)):
			t.bolsa.set_meta("tirada", true)
		else:
			_sacar(t.bolsa)
			t.bolsa.global_position = t.pos + Vector3.UP * .75
	en_contenedor = int(d.get("en_contenedor", 0))
	if bool(d.get("tapa", false)):
		_tapa_abierta = true
		_tapa.rotation.x = 1.9
	# Piso.
	var pisos: Array = d.get("manchas", [])
	for i in mini(pisos.size(), manchas.size()):
		var p := float(pisos[i])
		if p >= 1.0:
			_limpiar(manchas[i])
		else:
			manchas[i].set_meta("p", p)
			manchas[i].get_meta("vis").fuerza = _resto_barro(p)
	balde_agua = bool(d.get("balde_agua", false))
	humedo = int(d.get("humedo", 0))
	# Góndolas.
	var filas: Dictionary = d.get("huecos", {})
	for id in huecos:
		for k in clampi(int(filas.get(id, 0)), 0, cupos(id)):
			_reponer(id)
	# Tanques.
	for id in d.get("medidas", []):
		if BOCAS.has(id):
			medidas[str(id)] = true
	for id in d.get("anotadas", []):
		if BOCAS.has(id):
			anotadas[str(id)] = true
			_renglones[id].show()
	# Los tildes guardados mandan, aunque el avance diga otra cosa.
	var tildes: Dictionary = d.get("hecho", {})
	for id in hecho:
		hecho[id] = bool(tildes.get(id, hecho[id]))
	# La utilería de misión y las dos listas del guion.
	j.utileria.restaurar_mision(d.get("mision", {}))
	for id in tormenta:
		tormenta[id] = bool(d.get("tormenta", {}).get(id, false))
	for id in cierre:
		cierre[id] = bool(d.get("cierre", {}).get(id, false))
	for extra in d.get("extras", []):
		if extra is Array and extra.size() == 4:
			cierre_extras.append([str(extra[0]), str(extra[1]), str(extra[2]), bool(extra[3])])
	if bool(d.get("balde_gotera", false)):
		_poner_balde(_objeto("balde"), true)
	en_cierre = bool(d.get("en_cierre", false))
	if bool(d.get("en_tormenta", false)):
		# La lona vuelve como estaba guardada (restaurar_mision): no se suelta de nuevo.
		abrir_tormenta(true, false)
	_silencioso = false
	camioneta.visible = bool(d.get("camioneta", false))
	if bool(d.get("madrugada", false)):
		de_madrugada()
	_mostrar()


# --- Interacción ----------------------------------------------------------


func _id(n) -> String:
	if n == null or not is_instance_valid(n):
		return ""
	return str(n.get_meta("id", ""))


func accion(mano: RigidBody3D, blanco) -> String:
	var id := _id(blanco)
	if mano == null:
		if BOCAS.has(id) and not _medicion:
			return Copy.t("tareas.accion.medir_tanque")
		if tachos.has(id):
			match tachos[id].estado:
				"lleno":
					return Copy.t("tareas.accion.sacar_bolsa")
				"vacio":
					return Copy.t("tareas.accion.poner_bolsa_nueva")
			return ""
		match id:
			"lista":
				return Copy.t("tareas.accion.leer_lista_sergio")
			"lista_cierre":
				return Copy.t("tareas.accion.leer_lista_cierre")
			"caja", "cajon":
				# Con el cierre abierto y sin una venta a medias, la caja se cuenta.
				if en_cierre and not cierre.contar and j.mostrador.importe <= 0:
					return Copy.t("lista.cierre.accion_contar")
			"contenedor":
				return Copy.t("tareas.accion.cerrar_tapa") if _tapa_abierta else Copy.t("tareas.accion.abrir_tapa")
			"planilla":
				for b in medidas:
					if not anotadas.has(b):
						return Copy.t("tareas.accion.anotar_planilla")
			# El espejo no es de la lista, pero con las manos libres Nico se mira.
			"espejo":
				return (
					Copy.t("tareas.accion.mirar_espejo_empanado")
					if _espejo.visible
					else Copy.t("tareas.accion.mirarse_espejo")
				)
		return ""
	var tengo := _id(mano)
	if tengo.begins_with("bolsa_") and id == "contenedor":
		return Copy.t("tareas.accion.tirar_bolsa")
	# Con la bolsa vieja en la mano igual se puede poner la nueva.
	if tengo.begins_with("bolsa_") and tachos.has(id) and tachos[id].estado == "vacio":
		return Copy.t("tareas.accion.poner_bolsa_nueva")
	if tengo == "balde" and id == "pileta" and not balde_agua:
		return Copy.t("tareas.accion.llenar_balde")
	if tengo == "balde" and id == "gotera":
		return Copy.t("lista.tormenta.balde_dejar")
	if tengo == "trapeador" and id == "balde":
		return Copy.t("tareas.accion.mojar_trapeador") if balde_agua else Copy.t("tutorial.balde_vacio")
	if mano == caja and huecos.has(id) and huecos[id].filas < cupos(id):
		return Copy.t("tareas.accion.reponer")
	return ""


## Áreas de la lista que con algo en la mano no hacen nada con [E]: o son blancos
## del clic sostenido o esperan otro objeto. turno.gd no las usa ni muestra su [E].
func bloquea(mano: RigidBody3D, blanco) -> bool:
	if mano == null or accion(mano, blanco) != "":
		return false
	var id := _id(blanco)
	if id == "pileta" and _id(mano) == "balde":
		return balde_agua
	if id == "planilla":
		return accion(null, blanco) == ""
	return tachos.has(id) or id in ["mancha", "espejo"] or huecos.has(id) or BOCAS.has(id)


## Ayuda sin [E] para lo que se mira y todavía no se puede usar. Vacío si no corresponde.
func indicio(mano: RigidBody3D, blanco) -> String:
	var id := _id(blanco)
	if _id(mano) == "balde":
		if id == "pileta" and balde_agua:
			return Copy.t("tutorial.lleno")
		if id == "" and j.ajustes.valores.guias and not hecho.trapear:
			return Copy.t("tutorial.apoyar_balde") if balde_agua else Copy.t("tutorial.llevar_balde")
	if id == "" or accion(mano, blanco) != "":
		return ""
	var herramienta := str(mano.get_meta("herramienta", "")) if mano else ""
	var prompt := str(blanco.get_meta("prompt", ""))
	match id:
		"mancha":
			if herramienta == "trapear":
				return ""
			return prompt + "  ·  " + Copy.t("tareas.ayuda.trapeador_deposito") if j.ajustes.valores.guias else prompt
		# Con algo en la mano el espejo solo se nombra: a las 03:12 dice que está empañado.
		"espejo":
			return prompt
		# Sin nada medido para anotar, la planilla se mira y no ofrece [E].
		"planilla":
			if accion(null, blanco) != "":
				return ""
			if medidas.size() < BOCAS.size():
				return prompt + "  ·  " + Copy.t("tareas.ayuda.medidores_playon")
			return prompt
	if huecos.has(id):
		return prompt + "  ·  " + Copy.t("tareas.ayuda.caja_en_deposito") if not hecho.reponer else ""
	if BOCAS.has(id):
		if _medicion:
			return Copy.t("tareas.ayuda.midiendo")
		return prompt + "  ·  " + Copy.t("tareas.ayuda.manos_libres")
	if tachos.has(id):
		var estado: String = tachos[id].estado
		# Con la bolsa nueva puesta no queda nada que hacer: se mira, sin [E].
		if mano == null:
			return prompt if estado == "nuevo" else ""
		if _id(mano).begins_with("bolsa_"):
			return Copy.t("tareas.ayuda.tacho_basura_primero") if estado == "lleno" else ""
		return Copy.t("tareas.ayuda.tacho_sin_bolsa") if estado == "vacio" else ""
	return ""


## Verbo del clic sostenido con una herramienta en la mano. Vacío si no es herramienta.
func clic(mano: RigidBody3D) -> String:
	if mano == null:
		return ""
	match str(mano.get_meta("herramienta", "")):
		"trapear":
			return Copy.t("tareas.accion.trapear")
	return ""


## Una sola instrucción para la herramienta en la mano según lo que se mira.
func instruccion(mano: RigidBody3D, blanco) -> String:
	if mano == null:
		return ""
	var id := _id(blanco)
	match str(mano.get_meta("herramienta", "")):
		"trapear":
			if not j.ajustes.valores.guias:
				return _barra(Copy.t("tareas.ayuda.trapeando")) if avance_frote >= 0.0 else ""
			var quedan := _sucias()
			if quedan == 0:
				return Copy.t("tareas.ayuda.piso_limpio")
			if humedo <= 0:
				if id == "balde":
					return ""
				return (
					Copy.t("tareas.ayuda.seco_mojalo_balde")
					if balde_agua
					else Copy.t("tareas.ayuda.balde_vacio_llenalo")
				)
			var resto := (
				Copy.t("tareas.ayuda.queda_1_mancha")
				if quedan == 1
				else Copy.t("tareas.ayuda.quedan_manchas", {"n": quedan})
			)
			if id == "mancha":
				return (
					(
						_barra(Copy.t("tareas.ayuda.trapeando"))
						if avance_frote >= 0.0
						else Copy.t("tareas.ayuda.mantene_trapear")
					)
					+ "  ·  "
					+ resto
				)
			return Copy.t("tareas.ayuda.trapeador_mojado") + "  ·  " + resto
	return ""


func _barra(verbo: String) -> String:
	var n := clampi(roundi(avance_frote * 8), 0, 8)
	return verbo + "  " + "▮".repeat(n) + "▯".repeat(8 - n)


func ejecutar(mano: RigidBody3D, blanco):
	var id := _id(blanco)
	if mano == null and BOCAS.has(id):
		_medir(id)
		return
	if mano == null or (_id(mano).begins_with("bolsa_") and tachos.has(id)):
		if tachos.has(id):
			var t: Dictionary = tachos[id]
			if t.estado == "lleno" and mano == null:
				var b: RigidBody3D = t.bolsa
				_sacar(b)
				b.global_position = t.pos + Vector3.UP * .7
				o.agarrar(b)
				t.estado = "vacio"
				j.sonido.play_fx("bolsa", t.pos + Vector3.UP * .5)
			elif t.estado == "vacio":
				t.estado = "nuevo"
				j.sonido.play_fx("bolsa", t.pos + Vector3.UP * .5)
				_revisar()
			_mostrar()
			return
		match id:
			"lista":
				leer()
			"lista_cierre":
				leer_cierre()
			"caja", "cajon":
				if en_cierre and not cierre.contar:
					_contar_caja()
			"contenedor":
				_abrir(not _tapa_abierta)
			"planilla":
				_anotar()
			"espejo":
				j.hud.aviso(
					Copy.t("tareas.espejo.empanado") if _espejo.visible else Copy.t("tareas.espejo.limpio"), 4.0
				)
		return
	var tengo := _id(mano)
	if tengo.begins_with("bolsa_") and id == "contenedor":
		_abrir(true)
		_tirar_bolsa(mano)
	elif tengo == "balde" and id == "gotera":
		_poner_balde(mano)
	elif tengo == "balde" and id == "pileta":
		if balde_agua:
			return
		balde_agua = true
		_animar_agua(true)
		j.sonido.play_fx("enjuagar", j.mate.PILETA)
		j.mate._correr_agua(1.4)
		_mostrar()
	elif tengo == "trapeador" and id == "balde":
		if not balde_agua:
			_seco(blanco.global_position, true)
			return
		_animar_agua(false)
		humedo = 3
		_seco_avisado = 0.0
		j.sonido.play_fx("enjuagar", blanco.global_position)
		o.sacudir(.4)
	elif mano == caja and huecos.has(id) and huecos[id].filas < cupos(id):
		_llenar_sector(id)


func guia_caja() -> String:
	# Si gira rápido, un aviso en cola pediría volver a llenar un estante ya completo.
	var llenos := _llenos()
	if llenos == 0 or huecos.has(_id(j.blanco)):
		return Copy.t("tareas.ayuda.reposicion", {"hechos": llenos})
	var heladera: bool = huecos.hueco_gaseosas.filas == cupos("hueco_gaseosas")
	var pista := Copy.t("tareas.ayuda.ultimo")
	if llenos == 2 and not heladera:
		pista = Copy.t("tareas.ayuda.heladera")
	elif llenos == 1 and heladera:
		pista = Copy.t("tareas.ayuda.gondolas")
	return pista + "  ·  " + avance("reponer")


## El estado se actualiza al hacer clic, incluso si Nico se da vuelta, suelta la
## caja o se guarda la partida durante la animación de los productos.
func _llenar_sector(id: String):
	_reponiendo = id
	var inicio: int = huecos[id].filas
	var gaseosa := id == "hueco_gaseosas"
	_tanda = .85 if gaseosa else .68
	var paso := (.32 if gaseosa else .50) / (cupos(id) - inicio)
	while huecos[id].filas < cupos(id):
		var indice: int = huecos[id].filas - inicio
		_reponer(id)
		var nodo: Node3D = huecos[id].nodos.back()
		# Entran en fila, a mano, sin atravesar el frente de vidrio.
		nodo.position = Vector3(0, .024, .12 * HUECOS[id].get("cara", 1.0))
		nodo.hide()
		var anim := nodo.create_tween()
		anim.tween_interval(indice * paso + (.34 if gaseosa else 0.0))
		anim.tween_callback(nodo.show)
		if indice % (1 if gaseosa else 5) == 0:
			anim.tween_callback(j.sonido.play_fx.bind("estante", huecos[id].area.global_position))
		anim.tween_property(nodo, "position", Vector3.ZERO, .14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _abrir(abrir: bool):
	if _tapa_abierta == abrir:
		return
	_tapa_abierta = abrir
	if _tapa_anim:
		_tapa_anim.kill()
	_tapa_anim = create_tween()
	_tapa_anim.tween_property(_tapa, "rotation:x", 1.9 if abrir else 0.0, .35).set_trans(Tween.TRANS_QUAD)
	if not abrir and not _silencioso:
		j.sonido.play_fx("tapa", CONTENEDOR + Vector3.UP)


func _tirar_bolsa(b: RigidBody3D):
	if b.get_meta("tirada", false):
		return
	_guardar(b)
	b.set_meta("tirada", true)
	en_contenedor += 1
	j.sonido.play_fx("bolsa", CONTENEDOR + Vector3.UP)
	j.sonido.golpe("plastico", CONTENEDOR + Vector3.UP * .8, 5.0)
	if en_contenedor >= 2 and _basura_pendiente < 0.0 and not _asustado.has("basura") and not _silencioso:
		_basura_pendiente = SUSTO_BASURA_DEMORA
	_revisar()


## Lugares de cada hueco: un estante de góndola tiene quince, la heladera tres.
func cupos(id: String) -> int:
	return 15 if HUECOS[id].get("estante", false) else 3


func _llenos() -> int:
	var n := 0
	for id in huecos:
		if huecos[id].filas >= cupos(id):
			n += 1
	return n


func _reponer(id: String):
	var h: Dictionary = huecos[id]
	var d: Dictionary = HUECOS[id]
	var i: int = h.filas
	if i >= cupos(id):
		return
	var nodo := Node3D.new()
	add_child(nodo)
	# Lo que sale de la caja es igual a lo que ya hay en la góndola (interior.gd).
	if d.get("estante", false):
		# De izquierda a derecha, con la marca que le toca a cada lugar del estante.
		var marca: String = j.local.GONDOLAS[d.gondola][d.fila][floori(i / 3.0)]
		var azar := RandomNumberGenerator.new()
		azar.seed = i + 7
		j.local.armar(nodo, j.local.piezas(marca, j.local.lugar_gondola(i, d.fila, d.z, d.cara), d.cara, azar))
		# Las cajitas de cada lugar en una malla, como el resto de la góndola: con los dos estantes
		# llenos eran 45 llamadas de dibujo de más mirando el salón desde la caja.
		g.fundir(nodo, [], 64.0)
	elif id == "hueco_gaseosas":
		var x: float = d.x[i]
		j.local.armar(nodo, j.local.piezas_botella(d.marca, Vector3(x, d.y, d.z)))
	h.nodos.append(nodo)
	h.filas += 1
	if h.filas >= cupos(id):
		h.cartel.hide()
		h.area.collision_layer = 0
		if _llenos() == huecos.size():
			_rotular(caja, Copy.t("objeto.caja_vacia"))
	if _silencioso:
		return
	if _llenos() == 2 and h.filas >= cupos(id):
		_susto("reponer")
	_revisar()


func _medir(id: String):
	if _medicion:
		return
	var tapa: Node3D = _bocas_vis[id].tapa
	var aguja: Node3D = _bocas_vis[id].aguja
	var nivel := float(str(NIVELES[id]).replace(",", "."))
	var angulo := lerpf(2.1, -2.1, nivel / 2.)
	j.sonido.play_fx("varilla", BOCAS[id])
	var t := create_tween()
	_medicion = t
	t.set_trans(Tween.TRANS_SINE)
	t.tween_property(tapa, "rotation:x", -1.84, .35)
	t.tween_property(aguja, "rotation:y", angulo - .09, .36)
	t.tween_property(aguja, "rotation:y", angulo, .13)
	t.tween_interval(.56)
	t.tween_property(tapa, "rotation:x", 0., .32)
	t.tween_callback(
		func():
			_medicion = null
			aguja.rotation.y = 2.1
			var primera := medidas.is_empty()
			medidas[id] = true
			if j.desvio.activo:
				j.desvio.guardar()
			j.hud.aviso(Copy.t("tareas.lectura_medidor", {"nivel": NIVELES[id], "tanque": NOMBRE_BOCA[id]}), 4.5)
			if primera:
				_susto("tanques")
	)
	if j.prueba or j.ui.instantaneo:
		t.custom_step(3.0)


func _anotar():
	var nuevas := []
	for id in medidas:
		if not anotadas.has(id):
			nuevas.append(id)
			anotadas[id] = true
	if nuevas.is_empty():
		return
	# Guardar los datos al usar la hoja. El movimiento de la birome es sólo visual.
	if _escritura:
		_escritura.kill()
	for id in anotadas:
		if id not in nuevas:
			_renglones[id].show()
	_escritura = create_tween()
	for id in nuevas:
		var tinta: Label3D = _renglones[id]
		var origen := tinta.position + Vector3(.081, .025, .034)
		_escritura.tween_callback(_lapiz.show)
		_escritura.tween_callback(j.sonido.play_fx.bind("papel", PLANILLA))
		_escritura.tween_property(_lapiz, "position", origen, 0.)
		for i in 8:
			_escritura.tween_property(_lapiz, "position", origen + Vector3(0., .009 * (i % 2), -.009 * i), .047)
			if i == 4:
				_escritura.tween_callback(tinta.show)
	_escritura.tween_callback(_lapiz.hide)
	_revisar()
	if j.desvio.activo:
		j.desvio.guardar()
	if j.prueba or j.ui.instantaneo:
		_escritura.custom_step(3.)


# --- Herramientas ---------------------------------------------------------


func _notification(what: int):
	# La pausa deshabilita el mundo: nada de lo sostenido sigue andando al volver.
	if what == NOTIFICATION_DISABLED:
		frotando = false


func _physics_process(dt: float):
	avance_frote = -1.0
	var libre: bool = not j.pausa and j.ui.modo == "" and j.lectura == ""
	if _reponiendo != "" and libre:
		_tanda -= dt
		if _tanda <= 0.0:
			_reponiendo = ""
	if frotando and o.mano and libre:
		frotar(j.blanco, dt)
	if _basura_pendiente >= 0.0 and libre:
		_basura_pendiente = maxf(0.0, _basura_pendiente - dt)
		if _basura_pendiente <= 0.0 and j.nico.position.distance_to(CONTENEDOR) < SUSTO_BASURA_CERCA:
			_basura_pendiente = -1.0
			_susto("basura")
	# Papeles que el viento arrastra despacio por el playón. Las ráfagas de clima.gd los empujan más.
	var t := Time.get_ticks_msec() / 1000.0
	var soplo: float = 1.0 + j.clima.rafaga * .6
	var corrido: Vector3 = j.clima.viento * .02
	for p in papeles:
		if not p.visible:
			continue
		var f: float = p.get_meta("fase")
		var origen: Vector3 = p.get_meta("origen")
		p.global_position = origen + Vector3(sin(t * .23 + f) * .45, 0, cos(t * .17 + f * 1.7) * .3) * soplo + corrido
		p.rotation.y = sin(t * .4 + f) * .6
	for id in tachos:
		var b: RigidBody3D = tachos[id].bolsa
		if not b.visible or b == o.mano or b.get_meta("tirada", false):
			continue
		# Una bolsa que se cayó del mapa, o que quedó dormida arriba del techo, vuelve arriba de su tacho.
		if (
			b.global_position.y < -2.0
			or (b.sleeping and b.global_position.y > 3.3 and b.global_position.x > o.OESTE_PLAYON)
		):
			_sacar(b)
			b.global_position = tachos[id].pos + Vector3.UP * .75
			continue
		# Las bolsas tiradas a mano también cuentan si caen en el contenedor abierto.
		# Con la tapa cerrada quedan arriba hasta que se abre.
		var r: Vector3 = b.global_position - CONTENEDOR
		if _tapa_abierta and absf(r.x) < .9 and absf(r.z) < .58 and r.y > .9 and r.y < 1.6:
			_tirar_bolsa(b)


## Clic sostenido sobre lo que se mira. Devuelve true si hubo avance.
func frotar(blanco, dt: float) -> bool:
	if not o.mano or blanco == null or not is_instance_valid(blanco):
		return false
	var tipo := str(o.mano.get_meta("herramienta", ""))
	var id := _id(blanco)
	var dura := 0.0
	var fx := ""
	match tipo + ">" + id:
		"trapear>mancha":
			if humedo <= 0:
				_seco(blanco.global_position)
				return false
			dura = 1.6
			fx = "trapear"
		_:
			return false
	# Lo ya limpio no se sigue frotando.
	if float(blanco.get_meta("p", 0.0)) >= 1.0:
		return false
	var p: float = minf(1.0, float(blanco.get_meta("p", 0.0)) + dt / dura)
	blanco.set_meta("p", p)
	avance_frote = p
	o.sacudir(.12)
	_ruido -= dt
	if _ruido <= 0.0:
		_ruido = .5
		j.sonido.play_fx(fx, blanco.global_position)
	# El trapeador va borrando el barro del mismo piso.
	blanco.get_meta("vis").fuerza = _resto_barro(p)
	if p >= 1.0:
		_limpiar(blanco)
	return true


## Cuánto barro se ve a medio trapear. Lineal, a dos tercios ya no se distinguía del piso a oscuras y
## la lista seguía diciendo que faltaba una: queda a la vista hasta la última pasada.
func _resto_barro(p: float) -> float:
	return 1.0 - .6 * p * p


func _limpiar(a: Area3D):
	if not a.visible:
		return
	a.set_meta("p", 1.0)
	a.get_meta("vis").fuerza = 0.0
	a.hide()
	a.collision_layer = 0
	humedo = maxi(0, humedo - 1)
	if _sucias() == 2 and j.ajustes.valores.guias and not _silencioso:
		j.hud.aviso(Copy.t("tutorial.primera_pasada"), 2.6)
	if manchas.size() - _sucias() == 2:
		_susto("trapear")
	_revisar()


func _revisar():
	_mostrar()
	if not hecho.basura and en_contenedor >= 3 and tachos.values().all(func(t): return t.estado == "nuevo"):
		completar("basura")
	if not hecho.trapear and _sucias() == 0:
		completar("trapear")
	if not hecho.reponer and _llenos() == huecos.size():
		completar("reponer")
	if not hecho.tanques and anotadas.size() >= 2:
		completar("tanques")


# --- Sobresaltos y pistas -------------------------------------------------


## Un sobresalto chico por tarea, elegido al azar entre dos al empezar la partida.
func _susto(id: String):
	if _silencioso or _asustado.has(id):
		return
	_asustado[id] = true
	var s = j.sonido
	var aviso := ""
	match id + str(sustos[id]):
		"basura0":
			s.play_fx("gato", CONTENEDOR + Vector3.UP)
			aviso = Copy.t("tareas.susto.gato")
		"basura1":
			_abrir(false)
			aviso = Copy.t("tareas.susto.tapa")
		"trapear0":
			j.corriente.parpadear("shop", 1.1)
			s.play_fx("clic", Vector3(0, 3, 0))
		"trapear1":
			s.play_fx("bocina", Vector3(-30, 1.5, -22))
		"reponer0":
			s.golpe("carton", Vector3(6.8, 1.4, 4.5), 7.0)
		"reponer1":
			s.golpe("lata", Vector3(4.59, .96, .36), 5.0)
		"tanques0":
			if camioneta.visible:
				_faros_camioneta()
			else:
				s.play_fx("perro", Vector3(-20, 1, -35))
		"tanques1":
			s.play_fx("portazo", camioneta.global_position if camioneta.visible else Vector3(-30, 1, -22))
	if aviso != "":
		# Si en el medio se reinició o se restauró la lista, el aviso ya no corresponde.
		var revision := _revision
		j.temporizador(1.3).connect(
			func():
				if revision == _revision:
					j.hud.aviso(aviso, 3.2)
		)


func _faros_camioneta():
	var t := create_tween()
	for k in 2:
		t.tween_callback(
			func():
				for f in _faros:
					f.show()
		)
		t.tween_interval(.35)
		t.tween_callback(
			func():
				for f in _faros:
					f.hide()
		)
		t.tween_interval(.3)


## Lo que cambió cuando el reloj salta a las 03:12. Nada se anuncia: está para quien lo mire.
func de_madrugada():
	camioneta.show()
	# Puede llamarse de nuevo al retomar: las huellas no se duplican.
	if _huellas:
		return
	# Huellas de barro desde abajo de la marquesina hasta el vidrio de enfrente de la caja: alguien se
	# paró ahí, apoyó la mano para mirar adentro y siguió por el frente hasta la puerta del baño lateral.
	# Desde la caja se ven las del playón iluminado y la mano; las del umbral, desde la ventanilla.
	_huellas = Node3D.new()
	add_child(_huellas)
	_pisadas([Vector3(-.3, 0, -11.4), Vector3(1.5, 0, -7.2), Vector3(2.3, 0, -4.62)])
	for k in 2:
		var pie := Vector3(2.25 + k * .27, 0, -4.3 - k * .04)
		_rastro.append(g.ensuciar(pie, Vector2(.12, .28), "#3a2c1d", "pisada", k, PI + .08 - k * .16, _huellas))
	_rastro.append(g.ensuciar(Vector3(2.39, 0, -4.24), Vector2(.5, .2), "#3a2c1d", "barro", 3, 0.0, _huellas))
	# Las dos manos haciéndose pantalla contra el vidrio, a la altura de la cara. La derecha bajó
	# arrastrando el barro: esa raya es lo que se alcanza a ver desde la caja.
	for k in 3:
		var forma := "mano" if k < 2 else "barro"
		var pos := Vector3(2.24 + k * .4, 1.5 - k * .03, -4.024) if k < 2 else Vector3(2.66, 1.2, -4.025)
		var tam := Vector2(.17, .21) if k < 2 else Vector2(.15, .6)
		var marca: MeshInstance3D = g.mancha(_huellas, pos, tam, "#c7ae86", forma, k)
		marca.rotation = Vector3(PI / 2, 0, [.2, -.2, .03][k])
		# Desde el playón se ve el revés: el mismo plano espejado, no una cara doble (sería otro sombreador).
		var reves := marca.duplicate() as MeshInstance3D
		reves.scale.y = -1.0
		_huellas.add_child(reves)
	_pisadas(
		[
			Vector3(2.7, 0, -4.5),
			Vector3(5.4, 0, -4.7),
			Vector3(7.3, 0, -3.6),
			Vector3(8.3, 0, -1.7),
			Vector3(9.1, 0, -.45),
			Vector3(10.0, 0, -.55)
		]
	)
	# Alguien usó el baño: el espejo se empañó y le pasaron la mano para mirarse.
	_espejo.show()
	_espejo.material_override.albedo_texture = _vaho
	_espejo.material_override.albedo_color = Color("#dde4e2", .94)
	_espejo_area.set_meta("prompt", Copy.t("tareas.accion.espejo_empanado"))


func _pisadas(camino: Array):
	var lado := 1.0
	for i in camino.size() - 1:
		var a: Vector3 = camino[i]
		var b: Vector3 = camino[i + 1]
		var dir := (b - a).normalized()
		var normal := Vector3(-dir.z, 0, dir.x)
		var pasos := int(a.distance_to(b) / .36)
		for k in pasos:
			var p := a + dir * (k * .36) + normal * .08 * lado
			_rastro.append(g.ensuciar(p, Vector2(.12, .28), "#3a2c1d", "pisada", k, atan2(dir.x, dir.z), _huellas))
			lado = -lado


## Vaho del espejo: más espeso en los bordes, con la pasada de una mano a la altura de la cara
## y el agua que bajó desde ahí.
func _textura_vaho() -> ImageTexture:
	var lado := 128
	var img := Image.create(lado, lado, false, Image.FORMAT_RGBA8)
	var ruido := FastNoiseLite.new()
	ruido.seed = 312
	ruido.frequency = .045
	var gotas := []
	var azar := RandomNumberGenerator.new()
	azar.seed = 1203
	for k in 7:
		gotas.append([azar.randf_range(.3, .72), azar.randf_range(.012, .022), azar.randf_range(.55, .95)])
	for y in lado:
		for x in lado:
			var u := (x + .5) / lado
			var v := (y + .5) / lado
			var borde := minf(minf(u, 1.0 - u), minf(v, 1.0 - v))
			var a := .62 + .2 * ruido.get_noise_2d(x, y) + .18 * clampf(1.0 - borde * 8.0, 0.0, 1.0)
			# La pasada: una banda curva y despareja, más limpia en el medio que en las puntas.
			var curva := .4 + .07 * sin(u * 3.1 + .4)
			var ancho := .085 + .02 * ruido.get_noise_2d(x * 2.0 + 90, 0)
			var pasada := (
				clampf(1.0 - absf(v - curva) / ancho, 0.0, 1.0)
				* clampf((u - .14) * 7.0, 0.0, 1.0)
				* clampf((.88 - u) * 7.0, 0.0, 1.0)
			)
			a *= 1.0 - .86 * smoothstep(0.0, .45, pasada)
			for gota in gotas:
				var dx: float = absf(u - gota[0])
				if dx < gota[1] and v > curva and v < gota[2]:
					a *= .35 + .65 * dx / gota[1]
			img.set_pixel(x, y, Color(1, 1, 1, clampf(a, 0.0, 1.0)))
	return ImageTexture.create_from_image(img)
