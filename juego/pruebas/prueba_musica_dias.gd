extends "res://pruebas/arnes_dias.gd"
## La música de los cinco días (docs/diseno/MUSICA-4.0.md) sobre una partida entera de «Ahora no» con un
## jugador que no toca nada: cada paso termina por su tope y cada día pide lo suyo. Se escucha al director
## de la música en cada paso del reloj y se anota, por día y por tramo, qué se pidió:
##   · el martes casi no hay música: un hilo después de que cortan el fijo;
##   · el miércoles, el jueves y el viernes suben por escalones y cada aparición de culpa la veda;
##   · el jueves y el sábado, cuando se corta la luz, suena la pieza del corte (después, nunca antes);
##   · el sábado se calla para la llamada del fijo y la persecución empieza con «recorre»;
##   · los dos finales traen su pieza.
## Con veda o con el silencio del campo no suena nada, en ningún paso de la campaña.
const TOPE := 14000.0
## Lo que tarda un corte en seco en dejar todo en cero (musica.gd: CORTE), con margen.
const CORTE := .5

## Por día: la tensión más alta pedida, las piezas, los estados de persecución y si hubo veda.
var dias := []
## Por tramo: lo mismo, para decir dónde falta algo.
var tramos := {}
var _callada := 0.0


func probar():
	await escena()
	await d.empezar(false, true)
	for n in Tramos.DIAS.size():
		dias.append(_anotador())
	var t := 0.0
	while t < TOPE and d.final == "" and not (d.fase == "sab_final" and d.paso == "eleccion"):
		j.tick(PASO)
		j.sonido.campo.avanzar(j.sonido, j, PASO)
		t += PASO
		oir()
	ver(
		d.fase == "sab_final" and d.paso == "eleccion",
		"la campaña llega sola a la elección (%s / %s)" % [d.fase, d.paso]
	)
	for n in dias.size():
		print("MUSICA %s: %s" % [Tramos.DIAS[n], _resumen(dias[n])])
	for tramo in tramos:
		print("MUSICA   %s: %s" % [tramo, _resumen(tramos[tramo])])
	# Sin tocar nada, lo que suena es lo que dispara el guion solo: lo que depende de lo que haga quien
	# juega (atender el fijo, mirar las fotos, arrancar el generador) lo escucha la prueba de cada día.
	# Martes: nada raro. Ni una nota.
	ver(
		dias[0].tension == 0.0 and dias[0].sono == 0.0,
		"el martes, sin atender el fijo, no suena nada (%s)" % _resumen(dias[0])
	)
	ver(
		dias[0].piezas.is_empty() and dias[0].estados.is_empty() and not dias[0].veda,
		"ni piezas ni persecución ni veda"
	)
	# Miércoles: el auto gris en la banquina, y ella en la ventanilla.
	ver(anotado("mie_noche").tension >= .5, "la noche del miércoles pide tensión (%.2f)" % anotado("mie_noche").tension)
	ver(anotado("mie_noche").veda, "y la clienta del baño la veda")
	ver(anotado("mie_turno").sono == 0.0, "el turno del miércoles es silencio de música")
	# Jueves: el corte, con su pieza.
	ver(
		"corte_luz" in anotado("jue_corte").piezas,
		"el jueves, al cortarse la luz, la pieza del corte (%s)" % [dias[2].piezas]
	)
	ver(anotado("jue_turno").piezas.is_empty(), "y no antes: en el turno todavía no se pidió")
	# Viernes: el último rato normal es silencio, y ella junto al surtidor la veda.
	ver(anotado("vie_sola").sono == 0.0 and anotado("vie_turno").sono == 0.0, "el viernes empieza sin música")
	ver(anotado("vie_fotos").veda, "ella junto al surtidor veda la música")
	# Sábado: el apagón con su pieza y la persecución por lo que hace Julián.
	ver(anotado("sab_turno").sono == 0.0, "el turno del sábado es silencio de música")
	ver("corte_luz" in anotado("sab_apagon").piezas, "el apagón del sábado trae la pieza del corte")
	ver("recorre" in anotado("sab_apagon").estados, "cuando cruza la ruta, «recorre»")
	for estado in ["recorre", "sospecha", "persigue", "agarra"]:
		ver(estado in dias[4].estados, "en la persecución se pide «%s» (%s)" % [estado, dias[4].estados])
	ver("sospecha" in anotado("sab_deposito").estados, "el depósito suena a sospecha")
	await entregarse()
	await huir()
	j.musica.callar()
	correr(1)
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("MUSICA DE LOS DIAS | errores=", fallos)
	quit(1 if fallos else 0)


## Un paso de un final: el reloj, el campo y, si hay un plano fijo rodando, el plano (plano_final corre con
## los cuadros de verdad; acá va con el reloj de la prueba, como todo lo demás).
func paso_final(indice: int):
	j.tick(PASO)
	j.sonido.campo.avanzar(j.sonido, j, PASO)
	if j.plano_final.activo:
		j.plano_final._process(PASO)
	oir(indice)


## ENTREGARSE: los planos se ruedan enteros (sin `instantaneo`, que los saltea). En el último, ella en el
## claro: veda. Cuando queda atrás, recién ahí, la pieza.
func entregarse():
	dias.append(_anotador())
	var n := dias.size() - 1
	correr(6)
	j.ui.aceptada.emit(0)
	ver(d.paso == "entrega", "entregarse es elegir (%s)" % d.paso)
	j.ui.instantaneo = false
	var cola := 0.0
	var vio_claro := false
	var pieza_con_ella := false
	while d.final == "" and cola < 900.0:
		paso_final(n)
		cola += PASO
		# La confesión se elige sola: lo primero que no esté tachado.
		if j.ui.modo == "dialogo" and fmod(cola, 3.0) < PASO:
			j.ui.aceptada.emit(0)
		var m: Dictionary = j.musica.sonando()
		if j.culpa.activa() == "claro_ultima":
			vio_claro = true
			pieza_con_ella = pieza_con_ella or m.pieza != ""
	j.ui.instantaneo = true
	ver(d.final == "entrega", "la partida termina entregándose: %s (%s / %s)" % [d.final, d.paso, j.finales.etapa])
	ver(vio_claro and dias[n].veda, "en el claro, ella por última vez: veda")
	ver(not pieza_con_ella, "con ella en el claro no suena ninguna pieza")
	ver(
		"final_entregarse" in dias[n].piezas, "ENTREGARSE pide su pieza cuando ella queda atrás (%s)" % [dias[n].piezas]
	)
	ver(not "final_huir" in dias[n].piezas, "y no la de huir")
	print("MUSICA entregarse: %s" % _resumen(dias[n]))


## HUIR: quien juega pega tres veces. Después del tercero, silencio completo; la pieza, cuando arranca.
func huir():
	var fila := -1
	for i in DiasDev.ESCENAS.size():
		if DiasDev.ESCENAS[i][0] == "sab_final" and DiasDev.ESCENAS[i][1] == "huida":
			fila = i
	ver(fila >= 0, "el panel tiene la fila de huir")
	saltar(fila, "evade")
	# Los planos se ruedan enteros: el auto arranca dentro de su plano.
	j.ui.instantaneo = false
	dias.append(_anotador())
	var n := dias.size() - 1
	var f = j.finales
	var cola := 0.0
	while not (j.ui.modo == "plano" and f.etapa == "golpes") and cola < 10.0:
		paso_final(n)
		cola += PASO
	ver(f.etapa == "golpes", "se ofrece pegar (%s)" % f.etapa)
	for golpe in 3:
		j.ui.saltar_plano.emit()
		for i in 30:
			paso_final(n)
	ver(f.golpes == 3 and f.etapa == "silencio", "tres golpes y silencio (%d, %s)" % [f.golpes, f.etapa])
	var m: Dictionary = j.musica.sonando()
	ver(
		m.capas.is_empty() and m.pieza == "" and m.pieza_pedida == "",
		"después del tercer golpe no queda nada pedido ni sonando"
	)
	dias[n].piezas.clear()
	var en_silencio := 0.0
	cola = 0.0
	while d.final == "" and cola < 400.0:
		paso_final(n)
		cola += PASO
		m = j.musica.sonando()
		if f.etapa == "silencio" and (not m.capas.is_empty() or m.pieza != ""):
			en_silencio += PASO
	j.ui.instantaneo = true
	ver(d.final == "huida", "la partida termina huyendo: " + d.final)
	ver(en_silencio == 0.0, "los diez segundos de silencio son de silencio (%.1f s de música)" % en_silencio)
	ver("final_huir" in dias[n].piezas, "HUIR pide su pieza al arrancar (%s)" % [dias[n].piezas])
	ver(not "final_entregarse" in dias[n].piezas, "y no la de entregarse")
	print("MUSICA huir: %s" % _resumen(dias[n]))


## Lo anotado en un tramo (vacío si la campaña no pasó por ahí).
func anotado(id: String) -> Dictionary:
	return tramos.get(id, _anotador())


func _anotador() -> Dictionary:
	return {"tension": 0.0, "piezas": [], "estados": [], "veda": false, "sono": 0.0}


func _resumen(a: Dictionary) -> String:
	return (
		"tensión %.2f · piezas %s · persecución %s · veda %s · sonó %.0f s"
		% [a.tension, a.piezas, a.estados, "sí" if a.veda else "no", a.sono]
	)


## Un paso de escucha: lo pedido se anota en el día y en el tramo en curso.
func oir(indice := -1):
	var m: Dictionary = j.musica.sonando()
	var donde: Array = [dias[d.dia if indice < 0 else indice]]
	if indice < 0:
		if not tramos.has(d.fase):
			tramos[d.fase] = _anotador()
		donde.append(tramos[d.fase])
	for a: Dictionary in donde:
		a.tension = maxf(a.tension, m.tension)
		for pieza in [m.pieza_pedida, m.pieza]:
			if pieza != "" and not pieza in a.piezas:
				a.piezas.append(pieza)
		if m.estado != "" and not m.estado in a.estados:
			a.estados.append(m.estado)
		a.veda = a.veda or m.vedada
		if not m.capas.is_empty() or m.pieza != "":
			a.sono += PASO
	# Con veda o con el silencio del campo no suena nada.
	_callada = _callada + PASO if m.vedada or m.silencio else 0.0
	if _callada > CORTE:
		ver(
			m.capas.is_empty() and m.pieza == "",
			"suena %s %s con veda o silencio en %s / %s" % [m.capas.keys(), m.pieza, d.fase, d.paso]
		)
