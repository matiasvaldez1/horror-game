extends SceneTree
## Música de «Ahora no» (musica.gd, herramientas/musica.mjs).
## Los archivos: las capas de un grupo miden lo mismo en muestras, caen en la grilla y cierran sin salto.
## El motor: el bucle da la vuelta por la primera muestra y el grupo entero se mezcla como la suma de sus capas.
## Los niveles: cada capa en su rango, por debajo de la voz y de los pasos, y sin ocupar la banda de la respiración.
## El director: qué deja sonando cada pedido, el corte, la veda, el silencio del campo, los diálogos y Ajustes.
const Musica = preload("res://musica.gd")
const HZ := 22050
## Muestras de cada grupo: 32 pulsos a 72 por minuto y 64 a 135 (herramientas/musica.mjs).
const MUESTRAS := {"tension": 18375 * 32, "persecucion": 9800 * 64}
## Capas con golpes: cada cuántas muestras cae uno seguro.
const GRILLA := {
	"tension_pulso": 18375 * 2,
	"tension_latido": 18375,
	"persecucion_pulso": 9800 * 4,
	"persecucion_percusion": 9800 * 4,
	"persecucion_ostinato": 9800 * 4,
}
var fallos := 0
var j
var m
var _pcm := {}


func _initialize():
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://musica_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("probar")


func ver(ok: bool, motivo: String):
	if not ok:
		printerr("FALLÓ ", motivo)
		fallos += 1


## Las muestras del WAV fuente, de -1 a 1 (sin pasar por la importación).
func pcm(ruta: String) -> PackedFloat32Array:
	if _pcm.has(ruta):
		return _pcm[ruta]
	var x := PackedFloat32Array()
	var clip := AudioStreamWAV.load_from_file(ruta)
	if clip and clip.format == AudioStreamWAV.FORMAT_16_BITS and not clip.stereo and clip.mix_rate == HZ:
		var datos := clip.data
		x.resize(datos.size() / 2)
		for i in x.size():
			x[i] = datos.decode_s16(i * 2) / 32768.0
	_pcm[ruta] = x
	return x


func capa(id: String) -> PackedFloat32Array:
	return pcm(Musica.CARPETA + id + ".wav")


## [RMS, pico] en dBFS.
func medir(x: PackedFloat32Array) -> Array:
	var suma := 0.0
	var pico := 0.0
	for v in x:
		suma += v * v
		pico = maxf(pico, absf(v))
	return [linear_to_db(sqrt(suma / maxi(x.size(), 1)) + 1e-9), linear_to_db(pico + 1e-9)]


func sumar_db(niveles: Array) -> float:
	var p := 0.0
	for n in niveles:
		p += db_to_linear(n) ** 2
	return linear_to_db(sqrt(p))


## RMS en dBFS de lo que queda por encima de 1,2 kHz (dos pasa altos en cascada), con `db` de ganancia.
func agudos_db(x: PackedFloat32Array, db := 0.0) -> float:
	var w := TAU * 1200.0 / HZ
	var c := cos(w)
	var a := sin(w) / (2.0 * .707)
	var b0 := (1.0 + c) / 2.0 / (1.0 + a)
	var b1 := -(1.0 + c) / (1.0 + a)
	var a1 := -2.0 * c / (1.0 + a)
	var a2 := (1.0 - a) / (1.0 + a)
	var e := PackedFloat64Array([0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
	var suma := 0.0
	for v in x:
		var y: float = b0 * v + b1 * e[0] + b0 * e[1] - a1 * e[2] - a2 * e[3]
		e[1] = e[0]
		e[0] = v
		e[3] = e[2]
		e[2] = y
		var z: float = b0 * y + b1 * e[4] + b0 * e[5] - a1 * e[6] - a2 * e[7]
		e[5] = e[4]
		e[4] = y
		e[7] = e[6]
		e[6] = z
		suma += z * z
	return linear_to_db(sqrt(suma / maxi(x.size(), 1)) + 1e-9) + db


func archivos():
	for grupo in Musica.GRUPOS:
		for id in Musica.GRUPOS[grupo]:
			var x := capa(id)
			ver(x.size() == MUESTRAS[grupo], "%s mide %d muestras y su grupo %d" % [id, x.size(), MUESTRAS[grupo]])
			if x.is_empty():
				continue
			var importado := load(Musica.CARPETA + id + ".wav") as AudioStreamWAV
			ver(
				importado != null and importado.format == AudioStreamWAV.FORMAT_16_BITS and not importado.stereo,
				id + " se importa sin compresión (si no, el bucle no se puede coser)"
			)
			if importado:
				ver(importado.data.size() == x.size() * 2, id + " importado mide lo mismo que la fuente")
			# La costura: el salto entre la última muestra y la primera no supera a los de adentro.
			var saltos := PackedFloat32Array()
			saltos.resize(x.size() - 1)
			var peor := 0.0
			for i in x.size() - 2:
				saltos[i] = absf(x[i + 1] - x[i])
				peor = maxf(peor, absf(x[i + 2] - 2.0 * x[i + 1] + x[i]))
			saltos.sort()
			var tope := maxf(saltos[int(saltos.size() * .999)], 1.0 / 32768.0)
			var n := x.size()
			ver(
				absf(x[0] - x[n - 1]) <= tope,
				"%s cierra sin salto: %.5f contra %.5f" % [id, absf(x[0] - x[n - 1]), tope]
			)
			var quiebre := maxf(absf(x[0] - 2.0 * x[n - 1] + x[n - 2]), absf(x[1] - 2.0 * x[0] + x[n - 1]))
			ver(quiebre <= maxf(peor, 1.0 / 32768.0), "%s cierra sin quiebre: %.5f contra %.5f" % [id, quiebre, peor])
	# En fase: lo que suena justo después de cada punto de la grilla contra lo que suena justo antes.
	for id in GRILLA:
		var x := capa(id)
		if x.is_empty():
			continue
		var antes := 0.0
		var despues := 0.0
		var ventana := int(.02 * HZ)
		var g := 0
		while g < x.size():
			for i in ventana:
				despues += absf(x[(g + i) % x.size()])
				antes += absf(x[(g - ventana - 110 + i + x.size()) % x.size()])
			g += GRILLA[id]
		ver(despues > 2.0 * antes, "%s cae en el pulso: %.1f veces" % [id, despues / maxf(antes, 1e-9)])
	for id in Musica.PIEZAS:
		var x := pcm(Musica.CARPETA + Musica.PIEZAS[id] + ".wav")
		ver(x.size() > HZ * 8 and x.size() < HZ * 30, "la pieza %s dura entre 8 y 30 s" % id)
		if x.is_empty():
			continue
		# Sin golpe al entrar y sin corte al salir.
		var entra := 0.0
		var sale := 0.0
		for i in int(.02 * HZ):
			entra = maxf(entra, absf(x[i]))
			sale = maxf(sale, absf(x[x.size() - 1 - i]))
		var pico: float = db_to_linear(medir(x)[1])
		ver(entra < .1 * pico, "la pieza %s entra sin golpe: %.3f" % [id, entra])
		ver(sale < .01, "la pieza %s se va sola: %.4f" % [id, sale])


## Lo que mezcla el motor, muestra por muestra de la fuente (el paso de mezcla queda en 1).
func mezclar(clip: AudioStream, desde: float, cuadros: int) -> PackedFloat32Array:
	var p := clip.instantiate_playback()
	p.start(desde)
	var salida := PackedFloat32Array()
	var escala := AudioServer.get_mix_rate() / HZ
	while salida.size() < cuadros:
		for v in p.mix_audio(escala, mini(2048, cuadros - salida.size())):
			salida.append(v.x)
	return salida


## Dónde aparece en `salida` la serie `busca`, o -1.
func encontrar(salida: PackedFloat32Array, busca: Array) -> int:
	for i in salida.size() - busca.size():
		var igual := true
		for k in busca.size():
			if absf(salida[i + k] - busca[k]) > .0015:
				igual = false
				break
		if igual:
			return i
	return -1


func motor():
	for grupo in Musica.GRUPOS:
		var n: int = MUESTRAS[grupo]
		var partes: Array = []
		for id in Musica.GRUPOS[grupo]:
			var x := capa(id)
			var bucle := Musica.bucle(id)
			if x.is_empty() or bucle == null:
				continue
			# La vuelta: después de las últimas muestras vienen las primeras, sin relleno ni salteo.
			var cola := mezclar(bucle, float(n - 400) / HZ, 800)
			var serie := []
			for i in range(n - 6, n):
				serie.append(x[i])
			for i in 6:
				serie.append(x[i])
			ver(encontrar(cola, serie) >= 0, id + " da la vuelta por su primera muestra en el motor")
			partes.append(mezclar(bucle, float(n - 2000) / HZ, 6000))
		# El grupo entero por el AudioStreamSynchronized del director: es la suma de sus capas, también
		# después de dar la vuelta (si una se corriera una muestra, la resta lo delata).
		var flujo: AudioStreamSynchronized = m._flujos[grupo]
		var antes := []
		for i in flujo.stream_count:
			antes.append(flujo.get_sync_stream_volume(i))
			flujo.set_sync_stream_volume(i, 0.0)
		var junto := mezclar(flujo, float(n - 2000) / HZ, 6000)
		for i in flujo.stream_count:
			flujo.set_sync_stream_volume(i, antes[i])
		var resto := 0.0
		var senal := 0.0
		for i in junto.size():
			var suma := 0.0
			for parte in partes:
				suma += parte[i]
			resto = maxf(resto, absf(junto[i] - suma))
			senal = maxf(senal, absf(suma))
		ver(partes.size() == flujo.stream_count and senal > .05, grupo + " se mezcla entero")
		ver(resto < .002, "%s en fase tras la vuelta: resto %.5f de %.3f" % [grupo, resto, senal])
		print("MUSICA | %s: %d muestras, costura exacta, resto de fase %.5f sobre %.3f" % [grupo, n, resto, senal])


func niveles():
	var s = j.sonido
	var voces := []
	for quien in ["nico", "mariana", "hombre", "ruben", "diego"]:
		for i in 3:
			voces.append(medir(pcm("res://sonidos/voz_%s%d.wav" % [quien, i]))[0] - 19.0)
	var voz := 0.0
	for v in voces:
		voz += v / voces.size()
	# Las pisadas de la persecución (baldosa adentro, ripio y pasto afuera): la más floja y el promedio.
	var paso_flojo := 0.0
	var pasos := []
	for familia in ["baldosa", "paso_ripio", "paso_pasto"]:
		for i in 4:
			var id: String = familia + str(i)
			pasos.append(medir(pcm("res://sonidos/" + id + ".wav"))[0] + s.GAIN.get(id, -13.0))
			paso_flojo = minf(paso_flojo, pasos[-1])
	var paso := 0.0
	for p in pasos:
		paso += p / pasos.size()
	var en_juego := {}
	for grupo in Musica.GRUPOS:
		for id in Musica.GRUPOS[grupo]:
			var medida := medir(capa(id))
			var nivel: float = medida[0] + Musica.GAIN[id]
			en_juego[id] = nivel
			ver(nivel >= -56.0 and nivel <= -37.0, "%s en su rango: %.1f dB" % [id, nivel])
			ver(
				nivel <= voz - 3.0 and nivel <= paso_flojo - 3.0,
				"%s bajo la voz (%.1f) y la pisada más floja (%.1f): %.1f" % [id, voz, paso_flojo, nivel]
			)
			ver(medida[1] + Musica.GAIN[id] <= -18.0, "%s deja margen de pico" % id)
	for id in Musica.PIEZAS:
		var archivo: String = Musica.PIEZAS[id]
		var nivel: float = medir(pcm(Musica.CARPETA + archivo + ".wav"))[0] + Musica.GAIN[archivo]
		ver(nivel >= -46.0 and nivel <= -34.0, "pieza %s en su rango: %.1f dB" % [id, nivel])
	# Cada estado entero. Sin nadie hablando queda un dB debajo de una pisada (el agarre no: dura dos segundos
	# y no se camina); con alguien hablando, seis dB debajo de la voz.
	var estados := {"tension": [1.0, 1.0, 1.0, 1.0]}
	estados.merge(Musica.ESTADOS)
	var totales := {}
	for estado in estados:
		var capas: Array = Musica.GRUPOS["tension" if estado == "tension" else "persecucion"]
		var suma := []
		for i in capas.size():
			if estados[estado][i] > 0.0:
				suma.append(en_juego[capas[i]] + linear_to_db(estados[estado][i]))
		totales[estado] = sumar_db(suma)
		ver(
			totales[estado] - Musica.DUCK_DB <= voz - 6.0,
			"%s bajo un diálogo: %.1f contra %.1f" % [estado, totales[estado] - Musica.DUCK_DB, voz]
		)
		if estado != "agarra":
			ver(
				totales[estado] <= paso - 1.0,
				"%s no pasa de una pisada: %.1f contra %.1f" % [estado, totales[estado], paso]
			)
	ver(totales.recorre <= totales.sospecha and totales.sospecha < totales.persigue, "cada estado suma")
	ver(totales.recorre <= -42.0, "recorre es casi nada: %.1f dB" % totales.recorre)
	ver(totales.persigue >= totales.recorre + 5.0, "persigue empuja: %.1f dB" % totales.persigue)
	ver(absf(totales.agarra - totales.persigue - 3.0) < 1.0, "el agarre va tres dB arriba")
	# La banda de la respiración y de los pasos (de 1 kHz para arriba): lo continuo de la persecución queda
	# diez dB debajo del jadeo de Nico corriendo. El tic es lo único que entra ahí, y casi nunca suena.
	var jadeo := agudos_db(pcm("res://sonidos/aliento_agitado.wav"), s.GAIN.aliento_agitado)
	var continuo := []
	for id in ["persecucion_pulso", "persecucion_aire", "persecucion_percusion", "persecucion_ostinato"]:
		continuo.append(agudos_db(capa(id), Musica.GAIN[id]))
	ver(
		sumar_db(continuo) <= jadeo - 10.0, "la respiración queda libre: %.1f contra %.1f" % [sumar_db(continuo), jadeo]
	)
	var tic := capa("persecucion_tic")
	var ocupadas := 0
	var ventana := HZ / 100
	for v in tic.size() / ventana:
		var pico := 0.0
		for i in ventana:
			pico = maxf(pico, absf(tic[v * ventana + i]))
		ocupadas += int(pico > .07)
	var ocupa := float(ocupadas) / (tic.size() / ventana)
	ver(ocupa < .05, "el tic casi nunca suena: %.1f %% del tiempo" % (ocupa * 100.0))
	print(
		(
			"MUSICA | voz %.1f · paso %.1f · tensión %.1f · recorre %.1f · sospecha %.1f · persigue %.1f · agarra %.1f"
			% [voz, paso, totales.tension, totales.recorre, totales.sospecha, totales.persigue, totales.agarra]
		)
	)


func correr(segundos: float, paso := .05):
	for i in ceili(segundos / paso):
		m.avanzar(paso)


## Las capas que suenan, sin el prefijo del grupo y en orden.
func suenan() -> Array:
	var capas := []
	for id in m.sonando().capas:
		capas.append(str(id).get_slice("_", 1))
	capas.sort()
	return capas


func nivel_de(id: String) -> float:
	return m.sonando().capas.get(id, 0.0)


func fuente(grupo: String) -> AudioStreamPlayer:
	return m._fuentes[grupo]


func tension():
	ver(m.sonando().grupo == "" and suenan().is_empty(), "arranca en silencio")
	m.tension(.5)
	correr(Musica.RETARDO - .1)
	ver(suenan().is_empty() and not fuente("tension").playing, "no anticipa: espera antes de subir")
	correr(2.5)
	ver(suenan() == ["grave", "pulso"] and m.sonando().grupo == "tension", "tensión .5: grave y pulso " + str(suenan()))
	ver(is_equal_approx(nivel_de("tension_grave"), 1.0) and fuente("tension").playing, "y llegan a su nivel")
	ver(fuente("tension").bus == Musica.BUS and m._pieza.bus == Musica.BUS, "todo sale por el bus de la música")
	m.tension(.25)
	correr(2.5)
	ver(suenan() == ["grave"], "tensión .25: sólo el grave " + str(suenan()))
	m.tension(.75, 1.0)
	correr(Musica.RETARDO + 1.2)
	ver(suenan() == ["aguda", "grave", "pulso"], "tensión .75: entra la aguda " + str(suenan()))
	m.tension(1.0, 1.0)
	correr(Musica.RETARDO + 1.2)
	ver(suenan() == ["aguda", "grave", "latido", "pulso"], "tensión 1: las cuatro " + str(suenan()))
	m.tension(.6, 1.0)
	correr(1.2)
	ver(
		suenan() == ["aguda", "grave", "pulso"] and absf(nivel_de("tension_aguda") - .4) < .02,
		"la capa del medio queda a medio entrar: %.2f" % nivel_de("tension_aguda")
	)
	m.tension(0.0, 1.0)
	correr(.5)
	ver(not suenan().is_empty(), "apagar funde, no corta")
	correr(1.0)
	ver(suenan().is_empty() and not fuente("tension").playing, "tensión 0 apaga")


func persecucion():
	m.persecucion("recorre")
	correr(Musica.RETARDO - .1)
	ver(suenan().is_empty(), "la persecución tampoco anticipa")
	correr(Musica.SUBE.recorre + .3)
	ver(suenan() == ["aire", "pulso"], "recorre: pulso y aire " + str(suenan()))
	ver(fuente("persecucion").playing and not fuente("tension").playing, "suena un solo grupo")
	m.persecucion("sospecha")
	correr(Musica.RETARDO + Musica.SUBE.sospecha + .1)
	ver(suenan() == ["aire", "pulso", "tic"], "sospecha: entra el tic " + str(suenan()))
	m.persecucion("persigue")
	# Pedirlo en cada cuadro no lo vuelve a demorar.
	for i in 20:
		m.persecucion("persigue")
		m.avanzar(.05)
	correr(Musica.SUBE.persigue)
	ver(suenan() == ["aire", "ostinato", "percusion", "pulso", "tic"], "persigue: todo " + str(suenan()))
	ver(is_equal_approx(nivel_de("persecucion_ostinato"), 1.0), "el ostinato a su nivel")
	m.persecucion("recorre")
	correr(1.0)
	ver("ostinato" in suenan(), "al perderlo de vista baja de a poco")
	correr(Musica.BAJA)
	ver(suenan() == ["aire", "pulso"], "y vuelve a recorre " + str(suenan()))
	# El agarre: todo arriba y corte en seco. No vuelve sola.
	m.persecucion("persigue")
	correr(Musica.RETARDO + Musica.SUBE.persigue + .1)
	m.persecucion("agarra")
	correr(Musica.RETARDO_AGARRE + Musica.SUBE.agarra + .1)
	ver(nivel_de("persecucion_percusion") > 1.3 and nivel_de("persecucion_ostinato") > 1.3, "el agarre sube todo")
	correr(Musica.AGARRE - .4)
	ver(suenan().size() == 5, "y aguanta lo que dura el forcejeo")
	correr(.4 + Musica.AGARRE_MARGEN + Musica.CORTE + .1)
	ver(suenan().is_empty() and m.sonando().cortada, "después se corta")
	ver(not fuente("persecucion").playing, "en seco")
	correr(12.0)
	ver(suenan().is_empty() and m.sonando().estado == "agarra", "y no vuelve sola")
	m.persecucion("recorre")
	correr(Musica.RETARDO + Musica.SUBE.recorre + .1)
	ver(suenan() == ["aire", "pulso"] and not m.sonando().cortada, "vuelve cuando se la piden")
	# El corte busca el hueco entre dos notas: si está ahí, corta a tiempo; si no llega, espera el margen y corta igual.
	for en_hueco in [true, false]:
		m._reloj = func(): return Musica.SEMICORCHEA - (.01 if en_hueco else .08)
		m.persecucion("persigue")
		correr(Musica.RETARDO + Musica.SUBE.persigue + .1)
		m.persecucion("agarra")
		correr(Musica.RETARDO_AGARRE + Musica.AGARRE + .06)
		ver(m.sonando().cortada == en_hueco, "el agarre corta en el hueco entre dos notas (%s)" % en_hueco)
		correr(Musica.AGARRE_MARGEN)
		ver(m.sonando().cortada and suenan().is_empty(), "y si el hueco no llega, corta igual")
	m._reloj = Callable()
	m.persecucion("recorre")
	correr(Musica.RETARDO + Musica.SUBE.recorre + .1)
	m.persecucion("volando")
	ver(m.sonando().estado == "recorre", "un estado que no existe no cambia nada")
	m.persecucion("")
	correr(Musica.APAGA + .1)
	ver(suenan().is_empty() and not fuente("persecucion").playing, 'persecución "" apaga')


## Con los dos grupos pedidos en cualquier orden, nunca suenan capas de los dos a la vez.
func un_grupo():
	m.tension(1.0, 1.0)
	correr(Musica.RETARDO + 1.2)
	m.persecucion("persigue")
	var mezcla := 0
	var hueco := 0.0
	for i in 160:
		m.avanzar(.05)
		var grupos := {}
		for id in m.sonando().capas:
			grupos[str(id).get_slice("_", 0)] = true
		mezcla += int(grupos.size() > 1)
		mezcla += int(fuente("tension").playing and fuente("persecucion").playing)
		hueco += .05 if grupos.is_empty() else 0.0
	ver(mezcla == 0, "tensión y persecución nunca se pisan: %d cuadros" % mezcla)
	ver(suenan().size() == 5 and hueco >= Musica.RETARDO, "la persecución entra después de que se fue la tensión")
	m.persecucion("")
	correr(Musica.APAGA + 8.0)
	ver(suenan().is_empty() and m.sonando().tension == 0.0, "empezar una persecución olvida la tensión de antes")
	# La tensión pedida durante la persecución espera su turno.
	m.persecucion("recorre")
	correr(Musica.RETARDO + Musica.SUBE.recorre + .1)
	m.tension(.5)
	correr(4.0)
	ver(suenan() == ["aire", "pulso"] and m.sonando().grupo == "persecucion", "con persecución, la tensión espera")
	m.persecucion("")
	mezcla = 0
	for i in 200:
		m.avanzar(.05)
		var grupos := {}
		for id in m.sonando().capas:
			grupos[str(id).get_slice("_", 0)] = true
		mezcla += int(grupos.size() > 1)
	ver(mezcla == 0 and suenan() == ["grave", "pulso"], "y entra cuando la persecución se fue " + str(suenan()))
	m.callar()
	correr(.2)


func callar():
	m.tension(1.0, 1.0)
	correr(Musica.RETARDO + 1.2)
	ver(suenan().size() == 4, "suena antes de callar")
	m.callar()
	ver(suenan().is_empty() and m.sonando().grupo == "", "callar corta en el acto")
	ver(fuente("tension").volume_db <= -79.0, "con una rampa de un cuadro")
	correr(Musica.CORTE + .06)
	ver(not fuente("tension").playing, "y la fuente se detiene")
	correr(15.0)
	ver(suenan().is_empty() and m.sonando().tension == 0.0, "no vuelve hasta que se la pidan")
	m.persecucion("persigue")
	correr(Musica.RETARDO + Musica.SUBE.persigue + .1)
	m.callar(2.0)
	correr(1.0)
	var medio: float = nivel_de("persecucion_ostinato")
	ver(medio > .3 and medio < .7, "callar con segundos funde: %.2f a la mitad" % medio)
	correr(1.2)
	ver(suenan().is_empty() and m.sonando().estado == "", "y también olvida lo pedido")
	correr(8.0)
	ver(suenan().is_empty(), "tampoco vuelve después del fundido")


func veda():
	m.tension(1.0, 1.0)
	correr(Musica.RETARDO + 1.2)
	m.vedar(true)
	ver(suenan().is_empty() and m.sonando().vedada, "la veda corta en el acto")
	correr(Musica.CORTE + .06)
	ver(not fuente("tension").playing, "y detiene la fuente")
	m.tension(1.0)
	m.persecucion("persigue")
	ver(m.pieza("captura"), "la pieza se acepta, pero espera")
	m.persecucion("agarra")
	correr(8.0)
	ver(suenan().is_empty() and m.sonando().grupo == "", "con veda no suena nada, pida quien pida")
	ver(not fuente("tension").playing and not fuente("persecucion").playing and not m._pieza.playing, "ni una fuente")
	m.vedar(false)
	correr(Musica.RESPIRO - .2)
	ver(suenan().is_empty() and not m._pieza.playing, "al levantarla queda un respiro en silencio")
	m.callar()
	# La veda mata lo que se había pedido antes: Camila se va y la música no vuelve por su cuenta.
	m.tension(1.0, 1.0)
	correr(Musica.RETARDO + 1.2)
	m.vedar(true)
	correr(3.0)
	m.vedar(false)
	correr(20.0)
	ver(suenan().is_empty() and m.sonando().tension == 0.0, "lo pedido antes de la veda no vuelve")
	# Lo que se pide durante la veda entra después, con el respiro y el retardo.
	m.vedar(true)
	m.persecucion("recorre")
	correr(5.0)
	m.vedar(false)
	correr(Musica.RESPIRO + Musica.RETARDO - .2)
	ver(suenan().is_empty(), "lo pedido durante la veda espera el respiro")
	correr(Musica.SUBE.recorre + .4)
	ver(suenan() == ["aire", "pulso"], "y después entra " + str(suenan()))
	m.callar()
	correr(.2)


func silencio():
	var c = j.sonido.campo
	var pasar := func(segundos: float):
		for i in ceili(segundos / .05):
			c.avanzar(j.sonido, j, .05)
			m.avanzar(.05)
	pasar.call(1.0)
	ver(not c.callado(), "el campo no está en silencio")
	m.tension(1.0, 1.0)
	pasar.call(Musica.RETARDO + 1.2)
	ver(suenan().size() == 4, "suena antes del silencio")
	c.silencio(5.0, "")
	pasar.call(.05)
	ver(suenan().is_empty() and m.sonando().silencio, "el silencio del campo corta la música")
	m.persecucion("persigue")
	pasar.call(4.0)
	ver(suenan().is_empty(), "y mientras dura no entra nada")
	m.persecucion("")
	var espera := 0.0
	while c.callado() and espera < 60.0:
		pasar.call(.5)
		espera += .5
	ver(not c.callado(), "el campo vuelve")
	pasar.call(20.0)
	ver(suenan().is_empty() and m.sonando().tension == 0.0, "la tensión de antes del silencio no vuelve sola")
	# Pedida durante el silencio (la persecución que arranca después de la revelación): entra cuando termina.
	c.silencio(5.0, "")
	pasar.call(1.0)
	m.persecucion("recorre")
	espera = 0.0
	while c.callado() and espera < 60.0:
		pasar.call(.5)
		espera += .5
		ver(suenan().is_empty(), "nada suena dentro del silencio")
	pasar.call(Musica.RESPIRO + Musica.RETARDO + Musica.SUBE.recorre + .6)
	ver(suenan() == ["aire", "pulso"], "y lo pedido durante el silencio entra después " + str(suenan()))
	m.callar()
	pasar.call(.2)


func dialogos():
	m.tension(1.0, 1.0)
	correr(Musica.RETARDO + 1.2)
	var flujo: AudioStreamSynchronized = m._flujos.tension
	var entero: float = flujo.get_sync_stream_volume(3)
	ver(absf(entero - Musica.GAIN.tension_latido) < .05, "sin nadie hablando, cada capa a su nivel: %.1f" % entero)
	j.ui.modo = "dialogo"
	correr(Musica.HABLA_ENTRA + .1)
	var bajo: float = flujo.get_sync_stream_volume(3)
	ver(absf(bajo - (entero - Musica.DUCK_DB)) < .1, "baja sola bajo el diálogo: %.1f" % bajo)
	ver(suenan().size() == 4, "sin apagarse")
	j.ui.modo = ""
	correr(Musica.HABLA_COLA + Musica.HABLA_SALE + .1)
	ver(absf(flujo.get_sync_stream_volume(3) - entero) < .1, "y vuelve cuando terminan de hablar")
	# Leer un papel o mirar el celular no la baja: nadie habla.
	j.lectura = "diario"
	correr(1.0)
	ver(absf(flujo.get_sync_stream_volume(3) - entero) < .1, "leer no la baja")
	j.lectura = ""
	m.callar()
	correr(.2)


func piezas():
	ver(not m.pieza("fanfarria"), "una pieza que no existe no suena")
	for id in Musica.PIEZAS:
		m.tension(1.0, 1.0)
		correr(Musica.RETARDO + 1.2)
		ver(m.pieza(id), "pieza " + id)
		ver(suenan().is_empty() and not m._pieza.playing, "la pieza %s corta lo que sonaba y no entra en el acto" % id)
		correr(Musica.RETARDO_PIEZA + .1)
		var s: Dictionary = m.sonando()
		ver(s.grupo == "pieza" and s.pieza == id and m._pieza.playing, "suena la pieza " + id)
		ver(
			m._pieza.stream == load(Musica.CARPETA + Musica.PIEZAS[id] + ".wav") and not fuente("tension").playing,
			"con su archivo y sola"
		)
		ver(absf(m._pieza.volume_db - Musica.GAIN[Musica.PIEZAS[id]]) < .1, "a su nivel")
		correr(6.0)
		ver(suenan().is_empty() and s.tension == 0.0, "la tensión no vuelve debajo de la pieza")
	# Una pieza y un grupo tampoco se pisan: la pieza se va primero.
	m.tension(.5, 1.0)
	var juntos := 0
	for i in 80:
		m.avanzar(.05)
		juntos += int(m._pieza.playing and not suenan().is_empty())
	ver(juntos == 0 and suenan() == ["grave", "pulso"], "la pieza se va antes de que entre la tensión")
	ver(m.sonando().pieza == "", "y ya no figura")
	m.pieza("corte_luz")
	correr(Musica.RETARDO_PIEZA + .5)
	m.callar()
	ver(m.sonando().grupo == "" and m.sonando().pieza == "", "callar también corta una pieza en el acto")
	correr(Musica.CORTE + .06)
	ver(not m._pieza.playing, "y la detiene")
	# Vencida: si la veda dura más que PIEZA_VENCE, la pieza se pierde.
	m.vedar(true)
	m.pieza("captura")
	correr(Musica.PIEZA_VENCE + 1.0)
	m.vedar(false)
	correr(Musica.RESPIRO + 2.0)
	ver(not m._pieza.playing and m.sonando().pieza_pedida == "", "una pieza que llega tarde no suena")


func pausa():
	m.tension(1.0, 1.0)
	correr(Musica.RETARDO + 1.2)
	# El hilo de audio corre en tiempo real aunque la prueba vaya más rápido: se lo deja avanzar un poco.
	OS.delay_msec(300)
	var iba: float = fuente("tension").get_playback_position()
	j.poner_pausa(true)
	await process_frame
	await process_frame
	ver(fuente("tension").stream_paused, "con el menú de pausa la música se detiene")
	j.poner_pausa(false)
	await process_frame
	await process_frame
	ver(not fuente("tension").stream_paused and fuente("tension").playing, "y sigue al volver")
	correr(.5)
	ver(suenan().size() == 4 and fuente("tension").playing, "con las mismas capas")
	if iba > .1:
		ver(
			fuente("tension").get_playback_position() >= iba - .02,
			"desde donde estaba, sin volver a empezar: %.2f s" % fuente("tension").get_playback_position()
		)
	else:
		print("MUSICA | sin reloj de audio: no se comprobó que la pausa retome donde estaba")
	paused = true
	await process_frame
	await process_frame
	ver(fuente("tension").stream_paused, "con el árbol en pausa (panel F1) también")
	m.escuchar_en_pausa(true)
	ver(not fuente("tension").stream_paused and m.is_processing(), "salvo que el panel la esté probando")
	m.escuchar_en_pausa(false)
	ver(fuente("tension").stream_paused, "y al soltarla vuelve a la pausa")
	ver(m.is_processing() != m._en_reloj, "con el reloj que tenía")
	m.set_process(false)
	paused = false
	await process_frame
	await process_frame
	ver(not fuente("tension").stream_paused and fuente("tension").playing, "sale de la pausa del árbol")
	m.callar()
	correr(.2)


func ajustes():
	var a = j.ajustes
	var s = j.sonido
	var bus := AudioServer.get_bus_index(Musica.BUS)
	ver(bus >= 0 and Musica.BUS in s.CANALES, "el bus de la música es un canal más")
	ver(AudioServer.bus_count == s.buses(), "sin duplicar canales")
	ver(AudioServer.get_bus_send(bus) == &"Master", "va derecho al general, sin la reverberación de las salas")
	ver(a.NOMBRES.size() == s.CANALES.size(), "cada canal tiene su fila en Ajustes")
	ver(a.NOMBRES[s.CANALES.find(Musica.BUS)] == "Música" and a.controles.has(Musica.BUS), "la fila se llama Música")
	var fabrica: int = a.INICIAL[Musica.BUS]
	ver(a.valores[Musica.BUS] == fabrica, "de fábrica: %d" % fabrica)
	ver(absf(AudioServer.get_bus_volume_db(bus) - linear_to_db(fabrica / 100.0)) < .01, "y se aplica al bus")
	a.cambiar(Musica.BUS, 37)
	ver(absf(AudioServer.get_bus_volume_db(bus) - linear_to_db(.37)) < .01, "el volumen de Ajustes se aplica")
	ver(not AudioServer.is_bus_mute(bus) and a.canal_prueba == Musica.BUS, "y se puede probar con el botón")
	a.guardar()
	var cfg := ConfigFile.new()
	ver(cfg.load(a.archivo) == OK and cfg.get_value("ajustes", Musica.BUS, -1) == 37, "se guarda en ajustes.cfg")
	a.valores = a.INICIAL.duplicate(true)
	a.leer(a.archivo)
	ver(a.valores[Musica.BUS] == 37, "y persiste al volver a leerlo")
	a.cambiar(Musica.BUS, 0)
	ver(AudioServer.is_bus_mute(bus), "en cero queda mudo")
	# Un ajustes.cfg de antes de la música: lo guardado se conserva y la música queda de fábrica.
	a.valores = a.INICIAL.duplicate(true)
	a.leer("res://pruebas/datos/ajustes_1_0.cfg")
	ver(a.valores.Master == 33 and a.valores[Musica.BUS] == fabrica, "un archivo viejo deja la música de fábrica")
	a.valores = a.iniciales()
	a.aplicar()
	ver(not AudioServer.is_bus_mute(bus), "y vuelve a sonar")


func panel():
	if j.dev == null:
		print("MUSICA | sin panel F1 en este arranque: la botonera no se probó")
		return
	var caja: Control = j.dev.panel.get_node_or_null("Musica")
	ver(caja != null, "el panel F1 tiene la botonera de la música")
	if caja == null:
		return
	var botones := {}
	for b in caja.get_children():
		if b is Button:
			botones[b.text] = b
	for texto in ["0.0", "1.0", "recorre", "sospecha", "persigue", "agarra", "corte_luz", "captura", "Callar", "Veda"]:
		ver(botones.has(texto), "botón " + texto)
	if not botones.has("persigue"):
		return
	botones.persigue.pressed.emit()
	ver(m.sonando().estado == "persigue" and m.process_mode == Node.PROCESS_MODE_ALWAYS, "persigue desde el panel")
	botones.Veda.pressed.emit()
	ver(m.vedada, "veda desde el panel")
	botones.Veda.pressed.emit()
	botones.Callar.pressed.emit()
	ver(not m.vedada and m.sonando().estado == "", "y callar")
	m.escuchar_en_pausa(false)
	m.set_process(false)


func probar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	j = current_scene
	while j.carga:
		await process_frame
	await physics_frame
	await process_frame
	j.poner_pausa(false)
	j.ui.instantaneo = true
	j.ui.limpiar()
	j.hud.aviso("")
	j.ui.modo = ""
	m = j.get("musica")
	ver(m != null and m.get_script() == Musica, "turno.gd arma j.musica")
	if m == null:
		quit(1)
		return
	# El director avanza a mano, con paso fijo.
	m.set_process(false)
	archivos()
	motor()
	niveles()
	tension()
	persecucion()
	un_grupo()
	callar()
	veda()
	silencio()
	dialogos()
	piezas()
	await pausa()
	ajustes()
	panel()
	await j.apagar_audio_de_prueba()
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(get_meta(k)))
	print("MUSICA | fallos ", fallos)
	quit(int(fallos > 0))
