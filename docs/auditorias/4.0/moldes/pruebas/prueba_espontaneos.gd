extends "res://pruebas/prueba_desvio.gd"
## Lo que pasa de noche sin dueño (desvio_espontaneos.gd). Un plan distinto por partida con las tres lecturas,
## un jugador que no hace nada y que igual oye el aullido, nada encima de un diálogo, cada acontecimiento con su
## silencio y su anotación, la llamada muda atendida y perdida, el silencio central de las 03:12 y el ritmo.csv.
var e
var c


## Como el juego: el director, el campo sonoro y el camión de la ruta, con el HUD callado. Los clientes quedan
## quietos donde los deja el tramo (el elenco no avanza): lo que se prueba es lo que pasa alrededor.
func pasar(s: float):
	for n in ceili(s / DT):
		j.hud.tiempo = 0.
		h.avanzar(DT)
		c.avanzar(j.sonido, j, DT)
		j.sonido._physics_process(DT)


func marcas(prefijo: String) -> Array:
	var r := []
	for m in h.marcas_ritmo:
		if str(m[3]).begins_with(prefijo):
			r.append(m[3])
	return r


func libreta() -> String:
	var todo := ""
	for nota in preload("res://libreta.gd").apuntes(d):
		todo += nota[1] + "\n"
	return todo


func limpiar():
	d.datos.erase("espontaneos")
	e._luego.clear()
	e._espera = 0.
	e._beto = 999.
	e._camion = -1.
	d.ambiente._silencio = 0.
	c._silencio = 0.
	c.calma = 1.
	c._remate_t = -1.
	# Sin cuadros de juego, la cámara de la charla y la mirada de las vacas no se sueltan solas.
	j.conversacion.cortar()
	j.animales.vacas_soltar()


## En el tramo, con el cliente esperando o ido, sin nada pendiente.
func tramo(id: String):
	d.ir(id, "cliente" if id in d.VISITAS else "revisar", true)
	d.aviso_pendiente = false
	d.despedida = ""
	d.elenco.estado = ""
	d.ambiente._tiempo = 30.
	d.ambiente._silencio = 0.
	d.ambiente._chata.hide()
	j.gente.ocultar("hombre")
	e._beto = 999.


func probar():
	await escena()
	empezar(false)
	e = d.ambiente.espontaneos
	c = j.sonido.campo
	ver(e != null and e.a == d.ambiente, "el ambiente monta los acontecimientos")

	# --- Cada partida, otro plan; siempre el aullido y las tres lecturas ---
	var planes := {}
	for semilla in 24:
		d.datos.erase("espontaneos")
		e._azar.seed = semilla
		var p: Dictionary = e.plan()
		var lecturas := {}
		var aullidos := 0
		for id in p:
			lecturas[e.EVENTOS[id][1]] = true
			ver(p[id] in e.EVENTOS[id][2], "el tramo de %s está en su ventana" % id)
			if id.begins_with("aullido"):
				aullidos += 1
		ver(p.has("aullido") and aullidos <= 2, "el aullido siempre y nunca más de dos")
		ver(lecturas.size() == 3, "Beto, el pasado y la paranoia en cada plan: %s" % str(p))
		var claves: Array = p.keys()
		claves.sort()
		planes[str(claves) + str(p.values())] = true
	ver(planes.size() >= 8, "los planes varían entre partidas: %d" % planes.size())
	ver(c.TIPOS.aullido.franjas.is_empty(), "el campo no aúlla solo")

	# --- Un jugador que no sabe qué hacer: parado en el shop de las 21:35 a las 23:35 ---
	limpiar()
	e._azar.seed = 7
	var p: Dictionary = e.plan()
	p.erase("muda")
	j.nico.position = Vector3(1.44, 0, -2.9)
	j.nico.velocity = Vector3.ZERO
	for id in ["matrimonio", "clio", "ruben"]:
		tramo(id)
		pasar(170)
	ver(e.hecho("aullido"), "el aullido llega aunque Nico no salga del shop")
	ver(c.silencios >= 1, "después del aullido se calla el campo")
	ver(int(e._datos().get("aullidos", 0)) == 1, "un solo aullido antes de la medianoche")
	ver(marcas("espontaneo:aullido:paranoia").size() == 1, "ritmo.csv anota el aullido")
	ver(marcas("percibe:aullido:").size() == 1, "y si Nico se dio vuelta o no")
	ver(libreta().contains(Copy.t("noche.nota_aullido")), "Nico escribe «lobo» y lo tacha")
	var tramos := {}
	for id in e._datos().hechos:
		ver(not tramos.has(e._datos().hechos[id] + id), "uno por vez")
		tramos[e._datos().hechos[id] + id] = true

	# --- Nunca encima de un diálogo ---
	limpiar()
	tramo("clio")
	e.forzar("silbido")
	d.hablar("pasado_fin", "sergio", Copy.t("pasado.sergio_corta"), [Copy.t("pasado.nico_sigo")])
	pasar(20)
	ver(not e.hecho("silbido") and j.ui.modo == "dialogo", "con la charla abierta no pasa nada")
	resp(0)
	pasar(1)
	ver(e.hecho("silbido"), "al cerrar la charla, el silbido del alero")
	pasar(4)
	ver(j.hud.texto.text == Copy.t("noche.silbido_piensa"), "Nico piensa en su viejo y en la chapa")

	# --- Fumando afuera: el silencio y una pisada en el ripio ---
	limpiar()
	tramo("ruben")
	var silla: Vector3 = j.descanso.ASIENTOS.silla_afuera
	j.nico.position = silla + Vector3(0, 0, 1)
	j.descanso.accion("silla_afuera")
	ver(j.nico.sentado and j.descanso.silla == "silla_afuera", "Nico se sienta afuera")
	j.descanso.pitadas = 1
	var antes: int = c.silencios
	e.forzar("pucho")
	pasar(.2)
	ver(e.hecho("pucho") and c.silencios == antes + 1 and c.callado(), "se calla todo de golpe")
	ver(c._remate == "ripio", "y queda una pisada por sonar")
	pasar(2)
	ver(j.hud.texto.text == Copy.t("noche.pucho_silencio"), "Nico lo nota")
	pasar(4)
	ver(j.hud.texto.text == Copy.t("noche.pucho_vuelve"), "y se explica el viento")
	j.descanso.reiniciar()

	# --- Se frena en el playón y suena un paso de más ---
	limpiar()
	tramo("familia")
	j.nico.position = Vector3(3, 0, -9)
	e.forzar("pisada")
	j.nico.velocity = Vector3(2, 0, 0)
	pasar(3.5)
	ver(not e.hecho("pisada"), "mientras camina, nada")
	j.nico.velocity = Vector3.ZERO
	pasar(.2)
	ver(e.hecho("pisada"), "un paso después del suyo")
	pasar(3)
	ver(j.hud.texto.text == Copy.t("noche.pisada_piensa"), "el eco del techo")

	# --- Un camión frena y alguien lo conoce ---
	limpiar()
	tramo("matrimonio")
	j.sonido._truck.stop()
	j.sonido._auto.stop()
	j.nico.position = Vector3(2, 0, -8)
	e.forzar("conocido")
	pasar(.2)
	ver(e.hecho("conocido") and e._camion >= 0., "viene un camión por la ruta")
	for n in 60:
		if e._camion < 0.:
			break
		pasar(1)
	ver(j.hud.texto.text == Copy.t("noche.conocido_grito"), "desde la cabina gritan su nombre")
	pasar(7)
	ver(j.hud.texto.text == Copy.t("noche.conocido_piensa"), "Nico piensa en su viejo")
	ver(libreta().contains(Copy.t("noche.nota_conocido")), "lo anota")

	# --- Las vacas miran para atrás de Nico ---
	limpiar()
	tramo("comprobar")
	j.cercania.armar_pendientes()
	if j.vista.get_camera_3d() != j.nico.cam:
		j.nico.cam.make_current()
	j.nico.position = Vector3(70, 0, -28)
	j.nico.rotation.y = 0.
	j.nico.cam.rotation.x = 0.
	j.nico.cam.look_at(e.POTRERO)
	j.cercania.barrer()
	e.forzar("vacas")
	pasar(.2)
	ver(e.hecho("vacas") and j.animales.vacas_miran(), "con el relámpago, todas miran al mismo punto")
	var mira: Vector3 = j.animales._mirada
	var cam: Camera3D = j.nico.cam
	ver(
		(mira - Vector3(cam.global_position.x, 0, cam.global_position.z)).dot(cam.global_basis.z) > 0.,
		"a espaldas de Nico"
	)
	pasar(1)
	ver(marcas("percibe:vacas:").is_empty(), "mientras no se da vuelta, nada")
	j.nico.cam.look_at(cam.global_position + cam.global_basis.z * 5.)
	pasar(.2)
	ver(marcas("percibe:vacas:giro").size() == 1, "se dio vuelta a mirar lo que miraban")

	# --- La llamada muda: atendida ---
	limpiar()
	tramo("clio")
	j.nico.position = Vector3(1.44, 0, -2.9)
	ver(j.celular.senal() > 0, "en el shop hay señal antes de la medianoche")
	e.forzar("muda")
	pasar(.2)
	ver(d.pasado.sonando == "muda", "suena un privado")
	pasar(2)
	tecla(KEY_C)
	ver(j.ui.modo == "dialogo" and j.ui.cabecera.text == Copy.t("pasado.privado"), "atiende y nadie habla")
	resp(0)
	ver(j.ui.modo == "" and d.datos.get("pasado_muda", "") == "atendida", "cortan")
	pasar(.2)
	ver(marcas("percibe:muda:atendida").size() == 1, "ritmo.csv anota que la atendió")
	ver(libreta().contains(Copy.t("noche.nota_muda")), "Nico la anota")
	ver(not d.pasado.llamar("muda"), "no vuelve a sonar")

	# --- La llamada muda: perdida, como quien no sabe que C atiende ---
	d.datos.erase("pasado_muda")
	limpiar()
	tramo("ruben")
	e.forzar("muda")
	pasar(20)
	ver(d.pasado.sonando == "" and d.datos.get("pasado_muda", "") == "perdida", "deja de sonar sola")
	var perdidas: Array = d.pasado.perdidas()
	ver(perdidas.size() >= 1 and perdidas[0][1] == "muda", "queda en Perdidas")
	ver(libreta().contains(Copy.t("noche.nota_muda_perdida")), "y en la libreta")

	# --- Sin señal en la madrugada: la llamada no entra ---
	d.datos.erase("pasado_muda")
	limpiar()
	tramo("aviso")
	ver(not d.pasado.llamar("muda"), "de madrugada no hay señal")

	# --- El segundo aullido de la madrugada, y nunca un tercero ---
	limpiar()
	e._datos().plan = {"aullido_dos": "comprobar"}
	e._datos().aullidos = 1
	e._datos().hechos = {"aullido": "21:50"}
	tramo("aviso")
	j.nico.position = Vector3(3, 0, -9)
	pasar(30)
	ver(e.hecho("aullido_dos") and int(e._datos().aullidos) == 2, "el segundo aullido")
	pasar(5)
	ver(j.hud.texto.text == Copy.t("noche.aullido_otra_vez"), "otra vez, para el lado de las sierras")
	var cuenta: int = c.cuenta
	limpiar()
	e._datos().plan = {"aullido_dos": "comprobar"}
	e._datos().hechos = {"aullido": "21:50", "aullido_dos": "02:10"}
	pasar(200)
	var aullidos := 0
	for s in c.sonados.slice(maxi(0, c.sonados.size() - (c.cuenta - cuenta))):
		if s[0] == "aullido":
			aullidos += 1
	ver(aullidos == 0, "nunca un tercer aullido: %d" % aullidos)

	# --- Beto cerca: nada en el minuto siguiente ---
	limpiar()
	tramo("ruben")
	e.forzar("silbido")
	j.gente.ubicar("hombre", j.nico.position + Vector3(0, 0, -12), 0.)
	pasar(2)
	j.gente.ocultar("hombre")
	pasar(30)
	ver(not e.hecho("silbido"), "con Beto recién visto no pasa nada")
	pasar(35)
	ver(e.hecho("silbido"), "pasado el minuto, sí")

	# --- 03:12: se calla todo antes del golpe ---
	limpiar()
	antes = c.silencios
	d.ir("amenaza", "cliente")
	j.nico.position = Vector3(1.44, 0, -2.9)
	pasar(5)
	ver(c.silencios == antes, "todavía no")
	pasar(2)
	ver(c.silencios == antes + 1 and c.callado(), "el silencio central antes del golpe")
	ver(marcas("espontaneo:silencio_central:beto").size() == 1, "ritmo.csv lo anota")

	d.detener()
	print("prueba_espontaneos: ", "OK" if fallos == 0 else "%d fallos" % fallos)
	await j.apagar_audio_de_prueba()
	quit(1 if fallos else 0)
