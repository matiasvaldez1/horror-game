extends Node
const Copy = preload("res://copy.gd")
const Superficies = preload("res://aspecto_superficies.gd")
const Aire = preload("res://aspecto_aire.gd")
const Filtro = preload("res://aspecto_filtro.gd")
## Capa de aspecto: lo que le da aire, mugre y revelado a un mundo de cajas de color plano, sin tocar
## cómo se arma. Tres partes, cada una en su archivo:
##   aspecto_superficies.gd  mugre, chorreaduras y zócalo sobre las mallas fundidas y el pueblo;
##   aspecto_aire.gd         oclusión, bruma baja, conos de luz, bichos y la luz de recorte al mirar algo;
##   aspecto_filtro.gd       el revelado final, uno por look, a la resolución de la ventana.
## Las dos primeras son comunes a los tres looks. El look se elige en Ajustes → Imagen → Aspecto
## (`valores.aspecto`) y cambia el revelado y la resolución de la vista 3D:
##   Sobrio   la vista entera (576x324), nítida: negros con color, grano fino y viñeta leve;
##   Cinta    cinco sextos (480x270): cámara de mano de 2006, el color sangra y la luz deja estela;
##   Consola  dos tercios (384x216): píxel entero, tramado de 4x4 y cinco bits por canal.
## La barra «Intensidad del filtro» (`valores.filtro`, 0 a 100) escala el filtro final de los tres.
## Sigue la calidad de Ajustes: en Baja no hay velo (oclusión, bruma, foco), conos ni bichos; quedan la
## mugre y el revelado, que no cuestan una pasada más.
##
## Ganchos en archivos ajenos, cada uno marcado con «gancho de aspecto.gd»:
##   turno.gd    _ready(): `preload("res://aspecto.gd").new().montar(self)`, antes de precalentar;
##   luces.gd    calidad(): `get_tree().call_group(&"aspecto", "calidad", nivel)`;
##   ajustes.gd  la constante `Aspecto`, los valores `aspecto` y `filtro` en INICIAL, el selector y la
##               barra en montar() y las etiquetas de los looks en refrescar().
## Con `-- --sin-aspecto` el nodo queda inerte: el juego se ve como antes de la capa (para comparar).

## modo: camino del sombreador de revelado. escala: fracción de la vista de la calidad (no es intensidad).
## Lo demás son las intensidades del filtro final con la barra de Ajustes al 100:
##   grano      amplitud del grano (Sobrio) o de la nieve (Cinta);
##   vineta     cuánto cae la luz hacia el borde del cuadro;
##   color      curva de color: negros teñidos, separación de las fuentes, temperatura y pedestal de la cinta;
##   curva      contraste de la noche (cuánto baja lo que no alumbra ninguna luz);
##   sangrado   corrimiento y sangrado del color, realce de bordes, estela y renglones torcidos de la cinta;
##   renglones  sombra entre línea y línea de la cinta;
##   tramado    amplitud de la matriz de la consola, en unidades de un canal de ocho bits.
const LOOKS := {
	"Sobrio": {"modo": 0, "escala": 1., "grano": .036, "vineta": .2, "color": 1., "curva": 1.},
	"Cinta":
	{
		"modo": 1,
		"escala": 5. / 6.,
		"grano": .03,
		"vineta": .28,
		"color": 1.,
		"curva": 1.,
		"sangrado": 1.,
		"renglones": .13
	},
	"Consola": {"modo": 2, "escala": 2. / 3., "grano": 0., "vineta": .16, "color": 1., "curva": 1., "tramado": 1.5},
}
const POR_DEFECTO := "Sobrio"
## Valor de fábrica de la barra «Intensidad del filtro» (0 a 100). Con 100 el filtro final va con las
## intensidades de LOOKS tal cual; de fábrica va un escalón por debajo.
const INTENSIDAD := 80

var j
var look := POR_DEFECTO
var nivel := "alto"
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


## Lo que muestra Ajustes por cada valor guardado.
static func etiquetas() -> Dictionary:
	return {
		"Sobrio": Copy.t("ajustes.aspecto.sobrio"),
		"Cinta": Copy.t("ajustes.aspecto.cinta"),
		"Consola": Copy.t("ajustes.aspecto.consola"),
	}


func montar(juego) -> void:
	j = juego
	name = "Aspecto"
	add_to_group(&"aspecto")
	j.add_child(self)
	if "--sin-aspecto" in OS.get_cmdline_user_args():
		set_process(false)
		return
	for n in j.mundo.get_children():
		if n is WorldEnvironment:
			_env = n.environment
	superficies = Superficies.new()
	superficies.montar(j.mundo, j.g)
	aire = Aire.new()
	j.mundo.add_child(aire)
	aire.montar(j)
	filtro = Filtro.new()
	filtro.montar(j.pantalla, j.vista)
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
	# La vista de la calidad (turno.aplicar_calidad), achicada por el look.
	var c: Array = j.ajustes.CALIDADES[j.ajustes.valores.calidad]
	j.vista.size = Vector2i((Vector2(576, 324) * float(c[1]) * float(l.escala)).round())
	# La barra de Ajustes escala a la vez todas las intensidades del filtro final.
	var k: float = clampf(float(j.ajustes.valores.get("filtro", INTENSIDAD)), 0., 100.) / 100.
	_curva = l.curva * k
	filtro.poner({"modo": l.modo, "interna": Vector2(j.vista.size), "grano": l.grano * k, "vineta": l.vineta * k})
	filtro.poner({"fuerza": l.color * k, "sangrado": l.get("sangrado", 0.) * k})
	filtro.poner({"renglones": l.get("renglones", 0.) * k, "tramado": l.get("tramado", 0.) * k})
	aire.calidad(nivel)
	superficies.fuerza(1.)


## Fija un look sin tocar lo guardado (las capturas y las pruebas). Vacío vuelve al de Ajustes.
func elegir(nombre: String) -> void:
	_forzado = nombre
	calidad(nivel)


func _process(dt: float) -> void:
	if not armada:
		return
	var m := momento(dt)
	filtro.poner({"noche": m.noche, "tarde": m.tarde, "foco": aire._foco if aire.activo else 0.})
	filtro.poner({"contraste": m.noche * _curva})
	filtro.seguir_ajustes()
	aire.paso(dt, m)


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
	if _env:
		var fondo: Color = (_env.fog_light_color * _env.fog_light_energy).lerp(_env.ambient_light_color * .5, .35)
		bruma = fondo * lerpf(1.2, 1.35, _noche)
	return {
		"noche": _noche,
		"tarde": _tarde,
		"adentro": _adentro,
		"lluvia": lluvia,
		"humedad": clampf(maxf(lluvia, j.clima.humedad_piso * .4), 0., 1.),
		"mirando": j.objetos.mirando and j.objetos.mano != null,
		"color_bruma": bruma,
		# El recorte va del color contrario al del lugar: cálido bajo los tubos, frío bajo el sodio.
		"color_recorte": Color("ffd2a0").lerp(Color("b9d6ff"), (1. - _adentro) * _noche),
	}
