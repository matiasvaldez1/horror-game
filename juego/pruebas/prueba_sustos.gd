extends "res://pruebas/arnes_dias.gd"
## Las dos capas de sustos y su registro (sustos.gd, culpa.gd, acecho.gd). Todos son de guion: los dispara
## cada día en su paso, y acá se comprueba lo que tienen que cumplir entre todos.
## - Cada susto es de una sola capa, su tramo existe y se anota una vez por partida, con su capa.
## - Desde el miércoles cada día tiene un susto real con rastro; la culpa tiene los suyos el miércoles, el
##   viernes y el sábado (el del jueves es el borrador del Nokio, que no es de culpa.gd).
## - Las dos capas nunca se mezclan en el mismo minuto de juego: se comprueba sobre el registro de un
##   recorrido de la campaña entera, con las acciones obligatorias y una mirada al teléfono el jueves.
const Culpa = preload("res://culpa.gd")
const Acecho = preload("res://acecho.gd")
const Sobresaltos = preload("res://desvio_sobresaltos.gd")
const CLARO := Vector3(-6.0, 0, 44.0)


## Los pares de sustos de capas distintas (real y culpa) anotados en el mismo minuto del mismo día.
## «registro» es datos.sustos: {id: [día, minutos, capa]}.
func mezclas(registro: Dictionary) -> Array:
	var pares := []
	var ids: Array = registro.keys()
	for i in ids.size():
		for k in range(i + 1, ids.size()):
			var a: Array = registro[ids[i]]
			var b: Array = registro[ids[k]]
			if a[2] == b[2] or "mundo" in [a[2], b[2]]:
				continue
			if a[0] == b[0] and a[1] == b[1]:
				pares.append([ids[i], ids[k]])
	return pares


func probar():
	await escena()
	await campana(j, false, true)
	aquietar(j, ["elenco", "vidrio", "vida", "luz"])
	var s = j.sustos
	# 1. El contrato de las dos tablas.
	for id in Culpa.EVENTOS:
		ver(not Acecho.EVENTOS.has(id), "%s es de una sola capa" % id)
		ver(Tramos.existe(Culpa.EVENTOS[id][0]), "tramo de " + id)
	var reales := {}
	var culpas := {}
	for id in Acecho.EVENTOS:
		reales[Tramos.dia(Acecho.EVENTOS[id][0])] = true
	for id in Culpa.EVENTOS:
		culpas[Tramos.dia(Culpa.EVENTOS[id][0])] = true
	for dia in [1, 2, 3, 4]:
		ver(reales.has(dia), "el %s tiene un susto real" % Tramos.DIAS[dia])
	ver(reales.has(0), "el martes, sólo la voz por teléfono")
	ver(not culpas.has(0), "el martes no hay culpa: nada raro")
	for dia in [1, 3, 4]:
		ver(culpas.has(dia), "el %s tiene su aparición" % Tramos.DIAS[dia])
	var con_cosa := 0
	for id in Acecho.EVENTOS:
		if Acecho.EVENTOS[id][1] == "objeto":
			con_cosa += 1
	ver(con_cosa >= 6, "la mayoría de lo real deja una cosa: %d" % con_cosa)
	# 2. El registro: uno por partida, con su capa, el día y la hora.
	ver(s.CAPAS == ["real", "culpa", "mundo"], "las tres capas")
	ver(not s.hecho("volante"), "al empezar no pasó nada")
	d.ir("vie_fotos", true)
	j.acecho.dejar("volante")
	ver(s.hecho("volante"), "lo que deja el acecho queda anotado")
	var anotado: Array = d.datos.sustos.volante
	ver(anotado[0] == 3 and anotado[2] == "real", "el viernes, como real: " + str(anotado))
	ver(anotado[1] == int(h.minutos), "con la hora del reloj")
	h.minutos += 7
	j.acecho.dejar("volante")
	s.anotar("volante", "culpa")
	ver(d.datos.sustos.volante == anotado, "uno por partida: no se pisa ni cambia de capa")
	# 3. La culpa se anota como culpa, y un minuto después.
	for id in j.gente._actores:
		j.gente.ocultar(id)
	j.nico.position = Vector3(-3, 0, 1)
	ver(
		j.culpa.aparecer("surtidor_empapada", Vector3(3, 0, -9.6), Vector3(3, 0, -10.7), "empapada"),
		"ella, junto al surtidor"
	)
	ver(s.hecho("surtidor_empapada") and d.datos.sustos.surtidor_empapada[2] == "culpa", "anotada como culpa")
	ver(mezclas(d.datos.sustos).is_empty(), "el volante y ella, en minutos distintos")
	j.culpa.reponer({})
	# 4. La regla misma: en el mismo minuto se detecta; un tubo que parpadea (mundo) no cuenta.
	var prueba := {"a": [1, 1300, "real"], "b": [1, 1300, "culpa"], "c": [1, 1300, "mundo"], "e": [2, 1300, "culpa"]}
	ver(mezclas(prueba) == [["a", "b"]], "dos capas en el mismo minuto se detectan: " + str(mezclas(prueba)))
	prueba.b[1] = 1301
	ver(mezclas(prueba).is_empty(), "un minuto después ya no es mezcla")
	# 5. La misión del perro: la figura y los pasos, las dos en el tramo, nunca en el mismo minuto.
	d.datos.sustos = {}
	d.ir("mie_perro", true)
	for id in j.gente._actores:
		j.gente.ocultar(id)
	j.nico.position = CLARO + Vector3(12, 0, 0)
	ver(j.culpa.aparecer("entre_arboles", CLARO, CLARO + Vector3(2, 0, 2)), "la figura")
	j.culpa.reponer({})
	j.acecho.dejar("pasos_atras")
	ver(mezclas(d.datos.sustos) == [["entre_arboles", "pasos_atras"]], "pegados, el registro los delata")
	d.datos.sustos = {}
	j.culpa.aparecer("entre_arboles", CLARO, CLARO + Vector3(2, 0, 2))
	j.culpa.reponer({})
	# Entre 60 y 90 segundos después: con el reloj del día son dos minutos de juego.
	h.minutos += 2
	j.acecho.dejar("pasos_atras")
	ver(d.datos.sustos.has("entre_arboles") and d.datos.sustos.has("pasos_atras"), "están los dos en el registro")
	ver(mezclas(d.datos.sustos).is_empty(), "separados por más de un minuto, no se mezclan")
	# 6. Los sobresaltos sueltos no son de ninguna capa: no entran al registro de sustos.
	var sueltos = Sobresaltos.new()
	ver(sueltos.hechos(j).cuantos == 0 and not d.datos.sustos.has("tirador"), "los sobresaltos llevan su cuenta aparte")
	ver(
		not j.inquietud.has_method("_planificar") and j.inquietud.has_method("pedir"),
		"la inquietud no planifica: se le pide"
	)
	d.detener()
	# 7. Un recorrido de cada día sobre lo que haya: las dos capas, nunca en el mismo minuto.
	await recorrido()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("SUSTOS | errores=", fallos)
	quit(1 if fallos else 0)


func recorrido():
	await escena()
	await d.empezar(false, true)
	var t := 0.0
	var saco := false
	while t < 14000.0 and d.final == "" and not (d.fase == "sab_final" and d.paso == "eleccion"):
		atender_primer_turno()
		j.tick(PASO)
		t += PASO
		# Lo único que hace este jugador después del martes: sacar el teléfono a oscuras, el jueves. El
		# borrador que se escribe solo es la culpa de ese día y no aparece si nadie mira el aparato.
		if not saco and d.fase == "jue_corte" and d.paso == "borrador" and j.ui.modo == "" and j.lectura == "":
			if d.tiempo_paso > 6.0:
				saco = true
				tecla(KEY_C)
				for n in 80:
					j.celular._process(PASO)
					j.tick(PASO)
				if j.lectura != "":
					j.cerrar()
	ver(d.fase == "sab_final", "el recorrido llega al sábado: " + d.fase)
	var registro: Dictionary = d.datos.get("sustos", {})
	var cruces := mezclas(registro)
	ver(cruces.is_empty(), "dos capas en el mismo minuto del recorrido: " + str(cruces))
	var por_dia := {}
	for id in registro:
		var fila: Array = registro[id]
		if fila[2] != "mundo":
			por_dia[[fila[0], fila[2]]] = true
	var faltan := []
	for dia in [1, 2, 3, 4]:
		for capa in ["real", "culpa"]:
			if not por_dia.has([dia, capa]):
				faltan.append("%s/%s" % [Tramos.DIAS[dia], capa])
	ver(faltan.is_empty(), "cada día, desde el miércoles, con su susto real y el de culpa: faltan " + ", ".join(faltan))
	d.detener()
