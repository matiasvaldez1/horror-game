extends "res://pruebas/arnes.gd"
## Agenda de Cacho, corrillos que cambian de tema, temas que se pasan de un vecino a otro y un jugador
## que no sabe qué hacer y le habla a cualquiera sin que nada se trabe ni se mueva el objetivo.

## Un objetivo real de cada tramo, para ver que las charlas no lo mueven.
const PASOS := {
	"manana": "sergio",
	"regreso": "libro",
	"turno": "limpiar",
	"relevo": "tanques",
	"familia": "cliente",
	"comprobar": "revisar",
}
var r
var azar := RandomNumberGenerator.new()


func _initialize():
	# Sigue atada a El Desvío: fija su campaña mientras conviven los dos directores y queda a la vista.
	print("PENDIENTE corte3: la agenda por fase, la feria y las charlas de El Desvío; la adapta el paquete del fondo")
	set_meta(&"tn_campana", "desvio")
	super()


func andar(s: float):
	for k in ceili(s / DT):
		j.gente._process(DT)
		j.hud._process(DT)
		r._process(DT)


func dicho(quien: String, clave: String) -> String:
	return Copy.t("corrillo.dicho", {"quien": quien, "linea": Copy.t(clave)})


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
	empezar(false)
	r = d.vida.rutinas
	azar.seed = 662
	await physics_frame
	# Cada lugar de la agenda está en lo caminable y Cacho aparece ahí sólo de cerca.
	for lugar in r.LUGARES:
		ver(caminable(r.LUGARES[lugar][0]), "se puede parar en " + lugar)
	for f in ["manana", "turno", "familia", "comprobar"]:
		d.ir(f, PASOS[f], true)
		r.set_process(false)
		var sitio: Vector3 = r.donde()
		if sitio == Vector3.INF:
			ver(f == "comprobar" and (not r.cacho or not r.cacho.raiz.visible), "de madrugada no anda")
			continue
		j.nico.position = sitio + Vector3(60, 0, 0)
		andar(.5)
		ver(not r.cacho or not r.cacho.raiz.visible, "lejos no se arma ni se ve " + f)
		j.nico.position = sitio + Vector3(8, 0, 0)
		andar(.5)
		ver(r.cacho.raiz.visible and r.cacho.raiz.position.distance_to(sitio) < .3, "en su lugar a la hora " + f)
	r._al_cambiar(false)
	ver(not r.cacho.raiz.visible, "la cercanía lo apaga")
	var paso_inicial := "libro"
	d.ir("regreso", paso_inicial, true)
	r.set_process(false)
	# Charla propia de Cacho: lo que cuenta abre preguntas en otros.
	j.nico.position = r.donde() + Vector3(1.2, 0, .3)
	andar(.4)
	usar(r.CACHO)
	ver(j.ui.texto.text == Copy.t("cacho.saludo_plaza") and j.ui.opciones.size() == 3, "Cacho saluda según dónde está")
	resp(0)
	ver(j.ui.texto.text == Copy.t("cacho.respuesta_lobo"), "el lobo del circo")
	resp()
	usar(r.CACHO)
	ver(j.ui.opciones.has(Copy.t("cacho.pregunta_forastero")), "un tema abre el otro")
	resp(j.ui.opciones.find(Copy.t("cacho.pregunta_chata")))
	resp()
	ver(d.datos.has("nota_cacho_chata"), "Nico lo anota")
	var apuntes: Array = preload("res://libreta.gd").apuntes(d)
	ver(apuntes.any(func(n): return n[1] == Copy.t("rumor.cacho_chata")), "en la libreta")
	d.vida.calle.hablar("vec_pibe")
	ver(j.ui.opciones.has(Copy.t("nieto.pregunta_lobo")), "el pibe ya oyó lo del lobo")
	resp(j.ui.opciones.find(Copy.t("nieto.pregunta_lobo")))
	ver(j.ui.texto.text == Copy.t("nieto.respuesta_lobo"), "y lo cuenta a su manera")
	resp()
	ver(d.paso == paso_inicial, "las charlas no mueven el objetivo")
	# Elvira discute con el verdulero. Nico lo oye entero desde la vereda de enfrente.
	var f = d.feria
	f.andando = true
	f.chata.show()
	f.chata.position = Vector3(51.53, -.052, 64.8)
	f.parada = 2
	f.espera = 30.
	j.nico.position = Vector3(48., 0., 48.)
	j.vecinos._alrededor(j.nico.position)
	ver(r.presente("vec_kiosquera") and r.presente("feriante"), "los dos en el kiosco")
	andar(1.)
	ver(not r.activo.is_empty() and r.activo.id == "kiosco_feria", "empieza el corrillo")
	# Si hay un aviso en pantalla, el corrillo espera a que se lea.
	for k in 300:
		if r.linea > 0:
			break
		andar(DT)
	ver(
		j.hud.texto.text == dicho(Copy.t("feria.nombre"), "corrillo.anibal_trae_zapallo"),
		"se oye al que habla: " + j.hud.texto.text + " / " + str(r.linea)
	)
	andar(60.)
	ver(r.activo.is_empty() and int(d.datos.get("corrillo_kiosco_feria", 0)) == 5, "lo oyó entero")
	ver(f.espera > 0., "el verdulero no se fue en medio de la discusión")
	andar(5.)
	ver(r.activo.is_empty(), "no se repite")
	# Elvira y la vecina hablan de Nico. Cuando se arrima, cambian de tema.
	f.espera = 0.
	var calle = d.vida.calle
	j.gente.ubicar("vec_peaton", calle.RECADO[2], -PI / 2.)
	calle._vecina = 3
	calle.descanso = 8.
	j.nico.position = Vector3(56., 0., 63.)
	andar(4.)
	ver(not r.activo.is_empty() and r.activo.id == "kiosco_vecina", "la vecina con Elvira")
	andar(9.)
	ver(r.linea >= 2 and calle.descanso > 0., "la vecina se queda mientras habla")
	j.nico.position = Vector3(47.6, 0., 60.4)
	andar(.4)
	ver(j.hud.texto.text == dicho(Copy.t("vecina.nombre"), "corrillo.vecina_cambia_de_tema"), "cambian de tema")
	ver(int(d.leer().datos.get("corrillo_kiosco_vecina", 0)) >= 2, "recuerda lo que oyó")
	# Lo que oyó se lo puede preguntar a Elvira; antes, Elvira dice lo de siempre.
	j.vecinos._avisada = false
	usar("vec_kiosquera")
	ver(j.ui.texto.text != Copy.t("elvira.saludo_charla"), "primero lo de siempre")
	resp()
	usar("vec_kiosquera")
	ver(
		j.ui.opciones.has(Copy.t("elvira.pregunta_vecina")) and j.ui.opciones.has(Copy.t("elvira.pregunta_anibal")),
		"Elvira sabe que Nico oyó"
	)
	resp(0)
	resp()
	# Aníbal reconoce vehículos desde la segunda vez.
	f.espera = 10.
	d.datos.feriante = 0
	f.saludar()
	ver(j.ui.opciones[0] == Copy.t("feria.pregunta_chata"), "Aníbal y la chata naranja")
	resp(0)
	resp()
	f.saludar()
	ver(j.ui.opciones[0] == Copy.t("feria.pregunta_auto"), "y el auto de afuera")
	resp(0)
	resp()
	ver(d.datos.has("nota_anibal_auto"), "Nico anota el auto")
	f.saludar()
	ver(j.ui.texto.text == Copy.t("feria.otra"), "sin temas vuelve a lo de siempre")
	resp()
	f.andando = false
	f.chata.hide()
	# El mecánico sólo habla de Beto después de la cantera, y poco.
	j.vecinos._remis_charlas = 1
	d.datos.erase("cabina")
	usar("vec_mecanico")
	ver(j.ui.texto.text != Copy.t("mecanico.saludo_charla"), "antes de la cantera no cuenta nada")
	resp()
	d.datos.cabina = true
	usar("vec_mecanico")
	ver(j.ui.opciones == [Copy.t("mecanico.pregunta_chata"), Copy.t("conversacion.chau")], "reservado")
	resp(0)
	resp()
	# La plaza: el abuelo reta a Cacho. Lo que se oye ahí se le puede preguntar al abuelo.
	d.ir("pueblo", "elvira", true)
	r.set_process(false)
	j.nico.position = Vector3(63., 0., 57.)
	calle._plaza(DT, j.nico.position)
	andar(1.)
	ver(r.presente("vec_banco") and r.presente(r.CACHO), "el abuelo y Cacho en la plaza")
	ver(not r.activo.is_empty() and r.activo.id == "plaza", "discuten")
	andar(6.)
	j.nico.position = Vector3(63.2, 0., 69.6)
	andar(.4)
	ver(j.hud.texto.text == dicho(Copy.t("abuelo.nombre"), "corrillo.abuelo_cambia_de_tema"), "el abuelo disimula")
	calle.hablar("vec_banco")
	ver(j.ui.opciones.has(Copy.t("abuelo.pregunta_cacho")), "el abuelo opina de Cacho")
	resp(j.ui.opciones.size() - 1)
	# A la noche, Tito y Cacho en la puerta del club.
	d.ir("familia", "cliente", true)
	r.set_process(false)
	ver(calle.tito.raiz.visible, "Tito en el club")
	j.nico.position = Vector3(80., 0., 90.)
	andar(1.)
	ver(not r.activo.is_empty() and r.activo.id == "club", "el lobo o el zorro")
	d.ir("comprobar", "revisar", true)
	r.set_process(false)
	andar(.5)
	ver(r.activo.is_empty() and not r.cacho.raiz.visible, "de madrugada no hay nadie")
	await perdido()
	await j.apagar_audio_de_prueba()
	print("RUTINAS | fallos ", fallos)
	quit(int(fallos > 0))


## Un jugador que no sabe qué hacer: va y viene por el pueblo y le habla a quien tenga cerca,
## eligiendo cualquier cosa. Nada se traba, nada queda a medio decir y el objetivo no se mueve.
func perdido():
	var calle = d.vida.calle
	var charlas := 0
	for f in ["manana", "regreso", "turno", "relevo", "familia"]:
		d.ir(f, PASOS[f], true)
		r.set_process(false)
		for k in 14:
			j.nico.position = Vector3(azar.randf_range(40., 82.), 0., azar.randf_range(-20., 104.))
			for n in 30:
				calle._process(DT)
				j.gente._process(DT)
				j.hud._process(DT)
				r._process(DT)
			var cerca := ""
			var mejor := 9.
			for id in j.gente._actores:
				var a = j.gente._actores[id]
				if not id.begins_with("vec_") or not a.raiz.visible or not a.area or a.area.collision_layer == 0:
					continue
				var lejos: float = a.raiz.position.distance_to(j.nico.position)
				if lejos < mejor:
					mejor = lejos
					cerca = id
			if cerca == "" or j.ui.modo != "":
				continue
			j.blanco = j.gente._actores[cerca].area
			j.usar(j.blanco)
			charlas += int(j.ui.modo == "dialogo")
			var vueltas := 0
			while j.ui.modo == "dialogo" and vueltas < 8:
				j.ui.aceptada.emit(azar.randi_range(0, j.ui.opciones.size() - 1))
				vueltas += 1
			if j.lectura != "":
				j.cerrar()
			ver(j.ui.modo == "", "no queda colgado con " + cerca + " a las " + f)
		ver(d.paso == PASOS[f], "nadie le cambia el objetivo a las " + f)
	ver(charlas >= 6, "habló con varios: " + str(charlas))
	await process_frame
