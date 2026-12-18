extends SceneTree
## La tabla de tramos de «Ahora no» (tramos.gd): 24 filas con todas sus columnas, ids únicos con el
## prefijo de su día, horas que no retroceden dentro de un día, ningún día cruza la medianoche y las
## ayudas estáticas responden por cada fila. Después arma el mundo y recorre los 24 tramos preguntándole a
## cada sistema (el director, la luz, el campo sonoro, el caserío, la vida del pueblo, la puesta del
## playón, el celular, la libreta y la pausa): es la red contra un id mal escrito o que un sistema no
## conoce. Mientras conviven los dos directores recorre también las etapas de El Desvío.
const Tramos = preload("res://tramos.gd")
const DiasDev = preload("res://medicion/dias_dev.gd")
const DesvioDev = preload("res://medicion/desvio_dev.gd")
const Luz = preload("res://desvio_luz.gd")
const Libreta = preload("res://libreta.gd")
const TEMPORALES := [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]
const PREFIJOS := ["mar_", "mie_", "jue_", "vie_", "sab_"]
const LUCES := ["tarde", "atardecer", "tormenta", "noche", "noche_cerrada", "niebla", "corte", "apagon"]
const SONIDOS := ["calmo", "inquieto", "tenso"]
const CAJAS := ["sergio", "nico", "nadie"]
## El último minuto que puede marcar el reloj de un día.
const TOPE := 23 * 60 + 50
var fallos := 0
var j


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
	# Mientras conviven los dos directores, los sistemas contestan por los ids de las dos campañas.
	var nuevos: int = await _mundo_dias()
	var viejos: int = await _mundo_desvio()
	print(
		"TRAMOS | filas=",
		tabla.size(),
		" por día=",
		por_dia,
		" tramos=",
		nuevos,
		" heredados=",
		viejos,
		" errores=",
		fallos
	)
	quit(1 if fallos else 0)


## Carga la estación con una de las dos campañas y la deja lista para saltar de tramo en tramo.
func _cargar(campana: String):
	set_meta(&"tn_campana", campana)
	for k in TEMPORALES:
		set_meta(k, "user://tramos_%d_%s.tmp" % [OS.get_process_id(), k])
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	while j.carga:
		await process_frame
	j.prueba = true
	j.ui.instantaneo = true
	j.poner_pausa(false)
	j.historia.ritmo = ""
	await j.desvio.empezar(false, true)
	j.desvio.seguir()


## «Ahora no»: recorre los 24 tramos preguntándole a cada sistema. Falla si alguno no reconoce el id (un
## id desconocido deja además un error de Godot en el registro: nada falla en silencio).
func _mundo_dias() -> int:
	await _cargar("dias")
	var d = j.desvio
	var h = j.historia
	ver(d.get_script().resource_path == "res://dias.gd", "la campaña nueva corre con dias.gd")
	var en_dias := {}
	for n in d._dias.size():
		for id in d._dias[n].pasos():
			ver(not en_dias.has(id) and Tramos.dia(id) == n, "%s es de un solo día, el suyo" % id)
			en_dias[id] = d._dias[n].pasos()[id].size()
	var recorridos := 0
	for f in Tramos.TRAMOS:
		var id: String = f[0]
		ver(en_dias.get(id, 0) > 0, "%s tiene pasos en su día" % id)
		ver(DiasDev.fila(id) >= 0, "%s tiene fila en el panel" % id)
		ver(Luz.ASPECTOS.has(f[4]) and Luz.NOCHE.has(f[4]), "la luz conoce el aspecto %s" % f[4])
		if not en_dias.has(id):
			continue
		d.ir(id, true)
		for n in 10:
			j.tick(.1)
		recorridos += 1
		# El director.
		ver(d.fase == id and h.etapa == id and d.dia == f[1], "el director entra a %s" % id)
		ver(d.tramo() == f and d.fecha() == Tramos.FECHAS[f[1]] and d.nombre_dia() != "", "día y fecha en %s" % id)
		ver(j.hud.reloj.text == f[2], "la hora de %s: %s" % [id, j.hud.reloj.text])
		ver(d.ahora() == Tramos.absoluto(f[1], Tramos.minutos(id)), "el reloj absoluto en %s" % id)
		ver(d.de_noche() == (not f[4] in ["tarde", "atardecer"]), "de noche en %s" % id)
		ver(d.meta() != "" and d.paso == d._dias[f[1]].primero(id), "objetivo y primer paso de %s" % id)
		# La luz, el campo sonoro, el caserío, la vida del pueblo y la puesta del playón.
		ver(d.luz.etapa == id and d.luz._valores == Luz.ASPECTOS[f[4]], "la luz de %s es %s" % [id, f[4]])
		ver(j.sonido.campo.estado(j) == f[5], "el campo sonoro de %s: %s" % [id, j.sonido.campo.estado(j)])
		var caserio = j.afueras.caserio
		ver(caserio._etapa() == id and caserio._dormido(caserio._etapa()) == f[7], "el caserío en %s" % id)
		ver(d.vida.visible and d.vida.rutinas.fase_actual == id, "la vida del pueblo en %s" % id)
		ver(d.vida.rutinas.lugar in ["", "plaza", "garita", "club"], "la agenda en %s" % id)
		ver(d.elenco.etapa == id, "la puesta del playón en %s" % id)
		var sergio: bool = j.gente._actores.sergio.raiz.visible
		ver(sergio == (f[6] == "sergio"), "Sergio en la caja en %s (%s)" % [id, f[6]])
		ver(h.sin_aviso() == (f[6] == "nadie"), "avisos de la caja en %s" % id)
		# El celular, la libreta y la pausa.
		ver(j.celular.senal() >= 0 and j.celular.senal() <= 4, "la señal en %s" % id)
		ver(j.celular.bateria() > 0.0 and j.celular.bateria() <= 1.0, "la batería en %s" % id)
		ver(j.celular.mensajes() is Array and Libreta.apuntes(d) is Array, "mensajes y apuntes en %s" % id)
		j.hud.fondo_de_pausa()
		var sello := false
		for l in j.hud.find_children("*", "Label", true, false):
			if l.text.begins_with(Tramos.FECHAS[f[1]]):
				sello = true
		ver(sello, "la pausa lleva la fecha del %s" % Tramos.DIAS[f[1]])
		d.ronda()
		ver(j.lectura == "ronda", "la hoja de pendientes en %s" % id)
		j.cerrar()
		d.diario()
		ver(j.lectura == "diario", "la hoja personal en %s" % id)
		j.cerrar()
	d.detener()
	await j.apagar_audio_de_prueba()
	_borrar()
	return recorridos


## El Desvío: los mismos sistemas siguen contestando por sus ids mientras el director viejo no se borra.
func _mundo_desvio() -> int:
	await _cargar("desvio")
	var d = j.desvio
	ver(d.get_script().resource_path == "res://desvio.gd", "la campaña vieja corre con desvio.gd")
	var recorridos := 0
	for i in DesvioDev.ESCENAS.size():
		var fila: Array = DesvioDev.ESCENAS[i]
		DesvioDev.iniciar(j, i, true, false)
		for n in 10:
			j.tick(.1)
		if j.ui.modo == "corte":
			d.seguir()
		recorridos += 1
		ver(d.fase == fila[0], "el director viejo entra a %s" % fila[0])
		ver(d.luz.etapa == fila[0] and d.luz._valores == Luz.HORAS[fila[0]], "la luz de %s" % fila[0])
		ver(j.sonido.campo.estado(j) in SONIDOS, "el campo sonoro de %s" % fila[0])
		ver(d.elenco.etapa == fila[0], "la puesta del playón en %s" % fila[0])
		ver(j.celular.mensajes().size() >= 2 and Libreta.apuntes(d).size() >= 1, "mensajes y apuntes en %s" % fila[0])
		ver(d.meta() != "", "objetivo en %s" % fila[0])
	d.detener()
	await j.apagar_audio_de_prueba()
	_borrar()
	return recorridos


func _borrar():
	for k in TEMPORALES:
		var ruta: String = get_meta(k)
		for sufijo in ["", ".tmp", ".desvio", ".desvio.tmp", ".dias", ".dias.tmp"]:
			if FileAccess.file_exists(ruta + sufijo):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta + sufijo))


func _hora_valida(hora: String) -> bool:
	var partes := hora.split(":")
	if partes.size() != 2 or hora.length() != 5 or not partes[0].is_valid_int() or not partes[1].is_valid_int():
		return false
	return int(partes[0]) >= 0 and int(partes[0]) < 24 and int(partes[1]) >= 0 and int(partes[1]) < 60
