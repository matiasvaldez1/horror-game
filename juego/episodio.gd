extends Node
## Director de las dos visitas. Cada etapa tiene una condición jugable de salida.
signal cambio_etapa(nombre:String)
signal eleccion(detalle:String)
var ensayo := false
var alarma_ensayo := true
var partida := "user://turno02.cfg"
const CONDUCTOR = Vector3(4.25,0,-9.35)
const PLAYA = Vector3(4.12,0,-6.65)
const VIDRIO = Vector3(-1.46,0,-4.61)
const CHAPA = Vector3(9.32,0,2.05)
const FIJO = Vector3(1.18,1.15,2.24)
const MOSTRADOR = Vector3(.08,0,1.13)
const OBJETIVOS = {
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
	"monitor":"Revisá el monitor junto a la caja. Con C podés cambiar la alarma.",
	"regresa":"Se oyen ruedas en la piedra. Mirá afuera.",
	"visita":"Un hombre te espera en la ventanilla, a la izquierda de la entrada.",
	"agua":"Llená el termo en la cafetera y volvé a la ventanilla.",
	"termo":"Devolvé el termo por la ventanilla.",
	"llamada":"El fijo está sonando a la derecha de la caja.",
	"perdida":"Alguien te llama detrás de la puerta de chapa. Acercate por el depósito.",
	"duda":"Respondé al hombre por la ventanilla.",
	"espera":"Mariana va a salir del baño. Escuchá.",
	"alarma":"Podés silenciar el celular con C. Escuchá la puerta de servicio.",
	"golpes":"Escuchaste dos golpes en el depósito. Decidí si abrir la puerta de chapa.",
	"entrada":"Dejá espacio para que entre Mariana y cerrá la puerta de servicio.",
	"refugio":"Hablá con Mariana en el depósito.",
	"fin":"Fin de la prueba. Podés seguir explorando o volver al título desde la pausa."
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
var marca := 0.0
## Cinemática de entrada: hora y frase de cada cartel.
const INTRO := [
	["14 NOV 2006","Ruta 3, kilómetro 412. Llovía desde la tarde y no paraba de pasar camiones."],
	["00:31","Sergio me dio las llaves, me mostró la caja dos veces y se fue a dormir a la casa de atrás."],
	["00:40","«Cualquier cosa, el fijo. Y si golpean la chapa, fijate bien quién es.»"],
	["00:48","Mi primera noche solo. A esa hora ya sabía cobrar. Eso creía."],
]
const CARTEL := 6.0

func preparar(juego,actores,pantallas):
	j = juego
	gente = actores
	ui = pantallas
	playa = j.playa
	audio = j.sonido
	hud = j.hud
	ui.aceptada.connect(responder)
	ui.saltar_corte.connect(func(): if etapa=="intro": reloj = (floorf(reloj/CARTEL)+1.0)*CARTEL)
	j.tareas.hecha.connect(func(_id): calma = 40.0)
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
		if opcion.begins_with("Retomar"):
			tarde()
		else:
			hud.reloj.text = "00:48"
			cambio("intro")
			ui.corte(INTRO[0][0],INTRO[0][1])

func cambio(nueva:String,hora:String="",nota:String=""):
	etapa = nueva
	reloj = 0
	tramo = 0
	proximo_aviso = 40
	if hora!="": hud.reloj.text = hora
	cambio_etapa.emit(etapa)
	ambientar(etapa)
	if nota!="": hud.aviso(nota,5.4)
	else: hud.tiempo = 0.0

## En el clímax no hay recordatorios: el jugador decide con lo que escucha.
const SIN_AVISO := ["perdida","espera","alarma","golpes","entrada","fin"]

## Música de tensión por etapa: [capa, golpe sin posición, tubos que fallan].
const CLIMA := {
	"partida":["tension_drone","golpe_tension",true], "monitor":["tension_drone","",true],
	"regresa":["tension_pulso","revelacion",true], "visita":["tension_cuerdas","",true],
	"agua":["tension_cuerdas","",true], "termo":["tension_cuerdas","",true],
	"llamada":["tension_pulso","",true], "perdida":["tension_pulso","respiracion",true],
	"duda":["tension_pulso","",true], "espera":["tension_drone","",true],
	"alarma":["tension_pulso","latido_rapido",true], "golpes":["tension_pulso","golpe_tension",true],
	"entrada":["tension_pulso","respiracion",true], "refugio":["tension_drone","",true],
	"fin":["","silencio_corte",false],
}

func ambientar(nueva:String):
	var clima:Array = CLIMA.get(nueva,["","",false])
	audio.tension(clima[0])
	audio.tubos_tensos(clima[2])
	if clima[1]!="": audio.cuerpo(clima[1])
	if nueva=="espera": audio.play_fx("pasos_afuera",Vector3(11.5,.3,-5.2))
	if nueva=="golpes": audio.play_fx("puerta_tension",CHAPA+Vector3.UP)

func ronda():
	if etapa in ["turno","tareas"]:
		j.tareas.leer()
		return
	var texto:String = OBJETIVOS.get(etapa,"Esperá un momento.")
	if etapa=="cierre" and not abierta("servicio") and not abierta("frente"):
		texto = "Ya cerraste. Prepará un café en el extremo izquierdo del mostrador."
	if etapa=="golpes": texto += "\nPodés atenderla o pedirle que espere afuera."
	if etapa=="importe": texto += "\n\nMariana pidió treinta pesos de súper."
	if etapa=="caja": texto += "\n\nPatente anotada en la mano     BXR 406"
	if etapa=="favor": texto += "\n\nEscribí los cuatro números 0330 y confirmá."
	var dato := "Activada para las 03:30" if programada else "Sin programar"
	if sono: dato = "Sonando" if tocando else "Silenciada"
	j.ver("ronda","PAMPA   /   "+hud.reloj.text,texto+"\n\nDespertador    "+dato+"\n\n[C] Celular     [E] Usar o hablar     [Esc] Pausa")

func abierta(id:String) -> bool:
	return j.edificio.puertas[id].abierta

func trasladar(destino:String):
	playa.trasladar(destino)
	audio.play_fx("motor",playa.coche.position)

func caminar(id:String,camino:Array,angulo:float=0.0):
	gente.andar(id,camino,1.58,angulo)

func hablar(accion:String,nombre:String,linea:String,opciones:Array,actor:String=""):
	pendiente = accion
	quien = actor
	if actor!="":
		gente.hablando(actor,true)
		var gesto := gesto_de(accion,linea)
		if gesto!="" and gente.has_method("gesto"): gente.gesto(actor,gesto,GESTOS_LUGAR.get(accion))
	var seguido:bool = j.conversacion.empezar(actor)
	var voz := actor
	if voz=="" and ("Mariana" in nombre or "voz" in nombre.to_lower()): voz = "mariana"
	ui.dialogo(nombre,linea,opciones,voz,seguido)
	cursor(true)

## Gesto que acompaña cada línea. Las líneas sin entrada eligen por el texto.
const GESTOS := {"pedido":"manos","taller":"asentir","favor":"manos","promesa":"hombros","despedida":"asentir",
	"envases":"senalar","agua":"asentir","buscar":"hombros","termo":"senalar","protegida":"manos"}
const GESTOS_LUGAR := {"envases":Vector3(7.5,.4,3.6),"termo":Vector3(10.5,1.0,-2.5)}

func gesto_de(accion:String,linea:String) -> String:
	if GESTOS.has(accion): return GESTOS[accion]
	if linea.begins_with("No"): return "negar"
	if linea.begins_with("Sí"): return "asentir"
	if "?" in linea: return "manos"
	return ""

func guardar():
	if ensayo:
		alarma_ensayo = programada
		return
	var datos := ConfigFile.new()
	datos.set_value("noche","alarma",programada)
	if datos.save(partida)!=OK: push_warning("No se pudo guardar el punto de reanudación.")

func tarde():
	var datos := ConfigFile.new()
	programada = true
	if ensayo:
		programada = alarma_ensayo
	elif datos.load(partida)==OK:
		programada = datos.get_value("noche","alarma",true)
	for id in ["ruben","hombre","mariana"]: gente.ocultar(id)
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
	j.tareas.de_madrugada()
	cambio("partida","03:12","Se escuchó un portazo del lado del estacionamiento.")
	audio.play_fx("portazo",Vector3(-10.8,1,-1.62))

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
		if sono or etapa in ["alarma","golpes","entrada","refugio","fin"]:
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
	if ui.modo!="dialogo": return
	if quien!="": gente.hablando(quien,false)
	var turno := pendiente
	pendiente = ""
	quien = ""
	jugar()
	if j.tareas.responder(turno,i): return
	match turno:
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
			var frase := "Sí, mi señora. Viene atrás, tapada con la campera. La pobrecita no da más."
			if conto: frase = "¿A las tres y media te dijo? Mirá vos. Ahora duerme atrás. No hace falta que la llames."
			hablar("buscar","El hombre",frase,["Te lleno el termo. Esperame acá."],"hombre")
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
			cambio("espera","03:29")
			audio.compresor.stop()
			if i==1: caminar("hombre",[Vector3(-.92,0,-4.79)],-.81)
			gente.ubicar("mariana",Vector3(11.31,0,-.54),0.0)
			gente.quitar_campera()
			caminar("mariana",[Vector3(11.28,0,.38),Vector3(9.43,0,1.36),CHAPA],-PI/2)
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
				terminar("Me quedé quieto. Escuché cómo se alejaba y después, otra vez, los dos golpes. Esta vez en el vidrio de adelante.")
		"protegida":
			audio.play_fx("nudillos",VIDRIO+Vector3.UP)
			terminar("Sonaron dos golpes en el vidrio. Después otros dos. Mariana me agarró del brazo. «No le abras. Así golpeaba él cuando volvía de trabajar».")
		"cierre":
			if i==1: j.salir(true)

func responder_puerta():
	j.accion_puerta("servicio")
	cambio("entrada","","Me corrí para dejarla pasar.")

func terminar(frase:String):
	if tocando: apagar()
	cambio("fin","03:31")
	hablar("cierre","Fin de la prueba 0.4",frase,["Seguir explorando","Volver al título"])

func avanzar(dt:float):
	if not activo or j.pausa: return
	if playa.moviendo: audio.seguir_motor(playa.coche.global_position)
	if ui.modo not in ["","corte"] or j.lectura!="": return
	reloj+=dt
	calma = maxf(0.0,calma-dt)
	if reloj>proximo_aviso and OBJETIVOS.has(etapa) and etapa not in SIN_AVISO:
		hud.aviso(OBJETIVOS[etapa],5.0)
		proximo_aviso += 90 if etapa in ["turno","tareas"] else 33
	match etapa:
		"intro":
			var cartel := int(reloj/CARTEL)
			if cartel<INTRO.size() and cartel!=tramo:
				tramo = cartel
				ui.corte(INTRO[cartel][0],INTRO[cartel][1])
			if cartel>=INTRO.size():
				jugar()
				cambio("turno","","WASD    Caminar      E    Usar      Tab    Lista del turno")
		"turno":
			# La primera media hora es tranquila: lista, mate y estación vacía.
			# Mariana llega después de un par de tareas o, si no, cuando pasó un buen rato.
			var minutos := mini(48+int(reloj/15.0),76)
			hud.reloj.text = "%02d:%02d" % [minutos/60,minutos%60]
			var hechas:int = j.tareas.cuantas()
			if calma<=0.0 and ((hechas>=2 and reloj>60) or (hechas>=1 and reloj>300) or reloj>540):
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
			if j.tareas.obligatorias() and calma<=0.0 and reloj>20.0:
				cambio("cierre","02:05","Con eso alcanzaba. Sergio había dicho que a las dos cerrara todo.")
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
				cambio("visita","","[ Alguien golpea la ventanilla a la izquierda de la entrada ]")
		"llamada":
			if reloj>24:
				audio.descolgar()
				audio.play_fx("golpes",CHAPA+Vector3.UP)
				cambio("perdida","03:27","El teléfono dejó de sonar. Escuché una voz en la puerta de servicio.")
		"espera":
			if reloj>3.0:
				sono = programada
				tocando = programada
				programada = false
				cambio("alarma","03:30")
				if tocando:
					audio.sonar_alarma(j.nico.cam.global_position)
					hud.aviso("[ Suena el despertador ]     C    Silenciar",4)
				else: hud.aviso("Se había apagado el motor de la heladera. Escuché pasos al costado.")
		"alarma":
			if reloj>3.1 and not gente.en_camino("mariana"):
				audio.play_fx("golpes",CHAPA+Vector3.UP)
				if tocando:
					hud.aviso("—¿No la ibas a despertar a las tres y media?" if conto else "—¿Vas a atender eso?",3.0)
				else:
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

func texto_accion(id:String) -> String:
	var nombres := {
		"importe/surtidor2":"Elegir importe", "pico/surtidor2":"Devolver el pico",
		"patente/auto":"Anotar la patente", "caja/caja":"Registrar la venta", "ticket/ticket":"Entregar el ticket",
		"agua/cafe":"Llenar el termo", "termo/ventana":"Pasar el termo", "visita/ventana":"Atender por ventanilla",
		"llamada/fijo":"Atender el teléfono","duda/ventana":"Responderle", "golpes/servicio":"Escuchar a Mariana",
		"perdida/servicio":"Escuchar detrás de la puerta", "ruben/servicio":"Abrirle a Rubén"
	}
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
			hablar("puerta","Mariana  /  Al otro lado de la chapa","Nico, abrime. Soy yo. Está mirando para el otro lado.",["Abrirle y dejarla pasar","Pedirle que espere"])
			return true
		if id=="servicio" and etapa=="entrada":
			if tramo<2: hud.aviso("Tenía que dejarla pasar primero.")
			else: j.accion_puerta(id)
			return true
		if id=="servicio" and etapa=="perdida":
			hablar("pasos","Una voz  /  Desde el costado","¡Nico! Soy la del Renault. Me escondí en el baño. Distraelo. Cuando vuelva a golpear dos veces, abrime.",["Voy a la ventana. Quedate ahí."])
			return true
		if etapa in ["partida","monitor","regresa","visita","agua","termo","llamada","perdida","duda","espera","alarma","golpes","entrada","refugio"]:
			if id=="frente" and etapa in ["visita","termo","duda"]:
				return accion("ventana")
			hud.aviso("Después de las dos atendía por ventanilla.")
			return true
		return false
	match id:
		"mariana":
			if etapa=="saludo":
				hablar("pedido","Mariana","Buenas. ¿Me ponés treinta de súper? Disculpá, ¿siguen tomando la cuenta del taller?",["Sí. ¿Te hago un vale?"],"mariana")
			elif etapa=="refugio":
				hablar("protegida","Mariana","¿Le dijiste que me ibas a despertar?" if conto else "Gracias. ¿Puedo usar el teléfono? No me queda batería.",["Le conté lo de la alarma. Perdoname." if conto else "Sí, vení. Está al lado de la caja."],"mariana")
			elif etapa=="favor": celular()
			elif etapa=="ticket": return accion("ticket")
			else: hud.aviso(OBJETIVOS.get(etapa,"No quise interrumpirla."))
		"ruben":
			if etapa=="envases":
				hablar("envases","Rubén","Te traje los envases, pibe. Dos golpes cortitos y sabés que soy yo. Ah, dejale luz a la chica del Renault.",["Dale, Rubén. Buen viaje."],"ruben")
			else: hud.aviso("Lo saludé con la mano.")
		"surtidor2":
			if etapa=="importe":
				hablar("importe","Surtidor 2   /   Súper","Levanté el pico. ¿Cuánto me había pedido?",["$ 20,00","$ 30,00","Lleno"])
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
				hablar("chapa","Caja  /  Cuenta del taller","Súper · 15,79 litros · $ 30,00. ¿Qué patente va en el vale?",["BRX 406","BXR 460","BXR 406"])
			elif etapa=="ticket": return accion("ticket")
			elif etapa in ["llega","saludo","importe","cargando","pico","patente"]: hud.aviso(OBJETIVOS[etapa])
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
				"visita": hablar("agua","El hombre","Buenas, maestro. ¿Me llenás el termo? Estoy haciendo ruta desde anoche.",["¿Y la mujer que manejaba el Renault?","¿Viene con la chica que me pidió que la despierte a las tres y media?"],"hombre")
				"termo": hablar("termo","El hombre","Gracias. Che… ¿No tendrás otra llave del baño? Está ocupado hace rato.",["Se traba de adentro. Ahí me están llamando."],"hombre")
				"duda": hablar("duda","El hombre","¿Quién era? Me pareció escuchar la voz de mi mujer.",["Mi vieja. Siempre llama a esta hora.","El encargado. Está por llegar."],"hombre")
				_: hud.aviso("El vidrio me devolvía mi propio reflejo.")
		"fijo":
			if etapa=="llamada":
				audio.descolgar()
				hablar("fijo","Mariana  /  Por teléfono","Soy la chica del Renault. Estoy en el baño del costado. El hombre que está ahí no vino conmigo.",["¿Cómo hizo para llevarse el auto?"])
			else: hud.aviso("Había tono.")
		_: return false
	return true
