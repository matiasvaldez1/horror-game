extends SceneTree
## Los puntos invisibles (conciencia.gd): las 64 combinaciones de enfrentar o evadir. HUIR y ENTREGARSE
## están siempre; las tachadas de la confesión dan lo que dice la tabla del guion (7 dejan sólo «…», 35
## abren «No la dejé irse.» y 22 abren además «La maté yo.»); «Perdoname» nunca se habilita; cada valor de
## evasión pesa lo mismo; una decisión cuenta una sola vez y vencer() aplica la omisión a las seis.
const Conciencia = preload("res://conciencia.gd")
var fallos := 0


## Lo que la conciencia necesita de un director: los datos de la partida.
class Director:
	extends RefCounted
	var datos := {}
	var h = null
	var guardadas := 0

	func guardar():
		guardadas += 1


func _initialize():
	call_deferred("ejecutar")


func ver(ok: bool, texto: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ  ", texto)


func nueva() -> Conciencia:
	var c := Conciencia.new()
	c.montar(Director.new())
	return c


func habilitadas(c: Conciencia) -> Array:
	var lista := []
	for fila in c.opciones_confesion():
		if fila[2]:
			lista.append(fila[0])
	return lista


func ejecutar():
	var tabla: Array = Conciencia.DECISIONES
	ver(tabla.size() == 6, "son seis decisiones")
	for f in tabla:
		ver(f[4] in f[3] and not f[4] in f[2], "la omisión de %s es evadir" % f[0])
		ver(f[2].size() == 1, "%s se enfrenta de una sola manera" % f[0])
	# 1. Las 64 combinaciones de enfrentar o evadir, con el primer valor de evasión de cada una.
	var cuenta := {"callar": 0, "irse": 0, "mate": 0}
	for combinacion in 64:
		var c := nueva()
		var enfrenta := 0
		for i in tabla.size():
			var mira: bool = combinacion & (1 << i) != 0
			enfrenta += int(mira)
			c.decidir(tabla[i][0], tabla[i][2][0] if mira else tabla[i][3][0])
		ver(c.enfrenta() == enfrenta, "enfrenta() cuenta %d en la combinación %d" % [enfrenta, combinacion])
		var puede := habilitadas(c)
		var espera := ["callar"]
		if enfrenta >= 2:
			espera = ["irse", "callar"]
		if enfrenta >= 4:
			espera = ["mate", "irse", "callar"]
		ver(puede == espera, "con %d puntos puede decir %s y da %s" % [enfrenta, espera, puede])
		ver(not c.puede_decir("perdon"), "«Perdoname» no se habilita nunca (%d)" % combinacion)
		cuenta["mate" if enfrenta >= 4 else ("irse" if enfrenta >= 2 else "callar")] += 1
		var final := c.opciones_final()
		ver(final.size() == 3 and final[0][0] == "entrega" and final[2][0] == "huida", "las tres salidas del tajamar")
		ver(final[0][2] and final[2][2], "ENTREGARSE y HUIR están siempre (%d)" % combinacion)
		ver(final[1][0] == "negar" and final[1][2], "negar está hasta que se usa")
		c.d.datos.sab_nego = true
		ver(not c.opciones_final()[1][2], "negar se gasta")
		ver(c.opciones_final()[0][2] and c.opciones_final()[2][2], "y las otras dos siguen")
	ver(cuenta == {"callar": 7, "irse": 35, "mate": 22}, "7 / 35 / 22 y da %s" % cuenta)
	# 2. Todos los valores: evadir pesa lo mismo se evada como se evada.
	var combinaciones := 1
	for f in tabla:
		combinaciones *= f[2].size() + f[3].size()
	for n in combinaciones:
		var c := nueva()
		var resto := n
		var enfrenta := 0
		for f in tabla:
			var valores: Array = f[2] + f[3]
			var valor: String = valores[resto % valores.size()]
			resto /= valores.size()
			enfrenta += int(valor in f[2])
			ver(c.decidir(f[0], valor), "%s admite %s" % [f[0], valor])
		ver(c.enfrenta() == enfrenta, "combinación completa %d" % n)
	# 3. Una decisión cuenta una sola vez.
	var una := nueva()
	ver(una.decision("madre") == "", "sin decidir no hay valor")
	ver(una.decidir("madre", "medias") and una.enfrenta() == 1, "la primera vale")
	ver(not una.decidir("madre", "ignoro") and una.decision("madre") == "medias", "la segunda no cambia nada")
	ver(una.enfrenta() == 1, "ni suma dos veces")
	# 4. vencer() aplica la omisión a lo que quedó sin decidir, día por día, y no pisa lo decidido.
	var c := nueva()
	c.decidir("tapar", "miro")
	for dia in 5:
		c.vencer(dia)
	for f in tabla:
		ver(c.decision(f[0]) == ("miro" if f[0] == "tapar" else f[4]), "omisión de %s" % f[0])
	ver(c.enfrenta() == 1, "ningún punto se gana sin hacer nada")
	var solo_martes := nueva()
	solo_martes.vencer(0)
	ver(solo_martes.d.datos.decisiones.keys() == ["madre"], "vencer(0) sólo vence lo del martes")
	print("CONCIENCIA | combinaciones=64 valores=", combinaciones, " reparto=", cuenta, " errores=", fallos)
	quit(1 if fallos else 0)
