extends Node
const Copy = preload("res://copy.gd")
const Carga = preload("res://carga.gd")
## Ajustes según el equipo: mira qué máquina es, la mide unos segundos detrás de la carga del primer
## arranque (o con «Detectar» en Ajustes → Equipo) y elige sola calidad, escala de la vista, suavizado,
## sombras y tope de cuadros. Lo que quien juega eligió a mano no se toca nunca.
## Vive en ajustes.gd como `j.ajustes.equipo` y se guarda en ajustes.cfg, en la sección [equipo].
##
## Un solo lugar decide todo: `aplicar()`. Lee el perfil vigente (`vigente()`) y de ahí salen el
## multimuestreo, el tamaño de la vista, las sombras, la lluvia, el pasto, la distancia, las luces (por
## turno.aplicar_calidad), el tope de cuadros y la sincronización vertical.
##
## Cómo se guarda lo elegido (ajustes.valores):
##   calidad     siempre «Alta», «Media» o «Baja»: la que está en uso. Con `automatica` la escribe este archivo.
##   automatica  true: la calidad la elige el equipo (de fábrica en una instalación nueva). Un ajustes.cfg
##               que ya traía calidad y no esta clave es de alguien que ya la tenía elegida: queda en false.
##   escala      «auto» o el porcentaje de la vista de 576x324 («100», «75», «60», «50»).
##   fps         «auto», «30», «60», «120» o «libre».
##   vsync       sincronización vertical.
##   dinamica    «auto», «si» o «no»: la resolución dinámica.
##
## Perfiles (PERFILES): un nombre con su calidad de base (una fila de ajustes.CALIDADES) y lo que cambia.
## Sumar uno es sumar una entrada; el orden es de más caro a más barato y la medición lo recorre así.
## Con la calidad a mano el perfil es el del mismo nombre.
##
## Ganchos en archivos ajenos, cada uno marcado con «gancho de equipo.gd»:
##   turno.gd    _ready(): `ajustes.equipo.aplicar()` donde se reaplicaba la calidad después de armar las
##               luces, y `await ajustes.equipo.arrancar(carga)` detrás de precalentar();
##   ajustes.gd  `var equipo`, los valores nuevos en INICIAL, la ficha «equipo» (FICHAS, su rótulo y
##               montar_ficha), montar() y leer() en cargar(), inicial() en iniciales(), aplicar() en
##               aplicar() y en calidad(), guardar() en guardar(), ciclar_calidad() en ciclar() y
##               refrescar() en refrescar().
##
## Para otra capa (aspecto.gd y lo que venga):
##   - leer lo decidido: `j.ajustes.equipo.vigente()` devuelve el perfil completo, con lo elegido a mano
##     encima. Una capa suma sus propias claves a cada entrada de PERFILES (la de aspecto.gd es
##     `"aspecto": {...}`) y las lee de ahí;
##   - achicar la vista: `j.ajustes.equipo.factor("aspecto", 5. / 6., 216. / 324.)` en vez de escribir
##     `j.vista.size` (el tercer número es el piso de esa capa). La vista sale de RESOLUCION x escala del
##     perfil x resolución dinámica x factores, nunca por debajo de ESCALA_MINIMA;
##   - enterarse del tamaño: la señal `vista_cambiada(tamano)` avisa cada vez que cambia (también cuando
##     la mueve la resolución dinámica), para un filtro que necesite los píxeles de la vista.
## aspecto.gd hace las tres cosas. La cadena es una sola: aplicar() → turno.aplicar_calidad() →
## luces.calidad() → aspecto.calidad(), que lee `vigente().aspecto` y pide su factor.
##
## Pruebas: un diccionario en la meta `tn_equipo` del árbol simula el equipo (`placa`, `fabricante`,
## `procesador`, `nucleos`, `memoria_mb`) y prende lo que una prueba con --script no hace sola (`medir`:
## la medición del arranque; `ventana`: tope de cuadros y vsync). `holgura` cambia los milisegundos que
## tiene que cumplir un perfil: con un número chico la Mac de desarrollo se porta como un equipo lento.
## `sin_foco` deja correr la resolución dinámica aunque la ventana de la prueba no tenga el foco.
## La medición de verdad se prueba con medicion/medir_equipo.gd.

## Cambia de tamaño la vista 3D.
signal vista_cambiada(tamano: Vector2i)

## Si cambian los perfiles o la medición, subir: lo medido con otro esquema se vuelve a medir.
const ESQUEMA := 1
const RESOLUCION := Vector2(576, 324)
## La vista nunca baja de esta fracción de RESOLUCION (288x162).
const ESCALA_MINIMA := .5
const AUTO := "auto"
## De más caro a más barato. `calidad` es la fila de ajustes.CALIDADES de la que parte; las demás claves
## la pisan: msaa, escala (fracción de RESOLUCION), sombras, lluvia, pasto y distancia. `fps` es el tope
## de cuadros (0, sin tope) y `dinamica`, si la resolución dinámica viene prendida. `ahorra` es lo menos
## que puede costar frente al perfil de arriba cuando se sabe (Media dibuja lo mismo que Alta, con menos
## suavizado y sin espejo): la medición lo usa para no probar un perfil que no puede pasar o no puede fallar.
##
## `aspecto` es lo que la capa de aspecto (aspecto.gd) prende en ese perfil: `velo`, las muestras de la
## oclusión (0: sin velo, o sea sin oclusión, mugre ni bruma); `aire`, los conos de luz y las motas;
## `desenfoque`, el fondo fuera de foco al mirar algo de cerca (trece lecturas por píxel de la ventana);
## `corto`, el look Sobrio por su camino de una sola lectura. El look y la intensidad los elige quien
## juega y no se tocan: acá va con qué se arman.
##
## `una_sombra` y `detalle` los lee turno.aplicar_calidad(), y salen de medir llamadas de dibujo
## (docs/auditorias/4.0/RENDIMIENTO.md). Con `una_sombra`, mientras el sol proyecta no proyecta ninguna
## lámpara: a la tarde, cada cosa del salón a la que le llegan el sol y el tubo de la caja se dibujaba dos
## veces (unas 400 llamadas de 1.300). `detalle` son los metros a los que deja de dibujarse lo chico de
## adentro (lo que se agarra y la utilería del mostrador): 0, nunca. Adentro del salón nada queda a más de
## trece metros, así que sólo se nota mirando la estación desde la banquina o desde la portada.
const PERFILES := {
	"Alta":
	{
		"calidad": "Alta",
		"fps": 0,
		"dinamica": false,
		"una_sombra": false,
		"detalle": 0.0,
		"aspecto": {"velo": 16, "aire": true, "desenfoque": true, "corto": false}
	},
	"Media":
	{
		"calidad": "Media",
		"fps": 60,
		"dinamica": false,
		"ahorra": .75,
		"una_sombra": true,
		"detalle": 0.0,
		"aspecto": {"velo": 8, "aire": true, "desenfoque": true, "corto": false}
	},
	"Baja":
	{
		"calidad": "Baja",
		"fps": 60,
		"dinamica": true,
		"una_sombra": true,
		"detalle": 15.0,
		"aspecto": {"velo": 0, "aire": false, "desenfoque": true, "corto": true}
	},
	"Mínima":
	{
		"calidad": "Baja",
		"escala": .6,
		"lluvia": .3,
		"pasto": .2,
		"distancia": .45,
		"fps": 60,
		"dinamica": true,
		"una_sombra": true,
		"detalle": 13.5,
		"aspecto": {"velo": 0, "aire": false, "desenfoque": false, "corto": true}
	},
}
## Lo que se puede elegir a mano en cada fila de la ficha.
const OPCIONES := {
	"escala": [AUTO, "100", "75", "60", "50"],
	"fps": [AUTO, "30", "60", "120", "libre"],
	"dinamica": [AUTO, "si", "no"],
}
## Lo que va a la sección [equipo] de ajustes.cfg.
const GUARDADOS := [
	"placa",
	"fabricante",
	"procesador",
	"nucleos",
	"memoria_mb",
	"video_mb",
	"perfil",
	"fps",
	"ms",
	"segundos",
	"esquema",
	"version"
]

## Medición. La vista pesada: el frente de la estación desde la banquina, con el playón, el shop y la
## gomería (unas 1.200 llamadas de dibujo en Alta: más que cualquier vista del presupuesto).
const BANCO := [Vector3(1.5, 1.6, -16.5), Vector3(0, 1.0, -8)]
## Con la cámara a más de esto del banco (Detectar en el pueblo) se mide lo que se está mirando: lejos de
## la estación sus sectores están apagados y el banco pesaría de menos.
const BANCO_LEJOS := 60.0
## Un perfil entra si la vista pesada tarda a lo sumo esto (ms, mediana). Los 60 cuadros por segundo dan
## 16,7 ms: el resto queda para el juego que la medición no ve (historia, física, lluvia, relámpagos).
const HOLGURA_MS := 12.0
## Sólo se prueba el perfil de arriba si el actual tarda menos que esta fracción de la holgura (o que su
## `ahorra`, si lo tiene). Pasar de Baja a Media prende las sombras y compila sus sombreadores: medio
## segundo en la Mac de desarrollo y bastante más en una placa lenta. No se paga por las dudas.
const SOBRA := .5
## Si el perfil elegido tarda más del doble de la holgura, el tope de cuadros baja a 30.
const FPS_LENTO := 30
## Lo que tiene que mejorar el perfil más barato frente al anterior para que valga la pena verse peor.
const MEJORA_PERFIL := .1
## Cuadros que se tiran después de cambiar de perfil, cuadros que se miden y microsegundos por perfil.
const DESCARTE := 3
const MUESTRAS := 24
const PASO_US := 250000
## Una mediana a menos de esta fracción del refresco de la pantalla está clavada por el vsync (corregir()).
const CLAVADO := .06
## Lo que puede durar toda la medición (microsegundos) y lo mínimo que se mide un perfil ya empezado.
const LIMITE_US := 1500000
const MINIMO_US := 150000

## Resolución dinámica. Fracciones de la escala elegida, de entera a la más chica.
const ESCALONES := [1.0, .85, .72, .6, .5]
## Milisegundos de cuadros que se promedian en cada muestra.
const VENTANA_MS := 1000.0
## Un cuadro así de largo es un tirón (una carga, la ventana tapada): no cuenta.
const TIRON_MS := 250.0
## Pasado: la muestra supera el presupuesto por este factor. Holgado: queda por debajo de este otro.
## Entre los dos está la banda en la que no se toca nada.
const PASADO := 1.12
const HOLGADO := .8
## Muestras seguidas pasadas para bajar un escalón, y holgadas para subir uno.
const BAJAR_TRAS := 3
const SUBIR_TRAS := 5
## Con sincronización vertical o tope de cuadros el cuadro nunca dura menos que el presupuesto y no se ve
## cuánto sobra: después de estas muestras seguidas dentro del presupuesto se prueba un escalón arriba.
const ESPERA := 15
## Toda subida es una prueba: si antes de PRUEBA muestras hay que volver a bajar, las dos esperas se
## duplican (hasta CASTIGO_MAX veces la de fábrica); si aguanta, vuelven a la de fábrica. Así no oscila.
const PRUEBA := 10
const CASTIGO_MAX := 16
## Cuando sobra de verdad (se ve con el cuadro libre) la espera no se estira tanto.
const CASTIGO_HOLGADO := 4
## Después de bajar se miran estas muestras: si el cuadro no mejoró al menos MEJORA, la placa no era el
## cuello (son llamadas de dibujo o el procesador). Se vuelve al escalón de antes y no se toca nada por
## DESCANSO muestras (se duplica cada vez, hasta DESCANSO_MAX).
const EVALUAR := 2
const MEJORA := .05
const DESCANSO := 60
const DESCANSO_MAX := 600

var j
## ajustes.gd.
var a
## Lo que se sabe del equipo y lo que se decidió: placa, fabricante, procesador, nucleos, memoria_mb,
## video_mb (-1: Compatibility no dice cuánta memoria de video hay), perfil, fps, ms (por perfil medido),
## segundos (lo que tardó la medición), esquema y version.
var datos := {}
## Factores con nombre que achican la vista (factor()): [factor, piso].
var factores := {}
## Verdadero cuando es el juego de verdad: ni prueba ni --script ni sin ventana.
var vivo := false
## Tope de cuadros y vsync sólo se aplican con ventana propia (las mediciones ponen los suyos).
var ventana := false
var midiendo := false
## Milisegundos que tiene que cumplir un perfil en la medición.
var holgura := HOLGURA_MS
## Escalón de la resolución dinámica (índice de ESCALONES) y veces que cambió.
var escalon := 0
var cambios := 0
var resumen: Label
var boton_detectar: Button
var _simulado := {}
var _vigente := {}
var _dinamica := false
var _antes := 0
var _suma := 0.0
var _cuadros := 0
var _lentos := 0
var _holgados := 0
var _justos := 0
var _castigo := 1
var _desde_subir := -1
var _evaluar := 0
var _media_antes := 0.0
var _descanso := 0
var _descanso_largo := DESCANSO
var _banco: SubViewport
var _limite := 0
var _previo := {}
var _avisado := Vector2i.ZERO
var _periodo := 0.0
## El perfil que la medición está probando ("" fuera de ella).
var _probando := ""


func montar(ajustes) -> void:
	a = ajustes
	j = a.j
	name = "Equipo"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process_input(false)
	a.add_child(self)
	var arbol: SceneTree = j.get_tree()
	_simulado = arbol.get_meta(&"tn_equipo", {})
	var con_ventana := DisplayServer.get_name() != "headless"
	vivo = arbol.get_script() == null and not j.prueba and con_ventana
	ventana = vivo or _simulado.get("ventana", false)
	holgura = _simulado.get("holgura", HOLGURA_MS)
	datos = inventario()
	datos.perfil = por_nombre(datos)
	datos.fps = PERFILES[datos.perfil].fps


## Lo que el sistema dice del equipo. Lo que la meta `tn_equipo` trae va encima (equipos simulados).
func inventario() -> Dictionary:
	var memoria: Dictionary = OS.get_memory_info()
	var d := {
		"placa": RenderingServer.get_video_adapter_name(),
		"fabricante": RenderingServer.get_video_adapter_vendor(),
		"procesador": OS.get_processor_name(),
		"nucleos": OS.get_processor_count(),
		"memoria_mb": int(memoria.get("physical", 0) / 1048576.0),
		"video_mb": -1,
		"sin_ventana": DisplayServer.get_name() == "headless",
	}
	for clave in _simulado:
		if d.has(clave):
			d[clave] = _simulado[clave]
	return d


func _coincide(texto: String, patron: String) -> bool:
	var r := RegEx.new()
	r.compile(patron)
	return r.search(texto) != null


## Qué clase de placa es por el nombre: «software», «integrada», «dedicada» o «desconocida».
func clase(maquina: Dictionary) -> String:
	var nombre := (str(maquina.get("placa", "")) + " " + str(maquina.get("fabricante", ""))).to_lower().strip_edges()
	if nombre == "":
		return "desconocida"
	for marca in ["llvmpipe", "swiftshader", "softpipe", "software", "basic render", "gdi generic"]:
		if marca in nombre:
			return "software"
	# Las APU de AMD por modelo (Radeon 660M, 760M, 780M) y las de los Core Ultra («Intel(R) Arc(TM)
	# Graphics», 140V) llevan el nombre de las dedicadas: la letra y el número las separan.
	if _coincide(nombre, "radeon(\\(tm\\))? \\d{3}m\\b|radeon hd \\d{4}[dg]\\b"):
		return "integrada"
	if _coincide(nombre, "arc(\\(tm\\))? [ab]\\d{3}\\b|radeon hd \\d{4}\\b"):
		return "dedicada"
	if "arc" in nombre and "intel" in nombre:
		return "integrada"
	for marca in ["nvidia", "geforce", "quadro", "radeon rx", "radeon pro", "apple"]:
		if marca in nombre:
			return "dedicada"
	# Las integradas de Intel, las APU de AMD, las de teléfono y las de las máquinas virtuales.
	for marca in [
		"intel",
		"radeon(tm) graphics",
		"radeon graphics",
		"vega",
		"adreno",
		"mali",
		"powervr",
		"vmware",
		"virtualbox",
		"parallels",
		"svga"
	]:
		if marca in nombre:
			return "integrada"
	return "desconocida"


## El perfil con el que se arranca antes de medir (y el que queda si no se puede medir).
func por_nombre(maquina: Dictionary) -> String:
	var orden := PERFILES.keys()
	var elegido := "Media"
	match clase(maquina):
		"software":
			elegido = "Mínima"
		"integrada":
			elegido = "Baja"
		"dedicada":
			elegido = "Alta"
		_:
			# Sin ventana no hay nada que dibujar (las pruebas): el juego tal como se diseñó.
			elegido = "Alta" if maquina.get("sin_ventana", false) else "Media"
	return orden[maxi(orden.find(elegido), orden.find(tope(maquina)))]


## El mejor perfil que se le permite a este equipo, mida lo que mida: la medición mira una vista quieta
## y no ve el procesador ocupado con la historia, ni la memoria que comparte una integrada.
func tope(maquina: Dictionary) -> String:
	var tipo := clase(maquina)
	var nucleos: int = maquina.get("nucleos", 0)
	var memoria: int = maquina.get("memoria_mb", 0)
	var video: int = maquina.get("video_mb", -1)
	if tipo == "software" or (nucleos > 0 and nucleos <= 2):
		return "Baja"
	if tipo == "integrada" and memoria > 0 and memoria <= 4096:
		return "Baja"
	if video > 0 and video < 512:
		return "Baja"
	return PERFILES.keys()[0]


func pasa(ms: float) -> bool:
	return ms <= holgura


## Recorre los perfiles midiendo y devuelve {perfil, fps, ms}. `medidor(nombre)` devuelve los
## milisegundos por cuadro de la vista pesada con ese perfil, o un número negativo si no se pudo medir
## (sin tiempo, la ventana no dibujó). Arranca por el del nombre: si pasa holgado prueba el de arriba, si
## no pasa baja hasta el primero que pase. Sin medidor queda el del nombre.
func elegir(maquina: Dictionary, medidor: Callable) -> Dictionary:
	var orden := PERFILES.keys()
	var mejor := orden.find(tope(maquina))
	var i := orden.find(por_nombre(maquina))
	var ms := {}
	var r := {"perfil": orden[i], "fps": PERFILES[orden[i]].fps, "ms": ms}
	if not medidor.is_valid():
		return r
	var m: float = await medidor.call(orden[i])
	if m < 0.0:
		return r
	ms[orden[i]] = m
	if pasa(m):
		while i > mejor and m <= holgura * PERFILES[orden[i]].get("ahorra", SOBRA):
			m = await medidor.call(orden[i - 1])
			if m < 0.0:
				break
			ms[orden[i - 1]] = m
			if not pasa(m):
				break
			i -= 1
	else:
		while i < orden.size() - 1:
			i += 1
			# El que sigue no puede pasar ni ahorrando todo lo que ahorra: no se mide.
			if i < orden.size() - 1 and not pasa(m * PERFILES[orden[i]].get("ahorra", 0.0)):
				continue
			m = await medidor.call(orden[i])
			if m < 0.0:
				# Sin tiempo para medirlo: queda el de abajo del último que no pasó.
				break
			ms[orden[i]] = m
			if pasa(m):
				break
	# Nada pasó y el último casi no mejoró al anterior: el cuello no son los píxeles (son las llamadas de
	# dibujo o el procesador). Queda el anterior, que se ve mejor y cuesta lo mismo.
	if i > 0 and ms.has(orden[i]) and ms.has(orden[i - 1]) and not pasa(ms[orden[i]]):
		if ms[orden[i]] > ms[orden[i - 1]] * (1.0 - MEJORA_PERFIL):
			i -= 1
	r.perfil = orden[i]
	r.fps = PERFILES[orden[i]].fps
	# Ni así llega: mejor treinta cuadros parejos que cuarenta a los saltos.
	var final: float = ms.get(orden[i], ms.values().max())
	if final > holgura * 2.0:
		r.fps = FPS_LENTO
	return r


## Verdadero si este equipo ya se midió con este esquema.
func medido() -> bool:
	var ms = datos.get("ms", {})
	return ms is Dictionary and ms.size() > 0 and datos.get("esquema", 0) == ESQUEMA


func puede_medir() -> bool:
	if j == null or j.prueba or DisplayServer.get_name() == "headless":
		return false
	return vivo or _simulado.get("medir", false)


## Lo llama turno.gd detrás de la pantalla de carga: mide una sola vez por equipo.
func arrancar(carga = null) -> void:
	if puede_medir() and not medido():
		await detectar(carga)
	# Lo último de la carga: si el precalentado dejó la vista en otro tamaño, vuelve al decidido, y el tope
	# de cuadros y el vsync, a los de Ajustes.
	_poner_vista()
	_poner_ventana()


## Mide y decide de nuevo. Es el botón «Detectar»; sin ventana decide sólo por el nombre.
func detectar(carga = null) -> void:
	if midiendo or a == null:
		return
	midiendo = true
	set_process_input(true)
	refrescar()
	var maquina := inventario()
	var r: Dictionary
	if puede_medir():
		var t0 := Time.get_ticks_usec()
		await _abrir_banco(carga)
		Carga.anotar("equipo.elegir")
		r = await elegir(maquina, _medir_perfil)
		Carga.anotar("equipo.cerrar")
		_cerrar_banco()
		_aplicar_decision(r, maquina)
		# Dos cuadros con lo decidido, todavía detrás de la carga: lo que cambió compila acá.
		for i in 2:
			await RenderingServer.frame_post_draw
		datos.segundos = (Time.get_ticks_usec() - t0) / 1e6
	else:
		_aplicar_decision(await elegir(maquina, Callable()), maquina)
	midiendo = false
	set_process_input(false)
	_poner_ventana()
	asentar()


## Toma una decisión ({perfil, fps, ms}) para este equipo y la aplica. Sólo escribe la calidad si está
## en automática; escala, tope de cuadros y resolución dinámica elegidos a mano quedan como están.
func decidir(r: Dictionary, maquina := {}) -> void:
	_aplicar_decision(r, maquina)
	asentar()


func _aplicar_decision(r: Dictionary, maquina: Dictionary) -> void:
	datos = inventario() if maquina.is_empty() else maquina.duplicate()
	datos.merge(r, true)
	if not PERFILES.has(datos.get("perfil", "")):
		datos.perfil = por_nombre(datos)
	datos.esquema = ESQUEMA
	datos.version = str(ProjectSettings.get_setting("application/config/version", ""))
	if a.valores.automatica:
		a.valores.calidad = PERFILES[datos.perfil].calidad
	_reiniciar_dinamica()
	a.aplicar()


## Muestra lo decidido en Ajustes y lo guarda.
func asentar() -> void:
	if a.controles.size() > 0:
		a.refrescar()
	if a.persistir and not j.prueba:
		a.guardar()


## Lee la sección [equipo] y lo que quedó en automático. Va después de ajustes.leer().
func leer(ruta: String) -> void:
	var cfg := ConfigFile.new()
	var hay := cfg.load(ruta) == OK
	var v: Dictionary = a.valores
	# Quien ya tenía una calidad elegida (un ajustes.cfg de antes de «Automática») la conserva.
	if hay and cfg.has_section_key("ajustes", "calidad") and not cfg.has_section_key("ajustes", "automatica"):
		v.automatica = false
	for clave in OPCIONES:
		if v[clave] not in OPCIONES[clave]:
			v[clave] = AUTO
	datos = inventario()
	var guardado := {}
	if hay and cfg.has_section("equipo"):
		for clave in cfg.get_section_keys("equipo"):
			if clave in GUARDADOS:
				guardado[clave] = cfg.get_value("equipo", clave)
	# Otra placa u otro procesador (el archivo viajó, cambió la máquina): lo medido no vale.
	var misma: bool = (
		guardado.get("placa", null) == datos.placa and guardado.get("procesador", null) == datos.procesador
	)
	if misma and guardado.get("esquema", 0) == ESQUEMA and guardado.get("ms") is Dictionary:
		datos.merge(guardado, true)
	if not (datos.get("perfil") is String and PERFILES.has(datos.perfil)):
		datos.perfil = por_nombre(datos)
	if not (datos.get("fps") is int):
		datos.fps = PERFILES[datos.perfil].fps
	if v.automatica:
		v.calidad = PERFILES[datos.perfil].calidad


func guardar(cfg: ConfigFile) -> void:
	for clave in GUARDADOS:
		if datos.has(clave):
			cfg.set_value("equipo", clave, datos[clave])


## Los valores de fábrica de este equipo: todo en automático, con la calidad de su perfil.
func inicial(v: Dictionary) -> void:
	if PERFILES.has(datos.get("perfil", "")):
		v.calidad = PERFILES[datos.perfil].calidad


## El nombre del perfil en uso: el del equipo si la calidad está en automática, o el de la calidad a mano.
func perfil() -> String:
	# Midiendo, rige el perfil que se prueba: las capas (aspecto.gd) prenden lo de ese perfil.
	if _probando != "":
		return _probando
	var v: Dictionary = a.valores
	var p: String = datos.get("perfil", "")
	# Si algo forzó otra calidad sin guardar (ajustes.calidad(), las mediciones), manda la calidad.
	if v.get("automatica", false) and PERFILES.has(p) and PERFILES[p].calidad == v.calidad:
		return p
	return v.calidad


## Un perfil entero: la fila de ajustes.CALIDADES de su calidad con lo que el perfil cambia encima.
func completo(nombre: String) -> Dictionary:
	var base: Dictionary = PERFILES[nombre]
	var c: Array = a.CALIDADES[base.calidad]
	var p := {"msaa": c[0], "escala": c[1], "sombras": c[2], "lluvia": c[3], "pasto": c[4], "distancia": c[5]}
	p.merge(base, true)
	p.nombre = nombre
	return p


## Lo que rige ahora: el perfil en uso con lo elegido a mano encima. Claves: nombre, calidad, msaa, escala
## (fracción de RESOLUCION, sin la resolución dinámica), sombras, lluvia, pasto, distancia, fps, vsync,
## dinamica y las que otra capa haya sumado a PERFILES.
func vigente() -> Dictionary:
	var v: Dictionary = a.valores
	var p := completo(perfil())
	if v.get("automatica", false) and p.nombre == datos.get("perfil", "") and datos.get("fps") is int:
		p.fps = datos.fps
	var escala: String = v.get("escala", AUTO)
	if escala != AUTO:
		p.escala = int(escala) / 100.0
	var fps: String = v.get("fps", AUTO)
	if fps != AUTO:
		p.fps = 0 if fps == "libre" else int(fps)
	var dinamica: String = v.get("dinamica", AUTO)
	if dinamica != AUTO:
		p.dinamica = dinamica == "si"
	p.vsync = v.get("vsync", true)
	return p


## El único lugar donde se decide cómo se dibuja.
func aplicar() -> void:
	if j == null:
		return
	_vigente = vigente()
	var p := _vigente
	if _dinamica != p.dinamica:
		_dinamica = p.dinamica
		_reiniciar_dinamica()
	j.aplicar_calidad([p.msaa, fraccion(), p.sombras, p.lluvia, p.pasto, p.distancia])
	_poner_vista()
	_poner_ventana()


## Tope de cuadros y sincronización vertical. Midiendo quedan sueltos: los pone al terminar.
func _poner_ventana() -> void:
	if not ventana or midiendo or _vigente.is_empty():
		return
	if Engine.max_fps != _vigente.fps:
		Engine.max_fps = _vigente.fps
	var modo := DisplayServer.VSYNC_ENABLED if _vigente.vsync else DisplayServer.VSYNC_DISABLED
	if DisplayServer.window_get_vsync_mode() != modo:
		DisplayServer.window_set_vsync_mode(modo)


## Otra capa achica (o agranda) la vista por un factor con nombre. Con 1 deja de contar. Con `piso` (una
## fracción de RESOLUCION) la capa no achica por debajo de eso: si la vista ya viene más chica, no la toca.
func factor(nombre: String, f: float, piso := 0.0) -> void:
	if is_equal_approx(f, 1.0):
		factores.erase(nombre)
	else:
		factores[nombre] = [f, piso]
	# Midiendo, la vista es la del perfil que se prueba: el factor queda anotado para después.
	if midiendo:
		return
	if a:
		_vigente = vigente()
	_poner_vista()


## La fracción de RESOLUCION a la que se dibuja ahora: escala, factores y resolución dinámica.
func fraccion() -> float:
	if _vigente.is_empty():
		_vigente = vigente()
	var f: float = _vigente.escala * ESCALONES[escalon]
	for capa: Array in factores.values():
		f *= clampf(maxf(capa[0], capa[1] / f), capa[0], maxf(capa[0], 1.0))
	return maxf(f, ESCALA_MINIMA)


func _poner_vista() -> void:
	if j == null or j.vista == null:
		return
	var t := Vector2i((RESOLUCION * fraccion()).round())
	if j.vista.size != t:
		j.vista.size = t
	if t != _avisado:
		_avisado = t
		vista_cambiada.emit(t)


## Milisegundos por cuadro que tiene que cumplir la resolución dinámica: el tope de cuadros o sesenta.
func presupuesto() -> float:
	var fps: int = _vigente.get("fps", 0)
	return 1000.0 / (fps if fps > 0 and fps < 60 else 60)


func _reiniciar_dinamica() -> void:
	escalon = 0
	_suma = 0.0
	_cuadros = 0
	_lentos = 0
	_holgados = 0
	_justos = 0
	_castigo = 1
	_desde_subir = -1
	_evaluar = 0
	_descanso = 0
	_descanso_largo = DESCANSO


func _process(_dt: float) -> void:
	var ahora := Time.get_ticks_usec()
	var ms := (ahora - _antes) / 1000.0
	_antes = ahora
	# Detrás de una carga, midiendo o con la ventana sin foco los cuadros no dicen nada del juego.
	var atenta: bool = _simulado.get("sin_foco", false) or DisplayServer.window_is_focused()
	if not vivo or not _dinamica or midiendo or j.carga != null or not atenta:
		_suma = 0.0
		_cuadros = 0
		return
	cuadro(ms)


## Un cuadro de `ms` milisegundos para la resolución dinámica. Lo llama _process con el reloj de verdad
## y las pruebas con tiempos inventados.
func cuadro(ms: float) -> void:
	if not _dinamica or ms > TIRON_MS:
		return
	_suma += ms
	_cuadros += 1
	if _suma < VENTANA_MS:
		return
	var media := _suma / _cuadros
	_suma = 0.0
	_cuadros = 0
	_muestra(media)


## Una muestra: el promedio de alrededor de un segundo de cuadros.
func _muestra(media: float) -> void:
	var tope_ms := presupuesto()
	if _evaluar > 0:
		_evaluar -= 1
		if _evaluar > 0:
			return
		if media > _media_antes * (1.0 - MEJORA):
			# Achicar la vista no alivió el cuadro: vuelve y deja de insistir un buen rato.
			_cambiar(-1)
			_descanso = _descanso_largo
			_descanso_largo = mini(_descanso_largo * 2, DESCANSO_MAX)
			return
		_descanso_largo = DESCANSO
	if _descanso > 0:
		_descanso -= 1
		return
	if _desde_subir >= 0:
		_desde_subir += 1
		if _desde_subir >= PRUEBA:
			# El escalón de arriba aguantó.
			_desde_subir = -1
			_castigo = 1
	if media > tope_ms * PASADO:
		_holgados = 0
		_justos = 0
		_lentos += 1
		if _lentos >= BAJAR_TRAS and escalon < ESCALONES.size() - 1 and fraccion() > ESCALA_MINIMA:
			if _desde_subir >= 0:
				# Se probó subir y hubo que volver: la próxima prueba tarda el doble.
				_castigo = mini(_castigo * 2, CASTIGO_MAX)
				_desde_subir = -1
			else:
				_media_antes = media
				_evaluar = EVALUAR
			_cambiar(1)
		return
	_lentos = 0
	if escalon == 0:
		return
	# Dentro del presupuesto cuenta siempre; holgado, sólo si viene seguido.
	_justos += 1
	_holgados = _holgados + 1 if media <= tope_ms * HOLGADO else 0
	if _holgados >= SUBIR_TRAS * mini(_castigo, CASTIGO_HOLGADO) or _justos >= ESPERA * _castigo:
		_cambiar(-1)
		_desde_subir = 0


func _cambiar(paso: int) -> void:
	escalon = clampi(escalon + paso, 0, ESCALONES.size() - 1)
	cambios += 1
	_lentos = 0
	_holgados = 0
	_justos = 0
	_poner_vista()


## Mientras mide, las teclas y los clics no llegan a nadie: son un par de segundos.
func _input(e: InputEvent) -> void:
	if midiendo and (e is InputEventKey or e is InputEventMouseButton):
		get_viewport().set_input_as_handled()


## La medición dibuja en una vista aparte, del mismo tamaño y con el mismo mundo, mientras la del juego
## queda quieta con su último cuadro: detrás de la carga no se ve y en Ajustes parece una pausa.
func _abrir_banco(carga) -> void:
	_previo = {
		"vsync": DisplayServer.window_get_vsync_mode(),
		"fps": Engine.max_fps,
		"calidad": a.valores.calidad,
		"modo": j.vista.render_target_update_mode,
	}
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	# `vsync_forzado` en la meta de prueba clava el cuadro en 60 por segundo, como un controlador que no
	# deja sacar la sincronización vertical en una pantalla de 60 Hz.
	Engine.max_fps = 60 if _simulado.get("vsync_forzado", false) else 0
	if carga:
		carga.avance(.99)
	_banco = SubViewport.new()
	_banco.world_3d = j.vista.find_world_3d()
	var cam := Camera3D.new()
	_banco.add_child(cam)
	add_child(_banco)
	var mira: Camera3D = j.vista.get_camera_3d()
	if carga == null and mira and mira.global_position.distance_to(BANCO[0]) > BANCO_LEJOS:
		cam.global_transform = mira.global_transform
		cam.fov = mira.fov
		cam.far = mira.far
	else:
		cam.fov = 65.0
		cam.far = 135.0
		cam.look_at_from_position(BANCO[0], BANCO[1])
	cam.current = true
	j.vista.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_banco.render_target_update_mode = SubViewport.UPDATE_DISABLED
	await _calibrar()
	_banco.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_limite = Time.get_ticks_usec() + LIMITE_US


func _cerrar_banco() -> void:
	_probando = ""
	_banco.queue_free()
	_banco = null
	j.vista.render_target_update_mode = _previo.modo
	a.valores.calidad = _previo.calidad
	Engine.max_fps = _previo.fps
	DisplayServer.window_set_vsync_mode(_previo.vsync)


## Si el controlador fuerza la sincronización vertical, la medición queda clavada en el refresco de la
## pantalla y no dice cuánto tarda el cuadro: sólo que llega. Con 60 Hz o más eso cuenta como pasar justo
## (sin sobra: no se prueba el perfil de arriba) en vez de mandar a un equipo rápido al perfil más bajo.
## `periodo` son los milisegundos de un refresco, o cero si el cuadro corre suelto (_calibrar()).
func corregir(ms: float, periodo: float) -> float:
	if periodo <= 0.0 or periodo > 17.6:
		return ms
	return minf(ms, holgura) if absf(ms - periodo) < periodo * CLAVADO else ms


## Unos cuadros sin nada 3D que dibujar: si igual duran un refresco entero, el vsync está forzado.
func _calibrar() -> void:
	_periodo = 0.0
	var refresco := 60.0 if _simulado.get("vsync_forzado", false) else DisplayServer.screen_get_refresh_rate()
	if refresco <= 0.0:
		return
	var arbol := get_tree()
	var tiempos := PackedFloat64Array()
	var antes := Time.get_ticks_usec()
	for i in DESCARTE + 5:
		await arbol.process_frame
		var ahora := Time.get_ticks_usec()
		if i >= DESCARTE:
			tiempos.append((ahora - antes) / 1000.0)
		antes = ahora
	tiempos.sort()
	if tiempos[tiempos.size() / 2] > 1000.0 / refresco * (1.0 - CLAVADO):
		_periodo = 1000.0 / refresco


## Milisegundos por cuadro (mediana) de la vista pesada con un perfil. Negativo: no quedó tiempo o la
## ventana no dibujó (tapada o minimizada, el motor procesa pero no dibuja).
func _medir_perfil(nombre: String) -> float:
	if Time.get_ticks_usec() > _limite:
		return -1.0
	var p := completo(nombre)
	_probando = nombre
	# turno.aplicar_calidad les pasa a las luces la calidad guardada.
	a.valores.calidad = p.calidad
	j.aplicar_calidad([p.msaa, maxf(p.escala, ESCALA_MINIMA), p.sombras, p.lluvia, p.pasto, p.distancia])
	_banco.msaa_3d = j.vista.msaa_3d
	_banco.size = j.vista.size
	var arbol := get_tree()
	for i in DESCARTE:
		await arbol.process_frame
	var dibujados := Engine.get_frames_drawn()
	var tiempos := PackedFloat64Array()
	var antes := Time.get_ticks_usec()
	var fin := maxi(mini(antes + PASO_US, _limite), antes + MINIMO_US)
	while tiempos.size() < MUESTRAS and antes < fin:
		await arbol.process_frame
		var ahora := Time.get_ticks_usec()
		tiempos.append((ahora - antes) / 1000.0)
		antes = ahora
	if Engine.get_frames_drawn() - dibujados < tiempos.size() - 1:
		return -1.0
	tiempos.sort()
	return corregir(tiempos[tiempos.size() / 2], _periodo)


## La calidad da una vuelta más larga que las demás: Automática, Alta, Media, Baja.
func ciclar_calidad() -> void:
	var v: Dictionary = a.valores
	var opciones: Array = [AUTO] + a.CALIDADES.keys()
	var actual: String = AUTO if v.automatica else v.calidad
	var siguiente: String = opciones[(opciones.find(actual) + 1) % opciones.size()]
	v.automatica = siguiente == AUTO
	a.cambiar("calidad", PERFILES[datos.perfil].calidad if siguiente == AUTO else siguiente)


## Las filas de la ficha Equipo. Lo llama ajustes.montar() entre dos marcas de ficha.
func montar_ficha() -> void:
	var ancho := 215
	a.texto(Copy.t("ajustes.equipo.rendimiento"), 80, 172, 320, 12, a.GRIS)
	a.selector("escala", Copy.t("ajustes.equipo.escala"), 80, 206, 460, OPCIONES.escala, ancho)
	a.selector("fps", Copy.t("ajustes.equipo.fps"), 80, 248, 460, OPCIONES.fps, ancho)
	# Como ajustes.interruptor(), con el botón del ancho de los selectores de esta ficha.
	a.texto(Copy.t("ajustes.equipo.vsync"), 80, 290, 460 - ancho - 6)
	var vsync: Button = a.boton("", 540 - ancho, 290, ancho, func(): a.cambiar("vsync", not a.valores.vsync))
	vsync.toggle_mode = true
	a.controles["vsync"] = vsync
	a.selector("dinamica", Copy.t("ajustes.equipo.dinamica"), 80, 332, 460, OPCIONES.dinamica, ancho)
	a.nota(Copy.t("ajustes.equipo.dinamica_ayuda"), 80, 374, 460)
	a.texto(Copy.t("ajustes.equipo.este_equipo"), 619, 172, 410, 12, a.GRIS)
	resumen = a.texto("", 619, 206, 449, 13)
	resumen.size.y = 150
	resumen.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	resumen.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	boton_detectar = a.boton(Copy.t("ajustes.equipo.detectar"), 619, 374, 240, detectar)
	a.nota(Copy.t("ajustes.equipo.detectar_ayuda"), 619, 416, 449)


## Los textos de las filas que tienen «Automática» y el resumen del equipo. Va al final de ajustes.refrescar().
func refrescar() -> void:
	if a == null or not a.controles.has("escala"):
		return
	var v: Dictionary = a.valores
	var p := vigente()
	if v.automatica:
		a.controles.calidad.text = Copy.t("ajustes.equipo.automatica")
	var por_ciento := Copy.t("ajustes.equipo.porcentaje", {"valor": roundi(p.escala * 100.0)})
	a.controles.escala.text = _rotulo(v.escala, por_ciento, true)
	var cuadros := (
		Copy.t("ajustes.equipo.fps_valor", {"valor": p.fps}) if p.fps > 0 else Copy.t("ajustes.equipo.sin_tope")
	)
	a.controles.fps.text = _rotulo(v.fps, cuadros, false)
	a.controles.dinamica.text = _rotulo(v.dinamica, Copy.t("ajustes.si") if p.dinamica else Copy.t("ajustes.no"), true)
	boton_detectar.disabled = midiendo
	boton_detectar.text = Copy.t("ajustes.equipo.midiendo") if midiendo else Copy.t("ajustes.equipo.detectar")
	resumen.text = _resumen()


func _rotulo(valor: String, texto: String, femenino: bool) -> String:
	if valor != AUTO:
		return texto
	if femenino:
		return Copy.t("ajustes.equipo.automatica_valor", {"valor": texto})
	return Copy.t("ajustes.equipo.automatico_valor", {"valor": texto})


## Cómo se llama un perfil en pantalla.
func nombre_de(nombre: String) -> String:
	match nombre:
		"Alta":
			return Copy.t("ajustes.alta")
		"Media":
			return Copy.t("ajustes.media")
		"Baja":
			return Copy.t("ajustes.baja")
		"Mínima":
			return Copy.t("ajustes.equipo.perfil.minima")
	return nombre


func _resumen() -> String:
	var lineas := PackedStringArray()
	var placa: String = str(datos.get("placa", ""))
	lineas.append(placa if placa != "" else Copy.t("ajustes.equipo.sin_placa"))
	var memoria: int = datos.get("memoria_mb", 0)
	lineas.append(
		Copy.t(
			"ajustes.equipo.procesador",
			{
				"procesador": str(datos.get("procesador", "")),
				"nucleos": datos.get("nucleos", 0),
				"memoria": roundi(memoria / 1024.0)
			}
		)
	)
	var sugerido := nombre_de(str(datos.get("perfil", "")))
	var ms: Dictionary = datos.get("ms", {}) if datos.get("ms") is Dictionary else {}
	if ms.has(datos.get("perfil", "")):
		var medida := ("%.1f" % float(ms[datos.perfil])).replace(".", ",")
		lineas.append(Copy.t("ajustes.equipo.perfil_medido", {"perfil": sugerido, "ms": medida}))
	else:
		lineas.append(Copy.t("ajustes.equipo.perfil_sin_medir", {"perfil": sugerido}))
	if not a.valores.automatica:
		lineas.append(Copy.t("ajustes.equipo.calidad_manual", {"calidad": nombre_de(a.valores.calidad)}))
	return "\n".join(lineas)
