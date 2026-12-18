extends "res://pruebas/arnes.gd"
## La siesta de Chiquito, la laguna, lo que pasa de noche sin dueño y los menús nuevos, en la misma partida.
## Nico no busca al perro y se va a pescar: lo encuentra enganchado desde el lado de la laguna, lo suelta por
## entre los alambres y se queda en el muelle sin que empiece el turno. El que ni se mueve del cajón ve volver
## solo a Chiquito con la línea afuera. De noche, el aullido y la llamada muda lo agarran pescando, la línea se
## engancha en la llave, y la libreta y el guardado llevan lo de los tres sistemas. La pausa nombra la hora nueva.
const Libreta = preload("res://libreta.gd")
const ESTACION := Vector3(.3, .02, -.47)
var lag
var e
var c


func _initialize():
	# Sigue atada a El Desvío: fija su campaña mientras conviven los dos directores y queda a la vista.
	print("PENDIENTE corte3: la siesta, la inquietud y el pasado de El Desvío; se va con esos sistemas")
	set_meta(&"tn_campana", "desvio")
	super()


func cuadros(n: int):
	for i in n:
		await process_frame


## Los cuadros de la historia, del perro y de las manos; la laguna corre sola con los cuadros de verdad.
func correr(s: float):
	for n in ceili(s / DT):
		j.perro.simular(DT)
		j.manos._process(DT)
		d.siesta._process(DT)
		h.avanzar(DT)


## La noche como la arma el juego: el director, el campo sonoro y la ruta.
func pasar(s: float):
	for n in ceili(s / DT):
		j.hud.tiempo = 0.
		h.avanzar(DT)
		c.avanzar(j.sonido, j, DT)
		j.sonido._physics_process(DT)


func pararse(pos: Vector3, hacia: Vector3):
	var n = j.nico
	n.position = pos
	n.velocity = Vector3.ZERO
	var dir: Vector3 = hacia - (pos + Vector3.UP * 1.5)
	n.rotation.y = atan2(-dir.x, -dir.z)
	n.cam.rotation = Vector3(atan2(dir.y, Vector2(dir.x, dir.z).length()), 0, 0)
	j.cercania.barrer()
	await physics_frame
	await physics_frame
	await process_frame


func libre() -> bool:
	return j.ui.modo == "" and j.lectura == ""


## El aviso está en pantalla o esperando su turno.
func avisado(txt: String) -> bool:
	if j.hud._puesto == txt:
		return true
	for a in j.hud.cola:
		if a.texto == txt:
			return true
	return false


func notas() -> String:
	var todo := ""
	for nota in Libreta.apuntes(d):
		todo += nota[1] + "\n"
	return todo


## Espera (acortando la espera de la boya) hasta que la pesca llegue a una de las `fases`.
func hasta(fases: Array, tope := 900) -> bool:
	for i in tope:
		if lag.fase in fases:
			return true
		if lag.fase == "espera" and lag._espera > .3:
			lag._espera = .3
		await process_frame
	return false


func carnada_y_cana():
	await pararse(Vector3(52.7, 0, 151.6), lag.CASILLA + Vector3(-.72, .65, -.4))
	usar("laguna_carnada")
	for i in 240:
		if lag.carnada > 0 and not j.manos.ocupado():
			break
		j.manos._process(DT)
		await process_frame
	ver(lag.carnada > 0 and not j.manos.ocupado(), "el facón del cinto corta carnada (%s)" % lag.ultimo_aviso)
	usar("laguna_cana")
	await cuadros(3)
	ver(lag.cana == "mano", "Nico lleva la caña")


func sentarse_a_pescar():
	await pararse(Vector3(lag.MUELLE_X, lag.PISO, lag.fin - 2.1), Vector3(lag.MUELLE_X, lag.PISO, lag.fin + 6.0))
	usar(lag.ASIENTO)
	await cuadros(40)
	ver(j.descanso.silla == lag.ASIENTO, "sentado en el cajón del muelle")
	usar("laguna_agua")
	await cuadros(2)
	ver(await hasta(["espera"], 160), "la línea queda afuera (%s, %s)" % [lag.fase, lag.ultimo_aviso])


func levantarse():
	j.dejar_asiento()
	await cuadros(45)
	if j.descanso.silla != "":
		var tecla_salto := InputEventKey.new()
		tecla_salto.keycode = KEY_SPACE
		tecla_salto.pressed = true
		j.descanso.entrada(tecla_salto)
		await cuadros(45)


# Se va a pescar en vez de buscar: lo encuentra desde la orilla, del otro lado del alambrado.
func siesta_en_la_laguna():
	var s = d.siesta
	d.ir("siesta", "chiquito")
	ver(j.ui.modo == "corte" and j.hud.reloj.text == "14:30", "placa de la siesta")
	d.seguir()
	ver(libre() and d.datos.get("facon_tiene", false), "siesta con el facón en el cinto")
	await carnada_y_cana()
	correr(.3)
	ver(d.fase == "siesta" and not d.datos.has("chiquito_visto"), "desde la casilla, Chiquito todavía no aparece")
	# Caminando la orilla norte queda a cuatro metros del enganche, con el alambrado en el medio.
	await pararse(Vector3(s.POSTE.x - 1.0, 0, 136.4), s.ENGANCHE + Vector3.UP * .4)
	correr(.4)
	ver(s.pistas().has("silencio"), "los ladridos se callan también del lado de la laguna")
	ver(s.estado == "visto" and j.perro.visible_en_historia, "lo ve enganchado desde la orilla: " + s.estado)
	ver(d.meta().contains(Copy.t("chiquito.objetivo_cortar")), "objetivo cortar: " + d.meta())
	ver(lag.cana == "mano", "con la caña todavía en la mano")
	# La tanza está atada al poste, a un metro: la mira no pasa el alambrado.
	await pararse(Vector3(s.POSTE.x, 0, 135.9), s.POSTE + Vector3(0, .35, -.3))
	var mira = j.nico.apuntar(null)
	ver(mira == null, "por entre los alambres no se corta: las áreas no se usan a través de un tope")
	correr(5.2)
	ver(avisado(Copy.t("chiquito.del_otro_lado")), "Nico dice que hay que dar la vuelta por la tranquera")
	# Da la vuelta y corta desde el lado del pueblo.
	await pararse(s.POSTE + Vector3(-.2, 0, -1.6), s.POSTE + Vector3(0, .35, -.3))
	mira = j.nico.apuntar(null)
	ver(mira == s._soga and j.facon.rotulo(mira) == Copy.t("chiquito.accion_cortar"), "del otro lado sí se corta")
	j.blanco = mira
	j.pista()
	j.usar(mira)
	correr(2.0)
	ver(d.datos.get("chiquito", "") == "solto" and d.paso == "traer", "Chiquito suelto: " + s.estado)
	await pararse(Vector3(70, 0, 141), Vector3(70, 0, 160))
	correr(8.0)
	ver(d.fase == "siesta", "el turno no empieza mientras Nico siga en la laguna")
	# Y se queda a pescar: nada lo saca del muelle.
	await sentarse_a_pescar()
	correr(20.0)
	ver(d.fase == "siesta" and libre(), "pescando, la siesta espera")
	ver(j.descanso.silla == lag.ASIENTO and lag.fase != "", "sigue sentado con la línea afuera: " + lag.fase)
	ver(await hasta(["pique", "enganche"]), "pica")
	usar("laguna_agua")
	for i in 300:
		if lag.fase == "" or j.lectura != "":
			break
		await process_frame
	if j.lectura != "":
		j.cerrar()
	ver(int(d.datos.get("laguna_sacadas", 0)) >= 1 or not lag.hallados().is_empty(), "algo sale del agua en la siesta")
	await levantarse()
	ver(j.descanso.silla == "", "se levanta del cajón")
	# Vuelve a la estación: recién ahí empieza el turno, y la caña no sale de la laguna.
	await pararse(ESTACION, ESTACION + Vector3(0, 1.4, 2))
	await cuadros(3)
	correr(.3)
	ver(d.fase == "turno" and d.paso == "limpiar", "empieza el turno al pisar el playón")
	ver(lag.cana == "casilla" and lag.fase == "", "la caña quedó en la casilla")
	d.seguir()
	ver(j.facon.disponible(), "el facón sigue en el cinto")


# No hace nada: se sienta en el cajón y deja pasar los diez minutos.
func siesta_sin_moverse():
	var s = d.siesta
	for clave in ["chiquito", "chiquito_visto", "chiquito_pistas", "chiquito_cantera"]:
		d.datos.erase(clave)
	d.ir("siesta", "chiquito")
	d.seguir()
	await carnada_y_cana()
	await sentarse_a_pescar()
	correr(.3)
	ver(s.estado == "buscando", "desde el cajón no lo ve: " + s.estado)
	d.tiempo_paso = s.PISTA - .1
	correr(.3)
	ver(d.meta() != "" and libre(), "a los seis minutos el objetivo se precisa sin tapar la pesca")
	d.tiempo_paso = s.SOLO - .1
	correr(.3)
	ver(d.datos.get("chiquito", "") == "solo" and d.paso == "traer", "a los diez minutos Chiquito vuelve solo")
	ver(d.fase == "siesta" and libre(), "y Nico sigue en la laguna, sin cambio de hora")
	ver(j.descanso.silla == lag.ASIENTO and lag.fase != "", "sentado y con la línea afuera: " + lag.fase)
	await levantarse()
	await pararse(ESTACION, ESTACION + Vector3(0, 1.4, 2))
	await cuadros(3)
	correr(.3)
	ver(d.fase == "turno", "el turno empieza cuando vuelve")
	ver(lag.cana == "casilla", "la caña volvió sola a la casilla")
	d.seguir()


# De noche en el muelle: el aullido, la llamada muda y la llave, sin pisarse.
func noche_en_el_muelle():
	d.ir("clio", "cliente", true)
	d.aviso_pendiente = false
	d.despedida = ""
	d.elenco.estado = ""
	d.ambiente._tiempo = 30.
	d.ambiente._silencio = 0.
	e._beto = 999.
	e._espera = 0.
	await carnada_y_cana()
	await sentarse_a_pescar()
	ver(lag._noche() > .5, "de noche en la laguna")
	var silencios: int = c.silencios
	e.forzar("aullido")
	pasar(4.0)
	ver(e.hecho("aullido"), "el aullido llega hasta el muelle")
	pasar(12.0)
	ver(c.silencios > silencios, "y después se calla el campo")
	ver(j.descanso.silla == lag.ASIENTO and lag.fase != "" and libre(), "sigue pescando: " + lag.fase)
	# La llamada muda entra si hay señal; atender no suelta la caña ni levanta a Nico.
	d.ambiente._silencio = 0.
	e._espera = 0.
	e._luego.clear()
	c._silencio = 0.
	c.calma = 1.
	c._remate_t = -1.
	if j.celular.senal() > 0:
		e.forzar("muda")
		pasar(.3)
		ver(d.pasado.sonando == "muda", "suena un privado en el muelle")
		pasar(2.0)
		tecla(KEY_C)
		ver(j.ui.modo == "dialogo", "atiende sentado")
		resp(0)
		ver(libre() and d.datos.get("pasado_muda", "") == "atendida", "cortan")
	else:
		ver(not d.pasado.llamar("muda"), "sin señal en la laguna, la llamada no entra")
	await cuadros(4)
	ver(j.descanso.silla == lag.ASIENTO, "la llamada no lo levanta del cajón")
	# Lances hasta que la línea se engancha en la llave.
	for lance in 8:
		if not lag.hallados().is_empty():
			break
		if lag.fase == "":
			if lag.carnada == 0 and not lag.encarnado:
				lag._cortar_carnada()
			usar("laguna_agua")
			await cuadros(2)
		ver(await hasta(["pique", "enganche"]), "algo pasa con la boya (lance %d, %s)" % [lance, lag.fase])
		await cuadros(12)
		usar("laguna_agua")
		for i in 300:
			if lag.fase == "" or j.lectura != "":
				break
			await process_frame
		await cuadros(3)
	ver(lag.hallados().size() == 1 and j.lectura == "laguna_llave", "la línea se engancha en la llave")
	j.cerrar()
	await cuadros(4)
	ver(libre() and j.descanso.silla == lag.ASIENTO, "al bajar la llave sigue sentado")
	# La libreta junta lo de la laguna y lo de la noche; el guardado también.
	var hoja := notas()
	ver(hoja.contains(Copy.t("noche.nota_aullido")), "la libreta anota el aullido")
	ver(hoja.contains(lag.TEXTOS["laguna.nota.llave"]), "y la llave")
	d.guardar()
	var guardado: Dictionary = d.leer().datos
	ver(guardado.has("espontaneos") and guardado.has("laguna_hallazgos"), "el guardado lleva la noche y la laguna")
	ver(guardado.get("chiquito", "") == "solo", "y lo de Chiquito")
	await levantarse()


# La pausa y la libreta en la hora nueva.
func pausa_en_la_siesta():
	d.ir("siesta", "chiquito")
	d.seguir()
	j.poner_pausa(true)
	ver(j.hud.menu.is_visible_in_tree(), "pausa en la siesta")
	ver(j.hud.subtitulo_pausa.text == Copy.t("pausa.titulo_desvio", {"hora": "14:30"}), "la pausa dice las 14:30")
	j.poner_pausa(false)
	tecla(KEY_TAB)
	ver(j.lectura == "ronda", "libreta en la siesta")
	ver(Copy.t("chiquito.objetivo_buscar") in j.hud.parrafo.text, "pendientes: buscar a Chiquito")
	j.cerrar()
	ver(libre(), "cierra la libreta")


func probar():
	await escena()
	j.gente.set_process(false)
	empezar(false)
	lag = j.afueras.laguna
	e = d.ambiente.espontaneos
	c = j.sonido.campo
	ver(lag != null and e != null and d.siesta != null, "laguna, noche y siesta montadas")
	await siesta_en_la_laguna()
	await siesta_sin_moverse()
	await noche_en_el_muelle()
	pausa_en_la_siesta()
	await j.apagar_audio_de_prueba()
	print("CONVIVENCIA | fallos ", fallos)
	quit(int(fallos > 0))
