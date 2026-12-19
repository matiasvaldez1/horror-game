extends "res://pruebas/arnes.gd"
## La agenda y los chismes del pueblo (rutinas.gd), con el motor y sin guion: Cacho está donde dice el
## aspecto de luz del tramo y sólo se arma de cerca; lo que el pueblo sabe y los corrillos llegan vacíos y
## los llena quien traiga el guion. La prueba mete un tema y un corrillo propios para ver que el motor los
## ofrece, los anota, deja oír la charla entera y la corta si Nico se arrima.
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
	d.detener()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("RUTINAS | errores=", fallos)
	quit(1 if fallos else 0)
