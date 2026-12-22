extends "res://pruebas/arnes.gd"
## El relieve de la 4.1 (relieve.gd, docs/diseno/RELIEVE-4.1.md). Lo que no se negocia:
## todo lo que hoy se pisa o se recorre sigue con altura cero (menos el potrero del cerro, que queda
## cerrado); Nico sale por el portillo, sube al mirador, baja a la vega, a la playita y al rincón y vuelve,
## a pie y en bici, sin trabarse, sin hundirse y en el tiempo que da su largo; ningún límite deja salir;
## ningún paseo pasa a menos de la distancia que espanta al auto gris; desde la caja, la ventanilla, el
## playón y el mirador el auto gris se ve (el mismo rayo con que el juego decide si fue mirado) y nada de
## lo plantado corta una visual ni asoma en la cuña de la fuga; y el arroyo no toca lo que se camina del
## fondo.
const Relieve = preload("res://relieve.gd")
const Afueras = preload("res://afueras.gd")
const Fondo = preload("res://fondo.gd")
const Tajamar = preload("res://tajamar.gd")
const Caserio = preload("res://caserio.gd")
const Acecho = preload("res://acecho.gd")
const Rutinas = preload("res://rutinas.gd")
const Animales = preload("res://animales.gd")
## Velocidades de Nico: caminando, corriendo y en bici.
const CAMINA := 2.04
const CORRE := 3.65
const BICI := 6.5
var r
var espacio: PhysicsDirectSpaceState3D


func pararse(p: Vector2):
	j.nico.position = Vector3(p.x, (r.suelo(p.x, p.y) if Relieve.a_lo_llano(p.x, p.y) > 0.0 else 0.0) + .05, p.y)
	j.nico.velocity = Vector3.ZERO
	j.cercania.barrer()
	await physics_frame
	await physics_frame


## Nico avanza hacia `meta` con su propio motor, un paso de física por vez. Devuelve lo que pasó:
## si llegó, cuántos segundos, la altura mínima, la pendiente máxima pisada y cuánto se despegó del piso.
## Con `esquiva`, si queda medio segundo sin avanzar (un tronco de frente) tuerce a un costado y sigue,
## como haría cualquiera.
func andar(meta: Vector2, velocidad := CAMINA, tope := 40.0, cerca := .25, esquiva := false) -> Dictionary:
	var n = j.nico
	var paso := 1.0 / Engine.physics_ticks_per_second
	var hecho := {"llego": false, "s": 0.0, "y_min": INF, "pendiente": 0.0, "aire": 0.0, "fuera": 0.0}
	var marca: Vector3 = n.position
	var quieto := 0.0
	var antes: Vector3 = n.position
	var tuerce := 0.0
	var lado := 1.0
	for i in int(tope / paso):
		var falta := Vector2(meta.x - n.position.x, meta.y - n.position.z)
		if falta.length() < cerca:
			hecho.llego = true
			break
		n.rotation.y = atan2(-falta.x, -falta.y)
		if esquiva:
			quieto = quieto + paso if n.position.distance_to(antes) < paso * .4 else 0.0
			antes = n.position
			if quieto > .5:
				quieto = 0.0
				tuerce = .9
				lado = -lado
			if tuerce > 0.0:
				tuerce -= paso
				n.rotation.y += lado * 1.3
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


## El largo de una huella sobre el terreno, en metros.
func largo(nodos: Array) -> float:
	var metros := 0.0
	for i in nodos.size() - 1:
		var a := Vector3(nodos[i].x, Relieve.altura(nodos[i].x, nodos[i].y), nodos[i].y)
		var b := Vector3(nodos[i + 1].x, Relieve.altura(nodos[i + 1].x, nodos[i + 1].y), nodos[i + 1].y)
		metros += a.distance_to(b)
	return metros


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
		ver(j.afueras.dentro(Vector3(66, 0, -62)), "y el potrero del cerro es campo, como antes")
		ver(Relieve.hilos(-18.0).size() == 1, "y el alambrado del playón no tiene portillo")
		ver(not Relieve.pelado(-46, -86.5), "ni se pela el monte viejo")
		# Tampoco lo que se armó encima: los paseos, la vida del playón y el telón de la sierra.
		ver(j.afueras.paseos == null, "ni los paseos")
		ver(not j.verde.activo and j.verde.piezas.is_empty(), "ni la vida del playón")
		ver(
			get_nodes_in_group("interactivos").all(func(a): return not str(a.get_meta("id", "")).begins_with("pa_")),
			"ni una zona de uso de los paseos"
		)
		ver(j.desvio.luz._mat.get_shader_parameter("paisaje") == 0.0, "y el cielo pinta la sierra de la 4.0.3")
		d.detener()
		await j.apagar_audio_de_prueba()
		borrar_temporales()
		print("RELIEVE | apagado | errores=", fallos)
		quit(1 if fallos else 0)
		return
	ver(r != null, "el relieve está armado")
	ver(j.desvio.luz._mat.get_shader_parameter("paisaje") == 1.0, "el cielo pinta el telón de la 4.1")
	ver(r.arroyo != null and r.plantas != null and j.afueras.paseos != null, "con su arroyo, lo plantado y los paseos")
	# Los sombreadores propios (lo plantado, en malla y en MultiMesh, y el agua) están en las muestras de
	# carga de la estación, una por combinación de luces: no compilan la primera vez que los toca un faro.
	if j.verde.activo:
		var sitios := 0
		for sitio in j.verde._muestras.get_children():
			if sitio is Light3D:
				continue
			var mallas := 0
			var cartas := 0
			var agua := 0
			for n in sitio.get_children():
				if n.material_override == r.plantas.material:
					mallas += int(n is MeshInstance3D)
					cartas += int(n is MultiMeshInstance3D)
				if n.material_override == r.arroyo.material:
					agua += 1
			sitios += int(mallas == 1 and cartas == 1 and agua == 1)
		ver(sitios == 5, "lo plantado y el agua van en las cinco muestras de carga (%d)" % sitios)
	if r == null:
		quit(1)
		return
	espacio = j.nico.get_world_3d().direct_space_state
	var cuenta: Dictionary = r.cuenta()
	print("  ", cuenta)

	# 1. Lo llano vale cero exacto: una grilla de un metro sobre sus rectángulos, y lo de cada dueño.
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
	duenos.append_array(Afueras.CAMINABLE.slice(1))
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
	# El campo de enfrente, todo menos el potrero del cerro, que queda cerrado con su pirca.
	var campo: Rect2 = Afueras.CAMINABLE[0]
	var levantado := 0
	for i in int(campo.size.x) + 1:
		for k in int(campo.size.y) + 1:
			var q := campo.position + Vector2(i, k)
			if not Relieve.CERRADO.grow(.01).has_point(q) and Relieve.altura(q.x, q.y) != 0.0:
				levantado += 1
	ver(levantado == 0, "el campo de enfrente sigue llano fuera del potrero del cerro (%d puntos no)" % levantado)
	ver(not j.afueras.dentro(Vector3(66, 0, -62)), "el potrero del cerro no es lugar: lo que cae ahí vuelve")
	ver(j.afueras.get_node("arado_42_-73").mesh.get_surface_count() == 0, "y su lote arado ya no se dibuja")
	for animal: Rect2 in [Animales.ZONA_CABALLOS, Animales.POTRERO]:
		ver(not animal.grow(-.5).intersects(Relieve.CERRADO), "el cerro no pisa %s" % str(animal))
	var recorridos: Array = [Acecho.ENFRENTE, Rutinas.IRMA_CASA, Rutinas.IRMA_ATADERO, Rutinas.IRMA_PLAYON]
	recorridos.append_array(Rutinas.IRMA_CRUCE)
	recorridos.append_array(Acecho.SENDERO)
	recorridos.append_array(Fondo.SENDERO)
	recorridos.append_array(Fondo.HUELLA_VIEJA)
	recorridos.append_array([Fondo.CLARO, Fondo.PAREDON, Fondo.BOCA, Fondo.TIERRA, Vector3(-159, 0, Acecho.MANO_OESTE)])
	for p: Vector3 in recorridos:
		ver(Relieve.altura(p.x, p.z) == 0.0, "llano en %s" % str(p))
	for nodo: Vector3 in Relieve.ENFRENTE:
		ver(Relieve.altura(nodo.x, nodo.y) == 0.0, "el paseo de enfrente va por lo llano en %s" % str(nodo))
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

	# 2. La forma: el mirador, las cumbres con su altura, la vidriera sin tapar y ninguna pared.
	var m: Vector3 = Relieve.MIRADOR
	ver(absf(Relieve.altura(m.x, m.y) - m.z) < .05, "el mirador está a %.2f m" % m.z)
	for id in Relieve.SITIOS:
		var sitio: Vector3 = Relieve.SITIOS[id]
		var alto := Relieve.altura(sitio.x, sitio.y)
		ver(absf(alto - sitio.z) < .3, "el sitio «%s» está a %.2f m (dice %.2f)" % [id, alto, sitio.z])
	var cumbres := {}
	for nombre in Relieve.LOMOS:
		cumbres[nombre] = 0.0
		for nodo: Vector4 in Relieve.LOMOS[nombre]:
			for dx in range(-8, 9, 2):
				for dz in range(-8, 9, 2):
					cumbres[nombre] = maxf(cumbres[nombre], Relieve.altura(nodo.x + dx, nodo.y + dz))
	print("  cumbres ", cumbres)
	ver(
		cumbres.cerro_puesto > 13.5 and cumbres.cerro_puesto < 16.5,
		"el cerro del Puesto mide %.1f m" % cumbres.cerro_puesto
	)
	ver(cumbres.morro > 10.5 and cumbres.morro < 13.0, "el morro mide %.1f m" % cumbres.morro)
	ver(cumbres.aguada > 5.0 and cumbres.aguada < 9.0, "la Aguada mide %.1f m" % cumbres.aguada)
	ver(cumbres.lomo > 5.8 and cumbres.lomo < 6.3, "el lomo mide %.1f m" % cumbres.lomo)
	# Lo que se ve por la vidriera de la caja (del rumbo -16° al 34°): nada pasa de 2,6° sobre el horizonte,
	# que es donde llegaba la línea de monte de la 4.0.3. Así el vidrio no pierde cielo.
	var ojo := Vector3(-.16, 1.6, 3.72)
	var mas_alto := 0.0
	for grados in range(-16, 35):
		for metros in range(60, 136, 2):
			var q := Vector2(ojo.x + sin(deg_to_rad(grados)) * metros, ojo.z - cos(deg_to_rad(grados)) * metros)
			mas_alto = maxf(mas_alto, rad_to_deg(atan((Relieve.altura(q.x, q.y) - ojo.y) / metros)))
	ver(mas_alto < 2.6, "por la vidriera de la caja el terreno no pasa de %.2f°" % mas_alto)
	for planta in r.plantados:
		var pie: Vector3 = planta[0]
		var hacia := Vector2(pie.x - ojo.x, pie.z - ojo.z)
		var rumbo := rad_to_deg(atan2(hacia.x, -hacia.y))
		if rumbo > -16.0 and rumbo < 34.0 and hacia.length() > 30.0:
			var punta := rad_to_deg(atan((pie.y + planta[1] - ojo.y) / hacia.length()))
			ver(punta < 2.9, "por la vidriera, %s de «%s» llega a %.2f°" % [planta[3], planta[5], punta])
	var peor := 0.0
	for x in range(-144, 190, 2):
		for z in range(-138, 40, 2):
			peor = maxf(peor, Relieve.pendiente(x, z))
	ver(peor < 66.0, "ninguna pared: la pendiente máxima es %.1f° (la peña y la barranca)" % peor)
	# La malla es la función: sobre las huellas no se apartan más de quince centímetros, y en el resto de lo
	# que se pisa (fuera de la piedra, que es escalón), de medio metro.
	var diferencia := 0.0
	for x in range(-92, -19):
		for z in range(-16, 11):
			if Relieve.pendiente(x + .37, z + .41) < 35.0:
				diferencia = maxf(diferencia, absf(r.suelo(x + .37, z + .41) - Relieve.altura(x + .37, z + .41)))
	ver(diferencia < .5, "la malla sigue a la altura (%.2f m)" % diferencia)
	var en_huella := 0.0
	for paseo in [
		Relieve.SUBIDA, Relieve.BAJADA, Relieve.ORILLA, Relieve.A_LA_PLAYITA, Relieve.AL_RINCON, Relieve.VUELTA
	]:
		for i in paseo.size() - 1:
			for k in 12:
				var q: Vector3 = paseo[i].lerp(paseo[i + 1], k / 12.0)
				if Relieve.a_lo_llano(q.x, q.y) > 0.0:
					en_huella = maxf(en_huella, absf(r.suelo(q.x, q.y) - Relieve.altura(q.x, q.y)))
	ver(en_huella < .15, "y sobre las huellas, a menos de quince centímetros (%.2f m)" % en_huella)
	ver(j.cercania.sectores.has("bajo") and j.cercania.sectores.has("arroyo_enfrente"), "sus dos sectores")
	for id in ["lomo_pie", "lomo_mirador", "bajo_arroyo", "arroyo_enfrente"]:
		ver(j.cercania.miradores.has(id), "el mirador de precalentado " + id)
	# El arroyo baja: el lecho queda más bajo que la vega, y el agua, adentro del lecho.
	ver(Relieve.altura(-90.2, -4.2) < .05, "la olla está en el fondo del lecho")
	ver(Relieve.altura(-81.5, -.5) - Relieve.altura(-87.6, .6) > .9, "de la vega al vado se baja casi un metro")
	ver(Relieve.nivel_agua(0.0) > Relieve.altura(-87.6, .6) - Relieve.HUNDIDO, "y en el vado hay agua")
	# Ningún paseo espanta al auto gris: todos pasan a más de HUYE + 2 metros de donde para.
	var cerca_del_auto := INF
	for paseo in [
		Relieve.SUBIDA, Relieve.BAJADA, Relieve.ORILLA, Relieve.A_LA_PLAYITA, Relieve.AL_RINCON, Relieve.VUELTA
	]:
		cerca_del_auto = minf(cerca_del_auto, Relieve.a_linea(Acecho.ENFRENTE.x, Acecho.ENFRENTE.z, paseo))
	ver(cerca_del_auto > Acecho.HUYE + 2.0, "el paseo del lomo pasa a %.1f m del auto gris" % cerca_del_auto)

	# 3. La vuelta del lomo, caminando con el motor de Nico: del playón al mirador, a la vega, a la playita,
	# al rincón por el vado, y de vuelta por el pie de la cara norte.
	await pararse(Vector2(-15, -.5))
	ver(j.cercania.activo("bajo"), "desde el playón el sector del bajo está prendido")
	var vuelta_playita: Array = Relieve.A_LA_PLAYITA.duplicate()
	vuelta_playita.reverse()
	var vuelta_rincon: Array = Relieve.AL_RINCON.duplicate()
	vuelta_rincon.reverse()
	var orilla_sur: Array = [
		Relieve.ORILLA[2], Relieve.ORILLA[1], Relieve.ORILLA[0], Relieve.ORILLA[1], Relieve.ORILLA[2]
	]
	var regreso: Array = Relieve.SUBIDA.slice(0, 4)
	regreso.reverse()
	var circuito := [
		["subida", Relieve.SUBIDA],
		["bajada", Relieve.BAJADA],
		["vega al sur y vuelta", orilla_sur],
		["a la playita", Relieve.A_LA_PLAYITA],
		["al rincón por el vado", Relieve.AL_RINCON],
		["del rincón a la playita", vuelta_rincon],
		["de la playita a la vega", vuelta_playita],
		["vega al norte", Relieve.ORILLA.slice(2)],
		["vuelta", Relieve.VUELTA],
		["al portillo", regreso],
	]
	var entrada: Dictionary = await andar(Vector2(Relieve.PORTILLO.x, Relieve.PORTILLO.y))
	ver(entrada.llego, "del playón se llega al portillo")
	var total := 0.0
	var metros_total := 0.0
	for tramo in circuito:
		var nombre: String = tramo[0]
		var nodos: Array = tramo[1]
		var segundos := 0.0
		var hondo := INF
		var empinado := 0.0
		var aire := 0.0
		for nodo: Vector3 in nodos:
			var paso: Dictionary = await andar(Vector2(nodo.x, nodo.y))
			ver(paso.llego, "%s: llega a (%.1f, %.1f); quedó en %s" % [nombre, nodo.x, nodo.y, j.nico.position])
			ver(paso.fuera == 0.0, "%s: no se sale del campo" % nombre)
			segundos += paso.s
			hondo = minf(hondo, paso.y_min)
			empinado = maxf(empinado, paso.pendiente)
			aire = maxf(aire, paso.aire)
			if nodo == Relieve.MIRADOR:
				ver(absf(j.nico.position.y - (m.z - .05)) < .12, "parado en el mirador a %.2f m" % j.nico.position.y)
		var metros := largo(nodos)
		print(
			(
				"  %s: %.1f m en %.1f s · pendiente %.1f° · más bajo %.2f m · despegue %.2f m"
				% [nombre, metros, segundos, empinado, hondo, aire]
			)
		)
		# En el agua Nico vadea despacio: el tramo del vado tarda más que su largo.
		var previsto := metros / CAMINA
		var holgura := previsto * (.9 if nombre.contains("rincón") else .15) + 1.0
		ver(absf(segundos - previsto) < holgura, "%s en %.1f s (por su largo, %.1f)" % [nombre, segundos, previsto])
		ver(hondo > -.3, "%s: nunca por debajo de -0,3 m" % nombre)
		# Las huellas, hasta veintiún grados; el ramal de la playita baja la barranca: es un escalón corto.
		var tope_pendiente := 27.0 if nombre.contains("playita") else 21.0
		ver(empinado <= tope_pendiente, "%s: pendiente pisada de %.1f°" % [nombre, empinado])
		ver(aire < .3, "%s: siempre apoyado" % nombre)
		total += segundos
		metros_total += metros
	var salida: Dictionary = await andar(Vector2(-15, -.5))
	ver(
		salida.llego and Afueras.PLAYON.has_point(Vector2(j.nico.position.x, j.nico.position.z)),
		"y se vuelve al playón"
	)
	print("  el paseo entero, con sus ramales: %.0f m en %.1f s" % [metros_total, total])
	ver(j.afueras.dentro(Vector3(-50, 3.9, .6)), "lo que se suelta en el lomo se queda ahí")
	ver(not j.animales._conejo_posible(Vector3(-50, 0, .6)), "los conejos no nacen en la loma")

	# 3 bis. Lo mismo en bici: sube, baja a la vega y vuelve, sin trabarse y sin que se le caiga.
	var bici = j.paseo.bici
	await pararse(Vector2(Relieve.SITIOS.llegada.x, Relieve.SITIOS.llegada.y))
	bici.position = j.nico.position + Vector3.RIGHT
	ver(bici.subir(), "en la llegada se sube a la bici")
	for i in 240:
		await physics_frame
		if not j.nico.subiendo_bici:
			break
	var pedaleo: Array = Relieve.SUBIDA.slice(3)
	pedaleo.append_array(Relieve.BAJADA)
	pedaleo.append_array(Relieve.ORILLA.slice(2))
	pedaleo.append_array(Relieve.VUELTA)
	var en_bici := 0.0
	var trabado := ""
	for nodo: Vector3 in pedaleo:
		var paso: Dictionary = await andar(Vector2(nodo.x, nodo.y), BICI, 25.0, .9)
		en_bici += paso.s
		if not paso.llego or paso.fuera > 0.0 or paso.y_min < -.3:
			trabado = "(%.1f, %.1f)" % [nodo.x, nodo.y]
			break
	ver(trabado == "", "en bici da la vuelta entera sin trabarse " + trabado)
	ver(bici.montado, "y sigue arriba de la bici")
	print("  en bici: %.1f s" % en_bici)
	# El bolsillo de la llegada, entre los árboles y el alambrado: en bici se entra y se sale.
	for rincon in [Vector2(-24.5, 5.6), Vector2(-28.6, 6.2), Vector2(-21, 6.2), Vector2(-24, 1)]:
		var paso: Dictionary = await andar(rincon, BICI, 8.0, 1.2, true)
		ver(paso.fuera == 0.0, "en bici por la llegada no se sale del campo")
	var libre: Dictionary = await andar(Vector2(-23, .8), BICI, 15.0, 1.2, true)
	ver(libre.llego, "de entre los árboles de la llegada se sale en bici")
	bici.bajar()
	for i in 30:
		await physics_frame

	# 4. Ningún límite deja salir: corriendo contra cada uno durante diez segundos.
	for intento in [
		["la pirca del mirador", Vector2(m.x, m.y), Vector2(m.x, 14)],
		["el filo de la barranca, en la silleta", Vector2(-48, 1.5), Vector2(-48, 14)],
		["el filo de la barranca, en el hombro", Vector2(-36, 4), Vector2(-36, 14)],
		["el filo, bajando del cabezo", Vector2(-72, 1), Vector2(-74, 12)],
		["el alambrado del sur", Vector2(-24, 4), Vector2(-24, 16)],
		["el alambrado de la vega", Vector2(-81, 7), Vector2(-81, 18)],
		["la boca del arroyo al monte", Vector2(-85, 8), Vector2(-85.5, 18)],
		["la barranca, desde la vega", Vector2(-79, 7.5), Vector2(-68, 9)],
		["la peña", Vector2(-86, -3), Vector2(-104, -3)],
		["la peña, desde el rincón", Vector2(-89.4, 2.8), Vector2(-104, 4)],
		["la peña, al norte", Vector2(-85, -10), Vector2(-100, -13)],
		["el alambrado de la banquina", Vector2(-60, -9), Vector2(-60, -24)],
		["la alcantarilla", Vector2(-84, -13), Vector2(-84, -24)],
		["el alambrado del playón", Vector2(-25, 5), Vector2(-10, 5)],
		["el alambrado del playón, al norte", Vector2(-25, -8), Vector2(-10, -8)],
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
	# El potrero del cerro: la pirca no se pasa por ninguno de sus tres lados.
	for intento in [
		["desde la cabecera", Vector2(60, -46), Vector2(60, -62)],
		["desde el corral", Vector2(38, -60), Vector2(56, -62)],
		["desde el potrero del molino", Vector2(92, -62), Vector2(74, -64)],
	]:
		j.nico.position = Vector3(intento[1].x, .05, intento[1].y)
		j.nico.velocity = Vector3.ZERO
		j.cercania.barrer()
		await physics_frame
		for i in int(8.0 * Engine.physics_ticks_per_second):
			var falta: Vector2 = intento[2] - Vector2(j.nico.position.x, j.nico.position.z)
			j.nico.rotation.y = atan2(-falta.x, -falta.y)
			j.nico._desplazar(1.0 / Engine.physics_ticks_per_second, Vector3(0, 0, -1), CORRE)
			await physics_frame
		var q := Vector2(j.nico.position.x, j.nico.position.z)
		ver(
			not Relieve.CERRADO.grow(-.8).has_point(q),
			"al potrero del cerro no se entra %s: quedó en %s" % [intento[0], q]
		)
	# La alcantarilla tiene cuerpo: desde la ruta no se atraviesa ni la cabecera ni la baranda.
	for intento in [[Vector2(-84, -20), Vector2(-84, -14)], [Vector2(-84, -26), Vector2(-84, -31)]]:
		j.nico.position = Vector3(intento[0].x, .05, intento[0].y)
		j.nico.velocity = Vector3.ZERO
		await physics_frame
		for i in int(4.0 * Engine.physics_ticks_per_second):
			var falta: Vector2 = intento[1] - Vector2(j.nico.position.x, j.nico.position.z)
			j.nico.rotation.y = atan2(-falta.x, -falta.y)
			j.nico._desplazar(1.0 / Engine.physics_ticks_per_second, Vector3(0, 0, -1), CORRE)
			await physics_frame
		var z: float = j.nico.position.z
		ver(z > -28.2 and z < -17.8, "la baranda de la alcantarilla frena: quedó en z %.2f" % z)

	# 5. El arroyo se vadea despacio, y debajo de la ruta no hay agua.
	var corre := Vector3(-CORRE, -1.4, 0)
	ver(Relieve.frenar(Vector3(-90.2, 0, -4.2), corre).length() < 2.0, "en el agua de la olla frena")
	ver(Relieve.frenar(Vector3(-87.6, 0, .6), corre).length() < 2.0, "en el vado también")
	ver(Relieve.frenar(Vector3(-76, 0, -65), corre).length() < 2.0, "y en el arroyo de enfrente")
	ver(Relieve.frenar(Vector3(-84, 0, -23), corre) == corre, "sobre la ruta no hay agua")
	ver(
		(
			Relieve.frenar(Vector3(-60, 0, .6), corre) == corre
			and Relieve.frenar(Vector3(0, 0, -10), corre) == corre
			and Relieve.frenar(Vector3(-81.5, 0, -.5), corre) == corre
		),
		"ni en el lomo, ni en el playón, ni en la vega"
	)

	# 6. Las visuales: el terreno las deja pasar y nada de lo plantado las corta ni asoma en la fuga.
	for visual in Relieve.VISUALES:
		var luz := Relieve.despeje(visual[1], visual[2])
		print("  %s: despeje %.2f m" % [visual[0], luz])
		# Las de la historia (el auto, su fuga, el plano de la entrega) con sesenta centímetros de luz; las
		# del mirador a la ruta son panorama: alcanza con que pasen.
		var hace_falta := .35 if (visual[0] as String).begins_with("mirador → ruta") else .6
		ver(luz >= hace_falta, "%s pasa sobre el terreno con %.2f m" % [visual[0], luz])
	var fuga := INF
	for x in range(-93, -18):
		for medio in range(-33, 0):
			var techo := Relieve.techo_fuga(x, medio * .5)
			if techo < INF:
				fuga = minf(fuga, techo - Relieve.altura(x, medio * .5))
	ver(fuga > .6, "en toda la cuña de la fuga el terreno deja %.2f m de luz" % fuga)
	var cortan := 0
	for planta in r.plantados:
		var pie: Vector3 = planta[0]
		if pie.y + planta[1] > Relieve.techo_fuga(pie.x, pie.z) - .3:
			cortan += 1
			printerr("    asoma en la fuga: %s en %s" % [planta[3], str(pie)])
		for motivo in ["el pasillo del auto gris", "el cruce de doña Irma"]:
			if Relieve.vedado(Vector2(pie.x, pie.z), 0.0, 0.0) == motivo:
				cortan += 1
				printerr("    plantado en %s: %s en %s" % [motivo, planta[3], str(pie)])
		for visual in Relieve.VISUALES:
			var a: Vector3 = visual[1]
			var b: Vector3 = visual[2]
			var dt := Relieve._a_tramo(pie.x, pie.z, a.x, a.z, b.x, b.z)
			if dt.x < planta[2] and pie.y + planta[1] > lerpf(a.y, b.y, dt.y):
				cortan += 1
				printerr("    corta «%s»: %s en %s" % [visual[0], planta[3], str(pie)])
	ver(cortan == 0, "ninguna planta corta una visual, asoma en la fuga ni cae donde no debe (%d)" % cortan)
	for cruce: Vector3 in Rutinas.IRMA_CRUCE:
		var cerca := INF
		for planta in r.plantados:
			cerca = minf(cerca, Vector2(planta[0].x - cruce.x, planta[0].z - cruce.z).length())
		ver(cerca > 1.5, "nada plantado a menos de un metro y medio del cruce de Irma en %s (%.1f m)" % [cruce, cerca])
	# El auto gris, con la regla del juego (inquietud.a_la_vista): desde la caja, el playón y el paseo.
	# Se mide el terreno con la ruta libre. Un camión de paso puede tapar la banquina
	# durante todo el barrido. Los dos pasos de física de abajo retiran también su cuerpo.
	var espera_trafico: float = j.sonido._traffic_wait
	j.sonido._traffic_wait = INF
	j.sonido._truck.stop()
	j.acecho.banquina(false)
	j.acecho.banquina(true)
	j.acecho.estado = ""
	await physics_frame
	await physics_frame
	var auto: Vector3 = j.acecho.auto().position + Vector3.UP
	for parada in [
		["la caja", Vector3(.8, 0, 3.6)],
		["la caja, detrás del parante", Vector3(-.16, 0, 3.72)],
		["la ventanilla", Vector3(1.48, 0, -3.3)],
		["el playón", Vector3(-9, 0, 2.5)],
		["los surtidores", Vector3(2, 0, -14)],
		["el borde del playón", Vector3(-16, 0, -1.8)],
		["el portillo", Vector3(Relieve.PORTILLO.x + .4, 0, Relieve.PORTILLO.y)],
		["la subida", Vector3(-44, 0, -.4)],
		["la silleta", Vector3(-48.5, 0, -.6)],
		["el mirador", Vector3(m.x, 0, m.y)],
		["la vuelta", Vector3(-36, 0, -8)],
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
	j.acecho.banquina(false)
	j.sonido._traffic_wait = espera_trafico

	# 7. El fondo: el arroyo llega al tajamar entre los troncos, sin sacar un árbol y lejos de lo que se camina.
	ver(not j.fondo.get_script().source_code.contains("Relieve"), "fondo.gd no sabe del relieve")
	var monte: Array = Relieve.CAUCE.filter(func(p): return p.y >= 11.4)
	var eje := Relieve._suave(monte, .5)
	var cerca := {"zonas": INF, "sendero": INF, "sendero_corredor": INF, "paredon": INF, "captura": INF}
	for p in eje:
		for i in Fondo.ZONAS.size():
			var zona: Rect2 = Fondo.ZONAS[i]
			var metros := (p - p.clamp(zona.position, zona.end)).length()
			if i < 2 or not Tajamar.HONDO.grow(3.0).has_point(p):
				cerca.zonas = minf(cerca.zonas, metros)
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
	# Nada de lo plantado pasa de lo que el monte del fondo tapa desde el claro y el tajamar: nueve metros
	# y medio de punta al norte de z 11, y nada nuevo adentro del monte.
	for planta in r.plantados:
		var pie: Vector3 = planta[0]
		if pie.z > -17.0:
			ver(pie.z < 11.2, "%s de «%s» no entra al monte del fondo" % [planta[3], planta[5]])
			ver(pie.y + planta[1] < 13.8, "%s de «%s» llega a %.1f m" % [planta[3], planta[5], pie.y + planta[1]])
	# 8. Un cerco de la historia que agarra a Nico arriba del lomo lo deja en el piso, sin perderlo.
	await pararse(Vector2(m.x, m.y))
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

	# 9. El costo: pocas mallas, ninguna luz, ninguna sombra. Y las matas ralean con el perfil.
	var dibujos := 0
	var con_sombra := 0
	var luces := 0
	# Lo plantado tiene su propia cuenta (prueba_relieve_plantas).
	var plantado: Array = []
	plantado.append_array(r.plantas.solidas)
	plantado.append_array(r.plantas.mallas)
	plantado.append_array(r.plantas.sombras)
	for raiz in [r, j.cercania.sectores.bajo.raiz, j.cercania.sectores.arroyo_enfrente.raiz]:
		for n in raiz.find_children("*", "", true, false):
			if n is Light3D:
				luces += 1
			if n is GeometryInstance3D and not n in plantado:
				dibujos += 1
				if n.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
					con_sombra += 1
	print("  mallas del relieve: %d · triángulos de terreno: %d" % [dibujos, cuenta.triangulos])
	ver(
		dibujos <= 26 and luces == 0 and con_sombra == 0,
		"%d mallas, %d luces, %d con sombra" % [dibujos, luces, con_sombra]
	)
	ver(cuenta.triangulos < 28000, "terreno de %d triángulos" % cuenta.triangulos)
	r.densidad(.35)
	var ralas := 0
	for n in r._mallas_plantas:
		if n.multimesh.visible_instance_count >= 0 and n.multimesh.visible_instance_count < n.multimesh.instance_count:
			ralas += 1
	ver(ralas == r._mallas_plantas.size() and ralas > 0, "con el perfil bajo, las matas ralean (%d mallas)" % ralas)
	r.densidad(1.0)

	# El relleno del sol bajo: sólo con el sol cerca del horizonte, sólo en lo del relieve (alfa cero).
	var sol: DirectionalLight3D = j.desvio.luz.sol
	var pueblo: ShaderMaterial = j.afueras._material_pueblo()
	var giro := sol.rotation
	var prendido := sol.visible
	var energia := sol.light_energy
	r.set_process(false)
	sol.visible = true
	sol.light_energy = .9
	sol.rotation = Vector3(deg_to_rad(-40), 1.0, 0)
	sol.force_update_transform()
	r._rellenar()
	# Sin tocar nunca, el material no tiene el valor puesto: vale el del sombreador, que es cero.
	var al_sol = pueblo.get_shader_parameter("relleno")
	ver(al_sol == null or al_sol == Vector3.ZERO, "de tarde, con el sol alto, no hay relleno")
	sol.rotation = Vector3(deg_to_rad(-6), 1.0, 0)
	sol.force_update_transform()
	r._rellenar()
	var relleno: Vector3 = pueblo.get_shader_parameter("relleno")
	ver(relleno.x > .3 and relleno.x < .8, "al atardecer la ladera en sombra toma claridad (%.2f)" % relleno.x)
	sol.visible = false
	r._rellenar()
	ver(pueblo.get_shader_parameter("relleno") == Vector3.ZERO, "de noche, sin sol, tampoco: la noche queda como era")
	sol.rotation = giro
	sol.visible = prendido
	sol.light_energy = energia
	r.set_process(true)
	for nombre in r.paños:
		var tonos: PackedColorArray = r.paños[nombre].mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		ver(Array(tonos).all(func(c): return c.a == 0.0), "%s lleva el relleno" % nombre)
	var con_relleno := 0
	for lote: MeshInstance3D in j.afueras.find_children("lote_*", "MeshInstance3D", true, false):
		for tono in lote.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]:
			if tono.a < .5:
				con_relleno += 1
	ver(con_relleno == 0, "y ningún lote de los de siempre lo lleva (%d vértices)" % con_relleno)
	d.detener()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("RELIEVE | errores=", fallos)
	quit(1 if fallos else 0)
