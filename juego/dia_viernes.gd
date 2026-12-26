extends "res://dia.gd"
## Viernes 17 · escalada. Sergio no lo mira, los tres mensajes de la madre, doña Irma; el sobre con las
## fotos, las cubiertas y el volante (reales, los tres dejan rastro), ella junto al surtidor (culpa) y, al
## cierre, los mensajes de Cami: la decisión «mensajes_cami».
## Nada de esto arma el mundo: usa lo que ya está (acecho, culpa, cosas_nico, tareas, celular, tele,
## corriente, perro) y lo pide en su paso. Lo único propio es el visor de las copias y del volante (Visor,
## al final), que está en el árbol desde la carga.
## Lo que el día deja en «datos»: vie_sergio, vie_irma, vie_madre ("mintio" | "hijo" | "callo", al cerrar),
## vie_copias, vie_vio_julian, vie_volante_leido, vie_camila, vie_casilla (la escribe bandeja.gd), volante
## ("pegado" | "arrancado") y, por los sistemas, auto_nico, acecho, sustos, sms y cami_hilo.
## [paso, zona que lo hace avanzar, decisión que se toma ahí]. Lo que arranca solo (una charla, una visita,
## la lista) no lleva zona: lo trae el mundo y, si nadie hace nada, lo resuelve el tope.
const PASOS := {
	"vie_turno": [["sergio", "", ""], ["sms", "", ""], ["irma", "", ""]],
	"vie_sola": [["sergio_se_va", "", ""], ["camionero", "", ""]],
	"vie_fotos":
	[["sobre", "bandeja", ""], ["cubiertas", "monitor", ""], ["volante", "volante", ""], ["surtidor", "", ""]],
	"vie_mensajes":
	[["lista", "", ""], ["nokio", "", "mensajes_cami"], ["hilo", "", ""], ["casilla", "", ""], ["cerrar", "", ""]],
}
## Segundos de cada paso: cuándo la pista pasa a detallada y cuándo el mundo lo resuelve.
const TOPES := {
	"sergio": [40.0, 150.0],
	"sms": [45.0, 120.0],
	"irma": [60.0, 180.0],
	"sergio_se_va": [30.0, 40.0],
	"camionero": [60.0, 200.0],
	"sobre": [100.0, 240.0],
	"cubiertas": [45.0, 150.0],
	"volante": [60.0, 200.0],
	"surtidor": [100.0, 200.0],
	"lista": [100.0, 300.0],
	"nokio": [60.0, 130.0],
	"cerrar": [60.0, 180.0],
}
## La hora de guion de cada paso que no es el primero de su tramo. El reloj sólo va para adelante.
const HORAS := {
	"sms": "18:20",
	"irma": "19:00",
	"cubiertas": "22:05",
	"volante": "22:30",
	"surtidor": "22:45",
	"cerrar": "23:40",
}
const IRMA := "vec_peaton"
const JULIAN := "hombre"
const CAMION := "cliente"
const CULPA := "surtidor_empapada"
const SMS := ["mama_viernes_uno", "mama_viernes_dos", "mama_viernes_tres"]
## Lo que el jueves deja en datos.jue_sergio si Nico dijo «Uno de Buenos Aires.» (lo escribe dia_jueves.gd).
const JUE_BUSCAN := "uno"
## Sergio, de espaldas a la puerta y a la tele: no se da vuelta en todo el día.
const RUMBO_SERGIO := -.15
## Doña Irma viene de la punta del playón hasta la puerta del shop.
const PUERTA_IRMA := Vector3(.30, 0, -5.6)
const CAMINO_IRMA := [Vector3(-9.5, 0, -8.4), Vector3(-2.8, 0, -6.0)]
const HABLA_IRMA := 3.8
## Julián, agachado junto a la rueda trasera del auto de Nico: la Cámara 2 lo tiene en cuadro. Se va
## caminando por debajo de la cámara, hacia el fondo.
const JULIAN_AUTO := Vector3(9.95, 0, 1.3)
const JULIAN_SALE := [Vector3(10.0, 0, 5.2), Vector3(8.4, 0, 9.6)]
const JULIAN_DURA := 28.0
## Ella, de frente al papel, al costado de la isla del surtidor 2.
const CAMILA := Vector3(4.2, 0, -10.5)
const CAMILA_LEJOS := 9.0
const CAMILA_HABLA := 8.0
## Segundos entre un susto real y el de culpa: nunca en el mismo minuto.
const ENTRE_CAPAS := 60.0
const RONDA := .25
## Lo que tarda la carga del camionero y lo que espera la madre para contestar.
const CARGA := 9.0
const MADRE_TARDA := 25.0
## El Nokio abierto sin que nadie lo toque: a los 60 s vuelve a «Abrir»; a los 120 se guarda.
const NOKIO_AVISA := 60.0
## Lo que se le deja al pensamiento de cierre dentro del tope del último paso.
const RELATO := 14.0
const NOKIO_CIERRA := 120.0
var visor: Visor
var _cola: Array = []
var _sub := ""
var _t := 0.0
var _ronda := 0.0
## Segundos desde la ronda anterior (la ronda no cae justo cada RONDA).
var _lapso := 0.0
var _hora := ""
var _carga := 0.0
var _golpe2 := false
var _julian := false
## Julián ya se está yendo (camina hasta salir de cuadro y recién ahí deja de estar).
var _yendo := false
var _camara := 0.0
var _mirada := 0.0
var _madre := -1.0
var _nokio_t := 0.0
var _quieto := 0.0
var _avisado := false
var _afuera := false
var _sobre_solo := false
var _falta_dejar := false
## Cuándo se pegó el volante (segundos de juego de esta sesión): ella no aparece hasta un minuto después.
var _volante_en := -1000.0
var _conectado := false


func pasos() -> Dictionary:
	return PASOS


func topes() -> Dictionary:
	return TOPES


func montar(juego, director):
	super(juego, director)
	visor = Visor.new()
	visor.montar(j)
	visor.cerro.connect(_visor_cerro)
	j.hud.panel.add_child(visor)
	# El camión del camionero, armado y oculto desde la carga: la visita no arma nada en pleno juego.
	if d.elenco and d.elenco.has_method("_auto_de"):
		var camion: Node3D = d.elenco._auto_de("camion")
		camion.get_node("Casco").collision_layer = 0
		camion.hide()
	# La Cámara 2 no dibujó nunca: su primer cuadro se paga acá, detrás de la carga, y no con el siseo.
	j.local.vista_camara("costado")
	# El volante de la estación tapa justo al del acecho, que es el que lleva el rastro: uno solo a la vista.
	j.local.volante.position = j.acecho.COLUMNA + Vector3(0, 0, .004)
	j.tareas.hecha.connect(_hecha)
	j.culpa.se_fue.connect(_se_fue)
	j.cosas_nico.mochila_tocada.connect(_mochila)
	_conectar()


## La bandeja la monta el celular: si todavía no estaba al montar el día, se conecta al entrar.
func _conectar():
	if _conectado or d.bandeja == null:
		return
	_conectado = true
	d.bandeja.cami.connect(_cami)


func _mio() -> bool:
	return d.activo and d._dia == self


# --- Ayudas ----------------------------------------------------------------


## Algo para dentro de un rato, con Nico libre: [segundos, qué]. Cada paso empieza con la cola vacía.
func _en(segundos: float, que: Callable):
	_cola.append([segundos, que])


func _nico() -> Vector3:
	return j.nico.global_position


func _metros(p: Vector3) -> float:
	var n := _nico()
	return Vector2(n.x - p.x, n.z - p.z).length()


func _en_salon() -> bool:
	var p := _nico()
	return absf(p.x) < 5.0 and p.z > -4.0 and p.z < 5.0


func _libre() -> bool:
	return j.ui.modo == "" and j.lectura == ""


## Lo que alguien dice al pasar, sin abrir una charla: el renglón de abajo, con su voz.
func _decir(actor: String, texto: String, segundos := 3.0):
	d.habladas += 1
	j.hud.aviso(texto, segundos, 2)
	if actor != "nico" and j.gente._actores.has(actor):
		j.sonido.voz(d.h.VOCES.get(actor, actor))
		j.gente.murmurar(actor, texto)


## Una línea con respuestas. Doña Irma lleva su nombre; Sergio habla sin mirarlo.
func _hablar(nodo: String, actor: String, linea: String, opciones: Array, tachadas: Array = []):
	if actor == IRMA:
		d.habladas += 1
		d._dicho = [nodo, actor, linea, opciones, tachadas]
		d.h.hablar("d/" + nodo, Copy.t("fondo.irma.nombre"), linea, opciones, actor)
		return
	d.hablar(nodo, actor, linea, opciones, tachadas)
	if actor == "sergio":
		_sergio_no_mira()


## La charla lo haría mirar a Nico: hoy no. Ni los ojos ni el cuerpo.
func _sergio_no_mira():
	var a = j.gente._actores.get("sergio")
	if a == null or not a.raiz.visible or j.gente.en_camino("sergio"):
		return
	a.mira = null
	a.soltar = 0.0
	a.vigila = null
	a.rumbo = RUMBO_SERGIO


func _musica(nivel: float, segundos: float):
	if j.get("musica"):
		j.musica.tension(nivel, segundos)


## La clave de un texto que el director vuelve a leer por su cuenta (el cierre, la libreta). Va escrita
## dos veces a propósito: la segunda, en Copy.t, es la que cuenta herramientas/copy.py como uso.
func _c(clave: String, _texto: String) -> String:
	return clave


## El rastro ya está anotado en la partida (1: en el mundo; 2: Nico se lo llevó).
func _dejado(id: String) -> int:
	var hechos = d.datos.get("acecho")
	return int(hechos.get(id, 0)) if hechos is Dictionary else 0


## Qué le contestó a la madre: "mintio", "hijo" o "callo". Lo dice la bandeja.
func madre() -> String:
	# Se lee de los datos sin pasar por la bandeja, que al preguntarle deja su diccionario armado.
	var envios = d.datos.get("sms_envio")
	var envio = envios.get(SMS[2]) if envios is Dictionary else null
	var i: int = int(envio[0]) if envio is Array and not envio.is_empty() else -1
	return "mintio" if i == 0 else ("hijo" if i == 1 else "callo")


## El sobre conserva el orden de las tomas. Cada foto del miércoles exige su propia escena.
func copias() -> Array:
	var lista := []
	if d.datos.get("mie_corrida", false):
		lista.append(["foto_1", Copy.t("viernes.reverso_corriendo"), ""])
	if d.datos.get("mie_ventanilla", false):
		lista.append(["foto_2", Copy.t("viernes.reverso_ventanilla"), Copy.t("viernes.foto_ventanilla")])
	if d.decision("tapar") == "volvio":
		lista.append(["foto_3", Copy.t("viernes.reverso_pala"), Copy.t("viernes.foto_pala")])
	if d.datos.get("jue_surtidor", false):
		lista.append(["foto_4", Copy.t("viernes.reverso_surtidor"), ""])
	lista.append(["foto_5", Copy.t("viernes.reverso_casa"), ""])
	return lista


# --- Entrar a un tramo y a un paso -------------------------------------------


func fase(id: String, _retoma: bool):
	_conectar()
	# Al llegar guarda la mochila en su armario, como cada tarde: de ahí la saca para irse a pie.
	if not d.datos.get("vie_empezo", false):
		d.datos["vie_empezo"] = true
		d.datos["nico_mochila_abierta"] = false
		j.cosas_nico.mochila_en("armario")
	# Chiquito, atado enfrente desde la tarde: doña Irma lo cuenta a las siete.
	if j.perro.tarea != "atado":
		j.perro.atado(d.vida.rutinas.IRMA_ATADERO)
	# Con el perro atado en su galería, ella no tiene a qué cruzar: se queda en casa (viene una vez, a las siete).
	d.vida.rutinas.irma_a("casa")
	j.local.pegar_volante(_dejado("volante") == 1)
	_julian_fuera()
	# Sergio atiende de espaldas: la puesta del playón lo giraría hacia Nico cada vez que se acerca. En
	# este tramo no hay visitas; al salir, la puesta se vuelve a prender sola con el tramo que sigue.
	if id == "vie_turno":
		d.elenco.set_process(false)
	_madre = -1.0
	# Contestó y la respuesta de ella todavía no entró (una partida retomada): entra enseguida.
	if (
		madre() != "callo"
		and d.bandeja.estado("mama_viernes_no_fui") == ""
		and d.bandeja.estado("mama_viernes_hijo") == ""
	):
		_madre = 5.0
	if id == "vie_mensajes":
		j.tareas.abrir_cierre(true)
		j.tareas.cierre_extra("mensajes", Copy.t("viernes.lista_ultimo"), "nico")


func paso(id: String):
	_cola.clear()
	_sub = ""
	_t = 0.0
	_ronda = 0.0
	_hora = HORAS.get(id, "")
	_golpe2 = false
	_mirada = 0.0
	_afuera = false
	_falta_dejar = false
	match id:
		"sergio":
			if d.datos.has("vie_sergio"):
				_en(1.0, avanzar_paso)
			else:
				j.tele.prender(true)
				j.tele.placa("viernes")
				_sub = "entra"
			_sergio_no_mira()
		"sms":
			_sergio_no_mira()
			if not j.celular.prendido():
				j.celular.prender("guion")
			for i in SMS.size():
				if d.bandeja.estado(SMS[i]) == "":
					_en(1.5 + 1.4 * i, d.bandeja.llegar.bind(SMS[i]))
		"irma":
			_sergio_no_mira()
			if d.datos.has("vie_irma"):
				_en(1.0, avanzar_paso)
			else:
				_irma_viene()
		"sergio_se_va":
			if j.gente._actores.sergio.raiz.visible:
				_en(.8, _decir.bind("sergio", Copy.t("viernes.sergio_se_va"), 4.5))
		"camionero":
			_sub = "viene"
			_en(5.0, _camion_llega)
		"sobre":
			if _dejado("sobre_fotos") == 0:
				j.sonido.play_fx("golpe_ventanilla", j.acecho.BANDEJA + Vector3(0, .45, -.12))
				j.acecho.dejar("sobre_fotos")
		"cubiertas":
			if j.cosas_nico.tajeado():
				_sub = "fue"
			else:
				_sub = "antes"
				_en(1.0, _julian_llega)
				_en(10.0, _siseo)
		"volante":
			if _dejado("volante") == 0:
				# El papel ya está; el rastro se anota con el primer cuadro, a la hora del paso.
				d.datos.volante = "pegado"
				j.local.pegar_volante(true)
				_falta_dejar = true
			elif d.datos.get("vie_volante_leido", false):
				_sub = "leido"
		"surtidor":
			_sub = "espera"
		"lista":
			if _cinco_listos():
				_en(1.0, d.objetivo.bind("nokio"))
		"nokio":
			_sub = "sienta"
			_nokio_t = 0.0
			_avisado = false
			# Ya estaba decidido (una partida retomada después de elegir): no vuelve a preguntar.
			if d.decision("mensajes_cami") != "":
				_en(.5, _tras_decision)
			else:
				_en(1.2, _sentar)


# --- Cada cuadro -------------------------------------------------------------


func avanzar(dt: float) -> bool:
	if _hora != "":
		# La hora de guion entra con el primer cuadro del paso: nunca para atrás ni más allá del tramo.
		if Tramos.reloj(_hora) > int(d.h.minutos):
			d.h.fijar_hora(_hora)
		_hora = ""
	if _falta_dejar:
		_dejar_volante()
	_t += dt
	var cola := _cola
	_cola = []
	for fila in cola:
		fila[0] -= dt
		if fila[0] > 0.0:
			_cola.append(fila)
	var en: String = d.paso
	for fila in cola:
		# Si uno de los pendientes cambió el paso, los demás eran del paso anterior.
		if fila[0] <= 0.0 and d.paso == en:
			fila[1].call()
	if _madre >= 0.0:
		_madre -= dt
		if _madre < 0.0:
			d.bandeja.llegar("mama_viernes_no_fui" if madre() == "mintio" else "mama_viernes_hijo")
	if _julian:
		_seguir_julian(dt)
	_ronda -= dt
	_lapso += dt
	var ronda := _ronda <= 0.0
	if ronda:
		_ronda = RONDA
	match d.paso:
		"sergio", "sms", "irma":
			if ronda:
				_sergio_no_mira()
				_seguir_turno()
		"sergio_se_va":
			if ronda and _t > 6.0 and not j.gente.en_camino("sergio"):
				avanzar_paso()
		"camionero":
			_seguir_camion(dt, ronda)
		"sobre":
			if not _golpe2 and d.tiempo_paso >= TOPES.sobre[0] and _dejado("sobre_fotos") == 1:
				_golpe2 = true
				j.sonido.play_fx("golpe_ventanilla", j.acecho.BANDEJA + Vector3(0, .45, -.12))
		"cubiertas":
			# Al lado del auto y mirándolo.
			var auto: Vector3 = j.cosas_nico.AUTO + Vector3.UP * .5
			var cam: Camera3D = j.nico.cam
			if (
				ronda
				and _sub == "fue"
				and not j.adentro
				and _metros(j.cosas_nico.AUTO) < 3.2
				and (-cam.global_basis.z).angle_to(auto - cam.global_position) < deg_to_rad(32.0)
			):
				_sub = "visto"
				_decir("nico", Copy.t("viernes.nico_cubiertas"), 4.5)
				_musica(.75, 1.5)
				_en(6.0, avanzar_paso)
		"volante":
			if ronda:
				_seguir_volante()
		"surtidor":
			if ronda:
				_seguir_surtidor(_lapso)
		"lista":
			# El sobre que nadie levantó se abre al pasar por la ventanilla para el cierre.
			if ronda and not _sobre_solo and _dejado("sobre_fotos") == 1 and _metros(j.acecho.BANDEJA) < 2.0:
				if not _abrio_sobre() and _libre() and j.objetos.mano == null:
					_sobre_solo = true
					_abrir_copias()
		"nokio":
			# El teléfono se guardó sin elegir nada: los mensajes quedan como estaban.
			if _sub in ["abierto", "borro"] and not j.celular.abierto:
				_tras_decision()
		"hilo", "casilla":
			# La hoja ya no está y el paso no se movió: sigue por donde quedó la decisión.
			if not j.hud.lector.abierta:
				if d.decision("mensajes_cami") == "" and j.celular.abierto:
					_al_submenu()
				else:
					_tras_decision()
		"cerrar":
			if ronda:
				_seguir_cierre()
			# El tope del paso incluye lo que dura el pensamiento de cierre: se va antes.
			if d.tiempo_paso >= TOPES.cerrar[1] - RELATO and d.paso == "cerrar":
				resolver()
				return true
	if ronda:
		_lapso = 0.0
	return super(dt)


## Con algo abierto en pantalla: el Nokio que sube solo, la hoja de lectura y la Cámara 2.
func esperar(dt: float):
	if _julian:
		_seguir_julian(dt)
	if d.fase != "vie_mensajes":
		return
	var c = j.celular
	match d.paso:
		"nokio":
			if _sub == "borro":
				_t += dt
				if _t > 2.6:
					j.cerrar()
					_tras_decision()
				return
			if _sub != "abierto":
				return
			if j.hud.lector.abierta:
				d.objetivo("hilo", false)
				return
			if not c.abierto or c.modo not in ["opciones", "confirmar", "aviso"]:
				# «Atrás», o lo guardó: a conciencia, con el menú abierto delante.
				j.cerrar()
				_tras_decision()
				return
			if c.quieto < _quieto:
				_nokio_t = 0.0
				_avisado = false
			_quieto = c.quieto
			_nokio_t += dt
			if _nokio_t >= NOKIO_AVISA and not _avisado:
				# La pantalla se apaga y vuelve: otra vez «Abrir», sin una palabra.
				_avisado = true
				d.habladas += 1
				j.sonido.cuerpo("nokio_tecla")
				c.presentar(d.bandeja.CAMI, "opciones")
				_quieto = c.quieto
			if _nokio_t >= NOKIO_CIERRA:
				j.cerrar()
				_tras_decision()
		"hilo":
			if not j.hud.lector.abierta and c.abierto and d.decision("mensajes_cami") == "":
				_al_submenu()


# --- 18:00 · Sergio, los mensajes, doña Irma ---------------------------------


func _seguir_turno():
	match [d.paso, _sub]:
		["sergio", "entra"]:
			if _en_salon():
				_sub = "placa"
				j.hud.aviso(Copy.t("viernes.tele_placa"), 2.2)
				_en(2.0, _apagar_tele)
		["sms", ""]:
			# Leyó los tres y guardó el teléfono sin contestar: el día sigue.
			if d.bandeja.estado(SMS[2]) == "leido" and not j.celular.abierto:
				_sub = "leido"
				_en(10.0, avanzar_paso)
		["irma", "viene"]:
			if not j.gente.en_camino(IRMA):
				_sub = "espera"
				_t = 0.0
				j.sonido.play_fx("aplausos", PUERTA_IRMA + Vector3.UP * 1.36)
		["irma", "espera"]:
			if _metros(j.gente.posicion(IRMA)) < HABLA_IRMA and not j.gente.en_camino(IRMA):
				_irma_habla()
			elif _t > 25.0:
				_t = 0.0
				j.sonido.play_fx("aplausos", PUERTA_IRMA + Vector3.UP * 1.36)
		["irma", "se_va"]:
			var ella: Vector3 = j.gente.posicion(IRMA)
			var lejos: bool = _metros(ella) > 16.0 and not j.inquietud.a_la_vista(ella + Vector3.UP * 1.3, 90.0, .6)
			if lejos or _t > 30.0 or not j.gente.en_camino(IRMA):
				avanzar_paso()


func _apagar_tele():
	j.tele.placa("")
	j.tele.prender(false)
	_sub = "llego"
	_decir("sergio", Copy.t("viernes.sergio_llega"), 2.6)
	_en(3.5, _sergio_pregunta)


func _sergio_pregunta():
	_sub = "charla"
	_hablar(
		"vie_dia",
		"sergio",
		Copy.t("viernes.sergio_dia"),
		[Copy.t("viernes.sergio_op_viernes"), Copy.t("viernes.sergio_op_por")]
	)


func _sergio_padre():
	_hablar("vie_padre", "sergio", Copy.t("viernes.sergio_padre"), [Copy.t("viernes.nico_calla")])


func _sergio_nada():
	_decir("sergio", Copy.t("viernes.sergio_nada"), 2.6)
	_en(3.0, _sergio_padre)


func _irma_viene():
	var r = d.vida.rutinas
	r.ocupar_irma(true)
	j.gente.ubicar(IRMA, r.IRMA_PLAYON, 0.0)
	j.gente.andar(IRMA, CAMINO_IRMA + [PUERTA_IRMA], 1.15, 0.0)
	_sub = "viene"


## Las jambas y el cartel están fundidos con la puerta y no tienen colisión propia.
## Proyectar la mirada sobre los dos paños evita apuntar al marco en vez de a los ojos.
func _vista_irma(ojos: Vector3, donde: Vector3) -> bool:
	var frente = j.edificio.puertas.frente
	var hoja: Vector3 = frente.hoja.global_position
	var base: Vector3 = frente.base.global_position
	if ojos.z > base.z and donde.z < base.z:
		var x := lerpf(ojos.x, donde.x, inverse_lerp(ojos.z, donde.z, base.z))
		if x < -2.1 or absf(x - base.x) < .16 or absf(x - base.x - frente.ancho) < .16:
			return false
	if ojos.z > hoja.z and donde.z < hoja.z:
		var x := lerpf(ojos.x, donde.x, inverse_lerp(ojos.z, donde.z, hoja.z)) - hoja.x
		if absf(x - .045) < .18 or absf(x - (frente.ancho - .045)) < .18 or absf(x - frente.ancho * .5) < .32:
			return false
	return true


func _irma_habla():
	var ojos: Vector3 = j.nico.cam.global_position
	var pie: Vector3 = j.gente.posicion(IRMA)
	if not _vista_irma(ojos, pie):
		# Irma da un paso al costado antes de hablar. No desplazar a Nico ni atravesar el vidrio.
		if j.gente.en_camino(IRMA) or j.edificio.puertas.frente.moviendo:
			return
		for i in range(1, 10):
			for signo in [-1, 1]:
				var otra: Vector3 = pie + Vector3.RIGHT * (.23 * i * signo)
				if absf(otra.x) < 2.0 and _metros(otra) < HABLA_IRMA and _vista_irma(ojos, otra):
					j.gente.andar(IRMA, [otra], 1.15, 0.0)
					return
		return
	j.gente.mirar(IRMA, j.nico.cam)
	_sub = "habla"
	_cola.clear()
	_hablar("vie_irma", IRMA, Copy.t("viernes.irma_perro"), [Copy.t("viernes.nico_calla")])


func _irma_tele():
	_hablar(
		"vie_irma_tele",
		IRMA,
		Copy.t("viernes.irma_tele"),
		[Copy.t("viernes.irma_op_es_ella"), Copy.t("viernes.irma_op_soga"), Copy.t("viernes.irma_op_silencio")],
		[] if d.decision("noticia") == "escucho" else [0]
	)


## Se vuelve a su casa caminando: por la punta del playón y el cruce. El paso sigue cuando ya no se la ve.
func _irma_se_va():
	var r = d.vida.rutinas
	var camino: Array = CAMINO_IRMA.duplicate()
	camino.reverse()
	var cruce: Array = r.IRMA_CRUCE.duplicate()
	cruce.reverse()
	j.gente.andar(IRMA, camino + cruce + [r.IRMA_CASA], 1.1, 0.0)
	_sub = "se_va"
	_t = 0.0


func _irma_fuera():
	if d.vida and d.vida.rutinas.irma_ocupada:
		d.vida.rutinas.ocupar_irma(false)
		d.vida.rutinas.irma_a("casa")


# --- 20:15 · Solo: el camionero ------------------------------------------------


func _camion_llega():
	if d.elenco.auto_actual == null:
		d.elenco.visitar({"quien": CAMION, "auto": "camion", "carga": true, "llama": ""})


func _seguir_camion(dt: float, ronda: bool):
	var e = d.elenco
	match _sub:
		"viene":
			var cerca: bool = _metros(j.gente.posicion(CAMION)) < 7.0
			if ronda and cerca and e.interlocutor() == CAMION and e.estado == "espera":
				_sub = "pide"
				_decir(CAMION, Copy.t("viernes.camionero_pide"), 3.5)
		"carga":
			_carga += dt / CARGA
			j.playa.carga(minf(_carga, .999), true)
			if _carga >= 1.0:
				j.playa.carga(1.0)
				j.sonido.play_fx("clic", j.playa.POS_DOS + Vector3.UP)
				_sub = "se_va"
				_t = 0.0
				_decir(CAMION, Copy.t("viernes.camionero_paga"), 3.0)
				e.despedir()
		"se_va":
			if ronda and (e.auto_actual == null or _t > 40.0):
				_sub = "fue"
				_en(8.0, _camion_fin)


func _cargar():
	_sub = "carga"
	_carga = 0.0
	j.sonido.play_fx("surtidor", j.playa.POS_DOS + Vector3.UP)


## El último rato normal terminó. Si a las 21:10 no le contestó a la madre, entra «Nicolas.».
func _camion_fin():
	j.playa.carga(0)
	if d.h.minutos < Tramos.reloj("21:10"):
		d.h.fijar_hora("21:10")
	if madre() == "callo" and d.bandeja.estado("mama_viernes_silencio") == "" and d.bandeja.estado(SMS[2]) != "":
		d.bandeja.llegar("mama_viernes_silencio")
	avanzar_paso()


# --- 21:40 · El sobre -----------------------------------------------------------


func _abrio_sobre() -> bool:
	# En partidas anteriores sólo quedó guardado el número de fotos que pasó.
	return d.datos.get("vie_abrio_sobre", false) or int(d.datos.get("vie_copias", 0)) > 0


func _abrir_copias():
	var lista := copias()
	var desde: int = int(d.datos.get("vie_copias", 0))
	if desde >= lista.size():
		desde = 0
	d.datos.vie_abrio_sobre = true
	visor.abrir(lista, "copias", desde, Copy.t("viernes.sobre"), Copy.t("viernes.ayuda_copias"))


func _visor_cerro(como: String, vistas: int, accion: String):
	if not _mio():
		return
	if como == "volante":
		if not d.datos.get("vie_volante_leido", false):
			d.datos.vie_volante_leido = true
			_musica(1.0, 2.0)
		if accion == "arrancar":
			_arrancar()
		else:
			d.guardar()
		return
	var total := copias().size()
	d.datos.vie_copias = maxi(int(d.datos.get("vie_copias", 0)), vistas)
	if vistas >= total and _dejado("sobre_fotos") == 1:
		# Las vio todas: se las guarda. En la bandeja no queda nada.
		j.acecho.retirar("sobre_fotos")
		_musica(.5, 2.0)
		if d.paso == "sobre":
			_en(4.0, avanzar_paso)
	else:
		d.guardar()


# --- 22:05 · Las cubiertas ------------------------------------------------------


## Llega antes del siseo y se agacha junto al auto, con Nico en el salón y sin que el auto se vea: así su
## primer cuadro no cae junto con el de las gomas y el de la cámara.
func _julian_llega():
	if _sub != "antes" or _julian or not _en_salon():
		return
	if j.inquietud.a_la_vista(j.cosas_nico.AUTO + Vector3.UP * .6, 60.0, 1.5):
		return
	_julian = true
	_yendo = false
	_camara = 0.0
	j.gente.ubicar(JULIAN, JULIAN_AUTO, PI / 2)
	j.gente.reposo(JULIAN, "agachada")
	j.gente._actores[JULIAN].area.collision_layer = 0


## El siseo, con Nico adentro: las cuatro gomas, y él agachado junto al auto mientras dure. Si Nico está
## afuera, espera a que entre: lo que no puede pasar es que lo vea llegar.
func _siseo():
	if not j.adentro or j.inquietud.a_la_vista(j.cosas_nico.AUTO + Vector3.UP * .6, 60.0, 1.5):
		_en(2.0, _siseo)
		return
	_julian_llega()
	_tajear(true)
	_sub = "julian" if _julian and not _yendo else "fue"
	_t = 0.0


func _tajear(sonar: bool):
	if not j.cosas_nico.tajeado():
		j.cosas_nico.tajear(sonar)
	if _dejado("cubiertas") == 0:
		j.acecho.dejar("cubiertas")


## Después del siseo la Cámara 2 va al monitor (seis cuadros por segundo, como el CRT). Se va cuando Nico
## deja el salón o pasó su rato; nunca desaparece en cuadro: sale caminando.
func _seguir_julian(dt: float):
	if _yendo:
		if not j.gente.en_camino(JULIAN):
			_julian_fuera()
		return
	if _sub == "julian":
		_camara -= dt
		if _camara <= 0.0:
			_camara = 1.0 / 6.0
			var imagen: Texture2D = j.local.vista_camara("costado")
			if imagen and j.local._senal:
				j.local.senal(imagen)
		_t += dt if not _libre() else 0.0
	if not _en_salon() or (_sub == "julian" and _t > JULIAN_DURA):
		_yendo = true
		if _sub == "julian":
			_sub = "fue"
		j.gente.andar(JULIAN, JULIAN_SALE, 2.1, 0.0)
		j.gente._actores[JULIAN].area.collision_layer = 0


func _julian_fuera():
	if not _julian:
		return
	_julian = false
	_yendo = false
	j.gente.ocultar(JULIAN)
	var playon: Texture2D = j.local.vista_camara("playon")
	if playon and j.local._senal:
		j.local.senal(playon)


# --- 22:30 · El volante ---------------------------------------------------------


func _dejar_volante():
	_falta_dejar = false
	if Tramos.reloj(HORAS.volante) > int(d.h.minutos):
		d.h.fijar_hora(HORAS.volante)
	_volante_en = d.h.jugado
	j.acecho.dejar("volante")


func _seguir_volante():
	var papel: Vector3 = j.local.VOLANTE
	match _sub:
		"":
			# Al pasar cerca, por afuera, lo ve: recién ahí la pantalla lo nombra.
			if not j.adentro and _metros(papel) < 9.0:
				_sub = "cerca"

		"leido":
			# Lo dejó pegado: el paso sigue cuando se aleja.
			if _metros(papel) > 5.0:
				avanzar_paso()


func _leer_volante():
	var hoja := [["volante", "", ""]]
	visor.abrir(hoja, "volante", 0, Copy.t("viernes.volante"), Copy.t("viernes.ayuda_volante"))
	visor.ayuda_texto = Copy.t("viernes.ayuda_volante_texto")
	if d.paso == "volante":
		_sub = "leido"


func _arrancar():
	d.datos.volante = "arrancado"
	j.acecho.retirar("volante")
	j.local.pegar_volante(false)
	j.sonido.play_fx("sobre_papel", j.local.VOLANTE)
	if d.paso == "volante":
		_cola.clear()
		_en(2.0, avanzar_paso)


# --- 22:45 · Junto al surtidor ---------------------------------------------------


## Aparece cuando Nico se alejó y no mira para ahí. No se va al mirarla; a los ocho segundos seguidos de
## mirarla dice su frase. Que se vaya al acercarse lo resuelve culpa.gd (y avisa con se_fue).
func _seguir_surtidor(lapso: float):
	var cabeza := CAMILA + Vector3.UP * 1.4
	match _sub:
		"espera":
			if d.h.jugado - _volante_en < ENTRE_CAPAS:
				return
			if _metros(CAMILA) < CAMILA_LEJOS or j.inquietud.a_la_vista(cabeza, 90.0, .6):
				return
			if j.culpa.aparecer(CULPA, CAMILA, j.local.VOLANTE, "empapada"):
				_sub = "esta"
				_mirada = 0.0
		"esta":
			if j.culpa.activa() != CULPA:
				return
			if not j.inquietud.a_la_vista(cabeza, 90.0, .6):
				_mirada = 0.0
				return
			if not d.datos.has("vie_camila"):
				d.datos.vie_camila = "vista"
			# De la caja la ve, pero la frase es de cerca de la vidriera.
			if _metros(CAMILA) < 10.5:
				_mirada += lapso
			if _mirada >= CAMILA_HABLA and not d.datos.get("vie_camila_hablo", false):
				d.datos.vie_camila_hablo = j.culpa.decir(_c("viernes.camila_puerta", Copy.t("viernes.camila_puerta")))


func _se_fue(id: String, motivo: String):
	if not _mio() or id != CULPA or d.paso != "surtidor":
		return
	if motivo != "cerca":
		# Llegó alguien o se repuso el mundo: puede volver a estar.
		if _sub == "esta":
			_sub = "espera"
		return
	# El tubo de esa isla es viejo: parpadea por la corriente, no por ella. Queda anotado como del mundo.
	j.corriente.parpadear("playon", 2.4, "tubo_surtidor")
	d.datos.vie_camila = "cerca"
	_sub = "fue"
	_en(7.0, avanzar_paso)


# --- 23:00 · Los mensajes -------------------------------------------------------


func _cinco_listos() -> bool:
	for id in j.tareas.faltan_cierre():
		if id != "mensajes":
			return false
	return j.tareas.en_cierre


func _hecha(_id: String):
	if _mio() and d.fase == "vie_mensajes" and d.paso == "lista" and _cinco_listos():
		d.objetivo("nokio")


## Nico se sienta detrás de la caja. Si quedó lejos de la silla, un fundido corto lo lleva.
func _sentar():
	var silla: Vector3 = j.descanso.ASIENTOS.silla_caja
	if j.descanso.silla == "" and _metros(silla) < 14.0:
		d.h.manos_libres()
		if _metros(silla) > 2.0 or _nico().z < 2.75:
			j.direccion.fundir(1.0, .3)
			_en(.45, _sentar_ya)
			return
		j.descanso.accion("silla_caja")
	_en(1.1, _presentar)


func _sentar_ya():
	var silla: Vector3 = j.descanso.ASIENTOS.silla_caja
	j.nico.position = silla + Vector3(.9, 0, -.5)
	j.nico.velocity = Vector3.ZERO
	j.descanso.accion("silla_caja")
	j.direccion.fundir(0.0, .6)
	_en(1.3, _presentar)


## El Nokio sube solo, con la fila de Cami marcada y el submenú abierto.
func _presentar():
	if not _libre():
		_en(1.0, _presentar)
		return
	# Las indicaciones del cierre caducan al sentarse. No deben volver tras la casilla.
	j.hud.aviso("")
	j.celular.presentar(d.bandeja.CAMI, "opciones")
	_sub = "abierto"
	_nokio_t = 0.0
	_avisado = false
	_quieto = j.celular.quieto


## Salió de la hoja antes del mensaje que cuenta: asomarse no es leer. Vuelve al submenú.
func _al_submenu():
	d.objetivo("nokio", false)
	_cola.clear()
	_sub = "abierto"
	_nokio_t = 0.0
	_avisado = false
	_quieto = j.celular.quieto


func _cami(evento: String):
	if not _mio() or d.fase != "vie_mensajes":
		return
	match evento:
		"salio":
			if d.decision("mensajes_cami") == "":
				_al_submenu()
			else:
				j.cerrar()
				_tras_decision()
		"casilla":
			d.objetivo("casilla", false)
		"casilla_fin":
			_tras_decision()
		"borro":
			_sub = "borro"
			_t = 0.0


## El teléfono se guardó: lo que no se decidió queda cerrado, el renglón se tilda y falta irse.
func _tras_decision():
	if d.paso == "cerrar":
		return
	if d.decision("mensajes_cami") == "":
		d.decidir("mensajes_cami", "cerrados")
	var valor: String = d.decision("mensajes_cami")
	# Lo que no abrió hoy no lo abre después: el cierre dice «Sin abrir.» (o «No terminé.», si se asomó) y
	# tiene que ser verdad. Lo que leyó, lo puede volver a leer.
	d.datos.cami_abre = valor == "abrio"
	if valor != "cerrados" and str(d.datos.get("cami_hilo", "")) == "":
		d.datos.cami_hilo = "leido" if valor == "abrio" else "borrado"
	if j.celular.abierto:
		j.cerrar()
	# Después de la voz cortada no suenan papeles ni aparece «Todo cerrado».
	j.tareas.tachar("mensajes", not d.datos.get("vie_casilla", false))
	d.objetivo("cerrar")


# --- 23:40 · Cierre -------------------------------------------------------------


func _mochila():
	if not _mio() or d.paso != "cerrar" or j.cosas_nico.mochila_lugar() != "armario":
		return
	j.cosas_nico.mochila_en("hombro")
	j.sonido.play_fx("bolsa", _nico())
	# cosas_nico contesta «La dejo cerrada.» después de avisar: hoy la mochila sí sale.
	_limpiar_aviso.call_deferred()


func _limpiar_aviso():
	j.hud.aviso("")


## El auto no sirve: sale caminando. Con la mochila al hombro, al dejar el playón el día funde.
func _seguir_cierre():
	var p := _nico()
	var fuera: bool = p.z < -15.5 or absf(p.x) > 17.5
	if fuera and not _afuera and j.cosas_nico.mochila_lugar() != "hombro":
		_decir("nico", Copy.t("viernes.nico_falta_mochila"), 3.5)
	_afuera = fuera
	if fuera and j.cosas_nico.mochila_lugar() == "hombro":
		_irse()


## El día termina: queda guardado qué le contestó a la madre (lo leen los finales) y funde.
func _irse():
	d.datos.vie_madre = madre()
	d.cerrar_dia()


# --- Lo que el director le pregunta al día ----------------------------------------


func pista() -> String:
	match d.paso:
		"sergio":
			return Copy.t("viernes.objetivo.sergio")
		"sms":
			return Copy.t("viernes.objetivo.turno") if _sub == "leido" else Copy.t("viernes.objetivo.sms")
		"irma":
			return Copy.t("viernes.objetivo.irma") if _sub != "se_va" else Copy.t("viernes.objetivo.turno")
		"sergio_se_va":
			return Copy.t("viernes.objetivo.sergio_se_va")
		"camionero":
			if _sub == "carga":
				return Copy.t("martes.obj.cargando")
			if _sub == "viene" and d.elenco.estado == "espera":
				return Copy.t("martes.obj.atender")
			return Copy.t("viernes.objetivo.camionero") if _sub == "pide" else Copy.t("viernes.objetivo.turno")
		"sobre":
			return Copy.t("viernes.objetivo.sobre")
		"cubiertas":
			if _sub == "antes":
				return Copy.t("viernes.objetivo.turno")
			return Copy.t("viernes.objetivo.cubiertas") if _sub == "julian" else Copy.t("viernes.objetivo.auto")
		"volante":
			return Copy.t("viernes.objetivo.volver") if _sub in ["", "leido"] else Copy.t("viernes.objetivo.volante")
		"surtidor":
			return Copy.t("viernes.objetivo.caja")
		"lista":
			return j.tareas.siguiente_cierre(Copy.t("viernes.objetivo.lista"), true)
		"nokio", "hilo", "casilla":
			return Copy.t("viernes.objetivo.mensajes")
		"cerrar":
			if j.cosas_nico.mochila_lugar() == "hombro":
				return Copy.t("viernes.objetivo.a_pie")
			return Copy.t("viernes.objetivo.cerrar")
	return ""


func indicacion() -> String:
	match d.paso:
		"sergio":
			return Copy.t("viernes.objetivo.sergio_detalle")
		"sms":
			return Copy.t("viernes.objetivo.sms_detalle")
		"irma":
			return Copy.t("viernes.objetivo.irma_detalle") if _sub != "se_va" else pista()
		"camionero":
			return Copy.t("viernes.objetivo.camionero_detalle") if _sub == "pide" else pista()
		"sobre":
			return Copy.t("viernes.objetivo.sobre_detalle")
		"cubiertas":
			if _sub == "antes":
				return pista()
			if _sub == "julian":
				return Copy.t("viernes.objetivo.cubiertas_detalle")
			return Copy.t("viernes.objetivo.auto_detalle")
		"volante":
			return Copy.t("viernes.objetivo.volante_detalle")
		"surtidor":
			return Copy.t("viernes.objetivo.caja_detalle")
		"lista":
			return j.tareas.siguiente_cierre(Copy.t("viernes.objetivo.lista_detalle"))
		"nokio", "hilo", "casilla":
			return Copy.t("viernes.objetivo.mensajes_detalle")
		"cerrar":
			if j.cosas_nico.mochila_lugar() == "hombro":
				return pista()
			return Copy.t("viernes.objetivo.cerrar_detalle")
	return pista()


func texto(id: String) -> String:
	match id:
		"bandeja":
			if _dejado("sobre_fotos") == 1 and j.acecho.rastro("sobre_fotos") and j.objetos.mano == null:
				return Copy.t("viernes.prompt_sobre")
		"monitor":
			if d.paso == "cubiertas":
				return Copy.t("mundo.accion.mirar_monitor")
		"volante":
			if d.datos.get("vie_volante_leido", false):
				return Copy.t("viernes.prompt_arrancar")
			return Copy.t("mundo.volante.leer")
		"surtidor2":
			if d.paso == "camionero" and _sub == "pide":
				return Copy.t("viernes.prompt_cargar")
		"mochila":
			if d.paso == "cerrar" and j.cosas_nico.mochila_lugar() == "armario":
				return Copy.t("viernes.prompt_mochila")
		IRMA:
			if d.paso == "irma" and _sub in ["viene", "espera"]:
				return Copy.t("accion.hablar")
		CAMION:
			if d.paso == "camionero" and _sub == "pide":
				return Copy.t("viernes.prompt_cargar")
	return ""


func accion(id: String) -> bool:
	match id:
		"bandeja":
			if texto(id) != "":
				_abrir_copias()
				return true
		"monitor":
			if _julian and _sub == "julian":
				d.datos.vie_vio_julian = true
				_musica(.75, 1.5)
				j.ver(id, Copy.t("viernes.monitor_costado"), "", j.local.vista_camara("costado"))
				return true
		"volante":
			if d.datos.get("vie_volante_leido", false):
				_arrancar()
			else:
				_leer_volante()
			return true
		"surtidor2", CAMION:
			if d.paso == "camionero":
				if _sub == "pide":
					_cargar()
				return true
		IRMA:
			if d.paso == "irma":
				if _sub in ["viene", "espera"]:
					_irma_habla()
				return true
	return false


func responder(nodo: String, i: int) -> bool:
	match nodo:
		"vie_dia":
			d.datos.vie_sergio = "viernes" if i == 0 else "por"
			var linea := Copy.t("viernes.sergio_resp_viernes") if i == 0 else Copy.t("viernes.sergio_resp_por")
			_hablar("vie_dia_resp", "sergio", linea, [Copy.t("viernes.nico_calla")])
		"vie_dia_resp":
			if d.datos.get("jue_sergio", "") == JUE_BUSCAN:
				_hablar("vie_buscan", "sergio", Copy.t("viernes.sergio_buscan"), [Copy.t("viernes.nico_calla")])
			else:
				_en(2.5, _sergio_padre)
		"vie_buscan":
			# Nico no contesta. El silencio dura cuatro segundos.
			_en(4.0, _sergio_nada)
		"vie_padre":
			_sub = "dicho"
			d.guardar()
			_en(2.0, avanzar_paso)
		"vie_irma":
			_irma_tele()
		"vie_irma_tele":
			d.datos.vie_irma = ["es_ella", "soga", "silencio"][i]
			if i == 0:
				_hablar("vie_irma_ella", IRMA, Copy.t("viernes.irma_resp_es_ella"), [Copy.t("viernes.nico_calla")])
			elif i == 1:
				_hablar("vie_irma_fin", IRMA, Copy.t("viernes.irma_resp_soga"), [Copy.t("viernes.nico_calla")])
			else:
				_hablar("vie_irma_fin", IRMA, Copy.t("viernes.irma_resp_silencio"), [Copy.t("viernes.nico_calla")])
		"vie_irma_ella":
			_hablar("vie_irma_fin", IRMA, Copy.t("viernes.irma_resp_es_ella_dos"), [Copy.t("viernes.nico_calla")])
		"vie_irma_fin":
			d.guardar()
			_irma_se_va()
		"sms:mama_viernes_tres":
			# Ella contesta diez minutos después, esté donde esté el día.
			_madre = MADRE_TARDA
			if d.paso == "sms":
				_cola.clear()
				_en(8.0, avanzar_paso)
		_:
			return super(nodo, i)
	return true


## El paso terminó por el tope (o lo resolvió una prueba): cada uno deja lo suyo como si hubiera pasado,
## con la pérdida chica que le toque.
func resolver():
	_cola.clear()
	match d.paso:
		"sergio":
			j.tele.placa("")
			j.tele.prender(false)
		"sms":
			for mensaje in SMS:
				if d.bandeja.estado(mensaje) == "":
					d.bandeja.llegar(mensaje)
		"irma":
			_irma_fuera()
		"camionero":
			if d.elenco.auto_actual != null:
				if d.elenco.estado == "espera":
					d.elenco.despedir()
				else:
					d.elenco.fase(d.fase, true)
			_camion_fin()
			return
		"cubiertas":
			_tajear(false)
			if _julian:
				_julian_fuera()
		"volante":
			if _falta_dejar:
				_dejar_volante()
		"surtidor":
			j.culpa.desaparecer(CULPA)
		"lista":
			for id in j.tareas.faltan_cierre():
				if id != "mensajes":
					j.tareas.tachar(id)
			if d.paso == "lista":
				d.objetivo("nokio")
			return
		"nokio", "hilo", "casilla":
			if j.lectura != "":
				j.cerrar()
			_tras_decision()
			return
		"cerrar":
			j.cosas_nico.mochila_en("hombro")
			_irse()
			return
	super()


## Lo que Nico piensa al cerrar, según lo que hizo: los mensajes, la madre y mañana.
func cierre() -> Array:
	var claves := []
	# El que nunca abrió el sobre no cuenta las fotos: no las vio.
	if _abrio_sobre():
		if copias().size() == 1:
			claves.append(_c("cierre.viernes_casa", Copy.t("cierre.viernes_casa")))
		else:
			claves.append(_c("cierre.viernes", Copy.t("cierre.viernes")))
	else:
		claves.append(_c("cierre.viernes_sin_sobre", Copy.t("cierre.viernes_sin_sobre")))
	match d.decision("mensajes_cami"):
		"abrio":
			# En guardados anteriores sólo se ofrecía la casilla al final del hilo.
			if d.datos.get("cami_fin", false) or str(d.datos.get("cami_casilla", "")) != "":
				claves.append(_c("cierre.viernes_abrio", Copy.t("cierre.viernes_abrio")))
			else:
				claves.append(_c("cierre.viernes_empezados", Copy.t("cierre.viernes_empezados")))
		"borro":
			claves.append(_c("cierre.viernes_borro", Copy.t("cierre.viernes_borro")))
		_:
			# Asomarse no cuenta como abrir, pero lo que vio en pantalla no se niega.
			if d.datos.get("cami_asomo", false):
				claves.append(_c("cierre.viernes_empezados", Copy.t("cierre.viernes_empezados")))
			else:
				claves.append(_c("cierre.viernes_cerrados", Copy.t("cierre.viernes_cerrados")))
	match madre():
		"mintio":
			claves.append(_c("cierre.viernes_madre_mintio", Copy.t("cierre.viernes_madre_mintio")))
		"hijo":
			claves.append(_c("cierre.viernes_madre_hijo", Copy.t("cierre.viernes_madre_hijo")))
		_:
			claves.append(_c("cierre.viernes_madre_callo", Copy.t("cierre.viernes_madre_callo")))
	claves.append(_c("cierre.viernes_fin", Copy.t("cierre.viernes_fin")))
	return claves


## La hoja Personal: lo de las gomas, y lo que empezó a escribir y tachó.
func notas() -> Array:
	if d.datos.get("auto_nico", "") != "tajeado" or d.dia < 3:
		return []
	return [[Tramos.absoluto(3, Tramos.reloj("22:10")), _c("viernes.libreta", Copy.t("viernes.libreta"))]]


## Panel y pruebas: lo que el viernes habría dejado hasta ese punto, sin tocar el mundo. Es el viernes de
## quien no hizo nada (lo mismo que deja resolver() paso por paso): los mensajes llegaron y nadie los abrió,
## el sobre sigue en la bandeja, el volante quedó pegado y la casilla sin llamar. Lo decidido sale del perfil.
func saltar(id: String, hasta: String, banderas: Dictionary):
	super(id, hasta, banderas)
	var pasados := {}
	var sigue := true
	for tramo in PASOS:
		for f in PASOS[tramo]:
			if tramo == id and f[0] == hasta:
				sigue = false
				break
			pasados[f[0]] = true
		if not sigue:
			break
	var datos: Dictionary = d.datos
	datos["vie_empezo"] = true
	datos["nico_mochila"] = "armario"
	datos["nico_mochila_abierta"] = false
	if pasados.has("sms"):
		if not datos.get("nokio_prendido", false):
			datos.nokio_prendido = true
			datos.nokio_prendio = "guion"
		for mensaje in SMS:
			_llegado(datos, mensaje)
	if pasados.has("camionero"):
		_llegado(datos, "mama_viernes_silencio")
	if pasados.has("sobre"):
		_rastro(datos, "sobre_fotos", "21:40")
	if pasados.has("cubiertas"):
		datos["auto_nico"] = "tajeado"
		_rastro(datos, "cubiertas", HORAS.cubiertas)
	if pasados.has("volante"):
		datos.volante = "pegado"
		_rastro(datos, "volante", HORAS.volante)
	if pasados.has("nokio"):
		var valor: String = datos.decisiones.get("mensajes_cami", "cerrados")
		datos.cami_abre = valor == "abrio"
		if valor != "cerrados":
			datos.cami_hilo = "leido" if valor == "abrio" else "borrado"
	if pasados.has("cerrar"):
		datos["nico_mochila"] = "hombro"
		datos["nico_mochila_abierta"] = false
		datos.vie_madre = "callo"


## Un mensaje que entró y nadie abrió, como lo deja bandeja.llegar().
func _llegado(datos: Dictionary, id: String):
	if not datos.get("sms") is Dictionary:
		datos.sms = {}
	if not datos.get("sms_espera") is Array:
		datos.sms_espera = []
	datos.sms[id] = "nuevo"


## Un rastro del acecho que sigue en el mundo, con su renglón en el registro de sustos.
func _rastro(datos: Dictionary, id: String, hora: String):
	# Cada clave, escrita como la escribe su dueño: el volcado de la partida distingue "clave" de &"clave".
	if not datos.get("acecho") is Dictionary:
		datos["acecho"] = {}
	if not datos.get("sustos") is Dictionary:
		datos.sustos = {}
	datos.acecho[id] = 1
	datos.sustos[id] = [3, Tramos.reloj(hora), "real"]


func limpiar():
	_cola.clear()
	_sub = ""
	_madre = -1.0
	if visor and visor.abierta:
		j.cerrar()
	_julian_fuera()
	_irma_fuera()
	if j.culpa.activa() == CULPA:
		j.culpa.reponer({})
	if d.elenco and d.elenco.interlocutor() == CAMION:
		d.elenco.fase(d.elenco.etapa, true)
	j.playa.carga(0)
	j.local.pegar_volante(false)
	j.tele.placa("")
	if j.perro.tarea == "atado":
		j.perro.devolver()
	_musica(0.0, 4.0)


## El visor de papeles del viernes: las copias del sobre (se pasan, se dan vuelta, se acercan) y el
## volante (la fotocopia o su texto en limpio, con la letra de Ajustes). Es un papel más de la pantalla:
## lo abre j.ver("copias"), lo cierra j.cerrar() y avisa con «cerro» qué se vio y cómo se cerró.
class Visor:
	extends Control
	const PAPEL := Color("#efe6d2")
	const BIROME := Color("#27408b")
	## como ("copias" | "volante"), cuántas copias se vieron enteras y la acción ("fin" | "arrancar" | "").
	signal cerro(como: String, vistas: int, accion: String)
	var j
	var abierta := false
	var como := ""
	var hojas: Array = []
	var i := 0
	var vistas := 0
	var dorso := false
	var cerca := false
	## El volante, pasado en limpio en vez de la fotocopia.
	var en_limpio := false
	var cabeza := ""
	var ayuda := ""
	var ayuda_texto := ""
	var _accion := ""
	var _dorsos := {}
	var _texturas := {}

	func montar(juego):
		j = juego
		name = "Copias"
		size = Vector2(1152, 648)
		mouse_filter = MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		hide()
		# Las copias de medicion/fotos_viernes.gd ya están reveladas. Al abrir el sobre sólo se dibujan.
		for nombre in ["foto_1", "foto_2", "foto_3", "foto_4", "foto_5"]:
			_texturas[nombre] = load("res://afiches/%s.webp" % nombre)
		_texturas["volante"] = _afiche("volante", 2.0)
		j.hud.panel.visibility_changed.connect(_panel)

	func _afiche(nombre: String, escala: float) -> Texture2D:
		var imagen := Image.new()
		imagen.load_svg_from_string(FileAccess.get_file_as_string("res://afiches/" + nombre + ".svg"), escala)
		return ImageTexture.create_from_image(imagen)

	## lista: [[afiche, reverso, lo que piensa Nico]]. «desde»: la primera que falta ver.
	func abrir(lista: Array, modo: String, desde: int, arriba: String, pie: String):
		hojas = lista
		como = modo
		i = clampi(desde, 0, maxi(0, lista.size() - 1))
		vistas = i
		dorso = false
		cerca = false
		en_limpio = false
		cabeza = arriba
		ayuda = pie
		ayuda_texto = pie
		_accion = ""
		_dorsos.clear()
		j.ver("copias", "", "")
		j.hud.volver.hide()
		abierta = true
		show()
		j.sonido.cuerpo("sobre_papel")
		queue_redraw()

	func _panel():
		if abierta and not j.hud.panel.visible:
			abierta = false
			hide()
			j.hud.volver.show()
			cerro.emit(como, vistas, _accion)

	## La tecla de usar: da vuelta la copia que todavía no se vio por atrás; después, la siguiente. Con la
	## última, guarda el sobre. En el volante, lo arranca.
	func pasar():
		if not abierta:
			return
		if como == "volante":
			_accion = "arrancar"
			j.cerrar()
			return
		if not _dorsos.has(i):
			voltear()
			return
		i += 1
		vistas = maxi(vistas, i)
		dorso = false
		cerca = false
		if i >= hojas.size():
			_accion = "fin"
			j.cerrar()
			return
		j.sonido.cuerpo("papel")
		queue_redraw()

	func voltear():
		if not abierta or como == "volante":
			return
		dorso = not dorso
		cerca = false
		if dorso:
			_dorsos[i] = true
		j.sonido.cuerpo("papel")
		queue_redraw()

	## Acerca la copia; en el volante, cambia entre la fotocopia y su texto.
	func acercar():
		if not abierta:
			return
		if como == "volante":
			en_limpio = not en_limpio
		elif not dorso:
			cerca = not cerca
		queue_redraw()

	func dejar():
		if abierta:
			j.cerrar()

	func _input(e: InputEvent):
		if not abierta or j.pausa or j.lectura != "copias":
			return
		if not (e is InputEventKey or e is InputEventMouseButton) or not e.is_pressed() or e.is_echo():
			return
		var t: InputEvent = j.nico.traducir(e)
		if t is InputEventKey:
			match t.keycode:
				KEY_E, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
					pasar()
				KEY_Z, KEY_X:
					voltear()
				KEY_Q:
					dejar()
				_:
					return
		elif t is InputEventMouseButton:
			match t.button_index:
				MOUSE_BUTTON_LEFT:
					pasar()
				MOUSE_BUTTON_RIGHT:
					acercar()
				_:
					return
		get_viewport().set_input_as_handled()

	func _letra(px: float) -> int:
		return maxi(12, roundi(px * j.hud.escala))

	func _renglon(fuente: Font, texto: String, y: float, px: int, color: Color):
		draw_string(fuente, Vector2(96, y), texto, HORIZONTAL_ALIGNMENT_CENTER, 960, px, color)

	func _draw():
		if not abierta or hojas.is_empty() or i >= hojas.size():
			return
		var maquina: Font = j.hud.maquina
		var crema: Color = j.hud.crema
		var pie := ayuda_texto if en_limpio else ayuda
		_renglon(maquina, pie, 626, _letra(14), Color(crema, .82))
		if como == "volante":
			_dibujar_volante(maquina)
			return
		var hoja: Array = hojas[i]
		var renglones := cabeza.split("\n")
		for k in renglones.size():
			_renglon(maquina, renglones[k], 34 + k * 20, 14, Color(crema, .6))
		_renglon(maquina, "%d / %d" % [i + 1, hojas.size()], 82, 13, Color(crema, .45))
		var tam := Vector2(570, 380) * (1.42 if cerca else 1.0)
		var caja := Rect2(Vector2(576, 290 if not cerca else 330) - tam * .5, tam)
		draw_rect(Rect2(caja.position + Vector2(5, 7), caja.size), Color(0, 0, 0, .5))
		draw_rect(caja, PAPEL)
		if dorso:
			var mano: Font = j.g.mano
			var px := 46
			while px > 22 and mano.get_string_size(hoja[1], HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > caja.size.x - 80:
				px -= 2
			draw_set_transform(caja.get_center(), -.035, Vector2.ONE)
			draw_string(
				mano, Vector2(-caja.size.x * .5, px * .3), hoja[1], HORIZONTAL_ALIGNMENT_CENTER, caja.size.x, px, BIROME
			)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			draw_texture_rect(_texturas[hoja[0]], caja.grow(-10 if not cerca else -14), false)
		# Lo que piensa Nico, recién con el reverso a la vista: el reverso hace el trabajo.
		if hoja[2] != "" and _dorsos.has(i) and not cerca:
			_renglon(maquina, hoja[2], 536, _letra(19), crema)

	func _dibujar_volante(maquina: Font):
		var caja := Rect2(576 - 205, 14, 410, 580)
		draw_rect(Rect2(caja.position + Vector2(5, 7), caja.size), Color(0, 0, 0, .5))
		if not en_limpio:
			draw_texture_rect(_texturas["volante"], caja, false)
			return
		caja = Rect2(576 - 300, 14, 600, 580)
		draw_rect(caja, PAPEL)
		var px := _letra(19)
		var ancho := caja.size.x - 64
		var alto := 0.0
		while px > 12:
			alto = maquina.get_multiline_string_size(cabeza, HORIZONTAL_ALIGNMENT_CENTER, ancho, px).y
			if alto <= caja.size.y - 48:
				break
			px -= 1
		var arriba := caja.position + Vector2(32, (caja.size.y - alto) * .5 + maquina.get_ascent(px))
		draw_multiline_string(maquina, arriba, cabeza, HORIZONTAL_ALIGNMENT_CENTER, ancho, px, -1, Color("#262320"))
