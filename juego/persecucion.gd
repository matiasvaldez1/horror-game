extends Node3D
## La persecución del sábado: un director por arenas sobre un grafo chico por arena
## (docs/diseno/CINCO-DIAS-TECNICO.md §3.11; los datos, en persecucion_arenas.gd).
##
## Julián SIEMPRE está sobre el grafo: camina de nodo a nodo por aristas, por el camino más corto. Lleva una
## linterna de 11 m y 16° con un cono a la vista. La regla que quien juega puede leer: si el haz te toca y
## no hay nada sólido en el medio, te está viendo.
##
## Variante por tramos guionados (el «plan B» que pidió docs/auditorias/4.0/GRIS.md): el tiempo es de
## Julián. Cada arena tiene su línea de tiempo y él la sigue; si ve a Nico la deja, lo corre, lo agarra
## (o no llega) y vuelve a donde su guion dice que tiene que estar. La salida de una arena queda libre en
## un momento de ese guion (`abre`) y a `desaloja` (el máximo) va a buscarlo. En el sendero Nico puede
## adelantarse por su cuenta y llegar al pie del paredón antes que él.
##
## Lo que cerró el hueco de los agarres que encontró el prototipo:
##   · como mucho dos agarres por arena, y ninguno termina la partida;
##   · antes de `abre`, de un agarre Nico zafa y Julián lo pierde diez segundos (vuelve a su guion);
##   · desde `abre`, un agarre termina con Nico del otro lado (en el tajamar, es la captura);
##   · con los dos gastados, antes de `abre` Julián lo alumbra de cerca y le habla; desde `abre` lo saca
##     de la arena sin forcejeo (un desalojo, que no cuenta como agarre). Nunca queda parado encima sin
##     poder hacer nada más que el rato que falte para `abre`.
##
## No se puede perder: que lo vean cuesta (el primero de la noche, la linterna; el segundo, el tobillo).
## La captura es un lugar, el pie del paredón, y pasa una sola vez.
##
## API: empezar(desde), avanzar(dt), ruido(punto, fuerza), oculto(), forzar(que), limpiar(), reponer(datos),
## traba(), sonar_telefono(). Señales: arena_cambiada, agarre, revelacion, vidrio_roto, captura.
## Rendimiento: sin persecución en curso, avanzar() no hace nada. En curso son, como mucho, cuatro rayos
## por paso (cabeza y pecho en el cono, de cerca, y la luz propia) y nada se crea: el foco, el cono, la
## rendija y las zonas de las trancas están en el árbol, ocultos, desde la carga.
const Copy = preload("res://copy.gd")
const Arenas = preload("res://persecucion_arenas.gd")
const Linterna = preload("res://linterna.gd")
const ID := "hombre"
## La tabla del técnico, para afinar sin tocar el código. Lo que suma `alerta` va por segundo.
const PERCEPCION := {
	# Nico en el cono de la linterna, con dos rayos (cabeza y pecho) a su altura real.
	"cono": .55,
	# A menos de `cerca_m` con línea de vista, en cualquier dirección.
	"cerca": 1.2,
	"cerca_m": 1.6,
	# Corriendo: multiplica lo anterior y, a menos de `oido_m`, hace ruido aunque no lo vea. Caminar de
	# pie (2,04 m/s) no es correr: el prototipo lo contaba y dejaba agacharse como único paso callado.
	"corre": 1.6,
	"corre_ms": 2.5,
	"oido_m": 8.0,
	# Una luz propia prendida, con línea de vista, fuera del cono también.
	"luz": .25,
	"luz_m": 25.0,
	"baja": .2,
	"sospecha": .4,
	# En un escondite, en la postura que pide, el haz tiene que quedarse encima todo esto.
	"escondite_haz": 1.5,
	"agarre_m": 3.0,
	"pierde_s": 10.0,
	# El quieto, después de la revelación: a la vista, sin moverse ni agacharse.
	"quieto_s": 4.0,
}
## El agarre: un segundo de embestida y el forcejeo.
const EMBESTIDA := 1.0
const FORCEJEO := 2.4
## Con el tobillo torcido no corre: el paso de siempre.
const PASO_NICO := 2.04
## A qué altura lleva Julián la linterna y cuánto adelante de la mano va el foco.
const MANO := Vector3(0, 1.08, .32)
signal arena_cambiada(i: int)
signal agarre(n: int)
signal revelacion
signal vidrio_roto
signal captura
var j
## El director (dias.gd).
var d
## Lo que el guion de la arena pidió de música para cuando Julián sigue su línea de tiempo.
var _musica_guion := "recorre"
var activa := false
## La captura ya pasó: queda todo quieto hasta que los finales (o limpiar()) lo tomen.
var terminada := false
var arena := 0
## "recorre" | "sospecha" | "persigue" | "agarra" | "vuelve" | "guion" | "captura"
var estado := ""
## De 0 a 1.
var alerta := 0.0
var t_arena := 0.0
## Segundos de persecución desde empezar(), sin contar los fundidos.
var reloj := 0.0
var agarres := 0
var agarres_arena := 0
var tobillo := false
## Cuántas veces pasó cada cosa en esta persecución (las pruebas exigen una y una).
var revelaciones := 0
var capturas := 0
var desalojos := 0
## A cuánto estaba Nico de Julián cuando dijo la primera línea de la revelación.
var revelada_a := -1.0
## Mantener la tecla de usar sin teclado (las pruebas).
var usar_forzado := false
var foco: SpotLight3D
var cono: MeshInstance3D
# --- Adentro ---
var _a := {}
var _actor
var _mano := Node3D.new()
var _rendija: MeshInstance3D
var _lineas := {}
var _sale := ""
# Grafo de la arena.
var nodos := {}
var dist := {}
var sig := {}
var en := {"a": "", "b": ""}
var plan: Array = []
# Guion.
var _beat := 0
var _demora := 0.0
var _guion_nodo := ""
var _guion_vel := 1.3
var _mira = null
var _presente := false
var _abierta := false
var _desalojo := false
var _desalojo_t := 0.0
var _suelto := false
var _plantado := false
var _revisa := false
var _recorrido: Array = []
var _rec_i := -1
var _acorta := 0.0
# Percepción.
var punto := Vector3.ZERO
var visto_hace := 99.0
var haz_encima := 0.0
var _veo := false
var _investiga := false
var _distraido := false
var _ciego := 0.0
var _calma := 0.0
var _espera := 0.0
var _replan := 0.0
var _apunta := Vector3.ZERO
var _t := 0.0
# Agarre.
var _forcejeo := 0.0
var _ancla := Vector3.ZERO
var _golpeado := false
# Trancas.
var _zonas := {}
var _propias := {}
var _prompts := {}
var _hecho := {}
var _tranca_en := ""
var _tranca_ruido := 0.0
var _patio := false
var _alambre := false
var _zonas_cerco: Array = []
# Tránsito entre arenas: medio segundo de negro.
var _transito := 0.0
var _al_medio := Callable()
var _negro := 0.0
# Líneas.
var _dichas := {}
var _pendientes: Array = []
## Las del guion que pueden esperar unos segundos a que se vaya el aviso que hay: [línea, hasta cuándo].
var _blandas: Array = []
var _linea_t := 0.0
var _explico_monte := false
var _relleno_t := 0.0
var _visto_t := 0.0
var _grito_pedido := false
var _grito := false
var _grito_t := 0.0
var _quieto_t := 0.0
## Lo que Nico quiso moverse en su último paso (antes del cerco y del ancla) y cuándo.
var _intento := 0.0
var _intento_t := -1.0
var _contiene := false
var _limite_antes := Callable()
var _puesto := false


func montar(juego, director = null):
	j = juego
	d = director if director else j.desvio
	name = "Persecucion"
	add_child(_mano)
	foco = Linterna.colgar(_mano)
	cono = foco.get_node("cono")
	# Lo que aparece recién en pleno juego se dibuja durante la carga.
	j.g.precalentar(cono.material_override, cono.mesh)
	for parte in ["lente", "halo"]:
		var brillo: MeshInstance3D = foco.get_node(parte)
		j.g.precalentar(brillo.material_override, brillo.mesh)
	# La luz de Julián por abajo de la puerta de servicio mientras da la vuelta: una tira que brilla, sin luz.
	var servicio: Vector3 = Arenas.ARENAS[1].tranca.punto
	_rendija = j.g.box(self, Vector3(servicio.x + .08, .02, servicio.z), Vector3(.05, .03, 1.2), "#ffe7a8", false, 2.6)
	_rendija.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rendija.hide()
	j.g.precalentar(_rendija.material_override, _rendija.mesh)
	_zonas_de_trancas()
	j.objetos.impacto.connect(_impacto)


## Cada tranca es una zona de [E] con el id de la arena. Las de la estación y la tranquerita las arman sus
## dueños; la que todavía no existe la arma la persecución, apagada, para no depender del orden de obra.
func _zonas_de_trancas():
	var puestas := {}
	for z in get_tree().get_nodes_in_group("interactivos"):
		puestas[str(z.get_meta("id", ""))] = z
	for a in Arenas.ARENAS:
		for clave in ["tranca", "tranca2"]:
			if not a.has(clave):
				continue
			var t: Dictionary = a[clave]
			if puestas.has(t.accion):
				_zonas[t.accion] = puestas[t.accion]
				_prompts[t.accion] = puestas[t.accion].get_meta("prompt", "")
				continue
			var zona: Area3D = j.g.action(self, t.punto, Vector3(.5, .6, .5), t.accion, "")
			# Es un repuesto: no cuenta entre las zonas del mundo hasta que la arme su dueño.
			zona.remove_from_group("interactivos")
			zona.collision_layer = 0
			_zonas[t.accion] = zona
			_propias[t.accion] = true


# --- Lo que llaman el día y el panel ------------------------------------------


## Arranca la persecución en la arena `desde` (el punto de control, datos.sab_arena): reproduce su entrada.
func empezar(desde := 0):
	if activa and arena == desde and not terminada:
		return
	_actor = j.gente._actores.get(ID)
	if _actor == null:
		push_warning("Persecución: no está el actor " + ID)
		return
	d = j.desvio
	# Otra vez desde una captura (el panel) es una persecución nueva.
	var nueva := not activa or terminada
	activa = true
	terminada = false
	if nueva:
		reloj = 0.0
		revelaciones = 0
		capturas = 0
		desalojos = 0
		revelada_a = -1.0
		_dichas = {}
		_hecho = {}
		_lineas = Arenas.lineas()
		j.manos.agarrada = false
	if not _puesto:
		_limite_antes = j.nico.limite_camino
		j.nico.limite_camino = _limitar
		_puesto = true
		j.sin_congelar = true
	agarres = int(_datos().get("sab_agarres", 0))
	tobillo = bool(_datos().get("sab_tobillo", false))
	# Retomar después de la revelación no la repite: ya se oyó.
	if _datos().get("sab_revelada", false) and desde > 1:
		revelaciones = maxi(revelaciones, 1)
	_entrar(clampi(desde, 0, Arenas.ARENAS.size() - 1), 0.0)
	_sale = ""


## Un paso del reloj. Devuelve "arena" el paso en que entra a otra arena y "captura" el de la captura.
func avanzar(dt: float) -> String:
	if not activa:
		return ""
	_sale = ""
	_t += dt
	if _negro > 0.0:
		_negro -= dt
		if _negro <= 0.0:
			j.direccion.fundir(0.0, .3)
	if _transito > 0.0:
		_transitar(dt)
		return _sale
	if terminada:
		_apuntar(dt)
		return ""
	reloj += dt
	t_arena += dt
	if estado == "agarra":
		_forcejear(dt)
		_apuntar(dt)
		return _sale
	_trabajar(dt)
	_guionar()
	_julian(dt)
	_hablar(dt)
	_cercar()
	_quieto(dt)
	_contener()
	_salir_caminando()
	_apuntar(dt)
	return _sale


## Cualquiera avisa: un objeto que cae, el agua, una puerta, el teléfono. No llena el medidor: lo pone a
## sospechar y lo lleva al punto del grafo más cercano al ruido.
func ruido(lugar: Vector3, fuerza := 1.0):
	if not activa or not _presente or _ciego > 0.0 or fuerza <= 0.0:
		return
	if estado in ["persigue", "agarra", "captura"] or _a.tipo == "guionada" or _manso():
		return
	alerta = maxf(alerta, PERCEPCION.sospecha + .05)
	punto = lugar
	_investiga = true


## Nico está en un escondite, en la postura que pide, y Julián no lo está viendo.
func oculto() -> bool:
	return activa and _en_escondite() and not _veo


## Por qué la salida de la arena todavía no responde: "" (responde, o no hay tranca), "vidrio" (Julián
## mira desde afuera), "adentro" (recién entró y anda por ese lado) o "luz_puerta" (está del otro lado
## de esa puerta). El día lo usa para el pensamiento de Nico.
func traba() -> String:
	if not activa or terminada:
		return ""
	var t := _tranca_actual()
	if t.is_empty() or _tranca_disponible(t):
		return ""
	if _a.id == "estacion":
		return "adentro" if _suelto else "vidrio"
	return "luz_puerta"


## Suena el teléfono de Julián (Nico lo llamó): lo delata a él. Se frena a atender.
func sonar_telefono():
	if not activa or not _presente or terminada:
		return
	j.sonido.play_fx("tono_julian", _pie() + Vector3.UP * 1.1)
	if estado in ["recorre", "guion", "vuelve"]:
		_frenar()
		_espera = 4.0


## Panel de desarrollo y pruebas: "alerta" (lo ve ya), "arena" (pasa a la que sigue) o "captura".
func forzar(que: String):
	if not activa or terminada:
		return
	match que:
		"alerta":
			alerta = 1.0
			punto = j.nico.global_position
			visto_hace = 0.0
		"arena":
			_pasar("forzada")
		"captura":
			_capturar()


func limpiar():
	if not activa and not _puesto:
		return
	activa = false
	terminada = false
	estado = ""
	alerta = 0.0
	_transito = 0.0
	_negro = 0.0
	_forcejeo = 0.0
	_tranca_en = ""
	_presente = false
	if _puesto:
		_puesto = false
		j.nico.limite_camino = _limite_antes
		_limite_antes = Callable()
		j.sin_congelar = false
	foco.hide()
	_rendija.hide()
	if _actor != null and _actor.raiz.visible:
		j.gente.ocultar(ID)
	for id in _propias:
		_zonas[id].collision_layer = 0
	for id in _prompts:
		if is_instance_valid(_zonas[id]):
			_zonas[id].set_meta("prompt", _prompts[id])
		# La tranca de la estación vuelve a ofrecer lo suyo.
		var u = _utileria(id)
		if u != null:
			u.habilitar(id, true)
	j.manos.agarrada = false
	if _contiene:
		_contiene = false
		j.sonido.contener(0.0)
	# Se acabó la persecución: lo suyo (los estados, la pieza de la captura) se va en un fundido corto.
	if j.get("musica"):
		j.musica.callar(.4)


## Deja su parte del mundo como dicen los datos de la partida: fuera de una arena no hay persecución. La
## entrada a una arena la reproduce el día con empezar(datos.sab_arena).
func reponer(_datos_partida: Dictionary):
	if activa or _puesto:
		limpiar()
	# Al cruzar la ruta el foco ya está en el mundo, antes de que empiece la primera arena.
	if is_instance_valid(foco) and foco_suelto():
		foco.hide()
		recoger_foco()


## El prompt de [E] de la tranca de la arena. "" si no es suya o si todavía no responde.
func texto(id: String) -> String:
	if not activa or terminada or not _zonas.has(id):
		return ""
	var t := _tranca_actual()
	if t.is_empty() or t.accion != id or not _tranca_disponible(t):
		return ""
	var verbo := _verbo(id)
	var hecho: float = _hecho.get(id, 0.0)
	if hecho <= 0.0:
		return verbo
	var n := clampi(roundi(hecho / t.segundos * 8.0), 0, 8)
	return Copy.t("persecucion.trabando", {"verbo": verbo, "barra": "▮".repeat(n) + "▯".repeat(8 - n)})


## true si se quedó con la acción: durante la persecución, las trancas son suyas, y las puertas no
## cambian de estado (el frente está con llave; la de servicio la abre el pasador).
func accion(id: String) -> bool:
	if not activa:
		return false
	if j.edificio.puertas.has(id):
		return true
	if not _zonas.has(id):
		return false
	var t := _tranca_actual()
	if terminada or t.is_empty() or t.accion != id or not _tranca_disponible(t):
		return true
	_tranca_en = id
	if id == _a.get("tranca2", {}).get("accion", ""):
		# Las manos en el alambre de la tranquerita: el grito lo alcanza ahí.
		_grito_pedido = true
	return true


# --- Arenas ---------------------------------------------------------------------


func _datos() -> Dictionary:
	return d.datos if d and d.activo else {}


func _entrar(i: int, demora: float):
	arena = i
	_a = Arenas.ARENAS[i]
	_patio = false
	_zonas_cerco = _a.zonas
	# Nico, en la entrada de la arena.
	var n = j.nico
	n.position = _a.entrada[0]
	n.velocity = Vector3.ZERO
	var mira: Vector3 = _a.entrada[1]
	n.rotation.y = atan2(-mira.x, -mira.z)
	n.cam.rotation.x = -.05
	j.adentro = j.interior(n.position)
	j.sonido.set_inside(j.adentro)
	if d and d.activo:
		d.datos.sab_arena = i
		# El punto de control: el director guarda al entrar al tramo de la arena, y adentro no guarda.
		if d.fase != _a.tramo and (d.fase in Arenas.tramos() or d.fase == "sab_apagon"):
			d.ir(_a.tramo)
	t_arena = 0.0
	agarres_arena = 0
	alerta = 0.0
	estado = "guion"
	_beat = 0
	_demora = demora
	_guion_nodo = ""
	_mira = null
	_presente = false
	_abierta = false
	_desalojo = false
	_desalojo_t = 0.0
	_suelto = false
	_plantado = false
	_revisa = false
	_recorrido = _a.recorrido
	_rec_i = -1
	_acorta = 0.0
	_investiga = false
	_distraido = false
	_ciego = 0.0
	_calma = 0.0
	_espera = 0.0
	_forcejeo = 0.0
	_veo = false
	visto_hace = 99.0
	haz_encima = 0.0
	_tranca_en = ""
	_patio = false
	_alambre = false
	_pendientes = []
	_blandas = []
	_grito_pedido = false
	_grito = false
	_quieto_t = 0.0
	_relleno_t = _a.get("cada", 0.0)
	_linea_t = 0.0
	_explico_monte = false
	_visto_t = 0.0
	_preparar_grafo()
	plan = []
	en = {"a": "", "b": ""}
	j.gente.ocultar(ID)
	foco.hide()
	_rendija.hide()
	Linterna.sombrear(foco, _a.sombra, _sombras())
	if j.afueras:
		j.afueras.cerco(_cerco())
	_despejar_aristas()
	for id in _propias:
		_zonas[id].collision_layer = 0
	_trancas_de_la_estacion()
	_poner_tranca()
	_musica_guion = "recorre"
	if j.get("musica"):
		j.musica.persecucion("recorre")
	_sale = "arena"
	arena_cambiada.emit(i)


## Medio segundo de negro y, en el medio, lo que cambia. Nunca una carrera automática.
func _transicion(al_medio: Callable):
	if _transito > 0.0:
		return
	_transito = .5
	_al_medio = al_medio
	_tranca_en = ""
	_frenar()
	j.direccion.fundir(1.0, .2)


func _transitar(dt: float):
	var antes := _transito
	_transito -= dt
	if antes > .25 and _transito <= .25 and _al_medio.is_valid():
		var hace := _al_medio
		_al_medio = Callable()
		hace.call()
		j.direccion.fundir(0.0, .25)
	if _transito <= 0.0:
		_transito = 0.0


## Nico queda del otro lado. `motivo`: "tranca", "camina", "agarre", "desalojo" o "forzada".
func _pasar(motivo: String):
	if _transito > 0.0 or terminada:
		return
	if _a.get("final", false) or arena + 1 >= Arenas.ARENAS.size():
		_capturar()
		return
	var sigue: Dictionary = Arenas.ARENAS[arena + 1]
	# Tras el corte sólo le falta bajar desde donde se quedó al perderlo de vista.
	var demora := 0.0
	if sigue.has("entra"):
		demora = 4.0
		if motivo == "camina" and _presente:
			demora = minf(sigue.entra, demora + _plano(_pie() - nodos.alambre) / _a.corrida)
	var a_donde := arena + 1
	_transicion(func(): _entrar(a_donde, demora))


## La captura es un lugar: los dos al pie del paredón. Pasa una sola vez.
func _capturar(quieto := false):
	if terminada or _transito > 0.0:
		return
	terminada = true
	estado = "captura"
	capturas += 1
	_frenar()
	if quieto and d and d.activo:
		d.datos.sab_quieto = true
	_transicion(_poner_captura)


func _poner_captura():
	var final: Dictionary = Arenas.ARENAS[Arenas.ARENAS.size() - 1]
	if arena != Arenas.ARENAS.size() - 1:
		# Lo bajó él (el quieto): la arena pasa a ser el tajamar sin reproducir su entrada.
		arena = Arenas.ARENAS.size() - 1
		_a = final
		_zonas_cerco = _a.zonas
		_preparar_grafo()
		if d and d.activo:
			d.datos.sab_arena = arena
		if j.afueras:
			j.afueras.cerco(_cerco())
	var n = j.nico
	n.position = Arenas.PIE_NICO
	n.velocity = Vector3.ZERO
	var pie: Vector3 = final.nodos[Arenas.PIE_JULIAN]
	var hacia: Vector3 = n.position - pie
	j.gente.ubicar(ID, pie, atan2(hacia.x, hacia.z))
	_actor.area.collision_layer = 0
	en = {"a": Arenas.PIE_JULIAN, "b": Arenas.PIE_JULIAN}
	plan = []
	_presente = true
	foco.show()
	_mira = n.position + Vector3.UP * .9
	_mirar_a(j.gente.cabeza_global(ID), 1.0)
	j.manos.agarrada = true
	if _contiene:
		_contiene = false
		j.sonido.contener(0.0)
	if d and d.activo and d.fase != final.tramo and d.fase in Arenas.tramos():
		d.ir(final.tramo)
	if d and d.activo and d.fase == final.tramo:
		d.objetivo("captura", false)
	_sale = "captura"
	captura.emit()
	if j.finales.has_method("capturar"):
		j.finales.capturar()
	# La música llega después de lo que pasó. Se pide después de capturar(): si Camila recién aparece en la
	# pasarela, su veda entra y sale ahí, y entrar en veda olvida lo que estaba pedido.
	if j.get("musica"):
		j.musica.pieza("captura")


## El cerco de Nico en esta arena: sus zonas y, con el pasador corrido, el patio.
func _cerco() -> Array:
	return _zonas_cerco


func _fuera(p: Vector3) -> float:
	return _fuera_de(_zonas_cerco, p)


## Metros que le faltan a un punto para estar adentro de alguna de esas zonas. 0 si está adentro.
func _fuera_de(zonas: Array, p: Vector3) -> float:
	var lejos := INF
	var q := Vector2(p.x, p.z)
	for z in zonas:
		var r: Rect2 = z
		lejos = minf(lejos, q.distance_to(q.clamp(r.position, r.end)))
	return 0.0 if lejos == INF else lejos


## Lo que nico.gd deja hacer con la velocidad antes de moverse: anclado no se mueve, con el tobillo no
## corre y no sale del cerco (se le saca lo que empuja hacia afuera: resbala por el borde, no rebota).
func _limitar(pos: Vector3, vel: Vector3) -> Vector3:
	if _limite_antes.is_valid():
		vel = _limite_antes.call(pos, vel)
	if not activa:
		return vel
	_intento = Vector2(vel.x, vel.z).length()
	_intento_t = _t
	if _transito > 0.0 or estado == "agarra" or terminada:
		return Vector3(0, vel.y, 0)
	var plano := Vector2(vel.x, vel.z)
	if tobillo and plano.length() > PASO_NICO:
		plano = plano.normalized() * PASO_NICO
	var ahora := _fuera(pos)
	var paso := plano * .06
	if _fuera(pos + Vector3(paso.x, 0, paso.y)) > ahora + .0005:
		if _fuera(pos + Vector3(paso.x, 0, 0)) <= ahora + .0005:
			plano.y = 0.0
		elif _fuera(pos + Vector3(0, 0, paso.y)) <= ahora + .0005:
			plano.x = 0.0
		else:
			plano = Vector2.ZERO
	return Vector3(plano.x, vel.y, plano.y)


## La red del cerco: si igual quedó afuera (un empujón, una reubicación), vuelve al borde.
func _cercar():
	var n = j.nico
	if _fuera(n.position) < .25:
		return
	var mejor: Vector3 = n.position
	var cerca := INF
	var q := Vector2(n.position.x, n.position.z)
	for z in _cerco():
		var r: Rect2 = z
		var c := q.clamp(r.position + Vector2(.05, .05), r.end - Vector2(.05, .05))
		if c.distance_to(q) < cerca:
			cerca = c.distance_to(q)
			mejor = Vector3(c.x, n.position.y, c.y)
	n.position = mejor
	n.velocity = Vector3.ZERO


## La salida que se cruza caminando (el final del sendero): entrar ahí es bajar al tajamar.
func _salir_caminando():
	if not _a.has("salida") or _transito > 0.0:
		return
	var r: Rect2 = _a.salida
	if r.has_point(Vector2(j.nico.position.x, j.nico.position.z)):
		_pasar("camina")


## Lo suelto que quedó sobre una arista se aparta: un empujón antes de que se vaya el negro.
func _despejar_aristas():
	for b in j.objetos.lista:
		if not is_instance_valid(b) or not b.is_inside_tree() or not b.visible or b.freeze or b == j.objetos.mano:
			continue
		var p: Vector3 = b.global_position
		if p.y > .6:
			continue
		var plano := Vector3(p.x, 0, p.z)
		for e in _a.aristas:
			var x := Geometry3D.get_closest_point_to_segment(plano, nodos[e[0]], nodos[e[1]])
			var lejos := plano - x
			if lejos.length() < .3:
				var hacia := lejos.normalized() if lejos.length() > .02 else Vector3(1, 0, 0)
				b.sleeping = false
				b.apply_central_impulse(hacia * b.mass * 1.6)
				break


func _sombras() -> bool:
	var equipo = j.ajustes.get("equipo")
	if equipo == null or not equipo.has_method("vigente"):
		return true
	return bool(equipo.vigente().get("sombras", true))


# --- Grafo ----------------------------------------------------------------------


## El camino más corto entre cada par de nodos (Dijkstra desde cada uno: son 17 como mucho).
func _preparar_grafo():
	nodos = _a.nodos
	var vecinos := {}
	for u in nodos:
		vecinos[u] = []
	for e in _a.aristas:
		var largo: float = nodos[e[0]].distance_to(nodos[e[1]])
		vecinos[e[0]].append([e[1], largo])
		vecinos[e[1]].append([e[0], largo])
	dist = {}
	sig = {}
	for origen in nodos:
		var falta := nodos.keys()
		var costo := {}
		var primero := {}
		for u in nodos:
			costo[u] = INF
			primero[u] = u
		costo[origen] = 0.0
		while not falta.is_empty():
			var u: String = falta[0]
			for v in falta:
				if costo[v] < costo[u]:
					u = v
			falta.erase(u)
			if costo[u] == INF:
				break
			for par in vecinos[u]:
				var v: String = par[0]
				if costo[u] + par[1] < costo[v]:
					costo[v] = costo[u] + par[1]
					primero[v] = v if u == origen else primero[u]
		dist[origen] = costo
		sig[origen] = primero


func _pie() -> Vector3:
	return _actor.raiz.position


## El punto del grafo más cercano a `p`: {p, a, b, d}.
func _proyectar(p: Vector3) -> Dictionary:
	var mejor := {"d": INF}
	var plano := Vector3(p.x, 0, p.z)
	for e in _a.aristas:
		# Lo que cruza una abertura (el vidrio bajo) no es lugar para pararse a buscar.
		if e.size() > 2:
			continue
		var x := Geometry3D.get_closest_point_to_segment(plano, nodos[e[0]], nodos[e[1]])
		var lejos := x.distance_to(plano)
		if lejos < mejor.d:
			mejor = {"p": x, "a": e[0], "b": e[1], "d": lejos}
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
	_actor.camino.assign(camino)
	_actor.velocidad = velocidad
	_actor.reculando = false
	_actor.pegado = false
	_actor.al_llegar = ""
	_actor.quieto = ""
	_seguir_plan()


func _frenar():
	if _actor == null:
		return
	_actor.camino.clear()
	plan = []


## Camino por el grafo hasta un nodo, saliendo por la punta de la arista que más conviene.
func _ir_a(destino: String, velocidad: float):
	if not _presente or not nodos.has(destino) or en.a == "":
		return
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


## Camino hasta un punto de una arista (el más cercano a Nico o a un ruido), siempre sobre el grafo. Con
## `corto` se frena esos metros antes de llegar.
func _ir_a_punto(q: Dictionary, velocidad: float, corto := 0.0):
	if not _presente or en.a == "":
		return
	var pie := _pie()
	var puntos := []
	if (en.a == q.a and en.b == q.b) or (en.a == q.b and en.b == q.a):
		puntos = [{"p": q.p, "id": "", "a": en.a, "b": en.b}]
	else:
		var mejor := INF
		var par := [en.a, q.a]
		for s in [en.a, en.b]:
			for e in [q.a, q.b]:
				var largo: float = pie.distance_to(nodos[s]) + dist[s][e] + nodos[e].distance_to(q.p)
				if largo < mejor:
					mejor = largo
					par = [s, e]
		if en.a != en.b:
			en = {"a": en.b if par[0] == en.a else en.a, "b": par[0]}
		puntos = [{"p": nodos[par[0]], "id": par[0]}]
		var u: String = par[0]
		while u != par[1]:
			u = sig[u][par[1]]
			puntos.append({"p": nodos[u], "id": u})
		puntos.append({"p": q.p, "id": "", "a": par[1], "b": q.b if par[1] == q.a else q.a})
	if corto > 0.0:
		puntos = _acortar(puntos, corto)
	_andar(puntos, velocidad)


## Le saca `metros` al final de un camino (sobre sus mismos tramos: sigue en el grafo).
func _acortar(puntos: Array, metros: float) -> Array:
	var desde := _pie()
	var largos := []
	var total := 0.0
	for p in puntos:
		largos.append(desde.distance_to(p.p))
		total += largos[-1]
		desde = p.p
	var queda := maxf(0.0, total - metros)
	var salida := []
	desde = _pie()
	for i in puntos.size():
		if queda <= 0.001:
			break
		if largos[i] <= queda:
			salida.append(puntos[i])
			queda -= largos[i]
			desde = puntos[i].p
			continue
		# Queda a mitad de este tramo: un punto de arista entre el nodo anterior y el que seguía.
		var a: String = en.a if i == 0 else str(puntos[i - 1].get("id", ""))
		var b: String = str(puntos[i].get("id", ""))
		if a == "":
			a = puntos[i - 1].a
		if b == "":
			b = puntos[i].b if puntos[i].has("b") else en.b
			a = puntos[i].a if puntos[i].has("a") else a
		salida.append({"p": desde.lerp(puntos[i].p, queda / largos[i]), "id": "", "a": a, "b": b})
		break
	return salida


## Lleva la cuenta de por qué arista va: lo que personas.gd ya consumió del camino sale del plan.
func _seguir_plan():
	while plan.size() > _actor.camino.size():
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
	return not _actor.camino.is_empty()


# --- El guion de Julián ---------------------------------------------------------


func _guionar():
	var t := t_arena - _demora
	while _beat < _a.guion.size() and _a.guion[_beat][0] <= t:
		var b: Array = _a.guion[_beat]
		_beat += 1
		_ejecutar(b)
		if _transito > 0.0 or terminada:
			return


func _ejecutar(b: Array):
	match b[1]:
		"aparece":
			_aparecer(b[2])
		"oculta":
			_presente = false
			_frenar()
			j.gente.ocultar(ID)
			foco.hide()
		"va":
			_guion_nodo = b[2]
			_guion_vel = b[3]
			_mira = null
			if estado in ["guion", "vuelve"] and not _suelto:
				_ir_a(b[2], b[3])
		"mira":
			_mira = b[2]
		"dice":
			_blandas.append([b[2], _t + 6.0])
		"dice!":
			_pendientes.append(b[2])
		"suena":
			var donde: Vector3 = _pie() if _presente else nodos[_guion_nodo] if nodos.has(_guion_nodo) else Vector3.ZERO
			j.sonido.play_fx(b[2], donde + Vector3.UP * 1.1)
			if str(b[2]).begins_with("golpe"):
				j.hud.rotular("golpes", donde)
		"recorre", "ronda":
			# Suelta el recorrido sistémico; «ronda» lo cambia por otra vuelta (otro lado del salón).
			if b[1] == "ronda":
				_recorrido = _a[b[2]]
			_suelto = true
			_rec_i = -1
			if estado == "guion":
				_cambiar("recorre")
		"planta":
			_plantado = true
			_guion_nodo = b[2]
			if estado == "recorre":
				_ir_a(b[2], _a.paso)
		"revisa":
			_plantado = false
			_revisa = true
			_recorrido = _a.get("revisa", _a.recorrido)
			_rec_i = -1
		"rompe":
			var puerta: Vector3 = nodos.get("puerta", _pie())
			j.sonido.play_fx("vidrio_bajo", puerta + Vector3.UP * .4)
			j.hud.rotular("vidrio", puerta)
			vidrio_roto.emit()
		"rendija":
			_rendija.visible = b[2]
		"cede":
			# La puerta de adentro cede: un golpe y medio segundo de negro. No se anima.
			j.sonido.play_fx("puerta_cede", nodos.vano + Vector3.UP)
			j.hud.rotular("golpe", nodos.vano)
			j.direccion.fundir(1.0, .05)
			_negro = .5
			_aparecer("vano")
		"abre":
			_abrir()
		"revela":
			_revelar()
		"musica":
			_musica_guion = b[2]
			if estado == "guion":
				_musicar()
		"escucha":
			# A Nico se le escapa el aire que venía conteniendo. Julián se frena y gira.
			j.sonido.cuerpo("sollozo")
			_mira = j.nico.global_position + Vector3.UP * .8
			if estado == "guion":
				_frenar()
		"desaloja":
			_desalojo = true


func _aparecer(nodo: String):
	var p: Vector3 = nodos[nodo]
	var hacia: Vector3 = j.nico.global_position - p
	j.gente.ubicar(ID, p, atan2(hacia.x, hacia.z))
	_actor.area.collision_layer = 0
	en = {"a": nodo, "b": nodo}
	plan = []
	_guion_nodo = nodo
	_presente = true
	foco.show()
	_apunta = p + Vector3(hacia.x, 0, hacia.z).normalized() * 4.0 + Vector3.UP * .9


## La salida de la arena queda libre.
func _abrir():
	_abierta = true
	_poner_tranca()


## LA REVELACIÓN: una sola vez, en el tercer armario, con Nico a metros. El campo se calla y la música
## se corta en seco para la línea.
func _revelar():
	if revelaciones > 0:
		return
	revelaciones += 1
	revelada_a = Vector2(j.nico.position.x - _pie().x, j.nico.position.z - _pie().z).length() if _presente else -1.0
	if d and d.activo:
		d.datos.sab_revelada = true
	if j.get("musica"):
		j.musica.callar()
	j.sonido.campo.silencio(9.0, "")
	# El día limpia el HUD al cambiar al paso de la revelación. Primero ese cambio y después la línea.
	revelacion.emit()
	_decir("b_mochila_uno", true)
	_linea_t = 2.4


func _cambiar(a: String):
	if estado == a:
		return
	estado = a
	_espera = 0.0
	_calma = 0.0
	_musicar()


## La música sigue lo que hace Julián y cambia después de que pasó, nunca antes: sospecha, persigue y
## agarra son los suyos; con su recorrido, casi nada; y mientras sigue su línea de tiempo, lo que el guion
## de la arena haya pedido con el verbo «musica» (docs/diseno/MUSICA-4.0.md).
func _musicar():
	if not j.get("musica"):
		return
	if estado in ["sospecha", "persigue", "agarra"]:
		j.musica.persecucion(estado)
	elif estado == "guion":
		j.musica.persecucion(_musica_guion)
	elif estado in ["recorre", "vuelve"]:
		j.musica.persecucion("recorre")


## Mientras no puede ir a buscarlo aunque lo vea: afuera, del otro lado del vidrio, y bajando al tajamar
## (sabe que no hay salida: lo alumbra y sigue bajando despacio).
func _manso() -> bool:
	if _a.id == "estacion":
		return not _suelto
	return _a.get("final", false) and not _abierta


# --- Julián ---------------------------------------------------------------------


func _julian(dt: float):
	if not _presente:
		return
	_seguir_plan()
	if _desalojo:
		_ciego = 0.0
	if _ciego > 0.0:
		# Lo perdió: vuelve a su guion sin ver nada.
		_ciego -= dt
		alerta = 0.0
		_veo = false
		if estado == "vuelve" and not _en_camino():
			_llegar()
		return
	if _a.tipo == "guionada":
		_veo = false
		return
	_percibir(dt)
	if _desalojo:
		_desalojo_t += dt
		alerta = 1.0
		punto = j.nico.global_position
		visto_hace = 0.0
		if estado != "persigue":
			_decir("visto")
			_cambiar("persigue")
	match estado:
		"guion":
			_guionado()
		"recorre":
			_recorrer(dt)
		"sospecha":
			_sospechar(dt)
		"persigue":
			_perseguir(dt)
		"vuelve":
			if alerta >= PERCEPCION.sospecha and not _manso():
				_frenar()
				_cambiar("sospecha")
			elif not _en_camino():
				_llegar()
	if _a.get("final", false) and _abierta and estado != "agarra":
		# Al pie del paredón, con él encima y viéndolo: ya está.
		var n: Vector3 = j.nico.position
		if Arenas.captura(j.tajamar).has_point(Vector2(n.x, n.z)) and _veo and _plano(n - _pie()) < 6.0:
			_capturar()


## Volvió de buscarlo: sigue el recorrido o va a donde su guion lo tiene ahora.
func _llegar():
	if _suelto:
		_cambiar("recorre")
		return
	_cambiar("guion")
	if nodos.has(_guion_nodo) and (en.a != _guion_nodo or en.b != _guion_nodo):
		_ir_a(_guion_nodo, maxf(_guion_vel, _a.paso))


## Sigue su línea de tiempo. Si algo lo delata, la deja (salvo que no pueda ir: lo alumbra y sigue).
func _guionado():
	if alerta >= PERCEPCION.sospecha and not _manso():
		_frenar()
		_cambiar("sospecha")


func _recorrer(dt: float):
	if alerta >= PERCEPCION.sospecha:
		_frenar()
		_cambiar("sospecha")
		return
	if _plantado:
		# Plantado en la caja: barre el salón desde ahí.
		if not _en_camino() and en.a != _guion_nodo:
			_ir_a(_guion_nodo, _a.paso)
		return
	# Con el tiempo acorta: cada 30 s después de abrir arranca por el nodo más cercano a Nico.
	if _abierta:
		_acorta += dt
		if _acorta >= 30.0:
			_acorta = 0.0
			_rec_i = _recorrido_cerca(j.nico.global_position)
			_ir_a(_recorrido[_rec_i], _a.paso)
			return
	if _en_camino():
		return
	_espera -= dt
	if _espera > 0.0:
		return
	_rec_i = (_rec_i + 1) % _recorrido.size()
	var nodo: String = _recorrido[_rec_i]
	_ir_a(nodo, _a.paso)
	_espera = _a.get("pausas", {}).get(nodo, .7)


func _recorrido_cerca(p: Vector3) -> int:
	var mejor := 0
	var cerca := INF
	var plano := Vector3(p.x, 0, p.z)
	for i in _recorrido.size():
		var lejos: float = nodos[_recorrido[i]].distance_to(plano)
		if lejos < cerca:
			cerca = lejos
			mejor = i
	return mejor


func _sospechar(dt: float):
	if alerta >= 1.0:
		_decir("visto")
		_cambiar("persigue")
		_replan = 0.0
		return
	if _investiga:
		_investiga = false
		_ir_a_punto(_proyectar(punto), 1.6)
		_espera = 2.5
		return
	if _en_camino():
		return
	var hacia := punto - _pie()
	_actor.rumbo = atan2(hacia.x, hacia.z)
	_espera -= dt
	_calma = _calma + dt if alerta < PERCEPCION.sospecha else 0.0
	if _espera <= 0.0 and _calma > 2.0:
		_retomar()


## Vuelve a donde su guion dice que tiene que estar (o al recorrido, por el nodo más cercano).
func _retomar():
	_investiga = false
	if _suelto and not _plantado:
		_rec_i = _recorrido_cerca(_pie())
		_cambiar("vuelve")
		_ir_a(_recorrido[_rec_i], _a.paso)
		return
	_cambiar("vuelve")
	if nodos.has(_guion_nodo):
		_ir_a(_guion_nodo, maxf(_guion_vel, _a.paso))


func _perseguir(dt: float):
	var n = j.nico
	var q := _proyectar(punto)
	var metros := _por_grafo(q)
	var cerca := _plano(n.global_position - _pie())
	# Con los agarres gastados no se le tira encima: se queda a dos pasos, alumbrándolo. Ese par de pasos
	# cuenta para «encima»: si no, contra un rincón lejos del grafo nunca llegaría a sacarlo.
	var corto := 2.2 if agarres_arena >= 2 and not _a.get("final", false) else 0.0
	var encima: bool = metros < PERCEPCION.agarre_m and cerca < PERCEPCION.agarre_m + .8 + corto
	if _desalojo and (encima or _desalojo_t > 12.0):
		# Llegó el máximo: lo encuentra y lo saca. No es un agarre más.
		_desalojar()
		return
	if alerta >= 1.0 and encima and visto_hace < .5:
		# Después de la revelación, al que se queda parado delante de él no lo embiste: espera (el quieto).
		if _quieto_t > 0.0 and not _desalojo:
			return
		if _a.get("final", false):
			_capturar()
			return
		if agarres_arena < 2:
			_agarrar()
			return
		# Con los dos gastados se escapa del sendero. En la estación necesita la salida abierta.
		if _abierta or _a.tipo == "tramos":
			_desalojar()
			return
	_replan -= dt
	if _replan <= 0.0:
		_replan = .4
		if metros > .4 + corto:
			_ir_a_punto(q, _a.corrida, corto)
	# Lo perdió: llega hasta donde lo vio por última vez, mira, y vuelve.
	if alerta < PERCEPCION.sospecha and not _desalojo:
		_investiga = true
		_cambiar("sospecha")


## Lo saca de la arena sin forcejeo: el máximo, o lo alcanzó con los dos agarres ya gastados.
func _desalojar():
	desalojos += 1
	_pasar("desalojo")


func _agarrar():
	agarres += 1
	agarres_arena += 1
	if d and d.activo:
		d.datos.sab_agarres = agarres
	_cambiar("agarra")
	_forcejeo = EMBESTIDA + FORCEJEO
	_golpeado = false
	_tranca_en = ""
	_ancla = j.nico.global_position
	# La embestida: un segundo hasta él, por el grafo.
	_ir_a_punto(_proyectar(_ancla), _a.corrida, .9)
	j.sonido.cuerpo("golpe_seco")
	j.manos.agarrada = true
	if agarres == 1:
		# El primero de la noche: la linterna grande rueda y se apaga. Queda el Nokio.
		j.linterna.perder()
	elif agarres == 2:
		# El segundo: el tobillo. No corre más.
		tobillo = true
		if d and d.activo:
			d.datos.sab_tobillo = true
	agarre.emit(agarres)


func _forcejear(dt: float):
	_seguir_plan()
	_forcejeo -= dt
	var n = j.nico
	n.velocity = Vector3.ZERO
	_mirar_a(j.gente.cabeza_global(ID), minf(1.0, dt * 9.0))
	if _forcejeo < FORCEJEO:
		if not _golpeado:
			_golpeado = true
			j.sonido.cuerpo("forcejeo")
		n.cam.rotation.x += sin(_t * 31.0) * .004
	punto = n.global_position
	if _forcejeo <= 0.0:
		_soltar()


func _soltar():
	j.manos.agarrada = false
	j.manos.tironear()
	if _a.get("final", false):
		_capturar()
		return
	if _abierta or _desalojo:
		_pasar("agarre")
		return
	# Zafa: Julián lo pierde diez segundos y vuelve a su guion.
	_ciego = PERCEPCION.pierde_s
	alerta = 0.0
	_retomar()


func _mirar_a(p: Vector3, peso: float):
	var n = j.nico
	var rumbo: Vector3 = p - n.cam.global_position
	n.rotation.y = lerp_angle(n.rotation.y, atan2(-rumbo.x, -rumbo.z), peso)
	n.cam.rotation.x = lerpf(n.cam.rotation.x, atan2(rumbo.y, _plano(rumbo)), peso)


## El foco de Julián: a la altura de la mano, un poco adelante, apuntando a lo que mira.
func _apuntar(dt: float):
	if not _presente or _actor == null:
		return
	var raiz: Node3D = _actor.raiz
	var frente: Vector3 = raiz.global_basis.z
	var origen: Vector3 = raiz.global_position + Vector3.UP * MANO.y + frente * MANO.z
	var objetivo: Vector3
	if estado in ["sospecha", "persigue", "agarra"] or (_veo and _manso()):
		objetivo = punto + Vector3.UP * .9
	elif _mira != null and (estado == "captura" or not _en_camino()):
		objetivo = _mira
	else:
		# Caminando barre el camino: adelante, a un costado y al otro.
		var costado := Vector3(frente.z, 0, -frente.x)
		objetivo = origen + frente * 6.0 + costado * sin(_t * 1.1) * 2.1 + Vector3.DOWN * .35
	if _apunta == Vector3.ZERO:
		_apunta = objetivo
	_apunta = _apunta.lerp(objetivo, 1.0 - exp(-dt * 5.0))
	if _apunta.distance_to(origen) < .2:
		_apunta = origen + frente
	_mano.look_at_from_position(
		origen, _apunta, Vector3.UP if absf((_apunta - origen).normalized().y) < .98 else Vector3.RIGHT
	)


# --- Percepción -----------------------------------------------------------------


func _cabeza() -> Vector3:
	return j.nico.global_position + Vector3.UP * (j.nico.altura - j.nico._bajar)


func _pecho() -> Vector3:
	return j.nico.global_position + Vector3.UP * (1.22 - j.nico._bajar * .73)


func _plano(v: Vector3) -> float:
	return Vector2(v.x, v.z).length()


func _en_escondite() -> bool:
	if _revisa:
		return false
	var p := Vector2(j.nico.position.x, j.nico.position.z)
	for e in _a.escondites:
		var r: Rect2 = e[0]
		if r.has_point(p) and (e[1] != "agachado" or j.nico._bajar > .6):
			return true
	return false


## La tabla PERCEPCION aplicada un paso.
func _percibir(dt: float):
	var n = j.nico
	var ojos: Vector3 = j.gente.cabeza_global(ID)
	var cabeza := _cabeza()
	var pecho := _pecho()
	var lejos := _plano(n.global_position - _pie())
	var suma := 0.0
	_veo = false
	if Linterna.alumbra(foco, cabeza) or Linterna.alumbra(foco, pecho):
		haz_encima += dt
		if not _en_escondite() or haz_encima > PERCEPCION.escondite_haz:
			suma += PERCEPCION.cono
			_veo = true
	else:
		haz_encima = 0.0
	if lejos < PERCEPCION.cerca_m and (Linterna.libre(self, ojos, cabeza) or Linterna.libre(self, ojos, pecho)):
		suma += PERCEPCION.cerca
		_veo = true
	if lejos < PERCEPCION.luz_m and j.linterna.luz_propia() and Linterna.libre(self, ojos, cabeza):
		suma += PERCEPCION.luz
		_veo = true
	if _plano(n.velocity) > PERCEPCION.corre_ms:
		suma *= PERCEPCION.corre
		if lejos < PERCEPCION.oido_m:
			ruido(n.global_position)
	if suma > 0.0:
		var antes := alerta
		alerta = minf(1.0, alerta + suma * dt)
		punto = n.global_position
		visto_hace = 0.0
		if antes < 1.0 and alerta >= 1.0 and d and d.activo:
			d.datos.sab_vistas = int(d.datos.get("sab_vistas", 0)) + 1
	else:
		alerta = maxf(0.0, alerta - PERCEPCION.baja * dt)
		visto_hace += dt


## Un objeto que cae (objetos.impacto): lo distrae una vez por arena.
func _impacto(pos: Vector3, fuerza: float):
	if not activa or _distraido or not _presente or fuerza <= 0.0:
		return
	if _plano(pos - _pie()) > 14.0:
		return
	_distraido = true
	ruido(pos, fuerza)


## El quieto, después de la revelación: a la vista, sin moverse ni agacharse. Julián lo baja al paredón.
func _quieto(dt: float):
	if revelaciones == 0 or _a.tipo == "guionada" or not _presente or terminada or _transito > 0.0:
		_quieto_t = 0.0
		return
	var n = j.nico
	# Empujar contra el cerco o contra una pared es querer irse: quieto es no apretar nada.
	var quiere: bool = _intento > .3 and _t - _intento_t < .2
	if _veo and not quiere and n._bajar < .2 and _tranca_en == "":
		_quieto_t += dt
	else:
		_quieto_t = 0.0
	if _quieto_t >= PERCEPCION.quieto_s:
		_quieto_t = 0.0
		_decir("d_quieto", true)
		_capturar(true)


## Escondido con Julián cerca, Nico contiene la respiración (audio.contener). Sólo avisa cuando cambia.
func _contener():
	var quiere: bool = _presente and oculto() and _plano(j.nico.global_position - _pie()) < 7.0
	if quiere != _contiene:
		_contiene = quiere
		j.sonido.contener(1.0 if quiere else 0.0)


# --- Trancas --------------------------------------------------------------------


## La tranca que toca ahora en esta arena. Vacío si no hay.
func _tranca_actual() -> Dictionary:
	if _a.is_empty():
		return {}
	if _patio and _a.has("tranca2"):
		return {} if _alambre else _a.tranca2
	return _a.get("tranca", {})


## Responde desde que el guion la abre. La del depósito, con Julián ya en los armarios.
func _tranca_disponible(_tranca: Dictionary) -> bool:
	return _patio or _abierta


## Con Julián encima no hay manos para la tranca.
func _encima() -> bool:
	return (
		_presente
		and _a.tipo != "guionada"
		and alerta >= 1.0
		and _ciego <= 0.0
		and _plano(j.nico.global_position - _pie()) < 4.0
	)


## La zona de la tranca que toca queda a la vista y con su prompt; las demás, como si no estuvieran.
func _poner_tranca():
	var t := _tranca_actual()
	var id: String = t.get("accion", "")
	var responde: bool = id != "" and _tranca_disponible(t)
	for otra in _zonas:
		var zona: Area3D = _zonas[otra]
		if not is_instance_valid(zona):
			continue
		var suya: bool = otra == id and responde
		if _propias.has(otra):
			zona.collision_layer = 2 if suya else 0
			zona.set_meta("prompt", _verbo(otra) if suya else "")
		elif _es_de_la_arena(otra):
			# La de otro paquete no se apaga: mientras no responde, no ofrece nada. La de la estación sale
			# del rayo de la vista con su propia llave (utileria.habilitar).
			var u = _utileria(otra)
			if u != null:
				u.habilitar(otra, suya)
			zona.set_meta("prompt", _verbo(otra) if suya else "")


## La utilería de la estación, si la tranca `id` es una de las suyas (la cerradura del depósito, el pasador
## de servicio). null si la zona es un repuesto de la persecución o de otro dueño.
func _utileria(id: String):
	var u = j.get("utileria")
	if u == null or _propias.has(id) or not u.has_method("trancar") or not u.get("trancas").has(id):
		return null
	return u


## Las trancas de la estación al entrar a una arena: la de esta arena queda puesta (con su puerta cerrada)
## y la de una arena anterior ya cedió. El depósito queda abierto atrás de Nico: por ahí entra Julián. El
## forcejeo lo cuenta la persecución (_trabajar); acá sólo se deja el mundo como corresponde.
func _trancas_de_la_estacion():
	for k in arena + 1:
		var id: String = Arenas.ARENAS[k].get("tranca", {}).get("accion", "")
		var u = _utileria(id)
		if u == null:
			continue
		if k == arena:
			if not u.trancada(id):
				u.trancar(id, true)
		elif u.trancada(id):
			u.trancar(id, false)
			if id == "deposito_cerradura":
				j.edificio.abrir_de_una("deposito", true)


func _es_de_la_arena(id: String) -> bool:
	return id in [_a.get("tranca", {}).get("accion", ""), _a.get("tranca2", {}).get("accion", "")]


func _verbo(id: String) -> String:
	match id:
		"deposito_cerradura":
			return Copy.t("persecucion.accion.cerradura")
		"servicio_pasador":
			return Copy.t("persecucion.accion.pasador")
	return Copy.t("persecucion.accion.alambre")


## Trancas visibles y lentas: mantener la tecla de usar, mirándola. Suelta, queda a medio hacer.
func _trabajar(dt: float):
	if _tranca_en == "":
		return
	var t := _tranca_actual()
	var zona = _zonas.get(_tranca_en)
	var sostiene: bool = (
		not t.is_empty()
		and t.accion == _tranca_en
		and _tranca_disponible(t)
		and (usar_forzado or j.nico.apretada("usar"))
		and is_instance_valid(zona)
		and (usar_forzado or j.blanco == zona)
		and j.nico.global_position.distance_to(zona.global_position) < 3.2
	)
	if not sostiene or _encima():
		_tranca_en = ""
		return
	_hecho[_tranca_en] = float(_hecho.get(_tranca_en, 0.0)) + dt
	_tranca_ruido -= dt
	if _tranca_ruido <= 0.0:
		_tranca_ruido = 1.2
		j.sonido.play_fx(t.sonido, zona.global_position)
		if float(t.oido) > 0.0 and _presente and _plano(zona.global_position - _pie()) < float(t.oido):
			ruido(zona.global_position)
	if _hecho[_tranca_en] >= t.segundos:
		_completar(t)


func _completar(t: Dictionary):
	_tranca_en = ""
	if t.accion == _a.get("tranca2", {}).get("accion", ""):
		# El alambre cede: sale cuando el grito ya lo alcanzó.
		_alambre = true
		_grito_pedido = true
		_poner_tranca()
		return
	if _a.has("tranca2"):
		# El pasador y el candado: la puerta de servicio se abre y queda el patio hasta la tranquerita.
		_patio = true
		_zonas_cerco = _a.zonas + _a.get("patio", [])
		var u = _utileria(t.accion)
		if u != null:
			u.trancar(t.accion, false)
		var puerta: Dictionary = j.edificio.puertas.get("servicio", {})
		if not puerta.is_empty() and not puerta.abierta:
			j.accion_puerta("servicio")
		j.sonido.play_fx("candado", _zonas[t.accion].global_position)
		if j.afueras:
			j.afueras.cerco(_cerco())
		_poner_tranca()
		return
	_pasar("tranca")


# --- Lo que dice Julián ---------------------------------------------------------


## Las líneas salen como comentarios (historia.comentar), sin abrir un diálogo: el tiempo no se frena.
## `fuerza` limpia el aviso que hubiera: es para las que no se pueden perder (la revelación, el grito).
func _decir(id: String, fuerza := false) -> bool:
	if not _lineas.has(id) or not _vale(id):
		return true
	if id == "visto" and _visto_t > 0.0 and _dichas.has(id):
		return true
	if j.ui.modo != "":
		return false
	if fuerza:
		j.hud.aviso("")
	elif j.hud.tiempo > .3:
		return false
	_dichas[id] = true
	if id == "c_minuto" and _dichas.has("c_acompanar"):
		_datos()["sab_oyo_minuto"] = true
	if id == "visto":
		_visto_t = 8.0
	j.historia.comentar(ID, _lineas[id])
	if _presente:
		j.hud.rotular("murmullo", _pie())
	return true


## Las que dependen de lo que hizo Nico en la semana.
func _vale(id: String) -> bool:
	if not d or not d.activo:
		return true
	match id:
		"a_solo":
			return d.datos.get("mie_ventanilla", false)
		"b_telefono":
			# Sólo si el celular de ella está adentro de la mochila (lo guardó o no lo miró).
			return d.decision("celular_cami") != "tiro"
		"c_gomas":
			return not d.datos.get("vie_vio_julian", false)
		"c_pala":
			# Sólo si el miércoles fue con la pala.
			return d.decision("tapar") == "volvio"
	return true


func _hablar(dt: float):
	_linea_t -= dt
	_visto_t = maxf(0.0, _visto_t - dt)
	if not _pendientes.is_empty():
		if _linea_t <= 0.0 and _decir(_pendientes[0], true):
			_pendientes.pop_front()
			_linea_t = 2.4
		return
	if not _blandas.is_empty():
		if _t > _blandas[0][1] or (_linea_t <= 0.0 and _decir(_blandas[0][0])):
			_blandas.pop_front()
			_linea_t = 2.4
		return
	if _a.tipo == "guionada":
		_gritar(dt)
		return
	if _a.id == "sendero":
		if _presente and _linea_t <= 0.0 and estado != "agarra" and j.culpa.activa() != "claro_espaldas":
			var id := _voz_monte()
			if id != "" and not _dichas.has(id) and _decir(id):
				_linea_t = 6.0 if id == "c_acompanar" else 10.0
				if id not in ["c_acompanar", "c_minuto", "c_juro", "c_anios"]:
					_explico_monte = true
		return
	if _a.id != "estacion" or not _suelto or estado in ["sospecha", "persigue", "agarra"]:
		return
	_relleno_t -= dt
	if _relleno_t > 0.0 or _linea_t > 0.0:
		return
	for id in _a.lineas:
		if _dichas.has(id) or not _vale(id):
			continue
		if _decir(id):
			_relleno_t = _a.cada
			_linea_t = 3.0
		return


## El recuerdo de Julián acompaña la bajada, incluso si Nico se le adelanta. Un encuentro o un
## desvío puede sumar una frase. Al salir del monte, las que no llegaron a decirse se quedan ahí.
func _voz_monte() -> String:
	var n: Vector3 = j.nico.global_position
	var avance := maxf(n.z, _pie().z)
	if not _dichas.has("c_acompanar"):
		return "c_acompanar" if _veo or avance >= nodos.s9.z else ""
	if not _dichas.has("c_minuto"):
		return "c_minuto" if avance >= nodos.bif.z else ""
	if _veo and not _dichas.has("c_juro"):
		return "c_juro"
	if n.x <= nodos.s42.x:
		return "c_anios"
	# Una sola explicación, según dónde esté Nico cuando Julián deja libre la bajada.
	if _explico_monte or not _abierta:
		return ""
	if n.z <= nodos.s9.z:
		return "c_gomas" if _vale("c_gomas") else "c_comisaria"
	if en.a == "h4" and n.x > nodos.s28.x:
		return "c_pala" if _vale("c_pala") else "c_monte"
	if n.x <= nodos.s28.x:
		return "c_aviso"
	return ""


## El grito del depósito: cuando Nico toca el alambre de la tranquerita (después de «¿Qué hace acá?»), o
## cuando llega el final de la escena. Al que no trabajó la puerta lo desaloja: corre el pasador de un
## tirón y sale.
func _gritar(dt: float):
	if revelaciones == 0:
		return
	if not _grito:
		var ya: bool = _dichas.has("b_mochila_tres") or _desalojo or t_arena - _demora > 73.0
		if (_grito_pedido or _desalojo) and ya and _linea_t <= 0.0 and _decir("b_donde", true):
			_grito = true
			_grito_t = 0.0
			_linea_t = 2.4
		return
	_grito_t += dt
	if _alambre and _grito_t > 1.0:
		_pasar("tranca")
	elif _desalojo and _grito_t > 1.2:
		_desalojar()


# --- Lo que le preguntan el sábado y los finales (dia_sabado.gd, finales.gd) -----


## Julián está en la arena (ya apareció y no se fue a dar la vuelta).
func julian_presente() -> bool:
	return activa and _presente


## Dónde tiene los pies Julián. Sólo vale con julian_presente().
func julian_pie() -> Vector3:
	return _pie() if _actor != null else Vector3.ZERO


## La salida de la arena ya responde (el beat «abre» de su guion).
func salida_abierta() -> bool:
	return activa and _abierta


## El pasador de servicio ya cedió: Nico está en el patio de atrás.
func en_patio() -> bool:
	return activa and _patio


## El alambre de la tranquerita ya cedió.
func alambre_cedio() -> bool:
	return activa and _alambre


## Julián ya gritó la línea del dueño.
func grito_dicho() -> bool:
	return _grito


## Nico está trabajando una tranca ahora.
func trabando() -> bool:
	return _tranca_en != ""


## Corta el trabajo de la tranca en curso (lo hecho queda): el día lo usa si falta algo para trabajarla.
func soltar_tranca():
	_tranca_en = ""


## La linterna de Julián se le cae: sale de su mano y queda donde dice `donde` (en el mundo), prendida,
## hasta recoger_foco() o limpiar(). No se crea ninguna luz: es la misma.
func soltar_foco(donde: Transform3D):
	if foco.get_parent() == _mano:
		_mano.remove_child(foco)
		add_child(foco)
	foco.global_transform = donde
	foco.show()


## La linterna vuelve a la mano de Julián, como estaba.
func recoger_foco():
	if foco.get_parent() == _mano:
		return
	foco.get_parent().remove_child(foco)
	_mano.add_child(foco)
	foco.transform = Transform3D.IDENTITY


func foco_suelto() -> bool:
	return foco.get_parent() != _mano
