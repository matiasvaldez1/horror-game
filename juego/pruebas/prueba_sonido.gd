extends SceneTree
## Sonido espacial y terror sonoro: la chapa cerrada tapa, la reverb sigue a la habitación, las pisadas
## dependen del piso, la ruta se vacía de madrugada, Nico se agita y se calma solo y la música no anticipa.
## Ejecutar con --headless --script res://pruebas/prueba_sonido.gd
const Escenas = preload("res://escenas_dev.gd")
## La lista cerrada de la 4.0 (docs/diseno/CINCO-DIAS-TECNICO.md §5.2, herramientas/sonidos40.py).
const LISTA_40 := [
	"generador_tiron",
	"generador_marcha",
	"generador_ahogo",
	"llave_cuchilla",
	"linterna_clic",
	"linterna_falla",
	"linterna_rueda",
	"tele_prende",
	"tele_estatica",
	"tele_cortina",
	"casilla_beep",
	"linea_muerta",
	"portero",
	"chicharra",
	"respiracion_telefono",
	"alarma_cami",
	"tono_julian",
	"chapoteo",
	"pala_tierra",
	"escarbar",
	"sobre_papel",
	"golpe_ventanilla",
	"tranquera_pasador",
	"alambre",
	"candado",
	"cadena",
	"cerradura_dura",
	"vidrio_bajo",
	"puerta_cede",
	"forcejeo",
	"golpe_seco",
	"cubiertas_siseo",
	"flash_camara",
	"sollozo",
	"viento_norte",
]
## Los que se piden con bucle(): la costura no tiene que saltar.
const LAZOS_40 := ["generador_marcha", "tele_estatica", "viento_norte"]
## Segundos que tiene que durar lo que el guion mide: la alarma de ella, cuatro; el golpe en el vidrio, uno solo.
const DURA_40 := {"alarma_cami": Vector2(3.9, 4.1), "golpe_ventanilla": Vector2(.2, .6), "golpe_seco": Vector2(.3, .8)}
## Lo prende el paquete `cierre`. Con true, la prueba falla si algún id registrado todavía suena con el pip
## marcador (audio.marcador): al cierre no puede quedar ninguno.
const SIN_MARCADORES := false
var fallos := 0
var j
var s
var h
var progreso := .18


func _initialize():
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle)


func cuadros(n: int):
	for i in n:
		await physics_frame


func pararse(pos: Vector3, yaw := 0.0):
	j.nico.position = pos
	j.nico.rotation.y = yaw
	j.nico.velocity = Vector3.ZERO
	await cuadros(3)


func correr(segundos: float, paso := .1):
	for i in int(segundos / paso):
		s._process(paso)


func ejecutar():
	await precarga()
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	s = j.sonido
	h = j.historia
	h.ritmo = ""
	h.sesion = "aislada"
	var voces: int = s.get_child_count()
	s.trueno("clima_trueno_cerca0", true)
	s.play_fx("agarrar", Vector3.ZERO)
	s.play_fx("soltar", Vector3.ZERO)
	s.step(Vector3.ZERO, true)
	verificar(voces == s.get_child_count(), "primer trueno, paso y objeto con voces ya creadas")
	for id in ["aplausos", "chiflado"]:
		var origen := Vector3(-1.2, 1.4, -4.65)
		var llamada: AudioStreamPlayer3D = s.play_fx(id, origen)
		verificar(llamada != null and llamada.playing, "suena la llegada " + id)
		if llamada:
			verificar(
				llamada.bus == "Alertas" and llamada.global_position.is_equal_approx(origen),
				"posición y canal de " + id
			)
			verificar(llamada.stream.get_length() > .5 and llamada.stream.get_length() < 1.1, "llamada breve " + id)
			llamada.stop()
	lista_40()
	marcador()
	await espacial()
	await pisadas()
	trafico()
	await madrugada()
	salida()
	await j.apagar_audio_de_prueba()
	print("SONIDO | fallos ", fallos)
	quit(int(fallos > 0))


func paso(fraccion: float):
	verificar(fraccion >= progreso and fraccion <= .29, "avance de la precarga de sonido")
	progreso = fraccion


func precarga():
	var audio = preload("res://audio.gd").new()
	root.add_child(audio)
	await audio.precargar(self)
	verificar(is_equal_approx(progreso, .29), "precarga completa")
	for id in audio.GAIN:
		verificar(audio._samples.has(id), "sonido listo al empezar: " + id)
	var golpe = audio._clip("timbre")
	var bucle = audio._clip("timbre", true)
	verificar(golpe.loop_mode == AudioStreamWAV.LOOP_DISABLED, "timbre simple sin bucle")
	verificar(bucle.loop_mode == AudioStreamWAV.LOOP_FORWARD, "bucle separado del sonido simple")
	audio.queue_free()


## Las muestras de un WAV del proyecto, del archivo fuente (la importación lo comprime).
func muestras(id: String) -> PackedByteArray:
	var clip := AudioStreamWAV.load_from_file("res://sonidos/" + id + ".wav")
	if clip == null or clip.format != AudioStreamWAV.FORMAT_16_BITS:
		return PackedByteArray()
	return clip.data


## RMS y pico en dBFS.
func nivel(datos: PackedByteArray) -> Vector2:
	var suma := 0.0
	var pico := 0
	var n := datos.size() / 2
	for i in n:
		var v := datos.decode_s16(i * 2)
		suma += float(v) * v
		pico = maxi(pico, absi(v))
	return Vector2(linear_to_db(sqrt(suma / maxi(1, n)) / 32768.0), linear_to_db(pico / 32768.0))


## Los 35 de la 4.0: cada uno con su WAV, su nivel y su radio, con señal, distinto del pip y sonando desde
## el juego. Imprime la tabla de la entrega.
func lista_40():
	var pip := muestras("marcador")
	verificar(LISTA_40.size() == 35, "la lista cerrada tiene 35 ids")
	verificar(not pip.is_empty() and nivel(pip).x > -12.0, "el pip marcador existe y se oye")
	verificar(not s.GAIN.has("marcador"), "el pip no es un sonido del juego")
	var donde: Vector3 = s._oyente()
	for id in LISTA_40:
		verificar(s.GAIN.has(id) and s.RADIOS.has(id), "sin nivel o sin radio: " + id)
		verificar(ResourceLoader.exists("res://sonidos/" + id + ".wav"), "falta el wav " + id)
		var datos := muestras(id)
		if datos.is_empty() or not s.GAIN.has(id):
			verificar(false, "no se puede medir " + id)
			continue
		var medida := nivel(datos)
		var db: float = s.GAIN[id]
		var segundos := datos.size() / 2.0 / 22050.0
		verificar(medida.x > -40.0, "%s es silencio (%.1f dB)" % [id, medida.x])
		verificar(datos != pip, id + " es el pip marcador")
		# Sobrio: ni el vidrio ni la puerta que cede pasan de -8 dB de pico.
		verificar(medida.y + db <= -8.0, "%s deja margen de pico (%.1f dB)" % [id, medida.y + db])
		verificar(medida.x + db <= -18.0, "%s no se impone (%.1f dB)" % [id, medida.x + db])
		if DURA_40.has(id):
			var rango: Vector2 = DURA_40[id]
			verificar(segundos >= rango.x and segundos <= rango.y, "%s dura %.2f s" % [id, segundos])
		var voz: AudioStreamPlayer3D = s.play_fx(id, donde)
		verificar(voz != null and voz.playing, "suena desde el juego: " + id)
		if voz:
			verificar(voz.stream == s._clip(id) and voz.bus != "", "clip y canal de " + id)
			verificar(
				is_equal_approx(voz.unit_size, s.RADIOS[id]) and is_equal_approx(voz.max_db, db),
				"nivel y radio de " + id
			)
			voz.stop()
		print("SONIDO | 4.0 | %s | %.2f s | %.1f dB | %.1f m" % [id, segundos, db, s.RADIOS.get(id, 0.0)])
	for id in LAZOS_40:
		var lazo: AudioStreamPlayer3D = s.bucle(id, j.nico, s.GAIN[id], s.RADIOS[id])
		verificar((lazo.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD, "lazo: " + id)
		lazo.free()
		var datos := muestras(id)
		var n := datos.size() / 2
		var propio := 0
		for i in range(1, n):
			propio = maxi(propio, absi(datos.decode_s16(i * 2) - datos.decode_s16(i * 2 - 2)))
		var salto := absi(datos.decode_s16(0) - datos.decode_s16((n - 1) * 2))
		verificar(salto <= propio, "la costura de %s no salta (%d contra %d)" % [id, salto, propio])


## Un id que todavía no tiene sonido se registra con audio.marcador() y suena con el pip, nunca con silencio.
func marcador():
	var pip: AudioStreamWAV = s._clip("marcador")
	verificar(pip != null and pip.get_length() < .2, "el pip marcador es corto")
	var previos: Array = s.marcadores.duplicate()
	s.marcador("portazo", -3.0, 50.0)
	verificar(
		s.marcadores == previos and s._clip("portazo") != pip and is_equal_approx(s.RADIOS.portazo, 9.0),
		"un id que ya existe no se pisa con el pip"
	)
	var id := "prueba_sin_sonido"
	verificar(s.play_fx(id, Vector3.ZERO) == null, "un id sin registrar no suena")
	s.marcador(id, -20.0, 3.0)
	var voz: AudioStreamPlayer3D = s.play_fx(id, s._oyente())
	verificar(voz != null and voz.playing and voz.stream == pip, "un id sin sonido suena con el pip")
	if voz:
		verificar(is_equal_approx(voz.unit_size, 3.0) and is_equal_approx(voz.max_db, -20.0), "nivel y radio del pip")
		voz.stop()
	verificar(s._clip(id, true).loop_mode == AudioStreamWAV.LOOP_FORWARD, "el pip también suena como lazo")
	verificar(id in s.marcadores and s.GAIN.has(id) and s.RADIOS.has(id), "el marcador queda anotado")
	s.marcador(id, -6.0, 9.0)
	verificar(s.marcadores.count(id) == 1 and is_equal_approx(s.GAIN[id], -20.0), "registrar dos veces no duplica")
	for clave in [id, id + "_loop"]:
		s._samples.erase(clave)
	s.GAIN.erase(id)
	s.RADIOS.erase(id)
	s.marcadores.erase(id)
	if not s.marcadores.is_empty():
		print("SONIDO | con el pip marcador: ", ", ".join(s.marcadores))
	if SIN_MARCADORES:
		verificar(s.marcadores.is_empty(), "quedan sonidos con el pip marcador: " + ", ".join(s.marcadores))
		for registrado in s.GAIN:
			var clip: AudioStreamWAV = s._clip(registrado)
			verificar(clip != null and clip != pip and clip.data != pip.data, registrado + " es el pip marcador")


## Una fuente afuera, detrás de la chapa: cerrada llega más baja y más oscura que abierta.
func espacial():
	verificar(s.habitacion(Vector3(0, 1, 2)) == "shop", "habitación: shop")
	verificar(s.habitacion(Vector3(7.3, 1, 2.1)) == "deposito", "habitación: depósito")
	verificar(s.habitacion(Vector3(10.5, 1, -2.5)) == "bano", "habitación: baño")
	verificar(s.habitacion(Vector3(0, 1, -8)) == "afuera", "habitación: afuera")
	verificar(s._salida(Vector3(10.5, 0, -2.5)) == "bano", "el baño sale afuera por su puerta")
	verificar(s._salida(Vector3(7.3, 0, 2.1)) == "servicio", "el depósito sale por la chapa")
	await pararse(Vector3(7.28, .02, 2.12), -PI / 2)
	var fuente := Vector3(10.6, 1.3, 2.0)
	var oyente: Vector3 = s._oyente()
	verificar(s.habitacion(oyente) == "deposito", "quien escucha está en el depósito")
	var cerrada: float = s.oclusion(fuente, oyente)
	var f: AudioStreamPlayer3D = s.play_fx("portazo", fuente)
	var db_cerrada := f.volume_db
	var hz_cerrada := f.attenuation_filter_cutoff_hz
	f.stop()
	Escenas.abrir(j, "servicio")
	await cuadros(3)
	var abierta: float = s.oclusion(fuente, oyente)
	f = s.play_fx("portazo", fuente)
	verificar(cerrada > .8, "la chapa cerrada tapa (%.2f)" % cerrada)
	verificar(abierta < cerrada - .4, "la chapa abierta deja pasar (%.2f)" % abierta)
	verificar(db_cerrada < f.volume_db - 5.0, "más bajo con la chapa cerrada")
	verificar(hz_cerrada < f.attenuation_filter_cutoff_hz - 2000.0, "sin agudos con la chapa cerrada")
	f.stop()
	# Los golpes en la chapa nacen en la chapa: se oyen desde adentro aunque esté cerrada.
	j.edificio.puertas.servicio.hoja.position.x = 0
	j.edificio.puertas.servicio.abierta = false
	await cuadros(3)
	verificar(s.oclusion(h.CHAPA + Vector3.UP, oyente, true) < .5, "los golpes en la chapa no se tapan con ella")
	# Costo: una consulta (hasta cuatro rayos) y un cuadro entero del audio, para SONIDO-1.0.1.md.
	var t0 := Time.get_ticks_usec()
	for i in 200:
		s.oclusion(fuente, Vector3(0, 1.6, 2))
	var consulta := (Time.get_ticks_usec() - t0) / 200.0
	t0 = Time.get_ticks_usec()
	for i in 200:
		s._process(1.0 / 60.0)
	print(
		(
			"SONIDO | oclusión %.1f µs por consulta · _process %.1f µs por cuadro"
			% [consulta, (Time.get_ticks_usec() - t0) / 200.0]
		)
	)
	# La reverb sigue a quien escucha: del shop al depósito.
	await pararse(Vector3(0, .02, 2.0))
	correr(2.0)
	verificar(s.sala == "shop" and s.reverb_de("shop") > 0.0, "reverb del shop")
	var shop: float = s.reverb_de("shop")
	await pararse(Vector3(7.28, .02, 2.12))
	correr(.3)
	verificar(s.reverb_de("shop") < shop and s.reverb_de("deposito") > 0.0, "cruce suave de reverb")
	correr(2.0)
	verificar(s.sala == "deposito" and s.reverb_de("shop") == 0.0, "reverb del depósito")
	verificar(s.reverb_de("deposito") > shop, "el depósito retumba más que el shop")
	await pararse(Vector3(0, .02, -8.0))
	correr(2.0)
	verificar(s.sala == "afuera" and s.reverb_de("afuera") < shop, "afuera es seco")


func ultimo_paso() -> String:
	var lista: Array = s._pool.get("Pasos", [])
	return (lista[-1] as AudioStreamPlayer3D).stream.resource_path.get_file() if not lista.is_empty() else ""


func pisadas():
	var casos := {
		Vector3(0, 0, 2): ["baldosa", true],
		Vector3(6.6, 0, -6.5): ["chapa", false],
		Vector3(1.5, 0, -6.3): ["charco", false],
		Vector3(0, 0, -23): ["charco", false],
		Vector3(12, 0, -12): ["piedra", false],
		Vector3(30, 0, -28.6): ["ripio", false],
		Vector3(40, 0, -60): ["pasto", false],
		Vector3(-12.5, 0, 6.1): ["piedra", true],
	}
	for pos in casos:
		var esperada: String = casos[pos][0]
		verificar(s.superficie(pos, casos[pos][1]) == esperada, "superficie en %s: %s" % [pos, esperada])
		s.step(pos, casos[pos][1])
		verificar(esperada in ultimo_paso(), "pisada de %s, no %s" % [esperada, ultimo_paso()])
	# Forzar el reciclaje de las seis voces y una muestra que no termina.
	for i in 40:
		s.step(Vector3.ZERO, true)
	var propia: AudioStreamPlayer3D = s._pool.Pasos.back()
	propia.stream = s._clip("baldosa0", true)
	propia.play()
	s._revisar_pisadas(.41)
	s.pisada("hombre", Vector3.ZERO)
	var ajena: AudioStreamPlayer3D = s._pool.Pasos.back()
	s._revisar_pisadas(.30)
	verificar(not propia.playing and ajena.playing, "se corta sólo la pisada vencida")
	s._revisar_pisadas(.7)
	verificar(s._fin_pisada.is_empty(), "sin pasos pendientes al frenar")
	# La gente pisa sola: el hombre que rodea el edificio se oye desde adentro.
	await pararse(Vector3(0, .02, 2.0))
	j.gente.ubicar("hombre", Vector3(10.9, 0, -5.4), 0.0)
	s._huellas.clear()
	s._seguir_gente()
	var antes: int = s.pisadas_ajenas
	# La animación emite paso al apoyar el pie. Mover la raíz a mano sería un teletransporte.
	j.gente.andar("hombre", [Vector3(6.9, 0, -5.4)], 1.4)
	for i in 240:
		j.gente._process(1.0 / 60)
	verificar(s.pisadas_ajenas - antes >= 4, "pisadas del hombre (%d)" % (s.pisadas_ajenas - antes))
	j.gente.ocultar("hombre")


func trafico():
	verificar(s.espera_trafico(180.0) > s.espera_trafico(60.0) * 2.0, "a las 03:00 la ruta se vacía")
	h.minutos = 180.0
	var tipos := {}
	for i in 200:
		tipos[s._elegir_vehiculo()] = true
	verificar(not tipos.has("moto") and tipos.has("camion"), "de madrugada no pasan motos")
	h.minutos = 50.0
	tipos.clear()
	for i in 200:
		tipos[s._elegir_vehiculo()] = true
	verificar(tipos.size() == 3, "a la medianoche pasan camiones, autos y motos")
	s._truck.stop()
	s.pasar("auto")
	verificar(s._auto.playing and s._luces_auto.visible, "el auto pasa con sus luces")
	var x0: float = s._auto.global_position.x
	s._physics_process(.5)
	verificar(not is_equal_approx(s._auto.global_position.x, x0), "el auto avanza")
	s._auto.stop()
	s._luces_auto.visible = false
	s._traffic_wait = 1e9


func madrugada():
	h.activo = true
	h.etapa = "turno"
	# Nico corre: le falta el aire. Se queda quieto: se calma solo.
	var pantalla: String = j.ui.modo
	j.ui.modo = ""
	s.agitacion = 0.0
	j.nico.velocity = Vector3(3.6, 0, 0)
	var jadeo0: float = s._jadeo.volume_db
	for i in 80:
		s._respirar(.1)
	verificar(s.agitacion > .6, "correr agita (%.2f)" % s.agitacion)
	verificar(s._jadeo.volume_db > jadeo0 + 10.0, "se oye el jadeo")
	j.lectura = "af_viajes"
	for i in 40:
		s._respirar(.1)
	verificar(s.agitacion < .1 and s._jadeo.volume_db < -70., "leer al correr corta el jadeo")
	j.lectura = ""
	s.agitacion = 1.
	j.nico.velocity = Vector3.ZERO
	for i in 40:
		s._respirar(.1)
	verificar(s.agitacion < .1, "se calma solo (%.2f)" % s.agitacion)
	j.ui.modo = pantalla
	# En el refugio contiene la respiración.
	h.etapa = "refugio"
	for i in 100:
		s._respirar(.1)
	verificar(s.agitacion > .3, "en el refugio respira agitado")
	h.etapa = "turno"
	s.agitacion = 0.0
	# La hora vacía el ambiente: grillos que se callan, trasnoche en la radio, heladera con ciclos largos.
	s.lluvia_db = 0.0
	await pararse(Vector3(0, .02, -8.0))
	h.minutos = 50.0
	correr(3.0)
	var grillos: float = s._grillos.volume_db
	verificar(s.radio.trasnoche == 0.0, "a la medianoche Radio Ruta es la de siempre")
	h.minutos = 185.0
	correr(3.0)
	verificar(s._grillos.volume_db < grillos - 20.0, "a las 03:05 no hay grillos")
	verificar(s.radio.trasnoche == 1.0, "pasadas las dos es la trasnoche")
	s._cortar_heladera()
	var tarde: float = s._heladera_t
	h.minutos = 50.0
	s._arrancar_heladera()
	s._cortar_heladera()
	verificar(tarde > s._heladera_t * 1.3 or tarde > 35.0, "la heladera corta más rato de madrugada")
	s.escucha("turno")
	verificar(s.compresor.playing, "la heladera arranca con el turno")
	# Los huecos: los tubos dejan de zumbar un momento y vuelven.
	var tubos: float = s._tubos.volume_db
	verificar(s.hueco("tubos"), "hueco de los tubos")
	correr(1.0)
	verificar(s._tubos.volume_db < tubos - 30.0, "los tubos se callan")
	correr(3.0)
	verificar(is_equal_approx(s._tubos.volume_db, tubos), "los tubos vuelven")
	verificar(s.hueco("heladera") and not s.compresor.playing, "la heladera corta antes de tiempo")
	verificar(not s.hueco("radio") or s.radio.encendida, "la radio apagada no tiene hueco")
	# El Renault en ralentí mientras Mariana descansa.
	j.playa.estacionar("descanso")
	h.etapa = "descanso"
	verificar(s.sub_meta() > .5, "el Renault queda en marcha en el descanso")
	h.etapa = "visita"
	verificar(s.sub_meta() == 0.0, "sin ralentí fuera de los tiempos lentos")
	h.etapa = "turno"
	h.activo = false


func salida():
	s.salida("parlantes")
	var master := AudioServer.get_bus_index("Master")
	var comprime := false
	for i in AudioServer.get_bus_effect_count(master):
		if AudioServer.get_bus_effect(master, i) is AudioEffectCompressor:
			comprime = AudioServer.is_bus_effect_enabled(master, i)
	verificar(comprime and is_equal_approx(s._timbre.panning_strength, .5), "parlantes: menos paneo y compresor")
	s.salida("auriculares")
	comprime = false
	for i in AudioServer.get_bus_effect_count(master):
		if AudioServer.get_bus_effect(master, i) is AudioEffectCompressor:
			comprime = AudioServer.is_bus_effect_enabled(master, i)
	verificar(not comprime and is_equal_approx(s._timbre.panning_strength, 1.0), "auriculares: todo el rango")
