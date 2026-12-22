extends Node3D
const Copy = preload("res://copy.gd")
const Tramos = preload("res://tramos.gd")
const Fondo = preload("res://fondo.gd")
## Chiquito, el perro negro del afiche de la vidriera: «SE PERDIÓ CHIQUITO · Grande, negro. No muerde.»
## Anda suelto por el playón. Pasea, olfatea, se rasca, se echa bajo la marquesina para no mojarse,
## sigue a Nico cuando sale y, si tiene ganas, le trae una pelota de tenis para que se la tire.
## Nadie dice que es el del afiche: está en la chapita del collar, para quien lo acaricie.
##
## Modelo y animación: piezas de pocos lados, frente local en +Z e izquierda en +X. Las patas se
## resuelven con IK de dos huesos más la caña. Cada pie apoyado queda clavado en el mundo hasta que
## la marcha lo levanta (paso, trote y galope con fases que se funden), así no patina.
##
## USO DESDE LA HISTORIA (episodio.gd tiene a mano `j.perro`):
##   modo("libre")            Por defecto. Pasea, sigue a Nico, propone la pelota y ladra a lo lejos.
##   modo("quieto")           Se queda donde está, echado o sentado, mirando a Nico. Sin pelota.
##   modo("inquieto")         Va y viene con las orejas paradas, mira hacia el último foco y gime o gruñe bajito.
##   modo("oculto")           Igual que esconderse(): detrás de la gomería o al lado de la casita, callado.
##   ir_a(pos)                Camina hasta pos y se queda ahí (pasa a "quieto") hasta que se le cambie el modo.
##   ladrar_hacia(pos,veces)  Se da vuelta hacia pos (se acerca si está a más de 9 m) y ladra; con 0 solo gruñe.
##                            Después vuelve a su modo, y en "libre" se queda alerta un rato.
##   esconderse()             Corre a esconderse y se calla. Corta en seco cualquier ladrido que esté sonando.
##   visible_en_historia      false lo saca de escena: sin cuerpo, sin sonido y sin uso. true lo devuelve.
##   atar(pos,rumbo,pose)     Lejos del playón (la siesta): queda quieto en pos, sin rutina ni grilla, mirando a Nico.
##   disparar(hacia)          Atado o no, sale corriendo en línea recta hasta `hacia` (afuera no hay grilla).
##   devolver(pos)            Lo planta en el playón (por defecto la cucha) y vuelve a "libre".
##
## EN «AHORA NO» (al final del archivo). Afuera del playón no hay grilla: va de punto en punto y frena contra
## lo que no se pasa (el alambrado, un tronco, la tranquerita cerrada).
##   pegado(a)                Martes: no se despega de `a` (la mochila). En el playón, con la grilla. null lo suelta.
##   seguir_rastro(puntos,v)  Olfatea de punto en punto; si Nico queda a más de 9 m, lo espera mirándolo.
##   escarbar(valor)          Escarba donde está, sin parar. No obedece: si lo llaman ladra una vez y sigue.
##   del_collar(valor)        Nico lo lleva agarrado: va pegado a su derecha, a su paso.
##   correr_junto(destino)    Corre al lado de Nico hasta `destino`; ahí vuelve solo a "libre".
##   atado(punto)             Viernes y sábado: enfrente, en lo de doña Irma, con la soga. Ladra con ladrar_hacia.
##   tarea                    "" | "rastro" | "escarbar" | "collar" | "junto" | "atado" (lo que le pidió el día).
##
## Ejemplos para el director:
##   · Llega el hombre: ladrar_hacia(posición del hombre,3) y después modo("inquieto"). Mientras está en la
##     ventanilla, cada tanto ladrar_hacia(su cabeza,0) para que gruña. Que el perro lo note antes que Nico.
##   · 03:12 en adelante: modo("inquieto") cerca del shop; la pelota ya no aparece.
##   · 03:29: ladrar_hacia(la puerta de chapa,6) y, a los dos o tres segundos, esconderse(). Los ladridos se
##     cortan de golpe y no vuelven: ese silencio es la señal. Hasta el amanecer, modo("oculto").
##   · Amanecer: modo("libre"). Si en el final no tiene que estar, visible_en_historia = false.

const CELDA := .5
const ORIGEN := Vector2(-18.0, -17.0)
const COLUMNAS := 72
const FILAS := 54
## Adentro del alambrado y lejos de la ruta.
const BORDE_X := 17.2
const BORDE_Z := Vector2(-16.2, 9.4)
## Atrás del shop, contra la pared del fondo y del lado del depósito: lejos de los autos y del paso a la
## tranquerita. Es el centro de la manta; la casita queda al oeste y el plato, al este.
const CUCHA := Vector3(3.9, 0, 5.95)
const CASITA := Vector3(-1.25, 0, -.2)
## Echado en la manta mira al fondo, con la pared en la espalda.
const RUMBO_CUCHA := .5
## Detrás de la gomería, y entre la pared del fondo y la casita.
const ESCONDITES := [Vector3(-16.9, 0, 7.0), Vector3(1.75, 0, 5.75)]
## Afuera de cada puerta: frente del shop, servicio, baño y gomería.
const PUERTAS := [Vector3(-.73, 0, -5.1), Vector3(9.5, 0, 2.7), Vector3(10.63, 0, -.1), Vector3(-14.34, 0, 2.75)]
const BAJO_TECHO := [Vector3(-6.6, 0, -7.5), Vector3(.2, 0, -12.7), Vector3(-1.3, 0, -7.4), Vector3(1.4, 0, -12.5)]
const RINCONES := [
	Vector3(-12.4, 0, 2.3),
	Vector3(-8.0, 0, 6.0),
	Vector3(-2.0, 0, 7.6),
	Vector3(3.6, 0, 8.4),
	Vector3(10.2, 0, 5.6),
	Vector3(13.6, 0, -2.5),
	Vector3(10.5, 0, -8.5),
	Vector3(-12.5, 0, -10.0),
	Vector3(-14.0, 0, -3.0),
	Vector3(2.5, 0, -15.3),
	Vector3(-4.2, 0, -5.6),
	Vector3(7.6, 0, -4.8),
	Vector3(14.5, 0, 6.5),
	Vector3(-16.4, 0, -14.0),
	Vector3(-9.5, 0, -15.2)
]
const ESPERA_TIRO := 25.0
## El plato abollado, al lado de la manta.
const PLATO := CUCHA + Vector3(.66, 0, .12)
## Voces de Chiquito: variantes, prioridad y espera mínima entre dos del mismo tipo.
## Prioridad 2 (ladridos) suena siempre; 1 se calla lejos de Nico; 0 (lo chico) solo de cerca y si no hay mucho sonando.
const PERRO_VECINO := Vector3(57.5, .62, 23.)
const VOCES := {
	"vecino": [["perro_ladrido_grave0", "perro_ladrido_grave1"], 1, 100.],
	"alerta": [["perro_ladrido0", "perro_ladrido1", "perro_ladrido2", "perro_ladrido3"], 2, .3],
	"amenaza": [["perro_ladrido_grave0", "perro_ladrido_grave1"], 2, .5],
	"juego": [["perro_ladrido_corto", "perro_ladrido_juego0", "perro_ladrido_juego1", "perro_ladrido_juego2"], 2, .9],
	"lejos": [["perro_lejos", "perro_lejos1"], 2, 20.0],
	"grunido": [["perro_grunido", "perro_grunido1"], 1, 1.5],
	"gemido": [["perro_gemido", "perro_gemido1", "perro_gemido2"], 1, 2.0],
	"sacudida": [["perro_sacudida", "perro_sacudida1"], 1, 3.0],
	"contento": [["perro_contento0", "perro_contento1"], 1, 2.5],
	"olfateo": [["perro_olfateo0", "perro_olfateo1"], 0, 1.6],
	"lamida": [["perro_lamida0", "perro_lamida1"], 0, .8],
	"cola": [["perro_cola0", "perro_cola1"], 0, 2.0],
	"agua": [["perro_agua"], 0, 3.0],
	"suspiro": [["perro_suspiro"], 0, 15.0],
	"ronquido": [["perro_ronquido"], 0, 3.0],
	"collar": [["perro_collar"], 0, .25],
	"pata": [["perro_pata0", "perro_pata1", "perro_pata2", "perro_pata3"], 0, .045],
}
## Hasta dónde se oye cada prioridad (desde Nico) y cuántas voces (ladridos, gemidos) pueden sonar juntas.
## Con dos voces sonando, los ruidos chicos se callan.
const OIDO := [8.0, 22.0, INF]
const VOCES_JUNTAS := 3
## Medidas en metros. Cuerpo parado a medio metro, como un perro grande de campo.
const ALTO := .5
const BRAZO := Vector2(.25, .22)
const MUSLO := Vector2(.25, .25)
const CANA_D := .085
const CANA_T := .15
## Con más que esto, en una curva al galope la pata no llega y el pie apoyado patina.
const ALCANCE := .33
const NEGRO := "#1d1d21"
const LOMO := "#24242a"
const PANZA := "#141417"
const HOCICO := "#2e2c2b"
const TRUFA := "#0a0a0b"
const LENGUA := "#b5525b"
const COLLAR := "#6e2a1c"
const CHAPA := "#cdb66d"
## Postura del cuerpo: altura, corrimiento y cabeceo.
const POSES := {
	"parado": Vector3(ALTO, 0, 0),
	"sentado": Vector3(.31, -.05, -.62),
	"echado": Vector3(.30, -.02, -.04),
	"dormido": Vector3(.29, -.02, -.02),
	"reverencia": Vector3(.40, .02, .38),
	"rascar": Vector3(.32, -.05, -.56),
	# El pecho abajo y la grupa arriba, con las dos manos trabajando la tierra.
	"escarbar": Vector3(.39, .03, .42)
}


class Pata:
	var delantera := true
	var lado := 1.0
	var anclaje := Vector3.ZERO
	var neutro := Vector3.ZERO
	var pie := Vector3.ZERO
	var vuela := false
	var t := 0.0
	var dur := .25
	var desde := Vector3.ZERO
	var alto := .06
	var desfase := 0.0
	var huesos: Array[Node3D] = []
	var pata: Node3D
	var local := Vector3.ZERO
	var cana := 0.0
	var pose_desde := Vector3.ZERO
	var cana_desde := 0.0
	var ciclo := -1
	var deriva := 0.0


var j
var g
var raiz := Node3D.new()
var cuerpo := Node3D.new()
var pecho := Node3D.new()
var grupa := Node3D.new()
var cuello := Node3D.new()
var cabeza := Node3D.new()
var mandibula := Node3D.new()
var boca := Node3D.new()
var lengua: MeshInstance3D
var chapita: Node3D
var orejas: Array[Node3D] = []
var puntas: Array[Node3D] = []
var ojos: Array[MeshInstance3D] = []
var cola: Array[Node3D] = []
var patas: Array[Pata] = []
var area: Area3D
var pelota: RigidBody3D
var _camas: Array[StaticBody3D] = []
var _gotas: CPUParticles3D
var _jadeo: AudioStreamPlayer3D
var _mats := {}
var _tubos := {}
var _caja := BoxMesh.new()
var azar := RandomNumberGenerator.new()
## Aparte del de la conducta: variar las voces no cambia lo que hace el perro.
var _azar_voz := RandomNumberGenerator.new()

# Navegación.
var _astar := AStarGrid2D.new()
var _fijas := PackedByteArray()
var _celdas_auto: Array[Vector2i] = []
var _auto_visto := Vector3.INF
var _grilla := false
var _camino: Array[Vector3] = []
var _destino := Vector3.ZERO
var _rapidez := 1.0
var _choques := 0
var _replan := 0.0

# Movimiento y marcha.
var _v := 0.0
var _giro := 0.0
var _rumbo := 0.0
var _vel := Vector3.ZERO
var _vel_med := 0.0
var _fase := 0.0
var _avance := 0.0
var _antes := Vector3.ZERO
var _marcha := [.72, .62, .05, 0.0, 0.0]
var forzados := 0
var aterrizajes := 0
var deriva_max := 0.0

# Postura.
var _pose := "parado"
var _w := 1.0
var _w_dur := .6
var _cuerpo_desde := Vector3(ALTO, 0, 0)
var _cuerpo_actual := Vector3(ALTO, 0, 0)
var _agacha := 0.0
var _hocico := 0.0
var _sacudir := 0.0
var _ladra := 0.0
var _rasca := 0.0
var _tiempo := 0.0

# Cabeza, cola y orejas.
var _resortes := {}
var _mirar = null
var animo := "tranquilo"
var _cola_fase := 0.0
var _cola_amp := .15
var _cola_frec := 1.6
var _cola_alto := -2.2
var _parpadeo := 3.0
var _jadea := 0.0
var _cansancio := 0.0
var _mojado := 0.0
var _feliz := 0.0
var _mastica := false

# Conducta.
var estado := "pasear"
var _modo := "libre"
var _t := 0.0
var _sub := 0
var _espera := 0.0
var _meta := Vector3.ZERO
var _foco = null
var _ladridos := 0
var _alerta := 0.0
## Sólo cuentan las veces que Chiquito se arrima por su cuenta. Cada tiro de Nico
## sigue teniendo devolución, incluso cuando ya se agotaron las invitaciones.
var iniciativas := 0
const MAX_INICIATIVAS := 2
var _ganas := 25.0
var _afuera_t := 0.0
var _en_boca := false
var _sostenida := false
var _quieta := 0.0
var _reponer := -1.0
var _lejano := 90.0
var _en_cerca := false
var _proximo_vecino := 0.0
var _proximo_trueno := 0.0
var _truenos := 0
var _sobresalto := 0.0
## Lo que notó (perro.notar): hacia dónde mira y cuánto le queda.
var _notado := Vector3.ZERO
var _notar_t := 0.0
var _proximo_grunido := 0.0
var _caricias := 0
var _sabe_nombre := false
var _voces: Array[AudioStreamPlayer3D] = []
var _ultima_voz := {}
var _ultima_variante := {}
## Los últimos tipos de voz que sonaron, para las pruebas.
var oidas: Array[String] = []
var _caricia := 0.0
var _frase_t := -99.0
var _ronca := 4.0
var _sed := 30.0
var _a_tomar := false
## La pose con la que se va a echar en la manta, mientras se da vuelta. Vacío: no está por echarse.
var _a_cama := ""
var _techo_antes := true
var _sacudir_pend := false
var _cosas := {}
var ciclos := 0
## Fuera de la grilla del playón (desvio_siesta.gd): no piensa ni busca camino, sólo anda lo que se le pide.
var afuera := false
var visible_en_historia := true:
	set(valor):
		visible_en_historia = valor
		if is_node_ready():
			_mostrar(valor)


func build(juego):
	j = juego
	g = j.g
	azar.seed = 412
	_azar_voz.seed = 1114
	add_child(raiz)
	raiz.name = "Chiquito"
	_modelo()
	_cucha()
	pelota = j.objetos.nuevo(
		"pelota",
		Copy.t("objeto.pelota_tenis"),
		CUCHA + Vector3(.42, 0, .48),
		"pelota",
		Vector3(.033, .066, .033),
		"#c9d94c",
		.058,
		"pelota"
	)
	var rebote := PhysicsMaterial.new()
	rebote.bounce = .62
	rebote.friction = .9
	rebote.rough = true
	pelota.physics_material_override = rebote
	raiz.position = CUCHA
	raiz.rotation.y = RUMBO_CUCHA
	_rumbo = raiz.rotation.y
	_antes = raiz.position
	for p in patas:
		p.pie = raiz.transform * p.neutro
	_poner("echado", .01)
	_cambiar("pasear")
	_espera = 14.0
	_jadeo = j.sonido.bucle("perro_jadeo", cabeza, -60.0, 1.6)
	_jadeo.position = Vector3(0, 0, .2)


# --- Modelo ---


func _mat(color: String, brillo := 0.0) -> StandardMaterial3D:
	var clave := color + str(brillo)
	if not _mats.has(clave):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(color)
		# Pelo mojado: un brillo que agarra la luz de la marquesina.
		m.roughness = .5
		m.metallic_specular = .62
		if brillo > 0.0:
			m.emission_enabled = true
			m.emission = Color(color)
			m.emission_energy_multiplier = brillo
		_mats[clave] = m
	return _mats[clave]


func _bloque(padre: Node3D, pos: Vector3, tam: Vector3, color: String, rot := Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = _caja
	n.material_override = _mat(color)
	n.position = pos
	n.rotation = rot
	n.scale = tam
	padre.add_child(n)
	return n


## Cilindro de pocos lados. Sobre Z la tapa de arriba queda adelante; sobre Y, arriba.
func _tubo(
	padre: Node3D,
	pos: Vector3,
	r1: float,
	r2: float,
	largo: float,
	color: String,
	sobre_z := false,
	achate := Vector2.ONE,
	lados := 6
) -> MeshInstance3D:
	var clave := "%.3f/%.3f/%.3f/%d" % [r1, r2, largo, lados]
	if not _tubos.has(clave):
		var c := CylinderMesh.new()
		c.top_radius = r1
		c.bottom_radius = r2
		c.height = largo
		c.radial_segments = lados
		c.rings = 0
		_tubos[clave] = c
	var n := MeshInstance3D.new()
	n.mesh = _tubos[clave]
	n.material_override = _mat(color)
	n.position = pos
	if sobre_z:
		n.rotation.x = PI / 2
	n.scale = Vector3(achate.x, 1, achate.y)
	padre.add_child(n)
	return n


## Hueso que cuelga de su origen: la tapa ancha arriba y el largo hacia -Y.
func _hueso(padre: Node3D, largo: float, r1: float, r2: float, color: String, achate := Vector2.ONE) -> Node3D:
	var n := Node3D.new()
	padre.add_child(n)
	_tubo(n, Vector3(0, -largo * .5, 0), r1, r2, largo, color, false, achate)
	return n


func _modelo():
	raiz.add_child(cuerpo)
	cuerpo.position = Vector3(0, ALTO, 0)
	cuerpo.add_child(pecho)
	pecho.position = Vector3(0, 0, .1)
	cuerpo.add_child(grupa)
	grupa.position = Vector3(0, 0, -.1)
	# Pecho hondo y cintura recogida.
	_tubo(pecho, Vector3(0, -.015, .05), .135, .15, .42, NEGRO, true, Vector2(1.0, 1.3), 8)
	_bloque(pecho, Vector3(0, -.15, .13), Vector3(.15, .09, .17), PANZA)
	_bloque(pecho, Vector3(0, .1, .0), Vector3(.15, .06, .3), LOMO)
	for lado in [-1.0, 1.0]:
		_bloque(pecho, Vector3(lado * .085, -.02, .14), Vector3(.07, .21, .15), NEGRO, Vector3(-.25, 0, lado * .08))
	_tubo(grupa, Vector3(0, .02, -.1), .105, .13, .34, NEGRO, true, Vector2(1.05, 1.12), 8)
	_bloque(grupa, Vector3(0, -.1, .06), Vector3(.13, .07, .2), PANZA, Vector3(.25, 0, 0))
	_bloque(grupa, Vector3(0, .1, -.12), Vector3(.13, .05, .26), LOMO, Vector3(-.12, 0, 0))
	for lado in [-1.0, 1.0]:
		_bloque(grupa, Vector3(lado * .095, -.04, -.15), Vector3(.07, .22, .21), NEGRO, Vector3(.12, 0, 0))
	# Cuello, collar y chapita.
	pecho.add_child(cuello)
	cuello.position = Vector3(0, .07, .22)
	_tubo(cuello, Vector3(0, 0, .1), .07, .088, .26, NEGRO, true, Vector2(1.0, 1.18), 6)
	_tubo(cuello, Vector3(0, -.005, .05), .095, .095, .035, COLLAR, true, Vector2(1.0, 1.15), 8)
	chapita = Node3D.new()
	cuello.add_child(chapita)
	chapita.position = Vector3(0, -.1, .05)
	var placa: MeshInstance3D = _bloque(chapita, Vector3(0, -.02, 0), Vector3(.03, .034, .005), CHAPA)
	placa.material_override = _mat(CHAPA)
	placa.material_override.metallic = .7
	# Cabeza: cráneo ancho, stop marcado y hocico largo con algo de canas.
	cuello.add_child(cabeza)
	cabeza.position = Vector3(0, 0, .23)
	_bloque(cabeza, Vector3(0, .035, 0), Vector3(.155, .13, .16), NEGRO)
	_bloque(cabeza, Vector3(0, -.03, .03), Vector3(.165, .075, .12), NEGRO)
	_bloque(cabeza, Vector3(0, .085, -.01), Vector3(.12, .035, .13), LOMO)
	_tubo(cabeza, Vector3(0, -.005, .15), .04, .055, .17, HOCICO, true, Vector2(1.05, .95), 6)
	_bloque(cabeza, Vector3(0, .022, .236), Vector3(.05, .038, .03), TRUFA)
	cabeza.add_child(mandibula)
	mandibula.position = Vector3(0, -.045, .075)
	_bloque(mandibula, Vector3(0, -.008, .07), Vector3(.07, .026, .14), HOCICO)
	lengua = _bloque(mandibula, Vector3(0, .004, .085), Vector3(.045, .01, .12), LENGUA)
	lengua.hide()
	mandibula.add_child(boca)
	boca.position = Vector3(0, .022, .13)
	for lado in [-1.0, 1.0]:
		var ojo: MeshInstance3D = _bloque(cabeza, Vector3(lado * .046, .055, .08), Vector3(.026, .02, .01), "#20240f")
		# Brillo de ojo de perro de noche: apenas, sin que parezca un juguete.
		ojo.material_override = _mat("#56632c", .55)
		ojos.append(ojo)
		var oreja := Node3D.new()
		cabeza.add_child(oreja)
		oreja.position = Vector3(lado * .068, .085, -.025)
		_bloque(oreja, Vector3(0, .03, 0), Vector3(.018, .065, .07), NEGRO)
		var punta := Node3D.new()
		oreja.add_child(punta)
		punta.position = Vector3(0, .06, 0)
		_bloque(punta, Vector3(0, .022, .004), Vector3(.016, .05, .058), NEGRO)
		orejas.append(oreja)
		puntas.append(punta)
	# Cola en tres tramos que se siguen con retardo.
	var base: Node3D = grupa
	var pos := Vector3(0, .08, -.26)
	for i in 3:
		var tramo := Node3D.new()
		base.add_child(tramo)
		tramo.position = pos
		var r := .034 - .009 * i
		_tubo(tramo, Vector3(0, .065, 0), r - .005, r, .13, NEGRO)
		cola.append(tramo)
		base = tramo
		pos = Vector3(0, .125, 0)
	# Patas: izquierda delantera, derecha delantera, izquierda trasera, derecha trasera.
	for i in 4:
		var p := Pata.new()
		p.delantera = i < 2
		p.lado = 1.0 if i % 2 == 0 else -1.0
		if p.delantera:
			p.anclaje = Vector3(p.lado * .085, -.07, .16)
			p.neutro = Vector3(p.lado * .095, 0, .27)
			p.huesos = [
				_hueso(raiz, BRAZO.x, .06, .04, NEGRO, Vector2(.85, 1.45)),
				_hueso(raiz, BRAZO.y, .037, .03, NEGRO, Vector2(1.0, 1.15)),
				_hueso(raiz, CANA_D, .029, .026, NEGRO)
			]
		else:
			p.anclaje = Vector3(p.lado * .09, -.02, -.16)
			p.neutro = Vector3(p.lado * .1, 0, -.21)
			p.huesos = [
				_hueso(raiz, MUSLO.x, .088, .048, NEGRO, Vector2(.7, 1.55)),
				_hueso(raiz, MUSLO.y, .045, .032, NEGRO, Vector2(.9, 1.35)),
				_hueso(raiz, CANA_T, .03, .025, NEGRO)
			]
		p.pata = Node3D.new()
		raiz.add_child(p.pata)
		_bloque(p.pata, Vector3(0, .017, .022), Vector3(.062 if p.delantera else .058, .034, .084), PANZA)
		p.local = p.neutro
		p.cana = .08 if p.delantera else .5
		patas.append(p)
	area = g.action(cuerpo, Vector3(0, .02, 0), Vector3(.34, .46, .92), "perro", Copy.t("perro.accion.acariciar_perro"))
	_gotas = CPUParticles3D.new()
	_gotas.emitting = false
	_gotas.one_shot = true
	_gotas.amount = 40
	_gotas.lifetime = .7
	_gotas.explosiveness = .2
	_gotas.direction = Vector3.UP
	_gotas.spread = 80
	_gotas.initial_velocity_min = 1.4
	_gotas.initial_velocity_max = 2.8
	_gotas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_gotas.emission_box_extents = Vector3(.15, .1, .3)
	var gota := BoxMesh.new()
	gota.size = Vector3(.012, .012, .012)
	var agua := StandardMaterial3D.new()
	agua.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	agua.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	agua.albedo_color = Color(.62, .72, .78, .45)
	gota.material = agua
	_gotas.mesh = gota
	cuerpo.add_child(_gotas)


## La casita, un cartón con una manta vieja y un plato abollado, atrás del shop. Alguien le da de comer.
func _cucha():
	var n := Node3D.new()
	add_child(n)
	n.position = CUCHA
	# La manta queda afuera, libre para acostarse y devolver la pelota.
	var refugio := Node3D.new()
	n.add_child(refugio)
	refugio.position = CASITA
	g.box(refugio, Vector3(0, .34, -.46), Vector3(1.08, .68, .06), "#694731")
	g.box(refugio, Vector3(0, .04, 0), Vector3(1.08, .08, .96), "#473226")
	for lado in [-1., 1.]:
		g.box(refugio, Vector3(.51 * lado, .35, 0), Vector3(.06, .7, .96), "#885335")
		g.box(refugio, Vector3(.414 * lado, .35, .45), Vector3(.238, .7, .06), "#975f3d")
		g.box(refugio, Vector3(.3 * lado, .81, 0), Vector3(.68, .066, 1.18), "#525750").rotation.z = -.38 * lado
	for i in 4:
		g.box(refugio, Vector3(0, .695 + .067 * i, .45), Vector3(1.06 - i * .26, .067, .06), "#895133")
	var tope := StaticBody3D.new()
	refugio.add_child(tope)
	tope.position.y = .42
	g.shape(tope, Vector3(1.08, .84, .96))
	_cosas["casita"] = g.action(
		refugio, Vector3(0, .41, .49), Vector3(1., .76, .08), "cucha", Copy.t("perro.accion.cucha_perro")
	)
	g.fundir(refugio)
	g.box(n, Vector3(0, .006, 0), Vector3(.95, .012, .7), "#7a6345")
	g.box(n, Vector3(.05, .022, -.03), Vector3(.78, .022, .56), "#4c3b45").rotation.y = .07
	# El cartón y la manta frenan la pelota. Son de la capa de los objetos: Nico y el perro pasan por arriba.
	for capa in [[Vector3(0, .006, 0), Vector3(.95, .012, .7)], [Vector3(.05, .022, -.03), Vector3(.78, .022, .56)]]:
		var cama := StaticBody3D.new()
		n.add_child(cama)
		_camas.append(cama)
		cama.position = capa[0]
		cama.collision_layer = j.objetos.CAPA
		cama.collision_mask = 0
		g.shape(cama, capa[1])
		# El rayo de la vista también las toca: sin id ni prompt la ayuda decía «null».
		var id: String = "cucha" if _camas.size() == 1 else "manta"
		cama.set_meta("id", id)
		_cosas[id] = cama
	g.box(n, Vector3(-.2, .03, .12), Vector3(.3, .02, .24), "#5b4652", false, 0.0, .4)
	var plato: MeshInstance3D = g.cyl(n, Vector3(PLATO.x - CUCHA.x, .025, PLATO.z - CUCHA.z), .11, .05, "#8d9091", 10)
	plato.rotation.z = .06
	g.cyl(n, Vector3(PLATO.x - CUCHA.x, .045, PLATO.z - CUCHA.z), .085, .012, "#3b3a30", 10)
	_cosas["plato"] = g.action(n, PLATO - CUCHA + Vector3.UP * .05, Vector3(.26, .12, .26), "plato", "")
	_nombrar()


## Los prompts de la cucha y sus cosas: sin nombre hasta que Nico lee la chapita.
func _nombrar():
	var s := _sabe_nombre
	_cosas.cucha.set_meta("prompt", Copy.t("perro.accion.cucha_chiquito") if s else Copy.t("perro.accion.cucha_perro"))
	_cosas.casita.set_meta("prompt", _cosas.cucha.get_meta("prompt"))
	_cosas.manta.set_meta("prompt", Copy.t("perro.accion.manta_chiquito") if s else Copy.t("perro.accion.manta_perro"))
	_cosas.plato.set_meta("prompt", Copy.t("perro.accion.plato_chiquito") if s else Copy.t("perro.accion.plato_perro"))


# --- Grilla de navegación ---


func _armar_grilla():
	_grilla = true
	_astar.region = Rect2i(0, 0, COLUMNAS, FILAS)
	_astar.cell_size = Vector2(CELDA, CELDA)
	_astar.offset = ORIGEN + Vector2(CELDA, CELDA) * .5
	_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_astar.update()
	_fijas.resize(COLUMNAS * FILAS)
	var espacio := get_world_3d().direct_space_state
	var forma := BoxShape3D.new()
	forma.size = Vector3(CELDA + .36, .56, CELDA + .36)
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = forma
	consulta.collision_mask = 1 | 4
	# El auto va y viene: se suma aparte, según dónde esté.
	var fuera: Array[RID] = []
	for pieza in j.playa.coche.get_children():
		if pieza is CollisionObject3D:
			fuera.append(pieza.get_rid())
	# La cucha frena la pelota pero el perro duerme ahí.
	for cama in _camas:
		fuera.append(cama.get_rid())
	consulta.exclude = fuera
	for k in FILAS:
		for i in COLUMNAS:
			var c := _centro(Vector2i(i, k))
			var libre := absf(c.x) <= BORDE_X and c.z >= BORDE_Z.x and c.z <= BORDE_Z.y
			if libre:
				for esquina in [
					Vector3(-.3, 0, -.3), Vector3(.3, 0, -.3), Vector3(-.3, 0, .3), Vector3(.3, 0, .3), Vector3.ZERO
				]:
					if j.interior(c + esquina):
						libre = false
			if libre:
				consulta.transform = Transform3D(Basis.IDENTITY, c + Vector3(0, .36, 0))
				for choque in espacio.intersect_shape(consulta, 6):
					# Los objetos sueltos se mueven; los tachos y el escenario, no.
					if not (choque.collider is RigidBody3D):
						libre = false
						break
			_fijas[k * COLUMNAS + i] = 0 if libre else 1
			_astar.set_point_solid(Vector2i(i, k), not libre)


func _centro(c: Vector2i) -> Vector3:
	return Vector3(ORIGEN.x + (c.x + .5) * CELDA, 0, ORIGEN.y + (c.y + .5) * CELDA)


func _celda(p: Vector3) -> Vector2i:
	return Vector2i(
		clampi(floori((p.x - ORIGEN.x) / CELDA), 0, COLUMNAS - 1),
		clampi(floori((p.z - ORIGEN.y) / CELDA), 0, FILAS - 1)
	)


func libre(p: Vector3) -> bool:
	if absf(p.x) > BORDE_X + .3 or p.z < BORDE_Z.x - .3 or p.z > BORDE_Z.y + .3:
		return false
	return not _astar.is_point_solid(_celda(p))


## La celda libre más cercana dentro de un radio, en celdas.
func _cerca_libre(p: Vector3, radio := 4) -> Vector2i:
	var c := _celda(p)
	if not _astar.is_point_solid(c):
		return c
	var mejor := Vector2i(-1, -1)
	var dist := INF
	for dk in range(-radio, radio + 1):
		for di in range(-radio, radio + 1):
			var o := c + Vector2i(di, dk)
			if not _astar.is_in_boundsv(o) or _astar.is_point_solid(o):
				continue
			var d := _centro(o).distance_squared_to(Vector3(p.x, 0, p.z))
			if d < dist:
				dist = d
				mejor = o
	return mejor


func _recta(a: Vector3, b: Vector3) -> bool:
	var n := ceili(a.distance_to(b) / .2)
	for i in n + 1:
		if _astar.is_point_solid(_celda(a.lerp(b, float(i) / maxf(n, 1)))):
			return false
	return true


## Marca la huella del auto, estacionado o andando. Lo anterior vuelve a su estado fijo.
func _auto(forzar := false):
	var coche: Node3D = j.playa.coche
	var pos: Vector3 = coche.global_position if coche.visible else Vector3.INF
	if not forzar and pos.distance_to(_auto_visto) < .3:
		return
	_auto_visto = pos
	for c in _celdas_auto:
		_astar.set_point_solid(c, _fijas[c.y * COLUMNAS + c.x] == 1)
	_celdas_auto.clear()
	if not coche.visible:
		return
	var base := coche.global_basis.orthonormalized()
	var c0 := _celda(pos)
	for dk in range(-7, 8):
		for di in range(-7, 8):
			var c := c0 + Vector2i(di, dk)
			if not _astar.is_in_boundsv(c):
				continue
			var l := base.inverse() * (_centro(c) - pos)
			if absf(l.x) < 1.3 and absf(l.z) < 2.6:
				_astar.set_point_solid(c, true)
				_celdas_auto.append(c)


# --- Movimiento ---


func _ir(p: Vector3, rapidez: float) -> bool:
	_rapidez = rapidez
	_destino = p
	var a := _cerca_libre(raiz.position, 3)
	var b := _cerca_libre(p, 3)
	if a.x < 0 or b.x < 0:
		return false
	var puntos := _astar.get_id_path(a, b)
	if puntos.is_empty():
		return false
	var crudo: Array[Vector3] = []
	for c in puntos:
		crudo.append(_centro(c))
	var final := Vector3(p.x, 0, p.z) if libre(p) else crudo[-1]
	crudo[-1] = final
	# Tirar del hilo: de cada punto, el más lejano que se ve en línea recta.
	_camino.clear()
	var desde := raiz.position
	var i := 0
	while i < crudo.size():
		var k := crudo.size() - 1
		while k > i and not _recta(desde, crudo[k]):
			k -= 1
		_camino.append(crudo[k])
		desde = crudo[k]
		i = k + 1
	_choques = 0
	return true


func _parar():
	_camino.clear()


func _llego() -> bool:
	return _camino.is_empty()


func _quieto_pose() -> bool:
	return _pose == "parado" and _w >= 1.0


func _andar(dt: float):
	var deseado := _rumbo
	var resto := 0.0
	if not _camino.is_empty():
		if not _quieto_pose():
			_poner("parado", .55)
		while (
			_camino.size() > 1
			and Vector2(_camino[0].x - raiz.position.x, _camino[0].z - raiz.position.z).length() < .35
		):
			_camino.pop_front()
		var hacia := _camino[0] - raiz.position
		hacia.y = 0
		resto = hacia.length()
		for k in range(1, _camino.size()):
			resto += _camino[k].distance_to(_camino[k - 1])
		if hacia.length() > .02:
			deseado = atan2(hacia.x, hacia.z)
		# Ya encima del final pero de costado: no da vueltas alrededor del punto.
		var de_lado := absf(wrapf(deseado - raiz.rotation.y, -PI, PI)) > 1.2
		if (resto < .06 or resto < .3 and de_lado) and _camino.size() == 1:
			_camino.clear()
	elif _mirar_rumbo() != INF and _quieto_pose():
		deseado = _mirar_rumbo()
	var desvio := wrapf(deseado - raiz.rotation.y, -PI, PI)
	# Resorte crítico sobre el rumbo. Corriendo dobla más abierto.
	var w := 7.0
	var tope := clampf(9.0 / maxf(_v, .1), 1.5, 3.6)
	var n := maxi(1, ceili(dt * 90.0))
	var h := dt / n
	for k in n:
		var d := wrapf(deseado - raiz.rotation.y, -PI, PI)
		_giro = clampf(_giro + (w * w * d - 2.0 * w * _giro) * h, -tope, tope)
		if not _quieto_pose():
			_giro = move_toward(_giro, 0.0, h * 20.0)
		raiz.rotation.y = wrapf(raiz.rotation.y + _giro * h, -PI, PI)
	_rumbo = raiz.rotation.y
	var meta := 0.0
	if not _camino.is_empty() and _quieto_pose():
		var encare := clampf((1.4 - absf(desvio)) / .8, 0.0, 1.0)
		meta = _rapidez * lerpf(.12, 1.0, encare)
		var freno := 3.2 if _rapidez < 3.0 else 6.5
		meta = minf(meta, sqrt(2.0 * freno * resto) + .1)
	var acel := 2.6 if meta < 2.5 else 6.0
	if meta < _v:
		acel = 4.0 if _v < 3.0 else 7.0
	_v = move_toward(_v, meta, acel * dt)
	var adelante := Vector3(sin(raiz.rotation.y), 0, cos(raiz.rotation.y))
	# Algo que no estaba en la grilla (una puerta abierta, el auto): frena y busca otra vuelta.
	if _v > .05:
		var espacio := get_world_3d().direct_space_state
		var desde := raiz.position + Vector3.UP * .3 + adelante * .4
		var rayo := PhysicsRayQueryParameters3D.create(desde, desde + adelante * (.25 + _v * .22), 1)
		var choque := espacio.intersect_ray(rayo)
		if not choque.is_empty():
			_v = 0.0
			_choques += 1
			if afuera or _choques > 3 or not _ir(_destino, _rapidez):
				_camino.clear()
		elif afuera:
			# Afuera va en línea recta y puede arrimarse de costado a un alambrado o a un tronco: el rayo de
			# arriba nace cuarenta centímetros adelante y no lo ve. Este sale del cuerpo y cubre el paso.
			var pie := raiz.position + Vector3.UP * .3
			var paso_corto := PhysicsRayQueryParameters3D.create(pie, pie + adelante * (.46 + _v * dt), 1)
			if not espacio.intersect_ray(paso_corto).is_empty():
				_v = 0.0
				_choques += 1
				_camino.clear()
	raiz.position += adelante * _v * dt
	# Nico no lo atraviesa: el perro le hace lugar.
	var nico: Vector3 = j.nico.global_position
	var lejos := Vector2(raiz.position.x - nico.x, raiz.position.z - nico.z)
	if lejos.length() < .62 and lejos.length() > .001 and not j.interior(nico):
		var empuje := lejos.normalized() * (.62 - lejos.length()) * minf(dt * 4.0, 1.0)
		var nueva := raiz.position + Vector3(empuje.x, 0, empuje.y)
		if libre(nueva):
			raiz.position = nueva
	raiz.position.y = 0.0
	var paso := raiz.position - _antes
	_antes = raiz.position
	_avance = paso.length()
	_vel = _vel.lerp(paso / maxf(dt, .001), minf(dt * 10.0, 1.0))
	_vel_med = _vel.length()


func _mirar_rumbo() -> float:
	var p = _punto(_mirar)
	if p == null:
		return INF
	var d: Vector3 = p - raiz.position
	if Vector2(d.x, d.z).length() < .3:
		return INF
	var ang := atan2(d.x, d.z)
	# Gira el cuerpo solo si la cabeza no alcanza.
	# Para levantar la pelota sí la encara: la boca tiene que quedarle encima.
	if absf(wrapf(ang - raiz.rotation.y, -PI, PI)) < (.3 if estado == "levantar" else 1.25):
		return INF
	return ang


func _punto(objetivo):
	if objetivo is Node3D:
		if not is_instance_valid(objetivo):
			return null
		if objetivo == j.nico:
			return j.nico.cam.global_position
		return objetivo.global_position
	if objetivo is Vector3:
		return objetivo
	return null


# --- Postura y marcha ---


func _poner(pose: String, dur := .6):
	if pose == _pose:
		return
	# Se echa a dormir con un suspiro por la nariz.
	if pose in ["echado", "dormido"] and _pose in ["parado", "sentado"] and _grilla:
		_voz("suspiro", cabeza.global_position)
	_pose = pose
	_w = 0.0
	_w_dur = dur
	_cuerpo_desde = _cuerpo_actual
	for p in patas:
		p.pose_desde = p.local
		p.cana_desde = p.cana
		p.vuela = false
		if pose == "parado":
			p.pie = raiz.global_transform * p.neutro
	if pose != "parado":
		_camino.clear()


func _pie_pose(p: Pata, pose: String) -> Vector3:
	match pose:
		"sentado", "rascar":
			if pose == "rascar" and not p.delantera and p.lado < 0:
				var r := _tiempo * TAU * 4.6
				return Vector3(-.11, .2 + .035 * sin(r), .1 + .045 * cos(r))
			return Vector3(p.lado * .085, 0, .23) if p.delantera else Vector3(p.lado * .12, 0, -.07)
		"echado", "dormido":
			return Vector3(p.lado * .08, 0, .42) if p.delantera else Vector3(p.lado * .14, 0, -.06)
		"reverencia":
			return Vector3(p.lado * .09, 0, .5) if p.delantera else Vector3(p.lado * .1, 0, -.2)
		"escarbar":
			if p.delantera:
				# Las manos rascan de a una, hacia atrás, y vuelven por el aire.
				var r := _tiempo * TAU * 3.1 + (0.0 if p.lado < 0 else PI)
				return Vector3(p.lado * .08, .05 * maxf(0.0, sin(r)), .44 + .1 * cos(r))
			return Vector3(p.lado * .13, 0, -.2)
	return p.neutro


func _cana_pose(p: Pata, pose: String) -> float:
	match pose:
		"sentado", "rascar":
			if pose == "rascar" and not p.delantera and p.lado < 0:
				return .25
			return .1 if p.delantera else 1.42
		"echado", "dormido":
			return -1.45 if p.delantera else 1.47
		"reverencia":
			return -1.4 if p.delantera else .5
		"escarbar":
			return -1.1 if p.delantera else .5
	return .08 if p.delantera else .5


## Largo del ciclo, fracción de apoyo, desfases y alto del paso según la rapidez.
func _calcular_marcha(v: float):
	var trote := smoothstep(1.15, 1.7, v)
	var galope := smoothstep(3.0, 3.8, v)
	var largo := lerpf(lerpf(.42 + .3 * v, .5 + .28 * v, trote), .75 + .29 * v, galope)
	var apoyo := lerpf(lerpf(.62, .45, trote), .24, galope)
	var paso := [.25, .75, 0.0, .5]
	var trot := [.5, 1.0, 0.0, .5]
	var gal := [.55, .65, 0.0, .12]
	for i in 4:
		patas[i].desfase = lerpf(lerpf(paso[i], trot[i], trote), gal[i], galope)
	_marcha = [largo, apoyo, lerpf(lerpf(.055, .075, trote), .12, galope), trote, galope]


func _levantar(p: Pata, dur: float):
	p.vuela = true
	p.t = 0.0
	p.dur = dur
	p.desde = p.pie
	p.alto = _marcha[2] * (1.0 if p.delantera else .8) if _vel_med > .1 else .045


func _aterrizaje(p: Pata, resto: float) -> Vector3:
	if _vel_med <= .1:
		return raiz.global_transform * p.neutro
	var rumbo := raiz.rotation.y + _giro * resto
	var base := Basis(Vector3.UP, rumbo)
	var futuro := raiz.position + _vel * resto
	var dir := base.inverse() * _vel
	dir.y = 0
	var adelanto: Vector3 = dir.normalized() * _marcha[1] * _marcha[0] * .5 if dir.length() > .01 else Vector3.ZERO
	return futuro + base * (p.neutro + adelanto)


func _patas(dt: float):
	_calcular_marcha(_vel_med)
	var largo: float = _marcha[0]
	var apoyo: float = _marcha[1]
	var gira := absf(_giro) > .35
	if _quieto_pose():
		if _vel_med > .1:
			_fase += _avance / largo
			# Cada pata vuela una vez por ciclo, en su ventana. Si se atrasó, sale tarde y vuela más corto.
			for p in patas:
				var f := _fase + p.desfase
				var ciclo := floori(f)
				var resto := 1.0 - (f - ciclo)
				if not p.vuela and resto <= 1.0 - apoyo and p.ciclo != ciclo:
					p.ciclo = ciclo
					_levantar(p, clampf(resto * largo / _vel_med, .07, .4))
		else:
			# Reacomodo en el lugar: de a una pata, o dos en diagonal.
			var volando: Array[int] = []
			for i in 4:
				if patas[i].vuela:
					volando.append(i)
			if volando.size() < 2:
				var mejor := -1
				var peor := .045 if not gira else .03
				for i in 4:
					var p := patas[i]
					if p.vuela:
						continue
					if volando.size() == 1 and i != 3 - volando[0]:
						continue
					var fuera := raiz.global_transform.affine_inverse() * p.pie - p.neutro
					fuera.y = 0
					if fuera.length() > peor:
						peor = fuera.length()
						mejor = i
				if mejor >= 0:
					_levantar(patas[mejor], .24)
		for p in patas:
			if p.vuela:
				continue
			var fuera := raiz.global_transform.affine_inverse() * p.pie - p.neutro
			if fuera.length() > ALCANCE:
				forzados += 1
				# Paso de emergencia: aterriza al final de su ciclo y vuelve a entrar en fase.
				var f := _fase + p.desfase
				p.ciclo = floori(f)
				_levantar(p, clampf((ceilf(f) - f) * largo / maxf(_vel_med, .3), .14, .45) if _vel_med > .1 else .16)
	var inversa := raiz.global_transform.affine_inverse()
	var e := smoothstep(0.0, 1.0, _w)
	for p in patas:
		var en_mundo := p.pie
		var cana := _cana_pose(p, "parado")
		if p.vuela:
			p.t += dt
			var s := minf(p.t / p.dur, 1.0)
			var meta := _aterrizaje(p, maxf(p.dur - p.t, 0.0))
			var avance := s * s * (3.0 - 2.0 * s)
			en_mundo = p.desde.lerp(meta, avance)
			en_mundo.y = sin(PI * pow(s, .8)) * p.alto
			cana += sin(PI * s) * (.95 if p.delantera else .35) * clampf(p.alto / .06, .4, 1.2)
			if s >= 1.0:
				p.vuela = false
				p.pie = Vector3(meta.x, 0, meta.z)
				en_mundo = p.pie
				_pisar(p)
		var gait_local := inversa * en_mundo
		if _pose == "parado":
			p.local = p.pose_desde.lerp(gait_local, e) if _w < 1.0 else gait_local
			p.cana = lerpf(p.cana_desde, cana, e) if _w < 1.0 else cana
		else:
			var meta := _pie_pose(p, _pose)
			p.local = p.pose_desde.lerp(meta, e)
			p.cana = lerpf(p.cana_desde, _cana_pose(p, _pose), e)
		if _w < 1.0 and p.pose_desde.distance_to(p.local) > .0 and _pose not in ["rascar", "escarbar"]:
			p.local.y += (
				sin(PI * e)
				* minf(p.pose_desde.distance_to(_pie_pose(p, _pose) if _pose != "parado" else gait_local) * .25, .05)
			)
		if _visto:
			_resolver(p)


## Lleva la pata al pie: caña fija desde el suelo y dos huesos hasta el hombro o la cadera.
func _resolver(p: Pata):
	var marco := cuerpo.transform * (pecho.transform if p.delantera else grupa.transform)
	var hombro := marco * p.anclaje
	var pie := p.local
	var cana_dir := Vector3(0, cos(p.cana), sin(p.cana)) if p.delantera else Vector3(0, cos(p.cana), -sin(p.cana))
	var cana_largo := CANA_D if p.delantera else CANA_T
	var punta := pie + Vector3.UP * .018
	var muneca := punta + cana_dir * cana_largo
	var largos := BRAZO if p.delantera else MUSLO
	var polo := Vector3(0, -.25, -1.0) if p.delantera else Vector3(0, -.1, 1.0)
	if _pose == "rascar" and not p.delantera and p.lado < 0:
		polo = Vector3(0, .4, 1.0)
	var codo := _rodilla(hombro, muneca, largos.x, largos.y, polo)
	var fin := codo + (muneca - codo).normalized() * largos.y
	_orientar(p.huesos[0], hombro, codo)
	_orientar(p.huesos[1], codo, fin)
	var abajo := fin + (punta - fin).normalized() * cana_largo
	_orientar(p.huesos[2], fin, abajo)
	# La almohadilla queda plana en el piso y se dobla en el vuelo.
	var dobla := maxf(0.0, p.cana - (.08 if p.delantera else .5)) * (1.0 if p.delantera else .6)
	p.pata.transform = Transform3D(Basis(Vector3.RIGHT, dobla * .9), abajo - Vector3.UP * .018)
	p.deriva = muneca.distance_to(fin)


func _rodilla(a: Vector3, b: Vector3, l1: float, l2: float, polo: Vector3) -> Vector3:
	var d := b - a
	var largo := clampf(d.length(), absf(l1 - l2) + .002, l1 + l2 - .0005)
	var dir := d.normalized() if d.length() > .0001 else Vector3.DOWN
	var cos_a := clampf((l1 * l1 + largo * largo - l2 * l2) / (2.0 * l1 * largo), -1.0, 1.0)
	var lateral := polo - dir * polo.dot(dir)
	if lateral.length() < .001:
		lateral = Vector3.FORWARD
	return a + dir * l1 * cos_a + lateral.normalized() * l1 * sqrt(1.0 - cos_a * cos_a)


func _orientar(n: Node3D, a: Vector3, b: Vector3):
	var y := (a - b).normalized()
	var x := Vector3.RIGHT - y * y.dot(Vector3.RIGHT)
	if x.length() < .01:
		x = Vector3.FORWARD
	x = x.normalized()
	n.transform = Transform3D(Basis(x, y, x.cross(y)), a)


func _pisar(p: Pata):
	aterrizajes += 1
	if not visible_en_historia or _modo == "oculto" and estado == "oculto":
		return
	if j.nico.global_position.distance_to(p.pie) < 9.0 and azar.randf() < .8:
		_voz("pata", p.pie)


func _cuerpo(dt: float):
	_tiempo += dt
	_w = minf(1.0, _w + dt / _w_dur)
	var e := smoothstep(0.0, 1.0, _w)
	var meta: Vector3 = POSES.get(_pose, POSES.parado)
	_cuerpo_actual = _cuerpo_desde.lerp(meta, e)
	var trote: float = _marcha[3]
	var galope: float = _marcha[4]
	var anda := clampf(_vel_med / .3, 0.0, 1.0) * (1.0 if _pose == "parado" else 0.0)
	var f := _fase * TAU
	var bote := anda * lerpf(lerpf(.008 * cos(2.0 * f), .016 * cos(2.0 * f + .6), trote), .035 * sin(f), galope)
	var cabeceo := anda * galope * .09 * sin(f + 1.2)
	var flexion := anda * galope * .13 * sin(f)
	var rolido := anda * (1.0 - galope) * .022 * sin(f) * (1.0 - trote * .6)
	rolido += -_giro * _vel_med * .025
	# Al olfatear o agarrar algo baja el pecho.
	var bajar := _agacha * (1.0 if _pose == "parado" else 0.0)
	var respira := sin(_tiempo * (2.1 if _jadea < .3 else 19.0)) * (.004 if _jadea < .3 else .006)
	var sacude := 0.0
	if _sacudir > 0.0:
		_sacudir = maxf(0.0, _sacudir - dt)
		sacude = sin(_sacudir * 44.0) * .38 * smoothstep(0.0, .25, _sacudir) * smoothstep(1.1, .8, _sacudir)
	var ladra := 0.0
	if _ladra > 0.0:
		_ladra = maxf(0.0, _ladra - dt)
		ladra = sin(clampf(1.0 - _ladra / .32, 0.0, 1.0) * PI)
	# Al galope va más agachado: las manos llegan más lejos.
	cuerpo.position = Vector3(
		0, _cuerpo_actual.x + bote - bajar * .07 - ladra * .012 - anda * galope * .045, _cuerpo_actual.y - ladra * .02
	)
	cuerpo.rotation = Vector3(_cuerpo_actual.z + cabeceo + bajar * .16, 0, rolido + sacude)
	if _pose == "rascar":
		cuerpo.rotation.z += .12
	pecho.rotation.x = flexion
	grupa.rotation.x = -flexion
	pecho.scale = Vector3(1, 1.0 + respira * 2.0, 1)


func _resorte(clave: String, meta: Vector3, dt: float, frecuencia: float, amortigua: float) -> Vector3:
	var r = _resortes.get(clave)
	if r == null:
		_resortes[clave] = [meta, Vector3.ZERO]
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


func _cabeza(dt: float):
	var galope: float = _marcha[4]
	var anda := clampf(_vel_med / 1.5, 0.0, 1.0)
	# Ángulos del cuello respecto del pecho y cabeceo total de la cabeza respecto del mundo.
	var cuello_x := lerpf(lerpf(-.72, -.45, anda), -.3, galope)
	var cabeza_total := .12
	match _pose:
		"sentado", "rascar":
			cuello_x = -1.05
		"echado":
			cuello_x = -.8
		"dormido":
			cuello_x = .05
			cabeza_total = .55
		"reverencia":
			cuello_x = -.35
			cabeza_total = -.1
	var yaw := 0.0
	var mira = _punto(_mirar)
	if mira != null and _hocico < .5:
		var local: Vector3 = pecho.global_transform.affine_inverse() * mira
		var dir: Vector3 = local - Vector3(0, .25, .35)
		yaw = clampf(atan2(dir.x, dir.z), -1.5, 1.5)
		var elev := atan2(dir.y, Vector2(dir.x, dir.z).length())
		cabeza_total = clampf(-elev + .1, -.75, 1.0)
	# Nariz al piso.
	cuello_x = lerpf(cuello_x, .8, _hocico)
	cabeza_total = lerpf(cabeza_total, 1.3, _hocico)
	if _hocico > .3 and _agacha < .5:
		cabeza_total += sin(_tiempo * 23.0) * .035 * _hocico
	if _ladra > 0.0:
		var golpe := sin(clampf(1.0 - _ladra / .32, 0.0, 1.0) * PI)
		cuello_x -= golpe * .18
		cabeza_total -= golpe * .22
	if _sobresalto > 0.:
		var susto := smoothstep(.0, 1.25, _sobresalto)
		cuello_x += susto * .38
		cabeza_total += susto * .26
	# La caricia: levanta el hocico hacia la mano y entorna los ojos.
	var mimo := 0.0
	if _caricia > 0.0:
		_caricia = maxf(0.0, _caricia - dt)
		mimo = sin(clampf(1.0 - _caricia / 1.4, 0.0, 1.0) * PI)
		cabeza_total -= mimo * .3
		cuello_x -= mimo * .12
	if _pose == "rascar":
		cabeza_total += .1
	var heredado := cuerpo.rotation.x + pecho.rotation.x
	var suave := _resorte("cabeza", Vector3(cuello_x, yaw, cabeza_total), dt, 2.4 if galope < .5 else 4.0, 1.0)
	cuello.rotation = Vector3(suave.x, suave.y * .45, 0)
	var torcer := 0.0
	if _pose == "rascar":
		torcer = -.35
	if _sacudir > 0.0:
		torcer = -sin(_sacudir * 44.0) * .5 * smoothstep(0.0, .25, _sacudir)
	# Se frota contra la mano: la cabeza se ladea de un lado al otro.
	torcer += mimo * .28 * sin(_tiempo * 7.0)
	cabeza.rotation = Vector3(suave.z - heredado - suave.x, suave.y * .55, torcer)
	# Mandíbula: jadeo, ladrido, pelota en la boca o masticando.
	var abre := 0.0
	if _jadea > .3:
		abre = .22 + .06 * sin(_tiempo * 19.0)
	if _en_boca:
		abre = .2
	if _mastica:
		abre = .14 + .12 * maxf(0.0, sin(_tiempo * 7.0))
	if _ladra > 0.0:
		abre = maxf(abre, .5 * sin(clampf(1.0 - _ladra / .32, 0.0, 1.0) * PI))
	if estado == "ladrar" and _ladridos <= 0 and _t > .2:
		abre = maxf(abre, .08)
	mandibula.rotation.x = move_toward(mandibula.rotation.x, abre, dt * 9.0)
	lengua.visible = _jadea > .3 and not _en_boca
	chapita.rotation.x = (
		-cuello.rotation.x - heredado + _resorte("chapa", Vector3(_vel_med * .15, 0, 0), dt, 1.6, .25).x
	)
	# Parpadeo.
	_parpadeo -= dt
	var cerrado := _parpadeo < .12 or _pose == "dormido" or _rasca > 0.0 or _caricia > .3
	if _parpadeo < 0.0:
		_parpadeo = azar.randf_range(2.5, 6.5)
	for ojo in ojos:
		ojo.scale.y = .004 if cerrado else .02


## Orejas a medio caer: x las echa atrás, y las abre hacia abajo y z dobla la punta.
func _orejas(dt: float):
	var meta := Vector3(-.15, 2.1, .35)
	match animo:
		"alerta":
			meta = Vector3(.05, .55, .65)
		"alegre":
			meta = Vector3(-.35, 1.75, .3)
		"miedo":
			meta = Vector3(-.75, 2.35, .15)
	if _vel_med > 3.0:
		meta = Vector3(-.95, 1.85, .2)
	elif _vel_med > .5:
		meta.y -= .15
	if _caricia > 0.0:
		meta = meta.lerp(Vector3(-.6, 2.2, .2), minf(1.0, _caricia * 2.0))
	if _sobresalto > 0.:
		meta = meta.lerp(Vector3(-1.12, 2.55, .15), minf(1., _sobresalto * 1.5))
	# La cabeza que se mueve y el galope las sacuden.
	var giro: Vector3 = _resortes.get("cabeza", [Vector3.ZERO, Vector3.ZERO])[1]
	meta.y += giro.z * .3
	if _vel_med > 3.0:
		meta.y += .25 * sin(_fase * TAU)
	for i in 2:
		var lado := 1.0 if i == 0 else -1.0
		var m := meta
		if _sacudir > 0.0:
			m.y += sin(_sacudir * 44.0 + i) * .9
		var r := _resorte("oreja" + str(i), m, dt, 3.4, .32)
		orejas[i].rotation = Vector3(r.x, 0, -lado * r.y)
		puntas[i].rotation = Vector3(0, 0, -lado * r.z)


func _cola(dt: float):
	var alto := -2.25
	var amp := .16
	var frec := 1.6
	match animo:
		"alegre":
			alto = -.85
			amp = .62
			frec = 5.2
		"alerta":
			alto = -.6
			amp = .05
			frec = 8.0
		"miedo":
			alto = -2.95
			amp = .02
			frec = 3.0
	if _feliz > 0.0:
		_feliz = maxf(0.0, _feliz - dt)
		alto = -.95
		amp = .75
		frec = 6.0
	if _pose == "dormido":
		amp *= .2
	if _vel_med > 2.5 and animo != "miedo":
		alto = lerpf(alto, -1.45, .7)
		amp *= .35
	if _sobresalto > 0.:
		alto = -2.95
		amp = .02
	_cola_alto = move_toward(_cola_alto, alto, dt * 3.0)
	_cola_amp = move_toward(_cola_amp, amp, dt * 1.6)
	_cola_frec = move_toward(_cola_frec, frec, dt * 5.0)
	_cola_fase += _cola_frec * TAU * dt
	var rizo := .22 if animo == "alegre" else (.06 if animo == "miedo" else .12)
	for i in 3:
		var tramo := cola[i]
		var golpe := sin(_cola_fase - i * .9) * _cola_amp * (1.0 if i == 0 else .7)
		if i == 0:
			tramo.rotation = Vector3(_cola_alto + grupa.rotation.x * .5, golpe, 0)
		else:
			tramo.rotation = Vector3(rizo * (1.0 if _cola_alto > -1.6 else -.6), golpe, 0)


# --- Conducta ---


func _cambiar(nuevo: String):
	estado = nuevo
	_t = 0.0
	_sub = 0
	_espera = 0.0
	_hocico = 0.0
	_agacha = 0.0
	_mastica = false if nuevo != "echado_pelota" else _mastica


func _nico_afuera() -> bool:
	return not j.interior(j.nico.global_position)


func _dist_nico() -> float:
	var n: Vector3 = j.nico.global_position
	return Vector2(n.x - raiz.position.x, n.z - raiz.position.z).length()


func _plano(p: Vector3) -> Vector3:
	return Vector3(p.x, 0, p.z)


## Un punto libre al azar, cerca o lejos.
func _al_azar(radio: float) -> Vector3:
	for i in 20:
		var p := raiz.position + Vector3(azar.randf_range(-radio, radio), 0, azar.randf_range(-radio, radio))
		if libre(p) and p.distance_to(raiz.position) > 1.5:
			return p
	return raiz.position


func _bajo_techo(p: Vector3) -> bool:
	return absf(p.x) < 7.6 and p.z > -13.1 and p.z < -6.9


## Le deja el paso libre a quien llega, también antes de que empiece la charla.
func _hay_visita() -> bool:
	if j.vecinos and j.vecinos.llega_pasajero():
		return true
	var h = j.historia
	if not h.activo:
		return false
	# Sergio en la caja no es una visita. El elenco mantiene el estado ocupado desde la llegada del cliente
	# hasta que se va.
	return j.desvio.activo and j.desvio.elenco != null and j.desvio.elenco.estado != ""


func _pensar(dt: float):
	_t += dt
	_ganas -= dt
	_afuera_t = _afuera_t + dt if _nico_afuera() else 0.0
	var techo := _bajo_techo(raiz.position)
	if not techo and _pose == "parado":
		_mojado = minf(_mojado + dt, 60.0)
	# Entra bajo la marquesina empapado: en cuanto frena, se sacude ahí mismo.
	if techo and not _techo_antes and _mojado > 20.0:
		_sacudir_pend = true
	if not techo or estado not in ["pasear", "seguir"]:
		_sacudir_pend = false
	_techo_antes = techo
	if _sacudir_pend and _llego() and _v < .05 and _quieto_pose() and _sacudir <= 0.0:
		_sacudir_pend = false
		_sacudirse()
	_sed -= dt
	if _alerta > 0.0:
		_alerta -= dt
	var descanso: bool = j.nico.sentado or j.nico.velocidad_bici > 0 or (_modo == "libre" and _hay_visita())
	_vigilar_pelota(dt, descanso)
	if _reponer >= 0.0:
		_reponer_pelota(dt)
	_auto()
	# Un auto andando cerca: se corre, pase lo que pase.
	if (
		j.playa.moviendo
		and estado not in ["huir", "oculto"]
		and raiz.position.distance_to(_plano(j.playa.coche.global_position)) < 6.0
	):
		_soltar_boca(false)
		var lejos := _plano(raiz.position - j.playa.coche.global_position).normalized()
		_cambiar("huir")
		_meta = _cerca_destino(raiz.position + lejos * 6.5)
		_ir(_meta, 3.4)
	animo = "tranquilo"
	if _alerta > 0.0 or _modo == "inquieto":
		animo = "alerta"
	if _modo == "oculto":
		animo = "miedo"
	# Una visita corta incluso una entrega en curso. Los avisos de la historia y
	# la maniobra para esquivar un auto conservan la prioridad.
	if descanso and _modo == "libre" and estado not in ["ladrar", "huir", "descansar"]:
		_cambiar("descansar")
		_mirar = null
		_parar()
		if raiz.position.distance_to(CUCHA) > .5:
			# Desde el playón hay que dar la vuelta al edificio: lejos, va al trote.
			_ir(CUCHA, 1.6 if raiz.position.distance_to(CUCHA) < 6.0 else 2.4)
	match estado:
		"descansar":
			_descansar(descanso)
		"pasear":
			_pasear(dt)
		"seguir":
			_seguir(dt)
		"a_pelota":
			_a_pelota(dt)
		"levantar":
			_levantar_pelota(dt)
		"traer":
			_traer(dt)
		"ofrecer":
			_ofrecer(dt)
		"espera_tiro":
			_espera_tiro(dt)
		"perseguir":
			_perseguir(dt)
		"echado_pelota":
			_echado_pelota(dt)
		"puerta":
			_puerta(dt)
		"rendido":
			_rendido(dt)
		"huir":
			if _llego() or _t > 8.0:
				_volver()
		"ladrar":
			_ladrar(dt)
		"quieto":
			_quieto(dt)
		"inquieto":
			_inquieto(dt)
		"oculto":
			_oculto(dt)
		"pegado":
			_pegado_paso(dt)
	if estado in ["a_pelota", "levantar", "traer", "ofrecer", "espera_tiro", "perseguir"]:
		animo = "alegre"


func _cerca_destino(p: Vector3) -> Vector3:
	var c := _cerca_libre(p, 6)
	return _centro(c) if c.x >= 0 else raiz.position


## Vuelve a lo que corresponde según el modo.
func _volver():
	match _modo:
		"quieto":
			_cambiar("quieto")
		"inquieto":
			_cambiar("inquieto")
		"oculto":
			_cambiar("oculto")
			_ir_escondite()
		"pegado":
			_cambiar("pegado")
		_:
			_cambiar("pasear")


func _descansar(descanso: bool):
	_afuera_t = 0.0
	_ganas = maxf(_ganas, 25.0)
	# Si ya la traía, se la lleva a la cucha y la deja ahí sin empujarla hacia Nico.
	if not _llego():
		return
	_soltar_boca(false)
	if not descanso:
		_volver()
	elif _v < .05:
		_echarse_en_cucha("echado", .8)


## Se da vuelta hacia el fondo y recién ahí se echa: ni la nariz contra la pared ni el cuerpo en la casita.
## Verdadero cuando ya se echó.
func _echarse_en_cucha(pose: String, dur: float) -> bool:
	if _pose == pose:
		return true
	_mirar = CUCHA + Vector3(sin(RUMBO_CUCHA) * 6.0, .4, cos(RUMBO_CUCHA) * 6.0)
	if _pose == "parado" and (not _quieto_pose() or _mirar_rumbo() != INF or absf(_giro) > .1):
		return false
	_poner(pose, dur)
	return true


func _pasear(dt: float):
	var puede_acercarse: bool = iniciativas < MAX_INICIATIVAS and _ganas <= 0.0 and j.ui.modo == "" and j.lectura == ""
	if puede_acercarse and _quiere_jugar():
		iniciativas += 1
		_ganas = 100.0
		_cambiar("a_pelota")
		return
	# Nico afuera y cerca: a veces se le pega un rato.
	if (
		puede_acercarse
		and _sub == 0
		and _nico_afuera()
		and _afuera_t > 6.0
		and _dist_nico() < 14.0
		and _t > 1.0
		and azar.randf() < dt * .05
	):
		iniciativas += 1
		_ganas = 100.0
		_cambiar("seguir")
		_espera = azar.randf_range(7.0, 12.0)
		return
	match _sub:
		0:
			# Descansa lo que le quedaba y elige adónde ir.
			_espera -= dt
			if _espera > 0.0:
				_mirar_nico_si_cerca()
				return
			_hocico = 0.0
			_a_cama = ""
			var r := azar.randf()
			_a_tomar = _sed <= 0.0 and r < .4 and _alcanzable_punto(PLATO)
			if _a_tomar:
				_meta = PLATO + (PLATO - CUCHA).normalized() * .55
			elif r < .1:
				_meta = CUCHA
			elif r < .3:
				_meta = BAJO_TECHO[azar.randi_range(0, BAJO_TECHO.size() - 1)]
			elif r < .75:
				_meta = RINCONES[azar.randi_range(0, RINCONES.size() - 1)]
			else:
				_meta = _al_azar(6.0)
			if _meta != CUCHA:
				_meta = _cerca_destino(_meta + Vector3(azar.randf_range(-.6, .6), 0, azar.randf_range(-.6, .6)))
			if _ir(_meta, azar.randf_range(.9, 1.25) if azar.randf() < .8 else 2.1):
				_sub = 1
				_mirar = null
				# A veces va con la nariz al piso.
				_hocico = 1.0 if azar.randf() < .25 else 0.0
			else:
				_espera = 1.0
		1:
			if _sacudir > 0.0 or _sacudir_pend and _llego():
				return
			if _hocico > 0.0 and _v > .1:
				_rapidez = .75
				if _azar_voz.randf() < dt * .6:
					_voz("olfateo", cabeza.global_position)
			if _llego():
				_hocico = 0.0
				_sub = 2
				_t = 0.0
				_actividad()
		2:
			if _a_cama != "" and _echarse_en_cucha(_a_cama, 1.0):
				_a_cama = ""
			_espera -= dt
			if _rasca > 0.0:
				_rasca -= dt
				if int(_rasca * 4.0) != int((_rasca + dt) * 4.0):
					_voz("collar", cabeza.global_position)
				if _rasca <= 0.0:
					_poner("sentado", .5)
			if _espera <= 0.0:
				_hocico = 0.0
				_sub = 0
				_espera = azar.randf_range(.5, 3.0)
				if _pose != "parado":
					_poner("parado", .7)


## Lo que hace al llegar a un lugar.
func _actividad():
	var techo := _bajo_techo(raiz.position)
	var r := azar.randf()
	if _a_tomar and _plano(raiz.position).distance_to(PLATO) < 1.2:
		_a_tomar = false
		_tomar_agua()
		return
	# En su manta se echa siempre, llueva o no.
	if _plano(raiz.position).distance_to(CUCHA) < .5:
		_a_cama = "echado" if azar.randf() < .6 else "dormido"
		_espera = azar.randf_range(20.0, 50.0)
		return
	if techo and _mojado > 20.0 and r < .75:
		_sacudirse()
		_espera = 1.6
		return
	if techo and r < .55:
		_poner("echado" if azar.randf() < .6 else "dormido", 1.0)
		_espera = azar.randf_range(20.0, 50.0)
		_mirar_nico_si_cerca()
		return
	if r < .4:
		_hocico = 1.0
		_espera = azar.randf_range(2.5, 5.5)
		_voz("olfateo", cabeza.global_position)
	elif r < .72:
		_poner("sentado", .6)
		_espera = azar.randf_range(4.0, 10.0)
		_mirar_nico_si_cerca()
	elif r < .86:
		_poner("rascar", .55)
		_rasca = azar.randf_range(1.8, 2.8)
		_espera = _rasca + 1.4
	else:
		_espera = azar.randf_range(1.5, 3.5)
		_mirar = raiz.position + Vector3(azar.randf_range(-6, 6), .4, azar.randf_range(-6, 6))


func _mirar_nico_si_cerca():
	if _nico_afuera() and _dist_nico() < 10.0:
		_mirar = j.nico
	elif _mirar is Node3D and _mirar == j.nico:
		_mirar = null


func _sacudirse():
	_parar()
	_poner("parado", .4)
	_sacudir = 1.1
	_mojado = 0.0
	_gotas.restart()
	_gotas.emitting = true
	_voz("sacudida", raiz.position + Vector3.UP * .5)


## Lengüetazos en el plato: la nariz abajo y el agua que suena.
func _tomar_agua():
	_mirar = PLATO
	_hocico = 1.0
	_agacha = 1.0
	_espera = 2.8
	_sed = azar.randf_range(120.0, 240.0)
	_voz("agua", PLATO + Vector3.UP * .05)


func _seguir(dt: float):
	_espera -= dt
	if _sacudir > 0.0:
		return
	if not _nico_afuera() or _espera <= 0.0 or _dist_nico() > 18.0:
		_cambiar("pasear")
		_espera = azar.randf_range(2.0, 6.0)
		return
	_mirar = j.nico
	# Detrás de Nico y un poco al costado: no se le cruza en la mira.
	var adelante: Vector3 = -j.nico.global_basis.z
	adelante.y = 0
	var costado: Vector3 = adelante.cross(Vector3.UP).normalized() * (.6 if int(_t / 9.0) % 2 == 0 else -.6)
	var lugar: Vector3 = _plano(j.nico.global_position) - adelante.normalized() * 1.9 + costado
	if lugar.distance_to(_meta) > 1.3 or (_llego() and raiz.position.distance_to(lugar) > 1.2):
		_meta = _cerca_destino(lugar)
		_ir(_meta, 2.0 if raiz.position.distance_to(_meta) > 4.0 else 1.1)
	if _llego() and _quieto_pose() and _t > 2.0 and _pose == "parado" and azar.randf() < dt * .2:
		_poner("sentado", .6)


# --- Pelota ---


func _quiere_jugar() -> bool:
	if _modo != "libre" or _ganas > 0.0 or not _nico_afuera() or _afuera_t < 6.0:
		return false
	if j.ui.modo != "" or _dist_nico() > 14.0:
		return false
	if j.objetos.mano == pelota or _en_boca:
		return false
	return _alcanzable(pelota.global_position) == "si"


## Bajo techo de un local, en el piso o arriba de un mueble: ahí la pelota no se mueve sola.
func _en_local(p: Vector3) -> bool:
	return p.y > -.5 and p.y < 3.3 and j.interior(p)


## "si", "adentro" (en un local) o "no" (techo, ruta, fuera del alambrado o encerrada).
func _alcanzable(p: Vector3) -> String:
	if p.y > .45 or p.y < -.5:
		return "no"
	if j.interior(p):
		return "adentro"
	if absf(p.x) > BORDE_X + .4 or p.z < BORDE_Z.x - .4 or p.z > BORDE_Z.y + .4:
		return "no"
	var c := _cerca_libre(p, 2)
	if c.x < 0:
		return "no"
	if _centro(c).distance_to(_plano(p)) > .85:
		return "no"
	var a := _cerca_libre(raiz.position, 3)
	if a.x < 0:
		return "no"
	if _astar.get_id_path(a, c).is_empty():
		return "no"
	return "si"


func _vigilar_pelota(dt: float, descanso: bool):
	var en_mano: bool = j.objetos.mano == pelota
	if _en_boca and (en_mano or not pelota.freeze):
		_en_boca = false
		_mastica = false
	if not descanso:
		if _sostenida and not en_mano and not _en_boca:
			if pelota.linear_velocity.length() > 1.5:
				_al_tirar()
			else:
				_al_dejar()
		elif en_mano and not _sostenida:
			_al_agarrar()
	_sostenida = en_mano
	var quieta_antes := _quieta
	if not en_mano and not _en_boca and (pelota.freeze or pelota.linear_velocity.length() < .25):
		_quieta += dt
	else:
		_quieta = 0.0
	# Tirada o dejada donde no llega sin que estuviera jugando: también vuelve a la cucha.
	if (
		quieta_antes < 2.0
		and _quieta >= 2.0
		and _reponer < 0.0
		and not _jugando()
		and _alcanzable(pelota.global_position) == "no"
		and not _en_local(pelota.global_position)
	):
		_reponer = azar.randf_range(35.0, 50.0)


func _jugando() -> bool:
	return (
		estado
		in [
			"a_pelota", "levantar", "traer", "ofrecer", "espera_tiro", "perseguir", "echado_pelota", "puerta", "rendido"
		]
	)


func _al_agarrar():
	if _modo != "libre" or estado in ["ladrar", "huir"]:
		return
	if _jugando() or (_nico_afuera() and _dist_nico() < 16.0):
		_cambiar("espera_tiro")


func _al_tirar():
	if _modo != "libre" or estado in ["ladrar", "huir"]:
		return
	if _jugando() or _dist_nico() < 20.0:
		_cambiar("perseguir")
		if _azar_voz.randf() < .6:
			_voz("juego", cabeza.global_position)


func _al_dejar():
	if _modo != "libre" or estado in ["ladrar", "huir"]:
		return
	if _jugando():
		_cambiar("echado_pelota")


func _tomar():
	_en_boca = true
	pelota.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	pelota.freeze = true
	pelota.collision_mask = 0
	pelota.global_position = boca.global_position


func _soltar_boca(hacia_nico: bool):
	if not _en_boca:
		return
	_en_boca = false
	_mastica = false
	pelota.freeze = false
	pelota.collision_mask = 1 | 4
	pelota.sleeping = false
	var v := Vector3.ZERO
	if hacia_nico:
		v = _plano(j.nico.global_position - raiz.position).normalized() * .45
	pelota.linear_velocity = v + Vector3.DOWN * .2
	pelota.angular_velocity = Vector3.ZERO


## Fuera del alambrado y en la ruta no hay piso físico: la pelota queda apoyada en el asfalto o el pasto.
func _varar_pelota():
	if _en_boca or j.objetos.mano == pelota or pelota.freeze:
		return
	var q := pelota.global_position
	if q.y < .0 and (absf(q.x) > 17.95 or q.z < -17.95 or q.z > 9.95):
		pelota.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
		pelota.freeze = true
		pelota.global_position = Vector3(q.x, .0, q.z)
		pelota.linear_velocity = Vector3.ZERO
		_quieta = 1.0


func _boca_en_pelota():
	if _en_boca:
		pelota.global_position = boca.global_position
		pelota.global_basis = boca.global_basis


## Llega con la boca justo encima de la pelota.
func _arrimarse(p: Vector3, rapidez: float, cada: float) -> float:
	var d := _plano(p) - raiz.position
	var lejos := d.length()
	_replan -= get_physics_process_delta_time()
	if _replan <= 0.0 or (_llego() and lejos > .75):
		_replan = cada
		var llegada := _plano(p) - d.normalized() * .5 if lejos > .6 else raiz.position
		if lejos > .6 and not _ir(llegada, rapidez):
			_ir(_plano(p), rapidez)
	return lejos


func _a_pelota(dt: float):
	_mirar = pelota
	var donde := _alcanzable(pelota.global_position)
	if donde != "si":
		_cambiar("puerta" if donde == "adentro" else "rendido")
		return
	var lejos := _arrimarse(pelota.global_position, 2.2 if _dist_a_pelota() > 5.0 else 1.3, .6)
	if lejos < .72 and _llego():
		_cambiar("levantar")
		_sub = 1


func _dist_a_pelota() -> float:
	return _plano(pelota.global_position).distance_to(raiz.position)


func _levantar_pelota(dt: float):
	# _sub 1: llevarla a Nico; 2: quedársela.
	_mirar = pelota
	var d := _plano(pelota.global_position) - raiz.position
	if d.length() > .95 or _quieta < .05 and pelota.linear_velocity.length() > .6:
		_cambiar("perseguir")
		return
	if not _quieto_pose():
		return
	var desvio := wrapf(atan2(d.x, d.z) - raiz.rotation.y, -PI, PI)
	# Con la pelota entre las patas no hay hacia dónde girar: la levanta así.
	if absf(desvio) > .4 and _t < 1.2 and _mirar_rumbo() != INF:
		_t = minf(_t, .05)
		return
	_hocico = minf(1.0, _t / .3)
	_agacha = _hocico
	if _t > .42 and not _en_boca:
		_tomar()
		_voz("collar", cabeza.global_position)
	if _t > .8:
		_hocico = 0.0
		_agacha = 0.0
		if _modo != "libre":
			_volver()
		elif _nico_afuera():
			_cambiar("traer")
		else:
			_cambiar("puerta")


func _traer(dt: float):
	_mirar = j.nico
	if not _en_boca:
		_cambiar("a_pelota")
		return
	if not _nico_afuera():
		_cambiar("puerta")
		return
	var nico := _plano(j.nico.global_position)
	var lejos := _dist_nico()
	_replan -= dt
	if _replan <= 0.0 or _llego():
		_replan = .6
		var desde := raiz.position - nico
		if desde.length() < .1:
			desde = Vector3.FORWARD
		_meta = _cerca_destino(nico + desde.normalized() * .95)
		_ir(_meta, 3.6 if lejos > 9.0 else (2.2 if lejos > 3.0 else 1.2))
	if lejos < 1.3 and _quieto_pose():
		_parar()
		_cambiar("ofrecer")


func _ofrecer(dt: float):
	_mirar = j.nico if _sub < 2 else pelota
	if _sub == 0:
		_hocico = clampf((_t - .25) / .3, 0.0, .6)
		if _t > .55:
			_soltar_boca(true)
			_hocico = 0.0
			_sub = 1
			ciclos += 1
	elif _sub == 1:
		if _t > .9:
			_poner("reverencia", .35)
			if j.ui.modo == "":
				_voz("juego", cabeza.global_position)
			_feliz = 2.0
			_sub = 2
	elif _sub == 2:
		if _t > 2.2:
			_poner("sentado", .5)
			_sub = 3
	# La deja una vez. Que ruede sola no equivale a que Nico la haya tirado.
	if _sub >= 1 and (_t > ESPERA_TIRO or (not _nico_afuera() and _t > 6.0)):
		_cambiar("echado_pelota")


func _espera_tiro(dt: float):
	_mirar = pelota
	if j.objetos.mano != pelota:
		_cambiar("a_pelota")
		return
	if not _nico_afuera():
		_cambiar("puerta")
		return
	var nico := _plano(j.nico.global_position)
	var lejos := _dist_nico()
	if (lejos > 2.8 or lejos < .9) and _t > .3 and (_llego() or _replan <= 0.0):
		_replan = .8
		var desde := raiz.position - nico
		if desde.length() < .1:
			desde = Vector3.FORWARD
		_meta = _cerca_destino(nico + desde.normalized() * 1.6)
		_ir(_meta, 2.0 if lejos > 5.0 else 1.1)
	_replan -= dt
	if _llego() and _quieto_pose():
		if _t < ESPERA_TIRO:
			_poner("sentado", .5)
			# Un «buf» cada tanto, para que se la tire.
			_espera -= dt
			if _espera <= 0.0:
				_espera = azar.randf_range(5.0, 9.0)
				if _t > 2.0 and j.ui.modo == "":
					_voz("juego", cabeza.global_position)
					_ladra = .26
		else:
			_poner("echado", .9)
	elif _llego() and _pose != "parado" and _t >= ESPERA_TIRO:
		_poner("echado", .9)


func _perseguir(dt: float):
	_mirar = pelota
	if _en_boca:
		_cambiar("traer")
		return
	if j.objetos.mano == pelota:
		_cambiar("espera_tiro")
		return
	var p := pelota.global_position
	if _quieta > .35:
		var donde := _alcanzable(p)
		if donde == "adentro":
			_cambiar("puerta")
			return
		if donde == "no":
			_cambiar("rendido")
			return
	if _t > 25.0:
		_cambiar("rendido")
		return
	# Apunta adonde va a caer, no adonde está.
	var adelanto := pelota.linear_velocity * .35
	adelanto.y = 0
	var meta := _plano(p) + adelanto
	var lejos := _arrimarse(meta, 6.0 if _dist_a_pelota() > 3.0 else 2.4, .25)
	if _dist_a_pelota() < .8 and pelota.linear_velocity.length() < 1.2 and p.y < .3:
		_parar()
		_cambiar("levantar")
		_sub = 1
	if lejos > .0:
		_cansancio = minf(_cansancio + dt * .12, 1.0)


func _echado_pelota(dt: float):
	_mirar = pelota if not _en_boca else j.nico
	if _sub == 0:
		if _en_boca:
			_parar()
			_poner("echado", .9)
			_mastica = true
			_sub = 2
			_espera = azar.randf_range(40.0, 90.0)
			return
		# Recién soltada todavía cae: se evalúa cuando queda quieta.
		if _quieta < .3:
			return
		var p := _plano(pelota.global_position)
		if _alcanzable(pelota.global_position) != "si":
			_sub = 2
			_espera = azar.randf_range(20.0, 40.0)
			return
		var lado := raiz.position - p
		if lado.length() < .1:
			lado = Vector3.RIGHT
		var cerca := p + lado.normalized() * .55
		if raiz.position.distance_to(cerca) > .35:
			if _llego():
				_ir(cerca, 1.1)
			return
		_parar()
		_sub = 1
	if _sub == 1 and _llego():
		_poner("echado", .9)
		_sub = 2
		_espera = azar.randf_range(40.0, 90.0)
	if _sub == 2:
		_espera -= dt
		if _t > 10.0 and _pose == "echado" and not _mastica and azar.randf() < dt * .05:
			_poner("dormido", 1.2)
		if _espera <= 0.0:
			_soltar_boca(false)
			_ganas = azar.randf_range(60.0, 120.0)
			_cambiar("pasear")
			_espera = .5


func _puerta(dt: float):
	_mirar = pelota if j.objetos.mano != pelota else j.nico
	if j.objetos.mano == pelota and _nico_afuera():
		_cambiar("espera_tiro")
		return
	if j.objetos.mano != pelota and not _en_boca and _alcanzable(pelota.global_position) == "si":
		_cambiar("a_pelota")
		return
	if _en_boca and _nico_afuera():
		_cambiar("traer")
		return
	if _sub == 0:
		var cerca: Vector3 = PUERTAS[0]
		var ref: Vector3 = pelota.global_position if j.objetos.mano != pelota else j.nico.global_position
		for p in PUERTAS:
			if p.distance_to(ref) < cerca.distance_to(ref):
				cerca = p
		_meta = _cerca_destino(cerca)
		_ir(_meta, 1.3)
		_sub = 1
	elif _sub == 1 and _llego():
		_poner("sentado", .6)
		_sub = 2
		_espera = azar.randf_range(3.0, 6.0)
	elif _sub == 2:
		_espera -= dt
		if _espera <= 0.0:
			_espera = azar.randf_range(8.0, 14.0)
			_voz("gemido", cabeza.global_position)
	if _t > 90.0:
		_soltar_boca(false)
		if j.objetos.mano != pelota:
			_reponer = 30.0
		_ganas = 40.0
		_cambiar("pasear")


func _rendido(dt: float):
	_mirar = pelota
	if _alcanzable(pelota.global_position) == "si" and _quieta > .2:
		_cambiar("a_pelota")
		return
	if _sub == 0:
		_meta = _cerca_destino(
			Vector3(
				clampf(pelota.global_position.x, -BORDE_X, BORDE_X),
				0,
				clampf(pelota.global_position.z, BORDE_Z.x, BORDE_Z.y)
			)
		)
		_ir(_meta, 1.6)
		_sub = 1
	elif _sub == 1 and (_llego() or _t > 12.0):
		_parar()
		_sub = 2
		_t = 0.0
	elif _sub == 2:
		animo = "miedo"
		if _t > .6 and _espera == 0.0:
			_espera = 1.0
			_voz("gemido", cabeza.global_position)
		if _t > 2.8 and _espera == 1.0:
			_espera = 2.0
			_poner("sentado", .6)
		if _t > 3.4 and _espera == 2.0:
			_espera = 3.0
			_voz("gemido", cabeza.global_position)
		if _t > 6.5:
			_reponer = azar.randf_range(35.0, 50.0)
			_ganas = _reponer + azar.randf_range(10.0, 30.0)
			_cambiar("pasear")
			_espera = 1.0


## La pelota perdida vuelve a la cucha cuando nadie mira.
func _reponer_pelota(dt: float):
	_reponer -= dt
	if _reponer > 0.0:
		return
	if j.objetos.mano == pelota or _en_boca:
		_reponer = -1.0
		return
	if _alcanzable(pelota.global_position) == "si" or _en_local(pelota.global_position):
		_reponer = -1.0
		return
	# Ni la cucha ni la pelota a la vista de Nico: si no, se vería desaparecer.
	if (
		_cucha_a_la_vista()
		or j.nico.global_position.distance_to(pelota.global_position) < 7.0
		or a_la_vista(pelota.global_position)
	):
		_reponer = 5.0
		return
	pelota.freeze = false
	pelota.global_position = CUCHA + Vector3(.4, .06, .45)
	pelota.linear_velocity = Vector3.ZERO
	pelota.angular_velocity = Vector3.ZERO
	pelota.sleeping = false
	_reponer = -1.0


## Desde el salón y el depósito la pared del fondo, que no tiene ventanas, la tapa por más cerca que esté.
func _cucha_a_la_vista() -> bool:
	var n: Vector3 = j.nico.global_position
	if j.interior(n) and n.x < 8.55 and n.x > -5.0 and n.z < 5.0:
		return false
	return n.distance_to(CUCHA) < 7.0 or a_la_vista(CUCHA)


func a_la_vista(p: Vector3) -> bool:
	var cam: Camera3D = j.nico.cam
	return cam.global_position.distance_to(p) < 25.0 and not cam.is_position_behind(p) and cam.is_position_in_frustum(p)


# --- Modos de la historia ---


func modo(nombre: String):
	if nombre not in ["libre", "quieto", "inquieto", "oculto"]:
		push_warning("Modo de perro desconocido: " + nombre)
		return
	if not afuera:
		_soltar_tarea()
	var estaba := _modo
	_modo = nombre
	if nombre != "libre":
		_soltar_boca(false)
	if estaba == "oculto" and nombre == "libre":
		_voz("gemido", cabeza.global_position)
	if estaba == "libre" and nombre == "inquieto":
		_voz("grunido", cabeza.global_position)
	match nombre:
		"libre":
			_cambiar("pasear")
		"quieto":
			_parar()
			_cambiar("quieto")
		"inquieto":
			_cambiar("inquieto")
		"oculto":
			esconderse()


func esconderse():
	_modo = "oculto"
	_soltar_boca(false)
	_callar()
	_cambiar("oculto")
	_ir_escondite()


func _ir_escondite():
	var mejor: Vector3 = ESCONDITES[0]
	for p in ESCONDITES:
		if (
			_alcanzable_punto(p)
			and (not _alcanzable_punto(mejor) or p.distance_to(raiz.position) < mejor.distance_to(raiz.position) * .6)
		):
			mejor = p
	_meta = _cerca_destino(mejor)
	_ir(_meta, 3.2)


func _alcanzable_punto(p: Vector3) -> bool:
	var a := _cerca_libre(raiz.position, 3)
	var b := _cerca_libre(p, 3)
	return a.x >= 0 and b.x >= 0 and not _astar.get_id_path(a, b).is_empty()


func ir_a(pos: Vector3):
	_soltar_boca(false)
	_modo = "quieto"
	_cambiar("quieto")
	_meta = _cerca_destino(pos)
	_ir(_meta, 1.3 if raiz.position.distance_to(pos) < 8.0 else 2.4)
	_sub = 1


## Lejos del playón, quieto donde lo encontraron (enganchado o escondido). Mira a Nico.
func atar(pos: Vector3, rumbo: float, pose := "sentado"):
	afuera = true
	visible_en_historia = true
	_modo = "quieto"
	_soltar_boca(false)
	_callar()
	_plantar(pos, rumbo)
	_cambiar("quieto")
	_poner(pose, .01)
	_mirar = j.nico


## Sale disparando en línea recta: afuera no hay grilla, así que el camino es un solo tramo.
func disparar(hacia: Vector3):
	afuera = true
	_mirar = null
	_camino.clear()
	_camino.append(Vector3(hacia.x, 0, hacia.z))
	_destino = _camino[0]
	_rapidez = 5.0
	_choques = 0
	_voz("contento", cabeza.global_position)


## De vuelta en el playón, como si hubiera venido solo.
func devolver(pos := CUCHA):
	_soltar_tarea()
	afuera = false
	_plantar(pos, RUMBO_CUCHA if pos == CUCHA else 2.3)
	visible_en_historia = true
	modo("libre")


func corriendo() -> bool:
	return not _camino.is_empty()


func _plantar(pos: Vector3, rumbo: float):
	_camino.clear()
	_v = 0.0
	_giro = 0.0
	_vel = Vector3.ZERO
	_vel_med = 0.0
	raiz.position = Vector3(pos.x, 0, pos.z)
	raiz.rotation.y = rumbo
	_rumbo = rumbo
	_antes = raiz.position
	for p in patas:
		p.pie = raiz.transform * p.neutro


func ladrar_hacia(pos: Vector3, veces: int):
	if not visible_en_historia:
		return
	_soltar_boca(false)
	_foco = pos
	_ladridos = maxi(veces, 0)
	_cambiar("ladrar")
	# Afuera del playón no hay grilla: ladra desde donde está (atado, enfrente).
	if _grilla and not afuera:
		_acercarse_al_foco()


## Algo que Chiquito nota antes que Nico (animales.gd): mira hacia `pos` con las orejas paradas un rato.
## Con `presencia` (alguien que no se ve) además gruñe bajito. No ladra, no camina, no cambia el modo ni suelta
## lo que lleva: los ladridos son de la historia (ladrar_hacia). Devuelve si lo notó.
func notar(pos: Vector3, presencia := false) -> bool:
	if not visible_en_historia or _modo == "oculto" or _en_boca or _caricia > 0.0 or estado == "ladrar":
		return false
	if raiz.position.distance_to(_plano(pos)) > 40.0:
		return false
	_notado = pos
	_notar_t = 5.0 if presencia else 3.0
	_alerta = maxf(_alerta, _notar_t)
	if presencia and _tiempo >= _proximo_grunido:
		_proximo_grunido = _tiempo + 20.0
		_voz("grunido", cabeza.global_position)
	return true


func _acercarse_al_foco():
	var destino := _plano(_foco)
	if destino.distance_to(raiz.position) > 9.0:
		_meta = _cerca_destino(destino + (raiz.position - destino).normalized() * 6.0)
		_ir(_meta, 2.6)


func _ladrar(dt: float):
	animo = "alerta"
	_mirar = _foco
	if not _llego():
		return
	if _sub == 0:
		if _pose != "parado":
			_poner("parado", .45)
		_sub = 1
		_espera = .45
		return
	_espera -= dt
	if _sub == 1 and _quieto_pose():
		_agacha = .25
		if _espera > 0.0:
			return
		if _ladridos > 0:
			_ladridos -= 1
			_ladra = .32
			# Al hombre, y desde las 03:12, ladra grave y mostrando los dientes.
			_voz("amenaza" if _modo == "inquieto" else "alerta", cabeza.global_position)
			_espera = azar.randf_range(.5, .85)
		else:
			_sub = 2
			_t = 0.0
			_voz("grunido", cabeza.global_position)
	elif _sub == 2:
		_agacha = .4
		if _t > 2.0:
			_agacha = 0.0
			_alerta = 15.0
			_volver()


func _quieto(dt: float):
	if _sub == 1:
		if not _llego():
			return
		_sub = 0
	_mirar_nico_si_cerca()
	if _llego() and _quieto_pose() and _t > 1.0:
		_poner("echado" if _dist_nico() > 4.0 else "sentado", .8)


func _inquieto(dt: float):
	_espera -= dt
	if _foco != null and _t > 1.0 and azar.randf() < dt * .3:
		_mirar = _foco
	if _llego() and _espera <= 0.0:
		_meta = _cerca_destino(raiz.position + Vector3(azar.randf_range(-3, 3), 0, azar.randf_range(-3, 3)))
		_ir(_meta, 1.2)
		_espera = azar.randf_range(3.0, 7.0)
		_mirar = null
		if azar.randf() < .5:
			_voz("gemido" if azar.randf() < .6 else "grunido", cabeza.global_position)


func _oculto(dt: float):
	if _llego() and _quieto_pose() and _t > .5:
		_poner("echado", 1.0)
		_mirar = j.nico if _dist_nico() < 6.0 else _foco
	elif _llego() and _pose == "echado" and _t > 30.0 and _foco == null:
		_mirar = null


func _callar():
	for v in _voces:
		if is_instance_valid(v):
			# stop() no emite finished: sin esto la fuente queda colgada del audio para siempre.
			v.stop()
			v.queue_free()
	_voces.clear()
	_jadea = 0.0


func _mostrar(valor: bool):
	raiz.visible = valor
	area.collision_layer = 2 if valor else 0
	if not valor:
		_soltar_boca(false)
		_callar()
		_parar()


# --- Sonido y ambiente ---


func _sonar(id: String, pos: Vector3) -> AudioStreamPlayer3D:
	if not visible_en_historia or _modo == "oculto":
		return null
	var voz: AudioStreamPlayer3D = j.sonido.play_fx(id, pos)
	if voz:
		_voces.append(voz)
		if _voces.size() > 8:
			_voces.pop_front()
	return voz


## Una voz del perro: elige variante sin repetir, varía tono y volumen, respeta la espera del tipo
## y deja afuera lo chico si Nico está lejos o ya suenan muchas.
func _voz(tipo: String, pos: Vector3) -> AudioStreamPlayer3D:
	var v: Array = VOCES[tipo]
	var prioridad: int = v[1]
	if _tiempo - float(_ultima_voz.get(tipo, -99.0)) < float(v[2]):
		return null
	if j.nico.global_position.distance_to(pos) > OIDO[prioridad]:
		return null
	if prioridad < 2:
		var sonando := 0
		for x in _voces:
			if is_instance_valid(x) and x.playing and int(x.get_meta("prioridad", 0)) > 0:
				sonando += 1
		if sonando >= VOCES_JUNTAS - (1 if prioridad == 0 else 0):
			return null
	var ids: Array = v[0]
	var k := _azar_voz.randi_range(0, ids.size() - 1)
	if ids.size() > 1 and k == _ultima_variante.get(tipo, -1):
		k = (k + 1) % ids.size()
	var voz := _sonar(ids[k], pos)
	if voz == null:
		return null
	_ultima_voz[tipo] = _tiempo
	_ultima_variante[tipo] = k
	voz.set_meta("prioridad", prioridad)
	voz.pitch_scale = _azar_voz.randf_range(.93, 1.07)
	voz.volume_db -= _azar_voz.randf_range(0.0, 2.5)
	voz.max_db = voz.volume_db
	oidas.append(tipo)
	if oidas.size() > 64:
		oidas.pop_front()
	return voz


## No se encolan reacciones: un trueno durante una charla no se reproduce al cerrarla.
## Estos gestos no cambian el destino, el modo, ni lo que Chiquito lleva en la boca.
func _entorno(dt: float):
	_sobresalto = maxf(0., _sobresalto - dt)
	var sono: bool = j.clima.truenos > _truenos
	_truenos = j.clima.truenos
	var en_bici: bool = j.paseo.bici.montado
	if not en_bici and not sono:
		_en_cerca = false
		return
	var libre: bool = _modo == "libre" and not j.pausa and j.ui.modo == "" and j.lectura == ""
	var fase: String = j.desvio.fase if j.desvio.activo else ""
	# De día ladra el perro del vecino; con la tormenta encima, el trueno lo asusta. Lo dice el aspecto de
	# luz del tramo; fuera de la campaña valen las dos cosas.
	var de_dia := true
	var tormenta := true
	if Tramos.existe(fase):
		de_dia = Tramos.rasgo(fase, "luz") in ["tarde", "atardecer"]
		tormenta = Tramos.rasgo(fase, "luz") == "tormenta"
	if en_bici:
		# Detrás del alambre de la derecha, en la recta al pueblo. Histéresis para no
		# dispararlo dos veces si Nico frena o gira justo en el borde de la zona.
		var distancia: float = j.nico.global_position.distance_squared_to(PERRO_VECINO)
		if distancia > 256.:
			_en_cerca = false
		elif not _en_cerca and distancia <= 100. and j.nico.velocity.length_squared() > 2.25:
			_en_cerca = true
			if libre and de_dia and _tiempo >= _proximo_vecino:
				_proximo_vecino = _tiempo + 100.
				_lejano = maxf(_lejano, 24.)
				var voz := _voz("vecino", PERRO_VECINO)
				if voz:
					voz.pitch_scale *= .83
					voz.volume_db -= 4.
					voz.max_db = voz.volume_db
		return
	_en_cerca = false
	if not libre or not tormenta or _tiempo < _proximo_trueno:
		return
	if _dist_nico() > 14. or _caricia > 0. or _en_boca or estado not in ["pasear", "seguir", "quieto", "descansar"]:
		return
	_proximo_trueno = _tiempo + 52.
	_sobresalto = 1.25
	_lejano = maxf(_lejano, 12.)
	_voz("gemido", cabeza.global_position)


func _ambiente(dt: float):
	_cansancio = maxf(0.0, _cansancio - dt * (.03 if _vel_med > 2.0 else .06))
	if _vel_med > 3.0:
		_cansancio = minf(_cansancio + dt * .05, 1.0)
	_jadea = move_toward(_jadea, 1.0 if _cansancio > .25 and _modo != "oculto" else 0.0, dt * .8)
	if _jadeo:
		var db := linear_to_db(maxf(_jadea, .0001)) - 19.0
		_jadeo.volume_db = db
		if _jadea > .05 and not _jadeo.playing and visible_en_historia:
			_jadeo.play()
		elif _jadea <= .05 and _jadeo.playing:
			_jadeo.stop()
	# De vez en cuando ladra a la ruta, o le contesta a otro perro del campo.
	_lejano -= dt
	if _lejano <= 0.0:
		_lejano = azar.randf_range(80.0, 170.0)
		if _modo == "libre" and estado in ["pasear", "seguir", "quieto"]:
			var campo := Vector3(azar.randf_range(-40, 40), 1, azar.randf_range(-60, -35))
			_voz("lejos", campo)
			if azar.randf() < .55:
				j.temporizador(1.6).connect(
					func():
						if _modo == "libre" and estado in ["pasear", "seguir", "quieto"]:
							ladrar_hacia(Vector3(raiz.position.x, .5, -24), azar.randi_range(1, 3))
				)
	if _vel_med > 1.5 and azar.randf() < dt * .35:
		_voz("collar", cabeza.global_position)
	if _pose == "dormido" and _w >= 1.0:
		_ronca -= dt
		if _ronca <= 0.0:
			_ronca = _azar_voz.randf_range(3.2, 4.6)
			_voz("ronquido", cabeza.global_position)
	else:
		_ronca = 2.0


# --- Interacción ---


func accion(id: String) -> bool:
	if id in ["cucha", "manta", "plato"]:
		return _mirar_cosa(id)
	if id != "perro":
		return false
	if not visible_en_historia:
		return true
	# Escarbando no obedece: ladra una vez y sigue. Agarrarlo del collar lo decide el día (del_collar).
	if tarea == "escarbar":
		_ladra = .32
		_voz("alerta", cabeza.global_position)
		return true
	_mirar = j.nico
	# Escondido o inquieto no juega: la pelota no lo saca del modo que le puso la historia.
	if j.objetos.mano == pelota and _modo not in ["inquieto", "oculto"]:
		j.objetos.soltar(false)
		_tomar()
		_modo = "libre"
		_cambiar("echado_pelota")
		j.hud.aviso(Copy.t("perro.di_pelota_echo"), 3.0)
		return true
	_caricias += 1
	if _modo == "oculto":
		j.hud.aviso(Copy.t("perro.temblaba_no_quiso"), 3.0)
		return true
	if _modo == "inquieto" or _alerta > 0.0:
		j.hud.aviso(Copy.t("perro.ni_miro_tenia"), 3.0)
		return true
	_feliz = 3.0
	_caricia = 1.4
	if _pose == "dormido":
		_poner("echado", .6)
	var boca_pos := cabeza.global_position
	# Echado o sentado, la cola golpea el piso; parado, la lengua le alcanza la mano. La cola va
	# primero: con otras voces sonando (un gruñido de recién) el golpe es lo que no se puede perder.
	if _pose != "parado":
		_voz("cola", grupa.global_position + Vector3.DOWN * .3)
	_voz("contento", boca_pos)
	_voz("collar", boca_pos)
	if _pose == "parado" or _azar_voz.randf() < .4:
		j.temporizador(.45).connect(
			func():
				if _caricia > 0.0:
					_voz("lamida", cabeza.global_position)
		)
	if not _sabe_nombre:
		_sabe_nombre = true
		area.set_meta("prompt", Copy.t("perro.accion.acariciar_chiquito"))
		_nombrar()
		j.hud.aviso(Copy.t("perro.collar"), 4.4)
		_frase_t = _tiempo
		return true
	# Una frase cada tanto: acariciarlo seguido no llena la pantalla de texto.
	if _tiempo - _frase_t < 7.0:
		return true
	_frase_t = _tiempo
	var frases := [
		Copy.t("perro.caricia.olio_mano_movio"),
		Copy.t("perro.caricia.apoyo_contra_pierna"),
		Copy.t("perro.caricia.oreja"),
		Copy.t("perro.caricia.olor"),
		Copy.t("perro.caricia.lamio")
	]
	j.hud.aviso(frases[_caricias % frases.size()], 3.0)
	return true


func _mirar_cosa(id: String) -> bool:
	match id:
		"cucha":
			j.hud.aviso(Copy.t("perro.mirar.cucha"), 3.4)
		"manta":
			j.hud.aviso(Copy.t("perro.mirar.manta"), 3.0)
		"plato":
			j.hud.aviso(Copy.t("perro.mirar.plato"), 3.2)
	return true


# --- Cuadro a cuadro ---

## Alguien puede estar viéndolo (turno.a_la_vista) y qué ofrece su rótulo (-1: todavía ninguno).
var _visto := true
var _ofrece := -1


func _physics_process(dt: float):
	simular(dt)


func simular(dt: float):
	if not _grilla:
		_armar_grilla()
		_auto(true)
		# Un salto de F1 puede pedir un ladrido antes del primer cuadro de física.
		if estado == "ladrar":
			_acercarse_al_foco()
	if not visible_en_historia:
		_truenos = j.clima.truenos
		return
	# Lejos y fuera del cuadro nadie le ve las patas, las orejas ni la cola: la marcha sigue (los pasos
	# suenan, la pelota va en la boca) y la pose se resuelve recién cuando alguien puede verlo.
	_visto = j.a_la_vista(raiz.global_position)
	_entorno(dt)
	if not afuera:
		_pensar(dt)
	elif tarea != "":
		# Atado enfrente y sin nada que hacer, lejos de la cámara, no se anima.
		if tarea == "atado" and estado != "ladrar" and _dist_nico() > LEJOS_ATADO:
			_tiempo += dt
			return
		_fondo(dt)
	if _notar_t > 0.0:
		_notar_t -= dt
		_mirar = _notado if _notar_t > 0.0 else null
	_andar(dt)
	_cuerpo(dt)
	_patas(dt)
	_cabeza(dt)
	if _visto:
		_orejas(dt)
		_cola(dt)
	_boca_en_pelota()
	_varar_pelota()
	_ambiente(dt)
	if area.collision_layer != 0:
		# El rótulo sólo se vuelve a armar cuando cambia lo que ofrece.
		var ofrece := (
			0 if j.objetos.mano == pelota and _modo not in ["inquieto", "oculto"] else (1 if _sabe_nombre else 2)
		)
		if ofrece != _ofrece:
			_ofrece = ofrece
			area.set_meta(
				"prompt",
				(
					Copy.t("perro.accion.darle_pelota")
					if ofrece == 0
					else (Copy.t("perro.acariciar_chiquito") if ofrece == 1 else Copy.t("perro.acariciar_perro"))
				)
			)
	for p in patas:
		if not p.vuela and _quieto_pose():
			deriva_max = maxf(deriva_max, p.deriva)


# --- «Ahora no»: el rastro, el claro, el collar, la corrida y la soga ---

## A más de esto de Nico, atado y callado, no se anima.
const LEJOS_ATADO := 55.0
## Metros a los que deja de olfatear y espera a Nico, y a los que retoma.
const ESPERA_RASTRO := 9.0
const RETOMA_RASTRO := 6.0
## Lo que le pidió el día afuera del playón. Mientras dura, la rutina del playón no corre.
var tarea := ""
signal rastro_terminado
signal llego_junto
var _rastro: Array[Vector3] = []
var _rastro_i := 0
var _rastro_v := 2.2
var _huele := 0.0
var _espera_nico := false
var _junto := Vector3.ZERO
var _pegado: Node3D
var _rasca_t := 0.0
var _soga: MeshInstance3D
## Frenado contra algo, da un paso al costado antes de volver a buscar a Nico.
var _rodeo_t := 0.0
var _rodeo_lado := 1.0
## Cada cuánto vuelve a pedir el camino de la grilla mientras rodea algo al lado de Nico.
var _grilla_t := 0.0
## Está cruzando la tranquerita.
var _cruza := false


func _soltar_tarea():
	if tarea == "escarbar" and _pose == "escarbar":
		_poner("parado", .4)
	tarea = ""
	_rastro.clear()
	_hocico = 0.0
	_agacha = 0.0
	if _soga:
		_soga.visible = false


func _salir_de_la_grilla():
	afuera = true
	visible_en_historia = true
	_soltar_boca(false)
	_modo = "quieto"
	_cambiar("quieto")
	_mirar = null


## Olfatea de punto en punto, a `velocidad`, desde donde está. Si Nico queda atrás lo espera, mirándolo.
func seguir_rastro(puntos: Array, velocidad := 2.2):
	_soltar_tarea()
	_salir_de_la_grilla()
	tarea = "rastro"
	_rastro.assign(puntos.map(func(p): return Vector3(p.x, 0, p.z)))
	_rastro_i = 0
	_rastro_v = velocidad
	_huele = 0.0
	_espera_nico = false
	if _pose != "parado":
		_poner("parado", .4)


## En qué punto del rastro va (el que está por alcanzar). -1 si no sigue ninguno.
func punto_de_rastro() -> int:
	return _rastro_i if tarea == "rastro" else -1


## Escarba donde está, sin parar; con false deja de escarbar y se queda ahí.
func escarbar(valor: bool):
	if not valor:
		if tarea == "escarbar":
			_soltar_tarea()
		return
	_soltar_tarea()
	_salir_de_la_grilla()
	tarea = "escarbar"
	_parar()
	_rasca_t = 0.0
	_poner("escarbar", .5)


## Nico lo lleva del collar: pegado a su derecha, a su paso. Con false lo suelta donde está.
func del_collar(valor: bool):
	if not valor:
		if tarea == "collar":
			_soltar_tarea()
		return
	_soltar_tarea()
	_salir_de_la_grilla()
	tarea = "collar"
	if _pose != "parado":
		_poner("parado", .35)
	_voz("collar", cabeza.global_position)


## Corre al lado de Nico hasta `destino` (las luces). Al llegar vuelve solo a la rutina del playón.
func correr_junto(destino: Vector3):
	_soltar_tarea()
	_salir_de_la_grilla()
	tarea = "junto"
	_junto = Vector3(destino.x, 0, destino.z)
	if _pose != "parado":
		_poner("parado", .3)


## Martes: no se despega de `a` (la mochila, la lleve Nico o esté apoyada). Con null vuelve a "libre".
func pegado(a: Node3D):
	_soltar_tarea()
	_pegado = a
	if a == null:
		if _modo == "pegado":
			_modo = "libre"
			_cambiar("pasear")
		return
	afuera = false
	visible_en_historia = true
	_soltar_boca(false)
	_modo = "pegado"
	_cambiar("pegado")


## Viernes y sábado: atado enfrente, en lo de doña Irma. Echado, mirando hacia la estación.
func atado(punto: Vector3):
	_soltar_tarea()
	var hacia := Vector3(0, 0, -8) - punto
	atar(punto + Vector3(.9, 0, .5), atan2(hacia.x, hacia.z), "echado")
	tarea = "atado"
	if _soga == null:
		_soga = MeshInstance3D.new()
		_soga.name = "soga"
		_soga.mesh = BoxMesh.new()
		_soga.material_override = _mat("#8a7a5c")
		_soga.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_soga)
	var a := punto + Vector3.UP * .55
	var b := raiz.position + Vector3.UP * .2
	_soga.global_transform = Transform3D(
		Basis.looking_at((b - a).normalized()).scaled_local(Vector3(.012, .012, a.distance_to(b))), (a + b) * .5
	)
	_soga.visible = true


func _fondo(dt: float):
	_t += dt
	match tarea:
		"rastro":
			_rastro_paso(dt)
		"escarbar":
			# La tierra suena mientras rasca; la cabeza, abajo.
			_hocico = .85
			_rasca_t -= dt
			if _rasca_t <= 0.0:
				_rasca_t = 1.15
				_sonar("escarbar", raiz.position + Vector3.UP * .1)
		"collar":
			_al_lado(dt, .55, .3, 3.9)
		"junto":
			_al_lado(dt, 1.0, .9, 5.2)
			var nico := _plano(j.nico.global_position)
			var llego := (
				raiz.position.distance_to(_junto) < 2.6
				or (nico.distance_to(_junto) < 1.5 and raiz.position.distance_to(nico) < 2.4)
			)
			# Sólo suelta adentro del playón: afuera no hay grilla para volver a la rutina.
			if llego and libre(raiz.position):
				_soltar_tarea()
				afuera = false
				_modo = "libre"
				_cambiar("pasear")
				llego_junto.emit()
		"atado":
			if estado == "ladrar":
				_ladrar(dt)


## De punto en punto con la nariz en el piso. En cada punto huele un rato; si Nico queda lejos, lo espera.
func _rastro_paso(dt: float):
	if _rastro_i >= _rastro.size():
		_soltar_tarea()
		_mirar = j.nico
		rastro_terminado.emit()
		return
	var lejos := _dist_nico()
	if _espera_nico:
		_mirar = j.nico
		if lejos < RETOMA_RASTRO:
			_espera_nico = false
			_mirar = null
		return
	if lejos > ESPERA_RASTRO:
		_espera_nico = true
		_parar()
		_hocico = 0.0
		return
	var meta := _rastro[_rastro_i]
	if _huele > 0.0:
		_huele -= dt
		_hocico = 1.0
		return
	if _plano(raiz.position).distance_to(meta) < .6:
		_rastro_i += 1
		_huele = azar.randf_range(.5, 1.1)
		_parar()
		return
	_hocico = .7
	if _camino.is_empty():
		_destino = meta
		_rapidez = _rastro_v
		_choques = 0
		_camino.append(meta)


## Al lado de Nico: `costado` metros a su derecha y `adelante` por delante de su marcha, sin pasarse de `tope`.
func _al_lado(_dt: float, costado: float, adelante: float, tope: float):
	# Algo que notó (perro.notar): se planta y mira.
	if _notar_t > 0.0:
		_parar()
		return
	var nico: Vector3 = _plano(j.nico.global_position)
	var frente: Vector3 = -j.nico.global_basis.z
	var v: Vector3 = j.nico.velocity
	v.y = 0
	if v.length() > .4:
		frente = v.normalized()
	frente.y = 0
	frente = frente.normalized()
	var lado := frente.cross(Vector3.UP)
	var lugar := nico + lado * costado + frente * adelante
	var falta := _plano(raiz.position).distance_to(lugar)
	if falta < .22:
		_parar()
		return
	_rapidez = clampf(maxf(v.length() * 1.08, falta * 2.4), .7, tope)
	if _v > 1.0:
		_choques = 0
	# Entre el monte y el playón se pasa por la tranquerita, no por el alambrado: primero se para frente a
	# la boca y después la cruza derecho. Si algo lo frena (la tranquerita cerrada), vuelve a encararla.
	var sur := raiz.position.z > Fondo.BOCA.z
	if sur != (lugar.z > Fondo.BOCA.z) and absf(raiz.position.x) < 18.5 and absf(lugar.x) < 18.5:
		if _camino.is_empty() or not _cruza:
			_cruza = true
			_camino.clear()
			var boca := Vector3(Fondo.BOCA.x, 0, Fondo.BOCA.z)
			var antes_de_cruzar := boca + Vector3(0, 0, 1.3 if sur else -1.4)
			if _plano(raiz.position).distance_to(antes_de_cruzar) > .45:
				_camino.append(antes_de_cruzar)
			_camino.append(boca + Vector3(0, 0, -1.4 if sur else 1.3))
			_destino = _camino[-1]
			_rapidez = minf(_rapidez, 2.6)
		return
	_cruza = false
	if _rodear_por_grilla(lugar, _dt):
		return
	# Frenado contra un tronco: un paso al costado, y de vuelta a buscarlo.
	if _rodeo_t > 0.0:
		_rodeo_t -= _dt
		if not _camino.is_empty():
			return
	elif _choques >= 3 and _camino.is_empty():
		_choques = 0
		_rodeo_t = .5
		_rodeo_lado = -_rodeo_lado
		var de_frente := Vector3(sin(raiz.rotation.y), 0, cos(raiz.rotation.y))
		_camino.append(raiz.position + de_frente.rotated(Vector3.UP, 1.25 * _rodeo_lado) * .9)
		return
	_destino = lugar
	_camino.clear()
	_camino.append(lugar)


## El rodeo de _al_lado adentro del playón, donde hay grilla: con algo sólido entre él y su lugar (el
## edificio, el auto de Nico, la casilla del generador) va por el camino de la grilla en vez de empujar contra
## la pared. Verdadero mientras lo sigue; falso si puede ir derecho o si la grilla no le sirve.
func _rodear_por_grilla(lugar: Vector3, dt: float) -> bool:
	if _choques >= 3 or not _en_playon(raiz.position) or not _en_playon(lugar) or _recta(raiz.position, lugar):
		_grilla_t = 0.0
		return false
	var celda := _cerca_libre(lugar, 6)
	if celda.x < 0:
		return false
	var meta := lugar if libre(lugar) else _centro(celda)
	if _plano(raiz.position).distance_to(meta) < .45:
		_parar()
		return true
	_grilla_t -= dt
	if _grilla_t > 0.0 and not _camino.is_empty():
		return true
	_grilla_t = .4
	return _ir(meta, _rapidez)


func _en_playon(p: Vector3) -> bool:
	return absf(p.x) <= BORDE_X and p.z >= BORDE_Z.x and p.z <= BORDE_Z.y


## En el playón, pegado a la mochila: la sigue de cerca y, quieta, se le sienta al lado con la nariz encima.
func _pegado_paso(_dt: float):
	if not is_instance_valid(_pegado):
		pegado(null)
		return
	var p: Vector3 = _pegado.global_position
	# Si la mochila entró a un local, la espera en la puerta que le queda más cerca.
	var lugar := _plano(p)
	if j.interior(p):
		var mejor: Vector3 = PUERTAS[0]
		for puerta in PUERTAS:
			if puerta.distance_to(lugar) < mejor.distance_to(lugar):
				mejor = puerta
		lugar = mejor
	else:
		var lejos := _plano(raiz.position) - lugar
		lugar += (lejos.normalized() if lejos.length() > .1 else Vector3.BACK) * .75
	_mirar = _pegado
	var falta := _plano(raiz.position).distance_to(lugar)
	if falta > 1.1 or (_llego() and falta > .7):
		if lugar.distance_to(_meta) > .5 or _llego():
			_meta = _cerca_destino(lugar)
			_ir(_meta, 2.4 if falta > 3.5 else 1.3)
		_hocico = 0.0
	elif _llego() and _quieto_pose():
		# Llegó: la huele y, si no se mueve, se le sienta al lado.
		_hocico = .45 if _t < 4.0 else 0.0
		if _t > 5.0 and _pose == "parado":
			_poner("sentado", .6)
