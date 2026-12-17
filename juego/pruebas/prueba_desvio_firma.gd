extends "res://pruebas/prueba_desvio.gd"
## Firmar al filo del plazo, reanudar, atender al segundo testigo y rectificar o callar.


func probar():
	for declara in [true, false]:
		await escena()
		empezar(false)
		d.datos.patrulla = true
		d.datos.casas = true
		d.datos.familia = false
		d.datos.matrimonio = false
		d.ir("decision", "resolver", true)
		tiempo(44.5)
		usar("planilla_relevo")
		resp(3)
		ver(d.paso == "entrega_copia" and d.datos.get("firmo_beto", false), "firmar")
		tiempo(8.)
		d.guardar()
		await j.apagar_audio_de_prueba()
		await escena()
		empezar(true)
		ver(d.paso == "entrega_copia" and d.impaciencia >= 34., "retomar con margen ya consumido")
		tiempo(3.)
		usar("ventana")
		resp()
		ver(d.paso == "respiro", "no saltear el segundo peligro")
		tiempo(7.)
		ver(d.penumbra, "corte en el depósito")
		j.nico.position = Vector3(7.32, 0, 2.)
		usar("servicio")
		if declara:
			await j.apagar_audio_de_prueba()
			await escena()
			empezar(true)
			ver(d.segundos >= 6.9 and d.penumbra and d.cerrojo, "reanudar durante el corte")
		tiempo(6.)
		ver(d.cerrojo and not d.penumbra, "pasador y vuelta de la luz")
		usar("fijo")
		resp()
		ver(d.datos.get("voz_atras", false), "aviso del segundo hombre")
		tiempo(40.)
		d.seguir()
		usar("fijo")
		resp()
		tiempo(7.)
		usar("ventana")
		resp(0 if declara else 1)
		resp()
		usar("planilla_relevo")
		ver(
			d.final == Copy.t("final_copia.titulo" if declara else "final_auto.titulo"),
			"la declaración cambia el desenlace"
		)
		j.ui.instantaneo = false
		for i in 6:
			if j.plano_final.activo:
				break
			d.seguir()
		ver(j.plano_final.activo, "plano desde el micro")
		j.plano_final._process(4.)
		ver(j.plano_final.rodando, "cámara en marcha")
		if declara:
			j.plano_final.saltar()
		else:
			j.plano_final._process(4.)
			ver(j.plano_final.micro != null and j.plano_final.retiro == null, "corte al micro")
		j.plano_final._process(10.)
		ver(j.ui.modo == "final" and not j.plano_final.activo, "fin del viaje")
		await j.apagar_audio_de_prueba()
		if fallos:
			break
	print("FIRMA | fallos ", fallos)
	quit(int(fallos > 0))
