extends "res://pruebas/prueba_desvio.gd"
## Indicios opcionales y decisiones de la noche, con la escena de juego.


func probar():
	await escena()
	empezar(false)
	var a = d.ambiente
	var plaza = d.vida.picadito
	j.nico.position = plaza.CENTRO
	plaza._process(DT)
	a.avanzar(DT)
	ver(a._hecho("plaza") and plaza.atencion > 0., "los dos toques interrumpen el picadito")
	plaza.atencion = 0.
	a.avanzar(DT)
	ver(plaza.atencion == 0., "no repite los dos toques")
	j.nico.position = Vector3(106, 0, 33.)
	a._silencio = 0.
	a.avanzar(DT)
	ver(a._hecho("cabina_dia"), "un ring de día junto a la cantera")
	d.ir("turno", "limpiar", true)
	j.nico.position = Vector3(1.9, 0, 7.)
	a._tiempo = 13.
	a._silencio = 0.
	a.avanzar(DT)
	ver(a._hecho("patio"), "el ruido detrás de la estación")
	d.ir("buscar", "regresar", true)
	var bici = j.paseo.bici
	j.nico.position = Vector3(114, 0, 34.)
	bici.position = Vector3(109, 0, 33.)
	bici.show()
	a.avanzar(DT)
	for i in 20:
		a.avanzar(DT)
	ver(absf(bici.rotation.z) > 1. and not bici.montado, "se cae la bici estacionada")
	ver(d.texto("bici") == Copy.t("busqueda.accion_levantar_bici"), "ofrece levantarla")
	ver(not d.accion("bici") and is_zero_approx(bici.rotation.z), "se endereza y delega el montaje")
	a.avanzar(DT)
	ver(is_zero_approx(bici.rotation.z), "no vuelve a caer")
	bici._timbre.stop()
	d.datos.ambiente.erase("caida")
	bici.position = Vector3(0, 0, -7.)
	a.avanzar(DT)
	ver(a._hecho("caida") and a.extra._lado == 0., "a pie no toca la bici que quedó en el shop")
	d.ir("decision", "presion", true)
	j.nico.position = Vector3(.8, 0, 3.2)
	ver(d.accion("monitor") and j.lectura == "monitor", "cámara lateral")
	a.avanzar(.1)
	j.cerrar()
	ver(d.accion("planilla_relevo") and d.datos.get("oculta", false), "guarda la planilla")
	await create_timer(.4).timeout
	ver(not d.elenco.asedio._hoja.visible and h.planilla.collision_layer == 0, "la planilla desaparece del mostrador")
	d.ir("decision", "presion", true)
	ver(d.elenco.asedio.escondida and not d.elenco.asedio._hoja.visible, "respeta la planilla al retomar")
	if not j.edificio.puertas.servicio.abierta:
		j.accion_puerta("servicio")
		await create_timer(.7).timeout
	j.nico.position = Vector3(-2.7, 0, -2.)
	for i in 120:
		tiempo(.5)
		if d.fase == "salida":
			break
	ver(
		d.datos.get("entro", false) and not d.datos.get("robo", true) and d.fase == "salida",
		"entra y no encuentra la planilla"
	)
	d.ir("amanecer", "firmar", true)
	ver(d.elenco.asedio._hoja.visible and h.planilla.collision_layer != 0, "restaura la planilla al amanecer")
	await j.apagar_audio_de_prueba()
	print("Terror 2.6 | fallos ", fallos)
	quit(int(fallos > 0))
