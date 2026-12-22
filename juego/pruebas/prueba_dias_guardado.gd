extends "res://pruebas/arnes_dias.gd"
## El guardado de «Ahora no» (dias.gd): archivo .dias, sección «campana», versión 3. Una partida vieja de
## El Desvío (.desvio, versión 2) no habilita Continuar y sigue en el disco. Guardar y retomar en cada
## cambio de día y a mitad de un tramo de cada día; retomar dentro de una arena del sábado vuelve a su
## entrada; y guardar, retomar y saltar al mismo punto dan el mismo volcado de lo que cuenta la historia.
## Un final borra la partida.
const PERFIL := "mixto"
var perfil: Dictionary = DiasDev.PERFILES[PERFIL]


func volcado() -> Dictionary:
	return d.volcado()


## Lo que difiere entre dos volcados, como texto. "" si son iguales.
func diferencia(a: Dictionary, b: Dictionary) -> String:
	var lineas := PackedStringArray()
	for k in a:
		if not b.has(k) or var_to_str(a[k]) != var_to_str(b[k]):
			lineas.append("%s: %s / %s" % [k, a[k], b.get(k, "—")])
	for k in b:
		if not a.has(k):
			lineas.append("%s: — / %s" % [k, b[k]])
	return "  ".join(lineas)


## Cierra el juego, lo vuelve a abrir y retoma la partida guardada, como quien vuelve otro día.
func retomar():
	await escena()
	ver(d.guardada(), "hay partida para continuar")
	await campana(j, true)
	soltar_pantallas()


func probar():
	await escena()
	# 1. Una partida de El Desvío en el disco: no es de esta campaña.
	var vieja: String = str(h.partida) + ".desvio"
	var centinela := ConfigFile.new()
	centinela.set_value(
		"ruta", "partida", {"version": 2, "fase": "turno", "paso": "limpiar", "datos": {}, "tareas": {}}
	)
	centinela.save(vieja)
	var huella := FileAccess.get_file_as_string(vieja)
	ver(not d.guardada() and d.leer() == null, "una partida de El Desvío no habilita Continuar")
	ver(d.archivo() == str(h.partida) + ".dias" and d.archivo() != vieja, "el guardado nuevo va a otro archivo")
	# 2. Empezar guarda el martes.
	await campana(j)
	ver(d.activo and d.fase == Tramos.primero(0) and d.dia == 0, "la campaña arranca el martes")
	ver(d.guardada(), "empezar deja un punto de control")
	var cfg := ConfigFile.new()
	ver(cfg.load(d.archivo()) == OK and cfg.has_section_key("campana", "partida"), "sección campana")
	var guardado: Dictionary = cfg.get_value("campana", "partida", {})
	ver(guardado.get("version") == 3 and guardado.get("fase") == d.fase, "versión 3 con el tramo")
	for campo in [
		"paso", "dia", "datos", "tareas", "paseo", "bici", "rumbo", "servicio", "frente", "corriente", "posicion"
	]:
		ver(guardado.has(campo), "el guardado lleva " + campo)
	ver(FileAccess.get_file_as_string(vieja) == huella, "la partida vieja sigue igual en el disco")
	ver(not FileAccess.file_exists(d.archivo() + ".tmp"), "la escritura es atómica: no queda el temporal")
	# 3. A mitad de un tramo y en cada cambio de día: guardar, retomar y saltar dan lo mismo.
	for dia in 5:
		# A mitad de un tramo del día: el segundo paso de un tramo con más de un paso.
		var medio: String = Tramos.primero(dia) if dia == 0 else Tramos.siguiente(Tramos.primero(dia))
		ver(
			await jugar_hasta(func(): return d.fase == medio and d.paso != d._dia.primero(medio), perfil),
			"llega a " + medio
		)
		var antes := volcado()
		var hora: String = j.hud.reloj.text
		await retomar()
		ver(
			d.fase == antes.fase and d.paso == antes.paso and d.dia == dia,
			"retoma en %s / %s" % [antes.fase, antes.paso]
		)
		ver(
			diferencia(antes, volcado()) == "",
			"mismo volcado al retomar en %s: %s" % [medio, diferencia(antes, volcado())]
		)
		ver(j.hud.reloj.text == hora, "la hora vuelve a ser %s y es %s" % [hora, j.hud.reloj.text])
		ver(j.ui.modo == "" and d.meta() != "", "control de Nico y objetivo al retomar")
		if dia == 4:
			break
		# El cambio de día.
		ver(await jugar_hasta(func(): return d.dia == dia + 1, perfil), "cierra el " + Tramos.DIAS[dia])
		soltar_pantallas()
		var primero: String = Tramos.primero(dia + 1)
		ver(
			d.fase == primero and d.paso == d._dia.primero(primero), "abre el %s en %s" % [Tramos.DIAS[dia + 1], d.fase]
		)
		for f in d.conciencia.DECISIONES:
			if f[1] <= dia:
				ver(d.decision(f[0]) == perfil[f[0]], "%s quedó en %s" % [f[0], d.decision(f[0])])
		ver(j.corriente.estado == "red", "el día empieza con la red")
		var jugado := volcado()
		await retomar()
		ver(diferencia(jugado, volcado()) == "", "mismo volcado al retomar el día: " + diferencia(jugado, volcado()))
		var retomado := volcado()
		saltar(DiasDev.fila(primero), PERFIL)
		ver(diferencia(retomado, volcado()) == "", "mismo volcado al saltar al día: " + diferencia(retomado, volcado()))
		# El salto es un ensayo y no guarda: se vuelve a la partida para seguir jugando.
		await retomar()
	# 4. El sábado: dentro de una arena no hay punto de control; se vuelve a su entrada.
	ver(await jugar_hasta(func(): return d.fase == "sab_tajamar" and d.paso == "captura", perfil), "llega a la captura")
	ver(j.corriente.estado == "apagon", "el sábado ya es apagón")
	await retomar()
	ver(d.fase == "sab_tajamar" and d.paso == "arena", "retomar en la arena vuelve a su entrada: " + d.paso)
	ver(j.corriente.estado == "apagon", "y el apagón sigue")
	# 5. La elección espera; un final borra la partida.
	ver(await jugar_hasta(func(): return d.fase == "sab_final" and d.paso == "eleccion", perfil), "llega a la elección")
	correr(2)
	ver(j.ui.modo == "dialogo", "la elección se ofrece")
	var opciones: Array = d.conciencia.opciones_final()
	j.ui.aceptada.emit(2)
	ver(d.paso == "huida" and d.datos.sab_final == "huida", "huir es elegir: " + d.paso + str(opciones))
	ver(await jugar_hasta(func(): return d.final != "", perfil), "la partida termina")
	ver(d.final == "huida", "termina en el final elegido: " + d.final)
	ver(not d.guardada() and not FileAccess.file_exists(d.archivo()), "el final borra la partida")
	ver(FileAccess.get_file_as_string(vieja) == huella, "y la de El Desvío sigue en el disco")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(vieja))
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("DIAS GUARDADO | errores=", fallos)
	quit(1 if fallos else 0)
