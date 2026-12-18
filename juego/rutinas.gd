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
## Dónde está Cacho en cada tramo. Fuera de la tabla duerme la mona y no se lo ve.
const AGENDA := {
	"manana": "plaza",
	"pueblo": "plaza",
	"regreso": "plaza",
	"siesta": "plaza",
	"turno": "garita",
	"vial": "garita",
	"cartel": "garita",
	"relevo": "garita",
	"familia": "club",
	"matrimonio": "club",
	"clio": "club",
	"ruben": "club",
}
## En «Ahora no» la agenda es la misma los cinco días y va por el aspecto de luz del tramo (Tramos): a la
## tarde en la plaza, al caer el sol en la garita y de noche en el club. Tarde, con niebla o sin luz, no está.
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
const RADIO := 105.
## Timbre de cada uno en las charlas al paso.
const VOCES := {
	"vec_kiosquera": "mariana",
	"vec_peaton": "mariana",
	"vec_banco": "ruben",
	"vec_tito": "ruben",
	"feriante": "diego",
	CACHO: "ruben",
}
var j
var d
var fase_actual := ""
var lugar := ""
var cacho: Personas.Actor
## Temas que cada uno sabe: [tema, pregunta, respuesta, requisito, nota de la libreta].
## Requisito: "" o alternativas separadas por «|»: `oyo:<corrillo>`, `sabe:<id>:<tema>` o `dato:<clave>`.
var temas := {}
## Corrillos: quiénes, qué dicen ([quién, texto], quién es 0 o 1) y con qué cambian de tema.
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
## Lo que Nico anota en la libreta de lo que le contaron.
var RUMORES := {
	"cacho_chata": func(): return Copy.t("rumor.cacho_chata"),
	"cacho_forastero": func(): return Copy.t("rumor.cacho_forastero"),
	"anibal_auto": func(): return Copy.t("rumor.anibal_auto"),
	"vecina_delia": func(): return Copy.t("rumor.vecina_delia"),
	"mecanico_chata": func(): return Copy.t("rumor.mecanico_chata"),
}


func montar(juego):
	j = juego
	d = j.desvio
	position = CENTRO
	temas = {
		CACHO:
		[
			["lobo", Copy.t("cacho.pregunta_lobo"), Copy.t("cacho.respuesta_lobo"), "", ""],
			["chata", Copy.t("cacho.pregunta_chata"), Copy.t("cacho.respuesta_chata"), "", "cacho_chata"],
			[
				"forastero",
				Copy.t("cacho.pregunta_forastero"),
				Copy.t("cacho.respuesta_forastero"),
				"sabe:vec_borracho:lobo|sabe:vec_borracho:chata",
				"cacho_forastero"
			],
		],
		"vec_kiosquera":
		[
			["vecina", Copy.t("elvira.pregunta_vecina"), Copy.t("elvira.respuesta_vecina"), "oyo:kiosco_vecina", ""],
			["anibal", Copy.t("elvira.pregunta_anibal"), Copy.t("elvira.respuesta_anibal"), "oyo:kiosco_feria", ""],
			[
				"cacho",
				Copy.t("elvira.pregunta_cacho"),
				Copy.t("elvira.respuesta_cacho"),
				"dato:vec_borracho|oyo:plaza",
				""
			],
		],
		"vec_mecanico":
		[
			[
				"chata",
				Copy.t("mecanico.pregunta_chata"),
				Copy.t("mecanico.respuesta_chata"),
				"dato:cabina",
				"mecanico_chata"
			],
			[
				"beto",
				Copy.t("mecanico.pregunta_beto"),
				Copy.t("mecanico.respuesta_beto"),
				"sabe:vec_mecanico:chata",
				""
			],
		],
		"feriante":
		[
			["chata", Copy.t("feria.pregunta_chata"), Copy.t("feria.respuesta_chata"), "", ""],
			[
				"auto",
				Copy.t("feria.pregunta_auto"),
				Copy.t("feria.respuesta_auto"),
				"sabe:feriante:chata",
				"anibal_auto"
			],
		],
		"vec_banco":
		[
			["chico", Copy.t("abuelo.pregunta_chico"), Copy.t("abuelo.respuesta_chico"), "dato:vec_banco", ""],
			[
				"cacho",
				Copy.t("abuelo.pregunta_cacho"),
				Copy.t("abuelo.respuesta_cacho"),
				"oyo:plaza|dato:vec_borracho",
				""
			],
		],
		"vec_pibe":
		[
			[
				"curioso",
				Copy.t("nieto.pregunta_curioso"),
				Copy.t("nieto.respuesta_curioso"),
				"sabe:vec_banco:chico",
				""
			],
			["lobo", Copy.t("nieto.pregunta_lobo"), Copy.t("nieto.respuesta_lobo"), "sabe:vec_borracho:lobo", ""],
		],
		"vec_peaton":
		[
			[
				"delia",
				Copy.t("vecina.pregunta_delia"),
				Copy.t("vecina.respuesta_delia"),
				"dato:vec_peaton",
				"vecina_delia"
			],
			[
				"llamadas",
				Copy.t("vecina.pregunta_llamadas"),
				Copy.t("vecina.respuesta_llamadas"),
				"sabe:vec_peaton:delia",
				""
			],
		],
	}
	corrillos = [
		{
			"id": "kiosco_feria",
			"gente": ["vec_kiosquera", "feriante"],
			"lineas":
			[
				[1, Copy.t("corrillo.anibal_trae_zapallo")],
				[0, Copy.t("corrillo.elvira_reclama_precio")],
				[1, Copy.t("corrillo.anibal_culpa_a_la_nafta")],
				[0, Copy.t("corrillo.elvira_no_le_cree")],
				[1, Copy.t("corrillo.anibal_rebaja")],
			],
			"corte": [1, Copy.t("corrillo.anibal_cambia_de_tema")],
		},
		{
			"id": "kiosco_vecina",
			"gente": ["vec_kiosquera", "vec_peaton"],
			"lineas":
			[
				[1, Copy.t("corrillo.vecina_taller")],
				[0, Copy.t("corrillo.elvira_dicen")],
				[1, Copy.t("corrillo.vecina_rocio")],
				[0, Copy.t("corrillo.elvira_defiende")],
				[1, Copy.t("corrillo.vecina_buena_fuente")],
			],
			"corte": [1, Copy.t("corrillo.vecina_cambia_de_tema")],
		},
		{
			"id": "plaza",
			"gente": ["vec_banco", CACHO],
			"lineas":
			[
				[1, Copy.t("corrillo.cacho_lobo")],
				[0, Copy.t("corrillo.abuelo_perro")],
				[1, Copy.t("corrillo.cacho_circo")],
				[0, Copy.t("corrillo.abuelo_hospital")],
				[1, Copy.t("corrillo.cacho_chata")],
				[0, Copy.t("corrillo.abuelo_dormila")],
			],
			"corte": [0, Copy.t("corrillo.abuelo_cambia_de_tema")],
		},
		{
			"id": "club",
			"gente": ["vec_tito", CACHO],
			"lineas":
			[
				[1, Copy.t("corrillo.cacho_escucha")],
				[0, Copy.t("corrillo.tito_zorro")],
				[1, Copy.t("corrillo.cacho_de_cerca")],
				[0, Copy.t("corrillo.tito_damajuana")],
			],
			"corte": [0, Copy.t("corrillo.tito_cambia_de_tema")],
		},
	]
	j.cercania.actor(self, RADIO, _al_cambiar)
	fase("")


## La vida del pueblo cambia de tramo (lo llama desvio_vida.fase).
func fase(id: String):
	fase_actual = id
	lugar = AGENDA_LUZ.get(Tramos.rasgo(id, "luz"), "") if Tramos.existe(id) else AGENDA.get(id, "")
	activo = {}
	linea = 0
	if cacho:
		j.gente.ocultar(CACHO)
	set_process(id != "")


func _al_cambiar(cerca: bool):
	if not cerca:
		activo = {}
		if cacho:
			j.gente.ocultar(CACHO)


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
	if j.ui.modo != "" or j.lectura != "":
		return
	_corrillo(paso, p)


# --- Agenda de Cacho ----------------------------------------------------------


## Dónde tendría que estar Cacho ahora («» si no anda por ningún lado).
func donde() -> Vector3:
	return LUGARES[lugar][0] if lugar != "" else Vector3.INF


func _agenda(dt: float, p: Vector3):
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


# --- Corrillos ----------------------------------------------------------------


## ¿Está `id` en su lugar del corrillo, listo para charlar?
func presente(id: String) -> bool:
	var calle = d.vida.calle
	match id:
		"vec_kiosquera":
			return j.vecinos._elvira.raiz.visible and not j.vecinos.pueblo.noche
		"feriante":
			var f = d.feria if j.heredada else null
			return f != null and f.andando and f.chata.visible and f.parada == 2 and f.espera > 0.
		"vec_peaton":
			var a = calle.peaton
			return (
				a.raiz.visible
				and calle._vecina == 3
				and calle.descanso > 0.
				and a.raiz.position.distance_to(calle.RECADO[2]) < .6
			)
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
	if id == "feriante":
		return d.feria.chata.get_node("Conductor").global_position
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


## Mientras charlan, el verdulero no arranca y la vecina no sigue con el mandado.
func _sostener(c: Dictionary):
	if "feriante" in c.gente:
		d.feria.espera = maxf(d.feria.espera, 1.5)
	if "vec_peaton" in c.gente:
		d.vida.calle.descanso = maxf(d.vida.calle.descanso, 1.5)


func _mirarse(c: Dictionary):
	for i in 2:
		var id: String = c.gente[i]
		if id in ["feriante", "vec_kiosquera", "vec_banco"]:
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
	if j.gente._actores.has(id) and id != "feriante":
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
		"feriante":
			return Copy.t("feria.nombre")
		"vec_peaton":
			return Copy.t("vecina.nombre")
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
		"feriante":
			saludo = Copy.t("feria.saludo_charla")
	var opciones := []
	for i in _ofrecidos[id]:
		opciones.append(temas[id][i][1])
	opciones.append(Copy.t("conversacion.chau"))
	j.historia.hablar("d/rutina_" + id, nombre(id), saludo, opciones, "" if id == "feriante" else id)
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
		d.datos["nota_" + tema[4]] = d.HORAS.get(d.fase, "*") if j.heredada else j.hud.reloj.text
		# Lo importante también queda en Conversaciones, con el nombre de quien lo dijo.
		Charlas.agregar(d, "rumor." + tema[4], nombre(id))
	d.guardar()
	_ofrecidos.erase(id)
	j.historia.hablar(
		"d/rutina_fin", nombre(id), tema[2], [Copy.t("conversacion.seguir")], "" if id == "feriante" else id
	)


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
