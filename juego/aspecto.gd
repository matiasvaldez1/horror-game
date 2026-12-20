extends Node
const Copy = preload("res://copy.gd")
const Superficies = preload("res://aspecto_superficies.gd")
const Aire = preload("res://aspecto_aire.gd")
const Filtro = preload("res://aspecto_filtro.gd")
## Capa de aspecto: lo que le da aire, mugre y revelado a un mundo de cajas de color plano, sin tocar
## cómo se arma. Tres partes, cada una en su archivo:
##   aspecto_superficies.gd  mugre, chorreaduras y zócalo sobre el revoque del pueblo;
##   aspecto_aire.gd         oclusión y mugre por profundidad, bruma baja, conos de luz, bichos, el
##                           recorte de lo que se tiene en la mano y el contraluz de quien está enfrente;
##   aspecto_filtro.gd       el revelado final, uno por look, a la resolución de la ventana.
## Las dos primeras son comunes a los tres looks. El look se elige en Ajustes → Imagen → Aspecto
## (`valores.aspecto`) y cambia el revelado y la resolución de la vista 3D:
##   Retro    de fábrica. La vista entera por una cámara de cinta: lente que curva los bordes, luz blanda,
##            color corrido, renglones, temblor, grano, negros lechosos y blancos con hombro;
##   Sobrio   la vista entera (576x324), nítida: cada fuente con su color, grano fino y viñeta leve;
##   Cinta    la vista entera: cámara de mano digital de 2006, con su color en bloques, sus blancos
##            recortados, la estela del sensor, el ruido de ganancia y el peine al girar;
##   Consola  cinco sextos (480x270): píxel entero, tramado de 4x4 y cinco bits por canal.
## La barra «Intensidad del filtro» (`valores.filtro`, 0 a 100) escala el filtro final de los tres.
## Sigue el perfil del equipo (equipo.gd: la clave `aspecto` de PERFILES, que sale de la calidad elegida
## o de la automática): en Baja no hay velo (oclusión, mugre, bruma), conos ni bichos, y Sobrio va por el
## camino corto del revelado; en Mínima tampoco hay desenfoque. Quedan el recorte, el contraluz y la
## mugre del pueblo. La vista 3D es de equipo.gd: el look la achica con `equipo.factor()`.
##
## Ganchos en archivos ajenos, cada uno marcado con «gancho de aspecto.gd»:
##   turno.gd    _ready(): `preload("res://aspecto.gd").new().montar(self)`, antes de precalentar;
##   luces.gd    calidad(): `get_tree().call_group(&"aspecto", "calidad", nivel)`;
##   equipo.gd   la clave `aspecto` de cada perfil;
##   ajustes.gd  la constante `Aspecto`, los valores `aspecto` y `filtro` en INICIAL, el selector y la
##               barra en montar() y las etiquetas de los looks en refrescar().
## La lista completa, con lo que la capa lee sin editar, está en docs/diseno/ASPECTO-4.0.md.
## Con `-- --sin-aspecto` el nodo queda inerte: el juego se ve como antes de la capa (para comparar).

## modo: camino del sombreador de revelado. escala: fracción de la vista de la calidad (no es intensidad).
## Lo demás son las intensidades del filtro final con la barra de Ajustes al 100:
##   grano      amplitud del grano (Sobrio) o del ruido de ganancia (Cinta);
##   vineta     cuánto cae la luz hacia el borde del cuadro;
##   color      separación de las fuentes, negros teñidos, temperatura y exposición de la cámara;
##   curva      contraste de la noche (cuánto baja lo que no alumbra ninguna luz);
##   sangrado   lo que la cinta le hace a la señal: color en bloques, realce, estela y peine;
##   tramado    amplitud de la matriz de la consola, en unidades de un canal de ocho bits.
const LOOKS := {
	"Retro": {"modo": 4, "escala": 1., "grano": .035, "vineta": .16, "color": .8, "curva": .65, "sangrado": .7},
	"Sobrio": {"modo": 0, "escala": 1., "grano": .03, "vineta": .11, "color": 1., "curva": 1., "revelado": 0.},
	"Cinta": {"modo": 1, "escala": 1., "grano": .05, "vineta": .14, "color": 1., "curva": .5, "sangrado": 1.},
	"Consola": {"modo": 2, "escala": 5. / 6., "grano": 0., "vineta": .1, "color": 1., "curva": 1., "tramado": 1.5},
}
## Camino corto del revelado: Sobrio en la calidad Baja.
const MODO_CORTO := 3
## La vista nunca baja de este alto: la escala del look no se multiplica sin fin con la de la calidad.
const ALTO_MINIMO := 216.
const POR_DEFECTO := "Retro"
## Cada vez que cambia el look de fábrica sube: quien tenía guardado el anterior pasa al nuevo una vez.
const SERIE := 2
## Valor de fábrica de la barra «Intensidad del filtro» (0 a 100). Con 100 el filtro final va con las
## intensidades de LOOKS tal cual; de fábrica va un escalón por debajo.
const INTENSIDAD := 80
## Cuánto del desenfoque del fondo se usa al mirar de cerca lo que se tiene en la mano (1 era la primera
## versión: tapaba el shop; con la mitad se sigue leyendo detrás).
const DESENFOQUE := .5
## Con la niebla del día por encima de ESPESA.x veces la de siempre, los bancos de bruma de la capa se
## retiran, hasta quedar en BRUMA_MINIMA desde ESPESA.y: la niebla del jueves y la del apagón ya tapan solas.
const ESPESA := Vector2(1.3, 2.6)
const BRUMA_MINIMA := .25
## Cuánta mugre lleva el revoque del pueblo (1 era la primera versión, que de día no se notaba).
const FUERZA_PUEBLO := 1.25

## Lo que la capa prende si el perfil del equipo no dice nada (equipo.gd: la clave `aspecto` de PERFILES).
const PERFIL := {"velo": 16, "aire": true, "desenfoque": true, "corto": false}

var j
var look := POR_DEFECTO
var nivel := "alto"
## Lo que rige: PERFIL con lo del perfil del equipo encima.
var perfil := PERFIL
var armada := false
var superficies: Superficies
var aire: Aire
var filtro: Filtro
var _env: Environment
var _sol: DirectionalLight3D
var _forzado := ""
var _noche := -1.
var _tarde := 0.
var _adentro := 0.
var _curva := 1.
var _rumbo := 0.
var _giro := 0.


## Lo que muestra Ajustes por cada valor guardado.
static func etiquetas() -> Dictionary:
	return {
		"Retro": Copy.t("ajustes.aspecto.retro"),
		"Sobrio": Copy.t("ajustes.aspecto.sobrio"),
		"Cinta": Copy.t("ajustes.aspecto.cinta"),
		"Consola": Copy.t("ajustes.aspecto.consola"),
	}


func montar(juego) -> void:
	j = juego
	name = "Aspecto"
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group(&"aspecto")
	j.add_child(self)
	if "--sin-aspecto" in OS.get_cmdline_user_args():
		set_process(false)
		return
	for n in j.mundo.get_children():
		if n is WorldEnvironment:
			_env = n.environment
	superficies = Superficies.new()
	superficies.montar(j.afueras)
	aire = Aire.new()
	j.mundo.add_child(aire)
	aire.montar(j)
	filtro = Filtro.new()
	filtro.montar(j.pantalla, j.vista)
	# La vista la decide equipo.gd (perfil, escala a mano y resolución dinámica): el revelado la sigue.
	j.ajustes.equipo.vista_cambiada.connect(func(t: Vector2i): filtro.poner({"interna": Vector2(t)}))
	_calentar_revelado()
	armada = true
	calidad(j.luces.nivel if j.luces else "alto")


## El revelado se compila detrás de la carga con un punto de dos píxeles, que después se va.
func _calentar_revelado() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var punto := filtro.muestra()
	j.add_child(punto)
	for i in 8:
		await RenderingServer.frame_post_draw
	punto.queue_free()


## Lo llama luces.calidad (y Ajustes, a través de ella, cada vez que cambia algo): relee el look guardado.
func calidad(n: String) -> void:
	nivel = {"alta": "alto", "media": "medio", "baja": "bajo"}.get(n.to_lower(), n.to_lower())
	if not armada:
		return
	var pedido: String = _forzado if _forzado != "" else str(j.ajustes.valores.get("aspecto", POR_DEFECTO))
	look = pedido if LOOKS.has(pedido) else POR_DEFECTO
	var l: Dictionary = LOOKS[look]
	# Qué se prende lo dice el perfil del equipo (equipo.gd: PERFILES): un equipo lento arranca sin velo,
	# sin conos y con Sobrio por el camino corto. El look y la intensidad son de quien juega.
	var equipo = j.ajustes.equipo
	perfil = PERFIL.duplicate()
	perfil.merge(equipo.vigente().get("aspecto", {}), true)
	# La vista es de equipo.gd; el look la achica con un factor y un piso, sin escribirla.
	equipo.factor("aspecto", float(l.escala), ALTO_MINIMO / 324.)
	# La barra de Ajustes escala a la vez todas las intensidades del filtro final.
	var k: float = clampf(float(j.ajustes.valores.get("filtro", INTENSIDAD)), 0., 100.) / 100.
	_curva = l.curva * k
	# Con `corto`, Sobrio va por una lectura por píxel de la ventana.
	var modo: int = MODO_CORTO if perfil.corto and l.modo in [0, 4] else l.modo
	# En un equipo lento la cámara retro va por el camino corto, con su cinta barata (una lectura).
	filtro.poner({"cinta_corta": 1. if perfil.corto and l.modo == 4 else 0.})
	filtro.poner({"modo": modo, "interna": Vector2(j.vista.size), "grano": l.grano * k, "vineta": l.vineta * k})
	filtro.poner({"fuerza": l.color * k, "sangrado": l.get("sangrado", 0.) * k, "tramado": l.get("tramado", 0.) * k})
	filtro.poner({"revelado": l.get("revelado", 0.) * k})
	aire.calidad(int(perfil.velo), bool(perfil.aire))
	superficies.fuerza(FUERZA_PUEBLO)


## Fija un look sin tocar lo guardado (las capturas y las pruebas). Vacío vuelve al de Ajustes.
func elegir(nombre: String) -> void:
	_forzado = nombre
	calidad(nivel)


func _process(dt: float) -> void:
	if not armada:
		return
	# En pausa la capa queda quieta, salvo detrás de una carga: ahí se dibujan las muestras que dejan
	# compiladas sus variantes con cada luz del recorrido (aspecto_aire.gd: _calentar).
	if get_tree().paused and j.get("carga") == null:
		return
	var m := momento(dt)
	aire.paso(dt, m)
	var foco: float = aire._foco * DESENFOQUE if perfil.desenfoque else 0.
	filtro.poner({"noche": m.noche, "tarde": m.tarde, "foco": foco, "foco_en": aire.foco_uv})
	filtro.poner({"contraste": m.noche * _curva, "giro": _girar(dt)})
	filtro.seguir_ajustes()


## Cuánto gira la cámara, en píxeles de la vista por campo de video: lo que abre el peine de la cinta.
func _girar(dt: float) -> float:
	var cam: Camera3D = j.vista.get_camera_3d()
	if cam == null or dt <= 0.:
		return 0.
	var rumbo := cam.global_rotation.y
	var rapidez := angle_difference(_rumbo, rumbo) / dt
	_rumbo = rumbo
	var ancho := 2. * atan(tan(deg_to_rad(cam.fov) * .5) * 16. / 9.)
	_giro = lerpf(_giro, clampf(rapidez / 50. * j.vista.size.x / ancho, -6., 6.), minf(dt * 14., 1.))
	return _giro


## Qué hora es y dónde está la cámara, leído de lo que ya hay: el sol del desvío, el clima y el Environment.
func momento(dt: float) -> Dictionary:
	if not is_instance_valid(_sol):
		_sol = j.mundo.get_node_or_null("Sol") as DirectionalLight3D
	var dia := 0.
	var tarde := 0.
	if _sol and _sol.visible:
		var altura := rad_to_deg(asin(clampf(_sol.global_basis.z.y, -1., 1.)))
		dia = smoothstep(-2., 12., altura)
		tarde = (1. - smoothstep(14., 44., altura)) * smoothstep(-3., 4., altura)
	var cam: Camera3D = j.vista.get_camera_3d()
	var adentro := 1. if cam and j.interior(cam.global_position) else 0.
	if _noche < 0.:
		_noche = 1. - dia
		_tarde = tarde
		_adentro = adentro
	_noche = move_toward(_noche, 1. - dia, dt * .4)
	_tarde = move_toward(_tarde, tarde, dt * .4)
	_adentro = move_toward(_adentro, adentro, dt * 1.5)
	var lluvia: float = j.clima.intensidad
	# La bruma devuelve algo más de luz que el aire del fondo: se lee como un banco pálido, no como más niebla.
	var bruma := Color(.1, .14, .17)
	var bancos := 1.
	if _env:
		var fondo: Color = (_env.fog_light_color * _env.fog_light_energy).lerp(_env.ambient_light_color * .5, .35)
		bruma = fondo * lerpf(1.2, 1.35, _noche)
		# Cuánto más espesa que la de siempre viene la niebla del día (desvio_luz.gd la multiplica por aspecto).
		if j.luces:
			var base: float = j.luces.ESTETICAS[j.luces.estilo].niebla * (.7 + .6 * lluvia) * lerpf(.9, 1.45, _noche)
			bancos = lerpf(1., BRUMA_MINIMA, smoothstep(ESPESA.x, ESPESA.y, _env.fog_density / maxf(base, .0001)))
	# Con sol bajo lo que flota es polvo, y devuelve el color del sol.
	var hacia_sol := Vector3.ZERO
	if _sol and _sol.visible and dia > .2:
		hacia_sol = _sol.global_basis.z
		bruma = bruma.lerp(_sol.light_color * Color(.62, .56, .46), _tarde * (1. - _noche))
	var charla = j.get("conversacion")
	return {
		"noche": _noche,
		"tarde": _tarde,
		"adentro": _adentro,
		"lluvia": lluvia,
		"humedad": clampf(maxf(lluvia, j.clima.humedad_piso * .4), 0., 1.),
		"mano": j.objetos.mano if is_instance_valid(j.objetos.mano) else null,
		"mirando": j.objetos.mirando and j.objetos.mano != null,
		"charla": charla != null and charla.activo,
		"sol": hacia_sol,
		"color_bruma": bruma,
		"bruma": bancos,
		# El recorte va del color contrario al del lugar: cálido bajo los tubos, frío bajo el sodio.
		"color_recorte": Color("ffd2a0").lerp(Color("b9d6ff"), (1. - _adentro) * _noche),
	}
