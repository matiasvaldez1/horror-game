extends Node
## Director de El Desvío. Comparte el HUD y los sistemas físicos con la exploración libre.
const Copy = preload("res://copy.gd")
const Autos = preload("res://desvio_auto.gd")
const HORAS := {
	"manana": "10:37",
	"pueblo": "11:05",
	"regreso": "12:00",
	"siesta": "14:30",
	"turno": "16:20",
	"vial": "17:15",
	"cartel": "18:00",
	"relevo": "19:46",
	"familia": "20:15",
	"matrimonio": "21:35",
	"clio": "22:13",
	"ruben": "23:35",
	"comprobar": "00:10",
	"llamada": "00:30",
	"buscar": "01:00",
	"aviso": "02:00",
	"amenaza": "03:12",
	"decision": "03:16",
	"salida": "03:25",
	"amanecer": "06:14"
}
const VISITAS := ["familia", "matrimonio", "clio", "ruben", "aviso"]
const NOCHE := ["comprobar", "llamada", "buscar", "aviso", "amenaza", "decision", "salida"]
var j
var h
var ruta
var vidrio
var auxilio
var casa
var feria
var pasado
var luz
var vigilia
var siesta
var elenco
const Entrada = preload("res://desvio_entrada.gd")
var entrada: Entrada
var activo := false
var fase := ""
var paso := ""
var datos := {}
var pasador: Node3D
var cerrojo := false
var linea_abierta := false
var espera_lateral := 0.0
var estado_asedio := ""
var emergencia: OmniLight3D
var deposito_previo := true
var penumbra := false
var tiempo_paso := 0.0
var segundos := 0.0
var recordar := 0.0
var vueltas := 0
const CON_PISTAS := ["sobre", "elvira", "mecanico", "cantera", "libro", "tanques", "lavar"]
var _respuestas_vial: Array[String] = []
var cartel := 0.0
var despedida := ""
var demora := 0.0
var aviso_pendiente := false
var imagenes := {}
var cuadro_guardado := ""
var cinta_en_pantalla := false
# Cámara 01, antes de que Nico llegue. Se filmó con herramientas/cinta_bici.gd.
const TIMBRE := preload("res://texturas/cinta_timbre.png")
const MIRADA := preload("res://texturas/cinta_mirada.png")
var final := ""
var tarjetas := []
var ultimo := ""
var apagado := false
var ambiente
var cobro = preload("res://desvio_cobro.gd").new()
var vida
var alba
var mariposa: Node3D
var impaciencia := 0.
var presion := 0.0
var escribir: Tween


func archivo() -> String:
	return str(j.historia.partida) + ".desvio"


func leer():
	var cfg := ConfigFile.new()
	if not FileAccess.file_exists(archivo()) or cfg.load(archivo()) != OK:
		return null
	var d = cfg.get_value("ruta", "partida", {})
	if (
		d is Dictionary
		and d.get("version") == 2
		and HORAS.has(d.get("fase", ""))
		and d.get("datos") is Dictionary
		and d.get("paso") is String
		and d.get("tareas") is Dictionary
	):
		return d
	return null


func guardada() -> bool:
	return leer() != null


func guardar():
	if not activo or h.ensayo or fase.is_empty() or final != "":
		return
	var cfg := ConfigFile.new()
	var d := {
		"version": 2,
		"en_casa": casa != null and casa.adentro(),
		"cuadro": cuadro_guardado,
		"lavado": vidrio.estado(),
		"demora_carga": demora if paso == "cargando" else 0.0,
		"impaciencia": impaciencia,
		"respiro": segundos if paso == "respiro" else 0.,
		"fase": fase,
		"paso": paso,
		"datos": datos,
		"tareas": j.tareas.estado(),
		"paseo": j.paseo.guardar(),
		"bici": j.paseo.bici.position,
		"rumbo": j.paseo.bici.rotation.y,
		"corregido": ruta.corregido,
		"recogido": ruta.recogido,
		"colocado": ruta.colocado,
		"servicio": j.edificio.puertas.servicio.abierta,
		"frente": j.edificio.puertas.frente.abierta
	}
	# Si el cliente ya recibió la indicación, no repetir esa elección al reanudar.
	if despedida != "":
		d.fase = despedida
		d.paso = "revisar" if despedida == "comprobar" else "cliente"
	# Conservamos el sufijo histórico para cargar las partidas anteriores.
	cfg.set_value("ruta", "partida", d)
	var nombre := ProjectSettings.globalize_path(archivo())
	if cfg.save(nombre + ".tmp") != OK or DirAccess.rename_absolute(nombre + ".tmp", nombre) != OK:
		j.hud.aviso(Copy.t("guardado.sin_espacio"))


func empezar(continuar := false, ensayo := false):
	h = j.historia
	var anterior = leer() if continuar else null
	if continuar and anterior == null:
		h.portada()
		return
	h.jugar()
	h.activo = true
	h.ensayo = ensayo
	h.jugado = 0.0
	h.sesion = "desvio-" + Time.get_datetime_string_from_system()
	h.marcas_ritmo.clear()
	activo = true
	j.hud.atajos(true)
	j.nico.inicio()
	j.local.venta(false, false)
	j.playa.estacionar("ruta")
	j.playa.carga(0)
	j.perro.modo("libre")
	if not ruta:
		vidrio = preload("res://desvio_parabrisas.gd").new()
		auxilio = preload("res://desvio_auxilio.gd").new()
		ruta = preload("res://desvio_ruta.gd").new()
		elenco = preload("res://desvio_actores.gd").new()
		luz = preload("res://desvio_luz.gd").new()
		ambiente = preload("res://desvio_inquietud.gd").new()
		vida = preload("res://desvio_vida.gd").new()
		alba = preload("res://desvio_alba.gd").new()
		casa = preload("res://casa_nico.gd").new()
		feria = preload("res://verdulero.gd").new()
		pasado = preload("res://pasado.gd").new()
		vigilia = preload("res://desvio_vigilia.gd").new()
		siesta = preload("res://desvio_siesta.gd").new()
		var avance := .2
		for sistema in [ruta, elenco, luz, auxilio, vidrio, ambiente, vida, alba, casa, feria, pasado, vigilia, siesta]:
			j.mundo.add_child(sistema)
			sistema.montar(j)
			if j.carga:
				avance += .057
				await j.carga.paso(avance)
		# Lo que el arnés de las pruebas avanzaba a mano entra al reloj único, antes que el director.
		j.registrar(elenco, -30)
		j.registrar(vigilia._process, -20)
		j.registrar(vidrio, -10)
		_montar_pasador()
		mariposa = Node3D.new()
		j.gente._actores.hombre.munecas[1].add_child(mariposa)
		mariposa.position = Vector3(0, -.095, .038)
		j.g.cyl(mariposa, Vector3.ZERO, .016, .029, "#aba38e", 8)
		for lado in [-1, 1]:
			j.g.box(mariposa, Vector3(.021 * lado, .008, 0), Vector3(.026, .021, .01), "#d1b992").rotation.z = (
				lado * .52
			)
		mariposa.hide()
		emergencia = j.g.light(j.mundo, Vector3(.78, 2.38, 2.42), "#ffe3b8", .92, 4.45)
		emergencia.hide()
		j.tareas.hecha.connect(_hecha)
		vidrio.cambio.connect(guardar)
	datos = {}
	imagenes.clear()
	cuadro_guardado = ""
	cinta_en_pantalla = false
	final = ""
	despedida = ""
	ultimo = ""
	if anterior:
		datos = anterior.datos
		var cuadro = anterior.get("cuadro", "")
		if cuadro is String and not cuadro.is_empty() and cuadro.length() <= 150000:
			var imagen := Image.new()
			if (
				imagen.load_png_from_buffer(Marshalls.base64_to_raw(cuadro)) == OK
				and imagen.get_size() == Vector2i(160, 120)
			):
				cuadro_guardado = cuadro
				imagenes.vial = ImageTexture.create_from_image(imagen)
		j.tareas.restaurar(anterior.tareas)
		j.paseo.restaurar(anterior.paseo)
		# Nico y la bici vuelven juntos. No dejar la bici en la otra punta del mapa.
		if anterior.paso == "auxilio" and datos.get("patrulla", false):
			anterior.paso = "regresar"
		if anterior.paso in ["auxilio", "regresar"]:
			j.hud.rescatar_en_cabina()
		elif anterior.fase == "pueblo" and anterior.paso in ["mecanico", "cantera"]:
			# Veredas libres junto a la última persona, incluso al retomar una partida 2.1.
			var kiosco: bool = anterior.paso == "mecanico"
			j.nico.position = Vector3(46.5, 0, 60.8) if kiosco else Vector3(50.63, 0, 83.5)
			j.nico.rotation.y = PI if kiosco else 0.0
			j.paseo.bici.position = j.nico.position + Vector3.RIGHT * (1.2 if kiosco else -1.2)
			j.paseo.bici.rotation.y = j.nico.rotation.y
			j.vecinos._alrededor(j.nico.position)
		ruta.corregido = anterior.corregido
		ruta.recogido = anterior.recogido
		ruta.colocado = anterior.colocado
		if anterior.paso == "casilla" and (datos.has("casilla_radio") or datos.has("casilla_libro")):
			j.nico.position = Vector3(96, 0, 30.4)
			j.nico.rotation.y = 0.
			j.paseo.bici.position = Vector3(94.9, 0, 31.3)
		if (
			anterior.get("servicio", false)
			and not datos.get("cerrojo", false)
			and not j.edificio.puertas.servicio.abierta
		):
			j.accion_puerta("servicio")
		if anterior.frente != j.edificio.puertas.frente.abierta:
			j.accion_puerta("frente")
		if anterior.fase == "manana" and anterior.paso == "sergio" and datos.get("afuera", false):
			Entrada.ubicar(j)
		ir(anterior.fase, anterior.paso, true, anterior)
		casa.retomar(anterior.get("en_casa", false))
		return
	j.paseo.estado = "pedido"
	j.paseo._actualizar()
	datos.afuera = not ensayo
	ir("manana", "sergio", true)
	j.ui.relato(Copy.t("prologo.titulo"), Copy.t("prologo.relato_nico"))
	cartel = -1.0


## Preparar los materiales del primer plano con el sol ya activo. El relato
## y el reloj permanecen detenidos, sin cambiar la ubicación del jugador.
func preparar_entrada(nueva: bool):
	var original: Camera3D = j.vista.get_camera_3d()
	if not original:
		return
	var previa := Camera3D.new()
	j.mundo.add_child(previa)
	previa.global_transform = original.global_transform
	previa.fov = original.fov
	previa.make_current()
	# Separar el cielo, los objetos cercanos y los edificios. La primera
	# compilación del día no tiene que bloquear la ventana en un solo cuadro.
	var pasos := [.5, 1., 2., 3., 4., 5., 7., 10., 14., 22., 32., original.far]
	for i in pasos.size():
		previa.far = pasos[i]
		await j.carga.tramo(Copy.t("carga.luces"), .82 + .09 * i / pasos.size())
	# El faro con sol y sombras usa otra variante que el faro de noche.
	if luz.sol.visible:
		previa.far = original.far
		await j.preparar_faro(previa)
		previa.global_transform = original.global_transform
	if nueva:
		Entrada.encuadrar(previa, 0.)
		await j.carga.tramo(Copy.t("carga.luces"), .92)
		previa.fov = original.fov
		previa.look_at_from_position(Entrada.PIE + Vector3.UP * j.nico.altura, Vector3(0., 1.5, -4.))
		await j.carga.tramo(Copy.t("carga.luces"), .93)
		previa.look_at_from_position(Vector3(4., 1.48, -6.), Vector3(4., 1.25, -7.))
		await j.carga.tramo(Copy.t("carga.luces"), .94)
		await _preparar_tormenta(previa, original.far)
		previa.look_at_from_position(Vector3(46.5, 1.6, 60.8), Vector3(44.85, 1.44, 60.8))
		for distancia in [3., 9., 36., original.far]:
			previa.far = distancia
			await j.carga.tramo(Copy.t("carga.luces"), .97 + .02 * minf(distancia / 45., 1.))
	# La ruta, el campo y el pueblo de día, de noche a pie, en bici con el faro y con el relámpago.
	await j.cercania.recorrer(previa, j.carga, j.carga.fraccion, .995)
	original.make_current()
	j.cercania.barrer()
	previa.queue_free()


## Sólo durante la carga de una partida nueva, con el mundo detenido.
## El primer rayo sobre una cara con luz focal necesita su propia variante.
## Restaurar la pose, el clima y las luces antes de devolver el control.
func _preparar_tormenta(previa: Camera3D, lejos: float):
	# El cielo del episodio tiene otras variantes que el fondo del menú.
	# El sol se oculta sólo en esta vista de carga. No adelantar hora o clima.
	var con_sol: bool = luz.sol.visible
	luz.sol.hide()
	var alumbrado: float = luz._alumbrado
	luz._luces(1.)
	var lluvia: float = j.clima.intensidad
	j.clima.intensidad = 1.
	j.clima._pintar()
	var actriz: Node3D = j.gente._actores.mariana.raiz
	var pose: Transform3D = actriz.transform
	var visible_antes_actriz: bool = actriz.visible
	actriz.position = elenco.SITIOS.clio
	actriz.show()
	var relleno: SpotLight3D = j.gente._actores.mariana.rebote
	var visible_antes := relleno.visible
	var energia_antes := relleno.light_energy
	relleno.visible = true
	relleno.light_energy = .2
	var muestra := Autos.armar(j.g, "clio", elenco._vidrio)
	muestra.position = j.playa.POS_DOS
	muestra.rotation.y = j.playa.ANG_DOS
	muestra.get_node("Casco").collision_layer = 0
	j.mundo.add_child(muestra)
	previa.look_at_from_position(Vector3(-.16, 1.64, 3.72), Vector3(-.16, 1.27, 2.72))
	for alcance in [1., 3., 5., 8., 10., 16., lejos]:
		previa.far = alcance
		j.carga.avance(.94 + .02 * alcance / lejos)
		await RenderingServer.frame_post_draw
	j.local._crt.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var giro: Vector3 = j.clima._rayo.rotation
	j.clima._rayo.rotation = Vector3(-.85, .55, 0.)
	j.carga.avance(.965)
	j.clima.calentar_rayo(true)
	await RenderingServer.frame_post_draw
	j.local._crt.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	previa.look_at_from_position(Vector3(3.6, 1.6, -5.6), Vector3(4.4, 1.25, -7.))
	await RenderingServer.frame_post_draw
	j.clima.calentar_rayo(false)
	j.clima._rayo.rotation = giro
	muestra.free()
	actriz.transform = pose
	actriz.visible = visible_antes_actriz
	relleno.visible = visible_antes
	relleno.light_energy = energia_antes
	j.clima.intensidad = lluvia
	j.clima._pintar()
	await j.preparar_faro(previa)
	luz._luces(alumbrado)
	j.local._crt.render_target_update_mode = SubViewport.UPDATE_ONCE
	luz.sol.visible = con_sol


func _hecha(_id: String):
	if activo:
		guardar()
		recordar = minf(recordar, 6.0)


func detener():
	if entrada:
		_cerrar_entrada(false)
	if not activo:
		return
	activo = false
	if casa:
		casa._etapa("")
	if fase == "buscar":
		j.gente.ocultar("mariana")
	vidrio.limpiar()
	_soltar_birome()
	alba.fase("", "")
	mariposa.hide()
	for sistema in [luz, elenco, ruta, auxilio, ambiente, vida, feria]:
		sistema.fase("")
	siesta.fase("")
	pasado.detener()
	j.sonido.descolgar()
	j.sonido.tension("")
	_corriente(false)
	_emergencia(false)
	j.paseo.estado = "pendiente"
	j.paseo._actualizar()
	j.paseo.bici.position = j.paseo.bici.ORIGEN
	h.activo = false
	cartel = 0
	despedida = ""


func _corriente(corte: bool):
	if apagado == corte:
		return
	apagado = corte
	h.corte_shop(corte)
	if emergencia:
		emergencia.visible = corte or penumbra


func _emergencia(encender: bool):
	if encender == penumbra:
		return
	penumbra = encender
	emergencia.visible = encender
	if encender:
		deposito_previo = j.utileria.luces.deposito.prendida
	j.utileria.luz("deposito", false if encender else deposito_previo)
	# El circuito de la playa sigue prendido. El interior se ilumina desde la caja.
	j.edificio.corte_shop(encender)


func ir(id: String, siguiente: String, retoma := false, guardado: Dictionary = {}):
	_corriente(false)
	if id != "salida":
		_emergencia(false)
	j.sonido.descolgar()
	despedida = ""
	if fase == "buscar":
		j.gente.ocultar("mariana")
	fase = id
	mariposa.hide()
	impaciencia = clampf(guardado.get("impaciencia", 0.), 0., 44.) if id == "decision" else 0.
	segundos = 0.0
	h.etapa = "desvio_" + id
	h.reloj = 0.0
	h.fijar_hora(HORAS[id])
	h.cambio_etapa.emit(h.etapa)
	h.medir("etapa")
	ruta.victimas(datos.get("familia", false), datos.get("matrimonio", false))
	vidrio.limpiar()
	ruta.fase(id)
	vigilia.fase(id)
	auxilio.fase(id)
	j.facon.fase(id)
	siesta.fase(id, siguiente)
	if (
		id == "buscar"
		and (datos.get("advertida", false) or (siguiente == "regresar" and not datos.get("llamo_shop", false)))
	):
		auxilio.descolgar(false)
	# Reanudar antes del golpe reproduce la entrada, incluso si la partida se cerró durante el corte.
	elenco.fase(id, retoma and not (id == "amenaza" and not guardado.is_empty()))
	ambiente.fase(id, retoma)
	alba.fase(id, siguiente)
	if id == "salida" and datos.get("testigo", false):
		ambiente.volver()
	if siguiente == "respiro":
		segundos = clampf(guardado.get("respiro", 0.), 0., 25.9)
		_emergencia(segundos >= 6.5 and segundos < 12.)
		if segundos >= 12. and not datos.get("voz_atras", false):
			j.sonido.llamada(h.FIJO)
		cerrojo = datos.get("cerrojo", false)
		pasador.position.x = -.106 if cerrojo else 0.
	if siguiente == "presion":
		_preparar_presion()
	if id == "buscar" and (siguiente == "regresar" or datos.get("advertida", false)):
		_refugio()
	luz.fase(id, retoma or id in ["turno", "amanecer"])
	aviso_pendiente = id in VISITAS or id in ["vial", "amenaza"]
	if id in ["familia", "clio"]:
		j.playa.carga(1 if siguiente in ["caja", "ticket", "anotar_venta", "indicar", "pico"] else 0)
		j.local.venta(siguiente in ["ticket", "anotar_venta", "indicar"], siguiente in ["anotar_venta", "indicar"])
	if id == "llamada":
		j.sonido.llamada(h.FIJO)
	if id == "buscar":
		j.sonido.radio.cortar(true)
	if id == "amenaza":
		j.perro.ladrar_hacia(h.VIDRIO, 3)
		j.sonido.radio.cortar(true)
	if id == "amanecer":
		pasador.position.x = 0.
		j.perro.modo("libre")
		j.sonido.radio.cortar(false)
	if id == "relevo":
		j.perro.modo("libre")
	if id == "comprobar":
		j.perro.modo("inquieto")
	j.sonido.tension(
		(
			{
				"ruben": "tension_drone",
				"buscar": "tension_cuerdas",
				"amenaza": "tension_pulso",
				"decision": "tension_pulso",
				"salida": "tension_drone"
			}
			. get(id, "")
		),
		.72
	)
	if siguiente in ["lavar", "cargando"]:
		if id == "clio" and siguiente == "cargando":
			vidrio.limpiar()
		else:
			vidrio.preparar(elenco.auto_actual)
			vidrio.restaurar(guardado.get("lavado", {}))
		demora = clampf(guardado.get("demora_carga", 6.0), 0.0, 6.0) if siguiente == "cargando" else 0.0
		j.playa.carga(clampf(1.0 - demora / 6.0, .01, 1.0), true)
	elif siguiente == "pico":
		j.playa.carga(1.0, true)
	objetivo(siguiente, not aviso_pendiente and id != "manana")
	if siguiente == "casilla" and datos.get("evidencia", false):
		casilla_resuelta()
	if not retoma:
		match id:
			"siesta":
				placa(Copy.t("chiquito.relato_nico"))
			"turno":
				placa(
					(
						Copy.t("turno.relato_nico")
						+ (
							"\n\nSergio · " + Copy.t("tutorial.sergio_limpieza")
							if j.ajustes.valores.get("guias", true)
							else ""
						)
					)
				)
			"familia":
				placa(Copy.t("familia.relato_nico"))
			"amanecer":
				placa(Copy.t("amanecer.relato_nico"))


func objetivo(id: String, mostrar := true):
	# Las partidas que quedaron esperando las huellas siguen con el auto de las 00:13.
	if fase == "comprobar" and id == "rastro":
		id = "luces"
	paso = id
	tiempo_paso = 0.0
	vueltas = 0
	recordar = 32.0 if id in CON_PISTAS or id in ["registro", "camara", "buscar_flecha", "revisar"] else 55.0
	if fase == "comprobar":
		vigilia.preparar(id)
	h.medir("paso:" + id)
	if mostrar and j.ui.modo == "" and j.lectura == "":
		j.hud.aviso("")
		j.hud.aviso(meta(), 5.0)
	guardar()


func placa(linea: String):
	j.ui.corte(HORAS[fase], linea)
	cartel = 4.5


func seguir():
	if not activo or j.ui.modo != "corte":
		return
	if final != "":
		if not tarjetas.is_empty():
			var carta = tarjetas.pop_front()
			j.ui.corte(carta[0], carta[1])
			cartel = clampf(carta[1].length() / 17. + .6, 4.0, 8.0)
		else:
			j.plano_final.terminado.connect(_mostrar_final, CONNECT_ONE_SHOT)
			j.plano_final.rodar("colectivo")
		return
	cartel = 0.0
	if fase == "manana" and paso == "sergio" and not h.ensayo:
		if not j.ui.instantaneo:
			entrada = Entrada.new()
			entrada.empezar(j)
			j.ui.saltar_plano.connect(_cerrar_entrada)
			return
		Entrada.ubicar(j)
	h.jugar()
	j.hud.aviso(meta(), 6)


func _cerrar_entrada(jugar := true):
	j.ui.saltar_plano.disconnect(_cerrar_entrada)
	entrada.cerrar()
	entrada = null
	if jugar:
		h.jugar()
		j.hud.aviso(meta(), 6)


func _mostrar_final(_id: String):
	j.ui.final(final, ultimo, [Copy.t("final.volver_titulo"), Copy.t("final.salir")])
	h.cursor(true)


func despedir(proxima: String, seguir_flecha: bool):
	# El parte conserva lo dicho. La ruta y el epílogo dependen de dónde terminó el auto.
	var desvio: bool = seguir_flecha and not ruta.corregido
	datos["flecha_" + fase] = seguir_flecha
	datos[fase] = desvio
	elenco.despedir(desvio)
	despedida = proxima
	demora = 16.0
	guardar()
	j.local.venta(false, false)
	if fase == "aviso":
		recordar = 0.0
		aviso(Copy.t("regreso_beto.objetivo_entrar"))
	elif fase == "ruben":
		aviso(Copy.t("ruben.esperar_salida"))


func _en_shop() -> bool:
	var pie: Vector3 = j.nico.position
	return absf(pie.x) < 5 and pie.z > -4 and pie.z < 5


func avanzar(dt: float):
	if entrada:
		if entrada.avanzar(dt):
			_cerrar_entrada()
		return
	h.jugado += dt
	if j.ui.modo == "corte":
		if cartel < 0:
			if j.ui.relato_listo:
				cartel = 10.0
		else:
			cartel -= dt
			if cartel <= 0.0:
				seguir()
		return
	# El reloj de la visita sigue al actor, aun leyendo. El trueno hace bajar la libreta.
	var llega := fase == "amenaza" and aviso_pendiente
	var libre: bool = j.ui.modo == "" and j.lectura == ""
	if fase == "decision" and paso in ["resolver", "resguardar", "entrega_copia"] and libre:
		_impacientar(dt)
	if not libre and not llega and paso != "presion":
		return
	# La chata puede estacionar mientras Nico está afuera. El corte espera
	# el regreso al salón, sin frenar al chofer en pleno movimiento.
	if llega and segundos < 13.5 and not _en_shop():
		segundos = minf(12.75, segundos + dt)
		recordar -= dt
		if recordar <= 0:
			aviso(Copy.t("regreso_beto.objetivo_entrar"))
			recordar = 18.0
		return
	if libre:
		pasado.avanzar(dt)
		j.celular.aviso_pendiente(dt)
	tiempo_paso += dt
	if fase == "amanecer":
		alba.avanzar(dt)
	ambiente.avanzar(dt)
	segundos += dt
	h.reloj = segundos
	if int(segundos / 45.0) != int((segundos - dt) / 45.0):
		var indice := HORAS.keys().find(fase)
		if indice >= 0 and indice + 1 < HORAS.size():
			var partes = HORAS.values()[indice + 1].split(":")
			var limite := int(partes[0]) * 60 + int(partes[1])
			var ahora := int(h.minutos) % 1440
			if (limite - ahora + 1440) % 1440 > 1:
				var m := (ahora + 1) % 1440
				h.fijar_hora("%02d:%02d" % [m / 60, m % 60])
	if despedida != "":
		demora -= dt
		if demora <= 0 and elenco.estado == "":
			var proxima := despedida
			# Baño, gomería y depósito son interiores, pero no se ve el frente desde ahí.
			if proxima == "amenaza" and not _en_shop():
				recordar -= dt
				if recordar <= 0:
					aviso(Copy.t("regreso_beto.objetivo_entrar"))
					recordar = 35.0
				return
			ir(proxima, "cliente" if proxima != "comprobar" else "revisar")
		return
	if fase == "comprobar" and vigilia.avanzar(dt):
		return
	if fase == "siesta" and siesta.avanzar(dt):
		return
	if fase == "turno" and paso == "limpiar" and j.tareas.obligatorias("turno"):
		objetivo("terminado")
	if fase == "relevo" and paso == "tanques" and j.tareas.hecho.tanques:
		objetivo("anotar_chata")
	if paso == "lavar" and vidrio.listo:
		objetivo("pico")
	if paso == "cargando":
		demora -= dt
		j.playa.carga(clampf(1.0 - demora / 6.0, .01, 1.0), true)
		if demora <= 0:
			j.sonido.play_fx("surtidor", Vector3(3, 1, -10))
			objetivo("pico" if fase == "clio" or vidrio.listo else "lavar")
	if paso == "presion":
		_forcejeo(dt)
		return
	if aviso_pendiente and elenco.listo() and (not llega or segundos >= 18.85):
		aviso_pendiente = false
		j.hud.aviso(meta(), 5.0)
		if fase == "amenaza":
			_corriente(false)
			j.sonido.cuerpo("golpe_tension")
		if fase == "vial" and j.local._crt:
			_grabar_playon()
	if fase == "amenaza" and aviso_pendiente:
		if segundos >= 13.5 and segundos - dt < 13.5:
			if j.lectura != "":
				j.cerrar()
			j.clima.relampago(true)
		if segundos >= 15.0 and segundos < 18.85:
			_corriente(true)
		elif segundos >= 18.85:
			_corriente(false)
	if paso == "regresar" and not j.paseo.fuera() and not j.paseo.bici.montado:
		ir("aviso", "cliente")
		return
	if paso == "respiro":
		ambiente.falsa_calma(dt, segundos)
		if segundos - dt < 6.5 and segundos >= 6.5:
			_emergencia(true)
		if segundos - dt < 12. and segundos >= 12.:
			_emergencia(false)
			datos.trabo_a_tiempo = cerrojo
			if not datos.get("voz_atras", false):
				j.sonido.llamada(h.FIJO)
				aviso(meta())
	if fase == "salida" and segundos > (26. if paso == "respiro" else 8.) and elenco.estado == "":
		ir("amanecer", "umbral")
		return
	if fase == "turno" and segundos >= 35.0 and segundos - dt < 35.0:
		j.sonido.tension("tension_drone", .55)
	if fase == "turno" and segundos >= 48.0 and segundos - dt < 48.0:
		j.sonido.tension("")
	recordar -= dt
	if recordar <= 0 and not aviso_pendiente:
		recordar = 32.0 if paso in CON_PISTAS and tiempo_paso < 64. else 75.0
		vueltas += 1
		if not j.hud.tiempo > 0:
			var empujon := _empujon()
			j.hud.aviso(meta() if empujon == "" else empujon, 4.0 if empujon == "" else 6.0)


func _atajo_mapa(linea: String) -> String:
	if KEY_M in j.nico.teclas or KEY_M in j.nico.acciones.values():
		return linea.replace("[M]", "[F6]")
	return linea


func meta() -> String:
	if paso in CON_PISTAS and tiempo_paso < 64. and despedida == "":
		return _atajo_mapa(_pista_breve(tiempo_paso >= 32.))
	return _atajo_mapa(_indicacion())


# El objetivo, la referencia visual y al final la instrucción completa.
# En las anotaciones se puede pedir todo desde el primer segundo.
func _pista_breve(detalle: bool) -> String:
	match paso:
		"sobre":
			return Copy.t("encargo.pista_junto_al_fijo") if detalle else Copy.t("encargo.pista_sobre")
		"elvira":
			return Copy.t("encargo.pista_camino") if detalle else Copy.t("encargo.pista_kiosco")
		"mecanico":
			return Copy.t("remis.pista_ubicacion") if detalle else Copy.t("remis.pista_auto")
		"cantera":
			return Copy.t("telefono_cantera.pista_cabina") if detalle else Copy.t("telefono_cantera.pista_camino")
		"libro":
			return Copy.t("regreso.pista_estante") if detalle else Copy.t("regreso.pista_gomeria")
		"tanques":
			if j.tareas.medidas.size() == 2:
				return Copy.t("venta.pista_planilla")
			if j.tareas.medidas.size() == 1:
				return _falta_tanque()
			return Copy.t("relevo.pista_planilla") if detalle else Copy.t("relevo.pista_medicion")
		"lavar":
			return Copy.t("venta.pista_vidrio") if detalle else Copy.t("venta.pista_secador")
	return _indicacion()


func _indicacion() -> String:
	if despedida != "":
		if despedida == "amenaza":
			return Copy.t("regreso_beto.objetivo_entrar")
		return Copy.t("libreta.tiempo_libre")
	if vigilia and vigilia.activo():
		return vigilia.indicacion()
	if fase == "siesta":
		return siesta.indicacion()
	match paso:
		"sergio":
			return Copy.t("encargo.objetivo_hablar_con_sergio")
		"sobre":
			return Copy.t("encargo.objetivo_buscar_sobre")
		"elvira":
			return Copy.t("encargo.objetivo_ir_al_kiosco")
		"mecanico":
			return Copy.t("remis.objetivo_buscar_remisero")
		"cantera":
			return Copy.t("telefono_cantera.objetivo_probar")
		"libro":
			return Copy.t("regreso.objetivo_buscar_libro")
		"devolver":
			return Copy.t("regreso.objetivo_contarle_a_sergio")
		"limpiar":
			return Copy.t("turno.objetivo_preparar_shop")
		"terminado":
			if j.objetos.mano:
				return Copy.t("turno.soltar_antes_de_hablar")
			return Copy.t("turno.objetivo_avisar_a_sergio")
		"vial":
			return Copy.t("visita_beto.objetivo_salir")
		"buscar_flecha":
			if tiempo_paso < 32. and not datos.get("consulto", false):
				return Copy.t("cartel.consultar_a_sergio")
			return Copy.t("cartel.objetivo_apuntar_escuela")
		"confirmar":
			return Copy.t("cartel.objetivo_volver_a_beto")
		"tanques":
			if j.tareas.medidas.size() == 2:
				return Copy.t("venta.pista_planilla")
			if j.tareas.medidas.size() == 1:
				return _falta_tanque()
			return Copy.t("relevo.objetivo_medir_tanques")
		"anotar_chata":
			return Copy.t("registro_camioneta.objetivo_registrar")
		"respiro":
			if datos.get("voz_atras", false):
				return Copy.t("retirada.cortan_llamada")
			if segundos >= 12.:
				return Copy.t("retirada.suena_telefono")
			return (
				Copy.t("retirada.ruido_deposito")
				if segundos > 3. and not cerrojo
				else Copy.t("retirada.motor_encendido")
			)
		"entrega_copia":
			return (
				Copy.t("decision.objetivo_tras_denuncia")
				if datos.get("denuncia", false)
				else Copy.t("decision.objetivo_pasar_original")
			)
		"presion":
			if elenco.asedio.dentro:
				return Copy.t("asedio.beto_adentro_con_llamada") if linea_abierta else Copy.t("asedio.beto_adentro")
			if cerrojo:
				return Copy.t("asedio.nico_escucha")
			if linea_abierta:
				return Copy.t("asedio.sonido_del_tubo")
			if presion < 3.:
				return Copy.t("asedio.beto_se_aparta")
			return (
				Copy.t("asedio.tiempo_para_trabar")
				if datos.get("denuncia", false)
				else Copy.t("asedio.pasador_abierto")
			)
		"despedir":
			return Copy.t("relevo.objetivo_volver_al_mostrador")
		"cliente":
			if fase in ["familia", "clio"]:
				return Copy.t("familia.objetivo_salir_al_surtidor")
			if fase == "amenaza":
				if j.edificio.puertas.frente.abierta:
					return Copy.t("regreso_beto.objetivo_cerrar_frente")
				if aviso_pendiente or not elenco.listo():
					return Copy.t("regreso_beto.esperar_adentro")
				return Copy.t("regreso_beto.objetivo_atender")
			return Copy.t("matrimonio.objetivo_atender_ventanilla")
		"surtidor":
			return Copy.t("venta.objetivo_cargar")
		"cargando":
			return Copy.t("venta.cargando")
		"lavar":
			return Copy.t("venta.objetivo_lavar")
		"pico":
			return Copy.t("venta.objetivo_colgar_pico")
		"caja":
			return Copy.t("venta.objetivo_cobrar")
		"ticket":
			return Copy.t("venta.objetivo_retirar_ticket")
		"anotar_venta":
			return Copy.t("mariana.objetivo_anotar") if fase == "clio" else Copy.t("familia.objetivo_anotar")
		"indicar":
			return Copy.t("venta.objetivo_entregar_ticket")
		"radio":
			return Copy.t("matrimonio.objetivo_buscar_parte")
		"dar_parte":
			return Copy.t("matrimonio.objetivo_volver_a_oscar")
		"registro":
			if tiempo_paso < 32.:
				return Copy.t("ruben.pregunta_hora")
			return Copy.t("ruben.objetivo_revisar_planilla")
		"camara":
			return Copy.t("ruben.hora_registrada") if tiempo_paso < 32. else Copy.t("camara.objetivo_revisar_tomas")
		"volver_parte":
			return Copy.t("ruben.falta_revisar_planilla") if vio_bici() else Copy.t("ruben.objetivo_revisar_planilla")
		"volver_ruben":
			return Copy.t("ruben.objetivo_contar_patente")
		"revisar":
			if tiempo_paso < 32.:
				return Copy.t("cruce.nico_quiere_comprobar")
			return Copy.t("cruce.objetivo_revisar_flecha")
		"rastro":
			return Copy.t("cruce.objetivo_buscar_huellas")
		"atender":
			return Copy.t("llamada_mariana.objetivo_atender")
		"casilla":
			return ruta.casilla.indicacion()
		"salir":
			return Copy.t("busqueda.objetivo_buscar_balizas")
		"auxilio":
			return (
				Copy.t("auxilio.objetivo_denunciar_vales")
				if datos.get("advertida", false)
				else Copy.t("auxilio.objetivo_pedir_ayuda")
			)
		"regresar":
			if datos.get("advertida", false):
				return Copy.t("auxilio.objetivo_volver_con_pruebas")
			if datos.get("casas", false) and not datos.get("visita", false):
				return Copy.t("auxilio.objetivo_pasar_por_kiosco")
			return Copy.t("auxilio.objetivo_volver")
		"resolver":
			return Copy.t("decision.objetivo_decidir")
		"resguardar":
			return Copy.t("decision.objetivo_con_patrulla")
		"amanece":
			return (
				Copy.t("retirada.puerta_camioneta") if datos.get("entro", false) else Copy.t("retirada.motor_encendido")
			)
		"umbral":
			return Copy.t("amanecer.objetivo_revisar_marco")
		"noticias":
			return Copy.t("amanecer.objetivo_atender")
		"reencuentro":
			return Copy.t("parte_manana.objetivo_atender_sergio")
		"firmar":
			return Copy.t("parte_manana.objetivo_firmar")
	return ""


func _falta_tanque() -> String:
	for boca in j.tareas.BOCAS:
		if not j.tareas.medidas.has(boca):
			return Copy.t("relevo.falta_tanque", {"tanque": j.tareas.NOMBRE_BOCA[boca]})
	return Copy.t("venta.pista_planilla")


## La tercera vuelta de una pista: quien está en la caja lo dice en voz alta y, si
## nadie puede ayudar, se recuerda dónde mirar. En el clímax no hay empujones.
func _empujon() -> String:
	# En el turno la vuelta repite la próxima tarea concreta de la lista, no el título.
	if paso == "limpiar" and tiempo_paso >= 50.:
		return _ayuda_turno()
	if tiempo_paso < 96. or despedida != "" or fase in ["amenaza", "decision", "salida"]:
		return ""
	if paso == "sobre":
		return Copy.t("encargo.sergio_sobre")
	if paso == "tanques":
		return Copy.t("relevo.sergio_tapas") if j.tareas.medidas.size() < 2 else Copy.t("relevo.sergio_planilla")
	if paso != "limpiar" and tiempo_paso >= 120. and vueltas % 2 == 0:
		return _atajo_mapa(Copy.t("libreta.pista_perdido"))
	return ""


# Una sola pista. Si Nico ya tomó una herramienta, seguir esa tarea aunque
# haya empezado por el final de la lista.
func _ayuda_turno() -> String:
	var t = j.tareas
	var mano = j.objetos.mano
	if mano and mano == t.caja and not t.hecho.reponer:
		return Copy.t("libreta.reponer")
	var lavando: bool = mano and mano.get_meta("id", "") in ["balde", "trapeador"]
	if not t.hecho.basura and not (lavando and not t.hecho.trapear):
		return Copy.t("libreta.bolsas")
	if not t.hecho.trapear:
		if t.humedo > 0:
			return Copy.t("libreta.trapear")
		if t.balde_agua:
			return Copy.t("libreta.mojar")
		return Copy.t("libreta.limpieza")
	if not t.hecho.reponer:
		return Copy.t("libreta.reponer")
	return _indicacion()


func ronda():
	var filas := PackedStringArray([_atajo_mapa(_indicacion())])
	if fase == "regreso" and not datos.get("almorzo", false):
		filas.append(_atajo_mapa(Copy.t("regreso.almuerzo")))
	if _puede_verificar():
		filas.append(Copy.t("verificar_corte.pista_llamar"))
	if fase == "siesta":
		for fila in siesta.pendientes():
			filas.append(fila)
	if paso == "limpiar":
		filas.clear()
		for t in j.tareas.TAREAS:
			if t[2] == "turno":
				var marca := "[x]  " if j.tareas.hecho[t[0]] else "[ ]  "
				filas.append(marca + t[1] + "  " + j.tareas.avance(t[0]))
	elif paso == "tanques":
		if j.tareas.medidas.size() < 2:
			filas.append(Copy.t("relevo.ubicacion_medidores"))
		for boca in j.tareas.medidas:
			filas.append(j.tareas.NOMBRE_BOCA[boca] + "   " + j.tareas.NIVELES[boca])
	elif fase in NOCHE or fase in ["ruben", "amanecer"]:
		filas.append(registro())
		if fase == "comprobar" and not datos.get("huella", false):
			filas.append(Copy.t("cruce.objetivo_buscar_huellas"))
		if ruta.recogido and not datos.get("entrego", false):
			filas.append(Copy.t("busqueda.delfin_en_bolsillo"))
	elif datos.has("libro"):
		filas.append(Copy.t("regreso.nota_patente"))
	if paso == "limpiar":
		var pista := _ayuda_turno()
		if pista != "":
			filas.append(pista)
	j.ver("ronda", Copy.t("libreta.titulo_pendientes") + "   /   " + j.hud.reloj.text, "\n\n".join(filas))

	j.hud.volver.text = _atajo_mapa(Copy.t("libreta.ir_diario"))


func diario():
	var notas := PackedStringArray([Copy.t("libreta.casa")])
	if fase != "manana":
		notas.append(Copy.t("libreta.familia"))
	if datos.has("libro"):
		notas.append(Copy.t("libreta.libro"))
	if HORAS.keys().find(fase) >= HORAS.keys().find("turno"):
		notas.append(Copy.t("libreta.turno"))
	if datos.get("cinta", false):
		notas.append(Copy.t("libreta.cinta") if vio_bici() else Copy.t("libreta.cinta_anterior"))
	if datos.get("huella", false):
		notas.append(Copy.t("libreta.huellas"))
	if datos.get("auto_noche", false):
		notas.append(Copy.t("vigilia.diario_camara") if datos.get("camara_noche", false) else Copy.t("vigilia.diario"))
	j.ver("diario", Copy.t("libreta.titulo"), "\n\n".join(notas))
	j.hud.volver.text = _atajo_mapa(Copy.t("libreta.ir_tareas"))


func registro() -> String:
	var filas := PackedStringArray()
	if datos.get("anotada", false) or datos.has("chapa"):
		filas.append(Copy.t("libreta.registro_camioneta"))
	for id in VISITAS:
		if not datos.has(id):
			continue
		# Guardados 2.1 solo traían el destino, salvo el testigo que sí tiene respuesta.
		var indicacion: String
		if id == "ruben":
			indicacion = Copy.t("ruben.registro")
		elif datos.get("flecha_" + id, not datos.get("testigo", true) if id == "aviso" else datos[id]):
			indicacion = Copy.t("libreta.indicar_flecha")
		elif id == "matrimonio":
			indicacion = Copy.t("libreta.indicar_ruta")
		elif id == "aviso":
			indicacion = Copy.t("libreta.viajero_avisado")
		else:
			indicacion = Copy.t("libreta.indicar_kiosco")
		filas.append(HORAS[id] + "   " + Autos.DATOS[id][0] + "   " + indicacion)
	if datos.get("auto_noche", false):
		filas.append(Copy.t("vigilia.registro"))
	return "\n".join(filas)


var mapa


func croquis():
	if not mapa:
		mapa = preload("res://desvio_mapa.gd").new()
		j.hud.panel.add_child(mapa)
	j.ver("desvio_mapa", "", "")
	mapa.abrir(j, fase != "manana" and (fase != "pueblo" or paso == "cantera"))


func celular():
	if not pasado.atender():
		j.celular.abrir()


## El vidrio y la chapa son dos blancos físicos de la misma conversación.
func atiende_ventanilla() -> bool:
	return (
		fase in VISITAS
		or fase in ["amenaza", "decision", "vial", "cartel", "salida"]
		or (fase == "amanecer" and paso == "reencuentro")
	)


func texto(id: String) -> String:
	if id == "bandeja" and atiende_ventanilla():
		id = "ventana"
	if casa and id.begins_with("casa_"):
		return casa.texto(id)
	if siesta and siesta.texto(id) != "":
		return siesta.texto(id)
	if ambiente:
		var opcion: String = ambiente.texto26(id)
		if opcion != "":
			return opcion
	if fase == "amanecer":
		var especial: String = alba.texto(id)
		if especial != "":
			return especial
	if vigilia and vigilia.activo() and vigilia.texto(id) != "":
		return vigilia.texto(id)
	if (
		vida
		and (
			vida.calle.charlas.has(id)
			or id in ["vec_lito", vida.rutinas.CACHO]
			or (id == "vec_cliente" and vida.garita)
		)
	):
		return Copy.t("accion.hablar")
	if vida and vida.atiende(id):
		return vida.prompt()
	if fase == "turno" and id == "fijo" and ambiente.eco_disponible():
		return Copy.t("llamada_extrana.accion_atender")
	if fase in ["decision", "salida"] and id == "servicio" and elenco.asedio.dentro:
		return Copy.t("asedio.alguien_del_otro_lado")
	if fase == "salida" and id == "servicio" and cerrojo:
		return Copy.t("asedio.pasador_puesto")
	if paso == "respiro" and id == "servicio":
		return Copy.t("asedio.accion_trabar")
	if paso == "presion":
		if id == "servicio":
			return Copy.t("asedio.pasador_puesto") if cerrojo else Copy.t("asedio.accion_trabar")
		if id == "fijo":
			return Copy.t("asedio.linea_abierta") if linea_abierta else Copy.t("denuncia.accion_llamar")
		if id in ["ventana", "planilla_relevo", "hombre"]:
			return Copy.t("accion.escuchar")
		if id == "frente":
			return Copy.t("asedio.puerta_cerrada")
	if vidrio and vidrio.activo and vidrio.texto(id) != "":
		return vidrio.texto(id)
	if id == "desvio_chapa":
		return Copy.t("registro_camioneta.accion_leer_patente")
	if id == "desvio_auxilio":
		return auxilio.texto(id)
	if id.begins_with("desvio_"):
		return ruta.texto(id)
	if id in ["vec_kiosquera", "vec_mecanico", "sergio"]:
		return Copy.t("accion.hablar")
	if id == "planilla_relevo":
		if paso == "anotar_venta":
			return Copy.t("venta.accion_anotar")
		if paso == "anotar_chata":
			return Copy.t("registro_camioneta.accion_anotar")
		return Copy.t("parte_manana.accion_firmar") if fase == "amanecer" else Copy.t("accion.consultar_planilla")
	if id == "gom_libro":
		return Copy.t("regreso.accion_leer_libro")
	if id == "monitor":
		return (
			Copy.t("camara.accion_ver_grabacion")
			if paso in ["registro", "camara", "volver_parte", "volver_ruben"]
			else Copy.t("camara.accion_revisar")
		)
	if id == "fijo":
		if _llamar_a_casa():
			return Copy.t("movi.marcar_casa")
		if _puede_verificar():
			return Copy.t("verificar_corte.accion_llamar")
		if fase == "llamada" or (paso == "respiro" and segundos >= 12. and not datos.get("voz_atras", false)):
			return Copy.t("accion.atender_fijo")
		return Copy.t("accion.marcar_fijo")
	if id == "surtidor2":
		if paso == "surtidor":
			return Copy.t("venta.accion_cargar")
		if paso == "pico":
			return Copy.t("venta.accion_colgar_pico")
	if id == "caja" and paso == "caja":
		return Copy.t("venta.accion_cobrar")
	if id == "ticket" and paso == "ticket":
		return Copy.t("venta.accion_retirar_ticket")
	if id in ["radio", "radio_dial", "radio_volumen"] and paso == "radio":
		return Copy.t("matrimonio.accion_escuchar")
	if id == "ventana" or (id != "" and id == elenco.interlocutor()):
		if despedida != "":
			return Copy.t("accion.ver_partida")
		if id == "ventana" and (not atiende_ventanilla() or fase == "salida"):
			return Copy.t("mundo.accion.mirar_ventanilla")
		if id == "ventana" and fase in ["vial", "cartel", "clio", "familia"]:
			return Copy.t("accion.consultar_tarea")
		if fase == "amenaza" and j.edificio.puertas.frente.abierta:
			return Copy.t("ventanilla.cerrar")
		if not elenco.listo() or (fase == "amenaza" and aviso_pendiente):
			return Copy.t("ventanilla.llegando")
		if paso == "dar_parte":
			return Copy.t("ventanilla.parte")
		if paso == "volver_ruben":
			return Copy.t("ventanilla.ruben")
		if paso == "indicar":
			return Copy.t("venta.accion_entregar_ticket")
		if paso == "entrega_copia":
			return Copy.t("decision.accion_entregar_original")
		if fase == "decision":
			return Copy.t("accion.responder_al_hombre")
		if fase in VISITAS or fase in ["vial", "cartel", "amenaza"]:
			return (
				Copy.t("accion.atender_persona")
				if paso in ["cliente", "confirmar", "vial"]
				else Copy.t("ventanilla.pendiente")
			)
	return ""


func aviso(linea: String):
	if fase in ["amenaza", "decision", "salida"]:
		j.hud.aviso("")
		j.hud.aviso(linea, 4.0, 2)
	else:
		j.hud.aviso(linea, 5.0)


func hablar(nodo: String, actor: String, linea: String, opciones: Array):
	var nombre: String = (
		{
			"madre_fijo": Copy.t("movi.mama"),
			"feriante": Copy.t("feria.nombre"),
			"vec_lito": Copy.t("lito.nombre"),
			"vec_cliente": Copy.t("vecinos.pasajero"),
			"hermana": Copy.t("amanecer.nombre_mujer"),
			"sergio": "Sergio",
			"vec_kiosquera": "Elvira",
			"vec_mecanico": Copy.t("personaje.remisero"),
			"hombre": "Beto" if datos.get("conoce_beto", false) else Copy.t("personaje.hombre_chaleco"),
			"cliente": Copy.t("personaje.padre"),
			"don_oscar": "Oscar",
			"mariana": "Mariana",
			"ruben": "Rubén",
			"viajero": Copy.t("personaje.viajero"),
			"telefono": Copy.t("personaje.mujer"),
			"voz": Copy.t("retirada.nombre_desconocido"),
			"movil": Copy.t("personaje.destacamento"),
			"nico": "Nico"
		}
		. get(actor, "Nico")
	)
	if actor == "mariana" and not datos.has("nombre") and not datos.get("mariana_dia", false):
		nombre = Copy.t("personaje.chica_clio")
	if actor == "telefono" and nodo in ["elvira", "verifica"]:
		nombre = "Elvira"
	elif actor == "telefono" and datos.has("nombre"):
		nombre = "Mariana"
	h.hablar(
		"d/" + nodo,
		nombre,
		linea,
		opciones,
		"" if actor in ["voz", "telefono", "movil", "nico", "hermana", "feriante", "madre_fijo"] else actor
	)
	if nodo in ["fotos", "elvira1"]:
		preload("res://desvio_foto.gd").new().mostrar(self)


## El CRT deja de refrescarse si Nico está lejos. Pedir un cuadro nuevo
## con la camioneta estacionada y leerlo recién cuando terminó el dibujo.
func _grabar_playon():
	var camara: SubViewport = j.local._crt
	camara.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	if not activo or fase != "vial" or not is_instance_valid(camara):
		return
	var imagen := camara.get_texture().get_image()
	if imagen and not imagen.is_empty():
		_guardar_cuadro(imagen)


func _guardar_cuadro(imagen: Image):
	imagenes.vial = ImageTexture.create_from_image(imagen)
	cuadro_guardado = Marshalls.raw_to_base64(imagen.save_png_to_buffer())
	guardar()


# En partidas anteriores el cuadro de la tarde era toda la cinta.
func vio_bici() -> bool:
	return datos.get("vio_mirada", false) and datos.get("vio_timbre", false)


func hay_cinta() -> bool:
	return paso in ["registro", "camara", "volver_parte", "volver_ruben"] or datos.get("cinta", false)


func revisar_cinta():
	# Al volver a la caja durante la investigación, conservar la evidencia.
	mostrar_monitor(paso in ["registro", "camara", "volver_parte", "volver_ruben"])


func mover_cinta(sentido: int):
	if not cinta_en_pantalla:
		mostrar_monitor(true)
		return
	datos.toma = posmod(int(datos.get("toma", 0)) + sentido, 3)
	mostrar_monitor(true)


func mostrar_monitor(grabacion: bool):
	cinta_en_pantalla = grabacion and hay_cinta()
	if cinta_en_pantalla:
		var toma := clampi(int(datos.get("toma", 0)), 0, 2)
		if toma == 0:
			if imagenes.has("vial"):
				j.ver("monitor", Copy.t("camara.hora_surtidor"), "", imagenes.vial)
			else:
				# Las partidas anteriores a 2.7 no incluyen el cuadro del playón.
				j.ver("monitor", Copy.t("camara.titulo_grabacion"), Copy.t("camara.descripcion_camioneta"))
			j.hud.nota_cinta.text = Copy.t("camara.nota_playon")
		elif toma == 1:
			j.ver("monitor", Copy.t("camara.hora_timbre"), "", TIMBRE)
			j.hud.nota_cinta.text = Copy.t("camara.nota_timbre")
		else:
			j.ver("monitor", Copy.t("camara.hora_mirada"), "", MIRADA)
			j.hud.nota_cinta.text = Copy.t("camara.nota_mirada")
		if toma != 0:
			# Hay que comparar los dos instantes. Recordar el primero incluso
			# si Nico sale a consultar el libro o guarda y vuelve otro día.
			var marca := "vio_timbre" if toma == 1 else "vio_mirada"
			if not datos.get(marca, false):
				datos[marca] = true
				if paso in ["registro", "camara"] and vio_bici():
					datos.cinta = true
					objetivo("volver_parte" if paso == "registro" else "volver_ruben", false)
				else:
					guardar()
	else:
		var video = j.local._crt.get_texture() if j.local._crt else null
		j.ver("monitor", Copy.t("camara.titulo_en_vivo"), "" if video else Copy.t("camara.descripcion"), video)
	if hay_cinta():
		j.sonido.play_fx("clic", h.MONITOR)
		j.hud.volver.text = (
			Copy.t("camara.controles_volver_al_vivo") if cinta_en_pantalla else Copy.t("camara.controles_rebobinar")
		)
	elif fase == "ruben":
		j.hud.volver.text = Copy.t("camara.controles_hablar_con_ruben")


func _refugio():
	if datos.get("casas", false):
		j.gente.ubicar("mariana", Vector3(46.3, 0, 61.65), -1.57)


func accion(id: String) -> bool:
	if id == "feriante":
		feria.saludar()
		return true
	if id == "bandeja" and atiende_ventanilla():
		id = "ventana"
	if casa and id.begins_with("casa_"):
		return casa.accion(id)
	if siesta and siesta.accion(id):
		return true
	if ambiente and ambiente.accion26(id):
		return true
	if fase == "amanecer" and alba.accion(id):
		return true
	if vigilia and vigilia.activo() and vigilia.accion(id):
		return true
	if vida and vida.atiende(id):
		return vida.accion()
	if vida and vida.barrio(id):
		return true
	if fase in ["decision", "salida"] and id == "servicio" and elenco.asedio.dentro:
		aviso(Copy.t("asedio.alguien_del_otro_lado"))
		return true
	if fase == "salida" and id == "servicio" and cerrojo:
		aviso(Copy.t("asedio.pasador_puesto"))
		return true
	if fase == "decision" and id == "frente" and not j.edificio.puertas.frente.abierta:
		aviso(Copy.t("asedio.llave_puesta"))
		return true
	if paso in ["presion", "respiro"] and id == "servicio":
		var puerta: Dictionary = j.edificio.puertas.servicio
		if j.nico.position.x > 8.55 or puerta.moviendo or cerrojo:
			aviso(meta())
			return true
		if puerta.abierta:
			j.accion_puerta("servicio")
			if puerta.abierta:
				return true
		cerrojo = true
		var t := create_tween()
		if puerta.moviendo:
			t.tween_interval(.48)
		t.tween_property(pasador, "position:x", -.106, .18).set_trans(Tween.TRANS_SINE)
		t.tween_callback(func(): j.sonido.play_fx("clic", pasador.global_position))
		datos.cerrojo = true
		guardar()
		j.sonido.play_fx("chapa", puerta.area.global_position)
		aviso(meta())
		return true
	if paso == "presion" and id in ["ventana", "planilla_relevo", "hombre"]:
		aviso(meta())
		return true
	if vidrio.activo and vidrio.accion(id):
		return true
	if id == "desvio_chapa":
		datos.chapa = true
		aviso(Copy.t("registro_camioneta.pintura_patente"))
		guardar()
	elif id == "sobre_fotos" and paso == "sobre":
		j.paseo.estado = "llevando"
		j.paseo._actualizar()
		j.sonido.play_fx("papel", j.nico.position)
		ir("pueblo", "elvira")
	elif id == "sobre_fotos":
		aviso(meta())
	elif fase == "buscar" and datos.get("advertida", false) and id in ["vec_kiosquera", "mariana"]:
		if id == "mariana":
			hablar("visita", id, Copy.t("reencuentro.mariana_anota_patente"), [Copy.t("reencuentro.guardar_ticket")])
		else:
			hablar("patio", id, Copy.t("reencuentro.elvira_ofrece_te"), [Copy.t("kiosco.nico_agradece")])
	elif paso == "regresar" and datos.get("casas", false) and id in ["vec_kiosquera", "mariana"]:
		if id == "vec_kiosquera":
			hablar("patio", id, Copy.t("reencuentro.elvira_indica_patio"), [Copy.t("kiosco.nico_agradece")])
		elif ruta.recogido and not datos.get("entrego", false):
			hablar(
				"delfin",
				id,
				Copy.t("reencuentro.mariana_cruza_zanjon"),
				[Copy.t("reencuentro.nico_ofrece_delfin"), Copy.t("reencuentro.nico_vuelve_al_shop")]
			)
		else:
			hablar(
				"visita", id, Copy.t("reencuentro.mariana_cruza_zanjon"), [Copy.t("reencuentro.nico_vuelve_al_shop")]
			)
	elif id == "vec_kiosquera" and paso == "elvira":
		hablar(
			"fotos",
			id,
			Copy.t("kiosco.elvira_recibe_fotos"),
			[
				Copy.t("kiosco.nico_pide_revista"),
				Copy.t("kiosco.nico_pregunta_por_camioneta"),
				Copy.t("kiosco.nico_pregunta_por_hombre")
			]
		)
	elif id == "vec_mecanico" and paso == "mecanico":
		hablar(
			"remis",
			id,
			(
				Copy.t("remis.remisero_reconoce_a_beto")
				if datos.get("pregunto_chata", true)
				else Copy.t("remis.remisero_vuelve_del_telefono")
			),
			[
				Copy.t("remis.nico_pregunta_por_bici"),
				Copy.t("lito.preguntar_domicilio") if _conoce_lito() else Copy.t("remis.nico_pregunta_por_radio")
			]
		)
	elif id == "desvio_auxilio":
		if paso == "cantera":
			datos.cabina = true
			ir("regreso", "libro")
			aviso(_atajo_mapa(Copy.t("regreso.almuerzo")))
			auxilio.accion(id)
		elif paso == "auxilio":
			auxilio.descolgar(true)
			var parte := (
				Copy.t("auxilio.nico_informa_ticket")
				if datos.get("pista_ticket", false)
				else Copy.t("auxilio.nico_informa_clio")
			)
			if datos.get("advertida", false):
				parte = Copy.t("auxilio.nico_informa_vales")
			hablar("sos", "movil", Copy.t("auxilio.respuesta_destacamento"), [parte, Copy.t("auxilio.opcion_cortar")])
		else:
			return auxilio.accion(id)
	elif id == "gom_libro":
		datos.libro = true
		if paso == "libro":
			objetivo("devolver", false)
		j.ver("gom_libro", Copy.t("regreso.titulo_libro"), Copy.t("regreso.registro_cubiertas"))
	elif id == "sergio":
		sergio()
	elif id == "desvio_cartel":
		cartel_ruta()
	elif id == "desvio_huellas":
		# Mirarlas es opcional. Quien se agacha se lleva el dato y la nota en la libreta.
		datos.huella = true
		guardar()
		aviso(Copy.t("cruce.huella_ancha") if not _desviados() else Copy.t("cruce.marcas_finas"))
	elif id == "desvio_objeto":
		ruta.recoger()
		aviso(Copy.t("busqueda.reconocer_delfin"))
		guardar()
	elif id == "desvio_auto":
		if paso == "salir":
			j.sonido.play_fx("chapa", ruta.CLIO)
			datos.pista_ticket = datos.has("clio") and not datos.clio
			if datos.get("patrulla", false):
				_refugio()
				objetivo("regresar", false)
			else:
				objetivo("auxilio", false)
		var asiento := (
			Copy.t("busqueda.ticket_con_pista")
			if datos.get("pista_ticket", false)
			else Copy.t("busqueda.asiento_corrido")
		)
		if datos.get("patrulla", false):
			asiento += "\n\n" + Copy.t("telefono.movil_en_camino")
		j.ver("clio", Copy.t("busqueda.titulo_clio"), asiento)
	elif id.begins_with("desvio_"):
		return ruta.accion(id)
	elif id == "surtidor2":
		if paso == "surtidor":
			if fase == "familia":
				vidrio.preparar(elenco.auto_actual)
			demora = 6.0
			j.sonido.play_fx("surtidor", Vector3(3, 1, -10))
			objetivo("cargando")
		elif paso == "pico":
			vidrio.limpiar()
			j.playa.carga(1.0)
			objetivo("caja")
		else:
			aviso(meta())
	elif id == "surtidor1":
		aviso(Copy.t("accion.surtidor_fuera_de_servicio"))
	elif id == "caja" and paso == "caja":
		if cobro.intervenir(self):
			return true
		j.local.venta(true, false)
		j.sonido.play_fx("caja", j.nico.position)
		ambiente.al_cobrar()
		objetivo("ticket")
	elif id == "ticket" and paso == "ticket":
		j.local.venta(true, true)
		j.sonido.play_fx("papel", j.nico.position)
		objetivo("anotar_venta")
	elif id == "caja" or id == "planilla_relevo" or id == "ticket":
		if paso == "anotar_venta" and id == "planilla_relevo":
			_anotar()
			objetivo("indicar", false)
		elif paso == "anotar_chata" and id == "planilla_relevo":
			datos.anotada = true
			_anotar()
			objetivo("despedir", false)
		elif paso == "firmar" and id == "planilla_relevo":
			terminar()
		elif paso in ["registro", "volver_parte"] and id == "planilla_relevo":
			objetivo("volver_ruben" if datos.get("cinta", false) else "camara", false)
			j.ver("parte", Copy.t("ruben.registro_sin_carga"), registro())
		elif fase == "decision" and id == "planilla_relevo" and paso != "entrega_copia":
			hablar(
				"guardar",
				"nico",
				Copy.t("decision.nico_lee_parte"),
				[
					Copy.t("decision.opcion_esconder_copia"),
					Copy.t("decision.opcion_retener_hojas"),
					Copy.t("decision.opcion_postergar"),
					Copy.t("decision.opcion_firmar")
				]
			)
		else:
			ronda()
	elif id == "fijo":
		telefono()
	elif id == "monitor":
		revisar_cinta()
	elif id in ["radio", "radio_volumen", "radio_dial"] and paso == "radio":
		j.sonido.radio.estacion(0)
		j.sonido.radio.prendida(true)
		j.sonido.radio.interferencia(.55, 5.0)
		objetivo("dar_parte", false)
		j.ver("radio", Copy.t("matrimonio.titulo_boletin"), Copy.t("matrimonio.boletin"))
	elif id == "cafe":
		if j.utileria.servir_cafe():
			j.sonido.play_fx("cafe", j.nico.position)
	elif id == "lista":
		ronda()
	elif id == "ventana" or (id != "" and id == elenco.interlocutor()):
		if (
			fase in ["manana", "pueblo", "regreso", "turno", "relevo"]
			or (id == "ventana" and fase in ["vial", "cartel", "clio", "familia"])
		):
			aviso(meta())
		elif fase == "amenaza" and (aviso_pendiente or j.edificio.puertas.frente.abierta):
			aviso(meta())
		elif despedida == "" and elenco.listo():
			atender()
		else:
			aviso(meta())
	else:
		return false
	return true


func sergio():
	match paso:
		"sergio":
			hablar(
				"inicio",
				"sergio",
				Copy.t("encargo.sergio_pide_favor"),
				[
					Copy.t("encargo.nico_pregunta_por_elvira"),
					Copy.t("encargo.nico_pide_bici"),
					Copy.t("encargo.nico_pregunta_si_no_esta")
				]
			)
		"devolver":
			if datos.get("almorzo", false):
				hablar("cubiertas", "sergio", Copy.t("regreso.sergio_almuerzo"), [Copy.t("regreso.nico_almuerzo")])
			else:
				hablar(
					"cubiertas",
					"sergio",
					Copy.t("regreso.sergio_reconoce_cubiertas"),
					[Copy.t("regreso.nico_se_despide")]
				)
		"terminado":
			hablar("llega", "sergio", Copy.t("visita_beto.sergio_anuncia_beto"), [Copy.t("visita_beto.nico_responde")])
		"buscar_flecha", "confirmar":
			hablar(
				"confianza",
				"sergio",
				(
					Copy.t("cartel.sergio_indica_escuela")
					if not datos.get("consulto", false)
					else Copy.t("cartel.sergio_repite_camino")
				),
				[Copy.t("cartel.nico_confirma")]
			)
		"despedir":
			hablar(
				"relevo",
				"sergio",
				Copy.t("relevo.sergio_pide_anotar"),
				[Copy.t("relevo.nico_pregunta_por_corte"), Copy.t("relevo.nico_pide_bici")]
			)
		_:
			if not pasado.charla_sergio():
				aviso(meta())


func cartel_ruta():
	if paso == "buscar_flecha":
		hablar(
			"instalar",
			"nico",
			Copy.t("cartel.flecha_caida"),
			[Copy.t("cartel.opcion_enderezar"), Copy.t("cartel.opcion_revisar_tornillos")]
		)
	elif paso == "revisar" and ruta.corregido:
		_seguir_rastro(Copy.t("cruce.flecha_corregida"))
	elif paso == "revisar" or (fase in NOCHE + ["familia", "matrimonio", "clio", "ruben"] and not ruta.corregido):
		hablar(
			"torcida",
			"nico",
			Copy.t("cruce.con_mariposa_extra") if datos.get("repuesto", false) else Copy.t("cruce.flecha_movida"),
			[Copy.t("cruce.opcion_trabar"), Copy.t("cruce.opcion_conservar_prueba")]
		)
	else:
		aviso(Copy.t("cartel.camino_escuela"))


func _conoce_lito() -> bool:
	return (
		datos.get("cuaderno_lito", false)
		or datos.get("charla_lito", false)
		or (int(datos.get("temas_garita", 0)) & 2) != 0
	)


func _puede_verificar() -> bool:
	return (
		fase in ["cartel", "relevo", "familia"] and datos.get("desconfio", false) and not datos.get("verifico", false)
	)


func _opciones_vial() -> Array:
	var opciones := [Copy.t("visita_beto.nico_ofrece_llamar_sergio"), Copy.t("visita_beto.nico_pregunta_por_cantera")]
	_respuestas_vial.assign([Copy.t("visita_beto.beto_explica_corte"), Copy.t("visita_beto.beto_explica_auxilios")])
	# A Lito se le puede preguntar sólo por la tos. Eso no da el dato del viaje.
	if datos.get("cuaderno_lito", false) or int(datos.get("temas_lito", 0)) & 1:
		opciones.append(Copy.t("visita_beto.nico_pregunta_por_remis"))
		_respuestas_vial.append(Copy.t("visita_beto.beto_evade_pregunta"))
	if datos.get("foto_chata", false):
		opciones.append(Copy.t("preguntas_beto.nico_foto"))
		_respuestas_vial.append(Copy.t("preguntas_beto.beto_foto"))
	if int(datos.get("temas_vec_peaton", 0)) & 2:
		opciones.append(Copy.t("preguntas_beto.nico_horario"))
		_respuestas_vial.append(Copy.t("preguntas_beto.beto_horario"))
	if opciones.size() < 5 and int(datos.get("temas_vec_ciclista", 0)) & 2:
		opciones.append(Copy.t("preguntas_beto.nico_ciclista"))
		_respuestas_vial.append(Copy.t("preguntas_beto.beto_ciclista"))
	return opciones


func _por_kiosco() -> String:
	if datos.get("vio_flecha", false) and not ruta.corregido:
		return Copy.t("familia.nico_indica_kiosco") if fase == "familia" else Copy.t("mariana.nico_indica_kiosco")
	if datos.get("verifico", false):
		return (
			Copy.t("familia.nico_confirma_con_sodero") if fase == "familia" else Copy.t("mariana.nico_menciona_sodero")
		)
	return Copy.t("familia.nico_sugiere_kiosco") if fase == "familia" else Copy.t("mariana.nico_sugiere_kiosco")


func atender():
	if paso == "vial":
		hablar("vial", "hombre", Copy.t("visita_beto.beto_saluda"), _opciones_vial())
	elif paso == "confirmar":
		hablar(
			"confirmar",
			"hombre",
			Copy.t("despedida_beto.beto_pregunta_horario"),
			[Copy.t("despedida_beto.nico_queda_solo"), Copy.t("despedida_beto.nico_dice_que_son_dos")]
		)
	elif paso == "cliente":
		match fase:
			"familia":
				hablar(
					"familia", "cliente", Copy.t("familia.padre_pide_nafta"), [Copy.t("familia.nico_pregunta_destino")]
				)
			"matrimonio":
				hablar(
					"oscar",
					"don_oscar",
					Copy.t("matrimonio.oscar_pide_radio"),
					[Copy.t("matrimonio.nico_enciende_radio")]
				)
			"clio":
				hablar(
					"clio",
					"mariana",
					(
						Copy.t("mariana_dia.saluda_de_noche")
						if datos.get("mariana_dia", false)
						else Copy.t("mariana.pide_nafta")
					),
					[Copy.t("mariana.nico_ofrece_telefono"), Copy.t("mariana.nico_pregunta_por_delfin")]
				)
			"ruben":
				hablar(
					"ruben",
					"ruben",
					Copy.t("ruben.pregunta_por_flecha"),
					[
						(
							Copy.t("ruben.nico_avisa_cambio")
							if datos.get("vio_flecha", false)
							else Copy.t("ruben.nico_admite_colocacion")
						)
					]
				)
			"aviso":
				hablar(
					"ultimo",
					"viajero",
					Copy.t("viajero.encuentro_con_camioneta"),
					[Copy.t("viajero.nico_pide_avisar"), Copy.t("viajero.nico_remite_al_cartel")]
				)
			"amenaza":
				var pregunta := (
					Copy.t("regreso_beto.saludo_si_nico_solo")
					if datos.solo
					else Copy.t("regreso_beto.saludo_si_espera_sergio")
				)
				if datos.get("verifico", false):
					pregunta += " " + Copy.t("parte_manana.sergio_pregunta_por_sodero")
				var reclamo := (
					Copy.t("regreso_beto.nico_cuestiona_mentira")
					if datos.get("visita", false)
					else Copy.t("regreso_beto.nico_pregunta_por_mariana")
				)
				if datos.get("advertida", false):
					reclamo = Copy.t("regreso_beto.nico_reclama_por_senas")
				var respuestas := [reclamo, Copy.t("regreso_beto.nico_pregunta_que_quiere")]
				# Con el facón en el cinto, mostrarlo por el vidrio (facon.gd).
				if j.facon.opcion_amenaza() != "":
					respuestas.append(j.facon.opcion_amenaza())
				hablar("amenaza", "hombre", pregunta, respuestas)
	elif paso == "indicar":
		if fase == "familia":
			hablar(
				"ruta_familia",
				"cliente",
				Copy.t("familia.padre_pregunta_camino"),
				[Copy.t("familia.nico_indica_flecha"), _por_kiosco()]
			)
		else:
			hablar(
				"ruta_clio",
				"mariana",
				Copy.t("mariana.pregunta_camino"),
				[
					Copy.t("mariana.nico_confirma_flecha") if ruta.corregido else Copy.t("mariana.nico_indica_flecha"),
					_por_kiosco()
				]
			)
	elif paso == "dar_parte":
		hablar(
			"ruta_oscar",
			"don_oscar",
			Copy.t("matrimonio.oscar_pregunta_demoras"),
			[Copy.t("matrimonio.nico_indica_ruta"), Copy.t("matrimonio.nico_indica_desvio")]
		)
	elif paso == "volver_ruben":
		var reconocimiento := (
			Copy.t("ruben.pregunta_por_alambre") if datos.get("tuerca", false) else Copy.t("ruben.reconoce_a_beto")
		)
		var opciones := [Copy.t("ruben.nico_avisa_al_pueblo")]
		if vio_bici():
			opciones.append(Copy.t("ruben.nico_pregunta_por_bici"))
		hablar("duda", "ruben", reconocimiento, opciones)
	elif paso == "entrega_copia":
		j.sonido.play_fx("papel", h.VIDRIO)
		if datos.get("firmo_beto", false):
			hablar("original", "hombre", Copy.t("decision.beto_recibe_firma"), [Copy.t("decision.nico_exige_salida")])
		else:
			hablar("original", "hombre", Copy.t("decision.beto_pregunta_por_copia"), [Copy.t("decision.nico_disimula")])
	elif fase == "decision":
		hablar(
			"entregar",
			"hombre",
			Copy.t("regreso_beto.beto_pide_planilla"),
			[Copy.t("regreso_beto.nico_entrega_todo"), Copy.t("regreso_beto.nico_gana_tiempo")]
		)
	else:
		aviso(meta())


func _desviados() -> bool:
	return datos.get("familia", false) or datos.get("matrimonio", false) or datos.get("clio", false)


func casilla_resuelta():
	if paso != "casilla":
		return
	if datos.get("patrulla", false):
		objetivo("regresar")
	else:
		objetivo("auxilio")


# Sólo una vez que ya salió el móvil. La llamada nunca reemplaza la denuncia.
func _llamar_a_casa() -> bool:
	return (
		fase in ["buscar", "aviso", "comprobar"] and datos.get("patrulla", false) and not datos.has("llamada_fijo_casa")
	)


func telefono():
	if _llamar_a_casa():
		j.sonido.descolgar()
		hablar(
			"casa_por_fijo",
			"madre_fijo",
			Copy.t("movi.despierta") if datos.get("promesa_mama", false) else Copy.t("movi.dormida"),
			[Copy.t("movi.contar"), Copy.t("movi.callar")]
		)
		return
	if _puede_verificar():
		j.sonido.descolgar()
		hablar(
			"verifica",
			"telefono",
			Copy.t("verificar_corte.elvira_confirma_sodas"),
			[Copy.t("verificar_corte.nico_agradece")]
		)
		return
	if paso == "respiro":
		if segundos < 12. or datos.get("voz_atras", false):
			aviso(meta())
			return
		j.sonido.descolgar()
		hablar("segundo", "voz", Copy.t("retirada.aviso_dos_personas"), [Copy.t("retirada.nico_pregunta_quien_habla")])
		return
	if fase == "turno" and ambiente.atender_eco():
		return
	if paso == "presion":
		if linea_abierta:
			aviso(meta())
			return
		hablar(
			"linea",
			"movil",
			(
				Copy.t("asedio.destacamento_vuelve_a_llamar")
				if datos.get("patrulla", false)
				else Copy.t("asedio.destacamento_oye_bajo")
			),
			[Copy.t("asedio.nico_pide_ayuda"), Copy.t("denuncia.colgar_en_silencio")]
		)
	elif paso == "atender":
		j.sonido.descolgar()
		if datos.get("advertida", false):
			var pedido := (
				Copy.t("mariana_a_salvo.nico_ya_aviso")
				if datos.get("patrulla", false)
				else Copy.t("mariana_a_salvo.nico_pide_avisar")
			)
			hablar(
				"a_salvo",
				"telefono",
				(
					Copy.t("mariana_a_salvo.siguio_flecha_corregida")
					if datos.get("flecha_clio", false)
					else Copy.t("mariana_a_salvo.llego_al_kiosco")
				),
				[pedido, Copy.t("mariana_a_salvo.nico_pregunta_destino")]
			)
			return
		var linea := Copy.t("llamada_mariana.siguio_flecha") if datos.clio else Copy.t("llamada_mariana.fue_por_kiosco")
		hablar(
			"llamada",
			"telefono",
			linea,
			[Copy.t("llamada_mariana.nico_pregunta_porton"), Copy.t("llamada_mariana.nico_pregunta_si_esta_sola")]
		)
	elif fase == "decision":
		if datos.get("denuncia", false):
			aviso(meta())
			return
		hablar(
			"llamar",
			"movil",
			(
				Copy.t("denuncia.patrulla_en_camino")
				if datos.get("patrulla", false)
				else Copy.t("denuncia.destacamento_responde")
			),
			[Copy.t("denuncia.nico_da_patente"), Copy.t("denuncia.colgar_en_silencio")]
		)
	elif fase in ["buscar", "aviso", "amenaza", "comprobar"] or paso == "volver_ruben":
		if datos.get("patrulla", false):
			aviso(Copy.t("telefono.movil_en_camino"))
			return
		var antes := fase == "comprobar" or paso == "volver_ruben"
		hablar(
			"temprano",
			"movil",
			Copy.t("telefono.saludo_preventivo") if antes else Copy.t("telefono.responde_destacamento"),
			[
				Copy.t("telefono.nico_denuncia_desvio") if antes else Copy.t("telefono.nico_pide_movil"),
				Copy.t("telefono.colgar")
			]
		)
	elif fase in ["matrimonio", "clio", "ruben", "comprobar"] and not datos.get("elvira", false):
		hablar("elvira", "telefono", Copy.t("telefono.elvira_ultimo_micro"), [Copy.t("telefono.nico_pide_aviso")])
	else:
		aviso(Copy.t("telefono.linea_ocupada"))


func responder(nodo: String, i: int):
	if nodo == "casa_por_fijo":
		datos.llamada_fijo_casa = i
		datos.llamo_mama = true
		guardar()
		hablar(
			"colgar_mama",
			"madre_fijo",
			Copy.t("movi.luz") if i == 0 else Copy.t("movi.desconfiar"),
			[Copy.t("movi.cuelgo")]
		)
		return
	if nodo == "colgar_mama":
		aviso(meta())
		return
	if nodo.begins_with("feria_"):
		feria.responder(nodo, i)
		return
	if nodo.begins_with("casa_"):
		casa.responder(nodo, i)
		return
	if nodo.begins_with("pasado_"):
		pasado.responder(nodo, i)
		return
	if nodo in ["vuelto", "rollo"]:
		cobro.responder(self, nodo, i)
		return
	if nodo.begins_with("barrio_"):
		vida.responder_barrio(nodo, i)
		return
	if nodo.begins_with("rutina_"):
		vida.rutinas.responder(nodo, i)
		return
	if nodo.begins_with("alba_"):
		alba.responder(nodo, i)
		return
	if nodo.begins_with("siesta_") or nodo.begins_with("mariana_dia"):
		siesta.responder(nodo, i)
		return
	if nodo.begins_with("facon_"):
		j.facon.responder(nodo, i)
		return
	match nodo:
		"inicio":
			hablar(
				"mandado",
				"sergio",
				(
					Copy.t("encargo.sergio_confirma_kiosco")
					if i == 2
					else Copy.t("encargo.sergio_da_indicaciones") if i == 0 else Copy.t("encargo.sergio_presta_bici")
				),
				[Copy.t("encargo.nico_promete_devolverla")]
			)
		"mandado":
			objetivo("sobre")
		"fotos":
			datos.pregunto_chata = i != 0
			j.paseo.estado = "dado"
			j.paseo._actualizar()
			hablar(
				"elvira1",
				"vec_kiosquera",
				(
					Copy.t("kiosco.elvira_reconoce_hombre")
					if i == 2
					else (
						Copy.t("kiosco.elvira_guarda_revista") if i == 0 else Copy.t("kiosco.elvira_reconoce_camioneta")
					)
				),
				[Copy.t("kiosco.nico_pregunta_por_cantera") if i != 0 else Copy.t("kiosco.nico_pregunta_por_club")]
			)
		"elvira1":
			hablar(
				"vecino",
				"vec_kiosquera",
				(
					Copy.t("kiosco.elvira_indica_remis")
					if datos.get("pregunto_chata", true)
					else Copy.t("kiosco.elvira_confirma_club")
				),
				[
					(
						Copy.t("kiosco.nico_agradece")
						if datos.get("pregunto_chata", true)
						else Copy.t("kiosco.nico_confirma_remis")
					)
				]
			)
		"vecino":
			objetivo("mecanico")
		"remis":
			hablar(
				"huella",
				"vec_mecanico",
				(
					Copy.t("remis.remisero_indica_camino")
					if i == 0
					else Copy.t("lito.indicar_casa") if _conoce_lito() else Copy.t("remis.vecino_indica_casa")
				),
				[Copy.t("remis.nico_agradece")]
			)
		"huella":
			objetivo("cantera")
		"cubiertas":
			ir("siesta", "chiquito")
		"llega":
			datos.conoce_beto = true
			ir("vial", "vial")
		"verifica":
			datos.verifico = true
			guardar()
			aviso(meta())
		"vial":
			datos.desconfio = i != 0
			hablar("vial2", "hombre", _respuestas_vial[i], [Copy.t("visita_beto.nico_pregunta_por_salida")])
		"vial2":
			hablar(
				"favor",
				"hombre",
				Copy.t("visita_beto.beto_indica_silos") + " " + Copy.t("visita_beto.beto_entrega_mariposa"),
				[Copy.t("visita_beto.nico_acepta")]
			)
			mariposa.show()
			j.gente.gesto("hombre", "pedir")
		"confianza":
			datos.consulto = true
			guardar()
			aviso(meta())
		"favor":
			datos.repuesto = true
			j.sonido.cuerpo("clic")
			ir("cartel", "buscar_flecha")
			if _puede_verificar():
				aviso(Copy.t("verificar_corte.pista_llamar"))
		"instalar":
			if i == 1:
				datos.tuerca = true
				hablar(
					"ajustar",
					"nico",
					Copy.t("cartel.con_repuesto") if datos.get("repuesto", false) else Copy.t("cartel.una_mariposa"),
					[Copy.t("cartel.accion_ajustar")]
				)
			else:
				instalar()
		"ajustar":
			instalar()
		"confirmar":
			datos.solo = i == 0
			ir("relevo", "tanques")
		"relevo":
			hablar(
				"chau",
				"sergio",
				Copy.t("relevo.sergio_explica_corte") if i == 0 else Copy.t("relevo.sergio_pide_dejarla_bajo_techo"),
				[Copy.t("relevo.nico_se_despide")]
			)
		"chau":
			if not pasado.cierre_sergio():
				ir("familia", "cliente")
		"familia":
			hablar("cargar", "cliente", Copy.t("familia.padre_cuenta_viaje"), [Copy.t("familia.nico_ofrece_cargar")])
		"cargar", "nombre":
			objetivo("surtidor")
		"clio":
			datos.nombre = true
			datos.fijo = i == 0
			hablar(
				"nombre",
				"mariana",
				Copy.t("mariana.explica_llamada") if i == 0 else Copy.t("mariana.recuerda_regalo"),
				[Copy.t("mariana.nico_anota_telefono")]
			)
		"ruta_familia":
			despedir("matrimonio", i == 0)
		"oscar":
			objetivo("radio")
		"ruta_oscar":
			despedir("clio", i == 1)
		"ruta_clio":
			# Las partidas viejas conservan la llamada y el Clio si ya habían elegido.
			datos.advertida = i == 1 or ruta.corregido
			despedir("ruben", i == 0)
		"ruben":
			hablar("mentira", "ruben", Copy.t("ruben.describe_chaleco"), [Copy.t("ruben.nico_busca_patente")])
		"mentira":
			objetivo("registro")
		"duda", "bici_beto":
			datos.conoce_beto = true
			if i == 1 and nodo == "duda":
				hablar("bici_beto", "ruben", Copy.t("ruben.beto_pregunto"), [Copy.t("ruben.nico_avisa_al_pueblo")])
			else:
				despedir("comprobar", false)
		"torcida":
			if i == 0:
				ruta.orientar(true)
			if paso == "revisar":
				_seguir_rastro()
			else:
				datos.vio_flecha = true
				guardar()
		"a_salvo":
			datos.casas = true
			if i == 0:
				datos.patrulla = true
				datos.llamo_shop = true
			var noticia := Copy.t("mariana_a_salvo.sin_testigos")
			if datos.get("familia", false):
				noticia = Copy.t("mariana_a_salvo.familia_en_kiosco")
			elif datos.get("matrimonio", false):
				noticia = Copy.t("mariana_a_salvo.matrimonio_en_kiosco")
			if datos.get("familia", false) or datos.get("matrimonio", false):
				hablar(
					"interrumpe",
					"telefono",
					noticia,
					[
						(
							Copy.t("mariana_a_salvo.nico_pide_hablar_con_padre")
							if datos.get("familia", false)
							else Copy.t("mariana_a_salvo.nico_pide_hablar_con_oscar")
						)
					]
				)
			else:
				hablar("rastro_radio", "telefono", noticia, [Copy.t("mariana_a_salvo.nico_pregunta_por_radio")])
		"interrumpe":
			hablar(
				"rastro_radio",
				"telefono",
				Copy.t("mariana_a_salvo.elvira_sube_volumen"),
				[Copy.t("mariana_a_salvo.nico_pregunta_por_radio")]
			)
		"rastro_radio":
			hablar(
				"ir_casilla",
				"telefono",
				Copy.t("mariana_a_salvo.mensaje_sobre_vales"),
				[Copy.t("mariana_a_salvo.nico_va_a_investigar")]
			)
		"ir_casilla":
			ir("buscar", "casilla")
		"llamada":
			hablar(
				"llamada2",
				"telefono",
				(
					Copy.t("llamada_mariana.mariana_confirma_porton")
					if i == 0
					else Copy.t("llamada_mariana.mariana_ve_camioneta")
				),
				[Copy.t("llamada_mariana.nico_indica_alambrado"), Copy.t("llamada_mariana.nico_pide_esperar")]
			)
		"llamada2":
			datos.casas = i == 0
			j.sonido.play_fx("chapa", h.FIJO)
			hablar(
				"llamada3",
				"telefono",
				Copy.t("llamada_mariana.mariana_cuelga") if i == 0 else Copy.t("llamada_mariana.mariana_deja_tubo"),
				[Copy.t("llamada_mariana.nico_sin_respuesta")]
			)
		"llamada3":
			ir("buscar", "salir")
		"sos", "temprano":
			if i == 0:
				datos.patrulla = true
				datos.llamo_shop = nodo == "temprano"
			if nodo == "sos":
				auxilio.descolgar(false)
				_refugio()
				objetivo("regresar")
			elif i == 0 and paso == "auxilio":
				_refugio()
				objetivo("regresar")
			else:
				guardar()
				aviso(meta())
		"delfin", "visita":
			datos.visita = true
			if nodo == "delfin" and i == 0:
				datos.entrego = true
				hablar(
					"patio",
					"mariana",
					Copy.t("reencuentro.mariana_recuerda_regalo"),
					[Copy.t("reencuentro.nico_vuelve_al_shop")]
				)
			guardar()
		"elvira":
			datos.elvira = true
			guardar()
		"ultimo":
			datos.testigo = i == 0
			despedir("amenaza", i == 1)
		"amenaza":
			if i == 2:
				j.facon.amenazar()
				return
			if i == 0 and datos.get("advertida", false):
				hablar(
					"exige",
					"hombre",
					Copy.t("regreso_beto.beto_menciona_kiosco"),
					[Copy.t("regreso_beto.nico_pregunta_por_registro")]
				)
				return
			hablar(
				"exige",
				"hombre",
				(
					(
						Copy.t("regreso_beto.beto_niega_aviso")
						if datos.get("visita", false)
						else Copy.t("regreso_beto.beto_exige_anotar")
					)
					if i == 0
					else Copy.t("regreso_beto.beto_dicta_parte")
				),
				[Copy.t("regreso_beto.nico_pregunta_por_registro")]
			)
		"exige":
			hablar(
				"prueba",
				"hombre",
				Copy.t("regreso_beto.beto_describe_birome"),
				[Copy.t("regreso_beto.nico_pide_esperar")]
			)
		"prueba":
			ir("decision", "resolver")
		"linea":
			if elenco.asedio.resultado == "robo":
				return
			if i == 0:
				linea_abierta = true
				datos.linea_abierta = true
				datos.denuncia = true
				datos.patrulla = true
				guardar()
			aviso(meta())
		"llamar":
			if i == 0:
				if not datos.get("denuncia", false) and paso == "resolver":
					impaciencia = minf(impaciencia, 33.)
				datos.patrulla = true
				datos.denuncia = true
				if paso in ["presion", "entrega_copia"]:
					guardar()
					aviso(meta())
				else:
					objetivo("resguardar")
			else:
				aviso(meta())
		"segundo":
			datos.voz_atras = true
			guardar()
			aviso(meta())
		"entregar":
			if i == 0:
				hablar(
					"completa",
					"hombre",
					Copy.t("regreso_beto.beto_recibe_hojas"),
					[Copy.t("regreso_beto.nico_cierra_ventanilla")]
				)
			else:
				aviso(meta())
		"completa":
			resolver(false)
		"guardar":
			if i == 2:
				aviso(meta())
				return
			datos.firmo_beto = i == 3
			datos.copia = i in [0, 3]
			j.sonido.play_fx("papel", h.FIJO)
			if datos.copia:
				# Sólo al separar las hojas, nunca por volver a abrir el diálogo.
				impaciencia = minf(impaciencia, 27.)
				objetivo("entrega_copia")
			else:
				_preparar_presion()
				objetivo("presion")
		"original":
			resolver(true)


# Las huellas ya no frenan la noche. Nico las ve de reojo y la historia sigue.
func _seguir_rastro(previo := ""):
	var linea := previo
	if not datos.get("huella", false):
		linea = (linea + "  " if linea != "" else "") + Copy.t("cruce.huellas_de_reojo")
	if linea != "":
		aviso(linea)
	objetivo("luces", false)


func _montar_pasador():
	var hoja: Node3D = j.edificio.puertas.servicio.hoja
	var y := 1.42
	j.g.box(hoja, Vector3(.18, y, -.065), Vector3(.35, .106, .023), "#4a433d")
	for x in [.065, .22]:
		j.g.box(hoja, Vector3(x, y, -.099), Vector3(.035, .078, .062), "#736d60")
	pasador = Node3D.new()
	hoja.add_child(pasador)
	j.g.box(pasador, Vector3(.194, y, -.097), Vector3(.35, .039, .037), "#d9b982")
	j.g.box(pasador, Vector3(.335, y, -.129), Vector3(.033, .038, .089), "#c19764")
	j.g.box(pasador, Vector3(.335, y - .03, -.17), Vector3(.048, .107, .045), "#7e4429")


func _impacientar(dt: float):
	# Hasta que arranca el forcejeo, leer y elegir respuesta dan el mismo respiro.
	var antes := impaciencia
	impaciencia += dt
	if antes < 12. and impaciencia >= 12.:
		j.sonido.play_fx("nudillos", h.VIDRIO)
		j.gente.gesto("hombre", "pedir")
		aviso(Copy.t("asedio.voz_llama_a_nico"))
	if antes < 27. and impaciencia >= 27.:
		j.gente.gesto("hombre", "buscar_adentro")
		j.sonido.play_fx("puerta_tension", h.VIDRIO)
		aviso(Copy.t("asedio.voz_tras_el_vidrio"))
	if impaciencia >= 45.:
		if j.lectura != "":
			j.cerrar()
		_preparar_presion()
		objetivo("presion")


func _preparar_presion():
	presion = 0.0
	espera_lateral = 0.0
	estado_asedio = ""
	_emergencia(true)
	cerrojo = datos.get("cerrojo", false)
	linea_abierta = datos.get("linea_abierta", false)
	pasador.position.x = -.106 if cerrojo else 0.
	elenco.presionar()


func _forcejeo(dt: float):
	if not elenco.en_puerta:
		return
	presion += dt
	if presion - dt <= 0:
		if j.lectura != "":
			j.cerrar()
		j.perro.ladrar_hacia(Vector3(0, 1, -4), 2)
		aviso(meta())
	if presion >= 1.5 and presion - dt < 1.5:
		j.sonido.play_fx("puerta_tension", Vector3(0, 1, -4))
		aviso(Copy.t("asedio.picaporte"))
	if presion >= 3.0 and presion - dt < 3.0:
		elenco.rodear()
		if not cerrojo and not linea_abierta:
			aviso(meta())
		ambiente.aviso26()
	if not elenco.en_lateral:
		return
	espera_lateral += dt
	if espera_lateral - dt <= 0:
		if j.lectura != "":
			j.cerrar()
		j.perro.ladrar_hacia(Vector3(8.55, 1, 2), 2)
		aviso(meta())
	var asedio = elenco.asedio
	var resultado: String = asedio.avanzar(
		dt, cerrojo, linea_abierta, datos.get("patrulla", false), datos.get("testigo", false)
	)
	j.facon.asedio(asedio, dt)
	siesta.defensa()
	if asedio.dentro:
		datos.entro = true
	if asedio.estado != estado_asedio:
		estado_asedio = asedio.estado
		if estado_asedio == "entra":
			if j.lectura != "":
				j.cerrar()
			aviso(meta())
	if resultado.is_empty() or j.ui.modo != "":
		return
	if j.lectura != "":
		j.cerrar()
	datos.robo = resultado == "robo"
	if datos.robo and datos.get("copia", false):
		aviso(Copy.t("retirada.copia_en_bolsillo"))
		resolver(true)
		return
	if datos.robo:
		aviso(Copy.t("asedio.hojas_robadas"))
	elif datos.get("testigo", false):
		aviso(Copy.t("retirada.bocina_testigo"))
	elif datos.get("patrulla", false):
		j.sonido.play_fx("bocina", Vector3(8, 1, -15))
		aviso(Copy.t("retirada.bocina_patrulla"))
	else:
		j.clima.relampago(true)
	resolver(not datos.robo)


func _soltar_birome():
	if escribir and escribir.is_valid():
		escribir.kill()
	h.birome.transform = h.reposo_birome


func _acercar_birome(peso: float):
	var b = h.birome
	var hoja: Node3D = b.get_parent()
	var punta := Transform3D(Basis.from_euler(Vector3(1.14, -.62, .26)), Vector3(.066, -.080, -.161))
	var cerca: Transform3D = hoja.global_transform.affine_inverse() * j.nico.cam.global_transform * punta
	b.transform = h.reposo_birome.interpolate_with(cerca, peso)


func _anotar():
	_soltar_birome()
	j.sonido.play_fx("papel", h.FIJO)
	var b = h.birome
	escribir = create_tween()
	escribir.tween_method(_acercar_birome, 0., 1., .34).set_trans(Tween.TRANS_SINE)
	escribir.tween_callback(func(): j.sonido.cuerpo("clic"))
	escribir.tween_interval(.14)
	escribir.tween_method(_acercar_birome, 1., 0., .29).set_trans(Tween.TRANS_SINE)
	escribir.tween_property(b, "rotation:x", .38, .19)
	escribir.parallel().tween_property(b, "position", Vector3(.06, .064, -.09), .19)
	for i in 9:
		escribir.tween_property(b, "position", Vector3(.06 + .007 * (i % 2), .064, -.09 + .014 * i), .061)
	escribir.tween_property(b, "position", Vector3(.06, .124, .02), .17)
	escribir.tween_property(b, "transform", h.reposo_birome, .23)
	if paso == "anotar_venta":
		j.hud.aviso("")
		aviso(Copy.t("mariana.registro") if fase == "clio" else Copy.t("familia.registro"))
	else:
		aviso(Copy.t("registro_camioneta.asiento_planilla"))


func instalar():
	ruta.instalar()
	objetivo("confirmar")


func resolver(conservar: bool):
	datos.prueba = conservar
	j.sonido.play_fx("papel", h.FIJO)
	if datos.get("testigo", false):
		ambiente.volver()
	elif datos.get("denuncia", false):
		j.sonido.play_fx("motor", Vector3(-8, 0, -21))
	ir("salida", "amanece" if paso == "presion" else "respiro")


func _noticias_del_cruce() -> String:
	if datos.familia and datos.matrimonio:
		return (
			Copy.t("epilogo.regresa_familia") if datos.get("advertida", false) else Copy.t("epilogo.dos_autos_vacios")
		)
	if not datos.familia and not datos.matrimonio:
		return Copy.t("epilogo.viajeros_a_salvo")
	if datos.get("advertida", false):
		return Copy.t("epilogo.auto_verde") if datos.familia else Copy.t("epilogo.matrimonio")
	return Copy.t("epilogo.un_auto_vacio")


func terminar():
	var ayuda: bool = datos.get("patrulla", false)
	var salvo: bool = datos.get("casas", false) or ayuda
	var testigo: bool = datos.get("testigo", false)
	var pruebas: bool = datos.get("prueba", false)
	var firmado: bool = datos.get("firmo_beto", false)
	var declara: bool = datos.get("declaro", false)
	if firmado and not declara:
		pruebas = false
	if ayuda and pruebas:
		j.plano_final.variante = 1
		final = Copy.t("final_copia.titulo")
		ultimo = Copy.t("final_copia.relato") if datos.get("copia", false) else Copy.t("final_copia.conserva_duplicado")
	elif salvo or testigo:
		j.plano_final.variante = 2
		final = Copy.t("final_auto.titulo")
		ultimo = Copy.t("final_auto.relato")
	else:
		j.plano_final.variante = 3
		final = Copy.t("final_cartel.titulo")
		ultimo = Copy.t("final_cartel.relato")
	tarjetas.clear()
	if testigo:
		tarjetas.append(["06:35", Copy.t("epilogo.testimonio_auto_azul")])
	if not datos.get("casas", false) and not ayuda:
		tarjetas.append(["07:10", Copy.t("epilogo.hallazgo_en_tranquera")])
	tarjetas.append(["08:20", _noticias_del_cruce()])
	var remate := Copy.t("epilogo.resto_carbonico") if datos.get("robo", false) else Copy.t("epilogo.declaracion")
	if pruebas and ayuda:
		remate = (
			Copy.t("epilogo.ticket_y_planilla")
			if datos.get("pista_ticket", false)
			else Copy.t("epilogo.patente_registrada")
		)
		if datos.get("evidencia", false):
			remate = Copy.t("epilogo.copias_de_beto")
	elif pruebas:
		remate = Copy.t("epilogo.destino_planilla")
	if firmado:
		ultimo = Copy.t("epilogo.rectificacion") if declara else Copy.t("epilogo.declaracion_original")
		if not declara:
			remate = Copy.t("epilogo.factura_auxilios")
	elif datos.get("voz_atras", false) and datos.get("trabo_a_tiempo", false):
		ultimo = Copy.t("epilogo.marca_pasador")
	if datos.get("llamo_mama", false) or datos.get("aviso_mama", false) or datos.get("almorzo", false):
		var casa_final := [Copy.t("movi.copia"), Copy.t("movi.auto"), Copy.t("movi.cartel")]
		var en_casa: String = casa_final[j.plano_final.variante - 1]
		# El facón que volvió sin usarse lo guarda la madre.
		if j.facon.ropero() != "":
			en_casa += "\n\n" + j.facon.ropero()
		tarjetas.append(["09:10", en_casa])
	# Lo que quedó de la siesta: Chiquito rescatado (desvio_siesta.gd).
	tarjetas.append_array(siesta.epilogo())
	# Si el facón salió de la funda, la policía y el pueblo se enteran (facon.gd).
	if j.facon.epilogo() != "":
		tarjetas.append(["11:40", j.facon.epilogo()])
	tarjetas.append(["15 / 11", remate])
	if not h.ensayo:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(archivo()))
	h.etapa = "fin"
	j.sonido.tension("")
	var firma := Copy.t("epilogo.hoja_nueva") if datos.get("robo", false) else Copy.t("epilogo.firma_responsable")
	if datos.has("declaro"):
		firma = Copy.t("parte_manana.sin_observaciones")
		if datos.declaro:
			firma = (
				Copy.t("parte_manana.dos_firmas") if datos.get("consulto", false) else Copy.t("parte_manana.firma_nico")
			)
	j.ui.corte(j.hud.reloj.text, firma)
	cartel = 4.0
