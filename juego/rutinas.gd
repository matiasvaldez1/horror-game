extends Node3D
## Agenda, relaciones y conocimientos de la gente de El Tala.
## Cacho (el borracho) cambia de lugar con el reloj de la historia. Los vecinos que coinciden en un lugar
## charlan entre ellos (corrillos) y Nico los oye al pasar; si se acerca, cambian de tema. Lo que Nico oye
## y lo que pregunta habilita temas nuevos en otros: el pueblo se pasa los chismes. Todo es opcional y
## no mueve el objetivo. Vive en desvio_vida.gd como `vida.rutinas`.
const Copy = preload("res://copy.gd")
const Personas = preload("res://personas.gd")
const Charlas = preload("res://charlas.gd")
const Tramos = preload("res://tramos.gd")
const CACHO := "vec_borracho"
## Doña Irma (el actor vec_peaton): vive enfrente, en la casa del oeste, la de la tele (caserio.CASAS[0]).
## Mientras el pueblo está despierto sale a la galería y cada tanto cruza la ruta hasta la punta del
## playón, a ver por dónde anda Chiquito, y se vuelve. Igual los cinco días: cuando la tabla de tramos
## dice que el pueblo duerme (o hay tormenta, niebla o no hay luz) está adentro, con la tele.
const IRMA := "vec_peaton"
const IRMA_CASA := Vector3(-56.1, 0., -36.3)
## Por la huella hasta la tranquera de la estancia, la banquina, el cruce y la punta del playón.
const IRMA_CRUCE := [
	Vector3(-45., 0., -35.),
	Vector3(-36., 0., -34.5),
	Vector3(-26., 0., -34.9),
	Vector3(-21.8, 0., -33.2),
	Vector3(-21.6, 0., -30.4),
	Vector3(-21., 0., -28.2),
	Vector3(-19.2, 0., -18.3),
	Vector3(-15., 0., -18.2),
	Vector3(-14.5, 0., -15.4),
]
## El punto del cruce desde el que pisa el asfalto (a la ida) y al que llega del otro lado.
const IRMA_BANQUINA := 5
const IRMA_PLAYON := Vector3(-14.5, 0., -15.4)
## El poste de la galería donde ata a Chiquito el viernes y el sábado (perro.atado).
const IRMA_ATADERO := Vector3(-51.4, 0., -36.6)
## Con estos aspectos de luz no sale.
const IRMA_ADENTRO := ["tormenta", "niebla", "corte", "apagon", "noche_cerrada"]
## Más lejos que esto no se la arma ni se la mueve.
const VER_IRMA := 80.
## Segundos en la galería entre un cruce y otro, y en la punta del playón.
const IRMA_EN_CASA := Vector2(45., 80.)
const IRMA_EN_PLAYON := 22.
## Dónde está Cacho según el aspecto de luz del tramo (Tramos), igual los cinco días: a la tarde en la
## plaza, al caer el sol en la garita y de noche en el club. Tarde, con niebla o sin luz, duerme la mona y
## no se lo ve.
const AGENDA_LUZ := {"tarde": "plaza", "atardecer": "garita", "tormenta": "garita", "noche": "club"}
## [dónde se para, hacia dónde mira]. La plaza, al lado del banco del abuelo; la garita, al reparo del
## lado de la estación; el club, junto a Tito.
const LUGARES := {
	"plaza": [Vector3(63.75, -.06, 71.15), -.94],
	"garita": [Vector3(57.85, 0., -15.25), PI],
	"club": [Vector3(80.7, -.07, 101.95), -.7],
}
## Más lejos que esto Cacho no está (ni rig ni animación). Con histéresis para que no titile.
const VER := 46.
## Distancia a la que se oye un corrillo y a la que, si Nico se arrima, cambian de tema.
const OIR := 19.
const CERCA := 4.6
## Barrido de presencia: cinco veces por segundo alcanza (como cercania.gd).
const PASO := .2
## El controlador se apaga lejos del pueblo y de la garita (docs/Rendimiento.md, regla 4).
const CENTRO := Vector3(56., 0., 45.)
const RADIO := 150.
## Timbre de cada uno en las charlas al paso.
const VOCES := {
	"vec_kiosquera": "mariana",
	"vec_peaton": "mariana",
	"vec_banco": "ruben",
	"vec_tito": "ruben",
	CACHO: "ruben",
}
var j
var d
var fase_actual := ""
var lugar := ""
var cacho: Personas.Actor
## Dónde anda doña Irma: "" (adentro), "casa" (en la galería), "va", "playon" o "vuelve".
var irma := ""
## El día se la llevó (una charla en el shop, la ventanilla): la agenda no la toca hasta que la devuelva.
var irma_ocupada := false
var _irma_t := 20.
## El día se llevó a Cacho (la ventanilla, el miércoles): la agenda no lo toca hasta que lo devuelva.
var cacho_ocupado := false
var _irma_manda := ""
## Lo que el pueblo sabe y los corrillos llegan vacíos: los llena quien traiga el guion (el paquete del
## elenco), antes o después de montar.
## Temas que cada uno sabe: id de actor → [[tema, pregunta, respuesta, requisito, nota de la libreta], …].
## Requisito: "" o alternativas separadas por «|»: `oyo:<corrillo>`, `sabe:<id>:<tema>` o `dato:<clave>`.
var temas := {}
## Corrillos: {"id", "gente": [dos actores], "lineas": [[quién, texto], …] (quién es 0 o 1) y "corte": la
## línea con que cambian de tema si Nico se arrima}.
var corrillos := []
## El corrillo que está sonando ahora, la próxima línea y la espera hasta decirla.
var activo := {}
var linea := 0
var espera := 0.
var _t := 0.
var _gesto := 6.
var _ofrecidos := {}
var _azar := RandomNumberGenerator.new()
## Cómo lo recibe Cacho la primera vez, según dónde lo encuentra.
var SALUDOS := {
	"plaza": func(): return Copy.t("cacho.saludo_plaza"),
	"garita": func(): return Copy.t("cacho.saludo_garita"),
	"club": func(): return Copy.t("cacho.saludo_club"),
}
## Lo que Nico anota en la libreta de lo que le contaron: nota → función que devuelve el texto.
var RUMORES := {}


func montar(juego):
	j = juego
	d = j.desvio
	position = CENTRO
	j.cercania.actor(self, RADIO, _al_cambiar)
	fase("")


## La vida del pueblo cambia de tramo (lo llama desvio_vida.fase).
func fase(id: String):
	fase_actual = id
	lugar = AGENDA_LUZ.get(Tramos.rasgo(id, "luz"), "") if Tramos.existe(id) else ""
	activo = {}
	linea = 0
	if cacho:
		j.gente.ocultar(CACHO)
	# Doña Irma arranca cada tramo en su galería (o adentro, si es hora). El día que la necesite la llama.
	irma_ocupada = false
	_irma_manda = ""
	irma = ""
	_irma_t = _azar.randf_range(12., 30.)
	j.gente.ocultar(IRMA)
	set_process(id != "")


func _al_cambiar(cerca: bool):
	if not cerca:
		activo = {}
		if cacho:
			j.gente.ocultar(CACHO)
		if not irma_ocupada:
			irma = ""
			j.gente.ocultar(IRMA)


func _process(dt: float):
	if j.pausa or not d.activo:
		return
	_t += dt
	if _t < PASO:
		return
	var paso := _t
	_t = 0.
	var p: Vector3 = j.nico.position
	_agenda(paso, p)
	_irma(paso, p)
	if j.ui.modo != "" or j.lectura != "":
		return
	_corrillo(paso, p)


# --- Agenda de Cacho ----------------------------------------------------------


## Dónde tendría que estar Cacho ahora («» si no anda por ningún lado).
func donde() -> Vector3:
	return LUGARES[lugar][0] if lugar != "" else Vector3.INF


func _agenda(dt: float, p: Vector3):
	if cacho_ocupado:
		return
	if lugar == "":
		if cacho and cacho.raiz.visible:
			j.gente.ocultar(CACHO)
		return
	var sitio: Array = LUGARES[lugar]
	var lejos: float = p.distance_to(sitio[0])
	if cacho and cacho.raiz.visible and lejos > VER + 6.:
		j.gente.ocultar(CACHO)
		return
	if lejos > VER:
		return
	if not cacho:
		_armar()
	if not cacho.raiz.visible:
		j.gente.ubicar(CACHO, sitio[0], sitio[1])
	if (j.historia.quien == CACHO and j.ui.modo != "") or not activo.is_empty():
		return
	# Mira a Nico si lo tiene encima; si no, vuelve a lo suyo y de a ratos se acomoda.
	var hacia: Vector3 = p - cacho.raiz.position
	cacho.rumbo = atan2(hacia.x, hacia.z) if hacia.length_squared() < 30. else sitio[1]
	_gesto -= dt
	if _gesto <= 0.:
		_gesto = _azar.randf_range(9., 16.)
		j.gente.gesto(CACHO, "peso" if _azar.randf() < .6 else "negar")


func _armar():
	cacho = j.gente.vecino(j.g, CACHO, Copy.t("cacho.nombre"), .97, "#b47b5c", "#8f897d", "#5b4b3d", "#3b3935")
	var p := Personas.Pieza.new()
	# Boina negra caída para atrás.
	p.forma([[.15, .117, .128, -.012], [.205, .122, .13, -.02], [.24, .08, .086, -.03]], "#26231f", 10)
	p.terminar(cacho.cabeza, j.gente._material)
	# Cajita de vino en la izquierda, con la esquina doblada.
	p = Personas.Pieza.new()
	p.forma([[-.07, .032, .024], [.06, .032, .024], [.075, .012, .012]], "#cfc6ae", 4)
	p.frente(0, -.005, .025, .05, .05, "#7c2531")
	var vino := p.terminar(cacho.munecas[0], j.gente._material)
	vino.position = Vector3(.01, -.1, .03)


## Arma a Cacho durante la carga, oculto, para el día que lo trae a la estación: nada se arma en pleno juego.
func preparar_cacho():
	if not cacho:
		_armar()
		j.gente.ocultar(CACHO)


## El día se lleva a Cacho (true) o lo devuelve a su agenda (false). Ocupado, acá no se lo toca.
func ocupar_cacho(valor: bool):
	cacho_ocupado = valor
	if not valor and cacho:
		j.gente.ocultar(CACHO)


# --- Doña Irma ------------------------------------------------------------------


## El pueblo está despierto y se puede andar por afuera: doña Irma sale.
func irma_sale() -> bool:
	if not Tramos.existe(fase_actual) or Tramos.rasgo(fase_actual, "dormido"):
		return false
	return Tramos.rasgo(fase_actual, "luz") not in IRMA_ADENTRO


## El día la manda: "playon" (cruza y se queda en la punta del playón), "casa" (vuelve y se queda en la
## galería) o "" (sigue con su agenda). No la teletransporta: camina desde donde esté.
func irma_a(sitio: String):
	_irma_manda = sitio
	_irma_t = 0.


## El día se la lleva (true) o la devuelve a su agenda (false). Ocupada, acá no se la toca.
func ocupar_irma(valor: bool):
	irma_ocupada = valor
	if not valor:
		irma = ""
		_irma_t = 0.


func _irma(dt: float, p: Vector3):
	if irma_ocupada:
		return
	var a = j.gente._actores.get(IRMA)
	if a == null:
		return
	if not irma_sale() and _irma_manda == "":
		if irma != "":
			irma = ""
			j.gente.ocultar(IRMA)
		return
	var donde: Vector3 = a.raiz.position if irma != "" else IRMA_CASA
	var lejos := p.distance_to(donde)
	if lejos > VER_IRMA + 8.:
		# Nadie la ve: vuelve a su galería sin caminar.
		if irma != "":
			irma = ""
			j.gente.ocultar(IRMA)
		return
	if irma == "":
		if lejos > VER_IRMA:
			return
		irma = "casa"
		j.gente.ubicar(IRMA, IRMA_CASA, 0.)
		j.gente.reposo(IRMA, "peso")
	if j.ui.modo != "" or not a.camino.is_empty():
		return
	match irma:
		"casa":
			_irma_t -= dt
			if _irma_manda == "playon" or (_irma_manda == "" and _irma_t <= 0.):
				irma = "va"
				j.gente.andar(IRMA, IRMA_CRUCE.slice(0, IRMA_BANQUINA + 1), 1., PI * .5)
		"va":
			# En la banquina mira antes de pisar el asfalto: con algo viniendo, espera.
			if a.raiz.position.distance_to(IRMA_CRUCE[IRMA_BANQUINA]) < .4:
				if _viene_algo(a.raiz.position.x):
					return
				var rumbo: Vector3 = Vector3(-6.3, 0., -12.3) - IRMA_PLAYON
				j.gente.andar(IRMA, IRMA_CRUCE.slice(IRMA_BANQUINA + 1), 1., atan2(rumbo.x, rumbo.z))
			else:
				irma = "playon"
				_irma_t = IRMA_EN_PLAYON
				j.gente.gesto(IRMA, "buscar_adentro")
		"playon":
			_irma_t -= dt
			if _irma_manda == "casa" or (_irma_manda == "" and _irma_t <= 0.):
				irma = "vuelve"
				var orilla: Array = IRMA_CRUCE.slice(IRMA_BANQUINA + 1, IRMA_CRUCE.size() - 1)
				orilla.reverse()
				j.gente.andar(IRMA, orilla, 1., PI)
		"vuelve":
			# Otra vez en la banquina, del lado de la estación: mira y cruza.
			if a.raiz.position.distance_to(IRMA_CRUCE[IRMA_BANQUINA + 1]) < .4:
				if _viene_algo(a.raiz.position.x):
					return
				var vuelta: Array = IRMA_CRUCE.slice(0, IRMA_BANQUINA + 1)
				vuelta.reverse()
				vuelta.append(IRMA_CASA)
				j.gente.andar(IRMA, vuelta, 1., 0.)
			else:
				irma = "casa"
				_irma_t = _azar.randf_range(IRMA_EN_CASA.x, IRMA_EN_CASA.y)
				j.gente.reposo(IRMA, "peso")


## Un camión cerca de donde va a cruzar, o el auto de un cliente maniobrando.
func _viene_algo(x: float) -> bool:
	if j.playa.moviendo:
		return true
	# El camión va hacia el este: mientras no la haya pasado, no cruza.
	var camion = j.sonido.get("_truck")
	return camion != null and camion.playing and camion.global_position.x < x + 25.


# --- Corrillos ----------------------------------------------------------------


## ¿Está `id` en su lugar del corrillo, listo para charlar?
func presente(id: String) -> bool:
	var calle = d.vida.calle
	match id:
		"vec_kiosquera":
			return j.vecinos._elvira.raiz.visible and not j.vecinos.pueblo.noche
		IRMA:
			return irma == "playon" and calle.peaton.raiz.visible and not irma_ocupada
		"vec_banco":
			return (
				calle.banco.raiz.visible
				and not d.vida.picadito.vuelta
				and calle.banco.raiz.position.distance_to(calle.BANCO) < .6
			)
		"vec_tito":
			return calle.tito.raiz.visible
		CACHO:
			return cacho != null and cacho.raiz.visible
	return false


func _pos(id: String) -> Vector3:
	return j.gente._actores[id].raiz.position


func _centro(c: Dictionary) -> Vector3:
	return (_pos(c.gente[0]) + _pos(c.gente[1])) * .5


func _corrillo(dt: float, p: Vector3):
	if activo.is_empty():
		for c in corrillos:
			if d.datos.has("corrillo_" + c.id):
				continue
			if not (presente(c.gente[0]) and presente(c.gente[1])):
				continue
			if _centro(c).distance_to(p) > OIR:
				continue
			activo = c
			linea = 0
			espera = .8
			break
		return
	var c := activo
	if not (presente(c.gente[0]) and presente(c.gente[1])):
		_terminar()
		return
	var lejos: float = _centro(c).distance_to(p)
	if lejos > OIR + 6.:
		# Nico se fue. Lo que oyó, oyó; si no oyó nada, la charla puede volver a empezar.
		_terminar()
		return
	_sostener(c)
	if lejos < CERCA:
		# Cambian de tema y lo saludan. No se repite.
		var corte: Array = c.corte
		_decir(c.gente[corte[0]], corte[1], true)
		_terminar(true)
		return
	_mirarse(c)
	espera -= dt
	if espera > 0. or not j.hud.libre():
		return
	if linea >= c.lineas.size():
		_terminar()
		return
	var dicho: Array = c.lineas[linea]
	espera = _decir(c.gente[dicho[0]], dicho[1], false) + .45
	linea += 1


## Mientras charlan, doña Irma no se vuelve a su casa.
func _sostener(c: Dictionary):
	if IRMA in c.gente and irma == "playon":
		_irma_t = maxf(_irma_t, 1.5)


func _mirarse(c: Dictionary):
	for i in 2:
		var id: String = c.gente[i]
		if id in ["vec_kiosquera", "vec_banco"]:
			continue
		var hacia: Vector3 = _pos(c.gente[1 - i]) - _pos(id)
		j.gente._actores[id].rumbo = atan2(hacia.x, hacia.z)


func _terminar(corte := false):
	if not activo.is_empty() and (linea > 0 or corte):
		d.datos["corrillo_" + activo.id] = linea
		d.guardar()
	activo = {}
	linea = 0


## Una frase al paso, abajo, con el nombre de quien la dice. Devuelve cuánto lleva leerla.
func _decir(id: String, texto: String, a_nico: bool) -> float:
	var dicho := Copy.t("corrillo.dicho", {"quien": nombre(id), "linea": texto})
	j.hud.aviso(dicho, 2.4, 0)
	j.sonido.voz(VOCES.get(id, "ruben"))
	if j.gente._actores.has(id):
		j.gente.murmurar(id, texto)
		if a_nico:
			var hacia: Vector3 = j.nico.position - _pos(id)
			if id not in ["vec_kiosquera", "vec_banco"]:
				j.gente._actores[id].rumbo = atan2(hacia.x, hacia.z)
			j.gente.gesto(id, "saludo_corto")
		else:
			j.gente.gesto(id, "negar" if "?" in texto else "manos")
	return j.hud.lectura(dicho)


func nombre(id: String) -> String:
	match id:
		"vec_kiosquera":
			return Copy.t("vecinos.elvira")
		IRMA:
			return Copy.t("fondo.irma.nombre")
		"vec_banco":
			return Copy.t("abuelo.nombre")
		"vec_tito":
			return Copy.t("tito.nombre")
		"vec_pibe":
			return Copy.t("nieto.nombre")
		"vec_mecanico":
			return Copy.t("personaje.remisero")
		CACHO:
			return Copy.t("cacho.nombre")
	return id


# --- Lo que sabe cada uno -----------------------------------------------------


func _indice(id: String, tema: String) -> int:
	var lista: Array = temas.get(id, [])
	for i in lista.size():
		if lista[i][0] == tema:
			return i
	return -1


## ¿Nico ya le preguntó a `id` por `tema`?
func sabe(id: String, tema: String) -> bool:
	var i := _indice(id, tema)
	return i >= 0 and (int(d.datos.get("rutina_" + id, 0)) & (1 << i)) != 0


func _cumple(requisito: String) -> bool:
	if requisito == "":
		return true
	for alternativa in requisito.split("|"):
		var partes := alternativa.split(":")
		match partes[0]:
			"oyo":
				if int(d.datos.get("corrillo_" + partes[1], 0)) >= 1:
					return true
			"sabe":
				if sabe(partes[1], partes[2]):
					return true
			"dato":
				if d.datos.get(partes[1], false):
					return true
	return false


## Índices de los temas de `id` que Nico todavía no preguntó y que ya puede preguntar.
func pendientes(id: String) -> Array:
	var lista := []
	var hecho := int(d.datos.get("rutina_" + id, 0))
	var suyos: Array = temas.get(id, [])
	for i in suyos.size():
		if hecho & (1 << i) == 0 and _cumple(suyos[i][3]):
			lista.append(i)
	return lista


## Charla propia (Cacho, y Elvira, el mecánico y Aníbal cuando tienen algo nuevo que contar).
## Devuelve false si no hay nada que decir y la charla de siempre sigue de largo.
func hablar(id: String) -> bool:
	if not d.activo or not temas.has(id):
		return false
	var lista := pendientes(id)
	if id != CACHO and lista.is_empty():
		return false
	_ofrecidos[id] = lista.slice(0, 2)
	var saludo := ""
	match id:
		CACHO:
			if not d.datos.get(CACHO, false):
				saludo = SALUDOS[lugar].call() if SALUDOS.has(lugar) else Copy.t("cacho.reencuentro")
			elif lista.is_empty():
				saludo = Copy.t("cacho.despedida")
			else:
				saludo = Copy.t("cacho.reencuentro")
			d.datos[CACHO] = true
			d.guardar()
			var hacia: Vector3 = j.nico.position - cacho.raiz.position
			cacho.rumbo = atan2(hacia.x, hacia.z)
		"vec_kiosquera":
			saludo = Copy.t("elvira.saludo_charla")
		"vec_mecanico":
			saludo = Copy.t("mecanico.saludo_charla")
	var opciones := []
	for i in _ofrecidos[id]:
		opciones.append(temas[id][i][1])
	opciones.append(Copy.t("conversacion.chau"))
	j.historia.hablar("d/rutina_" + id, nombre(id), saludo, opciones, id)
	return true


## Preguntas que se suman a la charla de siempre de los vecinos de calle.gd (antes del «chau»).
func extras(id: String) -> Array:
	if not temas.has(id):
		return []
	_ofrecidos[id] = pendientes(id).slice(0, 1)
	var opciones := []
	for i in _ofrecidos[id]:
		opciones.append(temas[id][i][1])
	return opciones


## Nico eligió la opción `i` de lo que se le ofreció a `id`. Más allá de la lista es el «chau».
func elegir(id: String, i: int):
	var ofrecidos: Array = _ofrecidos.get(id, [])
	if i < 0 or i >= ofrecidos.size():
		return
	var n: int = ofrecidos[i]
	var tema: Array = temas[id][n]
	d.datos["rutina_" + id] = int(d.datos.get("rutina_" + id, 0)) | (1 << n)
	if tema[4] != "":
		d.datos["nota_" + tema[4]] = j.hud.reloj.text
		# Lo importante también queda en Conversaciones, con el nombre de quien lo dijo.
		Charlas.agregar(d, "rumor." + tema[4], nombre(id))
	d.guardar()
	_ofrecidos.erase(id)
	j.historia.hablar("d/rutina_fin", nombre(id), tema[2], [Copy.t("conversacion.seguir")], id)


## Respuesta a una charla propia (desvio.responder la manda acá).
func responder(nodo: String, i: int):
	if nodo == "rutina_fin":
		return
	elegir(nodo.trim_prefix("rutina_"), i)


## Lo que Nico anota de lo que le contaron: [hora, texto] para la libreta.
func notas() -> Array:
	var lista := []
	for clave in RUMORES:
		if d.datos.has("nota_" + clave):
			lista.append([str(d.datos["nota_" + clave]), RUMORES[clave].call()])
	return lista
