extends "res://pruebas/arnes.gd"
## El arroyo de la 4.1 (arroyo.gd). Lo que tiene que cumplir:
## el agua va por la traza de relieve.gd, con su sombreador, sin una luz ni una sombra nueva, y no entra a
## la zona del paredón; pisarla frena y suena a charco, y sobre las piedras de un vado no; la barranca se
## baja y no se sube; el agua se oye antes de verla y más fuerte cuanto más cerca, y en el fondo de la
## persecución (el sendero, el claro, el tajamar) y en la estación no se oye nada; de noche canta el coro
## de la orilla, se calla el que tiene a Nico encima y vuelve cuando se queda quieto; todo calla con el
## silencio del campo; y con lluvia el arroyo crece, se ensancha y suena más.
const Relieve = preload("res://relieve.gd")
const Arroyo = preload("res://arroyo.gd")
const Tajamar = preload("res://tajamar.gd")
const Fondo = preload("res://fondo.gd")
const Laguna = preload("res://laguna.gd")
const CAMINA := 2.04
const CORRE := 3.65
const SONIDOS := ["amb_arroyo_corre", "amb_arroyo_salto", "amb_rana0", "amb_rana1", "amb_rana2", "amb_grillo_arroyo"]
var r
var a


func pararse(p: Vector2, alto := INF):
	var y: float = (r.suelo(p.x, p.y) if Relieve.a_lo_llano(p.x, p.y) > 0.0 else 0.0) + .05
	j.nico.position = Vector3(p.x, y if alto == INF else alto, p.y)
	j.nico.velocity = Vector3.ZERO
	j.cercania.barrer()
	await physics_frame
	await physics_frame


## Nico avanza hacia `meta` con su propio motor. Devuelve si llegó, los segundos y los metros que hizo.
func andar(meta: Vector2, velocidad := CAMINA, tope := 12.0) -> Dictionary:
	var n = j.nico
	var paso := 1.0 / Engine.physics_ticks_per_second
	var hecho := {"llego": false, "s": 0.0, "m": 0.0}
	for i in int(tope / paso):
		var falta := Vector2(meta.x - n.position.x, meta.y - n.position.z)
		if falta.length() < .25:
			hecho.llego = true
			break
		n.rotation.y = atan2(-falta.x, -falta.y)
		var antes: Vector3 = n.position
		n._desplazar(paso, Vector3(0, 0, -1), velocidad)
		await physics_frame
		hecho.s += paso
		hecho.m += Vector2(n.position.x - antes.x, n.position.z - antes.z).length()
	return hecho


## Deja pasar `segundos` del arroyo (y del campo sonoro) con Nico donde está.
func escuchar(segundos: float, paso := .1):
	for i in ceili(segundos / paso):
		j.sonido.campo.avanzar(j.sonido, j, paso)
		a.avanzar(paso)


## Lo que se oye del agua parado en `p`: [la corriente, los saltos], de 0 a 1.
func oir(p: Vector2) -> Vector2:
	await pararse(p)
	escuchar(.3)
	return Vector2(a.oido.corre, a.oido.salto)


func sonando() -> int:
	var n := 0
	for f in a._corre + a._salto + a._voces:
		if f.playing:
			n += 1
	return n


func probar():
	await escena()
	await campana(j)
	r = j.afueras.relieve
	if not Relieve.activo:
		ver(r == null, "sin relieve no hay arroyo")
		ver(not Arroyo.en_agua(Vector3(-90.2, 0, -4.2)), "ni agua que pisar")
		ver(j.sonido.superficie(Vector3(-90.2, 0, -4.2), false) == "pasto", "ni charco bajo los pies")
		d.detener()
		await j.apagar_audio_de_prueba()
		borrar_temporales()
		print("ARROYO | apagado | errores=", fallos)
		quit(1 if fallos else 0)
		return
	a = r.arroyo
	ver(a != null, "el arroyo está armado")
	if a == null:
		quit(1)
		return
	a.set_process(false)
	var cuenta: Dictionary = a.cuenta()
	print("  ", cuenta)

	# 1. El armado: cuatro cintas con el sombreador propio, el lecho y la ribera. Ni luces ni sombras.
	var mallas := 0
	var triangulos := 0
	for raiz in [r, j.cercania.sectores.bajo.raiz, j.cercania.sectores.arroyo_enfrente.raiz]:
		for n in raiz.find_children("*", "", true, false):
			if n is MeshInstance3D and (n.name.begins_with("agua_") or n.name in ["arroyo_lecho", "ribera_enfrente"]):
				mallas += 1
				triangulos += n.mesh.get_faces().size() / 3
				ver(n.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "%s no proyecta sombra" % n.name)
	ver(mallas == 6, "seis mallas: cuatro cintas de agua, el lecho del bajo y la ribera de enfrente (%d)" % mallas)
	ver(triangulos < 45000, "%d triángulos" % triangulos)
	print("  mallas del arroyo: %d · triángulos: %d" % [mallas, triangulos])
	ver(a.find_children("*", "Light3D", true, false).is_empty(), "ninguna luz nueva")
	for nombre in ["agua_quebrada", "agua_enfrente", "agua_bajo", "agua_monte"]:
		ver(a.aguas.has(nombre), "la cinta " + nombre)
		if a.aguas.has(nombre):
			ver(a.aguas[nombre].material_override == a.material, nombre + " lleva el material del arroyo")
	ver(a.material.shader == Arroyo.sombreador(), "con su sombreador")
	ver(a.material.shader != Laguna.sombreador_agua(), "que no es el de la laguna")
	ver(a.material in j.g._vivos, "anotado para el precalentado de la carga")
	ver(
		cuenta.rocas >= 30 and cuenta.en_el_agua >= 10,
		"piedras grandes: %d, %d en el agua" % [cuenta.rocas, cuenta.en_el_agua]
	)
	ver(cuenta.rodados >= 400, "canto rodado: %d" % cuenta.rodados)
	ver(cuenta.pasos == 10, "diez piedras para cruzar los dos vados (%d)" % cuenta.pasos)
	ver(cuenta.barranca > 6.0 and a.barrancas.size() >= 1, "barranca: %.1f m" % cuenta.barranca)

	# 2. El agua va por la traza: nada debajo de la ruta, nada fuera de su tramo, y la cinta del monte llega
	# a la punta oeste del tajamar sin acercarse al paredón ni a la zona de la captura.
	var bajo_la_ruta := 0
	var lejos_del_eje := 0.0
	for nombre in a.aguas:
		var n: MeshInstance3D = a.aguas[nombre]
		var arr: Array = n.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var colores: PackedColorArray = arr[Mesh.ARRAY_COLOR]
		for i in vertices.size():
			var p: Vector3 = n.to_global(vertices[i])
			if p.z > -29.0 and p.z < -17.4:
				bajo_la_ruta += 1
			# Donde el agua se ve (el color lleva cuánto), está en el cauce: donde se la pisa, o a un paso.
			if nombre != "agua_monte" and colores[i].a > .5:
				lejos_del_eje = maxf(lejos_del_eje, Relieve.a_cauce(p.x, p.z) - Relieve.medio_cauce(p.z))
	ver(bajo_la_ruta == 0, "debajo de la ruta no hay agua a la vista (%d vértices)" % bajo_la_ruta)
	ver(lejos_del_eje < .45, "el agua que se ve es la que se pisa (se sale %.2f m)" % lejos_del_eje)
	var monte: AABB = a.aguas.agua_monte.global_transform * a.aguas.agua_monte.get_aabb()
	ver(
		monte.end.x < -69.0 and monte.end.z < 49.5,
		"la cinta del monte termina en la punta oeste del tajamar: " + str(monte)
	)
	ver(monte.end.x < Tajamar.CAPTURA.position.x - 15.0, "a más de quince metros de la zona de la captura")
	ver(monte.end.x < Tajamar.PARED_X - 20.0, "y a más de veinte del paredón")
	var cerca_del_fondo := INF
	for zona: Rect2 in Fondo.ZONAS:
		for v in a.aguas.agua_monte.mesh.get_faces():
			var p: Vector3 = a.aguas.agua_monte.to_global(v)
			var dx := maxf(maxf(zona.position.x - p.x, p.x - zona.end.x), 0.0)
			var dz := maxf(maxf(zona.position.y - p.z, p.z - zona.end.y), 0.0)
			# Lo hondo del tajamar no se camina (tiene paredes): la boca del arroyo da ahí.
			if not Tajamar.HONDO.grow(3.0).has_point(Vector2(p.x, p.z)):
				cerca_del_fondo = minf(cerca_del_fondo, sqrt(dx * dx + dz * dz))
	print("  el agua queda a %.1f m de lo que se camina del fondo" % cerca_del_fondo)
	ver(cerca_del_fondo > 4.0, "el agua no toca lo que se camina del fondo (%.1f m)" % cerca_del_fondo)
	# Las piedras no tapan ninguna visual ni quedan sobre una huella.
	for roca in a.rocas:
		var c: Vector3 = roca[0]
		var tam: Vector3 = roca[1]
		ver(c.y + tam.y * .5 < Relieve.techo(c.x, c.z, tam.x * .5) - .2, "la piedra de %s no corta una visual" % c)
		if tam.x >= .7:
			for paseo in [Relieve.AL_RINCON, Relieve.A_LA_PLAYITA, Relieve.ORILLA, Relieve.ENFRENTE]:
				ver(Relieve.a_linea(c.x, c.z, paseo) > tam.x * .5 + .35, "la piedra de %s deja pasar la huella" % c)

	# 3. Pisar el agua: frena y suena a charco. Sobre las piedras de un vado, no. Debajo de la ruta, tampoco.
	var olla := Vector3(-90.2, 0, -4.2)
	var vado: Vector2 = Arroyo.VADOS[0][0]
	var rumbo: Vector2 = Arroyo.VADOS[0][1]
	var al_costado := Vector3(vado.x + rumbo.orthogonal().x * 1.1, 0, vado.y + rumbo.orthogonal().y * 1.1)
	var enfrente: Vector2 = a._en_z("enfrente", -50.0).p
	var corre := Vector3(-CORRE, -1.4, 0)
	ver(Arroyo.en_agua(olla) and Arroyo.frenar(olla, corre).length() < 2.0, "en la olla hay agua y frena")
	ver(Arroyo.en_agua(al_costado), "en el vado, al costado de las piedras, hay agua")
	ver(Arroyo.en_agua(Vector3(enfrente.x, 0, enfrente.y)), "y en el arroyo de enfrente")
	ver(
		not Arroyo.en_agua(Vector3(-84, 0, -23)) and Arroyo.frenar(Vector3(-84, 0, -23), corre) == corre,
		"sobre la ruta no"
	)
	ver(not Arroyo.en_agua(Vector3(-81.5, 0, -.5)), "en la vega no")
	ver(not Arroyo.en_agua(Vector3(-58, 0, 50)), "y el tajamar no es del arroyo")
	for paso in Arroyo.pasos():
		var p := Vector3(paso.x, 0, paso.y)
		ver(Arroyo.sobre_paso(p) and not Arroyo.en_agua(p), "sobre la piedra de %s no se pisa el agua" % paso)
		ver(Arroyo.frenar(p, corre) == corre, "ni frena")
	ver(j.sonido.superficie(olla, false) == "charco", "el agua suena a charco")
	ver(j.sonido.superficie(Vector3(vado.x, 0, vado.y), false) == "piedra", "la piedra del vado, a piedra")
	ver(j.sonido.superficie(Vector3(-81.5, 0, -.5), false) == "pasto", "y la vega, a pasto")
	# Caminando: por el agua, despacio y chapoteando; por las piedras, al paso de siempre.
	var arriba: Vector2 = a._en_z("bajo", -8.2).p
	var abajo: Vector2 = a._en_z("bajo", -5.6).p
	await pararse(arriba)
	var antes: int = a.chapoteos
	var por_el_agua: Dictionary = await andar(abajo)
	ver(por_el_agua.llego, "se vadea")
	var rapidez: float = por_el_agua.m / maxf(por_el_agua.s, .01)
	ver(rapidez < Arroyo.PASO_AGUA + .1, "por el agua se anda a %.2f m/s" % rapidez)
	ver(a.chapoteos > antes, "y cada paso chapotea (%d)" % (a.chapoteos - antes))
	var orilla_este := vado - rumbo * 1.6
	var orilla_oeste := vado + rumbo * 1.6
	await pararse(orilla_este)
	antes = a.chapoteos
	var por_las_piedras: Dictionary = await andar(orilla_oeste)
	rapidez = por_las_piedras.m / maxf(por_las_piedras.s, .01)
	ver(por_las_piedras.llego and rapidez > 1.7, "por las piedras se cruza al paso: %.2f m/s" % rapidez)
	ver(a.chapoteos == antes, "sin mojarse")

	# 4. La barranca: desde la terraza se baja; desde el lecho no se sube.
	for corte in a.barrancas:
		var labio: Vector3 = corte[0]
		var techo: Vector3 = corte[1]
		var pie: Vector3 = corte[2]
		var afuera := Vector2(labio.x - techo.x, labio.z - techo.z).normalized()
		var abajo_q := Vector2(pie.x, pie.z) + afuera * 1.0
		var arriba_q := Vector2(techo.x, techo.z) - afuera * .6
		ver(labio.y - pie.y > .4, "la barranca de %s mide %.2f m" % [Vector2(labio.x, labio.z), labio.y - pie.y])
		await pararse(abajo_q)
		var sube: Dictionary = await andar(arriba_q, CORRE, 4.0)
		ver(
			not sube.llego and j.nico.position.y < labio.y - .25,
			"desde el lecho no se sube: quedó en %s" % j.nico.position
		)
		await pararse(arriba_q)
		var baja: Dictionary = await andar(abajo_q, CAMINA, 6.0)
		ver(baja.llego and j.nico.position.y < labio.y - .25, "desde la terraza se baja: quedó en %s" % j.nico.position)

	# 5. El sonido: registrado, y con el volumen que da la distancia.
	for id in SONIDOS:
		ver(j.sonido.GAIN.has(id) and j.sonido.RADIOS.has(id), id + " está en GAIN y en RADIOS")
		ver(not id in j.sonido.marcadores and j.sonido._clip(id) != null, id + " tiene su WAV")
		ver(j.sonido.canal_de(id) == "Ambiente", id + " va por el canal de Ambiente")
	for f in a._corre + a._salto + a._voces:
		ver(f.bus == "Ambiente", "ninguna fuente del arroyo va por el bus de la música")
	# Los WAV: con señal, distintos del pip marcador y sobrios (ni el pico ni el nivel se imponen, crecido tampoco).
	var pip: PackedByteArray = AudioStreamWAV.load_from_file("res://sonidos/marcador.wav").data
	for id in SONIDOS:
		var clip := AudioStreamWAV.load_from_file("res://sonidos/" + id + ".wav")
		ver(clip != null and clip.format == AudioStreamWAV.FORMAT_16_BITS, "se puede medir " + id)
		if clip == null:
			continue
		var suma := 0.0
		var pico := 0
		var n := clip.data.size() / 2
		for i in n:
			var v := clip.data.decode_s16(i * 2)
			suma += float(v) * v
			pico = maxi(pico, absi(v))
		var rms := linear_to_db(sqrt(suma / maxi(1, n)) / 32768.0)
		var db: float = j.sonido.GAIN[id] + (4.1 if id.begins_with("amb_arroyo") else 0.0)
		ver(rms > -40.0 and clip.data != pip, "%s tiene señal (%.1f dB) y no es el pip" % [id, rms])
		ver(linear_to_db(pico / 32768.0) + db <= -8.0, "%s deja margen de pico" % id)
		ver(rms + db <= -18.0, "%s no se impone (%.1f dB)" % [id, rms + db])
		print("  SONIDO | %s | %.2f s | %.1f dB | rms %.1f" % [id, n / 22050.0, j.sonido.GAIN[id], rms])
	ver(
		Arroyo.nivel(Arroyo.OIR + 1.0) == 0.0 and Arroyo.nivel(1.0) == 1.0,
		"nada a más de OIR metros y entero en la orilla"
	)
	# Lejos no suena: la caja, los surtidores y el borde del playón.
	for lejos in [Vector2(-.2, 3.7), Vector2(2, -14), Vector2(-16, -1)]:
		var oido: Vector2 = await oir(lejos)
		ver(oido == Vector2.ZERO and sonando() == 0, "desde %s no se oye el arroyo" % lejos)
	# Subiendo al mirador y bajando a la vega, cada vez más fuerte.
	var camino := [
		Vector2(-48.5, -.6),
		Vector2(-57, .2),
		Vector2(Relieve.MIRADOR.x, Relieve.MIRADOR.y),
		Vector2(-75.6, -4.0),
		Vector2(-81.5, -.5),
		Vector2(-85.2, -4.4),
		al_costado_2d(al_costado)
	]
	var anterior := -1.0
	var niveles := []
	for punto in camino:
		var oido: Vector2 = await oir(punto)
		niveles.append("%.2f" % oido.x)
		ver(oido.x >= anterior, "en %s se oye más que antes (%.3f contra %.3f)" % [punto, oido.x, anterior])
		anterior = oido.x
	print("  la corriente, de la silleta al vado: ", niveles)
	ver(anterior > .95, "con los pies en el agua suena entera (%.2f)" % anterior)
	ver(
		a._corre[0].playing and a._corre[0].volume_db > j.sonido.GAIN.amb_arroyo_corre - 1.0,
		"y la fuente suena a su nivel"
	)
	ver(a._corre[0].global_position.distance_to(j.nico.global_position) < 3.0, "pegada a quien escucha")
	ver(a.oido.salto > .5, "el salto del vado se oye de cerca (%.2f)" % a.oido.salto)
	# Se oye antes de verla: subiendo, el agua que suena (el tramo más cercano) todavía está detrás del lomo.
	var a_ciegas := 0.0
	for i in Relieve.SUBIDA.size():
		var nodo: Vector3 = Relieve.SUBIDA[i]
		var ojo := Vector3(nodo.x, Relieve.altura(nodo.x, nodo.y) + 1.6, nodo.y)
		var agua: Vector3 = a.cerca_de("bajo", ojo)
		if Relieve.despeje(ojo, agua, 160) < 0.0:
			var oido: Vector2 = await oir(Vector2(nodo.x, nodo.y))
			a_ciegas = maxf(a_ciegas, oido.x)
	ver(a_ciegas > .08, "se oye antes de verla: %.2f con el agua detrás del lomo" % a_ciegas)
	# En el fondo de la persecución no suena nada: el sendero, el claro, el tajamar y la boca del arroyo.
	for fondo in [
		Vector2(-8, 26), Vector2(-6, 44), Vector2(-47, 52), Vector2(-66, 38), Vector2(-58, 60.5), Vector2(-30, 18)
	]:
		await pararse(fondo, .05)
		escuchar(.4)
		ver(
			a.oido.corre == 0.0 and a.oido.salto == 0.0 and sonando() == 0,
			"en el fondo (%s) no se oye el arroyo" % fondo
		)
		ver(a.oido.cantan == 0, "ni canta nada")
	# Mientras alguien habla, baja.
	await pararse(Vector2(-81.5, -.5))
	escuchar(.3)
	var normal: float = a.oido.corre
	a._habla = 1.0
	ver(is_equal_approx(a.permiso(j.sonido._oyente()), Arroyo.BAJA_HABLANDO), "hablando, el agua baja")
	a._habla = 0.0

	# 6. De tarde no canta nadie. De noche, sí; el que tiene a Nico encima se calla y vuelve si se queda quieto.
	a.cantos = 0
	escuchar(25.0)
	ver(a.cantos == 0, "de tarde el coro no canta (%d)" % a.cantos)
	momento(j, "madrugada")
	tiempo(4.0)
	j.clima.intensidad = 0.0
	j.clima.meta = 0.0
	var noche: float = j.afueras.caserio._noche()
	ver(noche > .8, "es de noche (%.2f)" % noche)
	await pararse(Vector2(-81.5, -.5))
	a.cantos = 0
	escuchar(40.0)
	ver(a.cantos >= 4, "de noche canta el coro: %d cantos en cuarenta segundos" % a.cantos)
	ver(a.oido.cantan >= 4 and a.oido.callados == 0, "con Nico quieto en la vega cantan todos (%d)" % a.oido.cantan)
	# Camina hasta la orilla donde canta uno: ése se calla; los de más lejos siguen.
	var lugar: Dictionary = a._coro[5]
	var destino := Vector2(lugar.p.x, lugar.p.z)
	var desde := destino + Vector2(3.0, 5.0)
	for i in 20:
		var q := desde.lerp(destino + Vector2(.8, .8), i / 19.0)
		j.nico.position = Vector3(q.x, r.suelo(q.x, q.y) + .05, q.y)
		j.nico.force_update_transform()
		a.avanzar(.2)
	ver(lugar.susto > 0.0, "el que tiene a Nico encima se calla")
	ver(lugar.voz == null or not lugar.voz.playing or lugar.voz.get_meta("lugar") != lugar.p, "y corta lo que cantaba")
	ver(a.oido.cantan >= 2, "los de más lejos siguen (%d)" % a.oido.cantan)
	# Se queda quieto, a unos pasos: a los trece segundos, como mucho, vuelve.
	j.nico.position += Vector3(3.2, 0, 0)
	j.nico.force_update_transform()
	escuchar(Arroyo.VUELVE.y + 1.0)
	ver(lugar.susto <= 0.0, "quieto, vuelve a cantar")
	# El silencio del campo: el coro corta de golpe y el agua queda en un resto.
	await pararse(Vector2(-81.5, -.5))
	escuchar(2.0)
	var con_agua: float = a.oido.corre
	a.cantos = 0
	ver(j.sonido.campo.silencio(8.0, ""), "el campo hace silencio")
	a.avanzar(.1)
	var voces_sonando := 0
	for f in a._voces:
		if f.playing:
			voces_sonando += 1
	ver(voces_sonando == 0 and a.oido.cantan == 0, "con el silencio del campo el coro corta")
	ver(
		a.oido.corre < con_agua * (Arroyo.RESTO_SILENCIO + .05),
		"y el agua baja a un resto (%.3f de %.3f)" % [a.oido.corre, con_agua]
	)
	escuchar(6.0)
	ver(a.cantos == 0, "mientras dura, nadie canta")
	escuchar(14.0)
	ver(
		not j.sonido.campo.callado() and a.oido.corre > con_agua * .9,
		"cuando el campo vuelve, vuelve el agua (%.3f)" % a.oido.corre
	)

	# La veda de la música (una aparición de la culpa) vale también para el arroyo: lo que hay es silencio.
	a.cantos = 0
	j.musica.vedar(true)
	escuchar(6.0)
	ver(a.cantos == 0 and a.oido.cantan == 0, "con la veda de la música el coro no canta")
	ver(a.oido.corre < con_agua * (Arroyo.RESTO_SILENCIO + .05), "y el agua queda en un resto (%.3f)" % a.oido.corre)
	j.musica.vedar(false)
	escuchar(3.0)
	ver(a.oido.corre > con_agua * .9 and a.oido.cantan > 0, "sin veda, vuelve")

	# 7. La lluvia: el arroyo crece en medio minuto, sube, se ensancha, frena más y suena más. Lejos, se
	# pone de una.
	ver(Arroyo.crecida == 0.0, "sin lluvia no está crecido")
	var seco: float = a.oido.corre
	var cota: float = a.aguas.agua_bajo.position.y
	var orilla: Vector2 = a._en_z("bajo", -12.0).p + a._en_z("bajo", -12.0).l * (Relieve.medio_cauce(-12.0) + .15)
	ver(not Arroyo.en_agua(Vector3(orilla.x, 0, orilla.y)), "a un palmo de la orilla está seco")
	j.clima.intensidad = .9
	j.clima.meta = .9
	j.clima._forzado = 600.0
	escuchar(2.0, .5)
	ver(Arroyo.crecida > 0.0 and Arroyo.crecida < .2, "con Nico al lado no crece de golpe (%.2f)" % Arroyo.crecida)
	escuchar(34.0, .5)
	ver(Arroyo.crecida > .98, "al medio minuto de aguacero está crecido (%.2f)" % Arroyo.crecida)
	ver(
		a.aguas.agua_bajo.position.y > cota + Arroyo.SUBE * .9,
		"el agua subió %.3f m" % (a.aguas.agua_bajo.position.y - cota)
	)
	ver(Arroyo.en_agua(Vector3(orilla.x, 0, orilla.y)), "se ensanchó: la orilla de antes ahora es agua")
	var crecido := Arroyo.frenar(olla, corre)
	ver(Vector2(crecido.x, crecido.z).length() <= Arroyo.PASO_CRECIDA + .01, "y frena más que antes")
	ver(float(a.material.get_shader_parameter("crecida")) > .95, "el sombreador lo sabe")
	ver(a.oido.corre > seco * 1.3, "y suena más fuerte (%.2f contra %.2f)" % [a.oido.corre, seco])
	j.clima.intensidad = 0.0
	j.clima.meta = 0.0
	await pararse(Vector2(60, 60), .05)
	escuchar(.3)
	ver(Arroyo.crecida == 0.0, "con el arroyo lejos, sin lluvia baja de una (%.2f)" % Arroyo.crecida)
	a.crecer(.5)
	ver(Arroyo.crecida == .5, "crecer() lo fija a mano")
	a.crecer(-1.0)

	d.detener()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("ARROYO | errores=", fallos)
	quit(1 if fallos else 0)


func al_costado_2d(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)
