extends "res://pruebas/arnes_dias.gd"
## El generador de la casilla y el pilar de luz (generador.gd), usados como los usa quien juega: mirando
## la zona y apretando la tecla.
## La casilla con candado no se abre; con el candado colgando, sí. El orden bueno (canilla, cebador y tres
## tirones: falla, falla, arranca) lo pone en marcha en menos de 25 s de juego y le devuelve media luz a la
## estación. El orden malo: sin nafta se ahoga ocho segundos, sin cebador no agarra nunca, los tirones
## apurados no cuentan y cerrarle la nafta andando lo para. El que no hace nada: el jueves el día lo
## resuelve solo y el motor queda andando igual. El pilar: con la llave baja, apagar el generador no
## devuelve la red hasta subirla. Sin capuchón de bujía no arranca más, y todo vuelve de los datos.
const Generador = preload("res://generador.gd")
var gen
var c
var tirones := []


func dijo(clave: String) -> bool:
	var texto: String = Copy.t(clave)
	return j.hud.texto.text == texto or j.hud.cola.any(func(a): return a.get("texto", "") == texto)


func zona(id: String) -> Area3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == id:
			return a
	return null


func prendida(id: String) -> bool:
	var a := zona(id)
	return a != null and a.collision_layer != 0


## Lo que lee quien mira la zona: el prompt que arma turno.pista().
func prompt(id: String) -> String:
	return d.texto(id)


func tirar(veces: int):
	for n in veces:
		j.hud.aviso("")
		usar("generador_piola")
		correr(Generador.ENTRE_TIRONES + .1)


func probar():
	await escena()
	await campana(j, false, true)
	soltar_pantallas()
	gen = j.generador
	c = j.corriente
	gen.tiron.connect(func(n, arranco): tirones.append([n, arranco]))
	momento(j, "noche_cerrada")
	soltar_pantallas()
	# 0. Está donde tiene que estar y no pisa nada.
	ver(gen._raiz.global_position.distance_to(Generador.CASILLA) < .01, "la casilla detrás del depósito")
	ver(Generador.CASILLA.distance_to(Vector3(10.6, 0, 8.2)) < .8, "a menos de un metro del punto del plan")
	ver(not j.interior(Generador.CASILLA) and not j.interior(Generador.PILAR), "las dos cosas están a la intemperie")
	ver(
		Generador.PILAR.z < -15.0 and absf(Generador.PILAR.x) < 17.0,
		"el pilar en el borde del playón, del lado de la ruta"
	)
	ver(j.cercania.sectores.has("generador") and j.cercania.sectores.has("pilar"), "cada uno en su sector")
	for id in Generador.ACCIONES + ["pilar_llave"]:
		ver(zona(id) != null and prompt(id) != "", "la zona %s existe y tiene prompt" % id)
	ver(gen._raiz.find_children("*", "Light3D", true, false).is_empty(), "el generador no trae ninguna luz")
	# 1. Con el candado puesto no se abre, y lo de adentro no se puede tocar.
	ver(gen.estado == "apagado" and not gen.puerta and not gen.candado_abierto, "arranca cerrada, con candado")
	ver(
		prendida("generador_puerta") and not prendida("generador_canilla") and not prendida("generador_piola"),
		"sólo la puerta"
	)
	ver(not prendida("pilar_llave"), "con la llave arriba el pilar no ofrece nada")
	usar("generador_puerta")
	ver(not gen.puerta and dijo("generador.puerta.candado"), "con candado no abre: «%s»" % j.hud.texto.text)
	# 2. El jueves: la llave del pilar baja corta la estación y el candado aparece abierto.
	gen.pilar(true)
	ver(c.estado == "corte" and gen.pilar_baja and prendida("pilar_llave"), "bajar la llave corta la estación")
	ver(gen._tapa.rotation.x < -1.0 and gen._cuchilla.rotation.x > .5, "la tapa abierta y la cuchilla colgando")
	gen.candado(true)
	ver(gen._candado.rotation.z > .3, "el candado cuelga torcido")
	j.hud.aviso("")
	usar("generador_puerta")
	ver(gen.puerta and dijo("generador.candado_abierto"), "con el candado colgando, abre")
	ver(gen._hoja.rotation.y > 1.5 and not prendida("generador_puerta"), "la hoja queda abierta")
	for id in ["generador_canilla", "generador_cebador", "generador_piola"]:
		ver(prendida(id), "se puede tocar " + id)
	ver(not prendida("generador_apagar"), "parado no hay nada que apagar")
	ver(gen.falta() == "canilla" and gen.pista() == Copy.t("generador.orden"), "lo primero que falta es la canilla")
	# 3. El orden malo.
	# Sin nafta: se ahoga y hay que esperar.
	tirar(1)
	ver(gen.estado == "ahogado" and dijo("generador.ahogado") and gen.falta() == "esperar", "sin nafta se ahoga")
	ver(prompt("generador_piola") == Copy.t("generador.espera"), "la piola pide esperar")
	tirar(3)
	ver(gen.estado == "ahogado" and c.estado == "corte", "ahogado no arranca por más que tiren")
	correr(Generador.AHOGO)
	ver(
		gen.estado == "apagado" and prompt("generador_piola") == Copy.t("generador.piola"),
		"a los ocho segundos se le pasa"
	)
	# Con el cebador puesto y la canilla cerrada, lo mismo.
	usar("generador_cebador")
	ver(gen.cebador and gen._perilla.position.z < -.03 and gen.falta() == "canilla", "el cebador sale")
	ver(prompt("generador_cebador") == Copy.t("generador.cebador.meter"), "y el prompt pasa a meterlo")
	tirar(1)
	ver(gen.estado == "ahogado", "cebado y sin nafta también se ahoga")
	correr(Generador.AHOGO + .2)
	usar("generador_cebador")
	# Con nafta y sin cebador: en frío no agarra nunca, y al segundo tirón Nico se acuerda.
	usar("generador_canilla")
	ver(gen.nafta and is_zero_approx(gen._canilla.rotation.z) and gen.falta() == "cebador", "la canilla abierta")
	ver(prompt("generador_canilla") == Copy.t("generador.canilla.cerrar"), "y el prompt pasa a cerrarla")
	tirones.clear()
	tirar(1)
	ver(not dijo("generador.sin_cebador"), "al primer tirón todavía no dice nada")
	tirar(1)
	ver(dijo("generador.sin_cebador"), "al segundo, «El cebador.»")
	tirar(4)
	ver(gen.estado == "apagado" and c.estado == "corte", "sin cebador no arranca nunca")
	ver(tirones.size() == 6 and tirones.all(func(t): return t == [0, false]), "seis tirones perdidos: " + str(tirones))
	# Los tirones apurados no cuentan: la piola tiene que volver.
	usar("generador_cebador")
	ver(gen.estado == "cebado" and gen.falta() == "piola", "con todo puesto, falta tirar")
	tirones.clear()
	for n in 6:
		usar("generador_piola")
		correr(.2)
	ver(gen.estado == "cebado" and tirones.size() == 1, "seis tirones en un segundo son uno: " + str(tirones))
	# Tocar la canilla o el cebador a mitad de camino hace empezar de nuevo.
	correr(Generador.ENTRE_TIRONES)
	usar("generador_cebador")
	usar("generador_cebador")
	ver(gen.tirones == 0 and gen.estado == "cebado", "mover el cebador pierde lo tirado")
	# 4. El orden bueno, desde cero y con reloj: menos de 25 s de juego.
	gen.reponer({"generador": {"candado": true, "puerta": true, "pilar": true}})
	ver(gen.estado == "apagado" and not gen.nafta and not gen.cebador and gen.puerta and gen.pilar_baja, "desde cero")
	tirones.clear()
	var reloj := 0.0
	usar("generador_canilla")
	correr(1.0)
	usar("generador_cebador")
	correr(1.0)
	reloj += 2.0
	for n in 3:
		j.hud.aviso("")
		usar("generador_piola")
		if n < 2:
			ver(gen.estado == "cebado" and c.estado == "corte", "el tirón %d falla" % (n + 1))
		correr(Generador.ENTRE_TIRONES + .1)
		reloj += Generador.ENTRE_TIRONES + .1
	ver(gen.estado == "andando" and reloj < 25.0, "arranca al tercer tirón, en %.1f s de juego" % reloj)
	ver(tirones == [[1, false], [2, false], [3, true]], "falla, falla, arranca: " + str(tirones))
	ver(dijo("generador.arranca"), "«Ahí está.»")
	ver(c.estado == "generador" and c.hay("shop") and c.hay("aparatos") and not c.hay("playon"), "y vuelve media luz")
	ver(gen._marcha != null and gen._marcha.playing, "el motor suena")
	ver(
		gen.falta() == "" and prendida("generador_apagar") and not prendida("generador_piola"),
		"andando se apaga, no se tira"
	)
	correr(1.0)
	ver(
		gen._motor.position != Vector3.ZERO or j.nico.global_position.distance_to(Generador.CASILLA) > 14.0,
		"y tiembla de cerca"
	)
	# Cerrarle la nafta andando lo para.
	usar("generador_canilla")
	ver(gen.estado == "apagado" and c.estado == "corte" and not gen._marcha.playing, "sin nafta se queda")
	ver(not gen.nafta and gen.falta() == "canilla", "y vuelve a faltar la canilla")
	usar("generador_canilla")
	tirar(3)
	ver(gen.estado == "andando" and c.estado == "generador", "y vuelve a arrancar")
	# 5. El pilar: con la llave baja, apagar el generador no devuelve la red.
	usar("generador_apagar")
	ver(gen.estado == "cebado" and c.estado == "corte", "apagado el generador, la estación sigue sin red")
	ver(not c.hay("shop") and c.emergencia(), "queda la emergencia de la caja")
	ver(gen._motor.position == Vector3.ZERO and not gen._marcha.playing, "y el motor quieto y callado")
	ver(prompt("pilar_llave") == Copy.t("generador.pilar.subir"), "el pilar ofrece subir la llave")
	j.hud.aviso("")
	usar("pilar_llave")
	ver(c.estado == "red" and not gen.pilar_baja, "subir la llave devuelve la red")
	ver(dijo("generador.pilar.cuchilla") and not prendida("pilar_llave"), "y Nico dice que no salta sola")
	ver(is_zero_approx(gen._tapa.rotation.x) and is_zero_approx(gen._cuchilla.rotation.x), "la tapa cerrada")
	# Subirla con el motor andando: vuelve la red y el motor sigue hasta que lo apaguen.
	gen.pilar(true)
	tirar(3)
	ver(gen.estado == "andando" and c.estado == "generador", "otra vez con el generador")
	usar("pilar_llave")
	ver(c.estado == "red" and gen.estado == "andando", "la red vuelve y el motor sigue andando")
	usar("generador_apagar")
	ver(gen.estado == "cebado" and c.estado == "red", "apagarlo con red no corta nada")
	# Si la red vuelve por otro lado (el día), la llave queda arriba.
	gen.pilar(true)
	c.volver()
	ver(not gen.pilar_baja and c.estado == "red", "con red, la llave está arriba")
	# 6. Lo que queda en los datos vuelve igual.
	gen.pilar(true)
	var guardado: Dictionary = d.datos.generador.duplicate()
	ver(
		guardado == {"candado": true, "puerta": true, "nafta": true, "cebador": true, "pilar": true, "roto": false},
		str(guardado)
	)
	c.reponer({"corriente": "corte"})
	gen.reponer({})
	ver(not gen.puerta and not gen.candado_abierto and not gen.pilar_baja and not gen.nafta, "sin datos, de fábrica")
	ver(not prendida("generador_canilla") and prendida("generador_puerta"), "y cerrada")
	gen.reponer({"generador": guardado})
	ver(gen.puerta and gen.candado_abierto and gen.pilar_baja and gen.nafta and gen.cebador, "con datos, como quedó")
	ver(gen.estado == "cebado" and prendida("generador_piola") and prendida("pilar_llave"), "lista para tirar")
	c.reponer({"corriente": "generador"})
	gen.reponer({"generador": guardado})
	ver(
		gen.estado == "andando" and gen._marcha.playing and prendida("generador_apagar"),
		"si la partida estaba con el generador, anda"
	)
	c.reponer({"corriente": "corte"})
	gen.reponer({"generador": guardado})
	ver(gen.estado == "cebado" and not gen._marcha.playing, "y si no, no")
	# 7. El sábado: sin capuchón de bujía.
	tirar(3)
	ver(gen.estado == "andando", "antes de romperlo arranca")
	gen.romper()
	ver(gen.estado == "roto" and c.estado == "corte" and not gen._marcha.playing, "romperlo lo para")
	ver(not gen._capuchon.visible and d.datos.generador.roto, "falta el capuchón, y queda en los datos")
	j.hud.aviso("")
	tirones.clear()
	tirar(4)
	ver(gen.estado == "roto" and c.estado == "corte", "sin capuchón no arranca")
	ver(dijo("generador.sin_capuchon") and tirones.all(func(t): return not t[1]), "«Lo arrancaron.»")
	ver(gen.falta() == "", "y no hay nada que hacerle")
	gen.arrancar_solo()
	ver(gen.estado == "roto", "ni el último recurso")
	gen.reponer({"generador": d.datos.generador})
	ver(gen.estado == "roto" and not gen._capuchon.visible, "sigue roto al retomar")
	c.cortar("pueblo")
	tirar(3)
	ver(c.estado == "apagon" and get_nodes_in_group("red").all(func(l): return not l.visible), "en el apagón, nada")
	# 8. El que no hace nada: el jueves el día resuelve el arranque solo y el motor lo sigue.
	saltar(DiasDev.fila("jue_corte"))
	gen.reponer({})
	ver(d.fase == "jue_corte" and c.estado == "corte" and gen.estado == "apagado", "el jueves, a oscuras")
	var espera := 0.0
	while c.estado != "generador" and espera < 900.0 and d.fase == "jue_corte":
		correr(5)
		soltar_pantallas()
		espera += 5.0
	ver(c.estado == "generador" or d.fase != "jue_corte", "sin tocar nada, el día lo resuelve (%.0f s)" % espera)
	if c.estado == "generador":
		ver(gen.estado == "andando" and gen._marcha.playing and gen.falta() == "", "y el motor queda andando")
	# El último recurso, para el día que lo quiera pedir a mano.
	c.reponer({"corriente": "corte"})
	gen.reponer({})
	gen.arrancar_solo()
	ver(
		gen.estado == "andando" and c.estado == "generador" and gen.puerta and gen.nafta,
		"arrancar_solo lo deja andando"
	)
	# La música que pidió el generador se calla antes de salir.
	if j.get("musica"):
		j.musica.callar()
		correr(1.0)
	c.reponer({})
	gen.reponer({})
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("GENERADOR | zonas=", Generador.ACCIONES.size() + 1, " errores=", fallos)
	quit(1 if fallos else 0)
