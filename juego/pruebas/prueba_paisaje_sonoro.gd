extends SceneTree
## Paisaje sonoro (campo_sonoro.gd): qué suena según la hora, el lugar, la lluvia y el tramo; que la mezcla no
## tape los diálogos ni sature; que los silencios de golpe callen todo, rematen con una sola cosa y vuelvan.
## También deja a Nico quieto y sin saber qué hacer durante minutos: el campo no se traba ni se repite.
## (prueba_ambiente.gd ya existía para el reloj y la bici; esta es la de la mezcla del ambiente.)
const Campo = preload("res://campo_sonoro.gd")
const Arnes = preload("res://pruebas/arnes.gd")
var fallos := 0
var j
var s
var c


func _initialize():
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://campo_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("probar")


func ver(ok: bool, motivo: String):
	if not ok:
		printerr("FALLÓ ", motivo)
		fallos += 1


## Nivel RMS en dBFS de un WAV del proyecto (se lee el archivo fuente, sin la compresión de la importación).
func rms_db(id: String) -> Array:
	var clip := AudioStreamWAV.load_from_file("res://sonidos/" + id + ".wav")
	if clip == null or clip.format != AudioStreamWAV.FORMAT_16_BITS:
		return [-120.0, -120.0]
	var datos := clip.data
	var suma := 0.0
	var pico := 0
	var n := datos.size() / 2
	for i in n:
		var v := datos.decode_s16(i * 2)
		suma += float(v) * v
		pico = maxi(pico, absi(v))
	return [linear_to_db(sqrt(suma / n) / 32768.0), linear_to_db(pico / 32768.0)]


func sumar_db(niveles: Array) -> float:
	var p := 0.0
	for n in niveles:
		p += db_to_linear(n) ** 2
	return linear_to_db(sqrt(p))


func mezcla():
	# Las letras de los diálogos suenan a -19 dB en el bus Voz.
	var voz := []
	for quien in ["nico", "mariana", "hombre", "ruben"]:
		for i in 3:
			voz.append(rms_db("voz_" + quien + str(i))[0] - 19.0)
	var voz_db := 0.0
	for v in voz:
		voz_db += v / voz.size()
	var niveles := {}
	for tipo in Campo.TIPOS:
		var t: Dictionary = Campo.TIPOS[tipo]
		for id in t.clips:
			ver(s.GAIN.has(id) and s.RADIOS.has(id), "registrado en audio.gd: " + id)
			ver(s.canal_de(id) == "Ambiente" or not id.begins_with("amb_"), "canal Ambiente: " + id)
			var medida := rms_db(id)
			ver(medida[0] > -40.0, "el WAV tiene señal: " + id)
			# Lo más cerca que nace: con la atenuación inversa, a la distancia del radio suena entero.
			var cerca: float = t.get("lejos", Vector2(0, 0)).x
			var radio: float = s.RADIOS.get(id, 4.0)
			var atenua := linear_to_db(minf(1.0, radio / cerca)) if cerca > 0.0 else 0.0
			var nivel: float = medida[0] + s.GAIN[id] + atenua
			niveles[id] = nivel
			ver(nivel <= -27.0, "%s no se impone: %.1f dB" % [id, nivel])
			ver(medida[1] + s.GAIN[id] <= -8.0, "%s deja margen de pico" % id)
			ver(
				nivel - Campo.DUCK_DB <= voz_db - 6.0,
				"%s bajo el diálogo: %.1f contra %.1f" % [id, nivel - Campo.DUCK_DB, voz_db]
			)
	for id in ["amb_respiracion", "amb_murmullo", "amb_jadeo"]:
		ver(niveles[id] <= -40.0 and niveles[id] >= -62.0, "%s casi inaudible: %.1f" % [id, niveles[id]])
	# El aullido se tiene que oír, pero lejos: nunca más fuerte que un perro del pueblo.
	for id in ["amb_aullido", "amb_aullido1"]:
		ver(niveles[id] >= -52.0 and niveles[id] <= -36.0, "%s se oye, lejos: %.1f" % [id, niveles[id]])
	# El rótulo no decide por el jugador si es un lobo o un perro.
	var rotulo: String = j.hud.texto_sonido("aullido").to_lower()
	ver(rotulo != "" and not "lobo" in rotulo and not "perro" in rotulo, "el aullido queda en duda: " + rotulo)
	# Lo peor que puede juntarse: las tres voces más fuertes del campo, los grillos, las chicharras y la lluvia.
	var fuertes: Array = niveles.values()
	fuertes.sort()
	fuertes.reverse()
	var juntos: Array = fuertes.slice(0, Campo.VOCES)
	juntos.append(rms_db("grillos")[0] + s.GAIN.grillos)
	juntos.append(rms_db("campo_chicharras")[0] + s.GAIN.campo_chicharras)
	juntos.append(rms_db("lluvia")[0] - 18.0)
	var total := sumar_db(juntos)
	ver(total <= -18.0, "la suma del ambiente no satura: %.1f dB" % total)
	print("CAMPO | voz %.1f dB · ambiente junto %.1f dB" % [voz_db, total])


func correr(segundos: float, paso := .25):
	var maximo := 0
	for i in int(segundos / paso):
		c.avanzar(s, j, paso)
		maximo = maxi(maximo, c.sonando())
	return maximo


## Lo que sonó desde que `c.cuenta` valía `desde`.
func desde_cuenta(desde: int) -> Array:
	return c.sonados.slice(c.sonados.size() - (c.cuenta - desde)) if c.cuenta > desde else []


func tipos_desde(desde: int) -> Array:
	var tipos := []
	for x in desde_cuenta(desde):
		tipos.append(x[0])
	return tipos


## Nico queda parado donde se lo deja, sin tocar nada, mirando a un lado.
func plantar(p: Vector3, hora: String):
	j.historia.fijar_hora(hora)
	j.nico.position = p
	j.nico.velocity = Vector3.ZERO
	j.sonido.set_inside(j.interior(p))
	await physics_frame


func franjas():
	ver(Campo.franja(637.) == "manana" and Campo.franja(980.) == "tarde", "franjas de día")
	ver(Campo.franja(1300.) == "noche" and Campo.franja(30.) == "noche", "la noche cruza las doce")
	ver(Campo.franja(192.) == "madrugada" and Campo.franja(374.) == "manana", "madrugada y amanecer")
	ver(Campo.lugar(Vector3(67, 0, 70)) == "pueblo" and Campo.lugar(Vector3.ZERO) == "estacion", "lugares")
	ver(Campo.lugar(Vector3(120, 0, 20)) == "campo", "campo abierto")
	# Mañana en la plaza: pájaros y chicos, nada de la noche.
	c.forzar("calmo")
	s.lluvia_db = -80.0
	s.viento = 0.0
	await plantar(Vector3(67, 0, 74), "10:40")
	var desde: int = c.cuenta
	var maximo: int = correr(600.)
	var dia := tipos_desde(desde)
	ver(dia.size() >= 30, "la mañana suena seguido: %d" % dia.size())
	ver("pajaros" in dia and ("chicos" in dia or "radio" in dia), "pájaros y pueblo de día")
	for noche in Campo.TIPOS:
		if Campo.TIPOS[noche].franjas.has("manana") or noche in ["campana", "campana_suelta"]:
			continue
		ver(not noche in dia, "de día no suena " + noche)
	ver(maximo <= Campo.VOCES, "tope de voces: %d" % maximo)
	var seguidos := 0
	for i in range(1, dia.size()):
		seguidos += int(dia[i] == dia[i - 1] and dia[i] != "campana")
	ver(seguidos == 0, "no repite el mismo sonido seguido")
	# Lluvia fuerte: los animales se guardan.
	s.lluvia_db = 4.0
	desde = c.cuenta
	correr(300.)
	var mojado := tipos_desde(desde)
	ver(
		not "pajaros" in mojado and not "cotorras" in mojado and not "chicos" in mojado,
		"la lluvia calla a los animales"
	)
	s.lluvia_db = -80.0
	# Noche en la estación, afuera: lechuzas, hojas, perros, nada de pájaros ni chicos.
	await plantar(Vector3(4, 0, -10), "22:40")
	desde = c.cuenta
	correr(600.)
	var noche := tipos_desde(desde)
	ver(noche.size() >= 20, "la noche también suena: %d" % noche.size())
	ver(not "pajaros" in noche and not "chicos" in noche and not "radio" in noche, "de noche no hay pájaros ni chicos")
	ver("lechuza" in noche or "nacurutu" in noche, "lechuzas de noche")
	for raro in ["respiracion", "murmullo", "silbido", "pasos", "jadeo"]:
		ver(not raro in noche, "la noche calma no inquieta: " + raro)
	# Madrugada tensa afuera: más vacía, y a veces algo que respira o murmura detrás.
	c.forzar("tenso")
	await plantar(Vector3(4, 0, -10), "03:05")
	desde = c.cuenta
	correr(1800.)
	var tensa := tipos_desde(desde)
	ver(tensa.size() < noche.size() * 3 * .8, "la madrugada tensa es más vacía: %d" % tensa.size())
	ver("respiracion" in tensa or "murmullo" in tensa or "jadeo" in tensa, "algo respira o murmura en la madrugada")
	# El aullido no sale solo: lo decide desvio_espontaneos.gd, dos por noche como mucho (prueba_espontaneos).
	ver(not "aullido" in noche + tensa, "el aullido no se vuelve costumbre: %d" % (noche + tensa).count("aullido"))
	var cam: Camera3D = j.nico.cam
	var atras := 0
	var frente := 0
	for f in c._voces:
		var id := str(f.stream.resource_path) if f.stream else ""
		if id.contains("amb_respiracion") or id.contains("amb_murmullo") or id.contains("amb_jadeo"):
			var hacia: Vector3 = f.global_position - cam.global_position
			if hacia.dot(-cam.global_basis.z) < 0.0:
				atras += 1
			else:
				frente += 1
	ver(frente == 0, "lo que respira nace a espaldas")
	# Adentro no respira nada ni se quiebran ramas.
	await plantar(Vector3(0, 0, 1), "03:05")
	desde = c.cuenta
	correr(1200.)
	var adentro := tipos_desde(desde)
	for t in ["respiracion", "murmullo", "rama", "hojas", "pasos", "jadeo"]:
		ver(not t in adentro, "adentro no suena " + t)
	c.forzar("")


func dialogo():
	c.forzar("calmo")
	await plantar(Vector3(67, 0, 74), "16:30")
	correr(40.)
	var f: AudioStreamPlayer3D = c.sonar("radio")
	ver(f != null and f.playing, "sonar() a mano")
	var antes: float = f.volume_db
	j.ui.modo = "dialogo"
	var desde: int = c.cuenta
	correr(90.)
	ver(c.cuenta == desde, "durante un diálogo no empieza nada")
	ver(absf(f.volume_db - (antes - Campo.DUCK_DB)) < .1, "lo que suena baja bajo el diálogo")
	j.ui.modo = ""
	correr(1.)
	ver(f.volume_db > antes - 1.0, "vuelve al terminar el diálogo")
	j.lectura = "diario"
	desde = c.cuenta
	correr(60.)
	ver(c.cuenta == desde, "con un papel abierto tampoco")
	j.lectura = ""
	c.forzar("")


func silencio():
	c.forzar("inquieto")
	s.lluvia_db = -80.0
	await plantar(Vector3(4, 0, -10), "22:50")
	for i in 40:
		s._process(.1)
	var grillos: float = s._grillos.volume_db
	ver(grillos > -45.0, "hay grillos antes del silencio: %.1f" % grillos)
	correr(30.)
	var avisos := [0]
	c.silencio_termino.connect(func(): avisos[0] += 1)
	var desde: int = c.cuenta
	ver(c.silencio(8.0, "ripio"), "empieza el silencio")
	ver(not c.silencio(4.0), "un segundo silencio no repite el remate")
	s._process(.05)
	ver(s._grillos.volume_db < grillos - 30.0, "los grillos se callan de golpe")
	ver(c.sonando() == 0 and c.callado(), "el campo se corta")
	ver(s._traffic_wait >= 8.0, "la ruta no manda autos")
	correr(Campo.REMATE + .3)
	var tras: Array = desde_cuenta(desde)
	ver(
		tras.size() == 1 and tras[0][0] == "remate" and str(tras[0][1]).begins_with("paso_ripio"),
		"una pisada en el ripio"
	)
	var pisada: AudioStreamPlayer3D = null
	for v in c._voces:
		if v.stream and str(v.stream.resource_path).contains("paso_ripio"):
			pisada = v
	var cam: Camera3D = j.nico.cam
	if pisada:
		var d: float = pisada.global_position.distance_to(cam.global_position)
		ver(
			d > 8.0 and d < 13.0 and (pisada.global_position - cam.global_position).dot(-cam.global_basis.z) < 0.0,
			"la pisada viene de atrás"
		)
	correr(5.)
	ver(c.cuenta == desde + 1, "después de la pisada, nada")
	correr(Campo.VUELTA + 2.0)
	ver(not c.callado() and c.calma == 1.0 and avisos[0] == 1, "el campo vuelve solo")
	for i in 20:
		s._process(.1)
	ver(s._grillos.volume_db > grillos - 3.0, "vuelven los grillos")
	correr(120.)
	ver(c.cuenta > desde + 3, "y el campo sigue sonando")
	# Sin remate: silencio y nada.
	desde = c.cuenta
	c.silencio(5.0, "")
	correr(5.5)
	ver(c.cuenta == desde, "silencio sin remate")
	correr(Campo.VUELTA + 1.0)
	ver(not c.callado(), "y también vuelve")
	# El remate en un punto dado: una rama.
	desde = c.cuenta
	c.silencio(4.0, "rama", Vector3(10, .3, -14))
	correr(Campo.REMATE + .3)
	var rama: Array = desde_cuenta(desde)
	ver(rama.size() == 1 and rama[0][1] == "amb_rama", "remate con una rama")
	correr(10.)
	# Quien llama silencios sin medida (otro sistema, en loop) no deja el campo mudo para siempre ni apila remates.
	desde = c.cuenta
	for i in 30:
		c.silencio(3.0, "ripio")
		correr(2.0)
	var apilados: int = tipos_desde(desde).count("remate")
	ver(apilados <= 1, "los silencios seguidos no apilan pisadas: %d" % apilados)
	correr(3.5 + Campo.VUELTA + 1.0)
	ver(not c.callado() and c.calma == 1.0, "después del loop el campo vuelve")
	c.forzar("")


func campana():
	await plantar(Vector3(67, 0, 74), "11:58")
	c.avanzar(s, j, .2)
	var desde: int = c.cuenta
	j.historia.minutos = 719.6
	c.avanzar(s, j, .2)
	j.historia.minutos = 720.3
	c.avanzar(s, j, .2)
	j.historia.minutos = 721.0
	c.avanzar(s, j, .2)
	var campanadas := tipos_desde(desde).count("campana")
	ver(campanadas == 1, "la capilla toca una vez al mediodía: %d" % campanadas)
	# Un salto de tramo no hace sonar la campana.
	j.historia.minutos = 1100.0
	c.avanzar(s, j, .2)
	j.historia.minutos = 1200.0
	c.avanzar(s, j, .2)
	ver(tipos_desde(desde).count("campana") == 1, "el corte de tramo no toca")


func integrado():
	# Por audio.gd, como en el juego: Nico quieto en el playón a la tarde, sin saber qué hacer.
	await plantar(Vector3(3, 0, -9), "16:40")
	var desde: int = c.cuenta
	for i in 1200:
		s._process(.25)
	ver(c.cuenta - desde >= 15, "el campo corre dentro de audio.gd: %d" % (c.cuenta - desde))
	ver(c.sonando() <= Campo.VOCES, "sin voces de más")


func probar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	j = current_scene
	while j.carga:
		await process_frame
	await physics_frame
	j.prueba = true
	j.poner_pausa(false)
	j.ui.instantaneo = true
	var d = j.desvio
	await Arnes.campana(j)
	Arnes.momento(j, "dia")
	j.ui.limpiar()
	j.hud.aviso("")
	j.ui.modo = ""
	s = j.sonido
	c = s.campo
	mezcla()
	await franjas()
	await dialogo()
	await silencio()
	await campana()
	await integrado()
	d.detener()
	await j.apagar_audio_de_prueba()
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(get_meta(k)))
	print("CAMPO | fallos ", fallos)
	quit(int(fallos > 0))
