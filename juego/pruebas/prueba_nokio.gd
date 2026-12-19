extends "res://pruebas/arnes.gd"
## El aparato y la hoja de lectura: tono, viborita, linterna y la luz de la pantalla, batería desde el
## arranque del día, presentar() con sus modos, el borrador con el cursor que escribe solo una vez, la hoja
## del hilo en los cuatro tamaños de letra sin texto recortado, los mensajes de ella partidos con su marca
## y el mensaje de voz letra por letra, que se muestra siempre y cierra el teléfono al terminar.
## Lo que se ve en el cristal se compara con la pantalla del kit (nokio_pantallas.gd) dibujada aparte.
## Usa la muestra de prueba_bandeja: los mensajes de la campaña los trae cada día.
const Muestra = preload("res://pruebas/prueba_bandeja.gd")
const Lector = preload("res://lectura.gd")
const Tramos = preload("res://tramos.gd")
const Lcd = preload("res://nokio_lcd.gd")
const Pant = preload("res://nokio_pantallas.gd")
const Fuente = preload("res://nokio_fuente.gd")
var eventos := []
## Un cristal suelto donde se dibuja lo que se espera ver.
var patron: Control


## El cristal del teléfono muestra lo mismo que el patrón.
func igual(texto: String):
	j.celular.pintar()
	ver(j.celular.nokio.lcd.puntos == patron.puntos, texto)


## Va del reposo, o del menú, a una opción y la abre.
func menu(id: String):
	var c = j.celular
	if c.modo == "reposo":
		tecla(KEY_E)
	for n in c.lineas.size():
		if c.lineas[c.seleccion][1] == id:
			break
		tecla(KEY_DOWN)
	ver(c.modo == "menu" and c.lineas[c.seleccion][1] == id, "el menú tiene " + id)
	tecla(KEY_E)


## Ningún renglón de la hoja pasa de su ancho y todo se alcanza corriendo hasta el final.
func revisar_hoja(letra: String, muestra := true):
	var hoja = j.hud.lector
	var fin := 0.0
	var mensajes := 0
	for item in hoja._items:
		ver(item.y >= fin - .5, "%s: un bloque pisa al anterior en %.0f" % [letra, item.y])
		fin = item.y + item.alto
		if not item.has("lineas"):
			var ancho_solo: float = hoja.Nokio.LETRA.get_string_size(item.texto, 0, -1, item.tam).x
			ver(ancho_solo <= hoja._ancho, "%s: «%s» no entra (%.0f)" % [letra, item.texto, ancho_solo])
			continue
		var libre: float = hoja._ancho - item.get("sangria", 0.0)
		for renglon in item.lineas:
			var ancho: float = hoja.Nokio.LETRA.get_string_size(renglon, 0, -1, item.tam).x
			ver(ancho <= libre, "%s: «%s» se recorta (%.0f de %.0f)" % [letra, renglon, ancho, libre])
		if item.tipo == "msj":
			var firma: String = item.quien + "  " + item.hora + "     " + item.parte
			var ancho_firma: float = hoja.Nokio.LETRA.get_string_size(firma, 0, -1, item.chico).x
			ver(ancho_firma <= libre, "%s: la firma «%s» no entra" % [letra, firma])
			if item.marca != "":
				mensajes += 1
	ver(fin <= hoja._alto_total, "%s: el último bloque queda dentro del alto total" % letra)
	ver(hoja._zona.size.x == hoja._ancho and hoja._zona.position.x >= 150, "%s: la columna entra en el marco" % letra)
	ver(hoja._zona.position.x + hoja._ancho <= 1152 - 150, "%s: y no se sale a la derecha" % letra)
	if hoja.como == "hilo" and muestra:
		ver(mensajes == hoja._mensajes and mensajes == 17, "%s: los %d mensajes de la muestra" % [letra, mensajes])


## El hilo, la casilla y el borrador del guion, cuando su día ya los escribió: entran en la hoja en los cuatro
## tamaños de letra y el mensaje del corte existe. Mientras no estén, no hay nada que revisar.
func revisar_guion(guion: Dictionary):
	var hoja = j.hud.lector
	var c = j.celular
	var datos: Dictionary = d.bandeja.hilo
	if guion.has(datos.hilo):
		c.presentar(d.bandeja.CAMI, "opciones")
		j.hud.leer("Cami", guion[datos.hilo], null, {"como": "hilo", "yo": Copy.t("movi.yo"), "fin": "Fin."})
		c.a_la_hoja()
		for letra in j.hud.ESCALAS:
			j.hud.reescalar(j, j.hud.ESCALAS[letra])
			hoja.avanzar(0.0)
			revisar_hoja("guion · " + letra, false)
			for n in 200:
				tecla(KEY_PAGEDOWN)
			ver(hoja.paso(datos.corte), "guion · %s: el mensaje del corte (%s) pasa por la hoja" % [letra, datos.corte])
			ver(hoja.progreso() == 1.0, "guion · %s: se llega al final del hilo" % letra)
			for n in 200:
				tecla(KEY_PAGEUP)
		j.hud.reescalar(j, 1.0)
		j.cerrar()
	if guion.has(datos.casilla):
		j.hud.leer("Casilla", guion[datos.casilla], null, {"como": "casilla"})
		for letra in j.hud.ESCALAS:
			j.hud.reescalar(j, j.hud.ESCALAS[letra])
			hoja.avanzar(0.0)
			revisar_hoja("guion · casilla · " + letra, false)
		j.hud.reescalar(j, 1.0)
		j.hud.cerrar()
	if guion.has(datos.borrador) and guion.has(datos.borrador_sigue):
		ver(
			guion[datos.borrador_sigue].begins_with(guion[datos.borrador]),
			"guion: el cursor sigue lo que ya decía el borrador"
		)
		# En el cristal quedan cuatro renglones: dos para lo escrito y dos para el rótulo y la fecha.
		for clave in [datos.borrador, datos.borrador_sigue]:
			var renglones: int = Fuente.partir(guion[clave], Lcd.ANCHO - 4).size()
			ver(renglones <= 2, "guion: «%s» entra en el cristal con su fecha (%d renglones)" % [clave, renglones])
			ver(Fuente.faltantes(guion[clave]) == "", "guion: la letra del aparato tiene todo lo de «%s»" % clave)
	Muestra.limpiar(j)


func probar():
	await escena()
	await campana(j)
	var guion := Copy.leer()
	Muestra.sembrar(j)
	Muestra.limpiar(j)
	var c = j.celular
	var b = d.bandeja
	var hoja = j.hud.lector
	patron = Lcd.new()
	b.cami.connect(func(evento): eventos.append(evento))

	# Batería: llena al arrancar el día, baja con las horas del turno y vuelve a subir al día siguiente.
	ver(is_equal_approx(c.bateria(), .96), "arranca el día con la carga llena (%.2f)" % c.bateria())
	momento(j, "noche_cerrada")
	var tarde: float = c.bateria()
	ver(tarde < .85 and tarde > .5, "a las 22:50 gastó parte (%.2f)" % tarde)
	momento(j, "madrugada")
	ver(c.bateria() > tarde - .1, "el miércoles no arrastra el gasto del martes (%.2f)" % c.bateria())
	d.ir(Tramos.primero(1), true)
	ver(is_equal_approx(c.bateria(), .96), "cada día arranca llena")
	momento(j, PRIMERO)

	# Tono, linterna y viborita.
	c.abrir()
	ver(c.modo == "reposo", "prendido, sale en reposo")
	tecla(KEY_E)
	ver(c.modo == "menu" and c.lineas.size() == 8, "el menú, de a una opción por pantalla")
	var opcion := {
		"titulo": Copy.t("movi.inicio"),
		"icono": "inicio",
		"posicion": 0,
		"total": 8,
		"izquierda": Copy.t("movi.abrir"),
		"derecha": Copy.t("movi.cerrar"),
	}
	Pant.menu(patron, opcion)
	igual("la primera opción con su dibujo, como la arma el kit")
	for fila in c._menu():
		var entra: int = Lcd.ANCHO - 4 - Fuente.ancho(str(c.lineas.size()))
		ver(Fuente.ancho(fila[0], true) <= entra, "el nombre «%s» entra entero al lado del numerito" % fila[0])
	tecla(KEY_UP)
	ver(c.lineas[c.seleccion][1] == "viborita", "arriba, desde la primera, da la vuelta")
	tecla(KEY_DOWN)
	menu("tono")
	ver(c._filas[0] == [Copy.t("movi.tono_clasico"), "tilde"] and c._filas[1][1] == "hueco", "el tono elegido, tildado")
	tecla(KEY_DOWN)
	tecla(KEY_E)
	ver(d.datos.nokio_tono == 1 and j.sonido.cuerpos.back() == "nokio_tono2", "el tono elegido suena")
	ver(c.seleccion == 1 and c._filas[1][1] == "tilde" and c._filas[0][1] == "hueco", "y la tilde pasa a ése")
	tecla(KEY_LEFT)
	ver(c.modo == "menu" and c.lineas[c.seleccion][1] == "tono", "Atrás vuelve al menú, parado en Tono")
	c._process(.02)
	ver(c.foco_prendido() and not c.luz.visible, "abierto de día, la pantalla es luz de Nico y no alumbra el mundo")
	tecla(KEY_UP)
	ver(c.lineas[c.seleccion][1] == "linterna" and c.tecla == Copy.t("movi.prender"), "la linterna ofrece prender")
	tecla(KEY_E)
	ver(c.linterna() and c.modo == "menu", "la linterna se prende desde el menú")
	ver(c.tecla == Copy.t("movi.apagar"), "y la tecla pasa a decir Apagar")
	c._process(.02)
	ver(c.luz.spot_range > 7.0 and c.luz.light_energy > 1.0, "y alumbra como linterna")
	ver(not c.luz.shadow_enabled, "sin sombra")
	j.cerrar()
	c._process(.02)
	ver(c.foco_prendido() and float(d.datos.get("nokio_gasto", 0.0)) > 0.0, "guardado sigue prendida y gasta")
	d.datos.nokio_luz = false
	c._process(.02)
	ver(not c.foco_prendido() and not c.luz.visible, "apagada y guardado, nada alumbra")
	c.abrir()
	menu("viborita")
	ver(c.modo == "viborita" and c.vibora.size() == 4, "la viborita arranca")
	ver(c.COLUMNAS == Pant.VIBORA_COLUMNAS and c.FILAS == Pant.VIBORA_FILAS, "en el tablero que entra en el cristal")
	for parte in c.vibora:
		ver(parte.y == c.FILAS / 2 and parte.x >= 0 and parte.x < c.COLUMNAS, "arranca por el medio")
	c.comida = c.vibora[0] + Vector2i.RIGHT
	c.avanzar_vibora()
	ver(c.puntos == 1 and c.vibora.size() == 5, "come y crece")
	tecla(KEY_2)
	ver(c._proximo == Vector2i.UP and c.nokio._hundidas.has("2"), "el 2 la sube y se hunde en el aparato")
	tecla(KEY_DOWN)
	ver(c._proximo == Vector2i.DOWN and c.nokio._hundidas.has("abajo"), "las flechas también")
	c.avanzar_vibora()
	tecla(KEY_UP)
	ver(c._proximo == Vector2i.DOWN, "no puede dar media vuelta")
	tecla(KEY_6)
	var tablero := {
		"cuerpo": c.vibora,
		"comida": c.comida,
		"puntos": 1,
		"record": int(d.datos.get("viborita_record", 0)),
		"fin": "",
	}
	Pant.vibora(patron, tablero)
	igual("el tablero, como lo dibuja el kit")
	# Sin comida en el camino: que choque con un punto y no con los que junte de paso.
	c.comida = Vector2i(-1, -1)
	for n in 40:
		c.avanzar_vibora()
	ver(c.perdio and d.datos.viborita_record == 1, "choca contra el borde y guarda el récord")
	ver(c._etiquetas() == [Copy.t("movi.viborita_otra"), Copy.t("movi.cerrar")], "al perder ofrece otra o salir")
	tecla(KEY_E)
	ver(not c.perdio and c.puntos == 0 and c.vibora.size() == 4, "otra: arranca de nuevo")
	tecla(KEY_C)
	ver(not c.abierto, "se guarda desde la viborita")

	# quieto: los segundos sin tocar el aparato, para el día que espera 120.
	c.abrir()
	c._process(2.0)
	ver(c.quieto >= 2.0, "cuenta el tiempo sin tocar")
	tecla(KEY_DOWN)
	ver(c.quieto == 0.0, "y una tecla lo vuelve a cero")
	j.cerrar()

	# presentar(): un mensaje que no está en la bandeja, abierto y sin nada que hacer con él.
	c.presentar("p_ultimo", "leer")
	ver(c.abierto and c.modo == "leer" and c.actual == "p_ultimo", "presentar abre un mensaje")
	ver(c.tecla == "" and "p_ultimo" not in b.visibles(), "sin respuesta posible y fuera de la bandeja")
	tecla(KEY_E)
	ver(c.modo == "leer", "la tecla vacía no hace nada")
	j.cerrar()
	ver(b.estado("p_ultimo") == "", "mostrarlo no lo mete en la bandeja")

	# El borrador: existe siempre; el cursor escribe solo una vez; «Borrar» no borra.
	c.abrir()
	menu("borradores")
	ver(c.modo == "carpeta" and c._filas == [[Copy.t("hilo.borrador"), "lapiz"]], "la carpeta tiene un borrador")
	ver(c._titulo() == Copy.t("movi.borradores_corta") and c._indice() == "3-1", "con su título y su numerito")
	tecla(KEY_E)
	ver(c.modo == "borradores" and c.borrador == Copy.t("hilo.borrador"), "y se abre")
	var guardado := {
		"para": "Para: Cami",
		"texto": Copy.t("hilo.borrador"),
		"rotulo": "Guardado",
		"fecha": "09/11/06 21:52",
		"cursor": c._cuadro % 2 == 0,
		"izquierda": Copy.t("movi.borrar"),
		"derecha": Copy.t("movi.atras"),
	}
	Pant.borrador(patron, guardado)
	igual("para quién, lo escrito con el cursor y cuándo se guardó")
	ver(c.nokio.lcd.contar(0, Lcd.Y_CUERPO + 2 * Lcd.RENGLON, Lcd.ANCHO, 2 * Lcd.RENGLON) > 60, "la fecha se lee")
	var dicho_antes: String = j.hud.texto.text
	tecla(KEY_E)
	ver(c.modo == "menu" and j.hud.texto.text == dicho_antes, "Borrar vuelve al menú sin una palabra")
	ver(Copy.t("hilo.borrador") != "", "y el borrador sigue ahí")
	j.cerrar()
	c.presentar("", "borradores")
	ver(c.abierto and c.modo == "borradores" and not c.animando(), "presentar lo abre quieto")
	var parpadeos := 0
	for n in 90:
		c._process(1.0 / 30.0)
		if c._pendiente:
			parpadeos += 1
			c.pintar()
	ver(parpadeos >= 5 and parpadeos <= 7, "quieto, el cursor parpadea dos veces por segundo (%d)" % parpadeos)
	ver(c.animar_borrador() and c.animando(), "el día dispara el cursor")
	ver(j.musica.vedada, "mientras escribe solo no suena música")
	var largo := 0
	for n in 600:
		c._process(1.0 / 30.0)
		largo = maxi(largo, c.borrador.length())
		if not c.animando():
			break
	ver(largo == Copy.t("hilo.borrador_sigue").length(), "escribe hasta «%s»" % Copy.t("hilo.borrador_sigue"))
	ver(not c.animando() and c.borrador == Copy.t("hilo.borrador"), "y lo borra hasta donde estaba")
	ver(not j.musica.vedada, "la veda termina con el cursor")
	ver(not c.animar_borrador(), "una sola vez por partida")
	d.datos.erase("nokio_cursor")
	c.animar_borrador()
	for n in 60:
		c._process(1.0 / 30.0)
	ver(c.animando() and c.borrador.length() > Copy.t("hilo.borrador").length(), "a mitad de camino")
	guardado.texto = c.borrador
	guardado.cursor = true
	Pant.borrador(patron, guardado)
	igual("lo que escribe solo se ve en el cristal, con el cursor fijo")
	ver(c.nokio.lcd.luz > .9, "y la luz de fondo no se apaga mientras escribe")
	tecla(KEY_DOWN)
	ver(not c.animando() and c.borrador == Copy.t("hilo.borrador") and c.modo == "borradores", "una tecla lo corta")
	ver(not j.musica.vedada, "y levanta la veda")
	j.cerrar()

	# La hoja del hilo: los mensajes de ella llegan partidos, los de él no; nada se recorta en ningún tamaño.
	var largo_ella := "Me llevé lo que pude. Quedó una caja con libros y la ropa de invierno. La llave te la dejo en el taller, arriba del banco. No me llames hoy, por favor."
	var trozos := Lector.partes(largo_ella)
	ver(trozos.size() == 3 and " ".join(trozos) == largo_ella, "un mensaje largo de ella llega en tres partes")
	for trozo in trozos:
		ver(trozo.length() <= Lector.PARTE, "cada parte entra en un SMS con tildes (%d)" % trozo.length())
	ver(Lector.partes("Estoy abajo.").size() == 1, "uno corto llega entero")
	c.presentar(b.CAMI, "opciones")
	tecla(KEY_E)
	ver(hoja.abierta and hoja.como == "hilo" and c.leyendo(), "la hoja del hilo")
	c._process(3.0)
	ver(c.quieto >= 3.0, "leyendo sin tocar también cuenta el tiempo")
	tecla(KEY_DOWN)
	tecla(KEY_UP)
	ver(c.quieto == 0.0, "y una tecla en la hoja lo vuelve a cero")
	var primero: Dictionary = hoja._items[1]
	ver(primero.tipo == "msj" and primero.parte == "1/3" and not primero.propio, "el primero de ella lleva «1/3»")
	ver(hoja._items[3].parte == "3/3" and hoja._items[3].marca == "28/10 11:02", "y la marca va en la última parte")
	var suyo: Dictionary = hoja._items[4]
	ver(suyo.propio and suyo.parte == "" and suyo.sangria > 0.0, "los de Nico van enteros y corridos")
	ver(hoja._items[0].tipo == "dia" and hoja._items[0].texto == "Sábado 28/10", "cada día con su fecha")
	for letra in j.hud.ESCALAS:
		j.hud.reescalar(j, j.hud.ESCALAS[letra])
		hoja.avanzar(0.0)
		ver(hoja._escala == j.hud.escala, letra + ": la hoja sigue el tamaño de letra")
		revisar_hoja(letra)
		for n in 80:
			tecla(KEY_PAGEDOWN)
		var ultimo: Dictionary = hoja._items[hoja._items.size() - 1]
		ver(ultimo.y + ultimo.alto <= hoja.desplazamiento + hoja._zona.size.y + 1, letra + ": se llega al final")
		for n in 80:
			tecla(KEY_PAGEUP)
		ver(hoja.desplazamiento == 0.0, letra + ": y se vuelve al principio")
	j.hud.reescalar(j, 1.0)
	hoja.avanzar(0.0)
	ver(hoja.paso("9/11 19:58") and hoja.progreso() == 1.0, "con todo leído, el avance es completo")

	# Al final se ofrece la casilla, una sola vez. No depende de los subtítulos.
	j.hud.subtitulos = false
	for n in 80:
		tecla(KEY_PAGEDOWN)
	ver(
		hoja.pie_accion == Copy.t("hilo.casilla_prompt") and d.datos.get("cami_casilla", "") == "ofrecida",
		"ofrece llamar"
	)
	var beeps: int = j.sonido.cuerpos.count("casilla_beep")
	var porteros: int = j.sonido.cuerpos.count("portero")
	var chicharras: int = j.sonido.cuerpos.count("chicharra")
	tecla(KEY_E)
	ver(hoja.abierta and hoja.como == "casilla" and eventos.back() == "casilla", "la tecla llama al *555")
	ver(d.datos.vie_casilla and d.llamadas.callado(), "queda anotado y el ambiente baja")
	ver(j.sonido.cuerpos.count("casilla_beep") == beeps + 1, "suena el tono de la casilla")
	revisar_hoja("casilla")
	ver(hoja._paso == 0 and hoja._letras == 0, "empieza sin nada dicho")
	var dicho := false
	var a_medias := false
	var segundos := 0.0
	while hoja.abierta and segundos < 120.0:
		hoja.avanzar(DT)
		segundos += DT
		if hoja._paso < hoja._items.size() and hoja._items[hoja._paso].tipo == "voz":
			dicho = true
			if hoja._letras > 2 and hoja._letras < hoja._items[hoja._paso].texto.length() - 2:
				a_medias = true
		# Las teclas de leer no adelantan un mensaje de voz.
		if int(segundos * 30) % 90 == 0:
			tecla(KEY_E)
	ver(dicho and a_medias, "el mensaje se dice letra por letra")
	ver(not hoja.abierta and segundos > 25.0 and segundos < 100.0, "y termina solo (%.0f s)" % segundos)
	ver(j.sonido.cuerpos.count("portero") == porteros + 2, "el portero suena dos veces")
	ver(j.sonido.cuerpos.count("chicharra") == chicharras + 1, "y la chicharra, una")
	ver(hoja._items[hoja._items.size() - 2].texto.ends_with("abier"), "se corta a mitad de palabra")
	ver(not c.abierto and j.lectura == "" and not d.llamadas.callado(), "el teléfono se guarda y el ambiente vuelve")
	ver(eventos.back() == "casilla_fin" and b.cami_estado() == "abrio", "el día se entera del final")
	j.hud.subtitulos = true
	# No se vuelve a ofrecer.
	c.presentar(b.CAMI, "opciones")
	tecla(KEY_E)
	ver(hoja.abierta and hoja.pie_accion == "", "la casilla no se ofrece dos veces")
	j.cerrar()
	ver(not hoja.abierta and not c.abierto, "Esc cierra la hoja y el teléfono")

	# El que llega al final y no llama: no se vuelve a ofrecer.
	Muestra.limpiar(j)
	c.presentar(b.CAMI, "opciones")
	tecla(KEY_E)
	for n in 80:
		tecla(KEY_PAGEDOWN)
	tecla(KEY_LEFT)
	hoja.avanzar(Lector.SOSTEN + .1)
	ver(d.datos.get("cami_casilla", "") == "no" and d.datos.get("vie_casilla", true) == false, "no llamó")
	tecla(KEY_E)
	ver(hoja.abierta and hoja.pie_accion == "", "y ya no se ofrece")
	j.cerrar()
	Muestra.limpiar(j)
	revisar_guion(guion)
	patron.free()
	print("NOKIO | errores=", fallos)
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	quit(1 if fallos else 0)
