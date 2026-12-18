extends SceneTree
## La tabla de tramos de «Ahora no» (tramos.gd): 24 filas con todas sus columnas, ids únicos con el
## prefijo de su día, horas que no retroceden dentro de un día, ningún día cruza la medianoche y las
## ayudas estáticas responden por cada fila. No arma el mundo: es la red contra un id mal escrito.
const Tramos = preload("res://tramos.gd")
const PREFIJOS := ["mar_", "mie_", "jue_", "vie_", "sab_"]
const LUCES := ["tarde", "atardecer", "tormenta", "noche", "noche_cerrada", "niebla", "corte", "apagon"]
const SONIDOS := ["calmo", "inquieto", "tenso"]
const CAJAS := ["sergio", "nico", "nadie"]
## El último minuto que puede marcar el reloj de un día.
const TOPE := 23 * 60 + 50
var fallos := 0


func _initialize():
	call_deferred("ejecutar")


func ver(ok: bool, texto: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ  ", texto)


func ejecutar():
	var tabla: Array = Tramos.TRAMOS
	ver(tabla.size() == 24, "son 24 tramos y hay %d" % tabla.size())
	ver(Tramos.COLUMNAS.size() == 9, "nueve columnas")
	ver(Tramos.DIAS.size() == 5 and Tramos.FECHAS.size() == 5, "cinco días con su fecha")
	var vistos := {}
	var por_dia := [0, 0, 0, 0, 0]
	for i in tabla.size():
		var f: Array = tabla[i]
		ver(f.size() == Tramos.COLUMNAS.size(), "la fila %d tiene %d columnas" % [i, f.size()])
		if f.size() != Tramos.COLUMNAS.size():
			continue
		var id: String = f[0]
		ver(not vistos.has(id), "el id %s está repetido" % id)
		vistos[id] = true
		# Cada columna sale por rasgo() y coincide con la fila.
		for c in Tramos.COLUMNAS.size():
			var valor = Tramos.rasgo(id, Tramos.COLUMNAS[c])
			ver(
				typeof(valor) == typeof(f[c]) and valor == f[c], "rasgo(%s, %s) da %s" % [id, Tramos.COLUMNAS[c], valor]
			)
		ver(Tramos.existe(id) and Tramos.orden(id) == i and Tramos.fila(id) == f, "fila y orden de %s" % id)
		var d: int = f[1]
		ver(d >= 0 and d < 5, "día de %s" % id)
		if d < 0 or d >= 5:
			continue
		por_dia[d] += 1
		ver(Tramos.dia(id) == d and id.begins_with(PREFIJOS[d]), "%s lleva el prefijo de su día" % id)
		ver(f[2] is String and f[3] is String and _hora_valida(f[2]) and _hora_valida(f[3]), "horas de %s" % id)
		var entra: int = Tramos.minutos(id)
		var tope: int = Tramos.reloj(f[3])
		ver(entra == Tramos.reloj(f[2]), "minutos(%s)" % id)
		ver(tope > entra, "%s termina después de empezar" % id)
		ver(tope <= TOPE, "%s pasa de las 23:50 (%s)" % [id, f[3]])
		ver(f[4] in LUCES, "aspecto de luz de %s: %s" % [id, f[4]])
		ver(f[5] in SONIDOS, "estado sonoro de %s: %s" % [id, f[5]])
		ver(f[6] in CAJAS, "quién está en la caja en %s: %s" % [id, f[6]])
		ver(f[7] is bool and f[8] is bool, "dormido y espera de %s son sí o no" % id)
		# El orden de la tabla es el del juego: los días no se mezclan y el reloj no retrocede.
		if i > 0:
			var antes: Array = tabla[i - 1]
			ver(d >= antes[1], "%s está antes que un tramo de un día anterior" % id)
			if d == antes[1]:
				ver(entra >= Tramos.minutos(antes[0]), "la hora retrocede en %s" % id)
				ver(Tramos.reloj(antes[3]) <= entra, "el tope de %s pasa la entrada de %s" % [antes[0], id])
				ver(Tramos.siguiente(antes[0]) == id, "siguiente(%s)" % antes[0])
			else:
				ver(Tramos.siguiente(antes[0]) == "", "%s es el último de su día" % antes[0])
				ver(Tramos.ultimo(antes[1]) == antes[0] and Tramos.primero(d) == id, "primero y último del día %d" % d)
				ver(
					Tramos.absoluto(d, entra) > Tramos.absoluto(antes[1], Tramos.reloj(antes[3])),
					"el reloj absoluto avanza al pasar a %s" % id
				)
	for d in 5:
		ver(por_dia[d] > 0, "el %s tiene tramos" % Tramos.DIAS[d])
		ver(
			Tramos.dia(Tramos.primero(d)) == d and Tramos.dia(Tramos.ultimo(d)) == d, "extremos del %s" % Tramos.DIAS[d]
		)
	ver(Tramos.primero(0) == tabla[0][0] and Tramos.ultimo(4) == tabla[-1][0], "la tabla empieza el martes")
	ver(Tramos.siguiente(tabla[-1][0]) == "", "el último tramo no tiene siguiente")
	ver(Tramos.absoluto(1, 18 * 60) == 1440 + 1080, "reloj absoluto")
	# La única espera declarada es la elección del final.
	var esperas := []
	for f in tabla:
		if f[8]:
			esperas.append(f[0])
	ver(esperas == ["sab_final"], "la única espera es sab_final: " + str(esperas))
	# Un id que no existe no devuelve nada que parezca un tramo.
	ver(not Tramos.existe("turno") and Tramos.orden("turno") == -1 and Tramos.fila("turno").is_empty(), "id ajeno")
	ver(Tramos.dia("turno") == -1 and Tramos.minutos("turno") == -1 and Tramos.siguiente("turno") == "", "id ajeno")
	ver(Tramos.primero(7) == "" and Tramos.ultimo(-1) == "", "día ajeno")
	print("TRAMOS | filas=", tabla.size(), " por día=", por_dia, " errores=", fallos)
	quit(1 if fallos else 0)


func _hora_valida(hora: String) -> bool:
	var partes := hora.split(":")
	if partes.size() != 2 or hora.length() != 5 or not partes[0].is_valid_int() or not partes[1].is_valid_int():
		return false
	return int(partes[0]) >= 0 and int(partes[0]) < 24 and int(partes[1]) >= 0 and int(partes[1]) < 60
