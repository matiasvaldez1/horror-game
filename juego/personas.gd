extends Node3D
const Copy = preload("res://copy.gd")
## Modelos articulados, en metros. El frente local está en +Z.
## Cada segmento rígido usa una única malla con color en los vértices.

var _actores := {}
var _material := StandardMaterial3D.new()
var _sin_campera := false
var _vidrios := {}
# Cada actor tiene su capa visual propia desde la 13: la luz de su cara solo toca sus mallas,
# así no ilumina el vidrio ni a nadie que esté del otro lado de una puerta.
const CAPA_CARA := 12
## El juego (turno.gd): sólo para preguntar si alguien puede estar viendo a un actor (a_la_vista).
var j
## Más allá de esto (metros a la cámara) un actor visible se anima diez veces por segundo: a 45 m mide unos
## ocho píxeles de alto. Lo mismo el que queda fuera del cuadro. Caminar, mirar y vigilar siguen en cada
## cuadro.
const ANIMAR_LEJOS := 45.0
const RITMO_LEJOS := .1
## Quién lleva relleno en la cara y con cuánta energía. Son cinco y no más: cada uno ocupa una capa desde
## la 13, y la 18, la 19 y la 20 son del depósito, el baño y la gomería (turno.gd). Con un sexto, la luz
## de su cara alumbraría una habitación entera.
const RELLENO := {"mariana": .24, "hombre": .4, "sergio": .16, "cliente": .45, "vec_peaton": .3}
# Lo que no termina de cerrar en cada cara, muy de a poco (las rarezas del retrato están en pintar_caras.py).
# demora: segundos que siguen mirando después de que se les suelta la mirada.
# desfase: el párpado derecho baja un instante después que el izquierdo.
# labios: segundos que tarda la boca en arrancar y en parar respecto de la voz.
# tic: cada cuántos segundos, más o menos, la cabeza da un respingo chico (0 = nunca).
# menton: cuánto se estira la mandíbula hacia abajo, en metros.
# boca: cuánto más alta queda la comisura derecha, en metros: una sonrisa a medias que los ojos no acompañan.
const RAREZA := {
	"sergio": {"demora": .15, "desfase": 0.0, "labios": 0.0, "tic": 0.0, "menton": 0.0, "boca": .0005},
	"mariana": {"demora": 0.0, "desfase": 0.0, "labios": 0.0, "tic": 0.0, "menton": 0.0, "boca": 0.0},
	"cliente": {"demora": .35, "desfase": 0.0, "labios": .06, "tic": 20.0, "menton": .002, "boca": .0022},
	"hombre": {"demora": .2, "desfase": 0.0, "labios": 0.0, "tic": 0.0, "menton": 0.0, "boca": 0.0},
}
# Cómo es cada uno cuando habla, escucha o espera.
# manos: los brazos al hablar (abierta, frio, quieto, nervioso, suelto).
# vistazo: cada cuántos segundos, más o menos, los ojos se le van de la cara de Nico (0 = nunca).
# cejas: cuánto las mueve al preguntar o remarcar. inquieto: cuánto se acomoda el peso y los dedos.
# cerca: a cuántos metros le molesta que Nico se le venga encima (0 = no reacciona).
const ANIMO := {
	"sergio": {"manos": "abierta", "vistazo": 3.4, "cejas": 1.0, "inquieto": .45, "cerca": .7},
	# Camila no reacciona a nada (cerca 0): es lo que ve Nico, quieta. Julián no se queda quieto nunca.
	"mariana": {"manos": "quieto", "vistazo": 0.0, "cejas": 0.0, "inquieto": 0.0, "cerca": 0.0},
	"hombre": {"manos": "nervioso", "vistazo": 1.5, "cejas": 1.15, "inquieto": 1.0, "cerca": .8},
	"cliente": {"manos": "suelto", "vistazo": 4.2, "cejas": .6, "inquieto": .3, "cerca": .65},
	"vec_kiosquera": {"manos": "mostrador", "vistazo": 3.1, "cejas": .77, "inquieto": .42, "cerca": 0.},
	"don_oscar": {"manos": "mesura", "vistazo": 4.5, "cejas": .43, "inquieto": .19, "cerca": 0.},
	"viajero": {"manos": "nervioso", "vistazo": 1.82, "cejas": .94, "inquieto": .92, "cerca": 0.},
	"nico": {"manos": "", "vistazo": 3.0, "cejas": .6, "inquieto": .3, "cerca": 0.0},
}
## Se queja si Nico se le viene encima o se le queda mirando. El texto ya sale del guion.
## Camila no está: sólo dice las dos frases de culpa.gd. Julián tampoco: no le habla a Nico hasta el sábado.
signal reaccion(id: String, texto: String)
var COMENTARIOS := {
	"sergio": {"cerca": Copy.t("relevo.reaccion.cerca"), "mirada": Copy.t("relevo.reaccion.mirada")},
	"cliente": {"cerca": Copy.t("camionero.reaccion.cerca"), "mirada": Copy.t("camionero.reaccion.mirada")},
}
## Los que no se pueden encarar con [E]: Nico (sólo en la portada) y Camila (no es nadie con quien hablar).
const SIN_TRATO := ["nico", "mariana", "vec_lito"]
## La manera de quedarse clavado, sin retroceder, parpadear ni asentir. En «Ahora no» no la tiene nadie.
var impasibles: Array[String] = []
## Lo que el reparto de la calle no elige: doña Irma (vec_peaton) es canosa, de rodete y cardigan.
const VESTUARIO := {"vec_peaton": {"escala": .9, "pelo": "#b4ada3", "ropa": "#76657f", "pantalon": "#45413d"}}
## Camila como estaba el jueves 9. «seca»: campera de jean y pañuelo al cuello. «empapada»: todo más oscuro y
## con brillo, el pelo pegado, sin pañuelo y con las marcas en el cuello. Las dos están armadas y ocultas
## desde la carga: cambiar de una a otra es mostrar piezas y poner un material que ya se precalentó.
const VARIANTES := ["seca", "empapada"]
var _mojado: StandardMaterial3D
## Cada pisada de un actor que camina, para quien quiera oírla (el sonido no se llama desde acá).
signal paso(actor: String, pos: Vector3)
## Mariana dormida en el Renault (la figura de playa.gd): respira y se acomoda una sola vez si la miran.
var _dormida: Node3D
var _dormida_cuerpo: Node3D
var _dormida_base := Vector3.ZERO
var _dormida_t := 0.0
var _dormida_mirada := 0.0
var dormida_acomodo := -1.0
var dormida_visible := false
## Nico (su cámara) y una función que devuelve lo que tiene en la mano. Los pone atento().
var observador: Node3D
var _mano_de := Callable()
## Si devuelve false para un id, ese no reacciona a la cercanía (el clímax, Nico trabajando, la inquietud).
var _permite := Callable()
# La máscara de las caras de foto se deforma apenas: cejas, ceño, mandíbula y el iris dentro del ojo.
const MASCARA := """
shader_type spatial;
uniform sampler2D foto : source_color, filter_nearest;
uniform float capucha = 0.0;
uniform float cejas = 0.0;
uniform float ceno = 0.0;
uniform float mandibula = 0.0;
uniform vec2 mirada = vec2(0.0);

void vertex() {
	float y = VERTEX.y;
	float c = smoothstep(.118, .129, y) * (1.0 - smoothstep(.15, .178, y));
	VERTEX.y += (cejas - ceno * (1.0 - smoothstep(.012, .045, abs(VERTEX.x)))) * c;
	float m = 1.0 - smoothstep(.042, .056, y);
	VERTEX.y -= mandibula * m;
	VERTEX.z -= mandibula * m * .35;
}

void fragment() {
	vec2 lugar = vec2(mix(-.085, .085, UV.x), mix(.215, -.005, UV.y));
	vec2 uv = UV;
	for (int i = 0; i < 2; i++) {
		vec2 d = (lugar - vec2(float(i * 2 - 1) * .034, .111)) / vec2(.0165, .0058);
		uv -= vec2(mirada.x / .17, -mirada.y / .22) * clamp(1.0 - dot(d, d), 0.0, 1.0);
	}
	vec4 color = texture(foto, uv);
	// La capucha corta la luz de la marquesina sobre los ojos.
	float sombra = smoothstep(.042, .107, lugar.y + abs(lugar.x) * .19);
	ALBEDO = color.rgb * mix(1.0, mix(.052, .003, sombra), capucha);
	ALPHA = color.a;
	ALPHA_SCISSOR_THRESHOLD = .5;
	ROUGHNESS = .95;
}
"""
var _sombreador: Shader


class Actor:
	var raiz: Node3D
	var pelvis: Node3D
	var cuerpo: Node3D
	var cabeza: Node3D
	var boca: Node3D
	var ojos: Node3D
	var area: Area3D
	var brazos: Array[Node3D] = []
	var codos: Array[Node3D] = []
	var muslos: Array[Node3D] = []
	var rodillas: Array[Node3D] = []
	var pies: Array[Node3D] = []
	var munecas: Array[Node3D] = []
	var pupilas: Node3D
	var parpados: Array[Node3D] = []
	var labio := 0.0
	var labio_habla := false
	var labio_espera := 0.0
	var soltar := 0.0
	var tic := 0.0
	var tic_t := -1.0
	var tic_giro := Vector3.ZERO
	var llaves: Node3D
	var mopa: Node3D
	var camino: Array[Vector3] = []
	var velocidad := 1.4
	var lluvia := 0.0
	var cubierta := 0.0
	var rapidez := 0.0
	var escala := 1.0
	var rumbo := 0.0
	var giro := 0.0
	var desvio := 0.0
	var paso := 0.0
	var marcha := 0.0
	var zancada := 0.0
	var pisar := 0.0
	var tiempo := 0.0
	## Tiempo sin animar acumulado lejos de la cámara (ANIMAR_LEJOS).
	var atraso := 0.0
	var voz := 0.0
	var habla := false
	var id := ""
	var calma := 1.0
	var mira = null
	var resortes := {}
	var parpadeo := 3.0
	var ultimo_reposo := ""
	var quieto := ""
	var quieto_t := 0.0
	var quieto_dur := 0.0
	var quieto_lado := 1.0
	var quieto_fijo := false
	var espera := 2.0
	var gesto := ""
	var gesto_t := 0.0
	var gesto_dur := 0.0
	var gesto_obj = null
	var gesto_brazo := 0
	var gesto_w := 0.0
	# El gesto anterior se desvanece en vez de cortarse cuando llega otro.
	var previo := ""
	var previo_t := 0.0
	var previo_w := 0.0
	var previo_obj = null
	var previo_brazo := 0
	var vigila = null
	var ciego := 0.0
	var sondeo := 0.0
	var tanteo := false
	var ladeo := 0.0
	var pegado := false
	var al_llegar := ""
	var termo: Node3D
	var celular: MeshInstance3D
	var colgante: Node3D
	var rebote: SpotLight3D
	var azar := RandomNumberGenerator.new()
	var piel := "#bd8665"
	var pelo := "#32251e"
	var ropa := "#385774"
	var pantalon := "#393e47"
	var foto: Image
	var parpado := "#c08a6a"
	# Ojos que van y vienen: microsacadas, vistazos fuera de la cara y la mirada que les queda en la máscara.
	var sacada := Vector2.ZERO
	var sacada_t := .5
	var vistazo := ""
	var vistazo_t := 0.0
	var vistazo_espera := 2.0
	var vistazo_lado := 1.0
	var cierre := 0.0
	# Boca con la voz: cada sílaba llega con la demora de RAREZA.labios y abre distinto.
	var silabas: Array[float] = []
	var apertura := 0.0
	var abre := 0.0
	var vocal := 1.0
	var con_voz := false
	var sin_voz := 0.0
	var tono := ""
	var golpe := 0.0
	var cejas := 0.0
	var ceno := 0.0
	var cejas_nodo: Node3D
	var encapuchado := false
	var cara: ShaderMaterial
	var cara_antes := Vector4(INF, 0, 0, 0)
	var mirada_antes := Vector2(INF, 0)
	var escucha := 0.0
	var asiente := -1.0
	var asiente_espera := 4.0
	# Cuerpo: el peso que pasa de una pierna a la otra, la inercia al frenar y el paso atrás.
	var apoyo := 0.0
	var apoyo_meta := 1.0
	var apoyo_t := 6.0
	var inercia := 0.0
	var aliento := 0.0
	var respiracion := 0.0
	var rapidez_antes := 0.0
	var reculando := false
	var cerca_t := 0.0
	var fijado_t := 0.0
	var enfriar := 0.0
	var reojo := 0.0
	var echado := 0.0
	# Bajar y subir del auto: el cuerpo agachado que se endereza (o se mete) antes de caminar (o de ocultarse).
	var transicion := ""
	var transicion_t := 0.0
	var transicion_dur := 0.0
	var agache := 0.0
	# Ceño, cejas y si la expresión manda sobre el tono de la frase (el hombre: neutra y fija).
	var expresion := Vector3.ZERO
	# Lo que mira o hace cuando Nico no lo mira: puntos o nodos por nombre, y la distracción de turno.
	var distracciones := {}
	var ajeno := ""
	var ajeno_t := 0.0
	var suelto_t := 0.0
	var capa_sola := 0
	var variante := "seca"
	var fotos := {}
	# Pie apoyado clavado al piso: dónde quedó (en el espacio del actor) y el giro del cuerpo al apoyarlo.
	# Al levantarlo, lo que se había corrido vuelve de a poco en el aire, no de golpe.
	var ancla: Array = [null, null]
	var ancla_yaw := [0.0, 0.0]
	var suelta: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]


class Pieza:
	var superficie := SurfaceTool.new()

	func _init():
		superficie.begin(Mesh.PRIMITIVE_TRIANGLES)

	func tri(a: Vector3, b: Vector3, c: Vector3, color: String):
		var normal := (c - a).cross(b - a).normalized()
		superficie.set_normal(normal)
		superficie.set_color(Color(color))
		superficie.add_vertex(a)
		superficie.add_vertex(b)
		superficie.add_vertex(c)

	func panel(a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: String):
		tri(a, b, c, color)
		tri(a, c, d, color)

	# Cada sección describe [altura, radio lateral, radio frontal, desplazamiento Z, X].
	func forma(filas: Array, color: String, n: int = 8):
		var anterior: Array[Vector3] = []
		for f in filas:
			var centro := Vector3(f[4] if f.size() > 4 else 0.0, f[0], f[3] if f.size() > 3 else 0.0)
			var actual: Array[Vector3] = []
			for i in n:
				var ang := TAU * (i + .5) / n
				actual.append(centro + Vector3(sin(ang) * f[1], 0, cos(ang) * f[2]))
			for i in n:
				var j := (i + 1) % n
				if anterior.is_empty():
					tri(centro, actual[i], actual[j], color)
				else:
					panel(anterior[i], actual[i], actual[j], anterior[j], color)
				if f == filas[-1]:
					tri(centro, actual[j], actual[i], color)
			anterior = actual

	func frente(x: float, y: float, z: float, w: float, h: float, color: String, inclina: float = 0.0):
		var centro := Vector3(x, y, z)
		var h2 := Vector3(0, h * .5, 0)
		var w2 := Vector3(w * .5, inclina * .5, 0)
		panel(centro - w2 - h2, centro - w2 + h2, centro + w2 + h2, centro + w2 - h2, color)

	func terminar(padre: Node3D, mat: Material, prenda := false) -> MeshInstance3D:
		var parte := MeshInstance3D.new()
		if prenda:
			parte.name = "Prenda"
		parte.mesh = superficie.commit()
		parte.material_override = mat
		padre.add_child(parte)
		return parte


func _raro(a: Actor, clave: String) -> float:
	return RAREZA[a.id][clave] if RAREZA.has(a.id) else 0.0


func _articulacion(padre: Node3D, pos: Vector3) -> Node3D:
	var nodo := Node3D.new()
	padre.add_child(nodo)
	nodo.position = pos
	return nodo


func build(g):
	_material.vertex_color_use_as_albedo = true
	_material.vertex_color_is_srgb = true
	_material.roughness = .91
	_mojado = _material.duplicate()
	_mojado.albedo_color = Color(.5, .54, .6)
	_mojado.roughness = .32
	_mojado.metallic_specular = .6
	for id in ["mariana", "hombre", "sergio", "nico", "cliente"]:
		var a := Actor.new()
		_actores[id] = a
		a.id = id
		a.azar.randomize()
		a.raiz = _articulacion(self, Vector3.ZERO)
		a.raiz.name = id.capitalize()
		var nombre := Copy.t("personas.nombre.camila")
		if id == "hombre":
			# Julián: veintiocho, campera de nailon azul, jean y zapatillas. Torpe, no se queda quieto.
			nombre = Copy.t("personas.nombre.hombre")
			a.piel = "#c39a7c"
			a.ropa = "#2b4b8d"
			a.pantalon = "#43566e"
			a.pelo = "#2b211b"
			a.escala = 1.0
			a.tiempo = 2.25
			a.calma = 1.1
		elif id == "sergio":
			# El encargado: cincuenta y pico, cansado, termina su turno y se va a la casa de atrás.
			nombre = Copy.t("personas.nombre.sergio")
			a.piel = "#bc8565"
			# Campera azul de la estación: un punto más clara que el azul YPN para que se lea bajo los tubos.
			a.ropa = "#223f77"
			a.pantalon = "#2f343b"
			a.pelo = "#6b5f55"
			a.escala = 1.01
			a.tiempo = 1.7
			a.calma = .7
		elif id == "cliente":
			# Un camionero de paso, antes de las dos: campera gastada, jean y ganas de seguir viaje.
			nombre = Copy.t("personas.nombre.camionero")
			a.piel = "#c08868"
			a.ropa = "#5d4a36"
			a.pantalon = "#2e3a4f"
			a.pelo = "#3d3631"
			a.escala = 1.02
			a.tiempo = 3.3
			a.calma = .95
		elif id == "nico":
			# Solo aparece en los planos de la portada: el juego es en primera persona.
			nombre = Copy.t("personas.nombre.nico")
			a.piel = "#c99474"
			a.ropa = "#26515b"
			a.pantalon = "#2a2e36"
			a.pelo = "#1b1512"
			a.escala = 1.0
			a.tiempo = 1.3
			a.calma = .8
		else:
			# Camila: veinticuatro, campera de jean clara y pañuelo. Lo que ve Nico: quieta.
			a.piel = "#d49d78"
			a.ropa = "#7391b1"
			a.escala = .945
			a.calma = .2
		_armar(g, a, nombre)


## El reparto secundario comparte la marcha, las miradas y la cámara de diálogo.
func vecino(
	g, id: String, nombre: String, escala: float, piel: String, pelo: String, ropa: String, pantalon: String
) -> Actor:
	var a := Actor.new()
	_actores[id] = a
	a.id = id
	a.azar.seed = id.hash()
	a.raiz = _articulacion(self, Vector3.ZERO)
	a.raiz.name = id.capitalize()
	a.escala = escala
	a.piel = piel
	a.pelo = pelo
	a.ropa = ropa
	a.pantalon = pantalon
	for clave in VESTUARIO.get(id, {}):
		a.set(clave, VESTUARIO[id][clave])
	_armar(g, a, nombre)
	return a


func _armar(g, a: Actor, nombre: String):
	var id := a.id
	_cargar_foto(a)
	var rig := _articulacion(a.raiz, Vector3.ZERO)
	rig.scale = Vector3.ONE * a.escala
	a.pelvis = _articulacion(rig, Vector3(0, .887, 0))
	a.cuerpo = _articulacion(a.pelvis, Vector3.ZERO)
	a.cabeza = _articulacion(a.cuerpo, Vector3(0, .616, .009))
	a.boca = _articulacion(a.cabeza, Vector3(0, .056, .109))
	a.ojos = _articulacion(a.cabeza, Vector3(0, .111, .107))
	var hombros := .188 if id in ["mariana", "casa_mama"] else .218
	for lado in [-1, 1]:
		var brazo := _articulacion(a.cuerpo, Vector3(lado * hombros, .492, 0))
		var codo := _articulacion(brazo, Vector3(0, -.306, 0))
		a.brazos.append(brazo)
		a.codos.append(codo)
		a.munecas.append(_mano(codo, lado, a.piel))
		_pierna(a, lado, id in ["mariana", "casa_mama"], "#c6c3b8" if id == "hombre" else "")
	_cara(a, id)
	_ropa(a, id)
	if id == "hombre":
		_llaves(a)
	if id == "sergio":
		_encargado(a)
	if id == "mariana":
		_celular(a)
		_como_el_jueves(a)
	if id == "nico":
		_uniforme(a)
	if RELLENO.has(id):
		_luz_rostro(a, RELLENO.keys().find(id))
	a.area = g.action(
		a.raiz,
		Vector3(0, 1.327 * a.escala, 0),
		Vector3(.55, .86 * a.escala, .385),
		id,
		Copy.t("personas.accion.hablar", {"nombre": nombre})
	)
	if id in SIN_TRATO:
		a.area.remove_from_group("interactivos")
	ocultar(id)


# Un relleno tenue y cálido delante de la cara, como el rebote de la marquesina en la piel.
# Vive en la cabeza y solo alumbra la capa del propio actor.
func _luz_rostro(a: Actor, indice: int):
	a.rebote = SpotLight3D.new()
	a.rebote.name = "Relleno"
	a.rebote.position = Vector3(.16, .2, .48)
	if a.id in ["mariana", "don_oscar", "viajero"]:
		a.rebote.position = Vector3(.34, .17, .41)
	a.rebote.light_color = Color("#f4e2cc")
	# Haz acotado a la cabeza, dirigido al centro de la cara en coordenadas locales.
	a.rebote.basis = Basis.looking_at(-a.rebote.position.normalized())
	a.rebote.spot_angle = 62.
	a.rebote.spot_angle_attenuation = 2.
	a.rebote.spot_range = 1.05
	a.rebote.spot_attenuation = 1.2
	a.rebote.light_specular = 0.0
	a.rebote.light_energy = 0.0
	a.rebote.shadow_enabled = false
	a.rebote.light_cull_mask = 1 << (CAPA_CARA + indice)
	a.rebote.visible = false
	a.cabeza.add_child(a.rebote)
	_capas(a)


func _capas(a: Actor):
	if a.rebote == null:
		return
	for m: MeshInstance3D in a.raiz.find_children("*", "MeshInstance3D", true, false):
		m.layers = 1 | a.rebote.light_cull_mask


# Campera de trabajo azul de la estación con vivos naranjas, termo en la izquierda y las llaves en el cinto.
func _encargado(a: Actor):
	var p := Pieza.new()
	p.forma([[.25, .222, .167], [.297, .224, .169]], "#ba5229", 10)
	p.forma([[.262, .2225, .1685], [.271, .2235, .1688]], "#e2cfa3", 10)
	# Credencial, birome en el bolsillo y cierre.
	p.frente(-.104, .392, .166, .074, .046, "#dcd2b6")
	p.frente(-.104, .386, .1665, .052, .007, "#2c3a44")
	p.frente(.118, .4, .167, .008, .05, "#1c2c3c")
	p.frente(.118, .427, .168, .009, .01, "#a82216")
	p.forma([[.056, .236, .165], [.082, .234, .164]], "#1d1b1c", 10)
	p.frente(0, .069, .168, .052, .03, "#8a7657")
	p.terminar(a.cuerpo, _material)
	for i in 2:
		p = Pieza.new()
		p.forma([[-.16, .081, .078], [-.12, .083, .08]], "#ba5229")
		p.terminar(a.brazos[i], _material)
		p = Pieza.new()
		p.forma([[-.262, .06, .064], [-.228, .07, .073]], "#ba5229")
		p.terminar(a.codos[i], _material)
	# Reloj de pulsera en la derecha, el que mira cuando se quiere ir.
	p = Pieza.new()
	p.forma([[-.235, .047, .051], [-.215, .048, .052]], "#261c16")
	p.forma([[-.237, .018, .019, 0, .049], [-.213, .018, .019, 0, .049]], "#a49c84", 6)
	p.terminar(a.codos[1], _material)
	# Termo verde de los de siempre, agarrado del cuerpo.
	a.termo = _articulacion(a.munecas[0], Vector3(.034, 0, .012))
	p = Pieza.new()
	p.forma(
		[[-.37, .036, .036], [-.355, .041, .041], [-.12, .041, .041], [-.095, .034, .034], [-.075, .029, .029]],
		"#2c5a3b",
		10
	)
	p.forma([[-.075, .031, .031], [-.03, .031, .031], [-.022, .024, .024]], "#b8b7ae", 10)
	p.forma([[-.3, .0415, .0415], [-.285, .0415, .0415]], "#b8b7ae", 10)
	p.terminar(a.termo, _material)
	a.colgante = _articulacion(a.cuerpo, Vector3(.15, .045, .082))
	_manojo(a.colgante)


func _pierna(a: Actor, lado: int, entallada: bool, calzado := ""):
	var muslo := _articulacion(a.pelvis, Vector3(lado * .092, 0, 0))
	var rodilla := _articulacion(muslo, Vector3(0, -.42, 0))
	var pie := _articulacion(rodilla, Vector3(0, -.41, 0))
	a.muslos.append(muslo)
	a.rodillas.append(rodilla)
	a.pies.append(pie)
	var p := Pieza.new()
	p.forma(
		[[-.452, .067, .069], [-.34, .074, .082], [-.13, .089, .098], [.01, .095, .106], [.07, .076, .086]], a.pantalon
	)
	p.terminar(muslo, _material)
	p = Pieza.new()
	var bota := .06 if entallada else .076
	p.forma(
		[
			[-.404, bota, .081],
			[-.352, bota + .009, .084],
			[-.315, bota, .073],
			[-.149, .072, .083, -.015],
			[-.051, .065, .075],
			[.042, .064, .072]
		],
		a.pantalon
	)
	p.terminar(rodilla, _material)
	p = Pieza.new()
	p.forma([[-.092, .072, .147, .053], [-.065, .073, .147, .053]], "#171719")
	p.forma(
		[[-.065, .072, .145, .054], [-.03, .072, .142, .052], [.022, .061, .085, .006], [.065, .06, .066, -.005]],
		calzado if calzado != "" else ("#503a2d" if entallada else "#282421")
	)
	p.terminar(pie, _material)


# Teléfono de teclas. La tapa de la batería y el ojal de la correa dan hacia Nico.
func _celular(a: Actor):
	var p := Pieza.new()
	p.forma([[-.052, .019, .008], [-.045, .024, .011], [.044, .024, .011], [.055, .018, .01]], "#273141")
	p.forma([[.038, .0245, .0115], [.041, .0245, .0115]], "#9b9d9d")
	p.frente(0., -.009, .011, .034, .069, "#485467")
	p.frente(0., .018, .0115, .019, .004, "#a6afb5")
	p.forma([[.05, .005, .005, 0., .012], [.076, .004, .004, 0., .012]], "#222831")
	a.celular = p.terminar(a.munecas[1], _material)
	a.celular.position = Vector3(-.026, -.089, .018)
	a.celular.hide()


# La mano cuelga de una muñeca propia para que pueda girar sola.
func _mano(codo: Node3D, lado: int, piel: String) -> Node3D:
	var muneca := _articulacion(codo, Vector3(0, -.25, 0))
	var p := Pieza.new()
	# Palma, pulgar y cuatro dedos apenas curvados.
	p.forma([[-.1, .023, .044], [-.079, .028, .048], [-.024, .024, .032], [.011, .025, .032]], piel, 6)
	p.forma(
		[
			[-.12, .011, .013, .052, -lado * .018],
			[-.1, .016, .019, .051, -lado * .024],
			[-.064, .016, .019, .035, -lado * .013]
		],
		piel,
		6
	)
	for i in 4:
		var z := -.0315 + .021 * i
		var punta: float = [-.142, -.157, -.164, -.158][i]
		p.forma(
			[[punta, .009, .009, z, -lado * .022], [-.126, .014, .011, z, -lado * .009], [-.086, .018, .012, z]],
			piel,
			5
		)
	p.terminar(muneca, _material)
	return muneca


const MANGO_ARRIBA := Vector3(0, .55, .22)
const MANGO_ABAJO := Vector3(0, -.84, .92)


# Chomba de la estación con la franja naranja y el secador de piso.
func _uniforme(a: Actor):
	var p := Pieza.new()
	p.forma([[.3, .226, .167], [.35, .226, .166]], "#ba5229", 10)
	p.forma([[.535, .1, .094], [.585, .1, .092]], "#ba5229", 10)
	p.terminar(a.cuerpo, _material, true)
	# El secador apoya en el piso y gira con los brazos, sin heredar el ladeo de la pelvis.
	a.mopa = _articulacion(a.pelvis.get_parent(), Vector3(0, .871, 0))
	var arriba := MANGO_ARRIBA
	var abajo := MANGO_ABAJO
	var eje := (arriba - abajo).normalized()
	var frente := Vector3.RIGHT.cross(eje).normalized()
	var palo := _articulacion(a.mopa, (arriba + abajo) * .5)
	palo.basis = Basis(eje.cross(frente), eje, frente)
	var largo := arriba.distance_to(abajo) * .5
	p = Pieza.new()
	p.forma([[-largo, .014, .014], [largo, .014, .014]], "#a07a4c", 6)
	p.terminar(palo, _material)
	# Las secciones de cuatro lados tienen las esquinas a 45°: el radio va dividido por 0,707.
	p = Pieza.new()
	p.forma([[.0, .311, .057], [.04, .311, .057]], "#2d5f9a", 4)
	p.forma([[-.03, .325, .092], [.0, .325, .092]], "#cfc6aa", 4)
	p.terminar(_articulacion(a.mopa, abajo), _material)


# El manojo de llaves, sólo visible mientras lo hace girar.
func _llaves(a: Actor):
	a.llaves = _articulacion(a.munecas[0], Vector3(.012, -.125, .03))
	_manojo(a.llaves)
	a.llaves.hide()


func _manojo(padre: Node3D):
	var p := Pieza.new()
	p.forma([[-.003, .016, .016], [.003, .016, .016]], "#8f8a80", 8)
	p.forma([[-.006, .009, .009, .0, -.024], [.006, .009, .009, .0, -.024]], "#2f3a2c", 6)
	p.forma([[-.058, .006, .003, .0, .014], [-.004, .009, .004, .0, .014]], "#c9b57a", 4)
	p.forma([[-.05, .005, .003, .0, -.004], [.0, .008, .004, .0, -.004]], "#a8a39a", 4)
	p.terminar(padre, _material)


func _cara(a: Actor, id: String):
	var p := Pieza.new()
	var mujer := id in ["mariana", "vec_kiosquera", "vec_peaton", "vec_fm", "casa_mama"]
	var menton := .045 if mujer else .06
	p.forma(
		[
			[.009 - _raro(a, "menton"), menton, .056, .037],
			[.036, .077, .084, .019],
			[.085, .09, .105, .008],
			[.127, .096, .108, .004],
			[.181, .094, .11, -.001],
			[.223, .072, .089, -.006],
			[.245, .03, .041, -.009]
		],
		a.piel,
		12
	)
	# Puente y alas de la nariz, sien, orejas y arcos superciliares.
	if not a.foto:
		p.forma(
			[[.074, .014, .011, .111], [.082, .018, .021, .114], [.097, .011, .014, .112], [.137, .009, .006, .105]],
			a.piel,
			6
		)
	# Las cejas modeladas van en una pieza aparte para poder levantarlas.
	var cejas := Pieza.new()
	for d in [-1, 1]:
		p.forma(
			[[.071, .009, .009, 0, d * .094], [.105, .015, .02, .002, d * .093], [.134, .012, .015, 0, d * .093]],
			a.piel,
			6
		)
		if not a.foto:
			cejas.frente(
				.036 * d, .134, .109, .047, .007 if mujer else .011, a.pelo, d * (.005 if id == "hombre" else -.003)
			)
		if mujer:
			p.forma([[.057, .003, .003, .013, d * .105], [.071, .006, .006, .013, d * .105]], "#e2b962", 5)
	p.forma(
		[
			[.128, .094, .105, -.014],
			[.18, .104, .119, -.008],
			[.221, .091, .102, -.011],
			[.251, .057, .072, -.005],
			[.259, .02, .02, -.001]
		],
		a.pelo,
		10
	)
	if id in ["vec_kiosquera", "vec_peaton"]:
		# Rodete y canas sueltas junto a las orejas.
		p.forma([[.075, .04, .03, -.106], [.136, .073, .07, -.122], [.20, .05, .046, -.115]], a.pelo, 9)
		for d in [-1, 1]:
			p.forma(
				[[.085, .008, .019, .025, .087 * d], [.155, .027, .048, .02, .081 * d], [.2, .024, .02, .02, .072 * d]],
				"#c0b6a8",
				7
			)
	elif mujer:
		# Pelo recogido, dos mechones asimétricos y cola baja.
		p.forma(
			[
				[-.178, .024, .025, -.149, .037],
				[-.086, .048, .044, -.155, .016],
				[.068, .037, .031, -.126],
				[.091, .021, .027, -.118]
			],
			a.pelo,
			7
		)
		p.forma([[.056, .039, .04, -.128], [.073, .037, .038, -.121]], "#7c342c", 8)
		p.forma(
			[
				[.022, .007, .01, .044, -.077],
				[.123, .018, .03, .066, -.082],
				[.18, .028, .029, .083, -.063],
				[.207, .033, .026, .072, -.039]
			],
			a.pelo,
			6
		)
		p.forma(
			[[.065, .007, .01, .055, .083], [.145, .019, .027, .071, .077], [.201, .035, .037, .058, .046]], a.pelo, 6
		)
		p.panel(
			Vector3(-.089, .142, .095),
			Vector3(-.063, .214, .082),
			Vector3(.034, .23, .086),
			Vector3(.009, .178, .119),
			a.pelo
		)
	elif id in ["nico", "vec_pibe"]:
		# Pelo corto con flequillo, patillas y nada de barba: tiene diecinueve.
		p.forma([[.205, .07, .04, .088], [.232, .055, .03, .08]], a.pelo, 8)
		for l in [-1, 1]:
			p.forma([[.095, .01, .014, -.004, l * .09], [.167, .013, .04, -.006, l * .09]], a.pelo, 6)
			p.frente(l * .033, .098, .109, .036, .004, "#3a2a22")
	elif id == "sergio":
		# Entradas marcadas, costados canosos y la nuca recién cortada.
		for l in [-1, 1]:
			p.forma([[.07, .01, .016, -.004, l * .089], [.172, .014, .046, -.008, l * .089]], "#8b8178", 6)
			if not a.foto:
				p.frente(l * .033, .098, .109, .04, .006, "#7d7066")
		p.forma([[.06, .075, .05, -.055], [.17, .094, .06, -.055]], "#7a6e64", 8)
		if not a.foto:
			p.forma([[.002, .048, .055, .038], [.026, .077, .086, .018], [.041, .082, .082, .016]], "#7f6c5f", 10)
	else:
		if not a.foto:
			p.forma([[.002, .048, .055, .038], [.026, .077, .086, .018], [.041, .082, .082, .016]], "#554237", 10)
		if id == "hombre":
			# Sin gorra: el pelo corto, un poco crecido arriba y sobre la frente.
			p.forma([[.2, .074, .046, .084], [.236, .06, .034, .074]], a.pelo, 8)
		for l in [-1, 1]:
			p.forma([[.049, .01, .015, -.004, l * .088], [.167, .014, .047, -.006, l * .088]], a.pelo, 6)
			if not a.foto:
				p.frente(l * .033, .098, .109, .039, .005, "#845d4c")
	p.terminar(a.cabeza, _material)
	if a.foto:
		_mascara(a)
		return
	a.cejas_nodo = _articulacion(a.cabeza, Vector3.ZERO)
	cejas.terminar(a.cejas_nodo, _material)
	p = Pieza.new()
	var pupila := Pieza.new()
	# Al camionero, sin foto, le toca lo suyo: un ojo apenas más alto, pupilas chicas y una que se va.
	var raro := id == "cliente"
	for l in [-1, 1]:
		var alto: float = .0015 * l if raro else 0.0
		p.frente(l * .034, alto, .001, .033, .011, "#d0b9a4" if raro else "#dbbb9e")
		pupila.frente(
			l * .034 + (.0012 if raro and l > 0 else 0.0),
			alto,
			.002,
			.011 if raro else .013,
			.0095 if raro else .011,
			"#2a1c19"
		)
		p.frente(l * .034, alto + .005, .003, .035, .004, "#47332c")
	p.terminar(a.ojos, _material)
	a.pupilas = _articulacion(a.ojos, Vector3.ZERO)
	pupila.terminar(a.pupilas, _material)
	p = Pieza.new()
	p.frente(0, 0, .0, .052, .006, "#773e34" if mujer else "#523930", _raro(a, "boca"))
	p.terminar(a.boca, _material)


## Caras de foto: juego/caras/<id>.png, generadas con herramientas/caras.py.
## Si no hay foto, la cara queda modelada como antes.
const CARA_X := Vector2(-.085, .085)
const CARA_Y := Vector2(-.005, .215)


func _cargar_foto(a: Actor):
	var imagen := _leer_foto("res://caras/" + a.id + ".png")
	if imagen == null:
		return
	a.foto = imagen
	# Un poco más oscura que los pómulos, para que la mandíbula y el cuello empalmen con la sombra de la foto.
	a.piel = (
		"#"
		+ (
			_muestra(imagen, [Vector2(-.05, .07), Vector2(.05, .07), Vector2(-.045, .09), Vector2(.045, .09)])
			. darkened(.1)
			. to_html(false)
		)
	)
	a.parpado = "#" + _muestra(imagen, [Vector2(-.034, .13), Vector2(.034, .13)]).to_html(false)


func _leer_foto(ruta: String) -> Image:
	var imagen: Image
	# El PNG suelto manda: así una cara nueva aparece sin reimportar el proyecto.
	# Se lee como bytes: Image.load_from_file() avisa en cada carga que no sirve para exportar.
	if FileAccess.file_exists(ruta):
		imagen = Image.new()
		if imagen.load_png_from_buffer(FileAccess.get_file_as_bytes(ruta)) != OK:
			imagen = null
	elif ResourceLoader.exists(ruta):
		var t = load(ruta)
		if t is Texture2D:
			imagen = t.get_image()
	if imagen == null:
		return null
	if imagen.is_compressed():
		imagen.decompress()
	return imagen


func _uv_cara(x: float, y: float) -> Vector2:
	return Vector2((x - CARA_X.x) / (CARA_X.y - CARA_X.x), (CARA_Y.y - y) / (CARA_Y.y - CARA_Y.x))


func _muestra(imagen: Image, puntos: Array) -> Color:
	var suma := Color(0, 0, 0, 0)
	for q in puntos:
		var uv := _uv_cara(q.x, q.y)
		var cx := clampi(int(uv.x * imagen.get_width()), 1, imagen.get_width() - 2)
		var cy := clampi(int(uv.y * imagen.get_height()), 1, imagen.get_height() - 2)
		for dx in [-1, 0, 1]:
			for dy in [-1, 0, 1]:
				suma += imagen.get_pixel(cx + dx, cy + dy)
	suma /= float(puntos.size() * 9)
	suma.a = 1.0
	return suma


# Profundidad del frente de la cabeza, sacada de las secciones de _cara.
func _frente_z(x: float, y: float) -> float:
	var filas := [
		[.009, .05, .093],
		[.036, .077, .103],
		[.085, .09, .113],
		[.127, .096, .112],
		[.181, .094, .109],
		[.223, .072, .083]
	]
	var f: Array = filas[0]
	var g: Array = filas[-1]
	for i in filas.size() - 1:
		if y >= filas[i][0] and y <= filas[i + 1][0]:
			f = filas[i]
			g = filas[i + 1]
			break
	var k := clampf((y - f[0]) / maxf(g[0] - f[0], .001), 0.0, 1.0)
	var lado := lerpf(f[1], g[1], k)
	var frente := lerpf(f[2], g[2], k)
	var z := frente * sqrt(maxf(.06, 1.0 - pow(x / (lado * 1.04), 2)))
	# Nariz, para que la luz la marque un poco.
	var nariz := exp(-pow(x / .014, 2)) * clampf(1.0 - absf(y - .088) / .04, 0.0, 1.0)
	return z + .003 + .011 * nariz


func _mascara(a: Actor):
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := 16
	var ny := 18
	var puntos := []
	for j in ny + 1:
		var fila := []
		for i in nx + 1:
			var x := lerpf(CARA_X.x, CARA_X.y, float(i) / nx)
			var y := lerpf(CARA_Y.y, CARA_Y.x, float(j) / ny)
			fila.append(Vector3(x, y, _frente_z(x, y)))
		puntos.append(fila)
	for j in ny:
		for i in nx:
			var q := [puntos[j][i], puntos[j][i + 1], puntos[j + 1][i + 1], puntos[j + 1][i]]
			for k in [0, 1, 2, 0, 2, 3]:
				var v: Vector3 = q[k]
				st.set_uv(_uv_cara(v.x, v.y))
				st.add_vertex(v)
	st.generate_normals()
	var malla := MeshInstance3D.new()
	malla.name = "Cara"
	malla.mesh = st.commit()
	if _sombreador == null:
		_sombreador = Shader.new()
		_sombreador.code = MASCARA
	a.cara = ShaderMaterial.new()
	a.cara.shader = _sombreador
	a.fotos["seca"] = ImageTexture.create_from_image(a.foto)
	# La cara de la otra variante (caras/<id>_empapada.png), si la tiene: la misma, mojada.
	var otra := _leer_foto("res://caras/" + a.id + "_empapada.png")
	if otra:
		a.fotos["empapada"] = ImageTexture.create_from_image(otra)
	a.cara.set_shader_parameter("foto", a.fotos["seca"])
	malla.material_override = a.cara
	malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	a.cabeza.add_child(malla)
	# Párpados que solo aparecen al parpadear, uno por ojo, y una boca que se abre al hablar.
	# Son un poco más altos que el ojo: en algunas caras los ojos no están a la misma altura.
	for l in [-1, 1]:
		var p := Pieza.new()
		p.frente(l * .034, .0, .0045, .031, .017, a.parpado)
		var lado := _articulacion(a.ojos, Vector3.ZERO)
		p.terminar(lado, _material)
		lado.hide()
		a.parpados.append(lado)
	a.pupilas = _articulacion(a.ojos, Vector3.ZERO)
	var p := Pieza.new()
	p.frente(0, 0, .004, .036, .004, "#2a1714", _raro(a, "boca"))
	p.terminar(a.boca, _material)


func _ropa(a: Actor, id: String):
	var p := Pieza.new()
	var mujer := id in ["mariana", "casa_mama"]
	var jean := id == "mariana" and not _sin_campera
	var ancho := .199 if mujer else .231
	var radio := .13 if mujer else .153
	var color := "#722f34" if id == "mariana" and not jean else a.ropa
	var borde := "#66839b" if jean else Color(color).darkened(.25).to_html(false)
	var base := .127 if mujer else .149
	p.forma([[-.08, .161, .091], [.032, .187, .121], [.125, .153, .1]], a.pantalon, 10)
	p.forma(
		[
			[.002, ancho - .011, base],
			[.068, ancho, base + .01],
			[.18, ancho - .027, radio - .006],
			[.33, ancho - .012, radio + .01],
			[.453, ancho, .128],
			[.506, ancho + .012, .115],
			[.569, .094, .084]
		],
		color,
		10
	)
	p.forma([[.016, ancho - .004, base + .009], [.046, ancho + .002, base + .011]], borde, 10)
	p.forma([[.536, .061, .063], [.682, .054, .064, .008]], a.piel)
	p.forma([[.534, .105, .099], [.584, .096, .092]], borde if jean else ("#673039" if mujer else "#272929"), 10)
	if id == "hombre":
		# Campera de nailon cerrada hasta arriba: cuello alto, cierre claro y dos vivos blancos en el pecho.
		p.forma([[.55, .101, .096], [.622, .086, .085]], borde, 10)
		p.frente(0, .186, radio + .016, .012, .343, "#c5c9cf")
		p.panel(
			Vector3(-.006, .357, radio + .016),
			Vector3(-.006, .56, .112),
			Vector3(.006, .56, .112),
			Vector3(.006, .357, radio + .016),
			"#c5c9cf"
		)
		for d in [-1, 1]:
			for alto in [.405, .425]:
				p.frente(d * .1, alto, radio - .002, .12, .009, "#d9dcdf")
	elif not mujer or jean:
		# Camila, una remera clara: el pañuelo es lo único colorado que lleva.
		var camisa := "#ddd5c6" if mujer else ("#55666c" if id == "sergio" else "#30302c")
		if id == "vec_peaton":
			camisa = "#cbbda6"
		p.tri(Vector3(-.077, .556, .105), Vector3(.077, .556, .105), Vector3(0, .315, radio + .023), camisa)
		for d in [-1, 1]:
			var cuello := Vector3(.071 * d, .581, .087)
			var solapa := Vector3(.124 * d, .526, .095)
			var punta := Vector3(.067 * d, .474, .142)
			p.tri(punta, solapa if d < 0 else cuello, cuello if d < 0 else solapa, borde)
			if jean or id == "sergio":
				p.frente(d * .101, .371, radio - .001, .101, .084, color)
				p.frente(d * .101, .408, radio + .002, .105, .017, borde)
				p.frente(d * .101, .399, radio + .004, .012, .012, "#c2a984")
		p.frente(0, .186, radio + .016, .015, .343, borde)
		for i in 4:
			p.frente(0, .059 + i * .085, radio + .018, .012, .012, "#aaa087")
	if id == "casa_mama":
		# Pechera de algodón a rayas, bolsillo de la delantera y cordones.
		p.frente(0., .226, .15, .225, .41, "#e0c59a")
		for i in 7:
			p.frente((i - 3) * .032, .226, .151, .007, .41, "#66918a")
		for lado in [-1, 1]:
			p.frente(lado * .082, .478, .137, .032, .132, "#ddc398")
		p.frente(.043, .154, .154, .11, .093, "#507871")
		p.frente(.043, .19, .155, .11, .012, "#e3cea2")
	p.terminar(a.cuerpo, _material, true)
	var grosor := .061 if mujer else .074
	for i in 2:
		p = Pieza.new()
		p.forma(
			[
				[-.347, grosor, .067],
				[-.256, grosor + .005, .074],
				[-.075, grosor + .011, .084],
				[.018, grosor, .073],
				[.04, .035, .039]
			],
			color
		)
		p.terminar(a.brazos[i], _material, true)
		p = Pieza.new()
		p.forma(
			[
				[-.281, .047, .05],
				[-.219, grosor, .064],
				[-.19, grosor - .006, .062],
				[-.07, grosor + .006, .071],
				[.041, grosor, .067]
			],
			color
		)
		p.forma([[-.282, .048, .051], [-.251, .055, .057]], borde)
		p.terminar(a.codos[i], _material, true)


## Lo que cambia entre las dos Camilas, cada pieza marcada con su variante: el pañuelo (seca), y el pelo
## pegado a la cara y las marcas de los dedos en el cuello (empapada).
func _como_el_jueves(a: Actor):
	var p := Pieza.new()
	p.forma([[.548, .086, .083], [.598, .076, .076], [.636, .067, .071, .003]], "#a43f2f", 10)
	p.forma([[.566, .0775, .0775], [.578, .077, .077]], "#d8c9a8", 10)
	# El nudo, corrido a un costado, y las dos puntas.
	p.forma([[.538, .019, .014, .086, .03], [.57, .026, .02, .082, .028]], "#a43f2f", 6)
	p.frente(.018, .5, .119, .03, .07, "#a43f2f", .02)
	p.frente(.043, .506, .117, .026, .058, "#983829", -.018)
	_pieza_variante(p.terminar(a.cuerpo, _material), "seca")
	# El cuello va de .536 a .682: las marcas son parches un par de milímetros afuera de la piel.
	p = Pieza.new()
	for dedo in [
		[.24, .6, .017, .028, "#74464f"],
		[-.2, .596, .017, .027, "#6b4350"],
		[.86, .61, .034, .011, "#6e4452"],
		[.98, .628, .032, .01, "#7a4a52"],
		[1.22, .642, .028, .009, "#6e4452"],
		[-.9, .606, .034, .011, "#6b4350"],
		[-1.04, .625, .032, .01, "#74464f"],
		[-1.3, .64, .026, .009, "#6b4350"],
	]:
		var k: float = (dedo[1] - .536) / .146
		var afuera := Vector3(sin(dedo[0]), 0, cos(dedo[0]))
		var centro := Vector3(afuera.x * (lerpf(.061, .054, k) + .003), dedo[1], afuera.z * .0665 + .008 * k)
		var ancho: Vector3 = Vector3(afuera.z, 0, -afuera.x) * float(dedo[2]) * .5
		var alto := Vector3(0, float(dedo[3]) * .5, 0)
		p.panel(centro - ancho - alto, centro - ancho + alto, centro + ancho + alto, centro + ancho - alto, dedo[4])
	_pieza_variante(p.terminar(a.cuerpo, _mojado), "empapada")
	# El pelo suelto y pesado de agua: dos cortinas pegadas a los costados de la cara y una tira en la frente.
	p = Pieza.new()
	var pelo := Color(a.pelo).darkened(.2).to_html(false)
	for d in [-1, 1]:
		p.forma(
			[
				[-.105, .011, .016, .02, d * .074],
				[-.02, .017, .03, .046, d * .087],
				[.085, .017, .036, .052, d * .094],
				[.19, .02, .034, .04, d * .08],
				[.212, .004, .006, .036, d * .074]
			],
			pelo,
			6
		)
	p.forma([[.128, .03, .012, .112, -.05], [.2, .034, .014, .094, -.03], [.214, .005, .004, .088, -.026]], pelo, 6)
	_pieza_variante(p.terminar(a.cabeza, _mojado), "empapada")


func _pieza_variante(pieza: MeshInstance3D, nombre: String):
	pieza.set_meta("variante", nombre)
	pieza.visible = nombre == "seca"


## Cambia de variante al actor (hoy sólo Camila las tiene). Nada se crea ni se libera.
func variante(id: String, nombre: String):
	var a: Actor = _actores[id]
	if a.variante == nombre or not nombre in VARIANTES:
		return
	a.variante = nombre
	var mojada := nombre == "empapada"
	for m: MeshInstance3D in a.raiz.find_children("*", "MeshInstance3D", true, false):
		if m.has_meta("variante"):
			m.visible = m.get_meta("variante") == nombre
		elif m.material_override == _material or m.material_override == _mojado:
			m.material_override = _mojado if mojada else _material
	if a.cara and a.fotos.has(nombre):
		a.cara.set_shader_parameter("foto", a.fotos[nombre])


func quitar_campera():
	if _sin_campera:
		return
	_sin_campera = true
	var a: Actor = _actores["mariana"]
	for n in [a.cuerpo, a.brazos[0], a.brazos[1], a.codos[0], a.codos[1]]:
		for pieza in n.get_children():
			if pieza is MeshInstance3D and pieza.name == "Prenda":
				n.remove_child(pieza)
				pieza.queue_free()
	_ropa(a, "mariana")
	_capas(a)


# Gestos de reposo por personaje: [nombres, duración, espera entre uno y otro].
const QUIETOS := {
	"don_oscar": [["reloj", "frotar", "manos", "ruta"], Vector2(2.0, 3.4), Vector2(1.0, 3.0)],
	"viajero": [["peso", "ruta", "reloj"], Vector2(1.8, 2.8), Vector2(1.2, 2.5)],
	"vec_lito": [["menton", "peso", "bolsillo", "frotar"], Vector2(2., 3.5), Vector2(1.2, 2.4)],
	"vec_ciclista": [["nada"], Vector2(2., 3.), Vector2(1., 2.)],
	"vec_tito": [["peso", "menton", "bolsillo"], Vector2(2.2, 4.), Vector2(1.5, 2.7)],
	"vec_banco": [["peso", "nada"], Vector2(2., 3.), Vector2(1., 2.)],
	"vec_peaton": [["peso", "bolsillo"], Vector2(2., 3.), Vector2(1., 2.)],
	"vec_corral": [["menton", "peso", "bolsillo"], Vector2(2., 4.), Vector2(2., 3.)],
	"vec_fm": [["peso", "frotar", "bolsillo"], Vector2(1.5, 2.8), Vector2(2., 3.)],
	"vec_pibe": [["peso"], Vector2(.6, .9), Vector2(2., 3.)],
	"vec_borracho": [["peso", "frotar", "cuello", "nada"], Vector2(2.4, 4.4), Vector2(1.4, 3.2)],
	"vec_cliente": [["correa", "reloj", "ruta", "frotar"], Vector2(1.7, 3.8), Vector2(1.6, 3.4)],
	"vec_anibal": [["peso", "bolsillo", "ruta"], Vector2(2., 3.4), Vector2(1.4, 2.8)],
	"casa_mama": [["manos", "peso", "apoyar"], Vector2(2.7, 4.3), Vector2(2., 4.)],
	"vec_kiosquera": [["anteojos", "manos", "apoyar", "peso"], Vector2(2.5, 4.6), Vector2(2.2, 4.1)],
	"vec_mecanico": [["peso"], Vector2(2.0, 3.0), Vector2(2.0, 3.0)],
	"mariana": [["nada"], Vector2(4.0, 8.0), Vector2(4.0, 8.0)],
	"hombre": [["peso", "cuello", "frotar", "ruta", "ojos", "peso"], Vector2(1.8, 3.2), Vector2(1.0, 2.6)],
	"sergio": [["cuello", "reloj", "ojos", "peso", "bolsillo"], Vector2(2.1, 3.3), Vector2(1.4, 3.1)],
	"nico": [["trapear"], Vector2(600, 600), Vector2(.2, .4)],
	"cliente": [["peso", "reloj", "nada", "peso"], Vector2(2.2, 4.0), Vector2(2.0, 4.5)],
}
const GESTOS := {
	"doble_toque": 1.55,
	"sin_senal": 3.8,
	"visera": 1.65,
	"anteojos": 1.48,
	"sacar_lluvia": 1.74,
	"saludo_corto": 1.9,
	"ver_detras": 3.25,
	"leer_foto": 2.65,
	"retrovisor": 1.85,
	"buscar_adentro": 2.15,
	"desestimar": 1.25,
	"pedir": 2.25,
	"escuchar": 1.9,
	"abrigarse": 3.1,
	"reloj": 1.8,
	"peso": 2.0,
	"hombros": 1.3,
	"senalar": 2.1,
	"negar": 1.35,
	"asentir": 1.15,
	"manos": 1.6,
	"inclinar": 1.6
}
## Reposos que bajan la cadera: [cuánto baja, cuánto se va atrás, cuánto se inclina el torso].
const AGACHES := {
	"motor": Vector3(.07, .07, .54),
	"agachada": Vector3(.36, .14, .3),
	"recoger": Vector3(.3, .1, .62),
	"sentada": Vector3(.41, .3, -.05),
	"subir_auto": Vector3(.24, .08, .55),
	"bajar_auto": Vector3(.24, .08, .55),
}
## Transiciones de cuerpo que se esperan como un tramo del camino, con su duración.
const TRANSICIONES := {"bajar_auto": 1.1, "subir_auto": .9}
## Cuando nadie le habla y Nico no lo mira, el hombre se ocupa de otra cosa. Nunca de Nico.
const AJENOS := ["bano", "llaves", "renault", "manga"]


func ubicar(id: String, pos: Vector3, yaw: float):
	var a: Actor = _actores[id]
	a.camino.clear()
	a.lluvia = 0.0
	a.cubierta = 0.0
	a.raiz.position = pos
	a.raiz.rotation.y = yaw
	a.rumbo = yaw
	a.marcha = 0.0
	a.rapidez = 0.0
	a.zancada = 0.0
	a.pisar = 0.0
	a.giro = 0.0
	a.desvio = 0.0
	a.habla = false
	a.voz = 0.0
	a.gesto = ""
	a.gesto_w = 0.0
	a.previo = ""
	a.previo_w = 0.0
	a.quieto = ""
	a.quieto_fijo = false
	a.espera = a.azar.randf_range(.8, 2.5)
	a.pegado = false
	a.al_llegar = ""
	a.ciego = 0.0
	a.tanteo = false
	a.ladeo = 0.0
	a.resortes.clear()
	# Al volver en otro tramo no arrastra la mirada ni el gesto de la escena anterior.
	a.mira = null
	a.escucha = 0.0
	a.asiente = -1.0
	a.asiente_espera = 4.0
	a.ceno = 0.0
	a.cejas = 0.0
	a.sacada = Vector2.ZERO
	a.soltar = 0.0
	a.labio = 0.0
	a.labio_habla = false
	a.labio_espera = 0.0
	a.tic_t = -1.0
	a.tic = a.azar.randf_range(.6, 1.5) * _raro(a, "tic")
	a.silabas.clear()
	a.apertura = 0.0
	a.abre = 0.0
	a.golpe = 0.0
	a.vistazo = ""
	a.reculando = false
	a.inercia = 0.0
	a.aliento = 0.0
	a.respiracion = fposmod(a.tiempo * 2.08, TAU)
	a.rapidez_antes = 0.0
	a.cerca_t = 0.0
	a.fijado_t = 0.0
	a.reojo = 0.0
	a.echado = 0.0
	a.transicion = ""
	a.agache = 0.0
	a.ancla = [null, null]
	a.suelta = [Vector3.ZERO, Vector3.ZERO]
	a.expresion = Vector3.ZERO
	a.ajeno = ""
	a.suelto_t = 0.0
	a.raiz.show()
	a.area.collision_layer = 0 if id in SIN_TRATO else 2
	_animar(a, 0.0)


func ocultar(id: String):
	var a: Actor = _actores[id]
	a.raiz.hide()
	a.area.collision_layer = 0
	a.camino.clear()
	a.rapidez = 0.0
	a.habla = false
	a.vigila = null
	a.pegado = false
	a.al_llegar = ""
	a.transicion = ""
	a.distracciones = {}
	a.ajeno = ""


func andar(id: String, puntos: Array, velocidad: float = 1.4, yaw_final: float = 0.0, lluvia := 0.0):
	var a: Actor = _actores[id]
	a.camino.assign(_suavizar(a.raiz.position, puntos))
	a.rumbo = yaw_final
	a.velocidad = maxf(.05, velocidad)
	a.lluvia = smoothstep(.09, .43, lluvia)
	a.reculando = false
	a.pegado = false
	a.al_llegar = ""
	a.raiz.show()
	a.area.collision_layer = 0 if id in SIN_TRATO else 2


## Reposo largo elegido a mano, como el trapeado de Nico en la portada.
## Solo se corta cuando el actor vuelve a caminar.
func reposo(id: String, nombre: String, duracion: float = 600.0):
	var a: Actor = _actores[id]
	a.quieto = nombre
	a.quieto_t = 0.0
	a.quieto_dur = duracion
	a.quieto_lado = 1.0
	a.quieto_fijo = true


## Bajar o subir del auto. Bajando, arranca agachado y no camina hasta enderezarse; subiendo, se agacha y
## queda así hasta que lo ocultan. Mientras dura, cuenta como camino (en_camino).
func transicion(id: String, nombre: String):
	if not TRANSICIONES.has(nombre):
		return
	var a: Actor = _actores[id]
	a.transicion = nombre
	a.transicion_t = 0.0
	a.transicion_dur = TRANSICIONES[nombre]
	a.agache = 1.0 if nombre == "bajar_auto" else a.agache
	_animar(a, 0.0)


## Lo que hace al terminar el camino que se le acaba de dar: un reposo o una transición.
func al_llegar(id: String, nombre: String):
	_actores[id].al_llegar = nombre


## Ceño y cejas que acompañan una línea (la tabla de episodio.gd). Fija: manda sobre el tono de la frase.
func expresion(id: String, ceno: float, cejas: float, fija: bool = false):
	if _actores.has(id):
		_actores[id].expresion = Vector3(ceno, cejas, 1.0 if fija else 0.0)


## Lo que mira o hace cuando Nico no lo mira (solo mientras vigila y nadie le habla). Vacío: nada.
func distraer(id: String, puntos: Dictionary):
	var a: Actor = _actores[id]
	a.distracciones = puntos
	a.ajeno = ""
	a.suelto_t = 0.0


## Pasa las mallas del actor a una sola capa visual (la cámara del monitor) y sin sombra. 0 lo devuelve.
func solo_capa(id: String, capa: int):
	var a: Actor = _actores[id]
	if a.capa_sola == capa:
		return
	a.capa_sola = capa
	var cara := a.rebote.light_cull_mask if a.rebote else 0
	for m: GeometryInstance3D in a.raiz.find_children("*", "GeometryInstance3D", true, false):
		if not m.has_meta("sombra"):
			m.set_meta("sombra", m.cast_shadow)
		# La capa de la cara la ve cualquier cámara: en el monitor queda sin el relleno de la marquesina.
		m.layers = (1 << (capa - 1)) if capa > 0 else 1 | cara
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if capa > 0 else m.get_meta("sombra")


## Si la vista pasa de un punto al otro (los vidrios no tapan).
func ve(desde: Vector3, hasta: Vector3) -> bool:
	return _ve(desde, hasta)


## La figura dormida del Renault: un nodo con su "Cuerpo" (torso y cabeza) que respira.
func acostar(nodo: Node3D):
	_dormida = nodo
	_dormida_cuerpo = nodo.get_node_or_null("Cuerpo")
	if _dormida_cuerpo:
		_dormida_base = _dormida_cuerpo.position
	_dormida_t = 0.0
	_dormida_mirada = 0.0
	dormida_acomodo = -1.0


## La línea, si viene, da el tono: pregunta, énfasis o duda cambian cejas, cabeza y manos.
func hablando(id: String, valor: bool, linea: String = ""):
	var a: Actor = _actores[id]
	if valor and not a.habla:
		a.con_voz = false
	a.habla = valor
	if valor:
		a.tono = _tono(linea)


func _tono(linea: String) -> String:
	if "…" in linea or "..." in linea:
		return "duda"
	if "?" in linea:
		return "pregunta"
	if "!" in linea:
		return "enfasis"
	return ""


## Una sílaba de la voz de quien habla (el pip del texto letra por letra): la boca se abre con ella.
func silaba(id: String):
	if not _actores.has(id):
		return
	var a: Actor = _actores[id]
	if a.raiz.visible and a.silabas.size() < 16:
		a.silabas.append(_raro(a, "labios"))


## Nico, para reaccionar si se acerca o los mira fijo, y lo que tiene en la mano, para mirarlo de reojo.
func atento(cam: Node3D, mano: Callable = Callable(), permite: Callable = Callable()):
	observador = cam
	_mano_de = mano
	_permite = permite


## Una frase dicha fuera de la caja de diálogo (las reacciones): la boca la sigue al ritmo de las letras.
func murmurar(id: String, frase: String):
	if not _actores.has(id):
		return
	var a: Actor = _actores[id]
	if not a.raiz.visible:
		return
	# Una sílaba cada tres letras, a la velocidad de la caja (48 por segundo).
	for i in mini(floori(frase.length() / 3.0), 16 - a.silabas.size()):
		a.silabas.append(_raro(a, "labios") + i * .0625)


func _en_mano():
	if not _mano_de.is_valid():
		return null
	var m = _mano_de.call()
	if m is Node3D and is_instance_valid(m) and m.is_inside_tree():
		return m
	return null


func _animo(a: Actor, clave: String):
	return ANIMO[a.id][clave] if ANIMO.has(a.id) else ANIMO["nico"][clave]


func en_camino(id: String) -> bool:
	var a: Actor = _actores[id]
	return not a.camino.is_empty() or (a.transicion != "" and a.transicion_t < a.transicion_dur)


func posicion(id: String) -> Vector3:
	return _actores[id].raiz.position


## Punto del mundo, nodo a seguir o null para dejar de mirar.
func mirar(id: String, objetivo):
	var a: Actor = _actores[id]
	# Un cambio de mirada grande suele venir con un parpadeo.
	if (
		objetivo != null
		and str(objetivo) != str(a.mira)
		and a.vigila == null
		and a.parpadeo > .4
		and a.azar.randf() < .5
	):
		a.parpadeo = 0.0
	# Al soltarlo, algunos siguen mirando un instante de más.
	if objetivo == null and a.mira != null and _raro(a, "demora") > 0.0:
		a.soltar = _raro(a, "demora")
		return
	a.soltar = 0.0
	a.mira = objetivo


func cabeza_global(id: String) -> Vector3:
	return _actores[id].ojos.global_position


## Los gestos se mezclan con la pose anterior. Señalar acepta un punto o un nodo.
## Si el punto queda a la espalda, primero gira en el lugar y después señala.
func gesto(id: String, nombre: String, objetivo = null):
	if not GESTOS.has(nombre):
		return
	var a: Actor = _actores[id]
	if nombre == "leer_foto" and a.gesto == nombre and a.gesto_w > .9:
		a.gesto_t = .5
		return
	if a.gesto != "" and a.gesto_w > .02:
		a.previo = a.gesto
		a.previo_t = a.gesto_t
		a.previo_w = a.gesto_w
		a.previo_obj = a.gesto_obj
		a.previo_brazo = a.gesto_brazo
	a.gesto = nombre
	a.gesto_t = 0.0
	a.gesto_dur = GESTOS[nombre]
	a.gesto_obj = objetivo
	if nombre == "senalar":
		var local := a.raiz.global_transform.affine_inverse() * _apunta(a, objetivo)
		var ang := atan2(local.x, local.z)
		# Sergio tiene el termo en la izquierda: señala con la derecha.
		if a.termo:
			a.gesto_brazo = 1
		else:
			a.gesto_brazo = 1 if local.x > .05 else 0
		var rango := Vector2(-.35, 1.45) if a.gesto_brazo == 1 else Vector2(-1.45, .35)
		if a.camino.is_empty() and (ang < rango.x or ang > rango.y):
			var meta := .6 * float(2 * a.gesto_brazo - 1)
			a.rumbo = wrapf(a.raiz.rotation.y + ang - meta, -PI, PI)
			a.gesto_t = -minf(.9, absf(wrapf(ang - meta, -PI, PI)) * .4)


## Mientras está activo, el actor no le saca los ojos de encima al objetivo (un nodo o un punto).
## Si lo pierde de vista, ladea la cabeza, da un paso lento y, pasados unos tres segundos,
## se reacomoda despacio a menos de 2,5 m desde donde vuelva a verlo.
func vigilar(id: String, objetivo, activo: bool):
	var a: Actor = _actores[id]
	a.vigila = objetivo if activo else null
	a.ciego = 0.0
	a.sondeo = 0.0
	a.tanteo = false


## Camina despacio hasta el punto y se queda pegado al vidrio más cercano, quieto,
## con los brazos al costado del cuerpo. Se despega con el próximo andar o ubicar.
func acercarse_vidrio(id: String, punto: Vector3):
	var a: Actor = _actores[id]
	var destino := punto
	var hacia := punto - a.raiz.position
	var yaw := atan2(hacia.x, hacia.z) if Vector2(hacia.x, hacia.z).length() > .05 else a.raiz.rotation.y
	var cara := _buscar_vidrio(to_global(punto))
	if not cara.is_empty():
		var n: Vector3 = cara.normal
		n.y = 0.0
		if n.length() > .1:
			n = n.normalized()
			destino = to_local(cara.position + n * .24)
			destino.y = punto.y
			yaw = atan2(-n.x, -n.z)
	andar(id, [destino], .5, yaw)
	a.al_llegar = "vidrio"
	a.pegado = true


# Las esquinas se redondean con curvas cuadráticas; el último punto queda exacto.
func _suavizar(origen: Vector3, puntos: Array) -> Array[Vector3]:
	var salida: Array[Vector3] = []
	if puntos.is_empty():
		return salida
	var p: Array[Vector3] = [origen]
	for q: Vector3 in puntos:
		if q.distance_to(p[-1]) > .01:
			p.append(q)
	for k in range(1, p.size()):
		if k == p.size() - 1:
			salida.append(p[k])
			break
		var entra := p[k] - p[k - 1]
		var sale := p[k + 1] - p[k]
		var e := entra.normalized()
		var s := sale.normalized()
		if e.dot(s) > .996:
			salida.append(p[k])
			continue
		var r := minf(.55, minf(entra.length(), sale.length()) * .45)
		var ini := p[k] - e * r
		var fin := p[k] + s * r
		for i in 7:
			var u := i / 6.0
			salida.append(ini.lerp(p[k], u).lerp(p[k].lerp(fin, u), u))
	var final: Vector3 = puntos[-1]
	if salida.is_empty() or salida[-1] != final:
		salida.append(final)
	return salida


func _restante(a: Actor) -> float:
	var total := 0.0
	var desde := a.raiz.position
	for p in a.camino:
		total += desde.distance_to(p)
		desde = p
	return total


func _adelante(a: Actor, distancia: float) -> Vector3:
	var desde := a.raiz.position
	for p in a.camino:
		var largo := desde.distance_to(p)
		if largo >= distancia:
			return desde.lerp(p, distancia / largo)
		distancia -= largo
		desde = p
	return desde


func _process(dt: float):
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	for a: Actor in _actores.values():
		if not a.raiz.visible:
			continue
		if a.vigila != null and is_inside_tree():
			_vigilar(a, dt)
		if observador != null:
			_cercania(a, dt)
		_distraido(a, dt)
		_mover(a, dt)
		a.atraso += dt
		var pie := a.raiz.global_position
		var lejos := cam != null and pie.distance_squared_to(cam.global_position) > ANIMAR_LEJOS ** 2
		# Fuera del cuadro y no tan cerca como para que se le vea la sombra, lo mismo que lejos.
		if not lejos and cam != null and j != null:
			lejos = not j.a_la_vista(pie + Vector3.UP)
		if lejos and a.atraso < RITMO_LEJOS:
			continue
		_animar(a, a.atraso)
		a.atraso = 0.0
	_dormir(dt)


# --- El hombre cuando nadie le habla ---


## Nico lo está mirando (o está por mirarlo): la vista apunta a menos de unos 25° de su cara.
func _observado(a: Actor) -> bool:
	if not is_instance_valid(observador) or not observador.is_inside_tree():
		return false
	var o := observador.global_position
	var hacia := a.ojos.global_position - o
	if hacia.length() > 16.0:
		return false
	return hacia.normalized().dot(-observador.global_basis.z) > .9


## Vigilando y sin charla: si Nico no lo mira, mira el baño o el Renault, revisa las llaves o limpia el vidrio
## con la manga. Si Nico lo mira, ya lo está mirando. No hay tránsito visible de una cosa a la otra.
func _distraido(a: Actor, dt: float):
	if a.distracciones.is_empty() or a.vigila == null or a.habla or a.voz > .05 or not a.camino.is_empty():
		a.ajeno = ""
		return
	if _observado(a):
		a.suelto_t = 0.0
		if a.ajeno != "":
			a.ajeno = ""
			# La mirada vuelve de golpe: el resorte de la cabeza no alcanza a mostrar el giro.
			a.resortes.erase("cabeza")
			a.resortes.erase("ojos")
			if a.quieto in ["llaves", "manga"]:
				a.quieto = ""
		return
	# Sin Nico mirándolo tampoco le sostiene la mirada de reojo.
	a.reojo = 0.0
	a.suelto_t += dt
	if a.suelto_t < .35:
		return
	a.ajeno_t -= dt
	if a.ajeno != "" and a.ajeno_t > 0.0:
		return
	var opciones: Array = []
	for nombre in AJENOS:
		if nombre != a.ajeno and (a.distracciones.has(nombre) or nombre in ["llaves", "manga"]):
			opciones.append(nombre)
	a.ajeno = opciones[a.azar.randi() % opciones.size()]
	a.ajeno_t = a.azar.randf_range(3.0, 6.0)
	if a.ajeno in ["llaves", "manga"]:
		a.quieto = a.ajeno
		a.quieto_t = 0.0
		a.quieto_dur = a.ajeno_t
		a.quieto_lado = 1.0
		a.quieto_fijo = true
	else:
		a.resortes.erase("cabeza")


func _ajeno_punto(a: Actor):
	# Las llaves, en la mano, a la altura del cinto; la mancha del vidrio, abajo y al costado de la cara.
	match a.ajeno:
		"llaves":
			return a.raiz.global_transform * Vector3(-.12, .9, .32)
		"manga":
			return a.raiz.global_transform * Vector3(.42, 1.12, .5)
	return _punto(a.distracciones.get(a.ajeno))


# --- Mariana dormida ---


## Respira despacio, apenas. Si Nico se queda mirándola de cerca, se acomoda una vez y sigue durmiendo.
func _dormir(dt: float):
	if _dormida == null or not is_instance_valid(_dormida_cuerpo):
		return
	var visible := _dormida.is_visible_in_tree()
	if visible and not dormida_visible:
		dormida_acomodo = -1.0
		_dormida_mirada = 0.0
	dormida_visible = visible
	if not visible:
		return
	_dormida_t += dt
	var aire := sin(_dormida_t * 1.35)
	var acomodo := 0.0
	if dormida_acomodo >= 0.0:
		dormida_acomodo += dt
		acomodo = smoothstep(0.0, 1.6, dormida_acomodo)
	elif is_instance_valid(observador) and observador.is_inside_tree():
		var hacia := _dormida_cuerpo.global_position - observador.global_position
		var cerca := hacia.length() < 4.0 and hacia.normalized().dot(-observador.global_basis.z) > .93
		_dormida_mirada = _dormida_mirada + dt if cerca else 0.0
		if _dormida_mirada > 1.8:
			dormida_acomodo = 0.0
	# Un vaivén de milímetros en el pecho y, una sola vez, el hombro que se da vuelta contra el asiento.
	_dormida_cuerpo.position = _dormida_base + Vector3(0, .0035 * aire, 0)
	_dormida_cuerpo.rotation = Vector3(.012 * aire, .05 * acomodo, -.09 * acomodo)


# --- Vigilancia ---


# Los paños de vidrio son cuerpos finos con un material transparente al lado; la vista los atraviesa.
func _es_vidrio(c: Object) -> bool:
	if not c is Node3D:
		return false
	var clave := c.get_instance_id()
	if _vidrios.has(clave):
		return _vidrios[clave]
	var vidrio := false
	if c.has_meta("vidrio"):
		vidrio = c.get_meta("vidrio")
	elif c.get_parent():
		for n in c.get_parent().get_children():
			if n is MeshInstance3D and n.global_position.distance_to(c.global_position) < .01:
				var m = n.material_override
				if m is BaseMaterial3D and m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
					vidrio = true
	_vidrios[clave] = vidrio
	return vidrio


func _ve(desde: Vector3, hasta: Vector3) -> bool:
	var espacio := get_world_3d().direct_space_state
	var excluir: Array[RID] = []
	for i in 4:
		var r := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(desde, hasta, 1, excluir))
		if r.is_empty():
			return true
		if not _es_vidrio(r.collider):
			return false
		excluir.append(r.rid)
	return false


# Piso al mismo nivel, camino libre a la altura de rodillas, pecho y cabeza, y lugar para el cuerpo.
func _pisable(origen: Vector3, q: Vector3) -> bool:
	var espacio := get_world_3d().direct_space_state
	var piso := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(q + Vector3.UP * .6, q + Vector3.DOWN * .4, 1))
	if piso.is_empty() or absf(piso.position.y - origen.y) > .1 or piso.normal.y < .8:
		return false
	var tramo := q - origen
	tramo.y = 0.0
	var largo := tramo.length()
	if largo < .01:
		return false
	var dir := tramo / largo
	var costado := Vector3(dir.z, 0, -dir.x) * .2
	for alto in [.35, 1.0, 1.55]:
		for c in [-1.0, 1.0]:
			var ini: Vector3 = origen + Vector3.UP * alto + costado * c
			if not espacio.intersect_ray(PhysicsRayQueryParameters3D.create(ini, ini + tramo + dir * .3, 1)).is_empty():
				return false
	var bola := SphereShape3D.new()
	bola.radius = .26
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = bola
	consulta.collision_mask = 1
	for alto in [.5, 1.2]:
		consulta.transform = Transform3D(Basis(), q + Vector3.UP * alto)
		if not espacio.intersect_shape(consulta, 1).is_empty():
			return false
	return true


# El lugar más cercano, sin acercarse ni alejarse mucho del objetivo, desde donde se lo ve.
func _mirador(a: Actor, objetivo: Vector3):
	var origen := a.raiz.global_position
	var alto := a.ojos.global_position.y - origen.y
	var lejos := Vector2(objetivo.x - origen.x, objetivo.z - origen.z).length()
	var mejor = null
	var costo := INF
	for r in [.7, 1.3, 1.9, 2.5]:
		if r >= costo:
			break
		for k in 12:
			var ang: float = TAU * k / 12.0 + r * 1.7
			var q: Vector3 = origen + Vector3(sin(ang), 0, cos(ang)) * r
			var c: float = r + .6 * absf(Vector2(objetivo.x - q.x, objetivo.z - q.z).length() - lejos)
			if c >= costo:
				continue
			if not _ve(q + Vector3.UP * alto, objetivo):
				continue
			if not _pisable(origen, q):
				continue
			mejor = q
			costo = c
	return mejor


func _buscar_vidrio(p: Vector3) -> Dictionary:
	if not is_inside_tree():
		return {}
	var espacio := get_world_3d().direct_space_state
	var mejor := {}
	var cerca := INF
	var origen := p + Vector3.UP * 1.25
	for k in 16:
		var dir := Vector3(sin(TAU * k / 16.0), 0, cos(TAU * k / 16.0))
		var r := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(origen, origen + dir * 1.3, 1))
		if r.is_empty():
			continue
		var d: float = origen.distance_to(r.position) - (.5 if _es_vidrio(r.collider) else 0.0)
		if d < cerca:
			cerca = d
			mejor = r
	return mejor


func _vigilar(a: Actor, dt: float):
	var p = _punto(a.vigila)
	if p == null:
		return
	var andando := not a.camino.is_empty()
	var hacia: Vector3 = to_local(p) - a.raiz.position
	# Si el objetivo se le va a la espalda, gira el cuerpo entero, despacio.
	if not andando and not a.pegado and Vector2(hacia.x, hacia.z).length() > .3:
		var yaw := atan2(hacia.x, hacia.z)
		if absf(wrapf(yaw - a.rumbo, -PI, PI)) > 1.05:
			a.rumbo = yaw
	a.sondeo -= dt
	if a.sondeo > 0.0:
		return
	a.sondeo = .25
	if _ve(a.ojos.global_position, p):
		a.ciego = 0.0
		a.tanteo = false
		return
	a.ciego += .25
	if andando or a.pegado:
		return
	if a.ciego >= 1.5 and not a.tanteo:
		# Un solo paso lento hacia adelante, como quien estira el cuello para ver.
		a.tanteo = true
		var plano := Vector3(hacia.x, 0, hacia.z)
		if plano.length() > .6:
			var q: Vector3 = a.raiz.global_position + plano.normalized() * .38
			if _pisable(a.raiz.global_position, q):
				andar(a.id, [to_local(q)], .28, atan2(hacia.x, hacia.z))
	elif a.ciego >= 3.0:
		var q = _mirador(a, p)
		if q == null:
			a.ciego = 1.75
			return
		var desde: Vector3 = to_local(p) - to_local(q)
		andar(a.id, [to_local(q)], .42, atan2(desde.x, desde.z))
		a.ciego = 0.0
		a.tanteo = true


# --- Cercanía ---


# Si Nico se les viene encima o se les queda mirando, reaccionan: un paso atrás, la mirada y una frase.
# El hombre no retrocede: se queda y le sostiene la mirada.
func _cercania(a: Actor, dt: float):
	a.reojo = maxf(0.0, a.reojo - dt)
	a.echado = move_toward(a.echado, 1.0 if a.reojo > 1.6 and not a.id in impasibles else 0.0, dt * 2.5)
	var limite: float = _animo(a, "cerca")
	if limite <= 0.0 or not is_instance_valid(observador) or not observador.is_inside_tree():
		return
	a.enfriar = maxf(0.0, a.enfriar - dt)
	var o := observador.global_position
	var r := a.raiz.global_position
	var plano := Vector2(o.x - r.x, o.z - r.z)
	var d := plano.length()
	a.cerca_t = a.cerca_t + dt if d < limite and absf(o.y - r.y) < 2.2 else 0.0
	# Mirarlo fijo: la vista de Nico clavada en la cabeza, sin charla de por medio.
	var charla: bool = a.habla or (a.mira is Node3D and a.mira == observador)
	if d < 4.5 and not charla:
		var hacia := (a.ojos.global_position - o).normalized()
		var clavada := hacia.dot(-observador.global_basis.z) > .994
		a.fijado_t = a.fijado_t + dt if clavada else maxf(0.0, a.fijado_t - dt * 2.0)
	else:
		a.fijado_t = 0.0
	if a.enfriar > 0.0:
		return
	if _permite.is_valid() and not _permite.call(a.id):
		a.cerca_t = 0.0
		a.fijado_t = 0.0
		return
	# La distancia sola engaña cuando está del otro lado de la puerta de chapa.
	# Consultar la vista solo al cruzar el umbral, no en cada cuadro.
	if (a.cerca_t > .35 or a.fijado_t > 5.0) and not _ve(a.ojos.global_position, o):
		a.cerca_t = 0.0
		a.fijado_t = 0.0
		return
	if a.cerca_t > .35:
		_reaccionar(a, "cerca", plano)
	elif a.fijado_t > 5.0:
		_reaccionar(a, "mirada", plano)


func _reaccionar(a: Actor, motivo: String, plano: Vector2):
	a.enfriar = a.azar.randf_range(22.0, 32.0)
	a.cerca_t = 0.0
	a.fijado_t = 0.0
	if a.id in impasibles:
		a.reojo = 6.5
		a.parpadeo = maxf(a.parpadeo, 7.0)
		return
	a.reojo = a.azar.randf_range(2.4, 3.6)
	if a.parpadeo > .4:
		a.parpadeo = 0.0
	if (
		motivo == "cerca"
		and a.camino.is_empty()
		and not a.pegado
		and a.quieto != "vidrio"
		and plano.length() > .05
		and is_inside_tree()
	):
		var atras := Vector3(-plano.x, 0, -plano.y).normalized() * .32
		var q := a.raiz.global_position + atras
		if _pisable(a.raiz.global_position, q):
			andar(a.id, [to_local(q)], .55, atan2(plano.x, plano.y))
			a.reculando = true
	var textos: Dictionary = COMENTARIOS.get(a.id, {})
	if textos.has(motivo):
		reaccion.emit(a.id, textos[motivo])


# --- Movimiento ---


func _mover(a: Actor, dt: float):
	# Solo los recorridos descubiertos reciben lluvia. Afloja el paso al entrar bajo el alero.
	var apuro := 0.0
	if a.lluvia > 0.0 and not a.camino.is_empty():
		apuro = a.lluvia * smoothstep(.12, 1.15, _restante(a))
	a.cubierta = move_toward(a.cubierta, apuro, dt * 2.6)
	var deseado := a.rumbo
	# Reculando sigue de frente: el paso atrás no gira el cuerpo.
	if not a.camino.is_empty() and not a.reculando:
		var hacia := _adelante(a, .45) - a.raiz.position
		if Vector2(hacia.x, hacia.z).length() > .01:
			deseado = atan2(hacia.x, hacia.z)
	a.desvio = wrapf(deseado - a.raiz.rotation.y, -PI, PI)
	# Resorte crítico sobre el rumbo, en subpasos para tolerar cuadros largos.
	# Vigilando gira más lento, como si no quisiera hacer ruido.
	# Al entrar en una curva no cambia de golpe el límite de giro al cruzar los .4 m/s.
	var andando := smoothstep(.16, .68, a.rapidez)
	var w := lerpf(3.0 if a.vigila != null else 4.4, 6.0, andando)
	var tope := lerpf(1.2 if a.vigila != null else 2.4, 3.4, andando)
	var n := maxi(1, ceili(dt * 90.0))
	var h := dt / n
	for k in n:
		var d := wrapf(deseado - a.raiz.rotation.y, -PI, PI)
		a.giro = clampf(a.giro + (w * w * d - 2.0 * w * a.giro) * h, -tope, tope)
		a.raiz.rotation.y = wrapf(a.raiz.rotation.y + a.giro * h, -PI, PI)
	if a.camino.is_empty():
		a.rapidez = 0.0
	else:
		# Frena antes de llegar y no arranca hasta encarar: más de 60° se gira en el lugar.
		# Agachado no camina: primero se endereza (del auto, de la pared, del piso).
		var velocidad := lerpf(a.velocidad, 2.75, apuro)
		var acel := velocidad / .4
		var encare := clampf((1.05 - absf(a.desvio)) / .45, 0.0, 1.0)
		if a.agache > .2:
			encare = 0.0
		var meta := minf(velocidad * encare, sqrt(2.0 * acel * _restante(a)) + .08)
		a.rapidez = move_toward(a.rapidez, meta, acel * dt)
	# El largo del paso crece con la velocidad y la cadencia la completa: un paso lento es largo y pausado.
	# La planta y el avance usan el mismo largo, así el pie apoyado no patina.
	# Caminando, el largo nuevo entra recién al apoyar el otro pie: cambiarlo a mitad de la pisada
	# arrastraría la planta. Al frenar se achica de a poco, con los pies quietos.
	var largo_meta := pow(clampf(a.rapidez / 1.3, 0.0, 1.24), .6)
	if a.rapidez <= .05 and largo_meta < a.zancada:
		# Girando en el lugar los pasitos son cortos: no arrastra el largo de la caminata.
		a.zancada = move_toward(a.zancada, largo_meta, dt * (4.0 if a.pisar > .05 else 1.2))
	elif a.zancada < .05:
		a.zancada = largo_meta
	var distancia := a.rapidez * dt
	var paso_antes := a.paso
	# Para atrás el ciclo corre al revés: el pie apoyado tampoco patina.
	var sentido := -1.0 if a.reculando else 1.0
	while not a.camino.is_empty() and distancia > 0.0:
		var tramo := a.camino[0] - a.raiz.position
		var largo := tramo.length()
		a.paso = fposmod(a.paso + sentido * minf(distancia, largo) / (1.28 * a.escala * maxf(a.zancada, .05)), 1.0)
		if largo > distancia:
			a.raiz.position += tramo / largo * distancia
			break
		a.raiz.position = a.camino.pop_front()
		distancia -= largo
	if a.camino.is_empty():
		a.rapidez = 0.0
		a.reculando = false
		if TRANSICIONES.has(a.al_llegar):
			a.transicion = a.al_llegar
			a.transicion_t = 0.0
			a.transicion_dur = TRANSICIONES[a.al_llegar]
			a.al_llegar = ""
		elif a.al_llegar != "":
			reposo(a.id, a.al_llegar)
			a.al_llegar = ""
	# Pasitos cortos mientras gira sin avanzar.
	var pisa := clampf((absf(a.giro) - .45) / 1.1, 0.0, 1.0) * (1.0 - clampf(a.rapidez / .5, 0.0, 1.0))
	a.pisar = move_toward(a.pisar, pisa, dt * 4.0)
	a.paso = fposmod(a.paso + a.pisar * dt * 1.7, 1.0)
	# Cada medio ciclo apoya un pie: talón al piso, y ahí cambia el largo del paso.
	if floori(paso_antes * 2.0) != floori(a.paso * 2.0) and a.rapidez > .05:
		a.zancada = largo_meta
	if (a.rapidez > .1 or a.pisar > .3) and floori(paso_antes * 2.0) != floori(a.paso * 2.0) and is_inside_tree():
		var pie: Node3D = a.pies[0 if fposmod(a.paso, 1.0) < .5 else 1]
		paso.emit(a.id, Vector3(pie.global_position.x, a.raiz.global_position.y, pie.global_position.z))


func _resorte(a: Actor, clave: String, meta: Vector3, dt: float, frecuencia: float, amortigua: float) -> Vector3:
	var r = a.resortes.get(clave)
	if r == null:
		a.resortes[clave] = [meta, Vector3.ZERO]
		return meta
	var x: Vector3 = r[0]
	var v: Vector3 = r[1]
	var w := TAU * frecuencia
	var n := ceili(dt * 120.0)
	var h := dt / maxf(n, 1)
	for i in n:
		v += ((meta - x) * w * w - v * 2.0 * amortigua * w) * h
		x += v * h
	r[0] = x
	r[1] = v
	return x


func _rampa(t: float, dur: float, r: float) -> float:
	return smoothstep(0.0, r, t) * smoothstep(0.0, r, dur - t)


func _punto(objetivo):
	if typeof(objetivo) == TYPE_OBJECT:
		if not is_instance_valid(objetivo) or not objetivo is Node3D or not objetivo.is_inside_tree():
			return null
		return objetivo.global_position
	if objetivo is Vector3:
		return objetivo
	return null


func _apunta(a: Actor, objetivo) -> Vector3:
	var p = _punto(objetivo)
	if p == null:
		p = a.raiz.global_transform * Vector3(0, 1.25, 3.0)
	return p


# Yaw y pitch del punto respecto del cuerpo, medidos desde los ojos.
func _angulos(a: Actor, punto: Vector3) -> Vector2:
	var local := a.raiz.global_transform.affine_inverse() * punto - Vector3(0, 1.614 * a.escala, .05)
	var plano := maxf(Vector2(local.x, local.z).length(), .05)
	return Vector2(atan2(local.x, local.z), -atan2(local.y, plano))


func _elegir(a: Actor, dt: float, libre: bool):
	if a.quieto != "":
		var corta := not libre
		if a.quieto_fijo:
			corta = not a.camino.is_empty()
		if corta:
			a.quieto_dur = minf(a.quieto_dur, a.quieto_t + .6)
		return
	# Vigilando no se distrae con nada.
	if not libre or a.vigila != null:
		a.espera = maxf(a.espera, 1.0)
		return
	a.espera -= dt
	if a.espera > 0.0:
		return
	var datos: Array = QUIETOS[a.id]
	var nombres: Array = datos[0]
	var dur: Vector2 = datos[1]
	var indice := a.azar.randi() % nombres.size()
	if nombres[indice] == a.ultimo_reposo and not a.id in impasibles:
		indice = (indice + 1) % nombres.size()
	a.quieto = nombres[indice]
	a.ultimo_reposo = a.quieto
	a.quieto_t = 0.0
	a.quieto_dur = a.azar.randf_range(dur.x, dur.y)
	a.quieto_lado = -1.0 if a.azar.randf() < .5 else 1.0


# Cabeza, torso y corrimiento de cadera para cada gesto o reposo.
func _postura(a: Actor, nombre: String, s: float, lado: float, objetivo = null) -> Array:
	match nombre:
		"doble_toque":
			var mira := 1. - smoothstep(.79, 1.22, s)
			return [Vector3(.18 if objetivo == null else -.02, .07, -.115) * mira, Vector3(.058, -.075, 0.), .016]
		"sin_senal":
			var baja := smoothstep(.42, 1., s) * (1. - smoothstep(1.42, 2.12, s))
			var arriba := smoothstep(1.48, 2.1, s) * (1. - smoothstep(2.53, 2.97, s))
			return [
				Vector3(.4 * baja - .12 * arriba, .2 * baja + .49 * arriba, -.11),
				Vector3(.06 * baja, .14 * arriba, -.046),
				.024 * arriba
			]
		"visera":
			return [Vector3(.18 * sin(PI * clampf(s / 1.2, 0., 1.)), -.07, -.055), Vector3(.045, 0., 0.), .015]
		"anteojos":
			return [Vector3(.13, .03, .055), Vector3(.025, .05, .015), 0.]
		"sacar_lluvia":
			return [Vector3(.21, .16 - .26 * smoothstep(.35, 1.2, s), -.09), Vector3(.08, -.08, 0.), -.015]
		"saludo_corto":
			return [Vector3(-.04, .08, .08), Vector3(-.03, .1, .035), .035]
		"ver_detras":
			# Busca un ángulo a través del reflejo sin apartar los pies del paño.
			var carga := smoothstep(.03, .7, s) * (1. - smoothstep(2.38, 3.1, s))
			return [Vector3(-.19, -.08, .12) * carga, Vector3(.21, -.12, .13) * carga, -.047 * carga]
		"leer_foto":
			var lee := 1.0 - smoothstep(1.35, 2.2, s)
			return [Vector3(.41 * lee, .08 * sin(s * 3) * lee, -.07), Vector3(.055, 0, 0), 0.0]
		"retrovisor", "buscar_adentro":
			# Primero gira la cabeza, después acompaña con los hombros.
			var lado_mira := -1.0 if nombre == "retrovisor" else .8
			var vuelve := 1.0 - smoothstep(1.05, 1.63, s)
			return [
				Vector3(.025, .43 * lado_mira * vuelve, -.04),
				Vector3(0, .21 * lado_mira * smoothstep(.15, .57, s) * vuelve, 0),
				.015 * lado_mira
			]
		"pedir":
			return [Vector3(.14 * (1.0 - smoothstep(.65, 1.25, s)), 0, 0), Vector3(.07, -.07, 0), .018]
		"escuchar":
			return [Vector3(-.045, .14, -.16), Vector3(.1, .065, 0), .018]
		"desestimar":
			return [Vector3(-.06, -.16, .04), Vector3(0, -.09, 0), -.015]
		"abrigarse":
			return [Vector3(.19 + .02 * sin(6 * s), -.12, .07), Vector3(.09, 0, -.04), -.026]
		"hombros":
			return [Vector3(-.06, 0, .1), Vector3(-.03, 0, 0), 0.0]
		"manos":
			return [Vector3(-.05, 0, 0), Vector3(-.04, 0, 0), 0.0]
		"negar":
			return [Vector3(.05, .36 * sin(s * TAU * 1.8), 0), Vector3(0, -.04 * sin(s * TAU * 1.8), 0), 0.0]
		"asentir":
			return [Vector3(.2 * (.5 - .5 * cos(s * TAU * 1.9)), 0, 0), Vector3(.025, 0, 0), 0.0]
		"senalar":
			# El torso acompaña un poco hacia donde apunta.
			var ang := _angulos(a, _apunta(a, objetivo))
			return [Vector3.ZERO, Vector3(0, clampf(ang.x * .22, -.32, .32), 0), 0.0]
		"menton":
			return [Vector3(.16, -.09, .05), Vector3(.046, -.08, 0), -.023]
		"cuello":
			return [Vector3(.06, -.16, .14), Vector3(0, -.09, -.05), .03]
		"correa":
			return [Vector3(.23, .13, 0), Vector3(.05, .09, -.04), -.022]
		"bolsillo":
			return [Vector3(.18, -.17, -.08), Vector3(.064, -.12, .04), -.028]
		"peso":
			return [Vector3(0, 0, -.05 * lado), Vector3(0, 0, .035 * lado), .03 * lado]
		"apoyar":
			return [Vector3(.02, 0, -.08 * lado), Vector3(.02, .05 * lado, .07 * lado), .042 * lado]
		"campera":
			return [Vector3(.3, -.12, 0), Vector3(.04, 0, 0), 0.0]
		"frotar":
			return [Vector3(.08, 0, 0), Vector3(.07, 0, 0), .008 * sin(s * 3.0)]
		"inclinar":
			return [Vector3(.05, .04 * lado, .21 * lado), Vector3.ZERO, 0.0]
		"fijo":
			return [Vector3(.08, 0, 0), Vector3(.025, 0, 0), 0.0]
		"llaves":
			return [Vector3(.06, -.05, 0), Vector3(0, 0, -.03), .02]
		"reloj":
			return [Vector3(.5, .22, 0), Vector3(.05, .1, 0), 0.0]
		"ojos":
			return [Vector3(.25, .04 * sin(s * 1.3), -.05), Vector3(.04, 0, 0), .02]
		"llorar":
			# La cabeza caída y los hombros que se le sacuden: no lo puede parar.
			var hipo := sin(s * 9.4) * (.6 + .4 * sin(s * 1.7))
			return [Vector3(.46 + .03 * hipo, .05 * sin(s * .9), 0), Vector3(.17 + .014 * hipo, 0, 0), 0.0]
		"vidrio":
			return [Vector3(-.06, 0, 0), Vector3(.07, 0, 0), 0.0]
		"motor":
			return [Vector3(.28, .11 * sin(s * 2.2), 0), Vector3(.028 * sin(s * 4.8), .04 * sin(s * 2.4), 0), .01]
		"trapear":
			var o := sin(s * 2.4)
			return [Vector3(.34, -.14 * o, 0), Vector3(.2, .34 * o, 0), .014 * o]
		"manga":
			return [Vector3(.06, .05 * sin(s * 6.0), 0), Vector3(.03, -.05, 0), 0.0]
		"agachada":
			# Acurrucada: la cabeza entre los hombros, y cada tanto un vistazo a la puerta.
			return [Vector3(-.1, .18 * sin(s * .4), .05), Vector3(0, 0, 0), 0.0]
		"recoger", "sentada":
			return [Vector3(.08, 0, 0), Vector3.ZERO, 0.0]
	return [Vector3.ZERO, Vector3.ZERO, 0.0]


# Brazo, codo, muñeca y altura del hombro; vacío si ese brazo no participa.
func _brazo(a: Actor, nombre: String, i: int, s: float, objetivo = null, cual: int = 0) -> Array:
	var lado := float(2 * i - 1)
	match nombre:
		"hombros":
			return [
				Vector3(-.22, 0, lado * .3),
				Vector3(-1.3, -lado * .9, lado * .5),
				Vector3(.35, 0, 0),
				.045 * sin(clampf(s / 1.1, 0, 1) * PI)
			]
		"manos":
			var b := .06 * sin(s * 5.0)
			return [Vector3(-.5 + b, 0, lado * .22), Vector3(-1.05, -lado * 1.1, lado * .4), Vector3(.25, 0, 0), .01]
		"senalar":
			if i != cual:
				return []
			var local := a.raiz.global_transform.affine_inverse() * _apunta(a, objetivo)
			var d := local / a.escala - Vector3(lado * .2, 1.379, 0)
			var beta := wrapf(atan2(d.x, d.z) - a.cuerpo.rotation.y, -PI, PI)
			beta = clampf(beta, -1.5, .4) if i == 0 else clampf(beta, -.4, 1.5)
			var alfa := clampf(atan2(Vector2(d.x, d.z).length(), -d.y), .5, 2.3)
			return [Vector3(-alfa, beta, 0), Vector3(-.12, 0, 0), Vector3(-.15, 0, 0), .02]
		"campera":
			if i != 0:
				return []
			var tiron := .08 * sin(s * 6.5) * smoothstep(.5, 1.0, s)
			return [
				Vector3(-.5, -lado * .42, lado * .02),
				Vector3(-1.95 + tiron, 0, -lado * .3),
				Vector3(.2 + tiron, 0, 0),
				0.0
			]
		"frotar":
			return [
				Vector3(-.55, -lado * .5, 0),
				Vector3(-1.55 + .12 * sin(s * 7.0 + i * PI), 0, -lado * .35),
				Vector3.ZERO,
				.025
			]
		"llaves":
			if i != 0:
				return []
			return [
				Vector3(-.28, 0, lado * .15),
				Vector3(-1.1, -lado * .3, 0),
				Vector3(.25 * sin(s * 11.0), 0, .25 * cos(s * 11.0)),
				0.0
			]
		"reloj":
			if i != 1:
				return []
			return [Vector3(-.5, -lado * .55, 0), Vector3(-1.7, -lado * .6, -lado * .25), Vector3(.1, 0, 0), .015]
		"ojos":
			# Se refriega los ojos con la derecha: lleva demasiadas horas despierto.
			if i != 1:
				return []
			return [
				Vector3(-1.0, -lado * .75, -lado * .1),
				Vector3(-2.2 + .1 * sin(s * 5.0), 0, 0),
				Vector3(.2 + .15 * sin(s * 5.0), 0, 0),
				.03
			]
		"llorar":
			# Las dos manos a la cara.
			var hipo := .05 * sin(s * 9.4)
			return [
				Vector3(-.98, -lado * .7, -lado * .1), Vector3(-2.2 + hipo, 0, 0), Vector3(.2, 0, 0), .03 + .2 * hipo
			]
		"vidrio":
			return [Vector3(.0, 0, lado * .075), Vector3(-.07, -lado * .1, 0), Vector3(-.04, 0, 0), -.012]
		"manga":
			# El puño de la manga contra el vidrio, a la altura de la cara, en círculos chicos.
			if i != 1:
				return []
			return [
				Vector3(-.95 + .06 * cos(s * 6.0), -lado * .45 + .14 * sin(s * 6.0), 0),
				Vector3(-1.5, 0, -lado * .3),
				Vector3(.3, 0, 0),
				.035
			]
		"agachada":
			# Se abraza las rodillas.
			return [
				Vector3(-.75, -lado * .3, lado * .05), Vector3(-1.35, -lado * .5, -lado * .2), Vector3(.1, 0, 0), .02
			]
		"recoger":
			if i != 1:
				return []
			return [Vector3(-.55, 0, lado * .12), Vector3(-.2, 0, 0), Vector3(-.2, 0, 0), 0.0]
		"sentada":
			return [Vector3(-.5, 0, lado * .18), Vector3(-.9, 0, 0), Vector3(.15, 0, 0), 0.0]
		"subir_auto", "bajar_auto":
			# Una mano en el marco de la puerta, la otra suelta.
			if i != 0:
				return []
			return [Vector3(-1.9, -lado * .2, lado * .25), Vector3(-.5, 0, 0), Vector3(.2, 0, 0), .04]
		"motor":
			var vuelta := sin(s * 4.8) if i else 0.0
			return [
				Vector3(-.92 - .08 * vuelta, -.18 * lado, 0),
				Vector3(-.55 + .18 * vuelta, 0, 0),
				Vector3(.16, .48 * vuelta, .15 * vuelta),
				.015
			]
		"trapear":
			# La izquierda arriba del palo y la derecha más abajo, empujando.
			var empuje := .08 * sin(s * 4.8)
			if i == 0:
				return [Vector3(-.5, 0, .35), Vector3(-1.8 + empuje, 0, 0), Vector3(.2, 0, 0), 0.0]
			return [Vector3(-.6, 0, -.35), Vector3(-.52 - empuje, 0, 0), Vector3.ZERO, 0.0]
	return []


func _manos_charla(a: Actor, i: int, lado: float, gesto: String, t: float, gw: float):
	match gesto:
		"doble_toque":
			# La misma cadencia sobre la palma en el surtidor y contra el vidrio a la madrugada.
			var vidrio = a.gesto_obj if a.gesto == gesto else a.previo_obj
			var palma := Vector3(-.04, .42, .35)
			if i == 0:
				if vidrio == null:
					_alcanzar(a, i, gw, palma, Vector3(-1., -1., 0.))
				return
			var retiro := smoothstep(.0, .135, minf(absf(t - .55), absf(t - .88)))
			var destino := palma + Vector3(.022, .042 + .106 * retiro, .0)
			if vidrio is Vector3:
				destino = a.cuerpo.to_local(vidrio) - Vector3(0., 0., .115 * retiro)
			_alcanzar(a, i, gw, destino, Vector3(.8, -1., .08), .158)
		"sin_senal":
			if i == 0:
				_alcanzar(a, i, gw, Vector3(.077, .236, .207), Vector3(-1., -1., 0.))
				return
			# Saca el celu de la campera, lo alza buscando una rayita y vuelve a guardarlo.
			var alza := smoothstep(1.43, 2.13, t) * (1. - smoothstep(2.58, 3.06, t))
			var fuera := smoothstep(.35, .91, t) * (1. - smoothstep(2.98, 3.47, t))
			var mano := Vector3(.192, .114, .16).lerp(Vector3(.126, .52, .373), fuera)
			mano += Vector3(.195, .248, -.045) * alza
			_alcanzar(a, i, gw, mano, Vector3(.56, -1., 0.))
			if a.celular and a.celular.visible:
				a.celular.global_basis = a.cuerpo.global_basis * Basis.from_euler(Vector3(.22, -.34 - .21 * alza, -.1))
		"cuello", "menton", "correa", "bolsillo":
			if i != 1:
				return
			var punto: Vector3
			match gesto:
				"menton":
					punto = a.cabeza.transform * Vector3(.035 * cos(4. * t), .028, .147)
				"cuello":
					punto = a.cabeza.transform * Vector3(.119, -.027 + .022 * sin(9. * t), -.022)
				"correa":
					punto = Vector3(.12, .414 + .06 * sin(PI * smoothstep(.45, 1.35, t)), .2)
				"bolsillo":
					punto = Vector3(.216, -.015 + .034 * sin(8. * t), .117)
			_alcanzar(a, i, gw, punto, Vector3(1., -.86, .22))
		"visera", "anteojos", "sacar_lluvia":
			if i != 1:
				return
			# Referencia local a la cabeza: los dedos acompañan el gesto incluso al girar.
			var punto := Vector3(.072, .21, .191)
			if gesto == "anteojos":
				punto = Vector3(.082, .103 + .02 * smoothstep(.4, .68, t), .158)
			elif gesto == "sacar_lluvia":
				punto = Vector3(lerpf(-.075, .126, smoothstep(.35, 1.16, t)), .151, .17)
			_alcanzar(a, i, gw, a.cuerpo.to_local(a.cabeza.to_global(punto)), Vector3(1., -.72, .28))
		"saludo_corto":
			if i == 1:
				var mano := Vector3(.41 + .065 * sin(8.1 * t), .702, .25)
				_alcanzar(a, i, gw, mano, Vector3(1., -1., .1))
		"ver_detras":
			if i == 0:
				_alcanzar(
					a, i, gw, a.cuerpo.to_local(a.cabeza.to_global(Vector3(-.15, .149, .142))), Vector3(-1., -.8, 0.)
				)
		"leer_foto":
			# Ambas manos siguen los bordes de la foto mientras se inclina para verla.
			var inclina := .02 * sin(3.0 * t)
			_alcanzar(a, i, gw, Vector3(.095 * lado, .49 + inclina * lado, .345), Vector3(lado, -1, 0))
		"abrigarse":
			var roce := .022 * sin(7.0 * t)
			_alcanzar(a, i, gw, Vector3(-.167 * lado, .345 + .045 * lado + roce, .164), Vector3(lado, -1, .15))
		"pedir":
			if i != 1:
				return
			var estira := smoothstep(.18, .65, t)
			_alcanzar(a, i, gw, Vector3(.12, .39, .28 + .12 * estira), Vector3(.55, -1, 0))
		"desestimar":
			if i != 1:
				return
			var afuera := smoothstep(.33, .83, t)
			_alcanzar(a, i, gw, Vector3(.08 + .28 * afuera, .47 - .12 * afuera, .33), Vector3(.8, -1, 0))


func _animar(a: Actor, dt: float):
	a.tiempo += dt
	var t := a.tiempo
	if a.soltar > 0.0:
		a.soltar -= dt
		if a.soltar <= 0.0:
			a.mira = null
	var parado := a.camino.is_empty() and a.rapidez < .01
	a.marcha = move_toward(a.marcha, clampf(a.rapidez / .5, 0.0, 1.0), dt * 6.0)
	a.voz = move_toward(a.voz, 1.0 if a.habla else 0.0, dt * 4.5)
	_elegir(a, dt, parado and not a.habla and a.voz < .05 and a.gesto == "" and absf(a.desvio) < .25 and a.pisar < .05)
	var gw := 0.0
	if a.gesto != "":
		a.gesto_t += dt
		gw = _rampa(a.gesto_t, a.gesto_dur, .3)
		if a.gesto_t >= a.gesto_dur:
			a.gesto = ""
	a.gesto_w = gw
	var pw := 0.0
	if a.previo != "":
		a.previo_t += dt
		a.previo_w = move_toward(a.previo_w, 0.0, dt * 3.5)
		pw = a.previo_w
		if pw <= 0.0:
			a.previo = ""
	var qw := 0.0
	var reposo := a.quieto
	if reposo != "":
		a.quieto_t += dt
		qw = _rampa(a.quieto_t, a.quieto_dur, .6)
		if a.quieto_t >= a.quieto_dur:
			a.quieto = ""
			a.quieto_fijo = false
			var datos: Array = QUIETOS[a.id]
			var espera: Vector2 = datos[2]
			a.espera = a.azar.randf_range(espera.x, espera.y)
	# Bajar del auto: arranca doblado y se endereza; subir: se dobla y queda así hasta que lo ocultan.
	var tw := 0.0
	if a.transicion != "":
		a.transicion_t = minf(a.transicion_t + dt, a.transicion_dur)
		var u := smoothstep(0.0, 1.0, a.transicion_t / maxf(a.transicion_dur, .01))
		tw = 1.0 - u if a.transicion == "bajar_auto" else u
		if a.transicion == "bajar_auto" and a.transicion_t >= a.transicion_dur:
			a.transicion = ""
	var baja := Vector3.ZERO
	if AGACHES.has(reposo):
		baja += AGACHES[reposo] * qw
	if a.transicion != "":
		baja += AGACHES[a.transicion] * tw
	a.agache = clampf(baja.x / .24, 0.0, 1.0)
	var pq := _postura(a, reposo, a.quieto_t, a.quieto_lado)
	var pp := _postura(a, a.previo, a.previo_t, 1.0, a.previo_obj)
	var pg := _postura(a, a.gesto, a.gesto_t, 1.0, a.gesto_obj)
	var vigilando = a.vigila != null
	# Vigilando o pegado al vidrio casi no respira: esa quietud es lo que inquieta.
	var c := a.calma * (.3 if vigilando or reposo == "vidrio" else 1.0)
	var v := a.voz
	a.ladeo = move_toward(
		a.ladeo, 1.0 if vigilando and a.ciego >= .75 and parado else 0.0, dt * (.45 if vigilando else 1.0)
	)
	# Escucha: mira a alguien y no habla.
	a.escucha = move_toward(a.escucha, 1.0 if a.mira != null and not a.habla and parado else 0.0, dt * 1.5)
	_silabas(a, dt)
	# Mirada: objetivo propio, Nico después de una reacción, el que vigila, o el que dicte el gesto o el reposo.
	var ang := Vector2.ZERO
	var fijo := 0.0
	var punto = _punto(a.mira)
	if punto == null and a.reojo > 0.0:
		punto = _punto(observador)
	if punto == null and a.ajeno != "":
		punto = _ajeno_punto(a)
	if punto == null and vigilando:
		punto = _punto(a.vigila)
	var ang_ojos := Vector2.ZERO
	if punto != null:
		# Los ojos se van un instante de la cara (la boca, la mano, un costado) y la cabeza apenas los sigue.
		var foco: Vector3 = _vistazo(a, dt, punto)
		ang = _angulos(a, punto.lerp(foco, .3))
		ang_ojos = _angulos(a, foco) if foco != punto else ang
		fijo = 1.0
	elif a.gesto == "senalar":
		ang = _angulos(a, _apunta(a, a.gesto_obj)) * gw
		fijo = gw
	elif reposo == "ruta":
		ang = _angulos(a, a.raiz.global_position + Vector3(0, 1.5, -9)) * qw
		fijo = qw
	if punto == null:
		a.vistazo = ""
		ang_ojos = ang
	# Detrás de la espalda no cambia de hombro a cada cuadro.
	if absf(ang.x) > 2.4 and ang.x * a.cabeza.rotation.y < 0.0:
		ang.x = -ang.x
		ang_ojos.x = -ang_ojos.x
	ang.y = clampf(ang.y, -.61, .61)
	ang_ojos.y = clampf(ang_ojos.y, -.61, .61)
	var torso := signf(ang.x) * clampf(absf(ang.x) - .785, 0.0, .9) * .5
	var giro := clampf(ang.x - torso, -1.22, 1.22)
	# Al girar, la cabeza se adelanta y el torso la sigue.
	var guia := clampf(a.desvio * .6, -.85, .85) * (1.0 - fijo)
	var ancho := maxf(a.zancada, a.pisar * .13)
	var lev := maxf(a.marcha, a.pisar * .55)
	var ritmo := cos(a.paso * TAU) * ancho
	var lluvia := smoothstep(.0, 1.0, a.cubierta)
	# El ciclo se acorta apenas al caminar y tarda en recuperar la calma al frenar.
	a.aliento = lerpf(a.aliento, a.marcha, 1.0 - exp(-dt * (1.25 if a.marcha > a.aliento else .42)))
	var pulso := (1.6 if a.id in impasibles else 2.08) + .68 * a.aliento + .12 * sin(t * .53)
	a.respiracion = fposmod(a.respiracion + dt * pulso, TAU)
	var respira := sin(a.respiracion) * (1.0 + .35 * a.aliento)
	var aire := respira * .004 * minf(c, 1.0)
	# El peso pasa de una pierna a la otra cada tanto, más seguido en los inquietos; vigilando, nada.
	var inquieto: float = _animo(a, "inquieto")
	a.apoyo_t -= dt
	if a.apoyo_t <= 0.0:
		a.apoyo_meta = -a.apoyo_meta
		a.apoyo_t = a.azar.randf_range(5.0, 11.0) / (.55 + inquieto)
	a.apoyo = move_toward(a.apoyo, a.apoyo_meta, dt * (.45 + .6 * inquieto))
	var asentado := 0.0 if vigilando or reposo in ["vidrio", "trapear"] else minf(1.0, .35 + inquieto)
	var peso := .016 * (smoothstep(-1.0, 1.0, a.apoyo) * 2.0 - 1.0) * asentado * (1.0 - a.marcha)
	# Inercia: al arrancar y al frenar el torso se va un poco adelante y el resorte lo trae.
	if dt > 0.0:
		var acel := (a.rapidez - a.rapidez_antes) / dt
		a.inercia = lerpf(a.inercia, clampf(acel, -3.0, 3.0), 1.0 - exp(-dt * 5.0))
	a.rapidez_antes = a.rapidez
	var corre: float = pq[2] * qw + pp[2] * pw + pg[2] * gw + peso
	# Agachado, la cadera baja y se va atrás; los pies quedan donde estaban.
	a.pelvis.position = Vector3(
		sin(TAU * a.paso) * ancho * .024 + corre, .887 - .045 * ritmo * ritmo - absf(corre) * .25 - baja.x, -baja.y
	)
	a.pelvis.rotation.z = corre
	a.cuerpo.position.y = aire
	# Los hombros giran a contramano de las piernas: el brazo que va adelante lleva su hombro.
	var cuerpo := Vector3(
		.025 + .045 * a.marcha + .008 * respira * minf(c, 1.0) + .012 * absf(a.inercia) - .05 * a.echado,
		-.05 * ritmo + .03 * sin(t * .89) * c + torso + clampf(a.desvio * .22, -.3, .3) * (1.0 - fijo),
		.019 * sin(t * 1.27) * c + .019 * (1 - a.marcha) - peso * .6
	)
	var extra: Vector3 = pq[1] * qw + pp[1] * pw + pg[1] * gw
	cuerpo += extra + Vector3(.03 * a.ladeo + baja.z + .16 * lluvia, 0, 0)
	cuerpo = Vector3(clampf(cuerpo.x, -.3, .45 + baja.z), clampf(cuerpo.y, -.58, .58), clampf(cuerpo.z, -.2, .2))
	a.cuerpo.rotation = _resorte(a, "cuerpo", cuerpo, dt, 3.0, .75)
	# Al hablar: cabeceos chicos e irregulares, no un metrónomo, y un acento en los golpes de la frase.
	var cabeceo := v * (.032 * sin(t * 2.7) * (.6 + .4 * sin(t * .9 + 1.3)) + .013 * sin(t * 6.1) + .035 * a.golpe)
	# Pregunta: la cabeza se ladea; duda: baja un poco. Escuchando, cada tanto asiente apenas.
	var ladea := (.05 if a.tono == "pregunta" else 0.0) * v
	var gacha := (.045 if a.tono == "duda" else 0.0) * v + _asentir(a, dt)
	# Los inquietos (Julián) no se quedan quietos ni con la cabeza.
	var nervio := (.012 * sin(t * 5.3) + .008 * sin(t * 8.9 + 1.0)) * maxf(0.0, inquieto - .5) * 2.0 * c
	var cabeza := Vector3(
		-.035 + .035 * sin(t * .78) * c + cabeceo + gacha + ang.y - .06 * a.echado,
		.06 * sin(t * 1.09) * c + .045 * ritmo + giro + guia + v * .025 * sin(t * 1.7) - extra.y * fijo + nervio,
		.042 * cos(t * .86) * c + ladea
	)
	cabeza += pq[0] * qw + pp[0] * pw + pg[0] * gw
	cabeza += Vector3(.05, 0, .2 * a.quieto_lado) * a.ladeo
	# Doblado, la cabeza compensa a medias: mira el piso al recoger y adelante al salir del auto.
	cabeza.x += .11 * lluvia
	cabeza.x -= baja.z * (.2 if reposo == "recoger" else .6)
	if a.encapuchado:
		cabeza.x += .14 * (1.0 - a.marcha)
		cabeza.z *= .22
	# Límites del cuello, por más que se sumen mirada y gesto.
	cabeza = Vector3(clampf(cabeza.x, -.72, .75), clampf(cabeza.y, -1.24, 1.24), clampf(cabeza.z, -.34, .34))
	a.cabeza.rotation = _resorte(a, "cabeza", cabeza, dt, 2.4, .8)
	# Un respingo de la cabeza cada tanto, seco, que el resorte no alcanza a suavizar.
	if _raro(a, "tic") > 0.0:
		if a.tic_t < 0.0:
			a.tic -= dt
			if a.tic <= 0.0:
				a.tic_t = 0.0
				a.tic_giro = Vector3(
					a.azar.randf_range(-.02, .03), a.azar.randf_range(-.035, .035), a.azar.randf_range(-.04, .04)
				)
		else:
			a.tic_t += dt
			a.cabeza.rotation += a.tic_giro * sin(PI * minf(a.tic_t / .16, 1.0))
			if a.tic_t >= .16:
				a.tic_t = -1.0
				a.tic = a.azar.randf_range(.6, 1.5) * _raro(a, "tic")
	# Los ojos llegan antes que la cabeza, y saltan de a poquito aunque miren lo mismo.
	var ojos := Vector2(ang_ojos.x + guia - a.cabeza.rotation.y - a.cuerpo.rotation.y, ang_ojos.y - a.cabeza.rotation.x)
	if punto == null and fijo == 0.0:
		ojos = Vector2(guia * .8, 0)
	_sacada(a, dt)
	var pupila := _resorte(
		a, "ojos", Vector3(clampf(ojos.x * .025, -.008, .008), clampf(-ojos.y * .012, -.003, .003), 0), dt, 7.0, .9
	)
	pupila += Vector3(a.sacada.x, a.sacada.y, 0)
	if a.cara:
		# En la foto el iris se corre dentro del ojo, menos que una pupila modelada.
		var m := Vector2(pupila.x * .55, pupila.y * .55)
		if m.distance_squared_to(a.mirada_antes) > 1e-10:
			a.mirada_antes = m
			a.cara.set_shader_parameter("mirada", m)
	else:
		a.pupilas.position = pupila
	var silaba := clampf(.5 + .5 * sin(t * 11.3) * sin(t * 3.7 + .6) + .25 * sin(t * 17.9), 0.0, 1.0)
	# La boca sigue a la voz con su propio tiempo: en algunos llega tarde y se queda moviendo un instante.
	if a.habla != a.labio_habla:
		a.labio_espera += dt
		if a.labio_espera >= _raro(a, "labios"):
			a.labio_habla = a.habla
	else:
		a.labio_espera = 0.0
	a.labio = move_toward(a.labio, 1.0 if a.labio_habla else 0.0, dt * 4.5)
	# Con sílabas de verdad la boca las sigue una por una; sin voz que llegue queda el vaivén de siempre.
	# El vaivén espera un poco: la primera sílaba del texto llega enseguida.
	a.sin_voz = 0.0 if a.con_voz or a.labio <= 0.0 else a.sin_voz + dt
	var abre_meta := a.apertura
	if not a.con_voz:
		abre_meta = a.labio * silaba * smoothstep(.25, .5, a.sin_voz)
		if a.labio > .5 and a.azar.randf() < dt * 1.2:
			a.golpe = 1.0
	a.abre = move_toward(a.abre, abre_meta, dt * 14.0)
	# Escuchando aprieta un poco los labios.
	a.boca.scale = Vector3(lerpf(1.0, a.vocal, a.abre) * (1.0 - .07 * a.escucha), 1.0 + a.abre * 1.25, 1.0)
	a.boca.position.y = .056 - .0012 * a.abre
	_gesto_cara(a, dt, v)
	_parpadear(a, dt, vigilando, v)
	if a.mopa:
		a.mopa.rotation.y = a.cuerpo.rotation.y
		a.mopa.position.x = a.pelvis.position.x
		a.mopa.position.z = .05 * sin(a.quieto_t * 4.8) * qw
	if a.llaves:
		a.llaves.visible = reposo == "llaves" and qw > .05
		a.llaves.rotation.x = t * 14.0
	if a.colgante:
		# Cuelga del cinto: compensa la inclinación del torso y se hamaca con los pasos.
		var hamaca := Vector3(
			-a.cuerpo.rotation.x + .3 * sin(a.paso * TAU * 2.0) * ancho,
			0,
			-a.cuerpo.rotation.z + .18 * sin(a.paso * TAU) * ancho
		)
		a.colgante.rotation = _resorte(a, "colgante", hamaca, dt, 1.7, .3)
	if a.rebote:
		var charla := maxf(v, 1.0 if a.mira != null else 0.0)
		var energia: float = 0.0 if a.encapuchado else RELLENO[a.id] * (.3 + .7 * charla)
		# Bajo los tubos de la caja ya le llega luz a la cara. El relleno de la
		# marquesina le borraba la nariz a quien estuviera del otro lado del mostrador.
		# Pasada a una sola capa (la de la culpa, el monitor) la luz de la cara no le llega: no se prende.
		if a.capa_sola > 0:
			energia = 0.0
		if a.id == "mariana":
			var p := a.raiz.global_position
			var borde := maxf(absf(p.x) - 4.8, absf(p.z - .5) - 4.3)
			energia *= lerpf(.12, 1.0, smoothstep(-.5, .5, borde))
		a.rebote.light_energy = move_toward(a.rebote.light_energy, energia, dt * .8)
		a.rebote.visible = a.rebote.light_energy > .01
	# Cada uno gesticula a su modo; Mariana, además, escucha de brazos cruzados.
	var estilo: String = _animo(a, "manos")
	var gesticula := v * (1.0 - a.marcha)
	if estilo == "frio":
		gesticula = maxf(gesticula, a.escucha * .85 * (1.0 - a.marcha))
	var frio := 1.0 if _sin_campera else .35
	if a.celular:
		# Al adelantar la frase, el teléfono acompaña la mano hasta que baja.
		a.celular.visible = (
			lluvia <= 0.
			and (
				(a.gesto == "sin_senal" and a.gesto_t > .36 and a.gesto_t < 3.43)
				or (a.previo == "sin_senal" and a.previo_t > .36 and a.previo_t < 3.43 and pw > .45)
			)
		)
	# Pie de apoyo y pie suelto cuando se corre el peso.
	var suelto := 0 if corre > 0.0 else 1
	var flojo := clampf(absf(corre) / .03, 0.0, 1.0)
	for i in 2:
		# La planta recorre el suelo a la velocidad de avance durante la fase de apoyo.
		var ciclo := fposmod(a.paso + .5 * i, 1.0)
		var avance := .32 - 1.28 * ciclo if ciclo < .5 else -.32 * cos(TAU * (ciclo - .5))
		var altura := 0.0 if ciclo < .5 else .098 * pow(sin(TAU * (ciclo - .5)), 2)
		altura *= 1.0 + .55 * lluvia
		var junto := clampf(1.0 - ancho * 3.0, 0.0, 1.0)
		var z := avance * ancho + .041 * (2 * i - 1) * junto + baja.y
		var y := a.pelvis.position.y - .092 - altura * lev
		if i == suelto:
			z += .03 * flojo
			y -= .022 * flojo
		var corrido := _clavar(a, i, ciclo, z, lev, dt)
		z += corrido.z
		var radio := clampf(Vector2(z, y).length(), .02, .82999)
		var flex := acos(clampf((radio * radio - .42 * .42 - .41 * .41) / (2 * .42 * .41), -1, 1))
		var cadera := -atan2(z, y) - atan2(.41 * sin(flex), .42 + .41 * cos(flex))
		# La pierna se abre lo justo para que el vaivén de la cadera no arrastre el pie apoyado.
		var rodar := asin(clampf(-a.pelvis.position.x / radio, -.5, .5)) - corre
		rodar += asin(clampf(corrido.x / radio, -.35, .35))
		a.muslos[i].rotation = Vector3(cadera, 0, rodar)
		a.rodillas[i].rotation.x = flex
		a.pies[i].rotation = Vector3(-cadera - flex + altura * lev * 2.5, corrido.y, -rodar)
		var lado := float(2 * i - 1)
		# El brazo pendula con la pierna contraria, en seno, y el codo se dobla más al ir adelante.
		var carga := i == 0 and a.termo != null
		var vaiven := cos(TAU * ciclo) * .32 * ancho * (.6 if carga else 1.0)
		var charla := 0.0
		if estilo == "":
			charla = v * (.48 + .36 * sin(t * 4.2)) if i == 0 else v * (.12 + .12 * cos(t * 2.2))
		var brazo := Vector3(
			.082 + vaiven * .96 - charla * .44,
			0,
			lado * (.115 + .14 * charla + aire + .012 * sin(t * 2.1 + i) * c + (.07 if carga else 0.0))
		)
		var codo := Vector3(
			(
				-.24
				- charla * 1.27
				- a.marcha * .12
				- .35 * maxf(-vaiven, 0.0)
				+ .06 * sin(t * 1.3 + i * 3.6) * c
				- (.1 if carga else 0.0)
			),
			-lado * .16,
			-lado * .061
		)
		# Las manos no quedan de palo: la muñeca se acomoda sola, despacio.
		var muneca := Vector3(
			-.08 - charla * .25 + .1 * vaiven + .05 * sin(t * .7 + i * 2.0) * c, 0, .04 * sin(t * .53 + i) * c
		)
		var sube := aire * .5
		if gesticula > .01 and estilo != "":
			var propia := _charla(a, i, t, estilo, frio)
			if not propia.is_empty():
				brazo = brazo.lerp(propia[0], gesticula)
				codo = codo.lerp(propia[1], gesticula)
				muneca = muneca.lerp(propia[2], gesticula)
				sube = lerpf(sube, propia[3], gesticula)
		for capa in [
			[_brazo(a, reposo, i, a.quieto_t), qw],
			[_brazo(a, a.previo, i, a.previo_t, a.previo_obj, a.previo_brazo), pw],
			[_brazo(a, a.gesto, i, a.gesto_t, a.gesto_obj, a.gesto_brazo), gw],
			[_brazo(a, a.transicion, i, a.transicion_t), tw]
		]:
			var pose: Array = capa[0]
			if pose.is_empty():
				continue
			var w: float = capa[1]
			brazo = brazo.lerp(pose[0], w)
			codo = codo.lerp(pose[1], w)
			muneca = muneca.lerp(pose[2], w)
			sube = lerpf(sube, pose[3], w)
		a.brazos[i].rotation = _resorte(a, "brazo%d" % i, brazo, dt, 3.2, .62)
		a.codos[i].rotation = _resorte(a, "codo%d" % i, codo, dt, 3.8, .6)
		a.munecas[i].rotation = _resorte(a, "muneca%d" % i, muneca, dt, 4.5, .55)
		a.brazos[i].position.y = .492 + _resorte(a, "hombro%d" % i, Vector3(sube, 0, 0), dt, 4.0, .7).x

		if lluvia > 0.0:
			# Sigue la cabeza con ambas palmas. Los codos se abren hacia adelante y afuera.
			var sitio := Vector3(lado * .065, .324 + .01 * lado, .077 + lado * .036)
			var palma: Vector3 = a.cabeza.transform * sitio
			_alcanzar(a, i, lluvia, palma, Vector3(lado * .88, 0, 1))
		elif a.mopa and reposo == "trapear" and qw > 0:
			var punto_mopa := MANGO_ARRIBA.lerp(MANGO_ABAJO, .14 if i == 0 else .32)
			_alcanzar(a, i, qw, a.cuerpo.to_local(a.mopa.to_global(punto_mopa)), Vector3(lado * .5, -1, -.2))
		else:
			if qw > 0.:
				_manos_charla(a, i, lado, reposo, a.quieto_t, qw * (1. - gw) * (1. - a.voz))
			# El jugador puede avanzar antes de que termine el gesto. Soltar primero la pose anterior.
			if pw > 0:
				_manos_charla(a, i, lado, a.previo, a.previo_t, pw)
			if gw > 0:
				_manos_charla(a, i, lado, a.gesto, a.gesto_t, gw)


# El pie que pisa no se mueve del piso: en curvas, al arrancar o frenar, girando en el lugar, reculando o
# agachándose, la pierna corrige lo que el ciclo de paso no alcanza. Devuelve el corrimiento lateral (x),
# el giro de la planta (y) y el corrimiento hacia adelante (z), en el espacio de la pierna.
func _clavar(a: Actor, i: int, ciclo: float, z: float, lev: float, dt: float) -> Vector3:
	var hx := float(2 * i - 1) * .092
	# Caminando, apoya recién al empezar la pisada (con el largo de paso nuevo); parado, apoyan los dos.
	if ciclo >= .5 and lev > .08:
		# En el aire: lo corrido vuelve a la pisada del ciclo antes de la mitad del vuelo.
		if a.ancla[i] != null:
			a.ancla[i] = null
		var f := 1.0 - smoothstep(.5, .75, ciclo)
		return a.suelta[i] * f
	var aqui: Vector3 = a.raiz.transform * (Vector3(hx, 0, a.pelvis.position.z + z) * a.escala)
	if a.ancla[i] == null:
		a.ancla[i] = aqui
		a.ancla_yaw[i] = a.raiz.rotation.y
	else:
		# Los pies se reacomodan muy despacio hacia la pisada del ciclo: después de un giro largo, de
		# un cambio de ritmo o de frenar no quedan cruzados ni estirados, y nunca se nota el arrastre.
		a.ancla[i] = a.ancla[i].move_toward(aqui, dt * .04)
		a.ancla_yaw[i] = move_toward(
			a.ancla_yaw[i], a.ancla_yaw[i] + wrapf(a.raiz.rotation.y - a.ancla_yaw[i], -PI, PI), dt * .3
		)
	var local: Vector3 = a.raiz.transform.affine_inverse() * a.ancla[i] / a.escala
	var corrido := Vector3(
		local.x - hx, wrapf(a.ancla_yaw[i] - a.raiz.rotation.y, -PI, PI), local.z - a.pelvis.position.z - z
	)
	# Más allá de lo que da la pierna, el pie cede lo justo (nunca salta a la pisada del ciclo).
	var plano := Vector2(corrido.x, corrido.z)
	if plano.length() > .26:
		var sobra := plano.length() - .26
		a.ancla[i] = a.ancla[i].move_toward(aqui, sobra * a.escala)
		plano = plano.limit_length(.26)
		corrido = Vector3(plano.x, corrido.y, plano.y)
	corrido.y = clampf(corrido.y, -.7, .7)
	a.suelta[i] = corrido
	return corrido


# Dos segmentos rígidos, del hombro al codo y del codo a la palma.
# El polo guía el codo según el gesto. El destino se expresa en coordenadas del torso.
func _alcanzar(a: Actor, i: int, peso: float, destino: Vector3, polo: Vector3, alcance := .08):
	var hombro := a.brazos[i]
	var codo := a.codos[i]
	var mano := a.munecas[i]
	var hasta := destino - hombro.position
	var palma := Vector3.DOWN * alcance
	var largo := codo.position.length()
	var antebrazo := mano.position.length() + palma.length()
	var coseno := (hasta.length_squared() - largo * largo - antebrazo * antebrazo) / (2 * largo * antebrazo)
	var flexion := Basis(Vector3.RIGHT, -acos(clampf(coseno, -1.0, 1.0)))
	var direccion := hasta.normalized()
	var normal := direccion.cross(polo).normalized()
	var desde := (codo.position + flexion * (mano.position + palma)).normalized()
	var alinear := Basis(Quaternion(desde, direccion))
	var giro := (alinear * Vector3.RIGHT).signed_angle_to(normal, direccion)
	hombro.basis = hombro.basis.slerp(Basis(direccion, giro) * alinear, peso)
	codo.basis = codo.basis.slerp(flexion, peso)
	mano.basis = mano.basis.slerp(Basis.IDENTITY, peso)


# Las sílabas que ya llegaron abren la boca, cada una con su vocal; algunas marcan un golpe de la frase.
func _silabas(a: Actor, dt: float):
	# La sílaba recién oída conserva su ataque incluso a 30 FPS.
	a.apertura = move_toward(a.apertura, 0.0, dt * 8.0)
	var i := 0
	while i < a.silabas.size():
		a.silabas[i] -= dt
		if a.silabas[i] > 0.0:
			i += 1
			continue
		a.silabas.remove_at(i)
		a.con_voz = true
		a.apertura = maxf(a.apertura, a.azar.randf_range(.45, 1.0))
		a.vocal = a.azar.randf_range(.8, 1.12)
		if a.azar.randf() < (.2 if a.tono == "enfasis" else .1):
			a.golpe = 1.0
	a.golpe = move_toward(a.golpe, 0.0, dt * 2.4)


# Cejas que suben al preguntar o al remarcar, un ceño chico en la duda
# y la mandíbula que baja con la boca.
func _gesto_cara(a: Actor, dt: float, v: float):
	var cejas := (.0011 * a.golpe + (.0014 if a.tono == "pregunta" else 0.0)) * v
	var ceno := (.0009 if a.tono == "duda" else 0.0) * v
	if a.asiente >= 0.0:
		cejas += .0006 * a.escucha
	if a.id == "mariana" and _sin_campera:
		ceno += .0004
	# La tabla del guion: fija, reemplaza al tono (el hombre no frunce por una pregunta); si no, se suma.
	if a.expresion.z > 0.0:
		cejas = a.expresion.y
		ceno = a.expresion.x
	else:
		cejas += a.expresion.y
		ceno += a.expresion.x
	var expresivo: float = 1.0 if a.expresion.z > 0.0 else _animo(a, "cejas")
	a.cejas = move_toward(a.cejas, cejas * expresivo, dt * .02)
	a.ceno = move_toward(a.ceno, ceno * expresivo, dt * .01)
	if a.cara:
		var q := Vector4(a.cejas, a.ceno, a.abre * .0026, 0)
		if not q.is_equal_approx(a.cara_antes):
			a.cara_antes = q
			a.cara.set_shader_parameter("cejas", q.x)
			a.cara.set_shader_parameter("ceno", q.y)
			a.cara.set_shader_parameter("mandibula", q.z)
	elif a.cejas_nodo:
		a.cejas_nodo.position.y = a.cejas - a.ceno * .5


# Escuchando, cada tanto un asentimiento chico. El hombre no: escucha sin mover nada.
func _asentir(a: Actor, dt: float) -> float:
	if a.escucha < .5 or a.id in impasibles or a.vigila != null:
		a.asiente = -1.0
		return 0.0
	if a.asiente < 0.0:
		a.asiente_espera -= dt
		if a.asiente_espera <= 0.0:
			a.asiente = 0.0
			a.asiente_espera = a.azar.randf_range(2.8, 6.5)
		return 0.0
	a.asiente += dt
	if a.asiente >= .7:
		a.asiente = -1.0
		return 0.0
	return .055 * sin(PI * a.asiente / .7) * a.escucha


# Microsacadas: los ojos nunca están del todo quietos. Los del hombre casi.
func _sacada(a: Actor, dt: float):
	a.sacada_t -= dt
	if a.sacada_t > 0.0:
		return
	var quieto := a.id in impasibles
	a.sacada_t = a.azar.randf_range(1.2, 2.8) if quieto else a.azar.randf_range(.22, .85)
	var r := .0009 if quieto else .0022
	a.sacada = Vector2(a.azar.randf_range(-r, r), a.azar.randf_range(-r, r) * .4)


# Adónde se van los ojos cuando miran a alguien: casi siempre a la cara, a veces a la boca,
# a lo que tiene en la mano o a un costado (más al hablar, como quien busca la palabra).
func _vistazo(a: Actor, dt: float, punto: Vector3) -> Vector3:
	if a.gesto == "sin_senal" and a.celular and a.celular.visible:
		var sigue := smoothstep(.47, .89, a.gesto_t) * (1. - smoothstep(2.5, 2.87, a.gesto_t))
		return punto.lerp(a.celular.global_position, sigue)
	var cada: float = _animo(a, "vistazo")
	if cada <= 0.0 or a.vigila != null or a.reojo > 0.0:
		a.vistazo = ""
		return punto
	if a.vistazo != "":
		a.vistazo_t -= dt
		if a.vistazo_t <= 0.0:
			a.vistazo = ""
			a.vistazo_espera = cada * a.azar.randf_range(.6, 1.4) * (.6 if a.tono == "duda" and a.habla else 1.0)
	else:
		a.vistazo_espera -= dt
		if a.vistazo_espera <= 0.0:
			var r := a.azar.randf()
			if r < .3 and _en_mano() != null:
				a.vistazo = "mano"
			elif r < (.7 if a.habla else .5):
				a.vistazo = "costado"
				if a.parpadeo > .4 and a.azar.randf() < .35:
					a.parpadeo = 0.0
			else:
				a.vistazo = "boca"
			a.vistazo_t = a.azar.randf_range(.35, 1.0) * (1.5 if a.vistazo == "costado" and a.habla else 1.0)
			a.vistazo_lado = -1.0 if a.azar.randf() < .5 else 1.0
	match a.vistazo:
		"boca":
			return punto + Vector3(0, -.08, 0)
		"mano":
			var m = _punto(_en_mano())
			if m != null:
				return m
		"costado":
			var hacia := punto - a.ojos.global_position
			var lado := Vector3(hacia.z, 0, -hacia.x).normalized()
			return punto + lado * .5 * a.vistazo_lado + Vector3(0, .16 if a.habla else -.14, 0)
	return punto


# El párpado baja rápido, se queda un instante y sube más despacio.
func _parpado(t: float, largo: float) -> float:
	if t <= 0.0 or t >= largo:
		return 0.0
	if t < .045:
		return t / .045
	if t < largo - .07:
		return 1.0
	return (largo - t) / .07


func _parpadear(a: Actor, dt: float, vigilando: bool, v: float):
	a.parpadeo -= dt
	var desfase := _raro(a, "desfase")
	var largo := .32 if a.cierre > 0.0 else .145
	if a.parpadeo < -largo - desfase:
		a.cierre = 0.0
		if a.id in impasibles:
			a.parpadeo = a.azar.randf_range(9.0, 16.0) if vigilando else a.azar.randf_range(6.5, 12.0)
			# A veces un parpadeo lento, pesado, que tarda en abrir.
			if a.azar.randf() < .15:
				a.cierre = 1.0
		# De vez en cuando, un parpadeo doble.
		elif a.azar.randf() < .12:
			a.parpadeo = .16
		# Hablando se parpadea más.
		elif v > .5:
			a.parpadeo = a.azar.randf_range(1.6, 3.6)
		else:
			a.parpadeo = a.azar.randf_range(2.4, 5.2)
	var izq := _parpado(-a.parpadeo, largo)
	var der := _parpado(-a.parpadeo - desfase, largo)
	if a.foto:
		var k := [izq, der]
		for i in 2:
			var p: Node3D = a.parpados[i]
			p.visible = k[i] > .02
			if p.visible:
				p.scale.y = k[i]
				p.position.y = .0085 * (1.0 - k[i])
	else:
		a.ojos.scale.y = 1.0 - .87 * izq


# Brazo, codo, muñeca y hombro de cada uno mientras habla.
# Sergio abre la derecha con la palma para arriba (en la izquierda tiene el termo); Mariana con los brazos
# cruzados, frotándose de frío; Rubén con las manos juntas que no se quedan quietas; el camionero suelto,
# una mano colgando y la otra que acompaña despacio. El hombre no mueve los brazos.
func _charla(a: Actor, i: int, t: float, estilo: String, frio: float) -> Array:
	var lado := float(2 * i - 1)
	var g := a.golpe
	match estilo:
		"mostrador":
			# Elvira acompaña los acentos con la muñeca, sin sacar el codo del cuerpo.
			var comenta := g if i == 0 else 0.
			return [
				Vector3(-.41 - .06 * comenta, -.18 * lado, .08 * lado),
				Vector3(-1.06 - .34 * comenta, -.31 * lado, .06 * lado),
				Vector3(.14, .17 * sin(t * 2.2) + .36 * comenta, .09 * lado),
				.008 * comenta
			]
		"mesura":
			# Oscar apoya la izquierda en la cintura y marca lo importante con la otra.
			if i == 0:
				return [Vector3(.18, 0., -.45), Vector3(-1.18, 1.06, .14), Vector3(.1, .2, 0.), 0.]
			return [
				Vector3(-.24, -.21, .19),
				Vector3(-1.28 - .14 * g, -.32, 0.),
				Vector3(.22 + .23 * g, .12 * sin(t * 1.4), .13),
				.009 * g
			]
		"abierta":
			var ola := sin(t * .75)
			if i == 0:
				return [
					Vector3(-.2, 0, lado * .16),
					Vector3(-1.35 + .06 * ola, -lado * .2, -lado * .08),
					Vector3(-.3, 0, 0),
					0.0
				]
			return [
				Vector3(-.45 - .14 * g + .05 * ola, .1 * ola, lado * .38),
				Vector3(-1.35 - .25 * g, -lado * (.45 + .1 * ola), lado * .3),
				Vector3(.35 + .25 * g, 0, 0),
				.012 * g
			]
		"frio":
			var frota := .1 * sin(t * 6.2 + i * PI) * frio
			var suelta := g * a.voz if i == 1 else 0.0
			return [
				Vector3(-.52 - .1 * suelta, -lado * .5 * (1.0 - suelta * .5), lado * .04),
				Vector3(-1.78 + frota + .55 * suelta, 0, -lado * .38 * (1.0 - suelta)),
				Vector3(.08 + .2 * suelta, 0, 0),
				.02
			]
		"nervioso":
			var dedos := .09 * sin(t * 8.3 + i * 2.1)
			return [
				Vector3(-.3 - .06 * g, -lado * .28, lado * .06),
				Vector3(-1.3 + dedos - .2 * g, 0, -lado * .3),
				Vector3(.2 + .2 * sin(t * 5.1 + i), 0, .15 * sin(t * 3.3 + i)),
				.015 + .01 * g
			]
		"suelto":
			if i == 0:
				return []
			var ola := sin(t * .55)
			return [
				Vector3(-.3 - .1 * g + .06 * ola, .05, lado * .32),
				Vector3(-1.0 - .25 * g, -lado * .3, lado * .15),
				Vector3(.18 + .15 * g, 0, 0),
				0.0
			]
	return []
