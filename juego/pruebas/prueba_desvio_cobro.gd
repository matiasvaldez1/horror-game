extends "res://pruebas/arnes.gd"
## La incidencia de cobro (desvio_cobro.gd): la pide el día, una sola por partida. El billete de cincuenta
## o la impresora atascada interrumpen el cobro con una pregunta; la respuesta equivocada deja corregir, la
## buena la resuelve, y queda guardada para que recargar no cambie lo que pasó.
const INCIDENCIAS := {"vuelto": "d/vuelto", "rollo": "d/rollo"}


func probar():
	for cual in INCIDENCIAS:
		await escena()
		j.gente.set_process(false)
		await campana(j)
		momento(j, "atardecer")
		var cobro = d.cobro
		ver(not cobro.intervenir(d, "otra") and not d.datos.has("incidencia"), "una incidencia que no existe no pasa")
		ver(cobro.intervenir(d, cual), "interrumpe el cobro: " + cual)
		ver(j.ui.modo == "dialogo" and h.pendiente == INCIDENCIAS[cual], "pregunta lo suyo")
		ver(d.leer().datos.get("incidencia", "") == cual, "queda guardada antes de preguntar")
		resp(1)
		ver(j.ui.modo == "dialogo" and j.ui.opciones.size() == 1, "la respuesta equivocada se puede corregir")
		ver(not d.datos.has("cobro_resuelto"), "todavía sin resolver")
		resp(0)
		ver(d.datos.get("cobro_resuelto", "") == cual, "resuelta")
		if j.ui.modo == "dialogo":
			resp(0)
		var otra: String = "rollo" if cual == "vuelto" else "vuelto"
		ver(not cobro.intervenir(d, otra) and not cobro.intervenir(d, cual), "una sola incidencia por partida")
		d.detener()
		await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("COBRO | fallos ", fallos)
	quit(int(fallos > 0))
