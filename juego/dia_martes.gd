extends "res://dia.gd"
## Martes 14 · nada raro. La casa de los abuelos, Chiquito pegado a la mochila, doña Irma; Sergio enseña el
## armario, el surtidor, la caja y la ventanilla; la tormenta, el parpadeo y el mate; llama la madre
## (decisión «madre») y suena el fijo, que corta. Cierre con la lista, la mochila y el auto.
## Reglas del día:
##   · Un diálogo se abre sólo por algo que hizo quien juega (se acercó, usó, atendió). Lo que dispara el
##     reloj es un aviso al paso: quien no se mueve no queda trabado atrás de una pregunta.
##   · Cada paso tiene tres escalones: a los TOPES[paso][0] segundos la pista nombra el lugar, a los
##     EMPUJON el mundo empuja y a los TOPES[paso][1] se resuelve solo, con una pérdida chica.
##   · Lo que Sergio dice una vez no lo repite (datos.mar_dicho): al retomar, sólo lo que faltaba.
##   · Las pruebas de mundo usan los tramos del martes como momentos del día (pruebas/arnes.gd): piden el
##     día sin su puesta con la meta «puesta» en false sobre el director, y queda el esqueleto caminable.
##   · Sergio enseña desde la caja: mientras la tabla de tramos lo tiene ahí, la puesta del playón no lo
##     suelta. En la ventanilla (caja «nico») lo para este día y lo despide en su paso.
## Banderas propias en datos: mar_abrio, mar_dicho, mar_irma, mar_pasado, mar_parabrisas, mar_charla,
## mar_mate, mar_madre ("atendio" | "perdida"), mar_madre_resp, mar_fijo ("atendio" | "perdido").
const Entrada = preload("res://desvio_entrada.gd")
const Cierre = preload("res://dia_martes_datos.gd")
## [paso, zona que lo hace avanzar, decisión que se toma ahí]
const PASOS := {
	"mar_surtidor": [["llegada", "", ""], ["armario", "armario_nico", ""], ["cargar", "surtidor2", ""]],
	"mar_caja": [["cobrar", "caja", ""], ["vuelto", "cajon", ""], ["parabrisas", "", ""], ["numero", "", ""]],
	"mar_tormenta": [["lista", "lista", ""], ["parpadeo", "", ""], ["mate", "anafe", ""]],
	"mar_ventanilla": [["bandeja", "bandeja", ""], ["sergio_se_va", "", ""], ["madre", "", "madre"]],
	"mar_fijo": [["suena", "fijo", ""], ["cerrar", "lista_cierre", ""]],
}
## Segundos de cada paso: [la pista pasa a nombrar el lugar, el paso se resuelve solo].
const TOPES := {
	"llegada": [100.0, 240.0],
	"armario": [100.0, 420.0],
	"cargar": [100.0, 420.0],
	"cobrar": [100.0, 420.0],
	"vuelto": [100.0, 420.0],
	"parabrisas": [70.0, 170.0],
	"numero": [100.0, 420.0],
	"lista": [100.0, 420.0],
	"parpadeo": [30.0, 60.0],
	"mate": [100.0, 420.0],
	"bandeja": [100.0, 420.0],
	"sergio_se_va": [30.0, 60.0],
	"madre": [60.0, 140.0],
	"suena": [100.0, 205.0],
	"cerrar": [100.0, 420.0],
}
## A los tantos segundos el mundo empuja. Sólo en los pasos largos.
const EMPUJON := 240.0
const IRMA := "vec_peaton"
const ANIBAL := "vec_anibal"
const OSCAR := "don_oscar"
const CAMIONERO := "cliente"
## Doña Irma viene de la punta del playón hasta la vereda del shop, y se vuelve por donde cruzó.
const IRMA_CAMINO := [Vector3(-9.5, 0, -11.0), Vector3(-3.4, 0, -6.7)]
## Veinte de gasoil para la chata; lo que corre el visor por segundo con el gatillo apretado y dónde corta.
const CARGA := 20.0
const RITMO := 1.0
const CARGA_MAX := 24.0
const TOLERA := .45
## Aníbal paga los veinte con uno de cincuenta (centavos).
const VENTA := 2000
const BILLETE := 5000
## El camionero: dos atados de Derbi ($ 2,90) y una Cola-Coca grande ($ 3,80). Paga justo.
const PEDIDO := ["derbi", "derbi", "cola_coca"]
const PEDIDO_CENTAVOS := 960
const COLAS := ["cola_coca", "lata_cola"]
## Dónde se para Sergio para enseñar la ventanilla.
const SERGIO_VENTANILLA := Vector3(2.55, 0, -2.5)
const SERGIO_VUELVE := [Vector3(3.9, 0, 3.3), Vector3(2.6, 0, .6), Vector3(2.55, 0, -2.5)]
## El fijo: a los tantos segundos suena; si nadie atiende, vuelve a sonar una vez.
const FIJO_SUENA := 70.0
const FIJO_INSISTE := 90.0
## La madre llama a los tantos segundos de quedar solo; si no atiende, a los tantos entra el mensaje.
const MADRE_LLAMA := 60.0
const MADRE_SMS := 9.0
const MADRE_CONTESTA := 14.0
## Lo que se guarda el cierre para el pensamiento del día cuando se resuelve solo.
const CIERRE_MARGEN := 14.0
## El mate con Sergio mientras llueve: lo que dura desde que se prende el anafe, o desde que Nico ceba.
const MATE_PAVA := 130.0
const MATE_CEBADO := 35.0
## Con el Nokio recién prendido y cinco mensajes adentro, el día no empuja nada: un rato para mirarlos
## antes de que se venga la tormenta.
const NOKIO_RESPIRO := 30.0
## El silencio que queda después de que cortan, antes de la lista de cierre.
const FIJO_SILENCIO := 24.0
var casa := Entrada.new()
## "" | "relato" | "plano": lo que está en pantalla de la apertura.
var _apertura := ""
var _abrir := false
var _retoma := false
## Lo que ya pasó en este paso (se vacía al entrar a otro).
var _hecho := {}
var _empujado := false
var _zonas := {}
## "" | "viene" | "se_va"
var _irma := ""
## "colgado" | "afuera" | "cargando"
var _pico := "colgado"
var _pesos := 0.0
var _suena_pico: AudioStreamPlayer3D
## "" | "llega" | "espera" | "busca" | "cobrar"
var _pedido := ""
var _revisar := 0.0
var _vistos := {}
## Segundos del paso en que pasa lo que sigue (-1: nada pendiente).
var _fin := -1.0
var _marca := -1.0
var _ceb := 0
var _fijo_veces := 0
## Segundos que faltan para que la madre conteste el mensaje (-1: no hay nada corriendo).
var _resp := -1.0
var _renglones := 0
var _montada := false
## Lo que alguien dice justo cuando el paso termina: [quién, texto, voz]. Va después del objetivo nuevo.
var _luego_dice: Array = []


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
	# Los autos de hoy se arman acá, detrás de la carga, y no cuando entran al playón.
	for modelo in ["feria", "berlina", "camion"]:
		var auto: Node3D = d.elenco._auto_de(modelo)
		if d.elenco.auto_actual != auto:
			auto.hide()
			auto.get_node("Casco").collision_layer = 0
			auto.position = j.playa.POS_RUTA
	d.h.gestos["d/sergio_armario"] = "senalar"
	d.h.gestos_lugar["d/sergio_armario"] = j.local.armarios[2].boca + Vector3.UP
	d.h.gestos["d/sergio_luz"] = "senalar"
	d.h.gestos_lugar["d/sergio_luz"] = Vector3(8.4, 1.0, 9.0)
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
	_retoma = retoma
	_irma = ""
	_pedido = ""
	# La apertura es de la partida nueva: ni el ensayo del panel ni una prueba (que maneja el reloj) la ven,
	# salvo que la pidan con apertura().
	_abrir = id == "mar_surtidor" and not d.datos.get("mar_abrio", false) and not d.h.ensayo and not j.prueba
	if retoma:
		_soltar_pico()
		j.mostrador.cerrar_venta()
		if d.vida.rutinas.irma_ocupada:
			d.vida.rutinas.ocupar_irma(false)
	var orden := PASOS.keys().find(id)
	# La tele: el pronóstico con la tormenta, la programación mientras está Sergio y apagada cuando se va.
	match id:
		"mar_tormenta":
			j.tele.prender(true)
			j.tele.placa("pronostico")
		"mar_ventanilla":
			j.tele.placa("")
		"mar_fijo":
			j.tele.prender(false)
	# Lo que la tormenta dejó hecho sigue así el resto de la noche.
	if retoma and orden > PASOS.keys().find("mar_tormenta") and not j.tareas.en_tormenta:
		j.tareas.abrir_tormenta(true, false)
		j.tareas.dar_por_hechas(j.tareas.TORMENTA)
	_perro()


func paso(id: String):
	if _quieto():
		return
	var retoma := _retoma
	_retoma = false
	_hecho.clear()
	_empujado = false
	_fin = -1.0
	_marca = -1.0
	if id != "llegada":
		_abrir = false
	match id:
		"llegada":
			if not d.datos.has("nico_mochila") or (retoma and not d.datos.get("mar_abrio", false)):
				j.cosas_nico.mochila_en("hombro")
				_perro()
		"armario":
			# Al armario se llega con la mochila al hombro.
			if j.cosas_nico.mochila_lugar() != "hombro":
				j.cosas_nico.mochila_en("hombro")
				_perro()
		"cargar":
			_pico = "colgado"
			_pesos = 0.0
			j.playa.despacho(0.0, _precio(), false)
			_visita(ANIBAL, "feria", true, retoma)
		"cobrar":
			_visita(ANIBAL, "feria", true, true)
			_abrir_venta_de_anibal(retoma)
		"vuelto":
			_visita(ANIBAL, "feria", true, true)
			_venta_cobrada()
		"parabrisas":
			d.vidrio.limpiar()
		"numero":
			_hora("19:10", retoma)
		"lista":
			if not j.tareas.en_tormenta:
				j.tareas.abrir_tormenta()
			_renglones = 0
		"mate":
			_ceb = j.mate.cebadas
		"bandeja":
			_pedido = "llega"
			_vistos.clear()
			_visita(CAMIONERO, "camion", false, retoma, "nudillos")
			_sergio_a_la_ventanilla(retoma)
		"sergio_se_va":
			_hora("21:40", retoma)
			if retoma:
				_hecho.sale = true
		"madre":
			_hora("22:00", retoma)
		"suena":
			_fijo_veces = 0
		"cerrar":
			_hora("23:30", retoma)
			if not j.tareas.en_cierre:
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


## Trae a alguien con su auto si no está ya. Con «ya», estacionado y esperando.
func _visita(quien: String, auto: String, carga: bool, ya: bool, llama := "aplausos"):
	if d.elenco.interlocutor() == quien and d.elenco.auto_actual:
		return
	d.elenco.visitar({"quien": quien, "auto": auto, "carga": carga, "llama": llama}, ya)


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
		j.hud.aviso(d.meta(), 6.0)


# --- Un cuadro ---------------------------------------------------------------


func avanzar(dt: float) -> bool:
	if _quieto():
		return super(dt)
	if _abrir or _apertura != "":
		return _abrir_paso()
	if not _luego_dice.is_empty() and _libre():
		_al_paso(_luego_dice[0], _luego_dice[1], _luego_dice[2], 4.5)
		_luego_dice.clear()
	var en := [d.fase, d.paso]
	_respuesta_de_la_madre(dt)
	match d.paso:
		"llegada":
			_llegada()
		"armario":
			_armario()
		"cargar":
			_cargar(dt)
		"cobrar":
			_cobrar()
		"vuelto":
			_vuelto()
		"parabrisas":
			_parabrisas()
		"numero":
			_numero()
		"lista":
			_lista()
		"parpadeo":
			_parpadeo()
		"mate":
			_mate()
		"bandeja":
			_bandeja(dt)
		"sergio_se_va":
			_sergio_se_va()
		"madre":
			_madre()
		"suena":
			_suena()
		"cerrar":
			pass
	if en != [d.fase, d.paso] or not _hoy() or j.ui.modo != "":
		return true
	var t: float = d.tiempo_paso
	if not _empujado and TOPES[d.paso][1] > EMPUJON and t >= EMPUJON:
		_empujado = true
		_empujar()
	# El cierre se resuelve un poco antes: el pensamiento del día también entra en el tope.
	if t >= TOPES[d.paso][1] - (CIERRE_MARGEN if d.paso == "cerrar" else 0.0):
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
		IRMA:
			return Copy.t("fondo.irma.nombre")
		ANIBAL:
			return Copy.t("martes.nombre.anibal")
		OSCAR:
			return Copy.t("martes.nombre.oscar")
		CAMIONERO:
			return Copy.t("personas.nombre.camionero")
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


## Una línea al paso que va con el final del paso: se dice cuando ya entró el objetivo que sigue.
func _luego(actor: String, texto_linea: String, voz := ""):
	_luego_dice = [actor, texto_linea, voz]


func _dale() -> Array:
	return [Copy.t("martes.nico_dale")]


func _calla() -> Array:
	return [Copy.t("martes.nico_calla")]


func _listo():
	avanzar_paso()


# --- 18:00 · Llegada ---------------------------------------------------------


func _llegada():
	var t: float = d.tiempo_paso
	var rutinas = d.vida.rutinas
	if not _hecho.has("irma"):
		_hecho.irma = true
		if not _ya("irma_reconoce"):
			rutinas.ocupar_irma(true)
			j.gente.ubicar(IRMA, rutinas.IRMA_PLAYON, 1.0)
			j.gente.andar(IRMA, IRMA_CAMINO, 1.25, 1.35)
			j.gente.mirar(IRMA, j.nico.cam)
			_irma = "viene"
	if _irma == "viene":
		var metros: float = j.gente.posicion(IRMA).distance_to(j.nico.position)
		if not _hecho.has("llama") and t > 2.5 and not j.adentro:
			_hecho.llama = true
			_al_paso(IRMA, Copy.t("martes.irma_perro"))
		if _libre() and metros < 3.1 and not j.adentro and t > 2.0:
			_hablar_con_irma()
		elif t > 75.0 or (_en_shop() and t > 8.0):
			_irma_se_va()
	if _con_sergio(5.2) and not _ya("sergio_perro"):
		_decir("sergio_perro", "sergio", Copy.t("martes.sergio_perro"), _dale())
	elif _ya("sergio_perro") and _libre():
		_irma_se_va()
		_listo()


func _hablar_con_irma():
	j.gente.ubicar(IRMA, j.gente.posicion(IRMA), j.gente._actores[IRMA].raiz.rotation.y)
	j.gente.mirar(IRMA, j.nico.cam)
	_decir(
		"irma_reconoce",
		IRMA,
		Copy.t("martes.irma_reconoce"),
		[Copy.t("martes.irma_op_cortamos"), Copy.t("martes.irma_op_perro")]
	)


func _irma_se_va():
	if _irma != "viene":
		return
	_irma = "se_va"
	var rutinas = d.vida.rutinas
	var vuelta: Array = [IRMA_CAMINO[0]]
	var cruce: Array = rutinas.IRMA_CRUCE.duplicate()
	cruce.reverse()
	vuelta.append_array(cruce)
	vuelta.append(rutinas.IRMA_CASA)
	j.gente.mirar(IRMA, null)
	j.gente.andar(IRMA, vuelta, 1.1, 0.0)


## Doña Irma vuelve a su agenda cuando ya nadie la ve irse.
func _soltar_a_irma():
	if _irma != "se_va":
		return
	if not j.gente.en_camino(IRMA) or j.gente.posicion(IRMA).distance_to(j.nico.position) > 45.0:
		_irma = ""
		d.vida.rutinas.ocupar_irma(false)


# --- 18:10 · El armario ------------------------------------------------------


func _armario():
	_soltar_a_irma()
	if _con_sergio(6.0) and not _ya("sergio_armario"):
		_decir("sergio_armario", "sergio", Copy.t("martes.sergio_armario"), _dale())


func _guardar_mochila():
	j.local.abrir_armario(2, true)
	j.cosas_nico.mochila_en("armario")
	j.sonido.play_fx("bolsa", j.cosas_nico.mochila.global_position)
	_perro()
	_hecho.guardada = true
	d.guardar()
	if _sergio() and not _ya("sergio_mochila"):
		_decir("sergio_mochila", "sergio", Copy.t("martes.sergio_mochila"), [Copy.t("martes.nico_mochila")])
	else:
		_listo()


# --- 18:20 · El surtidor -----------------------------------------------------


func _cargar(dt: float):
	_soltar_a_irma()
	if _con_sergio(6.0) and not _ya("sergio_surtidor"):
		_decir("sergio_surtidor", "sergio", Copy.t("martes.sergio_surtidor"), _dale())
		return
	if _libre() and _hay(ANIBAL) and _cerca(ANIBAL, 3.6) and not _ya("anibal_saluda"):
		_decir("anibal_saluda", ANIBAL, Copy.t("martes.anibal_saluda"), _dale(), "ruben")
		return
	if _pico != "cargando":
		return
	_pesos = minf(_pesos + RITMO * dt, CARGA_MAX)
	j.playa.despacho(_pesos, _precio(), true)
	# Se le va el gatillo si se aleja, y la chata no carga más que eso.
	if _pesos >= CARGA_MAX or j.nico.position.distance_to(_zona_pos("surtidor2")) > 4.0:
		_soltar_gatillo()


## El precio por litro con que el visor hace la cuenta. El único surtidor que despacha en el mundo es el 2,
## que tiene cartel y precio de súper: mientras sea así, los litros salen con ese precio para que el visor
## cierre con lo que dice su propio cartel (Aníbal pide gasoil: queda anotado para quien toque el playón).
func _precio() -> float:
	return j.playa.PRECIO_SUPER


func _zona_pos(id: String) -> Vector3:
	var zona := _zona(id)
	return zona.global_position if zona else j.nico.position


func _usar_surtidor():
	var pos := _zona_pos("surtidor2")
	match _pico:
		"colgado":
			if _pesos >= CARGA - TOLERA:
				return
			_pico = "afuera"
			j.sonido.play_fx("clic", pos)
			j.playa.despacho(_pesos, _precio(), true)
		"afuera":
			if _pesos >= CARGA - TOLERA:
				_colgar()
			else:
				_pico = "cargando"
				_suena_pico = j.sonido.play_fx("surtidor", pos)
		"cargando":
			_soltar_gatillo()
	d.recordar = minf(d.recordar, 1.5)


func _soltar_gatillo():
	_pico = "afuera"
	_callar_pico()
	j.sonido.play_fx("clic", _zona_pos("surtidor2"))
	if _pesos > CARGA + TOLERA and not d.datos.get("mar_pasado", false):
		d.datos.mar_pasado = true
		j.hud.aviso(Copy.t("martes.nico_pasado"), 4.0)


func _callar_pico():
	if is_instance_valid(_suena_pico) and _suena_pico.playing:
		_suena_pico.stop()
	_suena_pico = null


func _soltar_pico():
	_callar_pico()
	_pico = "colgado"
	_pesos = 0.0


func _colgar():
	_pico = "colgado"
	_callar_pico()
	j.sonido.play_fx("clic", _zona_pos("surtidor2"))
	j.playa.despacho(_pesos, _precio(), false)
	_listo()


# --- 18:40 · La caja y el vuelto ---------------------------------------------


## Aníbal paga los veinte con uno de cincuenta. Si Nico está con él, se lo da en la mano; si no, queda
## en la bandeja de la ventanilla.
func _abrir_venta_de_anibal(retoma: bool):
	var m = j.mostrador
	if m.importe != VENTA or m.pago != BILLETE:
		m.abrir_venta(VENTA)
		m.pagar(BILLETE)
		_rotular_plata(m.billete, "50")
	if retoma or m.guardado or j.objetos.mano != null:
		return
	if _cerca(ANIBAL, 4.5):
		j.objetos.agarrar(m.billete)
		_luego(ANIBAL, Copy.t("martes.anibal_paga"), "ruben")


## La cifra del billete que dibuja el mostrador es siempre la misma: acá va la de esta venta.
func _rotular_plata(b: RigidBody3D, pesos: String):
	if b == null:
		return
	var nombre := Copy.t("objeto.billete", {"pesos": pesos})
	b.set_meta("nombre", nombre)
	b.set_meta("prompt", Copy.t("objeto.agarrar", {"cosa": nombre}))
	for n in b.get_children():
		if n is Label3D:
			n.text = pesos.get_slice(",", 0)


func _cobrar():
	var m = j.mostrador
	if _con_sergio(4.6) and not _ya("sergio_caja"):
		_decir("sergio_caja", "sergio", Copy.t("martes.sergio_caja"), _dale())
	elif m.marcado and m.guardado and _libre():
		_listo()


## La venta como queda al entrar al paso del vuelto: marcada, con el de cincuenta en el cajón.
func _venta_cobrada():
	var m = j.mostrador
	if m.importe != VENTA:
		m.abrir_venta(VENTA)
		m.pago = BILLETE
		m.vuelto = BILLETE - VENTA
	m.marcado = true
	if not m.guardado:
		if m.billete and m.billete.visible:
			m.guardar_plata(m.billete)
		m.guardado = true
	if not m.vuelto_sacado and not m.cajon_abierto:
		m.abrir_cajon()
	j.local.visor.text = m.pesos_texto(VENTA)
	j.gente._actores[ANIBAL].area.set_meta("prompt", Copy.t("martes.accion.dar_vuelto"))


func _vuelto():
	var m = j.mostrador
	if m.vuelto_sacado and _con_sergio(5.0) and not _ya("sergio_padre"):
		_decir("sergio_padre", "sergio", Copy.t("martes.sergio_padre"), _calla())
	elif m.vuelto_dado and _libre():
		_despedir_a_anibal(true)
		_listo()


func _dar_vuelto():
	var m = j.mostrador
	j.objetos.soltar(false)
	m.llevar(m.cambio)
	j.sonido.play_fx("papel", j.gente.cabeza_global(ANIBAL))


func _despedir_a_anibal(saluda: bool):
	var m = j.mostrador
	m.cerrar_venta()
	if m.cajon_abierto:
		m.cerrar_cajon()
	j.gente._actores[ANIBAL].area.set_meta(
		"prompt", Copy.t("personas.accion.hablar", {"nombre": Copy.t("martes.nombre.anibal")})
	)
	if saluda and _hay(ANIBAL):
		_luego(ANIBAL, Copy.t("martes.anibal_chau"), "ruben")
	if d.elenco.interlocutor() == ANIBAL:
		d.elenco.despedir()


# --- 18:55 · El parabrisas ---------------------------------------------------


func _parabrisas():
	if not _hecho.has("oscar"):
		# Don Oscar entra cuando la chata dejó el surtidor.
		if d.elenco.auto_actual == null:
			_hecho.oscar = true
			_visita(OSCAR, "berlina", true, false, "")
		return
	if not _hecho.has("pide") and _hay(OSCAR):
		_hecho.pide = true
		d.vidrio.preparar(d.elenco.auto_actual)
		_al_paso(OSCAR, Copy.t("martes.oscar_vidrio"), "diego", 6.0)
		d.recordar = minf(d.recordar, 8.0)
	elif _hecho.has("pide") and d.vidrio.listo and _libre():
		d.datos.mar_parabrisas = true
		_luego(OSCAR, Copy.t("martes.oscar_gracias"), "diego")
		d.vidrio.limpiar()
		d.elenco.despedir()
		_listo()


# --- 19:10 · El número -------------------------------------------------------


func _numero():
	if not _hecho.has("pidio"):
		if not _con_sergio(5.5):
			return
		_hecho.pidio = true
		if j.celular.prendido():
			_decir("sergio_numero", "sergio", Copy.t("martes.sergio_numero"), [Copy.t("martes.nico_numero")])
		else:
			_hecho.apagado = true
			_decir("sergio_celular", "sergio", Copy.t("martes.sergio_celular"), _calla())
			j.celular.ensenar()
		return
	if not j.celular.prendido() or not _libre():
		return
	# Lo prendió porque Sergio se lo pidió: queda dicho así, lo haya prendido él o el tope.
	if _hecho.has("apagado"):
		d.datos.nokio_prendio = "sergio"
	# Prendido: entran los mensajes de a uno. Cuando calla, Sergio lo dice.
	if not d.datos.get("sms_espera", []).is_empty():
		_marca = d.tiempo_paso
		return
	if _marca < 0.0:
		_marca = d.tiempo_paso
	if d.tiempo_paso - _marca < 1.8:
		return
	j.celular.agendar("sergio")
	if d.datos.get("nokio_prendio", "") == "sergio" and _con_sergio(7.0) and not _ya("sergio_celular_suena"):
		_decir("sergio_celular_suena", "sergio", Copy.t("martes.sergio_celular_suena"), _calla())
	elif _fin < 0.0:
		_fin = d.tiempo_paso + (NOKIO_RESPIRO if d.datos.get("nokio_prendio", "") == "sergio" else 0.0)
	elif d.tiempo_paso >= _fin:
		_listo()


# --- 19:45 · La tormenta -----------------------------------------------------


func _lista():
	var t: float = d.tiempo_paso
	if not _hecho.has("tele") and t > 4.0 and j.tele.a_la_vista() and j.tele.placa_puesta() == "pronostico":
		_hecho.tele = true
		j.hud.aviso(Copy.t("martes.tele_pronostico"), 5.0, 0)
	if j.tareas.tormenta_lista():
		if _libre():
			_listo()
		return
	# Lo que Nico no hace lo hace Sergio, rezongando: un renglón a los 240 s, otro a los 330.
	if _renglones < 2 and t >= EMPUJON + 90.0 * _renglones:
		_renglones += 1
		_sergio_hace_un_renglon()


func _sergio_hace_un_renglon():
	for id in j.tareas.TORMENTA:
		if not j.tareas.tormenta[id]:
			j.tareas.resolver(id)
			_al_paso("sergio", Copy.t("martes.empuja.lista"))
			return


func _parpadeo():
	var t: float = d.tiempo_paso
	if not _hecho.has("rayo") and t >= 1.0:
		_hecho.rayo = true
		j.clima.relampago(true)
	if not _hecho.has("luz") and t >= 1.7:
		_hecho.luz = true
		for lugar in ["shop", "deposito", "bano", "playon"]:
			j.corriente.parpadear(lugar, 2.0, "mar_parpadeo")
	if t < 4.5:
		return
	if _con_sergio(6.0) and not _ya("sergio_luz"):
		_decir("sergio_luz", "sergio", Copy.t("martes.sergio_luz"), _dale())
	elif _ya("sergio_se_queda") and _libre():
		_listo()


func _mate():
	var t: float = d.tiempo_paso
	if j.mate.anafe and not _hecho.has("anafe"):
		_hecho.anafe = true
		_marca = t
	if j.mate.cebadas != _ceb and not _hecho.has("cebo"):
		_hecho.cebo = true
		d.datos.mar_mate = true
		_fin = t + MATE_CEBADO
	if not _libre():
		return
	if (_fin >= 0.0 and t >= _fin) or (_hecho.has("anafe") and t - _marca >= MATE_PAVA):
		_listo()


func _charla_de_mate():
	var hechas: Dictionary = d.datos.get("mar_charla", {})
	var opciones := []
	_hecho.temas = []
	for tema in ["tajamar", "monte"]:
		if not hechas.has(tema):
			_hecho.temas.append(tema)
			opciones.append(Copy.t("martes.mate_op_tajamar") if tema == "tajamar" else Copy.t("martes.mate_op_monte"))
	opciones.append(Copy.t("martes.mate_op_nada"))
	_decir("mate_sergio", "sergio", Copy.t("martes.mate_sergio"), opciones)


# --- 21:15 · La ventanilla ---------------------------------------------------


## Sergio enseña la ventanilla parado al lado. La tabla de tramos ya no lo tiene en la caja: al entrar al
## tramo la puesta del playón lo mandó a la puerta, y acá se lo trae de vuelta. Al retomar entra desde el
## depósito un momento después.
func _sergio_a_la_ventanilla(retoma: bool):
	if _ya("sergio_fijo"):
		return
	if retoma:
		_hecho.vuelve = true
		return
	d.elenco._sergio_sale = false
	_hecho.puerta = true
	j.gente.andar("sergio", [Vector3(1.4, 0, -.9), SERGIO_VENTANILLA], 1.3, PI)
	j.gente.mirar("sergio", j.nico.cam)


func _bandeja(dt: float):
	var t: float = d.tiempo_paso
	if _hecho.has("vuelve") and t >= 1.5:
		_hecho.erase("vuelve")
		j.gente.ubicar("sergio", SERGIO_VUELVE[0], -PI / 2)
		j.gente.andar("sergio", SERGIO_VUELVE.slice(1), 1.3, PI)
		j.gente.mirar("sergio", j.nico.cam)
	# La puerta del frente, que la puesta del playón le abrió para irse, queda cerrada: de noche se atiende
	# por la ventanilla.
	if _hecho.has("puerta") and t > 1.0 and not j.edificio.puertas.frente.moviendo:
		_hecho.erase("puerta")
		if j.edificio.puertas.frente.abierta:
			j.accion_puerta("frente")
	if t > 3.0 and _con_sergio(6.0) and not j.gente.en_camino("sergio") and not _ya("sergio_ventanilla"):
		_decir("sergio_ventanilla", "sergio", Copy.t("martes.sergio_ventanilla"), _dale())
		return
	match _pedido:
		"llega":
			if _hay(CAMIONERO):
				_pedido = "espera"
		"espera":
			if _libre() and _en_shop() and j.nico.position.distance_to(j.mostrador.BANDEJA) < 2.6:
				_pedir()
		"busca":
			_revisar -= dt
			if _revisar <= 0.0:
				_revisar = .25
				_revisar_bandeja()
		"cobrar":
			if j.mostrador.cobrado() and _libre():
				_despedir_al_camionero(true)
				_listo()


func _pedir():
	if _pedido == "espera":
		_pedido = "busca"
		j.mostrador.abrir_venta(PEDIDO_CENTAVOS)
	if _ya("camionero_pide"):
		_al_paso(CAMIONERO, Copy.t("martes.camionero_pide"))
	else:
		_decir("camionero_pide", CAMIONERO, Copy.t("martes.camionero_pide"), _dale())


## Lo que hay en la bandeja durante el pedido: lo que pidió se queda, lo otro lo devuelve. Cuando está
## todo, se lo lleva y deja la plata justa.
func _revisar_bandeja():
	var m = j.mostrador
	var faltan: Array = PEDIDO.duplicate()
	var listos: Array = []
	for b in m.en_bandeja():
		if b.has_meta("plata") or not is_instance_valid(b):
			continue
		var marca := str(b.get_meta("marca", ""))
		var clave: String = "cola_coca" if marca in COLAS else marca
		# Tarda un momento en mirarlo antes de decir algo.
		_vistos[b] = _vistos.get(b, 0) + 1
		if _vistos[b] < 4:
			continue
		if clave in faltan:
			faltan.erase(clave)
			listos.append(b)
		elif _vistos[b] == 4:
			j.gente.gesto(CAMIONERO, "negar")
			_al_paso(CAMIONERO, Copy.t("martes.camionero_no"), "", 3.5)
			m.empujar(b)
	if not faltan.is_empty():
		return
	for b in listos:
		m.llevar(b)
	m.pagar(PEDIDO_CENTAVOS)
	_rotular_plata(m.billete, m.pesos_texto(PEDIDO_CENTAVOS))
	j.gente.gesto(CAMIONERO, "asentir")
	_al_paso(CAMIONERO, Copy.t("martes.camionero_paga"), "", 4.0)
	_pedido = "cobrar"
	d.recordar = minf(d.recordar, 6.0)


func _despedir_al_camionero(saluda: bool):
	var m = j.mostrador
	# Lo del pedido que quedó en la bandeja sin llevarse vuelve a su estante.
	for b in m.en_bandeja():
		if b.has_meta("mostrador") and not b.has_meta("plata"):
			m.rescatar(b)
	m.cerrar_venta()
	if m.cajon_abierto:
		m.cerrar_cajon()
	_pedido = ""
	if saluda and _hay(CAMIONERO):
		_luego(CAMIONERO, Copy.t("martes.camionero_chau"))
	if d.elenco.interlocutor() == CAMIONERO:
		d.elenco.despedir()


func _sergio_se_va():
	var t: float = d.tiempo_paso
	if not _hecho.has("sale"):
		if not _sergio():
			_hecho.sale = true
		elif _con_sergio(6.5) and not _ya("sergio_fijo"):
			_decir("sergio_fijo", "sergio", Copy.t("martes.sergio_fijo"), _dale())
		return
	if _marca < 0.0:
		_marca = t
	if (not _sergio() or t - _marca > 26.0) and _libre():
		if j.edificio.puertas.frente.abierta and not _sergio():
			j.accion_puerta("frente")
		_listo()


## Sergio se va por la puerta del frente, y apaga la tele al pasar.
func _despedir_a_sergio():
	_hecho.sale = true
	j.tele.prender(false)
	if _sergio():
		d.elenco._salir_sergio()


# --- 22:00 · La madre --------------------------------------------------------


func _madre():
	var t: float = d.tiempo_paso
	var ll = d.llamadas
	if not _hecho.has("llamo") and t >= MADRE_LLAMA:
		_hecho.llamo = true
		if ll.estado("madre_martes") == "" and ll.sonando == "" and not ll.llamar("madre_martes"):
			# Con el teléfono apagado no suena: queda el mensaje, que entra cuando lo prenda.
			_madre_perdida()
		d.recordar = minf(d.recordar, 1.0)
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
	if ll.sonando != "" or ll.estado("fijo_martes") == "atendida":
		return
	var toca: float = _hecho.get("toca", FIJO_SUENA)
	if _fijo_veces < 2 and t >= toca and ll.llamar("fijo_martes", _fijo_veces > 0):
		_fijo_veces += 1
		j.hud.aviso(Copy.t("martes.obj.suena_fijo"), 5.0)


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
	j.hud.aviso(d.meta(), 5.0)


## Nico subió al auto con la lista de cierre completa.
func _subio():
	if not _hoy() or d.paso != "cerrar":
		return
	if j.cosas_nico.mochila_lugar() != "hombro":
		j.hud.aviso(Copy.t("martes.casa_mochila"), 4.0, 2)
		return
	_irse()


func _irse():
	if j.get("musica"):
		j.musica.tension(0.0, 6.0)
	d.cerrar_dia()


# --- Los tres escalones ------------------------------------------------------


## A los 240 s el mundo empuja: alguien lo dice, o lo hace a medias.
func _empujar():
	match d.paso:
		"armario":
			if _sergio():
				j.gente.gesto("sergio", "senalar", j.local.armarios[2].boca + Vector3.UP)
			_al_paso("sergio", Copy.t("martes.empuja.armario"))
		"cargar":
			if _pico == "colgado" and _pesos < CARGA - TOLERA:
				_pico = "afuera"
				j.playa.despacho(_pesos, _precio(), true)
			_al_paso(ANIBAL, Copy.t("martes.empuja.cargar"), "ruben")
		"cobrar":
			_al_paso("sergio", Copy.t("martes.empuja.cobrar"))
		"vuelto":
			_al_paso("sergio", Copy.t("martes.empuja.vuelto"))
		"numero":
			_al_paso("sergio", Copy.t("martes.empuja.numero"))
		"mate":
			_al_paso("sergio", Copy.t("martes.empuja.mate"))
		"bandeja":
			_al_paso("sergio", Copy.t("martes.empuja.bandeja"))
		"cerrar":
			# Sergio tiene el número desde las siete y diez.
			d.bandeja.llegar("sergio_martes")


## El paso terminó por el tope: el mundo lo resuelve, con una pérdida chica, y sigue.
func resolver():
	if _quieto():
		super()
		return
	var m = j.mostrador
	match d.paso:
		"llegada":
			_irma_se_va()
		"armario":
			if j.cosas_nico.mochila_lugar() == "hombro":
				_luego("sergio", Copy.t("martes.resuelve.armario"))
		"cargar":
			_callar_pico()
			_pico = "colgado"
			_pesos = CARGA
			j.playa.despacho(CARGA, _precio(), false)
			_luego(ANIBAL, Copy.t("martes.resuelve.cargar"), "ruben")
		"cobrar":
			if not (m.marcado and m.guardado):
				if j.objetos.mano == m.billete:
					j.objetos.soltar(false)
				_luego("sergio", Copy.t("martes.resuelve.cobrar"))
			_venta_cobrada()
		"vuelto":
			if not m.vuelto_dado:
				if m.cambio and j.objetos.mano == m.cambio:
					j.objetos.soltar(false)
				if m.cambio and m.cambio.visible:
					m.llevar(m.cambio)
				_luego("sergio", Copy.t("martes.resuelve.vuelto"))
			_despedir_a_anibal(false)
		"parabrisas":
			if _hecho.has("pide"):
				_luego("sergio", Copy.t("martes.sergio_vidrio"))
			d.vidrio.limpiar()
			if d.elenco.interlocutor() == OSCAR:
				d.elenco.despedir()
		"numero":
			if not j.celular.prendido():
				j.celular.prender("sergio")
				_luego("nico", Copy.t("martes.resuelve.numero"), "nico")
			j.celular.agendar("sergio")
		"lista":
			for id in j.tareas.TORMENTA:
				if not j.tareas.tormenta[id]:
					j.tareas.resolver(id)
		"bandeja":
			if _pedido != "" and _sergio():
				_luego("sergio", Copy.t("martes.resuelve.bandeja"))
			_despedir_al_camionero(false)
		"sergio_se_va":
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
	var faltaba: bool = not j.tareas.cierre_listo()
	for id in j.tareas.faltan_cierre():
		j.tareas.resolver(id)
	if j.cosas_nico.mochila_lugar() != "hombro":
		j.cosas_nico.mochila_en("hombro")
	if faltaba:
		j.hud.aviso(Copy.t("martes.resuelve.cerrar"), 4.0, 2)
	if j.get("musica"):
		j.musica.tension(0.0, 6.0)


# --- Objetivos ---------------------------------------------------------------


func pista() -> String:
	if _quieto():
		return super()
	match d.paso:
		"llegada":
			return Copy.t("martes.obj.llegada")
		"armario":
			return Copy.t("martes.obj.armario")
		"cargar":
			if _pico == "cargando" or (_pico == "afuera" and _pesos < CARGA - TOLERA):
				return Copy.t("martes.obj.gatillo")
			return Copy.t("martes.obj.colgar") if _pico == "afuera" else Copy.t("martes.obj.cargar")
		"cobrar":
			return Copy.t("martes.obj.cobrar")
		"vuelto":
			return Copy.t("martes.obj.vuelto")
		"parabrisas":
			return Copy.t("martes.obj.parabrisas")
		"numero":
			if _hecho.has("pidio") and not j.celular.prendido():
				return Copy.t("martes.obj.prender")
			return Copy.t("martes.obj.numero")
		"lista":
			return Copy.t("martes.obj.lista")
		"parpadeo":
			return Copy.t("martes.obj.parpadeo")
		"mate":
			return Copy.t("martes.obj.mate")
		"bandeja":
			return Copy.t("martes.obj.bandeja")
		"sergio_se_va":
			return Copy.t("martes.obj.sergio_se_va")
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
		"armario":
			return Copy.t("martes.obj.armario_detalle")
		"cargar":
			return Copy.t("martes.obj.cargar_detalle") if _pico == "colgado" else pista()
		"cobrar":
			return Copy.t("martes.obj.cobrar_detalle")
		"vuelto":
			return Copy.t("martes.obj.vuelto_detalle")
		"parabrisas":
			return Copy.t("martes.obj.parabrisas_detalle")
		"numero":
			if _hecho.has("pidio") and not j.celular.prendido():
				return Copy.t("martes.obj.prender")
			return Copy.t("martes.obj.numero_detalle")
		"lista":
			return Copy.t("martes.obj.lista_detalle")
		"parpadeo":
			return Copy.t("martes.obj.parpadeo_detalle")
		"mate":
			return Copy.t("martes.obj.mate_detalle")
		"bandeja":
			return Copy.t("martes.obj.bandeja_detalle")
		"sergio_se_va":
			return Copy.t("martes.obj.sergio_se_va_detalle")
		"cerrar":
			return _objetivo_de_cierre(true)
	return pista()


func _objetivo_de_cierre(detalle: bool) -> String:
	if not j.tareas.cierre_listo():
		return Copy.t("martes.obj.cerrar_detalle") if detalle else Copy.t("martes.obj.cerrar")
	if j.cosas_nico.mochila_lugar() != "hombro":
		return Copy.t("martes.obj.irse_detalle") if detalle else Copy.t("martes.obj.irse")
	return Copy.t("martes.obj.auto")


# --- Prompts y acciones ------------------------------------------------------


## La zona con ese id. Se busca una vez y se guarda.
func _zona(id: String) -> Area3D:
	var z = _zonas.get(id)
	if is_instance_valid(z):
		return z
	for a in j.get_tree().get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == id and a.is_inside_tree():
			_zonas[id] = a
			return a
	return null


## Lo que el mundo ofrece en esa zona con lo que Nico lleva en la mano: el paso lo muestra tal cual.
func _del_mundo(id: String) -> String:
	var zona := _zona(id)
	if zona == null:
		return ""
	var mano = j.objetos.mano
	for sistema in [j.tareas, j.mate, j.mostrador, j.utileria]:
		var ofrece: String = sistema.accion(mano, zona)
		if ofrece != "":
			return ofrece
	return j.rotulo(zona)


func texto(id: String) -> String:
	if _quieto():
		return super(id)
	if not _hoy():
		return ""
	var lavado: String = d.vidrio.texto(id)
	if lavado != "":
		return lavado
	match d.paso:
		"armario":
			if id == "armario_nico" and j.cosas_nico.mochila_lugar() == "hombro":
				return Copy.t("martes.accion.mochila_guardar")
		"cargar":
			if id == "surtidor2":
				match _pico:
					"cargando":
						return Copy.t("martes.accion.soltar")
					"afuera":
						if _pesos >= CARGA - TOLERA:
							return Copy.t("martes.accion.colgar")
						return Copy.t("martes.accion.gatillo")
				return Copy.t("martes.accion.descolgar")
		"cobrar":
			if id == "caja":
				return _del_mundo(id)
		"vuelto":
			if id == "cajon":
				return _del_mundo(id)
		"lista":
			if id == "lista":
				return _del_mundo(id)
		"mate":
			if id == "anafe":
				return _del_mundo(id)
		"bandeja":
			if id in ["bandeja", "ventana", CAMIONERO]:
				if _pedido in ["espera", "busca"]:
					return Copy.t("martes.accion.pedido")
				return _del_mundo(id) if id == "bandeja" else ""
		"suena":
			if id == "fijo":
				if d.llamadas.sonando_en() == "fijo":
					return Copy.t("martes.accion.atender_fijo")
				return _del_mundo(id)
		"cerrar":
			if id == "lista_cierre":
				return _del_mundo(id)
			if id == "mochila" and not j.cosas_nico.mochila_abierta():
				return Copy.t("martes.accion.mochila_llevar")
	if id == "fijo" and d.llamadas.sonando_en() == "fijo":
		return Copy.t("martes.accion.atender_fijo")
	return ""


func accion(id: String) -> bool:
	if _quieto():
		return super(id)
	if not _hoy():
		return false
	if d.vidrio.accion(id):
		return true
	if id == "fijo" and d.llamadas.sonando_en() == "fijo":
		d.llamadas.atender("fijo")
		return true
	match d.paso:
		"llegada":
			if id == IRMA and _irma == "viene":
				_hablar_con_irma()
				return true
		"armario":
			if id == "armario_nico" and j.cosas_nico.mochila_lugar() == "hombro":
				_guardar_mochila()
				return true
		"cargar":
			if id == "surtidor2":
				_usar_surtidor()
				return true
			if id == ANIBAL and _hay(ANIBAL):
				if _ya("anibal_saluda"):
					_al_paso(ANIBAL, Copy.t("martes.anibal_saluda"), "ruben")
				else:
					_decir("anibal_saluda", ANIBAL, Copy.t("martes.anibal_saluda"), _dale(), "ruben")
				return true
		"cobrar":
			if id == ANIBAL:
				_al_paso(ANIBAL, Copy.t("martes.anibal_paga"), "ruben")
				return true
		"vuelto":
			if id == ANIBAL:
				if j.objetos.mano != null and j.objetos.mano == j.mostrador.cambio:
					_dar_vuelto()
				else:
					_al_paso(ANIBAL, Copy.t("martes.anibal_paga"), "ruben")
				return true
		"mate":
			if id == "sergio" and _sergio() and not d.datos.get("mar_charla", {}).has_all(["tajamar", "monte"]):
				_charla_de_mate()
				return true
		"bandeja":
			if id in ["bandeja", "ventana", CAMIONERO] and j.objetos.mano == null:
				if _pedido in ["espera", "busca"]:
					_pedir()
					return true
	return false


func responder(nodo: String, i: int) -> bool:
	if _quieto():
		return super(nodo, i)
	match nodo:
		"irma_reconoce":
			d.datos.mar_irma = "cortamos" if i == 0 else "perro"
			if i == 0:
				_decir("irma_resp", IRMA, Copy.t("martes.irma_resp_cortamos"), _calla())
			else:
				_decir("irma_resp", IRMA, Copy.t("martes.irma_resp_perro"), _calla())
		"irma_resp":
			_irma_se_va()
			d.guardar()
		"sergio_perro":
			d.guardar()
		"sergio_armario", "sergio_surtidor", "anibal_saluda", "sergio_caja", "sergio_padre", "sergio_ventanilla":
			d.guardar()
		"sergio_mochila":
			_listo()
		"sergio_numero":
			j.celular.agendar("sergio")
			_listo()
		"sergio_celular":
			d.recordar = minf(d.recordar, 1.0)
		"sergio_celular_suena":
			d.guardar()
		"sergio_luz":
			_decir("sergio_se_queda", "sergio", Copy.t("martes.sergio_se_queda"), _dale())
		"sergio_se_queda":
			d.guardar()
		"mate_sergio":
			var temas: Array = _hecho.get("temas", [])
			if i < temas.size():
				if not d.datos.has("mar_charla"):
					d.datos.mar_charla = {}
				d.datos.mar_charla[temas[i]] = true
				if temas[i] == "tajamar":
					_decir("mate_resp", "sergio", Copy.t("martes.mate_resp_tajamar"), _calla())
				else:
					_decir("mate_resp", "sergio", Copy.t("martes.mate_resp_monte"), _calla())
		"mate_resp":
			d.guardar()
		"camionero_pide":
			d.recordar = minf(d.recordar, 1.0)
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


## La hoja Personal: lo que Sergio le enseñó, anotado con cuidado, desde que dejó la caja.
func notas() -> Array:
	if _quieto() or (d.dia == 0 and Tramos.orden(d.fase) < Tramos.orden("mar_tormenta")):
		return []
	return [[Tramos.absoluto(0, Tramos.reloj("19:00")), Cierre.LIBRETA]]


## El pensamiento de cierre: una línea de cada grupo, según lo hecho.
func cierre() -> Array:
	if _quieto():
		return []
	var claves := [Cierre.CIERRE.dia]
	var madre: String = d.decision("madre")
	if madre == "medias":
		claves.append(Cierre.CIERRE.madre_medias)
	elif madre == "mentira":
		claves.append(Cierre.CIERRE.madre_mentira)
	else:
		claves.append(Cierre.CIERRE.madre_ignoro)
	if d.datos.get("nokio_prendio", "") == "sergio":
		claves.append(Cierre.CIERRE.celular_sergio)
	# «Tengo tres mensajes sin abrir» es verdad cuando lo único cerrado son los de Cami: con otros sin
	# leer, Nico no dice un número que no es.
	if d.datos.get("nokio_prendido", false) and d.bandeja.sin_leer() == 0 and d.bandeja.cami_estado() == "cerrados":
		claves.append(Cierre.CIERRE.mensajes)
	if d.datos.get("mar_fijo", "") == "atendio":
		claves.append(Cierre.CIERRE.fijo)
	claves.append(Cierre.CIERRE.perro)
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
	datos.nico_mochila = "armario" if hechos > _orden("armario") and hechos < total else "hombro"
	if hechos > _orden("llegada"):
		datos.mar_irma = "cortamos"
	if hechos > _orden("numero"):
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
	if _apertura == "plano":
		casa.cerrar()
	_apertura = ""
	_abrir = false
	_soltar_pico()
	_irma = ""
	_pedido = ""
	_resp = -1.0
	_luego_dice.clear()
	_hecho.clear()
	if d.vida and d.vida.rutinas.irma_ocupada:
		d.vida.rutinas.ocupar_irma(false)
	j.perro.pegado(null)
	j.mostrador.cerrar_venta()
	j.tele.prender(false)
	j.gente.ocultar(ANIBAL)
