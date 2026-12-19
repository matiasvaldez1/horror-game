extends "res://pruebas/arnes.gd"
## El relieve de la 4.1 en maqueta (relieve.gd, docs/diseno/RELIEVE-4.1.md). Lo que no se negocia:
## todo lo que hoy se pisa o se recorre sigue con altura cero; Nico sale por el portillo, sube al mirador,
## baja al arroyo y vuelve sin trabarse, sin hundirse y en el tiempo previsto; ningún límite deja salir;
## desde la caja, desde el playón y desde el mirador el auto gris se ve (el mismo rayo con que el juego
## decide si fue mirado) y nada de lo plantado corta una visual; y el corredor del arroyo no toca lo que
## se camina del fondo.
const Relieve = preload("res://relieve.gd")
const Afueras = preload("res://afueras.gd")
const Fondo = preload("res://fondo.gd")
const Tajamar = preload("res://tajamar.gd")
const Caserio = preload("res://caserio.gd")
const Acecho = preload("res://acecho.gd")
const Rutinas = preload("res://rutinas.gd")
## Velocidades de Nico: caminando y corriendo (las mismas de herramientas/relieve_croquis.py).
const CAMINA := 2.04
const CORRE := 3.65
## Los tiempos del plano (§3), caminando: [tramo, segundos].
const TIEMPOS := {"subida": 24.0, "bajada": 9.0, "orilla": 11.0, "vuelta": 36.0}
var r
var espacio: PhysicsDirectSpaceState3D


func pararse(p: Vector2):
	j.nico.position = Vector3(p.x, (r.suelo(p.x, p.y) if Relieve.a_lo_llano(p.x, p.y) > 0.0 else 0.0) + .05, p.y)
	j.nico.velocity = Vector3.ZERO
	j.cercania.barrer()
	await physics_frame
	await physics_frame


## Nico camina hacia `meta` con su propio motor, un paso de física por vez. Devuelve lo que pasó:
## si llegó, cuántos segundos, la altura mínima, la pendiente máxima pisada y cuánto se despegó del piso.
func andar(meta: Vector2, velocidad := CAMINA, tope := 40.0) -> Dictionary:
	var n = j.nico
	var paso := 1.0 / Engine.physics_ticks_per_second
	var hecho := {"llego": false, "s": 0.0, "y_min": INF, "pendiente": 0.0, "aire": 0.0, "fuera": 0.0}
	var marca: Vector3 = n.position
	for i in int(tope / paso):
		var falta := Vector2(meta.x - n.position.x, meta.y - n.position.z)
		if falta.length() < .25:
			hecho.llego = true
			break
		n.rotation.y = atan2(-falta.x, -falta.y)
		n._desplazar(paso, Vector3(0, 0, -1), velocidad)
		await physics_frame
		hecho.s += paso
		hecho.y_min = minf(hecho.y_min, n.position.y)
		var piso: float = r.suelo(n.position.x, n.position.z) - Relieve.HUNDIDO
		if Relieve.CAMPO.has_point(Vector2(n.position.x, n.position.z)):
			hecho.aire = maxf(hecho.aire, absf(n.position.y - piso))
		var plano := Vector2(n.position.x - marca.x, n.position.z - marca.z).length()
		if plano > .6:
			hecho.pendiente = maxf(hecho.pendiente, rad_to_deg(atan(absf(n.position.y - marca.y) / plano)))
			marca = n.position
		var q := Vector2(n.position.x, n.position.z)
		if not Relieve.CAMPO.grow(.35).has_point(q) and not Afueras.PLAYON.grow(.3).has_point(q):
			hecho.fuera = maxf(hecho.fuera, 1.0)
	return hecho


## Apunta la cámara de Nico al punto, parado donde está.
func mirar(a: Vector3):
	var n = j.nico
	var rumbo: Vector3 = a - n.cam.global_position
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	n.cam.force_update_transform()


func probar():
	await escena()
	await campana(j)
	r = j.afueras.relieve
	if not Relieve.activo:
		# Con --sin-relieve o TN_SIN_RELIEVE=1 el mundo es el de la 4.0.3: no hay nada armado ni altura.
		ver(r == null and Relieve.altura(-65, .6) == 0.0, "apagado, no hay relieve armado")
		ver(not j.cercania.sectores.has("bajo"), "ni su sector")
		ver(not j.afueras.dentro(Vector3(-50, 0, .6)), "ni el campo del oeste cuenta como lugar")
		ver(Relieve.hilos(-18.0).size() == 1, "y el alambrado del playón no tiene portillo")
		d.detener()
		await j.apagar_audio_de_prueba()
		borrar_temporales()
		print("RELIEVE | apagado | errores=", fallos)
		quit(1 if fallos else 0)
		return
	ver(r != null, "el relieve está armado")
	if r == null:
		quit(1)
		return
	espacio = j.nico.get_world_3d().direct_space_state
	var cuenta: Dictionary = r.cuenta()
	print("  ", cuenta)

	# 1. Lo llano vale cero exacto: una grilla de un metro sobre los cuatro rectángulos, y lo de cada dueño.
	var malos := 0
	var puntos := 0
	var mundo := Rect2(-320, -150, 700, 460)
	for llano in Relieve.LLANO:
		var zona: Rect2 = llano.intersection(mundo)
		var x := zona.position.x
		while x <= zona.end.x:
			var z := zona.position.y
			while z <= zona.end.y:
				puntos += 1
				if Relieve.altura(x, z) != 0.0:
					malos += 1
				z += 1.0
			x += 1.0
	ver(malos == 0, "lo llano vale cero en sus %d puntos (%d no)" % [puntos, malos])
	print("  lo llano: %d puntos en cero" % (puntos - malos))
	var duenos: Array = [Afueras.PLAYON, Tajamar.SECTOR, Tajamar.AGUA, Caserio.BOCAS[0].intersection(mundo)]
	duenos.append_array(Afueras.CAMINABLE)
	duenos.append_array(Fondo.ZONAS)
	for franja in Fondo.MONTE:
		duenos.append(franja[0])
	for zona: Rect2 in duenos:
		var afuera := 0
		for i in 21:
			for k in 21:
				var q := zona.position + zona.size * Vector2(i / 20.0, k / 20.0)
				if Relieve.a_lo_llano(q.x, q.y) > 0.0:
					afuera += 1
		ver(afuera == 0, "%s queda entero en lo llano" % str(zona))
	var recorridos: Array = [Acecho.ENFRENTE, Rutinas.IRMA_CASA, Rutinas.IRMA_ATADERO, Rutinas.IRMA_PLAYON]
	recorridos.append_array(Rutinas.IRMA_CRUCE)
	recorridos.append_array(Acecho.SENDERO)
	recorridos.append_array(Fondo.SENDERO)
	recorridos.append_array(Fondo.HUELLA_VIEJA)
	recorridos.append_array([Fondo.CLARO, Fondo.PAREDON, Fondo.BOCA, Fondo.TIERRA, Vector3(-159, 0, Acecho.MANO_OESTE)])
	for p: Vector3 in recorridos:
		ver(Relieve.altura(p.x, p.z) == 0.0, "llano en %s" % str(p))
	# Y no hay escalón en ningún empalme: a un cuarto de metro de lo llano el terreno todavía no despegó.
	var escalon := 0.0
	for llano in Relieve.LLANO:
		var zona: Rect2 = llano.intersection(mundo).grow(.25)
		for i in int(zona.size.x):
			for z in [zona.position.y, zona.end.y]:
				escalon = maxf(escalon, Relieve.altura(zona.position.x + i, z))
		for k in int(zona.size.y):
			for x in [zona.position.x, zona.end.x]:
				escalon = maxf(escalon, Relieve.altura(x, zona.position.y + k))
	ver(escalon < .05, "sin escalón contra lo llano (%.3f m)" % escalon)
	Relieve.activo = false
	ver(Relieve.altura(-65, .6) == 0.0 and not Relieve.en_cauce(Vector3(-84, 0, 0)), "apagado, no hay relieve")
	Relieve.activo = true

	# 2. La forma: el mirador a 5,5 m, los tres cerros con su altura y ninguna pared.
	ver(absf(Relieve.altura(Relieve.MIRADOR.x, Relieve.MIRADOR.y) - 5.5) < .05, "el mirador está a 5,5 m")
	var cumbres := {"puesto": 0.0, "aguada": 0.0, "morro": 0.0}
	for nombre in cumbres:
		for nodo: Vector4 in Relieve.LOMOS[nombre]:
			for dx in range(-8, 9, 2):
				for dz in range(-8, 9, 2):
					cumbres[nombre] = maxf(cumbres[nombre], Relieve.altura(nodo.x + dx, nodo.y + dz))
	print("  cumbres ", cumbres)
	ver(cumbres.puesto > 9.0 and cumbres.puesto <= 10.01, "la loma del Puesto mide %.1f m" % cumbres.puesto)
	ver(cumbres.aguada > 10.0 and cumbres.aguada <= 11.51, "la Aguada mide %.1f m" % cumbres.aguada)
	ver(cumbres.morro > 8.5 and cumbres.morro <= 11.01, "el morro mide %.1f m" % cumbres.morro)
	var peor := 0.0
	for x in range(-144, 190, 2):
		for z in range(-146, 100, 2):
			peor = maxf(peor, Relieve.pendiente(x, z))
	ver(peor < 55.0, "ninguna pared: la pendiente máxima es %.1f°" % peor)
	# La malla es la función: en lo que se pisa no se apartan más de quince centímetros.
	var diferencia := 0.0
	for x in range(-92, -19):
		for z in range(-16, 11):
			diferencia = maxf(diferencia, absf(r.suelo(x + .37, z + .41) - Relieve.altura(x + .37, z + .41)))
	ver(diferencia < .15, "la malla sigue a la altura (%.2f m)" % diferencia)
	ver(j.cercania.sectores.has("bajo") and j.cercania.sectores.has("arroyo_enfrente"), "sus dos sectores")
	for id in ["lomo_pie", "lomo_mirador", "bajo_arroyo", "arroyo_enfrente"]:
		ver(j.cercania.miradores.has(id), "el mirador de precalentado " + id)

	# 3. La vuelta del lomo, caminando con el motor de Nico: del playón al mirador, al arroyo y de vuelta.
	await pararse(Vector2(-15, -.5))
	ver(j.cercania.activo("bajo"), "desde el playón el sector del bajo está prendido")
	var total := 0.0
	var tramos := {
		"subida": Relieve.SUBIDA, "bajada": Relieve.BAJADA, "orilla": Relieve.ORILLA, "vuelta": Relieve.VUELTA
	}
	var entrada: Dictionary = await andar(Vector2(Relieve.PORTILLO.x, Relieve.PORTILLO.y))
	ver(entrada.llego, "del playón se llega al portillo")
	for nombre in tramos:
		var segundos := 0.0
		var hondo := INF
		var empinado := 0.0
		var aire := 0.0
		var nodos: Array = tramos[nombre]
		if nombre == "orilla":
			# La orilla va y viene: de la bajada a la playita y de ahí hasta la alcantarilla.
			nodos = [nodos[1], nodos[0], nodos[1], nodos[2], nodos[3], nodos[4]]
		for nodo: Vector3 in nodos:
			var paso: Dictionary = await andar(Vector2(nodo.x, nodo.y))
			ver(paso.llego, "%s: llega a (%.1f, %.1f)" % [nombre, nodo.x, nodo.y])
			ver(paso.fuera == 0.0, "%s: no se sale del campo" % nombre)
			segundos += paso.s
			hondo = minf(hondo, paso.y_min)
			empinado = maxf(empinado, paso.pendiente)
			aire = maxf(aire, paso.aire)
			if nodo == Relieve.MIRADOR:
				ver(absf(j.nico.position.y - 5.45) < .12, "parado en el mirador a %.2f m" % j.nico.position.y)
		print(
			(
				"  %s: %.1f s · pendiente %.1f° · más bajo %.2f m · despegue %.2f m"
				% [nombre, segundos, empinado, hondo, aire]
			)
		)
		var previsto: float = TIEMPOS[nombre] + (3.0 if nombre == "orilla" else 0.0)
		ver(
			absf(segundos - previsto) < previsto * .12 + .6,
			"%s en %.1f s (previsto %.1f)" % [nombre, segundos, previsto]
		)
		ver(hondo > -.3, "%s: nunca por debajo de -0,3 m" % nombre)
		ver(empinado <= 20.0, "%s: pendiente pisada de %.1f°" % [nombre, empinado])
		ver(aire < .3, "%s: siempre apoyado" % nombre)
		total += segundos
	var salida: Dictionary = await andar(Vector2(-15, -.5))
	ver(
		salida.llego and Afueras.PLAYON.has_point(Vector2(j.nico.position.x, j.nico.position.z)),
		"y se vuelve al playón"
	)
	print("  la vuelta entera: %.1f s" % total)
	ver(j.afueras.dentro(Vector3(-50, 3.9, .6)), "lo que se suelta en el lomo se queda ahí")
	ver(not j.animales._conejo_posible(Vector3(-50, 0, .6)), "los conejos no nacen en la loma")

	# 4. Ningún límite deja salir: corriendo contra cada uno durante diez segundos.
	for intento in [
		["la pirca del mirador", Vector2(-65, .6), Vector2(-65, 14)],
		["la pirca de la cresta", Vector2(-48, .6), Vector2(-48, 14)],
		["el alambrado del sur", Vector2(-27, 6), Vector2(-27, 16)],
		["el alambrado de los eucaliptos", Vector2(-28, 7), Vector2(-44, 7.5)],
		["el alambrado del bajo", Vector2(-80, 7), Vector2(-80, 18)],
		["la boca del arroyo al monte", Vector2(-86, 7), Vector2(-85.5, 18)],
		["la piedra del morro", Vector2(-85, 2), Vector2(-104, 2)],
		["la piedra del morro, al norte", Vector2(-84, -10), Vector2(-100, -12)],
		["el alambrado de la banquina", Vector2(-60, -9), Vector2(-60, -24)],
		["la alcantarilla", Vector2(-84, -12), Vector2(-84, -24)],
		["el alambrado del playón", Vector2(-25, 6), Vector2(-10, 6)],
		["el alambrado del playón, al norte", Vector2(-25, -8), Vector2(-10, -8)],
		["la barranca desde abajo", Vector2(-72, 6), Vector2(-60, 8)],
	]:
		await pararse(intento[1])
		var corrida: Dictionary = await andar(intento[2], CORRE, 10.0)
		var q := Vector2(j.nico.position.x, j.nico.position.z)
		ver(
			not corrida.llego and Relieve.CAMPO.grow(.35).has_point(q),
			"%s no se pasa: quedó en %s" % [intento[0], str(q)]
		)
		ver(corrida.y_min > -.3 and corrida.fuera == 0.0, "%s: ni se hunde ni se sale" % intento[0])
		ver(q.y < Relieve.LLANO[3].position.y - .2, "%s: no se entra al monte del fondo" % intento[0])

	# 5. El arroyo se vadea despacio, y debajo de la ruta no hay agua.
	var corre := Vector3(-CORRE, -1.4, 0)
	ver(Relieve.frenar(Vector3(-88.5, 0, -4), corre).length() < 2.0, "en el agua del bajo frena")
	ver(Relieve.frenar(Vector3(-82, 0, -58), corre).length() < 2.0, "en el arroyo de enfrente también")
	ver(Relieve.frenar(Vector3(-84, 0, -23), corre) == corre, "sobre la ruta no hay agua")
	ver(
		Relieve.frenar(Vector3(-60, 0, .6), corre) == corre and Relieve.frenar(Vector3(0, 0, -10), corre) == corre,
		"ni en el lomo ni en el playón"
	)

	# 6. Las visuales: el terreno las deja pasar y nada de lo plantado las corta.
	for visual in Relieve.VISUALES:
		var luz := Relieve.despeje(visual[1], visual[2])
		print("  %s: despeje %.2f m" % [visual[0], luz])
		# Las de la historia (el auto, su fuga, el plano de la entrega) con sesenta centímetros de luz; las
		# del mirador a la ruta son panorama: alcanza con que pasen.
		var hace_falta := .35 if (visual[0] as String).begins_with("mirador → ruta") else .6
		if visual[0] == "mirador → alcantarilla":
			hace_falta = .35
		ver(luz >= hace_falta, "%s pasa sobre el terreno con %.2f m" % [visual[0], luz])
	var cortan := 0
	for planta in r.plantados:
		var pie: Vector3 = planta[0]
		for visual in Relieve.VISUALES:
			var a: Vector3 = visual[1]
			var b: Vector3 = visual[2]
			var dt := Relieve._a_tramo(pie.x, pie.z, a.x, a.z, b.x, b.z)
			if dt.x < planta[2] and pie.y + planta[1] > lerpf(a.y, b.y, dt.y):
				cortan += 1
				printerr("    corta «%s»: %s en %s" % [visual[0], planta[3], str(pie)])
	ver(cortan == 0, "ninguna planta corta una visual (%d)" % cortan)
	# El auto gris, con la regla del juego (inquietud.a_la_vista): desde la caja, el playón y el mirador.
	j.acecho.banquina(false)
	j.acecho.banquina(true)
	j.acecho.estado = ""
	await physics_frame
	await physics_frame
	var auto: Vector3 = j.acecho.auto().position + Vector3.UP
	for parada in [
		["la caja", Vector3(.8, 0, 3.6)],
		["la caja, detrás del parante", Vector3(-.16, 0, 3.72)],
		["el playón", Vector3(-9, 0, 2.5)],
		["los surtidores", Vector3(2, 0, -14)],
		["el borde del playón", Vector3(-16, 0, -1.8)],
		["el mirador", Vector3(Relieve.MIRADOR.x, 0, Relieve.MIRADOR.y)],
		["la subida", Vector3(-40, 0, .4)],
	]:
		await pararse(Vector2(parada[1].x, parada[1].z))
		j.nico.cam.position = Vector3.UP * 1.6
		mirar(auto)
		var visto: bool = j.inquietud.a_la_vista(auto, 120.0, 2.5)
		var hit: Dictionary = espacio.intersect_ray(
			PhysicsRayQueryParameters3D.create(j.nico.cam.global_position, auto, 1)
		)
		var tapa := "" if hit.is_empty() else str(j.mundo.get_path_to(hit.collider))
		ver(
			not (tapa.contains("relieve") or tapa.contains("sector_")),
			"desde %s nada del relieve tapa el auto (%s)" % [parada[0], tapa]
		)
		# Desde el punto exacto de la caja el rayo del juego da en el parante de la puerta, con relieve o sin él.
		ver(
			visto or parada[0] == "la caja, detrás del parante",
			(
				"desde %s el auto gris se ve (a %.0f m; el rayo llega a «%s»)"
				% [parada[0], j.nico.cam.global_position.distance_to(auto), tapa]
			)
		)
		print("  desde %s: %s (el rayo llega a «%s»)" % [parada[0], "se ve" if visto else "no se ve", tapa])
	ver(
		(
			Vector2(Relieve.PORTILLO.x, Relieve.PORTILLO.y).distance_to(Vector2(Acecho.ENFRENTE.x, Acecho.ENFRENTE.z))
			> Acecho.HUYE
		),
		"el portillo no espanta al auto"
	)
	j.acecho.banquina(false)

	# 7. El fondo: el arroyo llega al tajamar entre los troncos, sin sacar un árbol y lejos de lo que se camina.
	ver(not j.fondo.get_script().source_code.contains("Relieve"), "fondo.gd no sabe del relieve")
	var monte: Array = Relieve.CAUCE.filter(func(p): return p.y >= 11.4)
	var eje := Relieve._suave(monte, .5)
	var cerca := {"zonas": INF, "sendero": INF, "sendero_corredor": INF, "paredon": INF, "captura": INF}
	for p in eje:
		for i in Fondo.ZONAS.size():
			var zona: Rect2 = Fondo.ZONAS[i]
			var d := (p - p.clamp(zona.position, zona.end)).length()
			if i < 2 or not Tajamar.HONDO.grow(3.0).has_point(p):
				cerca.zonas = minf(cerca.zonas, d)
		var al_sendero := Relieve.a_linea(p.x, p.y, Fondo.SENDERO.map(func(s): return Vector2(s.x, s.z)))
		cerca.sendero = minf(cerca.sendero, al_sendero)
		if p.y < 38.0:
			cerca.sendero_corredor = minf(cerca.sendero_corredor, al_sendero)
		cerca.paredon = minf(cerca.paredon, absf(p.x - Tajamar.PARED_X))
		cerca.captura = minf(cerca.captura, (p - p.clamp(Tajamar.CAPTURA.position, Tajamar.CAPTURA.end)).length())
	print("  el arroyo en el monte: ", cerca)
	ver(cerca.zonas > 4.5, "el agua no toca lo que se camina del fondo (%.1f m)" % cerca.zonas)
	ver(cerca.sendero_corredor > 30.0, "en el monte, el agua queda a %.0f m del sendero" % cerca.sendero_corredor)
	ver(cerca.sendero > 24.0, "y la boca, a %.0f m de donde el sendero llega al paredón" % cerca.sendero)
	ver(cerca.paredon > 25.0 and cerca.captura > 20.0, "y a %.0f m del paredón" % cerca.paredon)
	# 8. Un cerco de la historia que agarra a Nico arriba del lomo lo deja en el piso, sin perderlo.
	await pararse(Vector2(Relieve.MIRADOR.x, Relieve.MIRADOR.y))
	j.afueras.cerco([Afueras.PLAYON])
	for i in 150:
		j.nico._desplazar(1.0 / 60.0, Vector3.ZERO, CAMINA)
		await physics_frame
	var caido: Vector3 = j.nico.position
	ver(
		Afueras.PLAYON.has_point(Vector2(caido.x, caido.z)) and absf(caido.y) < .1,
		"cercado desde el mirador, queda en el playón: " + str(caido)
	)
	j.afueras.cerco([])

	# 9. El costo: pocas mallas, ninguna luz, ninguna sombra.
	var dibujos := 0
	var con_sombra := 0
	var luces := 0
	for raiz in [r, j.cercania.sectores.bajo.raiz, j.cercania.sectores.arroyo_enfrente.raiz]:
		for n in raiz.find_children("*", "", true, false):
			if n is Light3D:
				luces += 1
			if n is GeometryInstance3D:
				dibujos += 1
				if n.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
					con_sombra += 1
	print("  mallas del relieve: %d · triángulos de terreno: %d" % [dibujos, cuenta.triangulos])
	ver(
		dibujos <= 24 and luces == 0 and con_sombra == 0,
		"%d mallas, %d luces, %d con sombra" % [dibujos, luces, con_sombra]
	)
	ver(cuenta.triangulos < 12000, "terreno de %d triángulos" % cuenta.triangulos)
	d.detener()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("RELIEVE | errores=", fallos)
	quit(1 if fallos else 0)
