extends Node
const Copy = preload("res://copy.gd")
## Director de las dos visitas. Cada etapa tiene una condición jugable de salida.
signal cambio_etapa(nombre: String)
signal eleccion(detalle: String)
## Una fila de telemetría de ritmo: segundos jugados, hora, etapa y evento.
signal medida(fila: String)
var ensayo := false
var alarma_ensayo := true
var partida := "user://turno02.cfg"
const CONDUCTOR = Vector3(4.25, 0, -9.35)
const PLAYA = Vector3(4.12, 0, -6.65)
const VIDRIO = Vector3(-1.46, 0, -4.61)
const CHAPA = Vector3(9.32, 0, 2.05)
const FIJO = Vector3(1.18, 1.15, 2.24)
const MONITOR = Vector3(-1.51, 1.36, 2.24)
const MOSTRADOR = Vector3(.08, 0, 1.13)
## Donde espera Sergio para el relevo, del lado del cliente.
const SERGIO = Vector3(.3, 0, 1.15)
## Paño de vidrio del frente, a la derecha de la entrada: ahí se pega el hombre.
const PANO = Vector3(1.8, 0, -4.35)
## Detrás del mostrador, junto al fijo.
const TELEFONO = Vector3(1.25, 0, 3.05)
## La historia avanza con la lista, no con el reloj: Mariana llega cuando están la basura
## y el piso, y el cierre de las 02:05, cuando además están la reposición y los tanques.
## El tramo de tareas respira un mínimo aunque la lista ya esté hecha.
const MINIMO_TURNO := 300.0
const DESCANSO := 170.0
const MINIMO_TAREAS := 330.0
## Respiro después de cada tarea: nada nuevo pasa mientras corre.
const RESPIRO := 40.0
## Director de ritmo (ver `pulso`): los pisos y el respiro se estiran un poco para quien va apurado
## y se achican para quien ya lleva mucho en el tramo o está quieto con la lista a medias.
## Nadie espera de más ni se apura sin querer.
const PULSO_APURADO := 1.15
const PULSO_TOPE := .65
## Va apurado quien terminó la parte de la lista del tramo antes de esta fracción del piso.
const APURADO := .6
## Pasado el piso, cuánto más (en fracción del piso) hasta comprimir del todo.
const PULSO_LARGO := .6
## Segundos quieto con la lista a medias: desde el primero se empieza a comprimir y en el segundo, al tope.
const PULSO_QUIETO := Vector2(25.0, 120.0)
## Hasta dónde se arrastra la hora de pantalla sin lo de antes de que venga gente (01:12).
const TOPE_TURNO := 72.0
## Hora muerta: el camionero llega a los tantos segundos de tareas, y el fijo suena
## si la lista no avanza (Sergio) o, con la lista hecha y el camionero ido, antes del cierre
## (número equivocado). El cierre espera que haya sonado el fijo.
const CLIENTE_DESDE := 75.0
const LISTA_TRABADA := 200.0
const EQUIVOCADO := 90.0
const TIMBRE := 22.0
const SILENCIO_0329 := 11.0
const DEMORA_GOLPES := 5.0
## 03:12: pasos, una camioneta que para en el acceso, una puerta y recién ahí el Renault (ver CLIMAX-1.0.1.md).
const PASOS_0312 := 3.0
const CAMIONETA_0312 := 7.0
const PUERTA_0312 := 11.0
const PARTIDA := 16.0
const REGRESO := 6.0
## Sin mirar el CRT, la etapa del monitor sigue sola después de este rato (las dos insistencias ya pasaron).
const MONITOR_ESPERA := 35.0
## Mirar el playón por el vidrio este tiempo también alcanza: no hay nada y la noche sigue.
const MONITOR_VIDRIO := 2.0
const RONDA := 24.0
## Lo que hace el hombre en la ronda para que no sea espera muerta: mira al depósito y vuelve a mirar a Nico.
const RONDA_MIRA := 10.0
const RONDA_MANOS := 20.0
const RETIRADA := 18.0
## Con Mariana adentro, el hombre rodea el local hasta la chapa antes de irse.
const RETIRADA_VALE := 3.0
const RETIRADA_RELOJ := 8.0
const RETIRADA_RODEA := 13.0
const RETIRADA_GOLPES := 4.0
const RETIRADA_VOZ := 9.0
const RETIRADA_LARGA := 65.0
const RODEO_IDA := [
	Vector3(4.8, 0, -5.4),
	Vector3(10.9, 0, -5.4),
	Vector3(12.9, 0, -4.6),
	Vector3(12.9, 0, .4),
	Vector3(9.43, 0, 1.36),
	CHAPA
]
const RODEO_VUELTA := [Vector3(12.9, 0, .4), Vector3(12.9, 0, -4.6), Vector3(10.9, 0, -5.6), PLAYA, CONDUCTOR]
## La vida de Mariana en la hora muerta: del Renault a la ventanilla, de ahí al baño y de vuelta.
const PUERTA_RENAULT := Vector3(-9.75, 0, -1.4)
const PUERTA_BANO := Vector3(11.3, 0, -.45)
const AL_VIDRIO := [Vector3(-8.6, 0, -3.2), Vector3(-6.0, 0, -5.4), Vector3(-2.6, 0, -5.6), VIDRIO]
const AL_BANO := [
	Vector3(4.8, 0, -5.4), Vector3(10.9, 0, -5.4), Vector3(12.9, 0, -4.6), Vector3(12.9, 0, -.2), PUERTA_BANO
]
const AL_RENAULT := [
	Vector3(12.9, 0, -.2),
	Vector3(12.9, 0, -4.6),
	Vector3(10.9, 0, -5.6),
	Vector3(-2.6, 0, -5.8),
	Vector3(-6.0, 0, -5.4),
	Vector3(-8.6, 0, -3.2),
	PUERTA_RENAULT
]
const VIDA_BAJA := 5.0
const VIDA_VENTANILLA := 25.0
const VIDA_ADENTRO := 12.0
## El papelito de Sergio, pegado con cinta al lado del fijo.
const NUMEROS := Vector3(1.49, 1.016, 2.36)
const CLIENTE_ENTRADA := Vector3(-15.0, 0, -15.6)
const CLIENTE_CAMINO := [Vector3(-6.0, 0, -9.5), Vector3(-2.6, 0, -6.0)]
const CAMIONETA := Vector3(-26, 1.0, -17.9)
## Redes del clímax: si Nico no vuelve a la ventanilla a las 03:27, el hombre se cansa de preguntar a los
## DUDA_RED segundos, o a los DUDA_ESCONDIDO si Nico se metió lejos del vidrio. En el arqueo, quedarse
## quieto también termina el turno: a los ARQUEO_SOLO segundos aclara solo.
const DUDA_RED := 120.0
const DUDA_ESCONDIDO := 30.0
const ARQUEO_SOLO := 150.0
## Las veces que el mundo insiste antes de seguir solo (ver `insistir`).
const INSISTE_HASTA := 3
## Guardado automático en user://turno02.cfg. Un solo archivo con el último punto: después del relevo,
## después del descanso de Mariana, antes de las 03:12 y a las 03:29, antes de los golpes.
const GUARDADO := 2
const PUNTOS := ["turno", "tareas", "salto", "espera"]
## Lo que se decidió en la noche y cruza el guardado. Lo que sumen otros sistemas va en `marcas`,
## que se guarda entero.
const BANDERAS := [
	"programada",
	"sono",
	"conto",
	"callado",
	"revelo_el",
	"encaro",
	"charla_viaje",
	"charla_hermana",
	"ofreci_fijo",
	"camara_puerta",
	"mirado_renault",
	"consulte_vale",
	"le_pregunte",
	"anuncie_relevo",
	"protegi_vale",
	"pidio",
	"abrio",
	"intentos"
]
## Climax: desde el fijo se puede pedir ayuda en estas etapas.
const PEDIR_AYUDA := ["duda", "espera", "alarma", "golpes", "entrada", "refugio", "ayuda", "arqueo"]
var OBJETIVOS = {
	"relevo": Copy.t("objetivo.relevo"),
	"turno": Copy.t("objetivo.turno"),
	"llega": Copy.t("objetivo.llega"),
	"saludo": Copy.t("objetivo.saludo"),
	"importe": Copy.t("objetivo.importe"),
	"cargando": Copy.t("objetivo.cargando"),
	"pico": Copy.t("objetivo.pico"),
	"patente": Copy.t("objetivo.patente"),
	"caja": Copy.t("objetivo.caja"),
	"ticket": Copy.t("objetivo.ticket"),
	"favor": Copy.t("objetivo.favor"),
	"descanso": Copy.t("objetivo.descanso"),
	"ruben": Copy.t("objetivo.ruben"),
	"envases": Copy.t("objetivo.envases"),
	"tareas": Copy.t("objetivo.tareas"),
	"cierre": Copy.t("objetivo.cierre"),
	"partida": Copy.t("objetivo.partida"),
	"monitor": Copy.t("objetivo.monitor"),
	"regresa": Copy.t("objetivo.regresa"),
	"visita": Copy.t("objetivo.visita"),
	"agua": Copy.t("objetivo.agua"),
	"termo": Copy.t("objetivo.termo"),
	"llamada": Copy.t("objetivo.llamada"),
	"perdida": Copy.t("objetivo.perdida"),
	"duda": Copy.t("objetivo.duda"),
	"espera": Copy.t("objetivo.espera"),
	"alarma": Copy.t("objetivo.alarma"),
	"golpes": Copy.t("objetivo.golpes"),
	"entrada": Copy.t("objetivo.entrada"),
	"refugio": Copy.t("objetivo.refugio"),
	"ayuda": Copy.t("objetivo.ayuda"),
	"retirada": Copy.t("objetivo.retirada"),
	"planilla": Copy.t("objetivo.planilla"),
	"arqueo": Copy.t("objetivo.arqueo"),
	"fin": Copy.t("objetivo.fin")
}
var j
var ui
var gente
var playa
var audio
var hud
var etapa := "inicio"
var reloj := 0.0
var activo := false
var tocando := false
var programada := false
var sono := false
var conto := false
var digitos := ""
var pendiente := ""
var quien := ""
var tramo := 0
var caja_envases: Node3D
var proximo_aviso := 0.0
var intentos := 0
## Cómo estaba la puerta de chapa cuando la figura del monitor llegó al costado: "", "abierta" o "cerrada".
var camara_puerta := ""
## Insistencias diegéticas del monitor (como mucho dos) y segundos mirando el playón por el vidrio.
var monitor_avisos := 0
var monitor_vidrio := 0.0
## Segundos de respiro después de cada tarea: nada nuevo pasa mientras corre.
var calma := 0.0
## Director de ritmo: cuándo quedó la lista del tramo, cuánto estuvo quieto Nico con la lista a medias
## y el pulso con que terminó el turno (el descanso lo hereda, nunca más largo).
var lista_en := -1.0
var quieto_lista := 0.0
var pulso_turno := 1.0
var manos_desde := -1.0
var marca := 0.0
## Hora de ficción en minutos desde la medianoche. Avanza sola, sin saltos.
var minutos := 48.0
## El hombre y lo que se dijo por la ventanilla.
var charla_viaje := false
var mirado_renault := false
var consulte_vale := false
var le_pregunte := false
var anuncie_relevo := false
var protegi_vale := false
var callado := false
var revelo_el := false
var encaro := false
## Mariana despierta en la hora muerta: baja, golpea la ventanilla, va al baño y vuelve al Renault.
## Lo que se habló ahí vuelve por el fijo a las 03:23 y en las cartas del final.
var vida := ""
var demora_trueno := 0.0
var vida_t := 0.0
var charla_hermana := false
var ofreci_fijo := false
## A quién se llamó desde el fijo: "", "comisaria", "sergio" o "mariana".
var pidio := ""
var abrio := false
## Banderas de otros paquetes que cruzan el guardado: {nombre: valor} con tipos simples.
var marcas := {}
## Veces que insistió el mundo en esta etapa, y segundos de Nico lejos del vidrio a las 03:27.
var insistencias := 0
var lejos := 0.0
## Hora del punto guardado que ofrece la portada ("" sin partida), y si se tiró uno que no se entendía.
var retomar_hora := ""
var descartado := false
## Carteles del final: [hora, frase] o ["diario"].
var cartas: Array = []
var fin_carta := 0.0
var final_nombre := ""
var final_frase := ""
var planilla: Area3D
var birome: MeshInstance3D
var reposo_birome: Transform3D
var tareas_ensayo := {}
var pista_ensayo := false
var mostrador_ensayo := {}
var mate_ensayo := {}
var hallazgos_ensayo := []
var inquietud_ensayo := {}
## El camionero de la hora muerta: "", "camina", "espera", "busca", "cobrar", "charla", "se_va" o "listo".
## Pide por la ventanilla, Nico le pone lo que pidió en la bandeja, él deja la plata,
## Nico la guarda en el cajón y le da el vuelto. Recién ahí comenta la camioneta.
var cliente := ""
var cliente_t := 0.0
## Lo que pide: un atado de Derbi y una Cola-Coca de litro y medio. Paga con diez pesos. La caja trabaja en centavos.
const PEDIDO := ["derbi", "cola_coca"]
const PRECIO := 670
const BILLETE := 1000
## El fijo antes de las dos: quién llama mientras suena ("sergio" o "equivocado").
var llama := ""
var timbre := 0.0
var llamadas := {}
## Segundos sin tachar nada de la lista, en el turno y en las tareas.
var sin_avance := 0.0
## Telemetría de ritmo: CSV en user:// con una fila por etapa, tarea y visita.
var ritmo := "user://ritmo.csv"
var sesion := ""
var jugado := 0.0
var marcas_ritmo: Array = []
## Relato de entrada, a máquina. Nico cuenta desde después: por eso el pasado.
var INTRO_CABEZA := Copy.t("intro.cabeza")
var INTRO := Copy.t("intro.relato")
var intro_listo := -1.0
var intro_seguir := false
const CARTEL := 6.0


func preparar(juego, actores, pantallas):
	j = juego
	gente = actores
	ui = pantallas
	playa = j.playa
	audio = j.sonido
	hud = j.hud
	# Las pruebas que recargan la escena guardan aparte, sin tocar la partida de verdad.
	partida = j.get_tree().get_meta(&"tn_partida", partida)
	ritmo = j.get_tree().get_meta(&"tn_ritmo", ritmo)
	ui.aceptada.connect(responder)
	ui.saltar_corte.connect(saltar_cartel)
	ui.relato_fin.connect(
		func():
			if j and j.desvio.activo:
				j.desvio.seguir()
			elif etapa == "intro":
				intro_seguir = true
	)
	j.tareas.hecha.connect(
		func(id):
			sin_avance = 0.0
			medir("tarea:" + id)
			# La parte de la lista que este tramo esperaba ya está: desde acá corre la calma.
			if etapa in ["turno", "tareas"] and j.tareas.tramo(id) in [etapa, "turno"] and j.tareas.obligatorias(etapa):
				if lista_en < 0.0:
					lista_en = reloj
				medir("lista:" + etapa)
			calma = respiro()
	)
	ui.pip.connect(audio.voz)
	# La boca de quien habla sigue cada sílaba; si Nico se les viene encima, reaccionan.
	ui.pip.connect(func(_voz): gente.silaba(quien))
	gente.atento(j.nico.cam, func(): return j.objetos.mano, reacciona)
	gente.reaccion.connect(comentar)
	ui.tecla_celular.connect(teclear)
	# En la portada, Esc no cierra el juego: lleva el cursor a «Salir».
	ui.atras.connect(
		func():
			if ui.modo == "inicio":
				ui.apuntar(ui.opciones.size() - 1)
			else:
				j.poner_pausa(true)
	)
	caja_envases = Node3D.new()
	j.mundo.add_child(caja_envases)
	caja_envases.position = Vector3(9.38, 0, 1.58)
	j.g.box(caja_envases, Vector3(0, .15, 0), Vector3(.51, .3, .37), "#893729")
	for x in [-.18, -.06, .06, .18]:
		for z in [-.11, 0, .11]:
			j.g.cyl(caja_envases, Vector3(x, .31, z), .05, .12, "#274337")
			j.g.cyl(caja_envases, Vector3(x, .403, z), .023, .09, "#315342")
	caja_envases.hide()
	# La planilla de relevo: Sergio firmó arriba, Nico firma abajo a la mañana.
	var hoja := Node3D.new()
	j.mundo.add_child(hoja)
	hoja.position = Vector3(.86, 1.015, 2.6)
	hoja.rotation.y = 1.48
	j.g.box(hoja, Vector3.ZERO, Vector3(.21, .002, .29), "#efe6cc")
	for i in 5:
		j.g.box(
			hoja,
			Vector3(-.075 + i * .035, .0012, -.02 if i % 2 else -.04),
			Vector3(.006, .0005, .19 if i % 2 else .15),
			"#6f6252"
		)
	birome = j.g.cyl(hoja, Vector3(.12, .007, .02), .006, .13, "#1f3f8a")
	birome.rotation.x = PI / 2
	reposo_birome = birome.transform
	planilla = j.g.action(
		j.mundo, Vector3(.86, 1.05, 2.6), Vector3(.34, .12, .26), "planilla_relevo", Copy.t("final.prompt.planilla")
	)
	# Los dos números de Sergio, en un papelito pegado con cinta al lado del fijo. Nada lo anuncia:
	# quien lo lee sabe a quién preguntarle por el vale, y a las 03:30 sabe a quién llamar.
	var papel := Node3D.new()
	j.mundo.add_child(papel)
	papel.position = NUMEROS
	papel.rotation.y = -.12
	j.g.box(papel, Vector3.ZERO, Vector3(.1, .002, .13), "#ece3c4")
	for i in 4:
		j.g.box(papel, Vector3(-.01, .0012, -.04 + i * .027), Vector3(.064 - (i % 2) * .02, .0005, .005), "#2a3b78")
	j.g.box(papel, Vector3(0, .0016, .058), Vector3(.07, .0008, .022), "#d4cdaa")
	j.g.action(
		j.mundo, NUMEROS + Vector3(0, .03, 0), Vector3(.16, .08, .18), "numeros", Copy.t("mariana.numeros.prompt")
	)


func saltar_cartel():
	if j and j.desvio.activo:
		j.desvio.seguir()
		return
	if etapa == "fin" and ui.modo == "corte":
		reloj = maxf(reloj, fin_carta)


func cursor(visible: bool):
	if visible:
		j.tareas.frotando = false
	if not j.prueba:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if visible else Input.MOUSE_MODE_CAPTURED
	j.nico.enfocar = false
	j.blanco = null


func portada():
	var datos := leer_partida()
	retomar_hora = str(datos.get_value("partida", "hora", "03:12")) if datos else ""
	ui.retomar = Copy.t("portada.retomar", {"hora": retomar_hora}) if datos else ""
	ui.portada(datos != null)
	if descartado:
		ui.rotulo(Copy.t("portada.guardado_descartado"), 72, 620, 640, 20, 12, ui.COBRE)
	hud.visible = false
	cursor(true)
	j.titulo.empezar()


func jugar():
	if ui.modo == "dialogo":
		j.conversacion.terminar()
	# El relato leído entero da paso a la noche con un plano de entrada, no con un corte.
	var entrar: bool = etapa == "intro" and ui.modo == "corte" and ui.relato_listo
	j.titulo.parar()
	ui.limpiar()
	hud.visible = true
	cursor(false)
	if entrar:
		j.titulo.entrada()


func elegir_modo(opcion: String):
	if j.carga:
		return
	if ui.instantaneo or DisplayServer.get_name() == "headless" or opcion in [Copy.t("portada.ajustes"), Copy.t("portada.salir")]:
		_entrar_modo(opcion)
		return
	j.abrir_carga()
	await j.carga.tramo(Copy.t("carga.turno"), .2)
	_entrar_modo(opcion)
	await j.carga.tramo(Copy.t("carga.lista"), 1.)
	j.cerrar_carga()


func _entrar_modo(opcion: String):
	if opcion in [Copy.t("desvio.inicio"), Copy.t("desvio.continuar")]:
		j.desvio.empezar(opcion == Copy.t("desvio.continuar"))
		return
	if opcion == Copy.t("portada.ajustes"):
		j.ajustes.abrir()
		return
	if opcion == Copy.t("portada.salir"):
		hud.confirmar(j.salir)
		return
	jugar()
	if opcion == Copy.t("portada.explorar_estacion"):
		hud.aviso(Copy.t("guia.explorar.teclas", {"movimiento": j.nico.movimiento}), 6)
	else:
		activo = true
		hud.atajos(true)
		playa.estacionar("ruta")
		j.local.venta(false, false)
		playa.campera(false)
		playa.carga(0)
		# La fecha sola choca si dos partidas empiezan en el mismo segundo (o se juntan CSV de varias personas).
		sesion = Time.get_datetime_string_from_system() + "-%04x" % (randi() % 0x10000)
		jugado = 0.0
		pulso_turno = 1.0
		marcas_ritmo.clear()
		medir("sesion:" + j.registro.cabecera(j))
		if retomar_hora != "" and opcion == ui.retomar:
			retomar()
		else:
			fijar_hora("00:48")
			cambio("intro")
			intro_listo = -1.0
			intro_seguir = false
			ui.relato(INTRO_CABEZA, INTRO)


func cambio(nueva: String, hora: String = "", nota: String = ""):
	if j.edificio.sin_luz:
		corte_shop(false)
	var etapa_antes := etapa
	if etapa_antes == "turno" and nueva != "turno":
		pulso_turno = pulso("turno")
	etapa = nueva
	manos_desde = -1.0
	reloj = 0
	tramo = 0
	proximo_aviso = 10 if nueva == "monitor" else 40
	if hora != "":
		fijar_hora(hora)
	# Cada tramo de la lista tiene sus llamadas: hasta dos de Sergio y, después de Rubén, el equivocado.
	if nueva == "saludo":
		charla_viaje = false
		mirado_renault = false
		consulte_vale = false
		charla_hermana = false
		ofreci_fijo = false
		vida = ""
	if nueva == "termo":
		le_pregunte = false
	if nueva == "monitor":
		camara_puerta = ""
		monitor_avisos = 0
		monitor_vidrio = 0.0
	if nueva == "tareas":
		atraso = 0
		llamadas.clear()
	if nueva in ["turno", "tareas"]:
		sin_avance = 0.0
	# Si la parte de la lista de este tramo ya estaba hecha, llegó sobrado.
	lista_en = 0.0 if nueva in ["turno", "tareas"] and j.tareas.obligatorias(nueva) else -1.0
	quieto_lista = 0.0
	insistencias = 0
	lejos = 0.0
	medir("etapa")
	# La lista hecha fuera del orden del papel también cuenta: si el tramo llega con todo hecho, se anota acá.
	if nueva in ["turno", "tareas"] and j.tareas.obligatorias(nueva):
		medir("lista:" + nueva)
	cambio_etapa.emit(etapa)
	ambientar(etapa)
	if nota != "":
		hud.aviso(nota, 5.4)
	else:
		hud.tiempo = 0.0
	# El único enganche del guardado automático: cada punto se guarda al entrar en su etapa.
	if activo and nueva in PUNTOS:
		guardar(nueva)


## Desde las 03:12 no hay recordatorios: el jugador decide con lo que ve y escucha.
## Tampoco en el arqueo: nadie empuja a Nico a terminar el turno. Si alguien se traba,
## el mundo insiste (ver `insistir`), nunca un objetivo.
const SIN_AVISO := [
	"partida",
	"monitor",
	"regresa",
	"visita",
	"agua",
	"termo",
	"llamada",
	"perdida",
	"duda",
	"espera",
	"alarma",
	"golpes",
	"entrada",
	"refugio",
	"ayuda",
	"retirada",
	"planilla",
	"arqueo",
	"fin"
]
## Después de las 02:05 Tab muestra la lista de Sergio como quedó, nada más.
const SOLO_LISTA := ["turno", "tareas", "cierre", "salto"]


func fijar_hora(hora: String):
	hud.reloj.text = hora
	var partes := hora.split(":")
	if partes.size() == 2:
		minutos = int(partes[0]) * 60 + int(partes[1])


## Lleva la hora de pantalla hacia `hasta` para llegar cuando el reloj de juego toque `meta`.
## Nunca retrocede ni salta: como mucho apura el paso cuando falta poco.
func correr_hora(dt: float, hasta: float, meta: float):
	var resto := hasta - minutos
	if resto <= 0.0:
		return
	var ritmo := maxf(resto / maxf(meta - reloj, 12.0), 25.0 / 540.0)
	minutos = minf(hasta, minutos + ritmo * dt)
	var m := int(minutos)
	hud.reloj.text = "%02d:%02d" % [m / 60 % 24, m % 60]


## Nico no está en medio de nada: sin herramienta ni objeto en la mano.
func libre() -> bool:
	return j.objetos.mano == null and not j.tareas.frotando


## El margen empieza cuando la escena ya puede avanzar. Tener el mate en la mano
## no debe congelar la noche ni hacer que le saquemos nada al jugador. El director lo estira
## para quien viene apurado; nunca lo acorta: lo que Nico tiene en la mano no se lo apuramos.
func puede_avanzar(listo: bool, margen: float) -> bool:
	if not listo:
		manos_desde = -1.0
		return false
	if manos_desde < 0.0:
		manos_desde = reloj
	return libre() or reloj - manos_desde >= margen * maxf(pulso(), 1.0)


## Director de ritmo. Cuánto se estiran (más de 1) o se achican (menos de 1) el piso del tramo, el
## descanso y el respiro según cómo viene este jugador:
##   · terminó la parte de la lista del tramo antes del APURADO del piso: PULSO_APURADO, un poco más
##     de aire antes de que llegue gente;
##   · ya pasó el piso de largo o estuvo quieto con la lista a medias: baja hasta PULSO_TOPE, lo que
##     sigue llega antes. Gana la compresión mayor de las dos.
## El descanso hereda el pulso del turno, pero nunca dura más que DESCANSO.
func pulso(tramo: String = "") -> float:
	if tramo == "":
		tramo = etapa
	if tramo == "descanso":
		return minf(pulso_turno, 1.0)
	if tramo not in ["turno", "tareas"] or tramo != etapa:
		return 1.0
	var base := MINIMO_TURNO if tramo == "turno" else MINIMO_TAREAS
	var f := PULSO_APURADO if lista_en >= 0.0 and lista_en < base * APURADO else 1.0
	var largo := clampf((reloj - base * f) / (base * PULSO_LARGO), 0.0, 1.0)
	var trabado := clampf((quieto_lista - PULSO_QUIETO.x) / (PULSO_QUIETO.y - PULSO_QUIETO.x), 0.0, 1.0)
	return lerpf(f, PULSO_TOPE, maxf(largo, trabado))


## El piso del tramo con el pulso de este jugador.
func piso(tramo: String) -> float:
	var base: float = {"turno": MINIMO_TURNO, "descanso": DESCANSO, "tareas": MINIMO_TAREAS}.get(tramo, 0.0)
	return base * pulso(tramo)


## El respiro después de una tarea, con el pulso del tramo.
func respiro() -> float:
	return RESPIRO * pulso()


## Quieto con la parte de la lista del tramo a medias: ni caminando ni trabajando.
func contar_quieto(dt: float):
	if etapa not in ["turno", "tareas"] or j.tareas.obligatorias(etapa):
		return
	if j.tareas.frotando or j.nico.velocity.length() > .3:
		return
	quieto_lista += dt


## Música de tensión por etapa: [capa, golpe sin posición, tubos que fallan]. La música no anticipa: a las
## 03:12 suenan el portazo y el Renault que se va, y la capa entra recién con el monitor, cuando Nico ya vio
## que no está. A las 03:30 suena la alarma (si quedó puesta); el corazón se acelera después, no antes.
const CLIMA := {
	"partida": ["", "", false],
	"monitor": ["tension_drone", "", true],
	"regresa": ["", "", false],
	"visita": ["tension_cuerdas", "", true],
	"agua": ["tension_cuerdas", "", true],
	"termo": ["tension_cuerdas", "", true],
	"llamada": ["tension_pulso", "", true],
	"perdida": ["tension_pulso", "respiracion", true],
	"duda": ["tension_pulso", "", true],
	"espera": ["", "", false],
	"alarma": ["", "", true],
	"golpes": ["", "", false],
	"entrada": ["tension_pulso", "respiracion", true],
	"refugio": ["tension_drone", "", true],
	"ayuda": ["tension_drone", "", true],
	"retirada": ["tension_pulso", "", true],
	"arqueo": ["tension_drone", "", false],
	"fin": ["", "silencio_corte", false],
}


func ambientar(nueva: String):
	var clima: Array = CLIMA.get(nueva, ["", "", false])
	audio.tension(clima[0])
	audio.tubos_tensos(clima[2])
	audio.escucha(nueva)
	if clima[1] != "":
		audio.cuerpo(clima[1])
	if nueva == "espera":
		audio.play_fx("pasos_afuera", Vector3(11.5, .3, -5.2))
	if nueva == "golpes":
		audio.play_fx("puerta_tension", CHAPA + Vector3.UP)
	# El latido llega después del despertador, como respuesta del cuerpo. Sin alarma, no hay nada que anticipar.
	if nueva == "alarma" and tocando:
		j.temporizador(1.6).connect(
			func():
				if etapa == "alarma" and tocando:
					audio.cuerpo("latido_rapido")
		)
	# El tiempo acompaña: crece la tormenta al volver el Renault, un relámpago muestra al hombre
	# en el vidrio, el viento se corta antes de los golpes y al amanecer queda llovizna.
	var clima_turno = j.get("clima")
	if clima_turno:
		match nueva:
			"partida":
				clima_turno.forzar("tormenta", 420.0)
			"visita":
				clima_turno.relampago(true)
			"espera":
				clima_turno.silencio(SILENCIO_0329)
			"retirada", "arqueo":
				clima_turno.forzar("llovizna", 600.0)
	# Chiquito lo nota antes que Nico: ladra cuando vuelve el Renault, gruñe al hombre en la ventanilla
	# y a las 03:29 ladra hacia la chapa y se calla de golpe. Ese silencio es la señal.
	var perro = j.get("perro")
	if perro:
		match nueva:
			"partida":
				perro.modo("inquieto")
			"regresa":
				perro.modo("inquieto")
				perro.ladrar_hacia(CONDUCTOR, 3)
			"visita":
				perro.ladrar_hacia(VIDRIO, 0)
			"espera":
				perro.ladrar_hacia(CHAPA, 6)
				j.temporizador(2.6).connect(
					func():
						if etapa in ["espera", "alarma"]:
							perro.esconderse()
				)
			"retirada":
				perro.modo("libre")
	# La radio del mostrador se ensucia con la tormenta, se pierde cuando llega el hombre y a las 03:29
	# se corta del todo, junto con el perro y el viento. Cuando el Renault se va, vuelve Radio Ruta.
	# Si él sigue en el vidrio, queda muda.
	var radio = audio.get("radio")
	if radio:
		match nueva:
			"partida":
				radio.interferencia(.3, 45.0)
			"monitor":
				radio.interferencia(.5, 30.0)
			"regresa":
				radio.interferencia(.8, 10.0)
			"visita", "agua", "termo", "llamada", "perdida", "duda":
				radio.interferencia(1.0, 6.0)
			"espera", "alarma", "golpes", "entrada", "refugio", "ayuda", "retirada", "arqueo":
				radio.cortar(true)
			"planilla":
				radio.cortar(false)
				radio.interferencia(0.0, 6.0)
				if radio.encendida:
					radio.estacion(0)
					j.temporizador(7.0).connect(
						func():
							if etapa == "planilla" and radio.encendida and radio.actual() == 0:
								hud.aviso(Copy.t("final.radio_0341"), 5.0)
					)
			"fin":
				pass
			_:
				radio.cortar(false)
				radio.interferencia(0.0)


## Durante el corte de la cámara Nico puede correr la chapa un palmo para mirar.
## El hueco es menor que el diámetro de Nico. El cerrojo sigue puesto hasta los golpes.
const RENDIJA := .29


func tantear_chapa():
	var puerta: Dictionary = j.edificio.puertas.servicio
	var recorrido: float = puerta.destino
	# mover() toma el destino al crear la animación. Se conserva la apertura completa
	# de Rubén y Mariana, y al cerrar se respeta la misma detección de obstáculos.
	puerta.destino = RENDIJA
	j.accion_puerta("servicio")
	puerta.destino = recorrido


## La figura del monitor llegó a la chapa: queda anotado cómo estaba la puerta (la marca `camara`).
func puerta_de_la_camara(abierta_entonces: bool):
	camara_puerta = "abierta" if abierta_entonces else "cerrada"
	if hud.tiempo <= .3 and j.lectura == "":
		hud.aviso(Copy.t("camara.ripio") if abierta_entonces else Copy.t("camara.picaporte"), 3.5)


## Nico, adentro del shop, mira el playón por el vidrio del frente y nada se lo tapa.
func mira_playon() -> bool:
	var cam: Camera3D = j.nico.cam
	if not is_instance_valid(cam) or not cam.is_inside_tree():
		return false
	var p := cam.global_position
	if absf(p.x) > 4.8 or p.z < -4.5 or p.z > 5.0:
		return false
	var f := -cam.global_basis.z
	if f.z > -.8 or absf(f.y) > .45:
		return false
	var lejos := p + f * ((-7.5 - p.z) / f.z)
	return gente.ve(p, lejos)


## Red para quien se traba en el clímax: no dice qué hacer, insiste lo que ya está pasando.
## A la tercera vez (INSISTE_HASTA) el mundo sigue sin Nico, como seguiría si él no estuviera.
func insistir():
	proximo_aviso += 13.0 if etapa == "monitor" else 45.0
	insistencias += 1
	var cansado := insistencias >= INSISTE_HASTA
	if insistencias == INSISTE_HASTA:
		medir("red:" + etapa)
	match etapa:
		"monitor":
			# Dos veces, y desde el mundo: el monitor que salta y unos pasos en el playón. Después, nada.
			monitor_avisos += 1
			if monitor_avisos == 1:
				audio.play_fx("clic", MONITOR)
				hud.aviso(Copy.t("madrugada.monitor_caja_imagen"), 4.5)
			elif monitor_avisos == 2:
				audio.play_fx("pasos_afuera", Vector3(2.5, .3, -6.2))
				hud.aviso(Copy.t("camara.insiste_pasos"), 4.0)
		"visita":
			if cansado:
				red_llamada()
				return
			audio.play_fx("nudillos", VIDRIO + Vector3.UP)
			hud.aviso(Copy.t("madrugada.golpes_ventanilla"), 3.0)
		"agua":
			if cansado:
				red_llamada()
				return
			audio.voz("hombre")
			hud.aviso(Copy.t("madrugada.agua_maestro"), 3.5)
		"termo":
			if tramo > 0:
				return
			if cansado:
				red_llamada()
				return
			audio.voz("hombre")
			hud.aviso(Copy.t("madrugada.maestro_termo"), 3.5)
		"perdida":
			# Nadie fue a la chapa: el hombre vuelve a golpear el vidrio y pregunta quién llamaba.
			if cansado:
				cambio("duda", "03:27")
				audio.play_fx("nudillos", VIDRIO + Vector3.UP)
				return
			# La voz del costado vuelve a llamar desde la chapa.
			audio.play_fx("nudillos", CHAPA + Vector3.UP)
			audio.voz("mariana")
			hud.aviso(Copy.t("madrugada.nico"), 3.0)
		"duda":
			# Pegado al vidrio, golpea y vuelve a preguntar. Si Nico no viene, se cansa (ver `avanzar`).
			audio.play_fx("nudillos", PANO + Vector3.UP * 1.4)
			audio.voz("hombre")
			hud.aviso(Copy.t("madrugada.duda.insiste"), 3.5)
		"golpes":
			# Con la ayuda pedida, quedarse quieto también es una decisión: llega la luz de la ruta.
			if pidio != "":
				caminar("mariana", [Vector3(11.15, 0, .4), Vector3(11.18, 0, -.57)], PI)
				cambio("retirada", "", Copy.t("madrugada.quede_quieto_escuche"))
				return
			# Sin ayuda y sin ir a la chapa es como dejarla cerrada: ella se aleja y él vuelve al vidrio.
			if cansado:
				caminar("mariana", [Vector3(11.15, 0, .4), Vector3(11.18, 0, -.57)], PI)
				audio.play_fx("nudillos", VIDRIO + Vector3.UP)
				gente.acercarse_vidrio("hombre", PANO)
				cambio("arqueo", "", Copy.t("madrugada.quieto"))
				return
			audio.play_fx("golpes", CHAPA + Vector3.UP)
			hud.aviso(Copy.t("madrugada.dos_golpes_puerta_2"), 3.0)
		"entrada":
			# Si Nico no cierra la chapa, la cierra ella (nunca sobre él).
			if cansado and tramo == 2:
				var puerta: Dictionary = j.edificio.puertas.servicio
				var fx: String = j.edificio.mover("servicio", j.nico.position, j.objetos)
				if fx != "" and fx.length() <= 10 and not puerta.abierta:
					audio.play_fx(fx, puerta.area.global_position)
					hud.aviso(Copy.t("madrugada.entrada.cerro_ella"), 3.5)
					return
			audio.voz("mariana")
			hud.aviso(Copy.t("madrugada.entrada.cerra"), 3.0)
		"refugio":
			# Si Nico está adentro y no le habla, le habla ella.
			if cansado and j.interior(j.nico.position):
				accion("mariana")
				return
			audio.voz("mariana")
			hud.aviso(Copy.t("madrugada.nico"), 3.0)
		"arqueo":
			audio.play_fx("nudillos", PANO + Vector3.UP)
			hud.aviso(Copy.t("madrugada.vidrio.arqueo"), 3.5)
		"planilla":
			proximo_aviso += 45.0
			hud.aviso(Copy.t("final.planilla_relevo_seguia"), 5.0)


## Si Nico no vuelve a la ventanilla entre las 03:17 y las 03:23, el hombre se queda mirando y suena el fijo.
func red_llamada():
	gente.vigilar("hombre", j.nico.cam, true)
	cambio("llamada", "03:23", Copy.t("telefono.suena"))
	audio.llamada(FIJO)


## Pasadas las 02:04 sin reponer o sin los tanques. La hora sigue a paso de madrugada hasta las 02:55
## (nunca toca las 03:12) y, en cada cuarto, la radio o Nico mismo la cantan.
var ATRASO := {
	135: [Copy.t("tareas.atraso.0215.hora"), Copy.t("tareas.atraso.0215.aviso")],
	150: [Copy.t("tareas.atraso.0230.hora"), Copy.t("tareas.atraso.0230.aviso")],
	165: [Copy.t("tareas.atraso.0245.hora"), Copy.t("tareas.atraso.0245.aviso")]
}
## A las tres menos cuarto Nico nombra solo lo que le falta.
var ATRASO_FALTA := {
	"reponer": Copy.t("tareas.atraso.0245.aviso.reponer"), "tanques": Copy.t("tareas.atraso.0245.aviso.tanques")
}
var atraso := 0


func atrasarse(dt: float):
	correr_hora(dt, 175.0, reloj + 9999.0)
	for m in ATRASO:
		if minutos < m or atraso >= m:
			continue
		atraso = m
		var radio = audio.get("radio")
		if radio and radio.encendida and radio.actual() == 0:
			hud.aviso(Copy.t("tareas.atraso.radio", {"hora": ATRASO[m][0]}), 5.0)
			j.temporizador(5.5).connect(
				func():
					if etapa == "tareas" and not j.tareas.obligatorias():
						hud.aviso(aviso_atraso(m), 5.0)
			)
		else:
			hud.aviso(aviso_atraso(m), 5.0)


func aviso_atraso(m: int) -> String:
	var faltan: Array[String] = j.tareas.faltan()
	if m == 165 and faltan.size() == 1:
		return ATRASO_FALTA[faltan[0]]
	return ATRASO[m][1]


## El aviso de la lista nombra solo lo que falta. En el turno, con la basura y el piso
## hechos, calla: Mariana está por llegar. Después de Rubén, con la lista entera, no
## manda a revisar nada: queda esperar a que pase la hora muerta. Mientras el camionero
## está o suena el fijo, calla: eso ya tiene sus propios avisos.
var OBJETIVO_FALTA := {
	"basura": Copy.t("objetivo.turno.basura"),
	"trapear": Copy.t("objetivo.turno.trapear"),
	"reponer": Copy.t("objetivo.tareas.reponer"),
	"tanques": Copy.t("objetivo.tareas.tanques"),
}


func objetivo(e: String) -> String:
	# Mariana ya está en el auto: no hay entrada que dejar libre.
	if e == "descanso" and tramo > 0:
		return indicacion_descanso() if tramo == 2 else ""
	if e not in ["turno", "tareas"]:
		return OBJETIVOS.get(e, "")
	var faltan: Array[String] = j.tareas.faltan(e)
	if faltan.size() == 1:
		return OBJETIVO_FALTA[faltan[0]]
	if faltan.is_empty():
		if e == "turno" and etapa == e and reloj < piso("turno") - 30.0 and llama == "":
			return Copy.t("turno.respiro")
		if e == "turno" or (etapa == e and (cliente not in ["", "listo"] or llama != "")):
			return ""
		return Copy.t("objetivo.tareas.listo")
	return OBJETIVOS[e]


func indicacion_descanso() -> String:
	if j.paseo.estado == "llevando":
		return Copy.t("ronda.salir")
	if j.paseo.estado == "pedido":
		return Copy.t("paseo.disponible")
	return Copy.t("mariana.descanso")


func ronda():
	if j and j.desvio.activo:
		j.desvio.ronda()
		return
	var lista := etapa in SOLO_LISTA or etapa in SIN_AVISO
	var filas := PackedStringArray()
	var objetivo_actual: String = OBJETIVOS.get(etapa, "")
	if etapa == "descanso" and tramo == 2:
		objetivo_actual = Copy.t("ronda.descanso")
	elif etapa == "importe":
		objetivo_actual = Copy.t("guia.ronda.importe")
	elif etapa == "caja":
		objetivo_actual += "\n" + Copy.t("guia.ronda.patente")
	elif etapa == "favor":
		objetivo_actual = Copy.t("guia.ronda.favor")
	elif etapa == "cierre" and not abierta("servicio") and not abierta("frente"):
		objetivo_actual = Copy.t("guia.ronda.cerraste")
	if etapa in ["turno", "tareas"]:
		objetivo_actual = ""
		if llama != "":
			objetivo_actual = Copy.t("guia.accion.llamada.fijo")
		elif cliente in ["espera", "busca", "cobrar", "charla"]:
			objetivo_actual = Copy.t("ronda.ventanilla")
		elif j.tareas.obligatorias(etapa):
			objetivo_actual = Copy.t("ronda.espera") if etapa == "turno" else Copy.t("objetivo.tareas.listo")
	if etapa in SIN_AVISO or etapa == "salto":
		objetivo_actual = ""
	if objetivo_actual != "":
		filas.append(objetivo_actual)
	var titulos := {
		"basura": Copy.t("lista.corto.basura"),
		"trapear": Copy.t("lista.corto.trapear"),
		"reponer": Copy.t("ronda.reponer"),
		"tanques": Copy.t("lista.corto.tanques")
	}
	var tareas := PackedStringArray()
	for id in titulos:
		if not j.tareas.hecho[id]:
			tareas.append("%s    %s" % [titulos[id], j.tareas.avance(id)])
	if tareas.is_empty():
		tareas.append(Copy.t("ronda.lista_hecha"))
	filas.append("\n".join(tareas))
	if etapa not in SIN_AVISO and etapa not in ["cierre", "salto"]:
		if j.paseo.estado == "pedido":
			filas.append(Copy.t("paseo.disponible"))
		elif j.paseo.estado == "llevando":
			filas.append(
				(
					Copy.t("ronda.entrega", {"bolso": j.paseo.tecla()})
					if j.paseo.libre()
					else Copy.t("ronda.entrega_espera")
				)
			)
		elif j.paseo.estado == "llama" and j.paseo.atiende():
			filas.append(Copy.t("paseo.atender"))
	if programada and not sono:
		filas.append(Copy.t("guia.ronda.alarma_activada"))
	j.ver("lista" if lista else "ronda", Copy.t("guia.ronda.titulo", {"hora": hud.reloj.text}), "\n\n".join(filas))


func abierta(id: String) -> bool:
	return j.edificio.puertas[id].abierta


func trasladar(destino: String):
	playa.trasladar(destino)
	audio.play_fx("motor", playa.coche.position)


func caminar(id: String, camino: Array, angulo: float = 0.0):
	gente.andar(id, camino, 1.58, angulo)


## Sergio espera del otro lado del mostrador y no le saca los ojos de encima a Nico.
func relevo():
	gente.ubicar("sergio", SERGIO, -.15)
	gente.vigilar("sergio", j.nico.cam, true)
	cambio("relevo", "", Copy.t("relevo.teclas", {"movimiento": j.nico.movimiento}))


func despedir_sergio():
	gente.vigilar("sergio", null, false)
	if not abierta("frente"):
		j.accion_puerta("frente")
	gente.andar(
		"sergio",
		[
			Vector3(.1, 0, -2.3),
			Vector3(0, 0, -5.3),
			Vector3(6.5, 0, -5.2),
			Vector3(12.9, 0, -4.6),
			Vector3(13.3, 0, 2.5),
			Vector3(13.6, 0, 7.5)
		],
		1.25,
		0.0
	)
	tramo = 2
	hud.aviso(Copy.t("relevo.cualquier_cosa_fijo"), 3.5)


func hablar(accion: String, nombre: String, linea: String, opciones: Array, actor: String = ""):
	pendiente = accion
	quien = actor
	if actor != "":
		gente.hablando(actor, true, linea)
		var gesto := gesto_de(accion, linea)
		if gesto != "" and gente.has_method("gesto"):
			gente.gesto(actor, gesto, GESTOS_LUGAR.get(accion))
		var cara: Array = expresion_de(accion, linea)
		gente.expresion(actor, cara[0], cara[1], cara[2])
	var seguido: bool = j.conversacion.empezar(actor)
	var voz: String = {"vec_kiosquera": "mariana", "vec_mecanico": "diego", "vec_cliente": "ruben", "vec_barrendero": "ruben", "vec_lito": "ruben"}.get(actor, actor)
	if actor.begins_with("vec_"):
		voz = {"vec_banco": "ruben", "vec_peaton": "mariana", "vec_ciclista": "diego", "vec_pibe": "nico"}.get(actor, voz)
	if accion in ["paseo_llamada", "paseo_direccion"]:
		voz = "mariana"
	if voz == "don_oscar": voz = "diego"
	if voz == "viajero": voz = "ruben"
	if accion.begins_with("d/llamada"): voz = "mariana"
	if voz == "sergio" or accion.begins_with("ser_"):
		voz = "diego"
	if voz == "cliente" or accion.begins_with("eq_"):
		voz = "ruben"
	# La voz sale de quién habla, no del texto: el nombre se puede reescribir en copy/textos.md.
	if (
		voz == ""
		and (
			nombre
			in [
				Copy.t("quien.mariana_telefono"), Copy.t("quien.voz_otro_lado_chapa"), Copy.t("quien.voz_desde_costado")
			]
		)
	):
		voz = "mariana"
	ui.dialogo(nombre, linea, opciones, voz, seguido)
	cursor(true)


## Lo que dice alguien si Nico se le viene encima o se le queda mirando. En una charla, o con otro aviso
## en pantalla, solo reacciona el cuerpo.
func comentar(id: String, texto: String):
	if ui.modo != "" or j.pausa or hud.tiempo > .3:
		return
	hud.aviso(texto, 2.6)
	audio.voz({"sergio": "diego", "cliente": "ruben"}.get(id, id))
	gente.murmurar(id, texto)


## Si alguien puede quejarse de que Nico se le viene encima. En el clímax, con Nico trabajando o con
## algo de la inquietud en marcha sería absurdo: ni la frase ni el paso atrás. El hombre sí (solo mira).
func reacciona(id: String) -> bool:
	if id == "hombre":
		return true
	if CLIMA.has(etapa) or trabajando():
		return false
	return not j.inquietud.en_curso()


## Nico con las manos en algo del turno: trapeando, reponiendo, midiendo, tomando mate, mirando un
## objeto de cerca o moviendo el auto.
func trabajando() -> bool:
	var t = j.tareas
	return (
		t.frotando
		or t._reponiendo != ""
		or (t._medicion != null and t._medicion.is_valid())
		or j.objetos.sorbiendo()
		or j.objetos.mirando
		or j.playa.moviendo
	)


## Gesto que acompaña cada paso del guion. Un paso sin entrada no gesticula: el cuerpo sigue con su reposo.
## El hombre casi no se mueve: apenas se inclina al pedir el duplicado.
const GESTOS := {
	"d/inicio": "saludo_corto",
	"d/mandado": "asentir",
	"d/fotos": "leer_foto",
	"d/elvira1": "leer_foto",
	"d/vecino": "senalar",
	"d/remis": "peso",
	"d/huella": "negar",
	"d/cubiertas": "negar",
	"d/llega": "inclinar",
	"d/vial": "buscar_adentro",
	"d/vial2": "desestimar",
	"d/favor": "asentir",
	"d/confirmar": "buscar_adentro",
	"d/relevo": "reloj",
	"d/familia": "retrovisor",
	"d/cargar": "hombros",
	"d/oscar": "escuchar",
	"d/ruta_oscar": "retrovisor",
	"d/clio": "escuchar",
	"d/nombre": "retrovisor",
	"d/ruta_clio": "pedir",
	"d/mentira": "negar",
	"d/duda": "escuchar",
	"d/ultimo": "retrovisor",
	"d/delfin": "abrigarse",
	"d/visita": "abrigarse",
	"d/exige": "pedir",
	"d/entregar": "pedir",
	"pedido": "manos",
	"viaje": "senalar",
	"madre": "hombros",
	"ser_vale": "",
	"duplicado": "inclinar",
	"insiste": "",
	"soltar_vale": "",
	"ronda": "",
	"ronda_auto": "",
	"f100": "",
	"duda": "",
	"taller": "asentir",
	"favor": "manos",
	"promesa": "hombros",
	"despedida": "asentir",
	"envases": "senalar",
	"agua": "asentir",
	"buscar": "hombros",
	"termo": "senalar",
	"protegida": "manos",
	"dos_golpes": "negar",
	"rel_caja": "senalar",
	"rel_lista": "senalar",
	"rel_chapa": "senalar",
	"rel_ventanilla": "senalar",
	"rel_mate": "senalar",
	"rel_fijo": "senalar",
	"cli_pedido": "manos",
	"cli_paga": "senalar",
	"cli_chau": "hombros"
}
const GESTOS_LUGAR := {
	"d/vecino": Vector3(52.1, 1.1, 83.35),
	"envases": Vector3(7.5, .4, 3.6),
	"termo": Vector3(10.5, 1.0, -2.5),
	"rel_caja": Vector3(-.48, 1.27, 2.22),
	"rel_lista": Vector3(-1.0, 1.02, 1.86),
	"rel_chapa": Vector3(5.2, 1.3, 2.6),
	"rel_ventanilla": Vector3(-1.46, 1.4, -4.0),
	"rel_mate": Vector3(.95, 1.0, 4.68),
	"rel_fijo": Vector3(1.18, 1.15, 2.24),
	"cli_paga": CAMIONETA,
	# La panadería de la madre queda para el lado de la ruta, hacia el sur.
	"viaje": Vector3(-2.0, 1.3, -30.0)
}
## Ceño, cejas y si la cara queda fija (sin el tono de la frase) en cada paso. Mariana tiene miedo en el
## refugio y bronca en el depósito si Nico le contó al hombre; el hombre, siempre la misma cara.
const EXPRESIONES := {
	"d/fotos": [0.0, .0012, false],
	"d/cubiertas": [.0007, -.0003, false],
	"d/confirmar": [.0002, .0002, true],
	"d/cargar": [0.0, .0007, false],
	"d/oscar": [.0005, .0002, false],
	"d/mentira": [.0004, .0011, false],
	"d/duda": [.0009, -.0004, true],
	"d/delfin": [.0012, .0013, true],
	"d/visita": [.0012, .0013, true],
	"d/amenaza": [.00083, .00017, true],
	"d/exige": [.0006, 0.0, true],
	"d/prueba": [0.0, 0.0, true],
	"d/entregar": [.001, -.0003, true],
	"favor": [.0002, .0006, false],
	"promesa": [.0004, .0008, false],
	"viaje": [0.0, .0005, false],
	"madre": [.0005, -.0002, false],
	"protegida": [.0007, .0017, false],
	"dos_golpes": [.0009, .0019, false],
	"agua": [0.0, 0.0, true],
	"buscar": [0.0, 0.0, true],
	"termo": [0.0, 0.0, true],
	"ronda": [0.0, 0.0, true],
	"ronda_auto": [0.0, 0.0, true],
	"duda": [0.0, 0.0, true],
	"f100": [0.0, 0.0, true],
	"duplicado": [0.0, 0.0, true],
	"insiste": [0.0, 0.0, true],
	"soltar_vale": [0.0, 0.0, true]
}
## La misma línea con otra cara: el reproche de Mariana en el depósito es bronca, no miedo.
var EXPRESIONES_LINEA := {Copy.t("madrugada.protegida.conto"): [.0016, -.0005, false]}


## El gesto sale del paso del guion, nunca del texto: las líneas se pueden reescribir en copy/textos.md.
func gesto_de(accion: String, _linea: String) -> String:
	return GESTOS.get(accion, "")


func expresion_de(accion: String, linea: String) -> Array:
	if EXPRESIONES_LINEA.has(linea):
		return EXPRESIONES_LINEA[linea]
	return EXPRESIONES.get(accion, [0.0, 0.0, false])


## Guarda el punto de reanudación. Con el panel F1 (ensayo) queda en memoria y no toca el archivo.
func guardar(punto := "salto"):
	var lista: Dictionary = j.tareas.estado()
	if ensayo:
		alarma_ensayo = programada
		tareas_ensayo = lista
		pista_ensayo = j.gomeria.pista
		mostrador_ensayo = j.mostrador.estado()
		mate_ensayo = j.mate.estado()
		hallazgos_ensayo = j.afueras.estado() if j.afueras else []
		inquietud_ensayo = j.inquietud.estado()
		return
	var datos := ConfigFile.new()
	datos.set_value("partida", "version", GUARDADO)
	datos.set_value("partida", "juego", str(ProjectSettings.get_setting("application/config/version", "")))
	datos.set_value("partida", "punto", punto)
	# Antes del salto se retoma a las 03:12, no a la hora del café.
	datos.set_value("partida", "hora", "03:12" if punto == "salto" else hud.reloj.text)
	datos.set_value("noche", "alarma", programada)
	datos.set_value("noche", "charla_viaje", charla_viaje)
	datos.set_value("noche", "tareas", lista)
	datos.set_value("noche", "gomeria", j.gomeria.pista)
	datos.set_value("noche", "mostrador", j.mostrador.estado())
	datos.set_value("noche", "mate", j.mate.estado())
	datos.set_value("noche", "paseo", j.paseo.guardar())
	datos.set_value("noche", "iniciativas_perro", j.perro.iniciativas)
	datos.set_value("noche", "jugado", jugado)
	datos.set_value("noche", "hallazgos", j.afueras.estado() if j.afueras else [])
	datos.set_value("noche", "inquietud", j.inquietud.estado())
	var banderas := {}
	for b in BANDERAS:
		banderas[b] = get(b)
	datos.set_value("noche", "banderas", banderas)
	datos.set_value("noche", "marcas", marcas.duplicate(true))
	datos.set_value("noche", "llamadas", llamadas.duplicate())
	var puertas := {}
	for id in j.edificio.puertas:
		puertas[id] = bool(j.edificio.puertas[id].abierta)
	datos.set_value("noche", "puertas", puertas)
	if datos.save(partida) != OK:
		push_warning("No se pudo guardar el punto de reanudación.")


## El punto de reanudación, ya migrado, o null. Los archivos de la 0.9 y la 1.0 no tienen versión y
## siempre son de las 03:12: se migran. Uno roto, de otra versión o con un punto desconocido se borra,
## y la portada lo avisa una vez.
func leer_partida() -> ConfigFile:
	if not FileAccess.file_exists(partida):
		return null
	var datos := ConfigFile.new()
	var version := -1
	if datos.load(partida) == OK:
		version = int(datos.get_value("partida", "version", 0))
	if version == 0 and datos.has_section("noche"):
		migrar(datos)
	elif version != GUARDADO or str(datos.get_value("partida", "punto", "")) not in PUNTOS:
		descartado = true
		borrar_partida()
		return null
	return datos


## 0.9: alarma, tareas, gomería, mostrador, mate, jugado, hallazgos e inquietud. 1.0: además charla_viaje.
## Los dos guardaban en el café de las 02:05 y retomaban a las 03:12.
func migrar(datos: ConfigFile):
	var origen := "1.0" if datos.has_section_key("noche", "charla_viaje") else "0.9"
	datos.set_value("partida", "version", GUARDADO)
	datos.set_value("partida", "juego", origen)
	datos.set_value("partida", "punto", "salto")
	datos.set_value("partida", "hora", "03:12")
	datos.set_value(
		"noche",
		"banderas",
		{
			"programada": bool(datos.get_value("noche", "alarma", true)),
			"charla_viaje": bool(datos.get_value("noche", "charla_viaje", false))
		}
	)


func borrar_partida():
	if FileAccess.file_exists(partida):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(partida))


## La sección "noche" del archivo como diccionario.
func noche(datos: ConfigFile) -> Dictionary:
	var n := {}
	if datos and datos.has_section("noche"):
		for clave in datos.get_section_keys("noche"):
			n[clave] = datos.get_value("noche", clave)
	return n


func _dic(n: Dictionary, clave: String) -> Dictionary:
	var v = n.get(clave, {})
	return v if v is Dictionary else {}


func _lista(n: Dictionary, clave: String) -> Array:
	var v = n.get(clave, [])
	return v if v is Array else []


## Banderas, marcas y llamadas del archivo. Cada bandera conserva su tipo: lo que no se entiende se ignora.
func restaurar_banderas(n: Dictionary):
	programada = bool(n.get("alarma", programada))
	charla_viaje = bool(n.get("charla_viaje", charla_viaje))
	var banderas := _dic(n, "banderas")
	for b in BANDERAS:
		if not banderas.has(b):
			continue
		var actual = get(b)
		if actual is bool:
			set(b, bool(banderas[b]))
		elif actual is int:
			set(b, int(banderas[b]))
		else:
			set(b, str(banderas[b]))
	if n.has("marcas"):
		marcas = _dic(n, "marcas").duplicate(true)
	if n.has("llamadas"):
		llamadas = _dic(n, "llamadas").duplicate()
	# Al retomar, la telemetría sigue contando desde donde se guardó.
	if jugado <= 0.0:
		jugado = float(n.get("jugado", 0.0))


## «Retomar» de la portada: arma el mundo del punto guardado. El mundo viene de una escena recién cargada,
## así que nada se duplica: lo vendido, lo hecho y lo que ya pasó salen del archivo.
func retomar():
	var datos := leer_partida()
	var punto := str(datos.get_value("partida", "punto", "salto")) if datos else "salto"
	if punto == "salto":
		tarde()
		return
	var hora := str(datos.get_value("partida", "hora", ""))
	var n := noche(datos)
	restaurar_banderas(n)
	if punto == "espera":
		madrugada(n)
		a_las_0329()
	else:
		temprano(punto, n)
	cambio(punto, hora)
	# Un cartel con la hora, como el de las 03:12, y la noche sigue.
	ui.corte(hora, Copy.t("portada.retomado"))
	j.temporizador(3.0).connect(
		func():
			if ui.modo == "corte" and etapa != "fin":
				jugar()
	)


## Después del relevo o del descanso: Nico solo con la lista; a las 01:52, el Renault en el descanso.
func temprano(punto: String, n: Dictionary):
	gente.ocultar("sergio")
	j.mate.restaurar(_dic(n, "mate"))
	if j.afueras:
		j.afueras.restaurar(_lista(n, "hallazgos"))
	j.inquietud.restaurar(_dic(n, "inquietud"))
	j.paseo.restaurar(_dic(n, "paseo"))
	j.perro.iniciativas = clampi(int(n.get("iniciativas_perro", 0)), 0, j.perro.MAX_INICIATIVAS)
	j.mostrador.restaurar(_dic(n, "mostrador"))
	j.tareas.restaurar(_dic(n, "tareas"))
	j.gomeria.pista = bool(n.get("gomeria", false))
	var puertas := _dic(n, "puertas")
	for id in j.edificio.puertas:
		var d: Dictionary = j.edificio.puertas[id]
		d.abierta = bool(puertas.get(id, false))
		d.hoja.position.x = d.destino if d.abierta else 0.0
		if d.abierta:
			d.area.set_meta("prompt", Copy.t("mundo.puerta.cerrar", {"puerta": d.titulo}))
		else:
			d.area.set_meta("prompt", Copy.t("mundo.puerta.abrir", {"puerta": d.titulo}))
	j.dejar_asiento()
	j.nico.inicio()
	if punto == "tareas":
		playa.carga(1.0)
		playa.estacionar("descanso")
		j.local.venta(true, true)
		caja_envases.position = Vector3(7.52, 0, 3.61)
		caja_envases.show()


## 03:29: el hombre en el vidrio, Mariana del otro lado de la chapa y la tormenta.
func a_las_0329():
	playa.estacionar("dos")
	playa.campera(true)
	gente.ubicar("hombre", Vector3(-.92, 0, -4.79) if anuncie_relevo else VIDRIO, -.81 if anuncie_relevo else 0.0)
	gente.vigilar("hombre", j.nico.cam, true)
	if encaro:
		gente.acercarse_vidrio("hombre", PANO)
	gente.quitar_campera()
	gente.ubicar("mariana", CHAPA, -PI / 2)
	var clima_turno = j.get("clima")
	if clima_turno:
		clima_turno.forzar("tormenta", 420.0)
	var perro = j.get("perro")
	if perro:
		perro.modo("inquieto")


func tarde():
	j.direccion.despertar()
	var n := {}
	if ensayo:
		n = {
			"alarma": alarma_ensayo,
			"tareas": tareas_ensayo,
			"gomeria": pista_ensayo,
			"mostrador": mostrador_ensayo,
			"mate": mate_ensayo,
			"hallazgos": hallazgos_ensayo,
			"inquietud": inquietud_ensayo
		}
	else:
		n = noche(leer_partida())
		restaurar_banderas(n)
	# Los guardados de la 0.4 no tienen alarma, tareas ni gomería: suena, y la lista arranca de cero.
	programada = bool(n.get("alarma", true))
	var anafe := madrugada(n)
	cambio("partida", "03:12", Copy.t("madrugada.escucho_portazo_lado"))
	audio.play_fx("portazo", Vector3(-10.8, 1, -1.62))
	if anafe:
		j.temporizador(6.0).connect(
			func():
				if etapa in ["partida", "monitor"]:
					hud.aviso(Copy.t("madrugada.habia_quedado_dormido"), 5.0)
		)


## El mundo de las 03:12: pasó una hora, nadie a la vista, las puertas cerradas y la lista como quedó a las
## dos. Devuelve si el anafe había quedado prendido.
func madrugada(n: Dictionary) -> bool:
	for id in ["ruben", "hombre", "mariana", "sergio", "cliente"]:
		gente.ocultar(id)
	cliente = "listo"
	if llama != "":
		audio.descolgar()
	llama = ""
	# Pasó una hora: el anafe ya no está prendido y Nico no sigue con nada en la mano.
	# El mate vuelve como quedó a las dos y se seca.
	j.mate.restaurar(_dic(n, "mate"))
	# Los guardados de antes de la 0.8.1 no tienen hallazgos, y los de antes de la 0.9, inquietud.
	if j.afueras:
		j.afueras.restaurar(_lista(n, "hallazgos"))
	j.inquietud.restaurar(_dic(n, "inquietud"))
	j.paseo.restaurar(_dic(n, "paseo"))
	j.perro.iniciativas = clampi(int(n.get("iniciativas_perro", 0)), 0, j.perro.MAX_INICIATIVAS)
	var anafe: bool = j.mate.envejecer()
	manos_libres()
	# Heladeras y cajón cerrados, la bandeja vacía y en los estantes falta lo que se vendió.
	j.mostrador.restaurar(_dic(n, "mostrador"))
	for id in j.edificio.puertas:
		var d: Dictionary = j.edificio.puertas[id]
		d.hoja.position.x = 0
		d.abierta = false
		d.area.set_meta("prompt", Copy.t("mundo.puerta.abrir", {"puerta": d.titulo}))
	j.dejar_asiento()
	j.nico.inicio()
	playa.carga(1.0)
	playa.estacionar("descanso")
	playa._dormida.hide()
	j.local.venta(true, true)
	j.edificio.chorro.hide()
	audio.canilla.stop()
	j.utileria.reiniciar("cerrada")
	caja_envases.position = Vector3(7.52, 0, 3.61)
	caja_envases.show()
	j.edificio.noche()
	# Primero la lista como quedó a las dos; después lo que cambió a las 03:12.
	j.tareas.restaurar(_dic(n, "tareas"))
	j.tareas.de_madrugada()
	j.gomeria.pista = bool(n.get("gomeria", false))
	j.gomeria.madrugada()
	return anafe


## Lo que Nico tenía en la mano al cerrar no cruza la hora con él: las herramientas largas y el
## balde vuelven al depósito, lo del mate a la mesada y lo demás queda apoyado donde estaba.
func manos_libres():
	var b: RigidBody3D = j.objetos.mano
	j.tareas.frotando = false
	if not b:
		return
	var mate = j.mate
	if b in [mate.mate, mate.pava, mate.termo, mate.yerba, mate.bombilla]:
		j.objetos.soltar(false)
		mate.volver(b)
	elif b.has_meta("pose") or b.get_meta("id") == "balde":
		j.objetos.soltar(false)
		j.objetos.reponer(b)
	else:
		j.objetos.soltar()


func celular():
	if j and j.desvio.activo:
		j.desvio.celular()
		return
	if tocando:
		apagar()
		return
	digitos = ""
	ui.celular(
		hud.reloj.text,
		"03:30" if programada else "--:--",
		Copy.t("celular.ok_desactivar") if programada else Copy.t("celular.ingresa_hora")
	)
	cursor(true)


func teclear(tecla: String):
	if tecla == "Volver":
		jugar()
		return
	audio.play_fx("tecla", j.nico.cam.global_position)
	if programada:
		if tecla in ["OK", "Aceptar"]:
			programada = false
			jugar()
			hud.aviso(Copy.t("celular.cancele_despertador"))

		return
	if tecla in ["OK", "Aceptar"]:
		if digitos != "0330":
			ui.indicacion.text = Copy.t("celular.proba_03_30")
			digitos = ""
			ui.lcd.text = "--:--"
			return
		if (
			sono
			or etapa in ["alarma", "golpes", "entrada", "refugio", "ayuda", "retirada", "planilla", "arqueo", "fin"]
		):
			ui.indicacion.text = Copy.t("celular.paso_hora")
			return
		if (
			etapa
			not in [
				"favor",
				"descanso",
				"ruben",
				"envases",
				"tareas",
				"cierre",
				"partida",
				"monitor",
				"regresa",
				"visita",
				"agua",
				"termo",
				"llamada",
				"perdida",
				"duda",
				"espera"
			]
		):
			ui.indicacion.text = Copy.t("celular.todavia_temprano")
			return
		programada = true
		audio.play_fx("guardar", j.nico.cam.global_position)
		jugar()
		# Con Mariana delante, la confirmación espera a que termine la despedida.
		if etapa != "favor":
			hud.aviso(Copy.t("celular.alarma_guardada_para"))
		else:
			hablar(
				"despedida",
				Copy.t("quien.clienta"),
				Copy.t("mariana.despedida"),
				[Copy.t("mariana.despedida.r1")],
				"mariana"
			)
		return
	if tecla == "Borrar":
		digitos = digitos.left(maxi(0, digitos.length() - 1))
	elif digitos.length() < 4:
		digitos += tecla
	var n := (digitos + "----").left(4)
	ui.lcd.text = n.left(2) + ":" + n.right(2)
	ui.indicacion.text = Copy.t("celular.ok_guardar") if digitos.length() == 4 else Copy.t("celular.hora_minutos")


func apagar():
	audio.silenciar_alarma()
	tocando = false
	hud.aviso(Copy.t("celular.silencie_alarma"))


func responder(i: int):
	if ui.modo == "dialogo" and ui.opciones.size() > 1:
		medir("opcion:%s:%d" % [pendiente, i + 1])
	eleccion.emit((pendiente if pendiente != "" else ui.modo) + "  /  " + str(i + 1) + "  " + ui.opciones[i])
	if ui.modo == "inicio":
		elegir_modo(ui.opciones[i])
		return
	if ui.modo == "final":
		j.salir(i == 0)
		return
	if ui.modo != "dialogo":
		return
	if quien != "":
		gente.hablando(quien, false)
	var turno := pendiente
	pendiente = ""
	quien = ""
	jugar()
	if j and j.desvio.activo and turno.begins_with("d/"):
		j.desvio.responder(turno.trim_prefix("d/"), i)
		return
	if j.paseo.responder(turno, i):
		return
	if j.tareas.responder(turno, i):
		return
	match turno:
		"rel_caja":
			hablar(
				"rel_lista",
				Copy.t("quien.sergio"),
				Copy.t("relevo.rel_lista"),
				[Copy.t("relevo.rel_lista.r1")],
				"sergio"
			)
		"rel_lista":
			hablar(
				"rel_chapa",
				Copy.t("quien.sergio"),
				Copy.t("relevo.rel_chapa"),
				[Copy.t("relevo.rel_chapa.r1")],
				"sergio"
			)
		"rel_chapa":
			hablar(
				"rel_ventanilla",
				Copy.t("quien.sergio"),
				Copy.t("relevo.rel_ventanilla"),
				[Copy.t("relevo.rel_ventanilla.r1")],
				"sergio"
			)
		"rel_ventanilla":
			hablar(
				"rel_mate",
				Copy.t("quien.sergio"),
				Copy.t("relevo.rel_mate"),
				[Copy.t("relevo.rel_mate.r1"), Copy.t("relevo.rel_mate.r2")],
				"sergio"
			)
		"rel_mate":
			if i == 1:
				hablar(
					"rel_fijo",
					Copy.t("quien.sergio"),
					Copy.t("relevo.rel_fijo"),
					[Copy.t("relevo.rel_fijo.r1")],
					"sergio"
				)
			else:
				despedir_sergio()
		"rel_fijo":
			despedir_sergio()
		"ser_hola":
			var previa := Copy.t("telefono.ser_lista.trabado") if i == 1 else Copy.t("telefono.ser_lista.bien")
			hablar(
				"ser_lista",
				Copy.t("quien.sergio_telefono"),
				previa + " " + recordatorio(),
				[Copy.t("telefono.ser_lista.r1")]
			)
		"ser_lista":
			hablar(
				"ser_chau",
				Copy.t("quien.sergio_telefono"),
				Copy.t("telefono.ser_chau"),
				[Copy.t("telefono.ser_chau.r1")]
			)
		"eq_hola":
			hablar(
				"eq_chau",
				Copy.t("quien.muchacho_telefono"),
				Copy.t("telefono.eq_chau"),
				[Copy.t("telefono.eq_chau.r1")]
			)
		"cli_pedido":
			cliente = "busca"
			cliente_t = 0.0
			j.mostrador.abrir_venta(PRECIO)
			medir("cliente:pedido")
			hud.aviso(Copy.t("camionero.pedido_pensado"), 5.0)
		"cli_paga":
			var linea := Copy.t("camionero.cli_chau.ni_idea")
			if i == 1:
				linea = Copy.t("camionero.cli_chau.que_camioneta")
			hablar(
				"cli_chau",
				Copy.t("quien.camionero"),
				linea + " " + Copy.t("camionero.cli_chau"),
				[Copy.t("camionero.cli_chau.r1")],
				"cliente"
			)
		"cli_chau":
			despedir_cliente(true)
		"pedido":
			hablar(
				"taller", Copy.t("quien.clienta"), Copy.t("mariana.taller"), [Copy.t("mariana.taller.r1")], "mariana"
			)
		"taller":
			cambio("importe", "", Copy.t("mariana.taller.despues"))
		"importe":
			if i != 1:
				hud.aviso(Copy.t("mariana.para_pidio_treinta"))
				return
			audio.play_fx("llenar", Vector3(3, 1, -10))
			cambio("cargando")
		"chapa":
			if i != 2:
				hud.aviso(Copy.t("mariana.esa_no_era"))
				return
			j.local.venta(true, false)
			audio.play_fx("caja", Vector3(-.51, 1.24, 2.23))
			cambio("ticket", "01:21", Copy.t("mariana.imprimi_vale_faltaba"))
		"favor":
			hablar(
				"promesa",
				Copy.t("quien.clienta"),
				Copy.t("mariana.promesa"),
				[Copy.t("mariana.promesa.r1"), Copy.t("mariana.promesa.r2")],
				"mariana"
			)
		"promesa":
			if i == 1:
				charla_viaje = true
				medir("mariana:viaje")
				hablar(
					"viaje",
					Copy.t("quien.clienta"),
					Copy.t("mariana.viaje"),
					[Copy.t("mariana.viaje.r1"), Copy.t("mariana.viaje.r2")],
					"mariana"
				)
			else:
				cambio("favor", "", Copy.t("mariana.promesa.despues"))
		"viaje":
			var linea := Copy.t("mariana.madre") if i == 0 else Copy.t("mariana.desvio")
			hablar("madre", Copy.t("quien.clienta"), linea, [Copy.t("mariana.promesa.r1")], "mariana")
		"madre":
			cambio("favor", "", Copy.t("mariana.promesa.despues"))
		"despedida":
			caminar("mariana", [Vector3(0, 0, -2.3), Vector3(0, 0, -5.3), PLAYA, CONDUCTOR], PI / 2)
			gente.al_llegar("mariana", "subir_auto")
			cambio("descanso", "", Copy.t("celular.alarma_guardada_para"))
		"consulta":
			if i == 0:
				consultar_vale()
			else:
				audio.descolgar()
		"ser_vale":
			var frase := Copy.t("mariana.ser_viaje") if i == 0 else Copy.t("mariana.ser_vuelto")
			hablar("ser_vale_fin", Copy.t("quien.sergio_telefono"), frase, [Copy.t("mariana.ser_vale_fin.r1")])
		"noche":
			hablar(
				"senal",
				Copy.t("quien.mariana"),
				Copy.t("mariana.senal"),
				[Copy.t("mariana.senal.r1"), Copy.t("mariana.senal.r2")],
				"mariana"
			)
		"senal":
			if i == 0:
				charla_hermana = true
				medir("mariana:hermana")
				hablar(
					"hermana",
					Copy.t("quien.mariana"),
					Copy.t("mariana.hermana"),
					[Copy.t("mariana.hermana.r1"), Copy.t("mariana.hermana.r2")],
					"mariana"
				)
			else:
				vida_irse(Copy.t("mariana.senal.chau"))
		"hermana":
			if i == 0:
				hablar(
					"trabajo",
					Copy.t("quien.mariana"),
					Copy.t("mariana.trabajo"),
					[Copy.t("mariana.trabajo.r1")],
					"mariana"
				)
			else:
				ofreci_fijo = true
				medir("mariana:fijo")
				hablar(
					"fijo_gracias",
					Copy.t("quien.mariana"),
					Copy.t("mariana.fijo_gracias"),
					[Copy.t("mariana.fijo_gracias.r1")],
					"mariana"
				)
		"trabajo", "fijo_gracias":
			vida_irse("")
		"envases":
			caja_envases.position = Vector3(7.52, 0, 3.61)
			caminar("ruben", [Vector3(9.35, 0, 5.75), Vector3(13.0, 0, 5.7)], PI / 2)
			cambio("tareas", "01:52", Copy.t("ruben.ruben_fue_sergio"))
		"agua":
			conto = i == 1
			callado = i == 2
			var frase := Copy.t("madrugada.buscar")
			if conto:
				frase = Copy.t("madrugada.buscar.conto")
			if callado:
				frase = Copy.t("madrugada.buscar.callado")
			hablar(
				"buscar",
				Copy.t("quien.hombre"),
				frase,
				[Copy.t("madrugada.buscar.r1_callado") if callado else Copy.t("madrugada.buscar.r1")],
				"hombre"
			)
		"buscar":
			# Quien se asomó al Renault a la una y media reconoce el bulto de atrás. O cree reconocerlo.
			cambio(
				"agua",
				"",
				Copy.t("madrugada.buscar.despues_campera") if mirado_renault else Copy.t("madrugada.buscar.despues")
			)
		"termo":
			# Deja el termo y se toma un rato para revisar el frente. Nico conserva el control.
			tramo = 1
			reloj = 0.0
			proximo_aviso = RONDA + 10.0
			gente.vigilar("hombre", null, false)
			medir("hombre:ronda")
			fijar_hora("03:20")
		"ronda":
			if i == 0:
				hablar(
					"ronda_auto",
					Copy.t("quien.hombre"),
					Copy.t("madrugada.ronda_auto"),
					[Copy.t("madrugada.ronda_auto.r1")],
					"hombre"
				)
			else:
				hablar(
					"ronda_encargado",
					Copy.t("quien.hombre"),
					Copy.t("madrugada.ronda_encargado"),
					[Copy.t("madrugada.ronda_encargado.r1")],
					"hombre"
				)
		"fijo":
			# Si a las dos le contó de la hermana, Nico ya sabe por qué no tiene batería ni a quién llamar.
			var llave := Copy.t("madrugada.llave.hermana") if charla_hermana else Copy.t("madrugada.llave")
			hablar("llave", Copy.t("quien.mariana_telefono"), llave, [Copy.t("madrugada.llave.r1")])
		"llave":
			hablar("pasos", Copy.t("quien.mariana_telefono"), Copy.t("madrugada.pasos"), [Copy.t("madrugada.pasos.r1")])
		"pasos":
			cambio("duda", "03:27", Copy.t("madrugada.pasos.despues"))
			audio.play_fx("nudillos", VIDRIO + Vector3.UP)
		"duda":
			if i == 2:
				encaro = true
				hablar(
					"f100", Copy.t("quien.hombre"), Copy.t("madrugada.f100"), [Copy.t("madrugada.f100.r1")], "hombre"
				)
			else:
				pedir_duplicado(i == 1)
		"f100":
			pedir_duplicado(false)
		"duplicado":
			protegi_vale = i == 1
			medir("vale:encargado" if protegi_vale else "vale:carpeta")
			var linea := Copy.t("madrugada.insiste_encargado") if protegi_vale else Copy.t("madrugada.insiste_carpeta")
			hablar(
				"insiste",
				Copy.t("quien.hombre"),
				linea,
				[Copy.t("madrugada.insiste.r1"), Copy.t("madrugada.insiste.r2")],
				"hombre"
			)
		"insiste":
			var linea := Copy.t("madrugada.firma") if i == 0 else Copy.t("madrugada.espera_afuera")
			hablar("soltar_vale", Copy.t("quien.hombre"), linea, [Copy.t("madrugada.soltar_vale.r1")], "hombre")
		"soltar_vale":
			seguir_duda(anuncie_relevo)
			if encaro:
				gente.acercarse_vidrio("hombre", PANO)
		"puerta":
			if i == 0:
				responder_puerta()
			else:
				intentos += 1
				hud.aviso(Copy.t("madrugada.soy_yo_nico"))
				reloj = 0
				if intentos >= 2:
					hablar(
						"negativa",
						Copy.t("quien.nico"),
						Copy.t("madrugada.negativa"),
						[Copy.t("madrugada.negativa.r1"), Copy.t("madrugada.negativa.r2")]
					)
		"negativa":
			if i == 0:
				responder_puerta()
			else:
				caminar("mariana", [Vector3(11.15, 0, .4), Vector3(11.18, 0, -.57)], PI)
				audio.play_fx("nudillos", VIDRIO + Vector3.UP)
				if pidio != "":
					cambio("retirada", "", Copy.t("madrugada.quede_quieto_escuche"))
				else:
					hablar("quieto", Copy.t("quien.nico"), Copy.t("madrugada.quieto"), [Copy.t("madrugada.quieto.r1")])
		"quieto":
			gente.acercarse_vidrio("hombre", PANO)
			cambio("arqueo")
		"protegida":
			audio.play_fx("nudillos", VIDRIO + Vector3.UP)
			hablar(
				"dos_golpes",
				Copy.t("quien.mariana"),
				Copy.t("madrugada.dos_golpes"),
				[Copy.t("madrugada.dos_golpes.r1_pidio") if pidio != "" else Copy.t("madrugada.dos_golpes.r1")],
				"mariana"
			)
		"dos_golpes":
			if pidio != "":
				cambio("retirada")
			else:
				cambio("ayuda", "", Copy.t("madrugada.mariana_miraba_telefono"))
		"marcar":
			if i == 0:
				hablar(
					"comisaria",
					Copy.t("quien.comisaria_telefono"),
					Copy.t("madrugada.comisaria"),
					[Copy.t("madrugada.comisaria.r1")]
				)
			elif i == 1:
				hablar("casa", Copy.t("quien.sergio_telefono"), Copy.t("madrugada.casa"), [Copy.t("madrugada.casa.r1")])
		"comisaria":
			hablar(
				"ayuda_viene",
				Copy.t("quien.comisaria_telefono"),
				Copy.t("madrugada.ayuda_viene.comisaria"),
				[Copy.t("madrugada.ayuda_viene.comisaria.r1")]
			)
			pidio = "comisaria"
		"casa":
			hablar(
				"ayuda_viene",
				Copy.t("quien.sergio_telefono"),
				Copy.t("madrugada.ayuda_viene.sergio"),
				[Copy.t("madrugada.ayuda_viene.sergio.r1")]
			)
			pidio = "sergio"
		"ayuda_viene":
			if etapa in ["ayuda", "arqueo"]:
				cambio("retirada")
			else:
				hud.aviso(Copy.t("madrugada.colgue_ahora_habia"))
				# Si Nico no va a la chapa, la ayuda llega igual (ver `insistir`).
				if etapa == "golpes":
					proximo_aviso = reloj + 30.0
		"firma":
			audio.play_fx("papel", planilla.global_position)
			terminar("amanecer")
		"arqueo":
			if i == 0:
				terminar("seguir")


## --- Hora muerta: el camionero y el fijo, antes de las dos ------------------


## Lo que pasa mientras Nico hace la lista. Nada de esto asusta: llena el lugar vacío
## y deja una camioneta sin luces en la cabeza del jugador.
func hora_muerta(dt: float):
	# Una nota aislada durante la primera rutina. El resto del turno queda para la lluvia.
	if etapa == "turno":
		if reloj - dt < 35.0 and reloj >= 35.0:
			audio.tension("tension_drone", .67)
		if reloj - dt < 48.0 and reloj >= 48.0:
			audio.tension("")
	sin_avance += dt
	vida_mariana(dt)
	if llama != "":
		timbre += dt
		if timbre > TIMBRE:
			audio.descolgar()
			medir("sin_atender:" + llama)
			# Sergio insiste una vez más un rato después; el equivocado no.
			if llama == "sergio":
				sin_avance = LISTA_TRABADA - 60.0
			llama = ""
			hud.aviso(Copy.t("telefono.dejo_de_sonar"), 3.0)
	elif cliente in ["", "listo"] and calma <= 0.0:
		if not j.tareas.obligatorias(etapa) and sin_avance >= LISTA_TRABADA and int(llamadas.get("sergio", 0)) < 2:
			llamar("sergio")
		elif (
			etapa == "tareas"
			and j.tareas.obligatorias()
			and cliente == "listo"
			and reloj >= EQUIVOCADO
			and llamadas.is_empty()
		):
			llamar("equivocado")
	if etapa != "tareas":
		return
	cliente_t += dt
	match cliente:
		"":
			if llama == "" and calma <= 0.0 and reloj >= CLIENTE_DESDE:
				cliente = "camina"
				cliente_t = 0.0
				gente.ubicar("cliente", CLIENTE_ENTRADA, PI * .75)
				gente.andar("cliente", CLIENTE_CAMINO + [VIDRIO], 1.3, 0.0)
				audio.play_fx("portazo", CLIENTE_ENTRADA + Vector3.UP)
				medir("cliente:llega")
				hud.aviso(Copy.t("camionero.sobre_entrada_escucho"), 3.5)
		"camina":
			if not gente.en_camino("cliente"):
				cliente = "espera"
				cliente_t = 0.0
				gente.mirar("cliente", j.nico.cam)
				audio.play_fx("aplausos", VIDRIO + Vector3.UP * 1.3)
				hud.aviso(Copy.t("camionero.golpean_ventanilla_izquierda"), 4.0)
		"espera", "busca", "cobrar", "charla":
			if cliente == "busca":
				revisar_bandeja(dt)
			elif cliente == "cobrar":
				revisar_cobro(dt)
			elif cliente == "charla" and j.nico.position.distance_to(VIDRIO) < 3.2 and ui.modo == "":
				charla_cliente()
			# Si Nico no lo atiende, golpea otra vez y al final se va a cargar a otro lado.
			# Cada paso del pedido y del cobro le devuelve la paciencia.
			if cliente != "busca" and cliente_t > 40.0 and cliente_t - dt <= 40.0:
				audio.play_fx("nudillos", VIDRIO + Vector3.UP)
				hud.aviso(
					{
						"espera": Copy.t("camionero.hay_alguien_pibe"),
						"cobrar": Copy.t("camionero.vuelto_pibe"),
						"charla": Copy.t("camionero.pibe_veni_cachito")
					}[cliente],
					3.0
				)
			if cliente_t > 120.0:
				if cliente == "busca" or cliente == "espera":
					hud.aviso(Copy.t("camionero.deja_pibe_paro"), 3.5)
					despedir_cliente(false)
				else:
					# Ya se llevó lo suyo: el vuelto o la charla se pierden.
					hud.aviso(
						(
							Copy.t("camionero.deja_vuelto_pibe")
							if cliente == "cobrar"
							else Copy.t("camionero.bueno_buen_turno")
						),
						3.5
					)
					if cliente == "cobrar":
						medir("cliente:sin_vuelto")
					despedir_cliente(true)
		"se_va":
			if not gente.en_camino("cliente"):
				gente.ocultar("cliente")
				cliente = "listo"
				audio.play_fx("portazo", CLIENTE_ENTRADA + Vector3.UP)
				medir("cliente:se_fue")


func llamar(quien: String):
	llama = quien
	timbre = 0.0
	llamadas[quien] = int(llamadas.get(quien, 0)) + 1
	audio.llamada(FIJO)
	medir("fijo:" + quien)
	hud.aviso(Copy.t("telefono.suena"), 3.0)


## --- Mariana en la hora muerta ---------------------------------------------


## Con la lista hecha, el camionero ido y el fijo ya sonado, Mariana se despierta: baja del Renault,
## golpea la ventanilla, pregunta por el baño de afuera y vuelve a dormir. No anticipa las 03:10:
## enseña el baño del costado, la batería que se le acaba y a quién quiere avisar, para que a las
## 03:23 el fijo tenga sentido. Mientras anda afuera la noche no cierra ni suena nada más.
func vida_mariana(dt: float):
	# Los saltos del panel (ensayo) miden el director solo: Mariana sigue dormida.
	if etapa != "tareas" or vida == "listo" or ensayo:
		return
	if vida == "":
		var quieta: bool = (
			cliente == "listo"
			and llama == ""
			and not llamadas.is_empty()
			and calma <= 0.0
			and j.tareas.obligatorias()
			and not j.inquietud.en_curso()
		)
		if not quieta:
			return
		j.clima.forzar("tormenta", 28.0)
		j.clima.silencio(12.0)
		vida = "despierta"
		vida_t = 0.0
	vida_t += dt
	# Por encima del umbral de la inquietud: nada raro le pasa por encima a una persona de verdad.
	calma = maxf(calma, 33.0)
	match vida:
		"despierta":
			if vida_t >= VIDA_BAJA:
				j.clima.relampago(true)
				demora_trueno = j.clima.ultima_demora
				playa._dormida.hide()
				audio.play_fx("portazo", PUERTA_RENAULT + Vector3.UP)
				gente.ubicar("mariana", PUERTA_RENAULT, PI * .8)
				gente.andar("mariana", AL_VIDRIO, 1.05, 0.0, j.clima.intensidad)
				medir("mariana:vida")
				vida = "camina"
				vida_t = 0.0
		"camina":
			if vida_t >= demora_trueno and not j.edificio.sin_luz:
				corte_shop(true)
				audio.hueco("heladera")
				audio.tension("tension_cuerdas", .95)
			if not gente.en_camino("mariana") or vida_t > demora(PUERTA_RENAULT, AL_VIDRIO, 1.05):
				if gente.en_camino("mariana"):
					gente.ubicar("mariana", VIDRIO, 0.0)
				gente.mirar("mariana", j.nico.cam)
				corte_shop(false)
				audio.tension("")
				audio.play_fx("luz_chispa", Vector3(0, 3, 0))
				if j.nico.position.distance_to(VIDRIO) < 10.0:
					audio.cuerpo("golpe_tension")
				audio.play_fx("nudillos", VIDRIO + Vector3.UP)
				hud.aviso(Copy.t("mariana.vida.golpea"), 4.0)
				vida = "ventanilla"
				vida_t = 0.0
		"ventanilla":
			# Si nadie la atiende, no insiste: se va sola para el costado.
			if vida_t > VIDA_VENTANILLA:
				medir("mariana:sola")
				vida_irse(Copy.t("mariana.vida.sola") if j.nico.position.distance_to(VIDRIO) < 9.0 else "")
		"bano":
			if not gente.en_camino("mariana") or vida_t > demora(VIDRIO, AL_BANO, 1.05):
				gente.ocultar("mariana")
				audio.play_fx("madera", PUERTA_BANO + Vector3.UP)
				vida = "adentro"
				vida_t = 0.0
		"adentro":
			if vida_t > VIDA_ADENTRO:
				audio.play_fx("madera", PUERTA_BANO + Vector3.UP)
				gente.ubicar("mariana", PUERTA_BANO, PI)
				gente.andar("mariana", AL_RENAULT, 1.15, PI, j.clima.intensidad)
				vida = "vuelve"
				vida_t = 0.0
		"vuelve":
			if not gente.en_camino("mariana") or vida_t > demora(PUERTA_BANO, AL_RENAULT, 1.15):
				gente.ocultar("mariana")
				audio.play_fx("portazo", PUERTA_RENAULT + Vector3.UP)
				playa._dormida.show()
				medir("mariana:vuelve")
				vida = "listo"
				calma = 8.0


func corte_shop(cortar: bool):
	j.edificio.corte_shop(cortar)
	playa.corriente(not cortar)
	audio.sin_corriente = cortar
	# El ojo tarda en adaptarse al corte. Sólo oscurecer la vista 3D desde el local.
	var p: Vector3 = j.nico.position
	var dentro := absf(p.x) < 5 and p.z > -4 and p.z < 5
	j.pantalla.modulate = Color(.22, .25, .32) if cortar and dentro else Color.WHITE


## Lo que tarda en hacer el camino, con margen. Si el director corre sin cuadros (pruebas), no la espera para siempre.
func demora(desde: Vector3, camino: Array, velocidad: float) -> float:
	var largo := 0.0
	var antes := desde
	for p in camino:
		largo += antes.distance_to(p)
		antes = p
	return largo / velocidad * 1.4 + 2.0


## Deja la ventanilla y rodea el local hasta la puerta del baño.
func vida_irse(nota: String):
	vida = "bano"
	vida_t = 0.0
	gente.mirar("mariana", null)
	gente.andar("mariana", AL_BANO, 1.05, 0.0, j.clima.intensidad)
	if nota != "":
		hud.aviso(nota, 4.0)


## Mariana del otro lado de la ventanilla: la charla es opcional.
func vida_atender(id: String) -> bool:
	if etapa != "tareas" or vida != "ventanilla" or id not in ["ventana", "mariana"]:
		return false
	vida = "charla"
	medir("mariana:charla")
	gente.mirar("mariana", j.nico.cam)
	hablar("noche", Copy.t("quien.mariana"), Copy.t("mariana.noche"), [Copy.t("mariana.noche.r1")], "mariana")
	return true


## Lo del vale se puede consultar con Sergio mientras ella duerme, en la hora muerta o antes del café.
## Nada lo anuncia: el papelito de los números está al lado del fijo y el tubo da tono.
func consulta_libre() -> bool:
	if consulte_vale or llama != "":
		return false
	if etapa == "descanso":
		return tramo == 2
	if etapa == "tareas":
		return cliente in ["", "listo"] and vida not in ["ventanilla", "charla"]
	return etapa == "cierre"


func consultar_vale():
	consulte_vale = true
	medir("mariana:consulta")
	audio.play_fx("tecla", FIJO)
	hablar(
		"ser_vale",
		Copy.t("quien.sergio_telefono"),
		Copy.t("mariana.ser_vale"),
		[Copy.t("mariana.ser_vale.r1"), Copy.t("mariana.ser_vale.r2")]
	)


## La plata que entró de verdad: el camionero paga diez por un Derby y una Coca grande ($ 6,70).
## Si se fue sin esperar el vuelto, los $ 3,30 quedaron en el cajón. Lo vendido sobrevive al guardado.
func caja_efectivo() -> int:
	var vendio := false
	for i in j.mostrador.vendidos:
		if i >= 0 and i < j.local.lugares.size() and j.local.lugares[i].marca in PEDIDO:
			vendio = true
	if not vendio:
		return 0
	for m in marcas_ritmo:
		if m[3] == "cliente:sin_vuelto":
			return BILLETE
	return PRECIO


## Cómo cierra la caja a la mañana, en pesos y con los centavos bien.
func texto_arqueo() -> String:
	var efectivo := caja_efectivo()
	if efectivo <= 0:
		return Copy.t("cierre.arqueo.sin_efectivo")
	var pesos: String = j.mostrador.pesos_texto(efectivo)
	if efectivo > PRECIO:
		var sobra: String = j.mostrador.pesos_texto(efectivo - PRECIO)
		return Copy.t("cierre.arqueo.vuelto", {"efectivo": pesos, "sobra": sobra})
	return Copy.t("cierre.arqueo", {"efectivo": pesos})


## Lo que hay en la bandeja durante el pedido: lo que pidió se queda, lo otro lo devuelve.
func revisar_bandeja(dt: float):
	var faltan: Array = PEDIDO.duplicate()
	var listos: Array[RigidBody3D] = []
	for b in j.mostrador.en_bandeja():
		if b.has_meta("plata"):
			continue
		var m := str(b.get_meta("marca", ""))
		# Tarda un poco en mirarlo antes de decir algo.
		var visto: float = b.get_meta("visto", 0.0) + dt
		b.set_meta("visto", visto)
		if visto < 1.0 or b.get_meta("devuelto", false):
			continue
		if m in faltan:
			faltan.erase(m)
			listos.append(b)
			if not b.get_meta("aceptado", false):
				b.set_meta("aceptado", true)
				cliente_t = 0.0
				if faltan.size() > 0:
					audio.voz("ruben")
					gente.gesto("cliente", "asentir")
					hud.aviso(
						Copy.t("camionero.eso_cola_grande") if m == "derbi" else Copy.t("camionero.esa_derbi"), 3.0
					)
		else:
			b.set_meta("devuelto", true)
			audio.voz("ruben")
			gente.gesto("cliente", "negar")
			hud.aviso(reproche(m), 3.5)
			j.mostrador.empujar(b)
			medir("cliente:devuelve:" + m)
	if faltan.is_empty():
		for b in listos:
			j.mostrador.llevar(b)
		audio.voz("ruben")
		gente.gesto("cliente", "senalar")
		hud.aviso(Copy.t("camionero.joya_toma_cobrate"), 3.5)
		j.mostrador.pagar(BILLETE)
		cliente = "cobrar"
		cliente_t = 0.0
		medir("cliente:entrega")


## Lo que dice el camionero cuando le ponen otra cosa en la bandeja.
func reproche(m: String) -> String:
	if m == "lata_cola":
		return Copy.t("camionero.esa_no_grande")
	if m == "cola_coca":
		return Copy.t("camionero.alcanza_pibe")
	if m == "derbi":
		return Copy.t("camionero.atado_nomas_pibe")
	var nombre: String = j.g.marca(m).nombre if m != "" else ""
	if nombre.begins_with("atado"):
		return Copy.t("camionero.esos_no_pibe")
	if m in j.mostrador.GRANDES or m.begins_with("lata_"):
		return Copy.t("camionero.esa_no_cola")
	return Copy.t("camionero.eso_no_pibe")


## El cobro: espera el vuelto en la bandeja y que la plata quede en el cajón.
func revisar_cobro(dt: float):
	var m = j.mostrador
	for b in m.en_bandeja():
		if b == m.cambio and not m.vuelto_dado:
			var visto: float = b.get_meta("visto", 0.0) + dt
			b.set_meta("visto", visto)
			if visto >= .8:
				m.llevar(b)
				cliente_t = 0.0
				audio.play_fx("papel", VIDRIO + Vector3.UP * 1.0)
	if m.cobrado():
		m.cerrar_venta()
		cliente = "charla"
		cliente_t = 0.0
		medir("cliente:cobro")


## Con la plata en la caja y el vuelto en el bolsillo, recién ahí comenta la camioneta.
func charla_cliente():
	cliente_t = 0.0
	hablar(
		"cli_paga",
		Copy.t("quien.camionero"),
		Copy.t("camionero.cli_paga"),
		[Copy.t("camionero.cli_paga.r1"), Copy.t("camionero.cli_paga.r2")],
		"cliente"
	)


func despedir_cliente(pago: bool):
	j.mostrador.cerrar_venta()
	cliente = "se_va"
	cliente_t = 0.0
	gente.mirar("cliente", null)
	var vuelta: Array = CLIENTE_CAMINO.duplicate()
	vuelta.reverse()
	gente.andar("cliente", vuelta + [CLIENTE_ENTRADA], 1.3, PI)
	medir("cliente:" + ("pago" if pago else "sin_atender"))


## Sergio recuerda la lista sin leerla: lo que falta para que siga la noche y dónde está.
## En el turno, lo de antes de que venga gente; después de Rubén, lo de antes de cerrar.
func recordatorio() -> String:
	var DONDE := {
		"basura": Copy.t("telefono.recordatorio.donde.basura"),
		"trapear": Copy.t("telefono.recordatorio.donde.trapear"),
		"reponer": Copy.t("telefono.recordatorio.donde.reponer"),
		"tanques": Copy.t("telefono.recordatorio.donde.tanques"),
	}
	var NOMBRE := {
		"basura": Copy.t("telefono.recordatorio.nombre.basura"),
		"trapear": Copy.t("telefono.recordatorio.nombre.piso"),
		"reponer": Copy.t("telefono.recordatorio.nombre.reposicion"),
		"tanques": Copy.t("telefono.recordatorio.nombre.tanques")
	}
	var faltan: Array[String] = j.tareas.faltan("turno" if etapa == "turno" else "tareas")
	if faltan.is_empty():
		return Copy.t("telefono.recordatorio.listo")
	var ANTES := {
		"basura": Copy.t("telefono.recordatorio.antes_gente.basura"),
		"trapear": Copy.t("telefono.recordatorio.antes_gente.trapear"),
		"reponer": Copy.t("telefono.recordatorio.antes_cerrar.reponer"),
		"tanques": Copy.t("telefono.recordatorio.antes_cerrar.tanques")
	}
	var antes := (
		Copy.t("telefono.recordatorio.antes_gente")
		if etapa == "turno"
		else Copy.t("telefono.recordatorio.antes_cerrar")
	)
	if faltan.size() == 1:
		antes = ANTES[faltan[0]]
	var linea: String = Copy.t("telefono.recordatorio.falta", {"antes": antes, "donde": DONDE[faltan[0]]})
	if faltan.size() > 1:
		linea += " " + Copy.t("telefono.recordatorio.despues", {"tarea": NOMBRE[faltan[1]]})
	return linea


## Atiende el fijo, la ventanilla y la caja mientras pasa algo en la hora muerta.
func atender(id: String) -> bool:
	if id == "fijo" and llama != "":
		audio.descolgar()
		var quien := llama
		llama = ""
		medir("atendio:" + quien)
		if quien == "sergio":
			# Atendido, Sergio vuelve a llamar recién si la lista sigue trabada otro rato.
			sin_avance = 0.0
			hablar(
				"ser_hola",
				Copy.t("quien.sergio_telefono"),
				Copy.t("telefono.ser_hola"),
				[Copy.t("telefono.ser_hola.r1"), Copy.t("telefono.ser_hola.r2")]
			)
		else:
			hablar(
				"eq_hola",
				Copy.t("quien.muchacho_telefono"),
				Copy.t("telefono.eq_hola"),
				[Copy.t("telefono.eq_hola.r1")]
			)
		return true
	if id in ["ventana", "cliente"]:
		match cliente:
			"espera":
				hablar(
					"cli_pedido",
					Copy.t("quien.camionero"),
					Copy.t("camionero.cli_pedido"),
					[Copy.t("camionero.cli_pedido.r1")],
					"cliente"
				)
				return true
			"busca":
				audio.voz("ruben")
				hud.aviso(Copy.t("camionero.derbi_cola_coca"), 3.5)
				return true
			"cobrar":
				audio.voz("ruben")
				var falta := (
					Copy.t("camionero.te_deje_diez")
					if (
						not j.mostrador.guardado
						and j.objetos.mano != j.mostrador.billete
						and j.mostrador.billete in j.mostrador.en_bandeja()
					)
					else Copy.t("camionero.son_tres_con_treinta")
				)
				hud.aviso(falta, 3.5)
				return true
			"charla":
				charla_cliente()
				return true
			"camina", "se_va":
				if id == "cliente":
					hud.aviso(Copy.t("camionero.salude_mano"))
				return id == "cliente"
	return false


## --- Telemetría de ritmo ----------------------------------------------------


## Una fila por evento en user://ritmo.csv, para medir la duración real en una prueba a ciegas.
## Los saltos del panel (ensayo) no escriben: solo cuentan las partidas de verdad.
func medir(evento: String):
	var marca := [snappedf(jugado, .1), hud.reloj.text, etapa, evento]
	marcas_ritmo.append(marca)
	var fila := "%.1f,%s,%s,%s" % marca
	medida.emit(fila)
	# El registro mide el tiempo sin progresar entre una tarea, una etapa o una opción y la siguiente.
	j.registro.avance(self, evento, jugado)
	if ensayo or ritmo == "" or sesion == "":
		return
	var nuevo := not FileAccess.file_exists(ritmo)
	var f := FileAccess.open(ritmo, FileAccess.WRITE if nuevo else FileAccess.READ_WRITE)
	if f == null:
		return
	if nuevo:
		f.store_line("sesion,segundos,hora,etapa,evento")
	f.seek_end()
	f.store_line(sesion + "," + fila)


## Duración real de cada etapa y el total, para el panel y la consola.
func resumen_ritmo() -> String:
	var lineas: Array[String] = []
	var previa := ""
	var desde := 0.0
	for m in marcas_ritmo:
		if m[3] != "etapa":
			continue
		if previa != "":
			lineas.append("%s  %.0f s" % [previa, m[0] - desde])
		previa = m[2]
		desde = m[0]
	if previa != "" and previa != "fin":
		lineas.append("%s  %.0f s" % [previa, jugado - desde])
	lineas.append("Total  %.0f s  (%.1f min)" % [jugado, jugado / 60.0])
	return "\n".join(lineas)


## Hay que entretenerlo para que ella salga. El hombre quiere una prueba de la hora:
## el duplicado del mismo vale que aprendimos a hacer con Mariana en el primer turno.
func pedir_duplicado(relevo: bool):
	anuncie_relevo = relevo
	var linea := Copy.t("madrugada.duplicado")
	if encaro:
		linea = Copy.t("madrugada.duplicado_f100")
	elif relevo:
		linea = Copy.t("madrugada.duplicado_relevo")
	hablar(
		"duplicado",
		Copy.t("quien.hombre"),
		linea,
		[Copy.t("madrugada.duplicado.r1"), Copy.t("madrugada.duplicado.r2")],
		"hombre"
	)


func seguir_duda(paso: bool):
	cambio("espera", "03:29")
	if paso:
		caminar("hombre", [Vector3(-.92, 0, -4.79)], -.81)
	gente.ubicar("mariana", Vector3(11.31, 0, -.54), 0.0)
	gente.quitar_campera()
	caminar("mariana", [Vector3(11.28, 0, .38), Vector3(9.43, 0, 1.36), CHAPA], -PI / 2)


func responder_puerta():
	abrio = true
	var chapa: Dictionary = j.edificio.puertas.servicio
	if chapa.abierta:
		# Si Nico seguía apoyado en la rendija, terminar de abrir en vez de cerrarla.
		chapa.abierta = false
	j.accion_puerta("servicio")
	cambio("entrada", "", Copy.t("madrugada.corri_para_dejarla"))


## Arma los carteles del final según lo que pasó en la noche y los pasa como en la entrada.
func terminar(ruta: String):
	if tocando:
		apagar()
	gente.vigilar("hombre", null, false)
	armar_cartas(ruta)
	# Terminada la noche no queda nada para retomar: la portada vuelve a ofrecer sólo empezar.
	if not ensayo:
		borrar_partida()
	cambio("fin", "06:00")
	tramo = -1
	medir("final:" + ruta)
	print("RITMO\n" + resumen_ritmo())
	# Antes de los carteles, un plano en el mundo: el playón cuando aclara, el Renault que dobla o la
	# planilla. Mientras dura, la interfaz queda en «plano» y los carteles esperan.
	j.plano_final.rodar(j.plano_final.elegir(ruta, pidio))


func armar_cartas(ruta: String):
	cartas = []
	# El duplicado del vale: «en la carpeta» le dijo dónde estaba; «lo da el encargado», no.
	if ruta == "amanecer":
		var llegada := Copy.t("final.amanecer.0341")
		if pidio == "sergio":
			llegada = Copy.t("final.amanecer.0341_sergio")
		elif pidio == "mariana":
			llegada = Copy.t("final.amanecer.0341_mariana")
		cartas.append(["03:41", llegada])
		if not abrio:
			cartas.append(["03:52", Copy.t("final.amanecer.0352_no_abrio")])
		# Lo que el oficial pregunta: si él dijo algo en la ronda y dónde estaba el duplicado.
		var ronda := (
			Copy.t("final.amanecer.oficial.ronda") if le_pregunte else Copy.t("final.amanecer.oficial.sin_ronda")
		)
		var vale := (
			Copy.t("final.amanecer.oficial.encargado") if protegi_vale else Copy.t("final.amanecer.oficial.carpeta")
		)
		cartas.append(["04:10", ronda + " " + vale])
		if encaro:
			cartas.append(["04:30", Copy.t("final.amanecer.0430_encaro")])
		elif callado and revelo_el:
			cartas.append(["04:30", Copy.t("final.amanecer.0430_revelo")])
		elif conto:
			cartas.append(["04:30", Copy.t("final.amanecer.0430_conto")])
		elif consulte_vale:
			cartas.append(["04:30", Copy.t("final.amanecer.0430_sergio")])
		if charla_viaje and abrio:
			cartas.append(
				[
					"05:00",
					Copy.t("final.amanecer.panaderia_hermana") if charla_hermana else Copy.t("final.amanecer.panaderia")
				]
			)
		elif charla_hermana and abrio:
			cartas.append(["05:00", Copy.t("final.amanecer.hermana")])
		cartas.append(
			["06:00", Copy.t("final.amanecer.0600_relevo") if anuncie_relevo else Copy.t("final.amanecer.0600")]
		)
		final_nombre = Copy.t("final.amanecer.nombre")
		final_frase = Copy.t("final.amanecer.frase_abrio") if abrio else Copy.t("final.amanecer.frase")
	else:
		cartas.append(["05:40", texto_arqueo()])
		cartas.append(
			["05:46", Copy.t("final.seguir.0546_encargado") if protegi_vale else Copy.t("final.seguir.0546_carpeta")]
		)
		if encaro:
			cartas.append(["05:52", Copy.t("final.seguir.0552_encaro")])
		elif conto:
			cartas.append(["05:52", Copy.t("final.seguir.0552_conto")])
		elif consulte_vale:
			cartas.append(["05:52", Copy.t("final.seguir.0552_sergio")])
		var relevo := Copy.t("final.seguir.0600")
		if le_pregunte:
			relevo = Copy.t("final.seguir.0600_ronda")
		elif anuncie_relevo:
			relevo = Copy.t("final.seguir.0600_relevo")
		cartas.append(["06:00", relevo])
		cartas.append(["diario"])
		final_nombre = Copy.t("final.seguir.nombre")
		final_frase = Copy.t("final.seguir.frase")


## El viento corre la chapa si Nico la dejó abierta. Nunca se cierra sobre él ni su herramienta.
func descanso(t: float):
	var puerta: Dictionary = j.edificio.puertas.servicio
	var largo := piso("descanso")
	if t > largo * .55 and puerta.abierta and not puerta.moviendo:
		var fx: String = j.edificio.mover("servicio", j.nico.position, j.objetos)
		if not puerta.abierta:
			audio.play_fx(fx, puerta.area.global_position)
			medir("chapa:viento")
		elif t >= largo and hud.tiempo <= .0:
			hud.aviso(fx, 4.0)
	if t < largo or minutos < 110.0 or puerta.moviendo:
		return
	# Si Nico quedó plantado en el vano, Rubén golpea la hoja corrida en vez de atravesarlo.
	gente.ubicar("ruben", CHAPA, -PI / 2)
	caja_envases.show()
	audio.play_fx("golpes", CHAPA + Vector3.UP)
	medir("ruben:golpes")
	if puerta.abierta:
		cambio("envases", "", Copy.t("ruben.golpes_abierta"))
	else:
		cambio("ruben", "", Copy.t("ruben.dos_golpes_puerta"))


## La espera hasta que llega la ayuda. Lo que Nico le dijo en la ventanilla vuelve en lo que hace el
## hombre: el vale, el encargado, la pregunta de si estaba solo. Con Mariana adentro, el baño quedó
## vacío y el único lugar que le queda es el depósito: rodea el local, prueba la chapa, golpea dos
## veces y la nombra. Sin ella adentro, se queda en el vidrio hasta que ve la luz de la ruta.
func retirada(dt: float):
	correr_hora(dt, 220.0, (RETIRADA_LARGA if abrio else RETIRADA) + 19.0)
	if tramo == 0 and reloj > RETIRADA_VALE:
		tramo = 1
		audio.play_fx("nudillos", PANO + Vector3.UP)
		if protegi_vale:
			audio.voz("hombre")
			hud.aviso(Copy.t("madrugada.retirada.encargado"), 4.0)
		else:
			gente.gesto("hombre", "senalar", Vector3(-.5, 1.1, 2.4))
			hud.aviso(Copy.t("madrugada.retirada.carpeta"), 4.0)
	elif tramo == 1 and reloj > RETIRADA_RELOJ:
		tramo = 2
		if anuncie_relevo:
			hud.aviso(Copy.t("madrugada.retirada.relevo"), 4.0)
		elif le_pregunte:
			gente.mirar("hombre", CHAPA + Vector3(-1.2, 1.5, 0))
			hud.aviso(Copy.t("madrugada.retirada.ronda"), 4.0)
	elif tramo == 2 and abrio and reloj > RETIRADA_RODEA:
		tramo = 10
		gente.vigilar("hombre", null, false)
		gente.andar("hombre", RODEO_IDA, 1.36, -PI / 2)
	elif tramo == 10 and (not gente.en_camino("hombre") or reloj > RETIRADA_RODEA + 40.0):
		tramo = 11
		marca = reloj
		if gente.en_camino("hombre"):
			gente.ubicar("hombre", CHAPA, -PI / 2)
		audio.play_fx("chapa", CHAPA + Vector3.UP)
		gente.mirar("mariana", CHAPA + Vector3.UP * 1.4)
		hud.aviso(Copy.t("madrugada.retirada.picaporte"), 4.0)
	elif tramo == 11 and reloj > marca + RETIRADA_GOLPES:
		tramo = 12
		audio.play_fx("golpes", CHAPA + Vector3.UP)
		gente.gesto("mariana", "negar")
		hud.aviso(Copy.t("madrugada.retirada.golpes"), 4.0)
	elif tramo == 12 and reloj > marca + RETIRADA_VOZ:
		tramo = 13
		audio.voz("hombre")
		hud.aviso(Copy.t("madrugada.retirada.voz"), 5.0)
	elif tramo == 13 and reloj > marca + RETIRADA_VOZ + 5.0:
		tramo = 3
		gente.mirar("mariana", null)
		if pidio != "sergio":
			audio.play_fx("motor", CAMIONETA)
		gente.andar("hombre", RODEO_VUELTA, 1.85, 0.0)
		hud.aviso(
			Copy.t("madrugada.sobre_ruta_lejos") if pidio != "sergio" else Copy.t("madrugada.casa_atras_prendio"), 4.0
		)
	elif tramo == 2 and not abrio and reloj > 13.0:
		tramo = 5
		if pidio != "sergio":
			audio.play_fx("motor", CAMIONETA)
	elif tramo == 5 and reloj > RETIRADA:
		tramo = 3
		gente.vigilar("hombre", null, false)
		caminar("hombre", [Vector3(.3, 0, -5.6), PLAYA, CONDUCTOR], 0.0)
		hud.aviso(
			Copy.t("madrugada.sobre_ruta_lejos") if pidio != "sergio" else Copy.t("madrugada.casa_atras_prendio"), 4.0
		)


## Mientras mira hacia el baño, el hombre da pie a una pregunta opcional. La llamada llega igual.
func ronda_hombre(dt: float):
	correr_hora(dt, 203.0, RONDA)
	# Desde la caja se lee la secuencia: se va al paño, golpea,
	# se queda mirando para el depósito, vuelve y se frota las manos sin sacarle los ojos de encima a Nico.
	if reloj >= RONDA_MIRA and reloj - dt < RONDA_MIRA:
		gente.mirar("hombre", CHAPA + Vector3(-1.2, 1.5, 0))
	if reloj >= RONDA_MANOS and reloj - dt < RONDA_MANOS:
		gente.mirar("hombre", j.nico.cam)
		gente.gesto("hombre", "manos")
	if tramo == 1 and reloj > 3.0:
		tramo = 2
		gente.acercarse_vidrio("hombre", PANO)
	elif tramo == 2 and not gente.en_camino("hombre"):
		tramo = 3
		audio.play_fx("nudillos", PANO + Vector3.UP)
		hud.aviso(Copy.t("madrugada.ronda_pano"), 4.5)
	elif tramo == 3 and reloj > 15.0:
		tramo = 4
		gente.andar("hombre", [VIDRIO], 1.05, 0.0)
	elif tramo == 4 and not gente.en_camino("hombre") and reloj >= RONDA:
		gente.vigilar("hombre", j.nico.cam, true)
		cambio("llamada", "03:23", Copy.t("telefono.suena"))
		audio.llamada(FIJO)


func avanzar(dt: float):
	if j and j.desvio.activo:
		if not j.pausa:
			j.desvio.avanzar(dt)
		return
	if not activo or j.pausa:
		return
	# Mariana sigue corriendo aunque Nico abra la libreta. La luz vuelve con ella.
	var de_paseo: bool = j.paseo.libre() and (j.paseo.fuera() or j.paseo.bici.montado) and not ensayo
	var leyendo: bool = ui.modo not in ["", "corte"] or j.lectura != ""
	if vida == "camina" and (leyendo or de_paseo):
		vida_mariana(dt)
	if de_paseo:
		return
	# El viento devuelve la hoja al tope al llegar el hombre. Si Nico obstruye el
	# vano se espera a que se aparte, sin cerrarle encima ni repetir el aviso.
	if etapa in ["visita", "agua", "termo", "llamada", "perdida", "duda", "espera", "alarma", "golpes"]:
		var chapa: Dictionary = j.edificio.puertas.servicio
		if chapa.abierta and not chapa.moviendo and is_equal_approx(chapa.hoja.position.x, RENDIJA):
			var fx: String = j.edificio.mover("servicio", j.nico.position, j.objetos)
			if not chapa.abierta:
				audio.play_fx(fx, chapa.area.global_position)
	if playa.moviendo:
		audio.seguir_motor(playa.coche.global_position)
	jugado += dt
	if leyendo:
		return
	reloj += dt
	calma = maxf(0.0, calma - dt)
	contar_quieto(dt)
	if etapa in ["turno", "tareas"]:
		hora_muerta(dt)
	if reloj > proximo_aviso and etapa in SIN_AVISO:
		insistir()
	elif reloj > proximo_aviso and OBJETIVOS.has(etapa):
		var texto := objetivo(etapa)
		if texto != "":
			hud.aviso(texto, 5.0)
		proximo_aviso += 90 if etapa in ["turno", "tareas"] else 33
	match etapa:
		"intro":
			# Sigue con E cuando terminó de escribirse, o sola después de un rato de silencio.
			if ui.relato_listo and intro_listo < 0.0:
				intro_listo = reloj
			if intro_seguir or (intro_listo >= 0.0 and reloj > intro_listo + 12.0):
				jugar()
				relevo()
		"relevo":
			correr_hora(dt, 51.0, 150.0)
			if tramo == 0 and reloj > 9.0:
				# Si Nico no se acerca, Sergio lo llama: la E se aprende mirándolo.
				tramo = 1
				hud.aviso(Copy.t("relevo.nico_veni_cachito"), 3.5)
				gente.gesto("sergio", "manos")
			elif tramo >= 2:
				var puerta: Dictionary = j.edificio.puertas.frente
				var donde: Vector3 = gente.posicion("sergio")
				# Si la encuentra cerrada antes de salir, la abre: no atraviesa el vidrio.
				if tramo == 2 and donde.z > -4.4 and not puerta.abierta and not puerta.moviendo:
					j.accion_puerta("frente")
				if tramo == 2 and donde.z < -5.0 and puerta.abierta and not puerta.moviendo:
					# Con Nico en el umbral no cierra: lo vuelve a intentar mientras sigue cerca.
					var fx: String = j.edificio.mover("frente", j.nico.position, j.objetos)
					if fx.length() <= 10:
						audio.play_fx(fx, puerta.area.global_position)
						tramo = 3
					elif donde.x > 3.0:
						tramo = 3
				if not gente.en_camino("sergio"):
					gente.ocultar("sergio")
					cambio("turno", "", Copy.t("turno.solo"))
		"turno":
			# La primera media hora es tranquila: lista, mate y estación vacía.
			# Mariana espera la basura, el piso y la reposición. Sin eso la hora
			# se arrastra hasta las 01:12 y espera; con eso corre hacia las 01:16 durante la calma
			# y Mariana entra cuando Nico tiene las manos libres.
			var listas: bool = j.tareas.obligatorias("turno")
			if listas:
				correr_hora(dt, 76.0, maxf(piso("turno"), reloj + calma))
			else:
				correr_hora(dt, TOPE_TURNO, 360.0)
			var lista := listas and reloj >= piso("turno") and calma <= 0.0 and llama == "" and minutos >= 75.5
			if puede_avanzar(lista, 90.0):
				trasladar("dos")
				cambio("llega", "01:17", Copy.t("mariana.llega"))
		"llega":
			if not playa.moviendo:
				audio.play_fx("portazo", CONDUCTOR)
				gente.ubicar("mariana", CONDUCTOR, 0.0)
				gente.transicion("mariana", "bajar_auto")
				caminar("mariana", [Vector3(4.01, 0, -7.08)], -.42)
				cambio("saludo", "", Copy.t("mariana.mujer_bajo_renault"))
		"saludo":
			if tramo == 0 and reloj >= 4.0 and not gente.en_camino("mariana"):
				tramo = 1
				if j.nico.position.distance_to(CONDUCTOR) > 5.0:
					audio.play_fx("aplausos", Vector3(4.01, 1.35, -7.08))
		"cargando":
			playa.carga(clampf(reloj / 4.0, .001, .99999))
			if reloj >= 4.0:
				cambio("pico", "", Copy.t("mariana.corta_surtidor_para"))
		"descanso":
			# Mientras Mariana se acomoda la hora corre: Rubén golpea pasadas las 01:50, sin que la hora
			# se quede en 01:21 ni salte cuando llega o cuando se va a las 01:52.
			correr_hora(dt, 112.0, (marca if tramo == 2 else reloj) + piso("descanso"))
			if tramo == 0 and not gente.en_camino("mariana"):
				gente.ocultar("mariana")
				audio.play_fx("portazo", CONDUCTOR)
				trasladar("descanso")
				tramo = 1
			elif tramo == 1 and not playa.moviendo:
				tramo = 2
				marca = reloj
				hud.aviso(indicacion_descanso(), 6.0)
			elif tramo == 2:
				descanso(reloj - marca)
		"ruben", "envases":
			# Rubén se va a las 01:52: la hora se acerca mientras charlan.
			correr_hora(dt, 112.0, reloj + 15.0)
		"tareas":
			if reloj > 6:
				gente.ocultar("ruben")
			var listas: bool = j.tareas.obligatorias()
			var meta := maxf(piso("tareas") if listas else 300.0, reloj + calma)
			correr_hora(dt, 124.0, meta)
			# Sin la lista entera el cierre no llega, pero la noche no se detiene:
			# el reloj sigue, lento, y Nico se va atrasando con lo que le pidió Sergio.
			if not listas and minutos >= 124.0:
				atrasarse(dt)
			# El cierre espera a que se vaya el camionero, a que haya sonado el fijo y a que deje de sonar.
			var quieto := cliente == "listo" and llama == "" and not llamadas.is_empty()
			var cerrar := listas and quieto and calma <= 0.0 and reloj >= piso("tareas") and minutos >= 123.5
			# La hora muerta no cierra sin su «alguien estuvo» (inquietud.gd), con un tope de espera.
			cerrar = cerrar and j.inquietud.remate_listo()
			if puede_avanzar(cerrar, 60.0):
				if minutos >= 125.0:
					cambio("cierre", "", Copy.t("tareas.fin_era_tarde"))
				else:
					cambio("cierre", "02:05", Copy.t("tareas.eso_alcanzaba_sergio"))
		"cierre":
			if reloj > 6:
				gente.ocultar("ruben")
		"salto":
			if reloj > 6.5:
				jugar()
				tarde()
		"partida":
			# Las 03:10 se oyen y no se ven: los pasos de ella hacia el baño, una camioneta que para
			# en el acceso, una puerta. Recién después arranca el Renault. Nada que mirar, todo que escuchar.
			if tramo == 0 and reloj > PASOS_0312:
				tramo = 1
				audio.play_fx("pasos_afuera", Vector3(-6.0, .3, -4.8))
			elif tramo == 1 and reloj > CAMIONETA_0312:
				tramo = 2
				audio.play_fx("motor", CAMIONETA)
			elif tramo == 2 and reloj > PUERTA_0312:
				tramo = 3
				audio.play_fx("portazo", CAMIONETA)
			elif tramo == 3 and reloj > PARTIDA:
				trasladar("ruta")
				tramo = 4
			elif tramo == 4 and not playa.moviendo:
				cambio("monitor", "", Copy.t("madrugada.renault_no_estaba"))
		"monitor":
			# Sin el CRT la noche sigue igual: mirar el playón por el vidrio (no hay nadie) o dejar pasar el rato.
			monitor_vidrio = monitor_vidrio + dt if mira_playon() else 0.0
			if monitor_vidrio >= MONITOR_VIDRIO:
				medir("monitor:vidrio")
				cambio("regresa", "", Copy.t("camara.playon_vacio"))
			elif reloj >= MONITOR_ESPERA:
				medir("monitor:tiempo")
				cambio("regresa")
		"regresa":
			correr_hora(dt, 197.0, REGRESO)
			if tramo == 0 and reloj >= REGRESO:
				tramo = 1
				playa.campera(true)
				trasladar("dos")
				fijar_hora("03:17")
				hud.aviso(Copy.t("madrugada.otra_vez_mismo"))
			elif not playa.moviendo and tramo == 1:
				gente.ubicar("hombre", CONDUCTOR, 0.0)
				audio.play_fx("portazo", CONDUCTOR)
				# Rodea el Renault por delante de la vidriera, en dirección al baño.
				# En la cámara se ve el desvío aunque Nico siga en la caja.
				gente.andar(
					"hombre", [PLAYA, Vector3(4.8, 0, -5.4), Vector3(10.9, 0, -5.4), Vector3(11.13, 0, -4.5)], 1.14, 0.0
				)
				tramo = 2
			elif tramo == 2 and not gente.en_camino("hombre"):
				gente.gesto("hombre", "senalar", Vector3(11.13, 2.23, -4.0))
				audio.play_fx("nudillos", Vector3(11.13, 2.15, -4.05))
				if hud.tiempo <= .3:
					hud.aviso(Copy.t("madrugada.costado"), 4.0)
				marca = reloj
				tramo = 3
			elif tramo == 3 and reloj > marca + 3.5:
				gente.andar("hombre", [Vector3(10.9, 0, -5.4), Vector3(-1.46, 0, -5.08), VIDRIO], 1.4, 0.0)
				tramo = 4
			elif tramo == 4 and not gente.en_camino("hombre"):
				audio.play_fx("nudillos", VIDRIO + Vector3.UP)
				gente.vigilar("hombre", j.nico.cam, true)
				gente.distraer("hombre", {"bano": Vector3(11.13, 1.9, -4.0), "renault": playa.coche})
				cambio("visita", "", Copy.t("madrugada.alguien_golpea_ventanilla"))
				# Si la chapa sigue abierta desde que pasó la figura, él ya lo sabe: dio la vuelta por el costado.
				if camara_puerta == "abierta" and abierta("servicio"):
					audio.voz("hombre")
					hud.aviso(Copy.t("camara.hombre_chapa_abierta"), 5.0)
		"agua":
			# Nadie le nombró a Mariana, pero él sí. Se dice una vez, para quien lo escuche.
			if callado and not revelo_el and reloj > 4.0:
				revelo_el = true
				audio.voz("hombre")
				hud.aviso(Copy.t("madrugada.agua.revela"), 5.5)
		"termo":
			if tramo > 0:
				ronda_hombre(dt)
		"duda":
			# Si Nico no vuelve a la ventanilla, el hombre se pega al vidrio.
			if tramo == 0 and reloj > 10.0:
				tramo = 1
				gente.acercarse_vidrio("hombre", PANO)
			elif tramo == 1 and reloj > 18.0:
				tramo = 2
				audio.play_fx("nudillos", PANO + Vector3.UP * 1.4)
			# Escondido fuera del shop o sin volver, el hombre deja de preguntar y Mariana va a la chapa.
			var p: Vector3 = j.nico.position
			if not (absf(p.x) < 5.0 and p.z > -4.0 and p.z < 5.0):
				lejos += dt
			if reloj > DUDA_RED or lejos > DUDA_ESCONDIDO:
				medir("red:duda")
				seguir_duda(false)
				hud.aviso(Copy.t("madrugada.duda.se_cansa"), 4.5)
		"arqueo":
			# Nadie apura el arqueo, pero quedarse quieto también termina el turno: aclara solo.
			if tramo == 0 and reloj > ARQUEO_SOLO:
				tramo = 1
				hud.aviso(Copy.t("final.arqueo.solo"), 5.0)
			elif tramo == 1 and reloj > ARQUEO_SOLO + 6.0:
				terminar("seguir")
		"llamada":
			if reloj > 24:
				audio.descolgar()
				audio.play_fx("golpes", CHAPA + Vector3.UP)
				cambio("perdida", "03:27", Copy.t("madrugada.telefono_dejo_sonar"))
		"espera":
			if reloj >= SILENCIO_0329:
				sono = programada
				tocando = programada
				programada = false
				cambio("alarma", "03:30")
				if tocando:
					audio.sonar_alarma(j.nico.cam.global_position)
					hud.aviso(Copy.t("madrugada.suena_despertador"), 4)
				else:
					hud.aviso(Copy.t("madrugada.heladera_apagada"))
		"alarma":
			if reloj > DEMORA_GOLPES and not gente.en_camino("mariana"):
				audio.play_fx("golpes", CHAPA + Vector3.UP)
				# Aunque Nico la haya silenciado enseguida, él ya la escuchó.
				if sono:
					hud.aviso(
						Copy.t("madrugada.no_ibas_despertar") if conto else Copy.t("madrugada.vas_atender_eso"), 3.0
					)
				else:
					gente.vigilar("hombre", null, false)
					caminar("hombre", [Vector3(.24, 0, -4.72), Vector3(4.7, 0, -5.13)], PI / 2)
					hud.aviso(Copy.t("madrugada.dos_golpes_puerta"))
				cambio("golpes")
				hud.tiempo = 3.0
		"golpes":
			if reloj > 3 and tramo == 0:
				audio.play_fx("golpes", CHAPA + Vector3.UP)
				hud.aviso(Copy.t("madrugada.dos_golpes_puerta_2"))
				tramo = 1
			if reloj > 7 and tocando:
				apagar()
		"entrada":
			if tramo == 0 and not j.edificio.puertas.servicio.moviendo:
				# Si contestamos durante el cierre por viento, recién ahora puede abrir.
				if not abierta("servicio"):
					j.accion_puerta("servicio")
					return
				caminar("mariana", [Vector3(7.71, 0, 2.02), Vector3(6.77, 0, 1.34)], .94)
				tramo = 1
			elif tramo == 1 and not gente.en_camino("mariana"):
				tramo = 2
				hud.aviso(Copy.t("madrugada.entrada.cerra"))
			elif tramo == 2 and not abierta("servicio"):
				# Con la chapa cerrada se deja caer contra los estantes, abrazada a las rodillas.
				gente.reposo("mariana", "agachada")
				cambio("refugio", "", Copy.t("madrugada.mariana_quedo_lado"))
		"ayuda":
			# Si Nico no llama, ella lo pide. Y si sigue sin moverse, llama ella: no hay final forzado.
			if tramo == 0 and reloj > 7.0:
				tramo = 1
				hud.aviso(Copy.t("madrugada.nico_prestas_telefono"), 4.0)
			elif tramo == 1 and reloj > 18.0:
				tramo = 2
				hud.aviso(Copy.t("madrugada.nico_fijo_favor"), 4.0)
			elif tramo == 2 and reloj > 35.0:
				tramo = 3
				pidio = "mariana"
				caminar("mariana", [Vector3(5.6, 0, 2.6), Vector3(3.4, 0, 2.95), TELEFONO], PI)
				hud.aviso(Copy.t("madrugada.mariana_paso_lado"), 4.0)
			elif tramo == 3 and not gente.en_camino("mariana"):
				tramo = 4
				marca = reloj
				audio.play_fx("tecla", FIJO)
			elif tramo == 4 and reloj > marca + 6.0:
				cambio("retirada", "", Copy.t("madrugada.mariana_colgo_vienen"))
		"retirada":
			retirada(dt)
			if tramo == 3 and not gente.en_camino("hombre"):
				tramo = 4
				gente.ocultar("hombre")
				audio.play_fx("portazo", CONDUCTOR)
				trasladar("ruta")
			elif tramo == 4 and not playa.moviendo:
				cambio("planilla", "03:41", Copy.t("madrugada.renault_doblo_hacia"))
		"fin":
			# Mismos carteles que la entrada; el diario dura el doble.
			var desde := 0.0
			var i := 0
			while i < cartas.size():
				var dura: float = CARTEL * (2.0 if cartas[i][0] == "diario" else 1.0)
				if reloj < desde + dura:
					break
				desde += dura
				i += 1
			if i < cartas.size():
				if i != tramo:
					tramo = i
					fin_carta = desde + CARTEL * (2.0 if cartas[i][0] == "diario" else 1.0)
					if cartas[i][0] == "diario":
						ui.diario(Copy.t("final.diario.fecha_texto"), Copy.t("final.diario.titular"), DIARIO)
					else:
						ui.corte(cartas[i][0], cartas[i][1])
			elif tramo < cartas.size():
				tramo = cartas.size()
				cursor(true)
				ui.final(final_nombre, final_frase, [Copy.t("final.volver_titulo"), Copy.t("final.salir")])


var DIARIO := Copy.t("final.diario.cuerpo")

## Lo que se ve por la ventanilla cuando él está del otro lado.
var VIDRIO_OCUPADO := {
	"agua": Copy.t("madrugada.vidrio.agua"),
	"llamada": Copy.t("madrugada.vidrio.llamada"),
	"perdida": Copy.t("madrugada.vidrio.perdida"),
	"espera": Copy.t("madrugada.vidrio.espera"),
	"alarma": Copy.t("madrugada.vidrio.alarma"),
	"golpes": Copy.t("madrugada.vidrio.golpes"),
	"arqueo": Copy.t("madrugada.vidrio.arqueo"),
}


## El hombre está a la vista, del otro lado del frente.
func hombre_afuera() -> bool:
	if not gente._actores["hombre"].raiz.visible:
		return false
	var p: Vector3 = gente.posicion("hombre")
	return p.z < -4.0 and p.x > -3.0 and p.x < 3.0


func texto_accion(id: String) -> String:
	if j and j.desvio.activo:
		return j.desvio.texto(id)
	var nombres := {
		"importe/surtidor2": Copy.t("guia.accion.importe.surtidor2"),
		"pico/surtidor2": Copy.t("guia.accion.pico.surtidor2"),
		"patente/auto": Copy.t("guia.accion.patente.auto"),
		"caja/caja": Copy.t("guia.accion.caja.caja"),
		"ticket/ticket": Copy.t("guia.accion.ticket.ticket"),
		"agua/cafe": Copy.t("guia.accion.agua.cafe"),
		"termo/ventana": Copy.t("guia.accion.termo.ventana"),
		"visita/ventana": Copy.t("guia.accion.visita.ventana"),
		"llamada/fijo": Copy.t("guia.accion.llamada.fijo"),
		"duda/ventana": Copy.t("guia.accion.duda.ventana"),
		"golpes/servicio": Copy.t("guia.accion.golpes.servicio"),
		"perdida/servicio": Copy.t("guia.accion.perdida.servicio"),
		"ruben/servicio": Copy.t("guia.accion.ruben.servicio"),
		"relevo/sergio": Copy.t("guia.accion.relevo.sergio"),
		"ayuda/fijo": Copy.t("guia.accion.ayuda.fijo"),
		"planilla/planilla_relevo": Copy.t("guia.accion.planilla.planilla_relevo"),
		"arqueo/caja": Copy.t("guia.accion.arqueo.caja")
	}
	if etapa == "tareas" and vida == "ventanilla" and id in ["ventana", "mariana"]:
		return Copy.t("guia.accion.visita.ventana")
	if etapa == "termo" and tramo > 0 and id in ["ventana", "hombre"]:
		return (
			Copy.t("madrugada.observar")
			if le_pregunte or tramo < 3 or gente.en_camino("hombre")
			else Copy.t("madrugada.preguntar")
		)
	if id == "fijo" and etapa in PEDIR_AYUDA and pidio == "":
		return Copy.t("guia.accion.pedir_ayuda")
	if etapa in ["turno", "tareas"]:
		if id == "fijo" and llama != "":
			return Copy.t("guia.accion.llamada.fijo")
		if id in ["ventana", "cliente"] and cliente in ["espera", "charla"]:
			return Copy.t("guia.accion.visita.ventana")
		if id in ["ventana", "cliente"] and cliente in ["busca", "cobrar"]:
			return Copy.t("guia.accion.hablarle_ventanilla")
	return nombres.get(etapa + "/" + id, "")


func accion(id: String) -> bool:
	if j and j.desvio.activo:
		return false
	if not activo:
		return false
	var lugar: Vector3 = j.nico.position
	if id == "frente" or id == "servicio":
		var dentro: bool = j.interior(lugar)
		if (
			id == "servicio"
			and not abierta(id)
			and (
				etapa
				in ["llega", "saludo", "importe", "cargando", "pico", "patente", "caja", "ticket", "favor", "descanso"]
			)
		):
			hud.aviso(Copy.t("guia.sergio_dijo_atendiera"))
			return true
		if (
			id == "frente"
			and abierta(id)
			and (
				etapa
				in ["llega", "saludo", "importe", "cargando", "pico", "patente", "caja", "ticket", "favor", "descanso"]
			)
		):
			hud.aviso(Copy.t("guia.deje_abierta_para"))
			return true
		if id == "frente" and abierta(id) and etapa == "relevo" and tramo == 2:
			hud.aviso(Copy.t("relevo.sergio_saliendo"))
			return true
		if etapa == "cierre" and abierta(id) and not dentro:
			hud.aviso(Copy.t("guia.mejor_cerraba_desde"))
			return true
		if id == "servicio" and etapa in ["partida", "monitor", "regresa"]:
			if dentro and lugar.x >= 5.0 and lugar.x < 8.55:
				tantear_chapa()
			return true
		if id == "servicio" and etapa == "ruben":
			j.accion_puerta(id)
			cambio("envases")
			return true
		if id == "servicio" and etapa == "envases":
			hud.aviso(Copy.t("guia.ruben_queria_decirme"))
			return true
		if id == "servicio" and etapa == "golpes":
			if tocando:
				apagar()
			# Hasta que habla, la chapa no dice quién golpea.
			hablar(
				"puerta",
				Copy.t("quien.voz_otro_lado_chapa"),
				Copy.t("madrugada.puerta"),
				[Copy.t("madrugada.puerta.r1"), Copy.t("madrugada.puerta.r2")]
			)
			return true
		if id == "servicio" and etapa == "entrada":
			if tramo < 2:
				hud.aviso(Copy.t("guia.tenia_dejarla_pasar"))
			else:
				j.accion_puerta(id)
			return true
		if id == "servicio" and etapa == "perdida":
			hablar(
				"pasos",
				Copy.t("quien.voz_desde_costado"),
				Copy.t("madrugada.perdida"),
				[Copy.t("madrugada.perdida.r1")]
			)
			return true
		if (
			etapa
			in [
				"partida",
				"monitor",
				"regresa",
				"visita",
				"agua",
				"termo",
				"llamada",
				"perdida",
				"duda",
				"espera",
				"alarma",
				"golpes",
				"entrada",
				"refugio",
				"ayuda",
				"retirada",
				"planilla",
				"arqueo"
			]
		):
			if id == "frente" and etapa in ["visita", "termo", "duda"]:
				return accion("ventana")
			hud.aviso(Copy.t("guia.despues_dos_atendia"))
			return true
		return false
	if vida_atender(id):
		return true
	if etapa in ["turno", "tareas"] and atender(id):
		return true
	match id:
		"sergio":
			if etapa == "relevo" and tramo < 2:
				hablar(
					"rel_caja",
					Copy.t("quien.sergio"),
					Copy.t("relevo.rel_caja"),
					[Copy.t("relevo.rel_caja.r1")],
					"sergio"
				)
			else:
				hud.aviso(Copy.t("relevo.sergio_iba"))
		"numeros":
			audio.play_fx("papel", NUMEROS)
			j.ver("numeros", Copy.t("mariana.numeros.titulo"), Copy.t("mariana.numeros.cuerpo"))
		"planilla_relevo":
			if etapa == "planilla":
				hablar("firma", Copy.t("quien.planilla_relevo"), Copy.t("final.firma"), [Copy.t("final.firma.r1")])
			else:
				audio.play_fx("papel", planilla.global_position)
				j.ver("planilla", Copy.t("final.planilla.titulo"), Copy.t("final.martes_14_noviembre"))
		"mariana":
			if etapa == "saludo":
				hablar(
					"pedido",
					Copy.t("quien.clienta"),
					Copy.t("mariana.pedido"),
					[Copy.t("mariana.pedido.r1")],
					"mariana"
				)
			elif etapa == "refugio":
				var linea := Copy.t("madrugada.protegida")
				var respuesta := Copy.t("madrugada.protegida.r1")
				if conto:
					linea = Copy.t("madrugada.protegida.conto")
					respuesta = Copy.t("madrugada.protegida.conto.r1")
				elif pidio != "":
					linea = Copy.t("madrugada.protegida.pidio")
					respuesta = Copy.t("madrugada.protegida.pidio.r1")
				elif ofreci_fijo:
					linea = Copy.t("madrugada.protegida.fijo")
					respuesta = Copy.t("madrugada.protegida.r1")
				hablar("protegida", Copy.t("quien.mariana"), linea, [respuesta], "mariana")
			elif etapa == "ayuda":
				hud.aviso(Copy.t("madrugada.ayuda.el_fijo"))
			elif etapa == "favor":
				celular()
			elif etapa == "ticket":
				return accion("ticket")
			elif etapa == "entrada":
				hud.aviso(Copy.t("madrugada.entrada.cerra"))
			elif etapa in SIN_AVISO:
				hud.aviso(Copy.t("mariana.no_interrumpir"))
			else:
				hud.aviso(OBJETIVOS.get(etapa, Copy.t("mariana.no_interrumpir")))
		"ruben":
			if etapa == "envases":
				hablar("envases", Copy.t("quien.ruben"), Copy.t("ruben.envases"), [Copy.t("ruben.envases.r1")], "ruben")
			else:
				hud.aviso(Copy.t("ruben.salude_mano"))
		"surtidor2":
			if etapa == "importe":
				hablar(
					"importe",
					Copy.t("quien.surtidor_2_super"),
					Copy.t("mariana.importe"),
					[Copy.t("mariana.importe.r1"), Copy.t("mariana.importe.r2"), Copy.t("mariana.importe.r3")]
				)
			elif etapa == "pico":
				playa.carga(1)
				audio.play_fx("surtidor", Vector3(3, 1, -10))
				if not abierta("frente"):
					j.accion_puerta("frente")
				caminar("mariana", [PLAYA, Vector3(0, 0, -5.25), Vector3(0, 0, -2.6), MOSTRADOR])
				cambio("patente", "", Copy.t("mariana.necesitaba_patente_para"))
			elif etapa == "cargando":
				hud.aviso(Copy.t("mariana.todavia_estaba_cargando"))
			elif etapa in ["intro", "llega", "saludo"]:
				hud.aviso(Copy.t("mariana.primero_tenia_hablar"))
			else:
				return false
		"auto":
			if etapa == "patente":
				cambio("caja", "", Copy.t("mariana.bxr_406_anote"))
			elif etapa == "saludo":
				return accion("mariana")
			elif etapa == "tareas" and vida in ["camina", "ventanilla", "charla", "bano", "adentro", "vuelve"]:
				hud.aviso(Copy.t("mariana.vida.auto_vacio"), 4.0)
			elif etapa == "descanso" and tramo == 2:
				if not mirado_renault:
					mirado_renault = true
					medir("mariana:renault")
					hud.aviso(Copy.t("mariana.renault_madre") if charla_viaje else Copy.t("mariana.renault"), 5.0)
				else:
					hud.aviso(Copy.t("mariana.no_interrumpir"))
			elif (
				etapa
				in ["importe", "cargando", "pico", "caja", "ticket", "favor", "descanso", "ruben", "envases", "cierre"]
			):
				hud.aviso(Copy.t("mariana.bxr_406_renault"))
			else:
				return false
		"caja":
			if etapa == "caja":
				if lugar.z < 2.55:
					hud.aviso(Copy.t("mariana.tenia_pasar_detras"))
					return true
				hablar(
					"chapa",
					Copy.t("quien.caja_cuenta_taller"),
					Copy.t("mariana.chapa"),
					[Copy.t("mariana.chapa.r1"), Copy.t("mariana.chapa.r2"), Copy.t("mariana.chapa.r3")]
				)
			elif etapa == "ticket":
				return accion("ticket")
			elif etapa in ["llega", "saludo", "importe", "cargando", "pico", "patente"]:
				hud.aviso(OBJETIVOS[etapa])
			elif etapa == "arqueo":
				audio.play_fx("caja", Vector3(-.51, 1.24, 2.23))
				var efectivo := caja_efectivo()
				var linea := Copy.t("final.arqueo")
				if efectivo > 0:
					linea = Copy.t("final.arqueo.efectivo", {"efectivo": j.mostrador.pesos_texto(efectivo)})
				hablar(
					"arqueo", Copy.t("quien.caja_arqueo"), linea, [Copy.t("final.arqueo.r1"), Copy.t("final.arqueo.r2")]
				)
			else:
				return false
		"ticket":
			if etapa == "ticket":
				if lugar.z < 2.55:
					hud.aviso(Copy.t("mariana.tenia_pasar_detras"))
					return true
				if gente.en_camino("mariana"):
					hud.aviso(Copy.t("mariana.espere_acercara_mostrador"))
					return true
				audio.play_fx("papel", Vector3(-.84, 1.21, 2.42))
				hablar(
					"favor", Copy.t("quien.clienta"), Copy.t("mariana.favor"), [Copy.t("mariana.favor.r1")], "mariana"
				)
			elif etapa in ["llega", "saludo", "importe", "cargando", "pico", "patente", "caja"]:
				hud.aviso(Copy.t("mariana.todavia_no_habia"))
			else:
				return false
		"cafe":
			if etapa == "cierre":
				if abierta("frente") or abierta("servicio") or not j.interior(lugar):
					hud.aviso(Copy.t("cierre.antes_cafe_sergio"))
					return true
				audio.play_fx("cafe", Vector3(-3.53, 1.36, 2.24))
				# El guardado de antes de las 03:12 lo hace cambio().
				cambio("salto")
				ui.corte("03:12", Copy.t("cierre.cafe_0312"))
			elif etapa == "agua":
				audio.play_fx("cafe", Vector3(-3.53, 1.36, 2.24))
				cambio("termo", "", Copy.t("madrugada.termo_lleno"))
			else:
				return false
		"monitor":
			if etapa == "monitor":
				cambio("regresa")
			return false
		"hombre", "ventana":
			match etapa:
				"regresa":
					if tramo == 3:
						hud.aviso(Copy.t("madrugada.rejilla"))
					elif tramo >= 2:
						hud.aviso(Copy.t("madrugada.chofer"))
					else:
						hud.aviso(Copy.t("madrugada.vidrio_devolvia_propio"))
				"visita":
					hablar(
						"agua",
						Copy.t("quien.hombre"),
						Copy.t("madrugada.agua"),
						[Copy.t("madrugada.agua.r1"), Copy.t("madrugada.agua.r2"), Copy.t("madrugada.agua.r3")],
						"hombre"
					)
				"termo":
					if tramo > 0:
						if le_pregunte or tramo < 3 or gente.en_camino("hombre"):
							hud.aviso(Copy.t("madrugada.vidrio.ronda"))
						else:
							le_pregunte = true
							medir("hombre:pregunta")
							hablar(
								"ronda",
								Copy.t("quien.hombre"),
								Copy.t("madrugada.ronda"),
								[Copy.t("madrugada.ronda.r1"), Copy.t("madrugada.ronda.r2")],
								"hombre"
							)
						return true
					var linea := Copy.t("madrugada.termo")
					if callado and not revelo_el:
						revelo_el = true
						linea = Copy.t("madrugada.termo.callado")
					hablar("termo", Copy.t("quien.hombre"), linea, [Copy.t("madrugada.termo.r1")], "hombre")
				"duda":
					var opciones := [Copy.t("madrugada.duda.r1"), Copy.t("madrugada.duda.r2")]
					if j.gomeria.pista:
						opciones.append(Copy.t("madrugada.duda.r3"))
					hablar("duda", Copy.t("quien.hombre"), Copy.t("madrugada.duda"), opciones, "hombre")
				_:
					hud.aviso(
						(
							VIDRIO_OCUPADO.get(etapa, Copy.t("madrugada.seguia_otro_lado"))
							if hombre_afuera()
							else Copy.t("madrugada.vidrio_devolvia_propio")
						)
					)
		"fijo":
			if consulta_libre():
				audio.play_fx("clic", FIJO)
				hablar(
					"consulta",
					Copy.t("quien.fijo"),
					Copy.t("mariana.consulta"),
					[Copy.t("mariana.consulta.r1"), Copy.t("mariana.consulta.r2")]
				)
			elif etapa == "llamada":
				audio.descolgar()
				# Si a las dos le ofreció el fijo, ella lo dice: se le acaba la batería que cuidaba.
				var fijo := Copy.t("madrugada.fijo.bateria") if ofreci_fijo else Copy.t("madrugada.fijo")
				hablar("fijo", Copy.t("quien.mariana_telefono"), fijo, [Copy.t("madrugada.fijo.r1")])
			elif etapa in PEDIR_AYUDA:
				if pidio != "":
					hud.aviso(Copy.t("madrugada.habia_llamado_quedaba"))
				else:
					audio.play_fx("clic", FIJO)
					hablar(
						"marcar",
						Copy.t("quien.fijo"),
						Copy.t("madrugada.marcar"),
						[Copy.t("madrugada.marcar.r1"), Copy.t("madrugada.marcar.r2"), Copy.t("madrugada.marcar.r3")]
					)
			else:
				hud.aviso(Copy.t("madrugada.habia_tono"))
		_:
			return false
	return true
