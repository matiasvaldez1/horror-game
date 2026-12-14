extends Node
## Director de las dos visitas. Cada etapa tiene una condición jugable de salida.
signal cambio_etapa(nombre:String)
signal eleccion(detalle:String)
## Una fila de telemetría de ritmo: segundos jugados, hora, etapa y evento.
signal medida(fila:String)
var ensayo := false
var alarma_ensayo := true
var partida := "user://turno02.cfg"
const CONDUCTOR = Vector3(4.25,0,-9.35)
const PLAYA = Vector3(4.12,0,-6.65)
const VIDRIO = Vector3(-1.46,0,-4.61)
const CHAPA = Vector3(9.32,0,2.05)
const FIJO = Vector3(1.18,1.15,2.24)
const MOSTRADOR = Vector3(.08,0,1.13)
## Donde espera Sergio para el relevo, del lado del cliente.
const SERGIO = Vector3(.3,0,1.15)
## Paño de vidrio del frente, a la derecha de la entrada: ahí se pega el hombre.
const PANO = Vector3(1.8,0,-4.35)
## Detrás del mostrador, junto al fijo.
const TELEFONO = Vector3(1.25,0,3.05)
## Mínimo de juego real antes de cada visita, en segundos.
const MINIMO_TURNO := 150.0
## El tramo de tareas es la hora muerta: tiene que durar, pero con algo adentro.
const MINIMO_TAREAS := 270.0
## Hora muerta: el camionero llega a los tantos segundos de tareas, y el fijo suena
## si la lista no avanza (Sergio) o si ya pasó el cliente (número equivocado).
const CLIENTE_DESDE := 75.0
const LISTA_TRABADA := 200.0
const EQUIVOCADO := 185.0
const TIMBRE := 22.0
const SILENCIO_0329 := 9.0
const CLIENTE_ENTRADA := Vector3(-15.0,0,-15.6)
const CLIENTE_CAMINO := [Vector3(-6.0,0,-9.5),Vector3(-2.6,0,-6.0)]
const CAMIONETA := Vector3(-26,1.0,-17.9)
## Climax: desde el fijo se puede pedir ayuda en estas etapas.
const PEDIR_AYUDA := ["duda","espera","alarma","golpes","entrada","refugio","ayuda","arqueo"]
const OBJETIVOS = {
	"relevo":"Sergio me esperaba del otro lado del mostrador para hacer el relevo.",
	"turno":"Sergio me dejó una lista al lado de la caja. Hasta que caiga alguien, hay tiempo.",
	"llega":"El Renault blanco acaba de entrar. Esperá a que pare.",
	"saludo":"Salí por el frente. Hablá con la mujer junto al Renault, en el surtidor 2.",
	"importe":"En el surtidor 2, elegí el importe que pidió Mariana.",
	"cargando":"Esperá a que corte el surtidor.",
	"pico":"Devolvé el pico al surtidor 2.",
	"patente":"Mirá la patente del Renault. Necesitás anotarla para la cuenta del taller.",
	"caja":"Volvé al shop. Pasá detrás del mostrador y registrá la venta en la caja.",
	"ticket":"Sacá el ticket de la izquierda del teclado de la caja para dárselo a Mariana.",
	"favor":"Abrí tu celular con C y programá la alarma para las 03:30.",
	"descanso":"Mariana se va a estacionar a un costado. Dejá libre la entrada.",
	"ruben":"Dos golpes en la chapa. Abrile a Rubén por la puerta de servicio, en el depósito.",
	"envases":"Hablá con Rubén en la entrada del depósito.",
	"tareas":"Sergio me había dejado una lista en el mostrador, al lado de la caja.",
	"cierre":"Cerrá servicio y la entrada de vidrio desde adentro. Después prepará un café en el extremo izquierdo del mostrador.",
	"partida":"Algo se mueve en el estacionamiento. Acercate al monitor de la caja.",
	"monitor":"Revisá el monitor junto a la caja.",
	"regresa":"Se oyen ruedas en la piedra. Mirá afuera.",
	"visita":"Un hombre te espera en la ventanilla, a la izquierda de la entrada.",
	"agua":"Llená el termo en la cafetera y volvé a la ventanilla.",
	"termo":"Devolvé el termo por la ventanilla.",
	"llamada":"El fijo está sonando a la derecha de la caja.",
	"perdida":"Alguien te llama detrás de la puerta de chapa. Acercate por el depósito.",
	"duda":"Respondé al hombre por la ventanilla.",
	"espera":"Mariana va a salir del baño. Escuchá.",
	"alarma":"Escuchá la puerta de servicio.",
	"golpes":"Escuchaste dos golpes en el depósito. Decidí si abrir la puerta de chapa.",
	"entrada":"Dejá espacio para que entre Mariana y cerrá la puerta de servicio.",
	"refugio":"Hablá con Mariana en el depósito.",
	"ayuda":"Mariana miraba el fijo, a la derecha de la caja.",
	"retirada":"Mirá afuera por el vidrio.",
	"planilla":"Anotá la novedad en la planilla de relevo, sobre el mostrador.",
	"arqueo":"Terminá el arqueo en la caja.",
	"fin":"La noche terminó."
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
var caja_envases:Node3D
var proximo_aviso := 0.0
var intentos := 0
## Segundos de respiro después de cada tarea: nada nuevo pasa mientras corre.
var calma := 0.0
var manos_desde := -1.0
var marca := 0.0
## Hora de ficción en minutos desde la medianoche. Avanza sola, sin saltos.
var minutos := 48.0
## El hombre y lo que se dijo por la ventanilla.
var callado := false
var revelo_el := false
var encaro := false
## A quién se llamó desde el fijo: "", "comisaria", "sergio" o "mariana".
var pidio := ""
var abrio := false
## Carteles del final: [hora, frase] o ["diario"].
var cartas:Array = []
var fin_carta := 0.0
var final_nombre := ""
var final_frase := ""
var planilla:Area3D
var tareas_ensayo := {}
var pista_ensayo := false
var mostrador_ensayo := {}
var mate_ensayo := {}
## El camionero de la hora muerta: "", "camina", "espera", "busca", "cobrar", "charla", "se_va" o "listo".
## Pide por la ventanilla, Nico le pone lo que pidió en la bandeja, él deja la plata,
## Nico la guarda en el cajón y le da el vuelto. Recién ahí comenta la camioneta.
var cliente := ""
var cliente_t := 0.0
## Lo que pide: un atado de Derbi y una Cola-Coca de litro y medio. Paga con diez mil.
const PEDIDO := ["derbi","cola_coca"]
const PRECIO := 6700
const BILLETE := 10000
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
var marcas_ritmo:Array = []
## Relato de entrada, a máquina. Nico cuenta desde después: por eso el pasado.
const INTRO_CABEZA := "MARTES 14 DE NOVIEMBRE DE 2006   ·   RUTA 3, KM 412"
const INTRO := """Llovía desde la tarde. Esa lluvia finita del sur de la provincia, que nunca termina de caer y que el viento te mete adentro de la campera.

Yo tenía diecinueve años y hacía tres semanas que trabajaba en la YPN del kilómetro 412. Siempre de día, siempre con Sergio al lado, que me miraba cobrar como si le fuera a romper la caja.

Esa noche era distinta. Sergio se iba a dormir a la casa de atrás y la estación quedaba para mí. Me había dicho que a la madrugada no pasa nada: algún camión, un micro que para a mear, alguno que se perdió buscando Tres Arroyos. Que con la lista y el mate la noche se iba sola.

Le creí. A esa hora ya sabía cobrar.

Eso creía."""
var intro_listo := -1.0
var intro_seguir := false
const CARTEL := 6.0

func preparar(juego,actores,pantallas):
	j = juego
	gente = actores
	ui = pantallas
	playa = j.playa
	audio = j.sonido
	hud = j.hud
	ui.aceptada.connect(responder)
	ui.saltar_corte.connect(saltar_cartel)
	ui.relato_fin.connect(func(): if etapa=="intro": intro_seguir = true)
	j.tareas.hecha.connect(func(_id): calma = 40.0)
	j.tareas.hecha.connect(func(id):
		sin_avance = 0.0
		medir("tarea:"+id))
	ui.pip.connect(audio.voz)
	ui.tecla_celular.connect(teclear)
	ui.atras.connect(func():
		if ui.modo=="inicio": j.salir()
		else: j.poner_pausa(true))
	caja_envases = Node3D.new()
	j.mundo.add_child(caja_envases)
	caja_envases.position = Vector3(9.38,0,1.58)
	j.g.box(caja_envases,Vector3(0,.15,0),Vector3(.51,.3,.37),"#893729")
	for x in [-.18,-.06,.06,.18]:
		for z in [-.11,0,.11]:
			j.g.cyl(caja_envases,Vector3(x,.31,z),.05,.12,"#274337")
			j.g.cyl(caja_envases,Vector3(x,.403,z),.023,.09,"#315342")
	caja_envases.hide()
	# La planilla de relevo: Sergio firmó arriba, Nico firma abajo a la mañana.
	var hoja := Node3D.new()
	j.mundo.add_child(hoja)
	hoja.position = Vector3(.86,1.015,2.6)
	hoja.rotation.y = 1.48
	j.g.box(hoja,Vector3.ZERO,Vector3(.21,.002,.29),"#efe6cc")
	for i in 5:
		j.g.box(hoja,Vector3(-.075+i*.035,.0012,-.02 if i%2 else -.04),Vector3(.006,.0005,.19 if i%2 else .15),"#6f6252")
	j.g.cyl(hoja,Vector3(.12,.007,.02),.006,.13,"#1f3f8a").rotation.x = PI/2
	planilla = j.g.action(j.mundo,Vector3(.86,1.05,2.6),Vector3(.34,.12,.26),"planilla_relevo","Leer la planilla de relevo")

func saltar_cartel():
	if etapa=="fin" and ui.modo=="corte": reloj = maxf(reloj,fin_carta)

func cursor(visible:bool):
	if visible: j.tareas.frotando = false
	if not j.prueba:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if visible else Input.MOUSE_MODE_CAPTURED
	j.nico.enfocar = false
	j.blanco = null

func portada():
	ui.portada(FileAccess.file_exists(partida))
	hud.visible = false
	cursor(true)
	j.titulo.empezar()

func jugar():
	if ui.modo=="dialogo": j.conversacion.terminar()
	j.titulo.parar()
	ui.limpiar()
	hud.visible = true
	cursor(false)

func elegir_modo(opcion:String):
	if opcion=="Ajustes":
		j.ajustes.abrir()
		return
	jugar()
	if opcion=="Salir":
		j.salir()
	elif opcion=="Explorar la estación":
		hud.aviso("WASD   Caminar       E   Usar       Tab   Ronda       Esc   Pausa",6)
	else:
		activo = true
		hud.atajo.text = "C  Celular   ·   Tab  Turno"
		playa.estacionar("ruta")
		j.local.venta(false,false)
		playa.campera(false)
		playa.carga(0)
		sesion = Time.get_datetime_string_from_system()
		jugado = 0.0
		marcas_ritmo.clear()
		if opcion.begins_with("Retomar"):
			tarde()
		else:
			fijar_hora("00:48")
			cambio("intro")
			intro_listo = -1.0
			intro_seguir = false
			ui.relato(INTRO_CABEZA,INTRO)

func cambio(nueva:String,hora:String="",nota:String=""):
	etapa = nueva
	manos_desde = -1.0
	reloj = 0
	tramo = 0
	proximo_aviso = 40
	if hora!="": fijar_hora(hora)
	if nueva=="tareas": atraso = 0
	if nueva in ["turno","tareas"]: sin_avance = 0.0
	medir("etapa")
	cambio_etapa.emit(etapa)
	ambientar(etapa)
	if nota!="": hud.aviso(nota,5.4)
	else: hud.tiempo = 0.0

## Desde las 03:12 no hay recordatorios: el jugador decide con lo que ve y escucha.
## Tampoco en el arqueo: nadie empuja a Nico a terminar el turno. Si alguien se traba,
## el mundo insiste (ver `insistir`), nunca un objetivo.
const SIN_AVISO := ["partida","monitor","regresa","visita","agua","termo","llamada","perdida","duda","espera",
	"alarma","golpes","entrada","refugio","ayuda","retirada","planilla","arqueo","fin"]
## Después de las 02:05 Tab muestra la lista de Sergio como quedó, nada más.
const SOLO_LISTA := ["turno","tareas","cierre","salto"]

func fijar_hora(hora:String):
	hud.reloj.text = hora
	var partes := hora.split(":")
	if partes.size()==2: minutos = int(partes[0])*60+int(partes[1])

## Lleva la hora de pantalla hacia `hasta` para llegar cuando el reloj de juego toque `meta`.
## Nunca retrocede ni salta: como mucho apura el paso cuando falta poco.
func correr_hora(dt:float,hasta:float,meta:float):
	var resto := hasta-minutos
	if resto<=0.0: return
	var ritmo := maxf(resto/maxf(meta-reloj,12.0),25.0/540.0)
	minutos = minf(hasta,minutos+ritmo*dt)
	var m := int(minutos)
	hud.reloj.text = "%02d:%02d" % [m/60%24,m%60]

## Nico no está en medio de nada: sin herramienta ni objeto en la mano.
func libre() -> bool:
	return j.objetos.mano==null and not j.tareas.frotando

## El margen empieza cuando la escena ya puede avanzar. Tener el mate en la mano
## no debe congelar la noche ni hacer que le saquemos nada al jugador.
func puede_avanzar(listo:bool,margen:float) -> bool:
	if not listo:
		manos_desde = -1.0
		return false
	if manos_desde<0.0: manos_desde = reloj
	return libre() or reloj-manos_desde>=margen

## Música de tensión por etapa: [capa, golpe sin posición, tubos que fallan].
const CLIMA := {
	"partida":["tension_drone","golpe_tension",true], "monitor":["tension_drone","",true],
	"regresa":["tension_pulso","revelacion",true], "visita":["tension_cuerdas","",true],
	"agua":["tension_cuerdas","",true], "termo":["tension_cuerdas","",true],
	"llamada":["tension_pulso","",true], "perdida":["tension_pulso","respiracion",true],
	"duda":["tension_pulso","",true], "espera":["tension_drone","",true],
	"alarma":["tension_pulso","latido_rapido",true], "golpes":["tension_pulso","golpe_tension",true],
	"entrada":["tension_pulso","respiracion",true], "refugio":["tension_drone","",true],
	"ayuda":["tension_drone","",true], "retirada":["tension_pulso","",true],
	"arqueo":["tension_drone","",false], "fin":["","silencio_corte",false],
}

func ambientar(nueva:String):
	var clima:Array = CLIMA.get(nueva,["","",false])
	audio.tension(clima[0])
	audio.tubos_tensos(clima[2])
	if clima[1]!="": audio.cuerpo(clima[1])
	if nueva=="espera": audio.play_fx("pasos_afuera",Vector3(11.5,.3,-5.2))
	if nueva=="golpes": audio.play_fx("puerta_tension",CHAPA+Vector3.UP)
	# El tiempo acompaña: crece la tormenta al volver el Renault, un relámpago muestra al hombre
	# en el vidrio, el viento se corta antes de los golpes y al amanecer queda llovizna.
	var clima_turno = j.get("clima")
	if clima_turno:
		match nueva:
			"partida": clima_turno.forzar("tormenta",420.0)
			"visita": clima_turno.relampago(true)
			"espera": clima_turno.silencio(SILENCIO_0329)
			"retirada","arqueo": clima_turno.forzar("llovizna",600.0)
	# Chiquito lo nota antes que Nico: ladra cuando vuelve el Renault, gruñe al hombre en la ventanilla
	# y a las 03:29 ladra hacia la chapa y se calla de golpe. Ese silencio es la señal.
	var perro = j.get("perro")
	if perro:
		match nueva:
			"partida": perro.modo("inquieto")
			"regresa":
				perro.modo("inquieto")
				perro.ladrar_hacia(CONDUCTOR,3)
			"visita": perro.ladrar_hacia(VIDRIO,0)
			"espera":
				perro.ladrar_hacia(CHAPA,6)
				get_tree().create_timer(2.6).timeout.connect(func(): if etapa in ["espera","alarma"]: perro.esconderse())
			"retirada": perro.modo("libre")
	# La radio del mostrador se ensucia con la tormenta, se pierde cuando llega el hombre y a las 03:29
	# se corta del todo, junto con el perro y el viento. Cuando el Renault se va, vuelve Radio Ruta.
	# Si él sigue en el vidrio, queda muda.
	var radio = audio.get("radio")
	if radio:
		match nueva:
			"partida": radio.interferencia(.3,45.0)
			"monitor": radio.interferencia(.5,30.0)
			"regresa": radio.interferencia(.8,10.0)
			"visita","agua","termo","llamada","perdida","duda": radio.interferencia(1.0,6.0)
			"espera","alarma","golpes","entrada","refugio","ayuda","retirada","arqueo": radio.cortar(true)
			"planilla":
				radio.cortar(false)
				radio.interferencia(0.0,6.0)
				if radio.encendida:
					radio.estacion(0)
					get_tree().create_timer(7.0).timeout.connect(func():
						if etapa=="planilla" and radio.encendida and radio.actual()==0:
							hud.aviso("[ Radio Ruta ]  —…tres y cuarenta y uno en la ruta tres. Sigue la llovizna.",5.0))
			"fin": pass
			_:
				radio.cortar(false)
				radio.interferencia(0.0)

## Red para quien se traba en el clímax: no dice qué hacer, insiste lo que ya está pasando.
func insistir():
	proximo_aviso += 45.0
	match etapa:
		"monitor":
			hud.aviso("En el monitor de la caja, la imagen del playón saltó. Algo había cruzado.",4.5)
		"visita":
			audio.play_fx("nudillos",VIDRIO+Vector3.UP)
			hud.aviso("[ Golpes en la ventanilla ]",3.0)
		"agua":
			audio.voz("hombre")
			hud.aviso("—¿Y el agua, maestro?",3.5)
		"termo":
			audio.voz("hombre")
			hud.aviso("—Maestro. El termo.",3.5)
		"refugio":
			audio.voz("mariana")
			hud.aviso("—Nico…",3.0)
		"planilla":
			proximo_aviso += 45.0
			hud.aviso("La planilla de relevo seguía en el mostrador, con el renglón de novedades en blanco.",5.0)

## Pasadas las 02:04 con la lista a medias. La hora sigue a paso de madrugada hasta las 02:55
## (nunca toca las 03:12) y, en cada cuarto, la radio o Nico mismo la cantan.
const ATRASO := {135:["Dos y cuarto","Las dos y cuarto. Sergio había dicho a las dos, y lo de arriba de la lista seguía sin hacer."],
	150:["Dos y media","Dos y media. Si Sergio veía la lista así a las seis, me mataba."],
	165:["Tres menos cuarto","Tres menos cuarto. Lo de arriba de la lista no podía faltar."]}
var atraso := 0

func atrasarse(dt:float):
	correr_hora(dt,175.0,reloj+9999.0)
	for m in ATRASO:
		if minutos<m or atraso>=m: continue
		atraso = m
		var radio = audio.get("radio")
		if radio and radio.encendida and radio.actual()==0:
			hud.aviso("[ Radio Ruta ]  —%s de la madrugada en la ruta tres. Sigue lloviendo." % ATRASO[m][0],5.0)
			get_tree().create_timer(5.5).timeout.connect(func(): if etapa=="tareas": hud.aviso(ATRASO[m][1],5.0))
		else: hud.aviso(ATRASO[m][1],5.0)

func ronda():
	if etapa in SOLO_LISTA or etapa in SIN_AVISO:
		j.tareas.leer()
		return
	var texto:String = OBJETIVOS.get(etapa,"Esperá un momento.")
	if etapa=="cierre" and not abierta("servicio") and not abierta("frente"):
		texto = "Ya cerraste. Prepará un café en el extremo izquierdo del mostrador."
	if etapa=="importe": texto += "\n\nMariana pidió treinta mil de súper."
	if etapa=="caja": texto += "\n\nPatente anotada en la mano     BXR 406"
	if etapa=="favor": texto += "\n\nEscribí los cuatro números 0330 y confirmá."
	var dato := "Activada para las 03:30" if programada else "Sin programar"
	if sono: dato = "Sonando" if tocando else "Silenciada"
	j.ver("ronda","YPN   /   "+hud.reloj.text,texto+"\n\nDespertador    "+dato+"\n\n[C] Celular     [E] Usar o hablar     [Esc] Pausa")

func abierta(id:String) -> bool:
	return j.edificio.puertas[id].abierta

func trasladar(destino:String):
	playa.trasladar(destino)
	audio.play_fx("motor",playa.coche.position)

func caminar(id:String,camino:Array,angulo:float=0.0):
	gente.andar(id,camino,1.58,angulo)

## Sergio espera del otro lado del mostrador y no le saca los ojos de encima a Nico.
func relevo():
	gente.ubicar("sergio",SERGIO,-.15)
	gente.vigilar("sergio",j.nico.cam,true)
	cambio("relevo","","WASD   Caminar      Mouse   Mirar")

func despedir_sergio():
	gente.vigilar("sergio",null,false)
	if not abierta("frente"): j.accion_puerta("frente")
	gente.andar("sergio",[Vector3(.1,0,-2.3),Vector3(0,0,-5.3),Vector3(6.5,0,-5.2),Vector3(12.9,0,-4.6),Vector3(13.3,0,2.5),Vector3(13.6,0,7.5)],1.25,0.0)
	tramo = 2
	hud.aviso("—Cualquier cosa, el fijo. Chau, pibe.",3.5)

func hablar(accion:String,nombre:String,linea:String,opciones:Array,actor:String=""):
	pendiente = accion
	quien = actor
	if actor!="":
		gente.hablando(actor,true)
		var gesto := gesto_de(accion,linea)
		if gesto!="" and gente.has_method("gesto"): gente.gesto(actor,gesto,GESTOS_LUGAR.get(accion))
	var seguido:bool = j.conversacion.empezar(actor)
	var voz := actor
	if voz=="sergio" or accion.begins_with("ser_"): voz = "diego"
	if voz=="cliente" or accion.begins_with("eq_"): voz = "ruben"
	if voz=="" and ("Mariana" in nombre or "voz" in nombre.to_lower()): voz = "mariana"
	ui.dialogo(nombre,linea,opciones,voz,seguido)
	cursor(true)

## Gesto que acompaña cada línea. Las líneas sin entrada eligen por el texto.
const GESTOS := {"pedido":"manos","taller":"asentir","favor":"manos","promesa":"hombros","despedida":"asentir",
	"envases":"senalar","agua":"asentir","buscar":"hombros","termo":"senalar","protegida":"manos","dos_golpes":"negar",
	"rel_caja":"senalar","rel_lista":"senalar","rel_chapa":"senalar","rel_ventanilla":"senalar","rel_mate":"senalar","rel_fijo":"senalar",
	"cli_pedido":"manos","cli_paga":"senalar","cli_chau":"hombros"}
const GESTOS_LUGAR := {"envases":Vector3(7.5,.4,3.6),"termo":Vector3(10.5,1.0,-2.5),
	"rel_caja":Vector3(-.48,1.27,2.22),"rel_lista":Vector3(-1.0,1.02,1.86),"rel_chapa":Vector3(5.2,1.3,2.6),
	"rel_ventanilla":Vector3(-1.46,1.4,-4.0),"rel_mate":Vector3(.95,1.0,4.68),"rel_fijo":Vector3(1.18,1.15,2.24),
	"cli_paga":CAMIONETA}

func gesto_de(accion:String,linea:String) -> String:
	if GESTOS.has(accion): return GESTOS[accion]
	if linea.begins_with("No"): return "negar"
	if linea.begins_with("Sí"): return "asentir"
	if "?" in linea: return "manos"
	return ""

func guardar():
	var lista:Dictionary = j.tareas.estado()
	if ensayo:
		alarma_ensayo = programada
		tareas_ensayo = lista
		pista_ensayo = j.gomeria.pista
		mostrador_ensayo = j.mostrador.estado()
		mate_ensayo = j.mate.estado()
		return
	var datos := ConfigFile.new()
	datos.set_value("noche","alarma",programada)
	datos.set_value("noche","tareas",lista)
	datos.set_value("noche","gomeria",j.gomeria.pista)
	datos.set_value("noche","mostrador",j.mostrador.estado())
	datos.set_value("noche","mate",j.mate.estado())
	datos.set_value("noche","jugado",jugado)
	if datos.save(partida)!=OK: push_warning("No se pudo guardar el punto de reanudación.")

func tarde():
	var datos := ConfigFile.new()
	programada = true
	# Los guardados de la 0.4 no tienen tareas ni gomería: la lista arranca de cero.
	var lista := {}
	var pista := false
	var vendido := {}
	var mate := {}
	if ensayo:
		programada = alarma_ensayo
		lista = tareas_ensayo
		pista = pista_ensayo
		vendido = mostrador_ensayo
		mate = mate_ensayo
	elif datos.load(partida)==OK:
		programada = datos.get_value("noche","alarma",true)
		var guardada = datos.get_value("noche","tareas",{})
		if guardada is Dictionary: lista = guardada
		pista = bool(datos.get_value("noche","gomeria",false))
		var caja = datos.get_value("noche","mostrador",{})
		if caja is Dictionary: vendido = caja
		var guardado = datos.get_value("noche","mate",{})
		if guardado is Dictionary: mate = guardado
		# Al retomar, la telemetría sigue contando desde donde se guardó.
		if jugado<=0.0: jugado = float(datos.get_value("noche","jugado",0.0))
	for id in ["ruben","hombre","mariana","sergio","cliente"]: gente.ocultar(id)
	cliente = "listo"
	if llama!="": audio.descolgar()
	llama = ""
	# Pasó una hora: el anafe ya no está prendido y Nico no sigue con nada en la mano.
	# El mate vuelve como quedó a las dos y se seca.
	j.mate.restaurar(mate)
	var anafe:bool = j.mate.envejecer()
	manos_libres()
	# Heladeras y cajón cerrados, la bandeja vacía y en los estantes falta lo que se vendió.
	j.mostrador.restaurar(vendido)
	for id in j.edificio.puertas:
		var d:Dictionary = j.edificio.puertas[id]
		d.hoja.position.x = 0
		d.abierta = false
		d.area.set_meta("prompt","Abrir · "+d.titulo)
	j.nico.inicio()
	playa.carga(1.0)
	playa.estacionar("descanso")
	j.local.venta(true,true)
	j.edificio.chorro.hide()
	audio.canilla.stop()
	caja_envases.position = Vector3(7.52,0,3.61)
	caja_envases.show()
	j.edificio.noche()
	# Primero la lista como quedó a las dos; después lo que cambió a las 03:12.
	j.tareas.restaurar(lista)
	j.tareas.de_madrugada()
	j.gomeria.pista = pista
	j.gomeria.madrugada()
	cambio("partida","03:12","Se escuchó un portazo del lado del estacionamiento.")
	audio.play_fx("portazo",Vector3(-10.8,1,-1.62))
	if anafe:
		get_tree().create_timer(6.0).timeout.connect(func():
			if etapa in ["partida","monitor"]: hud.aviso("Me había quedado dormido con el anafe prendido. Lo apagué; la pava estaba tibia, por la mitad.",5.0))

## Lo que Nico tenía en la mano al cerrar no cruza la hora con él: las herramientas largas y el
## balde vuelven al depósito, lo del mate a la mesada y lo demás queda apoyado donde estaba.
func manos_libres():
	var b:RigidBody3D = j.objetos.mano
	j.tareas.frotando = false
	if not b: return
	var mate = j.mate
	if b in [mate.mate,mate.pava,mate.termo,mate.yerba,mate.bombilla]:
		j.objetos.soltar(false)
		mate.volver(b)
	elif b.has_meta("pose") or b.get_meta("id")=="balde":
		j.objetos.soltar(false)
		j.objetos.reponer(b)
	else: j.objetos.soltar()

func celular():
	if tocando:
		apagar()
		return
	digitos = ""
	ui.celular(hud.reloj.text,"03:30" if programada else "--:--","OK   Desactivar" if programada else "Ingresá la hora")
	cursor(true)

func teclear(tecla:String):
	if tecla=="Volver":
		jugar()
		return
	audio.play_fx("tecla",j.nico.cam.global_position)
	if programada:
		if tecla in ["OK","Aceptar"]:
			programada = false
			jugar()
			hud.aviso("Cancelé el despertador.")

		return
	if tecla in ["OK","Aceptar"]:
		if digitos!="0330":
			ui.indicacion.text = "Probá con 03:30"
			digitos = ""
			ui.lcd.text = "--:--"
			return
		if sono or etapa in ["alarma","golpes","entrada","refugio","ayuda","retirada","planilla","arqueo","fin"]:
			ui.indicacion.text = "Ya pasó la hora"
			return
		if etapa not in ["favor","descanso","ruben","envases","tareas","cierre","partida","monitor","regresa","visita","agua","termo","llamada","duda","espera"]:
			ui.indicacion.text = "Todavía es temprano"
			return
		programada = true
		audio.play_fx("guardar",j.nico.cam.global_position)
		jugar()
		hud.aviso("Alarma guardada para las 03:30.")
		if etapa=="favor":
			hablar("despedida","Mariana","Gracias, Nico. Si me ves dormida, golpeá fuerte. Tengo el sueño pesadísimo.",["Quedate tranquila. A las tres y media."],"mariana")
		return
	if tecla=="Borrar": digitos = digitos.left(maxi(0,digitos.length()-1))
	elif digitos.length()<4: digitos+=tecla
	var n := (digitos+"----").left(4)
	ui.lcd.text = n.left(2)+":"+n.right(2)
	ui.indicacion.text = "OK   Guardar" if digitos.length()==4 else "Hora y minutos"

func apagar():
	audio.silenciar_alarma()
	tocando = false
	hud.aviso("Silencié la alarma.")

func responder(i:int):
	eleccion.emit((pendiente if pendiente!="" else ui.modo)+"  /  "+str(i+1)+"  "+ui.opciones[i])
	if ui.modo=="inicio":
		elegir_modo(ui.opciones[i])
		return
	if ui.modo=="final":
		j.salir(i==0)
		return
	if ui.modo!="dialogo": return
	if quien!="": gente.hablando(quien,false)
	var turno := pendiente
	pendiente = ""
	quien = ""
	jugar()
	if j.tareas.responder(turno,i): return
	match turno:
		"rel_caja":
			hablar("rel_lista","Sergio","Te dejé la lista ahí, pegada al lado de la caja. Lo de arriba no puede faltar. Lo demás, si te da el tiempo.",["Dale. La voy tachando."],"sergio")
		"rel_lista":
			hablar("rel_chapa","Sergio","El depósito da afuera por la puerta de chapa. Si golpean la chapa, fijate bien quién es. Rubén golpea dos veces, cortito.",["Dos golpes, Rubén."],"sergio")
		"rel_chapa":
			hablar("rel_ventanilla","Sergio","A las dos cerrás el frente y la chapa, y atendés por la ventanilla. Después de las dos no entra nadie. Ni conocidos.",["Ni conocidos."],"sergio")
		"rel_ventanilla":
			hablar("rel_mate","Sergio","La pava está en el anafe, atrás tuyo. Yerba hay. Y a las seis firmás la planilla de relevo, abajo de la mía.",["Gracias, Sergio.","¿Y si pasa algo?"],"sergio")
		"rel_mate":
			if i==1: hablar("rel_fijo","Sergio","El fijo. Te pegué al lado el número de casa y el de la comisaría. Pero no va a pasar nada, pibe. Es martes.",["Es martes."],"sergio")
			else: despedir_sergio()
		"rel_fijo": despedir_sergio()
		"ser_hola":
			var previa := "No pasa nada, pibe. La primera noche es así. " if i==1 else "Bien, bien. "
			hablar("ser_lista","Sergio  /  Por teléfono",previa+recordatorio(),["Dale. Ahora lo hago."])
		"ser_lista":
			hablar("ser_chau","Sergio  /  Por teléfono","Y a las dos cerrás todo, ¿eh? Ni conocidos. Andá, que se te lava el mate.",["Chau, Sergio."])
		"eq_hola":
			hablar("eq_chau","Un muchacho  /  Por teléfono","Uh, perdoná, flaco. Me pasaron cualquier número. ¿No sabés de alguno que ande a esta hora?",["A esta hora, ninguno. Suerte."])
		"cli_pedido":
			cliente = "busca"
			cliente_t = 0.0
			j.mostrador.abrir_venta(PRECIO)
			medir("cliente:pedido")
			hud.aviso("Un Derbi y una Cola-Coca grande. Los cigarrillos, atrás de la caja; la cola, en la heladera.",5.0)
		"cli_paga":
			var linea := "Hace un rato largo que está ahí, para el lado de la gomería. Cuando pasé no había nadie adentro."
			if i==1: linea = "Una camioneta clarita, para el lado de la gomería. Cuando pasé no había nadie adentro."
			hablar("cli_chau","El camionero",linea+" —Se encogió de hombros—. Bueno, buen turno, pibe. Cerrá bien.",["Buen viaje."],"cliente")
		"cli_chau": despedir_cliente(true)
		"pedido":
			hablar("taller","Mariana","Sí, a nombre de Taller El Vasco. Si podés, dame una copia con la patente. Después se me arma un lío.",["Dale. Son treinta de súper."],"mariana")
		"taller": cambio("importe","","Tenía que cargarle treinta de súper en el dos.")
		"importe":
			if i!=1:
				hud.aviso("Pará. Me pidió treinta de súper. Mejor reviso el importe.")
				return
			audio.play_fx("llenar",Vector3(3,1,-10))
			cambio("cargando")
		"chapa":
			if i!=2:
				hud.aviso("Esa no era. Me la había anotado en la mano. [Tab]")
				return
			j.local.venta(true,false)
			audio.play_fx("caja",Vector3(-.51,1.24,2.23))
			cambio("ticket","01:21","Imprimí el vale. Faltaba darle la copia de la izquierda.")
		"favor":
			hablar("promesa","Mariana","¿Si a las tres y media sigo ahí me despertás? Me da miedo quedarme dormida hasta que aclare.",["Te pongo una alarma en mi celular."],"mariana")
		"promesa": cambio("favor","","[C]  Abrir el celular y programar las 03:30.")
		"despedida":
			caminar("mariana",[Vector3(0,0,-2.3),Vector3(0,0,-5.3),PLAYA,CONDUCTOR],PI/2)
			cambio("descanso")
		"envases":
			caja_envases.position = Vector3(7.52,0,3.61)
			caminar("ruben",[Vector3(9.35,0,5.75),Vector3(13.0,0,5.7)],PI/2)
			cambio("tareas","01:52","Rubén se fue. Sergio me había dejado una lista pegada al lado de la caja.")
		"agua":
			conto = i==1
			callado = i==2
			var frase := "Sí, mi señora. Viene atrás, tapada con la campera. La pobrecita no da más."
			if conto: frase = "¿A las tres y media te dijo? Mirá vos. Ahora duerme atrás. No hace falta que la llames."
			if callado: frase = "Gracias, maestro. Bien caliente, ¿eh? Que el viaje es largo."
			hablar("buscar","El hombre",frase,["Ya vuelvo." if callado else "Te lleno el termo. Esperame acá."],"hombre")
		"buscar": cambio("agua","","El agua caliente estaba en la cafetera.")
		"termo":
			cambio("llamada","03:23","[ Suena el teléfono de la caja ]")
			audio.llamada(FIJO)
		"fijo":
			hablar("llave","Mariana  /  Por teléfono","Es mi ex. Todavía tiene una copia de la llave. Me encerré cuando lo vi bajar de una camioneta. ¿Sigue en la ventana?",["Sí. Del otro lado del baño hay una puerta de chapa."])
		"llave":
			hablar("pasos","Mariana  /  Por teléfono","Saqué el número del ticket. Voy a salir cuando él mire para adentro. Te golpeo dos veces, ¿sí?",["Dos veces. Te espero."])
		"pasos": cambio("duda","03:27","[ Golpes en el vidrio del frente ]"); audio.play_fx("nudillos",VIDRIO+Vector3.UP)
		"duda":
			if i==2:
				encaro = true
				hablar("f100","El hombre","No. —Se quedó mirándome sin parpadear—. ¿Quién te habló de una F-100?",["Nadie. Pregunto."],"hombre")
			else: seguir_duda(i==1)
		"f100":
			# Le tocó un dato que no debía tener: se pega al vidrio y no lo suelta.
			seguir_duda(false)
			gente.acercarse_vidrio("hombre",PANO)
		"puerta":
			if i==0: responder_puerta()
			else:
				intentos += 1
				hud.aviso("—Soy yo, Nico. Por favor.")
				reloj = 0
				if intentos>=2:
					hablar("negativa","Nico","La mano me temblaba. Del otro lado de la chapa se escuchaba cómo le castañeteaban los dientes.",["Abrirle","Dejar la puerta cerrada"])
		"negativa":
			if i==0: responder_puerta()
			else:
				caminar("mariana",[Vector3(11.15,0,.4),Vector3(11.18,0,-.57)],PI)
				audio.play_fx("nudillos",VIDRIO+Vector3.UP)
				if pidio!="":
					cambio("retirada","","Me quedé quieto. Escuché cómo se alejaba. Del lado de la ruta venía una luz.")
				else:
					hablar("quieto","Nico","Me quedé quieto. Escuché cómo se alejaba y después, otra vez, los dos golpes. Esta vez en el vidrio de adelante.",["Volver a la caja"])
		"quieto":
			gente.acercarse_vidrio("hombre",PANO)
			cambio("arqueo")
		"protegida":
			audio.play_fx("nudillos",VIDRIO+Vector3.UP)
			hablar("dos_golpes","Mariana","Dos golpes en el vidrio. Otros dos. —No le abras. Así golpeaba él cuando volvía de trabajar.",["Ya llamé. Están viniendo." if pidio!="" else "Voy a pedir ayuda."],"mariana")
		"dos_golpes":
			if pidio!="": cambio("retirada")
			else: cambio("ayuda","","Mariana miraba el teléfono de la caja.")
		"marcar":
			if i==0: hablar("comisaria","Comisaría  /  Por teléfono","Comisaría, buenas noches.",["Llamo de la YPN de la ruta, kilómetro 412. Hay un hombre afuera y una chica que necesita ayuda."])
			elif i==1: hablar("casa","Sergio  /  Por teléfono","¿Nico? ¿Qué pasó?",["Hay un tipo afuera. Hay una chica que necesita ayuda."])
		"comisaria":
			hablar("ayuda_viene","Comisaría  /  Por teléfono","Ya sale un móvil. No le abra a nadie y quédese adentro.",["Gracias."])
			pidio = "comisaria"
		"casa":
			hablar("ayuda_viene","Sergio  /  Por teléfono","Voy para allá. Llamo yo a la comisaría. No abras el frente, ¿me escuchaste?",["Sí."])
			pidio = "sergio"
		"ayuda_viene":
			if etapa in ["ayuda","arqueo"]: cambio("retirada")
			else: hud.aviso("Colgué. Ahora había que esperar.")
		"firma":
			audio.play_fx("papel",planilla.global_position)
			terminar("amanecer")
		"arqueo":
			if i==0: terminar("seguir")

## --- Hora muerta: el camionero y el fijo, antes de las dos ------------------

## Lo que pasa mientras Nico hace la lista. Nada de esto asusta: llena el lugar vacío
## y deja una camioneta sin luces en la cabeza del jugador.
func hora_muerta(dt:float):
	sin_avance += dt
	if llama!="":
		timbre += dt
		if timbre>TIMBRE:
			audio.descolgar()
			medir("sin_atender:"+llama)
			# Sergio insiste una vez más un rato después; el equivocado no.
			if llama=="sergio": sin_avance = LISTA_TRABADA-60.0
			llama = ""
			hud.aviso("El teléfono dejó de sonar.",3.0)
	elif cliente in ["","listo"] and calma<=0.0:
		if not j.tareas.obligatorias() and sin_avance>=LISTA_TRABADA and int(llamadas.get("sergio",0))<2:
			llamar("sergio")
		elif etapa=="tareas" and j.tareas.obligatorias() and cliente=="listo" and reloj>=EQUIVOCADO and llamadas.is_empty():
			llamar("equivocado")
	if etapa!="tareas": return
	cliente_t += dt
	match cliente:
		"":
			if llama=="" and calma<=0.0 and reloj>=CLIENTE_DESDE:
				cliente = "camina"
				cliente_t = 0.0
				gente.ubicar("cliente",CLIENTE_ENTRADA,PI*.75)
				gente.andar("cliente",CLIENTE_CAMINO+[VIDRIO],1.3,0.0)
				audio.play_fx("portazo",CLIENTE_ENTRADA+Vector3.UP)
				medir("cliente:llega")
				hud.aviso("Sobre la entrada se escuchó la puerta de un camión.",3.5)
		"camina":
			if not gente.en_camino("cliente"):
				cliente = "espera"
				cliente_t = 0.0
				gente.mirar("cliente",j.nico.cam)
				audio.play_fx("nudillos",VIDRIO+Vector3.UP)
				hud.aviso("[ Golpean la ventanilla, a la izquierda de la entrada ]",4.0)
		"espera","busca","cobrar","charla":
			if cliente=="busca": revisar_bandeja(dt)
			elif cliente=="cobrar": revisar_cobro(dt)
			elif cliente=="charla" and j.nico.position.distance_to(VIDRIO)<3.2 and ui.modo=="": charla_cliente()
			# Si Nico no lo atiende, golpea otra vez y al final se va a cargar a otro lado.
			# Cada paso del pedido y del cobro le devuelve la paciencia.
			if cliente!="busca" and cliente_t>40.0 and cliente_t-dt<=40.0:
				audio.play_fx("nudillos",VIDRIO+Vector3.UP)
				hud.aviso({"espera":"—¿Hay alguien? Pibe…","cobrar":"—¿Y el vuelto, pibe?","charla":"—¡Pibe! Vení un cachito."}[cliente],3.0)
			if cliente_t>120.0:
				if cliente=="busca" or cliente=="espera":
					hud.aviso("—Dejá, pibe. Paro en Tres Arroyos.",3.5)
					despedir_cliente(false)
				else:
					# Ya se llevó lo suyo: el vuelto o la charla se pierden.
					hud.aviso("—Dejá el vuelto, pibe. Me voy." if cliente=="cobrar" else "—Bueno, buen turno, pibe.",3.5)
					if cliente=="cobrar": medir("cliente:sin_vuelto")
					despedir_cliente(true)
		"se_va":
			if not gente.en_camino("cliente"):
				gente.ocultar("cliente")
				cliente = "listo"
				audio.play_fx("portazo",CLIENTE_ENTRADA+Vector3.UP)
				medir("cliente:se_fue")

func llamar(quien:String):
	llama = quien
	timbre = 0.0
	llamadas[quien] = int(llamadas.get(quien,0))+1
	audio.llamada(FIJO)
	medir("fijo:"+quien)
	hud.aviso("[ Suena el teléfono de la caja ]",3.0)

## Lo que hay en la bandeja durante el pedido: lo que pidió se queda, lo otro lo devuelve.
func revisar_bandeja(dt:float):
	var faltan:Array = PEDIDO.duplicate()
	var listos:Array[RigidBody3D] = []
	for b in j.mostrador.en_bandeja():
		if b.has_meta("plata"): continue
		var m := str(b.get_meta("marca",""))
		# Tarda un poco en mirarlo antes de decir algo.
		var visto:float = b.get_meta("visto",0.0)+dt
		b.set_meta("visto",visto)
		if visto<1.0 or b.get_meta("devuelto",false): continue
		if m in faltan:
			faltan.erase(m)
			listos.append(b)
			if not b.get_meta("aceptado",false):
				b.set_meta("aceptado",true)
				cliente_t = 0.0
				if faltan.size()>0:
					audio.voz("ruben")
					gente.gesto("cliente","asentir")
					hud.aviso("—Eso. Y la cola grande." if m=="derbi" else "—Esa. Y el Derbi.",3.0)
		else:
			b.set_meta("devuelto",true)
			audio.voz("ruben")
			gente.gesto("cliente","negar")
			hud.aviso(reproche(m),3.5)
			j.mostrador.empujar(b)
			medir("cliente:devuelve:"+m)
	if faltan.is_empty():
		for b in listos: j.mostrador.llevar(b)
		audio.voz("ruben")
		gente.gesto("cliente","senalar")
		hud.aviso("—Joya. Tomá, cobrate de diez.",3.5)
		j.mostrador.pagar(BILLETE)
		cliente = "cobrar"
		cliente_t = 0.0
		medir("cliente:entrega")

## Lo que dice el camionero cuando le ponen otra cosa en la bandeja.
func reproche(m:String) -> String:
	if m=="lata_cola": return "—Esa no, la grande, pibe."
	if m=="cola_coca": return "—Con una alcanza, pibe."
	if m=="derbi": return "—Un atado nomás, pibe."
	var nombre:String = j.g.marca(m).nombre if m!="" else ""
	if nombre.begins_with("atado"): return "—Esos no, pibe. Derbi."
	if m in j.mostrador.GRANDES or m.begins_with("lata_"): return "—Esa no. Cola-Coca, la grande, pibe."
	return "—¿Y eso? No, pibe. Un Derbi y una cola grande."

## El cobro: espera el vuelto en la bandeja y que la plata quede en el cajón.
func revisar_cobro(dt:float):
	var m = j.mostrador
	for b in m.en_bandeja():
		if b==m.cambio and not m.vuelto_dado:
			var visto:float = b.get_meta("visto",0.0)+dt
			b.set_meta("visto",visto)
			if visto>=.8:
				m.llevar(b)
				cliente_t = 0.0
				audio.play_fx("papel",VIDRIO+Vector3.UP*1.0)
	if m.cobrado():
		m.cerrar_venta()
		cliente = "charla"
		cliente_t = 0.0
		medir("cliente:cobro")

## Con la plata en la caja y el vuelto en el bolsillo, recién ahí comenta la camioneta.
func charla_cliente():
	cliente_t = 0.0
	hablar("cli_paga","El camionero","Gracias, pibe. —Se guardó el vuelto sin contarlo—. Che, ¿esa camioneta parada en la banquina, sin luces, es de alguien de acá?",["Ni idea. Capaz que alguno durmiendo.","¿Qué camioneta?"],"cliente")

func despedir_cliente(pago:bool):
	j.mostrador.cerrar_venta()
	cliente = "se_va"
	cliente_t = 0.0
	gente.mirar("cliente",null)
	var vuelta:Array = CLIENTE_CAMINO.duplicate()
	vuelta.reverse()
	gente.andar("cliente",vuelta+[CLIENTE_ENTRADA],1.3,PI)
	medir("cliente:"+("pago" if pago else "sin_atender"))

## Sergio recuerda la lista sin leerla: dónde está lo que falta de arriba.
func recordatorio() -> String:
	const DONDE := {
		"basura":"La basura va al contenedor, atrás del depósito. Y bolsa nueva en los tres tachos.",
		"trapear":"El balde y el trapeador están en el depósito. El shop se marca todo con el barro.",
		"reponer":"Las cajas para la góndola y la heladera están en el depósito, rotuladas.",
	}
	const NOMBRE := {"basura":"la basura","trapear":"el piso","reponer":"la reposición"}
	var faltan:Array[String] = []
	for t in j.tareas.TAREAS:
		if t[2] and not j.tareas.hecho[t[0]]: faltan.append(t[0])
	if faltan.is_empty(): return "Lo de arriba ya está, ¿no? Lo demás, si te da el tiempo."
	var linea:String = "Lo de arriba de la lista no me lo dejes, ¿eh? "+DONDE[faltan[0]]
	if faltan.size()>1: linea += " Y después "+NOMBRE[faltan[1]]+"."
	return linea

## Atiende el fijo, la ventanilla y la caja mientras pasa algo en la hora muerta.
func atender(id:String) -> bool:
	if id=="fijo" and llama!="":
		audio.descolgar()
		var quien := llama
		llama = ""
		medir("atendio:"+quien)
		if quien=="sergio":
			hablar("ser_hola","Sergio  /  Por teléfono","¿Nico? Soy Sergio. No me puedo dormir, che. ¿Cómo viene la lista?",["Bien. Voy de a poco.","Medio trabado."])
		else:
			hablar("eq_hola","Un muchacho  /  Por teléfono","¿Remises La Estrella? Necesito un auto para Tres Arroyos. Ahora, si puede ser.",["No, acá es la YPN del 412."])
		return true
	if id in ["ventana","cliente"]:
		match cliente:
			"espera":
				hablar("cli_pedido","El camionero","Buenas, pibe. ¿Atendés? Dame un atado de Derbi y una cola, de la grande. Ponelo en la bandeja, que dejé el camión en la entrada.",["Ya te lo alcanzo."],"cliente")
				return true
			"busca":
				audio.voz("ruben")
				hud.aviso("—Un Derbi y una Cola-Coca grande, pibe. En la bandeja.",3.5)
				return true
			"cobrar":
				audio.voz("ruben")
				var falta := "—Te dejé diez lucas en la bandeja, pibe." if not j.mostrador.guardado and j.mostrador.billete.visible else "—Son tres trescientos de vuelto, pibe."
				hud.aviso(falta,3.5)
				return true
			"charla":
				charla_cliente()
				return true
			"camina","se_va":
				if id=="cliente": hud.aviso("Lo saludé con la mano.")
				return id=="cliente"
	return false

## --- Telemetría de ritmo ----------------------------------------------------

## Una fila por evento en user://ritmo.csv, para medir la duración real en una prueba a ciegas.
## Los saltos del panel (ensayo) no escriben: solo cuentan las partidas de verdad.
func medir(evento:String):
	var marca := [snappedf(jugado,.1),hud.reloj.text,etapa,evento]
	marcas_ritmo.append(marca)
	var fila := "%.1f,%s,%s,%s" % marca
	medida.emit(fila)
	if ensayo or ritmo=="" or sesion=="": return
	var nuevo := not FileAccess.file_exists(ritmo)
	var f := FileAccess.open(ritmo,FileAccess.WRITE if nuevo else FileAccess.READ_WRITE)
	if f==null: return
	if nuevo: f.store_line("sesion,segundos,hora,etapa,evento")
	f.seek_end()
	f.store_line(sesion+","+fila)

## Duración real de cada etapa y el total, para el panel y la consola.
func resumen_ritmo() -> String:
	var lineas:Array[String] = []
	var previa := ""
	var desde := 0.0
	for m in marcas_ritmo:
		if m[3]!="etapa": continue
		if previa!="": lineas.append("%s  %.0f s" % [previa,m[0]-desde])
		previa = m[2]
		desde = m[0]
	if previa!="" and previa!="fin": lineas.append("%s  %.0f s" % [previa,jugado-desde])
	lineas.append("Total  %.0f s  (%.1f min)" % [jugado,jugado/60.0])
	return "\n".join(lineas)

func seguir_duda(paso:bool):
	cambio("espera","03:29")
	audio.compresor.stop()
	if paso: caminar("hombre",[Vector3(-.92,0,-4.79)],-.81)
	gente.ubicar("mariana",Vector3(11.31,0,-.54),0.0)
	gente.quitar_campera()
	caminar("mariana",[Vector3(11.28,0,.38),Vector3(9.43,0,1.36),CHAPA],-PI/2)

func responder_puerta():
	abrio = true
	j.accion_puerta("servicio")
	cambio("entrada","","Me corrí para dejarla pasar.")

## Arma los carteles del final según lo que pasó en la noche y los pasa como en la entrada.
func terminar(ruta:String):
	if tocando: apagar()
	gente.vigilar("hombre",null,false)
	armar_cartas(ruta)
	cambio("fin","06:00")
	tramo = -1
	medir("final:"+ruta)
	print("RITMO\n"+resumen_ritmo())

func armar_cartas(ruta:String):
	cartas = []
	if ruta=="amanecer":
		var llegada := "El Renault salió sin prender las luces. El móvil llegó once minutos después y se quedó hasta que aclaró."
		if pidio=="sergio": llegada = "Sergio cruzó el playón con una linterna y el handy. El Renault ya doblaba hacia la ruta."
		elif pidio=="mariana": llegada = "Llamó ella. Yo no me había movido de al lado de la caja. El Renault se fue antes de que llegara el móvil."
		cartas.append(["03:41",llegada])
		if not abrio:
			cartas.append(["03:52","La encontraron sentada contra la chapa del baño, del lado de afuera. No me miró cuando pasó por la ventanilla."])
		if encaro:
			cartas.append(["04:30","Al oficial le conté lo de la F-100 gris. Tito la tenía anotada en el libro de la gomería, con fecha del lunes."])
		elif callado and revelo_el:
			cartas.append(["04:30","Nadie le había hablado de ninguna señora esa noche. La nombró él solo, del otro lado del vidrio."])
		elif conto:
			cartas.append(["04:30","Mariana no volvió a preguntarme por la alarma. Yo tampoco supe qué decirle."])
		cartas.append(["06:00","Sergio llegó con el termo lleno. Leyó la planilla dos veces, firmó abajo de la mía y me cebó un mate."])
		final_nombre = "AMANECER"
		final_frase = "Mariana se fue a las siete, en un remís, con el ticket del taller en el bolsillo." if abrio else "A Mariana se la llevó el móvil. Nunca supe a dónde."
	else:
		cartas.append(["05:40","Terminé el arqueo. Treinta mil de súper en la cuenta del taller. Cerraba justo, al centavo."])
		if encaro: cartas.append(["05:52","No le conté a nadie lo de la F-100. Al libro de la gomería no lo volví a abrir."])
		elif conto: cartas.append(["05:52","Por la ventanilla le había contado lo de las tres y media. Traté de no pensarlo más."])
		cartas.append(["06:00","Sergio llegó con el termo. Me preguntó cómo había ido. Le dije que había sido una noche tranquila."])
		cartas.append(["diario"])
		final_nombre = "SEGUÍ TRABAJANDO"
		final_frase = "Todavía cobro de noche. Cuando golpean dos veces, tardo en abrir."

func avanzar(dt:float):
	if not activo or j.pausa: return
	if playa.moviendo: audio.seguir_motor(playa.coche.global_position)
	jugado += dt
	if ui.modo not in ["","corte"] or j.lectura!="": return
	reloj+=dt
	calma = maxf(0.0,calma-dt)
	if etapa in ["turno","tareas"]: hora_muerta(dt)
	if reloj>proximo_aviso and etapa in SIN_AVISO: insistir()
	elif reloj>proximo_aviso and OBJETIVOS.has(etapa):
		hud.aviso(OBJETIVOS[etapa],5.0)
		proximo_aviso += 90 if etapa in ["turno","tareas"] else 33
	match etapa:
		"intro":
			# Sigue con E cuando terminó de escribirse, o sola después de un rato de silencio.
			if ui.relato_listo and intro_listo<0.0: intro_listo = reloj
			if intro_seguir or (intro_listo>=0.0 and reloj>intro_listo+12.0):
				jugar()
				relevo()
		"relevo":
			correr_hora(dt,51.0,150.0)
			if tramo==0 and reloj>9.0:
				# Si Nico no se acerca, Sergio lo llama: la E se aprende mirándolo.
				tramo = 1
				hud.aviso("—Nico. Vení un cachito, que me voy.",3.5)
				gente.gesto("sergio","manos")
			elif tramo>=2:
				var puerta:Dictionary = j.edificio.puertas.frente
				if tramo==2 and gente.posicion("sergio").z<-5.0 and puerta.abierta and not puerta.moviendo:
					j.accion_puerta("frente")
					tramo = 3
				if not gente.en_camino("sergio"):
					gente.ocultar("sergio")
					cambio("turno","","Me quedé solo. La lista estaba al lado de la caja.      Tab   Lista del turno")
		"turno":
			# La primera media hora es tranquila: lista, mate y estación vacía.
			# Mariana llega después de un mínimo de juego y un par de tareas o, si no, cuando pasó un buen rato.
			# La hora de pantalla corre hacia las 01:16 al ritmo de esa llegada y entra cuando Nico tiene las manos libres.
			var hechas:int = j.tareas.cuantas()
			var meta := 540.0
			if hechas>=2: meta = MINIMO_TURNO
			elif hechas>=1: meta = 300.0
			correr_hora(dt,76.0,maxf(meta,reloj+calma))
			var lista := reloj>=meta and calma<=0.0 and llama=="" and minutos>=75.5
			if puede_avanzar(lista,90.0):
				trasladar("dos")
				cambio("llega","01:17","Se escucharon ruedas en la piedra. Alguien entraba a la estación.")
		"llega":
			if not playa.moviendo:
				audio.play_fx("portazo",CONDUCTOR)
				gente.ubicar("mariana",CONDUCTOR,0.0)
				caminar("mariana",[Vector3(4.01,0,-7.08)],-.42)
				cambio("saludo","","Una mujer bajó del Renault. Salí a atenderla.")
		"cargando":
			playa.carga(clampf(reloj/4.0,.001,.99999))
			if reloj>=4.0:
				cambio("pico","","[ Corta el surtidor ]   E para devolver el pico.")
		"descanso":
			if tramo==0 and not gente.en_camino("mariana"):
				gente.ocultar("mariana")
				audio.play_fx("portazo",CONDUCTOR)
				trasladar("descanso")
				tramo=1
			elif tramo==1 and not playa.moviendo:
				tramo = 2
				marca = reloj
			elif tramo==2 and reloj>marca+25.0:
				gente.ubicar("ruben",CHAPA,-PI/2)
				caja_envases.show()
				audio.play_fx("golpes",CHAPA+Vector3.UP)
				cambio("ruben","01:45","[ Dos golpes en la puerta de chapa del depósito ]")
				if abierta("servicio"): cambio("envases")
		"tareas":
			if reloj>6: gente.ocultar("ruben")
			var listas:bool = j.tareas.obligatorias()
			var meta := maxf(MINIMO_TAREAS if listas else 480.0,reloj+calma)
			correr_hora(dt,124.0,meta)
			# Sin lo de arriba de la lista el cierre no llega, pero la noche no se detiene:
			# el reloj sigue, lento, y Nico se va atrasando con lo que le pidió Sergio.
			if not listas and minutos>=124.0: atrasarse(dt)
			# El cierre espera a que se vaya el camionero y a que el fijo deje de sonar.
			var quieto := cliente in ["","listo"] and llama==""
			var cerrar := listas and quieto and calma<=0.0 and reloj>=MINIMO_TAREAS and minutos>=123.5
			if puede_avanzar(cerrar,60.0):
				if minutos>=125.0: cambio("cierre","","Por fin. Era tarde: Sergio había dicho que a las dos cerrara todo.")
				else: cambio("cierre","02:05","Con eso alcanzaba. Sergio había dicho que a las dos cerrara todo.")
		"cierre":
			if reloj>6: gente.ocultar("ruben")
		"salto":
			if reloj>6.5:
				jugar()
				tarde()
		"partida":
			if tramo==0 and reloj>2.5:
				trasladar("ruta")
				tramo=1
			elif tramo==1 and not playa.moviendo:
				cambio("monitor","","El Renault ya no estaba. Capaz que había decidido seguir viaje.")
		"regresa":
			if not playa.moviendo and tramo==0:
				gente.ubicar("hombre",CONDUCTOR,0.0)
				audio.play_fx("portazo",CONDUCTOR)
				caminar("hombre",[PLAYA,Vector3(-1.46,0,-5.08),VIDRIO])
				tramo=1
			elif tramo==1 and not gente.en_camino("hombre"):
				audio.play_fx("nudillos",VIDRIO+Vector3.UP)
				gente.vigilar("hombre",j.nico.cam,true)
				cambio("visita","","[ Alguien golpea la ventanilla a la izquierda de la entrada ]")
		"agua":
			# Nadie le nombró a Mariana, pero él sí. Se dice una vez, para quien lo escuche.
			if callado and not revelo_el and reloj>4.0:
				revelo_el = true
				audio.voz("hombre")
				hud.aviso("—La señora duerme atrás, ¿viste? No le hagas ruido con la cafetera.",5.5)
		"duda":
			# Si Nico no vuelve a la ventanilla, el hombre se pega al vidrio.
			if tramo==0 and reloj>10.0:
				tramo = 1
				gente.acercarse_vidrio("hombre",PANO)
			elif tramo==1 and reloj>18.0:
				tramo = 2
				audio.play_fx("nudillos",PANO+Vector3.UP*1.4)
		"llamada":
			if reloj>24:
				audio.descolgar()
				audio.play_fx("golpes",CHAPA+Vector3.UP)
				cambio("perdida","03:27","El teléfono dejó de sonar. Escuché una voz en la puerta de servicio.")
		"espera":
			if reloj>=SILENCIO_0329:
				sono = programada
				tocando = programada
				programada = false
				cambio("alarma","03:30")
				if tocando:
					audio.sonar_alarma(j.nico.cam.global_position)
					hud.aviso("[ Suena el despertador ]",4)
				else: hud.aviso("Se había apagado el motor de la heladera. Escuché pasos al costado.")
		"alarma":
			if reloj>3.1 and not gente.en_camino("mariana"):
				audio.play_fx("golpes",CHAPA+Vector3.UP)
				if tocando:
					hud.aviso("—¿No la ibas a despertar a las tres y media?" if conto else "—¿Vas a atender eso?",3.0)
				else:
					gente.vigilar("hombre",null,false)
					caminar("hombre",[Vector3(.24,0,-4.72),Vector3(4.7,0,-5.13)],PI/2)
					hud.aviso("[ Dos golpes en la puerta de chapa ]")
				cambio("golpes")
				hud.tiempo = 3.0
		"golpes":
			if reloj>3 and tramo==0:
				audio.play_fx("golpes",CHAPA+Vector3.UP)
				hud.aviso("[ Dos golpes en la puerta de servicio ]")
				tramo=1
			if reloj>7 and tocando: apagar()
		"entrada":
			if tramo==0 and not j.edificio.puertas.servicio.moviendo:
				caminar("mariana",[Vector3(7.71,0,2.02),Vector3(6.77,0,1.34)],.94)
				tramo=1
			elif tramo==1 and not gente.en_camino("mariana"):
				tramo=2
				hud.aviso("—Cerrá, por favor.")
			elif tramo==2 and not abierta("servicio"):
				cambio("refugio","","Mariana se quedó al lado de los cajones.")
		"ayuda":
			# Si Nico no llama, ella lo pide. Y si sigue sin moverse, llama ella: no hay final forzado.
			if tramo==0 and reloj>12.0:
				tramo = 1
				hud.aviso("—Nico, ¿me prestás el teléfono?",4.0)
			elif tramo==1 and reloj>32.0:
				tramo = 2
				hud.aviso("—Nico. El fijo. Por favor.",4.0)
			elif tramo==2 and reloj>55.0:
				tramo = 3
				pidio = "mariana"
				caminar("mariana",[Vector3(5.6,0,2.6),Vector3(3.4,0,2.95),TELEFONO],PI)
				hud.aviso("Mariana pasó al lado mío y fue hasta el fijo.",4.0)
			elif tramo==3 and not gente.en_camino("mariana"):
				tramo = 4
				marca = reloj
				audio.play_fx("tecla",FIJO)
			elif tramo==4 and reloj>marca+6.0:
				cambio("retirada","","Mariana colgó. —Ya vienen.")
		"retirada":
			if tramo==0 and reloj>3.5:
				tramo = 1
				gente.vigilar("hombre",null,false)
				caminar("hombre",[Vector3(.3,0,-5.6),PLAYA,CONDUCTOR],0.0)
				hud.aviso("Sobre la ruta, lejos, se prendió una luz." if pidio!="sergio" else "En la casa de atrás se prendió una luz.",4.0)
			elif tramo==1 and not gente.en_camino("hombre"):
				tramo = 2
				gente.ocultar("hombre")
				audio.play_fx("portazo",CONDUCTOR)
				trasladar("ruta")
			elif tramo==2 and not playa.moviendo:
				cambio("planilla","03:41","El Renault dobló hacia la ruta sin prender las luces.")
		"fin":
			# Mismos carteles que la entrada; el diario dura el doble.
			var desde := 0.0
			var i := 0
			while i<cartas.size():
				var dura:float = CARTEL*(2.0 if cartas[i][0]=="diario" else 1.0)
				if reloj<desde+dura: break
				desde += dura
				i += 1
			if i<cartas.size():
				if i!=tramo:
					tramo = i
					fin_carta = desde+CARTEL*(2.0 if cartas[i][0]=="diario" else 1.0)
					if cartas[i][0]=="diario": ui.diario("VIERNES 17 DE NOVIEMBRE DE 2006","Buscan a una mujer que viajaba por la ruta 3",DIARIO)
					else: ui.corte(cartas[i][0],cartas[i][1])
			elif tramo<cartas.size():
				tramo = cartas.size()
				cursor(true)
				ui.final(final_nombre,final_frase,["Volver al título","Salir"])

const DIARIO := "Su familia pidió colaboración para dar con el paradero de Mariana E., de 34 años. Fue vista por última vez el martes a la noche en una estación de servicio del kilómetro 412. Viajaba en un Renault 9 blanco, patente BXR 406.\n\nSu ex pareja declaró que esa noche ella siguió viaje sola. La causa fue caratulada como averiguación de paradero."

## Lo que se ve por la ventanilla cuando él está del otro lado.
const VIDRIO_OCUPADO := {
	"agua":"Me miraba sin parpadear. Esperaba el termo.",
	"llamada":"No le saqué los ojos de encima mientras sonaba el teléfono.",
	"perdida":"Seguía ahí, con las manos en los bolsillos. Miraba para adentro.",
	"espera":"Tenía la cara casi pegada al vidrio. El aliento lo empañaba y se borraba.",
	"alarma":"No se movía. La lluvia le chorreaba por la cara y no se la secaba.",
	"golpes":"Él también había escuchado los golpes. Giró la cabeza hacia el costado.",
	"arqueo":"Seguía parado contra el vidrio. No había parpadeado.",
}

## El hombre está a la vista, del otro lado del frente.
func hombre_afuera() -> bool:
	if not gente._actores["hombre"].raiz.visible: return false
	var p:Vector3 = gente.posicion("hombre")
	return p.z<-4.0 and p.x>-3.0 and p.x<3.0

func texto_accion(id:String) -> String:
	var nombres := {
		"importe/surtidor2":"Elegir importe", "pico/surtidor2":"Devolver el pico",
		"patente/auto":"Anotar la patente", "caja/caja":"Registrar la venta", "ticket/ticket":"Entregar el ticket",
		"agua/cafe":"Llenar el termo", "termo/ventana":"Pasar el termo", "visita/ventana":"Atender por ventanilla",
		"llamada/fijo":"Atender el teléfono","duda/ventana":"Responderle", "golpes/servicio":"Escuchar detrás de la chapa",
		"perdida/servicio":"Escuchar detrás de la puerta", "ruben/servicio":"Abrirle a Rubén",
		"relevo/sergio":"Hablar con Sergio", "ayuda/fijo":"Llamar desde el fijo",
		"planilla/planilla_relevo":"Anotar la novedad y firmar", "arqueo/caja":"Terminar el arqueo"
	}
	if id=="fijo" and etapa in PEDIR_AYUDA and pidio=="": return "Pedir ayuda por el fijo"
	if etapa in ["turno","tareas"]:
		if id=="fijo" and llama!="": return "Atender el teléfono"
		if id in ["ventana","cliente"] and cliente in ["espera","charla"]: return "Atender por ventanilla"
		if id in ["ventana","cliente"] and cliente in ["busca","cobrar"]: return "Hablarle por la ventanilla"
	return nombres.get(etapa+"/"+id,"")

func accion(id:String) -> bool:
	if not activo: return false
	var lugar:Vector3 = j.nico.position
	if id=="frente" or id=="servicio":
		var dentro:bool = j.interior(lugar)
		if id=="servicio" and not abierta(id) and etapa in ["llega","saludo","importe","cargando","pico","patente","caja","ticket","favor","descanso"]:
			hud.aviso("Sergio me dijo que atendiera por el frente.")
			return true
		if id=="frente" and abierta(id) and etapa in ["llega","saludo","importe","cargando","pico","patente","caja","ticket","favor","descanso"]:
			hud.aviso("La dejé abierta para que Mariana pudiera pasar.")
			return true
		if etapa=="cierre" and abierta(id) and not dentro:
			hud.aviso("Mejor la cerraba desde adentro.")
			return true
		if id=="servicio" and etapa=="ruben":
			j.accion_puerta(id)
			cambio("envases")
			return true
		if id=="servicio" and etapa=="envases":
			hud.aviso("Rubén quería decirme algo.")
			return true
		if id=="servicio" and etapa=="golpes":
			if tocando: apagar()
			# Hasta que habla, la chapa no dice quién golpea.
			hablar("puerta","Una voz  /  Al otro lado de la chapa","Nico, soy Mariana. Abrime. Está mirando para el otro lado.",["Abrirle y dejarla pasar","Pedirle que espere"])
			return true
		if id=="servicio" and etapa=="entrada":
			if tramo<2: hud.aviso("Tenía que dejarla pasar primero.")
			else: j.accion_puerta(id)
			return true
		if id=="servicio" and etapa=="perdida":
			hablar("pasos","Una voz  /  Desde el costado","¡Nico! Soy la del Renault. Me escondí en el baño. Distraelo. Cuando vuelva a golpear dos veces, abrime.",["Voy a la ventana. Quedate ahí."])
			return true
		if etapa in ["partida","monitor","regresa","visita","agua","termo","llamada","perdida","duda","espera","alarma","golpes","entrada","refugio","ayuda","retirada","planilla","arqueo"]:
			if id=="frente" and etapa in ["visita","termo","duda"]:
				return accion("ventana")
			hud.aviso("Después de las dos atendía por ventanilla.")
			return true
		return false
	if etapa in ["turno","tareas"] and atender(id): return true
	match id:
		"sergio":
			if etapa=="relevo" and tramo<2:
				hablar("rel_caja","Sergio","Bueno, pibe, me voy. La caja ya la sabés: vale, patente y la copia de la izquierda para el cliente. Lo del taller va a cuenta.",["Vale, patente, copia."],"sergio")
			else: hud.aviso("Sergio ya se iba.")
		"planilla_relevo":
			if etapa=="planilla":
				hablar("firma","Planilla de relevo","Entrega: Sergio, 00:48. Recibe: Nico. Novedades del turno: dejé un renglón para cada cosa y no me alcanzó.",["Anotar lo que pasó y firmar"])
			else:
				audio.play_fx("papel",planilla.global_position)
				j.ver("planilla","YPN    /    Planilla de relevo","Martes 14 de noviembre de 2006\n\nEntrega     Sergio  ·  00:48\nRecibe       ____________\n\nNovedades   Sin novedad. Envases para Rubén.\n\nFirma de quien recibe   ____________")
		"mariana":
			if etapa=="saludo":
				hablar("pedido","Mariana","Buenas. ¿Me ponés treinta de súper? Disculpá, ¿siguen tomando la cuenta del taller?",["Sí. ¿Te hago un vale?"],"mariana")
			elif etapa=="refugio":
				var linea := "Gracias. ¿Puedo usar el teléfono? No me queda batería."
				var respuesta := "Sí. Está al lado de la caja."
				if conto:
					linea = "¿Por qué le dijiste que me ibas a despertar? Por eso sabía dónde estaba."
					respuesta = "No sabía quién era. Perdoname."
				elif pidio!="":
					linea = "Gracias. ¿Llamaste a alguien?"
					respuesta = "Sí. Están viniendo."
				hablar("protegida","Mariana",linea,[respuesta],"mariana")
			elif etapa=="ayuda": hud.aviso("—El fijo, Nico.")
			elif etapa=="favor": celular()
			elif etapa=="ticket": return accion("ticket")
			elif etapa=="entrada": hud.aviso("—Cerrá, por favor.")
			elif etapa in SIN_AVISO: hud.aviso("No quise interrumpirla.")
			else: hud.aviso(OBJETIVOS.get(etapa,"No quise interrumpirla."))
		"ruben":
			if etapa=="envases":
				hablar("envases","Rubén","Te traje los envases, pibe. Dos golpes cortitos y sabés que soy yo. Ah, dejale luz a la chica del Renault.",["Dale, Rubén. Buen viaje."],"ruben")
			else: hud.aviso("Lo saludé con la mano.")
		"surtidor2":
			if etapa=="importe":
				hablar("importe","Surtidor 2   /   Súper","Levanté el pico. ¿Cuánto me había pedido?",["$ 20.000","$ 30.000","Lleno"])
			elif etapa=="pico":
				playa.carga(1)
				audio.play_fx("surtidor",Vector3(3,1,-10))
				if not abierta("frente"): j.accion_puerta("frente")
				caminar("mariana",[PLAYA,Vector3(0,0,-5.25),Vector3(0,0,-2.6),MOSTRADOR])
				cambio("patente","","Necesitaba la patente para la cuenta del taller.")
			elif etapa=="cargando": hud.aviso("Todavía estaba cargando.")
			elif etapa in ["intro","llega","saludo"]: hud.aviso("Primero tenía que hablar con la clienta.")
			else: return false
		"auto":
			if etapa=="patente":
				cambio("caja","","BXR 406. Me anoté la patente en la mano y volví a la caja.")
			elif etapa=="saludo": return accion("mariana")
			elif etapa in ["importe","cargando","pico","caja","ticket","favor","descanso","ruben","envases","cierre"]: hud.aviso("BXR 406. Un Renault 9 blanco.")
			else: return false
		"caja":
			if etapa=="caja":
				if lugar.z<2.55:
					hud.aviso("Tenía que pasar detrás del mostrador.")
					return true
				hablar("chapa","Caja  /  Cuenta del taller","Súper · 14,29 litros · $ 30.000,00. ¿Qué patente va en el vale?",["BRX 406","BXR 460","BXR 406"])
			elif etapa=="ticket": return accion("ticket")
			elif etapa in ["llega","saludo","importe","cargando","pico","patente"]: hud.aviso(OBJETIVOS[etapa])
			elif etapa=="arqueo":
				audio.play_fx("caja",Vector3(-.51,1.24,2.23))
				hablar("arqueo","Caja  /  Arqueo","Treinta mil de súper en la cuenta del taller. El resto, en cero. Afuera, alguien seguía parado contra el vidrio.",["Cerrar la caja y terminar el turno","Todavía no"])
			else: return false
		"ticket":
			if etapa=="ticket":
				if lugar.z<2.55:
					hud.aviso("Tenía que pasar detrás del mostrador.")
					return true
				if gente.en_camino("mariana"):
					hud.aviso("Esperé a que se acercara al mostrador.")
					return true
				audio.play_fx("papel",Vector3(-.84,1.21,2.42))
				hablar("favor","Mariana","¿Te molesta si paro un rato donde están los camiones? Hace un rato cabeceé al volante.",["Para nada. Al costado del cartel hay lugar."],"mariana")
			elif etapa in ["llega","saludo","importe","cargando","pico","patente","caja"]: hud.aviso("Todavía no había impreso el vale.")
			else: return false
		"cafe":
			if etapa=="cierre":
				if abierta("frente") or abierta("servicio") or not j.interior(lugar):
					hud.aviso("Antes del café, Sergio me había pedido que cerrara las dos puertas.")
					return true
				guardar()
				audio.play_fx("cafe",Vector3(-3.53,1.36,2.24))
				cambio("salto")
				ui.corte("03:12","El tiempo pasó despacio. Me quedé tomando café atrás del mostrador.")
			elif etapa=="agua":
				audio.play_fx("cafe",Vector3(-3.53,1.36,2.24))
				cambio("termo","","Llené el termo. El hombre seguía en la ventanilla.")
			else: return false
		"monitor":
			if etapa=="monitor":
				playa.campera(true)
				trasladar("dos")
				cambio("regresa","03:17","Otra vez el mismo ruido de motor.")
			return false
		"hombre","ventana":
			match etapa:
				"visita": hablar("agua","El hombre","Buenas, maestro. ¿Me llenás el termo? Estoy haciendo ruta desde anoche.",["¿Y la mujer que manejaba el Renault?","¿Viene con la chica que me pidió que la despierte a las tres y media?","Dale, dejame el termo ahí."],"hombre")
				"termo":
					var linea := "Gracias. Che… ¿No tendrás otra llave del baño? Está ocupado hace rato."
					if callado and not revelo_el:
						revelo_el = true
						linea = "Gracias. La señora duerme atrás, ¿viste? Che… ¿No tendrás otra llave del baño? Está ocupado hace rato."
					hablar("termo","El hombre",linea,["Se traba de adentro. Ahí me están llamando."],"hombre")
				"duda":
					var opciones := ["Mi vieja. Siempre llama a esta hora.","El encargado. Está por llegar."]
					if j.gomeria.pista: opciones.append("¿Usted tiene una F-100 gris?")
					hablar("duda","El hombre","¿Quién era? Me pareció escuchar la voz de mi mujer.",opciones,"hombre")
				_: hud.aviso(VIDRIO_OCUPADO.get(etapa,"Seguía del otro lado del vidrio, mirándome.") if hombre_afuera() else "El vidrio me devolvía mi propio reflejo.")
		"fijo":
			if etapa=="llamada":
				audio.descolgar()
				hablar("fijo","Mariana  /  Por teléfono","Soy la chica del Renault. Estoy en el baño del costado. El hombre que está ahí no vino conmigo.",["¿Cómo hizo para llevarse el auto?"])
			elif etapa in PEDIR_AYUDA:
				if pidio!="": hud.aviso("Ya había llamado. Quedaba esperar.")
				else:
					audio.play_fx("clic",FIJO)
					hablar("marcar","Fijo","Al lado del teléfono estaban los dos números que había pegado Sergio con cinta.",["Comisaría","La casa de Sergio","Colgar"])
			else: hud.aviso("Había tono.")
		_: return false
	return true
