extends "res://pruebas/arnes_dias.gd"
## Una partida entera de «Ahora no» sobre el esqueleto con un jugador que no toca nada: de martes a sábado
## cada paso termina por su tope, cada día cierra y abre el siguiente con su placa, las seis decisiones
## caen en su omisión y la campaña llega sola hasta la elección del final, que es lo único que espera.
## Ahí el jugador elige y la partida termina. El reloj nunca retrocede dentro de un día ni pasa del tope
## de su tramo.
const TOPE := 14000.0


func probar():
	await escena()
	await d.empezar(false, true)
	ver(j.ui.modo == "corte" and d.fase == Tramos.primero(0), "la campaña abre con la placa del martes")
	var t := 0.0
	var tramos := []
	var pasos := 0
	var dias := [0]
	var placas := 1
	var en_placa := true
	var ultimo := ""
	var minutos := -1
	while t < TOPE and d.final == "" and not (d.fase == "sab_final" and d.paso == "eleccion"):
		j.tick(PASO)
		t += PASO
		if j.ui.modo == "corte" and not en_placa:
			placas += 1
		en_placa = j.ui.modo == "corte"
		var punto: String = d.fase + "/" + d.paso
		if punto == ultimo:
			# Dentro de un tramo el reloj avanza o se queda: nunca retrocede ni pasa de su tope.
			ver(int(h.minutos) >= minutos, "el reloj retrocede en %s" % punto)
			ver(int(h.minutos) < Tramos.reloj(Tramos.rasgo(d.fase, "hasta")), "el reloj pasa el tope de %s" % d.fase)
		else:
			ultimo = punto
			pasos += 1
			if tramos.is_empty() or tramos[-1] != d.fase:
				ver(Tramos.orden(d.fase) == tramos.size(), "los tramos llegan en el orden de la tabla: %s" % d.fase)
				tramos.append(d.fase)
				ver(j.hud.reloj.text == Tramos.rasgo(d.fase, "hora"), "%s entra a su hora" % d.fase)
			if d.dia != dias[-1]:
				ver(d.dia == dias[-1] + 1, "los días van de a uno")
				dias.append(d.dia)
				ver(j.corriente.estado == "red", "el %s empieza con la red" % Tramos.DIAS[d.dia])
		minutos = int(h.minutos)
		# Lo único que se abre sin que nadie lo toque es el Nokio del viernes, que sube solo.
		ver(j.lectura == "" or (d.fase == "vie_mensajes" and j.lectura == "sms"), "nadie abrió un papel")
	ver(
		d.fase == "sab_final" and d.paso == "eleccion",
		"llega sola a la elección en %.0f s: %s / %s" % [t, d.fase, d.paso]
	)
	ver(tramos.size() == Tramos.TRAMOS.size(), "pasó por los 24 tramos: %d" % tramos.size())
	ver(dias == [0, 1, 2, 3, 4] and placas == 5, "cinco días con su placa: %s, %d placas" % [str(dias), placas])
	for f in d.conciencia.DECISIONES:
		ver(d.decision(f[0]) == f[4], "%s cayó en su omisión: %s" % [f[0], d.decision(f[0])])
	ver(d.conciencia.enfrenta() == 0, "sin hacer nada no se gana ningún punto")
	ver(j.corriente.estado == "apagon", "el sábado termina en apagón")
	# La única espera: sin entrada no hay final.
	correr(120)
	ver(d.final == "" and d.paso == "eleccion" and j.ui.modo == "dialogo", "la elección espera")
	j.ui.aceptada.emit(0)
	ver(d.paso == "entrega", "entregarse es elegir")
	var cola := 0.0
	while d.final == "" and cola < 400.0:
		correr(1)
		cola += 1.0
	ver(d.final == "entrega", "y la partida termina: " + d.final)
	correr(6)
	ver(j.ui.modo == "final", "con su pantalla de cierre: " + j.ui.modo)
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("DIAS RECORRIDO | segundos=%.0f" % t, " tramos=", tramos.size(), " pasos=", pasos, " errores=", fallos)
	quit(1 if fallos else 0)
