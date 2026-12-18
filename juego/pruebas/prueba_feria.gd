extends "res://pruebas/prueba_desvio.gd"


func probar():
	await escena()
	empezar(false)
	d.ir("pueblo", "elvira", true)
	var f = d.feria
	f.set_process(false)
	j.nico.position = Vector3(50., 0., 91.)
	for k in 300:
		f._process(DT)
	ver(f.chata.position.z > 95., "frena antes de Nico")
	j.nico.position = Vector3(46., 0., 73.)
	for k in 330:
		f._process(DT)
	ver(f.parada == 1 and f.espera > 0. and f.zona.collision_layer == 2, "primera parada")
	usar("feriante")
	resp(1)
	resp()
	ver(d.leer().datos.get("feriante", -1) == 1 and d.paso == "elvira", "charla sin perder el encargo")
	for k in 690:
		f._process(DT)
	ver(f.parada == 2 and f.espera > 0. and d.datos.get("feria_oida", false), "parada del kiosco")
	d.ir("comprobar", "revisar", true)
	j.nico.position = Vector3(50, 0, 31)
	f._process(DT)
	ver(
		not f.chata.visible and f.chata.get_node("Casco").collision_layer == 0 and d.datos.has("eco_feria"),
		"eco nocturno y calzada libre"
	)
	print("Verdulero · ", fallos, " fallos")
	await j.apagar_audio_de_prueba()
	quit(int(fallos > 0))
