extends Node
## Episodio 02. Conserva la interfaz del director original para el HUD, los sistemas físicos y el archivo.
const Copy = preload("res://copy.gd")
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
var activo := false
var fase := ""
var paso := ""
var datos := {}
var segundos := 0.0
var recordar := 0.0
var cartel := 0.0
var despedida := ""
var demora := 0.0
var aviso_pendiente := false
var imagenes := {}
var foto_pendiente := false
var final := ""
var tarjetas := []
var ultimo := ""
var apagado := false
var ambiente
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
		"lavado": vidrio.estado(),
		"demora_carga": demora if paso == "cargando" else 0.0,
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
		for sistema in [ruta, elenco, luz, auxilio, vidrio, ambiente]:
			j.mundo.add_child(sistema)
			sistema.montar(j)
		j.tareas.hecha.connect(_hecha)
		vidrio.cambio.connect(guardar)
	datos = {}
	imagenes.clear()
	final = ""
	despedida = ""
	ultimo = ""
	if anterior:
		datos = anterior.datos
		j.tareas.restaurar(anterior.tareas)
		j.paseo.restaurar(anterior.paseo)
		# Nico y la bici vuelven juntos. No dejar la bici en la otra punta del mapa.
		if anterior.paso == "regresar":
			j.hud.rescatar_en_cabina()
		ruta.corregido = anterior.corregido
		ruta.recogido = anterior.recogido
		ruta.colocado = anterior.colocado
		if anterior.frente != j.edificio.puertas.frente.abierta:
			j.accion_puerta("frente")
		ir(anterior.fase, anterior.paso, true, anterior)
		return
	j.paseo.estado = "pedido"
	j.paseo._actualizar()
	ir("manana", "sergio", true)
	j.ui.relato(Copy.t("ruta2.titulo"), Copy.t("ruta2.intro"))
	cartel = -1.0


func _hecha(_id: String):
	if activo:
		guardar()
		recordar = minf(recordar, 6.0)


func detener():
	if not activo:
		return
	activo = false
	if fase == "buscar":
		j.gente.ocultar("mariana")
	vidrio.limpiar()
	_soltar_birome()
	for sistema in [luz, elenco, ruta, auxilio, ambiente]:
		sistema.fase("")
	j.sonido.descolgar()
	j.sonido.tension("")
	_corriente(false)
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


func ir(id: String, siguiente: String, retoma := false, guardado: Dictionary = {}):
	_corriente(false)
	j.sonido.descolgar()
	despedida = ""
	if fase == "buscar":
		j.gente.ocultar("mariana")
	fase = id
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
	if id == "buscar" and siguiente == "regresar":
		auxilio.descolgar(false)
	# Reanudar antes del golpe reproduce la entrada, incluso si la partida se cerró durante el corte.
	elenco.fase(id, retoma and not (id == "amenaza" and not guardado.is_empty()))
	ambiente.fase(id, retoma)
	if id == "salida" and datos.get("testigo", false):
		ambiente.volver()
	if siguiente == "presion":
		presion = 0.0
		elenco.presionar()
	if id == "buscar" and siguiente == "regresar":
		_refugio()
	luz.fase(id, retoma or id in ["turno", "amanecer"])
	aviso_pendiente = id in VISITAS or id in ["vial", "amenaza"]
	if id in ["familia", "clio"]:
		j.playa.carga(1 if siguiente in ["caja", "ticket", "indicar", "pico"] else 0)
		j.local.venta(siguiente in ["ticket", "indicar"], siguiente == "indicar")
	if id == "llamada":
		j.sonido.llamada(h.FIJO)
	if id == "buscar":
		j.sonido.radio.cortar(true)
	if id == "amenaza":
		j.perro.ladrar_hacia(h.VIDRIO, 3)
		j.sonido.radio.cortar(true)
	if id == "amanecer":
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
		vidrio.preparar(elenco.auto_actual)
		vidrio.restaurar(guardado.get("lavado", {}))
		demora = clampf(guardado.get("demora_carga", 6.0), 0.0, 6.0) if siguiente == "cargando" else 0.0
		j.playa.carga(clampf(1.0 - demora / 6.0, .01, 1.0), true)
	elif siguiente == "pico":
		j.playa.carga(1.0, true)
	objetivo(siguiente, not aviso_pendiente and id != "manana")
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
	recordar = 55.0
	h.medir("paso:" + id)
	if mostrar and j.ui.modo == "" and j.lectura == "":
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
			j.ui.final(final, ultimo, [Copy.t("final.volver_titulo"), Copy.t("final.salir")])
			h.cursor(true)
		return
	cartel = 0.0
	h.jugar()
	j.hud.aviso(meta(), 6)


func despedir(proxima: String, desvio: bool):
	if fase in ["familia", "matrimonio", "clio", "aviso"]:
		datos[fase] = desvio
	elenco.despedir(desvio)
	despedida = proxima
	demora = 16.0
	guardar()
	j.local.venta(false, false)
	j.hud.aviso(Copy.t("ruta2.se_va"), 3.0)


func avanzar(dt: float):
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
	if not libre and not llega and paso != "presion":
		return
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
			if proxima == "amenaza" and not j.interior(j.nico.position):
				if demora > -dt:
					aviso(Copy.t("ruta2.volver_dentro"))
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
			objetivo("pico" if vidrio.listo else "lavar")
	if paso == "presion":
		_forcejeo(dt)
		return
	if aviso_pendiente and elenco.listo():
		aviso_pendiente = false
		j.hud.aviso(meta(), 5.0)
		if fase == "amenaza":
			_corriente(false)
			j.sonido.cuerpo("golpe_tension")
		if fase in VISITAS or fase == "vial":
			foto_pendiente = true
	if foto_pendiente and j.local._crt and DisplayServer.get_name() != "headless":
		var img = j.local._crt.get_texture().get_image()
		if img and not img.is_empty():
			imagenes[fase] = ImageTexture.create_from_image(img)
			foto_pendiente = false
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
	if fase == "salida" and segundos > 12.0 and elenco.estado == "":
		ir("amanecer", "firmar")
		return
	if fase == "turno" and segundos >= 35.0 and segundos - dt < 35.0:
		j.sonido.tension("tension_drone", .55)
	if fase == "turno" and segundos >= 48.0 and segundos - dt < 48.0:
		j.sonido.tension("")
	if fase == "buscar" and not datos.has("ruido") and j.nico.position.x > 73 and absf(j.nico.position.z - 33) < 6:
		datos.ruido = true
		j.sonido.play_fx("portazo", Vector3(111, 1, 33))
		j.clima.relampago(true)
	if fase == "buscar" and not datos.has("pasos") and j.nico.position.x > 98 and absf(j.nico.position.z - 33) < 6:
		datos.pasos = true
		j.sonido.play_fx("pasos_afuera", Vector3(89, 1, 33))
		j.sonido.tension("tension_pulso", .9)
	recordar -= dt
	if recordar <= 0 and not aviso_pendiente:
		recordar = 75.0
		if not j.hud.tiempo > 0:
			j.hud.aviso(meta(), 4.0)


func _atajo_mapa(linea: String) -> String:
	if KEY_M in j.nico.teclas or KEY_M in j.nico.acciones.values():
		return linea.replace("[M]", "[F6]")
	return linea


func meta() -> String:
	return _atajo_mapa(_indicacion())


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
			return Copy.t("ruta2.s11")
		"confirmar":
			return Copy.t("ruta2.s12")
		"tanques":
			return Copy.t("ruta2.s13")
		"anotar_chata":
			return Copy.t("ruta2.birome")
		"entrega_copia":
			return Copy.t("ruta2.pasar_avisado") if datos.get("denuncia", false) else Copy.t("ruta2.pasar")
		"presion":
			if not elenco.en_puerta:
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
		"indicar":
			return Copy.t("ruta2.s23")
		"radio":
			return Copy.t("ruta2.s24")
		"dar_parte":
			return Copy.t("ruta2.s25")
		"registro":
			return Copy.t("ruta2.s26")
		"camara":
			return Copy.t("ruta2.s27")
		"volver_ruben":
			return Copy.t("ruta2.s28")
		"revisar":
			return Copy.t("ruta2.s29")
		"rastro":
			return Copy.t("ruta2.s30")
		"atender":
			return Copy.t("ruta2.s31")
		"salir":
			return Copy.t("ruta2.s32")
		"auxilio":
			return Copy.t("ruta2.s33")
		"regresar":
			if datos.get("casas", false) and not datos.get("visita", false):
				return Copy.t("ruta2.parada")
			return Copy.t("ruta2.s34")
		"resolver":
			return Copy.t("ruta2.s35")
		"resguardar":
			return Copy.t("ruta2.s36")
		"amanece":
			return Copy.t("ruta2.s37")
		"firmar":
			return Copy.t("ruta2.s38")
	return ""


func ronda():
	var filas := PackedStringArray([meta()])
	if paso == "limpiar":
		for t in j.tareas.TAREAS:
			if t[2] == "turno" and not j.tareas.hecho[t[0]]:
				filas.append("□  " + t[1] + "  " + j.tareas.avance(t[0]))
	elif paso == "tanques":
		filas.append(Copy.t("ruta2.varilla"))
		for boca in j.tareas.medidas:
			filas.append(j.tareas.NOMBRE_BOCA[boca] + "   " + j.tareas.NIVELES[boca])
	elif fase in NOCHE or fase == "ruben":
		filas.append(registro())
		if ruta.recogido and not datos.get("entrego", false):
			filas.append(Copy.t("ruta2.delfin"))
	elif datos.has("libro"):
		filas.append(Copy.t("ruta2.pista"))
	filas.append(_atajo_mapa(Copy.t("ruta2.mapa")))
	j.ver("ronda", Copy.t("ruta2.anotaciones") + "   /   " + j.hud.reloj.text, "\n\n".join(filas))


func registro() -> String:
	var filas := PackedStringArray()
	if datos.get("anotada", false) or datos.has("chapa") or datos.has("libro"):
		filas.append(Copy.t("ruta2.patente"))
	for id in ["familia", "matrimonio", "clio", "aviso"]:
		if datos.has(id):
			filas.append(
				(
					HORAS[id]
					+ "   "
					+ {"familia": "CTP 219", "matrimonio": "RNV 058", "clio": "BXR 406", "aviso": "DQB 318"}[id]
					+ "   "
					+ (Copy.t("ruta2.por_ahi") if datos[id] else Copy.t("ruta2.por_aca"))
				)
			)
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
		if paso == "anotar_chata":
			return Copy.t("ruta2.escribir")
		return Copy.t("ruta2.firmar") if fase == "amanecer" else Copy.t("ruta2.parte")
	if id == "gom_libro":
		return Copy.t("ruta2.gomero")
	if id == "monitor":
		return Copy.t("ruta2.cinta")
	if id == "fijo":
		if fase == "llamada":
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
	j.hud.aviso(linea, 5.0)


func hablar(nodo: String, actor: String, linea: String, opciones: Array):
	var nombre: String = (
		{
			"sergio": "Sergio",
			"vec_kiosquera": "Elvira",
			"vec_mecanico": Copy.t("ruta2.remisero"),
			"hombre": Copy.t("ruta2.chaleco"),
			"cliente": Copy.t("ruta2.flia"),
			"don_oscar": "Oscar",
			"mariana": "Mariana",
			"ruben": "Rubén",
			"viajero": Copy.t("ruta2.viajero"),
			"telefono": Copy.t("ruta2.voz"),
			"movil": Copy.t("ruta2.puesto"),
			"nico": "Nico"
		}
		. get(actor, "Nico")
	)
	if actor == "mariana" and not datos.has("nombre"):
		nombre = Copy.t("ruta2.chica")
	if actor == "telefono" and nodo == "elvira":
		nombre = "Elvira"
	elif actor == "telefono" and datos.has("nombre"):
		nombre = "Mariana"
	h.hablar("d/" + nodo, nombre, linea, opciones, "" if actor in ["telefono", "movil", "nico"] else actor)


func revisar_cinta():
	if paso == "camara":
		datos.cinta = true
		objetivo("volver_ruben", false)
		j.sonido.play_fx("clic", h.MONITOR)
		if imagenes.has("vial"):
			j.ver("monitor", Copy.t("ruta2.still"), "", imagenes.vial)
		else:
			j.ver("monitor", Copy.t("ruta2.cinta_h"), Copy.t("ruta2.cinta_vial"))
		return
	if j.local._crt:
		j.ver("monitor", Copy.t("mundo.monitor.camara_01_playon"), "", j.local._crt.get_texture())
	else:
		aviso(Copy.t("ruta2.monitor"))


func _refugio():
	if datos.get("casas", false):
		j.gente.ubicar("mariana", Vector3(46.3, 0, 61.65), -1.57)


func accion(id: String) -> bool:
	if fase == "decision" and id == "frente" and not j.edificio.puertas.frente.abierta:
		aviso(Copy.t("ruta2.cerrado"))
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
	elif paso == "regresar" and datos.get("casas", false) and id in ["vec_kiosquera", "mariana"]:
		if id == "vec_kiosquera":
			hablar("patio", id, Copy.t("ruta2.patio"), [Copy.t("ruta2.gracias")])
		elif ruta.recogido and not datos.get("entrego", false):
			hablar("delfin", id, Copy.t("ruta2.espera"), [Copy.t("ruta2.ofrecer_llavero"), Copy.t("ruta2.irme")])
		else:
			hablar("visita", id, Copy.t("ruta2.espera"), [Copy.t("ruta2.irme")])
	elif id == "vec_kiosquera" and paso == "elvira":
		hablar("fotos", id, Copy.t("ruta2.cumple"), [Copy.t("ruta2.revista"), Copy.t("ruta2.encargo")])
	elif id == "vec_mecanico" and paso == "mecanico":
		hablar("remis", id, Copy.t("ruta2.remis"), [Copy.t("ruta2.remis1")])
	elif id == "desvio_auxilio":
		if paso == "cantera":
			datos.cabina = true
			ir("regreso", "libro")
			auxilio.accion(id)
		elif paso == "auxilio":
			auxilio.descolgar(true)
			hablar("sos", "movil", Copy.t("ruta2.sos"), [Copy.t("ruta2.ubicacion"), Copy.t("ruta2.nada")])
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
		aviso(Copy.t("ruta2.barro"))
	elif id == "desvio_objeto":
		ruta.recoger()
		aviso(Copy.t("ruta2.encontre"))
		guardar()
	elif id == "desvio_auto":
		if paso == "salir":
			j.sonido.play_fx("chapa", ruta.CLIO)
			objetivo("auxilio", false)
		j.ver("clio", Copy.t("ruta2.clio"), Copy.t("ruta2.asiento"))
	elif id.begins_with("desvio_"):
		return ruta.accion(id)
	elif id == "surtidor2":
		if paso == "surtidor":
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
		j.local.venta(true, false)
		j.sonido.play_fx("caja", j.nico.position)
		objetivo("ticket")
	elif id == "ticket" and paso == "ticket":
		j.local.venta(true, true)
		j.sonido.play_fx("papel", j.nico.position)
		objetivo("indicar")
	elif id == "caja" or id == "planilla_relevo" or id == "ticket":
		if paso == "anotar_chata" and id == "planilla_relevo":
			datos.anotada = true
			_anotar()
			objetivo("despedir", false)
		elif paso == "firmar" and id == "planilla_relevo":
			terminar()
		elif paso == "registro" and id == "planilla_relevo":
			objetivo("camara", false)
			j.ver("parte", Copy.t("ruta2.contrastar"), registro())
		elif fase == "decision" and id == "planilla_relevo" and paso != "entrega_copia":
			hablar(
				"guardar",
				"nico",
				Copy.t("ruta2.copia"),
				[Copy.t("ruta2.debajo"), Copy.t("ruta2.ambas"), Copy.t("ruta2.pensar")]
			)
		else:
			ronda()
	elif id == "fijo":
		telefono()
	elif id == "monitor":
		revisar_cinta()
	elif id in ["radio", "radio_volumen", "radio_dial"] and paso == "radio":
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
		elif fase == "amenaza" and j.edificio.puertas.frente.abierta:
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
			hablar("inicio", "sergio", Copy.t("ruta2.inicio1"), [Copy.t("ruta2.ser1"), Copy.t("ruta2.ser2")])
		"devolver":
			hablar("cubiertas", "sergio", Copy.t("ruta2.cubiertas"), [Copy.t("ruta2.venis")])
		"terminado":
			hablar("llega", "sergio", Copy.t("ruta2.llega"), [Copy.t("ruta2.voy")])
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
		hablar("torcida", "nico", Copy.t("ruta2.giro"), [Copy.t("ruta2.recta"), Copy.t("ruta2.dejar")])
	else:
		aviso(Copy.t("ruta2.derecho"))


func atender():
	if paso == "vial":
		hablar("vial", "hombre", Copy.t("ruta2.vial1"), [Copy.t("ruta2.v1"), Copy.t("ruta2.v2")])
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
				hablar(
					"amenaza",
					"hombre",
					pregunta,
					[
						Copy.t("ruta2.conoce") if datos.get("visita", false) else Copy.t("ruta2.amenaza1"),
						Copy.t("ruta2.amenaza2")
					]
				)
	elif paso == "indicar":
		if fase == "familia":
			hablar("ruta_familia", "cliente", Copy.t("ruta2.gente"), [Copy.t("ruta2.flecha"), Copy.t("ruta2.kiosco")])
		else:
			hablar(
				"ruta_clio",
				"mariana",
				Copy.t("ruta2.turno_noche"),
				[Copy.t("ruta2.dar_clio"), Copy.t("ruta2.dar_clio2")]
			)
	elif paso == "dar_parte":
		hablar("ruta_oscar", "don_oscar", Copy.t("ruta2.oscar2"), [Copy.t("ruta2.por51"), Copy.t("ruta2.por3")])
	elif paso == "volver_ruben":
		hablar("duda", "ruben", Copy.t("ruta2.duda"), [Copy.t("ruta2.duda1")])
	elif paso == "entrega_copia":
		j.sonido.play_fx("papel", h.VIDRIO)
		hablar("original", "hombre", Copy.t("ruta2.dar_original"), [Copy.t("ruta2.mentir")])
	elif fase == "decision":
		hablar("entregar", "hombre", Copy.t("ruta2.hoja"), [Copy.t("ruta2.hoja1"), Copy.t("ruta2.hoja2")])
	else:
		aviso(meta())


func telefono():
	if paso == "atender":
		j.sonido.descolgar()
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
	elif fase in ["buscar", "aviso", "amenaza"]:
		hablar("temprano", "movil", Copy.t("ruta2.aux"), [Copy.t("ruta2.temprano"), Copy.t("ruta2.mejor")])
	elif fase in ["matrimonio", "clio", "ruben", "comprobar"]:
		hablar("elvira", "telefono", Copy.t("ruta2.kiosco_2"), [Copy.t("ruta2.ella")])
	else:
		aviso(Copy.t("ruta2.ocupado"))


func responder(nodo: String, i: int):
	match nodo:
		"inicio":
			hablar(
				"mandado",
				"sergio",
				Copy.t("ruta2.bici") if i == 0 else Copy.t("ruta2.bici_prestada"),
				[Copy.t("ruta2.bici1")]
			)
		"mandado":
			objetivo("sobre")
		"fotos":
			j.paseo.estado = "dado"
			j.paseo._actualizar()
			hablar(
				"elvira1",
				"vec_kiosquera",
				Copy.t("ruta2.elvira") if i == 0 else Copy.t("ruta2.elvira_chata"),
				[Copy.t("ruta2.elvira1")]
			)
		"elvira1":
			hablar("vecino", "vec_kiosquera", Copy.t("ruta2.remisero1"), [Copy.t("ruta2.gracias")])
		"vecino":
			objetivo("mecanico")
		"remis":
			hablar("huella", "vec_mecanico", Copy.t("ruta2.remis2"), [Copy.t("ruta2.remis3")])
		"huella":
			objetivo("cantera")
		"cubiertas":
			ir("turno", "limpiar")
		"llega":
			ir("vial", "vial")
		"vial":
			datos.desconfio = i == 1
			hablar(
				"vial2",
				"hombre",
				Copy.t("ruta2.beto") if i == 1 else Copy.t("ruta2.beto_sergio"),
				[Copy.t("ruta2.beto1")]
			)
		"vial2":
			hablar("favor", "hombre", Copy.t("ruta2.atajo"), [Copy.t("ruta2.favor")])
		"favor":
			ir("cartel", "buscar_flecha")
		"instalar":
			if i == 1:
				datos.tuerca = true
				hablar("ajustar", "nico", Copy.t("ruta2.tuerca"), [Copy.t("ruta2.ajustar")])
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
			despedir("matrimonio", i == 0 and not ruta.corregido)
		"oscar":
			objetivo("radio")
		"ruta_oscar":
			despedir("clio", i == 1 and not ruta.corregido)
		"ruta_clio":
			despedir("ruben", i == 0 and not ruta.corregido)
		"ruben":
			hablar("mentira", "ruben", Copy.t("ruta2.curva"), [Copy.t("ruta2.pat")])
		"mentira":
			objetivo("registro")
		"duda":
			despedir("comprobar", false)
		"torcida":
			if i == 0:
				ruta.orientar(true)
			if paso == "revisar":
				_seguir_rastro()
			else:
				datos.vio_flecha = true
				guardar()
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
			if nodo == "sos":
				auxilio.descolgar(false)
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
			despedir("amenaza", i == 1 and not ruta.corregido)
		"amenaza":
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
		"llamar":
			if i == 0:
				datos.patrulla = true
				datos.denuncia = true
				if paso in ["presion", "entrega_copia"]:
					guardar()
					aviso(meta())
				else:
					objetivo("resguardar")
			else:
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
			datos.copia = i == 0
			j.sonido.play_fx("papel", h.FIJO)
			if i == 0:
				objetivo("entrega_copia")
			else:
				presion = 0.0
				elenco.presionar()
				objetivo("presion")
		"original":
			resolver(true)


func _seguir_rastro():
	if datos.get("huella", false):
		ir("llamada", "atender")
	else:
		objetivo("rastro")


func _forcejeo(dt: float):
	if not elenco.en_puerta:
		return
	presion += dt
	if presion - dt <= 0:
		if j.lectura != "":
			j.cerrar()
		if datos.get("testigo", false):
			ambiente.volver()
		j.perro.ladrar_hacia(Vector3(0, 1, -4), 2)
		aviso(meta())
	if presion >= 3 and presion - dt < 3:
		j.sonido.play_fx("puerta_tension", Vector3(0, 1, -4))
		aviso(Copy.t("ruta2.cristal"))
	# El teléfono nunca corta una respuesta pendiente.
	if j.ui.modo != "" or j.lectura != "":
		return
	var ayuda: bool = datos.get("patrulla", false)
	var testigo: bool = datos.get("testigo", false)
	if presion >= (6.0 if ayuda else 9.0 if testigo else 13.0):
		if ayuda or testigo:
			if testigo:
				aviso(Copy.t("ruta2.testigo_regresa"))
			else:
				j.sonido.play_fx("bocina", Vector3(8, 1, -15))
				aviso(Copy.t("ruta2.ayuda_cerca"))
		else:
			j.clima.relampago(true)
		resolver(true)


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
	ir("salida", "amanece")


func terminar():
	var ayuda: bool = datos.get("patrulla", false)
	var salvo: bool = datos.get("casas", false) or ayuda
	var testigo: bool = datos.get("testigo", false)
	var pruebas: bool = datos.get("prueba", false)
	if ayuda and pruebas:
		final = Copy.t("ruta2.fin1")
		ultimo = Copy.t("ruta2.ultima1") if datos.get("copia", false) else Copy.t("ruta2.dos_hojas")
	elif salvo or testigo:
		final = Copy.t("ruta2.fin2")
		ultimo = Copy.t("ruta2.ultima2")
	else:
		final = Copy.t("ruta2.fin3")
		ultimo = Copy.t("ruta2.ultima3")
	tarjetas = [
		[
			"06:14",
			Copy.t("ruta2.casa") if datos.casas else (Copy.t("ruta2.movil2") if ayuda else Copy.t("ruta2.ausente"))
		],
		[
			"06:35",
			(
				Copy.t("ruta2.devolvi")
				if datos.get("entrego", false)
				else (Copy.t("ruta2.testigo") if testigo else Copy.t("ruta2.vuelta"))
			)
		],
		[
			"08:20",
			(
				Copy.t("ruta2.faltan2")
				if datos.familia and datos.matrimonio
				else (Copy.t("ruta2.faltan1") if datos.familia or datos.matrimonio else Copy.t("ruta2.siguieron"))
			)
		],
		[
			"15 / 11",
			(
				Copy.t("ruta2.queda")
				if pruebas and ayuda
				else (Copy.t("ruta2.archivo") if pruebas else Copy.t("ruta2.sin"))
			)
		]
	]
	if not h.ensayo:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(archivo()))
	h.etapa = "fin"
	j.sonido.tension("")
	j.ui.corte("06:14", Copy.t("ruta2.firma"))
	cartel = 4.0
