extends Node
## Episodio 02. Conserva la interfaz del director original para el HUD, los sistemas físicos y el archivo.
const Copy = preload("res://copy.gd")
const Autos = preload("res://desvio_auto.gd")
const HORAS := {
	"manana": "10:37",
	"pueblo": "11:05",
	"regreso": "12:00",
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
var luz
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
const CON_PISTAS := ["sobre", "elvira", "mecanico", "cantera", "libro", "tanques", "lavar"]
var _respuestas_vial: Array[String] = []
var cartel := 0.0
var despedida := ""
var demora := 0.0
var aviso_pendiente := false
var imagenes := {}
var cuadro_guardado := ""
var cinta_en_pantalla := false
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
	# El autoguardado de este episodio nunca pisa el original.
	cfg.set_value("ruta", "partida", d)
	var nombre := ProjectSettings.globalize_path(archivo())
	if cfg.save(nombre + ".tmp") != OK or DirAccess.rename_absolute(nombre + ".tmp", nombre) != OK:
		j.hud.aviso(Copy.t("ruta2.error"))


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
		for sistema in [ruta, elenco, luz, auxilio, vidrio, ambiente, vida, alba]:
			j.mundo.add_child(sistema)
			sistema.montar(j)
		_montar_pasador()
		mariposa = Node3D.new()
		j.gente._actores.hombre.munecas[1].add_child(mariposa)
		mariposa.position = Vector3(0, -.095, .038)
		j.g.cyl(mariposa, Vector3.ZERO, .016, .029, "#aba38e", 8)
		for lado in [-1, 1]:
			j.g.box(mariposa, Vector3(.021 * lado, .008, 0), Vector3(.026, .021, .01), "#d1b992").rotation.z = lado * .52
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
			if imagen.load_png_from_buffer(Marshalls.base64_to_raw(cuadro)) == OK and imagen.get_size() == Vector2i(160, 120):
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
		if anterior.get("servicio", false) and not datos.get("cerrojo", false) and not j.edificio.puertas.servicio.abierta:
			j.accion_puerta("servicio")
		if anterior.frente != j.edificio.puertas.frente.abierta:
			j.accion_puerta("frente")
		if anterior.fase == "manana" and anterior.paso == "sergio" and datos.get("afuera", false):
			Entrada.ubicar(j)
		ir(anterior.fase, anterior.paso, true, anterior)
		return
	j.paseo.estado = "pedido"
	j.paseo._actualizar()
	datos.afuera = not ensayo
	ir("manana", "sergio", true)
	j.ui.relato(Copy.t("ruta2.titulo"), Copy.t("ruta2.intro"))
	cartel = -1.0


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
	if fase == "buscar":
		j.gente.ocultar("mariana")
	vidrio.limpiar()
	_soltar_birome()
	alba.fase("", "")
	mariposa.hide()
	for sistema in [luz, elenco, ruta, auxilio, ambiente, vida]:
		sistema.fase("")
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
	auxilio.fase(id)
	if id == "buscar" and (datos.get("advertida", false) or (siguiente == "regresar" and not datos.get("llamo_shop", false))):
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
			"turno":
				placa(Copy.t("ruta2.siesta"))
			"familia":
				placa(Copy.t("ruta2.solo"))
			"amanecer":
				placa(Copy.t("ruta2.luz"))


func objetivo(id: String, mostrar := true):
	paso = id
	tiempo_paso = 0.0
	recordar = 32.0 if id in CON_PISTAS or id in ["registro", "camara", "buscar_flecha", "revisar"] else 55.0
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
			cartel = 7.0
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
		aviso(Copy.t("ruta2.volver_dentro"))
	elif fase == "ruben":
		aviso(Copy.t("ruta2.ruben_sale"))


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
	if fase == "decision" and paso in ["resolver", "resguardar", "entrega_copia"] and j.ui.modo == "":
		_impacientar(dt)
	if not libre and not llega and paso != "presion":
		return
	# La chata puede estacionar mientras Nico está afuera. El corte espera
	# el regreso al salón, sin frenar al chofer en pleno movimiento.
	if llega and segundos < 13.5 and not _en_shop():
		segundos = minf(12.75, segundos + dt)
		recordar -= dt
		if recordar <= 0:
			aviso(Copy.t("ruta2.volver_dentro"))
			recordar = 18.0
		return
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
					aviso(Copy.t("ruta2.volver_dentro"))
					recordar = 35.0
				return
			ir(proxima, "cliente" if proxima != "comprobar" else "revisar")
		return
	if fase == "turno" and paso == "limpiar" and j.tareas.obligatorias("turno") and not j.objetos.mano:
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
		if not j.hud.tiempo > 0:
			j.hud.aviso(meta(), 4.0)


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
			return Copy.t("guia26.sobre2") if detalle else Copy.t("guia26.sobre")
		"elvira":
			return Copy.t("guia26.elvira2") if detalle else Copy.t("guia26.elvira")
		"mecanico":
			return Copy.t("guia26.mecanico2") if detalle else Copy.t("guia26.mecanico")
		"cantera":
			return Copy.t("guia26.cantera2") if detalle else Copy.t("guia26.cantera")
		"libro":
			return Copy.t("guia26.libro2") if detalle else Copy.t("guia26.libro")
		"tanques":
			if j.tareas.medidas.size() == 2:
				return Copy.t("guia26.anotar")
			return Copy.t("guia26.tanques2") if detalle else Copy.t("guia26.tanques")
		"lavar":
			return Copy.t("guia26.lavar2") if detalle else Copy.t("guia26.lavar")
	return _indicacion()


func _indicacion() -> String:
	if despedida != "":
		if despedida == "amenaza":
			return Copy.t("ruta2.volver_dentro")
		return Copy.t("ruta2.libre")
	match paso:
		"sergio":
			return Copy.t("ruta2.s1")
		"sobre":
			return Copy.t("ruta2.s2")
		"elvira":
			return Copy.t("ruta2.s3")
		"mecanico":
			return Copy.t("ruta2.s4")
		"cantera":
			return Copy.t("ruta2.s5")
		"libro":
			return Copy.t("ruta2.s6")
		"devolver":
			return Copy.t("ruta2.s7")
		"limpiar":
			return Copy.t("ruta2.s8")
		"terminado":
			return Copy.t("ruta2.s9")
		"vial":
			return Copy.t("ruta2.s10")
		"buscar_flecha":
			if tiempo_paso < 32. and not datos.get("consulto", false):
				return Copy.t("r23.consultar")
			return Copy.t("ruta2.s11")
		"confirmar":
			return Copy.t("ruta2.s12")
		"tanques":
			return Copy.t("ruta2.s13")
		"anotar_chata":
			return Copy.t("ruta2.birome")
		"respiro":
			if datos.get("voz_atras", false):
				return Copy.t("ep25.espera")
			if segundos >= 12.:
				return Copy.t("ep25.fijo")
			return Copy.t("ep25.puerta") if segundos > 3. and not cerrojo else Copy.t("ruta2.s37")
		"entrega_copia":
			return Copy.t("ruta2.pasar_avisado") if datos.get("denuncia", false) else Copy.t("ruta2.pasar")
		"presion":
			if elenco.asedio.dentro:
				return Copy.t("r23.dentro_linea") if linea_abierta else Copy.t("r23.dentro")
			if cerrojo:
				return Copy.t("ruta2.trabada")
			if linea_abierta:
				return Copy.t("ruta2.escucha")
			if presion < 3.:
				return Copy.t("ruta2.presion")
			return Copy.t("ruta2.puerta_avisado") if datos.get("denuncia", false) else Copy.t("ruta2.puerta")
		"despedir":
			return Copy.t("ruta2.s14")
		"cliente":
			if fase in ["familia", "clio"]:
				return Copy.t("ruta2.s15")
			if fase == "amenaza":
				if j.edificio.puertas.frente.abierta:
					return Copy.t("ruta2.cerrar_shop")
				return Copy.t("ruta2.s16")
			return Copy.t("ruta2.s17")
		"surtidor":
			return Copy.t("ruta2.s18")
		"cargando":
			return Copy.t("ruta2.s19")
		"lavar":
			return Copy.t("ruta2.lavar")
		"pico":
			return Copy.t("ruta2.s20")
		"caja":
			return Copy.t("ruta2.s21")
		"ticket":
			return Copy.t("ruta2.s22")
		"anotar_venta":
			return Copy.t("ruta2.anotar_clio") if fase == "clio" else Copy.t("ruta2.anotar_familia")
		"indicar":
			return Copy.t("ruta2.s23")
		"radio":
			return Copy.t("ruta2.s24")
		"dar_parte":
			return Copy.t("ruta2.s25")
		"registro":
			if tiempo_paso < 32.:
				return Copy.t("r23.comparar")
			return Copy.t("ruta2.s26")
		"camara":
			return Copy.t("r23.hora") if tiempo_paso < 32. else Copy.t("ruta2.s27")
		"volver_parte":
			return Copy.t("r23.falta_parte")
		"volver_ruben":
			return Copy.t("ruta2.s28")
		"revisar":
			if tiempo_paso < 32.:
				return Copy.t("r23.comprobar")
			return Copy.t("ruta2.s29")
		"rastro":
			return Copy.t("ruta2.s30")
		"atender":
			return Copy.t("ruta2.s31")
		"casilla":
			return ruta.casilla.indicacion()
		"salir":
			return Copy.t("ruta2.s32")
		"auxilio":
			return Copy.t("r23.cabina") if datos.get("advertida", false) else Copy.t("ruta2.s33")
		"regresar":
			if datos.get("advertida", false):
				return Copy.t("r23.volver")
			if datos.get("casas", false) and not datos.get("visita", false):
				return Copy.t("ruta2.parada")
			return Copy.t("ruta2.s34")
		"resolver":
			return Copy.t("ruta2.s35")
		"resguardar":
			return Copy.t("ruta2.s36")
		"amanece":
			return Copy.t("turno24.salida") if datos.get("entro", false) else Copy.t("ruta2.s37")
		"umbral":
			return Copy.t("alba.umbral")
		"noticias":
			return Copy.t("alba.noticias")
		"reencuentro":
			return Copy.t("alba.reencuentro")
		"firmar":
			return Copy.t("ruta2.s38")
	return ""


func ronda():
	var filas := PackedStringArray([_atajo_mapa(_indicacion())])
	if _puede_verificar():
		filas.append(Copy.t("foto26.pista"))
	if paso == "limpiar":
		filas.clear()
		for t in j.tareas.TAREAS:
			if t[2] == "turno":
				var marca := "[x]  " if j.tareas.hecho[t[0]] else "[ ]  "
				filas.append(marca + t[1] + "  " + j.tareas.avance(t[0]))
	elif paso == "tanques":
		filas.append(Copy.t("ruta2.varilla"))
		for boca in j.tareas.medidas:
			filas.append(j.tareas.NOMBRE_BOCA[boca] + "   " + j.tareas.NIVELES[boca])
	elif fase in NOCHE or fase in ["ruben", "amanecer"]:
		filas.append(registro())
		if ruta.recogido and not datos.get("entrego", false):
			filas.append(Copy.t("ruta2.delfin"))
	elif datos.has("libro"):
		filas.append(Copy.t("ruta2.pista"))
	if paso == "limpiar":
		if not j.tareas.hecho.basura:
			filas.append(Copy.t("libreta.bolsas"))
		if not j.tareas.hecho.trapear:
			filas.append(Copy.t("libreta.limpieza"))
		if not j.tareas.hecho.reponer:
			filas.append(Copy.t("libreta.reponer"))
	j.ver("ronda", Copy.t("ruta2.anotaciones") + "   /   " + j.hud.reloj.text, "\n\n".join(filas))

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
		notas.append(Copy.t("libreta.cinta"))
	j.ver("diario", Copy.t("libreta.titulo"), "\n\n".join(notas))
	j.hud.volver.text = _atajo_mapa(Copy.t("libreta.ir_tareas"))


func registro() -> String:
	var filas := PackedStringArray()
	if datos.get("anotada", false) or datos.has("chapa"):
		filas.append(Copy.t("ruta2.patente"))
	for id in VISITAS:
		if not datos.has(id):
			continue
		# Guardados 2.1 solo traían el destino, salvo el testigo que sí tiene respuesta.
		var indicacion: String
		if id == "ruben":
			indicacion = Copy.t("ruta2.ruben_planilla")
		elif datos.get("flecha_" + id, not datos.get("testigo", true) if id == "aviso" else datos[id]):
			indicacion = Copy.t("ruta2.por_ahi")
		elif id == "matrimonio":
			indicacion = Copy.t("ruta2.ruta_tres")
		elif id == "aviso":
			indicacion = Copy.t("ruta2.por_aca")
		else:
			indicacion = Copy.t("ruta2.por_kiosco")
		filas.append(HORAS[id] + "   " + Autos.DATOS[id][0] + "   " + indicacion)
	return "\n".join(filas)


var mapa


func croquis():
	if not mapa:
		mapa = preload("res://desvio_mapa.gd").new()
		j.hud.panel.add_child(mapa)
	j.ver("desvio_mapa", "", "")
	mapa.abrir(j, fase != "manana" and (fase != "pueblo" or paso == "cantera"))


func celular():
	if fase in NOCHE:
		j.hud.aviso(Copy.t("ruta2.movil"), 4)
	else:
		j.ver("sms", Copy.t("ruta2.sms"), Copy.t("ruta2.madre"))


func texto(id: String) -> String:
	if ambiente:
		var opcion: String = ambiente.texto26(id)
		if opcion != "":
			return opcion
	if fase == "amanecer":
		var especial: String = alba.texto(id)
		if especial != "":
			return especial
	if vida and (vida.calle.charlas.has(id) or id == "vec_lito" or (id == "vec_cliente" and vida.garita)):
		return Copy.t("ruta2.hablar")
	if vida and vida.atiende(id):
		return vida.prompt()
	if fase == "turno" and id == "fijo" and ambiente.eco_disponible():
		return Copy.t("terror24.descolgar")
	if fase in ["decision", "salida"] and id == "servicio" and elenco.asedio.dentro:
		return Copy.t("r23.ocupada")
	if fase == "salida" and id == "servicio" and cerrojo:
		return Copy.t("ruta2.asegurada")
	if paso == "respiro" and id == "servicio":
		return Copy.t("ruta2.trabar")
	if paso == "presion":
		if id == "servicio":
			return Copy.t("ruta2.asegurada") if cerrojo else Copy.t("ruta2.trabar")
		if id == "fijo":
			return Copy.t("ruta2.abierta") if linea_abierta else Copy.t("ruta2.linea")
		if id in ["ventana", "planilla_relevo", "hombre"]:
			return Copy.t("ruta2.escuchar")
		if id == "frente":
			return Copy.t("ruta2.con_llave")
	if vidrio and vidrio.activo and vidrio.texto(id) != "":
		return vidrio.texto(id)
	if id == "desvio_chapa":
		return Copy.t("ruta2.chapa")
	if id == "desvio_auxilio":
		return auxilio.texto(id)
	if id.begins_with("desvio_"):
		return ruta.texto(id)
	if id in ["vec_kiosquera", "vec_mecanico", "sergio"]:
		return Copy.t("ruta2.hablar")
	if id == "planilla_relevo":
		if paso == "anotar_venta":
			return Copy.t("ruta2.escribir_venta")
		if paso == "anotar_chata":
			return Copy.t("ruta2.escribir")
		return Copy.t("ruta2.firmar") if fase == "amanecer" else Copy.t("ruta2.parte")
	if id == "gom_libro":
		return Copy.t("ruta2.gomero")
	if id == "monitor":
		return Copy.t("ruta2.grabada") if paso in ["registro", "camara", "volver_parte", "volver_ruben"] else Copy.t("ruta2.cinta")
	if id == "fijo":
		if _puede_verificar():
			return Copy.t("foto26.comprobar")
		if fase == "llamada" or (paso == "respiro" and segundos >= 12. and not datos.get("voz_atras", false)):
			return Copy.t("ruta2.atender")
		return Copy.t("ruta2.marcar")
	if id == "surtidor2":
		if paso == "surtidor":
			return Copy.t("ruta2.cargar")
		if paso == "pico":
			return Copy.t("ruta2.colgar")
	if id == "caja" and paso == "caja":
		return Copy.t("ruta2.cobrar")
	if id == "ticket" and paso == "ticket":
		return Copy.t("ruta2.papel")
	if id in ["radio", "radio_dial", "radio_volumen"] and paso == "radio":
		return Copy.t("ruta2.parte_radio")
	if id == "ventana" or (id != "" and id == elenco.interlocutor()):
		if despedida != "":
			return Copy.t("ruta2.adios")
		if id == "ventana" and fase in ["vial", "cartel", "clio", "familia"]:
			return Copy.t("ruta2.ver_playon")
		if paso == "indicar":
			return Copy.t("ruta2.dar")
		if paso == "entrega_copia":
			return Copy.t("ruta2.pasar_prompt")
		if fase == "decision":
			return Copy.t("ruta2.ceder")
		if fase in VISITAS or fase in ["vial", "cartel", "amenaza"]:
			return Copy.t("ruta2.atender_persona")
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
			"vec_lito": Copy.t("lito.nombre"),
			"vec_cliente": Copy.t("vecinos.pasajero"),
			"hermana": Copy.t("alba.nombre"),
			"sergio": "Sergio",
			"vec_kiosquera": "Elvira",
			"vec_mecanico": Copy.t("ruta2.remisero"),
			"hombre": "Beto" if datos.get("conoce_beto", false) else Copy.t("ruta2.chaleco"),
			"cliente": Copy.t("ruta2.flia"),
			"don_oscar": "Oscar",
			"mariana": "Mariana",
			"ruben": "Rubén",
			"viajero": Copy.t("ruta2.viajero"),
			"telefono": Copy.t("ruta2.voz"),
			"voz": Copy.t("ep25.voz"),
			"movil": Copy.t("ruta2.puesto"),
			"nico": "Nico"
		}
		. get(actor, "Nico")
	)
	if actor == "mariana" and not datos.has("nombre"):
		nombre = Copy.t("ruta2.chica")
	if actor == "telefono" and nodo in ["elvira", "verifica"]:
		nombre = "Elvira"
	elif actor == "telefono" and datos.has("nombre"):
		nombre = "Mariana"
	h.hablar("d/" + nodo, nombre, linea, opciones, "" if actor in ["voz", "telefono", "movil", "nico", "hermana"] else actor)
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


func hay_cinta() -> bool:
	return paso in ["registro", "camara", "volver_parte", "volver_ruben"] or datos.get("cinta", false)


func revisar_cinta():
	# Al volver a la caja durante la investigación, conservar la evidencia.
	mostrar_monitor(paso in ["registro", "camara", "volver_parte", "volver_ruben"])


func mostrar_monitor(grabacion: bool):
	cinta_en_pantalla = grabacion and hay_cinta()
	if cinta_en_pantalla:
		if paso in ["registro", "camara"]:
			datos.cinta = true
			objetivo("volver_parte" if paso == "registro" else "volver_ruben", false)
		if imagenes.has("vial"):
			j.ver("monitor", Copy.t("ruta2.still"), "", imagenes.vial)
		else:
			# Los guardados anteriores a 2.7 no incluyen el cuadro del playón.
			j.ver("monitor", Copy.t("ruta2.cinta_h"), Copy.t("ruta2.cinta_vial"))
	else:
		var video = j.local._crt.get_texture() if j.local._crt else null
		j.ver("monitor", Copy.t("ruta2.vivo"), "" if video else Copy.t("ruta2.monitor"), video)
	if hay_cinta():
		j.sonido.play_fx("clic", h.MONITOR)
		j.hud.volver.text = Copy.t("ruta2.directo") if cinta_en_pantalla else Copy.t("ruta2.rebobinar")
	elif fase == "ruben":
		j.hud.volver.text = Copy.t("ruta2.consultar")


func _refugio():
	if datos.get("casas", false):
		j.gente.ubicar("mariana", Vector3(46.3, 0, 61.65), -1.57)


func accion(id: String) -> bool:
	if ambiente and ambiente.accion26(id):
		return true
	if fase == "amanecer" and alba.accion(id):
		return true
	if vida and vida.atiende(id):
		return vida.accion()
	if vida and vida.barrio(id):
		return true
	if fase in ["decision", "salida"] and id == "servicio" and elenco.asedio.dentro:
		aviso(Copy.t("r23.ocupada"))
		return true
	if fase == "salida" and id == "servicio" and cerrojo:
		aviso(Copy.t("ruta2.asegurada"))
		return true
	if fase == "decision" and id == "frente" and not j.edificio.puertas.frente.abierta:
		aviso(Copy.t("ruta2.cerrado"))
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
		aviso(Copy.t("ruta2.anotar"))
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
			hablar("visita", id, Copy.t("r23.kiosco"), [Copy.t("r23.quedate")])
		else:
			hablar("patio", id, Copy.t("r23.elvira"), [Copy.t("ruta2.gracias")])
	elif paso == "regresar" and datos.get("casas", false) and id in ["vec_kiosquera", "mariana"]:
		if id == "vec_kiosquera":
			hablar("patio", id, Copy.t("ruta2.patio"), [Copy.t("ruta2.gracias")])
		elif ruta.recogido and not datos.get("entrego", false):
			hablar("delfin", id, Copy.t("ruta2.espera"), [Copy.t("ruta2.ofrecer_llavero"), Copy.t("ruta2.irme")])
		else:
			hablar("visita", id, Copy.t("ruta2.espera"), [Copy.t("ruta2.irme")])
	elif id == "vec_kiosquera" and paso == "elvira":
		hablar("fotos", id, Copy.t("ruta2.cumple"), [Copy.t("ruta2.revista"), Copy.t("ruta2.encargo"), Copy.t("lito.elv")])
	elif id == "vec_mecanico" and paso == "mecanico":
		hablar("remis", id, Copy.t("ruta2.remis") if datos.get("pregunto_chata", true) else Copy.t("turno24.auto"), [Copy.t("ruta2.remis1"), Copy.t("lito.preguntar") if _conoce_lito() else Copy.t("foto26.radio")])
	elif id == "desvio_auxilio":
		if paso == "cantera":
			datos.cabina = true
			ir("regreso", "libro")
			auxilio.accion(id)
		elif paso == "auxilio":
			auxilio.descolgar(true)
			var parte := Copy.t("ruta2.ubicacion_pista") if datos.get("pista_ticket", false) else Copy.t("ruta2.ubicacion")
			if datos.get("advertida", false):
				parte = Copy.t("r23.denunciar")
			hablar("sos", "movil", Copy.t("ruta2.sos"), [parte, Copy.t("ruta2.nada")])
		else:
			return auxilio.accion(id)
	elif id == "gom_libro":
		datos.libro = true
		if paso == "libro":
			objetivo("devolver", false)
		j.ver("gom_libro", Copy.t("ruta2.libro"), Copy.t("ruta2.goma"))
	elif id == "sergio":
		sergio()
	elif id == "desvio_cartel":
		cartel_ruta()
	elif id == "desvio_huellas":
		datos.huella = true
		if paso == "rastro":
			ir("llamada", "atender")
		else:
			guardar()
		aviso(Copy.t("r23.sin_marcas") if not _desviados() else Copy.t("ruta2.barro"))
	elif id == "desvio_objeto":
		ruta.recoger()
		aviso(Copy.t("ruta2.encontre"))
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
		var asiento := Copy.t("ruta2.reverso") if datos.get("pista_ticket", false) else Copy.t("ruta2.asiento")
		if datos.get("patrulla", false):
			asiento += "\n\n" + Copy.t("ruta2.ya_viene")
		j.ver("clio", Copy.t("ruta2.clio"), asiento)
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
		aviso(Copy.t("ruta2.uno"))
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
			j.ver("parte", Copy.t("ruta2.contrastar"), registro())
		elif fase == "decision" and id == "planilla_relevo" and paso != "entrega_copia":
			hablar(
				"guardar",
				"nico",
				Copy.t("ruta2.copia"),
				[Copy.t("ruta2.debajo"), Copy.t("ruta2.ambas"), Copy.t("ruta2.pensar"), Copy.t("ep25.firmar")]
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
		j.ver("radio", Copy.t("ruta2.lt"), Copy.t("ruta2.parte_fm"))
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
			hablar("inicio", "sergio", Copy.t("ruta2.inicio1"), [Copy.t("ruta2.ser1"), Copy.t("ruta2.ser2"), Copy.t("lito.ser")])
		"devolver":
			hablar("cubiertas", "sergio", Copy.t("ruta2.cubiertas"), [Copy.t("ruta2.venis")])
		"terminado":
			hablar("llega", "sergio", Copy.t("ruta2.llega"), [Copy.t("ruta2.voy")])
		"buscar_flecha", "confirmar":
			hablar("confianza", "sergio", Copy.t("r23.sergio") if not datos.get("consulto", false) else Copy.t("r23.sergio_otra"), [Copy.t("r23.bueno")])
		"despedir":
			hablar("relevo", "sergio", Copy.t("ruta2.relevo"), [Copy.t("ruta2.relevo1"), Copy.t("ruta2.relevo2")])
		_:
			aviso(meta())


func cartel_ruta():
	if paso == "buscar_flecha":
		hablar("instalar", "nico", Copy.t("ruta2.cruce"), [Copy.t("ruta2.enderezar"), Copy.t("ruta2.mirar")])
	elif paso == "revisar" and ruta.corregido:
		aviso(Copy.t("ruta2.ya_recta"))
		_seguir_rastro()
	elif paso == "revisar" or (fase in NOCHE + ["familia", "matrimonio", "clio", "ruben"] and not ruta.corregido):
		hablar("torcida", "nico", Copy.t("turno24.giro") if datos.get("repuesto", false) else Copy.t("ruta2.giro"), [Copy.t("ruta2.recta"), Copy.t("ruta2.dejar")])
	else:
		aviso(Copy.t("ruta2.derecho"))


func _conoce_lito() -> bool:
	return datos.get("cuaderno_lito", false) or datos.get("charla_lito", false) or (int(datos.get("temas_garita", 0)) & 2) != 0


func _puede_verificar() -> bool:
	return fase in ["cartel", "relevo", "familia"] and datos.get("desconfio", false) and not datos.get("verifico", false)


func _opciones_vial() -> Array:
	var opciones := [Copy.t("ruta2.v1"), Copy.t("ruta2.v2")]
	_respuestas_vial.assign([Copy.t("ruta2.beto_sergio"), Copy.t("ruta2.beto")])
	# A Lito se le puede preguntar sólo por la tos. Eso no da el dato del viaje.
	if datos.get("cuaderno_lito", false) or int(datos.get("temas_lito", 0)) & 1:
		opciones.append(Copy.t("lito.beto"))
		_respuestas_vial.append(Copy.t("lito.beto_r"))
	if datos.get("foto_chata", false):
		opciones.append(Copy.t("foto26.pregunta"))
		_respuestas_vial.append(Copy.t("foto26.respuesta"))
	if int(datos.get("temas_vec_peaton", 0)) & 2:
		opciones.append(Copy.t("foto26.vecina"))
		_respuestas_vial.append(Copy.t("foto26.hora"))
	if opciones.size() < 5 and int(datos.get("temas_vec_ciclista", 0)) & 2:
		opciones.append(Copy.t("foto26.ciclista"))
		_respuestas_vial.append(Copy.t("foto26.bici"))
	return opciones


func _por_kiosco() -> String:
	if datos.get("vio_flecha", false) and not ruta.corregido:
		return Copy.t("ruta2.kiosco") if fase == "familia" else Copy.t("ruta2.dar_clio2")
	if datos.get("verifico", false):
		return Copy.t("foto26.sodas") if fase == "familia" else Copy.t("foto26.sodas_tarde")
	return Copy.t("foto26.familia") if fase == "familia" else Copy.t("foto26.clio")


func atender():
	if paso == "vial":
		hablar("vial", "hombre", Copy.t("ruta2.vial1"), _opciones_vial())
	elif paso == "confirmar":
		hablar("confirmar", "hombre", Copy.t("ruta2.conf"), [Copy.t("ruta2.conf1"), Copy.t("ruta2.conf2")])
	elif paso == "cliente":
		match fase:
			"familia":
				hablar("familia", "cliente", Copy.t("ruta2.familia"), [Copy.t("ruta2.familia1")])
			"matrimonio":
				hablar("oscar", "don_oscar", Copy.t("ruta2.oscar"), [Copy.t("ruta2.oscar1")])
			"clio":
				hablar("clio", "mariana", Copy.t("ruta2.clio1"), [Copy.t("ruta2.clio2"), Copy.t("ruta2.clio3")])
			"ruben":
				hablar(
					"ruben",
					"ruben",
					Copy.t("ruta2.ruben1"),
					[Copy.t("ruta2.rub_temprano") if datos.get("vio_flecha", false) else Copy.t("ruta2.rub1")]
				)
			"aviso":
				hablar("ultimo", "viajero", Copy.t("ruta2.ultimo"), [Copy.t("ruta2.ultimo1"), Copy.t("ruta2.ultimo2")])
			"amenaza":
				var pregunta := Copy.t("ruta2.solo1") if datos.solo else Copy.t("ruta2.solo2")
				if datos.get("verifico", false):
					pregunta += " " + Copy.t("foto26.reproche")
				var reclamo := Copy.t("ruta2.conoce") if datos.get("visita", false) else Copy.t("ruta2.amenaza1")
				if datos.get("advertida", false):
					reclamo = Copy.t("r23.reclamo")
				hablar(
					"amenaza",
					"hombre",
					pregunta,
					[
						reclamo,
						Copy.t("ruta2.amenaza2")
					]
				)
	elif paso == "indicar":
		if fase == "familia":
			hablar("ruta_familia", "cliente", Copy.t("ruta2.gente"), [Copy.t("ruta2.flecha"), _por_kiosco()])
		else:
			hablar(
				"ruta_clio",
				"mariana",
				Copy.t("ruta2.turno_noche"),
				[Copy.t("turno24.ruta") if ruta.corregido else Copy.t("ruta2.dar_clio"), _por_kiosco()]
			)
	elif paso == "dar_parte":
		hablar("ruta_oscar", "don_oscar", Copy.t("ruta2.oscar2"), [Copy.t("ruta2.por51"), Copy.t("ruta2.por3")])
	elif paso == "volver_ruben":
		var reconocimiento := Copy.t("r23.duda_alambre") if datos.get("tuerca", false) else Copy.t("ruta2.duda")
		hablar("duda", "ruben", reconocimiento, [Copy.t("ruta2.duda1")])
	elif paso == "entrega_copia":
		j.sonido.play_fx("papel", h.VIDRIO)
		if datos.get("firmo_beto", false):
			hablar("original", "hombre", Copy.t("ep25.recibo"), [Copy.t("ep25.salga")])
		else:
			hablar("original", "hombre", Copy.t("ruta2.dar_original"), [Copy.t("ruta2.mentir")])
	elif fase == "decision":
		hablar("entregar", "hombre", Copy.t("ruta2.hoja"), [Copy.t("ruta2.hoja1"), Copy.t("ruta2.hoja2")])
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


func telefono():
	if _puede_verificar():
		j.sonido.descolgar()
		hablar("verifica", "telefono", Copy.t("foto26.elvira"), [Copy.t("foto26.gracias")])
		return
	if paso == "respiro":
		if segundos < 12. or datos.get("voz_atras", false):
			aviso(meta())
			return
		j.sonido.descolgar()
		hablar("segundo", "voz", Copy.t("ep25.aviso"), [Copy.t("ep25.quien")])
		return
	if fase == "turno" and ambiente.atender_eco():
		return
	if paso == "presion":
		if linea_abierta:
			aviso(meta())
			return
		hablar("linea", "movil", Copy.t("ruta2.rellamada") if datos.get("patrulla", false) else Copy.t("ruta2.desde_donde"), [Copy.t("ruta2.dejar_linea"), Copy.t("ruta2.cortar")])
	elif paso == "atender":
		j.sonido.descolgar()
		if datos.get("advertida", false):
			var pedido := Copy.t("r23.avisada") if datos.get("patrulla", false) else Copy.t("r23.llama")
			hablar("a_salvo", "telefono", Copy.t("turno24.flecha") if datos.get("flecha_clio", false) else Copy.t("r23.a_salvo"), [pedido, Copy.t("r23.prueba")])
			return
		var linea := Copy.t("ruta2.clio_vuelve") if datos.clio else Copy.t("ruta2.clio_vuelve2")
		hablar("llamada", "telefono", linea, [Copy.t("ruta2.kilometro"), Copy.t("ruta2.compania")])
	elif fase == "decision":
		if datos.get("denuncia", false):
			aviso(meta())
			return
		hablar(
			"llamar",
			"movil",
			Copy.t("ruta2.aviso_cabina") if datos.get("patrulla", false) else Copy.t("ruta2.socorro"),
			[Copy.t("ruta2.911"), Copy.t("ruta2.cortar")]
		)
	elif fase in ["buscar", "aviso", "amenaza", "comprobar"] or paso == "volver_ruben":
		if datos.get("patrulla", false):
			aviso(Copy.t("ruta2.ya_viene"))
			return
		var antes := fase == "comprobar" or paso == "volver_ruben"
		hablar("temprano", "movil", Copy.t("r23.destacamento") if antes else Copy.t("ruta2.aux"), [Copy.t("r23.preventivo") if antes else Copy.t("ruta2.temprano"), Copy.t("ruta2.mejor")])
	elif fase in ["matrimonio", "clio", "ruben", "comprobar"] and not datos.get("elvira", false):
		hablar("elvira", "telefono", Copy.t("ruta2.kiosco_2"), [Copy.t("ruta2.ella")])
	else:
		aviso(Copy.t("ruta2.ocupado"))


func responder(nodo: String, i: int):
	if nodo in ["vuelto", "rollo"]:
		cobro.responder(self, nodo, i)
		return
	if nodo.begins_with("barrio_"):
		vida.responder_barrio(nodo, i)
		return
	if nodo.begins_with("alba_"):
		alba.responder(nodo, i)
		return
	match nodo:
		"inicio":
			hablar(
				"mandado",
				"sergio",
				Copy.t("lito.ser_r") if i == 2 else Copy.t("ruta2.bici") if i == 0 else Copy.t("ruta2.bici_prestada"),
				[Copy.t("ruta2.bici1")]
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
				Copy.t("lito.elv_r") if i == 2 else Copy.t("ruta2.elvira") if i == 0 else Copy.t("ruta2.elvira_chata"),
				[Copy.t("ruta2.elvira1") if i != 0 else Copy.t("turno24.foto")]
			)
		"elvira1":
			hablar("vecino", "vec_kiosquera", Copy.t("ruta2.remisero1") if datos.get("pregunto_chata", true) else Copy.t("turno24.club"), [Copy.t("ruta2.gracias") if datos.get("pregunto_chata", true) else Copy.t("turno24.piso")])
		"vecino":
			objetivo("mecanico")
		"remis":
			hablar("huella", "vec_mecanico", Copy.t("ruta2.remis2") if i == 0 else Copy.t("lito.donde") if _conoce_lito() else Copy.t("foto26.remisero"), [Copy.t("ruta2.remis3")])
		"huella":
			objetivo("cantera")
		"cubiertas":
			ir("turno", "limpiar")
		"llega":
			datos.conoce_beto = true
			ir("vial", "vial")
		"verifica":
			datos.verifico = true
			guardar()
			aviso(meta())
		"vial":
			datos.desconfio = i != 0
			hablar(
				"vial2",
				"hombre",
				_respuestas_vial[i],
				[Copy.t("ruta2.beto1")]
			)
		"vial2":
			hablar("favor", "hombre", Copy.t("ruta2.atajo") + " " + Copy.t("turno24.repuesto"), [Copy.t("ruta2.favor")])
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
				aviso(Copy.t("foto26.pista"))
		"instalar":
			if i == 1:
				datos.tuerca = true
				hablar("ajustar", "nico", Copy.t("turno24.tuerca") if datos.get("repuesto", false) else Copy.t("ruta2.tuerca"), [Copy.t("ruta2.ajustar")])
			else:
				instalar()
		"ajustar":
			instalar()
		"confirmar":
			datos.solo = i == 0
			ir("relevo", "tanques")
		"relevo":
			hablar(
				"chau", "sergio", Copy.t("ruta2.chau") if i == 0 else Copy.t("ruta2.chau_bici"), [Copy.t("ruta2.chau1")]
			)
		"chau":
			ir("familia", "cliente")
		"familia":
			hablar("cargar", "cliente", Copy.t("ruta2.vacaciones"), [Copy.t("ruta2.cargo")])
		"cargar", "nombre":
			objetivo("surtidor")
		"clio":
			datos.nombre = true
			datos.fijo = i == 0
			hablar(
				"nombre",
				"mariana",
				Copy.t("ruta2.mariana1") if i == 0 else Copy.t("ruta2.mariana2"),
				[Copy.t("ruta2.mariana3")]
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
			hablar("mentira", "ruben", Copy.t("ruta2.curva"), [Copy.t("ruta2.pat")])
		"mentira":
			objetivo("registro")
		"duda":
			datos.conoce_beto = true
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
			var noticia := Copy.t("r23.sola")
			if datos.get("familia", false):
				noticia = Copy.t("r23.padre")
			elif datos.get("matrimonio", false):
				noticia = Copy.t("r23.oscar")
			if datos.get("familia", false) or datos.get("matrimonio", false):
				hablar("interrumpe", "telefono", noticia, [Copy.t("turno24.nene") if datos.get("familia", false) else Copy.t("turno24.oscar")])
			else:
				hablar("rastro_radio", "telefono", noticia, [Copy.t("r23.donde")])
		"interrumpe":
			hablar("rastro_radio", "telefono", Copy.t("turno24.radio"), [Copy.t("r23.donde")])
		"rastro_radio":
			hablar("ir_casilla", "telefono", Copy.t("r23.casilla"), [Copy.t("r23.escucho")])
		"ir_casilla":
			ir("buscar", "casilla")
		"llamada":
			hablar(
				"llamada2",
				"telefono",
				Copy.t("ruta2.detalle") if i == 0 else Copy.t("ruta2.detalle_sola"),
				[Copy.t("ruta2.refugio"), Copy.t("ruta2.guardia")]
			)
		"llamada2":
			datos.casas = i == 0
			j.sonido.play_fx("chapa", h.FIJO)
			hablar(
				"llamada3",
				"telefono",
				Copy.t("ruta2.cuelga") if i == 0 else Copy.t("ruta2.cuelga_puesto"),
				[Copy.t("ruta2.hola")]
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
				hablar("patio", "mariana", Copy.t("ruta2.hermana"), [Copy.t("ruta2.irme")])
			guardar()
		"elvira":
			datos.elvira = true
			guardar()
		"ultimo":
			datos.testigo = i == 0
			despedir("amenaza", i == 1)
		"amenaza":
			if i == 0 and datos.get("advertida", false):
				hablar("exige", "hombre", Copy.t("r23.amenaza"), [Copy.t("ruta2.exige1")])
				return
			hablar(
				"exige",
				"hombre",
				(
					(Copy.t("ruta2.miente") if datos.get("visita", false) else Copy.t("ruta2.exige"))
					if i == 0
					else Copy.t("ruta2.exige_hoja")
				),
				[Copy.t("ruta2.exige1")]
			)
		"exige":
			hablar("prueba", "hombre", Copy.t("ruta2.prueba"), [Copy.t("ruta2.prueba1")])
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
				hablar("completa", "hombre", Copy.t("ruta2.papeles"), [Copy.t("ruta2.fin_papeles")])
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


func _seguir_rastro():
	if datos.get("huella", false):
		ir("llamada", "atender")
	else:
		objetivo("rastro")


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
	# Leer la libreta no frena a Beto. Las opciones de diálogo sí dan tiempo para leer.
	var antes := impaciencia
	impaciencia += dt
	if antes < 12. and impaciencia >= 12.:
		j.sonido.play_fx("nudillos", h.VIDRIO)
		j.gente.gesto("hombre", "pedir")
		aviso(Copy.t("turno24.golpe"))
	if antes < 27. and impaciencia >= 27.:
		j.gente.gesto("hombre", "buscar_adentro")
		j.sonido.play_fx("puerta_tension", h.VIDRIO)
		aviso(Copy.t("turno24.vidrio"))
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
		aviso(Copy.t("ruta2.cristal"))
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
	var resultado: String = asedio.avanzar(dt, cerrojo, linea_abierta, datos.get("patrulla", false), datos.get("testigo", false))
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
		aviso(Copy.t("turno24.papel"))
		resolver(true)
		return
	if datos.robo:
		aviso(Copy.t("r23.robo"))
	elif datos.get("testigo", false):
		aviso(Copy.t("ruta2.testigo_regresa"))
	elif datos.get("patrulla", false):
		j.sonido.play_fx("bocina", Vector3(8, 1, -15))
		aviso(Copy.t("ruta2.ayuda_cerca"))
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
		aviso(Copy.t("ruta2.tinta_clio") if fase == "clio" else Copy.t("ruta2.tinta_familia"))
	else:
		aviso(Copy.t("ruta2.tinta"))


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
		return Copy.t("r23.dos_autos") if datos.get("advertida", false) else Copy.t("ruta2.faltan2")
	if not datos.familia and not datos.matrimonio:
		return Copy.t("ruta2.siguieron")
	if datos.get("advertida", false):
		return Copy.t("r23.verde") if datos.familia else Copy.t("r23.pareja")
	return Copy.t("ruta2.faltan1")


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
		final = Copy.t("ruta2.fin1")
		ultimo = Copy.t("ruta2.ultima1") if datos.get("copia", false) else Copy.t("ruta2.dos_hojas")
	elif salvo or testigo:
		j.plano_final.variante = 2
		final = Copy.t("ruta2.fin2")
		ultimo = Copy.t("ruta2.ultima2")
	else:
		j.plano_final.variante = 3
		final = Copy.t("ruta2.fin3")
		ultimo = Copy.t("ruta2.ultima3")
	tarjetas.clear()
	if testigo:
		tarjetas.append(["06:35", Copy.t("ruta2.testigo")])
	if not datos.get("casas", false) and not ayuda:
		tarjetas.append(["07:10", Copy.t("ruta2.ausente")])
	tarjetas.append(["08:20", _noticias_del_cruce()])
	var remate := Copy.t("r23.robo_final") if datos.get("robo", false) else Copy.t("ruta2.sin")
	if pruebas and ayuda:
		remate = Copy.t("ruta2.queda_pista") if datos.get("pista_ticket", false) else Copy.t("ruta2.queda")
		if datos.get("evidencia", false):
			remate = Copy.t("r23.prueba_final")
	elif pruebas:
		remate = Copy.t("ruta2.archivo")
	if firmado:
		ultimo = Copy.t("ep25.corrige") if declara else Copy.t("ep25.sostiene")
		if not declara:
			remate = Copy.t("ep25.archivo")
	elif datos.get("voz_atras", false) and datos.get("trabo_a_tiempo", false):
		ultimo = Copy.t("ep25.marca")
	tarjetas.append(["15 / 11", remate])
	if not h.ensayo:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(archivo()))
	h.etapa = "fin"
	j.sonido.tension("")
	var firma := Copy.t("r23.nueva") if datos.get("robo", false) else Copy.t("ruta2.firma")
	if datos.has("declaro"):
		firma = Copy.t("alba.vacio")
		if datos.declaro:
			firma = Copy.t("alba.dos") if datos.get("consulto", false) else Copy.t("alba.solo")
	j.ui.corte(j.hud.reloj.text, firma)
	cartel = 4.0
