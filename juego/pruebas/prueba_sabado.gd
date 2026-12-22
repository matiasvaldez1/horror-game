extends "res://pruebas/arnes_dias.gd"
## El sábado de punta a punta (dia_sabado.gd; guion §10), sin ventana y con el reloj del juego:
##   · sab_turno: Tito y las gomas, la nota de Sergio (con y sin el renglón del volante), el pasaje de la
##     madre y su respuesta, la familia de paso y Chiquito, que se calla;
##   · sab_apagon: el apagón de todo el pueblo, doña Irma, el generador sin capuchón, el fijo con sus tres
##     salidas y la que queda si no atiende, las guiñadas y la linterna que cruza;
##   · las arenas: el día viste la persecución (el vidrio, la llave del gancho, los armarios, la
##     tranquerita, Camila de espaldas en el claro y en la pasarela, Chiquito) y Nico piensa sólo si se
##     traba; sin objetivo en pantalla;
##   · la captura y el punto de control de la elección.
## El sigilo en sí lo juega prueba_persecucion; la elección y los finales, prueba_finales.
const Arenas = preload("res://persecucion_arenas.gd")
const Rutinas = preload("res://rutinas.gd")
var p
var s


func ir_a(tramo: String, paso: String, extra := {}):
	for i in DiasDev.ESCENAS.size():
		if DiasDev.ESCENAS[i][0] == tramo and DiasDev.ESCENAS[i][1] == paso:
			saltar(i)
	for k in extra:
		d.datos[k] = extra[k]
	s = d._dia
	p = j.persecucion


func hasta(condicion: Callable, tope := 60.0) -> bool:
	var t := 0.0
	while t < tope and not condicion.call():
		correr(.2)
		t += .2
	return condicion.call()


func en_charla(nodo: String) -> bool:
	return j.ui.modo == "dialogo" and h.pendiente == "d/" + nodo


func zona(id: String) -> Area3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == id and a.is_inside_tree() and a.collision_layer != 0:
			return a
	return null


# --- 19:30 · Llegada ----------------------------------------------------------------


func turno():
	ir_a("sab_turno", "tito")
	ver(d.dia == 4 and j.hud.reloj.text == "19:30", "el sábado empieza a las 19:30")
	ver(not j.gente._actores.sergio.raiz.visible, "Sergio no está")
	ver(j.cosas_nico.mochila_lugar() == "hombro", "Nico llega con la mochila al hombro")
	ver(j.perro.tarea == "atado", "Chiquito está atado enfrente")
	ver(d.meta() == Copy.t("sabado.objetivo.tito"), "el objetivo es Tito")
	var tito = j.gente._actores.vec_tito
	ver(tito.raiz.visible and tito.raiz.position.distance_to(j.cosas_nico.AUTO) < 2.4, "Tito está junto al auto blanco")
	ver(d.texto("vec_tito") == Copy.t("accion.hablar"), "se le puede hablar")
	usar("vec_tito")
	ver(en_charla("tito") and j.ui.texto.text == Copy.t("sabado.tito_gomas"), "«Esto no es un clavo, porteño.»")
	ver(j.ui.cabecera.text == Copy.t("tito.nombre"), "habla Tito, no Nico (%s)" % j.ui.cabecera.text)
	resp(0)
	ver(en_charla("tito_debes") and j.ui.texto.text == Copy.t("sabado.tito_debes"), "«¿A quién le debés, vos?»")
	ver(j.ui.opciones == [Copy.t("sabado.nico_calla")], "Nico no contesta")
	resp(0)
	ver(d.paso == "nota", "y sigue la nota (%s)" % d.paso)
	ver(j.hud.texto.text == Copy.t("sabado.tito_lunes"), "«Y bueh. El lunes.»")
	ver(j.gente.en_camino("vec_tito") and tito.area.collision_layer == 0, "Tito se va")
	# La nota de Sergio, para quien arrancó el volante el viernes.
	d.datos.volante = "arrancado"
	ver(zona("sab_nota") != null and d.texto("sab_nota") == Copy.t("sabado.accion.nota"), "hay una hoja sobre la caja")
	s.accion("sab_nota")
	ver(j.lectura == "sab_nota", "se lee como un papel")
	var nota: String = j.hud.parrafo.text
	ver("Sampacho" in nota and "El lunes no hace falta que vengas." in nota, "la nota de Sergio")
	ver(not Copy.t("sabado.nota_sergio_volante") in nota and not "{" in nota, "sin el renglón del volante")
	ver(nota.strip_edges().ends_with("S."), "firmada con una S")
	j.cerrar()
	correr(.3)
	ver(d.paso == "sms" and d.datos.get("sab_nota", false), "leída la nota, sigue el turno")
	# El pasaje.
	j.celular.prender("guion")
	ver(hasta(func(): return d.bandeja.estado("mama_sabado") == "nuevo", 10.0), "llega el mensaje del pasaje")
	ver(d.bandeja.cuando("mama_sabado") == "18/11 19:45", "a las 19:45 (%s)" % d.bandeja.cuando("mama_sabado"))
	ver(d.bandeja.texto("mama_sabado") == Copy.t("sms.mama_sabado"), "«Saque pasaje.»")
	ver(d.bandeja.respuestas("mama_sabado").size() == 1, "una sola respuesta: «No vengas, ma.»")
	ver(d.bandeja.responder("mama_sabado", 0), "se la puede mandar")
	ver(d.datos.get("sab_madre") == "no", "queda anotada, sin puntos")
	ver(d.conciencia.enfrenta() == d.conciencia.enfrenta(), "no es una decisión")
	ver(hasta(func(): return d.bandeja.estado("mama_sabado_no") != "", 22.0), "y ella contesta desde la terminal")
	ver(d.bandeja.cuando("mama_sabado_no") == "18/11 19:52", "a las 19:52")
	ver(hasta(func(): return d.paso == "familia", 70.0), "sigue la familia (%s)" % d.paso)
	# La familia, de paso.
	ver(d.elenco.visita.get("quien") == "cliente" and d.elenco.visita.get("auto") == "rural", "la rural de la familia")
	ver(hasta(func(): return d.elenco.estado == "espera", 60.0), "llegan al surtidor (%s)" % d.elenco.estado)
	ver(d.texto("cliente") == Copy.t("sabado.accion.despachar"), "se los despacha")
	ver(d.texto("surtidor2") == d.texto("cliente"), "el pico y el cliente ofrecen lo mismo")
	usar("surtidor2")
	correr(1.0)
	ver(j.playa._en_uso.visible, "se ve la carga de la rural")
	ver(d.texto("cliente") == "", "una sola vez")
	ver(hasta(func(): return d.paso == "calla", 80.0), "siguen viaje y falta poco para cerrar (%s)" % d.paso)
	# Chiquito se calla.
	ver(s._ladra == "banquina", "Chiquito le ladra a la banquina")
	ver(hasta(func(): return s._ladra == "", 12.0), "a las 21:10 se calla de golpe")
	ver(hasta(func(): return d.fase == "sab_apagon", 40.0), "y se corta la luz (%s)" % d.fase)
	# La otra nota: con el volante pegado el viernes.
	ir_a("sab_turno", "nota", {"volante": "pegado"})
	s.accion("sab_nota")
	nota = j.hud.parrafo.text
	var renglon: int = nota.find(Copy.t("sabado.nota_sergio_volante"))
	ver(
		renglon > nota.find("El lunes") and renglon < nota.rfind("S."), "«Vi el papel del surtidor.», antes de la firma"
	)
	j.cerrar()
	# Nadie le habla a Tito: lo de las gomas lo dice igual, y sigue.
	ir_a("sab_turno", "tito")
	ver(hasta(func(): return d.paso == "nota", 104.0), "Tito no espera para siempre")
	ver(j.hud.texto.text == Copy.t("sabado.tito_gomas"), "lo de las gomas se oye igual")


# --- 21:15 · El apagón --------------------------------------------------------------


func apagon():
	ir_a("sab_apagon", "apagon")
	ver(j.corriente.estado == "apagon", "se va la luz de todo el pueblo")
	ver(j.generador.roto and j.generador.candado_abierto, "el generador no arranca: le falta el capuchón")
	ver(j.cosas_nico.mochila_lugar() == "armario", "la mochila está en el armario")
	ver(
		j.sustos.hecho("generador_roto") and d.datos.sustos.generador_roto[2] == "real",
		"el rastro real del sábado queda anotado"
	)
	ver(
		j.musica.sonando().pieza_pedida == "corte_luz" or j.musica.sonando().pieza == "corte_luz",
		"la pieza del corte, después"
	)
	ver(hasta(func(): return d.paso == "irma", 16.0), "doña Irma (%s)" % d.paso)
	var irma = j.gente._actores[Rutinas.IRMA]
	ver(irma.raiz.visible and irma.raiz.position.distance_to(Rutinas.IRMA_CASA) < 3.0, "grita desde su puerta")
	correr(1.0)
	ver(j.hud.texto.text == Copy.t("sabado.irma_apagon"), "«¡Se cortó en todo el pueblo!»")
	ver(hasta(func(): return d.paso == "generador", 24.0), "el generador (%s)" % d.paso)
	j.generador.puerta = true
	j.generador.nafta = true
	j.generador.accion("generador_piola")
	ver(j.generador.estado == "roto" and j.corriente.estado == "apagon", "tirar de la piola no arranca nada")
	ver(j.musica.sonando().tension > .4, "«Lo arrancaron.»: la tensión sube después")
	ver(hasta(func(): return d.paso == "fijo", 80.0), "suena el fijo (%s)" % d.paso)
	ver(d.llamadas.sonando == "fijo_sabado" and d.llamadas.sonando_en() == "fijo", "es el fijo")
	ver(j.musica.sonando().tension == 0.0, "la música se calla para la llamada")
	ver(d.texto("fijo") == Copy.t("sabado.accion.fijo"), "se puede atender")
	# Las tres salidas, y la del que no atiende. Ninguna puntúa.
	var puntos: int = d.conciencia.enfrenta()
	for salida in [[0, "no_se", "sabado.fijo_resp_no_se"], [1, "andate", "sabado.fijo_resp_andate"], [2, "colgo", ""]]:
		ir_a("sab_apagon", "fijo")
		ver(d.llamadas.sonando == "fijo_sabado", "suena (%s)" % salida[1])
		usar("fijo")
		ver(en_charla("fijo") and j.ui.texto.text == Copy.t("sabado.fijo_julian"), "«Nico. Soy Julián.»")
		ver(j.ui.cabecera.text == Copy.t("sabado.fijo_nombre"), "el aparato no dice quién llama")
		ver(d.llamadas.callado(), "el ambiente baja mientras habla")
		resp(0)
		ver(
			en_charla("fijo_dos") and j.ui.texto.text == Copy.t("sabado.fijo_julian_dos"),
			"«Decime dónde está mi hermana.»"
		)
		ver(
			(
				j.ui.opciones
				== [Copy.t("sabado.fijo_op_no_se"), Copy.t("sabado.fijo_op_andate"), Copy.t("sabado.fijo_op_colgar")]
			),
			"tres respuestas"
		)
		resp(salida[0])
		if salida[2] != "":
			ver(en_charla("fijo_fin") and j.ui.texto.text == Copy.t(salida[2]), "lo que contesta a «%s»" % salida[1])
			resp(0)
		ver(d.datos.get("sab_fijo") == salida[1], "queda anotado: %s" % d.datos.get("sab_fijo"))
		ver(d.paso == "cruza" and not d.llamadas.callado(), "cuelga y cruza (%s)" % d.paso)
		ver(d.conciencia.enfrenta() == puntos, "no da puntos")
	# Puede vencer tanto la pregunta de Julián como su réplica después de contestar.
	for contesto in [false, true]:
		ir_a("sab_apagon", "fijo")
		usar("fijo")
		resp(0)
		if contesto:
			resp(0)
		var anterior: String = d.datos.get("sab_fijo", "")
		ver(d.llamadas.callado(), "atendió antes de dejar la charla abierta")
		correr(d.CHARLA_TOPE + 1.0)
		ver(d.paso == "cruza" and not d.llamadas.callado(), "al vencer la charla, cuelga y cruza sin otra espera")
		ver(
			d.llamadas.linea_atendida == "" and d.llamadas.estado("fijo_sabado") == "atendida",
			"el fijo queda libre y la llamada cuenta como atendida"
		)
		ver(d.datos.get("sab_fijo", "") == anterior, "el vencimiento respeta lo respondido")
	ir_a("sab_apagon", "fijo")
	ver(not p.foco_suelto(), "retomar la llamada no deja la linterna del cruce anterior en la ruta")
	ver(hasta(func(): return d.paso == "cruza", 20.0), "si no atiende, también cruza")
	ver(d.datos.get("sab_fijo") == "no_atendio" and d.llamadas.estado("fijo_sabado") == "perdida", "queda como perdida")
	# Las dos guiñadas, la linterna y la estación.
	var auto: Node3D = j.acecho.auto()
	ver(auto.visible and auto.position.distance_to(j.acecho.ENFRENTE) < .1, "el auto gris está enfrente")
	ver(auto.find_children("*", "Light3D", true, false).is_empty(), "sus ópticas no son una luz")
	ver(hasta(func(): return p.foco_suelto() and p.foco.visible, 4.0), "queda a oscuras y se prende una linterna")
	ver(j.musica.sonando().estado == "recorre", "la música llega después de las guiñadas")
	var antes: Vector3 = p.foco.global_position
	correr(3)
	ver(p.foco.global_position.z > antes.z + 1.0, "la linterna cruza la ruta")
	ver(hasta(func(): return d.fase == "sab_estacion", 14.0), "y empieza la persecución (%s)" % d.fase)
	ver(p.activa and p.arena == 0 and not p.foco_suelto(), "en la estación, con la linterna en la mano de Julián")
	ver(not j.edificio.puertas.frente.abierta, "el frente queda con llave")
	ver(j.hud.texto.text == "" or j.hud.tiempo <= 0.0, "sin objetivo en pantalla")


# --- Las arenas, vestidas por el día ----------------------------------------------------


func arenas():
	ir_a("sab_estacion", "arena")
	h.ensayo = false
	ver(p.activa and p.arena == 0 and j.sin_congelar, "la estación: el mundo no se detiene")
	correr(.2)
	ver(j.hud.texto.text == "" or j.hud.tiempo <= 0.0, "sin objetivo en pantalla al entrar (%s)" % j.hud.texto.text)
	ver(d.meta() != "", "aunque el día sepa qué pensaría Nico")
	ver(s._ladra == "" and not d.datos.get("sab_vidrio", false), "Chiquito todavía no ladra")
	ver(hasta(func(): return j.edificio.vidrio_roto(), 56.0), "Julián rompe el vidrio bajo de la puerta")
	ver(d.datos.get("sab_vidrio", false) and s._ladra == "estacion", "y Chiquito vuelve a ladrar")
	# La cerradura del depósito pide la llave del gancho.
	ver(j.utileria.llave == "gancho", "la llave está en el gancho")
	p.t_arena = 121.0
	correr(.3)
	ver(p.salida_abierta(), "la cerradura ya responde")
	j.hud.aviso("")
	p.accion("deposito_cerradura")
	ver(p.trabando(), "Nico la prueba")
	correr(.2)
	ver(
		not p.trabando() and j.hud.texto.text == Copy.t("sabado.nico_gancho"),
		"sin la llave no hay caso: «La llave. En el gancho.»"
	)
	j.utileria.llave_en("nico", false)
	j.nico.position = Vector3(4.1, .04, 2.6)
	p.usar_forzado = true
	p.accion("deposito_cerradura")
	correr(.2)
	ver(p.trabando(), "con la llave, sí")
	p.usar_forzado = false
	p.soltar_tranca()
	# Si llama a Julián, el teléfono suena donde esté él.
	ver(p.julian_presente() and s.responder("llamar:julian", 0), "llamar a Julián lo delata")
	ver(d.datos.get("sab_llamo_julian", false), "queda anotado")
	# El empujón: a los 60 s sin avanzar.
	j.utileria.llave_en("gancho", false)
	j.hud.aviso("")
	s._sin_avanzar = 59.9
	correr(.3)
	ver(j.hud.texto.text == Copy.t("sabado.nico_gancho"), "a los 60 s, Nico piensa en la llave")
	# El depósito: los armarios, la revelación, la tranquerita.
	correr(.6)
	s.avanzar_paso()
	ver(hasta(func(): return d.fase == "sab_deposito", 2.0), "pasa al depósito (%s)" % d.fase)
	ver(d.paso == "puerta" and j.hud.texto.text == "", "sin objetivo en pantalla")
	ver(d.leer() != null and d.leer().fase == "sab_deposito", "el punto de control es la entrada de la arena")
	var tranquera: Area3D
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id", "") == "fondo_tranquera":
			tranquera = a
	ver(tranquera.collision_layer == 0, "la tranquerita del fondo no ofrece otra cosa: el alambre es de la persecución")
	ver(not j.local.armarios[0].abierto and not j.local.armarios[2].abierto, "los armarios empiezan cerrados")
	ver(hasta(func(): return j.local.armarios[0].abierto, 56.0), "Julián abre el primero")
	ver(not j.local.armarios[2].abierto, "uno por uno")
	ver(hasta(func(): return p.revelaciones == 1, 10.0), "la revelación")
	ver(j.local.armarios[2].abierto, "en el tercero, la mochila")
	ver(d.paso == "revelacion" and d.datos.get("sab_revelada", false), "queda anotada (%s)" % d.paso)
	ver(d.datos.get("nico_revelado", false), "la billetera y el llavero salen de la mochila")
	ver(j.musica.sonando().estado == "" or j.musica.sonando().linea > 0.0, "la música se corta en seco para la línea")
	ver(hasta(func(): return d.fase == "sab_sendero", 40.0), "el grito lo saca al sendero (%s)" % d.fase)
	ver(p._dichas.has("b_donde"), "«¡DECIME DÓNDE LA DEJASTE!»")
	ver(j.fondo.tranquera_abierta() and tranquera.collision_layer == 2, "la tranquerita queda abierta")
	ver(
		d.leer().fase == "sab_sendero" and int(d.leer().datos.get("sab_arena", -1)) == 2,
		"y guarda la entrada del sendero"
	)
	# Camila en el claro: sólo del otro lado del tala caído.
	ver(j.culpa.activa() == "", "en el sendero no hay nadie más")
	j.nico.position = Vector3(-6.4, .05, 41.0)
	correr(.3)
	ver(j.culpa.activa() == "claro_espaldas", "en el claro, ella: de espaldas, mirando la tierra")
	ver(j.musica.vedada, "con ella, silencio")
	ver(j.sustos.hecho("claro_espaldas"), "queda en el registro como culpa")
	var camila = j.gente._actores.mariana
	ver(camila.area.collision_layer == 0, "no se le puede hablar")
	j.nico.position = Vector3(-8.0, .05, 27.0)
	j.nico.rotation.y = 0.0
	ver(hasta(func(): return j.culpa.activa() == "", 4.0), "y cuando Nico vuelve al sendero, no está")
	# El único pensamiento después de la revelación, y no se repite.
	j.hud.aviso("")
	s._sin_avanzar = 59.9
	correr(.3)
	ver(j.hud.texto.text == Copy.t("sabado.nico_despues"), "«Sabía que iba a venir.»")
	j.hud.aviso("")
	s._sin_avanzar = 59.9
	correr(.3)
	ver(j.hud.texto.text != Copy.t("sabado.nico_despues"), "una sola vez")
	# El tajamar: ella en la pasarela, del otro lado de la cadena.
	correr(.6)
	s.avanzar_paso()
	ver(hasta(func(): return d.fase == "sab_tajamar", 2.0), "baja al tajamar (%s)" % d.fase)
	ver(j.culpa.activa() == "pasarela_espaldas", "en la pasarela, de espaldas")
	ver(
		camila.raiz.position.y > 1.2 and camila.raiz.position.z < j.tajamar.PARED_Z.y,
		"del otro lado de la cadena, sobre el paredón"
	)
	ver(zona("tajamar_cadena") != null, "la cadena y el candado están")
	# La captura es un lugar.
	correr(.6)
	s.avanzar_paso()
	ver(hasta(func(): return d.paso == "captura" and j.finales.estado == "captura", 2.0), "la captura (%s)" % d.paso)
	var n: Vector3 = j.nico.position
	ver(Arenas.captura(j.tajamar).has_point(Vector2(n.x, n.z)), "al pie del paredón")
	ver(not j.tajamar.en_agua(n), "en el barro, no en el agua")
	ver(s._ladra == "", "Chiquito deja de ladrar")
	ver(p.foco_suelto(), "la linterna de Julián se le cae")
	ver(not j.sin_congelar, "desde acá las charlas frenan la vista, como siempre")
	ver(hasta(func(): return en_charla("captura"), 3.0), "Julián habla")
	ver(j.ui.texto.text == Copy.t("sabado.julian_foto"), "«Acá le sacaste la foto.»")
	ver(j.ui.cabecera.text == Copy.t("movi.julian"), "con su nombre (%s)" % j.ui.cabecera.text)
	resp(0)
	ver(d.fase == "sab_final" and d.paso == "eleccion", "y pregunta (%s / %s)" % [d.fase, d.paso])
	ver(d.leer() != null and d.leer().fase == "sab_final", "la elección es un punto de control")
	ver(j.hud.reloj.text == "21:42", "a las 21:42")
	h.ensayo = true
	# El que no corrió.
	ir_a("sab_tajamar", "arena", {"sab_quieto": true})
	correr(.6)
	s.avanzar_paso()
	ver(hasta(func(): return en_charla("captura"), 5.0), "la captura del que no corrió")
	ver(j.ui.texto.text == Copy.t("sabado.julian_quieto"), "«¿Por qué no corriste?»")
	resp(0)


func probar():
	await escena()
	await campana(j, false, true)
	soltar_pantallas()
	turno()
	apagon()
	arenas()
	j.persecucion.limpiar()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("SABADO | errores=", fallos)
	quit(1 if fallos else 0)
