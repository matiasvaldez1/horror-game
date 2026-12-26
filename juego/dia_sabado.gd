extends "res://dia.gd"
## Sábado 18 · el clímax (docs/diseno/CINCO-DIAS.md §10). Tito y las gomas, la nota de Sergio, el pasaje de
## la madre, la familia de paso y Chiquito que se calla; el apagón de todo el pueblo, doña Irma a los
## gritos, el generador sin capuchón y el fijo: la primera vez que habla Julián. Después cruza la ruta y
## empieza la persecución (persecucion.gd), que es la que cambia de tramo: este día la viste (el vidrio,
## los armarios, la tranquerita, Camila de espaldas, Chiquito ladrando) y no decide nada de su sigilo.
## La captura, la elección y los dos finales son de finales.gd.
##
## Sin objetivo en pantalla durante las arenas: lo que devuelven pista() e indicacion() ahí es lo que
## pensaría Nico, y sólo sale como empujón a los 60 s sin avanzar. Nada espera para siempre salvo la
## elección (y, una vez elegido huir, cada golpe).
## Rendimiento: fuera del sábado no corre nada. Lo que hace por cuadro son comparaciones; los ladridos,
## los mensajes y las apariciones van por reloj o por evento. No crea nodos en pleno juego: la hoja de
## Sergio se arma oculta al montar.
const Arenas = preload("res://persecucion_arenas.gd")
const Rutinas = preload("res://rutinas.gd")
const Fondo = preload("res://fondo.gd")
## [paso, zona que lo hace avanzar, decisión que se toma ahí]
const PASOS := {
	"sab_turno":
	[["tito", "vec_tito", ""], ["nota", "sab_nota", ""], ["sms", "", ""], ["familia", "", ""], ["calla", "", ""]],
	"sab_apagon":
	[["apagon", "", ""], ["irma", "", ""], ["generador", "", ""], ["fijo", "fijo", ""], ["cruza", "", ""]],
	"sab_estacion": [["arena", "", ""]],
	"sab_deposito": [["puerta", "", ""], ["revelacion", "", ""], ["salida", "", ""]],
	"sab_sendero": [["arena", "", ""]],
	"sab_tajamar": [["arena", "", ""], ["captura", "", ""]],
	"sab_final": [["eleccion", "", ""], ["entrega", "", ""], ["huida", "", ""], ["epilogo", "", ""]],
}
## Las arenas no tienen punto de control adentro: se retoma desde la entrada.
const ARENAS := ["sab_estacion", "sab_deposito", "sab_sendero", "sab_tajamar"]
## Segundos de cada paso: [la pista se precisa, el mundo lo resuelve]. En las arenas el máximo lo pone
## Julián (persecucion_arenas.gd); el de acá sólo dice cuánto puede durar, para quien lo mide.
const TOPES := {
	"tito": [40.0, 100.0],
	"nota": [40.0, 90.0],
	"sms": [25.0, 60.0],
	"familia": [50.0, 150.0],
	"calla": [14.0, 34.0],
	"apagon": [6.0, 14.0],
	"irma": [8.0, 22.0],
	"generador": [35.0, 75.0],
	"fijo": [10.0, 60.0],
	"cruza": [8.0, 20.0],
	"arena": [60.0, 250.0],
	"puerta": [60.0, 75.0],
	"revelacion": [20.0, 40.0],
	"salida": [20.0, 45.0],
	"captura": [20.0, 45.0],
	"entrega": [60.0, 400.0],
	"huida": [60.0, 400.0],
	"epilogo": [60.0, 240.0],
}
## Tito, agachado junto a la rueda de adelante del auto blanco, y por dónde se va.
const TITO := "vec_tito"
const TITO_SITIO := Vector3(9.95, 0, 3.95)
const TITO_MIRA := Vector3(10.6, .3, 3.95)
const TITO_SE_VA := [Vector3(9.6, 0, 6.4), Vector3(2.0, 0, 8.2), Vector3(-9.0, 0, 6.5), Vector3(-14.3, 0, 3.0)]
## La hoja del talonario, sobre el mostrador, al lado de la caja.
const NOTA := Vector3(.1, 1.0165, 2.48)
## Cada cuánto ladra Chiquito mientras ladra, y hacia dónde: la banquina de enfrente y, después, la estación.
const LADRA_CADA := 7.0
const BANQUINA_JULIAN := Vector3(-9.0, 0, -26.78)
## Doña Irma en su puerta, del otro lado de la ruta.
const IRMA_PUERTA := Vector3(-55.2, 0, -35.2)
## Lo que tarda el segundo mensaje de la madre después de que Nico le contesta.
const SMS_VUELTA := 18.0
## Segundos sin avanzar dentro de una arena para que Nico piense algo.
const EMPUJON := 60.0
## Los armarios del depósito, en el segundo del guion de Julián en que alumbra cada uno.
const ARMARIOS := [54.0, 58.0, 61.5]
## Camila, de espaldas. En el claro mira la tierra; en la pasarela, del otro lado de la cadena, el agua.
const CLARO_CAMILA := Vector3(-5.3, 0, 43.4)
const PASARELA_CAMILA := Vector3(-45.4, 1.31, 46.4)
const PASARELA_MIRA := Vector3(-45.4, 1.3, 40.0)
## Desde dónde se la ve en el claro: Nico ya pasó el tala caído. Y cuándo se da por ido.
const CLARO_ENTRA := 34.6
const CLARO_SALE := 32.4
var p
var fin
var _nota: Node3D
var _area_nota: Area3D
var _conectado := false
## Chiquito: "" | "banquina" | "estacion".
var _ladra := ""
var _ladra_t := 0.0
var _t := 0.0
var _leyo := false
var _sms_vuelta := -1.0
var _tito := ""
var _despacho := -1.0
var _se_va := false
var _calla_t := -1.0
var _cruza_t := -1.0
var _grita := false
var _foco_cruza := false
var _sin_avanzar := 0.0
var _empujones := {}
var _armario := 0
var _limpiar_hud := false
var _en_claro := false
var _fundido := -1.0
var _zona_tranquera: Area3D


func montar(juego, director):
	super(juego, director)
	p = j.persecucion
	fin = j.finales
	# La hoja de Sergio: un papel y su zona, ocultos hasta el sábado.
	_nota = Node3D.new()
	_nota.name = "nota_sergio"
	_nota.position = NOTA
	_nota.rotation.y = .22
	j.mundo.add_child(_nota)
	var hoja: MeshInstance3D = j.g.box(_nota, Vector3.ZERO, Vector3(.105, .003, .148), "#e9e2cc")
	hoja.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 5:
		var renglon: MeshInstance3D = j.g.box(
			_nota, Vector3(-.006 + (i % 2) * .004, .002, -.045 + i * .019), Vector3(.07, .001, .003), "#3b4a6b"
		)
		renglon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_area_nota = j.g.action(_nota, Vector3(0, .03, 0), Vector3(.2, .1, .24), "sab_nota", Copy.t("sabado.accion.nota"))
	_ver_nota(false)


func pasos() -> Dictionary:
	return PASOS


func topes() -> Dictionary:
	return TOPES


func guarda() -> bool:
	return not d.fase in ARENAS


## Adentro de una arena el cerco es de la persecución: el día no pone otro.
func cerco(_id: String) -> Array:
	return []


func espera_al_jugador() -> bool:
	return d.paso in ["eleccion", "huida"]


# --- La puesta ------------------------------------------------------------------


func _ver_nota(valor: bool):
	_nota.visible = valor
	_area_nota.collision_layer = 2 if valor else 0


func _orden(id: String) -> int:
	return PASOS.keys().find(id)


func _conectar():
	if _conectado:
		return
	_conectado = true
	p.vidrio_roto.connect(_vidrio_roto)
	p.revelacion.connect(_revelacion)
	p.arena_cambiada.connect(_arena)
	p.captura.connect(_captura)
	j.acecho.guino.connect(_guino)
	j.generador.tiron.connect(_tiron)
	j.utileria.usada.connect(_usada)
	for z in j.get_tree().get_nodes_in_group("interactivos"):
		if str(z.get_meta("id", "")) == "fondo_tranquera":
			_zona_tranquera = z


## Entra a un tramo. Deja el sábado como va a esa altura: sirve igual para llegar jugando, para retomar y
## para el salto del panel.
func fase(id: String, _retoma: bool):
	_conectar()
	_t = 0.0
	_leyo = false
	_despacho = -1.0
	_se_va = false
	_calla_t = -1.0
	_cruza_t = -1.0
	_foco_cruza = false
	_fundido = -1.0
	_sin_avanzar = 0.0
	_armario = 0
	_limpiar_hud = false
	var orden := _orden(id)
	_ver_nota(true)
	j.clima.destellos(true)
	j.perro.atado(Rutinas.IRMA_ATADERO)
	_ladra = ""
	if id == "sab_turno":
		_ladra = "banquina"
	elif orden >= _orden("sab_estacion") and id != "sab_final":
		_ladra = "estacion" if d.datos.get("sab_vidrio", false) else ""
	_ladra_t = 2.0
	if not d.datos.has("sab_llego"):
		# Llega caminando, con la mochila al hombro.
		d.datos.sab_llego = true
		j.cosas_nico.mochila_en("hombro")
	if orden >= _orden("sab_apagon"):
		_guardar_mochila()
		if not j.generador.roto:
			j.generador.candado(true)
			j.generador.romper()
		# El rastro real del sábado: le arrancaron el capuchón de la bujía.
		if not j.sustos.hecho("generador_roto"):
			j.acecho.dejar("generador_roto")
	_irma(id == "sab_apagon")
	if id != "sab_turno":
		_sacar_tito()
	if id in ARENAS:
		_entrar_arena(ARENAS.find(id))
	elif id != "sab_final" and p.activa:
		p.limpiar()
	if id != "sab_sendero":
		_salir_claro()


func _entrar_arena(i: int):
	if i == 0 and j.edificio.puertas.frente.abierta:
		# En el apagón el frente queda con llave.
		j.edificio.abrir_de_una("frente", false)
	if p.activa and p.arena == i:
		return
	# Retomar o saltar: la arena reproduce su entrada.
	if p.foco_suelto():
		p.recoger_foco()
	if i > 1:
		d.datos.sab_revelada = true
	p.empezar(i)
	# Sin objetivo en pantalla: lo que ponga el director al entrar se va en el primer paso.
	_limpiar_hud = true


## La mochila va al armario: la guarda quien juega al abrirlo o, si no, queda guardada cuando se corta la luz.
func _guardar_mochila():
	if j.cosas_nico.mochila_lugar() != "armario":
		j.cosas_nico.mochila_en("armario")


func _usada(id: String):
	if d.activo and d.dia == 4 and id == "armario_nico" and j.local.armarios[2].abierto:
		_guardar_mochila()


func _irma(en_la_puerta: bool):
	var rutinas = d.vida.rutinas if d.vida else null
	if rutinas == null:
		return
	if not en_la_puerta:
		if rutinas.irma_ocupada:
			rutinas.ocupar_irma(false)
			j.gente.ocultar(Rutinas.IRMA)
		return
	rutinas.ocupar_irma(true)
	var hacia: Vector3 = Vector3(0, 0, -4) - IRMA_PUERTA
	j.gente.ubicar(Rutinas.IRMA, IRMA_PUERTA, atan2(hacia.x, hacia.z))


func _sacar_tito():
	if _tito != "":
		_tito = ""
		j.gente.ocultar(TITO)


func paso(id: String):
	_t = 0.0
	_sin_avanzar = 0.0
	match id:
		"tito":
			_tito = "espera"
			var hacia: Vector3 = TITO_MIRA - TITO_SITIO
			j.gente.ubicar(TITO, TITO_SITIO, atan2(hacia.x, hacia.z))
			j.gente.reposo(TITO, "agachada")
			j.gente.mirar(TITO, TITO_MIRA)
		"familia":
			d.elenco.visitar({"quien": "cliente", "auto": "rural", "carga": true})
		"calla":
			_calla_t = 9.0
		"apagon":
			_ladra = ""
			j.corriente.cortar("pueblo")
			# La música llega después de lo que pasó.
			if j.get("musica"):
				j.musica.pieza("corte_luz")
		"irma":
			_grita = true
		"fijo":
			if j.get("musica"):
				j.musica.callar(1.5)
			if not d.llamadas.llamar("fijo_sabado"):
				# No pudo sonar (ya sonó en esta partida): sigue.
				_cruza_t = .5
		"cruza":
			j.acecho.guinada()
		"eleccion", "entrega", "huida", "epilogo":
			fin.entrar(id)
		"captura":
			if not p.terminada and not p.activa:
				# Un salto del panel: los dos, al pie del paredón.
				p.empezar(Arenas.ARENAS.size() - 1)
			if p.activa and not p.terminada:
				p.forzar("captura")


# --- El reloj del día -----------------------------------------------------------


func avanzar(dt: float) -> bool:
	_t += dt
	if _limpiar_hud:
		_limpiar_hud = false
		j.hud.aviso("")
	_ladrar(dt)
	match d.fase:
		"sab_turno":
			_turno(dt)
		"sab_apagon":
			_apagon(dt)
		"sab_final":
			fin.dia(dt)
			return true
		_:
			_arena_dia(dt)
			return true
	return super(dt)


## Con algo abierto en pantalla el paso no corre: la elección no vence, pero tampoco queda muda.
func esperar(dt: float):
	if d.fase == "sab_final" or d.paso == "captura":
		fin.esperar(dt)
	elif d.fase in ARENAS:
		# El Nokio abierto no detiene nada.
		_arena_dia(dt)


func _ladrar(dt: float):
	if _ladra == "":
		return
	_ladra_t -= dt
	if _ladra_t > 0.0:
		return
	_ladra_t = LADRA_CADA
	j.perro.ladrar_hacia(BANQUINA_JULIAN if _ladra == "banquina" else Vector3(0, 0, -4), 4)


func _turno(dt: float):
	if _sms_vuelta > 0.0:
		_sms_vuelta -= dt
		if _sms_vuelta <= 0.0:
			d.bandeja.llegar("mama_sabado_no")
	match d.paso:
		"nota":
			if _leyo:
				_leyo = false
				avanzar_paso()
		"sms":
			if _t >= 6.0 and d.bandeja.estado("mama_sabado") == "":
				_hora("19:45")
				d.bandeja.llegar("mama_sabado")
			elif d.bandeja.estado("mama_sabado") == "leido" and _t > 8.0:
				avanzar_paso()
		"familia":
			if _despacho > 0.0:
				_despacho -= dt
				j.playa.carga(1.0 - maxf(_despacho, 0.0) / 5.0)
				if _despacho <= 0.0:
					_familia_sigue()
			elif not _se_va and d.tiempo_paso > TOPES.familia[1] - 22.0 and d.elenco.estado == "espera":
				# No salió nadie: se cansan de esperar y siguen viaje.
				_familia_sigue()
			if not _se_va and d.elenco.estado == "espera":
				_hora("20:40")
			if _se_va and d.elenco.estado in ["sale", ""]:
				avanzar_paso()
		"calla":
			if _calla_t > 0.0:
				_calla_t -= dt
				if _calla_t <= 0.0:
					# Las 21:10: Chiquito se calla de golpe.
					_hora("21:10")
					_ladra = ""
					j.perro.atado(Rutinas.IRMA_ATADERO)
					j.sonido.campo.silencio(8.0, "")


## El reloj del turno salta a la hora del guion. Nunca retrocede ni pasa del tope del tramo.
func _hora(hora: String):
	if Tramos.reloj(hora) > int(d.h.minutos) and Tramos.reloj(hora) < Tramos.reloj(Tramos.rasgo(d.fase, "hasta")):
		d.h.fijar_hora(hora)


func _apagon(dt: float):
	# Si venció el diálogo, Julián cruza igual, sin elegir una respuesta por Nico.
	if d.paso == "fijo" and d.llamadas.linea_atendida == "fijo":
		_colgar()
		return
	if _grita and d.paso == "irma" and _t >= .8:
		_grita = false
		_voz(Rutinas.IRMA, Copy.t("sabado.irma_apagon"), 7.0)
	if d.paso == "fijo" and _cruza_t < 0.0 and _t > 1.0 and d.llamadas.sonando == "" and j.ui.modo == "":
		# Todavía no sonó en esta partida (un salto la cortó): suena.
		if d.llamadas.estado("fijo_sabado") == "":
			d.llamadas.llamar("fijo_sabado")
	if d.paso == "fijo" and _cruza_t > 0.0:
		_cruza_t -= dt
		if _cruza_t <= 0.0:
			d.datos.sab_fijo = d.datos.get("sab_fijo", "no_atendio")
			d.objetivo("cruza", false)
	if d.paso != "cruza":
		return
	if _foco_cruza:
		# La linterna cruza la ruta hacia la puerta. No es una luz nueva: es la de Julián.
		var avance := clampf((_t - 2.4) / 9.0, 0.0, 1.0)
		var desde := BANQUINA_JULIAN + Vector3(1.6, 1.1, 2.0)
		var donde: Vector3 = desde.lerp(Vector3(0, 1.1, -9.0), avance)
		var mira: Vector3 = Vector3(sin(_t * 1.3) * 2.4, .6, -3.0)
		p.soltar_foco(Transform3D(Basis.looking_at((mira - donde).normalized()), donde))
	if _fundido > 0.0:
		_fundido -= dt
		if _fundido <= 0.0:
			d.ir("sab_estacion")
			j.direccion.fundir(0.0, .3)
	elif _t >= 9.0 and _fundido < 0.0:
		_a_la_estacion()


func _familia_sigue():
	_se_va = true
	_despacho = -1.0
	d.elenco.despedir()


## Medio segundo de negro y Nico ya está detrás del mostrador: Julián golpea el vidrio.
func _a_la_estacion():
	if _fundido >= 0.0:
		return
	_fundido = .25
	j.direccion.fundir(1.0, .2)


func _guino():
	if not d.activo or d.fase != "sab_apagon":
		return
	# Queda a oscuras. Se prende una linterna.
	_t = 0.0
	_foco_cruza = true
	j.sonido.play_fx("linterna_clic", BANQUINA_JULIAN + Vector3(1.6, 1.1, 2.0))
	if j.get("musica"):
		j.musica.persecucion("recorre")


func _tiron(_n: int, arranco: bool):
	# «Lo arrancaron.»: la tensión sube después de que lo dice.
	if d.activo and d.fase == "sab_apagon" and not arranco and j.get("musica"):
		j.musica.tension(.5, 2.0)


func resolver():
	if d.fase == "sab_turno" and d.paso == "tito":
		super()
		# Lo de las gomas lo dice igual, yéndose.
		_tito_se_va(true)
		return
	if d.fase == "sab_apagon" and d.paso == "cruza":
		_a_la_estacion()
		if j.direccion.instantaneo() or j.prueba:
			_fundido = -1.0
			d.ir("sab_estacion")
		return
	super()


## El paso que sigue. En las arenas lo pide la persecución; en el final, finales.gd.
func avanzar_paso():
	if d.fase in ARENAS:
		if d.paso == "captura":
			fin.a_la_eleccion()
		elif not p.activa:
			_entrar_arena(ARENAS.find(d.fase))
		elif d.fase == "sab_deposito" and not d.datos.get("sab_revelada", false):
			# Un salto: la revelación se da por oída.
			d.datos.sab_revelada = true
			p.forzar("arena")
		else:
			p.forzar("captura" if d.fase == "sab_tajamar" else "arena")
		return
	if d.fase == "sab_final":
		fin.saltar_paso()
		return
	super()


# --- Lo que se piensa y lo que se ofrece ------------------------------------------


func pista() -> String:
	if d.fase in ["sab_turno", "sab_apagon"]:
		match d.paso:
			"tito":
				return Copy.t("sabado.objetivo.tito")
			"nota":
				return Copy.t("sabado.objetivo.nota")
			"sms":
				return Copy.t("sabado.objetivo.sms")
			"familia":
				if _despacho > 0.0:
					return Copy.t("martes.obj.cargando")
				if _se_va:
					return Copy.t("sabado.objetivo.calla")
				return Copy.t("sabado.objetivo.familia") if d.elenco.listo() else Copy.t("martes.obj.llega_anibal")
			"calla":
				return Copy.t("sabado.objetivo.calla")
			"apagon":
				return Copy.t("sabado.objetivo.apagon")
			"irma":
				return Copy.t("sabado.objetivo.irma")
			"generador":
				return Copy.t("sabado.objetivo.generador")
			"fijo":
				return Copy.t("sabado.objetivo.fijo")
		return Copy.t("sabado.objetivo.cruza")
	return _pensamiento()


func indicacion() -> String:
	if d.fase in ["sab_turno", "sab_apagon"]:
		match d.paso:
			"tito":
				return Copy.t("sabado.objetivo.tito_detalle")
			"nota":
				return Copy.t("sabado.objetivo.nota_detalle")
			"sms":
				return Copy.t("sabado.objetivo.sms_detalle")
			"familia":
				return Copy.t("sabado.objetivo.familia_detalle") if _despacho < 0.0 and d.elenco.listo() else pista()
			"calla":
				return Copy.t("sabado.objetivo.calla_detalle")
			"apagon":
				return Copy.t("sabado.objetivo.apagon_detalle")
			"irma":
				return Copy.t("sabado.objetivo.irma_detalle")
			"generador":
				return Copy.t("sabado.objetivo.generador_detalle")
			"fijo":
				return Copy.t("sabado.objetivo.fijo_detalle")
		return Copy.t("sabado.objetivo.cruza_detalle")
	return _pensamiento()


## Lo que pensaría Nico ahí. En las arenas no va a la pantalla salvo como empujón (ver _empujar).
func _pensamiento() -> String:
	if d.datos.get("sab_revelada", false) or d.fase in ["sab_sendero", "sab_tajamar", "sab_final"]:
		return Copy.t("sabado.nico_despues")
	if d.fase == "sab_deposito":
		return Copy.t("sabado.nico_tranquera") if p.en_patio() else Copy.t("sabado.nico_luz_puerta")
	return Copy.t("sabado.nico_gancho")


func texto(id: String) -> String:
	match id:
		"sab_nota":
			return Copy.t("sabado.accion.nota")
		TITO:
			return Copy.t("accion.hablar") if _tito == "espera" else ""
		"cliente", "surtidor2":
			if d.fase == "sab_turno" and d.paso == "familia" and d.elenco.estado == "espera" and _despacho < 0.0:
				return Copy.t("sabado.accion.despachar")
		"fijo":
			if d.fase == "sab_apagon" and d.llamadas.sonando_en() == "fijo":
				return Copy.t("sabado.accion.fijo")
	return ""


func accion(id: String) -> bool:
	match id:
		"sab_nota":
			var extra := ""
			if d.datos.get("volante", "") == "pegado":
				extra = "\n" + Copy.t("sabado.nota_sergio_volante") + "\n"
			j.sonido.play_fx("papel", NOTA)
			j.ver("sab_nota", "", Copy.t("sabado.nota_sergio", {"volante": extra}))
			d.datos.sab_nota = true
			_leyo = d.paso == "nota"
			return true
		TITO:
			if _tito != "espera":
				return _tito != ""
			fin.hablar("tito", TITO, Copy.t("tito.nombre"), Copy.t("sabado.tito_gomas"), [Copy.t("sabado.nico_calla")])
			return true
		"cliente", "surtidor2":
			if texto(id) == "":
				return d.fase == "sab_turno" and d.paso == "familia" and not _se_va
			j.playa.carga(0.0, true)
			j.sonido.play_fx("surtidor", j.playa.POS_DOS + Vector3(-1.6, 1.0, .6))
			_despacho = 5.0
			return true
		"fijo":
			if d.fase == "sab_apagon" and d.llamadas.sonando_en() == "fijo":
				d.llamadas.atender("fijo")
				return true
	return false


func responder(nodo: String, i: int) -> bool:
	match nodo:
		"tito":
			fin.hablar(
				"tito_debes", TITO, Copy.t("tito.nombre"), Copy.t("sabado.tito_debes"), [Copy.t("sabado.nico_calla")]
			)
		"tito_debes":
			if d.fase == "sab_turno" and d.paso == "tito":
				avanzar_paso()
			_tito_se_va(false)
		"sms:mama_sabado":
			# No puntúa. Ella ya está en la terminal.
			d.datos.sab_madre = "no"
			_sms_vuelta = SMS_VUELTA
		"llamada:fijo_sabado":
			if i < 0:
				d.datos.sab_fijo = "no_atendio"
				if d.fase == "sab_apagon" and d.paso == "fijo":
					d.objetivo("cruza", false)
			else:
				_fijo("fijo", Copy.t("sabado.fijo_julian"), [Copy.t("sabado.nico_calla")])
		"fijo":
			_fijo(
				"fijo_dos",
				Copy.t("sabado.fijo_julian_dos"),
				[Copy.t("sabado.fijo_op_no_se"), Copy.t("sabado.fijo_op_andate"), Copy.t("sabado.fijo_op_colgar")]
			)
		"fijo_dos":
			d.datos.sab_fijo = ["no_se", "andate", "colgo"][clampi(i, 0, 2)]
			if i == 0:
				_fijo("fijo_fin", Copy.t("sabado.fijo_resp_no_se"), [Copy.t("sabado.nico_calla")])
			elif i == 1:
				_fijo("fijo_fin", Copy.t("sabado.fijo_resp_andate"), [Copy.t("sabado.nico_calla")])
			else:
				_colgar()
		"fijo_fin":
			_colgar()
		"llamar:julian":
			# Si lo llama, el teléfono de Julián suena donde esté: lo delata a él.
			if not p.activa or not p.julian_presente():
				return false
			d.datos.sab_llamo_julian = true
			p.sonar_telefono()
			j.hud.rotular("celular", p.julian_pie())
			return true
		_:
			if fin.responder(nodo, i):
				return true
			return super(nodo, i)
	return true


## Julián por el fijo: la caja de diálogo no encuadra a nadie, y su voz sale igual.
func _fijo(nodo: String, linea: String, opciones: Array):
	fin.hablar(nodo, "telefono", Copy.t("sabado.fijo_nombre"), linea, opciones)
	j.ui.set("_voz", fin.ACTOR)


func _colgar():
	d.llamadas.colgar()
	if d.fase == "sab_apagon" and d.paso == "fijo":
		d.objetivo("cruza", false)


func _tito_se_va(sin_charla: bool):
	if _tito != "espera":
		return
	_tito = "se_va"
	j.gente.mirar(TITO, null)
	j.gente.andar(TITO, TITO_SE_VA, 1.3, PI)
	j.gente._actores[TITO].area.collision_layer = 0
	# Lo de las gomas lo dice igual, de espaldas, si nadie se acercó a preguntarle.
	_voz(TITO, Copy.t("sabado.tito_gomas") if sin_charla else Copy.t("sabado.tito_lunes"), 7.0 if sin_charla else 3.0)


## Una línea dicha al pasar, sin abrir una charla: el renglón de abajo y la voz de quien la dice.
func _voz(id: String, linea: String, segundos: float):
	d.habladas += 1
	j.hud.aviso("")
	j.hud.aviso(linea, segundos, 2)
	j.sonido.voz(j.historia.VOCES.get(id, id))
	j.gente.murmurar(id, linea)


func celular() -> bool:
	return false


func notas() -> Array:
	# La hoja del sábado no tiene nada escrito.
	return []


# --- Las arenas: lo que el día le pone a la persecución ---------------------------


func _arena(i: int):
	if not d.activo or d.dia != 4:
		return
	# Sin objetivo en pantalla.
	j.hud.aviso("")
	_sin_avanzar = 0.0
	_armario = 0
	if is_instance_valid(_zona_tranquera):
		# En el depósito el alambre lo trabaja la persecución: la zona del fondo no ofrece otra cosa.
		_zona_tranquera.collision_layer = 0 if i == 1 else 2
	if i == 1:
		# Julián los abre uno por uno: empiezan cerrados.
		for n in ARMARIOS.size():
			if j.local.armarios[n].abierto:
				j.local.abrir_armario(n, false, false)
	if i == 2:
		j.fondo.tranquera(true)
	_salir_claro()
	if i == 3:
		# Del otro lado de la cadena, de espaldas. El haz de Julián pasa por ahí y sigue.
		j.culpa.aparecer("pasarela_espaldas", PASARELA_CAMILA, PASARELA_MIRA)
	elif j.culpa.activa() == "pasarela_espaldas":
		j.culpa.desaparecer("pasarela_espaldas")


func _vidrio_roto():
	if not d.activo or d.dia != 4:
		return
	j.utileria.vidrio_bajo(true, false)
	d.datos.sab_vidrio = true
	# Es lo único que se oye del pueblo, hasta la captura.
	_ladra = "estacion"
	_ladra_t = 1.2


func _revelacion():
	if not d.activo or d.dia != 4:
		return
	j.cosas_nico.revelar(true)
	if d.fase == "sab_deposito" and d.paso == "puerta":
		d.objetivo("revelacion", false)
		j.hud.aviso("")


func _captura():
	_ladra = ""
	j.perro.atado(Rutinas.IRMA_ATADERO)
	_salir_claro()


func _salir_claro():
	if _en_claro:
		_en_claro = false
		j.culpa.desaparecer("claro_espaldas")


## Un paso de persecución visto desde el día: la llave, los armarios, la tranquerita, el claro y los
## pensamientos de empujón.
func _arena_dia(dt: float):
	if d.paso == "captura":
		fin.dia(dt)
		return
	if not p.activa:
		# Nadie la arrancó (se limpió por fuera): vuelve a la entrada de la arena.
		_entrar_arena(ARENAS.find(d.fase))
		return
	match p.arena:
		0:
			# La cerradura del depósito pide la llave del gancho.
			if p.trabando() and j.utileria.llave != "nico":
				p.soltar_tranca()
				_pensar("gancho", Copy.t("sabado.nico_gancho"))
		1:
			_deposito()
		2:
			_claro()
	if p.trabando():
		_sin_avanzar = 0.0
		return
	_sin_avanzar += dt
	if _sin_avanzar >= EMPUJON:
		_sin_avanzar = 0.0
		_empujar()


func _deposito():
	var t: float = p.t_arena
	# Mientras la linterna de Julián se ve por debajo de la puerta de servicio.
	if p._rendija.visible and not p.en_patio() and j.inquietud.a_la_vista(p._rendija.global_position, 8.0, .6):
		_pensar("luz_puerta", Copy.t("sabado.nico_luz_puerta"), true)
	while _armario < ARMARIOS.size() and t >= ARMARIOS[_armario]:
		if not j.local.armarios[_armario].abierto:
			j.sonido.play_fx("chapa", j.local.armarios[_armario].area.global_position)
			j.local.abrir_armario(_armario, true)
		_armario += 1
	if d.paso == "revelacion" and (p.grito_dicho() or p.en_patio()):
		d.objetivo("salida", false)
		j.hud.aviso("")
	if p.alambre_cedio() and not j.fondo.tranquera_abierta():
		j.fondo.tranquera(true)


## Camila en el claro: de espaldas, mirando la tierra, sólo mientras Nico anda del otro lado del tala.
func _claro():
	var n: Vector3 = j.nico.position
	var adentro: bool = absf(n.x - Fondo.TALA_CAIDO.x) < 6.0 and n.z > (CLARO_SALE if _en_claro else CLARO_ENTRA)
	if adentro == _en_claro:
		return
	if adentro:
		_en_claro = j.culpa.aparecer("claro_espaldas", CLARO_CAMILA, Fondo.TIERRA)
	else:
		_salir_claro()


## A los 60 s sin avanzar. Después de la revelación hay uno solo, y no se repite.
func _empujar():
	if d.datos.get("sab_revelada", false):
		_pensar("despues", Copy.t("sabado.nico_despues"), true)
		return
	match p.arena:
		0:
			if j.utileria.llave != "nico":
				_pensar("gancho", Copy.t("sabado.nico_gancho"))
		1:
			if p.en_patio():
				_pensar("tranquera", Copy.t("sabado.nico_tranquera"))


func _pensar(id: String, linea: String, una_vez := false):
	if una_vez and _empujones.has(id):
		return
	if j.hud.tiempo > .3 or j.ui.modo != "":
		return
	_empujones[id] = true
	d.habladas += 1
	j.hud.aviso(linea, 4.0)


# --- Saltos y limpieza ----------------------------------------------------------


func saltar(id: String, hasta: String, banderas: Dictionary):
	super(id, hasta, banderas)
	if id == "":
		return
	var orden := _orden(id)
	d.datos.sab_llego = true
	var apagon: bool = orden >= _orden("sab_apagon") and not (id == "sab_apagon" and hasta == "apagon")
	# Con la clave como la escribe cosas_nico.gd: el volcado de un salto es igual al de la partida jugada.
	d.datos["nico_mochila"] = "armario" if (orden > 0 or hasta != "tito") else "hombro"
	if id == "sab_turno" and hasta == "tito":
		d.datos.erase("sab_llego")
	if apagon:
		d.datos.corriente = "apagon"
	if orden >= _orden("sab_estacion"):
		d.datos.sab_fijo = "no_atendio"
		d.datos.sab_arena = clampi(orden - _orden("sab_estacion"), 0, ARENAS.size() - 1)
	if orden > _orden("sab_estacion"):
		d.datos.sab_vidrio = true
	if orden > _orden("sab_deposito"):
		d.datos.sab_revelada = true
		d.datos["nico_revelado"] = true
		d.datos["fondo_tranquera"] = true
	if id == "sab_final" and hasta in ["entrega", "huida"]:
		d.datos.sab_final = hasta


func limpiar():
	_ver_nota(false)
	_ladra = ""
	_sacar_tito()
	_salir_claro()
	_empujones = {}
	_sms_vuelta = -1.0
	if is_instance_valid(_zona_tranquera):
		_zona_tranquera.collision_layer = 2
	if j.clima:
		j.clima.destellos(false)
	if p and p.foco_suelto():
		p.recoger_foco()
	if fin:
		fin.limpiar()
