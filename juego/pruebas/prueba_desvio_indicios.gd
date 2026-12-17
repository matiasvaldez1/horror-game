extends "res://pruebas/prueba_desvio.gd"
## La señal de la banquina, el timbre y los dos golpes del otro lado del vidrio.


func probar():
	await escena()
	empezar(false)
	var a = d.ambiente
	var bici = j.paseo.bici
	ver(a._grasa.visible and a._grasa.get_parent() == bici._direccion, "la marca gira con el timbre")
	usar("sergio")
	resp(0)
	resp()
	usar("sobre_fotos")
	await j.apagar_audio_de_prueba()
	await escena()
	empezar(true)
	a = d.ambiente
	bici = j.paseo.bici
	ver(
		d.fase == "pueblo" and d.paso == "elvira" and a._chata.visible,
		"retomar antes de cruzar la puerta conserva la chata"
	)
	j.nico.position = Vector3(2.8, 0, -5.1)
	tiempo(.1)
	ver(a._hecho("llamado") and a._bocina.playing, "la chata llama cuando Nico sale con el sobre")
	a._bocina.stop()
	tiempo(.1)
	ver(not a._bocina.playing, "la bocina no se repite")
	ver(bici.subir(), "se puede subir con la pista activa")
	for i in 25:
		bici.paso(DT)
		tiempo(DT)
	ver(a._hecho("grasa"), "descubre la grasa al agarrar el manubrio")
	bici.bajar()
	d.guardar()
	await j.apagar_audio_de_prueba()
	await escena()
	empezar(true)
	a = d.ambiente
	ver(a._hecho("grasa") and not a._chata.visible, "no repite los indicios guardados")
	d.ir("amenaza", "cliente")
	ver(a._bocina.position == a.CRUCE, "se conserva la posición de la bocina del cruce")
	j.nico.position = Vector3(1.4, 0, -2.86)
	tiempo(17.85)
	var e = d.elenco
	var actor = j.gente._actores.hombre
	ver(e.estado == "al_costado" and not e.listo() and d.aviso_pendiente, "ventanilla vacía en el corte")
	ver(
		actor.area.collision_layer == 0 and actor.raiz.position.distance_to(e.PANO) < .1,
		"no se atiende por el paño lateral"
	)
	tiempo(.85)
	ver(actor.gesto == "doble_toque" and j.edificio.sin_luz, "primer golpe a oscuras")
	tiempo(.34)
	ver(actor.gesto == "doble_toque" and not j.edificio.sin_luz, "la luz vuelve con el segundo golpe")
	# Sin un paso de física entre los contactos, ambas fuentes siguen
	# pendientes y se puede comprobar en qué muestra va a arrancar cada una.
	var golpes := 0
	for voz in j.sonido._pool[j.sonido.canal_de("nudillos")]:
		if voz.global_position.is_equal_approx(e.NUDILLOS) and is_equal_approx(voz.get_playback_position(), .44):
			golpes += 1
	ver(golpes == 2, "dos contactos distintos, sin repetir el clip de tres golpes")
	tiempo(6.)
	ver(
		e.listo() and not d.aviso_pendiente and actor.area.collision_layer == 2,
		"se puede atender aunque Nico no haya mirado"
	)
	ver(actor.raiz.position.distance_to(e.SITIOS.amenaza) < .1, "llega a la ventanilla")
	a.fase("")
	ver(not a._grasa.visible, "sin pistas en exploración libre")
	await j.apagar_audio_de_prueba()
	print("Indicios | fallos ", fallos)
	quit(int(fallos > 0))
