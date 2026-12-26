extends "res://dia.gd"
## Miércoles 15 · algo no cierra (docs/diseno/CINCO-DIAS.md §7). El mensaje de la madre sobre Julián, el
## mate con Sergio (decisión «sergio»), la misión del perro por el sendero entero, el auto de enfrente, la
## clienta del baño y el baúl (decisión «tapar»).
##
## Es el primer día en que conviven las dos capas. La de culpa (la figura entre los talas, la clienta) es
## quietud y silencio, no toca el mundo y el perro no se entera. La real (los pasos, el auto, el flash)
## suena, deja rastro y el perro la oye primero. Nunca van a menos de un minuto una de la otra.
##
## Cómo está armado: paso() deja la puesta del paso (sirve igual jugando, retomando o saltando con F1) y
## avanzar() lleva los relojes. Lo que un paso deja en la partida cuando se lo da por vivido está en
## _vivido(): lo usan resolver() (las pruebas y el panel) y saltar(), y por eso dan lo mismo.
## Ningún paso espera para siempre: cada uno tiene su tope en TOPES y cada charla, el suyo en esperar().
## Nada se arma en pleno juego: el tronco de la bolsa y las tres zonas propias nacen en montar().
const Fondo = preload("res://fondo.gd")
const Rutinas = preload("res://rutinas.gd")
const Actores = preload("res://desvio_actores.gd")
## [paso, zona que lo hace avanzar, decisión que se toma ahí]
const PASOS := {
	"mie_turno": [["sms", "", ""], ["tareas", "", ""], ["mate", "sergio", "sergio"]],
	"mie_perro":
	[
		["irma", "", ""],
		["tranquera", "", ""],
		["huellas", "", ""],
		["paredon", "", ""],
		["huella_vieja", "", ""],
		["tala", "", ""],
		["claro", "", ""],
		["figura", "", ""],
		["pasos", "", ""],
		["luces", "", ""]
	],
	"mie_vuelta": [["irma", "", ""], ["sergio", "", ""], ["sergio_se_va", "", ""]],
	"mie_noche":
	[["auto", "", ""], ["clienta", "", ""], ["cerrar", "", ""], ["baul", "baul", "tapar"], ["tapar", "", ""]],
}
## Segundos de cada paso: a los primeros la pista se precisa; a los segundos el mundo lo resuelve.
## De la tranquerita al claro manda el reloj de la misión (GUIA y SOLO): ninguno de esos pasos lo pasa.
const TOPES := {
	"mie_turno/sms": [40.0, 110.0],
	"mie_turno/tareas": [60.0, 150.0],
	"mie_turno/mate": [30.0, 80.0],
	"mie_perro/irma": [20.0, 60.0],
	"mie_perro/tranquera": [100.0, 600.0],
	"mie_perro/huellas": [100.0, 600.0],
	"mie_perro/paredon": [100.0, 600.0],
	"mie_perro/huella_vieja": [100.0, 600.0],
	"mie_perro/tala": [100.0, 600.0],
	"mie_perro/claro": [100.0, 600.0],
	"mie_perro/figura": [100.0, 30.0],
	"mie_perro/pasos": [100.0, 130.0],
	"mie_perro/luces": [20.0, 150.0],
	"mie_vuelta/irma": [20.0, 45.0],
	"mie_vuelta/sergio": [20.0, 40.0],
	"mie_vuelta/sergio_se_va": [20.0, 45.0],
	"mie_noche/auto": [100.0, 300.0],
	"mie_noche/clienta": [100.0, 200.0],
	"mie_noche/cerrar": [100.0, 240.0],
	"mie_noche/baul": [100.0, 252.0],
	"mie_noche/tapar": [100.0, 432.0],
}
## Lo que tarda en irse un paso después de vencer: el fundido de un corte de hora o lo que Nico piensa al
## cerrar el día. El mundo lo resuelve esos segundos antes de su tope (el baúl, a los 240 s).
const COLA := {"mie_vuelta/sergio_se_va": 1.5, "mie_noche/auto": 1.5, "mie_noche/baul": 12.0, "mie_noche/tapar": 12.0}
## La misión entera: a los GUIA segundos sin llegar al claro Chiquito aparece y lo guía; a los SOLO vuelve
## solo a la estación y se pierden la figura y los pasos (no la línea de doña Irma).
const GUIA := 360.0
const SOLO := 600.0
## Del agarre del collar para adelante, en segundos desde que aparece la figura. Los pasos de Julián nunca
## antes de PASOS_DESDE ni después de PASOS_HASTA: un minuto largo entre una capa y la otra.
const FIGURA_DEMORA := 1.2
const FIGURA_DURA := 6.0
const PASOS_DESDE := 58.0
const PASOS_HASTA := 70.0
## Donde escarba Chiquito, con la cabeza hacia la tierra, y donde se pone Nico para agarrarlo del collar:
## del lado de la cabeza, mirando al perro. Más allá del perro queda la otra punta del claro.
const HOYO := Fondo.TIERRA + Vector3(-.9, 0, -.4)
const AGARRE := Fondo.TIERRA + Vector3(.25, 0, .35)
## La figura: del otro lado del claro, a nueve metros del hoyo, contra el monte cerrado del oeste, camino a
## la salida. Es el único lado hacia donde el claro deja ver (el resto lo cierra el cerco) y Chiquito le da
## la espalda. Ahí hay una rama y una bolsa de nailon enganchada: lo que queda cuando el haz sube.
## Más al norte no puede ser: a menos de 42 m de la estación, con Sergio en la caja, la culpa no aparece.
const FIGURA := Vector3(-9.2, 0, 37.0)
## Julián: en el sendero, bajando hacia el tajamar, a treinta metros de la figura. Da dos pasos; si le
## preguntan quién anda se sale del sendero, detrás de la mata.
const JULIAN_LEJOS := Vector3(-36.5, 0, 47.9)
const JULIAN_PASOS := Vector3(-34.9, 0, 46.8)
const JULIAN_TRONCO := Vector3(-33.5, 0, 42.6)
## La orilla del tajamar, donde las patas llegan al barro y vuelven.
const ORILLA := Vector3(-48.2, 0, 52.6)
## Bajo la marquesina: las luces, y donde esperan doña Irma y Sergio.
const LUCES := Vector3(3.2, 0, -8.2)
const IRMA_AFUERA := Vector3(-.4, 0, -7.2)
const SERGIO_AFUERA := Vector3(1.2, 0, -6.6)
## Doña Irma entra al salón por la puerta del frente y se para del lado de los clientes.
const IRMA_ENTRA := [Vector3(-.18, 0, -5.7), Vector3(-.18, 0, -3.2), Vector3(-.32, 0, -.5)]
## Por donde se va Sergio cuando no pasa por el salón.
const SERGIO_SE_VA := [Vector3(-6, 0, -5.6), Vector3(-16.5, 0, -6.3), Vector3(-17.3, 0, 4.1)]
## Cacho llega del lado del pueblo y golpea la ventanilla.
const CACHO_VIENE := [Vector3(14.5, 0, -12.5), Vector3(4.2, 0, -6.4), Vector3(1.75, 0, -4.75)]
## Por donde llega ella desde lo oscuro de la ruta, y las pisadas que doblan la esquina hasta el baño.
const CLIENTA_VIENE := [
	Vector3(9.5, 0, -14.2),
	Vector3(7.6, 0, -8.2),
	Vector3(3.96, 0, -7.49),
	Vector3(3.24, 0, -5.92),
	Vector3(1.63, 0, -5.24),
	Vector3(1.46, 0, -4.61)
]
const PASILLO := [Vector3(12.65, 0, -4.7), Vector3(12.75, 0, -.35), Vector3(10.75, 0, -.3)]
const PUERTA_BANO := Vector3(10.63, 0, -.3)
## El destello: del lado del playón, en lo oscuro, del otro lado del alambrado.
const FLASH := Vector3(1.0, 1.5, 8.5)
## El hueco que se pasa agachado, y lo que queda cerrado hasta que Nico vio el tajamar: el claro entero.
const TALA := Fondo.TALA_CAIDO
const ANTES_DEL_AGUA := [
	Rect2(-400, -400, 800, 433.3), Rect2(-400, 33.3, 387.5, 400), Rect2(.5, 33.3, 400, 400), Rect2(-12.5, 49.6, 13, 400)
]
## Lo que cada susto deja anotado cuando el paso se da por vivido: [minutos del reloj, capa].
const SUSTOS := {
	"entre_arboles": [1205, "culpa"],
	"pasos_atras": [1207, "real"],
	"auto_enfrente": [1300, "real"],
	"clienta_bano": [1360, "culpa"],
	"flash": [1410, "real"],
}
var _luz_figura: OmniLight3D
var _collar: Area3D
var _quien: Area3D
var _dejar: Area3D
## Lo del paso en curso: banderas y relojes. Se vacía al entrar a cada paso.
var _e := {}
## Segundos de misión, desde la tranquerita.
var _mision := 0.0
var _guia := false
## Cuándo apareció la figura, en segundos del tramo (-1: todavía no).
var _figura_t := -1.0
## Lo que queda por pasar más adelante: [segundos que faltan, qué].
var _cola: Array = []
## La charla abierta por el día: {nodo, t, tope, omision}.
var _charla := {}
## El corte a negro en curso: {t, hacia}.
var _corte := {}


func pasos() -> Dictionary:
	return PASOS


## El tope de un paso. Dos tramos comparten nombre de paso («irma»): fuera de su tramo vale el más largo.
func tope(paso_id: String) -> Array:
	if TOPES.has(d.fase + "/" + paso_id):
		return TOPES[d.fase + "/" + paso_id]
	var mejor: Array = TOPE
	for clave in TOPES:
		if clave.ends_with("/" + paso_id) and TOPES[clave][1] > mejor[1]:
			mejor = TOPES[clave]
	return mejor


func montar(juego, director):
	super(juego, director)
	var f = j.fondo
	# Lo que queda donde estaba la figura cuando el haz sube: una rama del tala caído y una bolsa de nailon
	# enganchada.
	var st: SurfaceTool = f.lote()
	f.tubo(st, FIGURA + Vector3(-1.1, .35, .1), FIGURA + Vector3(.05, 1.75, .05), .05, Fondo.CORTEZA)
	f.tubo(st, FIGURA + Vector3(-.15, 1.25, -.3), FIGURA + Vector3(.3, 1.45, -.1), .025, Fondo.CORTEZA)
	f.caja(st, FIGURA + Vector3(.02, 1.36, .02), Vector3(.3, .44, .05), "#b4bcc0", Basis(Vector3.UP, .4))
	f.caja(st, FIGURA + Vector3(.05, 1.06, .03), Vector3(.2, .22, .04), "#a3acb2", Basis(Vector3.UP, .15))
	f.malla(st, "bolsa_tala", f.raiz)
	# De noche y sin el haz encima no se la vería: una luz tenue que sólo alumbra la capa de la culpa (no
	# toca el mundo ni la ve otra cámara), sin sombra, prendida los segundos que ella está.
	_luz_figura = OmniLight3D.new()
	_luz_figura.name = "luz_figura"
	_luz_figura.light_color = Color("#aab6c8")
	_luz_figura.light_energy = .55
	_luz_figura.omni_range = 4.5
	_luz_figura.shadow_enabled = false
	_luz_figura.set_meta("sombra", false)
	_luz_figura.light_cull_mask = 1 << (j.culpa.CAPA - 1)
	_luz_figura.position = FIGURA + Vector3(1.4, 1.9, 1.5)
	_luz_figura.hide()
	f.raiz.add_child(_luz_figura)
	_collar = j.g.action(f.raiz, HOYO + Vector3(0, .45, 0), Vector3(1.5, 1.0, 1.5), "mie_collar", "")
	_quien = j.g.action(f.raiz, TALA, Vector3(3.2, 2.2, .4), "mie_quien", "")
	_dejar = j.g.action(f.raiz, Vector3(Fondo.BOCA.x + 1.1, .9, 10.05), Vector3(.6, 1.5, .5), "mie_dejar_pala", "")
	for a in [_collar, _quien, _dejar]:
		a.collision_layer = 0
	# Cacho se arma en la carga, oculto: el miércoles llega hasta la ventanilla.
	if d.vida and d.vida.rutinas.has_method("preparar_cacho"):
		d.vida.rutinas.preparar_cacho()
	f.tranquera_cedio.connect(_tranquera_cedio)
	f.tierra_cambio.connect(_tierra_cambio)
	j.acecho.auto_se_fue.connect(_auto_se_fue)
	j.cosas_nico.baul_usado.connect(_baul_usado)
	j.cosas_nico.pala_agarrada.connect(_pala_agarrada)
	j.cosas_nico.pala_guardada.connect(_pala_guardada)
	j.cosas_nico.subio.connect(_subio)
	j.utileria.usada.connect(_usada)
	j.tareas.hecha.connect(_tarea_hecha)
	j.perro.rastro_terminado.connect(_rastro_terminado)


func _mio(tramo := "", paso_id := "") -> bool:
	if not d.activo or d.dia != 1 or d._dia != self:
		return false
	return (tramo == "" or d.fase == tramo) and (paso_id == "" or d.paso == paso_id)


func _x() -> Dictionary:
	return d.datos


func _rut():
	return d.vida.rutinas if d.vida else null


func _nico() -> Vector3:
	return j.nico.global_position


func _lejos(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _aviso(txt: String, segundos := 4.0, prioridad := 1):
	j.hud.aviso(txt, segundos, prioridad)


func _musica(nivel: float, segundos := 2.0):
	if j.get("musica"):
		j.musica.tension(nivel, segundos)


## Adelanta el reloj a una hora del guion. Nunca lo atrasa ni pasa del tope del tramo.
func _hora(hora: String):
	var m: int = Tramos.reloj(hora)
	if m > int(d.h.minutos) and m < Tramos.reloj(Tramos.rasgo(d.fase, "hasta")):
		d.h.fijar_hora(hora)


func _despues(segundos: float, que: String):
	_cola.append([segundos, que])


# --- Tramos y pasos: la puesta -------------------------------------------------


func fase(id: String, _retoma: bool):
	_cola.clear()
	_charla = {}
	_corte = {}
	j.nico.agache_fijo = false
	_sin_julian()
	if _rut():
		_rut().ocupar_irma(false)
		_rut().ocupar_cacho(false)
	match id:
		"mie_turno":
			if not _x().has("mie_llego"):
				_x()["mie_llego"] = true
				j.cosas_nico.mochila_en("hombro")
			_perro_al_playon()
		"mie_perro":
			_mision = 0.0
			_guia = false
			_figura_t = -1.0
			_perro_escarba()
		"mie_vuelta":
			_fin_mision()
			_musica(0.0, 5.0)
			_bajo_la_marquesina()
		"mie_noche":
			_fin_mision()
			_musica(0.0, 3.0)
			_guardar_linterna()
			j.utileria.trabar_bano(true)
			_perro_al_playon()


func paso(id: String):
	_e = {}
	j.nico.agache_fijo = false
	if j.afueras:
		j.afueras.cerco([])
	Fondo.ofrecer(_collar, "")
	Fondo.ofrecer(_quien, "")
	Fondo.ofrecer(_dejar, "")
	match d.fase + "/" + id:
		"mie_turno/tareas", "mie_turno/mate":
			if j.cosas_nico.mochila_lugar() != "armario" or not j.cosas_nico.mochila.visible:
				j.cosas_nico.mochila_en("armario")
		"mie_perro/irma":
			_irma_entra()
		"mie_perro/tranquera", "mie_perro/huellas", "mie_perro/paredon":
			_linterna_en_mano(id != "tranquera")
			j.fondo.rastro(true, false)
			if j.afueras:
				j.afueras.cerco(ANTES_DEL_AGUA)
		"mie_perro/huella_vieja", "mie_perro/tala":
			_linterna_en_mano(true)
			j.fondo.rastro(true)
		"mie_perro/claro":
			_linterna_en_mano(true)
			j.fondo.rastro(true)
			_perro_escarba()
			j.fondo.escarbar()
			_julian(JULIAN_LEJOS)
			Fondo.ofrecer(_collar, Copy.t("miercoles.prompt_collar"))
		"mie_perro/figura":
			_linterna_en_mano(true)
			_perro_escarba()
			j.fondo.escarbar()
			_julian(JULIAN_LEJOS)
			_al_collar()
		"mie_perro/pasos":
			_linterna_en_mano(true)
			j.fondo.escarbar()
			_julian(JULIAN_LEJOS)
			if _figura_t < 0.0:
				# Un salto directo: la figura ya fue, hace tres cuartos de minuto.
				_figura_t = d.segundos - 45.0
			if j.perro.tarea != "collar":
				_perro_escarba()
				j.perro.del_collar(true)
		"mie_perro/luces":
			_linterna_en_mano(true)
			if j.perro.tarea != "junto":
				if not j.perro.afuera:
					j.perro.atar(_nico() + Vector3(.8, 0, .8), 0.0, "parado")
				j.perro.correr_junto(LUCES)
		"mie_noche/cerrar":
			j.tareas.abrir_cierre(true)
		"mie_noche/baul":
			if not j.tareas.en_cierre:
				j.tareas.abrir_cierre(true)
			if j.cosas_nico.baul_estado() == "cerrado" and d.decision("tapar") == "":
				j.cosas_nico.baul("entreabierto", false)
			j.cosas_nico.mochila_en("hombro")
		"mie_noche/tapar":
			if j.cosas_nico.pala() == "encima" and j.objetos.mano != j.cosas_nico.pala_cuerpo:
				# Un salto directo o una retoma: con la pala otra vez en la mano.
				j.cosas_nico.pala_a("encima")
				if j.objetos.mano == null:
					j.objetos.agarrar(j.cosas_nico.pala_cuerpo)
			j.acecho.preparar_flash(FLASH)


func _perro_al_playon():
	if j.perro.afuera or j.perro.tarea != "":
		j.perro.devolver()
	else:
		j.perro.modo("libre")


## Chiquito en el hoyo, escarbando de espaldas al sur. No hace nada si ya está en eso.
func _perro_escarba():
	var p = j.perro
	if p.tarea == "escarbar" and _lejos(p.raiz.position, HOYO) < .4:
		return
	p.atar(HOYO, 1.2, "parado")
	p.escarbar(true)


func _sin_julian():
	if j.gente._actores.has("hombre"):
		j.gente.ocultar("hombre")


func _julian(donde: Vector3):
	if not j.gente._actores.has("hombre"):
		return
	var a = j.gente._actores.hombre
	if a.raiz.visible and _lejos(a.raiz.position, donde) < .5:
		return
	var hacia: Vector3 = Fondo.CLARO - donde
	j.gente.ubicar("hombre", donde, atan2(hacia.x, hacia.z))
	j.gente.reposo("hombre", "nada")
	a.area.collision_layer = 0


## La linterna grande en la mano de Nico (si la tiene libre). En un salto o una retoma, además prendida.
func _linterna_en_mano(prendida: bool):
	var l = j.linterna
	if l.estado != "tiene":
		l.dar()
	if l.estado != "tiene":
		return
	if j.objetos.mano == null and j.ui.modo == "" and j.lectura == "":
		l.cuerpo.global_position = j.nico.cam.global_position - j.nico.cam.global_basis.z * .5 + Vector3.DOWN * .25
		j.objetos.agarrar(l.cuerpo)
	if prendida and j.objetos.mano == l.cuerpo and not l.prendida():
		l.prender(true)


## La linterna de Sergio queda en el mostrador, sin pilas: mañana no va a prender.
func _guardar_linterna():
	if str(_x().get("linterna", "")) != "tiene":
		return
	_x()["linterna_pilas"] = 0.0
	j.linterna.reponer(_x())


func _irma_entra():
	if not _rut():
		return
	_rut().ocupar_irma(true)
	if not j.edificio.puertas.frente.abierta:
		j.accion_puerta("frente")
	j.gente.ubicar(Rutinas.IRMA, IRMA_ENTRA[0], 0.0)
	j.gente.andar(Rutinas.IRMA, IRMA_ENTRA.slice(1), 1.25, 0.0)
	j.gente.mirar(Rutinas.IRMA, j.nico.cam)


func _bajo_la_marquesina():
	if _rut():
		_rut().ocupar_irma(true)
		j.gente.ubicar(Rutinas.IRMA, IRMA_AFUERA, PI * .5)
		j.gente.mirar(Rutinas.IRMA, j.nico.cam)
	j.gente.ubicar("sergio", SERGIO_AFUERA, PI * .5)
	j.gente.mirar("sergio", j.nico.cam)
	var p = j.perro
	if p.afuera or p.tarea != "":
		p.devolver(IRMA_AFUERA + Vector3(1.4, 0, -1.2))
	p.ir_a(IRMA_AFUERA + Vector3(.7, 0, -.7))


## La misión terminó, como sea: el rastro se apaga, nada queda cercado y Julián no está.
func _fin_mision():
	j.nico.agache_fijo = false
	if j.afueras:
		j.afueras.cerco([])
	if j.fondo.con_rastro() or _x().get("fondo_rastro", false):
		j.fondo.rastro(false)
	j.fondo.paso_tala(false)
	_sin_julian()
	for a in [_collar, _quien]:
		Fondo.ofrecer(a, "")
	_luz_figura.hide()
	if j.culpa.activa() != "":
		j.culpa.reponer(_x())


# --- Lo que el día deja en la partida ------------------------------------------


## Lo que un paso deja en «datos» cuando se lo da por vivido, y nada más: no toca el mundo ni mira el
## reloj. Lo usan resolver() y saltar(): jugar así un tramo y saltarlo dejan la misma partida.
func _vivido(tramo: String, paso_id: String):
	var x := _x()
	match tramo + "/" + paso_id:
		"mie_turno/sms":
			x["nico_mochila"] = "armario"
			x["nico_mochila_abierta"] = false
			_sms_dado("mama_miercoles")
		"mie_perro/irma":
			if str(x.get("linterna", "")) != "tiene":
				x["linterna"] = "tiene"
				x["linterna_pilas"] = 1.0
		"mie_perro/claro":
			x["mie_claro"] = true
			if str(x.get("fondo_tierra", "removida")) == "removida":
				x["fondo_tierra"] = "escarbada"
				x["fondo_paladas"] = 0
		"mie_perro/figura":
			_susto_dado("entre_arboles")
		"mie_perro/pasos":
			_susto_dado("pasos_atras")
			_rastro_dado("pasos_atras")
			x["mie_pasos"] = true
		"mie_perro/luces":
			x["mie_corrida"] = true
			x["fondo_rastro"] = false
		"mie_vuelta/sergio_se_va":
			x["linterna_pilas"] = 0.0
			if str(x.get("mie_madre", "")) == "":
				x["mie_madre"] = "silencio"
				_sms_dado("mama_miercoles_silencio")
		"mie_noche/auto":
			_susto_dado("auto_enfrente")
			_rastro_dado("auto_enfrente")
		"mie_noche/clienta":
			_susto_dado("clienta_bano")
			x["mie_clienta"] = true
			x["mie_ventanilla"] = true
		"mie_noche/baul":
			x["nico_baul"] = "cerrado" if d.decision("tapar") in ["miro", "volvio"] else "entreabierto"
		"mie_noche/tapar":
			if d.decision("tapar") == "volvio":
				x["fondo_tierra"] = "tapada"
				x["fondo_paladas"] = 0
				x["pala"] = "usada"
				x["mie_flash"] = true
				_susto_dado("flash")
				_rastro_dado("flash")


func _susto_dado(id: String):
	var x := _x()
	if not x.get("sustos") is Dictionary:
		x["sustos"] = {}
	if not x.sustos.has(id):
		x.sustos[id] = [1, SUSTOS[id][0], SUSTOS[id][1]]


func _rastro_dado(id: String):
	var x := _x()
	if not x.get("acecho") is Dictionary:
		x["acecho"] = {}
	if not x.acecho.has(id):
		x.acecho[id] = 1


## El mensaje, como lo deja bandeja.llegar(): en la bandeja si el Nokio está prendido; si no, esperando.
func _sms_dado(id: String):
	var x := _x()
	for clave in ["sms", "sms_envio"]:
		if not x.get(clave) is Dictionary:
			x[clave] = {}
	if not x.get("sms_espera") is Array:
		x["sms_espera"] = []
	if x.sms.has(id) or id in x.sms_espera:
		return
	if x.get("nokio_prendido", false):
		x.sms[id] = "nuevo"
	else:
		x.sms_espera.append(id)


func resolver():
	var f := actual()
	if not f.is_empty() and f[2] != "" and d.decision(f[2]) == "":
		omitir(f[2])
	_vivido(d.fase, d.paso)
	avanzar_paso()


func saltar(id: String, hasta: String, banderas: Dictionary):
	var x := _x()
	if not x.get("decisiones") is Dictionary:
		x["decisiones"] = {}
	var hechas: Dictionary = x.decisiones
	x["mie_llego"] = true
	x["nico_mochila"] = "hombro"
	x["nico_mochila_abierta"] = false
	for tramo in PASOS:
		for f in PASOS[tramo]:
			if tramo == id and f[0] == hasta:
				return
			if id == "mie_noche" and hasta == "tapar" and f[0] == "baul":
				# Al paso de la pala se llega con la pala en la mano y la decisión todavía abierta.
				x["nico_baul"] = "abierto"
				x["pala"] = "encima"
				continue
			if f[2] != "" and not hechas.has(f[2]):
				hechas[f[2]] = banderas.get(f[2], _omision(f[2]))
			_vivido(tramo, f[0])


func limpiar():
	_cola.clear()
	_charla = {}
	_corte = {}
	_e = {}
	j.nico.agache_fijo = false
	_fin_mision()
	Fondo.ofrecer(_dejar, "")
	if _rut():
		_rut().ocupar_irma(false)
		_rut().ocupar_cacho(false)
	if j.acecho.estado == "banquina":
		j.acecho.banquina(false)
	_musica(0.0, 2.0)
	# Se la lleva a la casa y mañana la vuelve a traer: en la partida queda donde la guarda.
	if str(_x().get("nico_mochila", "armario")) == "hombro" and _x().has("mie_llego"):
		_x()["nico_mochila"] = "armario"


func cierre() -> Array:
	var x := _x()
	var claves := []
	if x.get("mie_claro", false):
		claves.append(_c("cierre.miercoles", Copy.t("cierre.miercoles")))
	else:
		claves.append(_c("cierre.miercoles_perdido", Copy.t("cierre.miercoles_perdido")))
	if x.get("mie_pasos", false):
		claves.append(_c("cierre.miercoles_pasos", Copy.t("cierre.miercoles_pasos")))
	if x.get("mie_clienta", false):
		if x.get("mie_bano_abierto", false):
			claves.append(_c("cierre.miercoles_clienta_abierto", Copy.t("cierre.miercoles_clienta_abierto")))
		else:
			claves.append(_c("cierre.miercoles_clienta", Copy.t("cierre.miercoles_clienta")))
	match d.decision("tapar"):
		"volvio":
			claves.append(_c("cierre.miercoles_tapo", Copy.t("cierre.miercoles_tapo")))
		"miro":
			claves.append(_c("cierre.miercoles_miro", Copy.t("cierre.miercoles_miro")))
		_:
			# No hacer nada es no mirar, pero lo que vio en pantalla no se niega.
			if x.get("mie_pala_mano", false):
				claves.append(_c("cierre.miercoles_pala_mano", Copy.t("cierre.miercoles_pala_mano")))
			elif x.get("mie_vio_pala", false):
				claves.append(_c("cierre.miercoles_vio_pala", Copy.t("cierre.miercoles_vio_pala")))
			else:
				claves.append(_c("cierre.miercoles_no_miro", Copy.t("cierre.miercoles_no_miro")))
	if x.get("mie_julian", false):
		claves.append(_c("cierre.miercoles_julian", Copy.t("cierre.miercoles_julian")))
	return claves.filter(func(clave): return clave != "")


## Una clave que otro sistema va a pedir por su nombre (el cierre del día, la frase de ella). Va con su
## texto al lado: si falta en el guion no llega a la pantalla, y el índice sabe dónde se usa.
func _c(clave: String, escrito: String) -> String:
	return clave if escrito != clave else ""


## La hoja Personal del miércoles, como la trae el guion: el trabajo, con cuidado; lo otro lo empieza y lo
## tacha. Aparece cuando ya volvió del monte. (Lo que pensó en el camino no se anota: se dijo y pasó.)
func notas() -> Array:
	var volvio: bool = d.dia > 1 or (d.dia == 1 and Tramos.orden(d.fase) > Tramos.orden("mie_perro"))
	if not volvio:
		return []
	return [[Tramos.absoluto(1, Tramos.reloj("20:30")), _c("libreta.miercoles", Copy.t("libreta.miercoles"))]]


# --- Objetivo, pistas y prompts -------------------------------------------------


func pista() -> String:
	match d.fase:
		"mie_turno":
			if d.paso == "sms":
				if j.cosas_nico.mochila_lugar() == "hombro":
					return Copy.t("miercoles.pista.mochila")
				if _e.has("sms") and not _x().get("mie_julian", false):
					return Copy.t("miercoles.pista.sms")
				return Copy.t("miercoles.pista.tareas")
			if d.paso == "tareas":
				if not j.tareas.hecho.trapear:
					return Copy.t("miercoles.pista.trapear")
				if not j.tareas.hecho.reponer:
					return Copy.t("miercoles.pista.reponer")
			return Copy.t("miercoles.pista.mate")
		"mie_perro":
			match d.paso:
				"irma":
					return Copy.t("miercoles.pista.irma")
				"tranquera":
					return Copy.t("miercoles.pista.tranquera")
				"huellas", "paredon":
					return Copy.t("miercoles.pista.huellas")
				"figura", "pasos":
					return Copy.t("miercoles.pista.sacar")
				"luces":
					return Copy.t("miercoles.objetivo_luces")
			return Copy.t("miercoles.pista.buscar")
		"mie_vuelta":
			return Copy.t("miercoles.pista.marquesina" if d.paso == "irma" else "martes.obj.sergio_se_va")
	match d.paso:
		"auto":
			if _e.get("cacho", "") == "ventana":
				return Copy.t("miercoles.pista.ventanilla")
		"clienta":
			if _e.get("ella", "") == "fue":
				return Copy.t("miercoles.pista.bano")
			if _e.get("ella", "") in ["ventana", "dijo", "pedido"]:
				return Copy.t("miercoles.pista.ventanilla")
		"cerrar":
			return j.tareas.siguiente_cierre(Copy.t("miercoles.pista.cerrar"), true)
		"baul":
			return Copy.t("miercoles.pista.irse")
		"tapar":
			return Copy.t("miercoles.pista.pala") if not _x().get("mie_tapo", false) else Copy.t("miercoles.pista.irse")
	return Copy.t("martes.obj.madre")


func indicacion() -> String:
	if d.paso == "cerrar":
		return j.tareas.siguiente_cierre(Copy.t("miercoles.pista.cerrar"))
	var propia := empujon()
	return propia if propia != "" else pista()


## Lo que piensa Nico cuando el jugador se queda quieto: nombra el lugar. "" si no hay nada que agregar.
func empujon() -> String:
	if d.fase == "mie_noche" and d.paso == "clienta":
		# Con las pisadas todavía en el pasillo no vuelve el objetivo de la ventanilla: vuelve lo que piensa.
		if _e.has("minuto"):
			return Copy.t("miercoles.nico_minuto")
		return Copy.t("miercoles.nico_llave") if _e.get("ella", "") == "fue" and _e.has("llave") else ""
	if d.fase != "mie_perro":
		return ""
	match d.paso:
		"tranquera":
			return Copy.t("miercoles.nico_tranquera")
		"huellas", "paredon":
			return Copy.t("miercoles.indicacion.huellas")
		"huella_vieja":
			return Copy.t("miercoles.nico_huella")
		"tala":
			return Copy.t("miercoles.nico_tala")
		"claro":
			return Copy.t("miercoles.indicacion.claro")
		"pasos":
			return Copy.t("miercoles.nico_collar")
		"luces":
			return Copy.t("miercoles.objetivo_luces")
	return ""


func texto(id: String) -> String:
	match id:
		"sergio":
			if d.fase == "mie_vuelta" or (d.fase == "mie_turno" and d.paso == "mate" and d.decision("sergio") == ""):
				return Copy.t("accion.hablar")
		Rutinas.IRMA:
			if d.fase == "mie_vuelta" or (d.fase == "mie_perro" and d.paso == "irma"):
				return Copy.t("accion.hablar")
		Rutinas.CACHO:
			if _e.get("cacho", "") == "ventana":
				return Copy.t("accion.hablar")
		"mie_collar", "perro":
			if d.fase == "mie_perro" and _collar.collision_layer != 0:
				return Copy.t("miercoles.prompt_collar")
		"mie_quien":
			return Fondo.ofrecido(_quien)
		"mie_dejar_pala":
			return Fondo.ofrecido(_dejar)
		"baul":
			if d.fase != "mie_noche" or not d.paso in ["baul", "tapar"]:
				return ""
			match j.cosas_nico.baul_estado():
				"entreabierto":
					return Copy.t("cosas.baul.abrir")
				"abierto":
					if j.cosas_nico.pala() == "baul":
						return Copy.t("miercoles.prompt_cerrar_baul")
					return Copy.t("cosas.baul.guardar_pala")
		"pala":
			if d.fase == "mie_noche" and d.paso == "baul":
				return Copy.t("miercoles.prompt_pala")
	return ""


func accion(id: String) -> bool:
	if j.ui.modo != "" or not _corte.is_empty():
		return false
	match id:
		"sergio":
			if d.fase == "mie_turno" and d.paso == "mate" and not _e.has("pregunto"):
				_preguntar_sergio()
				return true
			if d.fase == "mie_vuelta":
				_e["hablar"] = true
				return true
		Rutinas.IRMA:
			if (d.fase == "mie_perro" and d.paso == "irma") or d.fase == "mie_vuelta":
				_e["hablar"] = true
				return true
		Rutinas.CACHO:
			if _e.get("cacho", "") == "ventana":
				_cacho_habla()
				return true
		"mie_collar":
			_agarrar()
			return true
		"perro":
			if d.fase == "mie_perro" and d.paso == "claro" and not _e.has("llamo"):
				# Llamarlo: ladra una vez y sigue (eso lo hace el perro).
				_e["llamo"] = true
				_aviso(Copy.t("miercoles.nico_chiquito"), 3.0)
		"mie_quien":
			_preguntar_quien()
			return true
		"mie_dejar_pala":
			_dejar_pala()
			return true
	return false


# --- Charlas --------------------------------------------------------------------


func _nombre(actor: String) -> String:
	match actor:
		"sergio":
			return Copy.t("personas.nombre.sergio")
		Rutinas.IRMA:
			return Copy.t("fondo.irma.nombre")
		Rutinas.CACHO:
			return Copy.t("cacho.nombre")
	return Copy.t("personas.nombre.nico")


## Una línea con respuestas, de quien sea. Si nadie contesta en «tope» segundos sigue sola: con «omision»
## se elige esa respuesta; con -1 nadie dice nada.
func _decir(nodo: String, actor: String, linea: String, opciones: Array, tope_s := 16.0, omision := 0):
	d.habladas += 1
	d._dicho = [nodo, actor, linea, opciones, []]
	_charla = {"nodo": nodo, "t": 0.0, "tope": tope_s, "omision": omision}
	d.h.hablar("d/" + nodo, _nombre(actor), linea, opciones, "" if actor == "nico" else actor)


## Con una charla del día abierta: su reloj. Ninguna espera para siempre.
func esperar(dt: float):
	if _charla.is_empty() or j.ui.modo != "dialogo" or d.h.pendiente != "d/" + str(_charla.nodo):
		return
	_charla.t += dt
	if _charla.t < _charla.tope:
		return
	var omision: int = _charla.omision
	if omision >= 0:
		j.ui.aceptada.emit(omision)
		return
	# Nadie dijo nada: la charla se cierra sin respuesta.
	var nodo: String = _charla.nodo
	if d.h.quien != "":
		j.gente.hablando(d.h.quien, false)
	d.h.pendiente = ""
	d.h.quien = ""
	d.h.jugar()
	responder(nodo, -1)


func _seguir() -> Array:
	return [Copy.t("miercoles.op_seguir")]


func responder(nodo: String, i: int) -> bool:
	if nodo.begins_with("mie_") or nodo.begins_with("sms:mama_miercoles"):
		_charla = {}
	match nodo:
		"sms:mama_miercoles":
			_x()["mie_madre"] = "que" if i == 0 else "nadie"
			_despues(26.0, "madre_contesta")
			d.guardar()
		"mie_llamaron":
			pass
		"mie_mate":
			d.decidir("sergio", ["mujer", "plata", "chiste"][i] if i >= 0 and i < 3 else "nada")
			var resp := Copy.t("miercoles.sergio_resp_nada")
			match d.decision("sergio"):
				"mujer":
					resp = Copy.t("miercoles.sergio_resp_mujer")
				"plata":
					resp = Copy.t("miercoles.sergio_resp_plata")
				"chiste":
					resp = Copy.t("miercoles.sergio_resp_chiste")
			_decir("mie_mate_resp", "sergio", resp, _seguir())
		"mie_mate_resp":
			_e["fin"] = 7.0
		"mie_irma":
			_x()["mie_irma"] = ["solo", "caja", "voy"][clampi(i, 0, 2)]
			if i < 2:
				_decir("mie_cubre", "sergio", Copy.t("miercoles.sergio_cubre"), _seguir())
			else:
				_decir("mie_monte", Rutinas.IRMA, Copy.t("miercoles.irma_monte"), [Copy.t("miercoles.nico_monte")])
		"mie_cubre":
			_decir("mie_monte", Rutinas.IRMA, Copy.t("miercoles.irma_monte"), [Copy.t("miercoles.nico_monte")])
		"mie_monte":
			_salir_a_buscar()
		"mie_vuelve":
			_decir("mie_nunca", Rutinas.IRMA, Copy.t("miercoles.irma_nunca"), _seguir())
		"mie_nunca":
			_x()["mie_nunca"] = true
			if _mio("mie_vuelta", "irma"):
				d.objetivo("sergio", false)
		"mie_blanco":
			if i == 0:
				_x()["mie_vio"] = "alguien"
				_decir("mie_blanco_resp", "sergio", Copy.t("miercoles.sergio_resp_alguien"), _seguir())
			elif i == 1:
				_x()["mie_vio"] = "nada"
				_decir("mie_blanco_resp", "sergio", Copy.t("miercoles.sergio_resp_agite"), _seguir())
			elif _mio("mie_vuelta", "sergio"):
				d.objetivo("sergio_se_va", false)
		"mie_blanco_resp":
			if _mio("mie_vuelta", "sergio"):
				d.objetivo("sergio_se_va", false)
		"mie_se_va":
			_sergio_se_va()
		"mie_cacho":
			_cacho_se_va()
		"mie_clienta":
			_clienta_respondio(i)
		_:
			return super(nodo, i)
	return true


# --- Cuadro a cuadro -------------------------------------------------------------


func avanzar(dt: float) -> bool:
	if not _corte.is_empty():
		_seguir_corte(dt)
		return true
	_seguir_cola(dt)
	# Al cerrar el teléfono con el mensaje leído. Desde acá sabe quién lo busca.
	if not _x().get("mie_julian", false) and d.bandeja and d.bandeja.estado("mama_miercoles") == "leido":
		_x()["mie_julian"] = true
		_aviso(Copy.t("miercoles.nico_julian"), 4.5)
	var t: float = d.tiempo_paso
	if _e.has("fin"):
		_e.fin -= dt
		if _e.fin <= 0.0:
			_e.erase("fin")
			_al_terminar()
			return true
	match d.fase:
		"mie_turno":
			_turno(dt, t)
		"mie_perro":
			if _perro(dt, t):
				return true
		"mie_vuelta":
			_vuelta(dt, t)
		"mie_noche":
			_noche(dt, t)
	if _mio() and not _e.has("vencido") and t >= tope(d.paso)[1] - float(COLA.get(d.fase + "/" + d.paso, 0.0)):
		_e["vencido"] = true
		_vencer()
		return true
	return false


func _seguir_cola(dt: float):
	if _cola.is_empty():
		return
	for fila in _cola.duplicate():
		fila[0] -= dt
		if fila[0] <= 0.0:
			_cola.erase(fila)
			_evento(fila[1])


func _evento(que: String):
	match que:
		"madre_contesta":
			_hora("18:20")
			d.bandeja.llegar("mama_miercoles_" + ("que" if _x().get("mie_madre", "") == "que" else "nadie"))
		"musica_calla":
			_musica(0.0, 8.0)
		"flash_ruido_1", "flash_ruido_2", "flash_ruido_3":
			j.sonido.play_fx("paso_ripio%d" % int(que.right(1)), FLASH + Vector3(-2.0 * int(que.right(1)), -1.4, -1.5))
		"flash_puerta":
			j.sonido.play_fx("portazo", Vector3(-16, 1, -22))
		"flash_motor":
			j.sonido.play_fx("auto", Vector3(-22, 1, -23))
			_despues(7.0, "musica_calla")


## El «fin» del paso llegó a cero: sigue lo que viene.
func _al_terminar():
	match d.fase + "/" + d.paso:
		"mie_turno/sms":
			d.objetivo("tareas")
		"mie_turno/tareas":
			d.objetivo("mate")
		"mie_turno/mate":
			d.ir("mie_perro")
		"mie_perro/paredon":
			d.objetivo("huella_vieja", false)
		"mie_vuelta/sergio_se_va":
			_cortar_a("mie_noche")
		"mie_noche/auto":
			_cortar_a("clienta")
		"mie_noche/clienta":
			_fin_clienta()
		"mie_noche/baul", "mie_noche/tapar":
			d.cerrar_dia()


## Pasó el tope del paso: el mundo lo resuelve, con una pérdida chica.
func _vencer():
	match d.fase + "/" + d.paso:
		"mie_turno/sms":
			d.objetivo("tareas")
		"mie_turno/tareas":
			d.objetivo("mate")
		"mie_turno/mate":
			if d.decision("sergio") == "":
				d.decidir("sergio", "nada")
			d.ir("mie_perro")
		"mie_perro/irma":
			_salir_a_buscar()
		"mie_perro/figura":
			_soltar_figura()
		"mie_perro/pasos", "mie_perro/luces":
			d.ir("mie_vuelta")
		"mie_vuelta/irma":
			# La línea de doña Irma no se pierde: si Nico no se arrimó, se la oye igual.
			if not _x().get("mie_nunca", false):
				_x()["mie_nunca"] = true
				_aviso(Copy.t("miercoles.irma_nunca"), 7.0)
			d.objetivo("sergio", false)
		"mie_vuelta/sergio":
			d.objetivo("sergio_se_va", false)
		"mie_vuelta/sergio_se_va":
			_cortar_a("mie_noche")
		"mie_noche/auto":
			_cortar_a("clienta")
		"mie_noche/clienta":
			_fin_clienta()
		"mie_noche/cerrar":
			for id in j.tareas.faltan_cierre():
				j.tareas._resolver_renglon(id)
			d.objetivo("baul", false)
		"mie_noche/baul":
			d.cerrar_dia()
		"mie_noche/tapar":
			if _x().get("mie_tapo", false) and not _x().get("mie_flash", false):
				# No se va sin que pase: el destello lo encuentra donde esté.
				_destello(_nico() + (Fondo.BOCA - _nico()).normalized() * 9.0 + Vector3.UP * 1.5)
				_e["fin"] = 8.0
			else:
				d.cerrar_dia()
		_:
			# Del portón al claro manda el reloj de la misión: Chiquito vuelve solo.
			_volver_solo()


# --- Un fundido corto para saltar de hora -----------------------------------------


func _cortar_a(hacia: String):
	_corte = {"t": 0.0, "hacia": hacia}
	j.direccion.fundir(1.0, .8)


func _seguir_corte(dt: float):
	_corte.t += dt
	if _corte.t < .9:
		return
	var hacia: String = _corte.hacia
	_corte = {}
	if hacia == "mie_noche":
		# Con la puesta rearmada: Sergio ya se fue y la linterna quedó en el mostrador.
		_x()["linterna_pilas"] = 0.0 if str(_x().get("linterna", "")) == "tiene" else _x().get("linterna_pilas", 1.0)
		d.ir("mie_noche", true)
	else:
		# Una hora después: el auto gris ya no está. Quedan las huellas y la colilla.
		if j.acecho.estado == "banquina":
			j.acecho.banquina(false)
			j.acecho.dejar("auto_enfrente")
		j.acecho.brasa(false)
		# Lo que haya abierto antes quedó cerrado con llave en esa hora.
		if _lejos(_nico(), PUERTA_BANO) > 4.0:
			j.utileria.trabar_bano(true)
		if _rut():
			_rut().ocupar_cacho(false)
		_musica(0.0, 2.0)
		d.objetivo("clienta", false)
	j.direccion.despertar()


# --- 18:00 · Llegada, el mensaje, el mate ------------------------------------------


func _turno(_dt: float, t: float):
	match d.paso:
		"sms":
			var guardada: bool = j.cosas_nico.mochila_lugar() == "armario"
			if not _e.has("sms") and ((guardada and t >= 4.0) or t >= 45.0):
				_e["sms"] = t
				if not guardada:
					j.cosas_nico.mochila_en("armario")
				_hora("18:12")
				d.bandeja.llegar("mama_miercoles")
			elif _e.has("sms") and not _e.has("fin"):
				if _x().get("mie_julian", false):
					_e["fin"] = 7.0
				elif t - float(_e.sms) >= 50.0:
					_e["fin"] = .1
		"tareas":
			if not _e.has("llamaron") and t >= 6.0 and _martes_no_atendio() and _lejos(_nico(), Actores.SERGIO) < 4.5:
				_e["llamaron"] = true
				_decir("mie_llamaron", "sergio", Copy.t("miercoles.sergio_llamaron"), _seguir())
			if not _e.has("fin") and j.tareas.hecho.trapear and j.tareas.hecho.reponer:
				_e["fin"] = 5.0
		"mate":
			if not _e.has("hora"):
				_e["hora"] = true
				_hora("18:45")
			# Chiquito se va para el monte mientras toman mate, cuando nadie lo mira.
			if not _e.has("perro") and not j.perro.a_la_vista(j.perro.raiz.position + Vector3.UP * .4):
				_e["perro"] = true
				_perro_escarba()
			if not _e.has("pregunto") and d.decision("sergio") == "":
				if (t >= 2.0 and _lejos(_nico(), Actores.SERGIO) < 3.4) or t >= 26.0:
					if _lejos(_nico(), Actores.SERGIO) < 4.0:
						_preguntar_sergio()


## El martes sonó el fijo y nadie lo atendió: queda en el historial como perdida.
func _martes_no_atendio() -> bool:
	var llamadas = _x().get("llamadas")
	if not llamadas is Dictionary:
		return false
	for id in llamadas:
		if str(id).begins_with("fijo") and str(llamadas[id]) == "perdida":
			return true
	return false


func _preguntar_sergio():
	_e["pregunto"] = true
	var opciones := [
		Copy.t("miercoles.sergio_op_mujer"), Copy.t("miercoles.sergio_op_plata"), Copy.t("miercoles.sergio_op_chiste")
	]
	# A los 12 s sin elegir, Sergio lo deja pasar: no contestar es evadir.
	_decir("mie_mate", "sergio", Copy.t("miercoles.sergio_pregunta"), opciones, 12.0, -1)


func _usada(id: String):
	if id == "armario_nico" and _mio("mie_turno") and j.cosas_nico.mochila_lugar() == "hombro":
		j.cosas_nico.mochila_en("armario")
		j.sonido.play_fx("bolsa", j.cosas_nico.mochila.global_position)
		d.guardar()


func _tarea_hecha(_id: String):
	if _mio("mie_noche", "cerrar") and j.tareas.cierre_listo():
		d.objetivo("baul", false)


# --- 19:40 · La misión del perro ---------------------------------------------------


func _perro(dt: float, t: float) -> bool:
	var n := _nico()
	if d.paso == "irma":
		_irma_pide(t)
		return false
	_mision += dt
	if d.paso in ["tranquera", "huellas", "paredon", "huella_vieja", "tala", "claro"]:
		if _mision >= SOLO:
			_volver_solo()
			return true
		if not _guia and _mision >= GUIA:
			_guiar()
		if _guia:
			_seguir_guia()
	match d.paso:
		"tranquera":
			if not _e.has("dijo") and t >= 100.0:
				_e["dijo"] = true
				_aviso(Copy.t("miercoles.nico_tranquera"), 5.0)
			if j.fondo.tranquera_abierta() and n.z > 11.4:
				d.objetivo("huellas", false)
		"huellas":
			if not _e.has("ladro") and t >= 3.0:
				# Un ladrido lejos, uno solo.
				_e["ladro"] = true
				j.sonido.play_fx("perro_lejos", n + (ORILLA - n).normalized() * 30.0 + Vector3.UP * .5)
			if not _e.has("gemido") and t >= 100.0:
				_e["gemido"] = true
				j.sonido.play_fx("perro_gemido", n + (Fondo.BIFURCACION - n).normalized() * 12.0 + Vector3.UP * .4)
				j.hud.rotular("gemido", Fondo.BIFURCACION)
			_no_doblar(n)
			if n.x < -15.0 and n.z > 30.0:
				d.objetivo("paredon", false)
		"paredon":
			_no_doblar(n)
			if not _e.has("fin") and _lejos(n, ORILLA) < 5.2:
				_x()["mie_paredon"] = true
				_aviso(Copy.t("miercoles.nico_tajamar"), 4.5)
				_e["fin"] = 5.0
		"huella_vieja":
			if _lejos(n, Fondo.BIFURCACION) < 6.5:
				_e["parado"] = float(_e.get("parado", 0.0)) + dt
				if not _e.has("dijo") and float(_e.parado) >= 15.0:
					_e["dijo"] = true
					_aviso(Copy.t("miercoles.nico_huella"), 5.0)
			if n.z > 28.6 and absf(n.x - (-8.0 + (n.z - 26.0) / 8.0)) < 2.8:
				# Por fin entra: la música sube después, nunca antes.
				_musica(.25, 4.0)
				d.objetivo("tala", false)
		"tala":
			var cerca: bool = _lejos(n, TALA) < 4.6 and n.z < TALA.z
			if cerca and not _e.has("dijo"):
				_e["dijo"] = true
				_aviso(Copy.t("miercoles.nico_tala"), 5.0)
			if cerca and not j.nico.agachado:
				_e["frente"] = float(_e.get("frente", 0.0)) + dt
				if float(_e.frente) >= 20.0:
					# Agacharse se enseña acá: hace falta el sábado.
					_e["frente"] = -20.0
					var tecla: String = j.nico.nombre(j.nico.tecla_agacharse())
					_aviso(Copy.t("miercoles.ayuda_agacharse", {"agacharse": tecla}), 6.0)
			if n.z > TALA.z + 1.1 and absf(n.x - TALA.x) < 4.5 and n.z < 49.0:
				d.objetivo("claro", false)
		"claro":
			if not _e.has("llamo") and t >= 1.5:
				_e["llamo"] = true
				_aviso(Copy.t("miercoles.nico_chiquito"), 3.0)
				j.perro.accion("perro")
				_musica(.5, 3.0)
			if not _e.has("sali") and t >= 60.0:
				_e["sali"] = true
				_aviso(Copy.t("miercoles.nico_sali"), 5.0)
			if j.perro.tarea != "escarbar" and not j.perro.a_la_vista(HOYO + Vector3.UP * .4):
				_perro_escarba()
		"figura":
			_figura(t)
		"pasos":
			_pasos(dt, n)
		"luces":
			return _luces(t, n)
	return false


func _irma_pide(t: float):
	if _e.has("pidio"):
		return
	var llego: bool = not _rut() or not j.gente.en_camino(Rutinas.IRMA)
	if (llego and t >= 2.0 and _lejos(_nico(), IRMA_ENTRA[2]) < 7.0) or _e.has("hablar") or t >= 14.0:
		if _lejos(_nico(), IRMA_ENTRA[2]) > 12.0:
			# Nico no está: Sergio lo cubre igual y la linterna queda en el mostrador.
			if t >= 30.0:
				_salir_a_buscar()
			return
		_e["pidio"] = true
		var opciones := [
			Copy.t("miercoles.irma_op_solo"), Copy.t("miercoles.irma_op_caja"), Copy.t("miercoles.irma_op_voy")
		]
		_decir("mie_irma", Rutinas.IRMA, Copy.t("miercoles.irma_pide"), opciones, 20.0, 0)


## Sergio se queda y le presta la linterna grande. Desde acá corre el reloj de la misión.
func _salir_a_buscar():
	if not _mio("mie_perro", "irma"):
		return
	j.linterna.dar()
	if _rut():
		# Doña Irma lo espera afuera, bajo la marquesina.
		j.gente.andar(Rutinas.IRMA, [IRMA_ENTRA[1], IRMA_ENTRA[0], IRMA_AFUERA], 1.1, PI * .5)
	d.objetivo("tranquera", false)


func _tranquera_cedio():
	if _mio("mie_perro", "tranquera"):
		d.objetivo("huellas", false)


## Antes del agua no dobla: el claro queda cercado y Nico dice por qué. Las patas pasan de largo.
func _no_doblar(n: Vector3):
	if n.z > 32.3 and absf(n.x - TALA.x) < 2.2 and n.z < TALA.z:
		if float(_e.get("derecho", -30.0)) + 25.0 < d.tiempo_paso:
			_e["derecho"] = d.tiempo_paso
			_aviso(Copy.t("miercoles.nico_derecho"), 4.0)


## A los seis minutos: Chiquito aparece en el sendero, ladra, vuelve hacia el claro y espera.
func _guiar():
	_guia = true
	_x()["mie_guia"] = true
	if j.afueras:
		j.afueras.cerco([])
	if d.paso in ["tranquera", "huellas", "paredon"]:
		# El que se perdió no baja al agua: lo va a ver el jueves o el sábado.
		if d.paso == "tranquera" and not j.fondo.tranquera_abierta():
			j.fondo.tranquera(true)
		d.objetivo("huella_vieja", false)
	var n := _nico()
	var camino: Array = []
	var desde := Vector3(Fondo.BOCA.x, 0, Fondo.BOCA.z + 2.2)
	if Fondo.en_fondo(n) and n.z < 31.0 and n.x > -14.0:
		desde = n + (Fondo.BIFURCACION - n).limit_length(5.0)
	for p in [Fondo.SENDERO[1], Fondo.BIFURCACION]:
		if p.z > desde.z + 1.0:
			camino.append(p)
	camino.append(Vector3(TALA.x - .2, 0, TALA.z - 1.6))
	camino.append(Vector3(TALA.x, 0, TALA.z + 1.6))
	camino.append(HOYO)
	j.perro.atar(desde, 0.0, "parado")
	j.sonido.play_fx("perro_ladrido1", desde + Vector3.UP * .5)
	j.perro.seguir_rastro(camino, 2.6)
	_e["guia"] = true


## Mientras guía: el hueco del tala le queda libre si Nico todavía no llegó (si está al lado, pasan juntos).
func _seguir_guia():
	var p = j.perro
	if p.tarea != "rastro":
		return
	var perro: Vector3 = p.raiz.position
	if _lejos(perro, TALA) < 2.6 and _lejos(_nico(), TALA) > 8.6:
		j.fondo.paso_tala(true)


func _rastro_terminado():
	if _mio("mie_perro") and _guia and d.paso in ["huella_vieja", "tala", "claro"]:
		_perro_escarba()


## A los diez minutos Chiquito vuelve solo, con las patas embarradas. Se pierden la figura y los pasos.
func _volver_solo():
	_x()["mie_solo"] = true
	j.perro.devolver(IRMA_AFUERA + Vector3(1.4, 0, -1.2))
	d.ir("mie_vuelta")


func _agarrar():
	if not _mio("mie_perro"):
		return
	if d.paso == "claro":
		_x()["mie_claro"] = true
		d.objetivo("figura", false)
	elif d.paso == "pasos" and _e.get("escape", "") == "escarba":
		# La segunda: lo saca a la rastra.
		_e["escape"] = "tira"
		_e["tira"] = 4.0
		_al_collar()
		Fondo.ofrecer(_collar, "")


## Nico se agacha del lado de la cabeza del perro y lo agarra: queda mirándolo, con el haz en el piso. El
## gesto lo lleva hasta ahí; la vista queda suelta (mirar o no mirar es de quien juega).
func _al_collar():
	var n = j.nico
	n.agache_fijo = true
	n.velocity = Vector3.ZERO
	var hacia: Vector3 = HOYO + Vector3.UP * .35 - (AGARRE + Vector3.UP * .9)
	var giro: float = atan2(-hacia.x, -hacia.z)
	var cabeceo: float = atan2(hacia.y, Vector2(hacia.x, hacia.z).length())
	if j.prueba or _lejos(n.position, AGARRE) > 6.0:
		n.position = Vector3(AGARRE.x, n.position.y, AGARRE.z)
		n.rotation.y = giro
		n.cam.rotation.x = cabeceo
		return
	var t: Tween = j.create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property(n, "position", Vector3(AGARRE.x, n.position.y, AGARRE.z), .55)
	t.tween_property(n, "rotation:y", n.rotation.y + wrapf(giro - n.rotation.y, -PI, PI), .55)
	t.tween_property(n.cam, "rotation:x", cabeceo, .55)


## Agachado, con el haz en el piso y Chiquito de espaldas: del otro lado del claro, parada.
func _figura(t: float):
	if not _e.has("aparecio") and t >= FIGURA_DEMORA:
		_e["aparecio"] = true
		_figura_t = d.segundos
		if j.culpa.aparecer("entre_arboles", FIGURA, Fondo.TIERRA):
			_x()["mie_figura_t"] = snappedf(d.segundos, .1)
			_x()["mie_figura_en"] = FIGURA
			_x()["mie_figura_min"] = int(d.h.minutos)
	if j.culpa.activa() == "entre_arboles" and _haz_sobre(FIGURA + Vector3.UP * 1.2, 4.0):
		# Si el haz sube, hay una rama y una bolsa de nailon enganchada.
		j.culpa.reponer(_x())
	_luz_figura.visible = j.culpa.activa() == "entre_arboles"
	if t >= FIGURA_DEMORA + FIGURA_DURA:
		_soltar_figura()


## La linterna de Nico apunta a ese punto (con «margen» grados de más).
func _haz_sobre(punto: Vector3, margen: float) -> bool:
	var haz: Array = j.linterna.haz()
	if haz.is_empty():
		return false
	var hacia: Vector3 = punto - haz[0]
	if hacia.length() > float(haz[2]) + 3.0:
		return false
	return rad_to_deg(hacia.normalized().angle_to(haz[1])) < float(haz[3]) + margen


func _soltar_figura():
	# Si nunca la tuvo en cuadro, se la perdió: no queda esperando a que mire.
	if j.culpa.activa() == "entre_arboles" and not j.culpa.vista():
		j.culpa.reponer(_x())
	else:
		j.culpa.desaparecer("entre_arboles")
	j.nico.agache_fijo = false
	if _figura_t < 0.0:
		_figura_t = d.segundos
	j.perro.del_collar(true)
	_aviso(Copy.t("miercoles.nico_collar"), 3.5)
	d.objetivo("pasos", false)


## La vuelta con el perro del collar. Chiquito no obedece: se suelta una vez y vuelve al hoyo; después se
## planta antes del tala. Los pasos, un minuto largo después de la figura y del lado del sendero.
func _pasos(dt: float, n: Vector3):
	var p = j.perro
	var desde: float = d.segundos - _figura_t
	if _luz_figura.visible and j.culpa.activa() != "entre_arboles":
		_luz_figura.hide()
	if _e.has("secuencia"):
		_secuencia(dt, n)
		return
	match _e.get("escape", ""):
		"":
			if _lejos(n, HOYO) > 4.6 and p.tarea == "collar" and desde < 40.0:
				_e["escape"] = "vuelve"
				p.del_collar(false)
				p.seguir_rastro([HOYO], 4.2)
				_aviso(Copy.t("miercoles.nico_sali"), 4.5)
		"vuelve":
			if p.tarea != "rastro":
				_perro_escarba()
				_e["escape"] = "escarba"
				Fondo.ofrecer(_collar, Copy.t("miercoles.prompt_collar"))
		"tira":
			_e.tira -= dt
			if float(_e.tira) <= 0.0:
				_e["escape"] = "listo"
				j.nico.agache_fijo = false
				p.del_collar(true)
				_aviso(Copy.t("miercoles.nico_collar"), 3.5)
	var en_tala: bool = absf(n.z - TALA.z) < 2.6 and absf(n.x - TALA.x) < 2.4
	var abajo: bool = absf(n.z - TALA.z) < 1.0 and absf(n.x - TALA.x) < 1.3 and j.nico._bajar > .5
	# Chiquito se planta antes del tronco, con las orejas paradas: oye antes que Nico.
	if en_tala and p.tarea == "collar" and desde >= 30.0:
		_e["planta"] = float(_e.get("planta", 0.0)) - dt
		if float(_e.planta) <= 0.0:
			_e["planta"] = 2.5
			p.notar(JULIAN_PASOS + Vector3.UP, false)
	if desde >= PASOS_DESDE and (abajo or desde >= PASOS_HASTA):
		_e["secuencia"] = 0.0
		_e["hecho"] = {}
		_julian(JULIAN_PASOS)
		j.sonido.campo.silencio(7.5, "")


## Silencio total; dos pasos en la hojarasca, atrás; Chiquito gruñe hacia ahí.
func _secuencia(dt: float, n: Vector3):
	_e.secuencia += dt
	var s: float = _e.secuencia
	var hecho: Dictionary = _e.hecho
	var hacia: Vector3 = JULIAN_PASOS - n
	var suena: Vector3 = n + hacia.limit_length(9.0) + Vector3.UP * .1
	for fila in [[2.5, "paso1"], [3.3, "paso2"], [3.7, "grune"], [4.4, "quien"], [7.6, "musica"], [8.2, "luces"]]:
		if s < fila[0] or hecho.has(fila[1]):
			continue
		hecho[fila[1]] = true
		match fila[1]:
			"paso1":
				j.sonido.play_fx("paso_pasto1", suena)
			"paso2":
				j.sonido.play_fx("paso_pasto3", suena)
				j.hud.rotular("pasos_pasto", suena)
				_anotar_pasos()
			"grune":
				j.perro.notar(JULIAN_PASOS + Vector3.UP, true)
			"quien":
				Fondo.ofrecer(_quien, Copy.t("miercoles.prompt_quien"))
			"musica":
				# Entra cuando termina el silencio.
				_musica(.75, 1.5)
			"luces":
				d.objetivo("luces", false)
				return
	_ubicar_quien(n)
	_silueta()


## La zona de preguntar queda siempre delante de Nico cuando mira hacia donde sonaron los pasos.
func _ubicar_quien(n: Vector3):
	if _quien.collision_layer == 0:
		return
	var hacia: Vector3 = JULIAN_PASOS - n
	_quien.global_position = n + hacia.limit_length(1.7) + Vector3.UP * 1.45
	_quien.rotation.y = atan2(hacia.x, hacia.z)


## El rastro de los pasos es el perro. Quedan a más de un minuto de reloj de la figura, siempre.
func _anotar_pasos():
	var x := _x()
	var minuto := int(d.h.minutos)
	if x.has("mie_figura_min") and minuto <= int(x.mie_figura_min):
		minuto = int(x.mie_figura_min) + 1
		if minuto < Tramos.reloj(Tramos.rasgo(d.fase, "hasta")):
			d.h.fijar_hora("%02d:%02d" % [minuto / 60, minuto % 60])
	x["mie_pasos"] = true
	x["mie_pasos_t"] = snappedf(d.segundos, .1)
	x["mie_pasos_en"] = JULIAN_PASOS
	j.acecho.dejar("pasos_atras")


## Si lo alumbra o pregunta: la silueta se mete detrás del tronco.
func _silueta():
	if _e.has("escondido") or not j.gente._actores.has("hombre"):
		return
	if not j.gente._actores.hombre.raiz.visible:
		return
	if _e.has("pregunto") or _haz_sobre(JULIAN_PASOS + Vector3.UP * 1.2, 2.0):
		_e["escondido"] = true
		j.gente.andar("hombre", [JULIAN_PASOS + Vector3(.4, 0, -1.6), JULIAN_TRONCO], 2.3, 0.0)
		j.gente._actores.hombre.area.collision_layer = 0


func _preguntar_quien():
	Fondo.ofrecer(_quien, "")
	_e["pregunto"] = true
	_aviso(Copy.t("miercoles.nico_quien"), 3.0)
	j.sonido.voz("nico")
	_silueta()


## Correr con el perro al lado hasta la marquesina. Los pasos siguen un trecho y se quedan.
func _luces(t: float, n: Vector3) -> bool:
	# Encuadre de la copia del viernes, a la vuelta entre el tala y la tranquera.
	# Llegar al claro o agotar el tiempo lejos de la estación no alcanza.
	if n.z > 10.0 and n.z < 21.0 and absf(n.x - 3.1) < 5.0 and j.perro.tarea == "junto":
		_x()["mie_corrida"] = true
	if not _e.has("objetivo"):
		_e["objetivo"] = true
		_e["sigue"] = [1.6, 3.2, 5.4]
		_aviso("")
		_musica(1.0, 1.0)
	var sigue: Array = _e.sigue
	if not sigue.is_empty() and t >= float(sigue[0]) and Fondo.en_fondo(n):
		sigue.pop_front()
		var atras: Vector3 = n + (JULIAN_PASOS - n).limit_length(11.0)
		j.sonido.play_fx("paso_pasto%d" % (sigue.size() % 4), atras + Vector3.UP * .1)
	_silueta()
	# Si Chiquito quedó del otro lado del tronco y Nico ya se alejó, el hueco le queda libre.
	if j.perro.raiz.position.z > TALA.z and _lejos(n, TALA) > 8.6:
		j.fondo.paso_tala(true)
	if _lejos(n, LUCES) < 8.0 or (n.z < -4.6 and absf(n.x) < 16.0):
		_musica(0.0, 5.0)
		d.ir("mie_vuelta")
		return true
	return false


# --- 20:30 · La vuelta ------------------------------------------------------------


func _vuelta(_dt: float, t: float):
	var cerca: bool = _lejos(_nico(), IRMA_AFUERA) < 7.0
	match d.paso:
		"irma":
			if not _e.has("dijo") and ((cerca and t >= 1.0) or _e.has("hablar")):
				_e["dijo"] = true
				_decir("mie_vuelve", Rutinas.IRMA, Copy.t("miercoles.irma_vuelve"), _seguir())
		"sergio":
			if not _e.has("dijo") and t >= 1.5:
				_e["dijo"] = true
				if _x().get("mie_claro", false) and _lejos(_nico(), SERGIO_AFUERA) < 12.0:
					var opciones := [Copy.t("miercoles.sergio_op_alguien"), Copy.t("miercoles.sergio_op_nada")]
					_decir("mie_blanco", "sergio", Copy.t("miercoles.sergio_blanco"), opciones, 15.0, -1)
				else:
					d.objetivo("sergio_se_va", false)
		"sergio_se_va":
			if not _e.has("dijo") and t >= 1.5:
				_e["dijo"] = true
				_hora("21:15")
				if _lejos(_nico(), SERGIO_AFUERA) < 12.0:
					_decir("mie_se_va", "sergio", Copy.t("miercoles.sergio_se_va"), _seguir())
				else:
					_sergio_se_va()


func _sergio_se_va():
	if not _mio("mie_vuelta", "sergio_se_va") or _e.has("fin"):
		return
	j.gente.mirar("sergio", null)
	j.gente.andar("sergio", SERGIO_SE_VA, 1.69, PI)
	if _rut():
		var a_casa: Array = Rutinas.IRMA_CRUCE.duplicate()
		a_casa.reverse()
		a_casa.append(Rutinas.IRMA_CASA)
		j.gente.mirar(Rutinas.IRMA, null)
		j.gente.andar(Rutinas.IRMA, a_casa, 1.0, 0.0)
	j.perro.modo("libre")
	_e["fin"] = 9.0


# --- 21:40 · El auto de enfrente ----------------------------------------------------


func _noche(dt: float, t: float):
	match d.paso:
		"auto":
			_auto(t)
		"clienta":
			_clienta(dt, t)
		"cerrar":
			if not _e.has("hora"):
				_e["hora"] = true
				_hora("23:15")
		"baul":
			_baul()
		"tapar":
			_tapar()
	if not _x().get("mie_madre", "") in ["que", "nadie"] and not _e.has("silencio") and t >= 2.0:
		# 21:00, si no contestó.
		_e["silencio"] = true
		if str(_x().get("mie_madre", "")) == "":
			_x()["mie_madre"] = "silencio"
		d.bandeja.llegar("mama_miercoles_silencio")


func _auto(t: float):
	var a = j.acecho
	if not _e.has("auto"):
		if t < 3.0:
			return
		# Está ahí desde la tarde: aparece cuando Nico no mira para ese lado ni está encima (o se iría al
		# instante). Si ya se había ido (una retoma), no vuelve: queda lo que dejó.
		if a.estado == "" and not a.rastro("auto_enfrente"):
			var lejos: bool = _nico().distance_to(a.ENFRENTE) > a.HUYE + .8 or t >= 60.0
			if t < 120.0 and (not lejos or j.inquietud.a_la_vista(a.ENFRENTE + Vector3.UP, 135.0, 2.5)):
				return
			a.banquina(true)
		_e["auto"] = true
		_hora("21:40")
		j.sustos.anotar("auto_enfrente", "real")
	if a.estado == "banquina" and not _e.has("notado") and a.mirado >= 20.0:
		_e["notado"] = true
		_x()["mie_auto"] = "visto"
		_aviso(Copy.t("miercoles.nico_auto"), 4.5)
		_musica(.5, 3.0)
		_fin_en(70.0)
	if not _e.has("notado") and not _e.has("fue") and not _e.has("cacho") and t >= 180.0:
		_cacho_viene()
	match _e.get("cacho", ""):
		"viene":
			if not j.gente.en_camino(Rutinas.CACHO):
				_e["cacho"] = "ventana"
				_e["cacho_t"] = t
				j.sonido.play_fx("golpe_ventanilla", CACHO_VIENE[2] + Vector3(0, 1.3, .5))
				j.gente.mirar(Rutinas.CACHO, j.nico.cam)
		"ventana":
			if _lejos(_nico(), CACHO_VIENE[2]) < 3.6 or t - float(_e.cacho_t) >= 9.0:
				_cacho_habla()
	if _e.has("fue") and not _e.has("colilla") and a.rastro("auto_enfrente"):
		var lugar: Vector3 = a.lugar("auto_enfrente")
		if _nico().distance_to(lugar) < 2.6 and j.inquietud.a_la_vista(lugar, 6.0, 1.0):
			_e["colilla"] = true
			_x()["mie_colilla"] = true
			_aviso(Copy.t("miercoles.nico_colilla"), 4.5)
			_musica(.5, 2.0)
			_despues(60.0, "musica_calla")
			_fin_en(25.0)


## Acorta lo que falta del paso (nunca lo alarga).
func _fin_en(segundos: float):
	_e["fin"] = minf(float(_e.get("fin", INF)), segundos)


func _auto_se_fue():
	if not _mio("mie_noche", "auto"):
		return
	_e["fue"] = true
	_x()["mie_auto"] = "cruzo"
	_musica(.25, 4.0)
	# Queda lo que dejó: da tiempo a mirar la banquina.
	_e["fin"] = 75.0


func _cacho_viene():
	if not _rut() or not j.gente._actores.has(Rutinas.CACHO):
		_e["cacho"] = "no"
		_fin_en(20.0)
		return
	_rut().ocupar_cacho(true)
	j.gente.ubicar(Rutinas.CACHO, CACHO_VIENE[0], 0.0)
	j.gente.andar(Rutinas.CACHO, CACHO_VIENE.slice(1), 1.15, 0.0)
	_e["cacho"] = "viene"


func _cacho_habla():
	if _e.get("cacho", "") != "ventana":
		return
	_e["cacho"] = "habla"
	if _lejos(_nico(), CACHO_VIENE[2]) < 12.0:
		_decir("mie_cacho", Rutinas.CACHO, Copy.t("miercoles.cacho_auto"), _seguir())
	else:
		_cacho_se_va()


func _cacho_se_va():
	if not _mio("mie_noche", "auto"):
		return
	_e["cacho"] = "se_va"
	_x()["mie_auto"] = "cacho"
	var vuelta: Array = CACHO_VIENE.slice(0, 2)
	vuelta.reverse()
	j.gente.mirar(Rutinas.CACHO, null)
	j.gente.andar(Rutinas.CACHO, vuelta, 1.15, 0.0)
	_musica(.5, 3.0)
	_fin_en(45.0)


# --- 22:40 · La clienta del baño ----------------------------------------------------


## Lo que ve Nico: llega caminando desde lo oscuro, señala el fondo con la cabeza y dice una sola frase. El
## pedido lo completa él. Nada del mundo cambia: el baño está con llave desde que se fue Sergio.
func _clienta(dt: float, t: float):
	var c = j.culpa
	var ventana: Vector3 = CLIENTA_VIENE[-1]
	var fondo_edificio := Vector3(11.0, 1.3, -1.2)
	if not _e.has("hora"):
		_e["hora"] = true
		_hora("22:40")
	match _e.get("ella", ""):
		"":
			if t < 4.0:
				return
			_e["reintento"] = float(_e.get("reintento", 0.0)) - dt
			if float(_e.reintento) > 0.0:
				return
			_e["reintento"] = 2.0
			if c.aparecer("clienta_bano", CLIENTA_VIENE[0], ventana):
				j.gente.andar("mariana", CLIENTA_VIENE.slice(1), .95, 0.0)
				_e["ella"] = "viene"
		"viene":
			if c.activa() == "":
				# Dejó de mirarla: cuando vuelve a mirar la ventanilla, está ahí.
				if not j.inquietud.a_la_vista(ventana + Vector3.UP * 1.4, 40.0, .6):
					if c.aparecer("clienta_bano", ventana, fondo_edificio):
						_e["ella"] = "ventana"
						_e["llego"] = t
			elif not j.gente.en_camino("mariana"):
				j.gente.mirar("mariana", fondo_edificio)
				_e["ella"] = "ventana"
				_e["llego"] = t
		"ventana":
			if c.activa() == "":
				_e["ella"] = "viene"
			elif (
				_lejos(_nico(), ventana) < 15.0
				and ((_lejos(_nico(), ventana) < 4.6 and c.vista()) or t - float(_e.llego) >= 25.0)
			):
				if c.decir(_c("miercoles.clienta_pide", Copy.t("miercoles.clienta_pide"))):
					_x()["mie_clienta"] = true
					_x()["mie_bano_abierto"] = not j.edificio.puertas.bano.trabada
					_e["ella"] = "dijo"
					_e["dijo"] = t
		"dijo":
			if t - float(_e.dijo) >= 2.8:
				_e["ella"] = "pedido"
				var opciones := [Copy.t("miercoles.clienta_op_llave"), Copy.t("miercoles.clienta_op_abro")]
				_decir("mie_clienta", "nico", Copy.t("miercoles.nico_bano"), opciones, 14.0, 1)
		"fue":
			var desde: float = t - float(_e.fue)
			# La llave y las pisadas, cuando vuelve a mirar la ventanilla y ya no hay nadie.
			var mira: bool = j.inquietud.a_la_vista(ventana + Vector3.UP * 1.4, 40.0, .6)
			if not _e.has("llave") and (desde >= 6.0 or (desde >= 1.4 and mira)):
				_e["llave"] = true
				_aviso(Copy.t("miercoles.nico_llave"), 4.0)
				c.pisadas(PASILLO)
			if not _e.has("minuto") and desde >= 60.0:
				_e["minuto"] = true
				_aviso(Copy.t("miercoles.nico_minuto"), 4.5)
			var n := _nico()
			var frente: bool = _lejos(n, PUERTA_BANO) < 2.6 and n.z > -1.0
			frente = frente and j.inquietud.a_la_vista(PUERTA_BANO + Vector3.UP * 1.1, 6.0, .8)
			if _e.has("llave") and not _e.has("puerta") and frente:
				_e["puerta"] = true
				# Si el baño quedó abierto de antes, la llave no prueba nada: lo que ve es el piso seco.
				var trabada: bool = j.edificio.puertas.bano.trabada
				_aviso(Copy.t("miercoles.nico_no_entro" if trabada else "miercoles.nico_nada_trapear"), 4.5)
				c.secar()
				_fin_en(8.0)
			if _e.has("llave") and not _e.has("trapo") and not c.hay_pisadas() and _lejos(n, PASILLO[1]) < 6.0:
				var mano = j.objetos.mano
				if mano != null and str(mano.get_meta("id", "")) == "trapeador":
					_e["trapo"] = true
					_aviso(Copy.t("miercoles.nico_nada_trapear"), 4.0)


## Las dos respuestas terminan igual: Nico se da vuelta hacia el gancho y, cuando vuelve a mirar, ya dobló
## la esquina. Con la primera se queda con la llave en la mano; con la segunda, la llave sigue colgada.
func _clienta_respondio(i: int):
	if not _mio("mie_noche", "clienta"):
		return
	# El pedido se puede oír desde el salón. Sólo queda foto si le habló junto al vidrio.
	if _lejos(_nico(), CLIENTA_VIENE[-1]) < 4.6:
		_x()["mie_ventanilla"] = true
	_e["ella"] = "fue"
	_e["fue"] = d.tiempo_paso
	var gancho: Vector3 = j.local.llave_vis.global_position
	if i == 0 and j.utileria.llave == "gancho":
		j.utileria.llave_en("nico")
	var hacia: Vector3 = gancho - j.nico.cam.global_position
	var giro: float = atan2(-hacia.x, -hacia.z)
	if j.prueba:
		j.nico.rotation.y = giro
	else:
		var t: Tween = j.create_tween()
		t.tween_property(j.nico, "rotation:y", j.nico.rotation.y + wrapf(giro - j.nico.rotation.y, -PI, PI), .45)
	j.culpa.desaparecer("clienta_bano")


func _fin_clienta():
	j.culpa.desaparecer("clienta_bano")
	j.culpa.secar()
	d.objetivo("cerrar", false)


# --- 23:15 · El baúl y la pala ------------------------------------------------------


func _baul():
	var baul: Vector3 = j.cosas_nico._area_baul.global_position
	if not _e.has("escarbo") and _x().get("mie_claro", false) and _nico().distance_to(baul) < 4.2:
		_e["escarbo"] = true
		j.hud.aviso(Copy.t("miercoles.nico_escarbo"), 4.0, 1, "baul")
	if not _e.has("pala") and is_instance_valid(j.blanco):
		if str(j.blanco.get_meta("id", "")) in ["baul", "pala"] and j.cosas_nico.baul_estado() != "cerrado":
			_e["pala"] = true
			_x()["mie_vio_pala"] = true
			j.hud.aviso(Copy.t("miercoles.baul_pala"), 4.5, 1, "baul")


## Cerrar el baúl es mirarlo: un acto, no una omisión.
func _baul_usado(estado: String):
	if _mio("mie_noche", "baul") and estado == "cerrado" and d.decision("tapar") == "":
		d.decidir("tapar", "miro")
		_fin_en(2.5)


func _pala_agarrada():
	if not _mio("mie_noche", "baul"):
		return
	_x()["mie_pala_mano"] = true
	j.hud.aviso(Copy.t("miercoles.nico_diez"), 4.5, 1, "baul")
	d.objetivo("tapar", false)


func _tapar():
	var n := _nico()
	var con_pala: bool = j.fondo.tiene_pala()
	var tapada: bool = _x().get("mie_tapo", false)
	Fondo.ofrecer(_dejar, Copy.t("miercoles.prompt_dejar_pala") if con_pala and not tapada else "")
	if not _e.has("sendero") and n.z > 12.0 and Fondo.en_fondo(n):
		_e["sendero"] = true
		_musica(.5, 4.0)
	# Al volver, en la tranquerita.
	if tapada and not _x().get("mie_flash", false) and n.z < 13.0 and _lejos(n, Fondo.BOCA) < 6.0:
		_destello(FLASH)


func _tierra_cambio(estado: String):
	if estado == "tapada" and _mio("mie_noche", "tapar"):
		_x()["mie_tapo"] = true
		d.decidir("tapar", "volvio")
		d.guardar()


## El único flash de la campaña. Pasos que corren por el ripio, una puerta de auto, un motor.
func _destello(punto: Vector3):
	_x()["mie_flash"] = true
	j.acecho.flash(punto)
	j.sonido.play_fx("flash_camara", punto)
	_aviso(Copy.t("miercoles.nico_flash"), 4.0, 2)
	_musica(1.0, 1.0)
	_despues(.7, "flash_ruido_1")
	_despues(1.2, "flash_ruido_2")
	_despues(1.7, "flash_ruido_3")
	_despues(4.0, "flash_puerta")
	_despues(5.2, "flash_motor")


## Arrepentirse cuenta como mirar y cerrar: la pala vuelve al baúl y el baúl queda cerrado.
func _dejar_pala():
	if not _mio("mie_noche", "tapar") or _x().get("mie_tapo", false):
		return
	Fondo.ofrecer(_dejar, "")
	if j.objetos.mano == j.cosas_nico.pala_cuerpo:
		j.objetos.soltar(false)
	j.cosas_nico.pala_a("baul")
	j.cosas_nico.baul("cerrado", false)
	d.decidir("tapar", "miro")
	_fin_en(2.5)


func _pala_guardada():
	if _mio("mie_noche", "tapar"):
		j.cosas_nico.baul("cerrado")
		if not _x().get("mie_tapo", false):
			d.decidir("tapar", "miro")
		_fin_en(2.5)


## Subir al auto sin tocar el baúl: no hacer nada es no mirar.
func _subio():
	if _mio("mie_noche") and d.paso in ["baul", "tapar"]:
		if d.paso == "tapar" and _x().get("mie_tapo", false) and not _x().get("mie_flash", false):
			_destello(FLASH)
			_fin_en(8.0)
		else:
			_fin_en(.6)
