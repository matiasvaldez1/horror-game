extends "res://pruebas/arnes.gd"
## La libreta de Nico en la campaña de cinco días: las cuatro hojas con teclado y mouse, la fecha del día
## que corre (también en la pausa), el renglón tachado de la hoja Personal (~~así~~), el paginado en los
## cuatro tamaños de letra, Conversaciones ordenadas por día y hora, y la libreta que no se abre cuando el
## mundo no se detiene (el celular sí).
const Charlas = preload("res://charlas.gd")
const Tramos = preload("res://tramos.gd")


func clic(p: Vector2, boton := MOUSE_BUTTON_LEFT):
	var e := InputEventMouseButton.new()
	e.position = p
	e.button_index = boton
	e.pressed = true
	j._input(e)


## El sello de fecha y hora de la pausa.
func sello() -> String:
	for l in j.hud.fondo_pausa.find_children("*", "Label", true, false):
		if ":" in l.text and "/" in l.text:
			return l.text
	return ""


func probar():
	await escena()
	await campana(j)
	var l = j.libreta

	# Las cuatro hojas, con teclado y con mouse.
	tecla(KEY_TAB)
	ver(l.visible and j.lectura == "ronda" and not j.hud.hoja.visible, "la tecla abre Pendientes")
	ver(not l.paginas.is_empty(), "con el objetivo del paso")
	clic(l._pestana(1).get_center())
	ver(j.lectura == "diario", "la solapa Personal")
	tecla(KEY_RIGHT)
	ver(j.lectura == "desvio_mapa" and d.mapa.visible, "el croquis")
	tecla(KEY_RIGHT)
	ver(j.lectura == "charlas" and not d.mapa.visible, "Conversaciones")
	tecla(KEY_LEFT)
	tecla(KEY_LEFT)
	ver(j.lectura == "diario" and not d.mapa.visible, "y vuelta por las solapas")
	tecla(KEY_ESCAPE)
	ver(not j.pausa and not l.visible and j.lectura == "" and j.hud.parrafo.visible, "Esc la cierra sin pausar")
	tecla(KEY_M)
	ver(j.lectura == "desvio_mapa" and d.mapa.visible, "la tecla del mapa")
	clic(l.SALIR.get_center())
	ver(j.lectura == "" and not d.mapa.visible and not l.visible, "cerrar con el mouse")

	# La fecha es la del día que corre: en la hoja y en la pausa. Ningún día cruza la medianoche.
	for dia in [0, 2, 4]:
		d.ir(Tramos.ultimo(dia) if dia < 4 else Tramos.primero(dia), true)
		ver(d.fecha() == Tramos.FECHAS[dia], "la fecha del director es la del día %d" % dia)
		j.poner_pausa(true)
		ver(sello().begins_with(Tramos.FECHAS[dia]), "la pausa del día %d dice %s: «%s»" % [dia, d.fecha(), sello()])
		ver(sello().ends_with(j.hud.reloj.text), "y la hora del reloj")
		j.poner_pausa(false)
	momento(j, PRIMERO)

	# El renglón tachado de la hoja Personal: lo que Nico empezó a anotar y tachó.
	ver(l.es_tachado("~~Cami~~") and not l.es_tachado("Cami") and not l.es_tachado("~~~~"), "la marca de tachado")
	ver(not l.es_tachado("~~Cami~~ no"), "sólo el renglón entero")
	d.diario()
	l.paginas = []
	(
		l
		. _paginar(
			[
				["18:12", "Chiquito se mete al monte.\n~~Cami~~"],
				["21:00", "Generador: canilla, cebador, tirar.\n~~El teléfono~~"],
			]
		)
	)
	var hoja: Array = l.paginas[0]
	ver(hoja.size() == 4, "cada renglón de la nota en su línea (%d)" % hoja.size())
	ver(hoja[0] == ["18:12", "Chiquito se mete al monte.", false], "el renglón escrito: %s" % [hoja[0]])
	ver(hoja[1] == ["", "Cami", true], "el tachado, sin las marcas y sin repetir la hora: %s" % [hoja[1]])
	ver(hoja[3] == ["", "El teléfono", true], "el segundo tachado")
	ver("~" not in str(l.paginas), "las marcas no se escriben")

	# Paginado: en los cuatro tamaños de letra nada pasa del ancho ni del alto de la hoja.
	var notas := []
	for n in 14:
		(
			notas
			. append(
				[
					"%02d:%02d" % [18 + n / 3, n * 7 % 60],
					"Súper 1,889. Gasoil 1,439. La llave del depósito, en el gancho, al lado del almanaque.\n~~Decirle a mi vieja~~"
				]
			)
		)
	for letra in j.hud.ESCALAS:
		j.hud.escala = j.hud.ESCALAS[letra]
		d.diario()
		l.paginas = []
		l._paginar(notas)
		ver(l.paginas.size() >= 2, letra + ": varias páginas")
		var tachados := 0
		for pagina in l.paginas:
			ver(pagina.size() * l.alto <= 357, letra + ": alto máximo")
			for renglon in pagina:
				var ancho: float = l.fuente.get_string_size(renglon[1], HORIZONTAL_ALIGNMENT_LEFT, -1, l.tam).x
				ver(ancho <= 638.0, "%s: «%s» pasa del ancho (%.0f)" % [letra, renglon[1], ancho])
				tachados += int(renglon[2])
		ver(tachados == 14, "%s: los catorce tachados siguen ahí (%d)" % [letra, tachados])
		tecla(KEY_DOWN)
		ver(l.pagina == 1, letra + ": bajar una página")
		clic(l.PREV.get_center())
		ver(l.pagina == 0, letra + ": flecha anterior")
	j.hud.escala = 1.0
	j.cerrar()

	# Conversaciones: por día y, dentro del día, por hora. La hora sola no ordena cinco días.
	d.ir(Tramos.primero(2), true)
	d.datos.charlas_propias = {
		"dia.jueves": ["18:05", "Irma", Tramos.absoluto(2, 1085)],
		"dia.martes": ["21:40", "Sergio", Tramos.absoluto(0, 1300)],
		"dia.miercoles": ["18:12", "Sergio", Tramos.absoluto(1, 1092)],
	}
	var lista: Array = Charlas.lista(d)
	var orden := []
	for c in lista:
		orden.append(c[2])
	ver(orden == [Copy.t("dia.martes"), Copy.t("dia.miercoles"), Copy.t("dia.jueves")], "en orden: %s" % [orden])
	ver(lista[0][0] == "14/11" and lista[1][0] == "15/11", "lo de otro día lleva su fecha: %s" % [lista[0][0]])
	ver(lista[2][0] == "18:05", "lo de hoy, la hora")
	ver(Charlas.gente(d) == ["Sergio", "Irma"], "la gente, en el orden en que la conoció")
	ver(Charlas.lista(d, "Irma").size() == 1, "y se puede leer de a uno")
	# Una anotación guardada sin el día vale por su hora del martes.
	d.datos.charlas_propias["dia.viernes"] = ["19:00", "Tito"]
	ver(Charlas.lista(d)[0][2] == Copy.t("dia.viernes"), "una anotación vieja no rompe el orden")
	d.datos.charlas_propias.erase("dia.viernes")
	h.fijar_hora("19:30")
	Charlas.agregar(d, "dia.sabado", "Cacho")
	var nueva: Array = d.datos.charlas_propias["dia.sabado"]
	ver(nueva.size() == 3 and nueva[2] == d.ahora(), "lo que se anota ahora guarda el día y la hora")
	j.libreta.charlas(j)
	ver(j.lectura == "charlas" and l.visible, "la hoja de Conversaciones")
	ver(l.paginas[0][0][0] == nueva[0], "con lo más nuevo arriba: %s / %s" % [l.paginas[0][0], nueva])
	j.cerrar()

	# Con el mundo andando (la persecución) la libreta no se abre: un aviso lo dice. El celular sí.
	momento(j, PRIMERO)
	j.sin_congelar = true
	j.hud.aviso("")
	tecla(KEY_TAB)
	ver(not l.visible and j.lectura == "", "la libreta no se abre")
	ver(j.hud.texto.text == Copy.t("libreta.sin_tiempo"), "y un aviso lo dice: " + j.hud.texto.text)
	j.hud.aviso("")
	tecla(KEY_M)
	await process_frame
	ver(not l.visible and j.lectura == "" and not d.mapa.visible, "el croquis tampoco")
	ver(j.hud.texto.text == Copy.t("libreta.sin_tiempo"), "con el mismo aviso")
	tecla(KEY_C)
	ver(j.lectura == "sms" and j.celular.abierto, "el Nokio sí se abre")
	j.cerrar()
	j.sin_congelar = false
	tecla(KEY_TAB)
	ver(l.visible and j.lectura == "ronda", "sin apuro, la libreta vuelve a abrirse")
	j.cerrar()
	print("LIBRETA | errores=", fallos)
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	quit(1 if fallos else 0)
