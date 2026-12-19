extends SceneTree
## Persecución en gris: prototipo DESCARTABLE del sigilo del sábado (docs/diseno/paquetes-4.0/gris.md).
## Sin historia, sin textos y sin arte: el salón real, un sendero de cajas grises con las cotas del croquis
## (CINCO-DIAS.md §2) y el actor `hombre` caminando sobre un grafo por arena con una linterna en la muñeca.
## Para jugarlo, con ventana:
##   "./Jugar El Desvío.command" --windowed --script res://medicion/persecucion_gris.gd
## Las tres partidas automáticas (corredor, escondido, quieto), con cuadros en capturas/4.0/gris/<perfil>/:
##   "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy
##     --fixed-fps 30 --script res://medicion/persecucion_gris.gd -- --bot corredor
## Con --headless corre igual y deja sólo el resumen. `--banco` mide coberturas y oscuridad y sale.
## `--depurar` (o F2 jugando) muestra el estado de Julián y el medidor, que en el juego no se ven.
## `--cenital` mira la partida desde arriba (con --banco guarda la planta de cada arena con su grafo).
## No toca ningún sistema del juego: mueve a Nico con su propio bucle (`turno.prueba` frena el del turno).

## La tabla del técnico (§3.11), para afinar sin tocar el código. Lo que suma `alerta` va por segundo.
const PERCEPCION := {
	"cono": .55,
	"cerca": 1.2,
	"cerca_m": 1.6,
	"corre": 1.6,
	"corre_ms": 1.8,
	"oido_m": 8.0,
	"luz": .25,
	"luz_m": 25.0,
	"baja": .2,
	"sospecha": .4,
	"escondite_haz": 1.5,
	"alcance": 11.0,
	"grados": 16.0,
	"agarre_m": 3.0,
	"paso": 1.3,
	"corrida": 3.2,
	"tranca_oido_m": 14.0,
	"pierde_s": 10.0,
}
## Capa de las tapas de vista (técnico §3.9): sólo la consultan el haz y la detección.
const CAPA_TAPA := 64
## Lo que queda de cielo en el apagón (energía de la luz de ambiente): adentro y a cielo abierto.
const AMBIENTE := .2
const AMBIENTE_AFUERA := .35
const GRIS := "#6f7274"
const GRIS_PISO := "#77797a"
const GRIS_TAPA := "#3d4640"
const AMARILLO := "#c9b458"
## El croquis en coordenadas (técnico §3.9). Cotas: bifurcación 22, troncos 35, bajo 50, paredón 70.
const SENDERO := [
	Vector3(6, 0, 10.9),
	Vector3(2, 0, 18),
	Vector3(-8, 0, 26),
	Vector3(-18, 0, 34),
	Vector3(-30, 0, 44),
	Vector3(-42, 0, 52),
	Vector3(-48, 0, 52)
]
const HUELLA_VIEJA := [Vector3(-8, 0, 26), Vector3(-7, 0, 34), Vector3(-6, 0, 44)]
const TALA_CAIDO := Vector3(-7.0, 0, 34.0)
const CLARO := Vector3(-6.0, 0, 44.0)
## El alambre del bajo (cota 58): la tranca que separa el sendero del tajamar.
const ALAMBRE := Vector3(-37.0, 0, 48.7)
const CAPTURA := Rect2(-52, 46, 8, 10)
## [centro, tamaño, giro, sólida]. Mallas con sombra y caja en la capa 64; las sólidas además frenan a Nico.
const COBERTURAS := [
	["mata_boca", Vector3(-.9, .6, 16.4), Vector3(2.0, 1.2, 1.2), .5, false],
	["mata_bif_a", Vector3(-5.4, .58, 22.6), Vector3(1.9, 1.15, 1.1), .7, false],
	["mata_bif_b", Vector3(-11.0, .58, 28.8), Vector3(1.9, 1.15, 1.1), .7, false],
	["tala_caido", Vector3(-7.0, 1.17, 34.0), Vector3(6.4, .5, .7), 0.0, false],
	["tala_ramas", Vector3(-9.4, .55, 34.5), Vector3(1.6, 1.1, 1.3), 0.0, false],
	["tronco_a", Vector3(-16.3, 1.3, 36.4), Vector3(.8, 2.6, .8), 0.0, true],
	["tronco_b", Vector3(-19.8, 1.3, 31.7), Vector3(.8, 2.6, .8), 0.0, true],
	["tronco_c", Vector3(-21.4, 1.3, 38.2), Vector3(.9, 2.6, .9), 0.0, true],
	["mata_bajo_a", Vector3(-28.2, .6, 46.6), Vector3(2.0, 1.2, 1.2), .65, false],
	["mata_bajo_b", Vector3(-32.2, .6, 42.0), Vector3(2.0, 1.2, 1.2), .65, false],
	["pajonal_a", Vector3(-44.2, .65, 57.6), Vector3(3.2, 1.3, 1.4), 0.0, false],
	["pajonal_b", Vector3(-40.4, .65, 56.0), Vector3(2.4, 1.3, 1.2), .4, false],
]
## Una arena: el grafo de Julián (nunca sale de él), el recorrido base, la tranca de salida y los tiempos.
## `zona` es el cerco de Nico: rectángulos o cápsulas [a, b, radio]. `refugios` sólo los usa el autómata.
const ARENAS := [
	{
		"id": "estacion",
		"nodos":
		{
			"afuera_v": Vector3(1.46, 0, -4.95),
			"afuera_p": Vector3(0, 0, -4.95),
			"puerta": Vector3(0, 0, -3.3),
			"frente_o": Vector3(-.9, 0, -2.42),
			"frente_e": Vector3(2.72, 0, -2.42),
			"norte_o": Vector3(-4.0, 0, -2.42),
			"medio_e": Vector3(-.9, 0, -.5),
			"medio_o": Vector3(-4.0, 0, -.5),
			"sur_e": Vector3(-.9, 0, 1.12),
			"sur_o": Vector3(-4.0, 0, 1.12),
			"este_m": Vector3(2.72, 0, -.5),
			"este_s": Vector3(2.72, 0, 1.12),
			"esquina": Vector3(2.72, 0, 2.55),
			"caja_e": Vector3(2.6, 0, 3.3),
			"caja": Vector3(1.0, 0, 3.7),
			"caja_o": Vector3(-3.9, 0, 3.5),
			"deposito": Vector3(4.3, 0, 2.56),
		},
		"aristas":
		[
			["afuera_v", "afuera_p"],
			["afuera_p", "puerta"],
			["puerta", "frente_o"],
			["puerta", "frente_e"],
			["frente_o", "frente_e"],
			["frente_o", "norte_o"],
			["frente_o", "medio_e"],
			["medio_e", "medio_o"],
			["medio_e", "sur_e"],
			["sur_e", "sur_o"],
			["medio_e", "este_m"],
			["sur_e", "este_s"],
			["frente_e", "este_m"],
			["este_m", "este_s"],
			["este_s", "esquina"],
			["esquina", "caja_e"],
			["caja_e", "caja"],
			["caja", "caja_o"],
			["caja_o", "sur_o"],
			["esquina", "deposito"],
		],
		"recorrido":
		[
			"puerta",
			"frente_o",
			"norte_o",
			"frente_o",
			"medio_e",
			"este_m",
			"este_s",
			"esquina",
			"caja_e",
			"caja",
			"caja_o",
			"sur_o",
			"sur_e",
			"medio_e",
			"medio_o",
			"medio_e",
			"frente_o",
			"frente_e",
			"este_m",
			"este_s",
			"sur_e",
			"sur_o",
			"caja_o",
			"caja",
			"caja_e",
			"esquina",
			"este_s",
			"este_m",
			"frente_e",
		],
		"afuera": true,
		"entra": 50.0,
		"inicio": "afuera_p",
		"nico": [Vector3(-.17, .04, 4.27), Vector3(0, 0, -1)],
		"tranca": [Vector3(4.86, 1.1, 2.6), Vector3(4.35, 0, 2.6), 6.0],
		"minimo": 80.0,
		"maximo": 150.0,
		"paso": 1.3,
		"zona": [],
		"escondites": [[Rect2(-4.95, -1.1, 3.6, 1.2), true]],
		"refugios":
		[
			Vector3(-4.6, 0, -.5),
			Vector3(-4.6, 0, -2.4),
			Vector3(-4.6, 0, 1.12),
			Vector3(-1.9, 0, -.5),
			Vector3(-1.9, 0, -2.4),
			Vector3(-1.9, 0, 1.12),
			Vector3(-1.6, 0, 3.3),
			Vector3(.8, 0, 3.3),
			Vector3(3.3, 0, -3.4),
			Vector3(4.4, 0, 4.0)
		],
		"sombra": true,
	},
	{
		"id": "deposito",
		"guion": true,
		"nodos": {"vano": Vector3(5.5, 0, 2.6), "medio": Vector3(6.6, 0, 2.9), "armarios": Vector3(7.5, 0, 3.55)},
		"aristas": [["vano", "medio"], ["medio", "armarios"]],
		"recorrido": ["armarios"],
		"entra": 50.0,
		"inicio": "vano",
		"nico": [Vector3(6.4, .05, 1.9), Vector3(1, 0, 0)],
		"tranca": [Vector3(8.46, 1.1, 2.0), Vector3(7.95, 0, 2.0), 6.0],
		"minimo": 0.0,
		"maximo": 90.0,
		"paso": 1.2,
		"zona": [],
		"escondites": [],
		"refugios": [Vector3(6.3, 0, 1.3)],
		"sombra": true,
	},
	{
		"id": "patio",
		"nodos":
		{
			"servicio": Vector3(9.3, 0, 2.0),
			"patio_a": Vector3(9.6, 0, 6.6),
			"patio_b": Vector3(8.4, 0, 8.9),
			"tranquerita": Vector3(6.3, 0, 9.3),
		},
		"aristas": [["servicio", "patio_a"], ["patio_a", "patio_b"], ["patio_b", "tranquerita"]],
		"recorrido": ["servicio", "patio_a", "patio_b", "tranquerita", "patio_b", "patio_a"],
		"entra": 3.5,
		"inicio": "servicio",
		"visto": true,
		"nico": [Vector3(9.45, .05, 2.0), Vector3(.2, 0, 1)],
		"tranca": [Vector3(6.0, 1.0, 9.85), Vector3(6.0, 0, 9.3), 3.0],
		"minimo": 20.0,
		"maximo": 30.0,
		"paso": 1.6,
		"zona": [Rect2(8.75, -.8, 3.6, 6.2), Rect2(5.0, 5.3, 7.4, 4.6)],
		"escondites": [],
		"refugios": [],
		"sombra": true,
	},
	{
		"id": "sendero",
		"nodos":
		{
			"boca": Vector3(6, 0, 10.9),
			"s7": Vector3(4, 0, 14.45),
			"s9": Vector3(2, 0, 18),
			"s15": Vector3(-3, 0, 22),
			"bif": Vector3(-8, 0, 26),
			"h4": Vector3(-7.5, 0, 30),
			"tala": Vector3(-7, 0, 34),
			"h13": Vector3(-6.5, 0, 39),
			"claro": Vector3(-6, 0, 44),
			"s28": Vector3(-13, 0, 30),
			"troncos": Vector3(-18, 0, 34),
			"s42": Vector3(-24, 0, 39),
			"bajo": Vector3(-30, 0, 44),
			"alambre": Vector3(-36.2, 0, 48.15),
		},
		"aristas":
		[
			["boca", "s7"],
			["s7", "s9"],
			["s9", "s15"],
			["s15", "bif"],
			["bif", "h4"],
			["h4", "tala"],
			["tala", "h13"],
			["h13", "claro"],
			["bif", "s28"],
			["s28", "troncos"],
			["troncos", "s42"],
			["s42", "bajo"],
			["bajo", "alambre"],
		],
		"recorrido":
		[
			"boca",
			"s9",
			"bif",
			"troncos",
			"bajo",
			"alambre",
			"bajo",
			"troncos",
			"bif",
			"tala",
			"claro",
			"tala",
			"bif",
			"s9",
		],
		"duda": {"bif": 3.0, "tala": 2.0, "alambre": 2.5, "claro": 3.0},
		"entra": 4.0,
		"inicio": "boca",
		"primera": 2.6,
		"nico": [Vector3(4.6, .08, 13.3), Vector3(-.45, 0, .89)],
		"tranca": [Vector3(-37.0, .9, 48.7), Vector3(-36.45, 0, 48.33), 6.0],
		"minimo": 110.0,
		"maximo": 180.0,
		"paso": 1.3,
		"zona":
		[
			[Vector3(6, 0, 11.6), Vector3(2, 0, 18), 4.5],
			[Vector3(2, 0, 18), Vector3(-8, 0, 26), 4.5],
			[Vector3(-8, 0, 26), Vector3(-18, 0, 34), 4.5],
			[Vector3(-18, 0, 34), Vector3(-30, 0, 44), 4.5],
			[Vector3(-30, 0, 44), Vector3(-36.0, 0, 48.0), 4.5],
			[Vector3(-8, 0, 26), Vector3(-7, 0, 34), 3.0],
			[Vector3(-7, 0, 34), Vector3(-6, 0, 44), 3.0],
			[Vector3(-6, 0, 44), Vector3(-6, 0, 45), 5.5],
		],
		"escondites":
		[
			[Rect2(-10.6, 33.4, 2.4, 2.2), true],
			[Rect2(-11.5, 40, 11, 10), true],
			[Rect2(-6.4, 21.9, 2.0, 1.4), true],
			[Rect2(-12.0, 28.1, 2.0, 1.4), true],
			[Rect2(-29.2, 45.9, 2.0, 1.4), true],
			[Rect2(-33.2, 41.3, 2.0, 1.4), true],
		],
		"refugios":
		[
			Vector3(-1.2, 0, 16.9),
			Vector3(-5.4, 0, 22.6),
			Vector3(-11.0, 0, 28.8),
			Vector3(-9.4, 0, 34.5),
			Vector3(-3.4, 0, 46.6),
			Vector3(-15.9, 0, 37.2),
			Vector3(-20.3, 0, 31.0),
			Vector3(-28.2, 0, 46.6),
			Vector3(-32.2, 0, 42.0),
		],
		"sombra": true,
	},
	{
		"id": "tajamar",
		"final": true,
		"nodos":
		{
			"entrada": Vector3(-38.4, 0, 49.6),
			"d1": Vector3(-42, 0, 52),
			"centro": Vector3(-44.5, 0, 50.5),
			"ne": Vector3(-41, 0, 46.2),
			"barro_n": Vector3(-45.5, 0, 46.2),
			"pie_n": Vector3(-49.5, 0, 47.4),
			"pie": Vector3(-49.5, 0, 52),
			"pie_s": Vector3(-49.5, 0, 56.6),
			"pajonal": Vector3(-45.6, 0, 55.6),
			"orilla_s": Vector3(-41.4, 0, 54.2),
		},
		"aristas":
		[
			["entrada", "d1"],
			["d1", "centro"],
			["d1", "ne"],
			["ne", "barro_n"],
			["barro_n", "pie_n"],
			["centro", "barro_n"],
			["centro", "pie"],
			["pie_n", "pie"],
			["pie", "pie_s"],
			["pie_s", "pajonal"],
			["pajonal", "orilla_s"],
			["orilla_s", "d1"],
			["centro", "pajonal"],
		],
		"recorrido": ["entrada", "d1", "ne", "barro_n", "pie_n", "pie", "centro", "d1", "orilla_s"],
		"entra": 6.0,
		"inicio": "entrada",
		"nico": [Vector3(-39.6, .08, 50.4), Vector3(-.83, 0, .55)],
		"minimo": 70.0,
		"maximo": 110.0,
		"paso": 1.0,
		"zona": [Rect2(-52, 44, 15.4, 15.4)],
		"escondites": [[Rect2(-45.8, 56.9, 3.2, 1.4), true], [Rect2(-41.6, 55.4, 2.4, 1.2), true]],
		"refugios": [Vector3(-44.2, 0, 57.6), Vector3(-40.4, 0, 56.0)],
		"sombra": true,
	},
]

var j
var gente
var actor
var perfil := ""
var salida := "../capturas/4.0/gris"
var depurar := false
var banco := false
var cenital := false
var regla_tecnico := false
var camara_cenital: Camera3D
var con_ventana := true
var azar := RandomNumberGenerator.new()

# --- El mundo en gris ---
var gris := Node3D.new()
var foco: SpotLight3D
var cono: MeshInstance3D
var linterna: SpotLight3D
var nokio: OmniLight3D
var puerta_gris: Node3D
var rendija: MeshInstance3D
var rendija_luz: OmniLight3D
var marcas := {}

# --- Interfaz mínima ---
var capa := CanvasLayer.new()
var velo := ColorRect.new()
var barra_fondo := ColorRect.new()
var barra := ColorRect.new()
var rotulo := Label.new()
var ayuda := Label.new()

# --- La partida ---
var reloj := 0.0
var arena_i := -1
var arena := {}
var t_arena := 0.0
var arena_entra := 0.0
var demora_guion := 0.0
var en_fundido := false
var terminada := false
var anclado := 0.0
var tranca := 0.0
var tranca_ruido := 0.0
var agarres := 0
var agarres_arena := 0
var linterna_perdida := false
var luz_prendida := true
var _tecla_luz := false
var _tecla_depurar := false

# --- Julián ---
var estado := ""
var alerta := 0.0
var activo := false
var plan: Array = []
var en := {"a": "", "b": ""}
var rec_i := 0
var vueltas := 0
var espera := 0.0
var punto := Vector3.ZERO
var visto_hace := 99.0
var investiga := false
var ciego := 0.0
var haz_encima := 0.0
var calma := 0.0
var desalojo := false
var acorta := 0.0
var apunta := Vector3.FORWARD
var _replan := 0.0
var _veo := false
var _guion_paso := 0

# --- Grafo de la arena ---
var nodos := {}
var dist := {}
var sig := {}

# --- Autómata y registro ---
var bot := {"modo": "", "ruta": [], "destino": Vector3.ZERO, "pensar": 0.0, "seguro": 0.0, "refugio": -2, "quiere": 0.0}
var filas: Array = []
var fila := {}
var eventos: Array = []
var _foto_n := 0
var _foto_t := 0.0


func _initialize():
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--bot" and i + 1 < args.size():
			perfil = args[i + 1]
		if args[i] == "--salida" and i + 1 < args.size():
			salida = args[i + 1]
		if args[i] == "--depurar":
			depurar = true
		if args[i] == "--banco":
			banco = true
		if args[i] == "--cenital":
			cenital = true
		if args[i] == "--regla-tecnico":
			regla_tecnico = true
	if perfil not in ["", "corredor", "escondido", "quieto"]:
		push_error("Perfil desconocido: " + perfil)
		quit(1)
		return
	con_ventana = DisplayServer.get_name() != "headless"
	if not salida.is_absolute_path():
		salida = ProjectSettings.globalize_path("res://").path_join(salida).simplify_path()
	if perfil != "":
		salida = salida.path_join(perfil)
	elif banco:
		salida = salida.path_join("banco")
	DirAccess.make_dir_recursive_absolute(salida)
	azar.seed = 18112006
	set_meta(&"tn_archivo_ajustes", "user://persecucion_gris_%d.cfg" % OS.get_process_id())
	call_deferred("ejecutar")


func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	while current_scene.carga:
		await process_frame
	await process_frame
	j = current_scene
	await create_timer(1.5).timeout
	j.ui.aceptada.emit(j.ui.opciones.find(preload("res://copy.gd").t("portada.explorar_estacion")))
	while j.carga:
		await process_frame
	await create_timer(.6).timeout
	# El bucle del turno queda frenado: de acá en más a Nico lo mueve este guion.
	j.prueba = true
	j.poner_pausa(false)
	j.hud.hide()
	j.nico.limite_camino = Callable()
	j.perro.modo("oculto")
	gente = j.gente
	for id in gente._actores:
		gente.ocultar(id)
	actor = gente._actores.hombre
	_apagon()
	_armar_mundo()
	_armar_luces()
	_armar_interfaz()
	if cenital and con_ventana:
		_armar_cenital()
	if banco:
		await _banco()
		await _salir(0)
		return
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if perfil == "" else Input.MOUSE_MODE_VISIBLE
	_entrar(0)
	_foto("entra")
	physics_frame.connect(_fisica)
	process_frame.connect(_cuadro)


# --- Montaje ---


## El apagón: todo lo que alumbra se oculta (focos, materiales con luz propia, letras) y el ambiente baja
## a un resto de cielo. Sin lluvia ni relámpagos: el clima queda clavado en seco.
func _apagon():
	j.historia.corte_shop(true)
	j.pantalla.modulate = Color.WHITE
	for l in j.mundo.find_children("*", "Light3D", true, false):
		l.visible = false
	var vistos := {}
	for n in j.mundo.find_children("*", "GeometryInstance3D", true, false):
		if n is Label3D:
			n.modulate = Color(n.modulate.r * .1, n.modulate.g * .1, n.modulate.b * .12, n.modulate.a)
			continue
		var m = n.material_override
		if m is BaseMaterial3D and m.emission_enabled and not vistos.has(m):
			vistos[m] = true
			m.emission_energy_multiplier = 0.0
	var clima = j.clima
	clima.rayos_automaticos = false
	clima.meta = 0.0
	clima.intensidad = 0.0
	clima._forzado = 1e9
	clima._pendientes.clear()
	clima._pulsos.clear()
	clima.destello = 0.0
	clima._base = {"fondo": Color("#04070b"), "niebla": Color("#090e14"), "densidad": .03, "ambiente": AMBIENTE}
	clima._env.ambient_light_color = Color("#7f8fb0")
	clima._pintar()
	for id in ["frente", "servicio", "bano"]:
		var d: Dictionary = j.edificio.puertas[id]
		d.hoja.position.x = 0.0
		d.abierta = false


func _caja(centro: Vector3, tam: Vector3, color: String, giro := 0.0, capas := 0, sombra := false) -> MeshInstance3D:
	var m: MeshInstance3D = j.g.box(gris, centro, tam, color, false, 0.0, giro)
	m.cast_shadow = (
		GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sombra else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	)
	if capas != 0:
		var cuerpo := StaticBody3D.new()
		gris.add_child(cuerpo)
		cuerpo.position = centro
		cuerpo.rotation.y = giro
		cuerpo.collision_layer = capas
		cuerpo.collision_mask = 0
		j.g.shape(cuerpo, tam)
		m.set_meta("cuerpo", cuerpo)
	return m


func _franja(a: Vector3, b: Vector3, ancho: float, alto: float):
	var medio := (a + b) * .5
	var largo := a.distance_to(b)
	var giro := atan2(-(b.z - a.z), b.x - a.x)
	_caja(Vector3(medio.x, alto - .05, medio.z), Vector3(largo + ancho * .5, .1, ancho), GRIS_PISO, giro)


func _armar_mundo():
	j.mundo.add_child(gris)
	# El piso del fondo: hoy ahí no hay nada que se pise (técnico §3.9). Una sola caja de colisión.
	var piso := StaticBody3D.new()
	gris.add_child(piso)
	piso.position = Vector3(-32.5, -.47, 40.4)
	j.g.shape(piso, Vector3(89, 1, 60))
	var alto := .03
	for i in SENDERO.size() - 1:
		_franja(SENDERO[i], SENDERO[i + 1], 9.0, alto)
		alto += .002
	for i in HUELLA_VIEJA.size() - 1:
		_franja(HUELLA_VIEJA[i], HUELLA_VIEJA[i + 1], 6.0, alto)
		alto += .002
	_caja(Vector3(CLARO.x, alto - .05, CLARO.z + .5), Vector3(11, .1, 11), GRIS_PISO)
	_caja(Vector3(-44.3, alto - .048, 51.7), Vector3(15.4, .1, 15.4), GRIS_PISO)
	# El paredón, el agua (un plano oscuro) y la zona de la captura marcada al pie.
	_caja(Vector3(-52.6, 1.2, 52), Vector3(.8, 2.4, 14), GRIS, 0.0, 1, true)
	_caja(Vector3(-62.5, .0, 52), Vector3(19, .06, 19), "#1c2228")
	_caja(
		Vector3(CAPTURA.get_center().x, alto + .012, CAPTURA.get_center().y),
		Vector3(CAPTURA.size.x, .02, CAPTURA.size.y),
		"#5b5650"
	)
	for c in COBERTURAS:
		var capas: int = CAPA_TAPA | (1 if c[4] else 0)
		marcas[c[0]] = _caja(c[1], c[2], GRIS_TAPA, c[3], capas, true)
	# Tranquerita y alambre del bajo: dos palos y tres hilos, sólo a la vista.
	for cerco in [[Vector3(6, 0, 10.5), 0.0, 2.4], [ALAMBRE, -.985, 9.0]]:
		var eje := Vector3(cos(cerco[1]), 0, -sin(cerco[1]))
		for lado in [-1.0, 1.0]:
			_caja(cerco[0] + eje * lado * cerco[2] * .5 + Vector3.UP * .65, Vector3(.1, 1.3, .1), GRIS)
		for y in [.35, .75, 1.15]:
			_caja(cerco[0] + Vector3.UP * y, Vector3(cerco[2], .025, .025), GRIS, cerco[1])
	# La puerta del depósito (hoy es un vano): una hoja gris que la tranca de la arena A destraba.
	puerta_gris = Node3D.new()
	gris.add_child(puerta_gris)
	var hoja: MeshInstance3D = j.g.box(puerta_gris, Vector3(5.0, 1.17, 2.6), Vector3(.08, 2.34, 1.6), GRIS, true)
	hoja.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Tres armarios contra la pared del fondo del depósito: Julián los abre de espaldas a la chapa.
	for z in [3.05, 3.55, 4.05]:
		_caja(Vector3(8.2, .95, z), Vector3(.5, 1.9, .46), GRIS, 0.0, 1)
	# La luz por abajo de la puerta de servicio mientras da la vuelta.
	rendija = j.g.box(gris, Vector3(8.44, .02, 2.0), Vector3(.05, .035, 1.3), "#ffe7a8", false, 2.6)
	rendija_luz = j.g.light(gris, Vector3(8.2, .12, 2.0), "#ffe2a0", .5, 2.4)
	rendija.hide()
	rendija_luz.hide()
	# Cada tranca, a la vista: una caja amarilla donde se apoyan las manos.
	for a in ARENAS:
		if a.has("tranca"):
			marcas["tranca_" + a.id] = _caja(a.tranca[0], Vector3(.14, .2, .14), AMARILLO)


func _armar_luces():
	# La de Julián: 11 m y 16°, colgada de la muñeca, con un cono a la vista (malla aditiva, sin luz).
	foco = SpotLight3D.new()
	foco.spot_range = PERCEPCION.alcance
	foco.spot_angle = PERCEPCION.grados
	foco.spot_attenuation = .8
	foco.light_energy = 5.0
	foco.light_color = Color("#fff0c8")
	foco.shadow_enabled = false
	actor.munecas[1].add_child(foco)
	foco.top_level = true
	var malla := CylinderMesh.new()
	malla.top_radius = .03
	malla.bottom_radius = tan(deg_to_rad(PERCEPCION.grados)) * PERCEPCION.alcance
	malla.height = PERCEPCION.alcance
	malla.radial_segments = 24
	malla.rings = 1
	malla.cap_top = false
	malla.cap_bottom = false
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = Color(1.0, .93, .7, .07)
	mat.disable_fog = true
	cono = MeshInstance3D.new()
	cono.mesh = malla
	cono.material_override = mat
	cono.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cono.rotation.x = PI / 2
	cono.position.z = -PERCEPCION.alcance * .5
	foco.add_child(cono)
	var lente: MeshInstance3D = j.g.box(foco, Vector3.ZERO, Vector3(.06, .06, .06), "#fff4d0", false, 4.0)
	lente.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	foco.hide()
	# La de Nico (14 m, 20°, sin sombra) y la pantalla del Nokio: la luz mínima que no se pierde.
	linterna = SpotLight3D.new()
	linterna.spot_range = 14.0
	linterna.spot_angle = 20.0
	linterna.light_energy = 6.0
	linterna.spot_attenuation = .6
	linterna.rotation.x = -.09
	linterna.light_color = Color("#f4f0e0")
	linterna.shadow_enabled = false
	j.nico.cam.add_child(linterna)
	linterna.position = Vector3(.18, -.22, -.1)
	nokio = j.g.light(j.nico.cam, Vector3(.1, -.3, -.25), "#9fc7b0", 1.3, 4.6)
	nokio.hide()


func _armar_interfaz():
	capa.layer = 60
	root.add_child(capa)
	barra_fondo.color = Color(0, 0, 0, .6)
	barra_fondo.size = Vector2(264, 16)
	barra_fondo.position = Vector2(444, 600)
	barra.color = Color(AMARILLO)
	barra.size = Vector2(0, 10)
	barra.position = Vector2(447, 603)
	for n in [barra_fondo, barra]:
		capa.add_child(n)
		n.hide()
	rotulo.position = Vector2(12, 8)
	rotulo.add_theme_font_size_override("font_size", 13)
	rotulo.modulate = Color(1, 1, 1, .8)
	capa.add_child(rotulo)
	ayuda.position = Vector2(12, 616)
	ayuda.add_theme_font_size_override("font_size", 14)
	ayuda.modulate = Color(1, 1, 1, .7)
	capa.add_child(ayuda)
	if perfil == "":
		var n = j.nico
		ayuda.text = (
			"%s caminar · %s correr · %s agacharse · %s (mantener) trabajar la tranca amarilla · %s linterna"
			% [
				n.movimiento,
				n.rotulo("correr"),
				n.nombre(n.tecla_agacharse()),
				n.rotulo("usar"),
				OS.get_keycode_string(_tecla_de_luz())
			]
		)
	velo.color = Color(0, 0, 0, 0)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(velo)


## Para revisar una partida desde arriba: cámara ortogonal sobre la arena, sin techo, con el grafo, Nico
## (verde) y Julián (rojo) marcados y el ambiente levantado. Es una vista de depuración, no del juego.
const CENITALES := {
	"estacion": [Vector3(.4, 0, .4), 11.5],
	"deposito": [Vector3(7.5, 0, 4.5), 12.0],
	"patio": [Vector3(7.5, 0, 4.5), 12.0],
	"sendero": [Vector3(-16, 0, 30), 46.0],
	"tajamar": [Vector3(-44.3, 0, 51.7), 19.0],
}


func _armar_cenital():
	for n in j.edificio.find_children("*", "MeshInstance3D", true, false):
		if n.global_position.y > 2.3 or (n.get_aabb().size.y * n.scale.y < .6 and n.global_position.y > 2.0):
			n.visible = false
	for n in j.mundo.get_children():
		if n is WorldEnvironment:
			n.environment.fog_enabled = false
	j.clima._base.ambiente = 1.1
	j.clima._pintar()
	camara_cenital = Camera3D.new()
	camara_cenital.projection = Camera3D.PROJECTION_ORTHOGONAL
	camara_cenital.near = .5
	camara_cenital.far = 60.0
	j.vista.add_child(camara_cenital)
	camara_cenital.rotation = Vector3(-PI / 2, 0, 0)
	camara_cenital.current = true
	j.g.box(j.nico, Vector3(0, 2.2, 0), Vector3(.5, .1, .5), "#40ff60", false, 3.0)
	j.g.box(j.nico, Vector3(0, 2.2, -.5), Vector3(.14, .1, .6), "#40ff60", false, 3.0)
	j.g.box(actor.raiz, Vector3(0, 2.3, 0), Vector3(.5, .1, .5), "#ff4030", false, 3.0)
	for a in ARENAS:
		for e in a.aristas:
			var p: Vector3 = a.nodos[e[0]]
			var q: Vector3 = a.nodos[e[1]]
			var m: MeshInstance3D = j.g.box(
				gris, (p + q) * .5 + Vector3.UP * .08, Vector3(p.distance_to(q), .02, .05), "#3a78c8", false, 1.5
			)
			m.rotation.y = atan2(-(q.z - p.z), q.x - p.x)
		if a.has("tranca"):
			j.g.box(gris, a.tranca[0] + Vector3.UP * 1.3, Vector3(.3, .05, .3), AMARILLO, false, 3.0)


func _tecla_de_luz() -> Key:
	return KEY_L if j.nico.tecla_agacharse() == KEY_F or KEY_F in j.nico.acciones.values() else KEY_F


# --- Grafo ---


func _preparar_grafo():
	nodos = arena.nodos
	dist = {}
	sig = {}
	for u in nodos:
		dist[u] = {}
		sig[u] = {}
		for v in nodos:
			dist[u][v] = 0.0 if u == v else INF
			sig[u][v] = v
	for e in arena.aristas:
		var d: float = nodos[e[0]].distance_to(nodos[e[1]])
		dist[e[0]][e[1]] = d
		dist[e[1]][e[0]] = d
	for k in nodos:
		for u in nodos:
			for v in nodos:
				if dist[u][k] + dist[k][v] < dist[u][v]:
					dist[u][v] = dist[u][k] + dist[k][v]
					sig[u][v] = sig[u][k]


func _pie() -> Vector3:
	return actor.raiz.position


## El punto del grafo más cercano a `p`: {p, a, b, d}.
func _proyectar(p: Vector3) -> Dictionary:
	var mejor := {"d": INF}
	var plano := Vector3(p.x, 0, p.z)
	for e in arena.aristas:
		if arena.has("afuera") and "afuera_p" in e:
			continue
		var x := Geometry3D.get_closest_point_to_segment(plano, nodos[e[0]], nodos[e[1]])
		var d := x.distance_to(plano)
		if d < mejor.d:
			mejor = {"p": x, "a": e[0], "b": e[1], "d": d}
	return mejor


## Metros por el grafo desde donde está Julián hasta un punto proyectado.
func _por_grafo(q: Dictionary) -> float:
	var pie := _pie()
	if (en.a == q.a and en.b == q.b) or (en.a == q.b and en.b == q.a):
		return pie.distance_to(q.p)
	var mejor := INF
	for s in [en.a, en.b]:
		for e in [q.a, q.b]:
			mejor = minf(mejor, pie.distance_to(nodos[s]) + dist[s][e] + nodos[e].distance_to(q.p))
	return mejor


func _andar(puntos: Array, velocidad: float):
	var camino: Array[Vector3] = []
	plan = []
	var desde := _pie()
	for p in puntos:
		if p.p.distance_to(desde) < .03:
			if p.id != "":
				en.a = p.id
				en.b = p.id
			continue
		camino.append(p.p)
		plan.append(p)
		desde = p.p
	actor.camino.assign(camino)
	actor.velocidad = velocidad
	actor.reculando = false
	actor.pegado = false
	actor.al_llegar = ""
	actor.quieto = ""
	_seguir_plan()


func _frenar():
	actor.camino.clear()
	plan = []


## Camino por el grafo hasta un nodo, saliendo por la punta de la arista que más conviene.
func _ir_a(destino: String, velocidad: float):
	var pie := _pie()
	var sale: String = en.a
	if en.a != en.b:
		var por_a: float = pie.distance_to(nodos[en.a]) + dist[en.a][destino]
		var por_b: float = pie.distance_to(nodos[en.b]) + dist[en.b][destino]
		sale = en.a if por_a <= por_b else en.b
		en = {"a": en.b if sale == en.a else en.a, "b": sale}
	var puntos := [{"p": nodos[sale], "id": sale}]
	var u := sale
	while u != destino:
		u = sig[u][destino]
		puntos.append({"p": nodos[u], "id": u})
	_andar(puntos, velocidad)


## Camino hasta un punto de una arista (el más cercano a Nico): sigue sobre el grafo hasta el final.
func _ir_a_punto(q: Dictionary, velocidad: float):
	var pie := _pie()
	if (en.a == q.a and en.b == q.b) or (en.a == q.b and en.b == q.a):
		_andar([{"p": q.p, "id": "", "a": en.a, "b": en.b}], velocidad)
		return
	var mejor := INF
	var par := [en.a, q.a]
	for s in [en.a, en.b]:
		for e in [q.a, q.b]:
			var d: float = pie.distance_to(nodos[s]) + dist[s][e] + nodos[e].distance_to(q.p)
			if d < mejor:
				mejor = d
				par = [s, e]
	if en.a != en.b:
		en = {"a": en.b if par[0] == en.a else en.a, "b": par[0]}
	var puntos := [{"p": nodos[par[0]], "id": par[0]}]
	var u: String = par[0]
	while u != par[1]:
		u = sig[u][par[1]]
		puntos.append({"p": nodos[u], "id": u})
	puntos.append({"p": q.p, "id": "", "a": par[1], "b": q.b if par[1] == q.a else q.a})
	_andar(puntos, velocidad)


## Lleva la cuenta de por qué arista va: lo que gente._mover ya consumió del camino sale del plan.
func _seguir_plan():
	while plan.size() > actor.camino.size():
		var hecho: Dictionary = plan.pop_front()
		if hecho.id != "":
			en.a = hecho.id
			en.b = hecho.id
		else:
			en.a = hecho.a
			en.b = hecho.b
	if not plan.is_empty():
		var sigue: Dictionary = plan[0]
		if sigue.id != "":
			en.b = sigue.id
		elif en.a == en.b:
			en.a = sigue.a
			en.b = sigue.b


func _en_camino() -> bool:
	return not actor.camino.is_empty()


# --- Vista ---


func _cabeza() -> Vector3:
	return j.nico.global_position + Vector3.UP * (j.nico.altura - j.nico._bajar)


func _pecho() -> Vector3:
	return j.nico.global_position + Vector3.UP * (1.22 - j.nico._bajar * .73)


## Nada sólido en el medio: el escenario (capa 1) y las tapas de vista (capa 64). Los vidrios no tapan.
func _libre(desde: Vector3, hasta: Vector3) -> bool:
	var espacio: PhysicsDirectSpaceState3D = j.mundo.get_world_3d().direct_space_state
	var excluir: Array[RID] = []
	for i in 5:
		var r := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(desde, hasta, 1 | CAPA_TAPA, excluir))
		if r.is_empty():
			return true
		if not gente._es_vidrio(r.collider):
			return false
		excluir.append(r.rid)
	return false


## Dentro del cono de la linterna de Julián y sin nada sólido en el medio.
func _alumbra(p: Vector3) -> bool:
	if not foco.visible:
		return false
	return _alumbra_desde(foco.global_position, -foco.global_basis.z, p)


func _alumbra_desde(o: Vector3, hacia: Vector3, p: Vector3) -> bool:
	var v := p - o
	if v.length() > PERCEPCION.alcance or v.length() < .05:
		return false
	if hacia.angle_to(v) > deg_to_rad(PERCEPCION.grados):
		return false
	return _libre(o, p)


func _luz_propia() -> bool:
	return luz_prendida


func _en_escondite() -> bool:
	var p := Vector2(j.nico.position.x, j.nico.position.z)
	for e in arena.escondites:
		if e[0].has_point(p) and (not e[1] or j.nico._bajar > .6):
			return true
	return false


func _plano(v: Vector3) -> float:
	return Vector2(v.x, v.z).length()


## La tabla PERCEPCION aplicada un paso. Devuelve lo que sumó (cero: nada lo delató).
func _percibir(dt: float) -> float:
	var n = j.nico
	var ojos: Vector3 = gente.cabeza_global("hombre")
	var cabeza := _cabeza()
	var pecho := _pecho()
	var d := _plano(n.global_position - _pie())
	var suma := 0.0
	var haz := _alumbra(cabeza) or _alumbra(pecho)
	_veo = false
	if haz:
		haz_encima += dt
		if not _en_escondite() or haz_encima > PERCEPCION.escondite_haz:
			suma += PERCEPCION.cono
			_veo = true
	else:
		haz_encima = 0.0
	if d < PERCEPCION.cerca_m and (_libre(ojos, cabeza) or _libre(ojos, pecho)):
		suma += PERCEPCION.cerca
		_veo = true
	if _luz_propia() and ojos.distance_to(cabeza) < PERCEPCION.luz_m and _libre(ojos, cabeza):
		suma += PERCEPCION.luz
		_veo = true
	var corre := _plano(n.velocity) > PERCEPCION.corre_ms
	if corre:
		suma *= PERCEPCION.corre
		if d < PERCEPCION.oido_m:
			_ruido(n.global_position)
	if suma > 0.0:
		alerta = minf(1.0, alerta + suma * dt)
		punto = n.global_position
		visto_hace = 0.0
	else:
		alerta = maxf(0.0, alerta - PERCEPCION.baja * dt)
		visto_hace += dt
	fila.visto = fila.get("visto", 0.0) + (dt if _veo else 0.0)
	# Lo que agacharse le ahorró: en el cono, tapado agachado, y parado lo habría visto.
	if not _veo and n._bajar > .6 and foco.visible:
		var base: Vector3 = n.global_position
		if _alumbra(base + Vector3.UP * n.altura) or _alumbra(base + Vector3.UP * 1.22):
			fila.agachado_salva = fila.get("agachado_salva", 0.0) + dt
	return suma


## Cualquier ruido lo lleva al nodo más cercano: no llena el medidor, lo pone a sospechar.
func _ruido(p: Vector3):
	if not activo or ciego > 0.0 or estado in ["persigue", "agarra", "guion"]:
		return
	if estado == "afuera":
		arena_entra = minf(arena_entra, t_arena + 2.5)
		return
	alerta = maxf(alerta, PERCEPCION.sospecha + .05)
	punto = p
	investiga = true


# --- Julián ---


func _poner_julian(nodo: String, mira: Vector3):
	var p: Vector3 = nodos[nodo]
	var hacia := mira - p
	gente.ubicar("hombre", p, atan2(hacia.x, hacia.z))
	actor.area.collision_layer = 0
	en = {"a": nodo, "b": nodo}
	plan = []
	foco.show()
	foco.shadow_enabled = arena.sombra
	activo = true


func _cambiar(a: String):
	if estado != a:
		_anotar("julian:" + a)
	estado = a
	espera = 0.0
	calma = 0.0


func _julian(dt: float):
	if not activo:
		if not arena.get("guion", false) and t_arena >= arena_entra:
			_poner_julian(arena.inicio, j.nico.global_position)
			rec_i = 0
			if arena.get("visto", false):
				alerta = .75
				punto = j.nico.global_position
				investiga = true
				_cambiar("sospecha")
			else:
				_cambiar("recorre")
		return
	_seguir_plan()
	fila[estado] = fila.get(estado, 0.0) + dt
	if ciego > 0.0:
		ciego -= dt
		alerta = 0.0
		if ciego <= 0.0:
			_retomar()
		return
	if estado == "agarra" or estado == "guion":
		return
	_percibir(dt)
	fila.alerta_max = maxf(fila.get("alerta_max", 0.0), alerta)
	if not desalojo and t_arena >= arena.maximo and estado != "afuera":
		desalojo = true
		_anotar("maximo")
	if desalojo:
		alerta = 1.0
		punto = j.nico.global_position
		visto_hace = 0.0
		if estado != "persigue":
			_cambiar("persigue")
	match estado:
		"afuera":
			_afuera()
		"recorre":
			_recorrer(dt)
		"sospecha":
			_sospechar(dt)
		"persigue":
			_perseguir(dt)


## Arena A: golpea el vidrio, alumbra por la ventanilla y a los 50 s entra. Si lo vio, entra cuando pasa a
## la ventanilla (0:25); si oyó la cerradura, ya mismo.
func _afuera():
	if alerta >= 1.0:
		arena_entra = minf(arena_entra, maxf(t_arena + 2.5, 25.0))
	if t_arena >= arena_entra:
		if not _en_camino() and en.a == "puerta":
			rec_i = 0
			_cambiar("recorre" if alerta < 1.0 else "persigue")
			return
		if not _en_camino() or plan.back().id != "puerta":
			var d: Dictionary = j.edificio.puertas.frente
			if not d.abierta:
				j.edificio.mover("frente", Vector3(0, 0, -9))
				j.sonido.play_fx("puerta_tension", Vector3(0, 1, -4))
				_anotar("entra")
			_ir_a("puerta", 1.6)
	elif t_arena >= 25.0 and en.a != "afuera_v" and not _en_camino():
		_ir_a("afuera_v", 1.1)
	if not _en_camino():
		actor.rumbo = 0.0


func _recorrer(dt: float):
	if alerta >= PERCEPCION.sospecha:
		_frenar()
		_cambiar("sospecha")
		return
	# Con el tiempo acorta: cada 30 s después del mínimo arranca por el nodo más cercano a Nico.
	if t_arena > arena.minimo:
		acorta += dt
		if acorta >= 30.0:
			acorta = 0.0
			rec_i = _recorrido_cerca(j.nico.global_position)
			_ir_a(arena.recorrido[rec_i], _paso())
			_anotar("acorta")
			return
	if _en_camino():
		return
	espera -= dt
	if espera > 0.0:
		return
	rec_i += 1
	if rec_i >= arena.recorrido.size():
		rec_i = 0
		vueltas += 1
	var nodo: String = arena.recorrido[rec_i]
	_ir_a(nodo, _paso())
	espera = arena.get("duda", {}).get(nodo, .7)


## La primera pasada del sendero la hace corriendo y frenándose; después busca al paso.
func _paso() -> float:
	return arena.primera if arena.has("primera") and vueltas == 0 and rec_i <= 5 else arena.paso


func _recorrido_cerca(p: Vector3) -> int:
	var mejor := 0
	var cerca := INF
	var plano := Vector3(p.x, 0, p.z)
	for i in arena.recorrido.size():
		var d: float = nodos[arena.recorrido[i]].distance_to(plano)
		if d < cerca:
			cerca = d
			mejor = i
	return mejor


func _sospechar(dt: float):
	if alerta >= 1.0:
		_cambiar("persigue")
		_replan = 0.0
		j.sonido.cuerpo("golpe_tension")
		return
	if investiga:
		investiga = false
		_ir_a_punto(_proyectar(punto), 1.6)
		espera = 2.5
		return
	if _en_camino():
		return
	var hacia := punto - _pie()
	actor.rumbo = atan2(hacia.x, hacia.z)
	espera -= dt
	calma = calma + dt if alerta < PERCEPCION.sospecha else 0.0
	if espera <= 0.0 and calma > 2.0:
		_retomar()


func _retomar():
	rec_i = _recorrido_cerca(_pie())
	investiga = false
	_cambiar("recorre")
	_ir_a(arena.recorrido[rec_i], _paso())


func _perseguir(dt: float):
	var n = j.nico
	var q := _proyectar(punto)
	var metros := _por_grafo(q)
	var cerca := _plano(n.global_position - _pie())
	if alerta >= 1.0 and metros < PERCEPCION.agarre_m and cerca < PERCEPCION.agarre_m + .8 and visto_hace < .5:
		if _puede_agarrar():
			_agarrar()
			return
	_replan -= dt
	if _replan <= 0.0:
		_replan = .4
		if metros > .4:
			_ir_a_punto(q, PERCEPCION.corrida)
	# Lo perdió: llega hasta donde lo vio por última vez, mira, y vuelve al recorrido.
	if alerta < PERCEPCION.sospecha and not desalojo:
		investiga = true
		_cambiar("sospecha")
	if desalojo and t_arena > arena.maximo + 25.0:
		_agarrar()


## Como mucho dos por arena: del primero zafa (si es antes del mínimo) y el segundo lo saca de la arena.
## Con --regla-tecnico vale la letra del técnico (§3.11): antes del mínimo sólo hay un agarre, y Julián
## queda encima de Nico sin poder hacer nada hasta que el mínimo pasa.
func _puede_agarrar() -> bool:
	if regla_tecnico and not arena.get("final", false) and not desalojo and t_arena < arena.minimo:
		return agarres_arena == 0
	return agarres_arena < 2


func _agarrar():
	_frenar()
	_cambiar("agarra")
	agarres += 1
	agarres_arena += 1
	fila.agarres = agarres_arena
	anclado = 2.0
	tranca_ruido = 0.0
	_anotar("agarre %d" % agarres)
	j.sonido.cuerpo("golpe_tension")
	if not linterna_perdida:
		# El primero de la noche: la linterna grande rueda y se apaga. Queda la pantalla del Nokio.
		linterna_perdida = true
		luz_prendida = false
		_anotar("pierde la linterna")
	_foto("agarre")


func _soltar():
	if arena.get("final", false):
		_capturar()
		return
	if desalojo or t_arena >= arena.minimo or agarres_arena >= 2:
		_pasar("agarre")
		return
	# Zafa: Julián lo pierde diez segundos y vuelve al recorrido.
	ciego = PERCEPCION.pierde_s
	alerta = 0.0
	_cambiar("pierde")


# --- Arena B: una línea de tiempo, un solo verbo ---


func _guion(dt: float):
	var t := t_arena - demora_guion
	var pasos := [0.0, 12.0, 22.0, 38.0, 49.5, 50.0, 90.0]
	if _guion_paso >= pasos.size() or t < pasos[_guion_paso]:
		if activo:
			_seguir_plan()
			fila.guion = fila.get("guion", 0.0) + dt
		return
	match _guion_paso:
		0:
			# Golpea la puerta de adentro.
			j.sonido.play_fx("puerta_tension", Vector3(5, 1.2, 2.6))
			_anotar("golpea adentro")
		1:
			_anotar("da la vuelta")
		2:
			rendija.show()
			rendija_luz.show()
			_anotar("luz bajo la puerta de servicio")
			_foto("rendija")
		3:
			rendija.hide()
			rendija_luz.hide()
			_anotar("vuelve")
		4:
			# La puerta de adentro cede: medio segundo de negro, no se anima.
			j.sonido.cuerpo("golpe_tension")
			_fundir(1.0, .05)
		5:
			puerta_gris.hide()
			_poner_julian("vano", nodos.armarios)
			_cambiar("guion")
			_ir_a("armarios", arena.paso)
			actor.rumbo = PI / 2
			_fundir(0.0, .45)
			_anotar("entra al depósito")
		6:
			# Al que no trabajó la puerta lo desaloja el grito: sale de un tirón.
			_anotar("desalojado")
			_pasar("desalojo")
	_guion_paso += 1


## El pasador sólo se trabaja con Julián ya adentro, en los armarios.
func _tranca_disponible() -> bool:
	if not arena.has("tranca"):
		return false
	if arena.get("guion", false):
		return activo and not _en_camino()
	return true


# --- Paso de arena ---


func _fundir(negro: float, dur: float):
	var t := create_tween()
	t.tween_property(velo, "color:a", negro, dur)
	return t


func _cerrar_fila(motivo: String):
	if fila.is_empty():
		return
	fila.dura = t_arena
	fila.sale = motivo
	filas.append(fila)
	fila = {}


func _entrar(i: int):
	arena_i = i
	arena = ARENAS[i]
	t_arena = 0.0
	agarres_arena = 0
	tranca = 0.0
	tranca_ruido = 0.0
	desalojo = false
	acorta = 0.0
	alerta = 0.0
	ciego = 0.0
	haz_encima = 0.0
	investiga = false
	visto_hace = 99.0
	_guion_paso = 0
	vueltas = 0
	activo = false
	estado = ""
	arena_entra = arena.entra
	fila = {"arena": arena.id}
	bot.modo = ""
	bot.ruta = []
	bot.refugio = -2
	bot.quiere = 0.0
	_preparar_grafo()
	gente.ocultar("hombre")
	foco.hide()
	plan = []
	var n = j.nico
	n.position = arena.nico[0]
	n.velocity = Vector3.ZERO
	var mira: Vector3 = arena.nico[1]
	n.rotation.y = atan2(-mira.x, -mira.z)
	n.cam.rotation.x = -.05
	j.adentro = j.interior(n.position)
	j.sonido.set_inside(j.adentro)
	demora_guion = 0.0
	if arena.get("guion", false):
		# Si salió de la estación antes de que Julián entrara, primero tiene que romper el vidrio y cruzar.
		var antes: Dictionary = filas.back() if not filas.is_empty() else {}
		if antes.get("arena", "") == "estacion" and not antes.get("entro", false):
			demora_guion = clampf(ARENAS[0].entra - antes.dura, 0.0, ARENAS[0].entra) + 8.0
	if arena.get("afuera", false):
		_poner_julian("afuera_p", Vector3(0, 0, 0))
		_cambiar("afuera")
	_anotar("arena " + arena.id)
	if not camara_cenital:
		j.clima._base.ambiente = AMBIENTE_AFUERA if arena.id in ["patio", "sendero", "tajamar"] else AMBIENTE
		j.clima._pintar()
	if camara_cenital:
		var c: Array = CENITALES[arena.id]
		camara_cenital.global_position = c[0] + Vector3.UP * 30.0
		camara_cenital.size = c[1]


func _pasar(motivo: String):
	if en_fundido or terminada:
		return
	en_fundido = true
	_anotar("sale por " + motivo)
	if arena.id == "estacion":
		fila.entro = estado != "afuera"
	_cerrar_fila(motivo)
	_frenar()
	await _fundir(1.0, .2).finished
	if arena_i + 1 >= ARENAS.size():
		_capturar()
		return
	_entrar(arena_i + 1)
	await create_timer(.3).timeout
	await _fundir(0.0, .2).finished
	en_fundido = false
	_foto("entra")


## La captura es un lugar: los dos al pie del paredón, la cámara anclada, y fin.
func _capturar():
	if terminada:
		return
	terminada = true
	_anotar("captura")
	_cerrar_fila("captura")
	_frenar()
	await _fundir(1.0, .25).finished
	var n = j.nico
	n.position = Vector3(-50.6, .08, 52.0)
	n.velocity = Vector3.ZERO
	gente.ubicar("hombre", Vector3(-49.2, 0, 52.0), -PI / 2)
	actor.area.collision_layer = 0
	foco.show()
	apunta = Vector3(-.9, -.5, .1).normalized()
	_mirar_a(gente.cabeza_global("hombre"), 1.0)
	await create_timer(.3).timeout
	await _fundir(0.0, .25).finished
	_foto("captura")
	await create_timer(2.5).timeout
	_resumen()
	if perfil != "":
		await _salir(0)
		return
	rotulo.text = "FIN · %s · %d agarres · Esc para salir" % [_mmss(reloj), agarres]
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _mirar_a(p: Vector3, peso: float):
	var n = j.nico
	var rumbo: Vector3 = p - n.cam.global_position
	var yaw := atan2(-rumbo.x, -rumbo.z)
	n.rotation.y = lerp_angle(n.rotation.y, yaw, peso)
	n.cam.rotation.x = lerpf(n.cam.rotation.x, atan2(rumbo.y, _plano(rumbo)), peso)


# --- El bucle propio ---


func _fisica():
	if j.pausa or terminada:
		return
	var dt := 1.0 / Engine.physics_ticks_per_second
	j.blanco = null
	reloj += dt
	var n = j.nico
	var orden := _automata(dt) if perfil != "" else _teclas()
	if en_fundido:
		n._desplazar(dt, Vector3.ZERO, 0.0)
		return
	t_arena += dt
	if anclado > 0.0:
		# Agarre: la cámara anclada a Julián dos segundos. Nico no se mueve.
		anclado -= dt
		_mirar_a(gente.cabeza_global("hombre"), minf(1.0, dt * 9.0))
		n.cam.rotation.x += sin(reloj * 31.0) * .004
		n._desplazar(dt, Vector3.ZERO, 0.0)
		if anclado <= 0.0:
			_soltar()
		return
	if orden.luz:
		luz_prendida = not luz_prendida
	linterna.visible = luz_prendida and not linterna_perdida
	nokio.visible = luz_prendida and linterna_perdida
	_mover(dt, orden)
	_tranca(dt, orden.usar)
	if arena.get("guion", false):
		_guion(dt)
	_julian(dt)
	if arena.get("final", false) and activo and estado != "agarra":
		# Al pie del paredón, con Julián encima y viéndolo: ya está.
		var p := Vector2(n.position.x, n.position.z)
		if CAPTURA.has_point(p) and _veo and _plano(n.global_position - _pie()) < 6.0:
			_agarrar()
	_fotos_de_ritmo(dt)
	if depurar and perfil != "" and int(reloj) != int(reloj - dt):
		print(
			(
				"TRAZA %s nico (%.1f, %.1f) baja %.1f · julián (%.1f, %.1f) %s %s→%s alerta %.2f · bot %s %d"
				% [
					_mmss(reloj),
					n.position.x,
					n.position.z,
					n._bajar,
					_pie().x,
					_pie().z,
					estado,
					en.a,
					en.b,
					alerta,
					bot.modo,
					bot.refugio
				]
			)
		)


func _teclas() -> Dictionary:
	var n = j.nico
	var luz := Input.is_physical_key_pressed(_tecla_de_luz())
	var cambia := luz and not _tecla_luz
	_tecla_luz = luz
	var f2 := Input.is_physical_key_pressed(KEY_F2)
	if f2 and not _tecla_depurar:
		depurar = not depurar
	_tecla_depurar = f2
	var giro: Vector2 = n.direccion_mirada()
	if n.invertir_y:
		giro.y = -giro.y
	n.girar_vista(giro / Engine.physics_ticks_per_second * 1.97 / n.sensibilidad)
	return {
		"marcha": n.direccion_marcha(),
		"correr": n.apretada("correr"),
		"agachar": Input.is_physical_key_pressed(n.tecla_agacharse()),
		"usar": n.apretada("usar"),
		"luz": cambia,
	}


## Lo mismo que nico.caminar(), con la orden venida de las teclas o del autómata.
func _mover(dt: float, orden: Dictionary):
	var n = j.nico
	n.agachado = orden.agachar
	n._bajar = move_toward(n._bajar, .82 if n.agachado else 0.0, 2.3 * dt)
	var velocidad := 3.65 if orden.correr else 2.04
	var antes: Vector3 = n.position
	n._desplazar(dt, orden.marcha, .95 if n.agachado else velocidad)
	# El tala caído se pasa agachado.
	if arena.id == "sendero" and n._bajar < .55 and absf(n.position.x - TALA_CAIDO.x) < 3.4:
		if (antes.z - TALA_CAIDO.z) * (n.position.z - TALA_CAIDO.z) < 0.0 or absf(n.position.z - TALA_CAIDO.z) < .3:
			n.position.z = TALA_CAIDO.z + (-.32 if antes.z < TALA_CAIDO.z else .32)
	n.position = _cercar(n.position)
	j.adentro = j.interior(n.position)
	fila.corre = fila.get("corre", 0.0) + (dt if _plano(n.velocity) > PERCEPCION.corre_ms else 0.0)
	fila.agachado = fila.get("agachado", 0.0) + (dt if n._bajar > .6 else 0.0)
	fila.con_luz = fila.get("con_luz", 0.0) + (dt if luz_prendida else 0.0)


## El cerco de la arena: Nico no sale de la unión de sus rectángulos y cápsulas.
func _cercar(p: Vector3) -> Vector3:
	if arena.zona.is_empty():
		return p
	var mejor := p
	var cerca := INF
	for z in arena.zona:
		var q := p
		if z is Rect2:
			if z.has_point(Vector2(p.x, p.z)):
				return p
			q.x = clampf(p.x, z.position.x, z.end.x)
			q.z = clampf(p.z, z.position.y, z.end.y)
		else:
			var eje := Geometry3D.get_closest_point_to_segment(Vector3(p.x, 0, p.z), z[0], z[1])
			var fuera := Vector3(p.x - eje.x, 0, p.z - eje.z)
			if fuera.length() <= z[2]:
				return p
			var borde: Vector3 = eje + fuera.normalized() * z[2]
			q.x = borde.x
			q.z = borde.z
		var d := _plano(q - p)
		if d < cerca:
			cerca = d
			mejor = q
	return mejor


## Trancas visibles y lentas: mantener la tecla de usar, de cerca y mirándola. Suelta, queda a medio hacer.
func _tranca(dt: float, usar: bool):
	var ver := false
	if _tranca_disponible():
		var n = j.nico
		var manos: Vector3 = arena.tranca[0]
		var cerca := _plano(manos - n.global_position) < 1.35
		var hacia: Vector3 = manos - n.cam.global_position
		var mira: bool = (-n.cam.global_basis.z).dot(hacia.normalized()) > .55
		ver = cerca
		# Con Julián encima no hay manos para la tranca.
		var encima: bool = activo and alerta >= 1.0 and _plano(n.global_position - _pie()) < 4.0 and estado != "guion"
		if cerca and mira and usar and not encima:
			tranca += dt
			tranca_ruido -= dt
			fila.en_tranca = fila.get("en_tranca", 0.0) + dt
			if tranca_ruido <= 0.0:
				tranca_ruido = 1.0
				j.sonido.play_fx("puerta_tension", manos)
				if _plano(manos - _pie()) < PERCEPCION.tranca_oido_m or estado == "afuera":
					_ruido(manos)
				if tranca < .1:
					_foto("tranca")
			if tranca >= arena.tranca[2]:
				_pasar("tranca")
	barra_fondo.visible = ver and not en_fundido
	barra.visible = barra_fondo.visible
	if ver:
		barra.size.x = 258.0 * clampf(tranca / arena.tranca[2], 0.0, 1.0)


func _cuadro():
	if j == null or foco == null:
		return
	# El menú de pausa vive en el HUD, que durante la partida va oculto.
	j.hud.visible = j.pausa
	if foco.visible:
		_apuntar(process_frame_dt())
	if depurar or perfil != "":
		rotulo.text = (
			"%s · %s %s · julián %s · alerta %.2f · agarres %d · tranca %.1f%s"
			% [
				_mmss(reloj),
				arena.get("id", ""),
				_mmss(t_arena),
				estado if activo else "—",
				alerta,
				agarres,
				tranca,
				" · " + perfil if perfil != "" else ""
			]
		)
	elif not terminada:
		rotulo.text = ""
	if reloj > 12.0:
		ayuda.text = ""


func process_frame_dt() -> float:
	return root.get_process_delta_time()


## Hacia dónde alumbra: barre al caminar, clava el haz en lo último que lo delató.
func _apuntar(dt: float):
	var origen: Vector3 = actor.munecas[1].global_position
	var rumbo: float = actor.raiz.rotation.y
	var quiere := Vector3(sin(rumbo), -.12, cos(rumbo))
	match estado:
		"recorre", "afuera", "guion":
			var barrido := sin(reloj * 1.25) * (.6 if estado == "afuera" else .5)
			quiere = Vector3(sin(rumbo + barrido), -.13, cos(rumbo + barrido))
		"sospecha", "persigue":
			quiere = (punto + Vector3.UP * .9 - origen).normalized()
		"pierde", "agarra":
			quiere = Vector3(sin(rumbo), -.7, cos(rumbo))
	if not terminada:
		apunta = apunta.slerp(quiere.normalized(), minf(1.0, dt * 5.0)).normalized()
	# Un palmo adelante de la mano: si no, la mano le hace sombra a su propio haz.
	origen += apunta * .28 + Vector3.UP * .04
	foco.global_position = origen
	var arriba := Vector3.UP if absf(apunta.y) < .95 else Vector3.RIGHT
	foco.look_at(origen + apunta, arriba)


# --- Autómata: las tres partidas ---


func _orden() -> Dictionary:
	return {"marcha": Vector3.ZERO, "correr": false, "agachar": false, "usar": false, "luz": false}


func _automata(dt: float) -> Dictionary:
	var o := _orden()
	if perfil == "quieto" or en_fundido or anclado > 0.0 or arena.is_empty():
		return o
	if perfil == "corredor":
		return _corredor(o)
	return _escondido(o, dt)


## El que corre: derecho a la tranca, de pie, con la linterna prendida, y no la suelta.
func _corredor(o: Dictionary) -> Dictionary:
	if not arena.has("tranca"):
		_bot_ir(o, Vector3(-49.0, 0, 52.0), true, false)
		return o
	if _bot_ir(o, arena.tranca[1], true, false):
		_bot_mirar(arena.tranca[0])
		o.usar = true
	return o


## Lo que un jugador lee del cono: el haz viene para ese lado, de cerca y sin nada en el medio.
func _amenaza_en(pie: Vector3) -> bool:
	if not activo or ciego > 0.0 or estado == "guion":
		return false
	var cabeza: Vector3 = pie + Vector3.UP * (j.nico.altura - .82)
	var mano: Vector3 = foco.global_position
	var v := cabeza - mano
	if v.length() > 13.0 or apunta.angle_to(v) > deg_to_rad(38.0):
		return false
	return _libre(mano, cabeza)


## El que se esconde: apaga la linterna, se mueve agachado cuando lo tiene cerca, trabaja la tranca sólo
## con Julián lejos y de espaldas, y cuando el haz viene para su lado se va al refugio que le queda tapado.
func _escondido(o: Dictionary, dt: float) -> Dictionary:
	var n = j.nico
	if luz_prendida:
		o.luz = true
	# Sin dónde meterse (el patio), corre como cualquiera.
	if arena.refugios.is_empty():
		return _corredor(o)
	var vivo: bool = activo and ciego <= 0.0 and estado != "guion"
	var lejos := 99.0
	if activo:
		lejos = _plano(n.global_position - _pie())
	var amenaza: bool = vivo and (alerta > .2 or lejos < 7.0 or _amenaza_en(n.global_position))
	bot.seguro = 0.0 if amenaza else bot.seguro + dt
	var hay_tranca: bool = arena.has("tranca") and _tranca_disponible()
	var quiere := hay_tranca
	if hay_tranca and vivo:
		quiere = (
			not _amenaza_en(arena.tranca[1])
			and _plano(arena.tranca[1] - _pie()) > 8.0
			and _riesgo_de_ruta(arena.tranca[1]) < 1.0
		)
	if activo and ciego > 0.0:
		# Zafó: se aleja y se esconde, no aprovecha para trabajar la tranca al lado de él.
		quiere = false
	bot.quiere = bot.quiere + dt if quiere else 0.0
	match bot.modo:
		"":
			bot.modo = "tranca" if quiere else "refugio"
		"tranca":
			if not hay_tranca or (amenaza and ciego <= 0.0) or (activo and ciego > 0.0):
				bot.modo = "refugio"
				bot.pensar = 0.0
		"refugio":
			if bot.quiere > 1.5 and bot.seguro > 2.0:
				bot.modo = "tranca"
	# Corre sólo si Julián todavía no está; con él lejos camina, y de cerca va agachado.
	var rapido: bool = not activo
	var agachado: bool = activo and lejos < 9.0
	if bot.modo == "tranca":
		if _bot_ir(o, arena.tranca[1], rapido, agachado):
			_bot_mirar(arena.tranca[0])
			o.usar = true
			o.agachar = true
		return o
	bot.pensar -= dt
	if bot.pensar <= 0.0 or bot.refugio < -1:
		bot.pensar = .4
		bot.refugio = _mejor_refugio()
	if bot.refugio < 0:
		# Ningún lugar mejor que este: quieto y agachado.
		bot.ruta = []
		o.agachar = true
		return o
	if _bot_ir(o, arena.refugios[bot.refugio], rapido or ciego > 0.0, agachado and ciego <= 0.0):
		o.agachar = true
	return o


## Cuánto se expone yendo hasta un punto: pasar a menos de tres metros de Julián o cruzarle el haz.
func _riesgo_de_ruta(destino: Vector3) -> float:
	if not activo or estado == "guion" or ciego > 0.0:
		return 0.0
	var pie: Vector3 = j.nico.global_position
	var ruta: Array = [pie]
	ruta.append_array(_ruta_bot(pie, destino))
	var riesgo := 0.0
	var julian := _pie()
	var mano: Vector3 = foco.global_position
	for i in ruta.size() - 1:
		var pasos := maxi(1, int(_plano(ruta[i + 1] - ruta[i]) / .9))
		for k in range(1, pasos + 1):
			var p: Vector3 = ruta[i].lerp(ruta[i + 1], float(k) / pasos)
			var d := _plano(p - julian)
			if d < 3.0:
				riesgo += 4.0
			var cabeza: Vector3 = Vector3(p.x, j.nico.altura - .82, p.z)
			if d < 12.0 and apunta.angle_to(cabeza - mano) < deg_to_rad(50.0) and _libre(mano, cabeza):
				riesgo += 1.0
	return riesgo


## El refugio tapado desde donde está Julián y desde donde va a estar, lejos de él, camino a la tranca y
## al que se llega sin cruzársele. -1: quedarse donde está.
func _mejor_refugio() -> int:
	var n = j.nico
	var mejor := -1
	var nota := -INF
	for i in range(-1, arena.refugios.size()):
		var r: Vector3 = n.global_position if i < 0 else arena.refugios[i]
		var v := -.4 * _plano(r - n.global_position)
		if arena.has("tranca"):
			v -= .12 * _plano(r - arena.tranca[1])
		if activo and estado != "guion":
			var cabeza: Vector3 = Vector3(r.x, n.altura - .82, r.z)
			var ojos: Vector3 = gente.cabeza_global("hombre")
			if not _libre(ojos, cabeza) and not _libre(foco.global_position, cabeza):
				v += 8.0
			if not plan.is_empty() and not _libre(plan[0].p + Vector3.UP * .9, cabeza):
				v += 4.0
			v += minf(_plano(r - _pie()), 10.0) * .6
			# Lo que ya se le conoce del recorrido: no meterse donde va a pasar en los próximos nodos.
			if estado == "recorre":
				for k in [1, 2, 3]:
					var q: Vector3 = nodos[arena.recorrido[(rec_i + k) % arena.recorrido.size()]]
					if _plano(q - r) < 2.6:
						v -= 6.0
					elif _libre(q + Vector3.UP * .9, cabeza):
						v -= 2.5
			if i >= 0:
				v -= 3.0 * _riesgo_de_ruta(r)
		elif i < 0:
			v -= 3.0
		if i == bot.refugio:
			v += 1.5
		if v > nota:
			nota = v
			mejor = i
	return mejor


func _bot_mirar(p: Vector3):
	_mirar_a(p, .3)


## Camina hacia un punto: derecho si no hay nada en el medio, si no por los nodos del grafo. Devuelve
## true al llegar.
func _bot_ir(o: Dictionary, destino: Vector3, correr: bool, agachar: bool) -> bool:
	var n = j.nico
	var pie: Vector3 = n.global_position
	if _plano(destino - pie) < .28:
		bot.ruta = []
		return true
	if bot.ruta.is_empty() or bot.destino.distance_to(destino) > .05:
		bot.destino = destino
		bot.ruta = _ruta_bot(pie, destino)
	while bot.ruta.size() > 1 and _plano(bot.ruta[0] - pie) < .35:
		bot.ruta.pop_front()
	var hacia: Vector3 = bot.ruta[0] - pie
	hacia.y = 0.0
	var yaw := atan2(-hacia.x, -hacia.z)
	n.rotation.y = lerp_angle(n.rotation.y, yaw, .25)
	n.cam.rotation.x = lerpf(n.cam.rotation.x, -.08, .1)
	if absf(wrapf(yaw - n.rotation.y, -PI, PI)) < .6:
		o.marcha = Vector3(0, 0, -1)
	o.correr = correr
	o.agachar = agachar
	# El tala caído: agachado un par de metros antes y después.
	if arena.id == "sendero" and absf(pie.x - TALA_CAIDO.x) < 3.4 and absf(pie.z - TALA_CAIDO.z) < 1.3:
		o.agachar = true
	return false


func _paso_libre(a: Vector3, b: Vector3) -> bool:
	var espacio: PhysicsDirectSpaceState3D = j.mundo.get_world_3d().direct_space_state
	var lado := (b - a).normalized().cross(Vector3.UP) * .27
	for alto in [.35, 1.0]:
		for c in [-1.0, 1.0]:
			var ini: Vector3 = Vector3(a.x, alto, a.z) + lado * c
			var fin: Vector3 = Vector3(b.x, alto, b.z) + lado * c
			if not espacio.intersect_ray(PhysicsRayQueryParameters3D.create(ini, fin, 1)).is_empty():
				return false
	return true


func _ruta_bot(pie: Vector3, destino: Vector3) -> Array:
	var recto: bool = arena.zona.is_empty() or _plano(destino - pie) < 5.0
	if recto and _paso_libre(pie, destino):
		return [destino]
	var sale := ""
	var llega := ""
	var d_sale := INF
	var d_llega := INF
	for id in nodos:
		if id.begins_with("afuera"):
			continue
		var p: Vector3 = nodos[id]
		if _plano(p - pie) < d_sale and (not arena.zona.is_empty() or _paso_libre(pie, p)):
			d_sale = _plano(p - pie)
			sale = id
		if _plano(p - destino) < d_llega and (not arena.zona.is_empty() or _paso_libre(p, destino)):
			d_llega = _plano(p - destino)
			llega = id
	if sale == "" or llega == "":
		return [destino]
	var ruta := [nodos[sale]]
	var u := sale
	while u != llega:
		u = sig[u][llega]
		ruta.append(nodos[u])
	ruta.append(destino)
	# No retroceder hasta un nodo que queda a la espalda del destino.
	while ruta.size() > 2 and _plano(ruta[1] - pie) < _plano(ruta[1] - ruta[0]) and _paso_libre(pie, ruta[1]):
		ruta.pop_front()
	return ruta


# --- Registro ---


func _mmss(s: float) -> String:
	return "%d:%02d" % [int(s) / 60, int(s) % 60]


func _anotar(texto: String):
	var linea := "GRIS %s %s[%s] %s" % [_mmss(reloj), arena.get("id", ""), _mmss(t_arena), texto]
	eventos.append(linea)
	print(linea)


func _foto(nombre: String):
	if not con_ventana or perfil == "":
		return
	if nombre == "agarre":
		# Que la cámara anclada llegue a girar hasta él.
		await create_timer(.6).timeout
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	_foto_n += 1
	var ruta := salida.path_join("%02d_%s_%s_%s.png" % [_foto_n, _mmss(reloj).replace(":", "m"), arena.id, nombre])
	if cenital:
		img.resize(768, 432, Image.INTERPOLATE_BILINEAR)
		ruta = salida.path_join("%03d.jpg" % _foto_n)
		img.save_jpg(ruta, .8)
		return
	img.save_png(ruta)


func _fotos_de_ritmo(dt: float):
	_foto_t += dt
	if _foto_t >= (2.0 if cenital else 45.0):
		_foto_t = 0.0
		_foto("ritmo")


func _resumen():
	var lineas := ["PARTIDA %s · total %s (%.0f s) · agarres %d" % [perfil, _mmss(reloj), reloj, agarres]]
	for f in filas:
		(
			lineas
			. append(
				(
					(
						"  %-9s dura %5.0f s · sale por %-8s · agarres %d · visto %4.0f s · alerta máx %.2f · tranca %4.1f s"
						% [
							f.arena,
							f.dura,
							f.sale,
							f.get("agarres", 0),
							f.get("visto", 0.0),
							f.get("alerta_max", 0.0),
							f.get("en_tranca", 0.0)
						]
					)
					+ (
						" · corre %3.0f s · agachado %3.0f s (tapado por agacharse %3.0f s) · con luz %3.0f s"
						% [
							f.get("corre", 0.0),
							f.get("agachado", 0.0),
							f.get("agachado_salva", 0.0),
							f.get("con_luz", 0.0)
						]
					)
					+ (
						" · julián: recorre %.0f, sospecha %.0f, persigue %.0f"
						% [f.get("recorre", 0.0), f.get("sospecha", 0.0), f.get("persigue", 0.0)]
					)
				)
			)
		)
	for l in lineas:
		print(l)
	if perfil != "":
		var archivo := FileAccess.open(salida.path_join("resumen.txt"), FileAccess.WRITE)
		archivo.store_string("\n".join(lineas) + "\n\n" + "\n".join(eventos) + "\n")
		archivo.close()


func _salir(codigo: int):
	await create_timer(.3).timeout
	await j.apagar_audio_de_prueba()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(get_meta(&"tn_archivo_ajustes")))
	print("GRIS OK")
	quit(codigo)


# --- Banco: coberturas y oscuridad, sin partida ---


func _banco():
	physics_frame.connect(_asentar)
	if camara_cenital:
		# Las plantas de cada arena con su grafo, para quien arme el fondo de verdad.
		for id in ["estacion", "patio", "sendero", "tajamar"]:
			var c: Array = CENITALES[id]
			camara_cenital.global_position = c[0] + Vector3.UP * 30.0
			camara_cenital.size = c[1]
			for i in 12:
				await process_frame
			await RenderingServer.frame_post_draw
			var img: Image = j.vista.get_texture().get_image()
			img.resize(1152, 648, Image.INTERPOLATE_NEAREST)
			img.save_png(salida.path_join("planta_%s.png" % id))
		physics_frame.disconnect(_asentar)
		return
	var lineas: Array = []
	# 0. Cada arista del grafo, pisable de ida y de vuelta con las puertas como quedan en la persecución.
	puerta_gris.hide()
	puerta_gris.get_child(1).process_mode = Node.PROCESS_MODE_DISABLED
	await physics_frame
	await physics_frame
	for a in ARENAS:
		var malas: Array = []
		for e in a.aristas:
			var p: Vector3 = a.nodos[e[0]]
			var q: Vector3 = a.nodos[e[1]]
			var piso: float = .03 if a.id in ["sendero", "tajamar"] else 0.0
			p.y = piso
			q.y = piso
			if "afuera_p" in e and "puerta" in e:
				continue
			if not gente._pisable(p, q) or not gente._pisable(q, p):
				malas.append("%s–%s" % e)
		lineas.append(
			(
				"GRAFO %-9s %2d nodos · %2d aristas · no pisables: %s"
				% [a.id, a.nodos.size(), a.aristas.size(), ", ".join(malas) if not malas.is_empty() else "ninguna"]
			)
		)
	puerta_gris.get_child(1).process_mode = Node.PROCESS_MODE_INHERIT
	puerta_gris.show()
	lineas.append("BANCO · el haz centrado en Nico desde cada nodo a menos de 11 m: ¿lo ve?")
	# 1. La estación: Nico en los pasillos, de pie y agachado.
	arena = ARENAS[0]
	_preparar_grafo()
	var puntos: Array = []
	for x in [-4.1, -3.4, -2.7, -2.0]:
		for z in [-2.4, -.5, 1.12]:
			puntos.append(Vector3(x, 0, z))
	for x in [-2.2, -1.0, .4]:
		puntos.append(Vector3(x, 0, 3.3))
	lineas.append(await _medir_tapas("estación, entre góndolas y detrás del mostrador", puntos))
	# 2. El fondo: Nico en cada cobertura y, de control, en medio del sendero.
	arena = ARENAS[3]
	_preparar_grafo()
	for c in COBERTURAS.slice(0, 10):
		var pie := Vector3(c[1].x, 0, c[1].z)
		if c[4]:
			# Detrás de un tronco: del lado que no da al sendero.
			var eje: Vector3 = _proyectar(pie).p
			pie += (pie - eje).normalized() * .75
		lineas.append(await _medir_tapas("sendero, " + c[0], [pie]))
	lineas.append(await _medir_tapas("sendero, a la vista (control)", [Vector3(-13, 0, 30), Vector3(-24, 0, 39)]))
	arena = ARENAS[4]
	_preparar_grafo()
	for c in COBERTURAS.slice(10):
		lineas.append(await _medir_tapas("tajamar, " + c[0], [Vector3(c[1].x, 0, c[1].z)]))
	gente.ocultar("hombre")
	foco.hide()
	if con_ventana:
		lineas.append_array(await _medir_oscuridad())
	physics_frame.disconnect(_asentar)
	for l in lineas:
		print(l)
	var archivo := FileAccess.open(salida.path_join("banco.txt"), FileAccess.WRITE)
	archivo.store_string("\n".join(lineas) + "\n")
	archivo.close()


func _asentar():
	j.nico._desplazar(1.0 / Engine.physics_ticks_per_second, Vector3.ZERO, 0.0)


## Julián parado en cada nodo con el haz clavado en Nico: cuántas veces lo ve de pie y cuántas agachado.
func _medir_tapas(nombre: String, puntos: Array) -> String:
	var n = j.nico
	var pares := 0
	var de_pie := 0
	var agachado := 0
	for id in nodos:
		if id.begins_with("afuera"):
			continue
		for p in puntos:
			var d: float = _plano(nodos[id] - p)
			if d > PERCEPCION.alcance - .5 or d < 1.7:
				continue
			gente.ubicar("hombre", nodos[id], atan2(p.x - nodos[id].x, p.z - nodos[id].z))
			await process_frame
			var mano: Vector3 = actor.munecas[1].global_position
			pares += 1
			for postura in [0.0, .82]:
				var cabeza: Vector3 = p + Vector3.UP * (n.altura - postura)
				var pecho: Vector3 = p + Vector3.UP * (1.22 - postura * .73)
				var ve := false
				for blanco in [cabeza, pecho]:
					if _alumbra_desde(mano, (blanco - mano).normalized(), blanco):
						ve = true
				if ve and postura == 0.0:
					de_pie += 1
				elif ve:
					agachado += 1
	return "  %-48s pares %3d · de pie lo ve %3d · agachado lo ve %3d" % [nombre, pares, de_pie, agachado]


## Lo que se ve en pantalla: brillo medio (0 a 1) y parte de la imagen por encima del negro.
func _medir_oscuridad() -> Array:
	var n = j.nico
	var lineas: Array = ["OSCURIDAD · brillo medio y % de la imagen que se distingue del negro (> 0,06)"]
	var vistas := [
		["sendero_cota30", Vector3(-11.5, .08, 28.8), Vector3(-18, 1.0, 34), 3],
		["bajo_cota48", Vector3(-27, .08, 41.5), Vector3(-37, 1.0, 48.7), 3],
		["salon_desde_caja", Vector3(-.17, .04, 4.27), Vector3(-.5, 1.0, -3), 0],
		["salon_entre_gondolas", Vector3(-2.8, .04, -.5), Vector3(.5, .9, -.5), 0],
		["salon_cono_de_costado", Vector3(3.3, .04, -3.3), Vector3(-2.5, .7, -.3), 0],
	]
	for v in vistas:
		arena = ARENAS[v[3]]
		_preparar_grafo()
		n.position = v[1]
		n.velocity = Vector3.ZERO
		var rumbo: Vector3 = v[2] - (v[1] + Vector3.UP * n.altura)
		n.rotation.y = atan2(-rumbo.x, -rumbo.z)
		n.cam.rotation.x = atan2(rumbo.y, _plano(rumbo))
		j.adentro = j.interior(n.position)
		var base: float = AMBIENTE if v[3] == 0 else AMBIENTE_AFUERA
		for luz in ["nada", "nokio", "linterna", "julian", "ambiente_10", "ambiente_20", "ambiente_60"]:
			if luz.begins_with("ambiente") and v[3] == 0:
				continue
			linterna.visible = luz == "linterna"
			nokio.visible = luz == "nokio"
			j.clima._base.ambiente = float(luz.get_slice("_", 1)) / 100.0 if luz.begins_with("ambiente") else base
			j.clima._pintar()
			if luz == "julian":
				# Julián a nueve metros (o en la punta del pasillo), con el haz barriendo hacia Nico.
				var lejos: Vector3 = v[1] + Vector3(rumbo.x, 0, rumbo.z).normalized() * 9.0
				if v[0] == "salon_entre_gondolas":
					n._bajar = .82
					lejos = Vector3(-.9, 0, 1.12)
				if v[0] == "salon_cono_de_costado":
					lejos = Vector3(-.9, 0, -.5)
				var q := _proyectar(lejos)
				gente.ubicar("hombre", q.p, atan2(v[1].x - q.p.x, v[1].z - q.p.z))
				foco.show()
				foco.shadow_enabled = arena.sombra
				estado = "sospecha"
				punto = v[1]
				if v[0] == "salon_entre_gondolas":
					punto = Vector3(-2.8, 0, 1.12)
				if v[0] == "salon_cono_de_costado":
					punto = Vector3(-4.0, 0, -.5)
					gente.ubicar("hombre", q.p, -PI / 2)
				process_frame.connect(_cuadro_banco)
			for i in 20:
				await process_frame
			await RenderingServer.frame_post_draw
			var img: Image = j.vista.get_texture().get_image()
			var suma := 0.0
			var claros := 0
			var total := 0
			for y in range(0, img.get_height(), 2):
				for x in range(0, img.get_width(), 2):
					var l := img.get_pixel(x, y).get_luminance()
					suma += l
					total += 1
					if l > .06:
						claros += 1
			lineas.append(
				"  %-22s %-9s brillo %.3f · se distingue %3d %%" % [v[0], luz, suma / total, 100 * claros / total]
			)
			img.resize(1152, 648, Image.INTERPOLATE_NEAREST)
			img.save_png(salida.path_join("%s_%s.png" % [v[0], luz]))
			if luz == "julian":
				process_frame.disconnect(_cuadro_banco)
				gente.ocultar("hombre")
				foco.hide()
				n._bajar = 0.0
	return lineas


func _cuadro_banco():
	_apuntar(root.get_process_delta_time())
