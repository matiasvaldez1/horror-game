extends "res://dia.gd"
## Martes 14. Sergio recibe a Nico, atienden a Aníbal y el resto del turno queda a cargo de Nico.
const Entrada = preload("res://desvio_entrada.gd")
const Cierre = preload("res://dia_martes_datos.gd")
const PASOS := {
	"mar_surtidor": [["llegada", "sergio", ""], ["cargar", "surtidor2", ""]],
	"mar_caja": [["cobrar", "caja", ""]],
	"mar_tormenta": [["sergio_se_va", "sergio", ""]],
	"mar_ventanilla": [["madre", "", "madre"]],
	"mar_fijo": [["suena", "fijo", ""], ["cerrar", "caja", ""]],
}
const TOPES := {
	# La pista se amplía igual, pero explorar no saluda a Sergio, despacha, cobra ni cierra por Nico.
	"llegada": [25.0, INF],
	"cargar": [25.0, INF],
	"cobrar": [25.0, INF],
	"sergio_se_va": [15.0, 75.0],
	"madre": [30.0, 90.0],
	"suena": [25.0, 100.0],
	"cerrar": [25.0, INF],
}
const ANIBAL := "vec_anibal"
const CARGA := 20.0
const RITMO := 4.0
const VENTA := 2000
const BILLETE := 5000
const FIJO_SUENA := 20.0
const FIJO_INSISTE := 25.0
const MADRE_LLAMA := 18.0
const MADRE_SMS := 9.0
const MADRE_CONTESTA := 14.0
const FIJO_SILENCIO := 9.0

var casa := Entrada.new()
## "" | "relato" | "plano": lo que está en pantalla de la apertura.
var _apertura := ""
var _abrir := false
var _retoma := false
## Lo que ya pasó en este paso (se vacía al entrar a otro).
var _hecho := {}
var _pesos := 0.0
var _suena_pico: AudioStreamPlayer3D
var _fin := -1.0
var _marca := -1.0
var _fijo_veces := 0
var _resp := -1.0
var _montada := false


func pasos() -> Dictionary:
	return PASOS


func topes() -> Dictionary:
	return {} if _quieto() else TOPES


## Sin puesta: el día no monta nada ni dice nada. Lo pide quien usa la campaña de telón de fondo.
func _quieto() -> bool:
	return not d.get_meta(&"puesta", true)


func montar(juego, director):
	super(juego, director)
	casa.montar(j)
	# Aníbal, el verdulero: boina no, camisa de trabajo y bombacha. Oculto hasta que llega con la chata.
	if not j.gente._actores.has(ANIBAL):
		j.gente.vecino(j.g, ANIBAL, Copy.t("martes.nombre.anibal"), .99, "#b98463", "#6f685e", "#7d6a45", "#4a4436")
		j.gente.ocultar(ANIBAL)
	# La camioneta se arma durante la carga.
	var auto: Node3D = d.elenco._auto_de("feria")
	if d.elenco.auto_actual != auto:
		auto.hide()
		auto.get_node("Casco").collision_layer = 0
		auto.position = j.playa.POS_RUTA
	j.cosas_nico.mochila_tocada.connect(_mochila_tocada, CONNECT_DEFERRED)
	j.cosas_nico.subio.connect(_subio)


func _hoy() -> bool:
	return d.activo and d.dia == 0 and d.final == "" and not _quieto()


# --- Entrar a un tramo y a un paso ------------------------------------------


func fase(id: String, retoma: bool):
	if _quieto():
		_desmontar()
		return
	_montada = true
	j.tareas.primer_turno(true)
	_retoma = retoma
	_abrir = id == "mar_surtidor" and not d.datos.get("mar_abrio", false) and not d.h.ensayo and not j.prueba
	if retoma:
		if j.tareas.en_tormenta:
			j.tareas.abrir_tormenta(false)
		_callar_pico()
		j.mostrador.cerrar_venta()
	if id in ["mar_ventanilla", "mar_fijo"]:
		j.tele.prender(false)
	_perro()


func paso(id: String):
	if _quieto():
		return
	var retoma := _retoma
	_retoma = false
	_hecho.clear()
	_fin = -1.0
	_marca = -1.0
	if id != "llegada":
		_abrir = false
	match id:
		"llegada":
			j.cosas_nico.mochila_en("hombro")
			_perro()
		"cargar":
			_pesos = 0.0
			j.playa.despacho(0.0, j.playa.PRECIO_SUPER, false)
			_traer_anibal(retoma)
		"cobrar":
			_traer_anibal(true)
			j.playa.despacho(CARGA, j.playa.PRECIO_SUPER, false)
			d.elenco.pasar_a_caja(retoma)
			if retoma:
				_pago()
		"sergio_se_va":
			if retoma:
				d.elenco.apartar_sergio(true)
			if _ya("sergio_fijo"):
				_despedir_a_sergio()
		"madre":
			if d.decision("madre") != "":
				_fin = 3.0
			elif d.llamadas.estado("madre_martes") != "":
				if d.bandeja.estado("mama_martes") == "":
					_madre_perdida()
				else:
					_fin = 22.0
		"suena":
			_fijo_veces = 0
			if d.llamadas.estado("fijo_martes") == "atendida":
				_fin = FIJO_SILENCIO
		"cerrar":
			_hora("23:30", retoma)
			j.tareas.abrir_cierre()


## El reloj salta a la hora del guion, sin retroceder ni pasar del tope del tramo. Al retomar no: la hora
## es la que traía la partida (o la del tramo, en un salto del panel).
func _hora(hora: String, retoma := false):
	if retoma:
		return
	var minutos: int = Tramos.reloj(hora)
	if minutos > int(d.h.minutos) and minutos < Tramos.reloj(Tramos.rasgo(d.fase, "hasta")):
		d.h.fijar_hora(hora)


## Chiquito no se despega de la mochila: de Nico si la lleva, de la puerta más cercana si está guardada.
func _perro():
	if j.cosas_nico.mochila_lugar() == "hombro":
		j.perro.pegado(j.nico)
	else:
		j.perro.pegado(j.cosas_nico.mochila)


func _traer_anibal(estacionado: bool):
	if d.elenco.interlocutor() != ANIBAL or not d.elenco.auto_actual:
		d.elenco.visitar({"quien": ANIBAL, "auto": "feria"}, estacionado)


func _hay(quien: String) -> bool:
	return d.elenco.auto_actual != null and d.elenco.interlocutor() == quien and d.elenco.listo()


# --- La apertura: el relato y el plano de la casa ---------------------------


## Pide la apertura (el relato y el plano) aunque sea un ensayo: para el recorrido y las pruebas.
func apertura():
	_abrir = true


func _abrir_paso() -> bool:
	if _apertura == "":
		_abrir = false
		_apertura = "relato"
		j.hud.aviso("")
		j.ui.relato(Copy.t("prologo.titulo"), Copy.t("prologo.relato_nico"))
		d.cartel = -1.0
	elif _apertura == "relato":
		_apertura = "plano"
		casa.empezar(j)
	return true


func esperar(dt: float):
	if _apertura != "plano" or j.ui.modo != "plano":
		return
	if casa.avanzar(dt):
		casa.cerrar()
		_apertura = ""
		d.datos.mar_abrio = true
		d.guardar()
		j.hud.actualizar_objetivo()


# --- Un cuadro ---------------------------------------------------------------


func avanzar(dt: float) -> bool:
	if _quieto():
		return super(dt)
	if _abrir or _apertura != "":
		return _abrir_paso()
	var en := [d.fase, d.paso]
	_respuesta_de_la_madre(dt)
	match d.paso:
		"cargar":
			_cargar(dt)
		"cobrar":
			_cobrar()
		"sergio_se_va":
			_sergio_se_va()
		"madre":
			_madre()
		"suena":
			_suena()
		"cerrar":
			if j.tareas.cierre.contar and not _hecho.has("contada"):
				_hecho.contada = true
				d.guardar()
	if en != [d.fase, d.paso] or not _hoy() or not _libre():
		return true
	if d.tiempo_paso >= TOPES[d.paso][1]:
		resolver()
		return true
	return false


func _libre() -> bool:
	return j.ui.modo == "" and j.lectura == ""


func _en_shop() -> bool:
	var p: Vector3 = j.nico.position
	return absf(p.x) < 5.0 and p.z > -4.0 and p.z < 5.0


func _sergio() -> bool:
	return j.gente._actores.sergio.raiz.visible


## Nico está con Sergio: adentro y a pocos pasos.
func _con_sergio(metros := 5.5) -> bool:
	return _libre() and _sergio() and _en_shop() and j.gente.posicion("sergio").distance_to(j.nico.position) < metros


func _cerca(quien: String, metros: float) -> bool:
	var a = j.gente._actores[quien]
	return a.raiz.visible and a.raiz.position.distance_to(j.nico.position) < metros


func _ya(nodo: String) -> bool:
	return d.datos.get("mar_dicho", {}).has(nodo)


func _nombre(actor: String) -> String:
	match actor:
		"sergio":
			return Copy.t("personas.nombre.sergio")
		ANIBAL:
			return Copy.t("martes.nombre.anibal")
		"mama":
			return Copy.t("movi.mama")
	return Copy.t("personas.nombre.nico")


## Una línea con su respuesta. Queda anotada: no se repite en la partida.
func _decir(nodo: String, actor: String, linea: String, opciones: Array, voz := ""):
	if not d.datos.has("mar_dicho"):
		d.datos.mar_dicho = {}
	d.datos.mar_dicho[nodo] = true
	d.habladas += 1
	var cuerpo: String = "" if actor in ["nico", "mama"] else actor
	d.h.hablar("d/" + nodo, _nombre(actor), linea, opciones, cuerpo)
	# La voz de quien no tiene cuerpo (el teléfono) o no tiene timbre propio (Aníbal).
	if voz != "":
		j.ui.set("_voz", voz)


## Una línea al paso, sin frenar el juego: lo que alguien dice de lejos o cuando el paso se demora.
func _al_paso(actor: String, texto_linea: String, voz := "", segundos := 5.0):
	d.habladas += 1
	j.hud.aviso(texto_linea, segundos)
	var timbre: String = voz if voz != "" else str(d.h.VOCES.get(actor, actor))
	j.sonido.voz(timbre)
	if j.gente._actores.has(actor) and j.gente._actores[actor].raiz.visible:
		j.gente.murmurar(actor, texto_linea)


func _dale() -> Array:
	return [Copy.t("martes.nico_dale")]


func _calla() -> Array:
	return [Copy.t("martes.nico_calla")]


func _listo():
	avanzar_paso()


func _saludar():
	_decir("sergio_inicio", "sergio", Copy.t("martes.sergio_inicio"), _dale())


func _cargar(dt: float):
	if not _hay(ANIBAL):
		return
	if not _ya("anibal_saluda") and _cerca(ANIBAL, 3.6):
		_pedido()
		return
	if not _hecho.has("cargando"):
		return
	_pesos = minf(CARGA, _pesos + RITMO * dt)
	j.playa.despacho(_pesos, j.playa.PRECIO_SUPER, _pesos < CARGA)
	if _pesos >= CARGA:
		_callar_pico()
		j.sonido.play_fx("clic", j.playa.POS_DOS + Vector3.UP)
		_listo()


func _pedido():
	_decir("anibal_saluda", ANIBAL, Copy.t("martes.anibal_saluda"), _dale(), "ruben")


func _callar_pico():
	if is_instance_valid(_suena_pico) and _suena_pico.playing:
		_suena_pico.stop()
	_suena_pico = null


func _pago():
	var m = j.mostrador
	m.abrir_venta(VENTA)
	m.pagar(BILLETE, true)
	_hecho.pago = true
	j.gente.gesto(ANIBAL, "pedir", m.billete.global_position)
	if _en_shop():
		_al_paso(ANIBAL, Copy.t("martes.anibal_paga"), "ruben")


func _cobrar():
	if not _hay(ANIBAL):
		return
	if not _hecho.has("pago"):
		_pago()
	var m = j.mostrador
	if not m.cobrado():
		return
	if _marca < 0.0:
		_marca = d.tiempo_paso
		j.gente.gesto(ANIBAL, "asentir")
		_al_paso(ANIBAL, Copy.t("martes.anibal_chau"), "ruben")
	if d.tiempo_paso - _marca >= 1.4:
		_fin_venta()


func _fin_venta():
	j.mostrador.cerrar_venta()
	d.elenco.despedir()
	_listo()


func _sergio_se_va():
	if not _hecho.has("sale"):
		# Dejá que el cliente pase antes de que Sergio encare la misma puerta.
		if d.tiempo_paso > 3.0 and _con_sergio(5.0):
			_despedida()
		return
	if not _sergio():
		if j.edificio.puertas.frente.abierta:
			j.accion_puerta("frente")
		_listo()


func _despedida():
	_decir("sergio_fijo", "sergio", Copy.t("martes.sergio_fijo"), _dale())


func _despedir_a_sergio():
	_hecho.sale = true
	j.tele.prender(false)
	j.celular.ensenar()
	j.celular.prender("sergio")
	j.celular.agendar("sergio")
	if _sergio():
		d.elenco._salir_sergio()


# --- 22:00 · La madre --------------------------------------------------------


func _madre():
	var t: float = d.tiempo_paso
	var ll = d.llamadas
	# Si venció la charla sin respuesta, no dejar la línea ocupada ni el ambiente atenuado.
	if ll.linea_atendida == "nokio" and _libre():
		ll.colgar()
		_madre_perdida()
	if not _hecho.has("llamo") and t >= MADRE_LLAMA:
		_hecho.llamo = true
		if ll.estado("madre_martes") == "" and ll.sonando == "" and not ll.llamar("madre_martes"):
			# Con el teléfono apagado no suena: queda el mensaje, que entra cuando lo prenda.
			_madre_perdida()
	if _hecho.has("sms") and t >= _marca:
		_hecho.erase("sms")
		_hora("22:04")
		d.bandeja.llegar("mama_martes")
		_fin = t + 22.0
	if _fin >= 0.0 and t >= _fin and _libre() and ll.sonando == "":
		_listo()


func _madre_perdida():
	d.datos.mar_madre = "perdida"
	_hecho.sms = true
	_marca = d.tiempo_paso + MADRE_SMS


func _corta_con_la_madre(valor: String):
	d.decidir("madre", valor)
	d.llamadas.colgar()
	_fin = d.tiempo_paso + 6.0


## Ella contesta el mensaje un rato después de que Nico manda el suyo, esté en el paso que esté.
func _respuesta_de_la_madre(dt: float):
	if not d.datos.has("mar_madre_resp"):
		return
	# Al retomar con la respuesta pendiente, entra enseguida.
	if _resp < 0.0:
		_resp = 3.0
	_resp -= dt
	if _resp > 0.0:
		return
	_resp = -1.0
	var id: String = d.datos.mar_madre_resp
	d.datos.erase("mar_madre_resp")
	d.bandeja.llegar(id)


# --- 22:50 · El fijo ---------------------------------------------------------


func _suena():
	var t: float = d.tiempo_paso
	var ll = d.llamadas
	if _hecho.has("respira"):
		if t - _marca >= 4.2 and _libre():
			_hecho.erase("respira")
			_decir("fijo_hola", "nico", Copy.t("martes.fijo_hola"), _calla(), "nico")
		return
	if _fin >= 0.0:
		if t >= _fin and _libre():
			_listo()
		return
	if ll.linea_atendida == "fijo" and _libre():
		# Venció una de las respuestas del fijo. La respiración y el corte normal ya se trataron arriba.
		_cortaron()
		return
	if ll.sonando != "" or ll.estado("fijo_martes") == "atendida":
		return
	var toca: float = _hecho.get("toca", FIJO_SUENA)
	if _fijo_veces < 2 and t >= toca and ll.llamar("fijo_martes", _fijo_veces > 0):
		_fijo_veces += 1


func _fijo_perdido():
	j.hud.aviso(Copy.t("martes.fijo_paro"), 3.5)
	if _fijo_veces < 2 and d.paso == "suena":
		_hecho.toca = d.tiempo_paso + FIJO_INSISTE
		return
	# No atendió ninguna de las dos: queda para el miércoles.
	d.datos.mar_fijo = "perdido"
	if d.paso == "suena":
		_fin = d.tiempo_paso + 5.0


func _cortaron():
	j.sonido.cuerpo("linea_muerta")
	j.hud.aviso(Copy.t("martes.fijo_corta"), 4.0, 2)
	d.llamadas.colgar()
	d.datos.mar_fijo = "atendio"
	d.sustos.anotar("fijo_corta", "real")
	# La música sube después de que pasó, nunca antes.
	if j.get("musica"):
		j.musica.tension(.25, 4.0)
	_fin = d.tiempo_paso + FIJO_SILENCIO
	d.guardar()


# --- 23:30 · El cierre -------------------------------------------------------


## Nico tocó la mochila guardada: a la hora de irse, se la cuelga.
func _mochila_tocada():
	if not _hoy() or d.paso != "cerrar" or j.cosas_nico.mochila_lugar() == "hombro":
		return
	j.hud.aviso("")
	j.cosas_nico.mochila_en("hombro")
	j.sonido.play_fx("bolsa", j.nico.position + Vector3.UP)
	_perro()
	d.guardar()


## Nico subió al auto con la lista de cierre completa.
func _subio():
	if not _hoy() or d.paso != "cerrar":
		return
	if j.cosas_nico.mochila_lugar() != "hombro":
		return
	_irse()


func _irse():
	j.utileria.luz("shop", false)
	if j.get("musica"):
		j.musica.tension(0.0, 6.0)
	d.cerrar_dia()


func resolver():
	if _quieto():
		super()
		return
	match d.paso:
		"cargar":
			_callar_pico()
			j.playa.despacho(CARGA, j.playa.PRECIO_SUPER, false)
		"cobrar":
			if j.mostrador.pago_en_caja:
				j.mostrador.cobrar_en_caja()
			_fin_venta()
			return
		"sergio_se_va":
			if not _hecho.has("sale"):
				_despedir_a_sergio()
		"madre":
			# Si no llegó a sonar, queda el mensaje. La decisión sigue abierta hasta el cierre.
			if d.decision("madre") == "" and d.bandeja.estado("mama_martes") == "" and d.activo:
				d.bandeja.llegar("mama_martes")
			avanzar_paso()
			return
		"suena":
			if d.llamadas.estado("fijo_martes") != "atendida":
				d.datos.mar_fijo = "perdido"
		"cerrar":
			_cerrar_solo()
	super()


func _cerrar_solo():
	j.tareas.dar_por_hechas(j.tareas.faltan_cierre())
	j.cosas_nico.mochila_en("hombro")
	if j.get("musica"):
		j.musica.tension(0.0, 6.0)


func pista() -> String:
	if _quieto():
		return super()
	match d.paso:
		"llegada":
			return Copy.t("martes.obj.llegada")
		"cargar":
			if _hecho.has("cargando"):
				return Copy.t("martes.obj.cargando")
			if not _hay(ANIBAL):
				return Copy.t("martes.obj.llega_anibal")
			return Copy.t("martes.obj.cargar") if _ya("anibal_saluda") else Copy.t("martes.obj.atender")
		"cobrar":
			if j.mostrador.cobrado():
				return Copy.t("martes.obj.cobrado")
			return Copy.t("martes.obj.cobrar") if _hecho.has("pago") else Copy.t("martes.obj.a_caja")
		"sergio_se_va":
			return Copy.t("martes.obj.sergio_se_va") if not _hecho.has("sale") else Copy.t("martes.obj.madre")
		"madre":
			if d.llamadas and d.llamadas.sonando == "madre_martes":
				return Copy.t("martes.obj.madre_suena")
			return Copy.t("martes.obj.madre")
		"suena":
			if d.llamadas and d.llamadas.sonando == "fijo_martes":
				return Copy.t("martes.obj.suena_fijo")
			return Copy.t("martes.obj.suena")
		"cerrar":
			return _objetivo_de_cierre(false)
	return ""


func indicacion() -> String:
	if _quieto():
		return super()
	match d.paso:
		"llegada":
			return Copy.t("martes.obj.llegada_detalle")
		"cargar":
			if _hay(ANIBAL) and not _hecho.has("cargando"):
				return Copy.t("martes.obj.cargar_detalle")
		"cobrar":
			if _hecho.has("pago") and not j.mostrador.cobrado():
				return Copy.t("martes.obj.cobrar_detalle")
		"cerrar":
			return _objetivo_de_cierre(true)
	return pista()


func _objetivo_de_cierre(detalle: bool) -> String:
	if not j.tareas.cierre.contar:
		return Copy.t("martes.obj.cerrar_detalle") if detalle else Copy.t("martes.obj.cerrar")
	if j.cosas_nico.mochila_lugar() != "hombro":
		return Copy.t("martes.obj.irse_detalle") if detalle else Copy.t("martes.obj.irse")
	return Copy.t("martes.obj.auto")


func texto(id: String) -> String:
	if _quieto():
		return super(id)
	if not _hoy():
		return ""
	if id == "sergio" and d.paso in ["llegada", "sergio_se_va"] and not _hecho.has("sale"):
		return Copy.t("accion.hablar")
	if d.paso == "cargar" and id in ["surtidor2", ANIBAL] and _hay(ANIBAL) and not _hecho.has("cargando"):
		return Copy.t("martes.accion.cargar") if _ya("anibal_saluda") else Copy.t("accion.hablar")
	if d.paso == "cobrar" and id in ["caja", "cajon", "billete", ANIBAL]:
		if j.mostrador.pago_en_caja and not j.mostrador.marcado:
			return Copy.t("martes.accion.cobrar")
	if id == "fijo" and d.llamadas.sonando_en() == "fijo":
		return Copy.t("martes.accion.atender_fijo")
	if id in ["caja", "cajon"] and d.paso == "cerrar" and not j.tareas.cierre.contar:
		return Copy.t("lista.cierre.accion_contar")
	if d.paso == "cerrar" and id == "mochila" and not j.cosas_nico.mochila_abierta():
		return Copy.t("martes.accion.mochila_llevar")
	return ""


func accion(id: String) -> bool:
	if _quieto():
		return super(id)
	if not _hoy():
		return false
	if id == "caja" and d.paso != "cobrar" and (d.paso != "cerrar" or j.tareas.cierre.contar):
		return true
	if id == "surtidor2" and d.paso != "cargar":
		return true
	if id == "fijo" and d.llamadas.sonando_en() == "fijo":
		d.llamadas.atender("fijo")
		return true
	match d.paso:
		"llegada":
			if id == "sergio":
				_saludar()
				return true
		"cargar":
			if id in ["surtidor2", ANIBAL]:
				if not _hay(ANIBAL) or _hecho.has("cargando"):
					return true
				if not _ya("anibal_saluda"):
					_pedido()
				else:
					_hecho.cargando = true
					_suena_pico = j.sonido.play_fx("surtidor", j.playa.POS_DOS + Vector3.UP)
				return true
		"cobrar":
			if id in ["caja", "cajon", "billete", ANIBAL]:
				if _hecho.has("pago"):
					j.mostrador.cobrar_en_caja()
				return true
		"sergio_se_va":
			if id == "sergio" and not _hecho.has("sale"):
				_despedida()
				return true
	return false


func responder(nodo: String, i: int) -> bool:
	if _quieto():
		return super(nodo, i)
	match nodo:
		"sergio_inicio":
			_listo()
		"anibal_saluda":
			d.guardar()
		"sergio_fijo":
			_despedir_a_sergio()
		"llamada:madre_martes":
			if i < 0:
				_madre_perdida()
			else:
				d.datos.mar_madre = "atendio"
				_decir(
					"mama_atiende", "mama", Copy.t("martes.mama_atiende"), [Copy.t("martes.nico_mama_bien")], "mariana"
				)
		"mama_atiende":
			_decir(
				"mama_pregunta",
				"mama",
				Copy.t("martes.mama_pregunta"),
				[Copy.t("martes.mama_op_medias"), Copy.t("martes.mama_op_mentira"), Copy.t("martes.mama_op_cortar")],
				"mariana"
			)
		"mama_pregunta":
			match i:
				0:
					_decir("mama_medias", "mama", Copy.t("martes.mama_resp_medias"), _calla(), "mariana")
				1:
					_decir(
						"mama_mentira",
						"mama",
						Copy.t("martes.mama_resp_mentira"),
						[Copy.t("martes.nico_mama_corta")],
						"mariana"
					)
				_:
					_decir("mama_cortar", "mama", Copy.t("martes.mama_resp_cortar"), _calla(), "mariana")
		"mama_medias":
			_corta_con_la_madre("medias")
		"mama_mentira":
			_corta_con_la_madre("mentira")
		"mama_cortar":
			_corta_con_la_madre("ignoro")
		"sms:mama_martes":
			d.decidir("madre", "medias" if i == 0 else "mentira")
			d.datos.mar_madre_resp = "mama_martes_medias" if i == 0 else "mama_martes_mentira"
			_resp = MADRE_CONTESTA
		"llamada:fijo_martes":
			if i < 0:
				_fijo_perdido()
			else:
				_decir("fijo_atiende", "nico", Copy.t("martes.fijo_atiende"), _calla(), "nico")
		"fijo_atiende":
			# Nadie contesta: se oye respirar.
			_hecho.respira = true
			_marca = d.tiempo_paso
			j.sonido.cuerpo("respiracion_telefono")
			j.hud.aviso(Copy.t("martes.fijo_silencio"), 4.0, 2)
		"fijo_hola":
			_cortaron()
		_:
			return super(nodo, i)
	return true


# --- Cierre, saltos y limpieza -----------------------------------------------


## Nico anota el cierre antes de quedarse solo.
func notas() -> Array:
	if _quieto() or (d.dia == 0 and Tramos.orden(d.fase) < Tramos.orden("mar_tormenta")):
		return []
	return [[Tramos.absoluto(0, Tramos.reloj("19:00")), Cierre.LIBRETA]]


## El pensamiento de cierre: una línea de cada grupo, según lo hecho.
func cierre() -> Array:
	if _quieto():
		return []
	var claves := []
	var madre: String = d.decision("madre")
	if madre == "medias":
		claves.append(Cierre.CIERRE.madre_medias)
	elif madre == "mentira":
		claves.append(Cierre.CIERRE.madre_mentira)
	else:
		claves.append(Cierre.CIERRE.madre_ignoro)
	# «Tengo tres mensajes sin abrir» es verdad cuando lo único cerrado son los de Cami: con otros sin
	# leer, Nico no dice un número que no es.
	if d.datos.get("nokio_prendido", false) and d.bandeja.sin_leer() == 0 and d.bandeja.cami_estado() == "cerrados":
		claves.append(Cierre.CIERRE.mensajes)
	if d.datos.get("mar_fijo", "") == "atendio":
		claves.append(Cierre.CIERRE.fijo)
	return claves


## Panel y pruebas: sólo llena «datos» con lo que el martes habría dejado hasta ese punto.
func saltar(id: String, hasta: String, banderas: Dictionary):
	super(id, hasta, banderas)
	if _quieto():
		return
	var datos: Dictionary = d.datos
	var tramos: Array = PASOS.keys()
	# Cuántos pasos del día quedaron atrás: todos, si el salto es a otro día.
	var hechos := 0
	var total := 0
	for tramo in tramos:
		for f in PASOS[tramo]:
			if tramo == id and f[0] == hasta:
				hechos = total
			total += 1
	if id == "" or not PASOS.has(id):
		hechos = total
	datos.mar_abrio = true
	datos.nico_mochila = "hombro"
	if hechos > _orden("sergio_se_va"):
		datos.nokio_prendido = true
		datos.nokio_prendio = str(banderas.get("nokio_prendio", "sergio"))
		datos.nokio_atajo = true
		datos.nokio_agenda = ["sergio"]
		if not datos.get("sms") is Dictionary:
			datos.sms = {}
		for sms in ["red_buscaron", "red_casilla", "mama_viernes10", "mama_domingo12", "mama_lunes13"]:
			datos.sms[sms] = "nuevo"
	if hechos > _orden("madre"):
		if not datos.get("llamadas") is Dictionary:
			datos.llamadas = {}
		var madre: String = datos.decisiones.get("madre", "ignoro")
		datos.llamadas.madre_martes = "perdida" if madre == "ignoro" else "atendida"
		datos.mar_madre = "perdida" if madre == "ignoro" else "atendio"
		if madre == "ignoro":
			datos.sms.mama_martes = "nuevo"
	if hechos > _orden("suena"):
		datos.llamadas.fijo_martes = "atendida"
		datos.mar_fijo = "atendio"
		if not datos.get("sustos") is Dictionary:
			datos.sustos = {}
		datos.sustos.fijo_corta = [0, Tramos.minutos("mar_fijo") + 2, "real"]


## La posición de un paso en el día, contando desde la llegada.
func _orden(paso_id: String) -> int:
	var n := 0
	for tramo in PASOS:
		for f in PASOS[tramo]:
			if f[0] == paso_id:
				return n
			n += 1
	return n


func limpiar():
	_desmontar()


## Saca la puesta del día, si la había: lo que el martes le pidió al mundo vuelve a ser de cada sistema.
func _desmontar():
	if not _montada:
		return
	_montada = false
	j.tareas.primer_turno(false)
	if _apertura == "plano":
		casa.cerrar()
	_apertura = ""
	_abrir = false
	_callar_pico()
	_resp = -1.0
	_hecho.clear()
	j.perro.pegado(null)
	j.mostrador.cerrar_venta()
	j.tele.prender(false)
	j.gente.ocultar(ANIBAL)
