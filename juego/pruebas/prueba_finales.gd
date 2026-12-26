extends "res://pruebas/arnes_dias.gd"
## Los dos finales (finales.gd, plano_final.gd; CINCO-DIAS-TECNICO.md §3.12), sin ventana y con el reloj
## del juego:
##   · ENTREGARSE y HUIR están en las 64 combinaciones de enfrentar o evadir; negar, una sola vez;
##   · las tachadas de la confesión con enfrenta() de 0 a 6 (7 / 35 / 22) y «Perdoname», nunca;
##   · una tachada no se elige por número, por tecla ni por clic; un toque en los primeros dos segundos
##     de la elección no elige, y de entrada no hay nada apuntado;
##   · HUIR pide exactamente tres pulsaciones, no hay vuelta después de la primera y entre golpes espera
##     sin quedar mudo;
##   · sin entrada no hay final y Julián dice una línea cada 40 s, en orden;
##   · cada final con cada valor de celular_cami, con y sin «negar»: las variantes del teléfono, las
##     tarjetas en orden, el último mensaje de la madre y la pantalla de cierre con su nombre y su frase;
##   · el guardado se borra al terminar.
## Los planos fijos no se ruedan sin ventana (plano_final los saltea): lo que se ve está en el recorrido
## con ventana (medicion/recorrido_sabado.gd).
const Finales = preload("res://finales.gd")
const ENFRENTA := {
	"madre": "medias",
	"sergio": "mujer",
	"tapar": "miro",
	"noticia": "escucho",
	"celular_cami": "guardo",
	"mensajes_cami": "abrio"
}
const EVADE := {
	"madre": "ignoro",
	"sergio": "chiste",
	"tapar": "volvio",
	"noticia": "cambio",
	"celular_cami": "tiro",
	"mensajes_cami": "borro"
}
const H_TARJETAS := [
	"final.h_tarjeta_julian",
	"final.h_tarjeta_madre",
	"final.h_tarjeta_auto",
	"final.h_tarjeta_monte",
	"final.h_tarjeta_perro",
	"final.h_tarjeta_camila"
]
var f
var corridas := 0


## Deja la campaña en la elección (o en otro paso del final) con esas decisiones.
func al_final(decisiones: Dictionary, paso := "eleccion", extra := {}):
	for i in DiasDev.ESCENAS.size():
		if DiasDev.ESCENAS[i][0] == "sab_final" and DiasDev.ESCENAS[i][1] == paso:
			saltar(i, "enfrenta")
	d.datos.decisiones = decisiones.duplicate()
	d.datos["celular_cami_donde"] = "tajamar" if decisiones.get("celular_cami", "") == "tiro" else "mochila"
	for k in extra:
		d.datos[k] = extra[k]
	j.tajamar.reponer(d.datos)
	f = j.finales
	corridas += 1


func hasta(condicion: Callable, tope := 60.0) -> bool:
	var t := 0.0
	while t < tope and not condicion.call():
		correr(.2)
		t += .2
	return condicion.call()


func en_charla(nodo: String) -> bool:
	return j.ui.modo == "dialogo" and h.pendiente == "d/" + nodo


func tecla_ui(k: Key):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j.ui.entrada(e)


func con(decisiones: Dictionary, cambios: Dictionary) -> Dictionary:
	var copia := decisiones.duplicate()
	copia.merge(cambios, true)
	return copia


# --- Las 64 combinaciones ---------------------------------------------------------


func combinaciones():
	al_final(ENFRENTA)
	var cuenta := {"callar": 0, "irse": 0, "mate": 0}
	for mascara in 64:
		var decisiones := {}
		var n := 0
		for k in d.conciencia.DECISIONES.size():
			var fila: Array = d.conciencia.DECISIONES[k]
			var enfrenta: bool = (mascara >> k) & 1 == 1
			n += int(enfrenta)
			# Con cualquier valor de evasión da lo mismo: se alternan.
			decisiones[fila[0]] = fila[2][0] if enfrenta else fila[3][mascara % fila[3].size()]
		d.datos.decisiones = decisiones
		ver(d.conciencia.enfrenta() == n, "enfrenta cuenta %d" % n)
		for nego in [false, true]:
			d.datos.sab_nego = nego
			var o: Array = f.opciones()
			ver(
				o.size() == 3 and o[0][0] == "entrega" and o[2][0] == "huida",
				"tres salidas en la combinación %d" % mascara
			)
			ver(o[0][2] and o[2][2], "entregarse y huir están siempre (%d, enfrenta %d)" % [mascara, n])
			ver(o[1][0] == "negar" and o[1][2] == (not nego), "negar se gasta (%d)" % mascara)
		d.datos.erase("sab_nego")
		var c := {}
		for fila in f.confesion():
			c[fila[0]] = fila[2]
		ver(c.callar, "«…» siempre se puede (%d)" % mascara)
		ver(not c.perdon, "«Perdoname.» no se habilita nunca (%d)" % mascara)
		ver(c.irse == (n >= 2), "«No la dejé irse.» desde 2 (%d, enfrenta %d)" % [mascara, n])
		ver(c.mate == (n >= 4), "«La maté yo.» desde 4 (%d, enfrenta %d)" % [mascara, n])
		cuenta["mate" if c.mate else ("irse" if c.irse else "callar")] += 1
	ver(
		cuenta.callar == 7 and cuenta.irse == 35 and cuenta.mate == 22,
		"7 dejan sólo «…», 35 abren «No la dejé irse.» y 22 «La maté yo.»: %s" % str(cuenta)
	)


# --- La elección: gracia, nada apuntado y tachadas ---------------------------------


func eleccion():
	al_final(ENFRENTA, "eleccion", {"sab_nego": true})
	ver(hasta(func(): return en_charla("eleccion"), 4.0), "la pregunta llega sola")
	ver(j.ui.texto.text == Copy.t("sabado.julian_pregunta"), "Julián pregunta dónde está")
	ver(
		j.ui.opciones == [Copy.t("sabado.op_entregarse"), Copy.t("sabado.op_negar"), Copy.t("sabado.op_huir")],
		"las tres respuestas, en orden"
	)
	ver(j.ui.tachadas == [1], "negar ya se usó: está tachada (%s)" % str(j.ui.tachadas))
	ver(f.p.foco_suelto() and f.p.foco.visible, "la linterna de Julián quedó en el piso, prendida")
	ver(f.p.foco.global_position.distance_to(j.nico.position) < 1.2, "a dos palmos de la mano de Nico")
	ver(j.culpa.activa() == "pasarela_espaldas", "ella está en la pasarela, del otro lado de la cadena")
	ver(not j.musica.vedada, "y lo que pasó acá ya pasó: la música puede volver")
	# Como la ve quien juega: con la gracia puesta.
	j.ui.instantaneo = false
	j.ui.decisivo()
	ver(j.ui.seleccion == -1, "de entrada no hay nada apuntado")
	ver(j.ui.gracia > 1.9, "dos segundos de gracia")
	tecla_ui(KEY_1)
	tecla_ui(KEY_E)
	tecla_ui(KEY_ENTER)
	j.ui.botones[0].pressed.emit()
	ver(d.paso == "eleccion" and f.estado == "eleccion", "un toque en los primeros dos segundos no elige")
	j.ui._process(2.1)
	tecla_ui(KEY_E)
	ver(d.paso == "eleccion", "sin nada apuntado, la tecla de usar no elige")
	# La tachada: ni con el número, ni con la tecla, ni con un clic.
	tecla_ui(KEY_2)
	ver(d.paso == "eleccion", "la tachada no se elige con el número")
	j.ui.botones[1].pressed.emit()
	ver(d.paso == "eleccion", "ni con un clic")
	tecla_ui(KEY_DOWN)
	ver(j.ui.seleccion == 0, "la primera flecha entra por arriba")
	tecla_ui(KEY_DOWN)
	ver(j.ui.seleccion == 2, "y la flecha saltea la tachada (%d)" % j.ui.seleccion)
	j.ui.elegir_respuesta(1)
	ver(d.paso == "eleccion" and en_charla("eleccion"), "ni apuntándola a mano")
	j.ui.instantaneo = true
	tecla_ui(KEY_1)
	ver(d.paso == "entrega" and d.datos.get("sab_final") == "entrega", "el número elige: entregarse")


# --- La única espera sin tope -----------------------------------------------------


func espera():
	al_final(EVADE)
	ver(hasta(func(): return en_charla("eleccion"), 4.0), "la pregunta llega sola")
	var lineas := [j.ui.texto.text]
	var mudo := 0.0
	var peor := 0.0
	var hablo: int = d.habladas
	for n in 2000:
		correr(.1)
		mudo += .1
		if d.habladas != hablo:
			hablo = d.habladas
			peor = maxf(peor, mudo)
			mudo = 0.0
			lineas.append(j.ui.texto.text)
	ver(d.final == "" and d.paso == "eleccion" and en_charla("eleccion"), "sin entrada no hay final: sigue preguntando")
	ver(peor <= 40.05 and peor >= 38.0, "una línea cada 40 s (%.1f)" % peor)
	var esperadas := [
		Copy.t("sabado.julian_pregunta"),
		Copy.t("sabado.julian_espera"),
		Copy.t("sabado.julian_espera_dos"),
		Copy.t("sabado.julian_espera_tres"),
		Copy.t("sabado.julian_espera"),
	]
	ver(lineas.slice(0, 5) == esperadas, "en orden, y vuelve a empezar: %s" % str(lineas))
	ver(j.ui.seleccion == -1, "cada vez que pregunta, nada apuntado")
	ver(f.opciones()[0][2] and f.opciones()[2][2], "y las dos salidas siguen ahí")


# --- La confesión -----------------------------------------------------------------


func confesion():
	for n in 7:
		var decisiones := EVADE.duplicate()
		var claves := ["madre", "sergio", "tapar", "noticia", "mensajes_cami", "celular_cami"]
		for k in n:
			decisiones[claves[k]] = ENFRENTA[claves[k]]
		al_final(decisiones, "entrega", {"sab_telefono": "julian"})
		ver(hasta(func(): return en_charla("e_viva"), 6.0), "«¿Está viva?» con enfrenta %d" % n)
		ver(
			j.ui.texto.text == Copy.t("final.e_viva") and j.ui.opciones == [Copy.t("final.e_no")],
			"y la única respuesta es «No.»"
		)
		resp(0)
		ver(not hasta(func(): return en_charla("e_que"), 4.6), "cinco segundos de silencio antes de la pregunta")
		ver(hasta(func(): return en_charla("e_que"), 2.0), "«¿Qué le hiciste?» (%d)" % n)
		ver(not j.manos.agarrada, "Julián ya lo soltó")
		var tachadas := [2]
		if n < 4:
			tachadas.push_front(0)
		if n < 2:
			tachadas.insert(1, 1)
		ver(j.ui.tachadas == tachadas, "tachadas con enfrenta %d: %s" % [n, str(j.ui.tachadas)])
		ver(
			(
				j.ui.opciones
				== [
					Copy.t("final.e_op_mate"),
					Copy.t("final.e_op_irse"),
					Copy.t("final.e_op_perdon"),
					Copy.t("final.e_op_callar")
				]
			),
			"las cuatro frases, en orden"
		)
		# «Perdoname.» no sale por ningún lado.
		tecla_ui(KEY_3)
		j.ui.botones[2].pressed.emit()
		f.confesar("perdon")
		j.ui.aceptada.emit(2)
		ver(d.datos.get("sab_confesion", "") == "" and en_charla("e_que"), "«Perdoname.» no se puede decir (%d)" % n)
		if n < 4:
			tecla_ui(KEY_1)
			f.confesar("mate")
			ver(d.datos.get("sab_confesion", "") == "", "«La maté yo.» tachada no se dice (%d)" % n)
		d.datos.sab_oyo_minuto = n == 1 or n == 3
		var frase := "mate" if n >= 4 else ("irse" if n >= 2 else "callar")
		if frase == "callar":
			# Nadie contesta: a los 40 s es «…».
			ver(hasta(func(): return en_charla("e_julian"), 42.0), "sin respuesta, calla")
		else:
			tecla_ui(KEY_1 if frase == "mate" else KEY_2)
		ver(d.datos.get("sab_confesion", "") == frase, "dijo «%s» (%s)" % [frase, d.datos.get("sab_confesion", "")])
		ver(en_charla("e_julian"), "Julián contesta")
		var contesta := Copy.t("final.e_julian_callar") if frase == "callar" else Copy.t("final.e_julian_minuto")
		if n == 3:
			contesta = Copy.t("final.e_julian_sola")
		ver(j.ui.texto.text == contesta, "lo que contesta Julián a «%s»" % frase)


# --- Cada final con cada teléfono, con y sin negar ---------------------------------


func entrega(cami: String, negar: bool, madre: String, usa_extra := true):
	var rotulo := (
		"entrega / %s / %s%s" % [cami, "niega" if negar else "no niega", "" if usa_extra else " / se la guarda"]
	)
	var borro: bool = cami == "tiro"
	var decisiones := con(ENFRENTA, {"celular_cami": cami, "mensajes_cami": "borro" if borro else "abrio"})
	al_final(decisiones, "eleccion", {"vie_madre": madre, "vie_casilla": cami == "guardo"})
	h.ensayo = false
	d.guardar()
	ver(d.guardada(), rotulo + ": hay partida guardada en la elección")
	ver(hasta(func(): return en_charla("eleccion"), 4.0), rotulo + ": la pregunta")
	if cami == "tiro":
		ver(j.tajamar.celular_visible(), rotulo + ": el teléfono está al pie del paredón, en dos palmos de agua")
	if negar:
		resp(1)
		ver(en_charla("negar") and j.ui.texto.text == Copy.t("sabado.julian_negar"), rotulo + ": «Mirame.»")
		ver(d.datos.get("sab_nego", false), rotulo + ": negar queda gastado")
		resp(0)
		if cami == "tiro":
			ver(en_charla("negar_telefono"), rotulo + ": el haz lo alumbra y Julián lo levanta")
			ver(j.ui.texto.text == Copy.t("sabado.julian_telefono_agua"), rotulo + ": «Lo tiraste al agua.»")
			ver(
				d.datos.get("sab_telefono") == "julian" and not j.tajamar.celular_visible(),
				rotulo + ": ya no está en el agua"
			)
			resp(0)
		else:
			ver(not en_charla("negar_telefono"), rotulo + ": sin teléfono en el agua no hay nada que levantar")
		ver(hasta(func(): return en_charla("eleccion"), 3.0), rotulo + ": la pregunta vuelve")
		ver(j.ui.tachadas == [1], rotulo + ": con negar tachada")
		ver(j.ui.texto.text == Copy.t("sabado.julian_pregunta"), rotulo + ": la misma pregunta")
	resp(0)
	ver(d.paso == "entrega" and f.estado == "entrega", rotulo + ": entregarse es una frase")
	ver(hasta(func(): return en_charla("e_viva"), 4.0), rotulo + ": «¿Está viva?»")
	resp(0)
	ver(hasta(func(): return en_charla("e_que"), 8.0), rotulo + ": «¿Qué le hiciste?»")
	var extra := ""
	if cami == "guardo":
		extra = "telefono"
	elif cami == "tiro" and not negar:
		extra = "telefono_agua"
	ver(f.extra() == extra, rotulo + ": la prueba que Nico puede poner es «%s» (%s)" % [extra, f.extra()])
	if extra != "" and not usa_extra:
		ver(j.ui.opciones.size() == 5, rotulo + ": la opción extra está, y no la usa")
		extra = ""
	elif extra != "":
		var clave := Copy.t("final.e_telefono") if extra == "telefono" else Copy.t("final.e_telefono_agua")
		ver(j.ui.opciones.size() == 5 and j.ui.opciones[4] == clave, rotulo + ": la opción extra")
		resp(4)
		ver(
			en_charla("e_telefono") and j.ui.texto.text == Copy.t("final.e_julian_telefono"),
			rotulo + ": «Me los mostró ella.»"
		)
		ver(d.datos.get("sab_telefono") == "nico", rotulo + ": decir dónde está es entregar la prueba")
		resp(0)
		ver(hasta(func(): return en_charla("e_que"), 3.0), rotulo + ": la pregunta sigue en pie")
	if usa_extra:
		ver(j.ui.opciones.size() == 4, rotulo + ": sin opción extra (%d)" % j.ui.opciones.size())
	resp(0)
	ver(d.datos.get("sab_confesion") == "mate", rotulo + ": «La maté yo.»")
	resp(0)
	ver(en_charla("e_caminar") and j.ui.texto.text == Copy.t("final.e_caminar"), rotulo + ": «Caminá adelante.»")
	resp(0)
	# Las tarjetas largas se parten y quedan centradas, como la hora.
	var corridas := []
	var mirar_tarjeta := func():
		if f.etapa == "tarjetas" and j.ui.modo == "corte":
			var frase: Label = j.ui.base.get_child(j.ui.base.get_child_count() - 1)
			if absf(frase.position.x + frase.size.x * .5 - 576.0) > 2.0 or frase.size.x > 761.0:
				corridas.append("%s %s" % [frase.text.left(20), frase.size])
		return d.final != ""
	ver(hasta(mirar_tarjeta, 200.0), rotulo + ": termina")
	ver(corridas.is_empty(), rotulo + ": tarjetas corridas del centro: %s" % str(corridas))
	ver(d.final == "entrega", rotulo + ": el final es el elegido (%s)" % d.final)
	# Los mensajes llegan a la causa salvo que borrara el hilo y el teléfono quedara en el agua sin señalar.
	var en_causa: bool = f.mensajes_en_la_causa()
	ver(
		en_causa == (usa_extra or negar or cami != "tiro"),
		rotulo + ": los mensajes llegaron a la causa (%s)" % str(en_causa)
	)
	var mensajes := "final.e_epilogo_mensajes_juicio" if en_causa else "final.e_epilogo_mensajes_memoria"
	var esperadas := [
		"final.e_tarjeta_sergio", "final.e_tarjeta_domingo", "final.e_epilogo_edad", "final.e_epilogo_condena", mensajes
	]
	if cami != "guardo":
		esperadas.append("final.e_epilogo_voz")
	esperadas.append("final.e_epilogo_ley")
	ver(f.tarjetas == esperadas.slice(0, 2), rotulo + ": sólo quedan las dos placas previas al amanecer")
	var claves := []
	for dato in f.epilogo("entrega"):
		claves.append(dato[2])
	ver(claves == esperadas.slice(2), rotulo + ": el diario conserva las consecuencias de las decisiones")
	ver(f.sms_final == "mama_final_" + madre, rotulo + ": el último mensaje de la madre (%s)" % f.sms_final)
	ver(d.bandeja.respuestas(f.sms_final).is_empty(), rotulo + ": con la tecla de responder vacía")
	cierre(rotulo, Copy.t("final.e_nombre"), Copy.t("final.e_frase"))


func huida(cami: String, negar: bool):
	var rotulo := "huida / %s / %s" % [cami, "niega" if negar else "no niega"]
	al_final(con(EVADE, {"celular_cami": cami}))
	h.ensayo = false
	d.guardar()
	ver(d.guardada(), rotulo + ": hay partida guardada en la elección")
	ver(hasta(func(): return en_charla("eleccion"), 4.0), rotulo + ": la pregunta")
	if negar:
		resp(1)
		resp(0)
		if en_charla("negar_telefono"):
			ver(cami == "tiro", rotulo + ": sólo levanta el teléfono si lo tiró")
			resp(0)
		ver(hasta(func(): return en_charla("eleccion"), 3.0), rotulo + ": la pregunta vuelve")
	resp(2)
	ver(d.paso == "huida" and f.estado == "huida", rotulo + ": la mano en la linterna")
	ver(hasta(func(): return j.ui.modo == "plano" and f.etapa == "golpes", 3.0), rotulo + ": se ofrece «Pegar»")
	ver(f.golpes == 0 and d.final == "", rotulo + ": nada pasó todavía")
	var hablo: int = d.habladas
	correr(100)
	ver(f.golpes == 0 and d.final == "" and d.paso == "huida", rotulo + ": nadie pega por quien juega")
	ver(d.habladas >= hablo + 2, rotulo + ": la espera no queda muda (%d)" % (d.habladas - hablo))
	j.ui.saltar_plano.emit()
	ver(f.golpes == 1, rotulo + ": un golpe")
	j.ui.saltar_plano.emit()
	ver(f.golpes == 1, rotulo + ": mientras barre el haz no entra otro")
	correr(1.2)
	ver(not j.gente._actores.hombre.raiz.visible, rotulo + ": el golpe no se ve: Julián quedó fuera del haz")
	correr(60)
	ver(
		f.golpes == 1 and f.estado == "huida" and j.ui.modo == "plano",
		rotulo + ": después del primero no hay vuelta a la pregunta"
	)
	ver(d.final == "", rotulo + ": y el segundo también lo espera")
	j.ui.saltar_plano.emit()
	correr(1.2)
	ver(f.golpes == 2 and d.final == "", rotulo + ": dos golpes no alcanzan")
	j.ui.saltar_plano.emit()
	ver(f.golpes == 3, rotulo + ": el tercero")
	correr(3.0)
	j.ui.saltar_plano.emit()
	j.ui.saltar_plano.emit()
	ver(f.golpes == 3, rotulo + ": exactamente tres")
	ver(f.etapa == "silencio", rotulo + ": silencio completo")
	ver(j.culpa.activa() == "", rotulo + ": ella no está en la pasarela")
	ver(not hasta(func(): return f.etapa != "silencio", 6.5), rotulo + ": diez segundos de silencio")
	ver(hasta(func(): return d.final != "", 200.0), rotulo + ": termina")
	ver(d.final == "huida", rotulo + ": el final es el elegido (%s)" % d.final)
	ver(f.tarjetas.is_empty(), rotulo + ": la última llamada queda sobre negro")
	ver(j.culpa.activa() == "", rotulo + ": no vuelve a aparecer")
	if cami == "tiro" and not negar:
		ver(d.datos.get("sab_telefono", "") == "", rotulo + ": el teléfono queda donde estaba")
	cierre(rotulo, Copy.t("final.h_nombre"), Copy.t("final.h_frase"))


func cierre(rotulo: String, nombre: String, frase: String):
	ver(not d.guardada() and not FileAccess.file_exists(d.archivo()), rotulo + ": el guardado se borra")
	correr(2)
	ver(j.ui.modo == "final", rotulo + ": la pantalla de cierre (%s)" % j.ui.modo)
	var textos := []
	for l in j.ui.base.find_children("*", "Label", true, false):
		textos.append(l.text)
	ver(nombre in textos and frase in textos, rotulo + ": el nombre del final y su frase")
	ver(Copy.t("ayuda.linea") in textos, rotulo + ": la línea de ayuda, fuera de la ficción")
	# Con cada letra de Ajustes, la línea de ayuda no pisa el pie de la versión.
	var antes: float = j.hud.escala
	for letra in j.hud.ESCALAS:
		j.hud.escala = j.hud.ESCALAS[letra]
		f.pantalla(d.final)
		var pie: Label = j.ui.base.get_node_or_null("PieVersion")
		var ayuda: Label = null
		for l in j.ui.base.find_children("*", "Label", true, false):
			if l.text == Copy.t("ayuda.linea"):
				ayuda = l
		var arriba: float = ayuda.position.y + ayuda.size.y - ayuda.get_line_count() * ayuda.get_line_height()
		ver(
			pie != null and pie.position.y + pie.size.y <= arriba and pie.position.y > 560.0,
			"%s, letra %s: la ayuda (%d renglones) no pisa el pie" % [rotulo, letra, ayuda.get_line_count()]
		)
	j.hud.escala = antes
	f.pantalla(d.final)
	ver(
		j.ui.opciones == [Copy.t("final.volver_titulo"), Copy.t("afueras.diario.accion"), Copy.t("final.salir")],
		rotulo + ": el diario queda a elección"
	)
	for letra in j.hud.ESCALAS:
		j.hud.escala = j.hud.ESCALAS[letra]
		j.ui.aceptada.emit(1)
		ver(j.ui.modo == "regional", rotulo + ": se puede consultar el diario")
		var nota: Label = j.ui.base.get_node("Hechos")
		for fila in f.epilogo(d.final):
			ver(fila[1] in nota.text, rotulo + ": conserva " + fila[2])
		ver(nota.position.y + nota.get_minimum_size().y < 502, rotulo + ": entra el recorte en " + letra)
		j.ui.aceptada.emit(0)
		ver(j.ui.modo == "final" and j.ui.seleccion == 1, rotulo + ": se vuelve sin perder el foco")
	j.hud.escala = antes
	ver(f.estado == "fin" and not f.p.foco_suelto(), rotulo + ": la linterna de Julián vuelve a su mano")
	h.ensayo = true


# --- Lo que decide el epílogo ------------------------------------------------------


func epilogos():
	al_final(ENFRENTA)
	for cami in ["guardo", "sin_mirar", "tiro"]:
		for hilo in ["abrio", "borro", "cerrados"]:
			for telefono in ["", "nico", "julian"]:
				d.datos.decisiones = con(ENFRENTA, {"celular_cami": cami, "mensajes_cami": hilo})
				d.datos.sab_telefono = telefono
				var memoria: bool = cami == "tiro" and hilo == "borro" and telefono == ""
				ver(f.mensajes_en_la_causa() == (not memoria), "los mensajes con %s / %s / %s" % [cami, hilo, telefono])
				var claves := []
				for t in f.epilogo("entrega"):
					claves.append(t[2])
				ver(
					("final.e_epilogo_mensajes_memoria" in claves) == memoria,
					(
						"«de memoria» sólo si borró el hilo y el teléfono quedó en el agua (%s / %s / %s)"
						% [cami, hilo, telefono]
					)
				)
				ver(
					claves[0] == "final.e_epilogo_edad" and claves[-1] == "final.e_epilogo_ley",
					"la edad primero y la ley al final"
				)
				ver(claves.count("final.e_epilogo_condena") == 1, "una sola condena")
	d.datos.erase("sab_telefono")
	for casilla in [false, true]:
		d.datos.vie_casilla = casilla
		var claves := []
		for t in f.epilogo("entrega"):
			claves.append(t[2])
		ver(("final.e_epilogo_voz" in claves) == (not casilla), "el perito sólo si no llamó a la casilla")
	for madre in [
		["mintio", "mama_final_mintio"],
		["hijo", "mama_final_hijo"],
		["callo", "mama_final_callo"],
		["", "mama_final_callo"]
	]:
		d.datos.vie_madre = madre[0]
		ver(f.mensaje_final() == madre[1], "el mensaje de la madre con «%s»" % madre[0])
		ver(d.bandeja.texto(madre[1]).begins_with("Estoy en la terminal"), "y tiene su texto")
	var huir := []
	for t in f.epilogo("huida"):
		huir.append(t[2])
	ver(huir == H_TARJETAS, "las tarjetas de HUIR no dependen de nada")


func probar():
	await escena()
	await campana(j, false, true)
	soltar_pantallas()
	combinaciones()
	epilogos()
	eleccion()
	espera()
	confesion()
	var madres := ["mintio", "hijo", "callo"]
	var n := 0
	for cami in ["guardo", "sin_mirar", "tiro"]:
		for negar in [false, true]:
			entrega(cami, negar, madres[n % 3])
			huida(cami, negar)
			n += 1
	# Lo tiró, no lo señala y había borrado el hilo: los mensajes los cuenta Julián de memoria.
	entrega("tiro", false, "callo", false)
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("FINALES | corridas=", corridas, " errores=", fallos)
	quit(1 if fallos else 0)
