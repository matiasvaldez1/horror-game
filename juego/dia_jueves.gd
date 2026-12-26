extends "res://dia.gd"
## Jueves 16 · siluetas. Camila tiene cara y está desaparecida, preguntan por Nico en el pueblo y Nico
## tiene el teléfono de ella (docs/diseno/CINCO-DIAS.md §8).
##   jue_turno    el mensaje de la madre, lo que cuenta doña Irma con Sergio oyendo, Sergio se va.
##   jue_corte    se corta la luz; el borrador que el cursor sigue solo; pilas, casilla y generador.
##   jue_noticia  la tele se prende sola: subir el volumen, cambiar de canal o no tocar nada.
##   jue_mochila  la alarma del armario, el teléfono rojo, el paredón; el cierre con la llave del pilar.
## Acá no hay sistemas: el día pide (corriente, generador, tele, lo de Nico, tajamar, acecho, bandeja,
## llamadas) y escucha sus señales. Todo paso termina solo: resolver() es lo que pasa cuando nadie hace
## nada, y es también lo que deja saltar() en los datos (prueba_dias_guardado los compara).
## Sustos del día, con su capa (nunca dos capas en el mismo minuto):
##   pregunto         real    18:45  lo cuenta doña Irma: preguntaron si andaba solo o con una chica.
##   jue_borrador     culpa   21:00  el cursor escribe «Yo no quise» y lo borra. Una sola vez.
##   jue_candado      real    21:10  el candado de la casilla, abierto y colgando.
##   jue_alarma       mundo   22:50  la alarma del teléfono de ella: suena apagado, la oye cualquiera.
##   pisadas_sendero  real    23:00  zapatillas en el barro del sendero.
##   pilar            real    23:30  la llave del pilar, baja: no era el fusible.
const Fondo = preload("res://fondo.gd")
const Tajamar = preload("res://tajamar.gd")
const Datos = preload("res://dia_jueves_datos.gd")
## [paso, zona que lo hace avanzar, decisión que se toma ahí]
const PASOS := {
	"jue_turno": [["sms", "", ""], ["irma", "", ""], ["sergio_se_va", "", ""]],
	"jue_corte":
	[
		["corte", "", ""],
		["borrador", "", ""],
		["pilas", "pilas", ""],
		["casilla", "generador_puerta", ""],
		["arrancar", "generador_piola", ""]
	],
	"jue_noticia": [["tele", "tele", "noticia"], ["sms_foto", "", ""]],
	"jue_mochila":
	[
		["alarma", "armario_nico", "celular_cami"],
		["mochila", "mochila", ""],
		["paredon", "", ""],
		["cerrar", "pilar_llave", ""]
	],
}
## Segundos de cada paso: [la pista pasa a detallada, el paso se resuelve solo].
const TOPES := {
	"sms": [35.0, 55.0],
	"irma": [60.0, 150.0],
	"sergio_se_va": [15.0, 40.0],
	"corte": [6.0, 12.0],
	"borrador": [25.0, 75.0],
	"pilas": [100.0, 420.0],
	"casilla": [100.0, 420.0],
	"arrancar": [100.0, 420.0],
	"tele": [45.0, 300.0],
	"sms_foto": [20.0, 36.0],
	"alarma": [20.0, 200.0],
	"mochila": [60.0, 240.0],
	"paredon": [100.0, 420.0],
	"cerrar": [100.0, 420.0],
}
## Los tres escalones de un paso de misión: piensa Nico, llama Sergio (al Nokio) y se resuelve solo.
const PIENSA := 100.0
const LLAMA := 240.0
## Segundos del corte a la llamada de Sergio, y hasta cuándo se la sigue intentando.
const SERGIO_LLAMA := 20.0
const SERGIO_INSISTE := 45.0
## La hora de guion de cada beat y la de cada susto (los sustos se anotan con la suya, no con el reloj).
const HORAS := {"irma": "18:45", "sergio_se_va": "20:30", "borrador": "21:00", "sms_foto": "22:20", "cerrar": "23:30"}
const SUSTOS := {
	"pregunto": ["real", "18:45"],
	"jue_borrador": ["culpa", "21:00"],
	"jue_candado": ["real", "21:10"],
	"jue_alarma": ["mundo", "22:50"],
	"pisadas_sendero": ["real", "23:00"],
	"pilar": ["real", "23:30"],
}
## Dos capas nunca en el mismo minuto: segundos que tienen que pasar entre el candado abierto y el borrador.
const MINUTO := 60.0
## Doña Irma en el salón, al lado de la caja, y por dónde entra desde el playón.
const IRMA := "vec_peaton"
const IRMA_SALON := Vector3(1.5, 0, .5)
const IRMA_ENTRA := [Vector3(-6, 0, -5.6), Vector3(0, 0, -5.3), Vector3(.1, 0, -2.3)]
const IRMA_ORILLA := Vector3(-19.2, 0, -18.3)
const IRMA_OYE := 6.5
## El centro de la pantalla de la tele, en sus ejes.
const PANTALLA := Vector3(-.045, .185, .18)
## Donde queda Nico después del último recurso: frente a la casilla, mirando el motor.
const JUNTO_CASILLA := Vector3(9.2, 0, 8.75)
## El borde del paredón con margen: salir de acá con el teléfono encima es darse vuelta.
const ORILLA := 240.0
const ORILLA_MARGEN := 5.0
## El cierre que nadie hizo empieza antes del tope del paso: lo que Nico piensa del día también es del paso.
const CIERRE_SOLO := 408.0
var _hechos := {}
## Lo que tiene que pasar dentro de unos segundos: [[segundos, id]].
var _citas: Array = []
## Doña Irma: "" | "viene" | "espera" | "habla" | "se_va".
var _irma := ""
## Segundos desde que vio el candado abierto, el único susto real que puede cruzarse con el borrador.
var _desde_real := 999.0
var _borrador_abierto := false
var _sin_ahora_no := false
var _vio_tele := false
## Segundos en el borde del paredón con el teléfono encima (-1: todavía no llegó).
var _orilla := -1.0
var _eligio := false
var _afuera := false
## La mochila estaba abierta en el paso anterior del reloj (cerrarla es llevarse el teléfono).
var _abierta := false
## Ya anotó el candado abierto de la casilla.
var _candado := false
var _zonas := {}


func montar(juego, director):
	super(juego, director)
	j.tele.empezo.connect(_tele_empezo)
	j.tele.termino.connect(_tele_termino)
	j.corriente.cambio.connect(_corriente)
	j.generador.cambio.connect(_generador)
	j.generador.tiron.connect(_tiron)
	j.generador.pilar_movido.connect(_pilar)
	j.cosas_nico.alarma_callo.connect(_alarma_callo)
	j.cosas_nico.mochila_tocada.connect(_mochila_tocada)
	j.cosas_nico.subio.connect(_subio)
	j.tajamar.celular_tirado.connect(_decidio.bind("tiro"))
	j.tajamar.celular_guardado.connect(_decidio.bind("guardo"))
	j.utileria.usada.connect(_usada)
	j.celular.cerrado.connect(_nokio_cerrado)


func pasos() -> Dictionary:
	return PASOS


func topes() -> Dictionary:
	return TOPES


## El jueves está en curso (las señales de los sistemas llegan los cinco días).
func _mio() -> bool:
	return d.activo and d.dia == 2 and d.final == ""


# --- Entradas -----------------------------------------------------------------


func fase(id: String, _retoma: bool):
	_citas.clear()
	_hechos.clear()
	_irma = ""
	_orilla = -1.0
	_eligio = false
	_abierta = false
	_borrador_abierto = false
	_desde_real = 999.0
	_afuera = not j.adentro
	_candado = d.datos.get("sustos", {}).has("jue_candado")
	if _base(d.datos):
		j.linterna.reponer(d.datos)
		j.cosas_nico.reponer(d.datos)
		j.hud.refrescar_atajo()
	# La tele quedó prendida en la tanda: con el corte se apaga sola y con el generador vuelve.
	j.tele.prender(true)
	match id:
		"jue_turno":
			d.vida.rutinas.irma_a("playon")
		"jue_corte":
			# Retomar con el motor ya andando: la noticia está por entrar.
			if d.datos.get("jue_generador", "") != "":
				_citar(2.0, "noticia")


func paso(id: String):
	_hechos.clear()
	match id:
		"irma":
			_irma_viene()
		"borrador", "pilas":
			_cortar()
		"casilla":
			_cortar()
			_abrir_casilla(false)
		"arrancar":
			_cortar()
			_abrir_casilla(true)
		"tele":
			_vio_tele = false
			if d.decision("noticia") == "":
				j.tele.boletin("jueves")
		"mochila":
			if not j.local.armarios[2].abierto:
				j.local.abrir_armario(2, true, false)
			if not j.cosas_nico.alarma_sonando() and j.cosas_nico.celular_cami() == "mochila":
				_sonar_alarma()
		"paredon":
			_orilla = -1.0
			_eligio = false
			if d.decision("celular_cami") == "" and j.cosas_nico.celular_cami() != "encima":
				j.cosas_nico.celular_a("encima")
			_dejar_pisadas()
			_ofrecer(true)
		"cerrar":
			_ofrecer(false)
			if j.cosas_nico.alarma_sonando():
				j.cosas_nico.alarma(false, false)
			j.tareas.abrir_cierre(true)
			if j.generador.estado == "andando":
				j.tareas.cierre_extra("generador", Copy.t("jueves.lista_generador"))


func limpiar():
	_citas.clear()
	_hechos.clear()
	_soltar_irma()
	_ofrecer(false)
	_rotular_alarma(false)
	if j.cosas_nico.alarma_sonando():
		j.cosas_nico.alarma(false, false)
	if j.tele.boletin_en_curso() != "":
		j.tele.cancelar()


# --- El reloj -----------------------------------------------------------------


func avanzar(dt: float) -> bool:
	# Si la charla venció, éste es el primer cuadro libre. Sólo el primer aviso abre la misión.
	if d.llamadas.linea_atendida == "nokio":
		d.llamadas.colgar()
		if d.paso == "borrador":
			_seguir_mision()
	_desde_real += dt
	if not _citas.is_empty():
		_correr_citas(dt)
	# La hora de guion del beat entra al segundo de empezado: la entrada del tramo conserva la suya.
	if HORAS.has(d.paso) and _hito("hora", 1.0):
		_hora(HORAS[d.paso])
	match d.fase:
		"jue_turno":
			# La réflex mira el segundo surtidor desde el auto gris al atardecer.
			if not d.datos.get("jue_surtidor", false) and j.nico.position.distance_to(Vector3(4.72, 0, -10.36)) < 3.0:
				d.datos.jue_surtidor = true
			_turno()
		"jue_corte":
			_corte()
		"jue_noticia":
			_noticia()
		"jue_mochila":
			_mochila(dt)
	if d.tiempo_paso >= (CIERRE_SOLO if d.paso == "cerrar" else float(tope(d.paso)[1])):
		resolver()
		return true
	return false


## Una sola vez por paso, a los `t` segundos.
func _hito(id: String, t: float) -> bool:
	if _hechos.has(id) or d.tiempo_paso < t:
		return false
	_hechos[id] = true
	return true


func _citar(segundos: float, id: String):
	for cita in _citas:
		if cita[1] == id:
			return
	_citas.append([segundos, id])


func _correr_citas(dt: float):
	for cita in _citas.duplicate():
		cita[0] -= dt
		if cita[0] > 0.0:
			continue
		_citas.erase(cita)
		match cita[1]:
			"sms_madre":
				_contesta_madre()
			"noticia":
				if d.fase == "jue_corte":
					d.ir("jue_noticia")
			"irma_cruza":
				_irma_cruza()


## El reloj no retrocede ni pasa del tope del tramo.
func _hora(hora: String):
	var m: int = mini(Tramos.reloj(hora), Tramos.reloj(Tramos.rasgo(d.fase, "hasta")) - 1)
	if m > int(d.h.minutos):
		d.h.fijar_hora("%02d:%02d" % [m / 60, m % 60])


# --- jue_turno: el mensaje, doña Irma, Sergio se va -----------------------------


func _turno():
	match d.paso:
		"sms":
			if not _hechos.has("llego_caja") and j.nico.position.distance_to(j.gente.posicion("sergio")) < 3.0:
				_hechos["llego_caja"] = true
			if _hito("uno", 8.0):
				_hora("18:05")
				d.bandeja.llegar("mama_jueves")
			if _hito("dos_bien", 14.0) and d.decision("madre") == "mentira":
				d.bandeja.llegar("mama_jueves_dos_bien")
			if _hito("dos", 20.0):
				_hora("18:06")
				d.bandeja.llegar("mama_jueves_dos")
		"irma":
			_irma_sigue()
		"sergio_se_va":
			if _hito("silencio", 3.0):
				_silencio()
			if _hito("se_va", 14.0):
				_sergio_se_va()
			if _hito("solo", 26.0):
				avanzar_paso()


## Los tres mensajes de las 18:05 (el del medio, sólo si el martes le dijo que habían quedado bien).
func _mensajes_turno(datos: Dictionary) -> Array:
	var lista := ["mama_jueves"]
	if str(datos.get("decisiones", {}).get("madre", "")) == "mentira":
		lista.append("mama_jueves_dos_bien")
	lista.append("mama_jueves_dos")
	return lista


## 18:15: lo que contesta la madre a lo que Nico le mandó. Espera a que haya entrado el de las 18:06.
func _contesta_madre():
	if d.bandeja.estado("mama_jueves_dos") == "":
		_citar(6.0, "sms_madre")
		return
	_hora("18:15")
	match str(d.datos.get("jue_madre", "")):
		"cortamos":
			d.bandeja.llegar("mama_jueves_cortamos")
		"no_la_veo":
			d.bandeja.llegar("mama_jueves_no_la_veo")


## 20:30: si no le contestó, la madre insiste.
func _silencio():
	if str(d.datos.get("jue_madre", "")) == "":
		d.bandeja.llegar("mama_jueves_silencio")


func _irma_viene():
	# Sergio escucha desde la radio y deja la línea de visión a la puerta libre.
	d.elenco.apartar_sergio()
	var rutinas = d.vida.rutinas
	var a = j.gente._actores[IRMA]
	rutinas.ocupar_irma(true)
	# Si no venía cruzando, aparece en la banquina de este lado, lejos de la puerta.
	if not a.raiz.visible or a.raiz.position.distance_to(IRMA_ORILLA) > 40.0:
		j.gente.ubicar(IRMA, IRMA_ORILLA, 0.0)
	if not j.edificio.puertas.frente.abierta:
		j.accion_puerta("frente")
	var camino: Array = IRMA_ENTRA.duplicate()
	camino.append(IRMA_SALON)
	j.gente.mirar(IRMA, null)
	j.gente.andar(IRMA, camino, 1.05, 0.0)
	_irma = "viene"


func _irma_sigue():
	match _irma:
		"viene":
			if not j.gente.en_camino(IRMA):
				_irma = "espera"
				j.gente.mirar(IRMA, j.nico.cam)
		"espera":
			# Lo ve entrar al salón y le habla. Si no, espera a que se arrime.
			var a = j.gente._actores[IRMA]
			if j.adentro and a.raiz.position.distance_to(j.nico.position) < IRMA_OYE:
				_irma_habla()


func _irma_habla():
	_irma = "habla"
	_susto("pregunto")
	j.acecho.dejar("pregunto")
	_decir_irma("jue_irma_pregunto", Copy.t("jueves.irma_pregunto"))


## Doña Irma se vuelve a su casa: sale por donde entró y la agenda del pueblo la sigue desde el playón.
func _irma_se_va():
	if _irma in ["", "se_va"]:
		return
	_irma = "se_va"
	var camino: Array = IRMA_ENTRA.duplicate()
	camino.reverse()
	camino.append(IRMA_ORILLA)
	j.gente.mirar(IRMA, null)
	j.gente.andar(IRMA, camino, 1.05, PI)
	_citar(24.0, "irma_cruza")


## Ya en la banquina, la agenda del pueblo la lleva de vuelta a su galería.
func _irma_cruza():
	if _irma != "se_va":
		return
	if j.gente.en_camino(IRMA):
		_citar(2.0, "irma_cruza")
		return
	_irma = ""
	var rutinas = d.vida.rutinas
	rutinas.irma_ocupada = false
	rutinas.irma = "playon"
	rutinas.irma_a("casa")


func _soltar_irma():
	if _irma == "":
		return
	_irma = ""
	if d.vida and d.vida.rutinas.irma_ocupada:
		d.vida.rutinas.ocupar_irma(false)


## 20:40. De cerca es una línea de Sergio; de lejos se lo oye desde la puerta.
func _sergio_se_va():
	_hora("20:40")
	var linea := Copy.t("jueves.sergio_se_va")
	var sergio: Vector3 = j.gente._actores.sergio.raiz.position
	if j.adentro and sergio.distance_to(j.nico.position) < 9.0:
		_decir_sergio("jue_sergio_se_va", linea)
	else:
		d.habladas += 1
		j.hud.aviso(linea, 6.0)
	if j.get("musica"):
		j.musica.tension(0.0, 6.0)


# --- jue_corte: el corte, el borrador y el generador ----------------------------


func _corte():
	if not _afuera and not j.adentro and j.corriente.estado == "corte":
		# Sale a la niebla.
		_afuera = true
		if j.get("musica"):
			j.musica.tension(.5, 4.0)
	if not _candado and j.generador.puerta:
		# Abrió la casilla (en el paso que sea): el candado estaba abierto.
		_candado = true
		_candado_visto(true)
	match d.paso:
		"corte":
			if _hito("corte", 9.0):
				_cortar(true)
				d.objetivo("borrador")
		"borrador":
			# Sergio llama al Nokio: si no entra (sin señal, o el teléfono abierto en otra cosa), insiste.
			if not _hechos.has("llamo") and d.tiempo_paso >= SERGIO_LLAMA:
				if d.llamadas.llamar("jue_sergio_corte") or d.tiempo_paso >= SERGIO_INSISTE:
					_hechos["llamo"] = true
					if d.llamadas.sonando != "jue_sergio_corte":
						_seguir_mision()
		"pilas":
			_empujar("jue_sergio_pilas")
		"casilla":
			if j.generador.puerta:
				_seguir_mision()
			else:
				_empujar("jue_sergio_casilla")
		"arrancar":
			_empujar("jue_sergio_arrancar")


## Se apaga todo a la vez. La llave del pilar la bajaron (eso se sabe recién en el cierre) y el candado
## de la casilla queda abierto, colgando.
func _cortar(con_musica := false):
	if j.corriente.estado != "red":
		return
	j.generador.candado(true)
	j.generador.pilar(true)
	_afuera = not j.adentro
	if con_musica and j.get("musica"):
		# La música llega después de que la luz se fue.
		j.musica.pieza("corte_luz")


## Los escalones de un paso de la misión: a los 100 s piensa Nico; a los 240, Sergio llama al Nokio.
## Nunca por el fijo: desde la casilla, con el motor, no se oye.
func _empujar(llamada: String):
	if _hito("piensa", PIENSA):
		d.aviso(_piensa(), 5.0)
	if not _hechos.has("llama") and d.tiempo_paso >= LLAMA:
		if d.llamadas.llamar(llamada) or d.tiempo_paso >= LLAMA + 25.0:
			_hechos["llama"] = true


## Lo que piensa Nico cuando un paso de la misión se demora: nombra el lugar.
func _piensa() -> String:
	match d.paso:
		"pilas":
			return Copy.t("jueves.nico_pilas")
		"casilla":
			return Copy.t("jueves.nico_casilla")
	return j.generador.pista()


## El paso que sigue de la misión, según lo que ya está hecho: pilas, casilla, arrancar.
func _seguir_mision():
	if d.fase != "jue_corte" or d.datos.get("jue_generador", "") != "":
		return
	var sigue := "pilas"
	if d.datos.get("jue_pilas", false):
		sigue = "arrancar" if j.generador.puerta else "casilla"
	if d.paso != sigue:
		d.objetivo(sigue)


## El corte ya pasó (la entrada de jue_corte todavía tiene luz).
func _cortado() -> bool:
	return Tramos.orden(d.fase) > Tramos.orden("jue_corte") or (d.fase == "jue_corte" and d.paso != "corte")


## Pilas nuevas para la linterna grande, del exhibidor del mostrador.
func _cargar():
	j.sonido.play_fx("papel", j.local.PILAS)
	j.linterna.cargar()
	d.datos.jue_pilas = true
	d.datos.linterna_pilas = 1.0
	d.guardar()
	if d.paso == "pilas":
		_seguir_mision()


## El candado abierto de la casilla: un rastro real. Lo que dice Nico lo trae el generador al abrir.
func _candado_visto(con_musica := false):
	_candado = true
	if d.datos.get("sustos", {}).has("jue_candado"):
		return
	_susto("jue_candado")
	_desde_real = 0.0
	d.guardar()
	if con_musica and j.get("musica"):
		j.musica.tension(.75, 2.0)


## Deja la casilla abierta o cerrada sin sonido, con el candado colgando (un salto del panel).
func _abrir_casilla(abierta: bool):
	if j.generador.puerta == abierta:
		return
	var g: Dictionary = d.datos.get("generador", {}).duplicate()
	g["candado"] = true
	g["puerta"] = abierta
	d.datos.generador = g
	j.generador.reponer(d.datos)
	if abierta:
		_candado_visto()


## El motor arrancó. «como»: "tercer" (tres tirones justos), "varios", "tarde" (el último recurso) o
## "sin" (subió la llave del pilar antes de arrancarlo).
func _arranco(como: String):
	if d.datos.get("jue_generador", "") != "":
		return
	d.datos.jue_generador = como
	d.guardar()
	_citar(6.0, "noticia")


## El último recurso de la misión: un fundido corto y Nico ya está en la casilla con el motor andando.
## Se pierde la niebla; la noticia pasa igual.
func _ultimo_recurso():
	if d.datos.get("jue_generador", "") != "":
		d.ir("jue_noticia")
		return
	_cortar()
	d.datos.jue_generador = "tarde"
	d.datos.jue_pilas = true
	d.datos.linterna_pilas = 1.0
	j.linterna.cargar()
	_candado_visto()
	j.direccion.parar_fundidos()
	j.direccion.oscurecer(1.0)
	j.dejar_asiento()
	j.nico.position = JUNTO_CASILLA
	j.nico.velocity = Vector3.ZERO
	j.nico.rotation.y = -PI / 2
	j.nico.cam.rotation = Vector3.ZERO
	j.generador.arrancar_solo()
	if j.get("musica"):
		j.musica.callar(1.0)
	j.direccion.fundir(0.0, 1.2, .5)
	d.ir("jue_noticia")
	j.hud.aviso("")
	d.aviso(Copy.t("jueves.nico_arranca_tarde"), 4.0)


## La tecla del celular en pleno corte: el aparato no está en el menú, está en Borradores, y el cursor
## sigue solo lo que Nico dejó sin terminar. Una sola vez; es lo único irreal de la escena.
func _borrador() -> bool:
	if d.fase != "jue_corte" or j.corriente.estado != "corte" or d.datos.get("nokio_cursor", false):
		return false
	if d.llamadas.sonando != "" or _desde_real < MINUTO:
		return false
	j.celular.presentar("", "borradores")
	if not j.celular.animar_borrador():
		return true
	_borrador_abierto = true
	d.datos.jue_borrador = true
	_susto("jue_borrador")
	d.guardar()
	# Con el aparato en la mano el aviso espera: se lee al guardarlo.
	j.hud.aviso("")
	j.hud.aviso(Copy.t("jueves.nico_bolsillo"), 3.5)
	return true


func _nokio_cerrado():
	if not _borrador_abierto:
		return
	_borrador_abierto = false
	if _mio():
		j.hud.aviso(Copy.t("jueves.nico_borrador"), 4.0, 0)


# --- jue_noticia: la tele ---------------------------------------------------------


func _noticia():
	match d.paso:
		"tele":
			if not _vio_tele and j.tele.en_ventana() and j.tele.a_la_vista():
				_vio_tele = true
				d.aviso(Copy.t("jueves.tele_placa"), 5.0)
		"sms_foto":
			if _hito("foto", 6.0):
				d.bandeja.llegar("mama_jueves_foto")


## Entró la placa. Si Nico no está adelante es el empujón: el volumen bajo se oye desde lejos.
func _tele_empezo(_id: String):
	if not _mio() or d.fase != "jue_noticia":
		return
	_vio_tele = j.tele.a_la_vista()
	d.aviso(Copy.t("jueves.tele_placa") if _vio_tele else Copy.t("jueves.tele_de_lejos"), 5.0)


func _tele_termino(_id: String, resultado: String):
	if not _mio() or d.fase != "jue_noticia" or d.decision("noticia") != "":
		return
	d.decidir("noticia", resultado)
	d.datos.jue_tele = _vio_tele or resultado != "mudo"
	d.guardar()
	match resultado:
		"escucho":
			# El locutor sobre la foto del paredón; la madre, con el portarretrato atrás.
			j.tele.placa("paredon")
			_acercar_tele()
			_decir_tele("jue_tele_locutor", Copy.t("jueves.tele_locutor"), false)
		"cambio":
			_seguir("sms_foto", [Copy.t("jueves.tele_otro_canal")])
		_:
			_seguir("sms_foto", [Copy.t("jueves.nico_tele_mudo")] if _vio_tele else [])


## Mientras dura la nota la mirada se queda en la pantalla y el lente se cierra sobre ella: la foto del
## paredón tiene que verse. Al terminar la charla el lente vuelve solo (conversacion.gd).
func _acercar_tele():
	if j.ui.instantaneo:
		return
	var cam: Camera3D = j.nico.cam
	var hacia: Vector3 = j.tele.to_global(PANTALLA) - cam.global_position
	var lejos := hacia.length()
	if lejos < .3:
		return
	var yaw: float = j.nico.rotation.y + angle_difference(j.nico.rotation.y, atan2(-hacia.x, -hacia.z))
	var cabeceo := atan2(hacia.y, Vector2(hacia.x, hacia.z).length())
	var lente := clampf(rad_to_deg(2.0 * atan(.1025 / lejos)) * 2.6, 12.0, 40.0)
	var tw: Tween = j.create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tw.tween_property(j.nico, "rotation:y", yaw, .7)
	tw.tween_property(cam, "rotation:x", cabeceo, .7)
	tw.tween_property(cam, "fov", lente, 1.0)


## Nadie eligió (la tele sin corriente, o el paso vencido): no tocar nada es evadir.
func _vencer_tele():
	if d.decision("noticia") == "":
		omitir("noticia")
	if j.tele.boletin_en_curso() != "":
		j.tele.cancelar()
	if not d.datos.has("jue_tele"):
		d.datos.jue_tele = d.decision("noticia") != "mudo"
	d.objetivo("sms_foto")


# --- jue_mochila: la alarma, el teléfono, el paredón y el cierre -----------------


func _mochila(dt: float):
	if _sin_ahora_no:
		# Hoy la mochila se abre: lo que el armario contesta los otros días no va.
		_sin_ahora_no = false
		if j.hud.texto.text == Copy.t("cosas.mochila.cerrada"):
			j.hud.aviso("")
	match d.paso:
		"alarma":
			if _hito("alarma", 5.0):
				_sonar_alarma()
		"mochila":
			_mochila_abierta()
		"paredon":
			_paredon(dt)
		"cerrar":
			if not _hechos.has("calma") and not Fondo.en_fondo(j.nico.position):
				# De vuelta en el playón.
				_hechos["calma"] = true
				if j.get("musica"):
					j.musica.tension(0.0, 6.0)


## Con la mochila abierta el teléfono queda arriba del pañuelo. La zona de la mochila tapa la mirada, así
## que «Agarrarlo» va en ella: lo que la mochila hace con la tecla de usar es cerrarse, y acá cerrarla es
## llevarse el teléfono.
func _mochila_abierta():
	var cosas = j.cosas_nico
	var abierta: bool = cosas.mochila_abierta()
	if _abierta and not abierta:
		_abierta = false
		_agarrar()
		return
	_abierta = abierta
	if not abierta:
		return
	var zona = _zona("mochila")
	if not _hechos.has("prompt") and zona:
		# El prompt de la zona lo pone su dueño al abrirla: se cambia una vez, después.
		_hechos["prompt"] = true
		zona.set_meta("prompt", Copy.t("jueves.prompt_agarrar"))
	var mira: bool = is_instance_valid(j.blanco) and (j.blanco == zona or j.blanco == cosas.celular)
	if mira and not _hechos.has("mirar"):
		_hechos["mirar"] = true
		d.aviso(Copy.t("jueves.celular_cami_mirar"), 5.0)
		j.hud.aviso(Copy.t("jueves.celular_cami_pantalla"), 5.0, 0)


## 22:50. Suena aunque el teléfono esté apagado: es un sonido del mundo, lo oiría cualquiera.
func _sonar_alarma():
	_rotular_alarma(true)
	j.cosas_nico.alarma(true)
	if not d.datos.get("jue_alarma", false):
		d.datos.jue_alarma = true
		_susto("jue_alarma")
		d.guardar()


## El rótulo de sonido de la alarma dice de dónde viene (el de siempre nombra un despertador).
func _rotular_alarma(valor: bool):
	var hud = j.hud
	if not "_textos_sonido" in hud:
		return
	hud.texto_sonido("alarma")
	hud._textos_sonido["alarma"] = Copy.t("jueves.rotulo_alarma") if valor else Copy.t("ayuda.sonido.alarma")


## Sonó las cuatro veces y nadie abrió: no mirar es evadir.
func _alarma_callo():
	if not _mio() or d.fase != "jue_mochila" or d.paso != "alarma" or d.decision("celular_cami") != "":
		return
	omitir("celular_cami")
	d.objetivo("cerrar")


func _usada(id: String):
	if not _mio() or id != "armario_nico" or d.fase != "jue_mochila" or d.paso != "alarma":
		return
	if j.local.armarios[2].abierto and j.cosas_nico.alarma_sonando():
		_abrio()


## Abrió el armario con la alarma sonando: de acá en más baja al paredón.
func _abrio():
	d.datos.jue_abrio = true
	d.objetivo("mochila")


func _mochila_tocada():
	if not _mio() or d.fase != "jue_mochila" or not d.paso in ["alarma", "mochila"]:
		return
	if d.paso == "alarma":
		if not j.cosas_nico.alarma_sonando():
			return
		_abrio()
	_sin_ahora_no = true
	j.cosas_nico.abrir_mochila(true)


## «Agarrarlo». Al abrirle la tapa la alarma se corta; el teléfono va al bolsillo de Nico.
func _agarrar():
	var cosas = j.cosas_nico
	_abierta = false
	cosas.alarma(false, false)
	cosas.celular_a("encima")
	j.sonido.play_fx("clic", cosas.mochila.global_position)
	_seguir("paredon", [Copy.t("jueves.nico_apagado"), Copy.t("jueves.nico_lleva")])


## Pisadas de zapatilla en el barro del sendero: no son de Nico. Rastro real.
func _dejar_pisadas():
	if int(d.datos.get("acecho", {}).get("pisadas_sendero", 0)) != 0:
		return
	_susto("pisadas_sendero")
	j.acecho.dejar("pisadas_sendero")


## En el borde, con el teléfono encima: tirarlo (la tecla de usar sobre el agua) o guardárselo (la del
## celular). El texto lo muestra el tajamar en su zona.
func _ofrecer(valor: bool):
	if not valor:
		j.tajamar.ofrecer_tirar("")
		return
	j.tajamar.ofrecer_tirar(
		Copy.t("jueves.prompt_tirar") + "    " + j.hud.tecla("celular") + Copy.t("jueves.prompt_guardar")
	)


func _paredon(dt: float):
	if d.decision("celular_cami") != "":
		return
	var n: Vector3 = j.nico.position
	# Las nombra cuando su propia luz le muestra una.
	if (
		not d.datos.get("jue_pisadas", false)
		and n.z > 12.5
		and Fondo.al_sendero(n, false) < 2.5
		and j.acecho.pisada_alumbrada()
	):
		d.datos.jue_pisadas = true
		d.guardar()
		d.aviso(Copy.t("jueves.nico_pisadas"), 4.0)
		if j.get("musica"):
			j.musica.tension(.5, 4.0)
	if _orilla < 0.0:
		if Tajamar.en_borde(n):
			_orilla = 0.0
			d.datos.jue_bajo = true
			d.guardar()
			if d.decision("noticia") == "escucho":
				d.aviso(Copy.t("jueves.nico_paredon"), 4.0)
			if j.get("musica"):
				j.musica.tension(.75, 3.0)
		return
	# Darse vuelta sin elegir (o quedarse cuatro minutos) es guardárselo: lo tuvo en la mano y no lo tiró.
	_orilla += dt
	if _orilla >= ORILLA or not Tajamar.BORDE.grow(ORILLA_MARGEN).has_point(Vector2(n.x, n.z)):
		_guardar()


func _guardar(eligio := false):
	_eligio = eligio
	if not j.tajamar.guardar_celular():
		# No lo tenía encima (un salto): la decisión cae igual.
		_decidio("guardo")


## Tuvo el teléfono encima y no bajó al tajamar: no hacer nada es evadir.
func _no_bajo():
	if j.tajamar.celular_donde() == "encima":
		j.cosas_nico.celular_a("mochila")
	_decidio(_omision("celular_cami"))


## Lo tiró o se lo guardó (las señales del tajamar).
func _decidio(valor: String):
	if not _mio() or d.fase != "jue_mochila" or d.decision("celular_cami") != "":
		return
	d.decidir("celular_cami", valor)
	_ofrecer(false)
	var lineas := []
	if valor == "tiro":
		lineas.append(Copy.t("jueves.nico_tiro"))
	elif _eligio:
		lineas.append(Copy.t("jueves.nico_guarda"))
	if j.get("musica"):
		j.musica.tension(.25, 6.0)
	_seguir("cerrar", lineas)


## Una decisión tomada por adelantado (un perfil del panel o de las pruebas) con el paso sin jugar: queda
## como si hubiera abierto, bajado y elegido.
func _vencer_alarma():
	var decidido: String = d.decision("celular_cami")
	if not d.datos.get("jue_alarma", false):
		d.datos.jue_alarma = true
		_susto("jue_alarma")
	j.cosas_nico.alarma(false, false)
	if decidido == "":
		omitir("celular_cami")
	elif decidido != "sin_mirar":
		d.datos.jue_abrio = true
		d.datos.jue_bajo = true
		d.datos["nico_mochila_abierta"] = true
		d.datos["celular_cami_donde"] = "tajamar" if decidido == "tiro" else "mochila"
		_dejar_pisadas()
		j.cosas_nico.reponer(d.datos)
		j.tajamar.reponer(d.datos)
	d.objetivo("cerrar")


## El generador se apagó y la luz de la calle no volvió: recién ahí se nota la llave del pilar.
func _descubre_pilar(dice := true):
	if int(d.datos.get("acecho", {}).get("pilar", 0)) != 0:
		return
	_susto("pilar")
	j.acecho.dejar("pilar")
	if dice:
		d.aviso(Copy.t("jueves.nico_no_vuelve"), 5.0)


func _subio():
	if not _mio() or d.fase != "jue_mochila" or d.paso != "cerrar":
		return
	if j.generador.pilar_baja or j.corriente.estado != "red":
		d.aviso(Copy.t("jueves.nico_falta_pilar"), 4.0)
		return
	_cerrar()


func _cerrar():
	j.cosas_nico.mochila_en("hombro")
	if j.get("musica"):
		j.musica.tension(0.0, 10.0)
	d.cerrar_dia()


## El cierre que nadie hizo: la lista, el generador y la llave del pilar quedan hechos detrás del fundido.
func _cerrar_solo():
	for id in j.tareas.faltan_cierre():
		j.tareas.tachar(id)
	if j.generador.estado == "andando":
		j.generador.accion("generador_apagar")
	if j.generador.pilar_baja:
		_descubre_pilar()
		j.generador.pilar(false)
	elif j.corriente.estado != "red":
		j.corriente.volver()
	j.hud.aviso("")
	_cerrar()


# --- Lo que avisan los sistemas ---------------------------------------------------


func _corriente(estado: String):
	if not _mio():
		return
	match estado:
		"generador":
			if d.fase == "jue_corte":
				_arranco("tercer" if int(d.datos.get("jue_tirones", 0)) == 3 else "varios")
		"corte":
			# Apagó el generador con la llave del pilar baja.
			if d.datos.get("jue_generador", "") != "" and j.generador.pilar_baja:
				_descubre_pilar()


func _generador(estado: String):
	if _mio() and estado != "andando" and j.tareas.en_cierre:
		j.tareas.tachar("generador")


func _tiron(_n: int, _arranco_ya: bool):
	if _mio() and d.fase == "jue_corte":
		d.datos.jue_tirones = int(d.datos.get("jue_tirones", 0)) + 1


## Subió la llave del pilar. Si fue antes de arrancar el generador, la misión se termina ahí.
func _pilar(baja: bool):
	if not _mio() or baja:
		return
	d.datos.jue_pilar = true
	# Subirla es haberla encontrado baja: el rastro queda anotado y deja de estar.
	_descubre_pilar(false)
	if int(d.datos.get("acecho", {}).get("pilar", 0)) == 1:
		j.acecho.retirar("pilar")
	if d.fase == "jue_corte" and d.datos.get("jue_generador", "") == "":
		_arranco("sin")
		if j.get("musica"):
			j.musica.callar(2.0)
	d.guardar()


# --- Resolver: lo que pasa cuando nadie hace nada ------------------------------------


func resolver():
	match d.paso:
		"sms":
			for id in _mensajes_turno(d.datos):
				d.bandeja.llegar(id)
			d.objetivo("irma")
		"irma":
			_irma_se_va()
			d.objetivo("sergio_se_va")
		"sergio_se_va":
			_silencio()
			avanzar_paso()
		"corte":
			_cortar(true)
			d.objetivo("borrador")
		"borrador":
			_seguir_mision()
		"pilas", "casilla", "arrancar":
			_ultimo_recurso()
		"tele":
			_vencer_tele()
		"sms_foto":
			d.bandeja.llegar("mama_jueves_foto")
			avanzar_paso()
		"alarma":
			_vencer_alarma()
		"mochila":
			_agarrar()
		"paredon":
			# Guardárselo sin elegir es sólo del que llegó a la orilla y se dio vuelta. El que no bajó no se
			# gana nada por omisión (CINCO-DIAS.md §13): el teléfono vuelve a la mochila y cae en la suya.
			if d.datos.get("jue_bajo", false):
				_guardar()
			else:
				_no_bajo()
		"cerrar":
			_cerrar_solo()
		_:
			super()


# --- Objetivos --------------------------------------------------------------------


## Hasta llegar al mostrador orientamos hacia Sergio. La charla la abre Irma.
## Mientras tanto la única interacción disponible son los mensajes que van entrando.
func _inicio(detalle: bool) -> String:
	if d.bandeja.estado("mama_jueves") == "nuevo":
		return Copy.t("sabado.objetivo.sms_detalle") if detalle else Copy.t("miercoles.pista.sms")
	if _hechos.has("llego_caja"):
		if not detalle and d.bandeja.estado("mama_jueves") == "":
			return ""
		return Copy.t("jueves.detalle.turno") if detalle else Copy.t("jueves.objetivo.turno")
	return Copy.t("jueves.detalle.sms") if detalle else Copy.t("jueves.objetivo.sms")


func pista() -> String:
	match d.paso:
		"sms":
			return _inicio(false)
		"irma":
			return Copy.t("jueves.objetivo.irma")
		"sergio_se_va":
			return Copy.t("jueves.objetivo.sergio_se_va")
		"corte":
			return Copy.t("jueves.objetivo.corte")
		"borrador":
			return Copy.t("jueves.objetivo.borrador")
		"pilas":
			return Copy.t("jueves.objetivo.pilas")
		"casilla":
			return Copy.t("jueves.objetivo.casilla")
		"arrancar":
			return Copy.t("jueves.objetivo.generador")
		"tele":
			return Copy.t("jueves.objetivo.tele")
		"sms_foto":
			return Copy.t("jueves.objetivo.turno")
		"alarma":
			return (
				Copy.t("jueves.objetivo.alarma") if j.cosas_nico.alarma_sonando() else Copy.t("jueves.objetivo.turno")
			)
		"mochila":
			return Copy.t("jueves.objetivo.mochila")
		"paredon":
			return "" if j.tajamar.decide_celular() else Copy.t("jueves.objetivo.paredon")
		"cerrar":
			return _pista_cierre(false)
	return super()


func indicacion() -> String:
	match d.paso:
		"sms":
			return _inicio(true)
		"irma":
			return Copy.t("jueves.detalle.irma")
		"sergio_se_va":
			return Copy.t("jueves.detalle.sergio_se_va")
		"corte":
			return Copy.t("jueves.detalle.corte")
		"borrador":
			return Copy.t("jueves.detalle.borrador")
		"pilas":
			return Copy.t("jueves.detalle.pilas")
		"casilla":
			return Copy.t("jueves.detalle.casilla")
		"arrancar":
			return Copy.t("jueves.detalle.arrancar")
		"tele":
			return Copy.t("jueves.detalle.tele")
		"sms_foto":
			return Copy.t("jueves.detalle.turno")
		"alarma":
			return Copy.t("jueves.detalle.alarma") if j.cosas_nico.alarma_sonando() else Copy.t("jueves.detalle.turno")
		"mochila":
			return Copy.t("jueves.detalle.mochila")
		"paredon":
			return Copy.t("jueves.detalle.paredon")
		"cerrar":
			return _pista_cierre(true)
	return super()


## El cierre pide lo que falta: la lista, el generador, la llave del pilar y, al final, el auto.
func _pista_cierre(detalle: bool) -> String:
	if Fondo.en_fondo(j.nico.position):
		return Copy.t("jueves.detalle.volver") if detalle else Copy.t("jueves.objetivo.volver")
	if not j.tareas.cierre_listo():
		return j.tareas.siguiente_cierre(
			Copy.t("jueves.detalle.cerrar") if detalle else Copy.t("jueves.objetivo.cerrar"), not detalle
		)
	if j.generador.pilar_baja or j.corriente.estado != "red":
		return Copy.t("jueves.detalle.pilar") if detalle else Copy.t("jueves.objetivo.pilar")
	return Copy.t("jueves.detalle.auto") if detalle else Copy.t("jueves.objetivo.auto")


# --- Prompts, acciones y respuestas --------------------------------------------------


func texto(id: String) -> String:
	if id == IRMA:
		return Copy.t("accion.hablar") if _irma == "espera" else ""
	if id == "celular_cami":
		return Copy.t("jueves.prompt_agarrar") if d.fase == "jue_mochila" and d.paso == "mochila" else ""
	if id == "mochila" and d.fase == "jue_mochila" and d.paso == "mochila" and j.cosas_nico.mochila_abierta():
		return Copy.t("jueves.prompt_agarrar")
	# La zona del paso ofrece lo que ya ofrece su dueño.
	var f := actual()
	if not f.is_empty() and f[1] == id:
		return _prompt_de(id)
	return ""


## La zona de ese id (las zonas se arman una vez, con el mundo).
func _zona(id: String) -> Area3D:
	if not _zonas.has(id):
		for a in j.get_tree().get_nodes_in_group("interactivos"):
			if a.get_meta("id", "") == id:
				_zonas[id] = a
				break
	return _zonas.get(id)


## El prompt que tiene puesto la zona de ese id ("" si no está a la vista).
func _prompt_de(id: String) -> String:
	var zona := _zona(id)
	if not is_instance_valid(zona) or zona.collision_layer == 0:
		return ""
	return str(zona.get_meta("prompt", ""))


func accion(id: String) -> bool:
	match id:
		IRMA:
			if _irma == "espera":
				_irma_habla()
				return true
		"pilas":
			# Desde el corte y por lo que queda del día: la linterna grande no prende sin pilas nuevas.
			if _cortado() and not d.datos.get("jue_pilas", false):
				_cargar()
				return true
		"celular_cami":
			if d.fase == "jue_mochila" and d.paso == "mochila":
				_agarrar()
				return true
	return false


## La tecla del celular. En el corte, el borrador; en el borde del paredón, guardarse el teléfono de ella.
func celular() -> bool:
	if d.fase == "jue_mochila" and d.paso == "paredon" and j.tajamar.decide_celular():
		_guardar(true)
		return true
	return _borrador()


func responder(nodo: String, i: int) -> bool:
	match nodo:
		"sms:mama_jueves":
			d.datos.jue_madre = "cortamos" if i == 0 else "no_la_veo"
			d.guardar()
			_citar(14.0, "sms_madre")
		"sms:mama_jueves_foto":
			d.datos.jue_madre_foto = "si"
			d.guardar()
		"llamada:jue_sergio_corte":
			if i == 0:
				_decir_nokio("jue_sergio_llama", Copy.t("jueves.sergio_llama"))
			else:
				_seguir_mision()
		"llamada:jue_sergio_pilas":
			if i == 0:
				_decir_nokio("jue_sergio_empuja", Copy.t("jueves.sergio_empuja_pilas"))
		"llamada:jue_sergio_casilla":
			if i == 0:
				_decir_nokio("jue_sergio_empuja", Copy.t("jueves.sergio_empuja_casilla"))
		"llamada:jue_sergio_arrancar":
			if i == 0:
				_decir_nokio("jue_sergio_empuja", Copy.t("jueves.sergio_empuja_arrancar"))
		"jue_sergio_llama":
			d.llamadas.colgar()
			_seguir_mision()
		"jue_sergio_empuja":
			d.llamadas.colgar()
		"jue_irma_pregunto":
			_decir_irma("jue_irma_solo", Copy.t("jueves.irma_solo"))
		"jue_irma_solo":
			_decir_sergio(
				"jue_sergio_quien",
				Copy.t("jueves.sergio_quien"),
				[Copy.t("jueves.sergio_op_uno"), Copy.t("jueves.sergio_op_ni_idea")]
			)
		"jue_sergio_quien":
			d.datos.jue_sergio = "uno" if i == 0 else "ni_idea"
			var contesta := Copy.t("jueves.sergio_resp_uno") if i == 0 else Copy.t("jueves.sergio_resp_ni_idea")
			_decir_sergio("jue_sergio_resp", contesta)
		"jue_sergio_resp":
			d.datos.jue_irma = true
			_irma_se_va()
			d.objetivo("sergio_se_va")
			if j.get("musica"):
				j.musica.tension(.25, 4.0)
		"jue_sergio_se_va":
			pass
		"jue_tele_locutor":
			j.tele.placa("portarretrato")
			_decir_tele("jue_tele_madre", Copy.t("jueves.tele_madre"), true)
		"jue_tele_madre":
			j.tele.placa("buscan")
			_decir_tele("jue_tele_cierre", Copy.t("jueves.tele_cierre"), false)
		"jue_tele_cierre":
			j.tele.volumen(false)
			_seguir("sms_foto", [Copy.t("jueves.nico_foto")])
		_:
			return super(nodo, i)
	return true


# --- Cómo se dice -----------------------------------------------------------------


## Las líneas de Nico conservan su orden al cambiar el objetivo de la esquina.
func _seguir(sigue: String, lineas: Array):
	d.objetivo(sigue, false)
	if j.ui.modo != "" or j.lectura != "":
		return
	j.hud.aviso("")
	for i in lineas.size():
		j.hud.aviso(lineas[i], 4.0, 1 if i == 0 else 0)


## Lo que Nico contesta cuando escucha y no dice nada: toda línea lleva al menos una respuesta.
func _calla() -> Array:
	return [Copy.t("jueves.nico_calla")]


func _decir_sergio(nodo: String, linea: String, opciones: Array = []):
	d.hablar(nodo, "sergio", linea, opciones if not opciones.is_empty() else _calla())


## Doña Irma, con su nombre (el director sólo sabe presentar a Sergio y a Nico).
func _decir_irma(nodo: String, linea: String):
	d.habladas += 1
	d.h.hablar("d/" + nodo, Copy.t("fondo.irma.nombre"), linea, _calla(), IRMA)


## Sergio por el Nokio: se lo oye, no se lo ve.
func _decir_nokio(nodo: String, linea: String):
	d.habladas += 1
	d.h.hablar("d/" + nodo, Copy.t("personas.nombre.sergio"), linea, _calla(), "")
	j.ui.set("_voz", "diego")


## La tele con el volumen alto: el locutor y la madre de Camila.
func _decir_tele(nodo: String, linea: String, madre: bool):
	d.habladas += 1
	var nombre := Copy.t("jueves.tele_nombre_madre") if madre else Copy.t("jueves.tele_nombre")
	d.h.hablar("d/" + nodo, nombre, linea, _calla(), "")
	j.ui.set("_voz", "mariana" if madre else "ruben")


## Anota un susto con su hora de guion (no con el reloj): uno por partida.
func _susto(id: String):
	if not d.datos.get("sustos") is Dictionary:
		d.datos.sustos = {}
	if d.datos.sustos.has(id):
		return
	var fila: Array = SUSTOS[id]
	d.datos.sustos[id] = [d.dia, Tramos.reloj(fila[1]), fila[0]]
	d.h.medir("susto:" + fila[0])


# --- Libreta y cierre ---------------------------------------------------------------


func notas() -> Array:
	var lista := []
	if str(d.datos.get("jue_generador", "")) in ["tercer", "varios", "tarde"]:
		lista.append([Tramos.absoluto(2, Tramos.reloj("21:20")), Datos.LIBRETA.generador])
	if d.datos.get("jue_alarma", false):
		lista.append([Tramos.absoluto(2, Tramos.reloj("22:50")), Datos.LIBRETA.telefono])
	return lista


func nota_de_charla(nodo: String) -> String:
	return Datos.CIERRE.pregunta if nodo == "jue_irma_pregunto" else ""


## Lo que Nico piensa al cerrar el jueves, con lo que hizo quien juega. No afirma nada que no pasó.
func cierre() -> Array:
	var dd: Dictionary = d.datos
	var c: Dictionary = Datos.CIERRE
	var claves := [c.get(str(dd.get("jue_generador", "")), c.sin)]
	if str(dd.get("sms", {}).get("mama_jueves_dos", "")) == "leido":
		claves.append(c.policia)
	if dd.get("jue_tele", false) and d.decision("noticia") != "":
		claves.append(c[d.decision("noticia")])
	match d.decision("celular_cami"):
		"guardo":
			claves.append(c.guardo if dd.get("jue_bajo", false) else c.guardo_sin_bajar)
		"tiro":
			claves.append(c.tiro)
		"sin_mirar":
			# Abrió el armario y no bajó: lo tuvo en la mano. «No abrí.» no sería verdad.
			if dd.get("jue_abrio", false):
				claves.append(c.guardo_sin_bajar)
			elif dd.get("jue_alarma", false):
				claves.append(c.sin_mirar)
	if dd.get("jue_irma", false):
		claves.append(c.pregunta)
	claves.append(c.fin)
	return claves


# --- Saltos: lo que el día habría dejado ------------------------------------------------


## Lo que vale desde que empieza el jueves. Devuelve true si recién lo puso.
## Cada clave se escribe como la escribe su dueño al jugar (con punto o entre corchetes): el guardado
## distingue una de otra, y saltar al mismo punto tiene que dar los mismos datos que jugarlo.
func _base(dd: Dictionary) -> bool:
	if not dd.get("sms") is Dictionary:
		dd.sms = {}
	if not dd.get("sms_envio") is Dictionary:
		dd.sms_envio = {}
	if not dd.get("sms_espera") is Array:
		dd.sms_espera = []
	if not dd.get("nokio_prendido", false):
		# Desde la despedida de Sergio del martes, el Nokio está prendido. Lo que
		# esperaba con el aparato apagado ya entró.
		dd.nokio_prendido = true
		dd.nokio_prendio = "guion"
		for id in dd.sms_espera:
			if not dd.sms.has(id):
				dd.sms[id] = "nuevo"
		dd.sms_espera.clear()
	if dd.get("jue_empezo", false):
		return false
	dd.jue_empezo = true
	# La linterna que prestó Sergio gastó las pilas ayer, en el monte.
	if str(dd.get("linterna", "")) != "perdida":
		dd.linterna = "tiene"
	dd.linterna_pilas = 0.0
	dd["nico_mochila"] = "armario"
	dd["nico_mochila_abierta"] = false
	return true


func _orden() -> Array:
	var lista := []
	for tramo in PASOS:
		for f in PASOS[tramo]:
			lista.append(f[0])
	return lista


func _anotar_susto(dd: Dictionary, id: String):
	if not dd.get("sustos") is Dictionary:
		dd.sustos = {}
	if not dd.sustos.has(id):
		dd.sustos[id] = [2, Tramos.reloj(SUSTOS[id][1]), SUSTOS[id][0]]


func _anotar_rastro(dd: Dictionary, id: String, valor: int):
	if not dd.get("acecho") is Dictionary:
		dd["acecho"] = {}
	dd.acecho[id] = valor
	_anotar_susto(dd, id)


## Sólo llena «datos»: el jueves como queda cuando cada paso se resuelve solo, con las decisiones del
## perfil. Dentro de la misión del generador y de la bajada al paredón, como queda al llegar jugando.
func saltar(id: String, hasta: String, banderas: Dictionary):
	super(id, hasta, banderas)
	var dd: Dictionary = d.datos
	var orden := _orden()
	var llega: int = orden.size() if id == "" else orden.find(hasta)
	if llega < 0 or (id != "" and not PASOS.has(id)):
		return
	var entero := id == ""
	_base(dd)
	var sms: Dictionary = dd.sms
	if llega > orden.find("sms"):
		for mensaje in _mensajes_turno(dd):
			if not sms.has(mensaje):
				sms[mensaje] = "nuevo"
	if llega > orden.find("sergio_se_va") and not sms.has("mama_jueves_silencio"):
		sms["mama_jueves_silencio"] = "nuevo"
	# El corte: en el salto al tramo la estación ya está a oscuras.
	if llega >= orden.find("corte"):
		dd.corriente = "corte"
		dd.generador = {
			"candado": true, "puerta": false, "nafta": false, "cebador": false, "pilar": true, "roto": false
		}
	if llega > orden.find("pilas"):
		dd.jue_pilas = true
		dd.linterna_pilas = 1.0
	if llega > orden.find("casilla"):
		dd.generador["puerta"] = true
		_anotar_susto(dd, "jue_candado")
	if llega > orden.find("arrancar"):
		dd.generador["nafta"] = true
		dd.generador["cebador"] = true
		dd.corriente = "generador"
		dd.jue_generador = "tarde"
	if llega > orden.find("tele"):
		dd.jue_tele = str(dd.decisiones.get("noticia", "mudo")) != "mudo"
	if llega > orden.find("sms_foto") and not sms.has("mama_jueves_foto"):
		sms["mama_jueves_foto"] = "nuevo"
	if llega > orden.find("alarma"):
		dd.jue_alarma = true
		_anotar_susto(dd, "jue_alarma")
		if hasta in ["mochila", "paredon"]:
			# A mitad de la bajada todavía no eligió.
			dd.decisiones.erase("celular_cami")
			dd.jue_abrio = true
			if hasta == "paredon":
				dd["nico_mochila_abierta"] = true
				dd["celular_cami_donde"] = "encima"
				_anotar_rastro(dd, "pisadas_sendero", 1)
		elif str(dd.decisiones.get("celular_cami", "sin_mirar")) != "sin_mirar":
			dd.jue_abrio = true
			dd.jue_bajo = true
			dd["nico_mochila_abierta"] = true
			dd["celular_cami_donde"] = "tajamar" if dd.decisiones.celular_cami == "tiro" else "mochila"
			_anotar_rastro(dd, "pisadas_sendero", 1)
	if entero:
		# El cierre: el generador apagado, la llave del pilar arriba y la mochila al hombro.
		dd.generador["pilar"] = false
		dd.corriente = "red"
		dd.jue_pilar = true
		_anotar_rastro(dd, "pilar", 2)
		dd["nico_mochila"] = "hombro"
		dd["nico_mochila_abierta"] = false
