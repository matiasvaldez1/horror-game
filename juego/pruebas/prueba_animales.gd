extends "res://pruebas/arnes.gd"
## Animales (animales.gd): caballos a soga, vacas del potrero, gallinas sueltas, gatos, cotorras y conejos, la
## mirada de las vacas para la tormenta, el silencio y lo que nota Chiquito. Al final, alguien que no sabe qué
## hacer camina al azar entre los animales, los palmea y los asusta: ninguno se escapa de su lugar ni queda
## flotando o roto.
const Animales = preload("res://animales.gd")
var a


func paso(segundos: float):
	for k in ceili(segundos / DT):
		if k % 6 == 0:
			j.cercania.barrer()
		a._process(DT)


func ir(p: Vector3):
	j.nico.position = Vector3(p.x, 0, p.z)
	j.nico.velocity = Vector3.ZERO
	if j.vista.get_camera_3d() != j.nico.cam:
		j.nico.cam.make_current()
	j.cercania.barrer()


func dijo(texto: String) -> bool:
	if j.hud.actual.get("texto", "") == texto:
		return true
	return j.hud.cola.any(func(c): return c.get("texto", "") == texto)


func plano(p: Vector3) -> Vector3:
	return Vector3(p.x, 0, p.z)


func trueno(cerca: bool):
	j.clima.ultima_demora = 1.5 if cerca else 15.0
	j.clima.truenos += 1


func finito(p: Vector3) -> bool:
	return is_finite(p.x) and is_finite(p.y) and is_finite(p.z)


func probar():
	await escena()
	j.gente.set_process(false)
	empezar(false)
	a = j.animales
	ver(a != null and a.get_parent() == j.mundo, "turno arma los animales")
	a.set_process(false)
	j.clima.intensidad = .3
	j.clima.meta = .3
	h.minutos = 15 * 60.0
	var c = j.cercania
	ver(c.sectores.has("caballos") and c.sectores.has("vacas") and c.sectores.has("gallinas"), "sectores diferidos")
	c.armar_pendientes()
	var caballos: Array = a.grupos.caballos.bichos
	var vacas: Array = a.grupos.vacas.bichos
	var gallinas: Array = a.grupos.gallinas.bichos
	var gatos: Array = a.grupos.gatos.bichos
	ver(caballos.size() == 2 and vacas.size() == 5 and gallinas.size() == 4 and gatos.size() == 2, "las especies")
	ver(a.arboledas.size() >= 3 and a._aves.size() == Animales.COTORRAS, "arboledas y bandada")

	# --- Rendimiento: lejos no procesan; de cerca el rig, de lejos un bulto ---
	ir(Vector3(95, 0, 120))
	ver(not a.grupos.caballos.raiz.can_process() and not a.grupos.vacas.raiz.can_process(), "lejos sin proceso")
	ver(not c.cerca(gatos[1].n), "el gato de la chacra es un actor por cercanía")
	ir(Vector3(30, 0, -45))
	ver(a.grupos.caballos.raiz.can_process(), "cerca de los caballos, procesan")
	for b in caballos + vacas:
		var piezas: Array = Animales.Cercania._geometrias(b.n)
		ver(piezas.size() <= 10, "pocas piezas por animal: %d" % piezas.size())
		var bulto: Node3D = b.n.get_node("bulto")
		ver(bulto.get_child_count() == 1 and bulto.get_child(0).visibility_range_begin == Animales.DETALLE, "bulto")
		ver(b.patas.all(func(p): return p.get_child(0).visibility_range_end == Animales.DETALLE), "patas de cerca")

	# --- Caballos: pastan a soga, miran a Nico, se espantan con el trueno y se dejan palmear ---
	paso(20)
	for b in caballos:
		ver(plano(b.n.position).distance_to(plano(b.estaca)) <= b.largo + .01, "a soga")
	var antes: int = a.cuenta.espantos
	trueno(true)
	paso(.2)
	ver(a.cuenta.espantos > antes and caballos.any(func(b): return b.estado == "espantado"), "el trueno los espanta")
	ver("animal_cascos" in a.oidos, "cascos")
	paso(8)
	ver(caballos.all(func(b): return b.estado != "espantado"), "se calman")
	for b in caballos:
		ver(plano(b.n.position).distance_to(plano(b.estaca)) <= b.largo + .01, "la soga los frena")
	var b0 = caballos[0]
	paso(10)
	ir(b0.n.global_position + Vector3(1.6, 0, 0))
	paso(4)
	ver(b0.estado == "mirar" and b0.mira != Vector3.INF, "el caballo mira a Nico")
	b0.alerta = 0.0
	usar("animal_caballo0")
	ver(dijo(Copy.t("animales.caballo_palmea")) and "animal_resoplido" in a.oidos, "palmearlo")
	j.hud.aviso("")
	a._espantar(b0, b0.n.position + Vector3(3, 0, 0))
	usar("animal_caballo0")
	ver(dijo(Copy.t("animales.caballo_espantado")), "espantado no se deja")
	j.hud.aviso("")
	paso(8)

	# --- Vacas: se arriman al alambrado si Nico está del lado de la ruta ---
	ir(Vector3(100, 0, -25))
	paso(70)
	var nico: Vector3 = j.nico.global_position
	var arrimadas := vacas.filter(
		func(b): return absf(b.n.position.z - Animales.ALAMBRADO_Z) < 1.5 and absf(b.n.position.x - nico.x) < 7.0
	)
	ver(arrimadas.size() >= 4, "se juntan contra el alambrado: %d" % arrimadas.size())
	ver(arrimadas.all(func(b): return b.mira == nico), "y lo miran")

	# --- La mirada de la tormenta: todas al mismo punto, calladas ---
	j.clima.intensidad = .95
	ir(Vector3(75, 0, -45))
	paso(80)
	ver(vacas.all(func(b): return plano(b.n.position).distance_to(Animales.TROPA) < 4.5), "amontonadas en la tormenta")
	var punto := Vector3(92, 0, -68)
	ver(a.vacas_mirar(punto, 20.0) == 5 and a.vacas_miran(), "la mirada")
	var oidos: int = a.oidos.size()
	a._mugido = 0.0
	paso(9)
	for b in vacas:
		var hacia: Vector3 = (punto - plano(b.n.global_position)).normalized()
		var frente: Vector3 = b.cabeza.global_basis.z
		frente = Vector3(frente.x, 0, frente.z).normalized()
		ver(frente.dot(hacia) > .85, "cada vaca mira el punto: %.2f" % frente.dot(hacia))
	ver(not a.oidos.slice(oidos).has("campo_vaca"), "mirando no mugen")
	paso(13)
	ver(not a.vacas_miran(), "a los veinte segundos vuelven")
	a.vacas_mirar(punto, 60.0)
	a.vacas_soltar()
	ver(not a.vacas_miran(), "soltarlas")
	j.clima.intensidad = .3

	# --- Gallinas: se alejan de Nico y de noche se guardan ---
	h.minutos = 11 * 60.0
	ir(Vector3(57.5, 0, 14.2))
	paso(.2)
	paso(3)
	var cerca_gallina := INF
	for b in gallinas:
		cerca_gallina = minf(cerca_gallina, plano(b.n.position).distance_to(plano(j.nico.position)))
	ver(cerca_gallina > 2.2 and a.cuenta.huidas > 0, "las gallinas se alejan: %.1f" % cerca_gallina)
	h.minutos = 23 * 60.0
	paso(.2)
	ver(not a.grupos.gallinas.raiz.visible, "de noche no hay gallinas sueltas")
	h.minutos = 15 * 60.0
	paso(.2)

	# --- Gatos: se suben a algo cuando Nico se acerca; con la tapa abierta bajan del contenedor ---
	var gato = gatos[0]
	ir(Vector3(14.6, 0, -9))
	ver(gato.alto and gato.n.position.y > 1.0, "el gato empieza arriba del contenedor")
	j.tareas._tapa.rotation.x = 1.2
	paso(.3)
	ver(gato.estado != "sentado" or gato.lugar != 0, "la tapa abierta lo baja")
	paso(12)
	j.tareas._tapa.rotation.x = 0.0
	var lugares: Array = Animales.GATOS[0][4]
	gato.n.position = lugares[3].p
	gato.lugar = 3
	gato.alto = false
	gato.estado = "sentado"
	gato.camino.clear()
	var saltos: int = a.cuenta.saltos
	ir(lugares[3].p + Vector3(1.5, 0, 0))
	paso(6)
	ver(gato.alto and gato.n.position.y > .9 and a.cuenta.saltos > saltos, "se sube a algo")

	# --- Cotorras: la bandada se vuela al acercarse y se posa en otra arboleda ---
	var desde: int = a.bandada.arboleda
	var centro: Vector3 = a.arboledas[desde].centro
	ir(centro + Vector3(5, 0, 2))
	paso(.1)
	ver(a.bandada.vuela and "animal_aleteo" in a.oidos, "se vuela la bandada")
	paso(16)
	ver(not a.bandada.vuela and a.bandada.arboleda != desde, "se posa en otra arboleda")
	ver(a._aves.all(func(v): return finito(v.p)), "ninguna cotorra rota")

	# --- Conejos: cruzan adelante y se meten en el pasto ---
	ir(Vector3(50, 0, 5))
	var cruzo := false
	for giro in 8:
		j.nico.cam.rotation.y = giro * TAU / 8.0
		if a.soltar_conejo():
			cruzo = true
			break
	ver(cruzo and a._conejos[0].n.visible, "un conejo cruza el camino")
	paso(8)
	ver(a._conejos.all(func(b): return not b.n.visible and b.estado == ""), "y se esconde")
	# Caminando por la calle de tierra, alguno cruza solo.
	var conejos: int = a.cuenta.conejos
	a.proximo_conejo = 5.0
	j.nico.cam.rotation.y = PI
	for k in 600:
		j.nico.position.z = 5.0 + k * DT * 1.3
		a._process(DT)
	ver(a.cuenta.conejos > conejos, "caminando aparece un conejo")

	# --- Chiquito nota la presencia; el silencio deja a todos quietos ---
	var perro = j.perro
	ir(plano(perro.raiz.global_position) + Vector3(2, 0, 0))
	perro.modo("libre")
	perro._en_boca = false
	perro._caricia = 0.0
	perro.estado = "pasear"
	a.presencia(perro.raiz.global_position + Vector3(0, 0, 8))
	ver(perro._notar_t > 0.0 and perro._alerta > 0.0, "Chiquito nota la presencia")
	ir(Vector3(30, 0, -45))
	paso(3)
	a.callar(10.0)
	paso(1.2)
	var quietos := caballos.map(func(b): return b.n.position)
	var sonidos: int = a.oidos.size()
	antes = a.cuenta.espantos
	trueno(true)
	paso(3)
	ver(a.cuenta.espantos == antes and a.oidos.size() == sonidos, "en el silencio nadie hace ruido")
	for k in caballos.size():
		ver(caballos[k].n.position.distance_to(quietos[k]) < .05, "en el silencio no se mueven")
	paso(8)

	# --- Alguien que no sabe qué hacer: camina al azar entre los animales y los molesta ---
	var azar := RandomNumberGenerator.new()
	azar.seed = 31
	var lugares_vivos := [Vector3(32, 0, -50), Vector3(100, 0, -40), Vector3(58, 0, 14), Vector3(15, 0, -6)]
	var pos: Vector3 = lugares_vivos[0]
	for k in 2400:
		if k % 300 == 0:
			pos = lugares_vivos[(k / 300) % lugares_vivos.size()]
		pos += Vector3(azar.randf_range(-1, 1), 0, azar.randf_range(-1, 1)) * .25
		if not j.afueras.dentro(pos):
			pos = lugares_vivos[(k / 300) % lugares_vivos.size()]
		j.nico.position = pos
		j.nico.cam.rotation.y = azar.randf() * TAU
		if k % 6 == 0:
			c.barrer()
		if azar.randf() < .004:
			trueno(azar.randf() < .5)
		if azar.randf() < .003:
			a.presencia(pos + Vector3(azar.randf_range(-15, 15), 0, azar.randf_range(-15, 15)))
		if azar.randf() < .002:
			a.oir(pos + Vector3(8, 0, 0), azar.randf() < .5)
		if azar.randf() < .01:
			a.accion("animal_caballo%d" % azar.randi_range(0, 1))
			j.hud.aviso("")
		if azar.randf() < .002:
			a.soltar_conejo()
		if k == 1200:
			h.minutos = 22 * 60.0
			j.clima.intensidad = .9
		a._process(DT)
	for b in caballos:
		ver(
			plano(b.n.position).distance_to(plano(b.estaca)) <= b.largo + .01 and finito(b.n.position), "caballo a soga"
		)
	for b in vacas:
		var p: Vector3 = b.n.position
		ver(Animales.POTRERO.grow(.1).has_point(Vector2(p.x, p.z)) and finito(p), "vaca en el potrero")
		for o in Animales.OBSTACULOS_POTRERO:
			ver(plano(p).distance_to(plano(o[0])) >= o[1] - .3, "ninguna vaca adentro del molino o del tanque")
	for b in gallinas:
		var p: Vector3 = b.n.position
		var adentro: bool = Animales.ZONAS_GALLINAS.any(func(z): return z.grow(.2).has_point(Vector2(p.x, p.z)))
		ver(adentro and finito(p), "gallina en su lugar")
	for b in gatos:
		var p: Vector3 = b.n.position
		var piso: float = Animales.GATOS[b.n.get_meta("gato")][2]
		var apoyado: bool = (
			absf(p.y - piso) < .05
			or Animales.GATOS[b.n.get_meta("gato")][4].any(func(l): return l.p.distance_to(p) < .3)
		)
		ver(finito(p) and (apoyado or b.estado == "saltar"), "gato apoyado en algo: %s %s" % [p, b.estado])
	ver(a._aves.all(func(v): return finito(v.p)), "bandada entera")
	print("Animales · ", fallos, " fallos · ", a.cuenta)
	await j.apagar_audio_de_prueba()
	quit(int(fallos > 0))
