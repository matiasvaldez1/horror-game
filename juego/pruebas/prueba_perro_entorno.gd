extends SceneTree
## Reacciones ambientales sin cambiar el comportamiento narrativo de Chiquito, y lo que hace en «Ahora no»
## afuera del playón: seguir el rastro, escarbar, ir del collar, correr junto, pegarse a la mochila y
## quedar atado enfrente, sin atravesar el alambrado.
const Arnes = preload("res://pruebas/arnes.gd")
const Fondo = preload("res://fondo.gd")
const DT := 1.0 / 30.0
var fallos := 0


func _initialize():
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://perro_entorno_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("probar")


func ver(bien: bool, detalle: String):
	if not bien:
		fallos += 1
		printerr("FALLÓ ", detalle)


func probar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	var j = current_scene
	while j.carga:
		await process_frame
	j.historia.jugar()
	j.poner_pausa(false)
	var p = j.perro
	p.modo("libre")
	p.oidas.clear()
	j.nico.position = p.raiz.position + Vector3.RIGHT * 2.
	j.lectura = "ronda"
	j.clima.truenos += 1
	p._entorno(.1)
	j.lectura = ""
	p._entorno(.1)
	ver(p._sobresalto == 0. and p.oidas.is_empty(), "un trueno durante la lectura no se arrastra")
	var estado: String = p.estado
	j.clima.truenos += 1
	p._entorno(.1)
	ver(p._sobresalto > 0. and p.estado == estado and p.oidas.count("gemido") == 1, "se encoge sin cambiar de estado")
	p._tiempo += 8.
	j.clima.truenos += 1
	p._entorno(8.)
	ver(p._sobresalto == 0. and p.oidas.count("gemido") == 1, "sin coro en truenos consecutivos")
	p._tiempo += 120.
	j.desvio.activo = true
	j.desvio.fase = Arnes.tramo("climax")
	j.clima.truenos += 1
	p._entorno(.1)
	ver(p._sobresalto == 0., "no interrumpir el momento más tenso")
	j.nico.position = Vector3(50., 0., 23.)
	j.nico.velocity = Vector3.BACK * 5.
	j.paseo.bici.montado = true
	p._entorno(.1)
	ver(p.oidas.count("vecino") == 0, "sin otro ladrido en el clímax")
	j.desvio.fase = Arnes.tramo("dia")
	for i in 2:
		j.nico.position.z = 1.
		p._entorno(.1)
		j.nico.position.z = 23.
		p._entorno(.1)
		p._tiempo += 7.
	ver(p.oidas.count("vecino") == 1, "una sola vez al pasar y volver")
	p._tiempo += 120.
	p._entorno(.1)
	ver(p.oidas.count("vecino") == 1, "no vuelve a ladrar si sigo ahí")
	j.paseo.bici.montado = false
	j.desvio.activo = false
	await pelota_al_inicio(j)
	await en_el_fondo(j)
	print("Perro y entorno · %d fallos" % fallos)
	await j.apagar_audio_de_prueba()
	quit(fallos)


## En la mañana de la historia, antes de hablar con Sergio. La exploración libre
## no activa el director del episodio y por sí sola no detecta este bloqueo.
func pelota_al_inicio(j):
	j.ui.instantaneo = true
	await Arnes.campana(j)
	var p = j.perro
	var o = j.objetos
	ver(Arnes.en_momento(j, Arnes.PRIMERO) and not p._hay_visita(), "playón libre al empezar")
	j.nico.position = p.CUCHA + Vector3(.4, .02, 1.4)
	j.nico.rotation.y = PI
	j.nico.cam.rotation.x = -.1
	for i in 10:
		await physics_frame
	o.agarrar(p.pelota)
	for i in 30:
		await physics_frame
	ver(p.estado == "espera_tiro", "espera la pelota al inicio, estado " + p.estado)
	var antes: int = p.ciclos
	o.carga = .30
	o.tirar()
	for i in 6:
		await physics_frame
	ver(p.estado == "perseguir", "sale a buscarla al inicio, estado " + p.estado)
	if p.estado == "perseguir":
		for i in 1200:
			if p.ciclos > antes:
				break
			await physics_frame
		ver(
			p.ciclos > antes and p.pelota.global_position.distance_to(j.nico.position) < 1.8,
			"devuelve la pelota antes de hablar con Sergio, estado " + p.estado
		)
	Arnes.momento(j, "visita")
	ver(not p._hay_visita(), "sin visita, el playón sigue libre")
	j.desvio.elenco.visitar({"quien": "cliente", "auto": "rural"})
	ver(p._hay_visita(), "una visita tiene prioridad sobre la pelota")


## Mueve a Nico por una tira de puntos a `rapidez` mientras el perro simula. Llama `cada` en cada paso.
func llevar(j, puntos: Array, rapidez: float, cada: Callable):
	var p = j.perro
	for i in puntos.size():
		var meta: Vector3 = puntos[i]
		for k in 2000:
			var falta: Vector3 = meta - j.nico.position
			falta.y = 0
			if falta.length() < rapidez * DT:
				break
			j.nico.velocity = falta.normalized() * rapidez
			j.nico.position += j.nico.velocity * DT
			j.nico.rotation.y = atan2(-falta.x, -falta.z)
			p.simular(DT)
			cada.call()
	j.nico.velocity = Vector3.ZERO


func plano(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## El monte de «Ahora no»: el rastro, el claro, el collar, la corrida, la mochila y la soga.
func en_el_fondo(j):
	var p = j.perro
	var f = j.fondo
	j.desvio.elenco.estado = ""
	p.devolver()
	f.tranquera(true)
	f.paso_tala(true)
	await physics_frame
	await physics_frame
	p.set_physics_process(false)
	# 1. El rastro: de punto en punto, con Nico atrás. Termina en el último punto.
	var rastro := [Fondo.SENDERO[1], Fondo.SENDERO[2], Vector3(-13, 0, 30)]
	p._plantar(Fondo.SENDERO[0] + Vector3(-.4, 0, 1.6), PI)
	j.nico.position = Fondo.SENDERO[0] + Vector3(.4, 0, .6)
	var listo := [false]
	p.rastro_terminado.connect(func(): listo[0] = true)
	p.seguir_rastro(rastro, 2.2)
	ver(p.tarea == "rastro" and p.afuera and p.punto_de_rastro() == 0, "empieza el rastro")
	var olio := false
	for i in 1500:
		# Nico lo sigue a unos tres metros.
		var hacia: Vector3 = p.raiz.position - j.nico.position
		hacia.y = 0
		if hacia.length() > 3.0:
			j.nico.position += hacia.normalized() * minf(2.0 * DT, hacia.length() - 3.0)
		p.simular(DT)
		olio = olio or p._hocico > .9
		if listo[0]:
			break
	ver(listo[0] and p.tarea == "", "termina el rastro")
	ver(plano(p.raiz.position, rastro[-1]) < 1.0, "en el último punto: " + str(p.raiz.position))
	ver(olio, "va oliendo con la nariz en el piso")
	ver(Fondo.al_sendero(p.raiz.position) < 1.6, "sin salirse del sendero")
	# Si Nico se queda, lo espera; cuando se arrima, sigue.
	p._plantar(Fondo.SENDERO[2], 2.0)
	j.nico.position = Fondo.SENDERO[2] + Vector3(1.5, 0, -1.5)
	p.seguir_rastro([Fondo.SENDERO[3], Fondo.SENDERO[4]], 2.4)
	for i in 600:
		p.simular(DT)
	ver(p._espera_nico and p.tarea == "rastro", "con Nico lejos, espera")
	var lejos: float = plano(p.raiz.position, j.nico.position)
	ver(lejos > 8.0 and lejos < 13.0, "a unos nueve metros (%.1f)" % lejos)
	ver(p._mirar == j.nico, "mirándolo")
	j.nico.position = p.raiz.position + Vector3(2, 0, -2)
	for i in 900:
		var hacia: Vector3 = p.raiz.position - j.nico.position
		hacia.y = 0
		if hacia.length() > 3.0:
			j.nico.position += hacia.normalized() * minf(2.5 * DT, hacia.length() - 3.0)
		p.simular(DT)
		if p.tarea == "":
			break
	ver(p.tarea == "" and plano(p.raiz.position, Fondo.SENDERO[4]) < 1.0, "y cuando se arrima, termina")

	# 2. Escarba en el claro, sin parar, y no obedece.
	var hoyo := Fondo.TIERRA + Vector3(-.9, 0, -.4)
	p._plantar(hoyo, 1.2)
	j.nico.position = Fondo.CLARO + Vector3(-1.5, 0, -1.5)
	p.oidas.clear()
	p.escarbar(true)
	var manos := []
	for i in 90:
		p.simular(DT)
		manos.append(p.patas[0].local.z)
	ver(p.tarea == "escarbar" and p._pose == "escarbar", "escarba")
	ver(manos.max() - manos.min() > .1, "las manos trabajan la tierra")
	ver(plano(p.raiz.position, hoyo) < .05, "sin moverse de ahí")
	ver(p._voces.size() > 0, "y se lo oye")
	ver(p.accion("perro") and p.tarea == "escarbar" and p.oidas.has("alerta"), "si lo llaman ladra una vez y sigue")
	for i in 60:
		p.simular(DT)
	ver(p._pose == "escarbar" and p.tarea == "escarbar", "sigue escarbando")
	p.escarbar(false)
	ver(p.tarea == "", "hasta que lo sacan")

	# 3. Del collar: pegado a Nico, a su paso, por la huella vieja y por abajo del tala.
	j.nico.position = Fondo.CLARO + Vector3(-.3, 0, -1.0)
	p.del_collar(true)
	ver(p.tarea == "collar", "del collar")
	var peor := [0.0]
	var medir := func(): peor[0] = maxf(peor[0], plano(p.raiz.position, j.nico.position))
	for i in 45:
		p.simular(DT)
	peor[0] = 0.0
	await llevar(
		j, [Fondo.HUELLA_VIEJA[1] + Vector3(0, 0, 2.5), Fondo.HUELLA_VIEJA[1], Fondo.HUELLA_VIEJA[0]], .95, medir
	)
	ver(peor[0] < 1.6, "no se despega de Nico (%.2f m)" % peor[0])
	ver(plano(p.raiz.position, Fondo.BIFURCACION) < 1.6, "llega con él a la bifurcación")
	p.del_collar(false)
	ver(p.tarea == "", "y lo suelta")

	# 4. Corre junto a Nico hasta las luces: pasa por la tranquerita, nunca por el alambrado.
	var luces := Vector3(6, 0, -10)
	p.correr_junto(luces)
	ver(p.tarea == "junto", "corre junto")
	var cruces := []
	var antes := [p.raiz.position]
	var rapido := [0.0]
	var seguir := func():
		var ahora: Vector3 = p.raiz.position
		if (antes[0].z - 10.0) * (ahora.z - 10.0) < 0.0:
			cruces.append(ahora.x)
		if absf(ahora.x) > 18.0 and ahora.z < 10.0 and absf(antes[0].x) <= 18.0:
			cruces.append(99.0)
		rapido[0] = maxf(rapido[0], p._v)
		antes[0] = ahora
	var llegada := [INF]
	p.llego_junto.connect(func(): llegada[0] = plano(p.raiz.position, luces))
	var vuelta := [
		Fondo.SENDERO[1], Fondo.SENDERO[0], Vector3(6, 0, 8.4), Vector3(15, 0, 7.6), Vector3(15, 0, -6), luces
	]
	await llevar(j, vuelta, 3.65, seguir)
	for i in 240:
		if p.tarea == "":
			break
		p.simular(DT)
		seguir.call()
	ver(
		cruces.size() == 1 and absf(cruces[0] - 6.0) < .75,
		"cruza el alambrado una vez y por la tranquerita: " + str(cruces)
	)
	ver(rapido[0] > 3.0, "al galope (%.1f m/s)" % rapido[0])
	ver(p.tarea == "" and not p.afuera and p._modo == "libre", "en las luces vuelve a lo suyo: " + p.tarea)
	ver(llegada[0] < 4.0, "llegó con Nico (a %.1f m de las luces)" % llegada[0])
	# Con la tranquerita cerrada y Nico del otro lado, se queda contra el alambre.
	f.tranquera(false)
	await physics_frame
	await physics_frame
	p._plantar(Vector3(0, 0, 14), PI)
	j.nico.position = Vector3(0, 0, 8.5)
	p.correr_junto(luces)
	var paso_el_alambre := [false]
	await llevar(
		j,
		[Vector3(-2, 0, 7.5), Vector3(-9, 0, -8)],
		3.0,
		func(): paso_el_alambre[0] = paso_el_alambre[0] or p.raiz.position.z < 9.9
	)
	ver(not paso_el_alambre[0] and p.raiz.position.z > 10.0, "no atraviesa el alambrado: " + str(p.raiz.position))
	ver(p.tarea == "junto", "y sigue queriendo ir")

	# 5. Pegado a la mochila, en el playón.
	p.devolver()
	var mochila := Node3D.new()
	j.mundo.add_child(mochila)
	mochila.global_position = Vector3(8, .9, -12)
	j.nico.position = Vector3(8, 0, -12)
	p.pegado(mochila)
	ver(p.tarea == "" and not p.afuera and p.estado == "pegado", "pegado")
	for i in 600:
		p.simular(DT)
	ver(plano(p.raiz.position, mochila.global_position) < 1.5, "se le pega a la mochila")
	mochila.global_position = Vector3(-8, .9, -14)
	j.nico.position = Vector3(-8, 0, -14)
	for i in 900:
		p.simular(DT)
	ver(plano(p.raiz.position, mochila.global_position) < 1.5, "y la sigue por el playón")
	ver(p._mirar == mochila, "sin sacarle los ojos de encima")
	# Con la mochila adentro del shop, la espera en la puerta.
	mochila.global_position = Vector3(1, .9, 1)
	for i in 900:
		p.simular(DT)
	ver(not j.interior(p.raiz.position), "no entra al shop")
	p.pegado(null)
	ver(p._modo == "libre" and p.estado == "pasear", "suelto, vuelve a pasear")
	mochila.queue_free()

	# 6. Atado enfrente, con la soga; ladra hacia la estación sin moverse.
	var poste: Vector3 = j.desvio.vida.rutinas.IRMA_ATADERO
	j.nico.position = Vector3(0, 0, -10)
	p.atado(poste)
	ver(p.tarea == "atado" and p.afuera and p.visible_en_historia, "atado")
	ver(plano(p.raiz.position, poste) < 1.6 and p._soga.visible, "al poste de doña Irma, con la soga")
	var lugar: Vector3 = p.raiz.position
	p.oidas.clear()
	p.ladrar_hacia(Vector3(10, 1.5, -20), 3)
	for i in 240:
		p.simular(DT)
	ver(p.oidas.count("alerta") == 3, "ladra tres veces desde enfrente: " + str(p.oidas))
	ver(plano(p.raiz.position, lugar) < .05, "sin moverse del poste")
	p.devolver()
	ver(p.tarea == "" and not p.afuera and not p._soga.visible, "de vuelta en el playón, sin soga")
	p.set_physics_process(true)
	f.paso_tala(false)
