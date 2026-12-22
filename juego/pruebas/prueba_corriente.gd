extends "res://pruebas/arnes_dias.gd"
## La corriente (corriente.gd), el único dueño de las luces de red.
## Los cuatro estados dan la tabla del plan técnico (§3.5): qué hay en el salón, en el depósito y el baño,
## en el playón y el tótem, en los aparatos y en el pueblo. La emergencia del corte es el foco de la caja
## a menor energía y sin sombra; con el generador los tubos van al 60 %.
## En el apagón, 120 s de reloj con parpadeos, los doce eventos de la inquietud, las teclas, la llave de la
## gomería, el sobresalto de la lista y cambios de aspecto: ninguna luz del grupo «red» vuelve a verse,
## ningún lote proyecta sombra, y al volver la red cada lugar queda como estaba.
## El corte que primero titila, el parpadeo que queda anotado como susto del mundo, las luces huérfanas
## que la corriente toma a su cargo y el recorrido del precalentado, que viste los estados sin tocar la
## partida y deja los del apagón para la carga del sábado.
const Luz = preload("res://desvio_luz.gd")
var c
var cambios := []


func rojas() -> Array:
	var lista := []
	for n in get_nodes_in_group("red"):
		if n.visible:
			lista.append(n)
	return lista


func nombres(lista: Array) -> String:
	return str(lista.map(func(n): return str(n.get_parent().name) + " " + str(n.global_position.snappedf(.1))))


## Lo que se ve de cada columna de la tabla, leído del mundo y no de la corriente.
func mundo() -> Dictionary:
	var tubos: Array = j.edificio.tubos_shop
	var caja: Dictionary = tubos[c.CAJA]
	var cuartos: Dictionary = j.edificio.luces_cuarto
	var calle: Array = d.luz._calle.keys()
	var heladeras: Array = c._adoptadas.filter(func(a): return a[1] == "aparatos").map(func(a): return a[0])
	return {
		"tubos": tubos.filter(func(p): return p.foco.visible).size(),
		"nivel": snappedf(caja.foco.light_energy / caja.energia, .01) if caja.foco.visible else 0.0,
		"sombra_caja": caja.foco.shadow_enabled,
		"salon_a_oscuras": j.edificio.sin_luz,
		"neon": j.luces.red if j.luces else false,
		"deposito": cuartos.deposito.foco.visible,
		"bano": cuartos.bano.foco.visible and cuartos.bano.afuera.foco.visible,
		"farol": j.edificio.farol.foco.visible,
		"marquesina": j.playa.luces_marquesina.all(func(l): return l.visible),
		"columnas": j.playa.luces_columnas.all(func(l): return l.visible),
		"playon_apagado": (j.playa.luces_marquesina + j.playa.luces_columnas).all(func(l): return not l.visible),
		"heladera": not j.sonido.sin_aparatos,
		"luz_heladera": not heladeras.is_empty() and heladeras.all(func(l): return l.visible),
		"radio": not j.sonido.radio.sin_red,
		"monitor": not j.local.sin_red,
		"led_visor": j.local._led.visible and j.local.visor.visible,
		"gomeria": not j.gomeria.sin_red,
		"ventanas": not j.afueras.caserio.sin_red,
		"alumbrado": j.afueras.luz_red,
		"faroles": calle.filter(func(l): return l.visible).size(),
		"calle": calle.size(),
	}


func fila(estado: String, m: Dictionary, salon: String, cuartos: bool, playon: bool, aparatos: bool, pueblo: bool):
	var tubos: int = j.edificio.tubos_shop.size()
	ver(c.estado == estado, "estado %s: %s" % [estado, c.estado])
	# Salón: entero, la emergencia de la caja, los tubos al 60 % o nada.
	match salon:
		"si":
			ver(m.tubos == tubos and is_equal_approx(m.nivel, 1.0), "%s: tubos enteros %s" % [estado, m])
			ver(c.hay("shop") and is_equal_approx(c.nivel("shop"), 1.0) and m.neon and not m.salon_a_oscuras, estado)
		"emergencia":
			ver(m.tubos == 1 and is_equal_approx(m.nivel, c.EMERGENCIA), "%s: sólo la emergencia %s" % [estado, m])
			ver(c.emergencia() and not c.hay("shop") and not m.neon and m.salon_a_oscuras, "%s: emergencia" % estado)
			ver(not m.sombra_caja, "%s: la emergencia no proyecta sombra" % estado)
		"sesenta":
			ver(m.tubos == tubos and is_equal_approx(m.nivel, .6), "%s: tubos al 60 %% %s" % [estado, m])
			ver(c.hay("shop") and is_equal_approx(c.nivel("shop"), .6) and m.neon, "%s: salón a media máquina" % estado)
		"no":
			ver(m.tubos == 0 and not c.emergencia() and not c.hay("shop") and not m.neon, "%s: salón sin nada" % estado)
	if salon != "emergencia":
		ver(not c.emergencia(), "%s: sin emergencia" % estado)
	ver(m.deposito == cuartos and m.bano == cuartos, "%s: depósito y baño %s" % [estado, m])
	ver(m.farol == (salon in ["si", "sesenta"]), "%s: el farol del costado del baño sigue al salón" % estado)
	ver(c.hay("deposito") == cuartos and c.hay("bano") == cuartos, "%s: hay() de depósito y baño" % estado)
	ver(m.marquesina == playon and m.columnas == playon and m.playon_apagado == (not playon), "%s: playón" % estado)
	ver(c.hay("playon") == playon and c.hay("totem") == playon, "%s: hay() de playón y tótem" % estado)
	ver(m.heladera == aparatos and m.radio == aparatos and m.monitor == aparatos, "%s: aparatos %s" % [estado, m])
	ver(m.led_visor == aparatos, "%s: la luz del monitor y el visor de la caja siguen a los aparatos" % estado)
	ver(m.luz_heladera == aparatos and c.hay("aparatos") == aparatos, "%s: la luz de las heladeras" % estado)
	ver(m.ventanas == pueblo and is_equal_approx(m.alumbrado, 1.0 if pueblo else 0.0), "%s: pueblo %s" % [estado, m])
	ver(
		m.faroles == (m.calle if pueblo else 0) and c.hay("pueblo") == pueblo,
		"%s: faroles de la calle %s" % [estado, m]
	)


func probar():
	await escena()
	await campana(j, false, true)
	soltar_pantallas()
	c = j.corriente
	c.cambio.connect(func(estado): cambios.append(estado))
	# Lo pintado recibe la luz: sin corriente no queda flotando en el negro. Sólo los dígitos de siete
	# segmentos, el neón y las pantallas son luz propia.
	var propios: Array = [j.local.visor, j.local._rotulo_cam]
	var sueltos := []
	for raiz in [j.edificio, j.local, j.playa, j.tareas, j.utileria]:
		for l: Label3D in raiz.find_children("*", "Label3D", true, false):
			if not l.shaded and l.font != j.g.visor and not l in propios:
				sueltos.append(l.text)
	ver(sueltos.is_empty(), "carteles que brillan solos: %s" % str(sueltos))
	var luz = d.luz
	var clima = j.clima
	# De noche cerrada, con todo prendido: la marquesina por la hora y cada tecla arriba.
	momento(j, "noche_cerrada")
	soltar_pantallas()
	j.utileria.luz("deposito", true)
	j.utileria.luz("bano", true)
	j.gomeria._interruptor(true, false)
	luz._process(1.0)
	var tubos: Array = j.edificio.tubos_shop
	var caja: Dictionary = tubos[c.CAJA]
	var con_sombra: bool = caja.foco.shadow_enabled
	ver(
		caja.foco == j.edificio.luces_shop.front() and caja.foco.get_meta("sombra", false),
		"la caja es el foco con sombra"
	)
	ver(luz._calle.size() >= 4 and luz._calle.keys().all(func(l): return l.is_in_group("red")), "faroles en «red»")
	# Las huérfanas: la corriente las tomó al empezar la partida.
	var adoptadas: Array = c._adoptadas.map(func(a): return a[0])
	ver(adoptadas.size() >= 8, "luces huérfanas a cargo de la corriente: %d" % adoptadas.size())
	ver(adoptadas.all(func(l): return l.is_in_group("red") and l.visible), "y están en el grupo, prendidas")
	for lugar in ["shop", "aparatos", "playon", "gomeria"]:
		ver(c._adoptadas.any(func(a): return a[1] == lugar), "hay huérfanas en «%s»" % lugar)
	var todas: Array = j.mundo.find_children("*", "Light3D", true, false)
	var sueltas: Array = todas.filter(
		func(l): return l is OmniLight3D and l.is_visible_in_tree() and not l.is_in_group("red") and _de_la_estacion(l)
	)
	ver(sueltas.is_empty(), "ninguna luz fija de la estación queda fuera del grupo: " + nombres(sueltas))
	var antes := rojas()
	var energias := {}
	for l in antes:
		energias[l] = l.light_energy

	# 1. La tabla, estado por estado y en el orden del jueves y del sábado.
	fila("red", mundo(), "si", true, true, true, true)
	c.cortar("estacion")
	fila("corte", mundo(), "emergencia", false, false, false, true)
	ver(d.datos.corriente == "corte", "el corte queda en los datos")
	ver(
		rojas().filter(func(l): return _de_la_estacion(l)) == [caja.foco],
		"en el corte, de la estación sólo alumbra la caja"
	)
	# La calidad puede cambiar en pleno corte: la emergencia sigue sin sombra.
	j.aplicar_calidad(j.ajustes.CALIDADES.Baja)
	j.aplicar_calidad(j.ajustes.CALIDADES.Alta)
	ver(not caja.foco.shadow_enabled, "un cambio de calidad no le devuelve la sombra a la emergencia")
	c.generar(true)
	fila("generador", mundo(), "sesenta", true, false, true, true)
	ver(caja.foco.shadow_enabled == con_sombra, "con el generador la caja recupera su sombra")
	# La hora puede cambiar la energía de los tubos: la que rige sigue siendo el 60 %.
	var de_noche: float = caja.energia
	luz.aspecto("atardecer", 0.0)
	luz._process(.5)
	ver(not is_equal_approx(caja.energia, de_noche), "al atardecer el tubo de la caja pide otra energía")
	ver(is_equal_approx(caja.foco.light_energy, caja.energia * .6), "la luz por aspecto no se salta el 60 %")
	luz.aspecto("noche_cerrada", 0.0)
	c.generar(false)
	fila("corte", mundo(), "emergencia", false, false, false, true)
	c.generar(true)
	c.volver()
	fila("red", mundo(), "si", true, true, true, true)
	c.cortar("pueblo")
	fila("apagon", mundo(), "no", false, false, false, false)
	c.generar(true)
	ver(c.estado == "apagon", "el generador no saca de un apagón")
	c.volver()
	fila("red", mundo(), "si", true, true, true, true)
	# La fotocélula del farol: con la marquesina apagada por la hora no alumbra, y vuelve con ella.
	j.playa.corriente(false)
	await process_frame
	await process_frame
	ver(not j.edificio.farol.foco.visible, "de día el farol no alumbra")
	j.playa.corriente(true)
	await process_frame
	await process_frame
	ver(j.edificio.farol.foco.visible, "de noche, sí")
	ver(rojas().size() == antes.size() and antes.all(func(l): return l in rojas()), "vuelve cada luz")
	ver(antes.all(func(l): return is_equal_approx(l.light_energy, energias[l])), "y con la energía de antes")
	ver(caja.foco.shadow_enabled == con_sombra, "y la caja con su sombra")
	ver(cambios == ["corte", "generador", "corte", "generador", "red", "apagon", "red"], "cambios: " + str(cambios))

	# 2. El apagón aguanta 120 s de todo lo que podría prender una luz.
	c.cortar("pueblo")
	luz._process(.5)
	ver(rojas().is_empty(), "apagón: nada prendido al empezar: " + nombres(rojas()))
	ver(luz._lotes.size() > 0, "hay lotes de casas")
	var eventos: Array = j.inquietud.EVENTOS.keys()
	var peor: Array = []
	var con_sombra_lotes := 0
	for n in 1200:
		if n % 90 == 10 and not eventos.is_empty():
			j.inquietud.disparar(eventos.pop_front(), true)
		match n:
			40:
				c.parpadear("shop", 1.2)
				c.parpadear("bano", 2.0)
			120:
				j.utileria.luz("deposito", false)
				j.utileria.luz("deposito", true)
				j.utileria.luz("bano", true)
			200:
				j.inquietud._prender(true)
			260:
				j.gomeria._interruptor(false, true)
				j.gomeria._interruptor(true, true)
			330:
				j.tareas.sustos["trapear"] = 0
				j.tareas._asustado.erase("trapear")
				j.tareas._silencioso = false
				j.tareas._susto("trapear")
			400:
				j.playa.corriente(false)
				j.playa.corriente(true)
			470:
				luz.aspecto("noche", 2.0)
			560:
				# Un aspecto de día en pleno apagón: el sol es del cielo, no de la red.
				luz.aspecto("atardecer", 0.0)
			640:
				luz.fase("sab_apagon", true)
			720:
				j.aplicar_calidad(j.ajustes.CALIDADES.Baja)
				j.aplicar_calidad(j.ajustes.CALIDADES.Alta)
			800:
				c.generar(true)
				j.generador.arrancar_solo()
			900:
				luz.aspecto("niebla", 6.0)
			1000:
				luz.aspecto("apagon", 3.0)
		# El reloj corre después de cada intento: lo que vale es cómo queda el mundo al paso siguiente.
		j.tick(PASO)
		luz._process(PASO)
		clima._process(PASO)
		var ahora := rojas()
		if ahora.size() > peor.size():
			peor = ahora
		con_sombra_lotes += (
			luz._lotes.filter(func(l): return l.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF).size()
		)
	ver(peor.is_empty(), "en 120 s de apagón nadie prendió una luz de red: " + nombres(peor))
	ver(con_sombra_lotes == 0, "ningún lote proyectó sombra en el apagón (%d)" % con_sombra_lotes)
	ver(c.estado == "apagon" and eventos.is_empty(), "sigue el apagón y pasaron los doce eventos")
	ver(not luz._halos.any(func(n): return n.visible), "los halos de los faroles tampoco")
	ver(j.generador.estado != "andando" or c.estado == "apagon", "el generador no cambia el apagón")
	# Al volver, cada lugar como lo dejó su tecla.
	j.generador.reponer({})
	luz.fase(d.fase, true)
	c.volver()
	luz._process(.5)
	j.gomeria._interruptor(true, false)
	j.utileria.luz("bano", true)
	j.utileria.luz("deposito", true)
	var despues := rojas()
	ver(
		despues.size() == antes.size() and antes.all(func(l): return l in despues),
		"después del apagón cada luz queda como estaba: " + nombres(antes.filter(func(l): return not l in despues))
	)
	fila("red", mundo(), "si", true, true, true, true)

	# 3. El corte que primero titila, y el parpadeo con registro.
	cambios.clear()
	c.cortar("pueblo", 1.5)
	ver(c.estado == "red" and cambios.is_empty(), "mientras titila todavía hay red")
	var guinos := 0
	var estaba := true
	for n in 14:
		j.tick(PASO)
		var hay: bool = caja.foco.visible
		guinos += int(estaba and not hay)
		estaba = hay
	ver(guinos >= 2 and c.estado == "red", "titila antes de irse (%d)" % guinos)
	correr(.4)
	ver(c.estado == "apagon" and cambios == ["apagon"] and rojas().is_empty(), "y se va: " + str(cambios))
	correr(2)
	ver(rojas().is_empty() and c._parpadeos.is_empty(), "el parpadeo no la devuelve")
	c.volver()
	d.datos.erase("sustos")
	c.parpadear("shop", 1.0)
	ver(j.sustos.hecho("parpadeo_shop") and d.datos.sustos.parpadeo_shop[2] == "mundo", "el parpadeo queda anotado")
	c.parpadear("shop", 1.0, "tormenta_martes")
	ver(
		d.datos.sustos.tormenta_martes[2] == "mundo" and d.datos.sustos.size() == 2, "con su id: " + str(d.datos.sustos)
	)
	correr(1.5)
	ver(c._parpadeos.is_empty() and tubos.all(func(p): return p.foco.visible), "y termina prendido")
	c.cortar("estacion")
	c.parpadear("shop", 1.0, "sin_luz")
	ver(c._parpadeos.is_empty() and not j.sustos.hecho("sin_luz"), "sin corriente no hay nada que parpadee")
	c.volver()

	# 4. reponer() y el precalentado: vestir un estado no es cambiarlo.
	c.reponer({"corriente": "generador"})
	fila("generador", mundo(), "sesenta", true, false, true, true)
	c.reponer({"corriente": "cualquiera"})
	fila("red", mundo(), "si", true, true, true, true)
	cambios.clear()
	d.datos.corriente = "red"
	c.vestir("apagon")
	ver(rojas().is_empty() and cambios.is_empty() and d.datos.corriente == "red", "vestir no avisa ni toca los datos")
	c.vestir("red")
	ver(rojas().size() == antes.size(), "y se desviste")
	var cerca = j.cercania
	ver(
		cerca.ANIMOS.all(func(a): return a.size() == 9 and a.slice(0, 6).all(func(v): return v is bool)),
		"seis columnas"
	)
	ver(
		cerca.animos(0).all(func(a): return a[6] != "apagon" or not (a[4] or a[5])),
		"Empezar no recorre el apagón con linternas"
	)
	ver(cerca.animos(0).any(func(a): return a[6] == "apagon"), "sí el apagón pelado: lo ve cualquier salto al sábado")
	ver(cerca.animos(0).any(func(a): return a[6] == "corte" and a[4]), "y el corte con un foco de mano")
	var sabado: Array = cerca.animos(4, true)
	ver(
		sabado.size() == 3 and sabado.all(func(a): return a[6] == "apagon" and a[8] == 4 and (a[4] or a[5])),
		"los del apagón con linternas son del sábado"
	)
	ver(cerca.animos(4).size() == cerca.animos(0).size() + sabado.size(), "Continuar en sábado los suma")
	for a in cerca.ANIMOS:
		var donde: Array = cerca.miradores_de(a).map(func(m): return m[0])
		if a[7] == "todos":
			ver(donde.size() == cerca.miradores.size(), "un ánimo de siempre se mira desde todos lados")
		elif a[7] == "tranquera":
			ver(donde == ["tranquera"] and a[8] == 1, "sólo la vista de la tranquera el miércoles")
		else:
			ver("caja" in donde or a[7] == "afuera", "el salón entra en %s" % str(a))
			ver("playon" in donde and not "pueblo" in donde and not "plaza" in donde, "y el pueblo no: %s" % str(donde))
		if a[5]:
			ver(not "caja" in donde and "deposito" in donde, "la sombra de la linterna no entra al salón")
	cerca.mirador("prueba_fondo", Vector3(10, 1.6, 12), Vector3(10, 1.2, 20), "afuera")
	ver(
		"prueba_fondo" in cerca.miradores_de(cerca.ANIMOS[-1]).map(func(m): return m[0]),
		"un mirador nuevo declara su zona"
	)
	cerca.miradores.erase("prueba_fondo")
	cerca.zonas.erase("prueba_fondo")
	# La carga del sábado: recorre los suyos y deja todo como estaba.
	var luces_antes: int = j.mundo.find_children("*", "Light3D", true, false).size()
	var alumbrado: float = luz._alumbrado
	var camara: Camera3D = j.vista.get_camera_3d()
	ver(not cerca.dias_hechos.has(4), "el sábado todavía no se recorrió")
	var entero: bool = await cerca.recorrer_dia(4)
	ver(entero and cerca.dias_hechos.has(4), "la carga del sábado recorre los ánimos del apagón")
	ver(
		c.estado == "red" and cambios.is_empty() and d.datos.corriente == "red",
		"sin cambiar la corriente de la partida"
	)
	ver(rojas().size() == antes.size() and is_equal_approx(luz._alumbrado, alumbrado), "y vuelven las luces")
	ver(j.vista.get_camera_3d() == camara and not cerca.forzado, "la cámara vuelve a ser la de antes")
	await process_frame
	ver(j.mundo.find_children("*", "Light3D", true, false).size() == luces_antes, "los focos del recorrido se van")
	var otra_vez: bool = await cerca.recorrer_dia(4)
	var cuadros_tranquera := [0]
	var revisar_vista := func():
		var actual: Camera3D = j.vista.get_camera_3d()
		if actual == camara:
			return
		cuadros_tranquera[0] += 1
		ver(not luz.sol.visible, "en la tranquera ya se apagó el sol")
		ver(is_equal_approx(actual.fov, j.nico.cam.fov), "la vista tiene el campo visual de Nico")
		if j.verde.activo:
			ver(not j.verde._muestras.visible, "la tranquera se dibuja sin las luces de prueba")
	set_meta(&"carga_dia", true)
	process_frame.connect(revisar_vista)
	var miercoles: bool = await cerca.recorrer_dia(1)
	process_frame.disconnect(revisar_vista)
	ver(cuadros_tranquera[0] > 0, "se alcanzó a dibujar la vista del miércoles")
	if j.verde.activo:
		ver(j.verde._muestras.visible, "vuelven las muestras para el resto de la carga")
	remove_meta(&"carga_dia")
	await process_frame
	ver(not j.verde._muestras.is_visible_in_tree(), "las muestras quedan fuera de la partida")
	ver(miercoles and cerca.dias_hechos.has(1), "el miércoles se prepara la vista de la tranquera")
	ver(j.vista.get_camera_3d() == camara and not cerca.forzado, "el miércoles también devuelve la cámara")
	ver(c.estado == "red" and cambios.is_empty(), "preparar la tranquera no cambia la corriente")
	var sin_animos: bool = await cerca.recorrer_dia(2)
	ver(not otra_vez, "y no se repite")
	ver(not sin_animos, "un día sin ánimos propios no recorre nada")
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print(
		"CORRIENTE | red=",
		get_nodes_in_group("red").size(),
		" adoptadas=",
		adoptadas.size(),
		" intrusas=",
		c.intrusas,
		" errores=",
		fallos
	)
	quit(1 if fallos else 0)


## Una luz fija de la estación: del edificio, el interior, el playón, la lista de Sergio, la gomería o luces.gd.
func _de_la_estacion(l: Node) -> bool:
	for dueno in [j.edificio, j.local, j.playa, j.tareas, j.gomeria, j.luces]:
		if dueno and dueno.is_ancestor_of(l):
			return true
	return false
