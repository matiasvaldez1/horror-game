extends "res://pruebas/arnes.gd"
## La agenda y los chismes del pueblo (rutinas.gd), con el motor y sin guion: Cacho está donde dice el
## aspecto de luz del tramo y sólo se arma de cerca; lo que el pueblo sabe y los corrillos llegan vacíos y
## los llena quien traiga el guion. La prueba mete un tema y un corrillo propios para ver que el motor los
## ofrece, los anota, deja oír la charla entera y la corta si Nico se arrima.
## Y doña Irma (el actor vec_peaton): vive enfrente, sale a la galería, cruza la ruta por la tranquera de la
## estancia hasta la punta del playón y vuelve; con el pueblo dormido está adentro. Igual los cinco días.
const Tramos = preload("res://tramos.gd")
const TEMA := ["dato", "¿Y eso?", "Eso lo vi yo.", "", ""]
var r


func andar(s: float):
	for k in ceili(s / DT):
		j.gente._process(DT)
		j.hud._process(DT)
		r._process(DT)


func caminable(p: Vector3) -> bool:
	var forma := CapsuleShape3D.new()
	forma.radius = .22
	forma.height = 1.5
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = forma
	q.transform = Transform3D(Basis(), p + Vector3.UP * .85)
	q.collision_mask = 1
	return j.mundo.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func probar():
	await escena()
	j.gente.set_process(false)
	await campana(j)
	r = d.vida.rutinas
	await physics_frame
	ver(r.temas.is_empty() and r.corrillos.is_empty() and r.RUMORES.is_empty(), "sin guion no hay chismes")
	# Cada lugar de la agenda está en lo caminable y Cacho aparece ahí sólo de cerca.
	for lugar in r.LUGARES:
		ver(caminable(r.LUGARES[lugar][0]), "se puede parar en " + lugar)
	for nombre in ["tarde", "atardecer", "noche", "noche_cerrada"]:
		momento(j, nombre)
		r.set_process(false)
		var luz: String = Tramos.rasgo(d.fase, "luz")
		ver(r.lugar == r.AGENDA_LUZ.get(luz, ""), "la agenda sigue la luz en %s: %s" % [d.fase, r.lugar])
		var sitio: Vector3 = r.donde()
		if sitio == Vector3.INF:
			ver(nombre == "noche_cerrada" and (not r.cacho or not r.cacho.raiz.visible), "tarde no anda")
			continue
		j.nico.position = sitio + Vector3(60, 0, 0)
		andar(.5)
		ver(not r.cacho or not r.cacho.raiz.visible, "lejos no se arma ni se ve en " + d.fase)
		j.nico.position = sitio + Vector3(8, 0, 0)
		andar(.5)
		ver(r.cacho.raiz.visible and r.cacho.raiz.position.distance_to(sitio) < .3, "en su lugar en " + d.fase)
	r._al_cambiar(false)
	ver(not r.cacho.raiz.visible, "la cercanía lo apaga")
	# Sin temas, a Cacho no hay nada que preguntarle.
	momento(j, "tarde")
	r.set_process(false)
	j.nico.position = r.donde() + Vector3(1.2, 0, .3)
	andar(.4)
	ver(not r.hablar(r.CACHO) and j.ui.modo == "", "sin temas no se abre la charla")
	# Con un tema puesto, el motor lo ofrece, contesta y no mueve el objetivo.
	var paso: String = d.paso
	r.temas[r.CACHO] = [TEMA]
	usar(r.CACHO)
	ver(j.ui.modo == "dialogo" and j.ui.opciones.has(TEMA[1]), "ofrece el tema")
	ver(j.ui.texto.text == Copy.t("cacho.saludo_plaza"), "Cacho saluda según dónde está")
	resp(0)
	ver(j.ui.texto.text == TEMA[2], "contesta")
	resp()
	ver(j.ui.modo == "" and d.paso == paso, "las charlas no mueven el objetivo")
	ver(r.pendientes(r.CACHO).is_empty(), "lo preguntado no se vuelve a ofrecer")
	r.temas.clear()
	await irma()
	d.detener()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("RUTINAS | errores=", fallos)
	quit(1 if fallos else 0)


func plano(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func irma():
	var a = j.gente._actores[r.IRMA]
	ver(r.nombre(r.IRMA) == Copy.t("fondo.irma.nombre"), "vec_peaton es doña Irma")
	ver(not d.vida.calle.charlas.has(r.IRMA), "lo que dice doña Irma lo trae cada día, no la calle")
	ver(caminable(r.IRMA_CASA) and caminable(r.IRMA_PLAYON), "se puede parar en su galería y en la punta del playón")
	for p in r.IRMA_CRUCE:
		ver(caminable(p), "el cruce de doña Irma es caminable en " + str(p))
	ver(j.afueras.PLAYON.has_point(Vector2(r.IRMA_PLAYON.x, r.IRMA_PLAYON.z)), "llega adentro del playón")
	# La agenda es la misma los cinco días: sale mientras el pueblo no duerme y se puede andar.
	for fila in Tramos.TRAMOS:
		var id: String = fila[0]
		r.fase_actual = id
		var debe: bool = not fila[7] and fila[4] not in r.IRMA_ADENTRO
		ver(r.irma_sale() == debe, "doña Irma %s en %s" % ["sale" if debe else "no sale", id])
	momento(j, "tarde")
	r.set_process(false)
	ver(r.irma_sale() and r.irma == "", "de tarde sale; todavía nadie la vio")
	# Lejos no se la arma.
	j.nico.position = Vector3(60, 0, 60)
	andar(.6)
	ver(not a.raiz.visible and r.irma == "", "lejos no se la ve ni se la mueve")
	# Desde la estación se la ve en su galería.
	j.nico.position = Vector3(-10, 0, -14)
	andar(.6)
	ver(a.raiz.visible and r.irma == "casa", "desde el playón se la ve en la galería")
	ver(plano(a.raiz.position, r.IRMA_CASA) < .3, "frente a su puerta")
	# Cruza la ruta por la tranquera de la estancia hasta la punta del playón.
	r.irma_a("playon")
	var tranquera := []
	var antes: Vector3 = a.raiz.position
	for i in 4200:
		andar(DT)
		var ahora: Vector3 = a.raiz.position
		if (antes.z + 31.5) * (ahora.z + 31.5) < 0.0:
			tranquera.append(ahora.x)
		antes = ahora
		if r.irma == "playon":
			break
	ver(r.irma == "playon", "llega a la punta del playón: " + r.irma)
	ver(plano(a.raiz.position, r.IRMA_PLAYON) < .5, "y se queda ahí")
	ver(
		tranquera.size() == 1 and tranquera[0] > -23.6 and tranquera[0] < -20.2,
		"pasa por la tranquera: " + str(tranquera)
	)
	ver(r.presente(r.IRMA), "ahí se la puede encontrar")
	# Con un auto maniobrando no cruza.
	r.irma_a("casa")
	j.playa.moviendo = true
	for i in 900:
		andar(DT)
	ver(
		r.irma == "vuelve" and a.raiz.position.z > -19.5,
		"con algo viniendo espera en la banquina: " + str(a.raiz.position)
	)
	j.playa.moviendo = false
	tranquera.clear()
	antes = a.raiz.position
	for i in 4200:
		andar(DT)
		var ahora: Vector3 = a.raiz.position
		if (antes.z + 31.5) * (ahora.z + 31.5) < 0.0:
			tranquera.append(ahora.x)
		antes = ahora
		if r.irma == "casa":
			break
	ver(r.irma == "casa" and plano(a.raiz.position, r.IRMA_CASA) < .5, "y vuelve a su galería")
	ver(tranquera.size() == 1 and tranquera[0] > -23.6 and tranquera[0] < -20.2, "otra vez por la tranquera")
	# El día se la lleva: la agenda no la toca.
	r.ocupar_irma(true)
	j.gente.ubicar(r.IRMA, Vector3(1.4, 0, 2.6), 0.)
	andar(3.)
	ver(a.raiz.visible and plano(a.raiz.position, Vector3(1.4, 0, 2.6)) < .05, "ocupada, se queda donde la puso el día")
	r.ocupar_irma(false)
	andar(.6)
	ver(r.irma == "casa" and plano(a.raiz.position, r.IRMA_CASA) < .3, "devuelta, aparece en su galería")
	# Con el pueblo dormido está adentro.
	momento(j, "noche_cerrada")
	r.set_process(false)
	j.nico.position = Vector3(-10, 0, -14)
	andar(.6)
	ver(not r.irma_sale() and not a.raiz.visible and r.irma == "", "de noche cerrada está adentro, con la tele")
