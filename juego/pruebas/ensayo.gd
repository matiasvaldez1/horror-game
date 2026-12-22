extends RefCounted
## Prueba reproducible del flujo de exploración. Requiere ejecutar con --headless -- --prueba.
var juego
var nico
var areas := {}
var errores := 0


func verificar(bien: bool, detalle: String):
	if not bien:
		printerr("FALLÓ ", detalle)
		errores += 1


func mirar(id: String) -> bool:
	nico.cam.look_at(areas[id].global_position)
	var visto = nico.apuntar()
	verificar(visto == areas[id], "en " + str(nico.position) + " esperaba " + id + ", recibió " + str(visto))
	return visto == areas[id]


func usar(id: String):
	if mirar(id):
		juego.usar(areas[id])
		if juego.lectura != "":
			juego.cerrar()


func ir(x: float, z: float):
	var meta := Vector3(x, .0, z)
	for i in 300:
		var falta: Vector3 = meta - nico.position
		falta.y = 0
		if falta.length() < .045:
			return
		var mover := falta.limit_length(.065)
		var hit = nico.move_and_collide(mover)
		if hit and hit.get_normal().y < .5:
			break
	verificar(false, "obstáculo en " + str(nico.position) + " hacia " + str(meta))


func pasar(id: String):
	usar(id)
	await juego.get_tree().create_timer(.54).timeout
	await juego.get_tree().physics_frame
	verificar(juego.edificio.puertas[id].abierta, "apertura " + id)


func ejecutar(turno) -> bool:
	juego = turno
	nico = juego.nico
	# Las afueras (af_), la utilería (ut_) y los paseos (pa_) tienen su propia prueba.
	for a in juego.get_tree().get_nodes_in_group("interactivos"):
		var id := str(a.get_meta("id"))
		if not id.begins_with("af_") and not id.begins_with("ut_") and not id.begins_with("pa_"):
			areas[a.get_meta("id")] = a
	for id in ["silla_caja", "silla_afuera", "bici", "sobre_fotos", "pueblo_timbre", "cucha"]:
		verificar(areas.has(id), "falta la interacción " + id)
	var nuevas := [
		"campo_maiz",
		"campo_frasco",
		"campo_tabla",
		"enfrente_puerta",
		"animal_caballo0",
		"animal_caballo1",
		"laguna_cana",
		"laguna_carnada",
		"laguna_cajon",
		"laguna_agua",
		"laguna_reposera",
		"generador_puerta",
		"generador_canilla",
		"generador_cebador",
		"generador_piola",
		"generador_apagar",
		"pilar_llave",
		"gancho",
		"pilas",
		"armario1",
		"armario2",
		"armario_nico",
		"deposito",
		"deposito_cerradura",
		"servicio_pasador",
		"bano_llave",
		"vidrio_bajo",
		"gotera",
		"lona",
		"caballete",
		"lista_cierre",
		"tele",
		"tele_canal",
		"mochila",
		"baul",
		"auto_nico",
		"volante",
		"fondo_tranquera",
		"fondo_tierra",
		"tajamar_agua",
		"tajamar_cadena",
		"banqueta0",
		"banqueta1"
	]
	# La vida del playón (estacion_vida.gd): con `-- --sin-vida` no está.
	if juego.verde.activo:
		nuevas.append_array(["ev_banco", "ev_sillon", "ev_bebedero", "ev_canilla"])
	for id in nuevas:
		verificar(areas.has(id), "falta la interacción " + id)
	verificar(areas.size() == 52 + nuevas.size(), "cantidad de interacciones: %d" % areas.size())
	nico.position.y = .002
	nico.caminar(1.0 / 60.0)
	nico.position.y = .002
	juego.ver_ronda()
	verificar(juego.lectura == "ronda", "lectura de tareas")
	juego.cerrar()
	juego.poner_pausa(true)
	verificar(juego.pausa, "pausa")
	juego.poner_pausa(false)
	usar("ticket")
	usar("caja")
	usar("monitor")
	ir(-2.76, 4.0)
	usar("radio")
	usar("radio")
	ir(2.42, 4.0)
	ir(2.42, .72)
	ir(3.6, .72)
	usar("cafe")
	ir(2.42, .72)
	ir(2.42, -.3)
	ir(0, -.3)
	ir(-.47, -2.34)
	ir(-3.34, -2.34)
	# La heladera se abre, se saca una botella, se devuelve y se cierra.
	usar("heladera1")
	verificar(juego.mostrador.abierta(1), "abrir la heladera")
	usar("heladera1")
	var botella = juego.objetos.mano
	verificar(botella != null and botella.has_meta("lugar"), "sacar una botella de la heladera")
	usar("heladera1")
	verificar(
		juego.objetos.mano == null and botella and juego.local.lugares[botella.get_meta("lugar")].lleno,
		"devolver la botella"
	)
	juego.mostrador.alternar(1)
	ir(-1.01, -2.34)
	ir(1.2, -2.34)
	ir(1.2, -2.83)
	usar("ventana")
	ir(0, -2.85)
	await pasar("frente")
	ir(0, -5.35)
	ir(-3.15, -5.35)
	ir(-3.15, -7.97)
	usar("surtidor1")
	ir(-5.35, -7.97)
	ir(-5.35, -15.62)
	ir(-7, -15.62)
	usar("ruta")
	ir(-5.35, -15.62)
	ir(-5.35, -5.35)
	ir(4.6, -6.4)
	usar("auto")
	ir(3.15, -7.97)
	usar("surtidor2")
	ir(3.15, -5.6)
	ir(12.92, -5.6)
	# Entre la pared del baño y la trompa del auto de Nico, y después por el costado del auto.
	ir(12.92, .3)
	ir(11.26, .3)
	await pasar("bano")
	ir(11.26, -2.36)
	usar("lavabo")
	usar("rejilla")
	ir(11.26, .3)
	ir(10.03, .3)
	ir(10.03, 2.05)
	await pasar("servicio")
	ir(6.22, 2.05)
	ir(6.22, 2.61)
	ir(3.4, 2.61)
	ir(2.28, 3.62)
	ir(1.21, 3.62)
	verificar(juego.ronda_completa(), "ronda completa")
	usar("fijo")
	verificar(juego.lectura == "", "fijo libre al terminar la ronda")
	print("PRUEBA | recorrido y ronda | errores: ", errores)
	return errores == 0
