extends Node3D
## 14:30 · La siesta. Chiquito no volvió del pueblo y Sergio manda a Nico a buscarlo.
## Pistas que se pueden perder: la pelota tirada en el atajo, lo que dicen los del pueblo (uno lo vio atrás de
## una chata naranja), ladridos lejos que se callan de golpe cuando Nico se acerca. Lo encuentra enganchado
## con una tanza en el alambrado del fondo (o, si tardó, escondido abajo del acoplado viejo) y la corta con
## el facón del padre: la primera vez que lo tiene en la mano. Las patas con tosca colorada son la pista del
## camino de la cantera. A los seis minutos sin encontrarlo, la pista se vuelve precisa; a los diez, Chiquito
## vuelve solo a la estación. Nada de esto toca el objetivo del turno.
##
## API para el director (desvio.gd): `fase(id)`, `avanzar(dt) -> bool`, `indicacion()`, `texto(id)`,
## `accion(id)`, `responder(nodo, i)`, `pendientes()`, `defensa()` (03:25, con el agarre) y `epilogo()`.
## `datos`: chiquito ("solto", "solo"), chiquito_pistas (pelota, chata, fondo, ladridos, abuelo),
## chiquito_visto ("enganchado", "escondido"), chiquito_cantera, chiquito_defendio.
const Copy = preload("res://copy.gd")
const Charlas = preload("res://charlas.gd")
## Enganchado con una tanza de pescar en el alambrado del fondo, pasando el club, del lado del pueblo.
const ENGANCHE := Vector3(88.4, 0, 133.3)
const POSTE := Vector3(88.95, 0, 134.92)
## Si tardó en llegar: se mordió la tanza y se metió abajo del acoplado viejo, con un pedazo colgando.
const ACOPLADO := Vector3(101.5, 0, 127.0)
const ESCONDITE := Vector3(101.2, 0, 127.2)
## La pelota, donde la dejó: en la huella del atajo, entre el playón y los puestos.
const PELOTA := Vector3(35.4, .05, -6.8)
## Hacia dónde sale disparando al soltarse: la calle del club, rumbo a la estación.
const SALIDA := Vector3(84.0, 0, 109.0)
## Segundos buscando antes de la pista precisa y antes de que vuelva solo.
const PISTA := 360.0
const SOLO := 600.0
## Encontrado y sin cortar: Nico insiste y, al final, la tanza cede sola.
const CEDE := 120.0
## El alambrado del fondo (afueras.gd, BORDES): pasando esta Z está la orilla de la laguna.
const ALAMBRADO := 135.0
const TESTIGOS := ["vec_corral", "vec_pibe", "vec_banco", "vec_kiosquera"]
const TANZA := "#c9c6b4"
const QUEBRACHO := "#4b3428"
const OXIDO := "#6e3d24"
## 12:00. Mariana, frente a la gomería, con la rueda de auxilio del Clio baja.
const MARIANA := Vector3(-11.4, 0, 1.6)
var j
var d
var estado := ""
var _ladrar := 6.0
var _callado := false
var _visto_t := 0.0
var _corre := 0.0
var _dijo_tosca := false
var _dijo_vuelta := false
var _tanza: MeshInstance3D
var _soga: Area3D
var _acoplado: Node3D
var _raiz: Node3D
var _rueda: Node3D
var _mariana_puesta := false


func montar(juego):
	j = juego
	d = j.desvio
	name = "Siesta"
	# Lo quieto del hallazgo va en un sector: lejos no se dibuja ni tiene cuerpos (docs/Rendimiento.md).
	_raiz = j.cercania.sector("chiquito_fondo", Rect2(80, 116, 30, 22), 60.0)
	var g = j.g
	# Un poste de quebracho suelto en el alambrado, con la tanza atada abajo.
	g.box(_raiz, POSTE + Vector3(0, .62, 0), Vector3(.13, 1.24, .13), QUEBRACHO)
	_tanza = g.box(_raiz, POSTE + Vector3(0, .3, 0), Vector3(.012, .012, 1.0), TANZA)
	_tanza.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_soga = g.action(_raiz, POSTE + Vector3(0, .35, -.3), Vector3(.5, .5, .7), "siesta_tanza", "")
	# El acoplado viejo de los tambos, sin ruedas de un lado: el escondite.
	_acoplado = Node3D.new()
	_raiz.add_child(_acoplado)
	_acoplado.position = ACOPLADO
	_acoplado.rotation.y = .35
	g.box(_acoplado, Vector3(0, .78, 0), Vector3(1.9, .08, 3.6), OXIDO)
	for lado in [-1, 1]:
		g.box(_acoplado, Vector3(.93 * lado, 1.05, 0), Vector3(.05, .5, 3.6), "#5b3a26")
		g.box(_acoplado, Vector3(0, 1.05, 1.78 * lado), Vector3(1.9, .5, .05), "#5b3a26")
	g.box(_acoplado, Vector3(0, .62, -2.3), Vector3(.1, .08, 1.3), OXIDO).rotation.x = .38
	for z in [-.9, .9]:
		g.cyl(_acoplado, Vector3(.95, .33, z), .33, .2, "#1d2024", 12).rotation.z = PI / 2
	g.cyl(_acoplado, Vector3(-.85, .2, .9), .33, .2, "#1d2024", 12).rotation = Vector3(.4, 0, 1.2)
	var choque := StaticBody3D.new()
	_acoplado.add_child(choque)
	choque.position = Vector3(0, 1.0, 0)
	g.shape(choque, Vector3(1.9, .55, 3.6))
	# La rueda de auxilio apoyada en el piso, al lado de Mariana.
	_rueda = Node3D.new()
	add_child(_rueda)
	_rueda.position = MARIANA + Vector3(.55, .29, .1)
	var goma: MeshInstance3D = j.g.cyl(_rueda, Vector3.ZERO, .29, .17, "#1d2024", 14)
	goma.rotation.z = PI / 2
	j.g.cyl(_rueda, Vector3(-.09, 0, 0), .17, .02, "#8d8e86", 12).rotation.z = PI / 2
	_rueda.hide()
	j.cercania.mirador("chiquito_fondo", Vector3(86.0, 1.6, 121.0), Vector3(89.0, .6, 133.5))
	set_process(false)


func activo() -> bool:
	return d.fase == "siesta"


func datos() -> Dictionary:
	return d.datos


func pistas() -> Dictionary:
	if not datos().has("chiquito_pistas"):
		datos().chiquito_pistas = {}
	return datos().chiquito_pistas


# --- Fases ------------------------------------------------------------------------


## El director avisa cada hora. Fuera de la siesta, Chiquito está en el playón.
func fase(id: String, siguiente := ""):
	_mariana(id == "regreso" and not datos().get("mariana_dia", false))
	if id != "siesta":
		_limpiar()
		return
	set_process(true)
	j.facon.dar()
	_callado = false
	_visto_t = 0.0
	_corre = 0.0
	_ladrar = 6.0
	var p = j.perro
	match datos().get("chiquito", ""):
		"solto", "solo":
			estado = "suelto"
			p.devolver()
		_:
			estado = "buscando"
			p.visible_en_historia = false
			if datos().has("chiquito_visto"):
				_mostrar(datos().chiquito_visto)
				estado = "visto" if siguiente == "chiquito" else "buscando"
	if datos().get("chiquito", "") == "" and not pistas().has("pelota") and j.objetos.mano != p.pelota:
		p.pelota.global_position = PELOTA
		p.pelota.linear_velocity = Vector3.ZERO
		p.pelota.angular_velocity = Vector3.ZERO
	_marcar_cortables()


func _limpiar():
	set_process(false)
	_tanza.hide()
	if estado in ["buscando", "visto", "corre"] or j.perro.afuera:
		j.perro.devolver()
	estado = ""
	_quitar_cortables()


## Dónde quedó: enganchado en el alambrado o escondido abajo del acoplado.
func _mostrar(variante: String):
	datos().chiquito_visto = variante
	var p = j.perro
	if variante == "escondido":
		p.atar(ESCONDITE, PI * .5, "echado")
	else:
		p.atar(ENGANCHE, PI * .82, "sentado")
	_tanza.show()


func _process(_dt: float):
	if not activo() or not _tanza.visible:
		return
	# La tanza va del poste al collar, o cuelga del collar si se la mordió.
	var collar: Vector3 = j.perro.cuello.global_position
	var desde := POSTE + Vector3(0, .32, 0)
	if datos().get("chiquito_visto", "") == "escondido" or estado in ["corre", "suelto"]:
		desde = collar + Vector3(.05, -.38, .12)
	if estado in ["corre", "suelto"] and datos().get("chiquito_visto", "") != "escondido":
		desde = POSTE + Vector3(0, .32, 0)
		collar = desde + Vector3(-.18, -.3, -.2)
	var largo := desde.distance_to(collar)
	if largo < .01:
		return
	_tanza.global_transform = Transform3D(Basis.looking_at(collar - desde, Vector3.UP), (desde + collar) * .5)
	_tanza.scale = Vector3(1, 1, largo)


# --- Cuadro a cuadro ----------------------------------------------------------------


## Llamado desde desvio.avanzar() en la siesta. Devuelve true si cambió de tramo.
func avanzar(dt: float) -> bool:
	var t: float = d.tiempo_paso
	var pie: Vector3 = j.nico.position
	match d.paso:
		"chiquito":
			_pelota()
			if estado == "buscando":
				var lugar := _lugar()
				var lejos := Vector2(pie.x - lugar.x, pie.z - lugar.z).length()
				if t >= SOLO:
					_volvio_solo()
					return true
				if t >= PISTA and t - dt < PISTA:
					d.aviso(Copy.t("chiquito.pista_fondo"))
				_ladridos(dt, lejos, t)
				if lejos < 40.0 and not datos().has("chiquito_visto"):
					_mostrar("enganchado" if t < PISTA else "escondido")
				if datos().has("chiquito_visto"):
					var cam: Camera3D = j.nico.cam
					var ve: bool = cam.is_position_in_frustum(lugar + Vector3.UP * .4) and lejos < 9.0
					if ve or lejos < 3.5:
						_encontrado()
			elif estado == "visto":
				_visto_t += dt
				# Lo encontró desde la orilla de la laguna: el alambrado no deja usar nada del otro lado.
				if not _dijo_vuelta and _visto_t >= 5.0 and pie.z > ALAMBRADO:
					_dijo_vuelta = true
					d.aviso(Copy.t("chiquito.del_otro_lado"))
				if _visto_t >= CEDE:
					d.aviso(Copy.t("chiquito.tanza_cede"))
					_soltar()
				elif int(_visto_t / 40.0) != int((_visto_t - dt) / 40.0):
					d.aviso(Copy.t("chiquito.empuje_cortar"))
			elif estado == "corre":
				_corriendo(dt)
		"traer":
			if estado == "corre":
				_corriendo(dt)
			if not _dijo_tosca and datos().get("chiquito_cantera", false) and t >= 2.5 and j.lectura == "":
				_dijo_tosca = true
				d.aviso(Copy.t("chiquito.barro_cantera"))
			if not j.paseo.fuera() and not j.paseo.bici.montado:
				_llegar()
				return true
	return false


func _lugar() -> Vector3:
	return ESCONDITE if datos().get("chiquito_visto", "") == "escondido" else ENGANCHE


## La pelota tirada: verla de cerca o levantarla cuenta como pista.
func _pelota():
	if pistas().has("pelota"):
		return
	var pelota: RigidBody3D = j.perro.pelota
	var cerca: bool = j.nico.position.distance_to(pelota.global_position) < 3.2
	if j.objetos.mano == pelota or (cerca and j.nico.cam.is_position_in_frustum(pelota.global_position)):
		pistas().pelota = true
		d.aviso(Copy.t("chiquito.pelota_atajo"))
		d.guardar()


## Ladridos del lado del fondo. Más cerca se callan de golpe: el silencio tiene causa (está quieto, enganchado).
func _ladridos(dt: float, lejos: float, t: float):
	_ladrar -= dt
	if lejos < 26.0:
		if not _callado:
			_callado = true
			j.clima.silencio(7.0)
			if not pistas().has("silencio"):
				pistas().silencio = true
				d.aviso(Copy.t("chiquito.se_callo"))
		if _ladrar <= 0 and lejos < 12.0:
			_ladrar = randf_range(5.0, 8.0)
			j.sonido.play_fx("perro_gemido", _lugar() + Vector3.UP * .4)
			j.hud.rotular("gemido", _lugar())
		return
	var alcance := 150.0 if t >= PISTA else 85.0
	if _ladrar > 0 or lejos > alcance:
		return
	_ladrar = randf_range(7.0, 12.0) if t < PISTA else randf_range(5.0, 8.0)
	var punto := _lugar() + Vector3.UP * .5
	if lejos > 40.0:
		j.sonido.play_fx("perro_lejos" if randf() < .5 else "perro_lejos1", punto)
		j.hud.rotular("perro_lejos", punto)
	else:
		j.sonido.play_fx("perro_ladrido%d" % randi_range(0, 3), punto)
		j.hud.rotular("ladrido", punto)
	if not pistas().has("ladridos_oidos") and lejos < alcance * .8:
		pistas().ladridos_oidos = true
		d.aviso(Copy.t("chiquito.ladridos_lejos"))


func _encontrado():
	estado = "visto"
	_visto_t = 0.0
	_dijo_vuelta = false
	var escondido: bool = datos().chiquito_visto == "escondido"
	d.aviso(Copy.t("chiquito.escondido") if escondido else Copy.t("chiquito.enganchado"))
	d.recordar = 30.0
	_marcar_cortables()
	d.guardar()


## El facón corta la tanza desde Chiquito o desde el poste (facon.gd, `cortable`).
func _marcar_cortables():
	_quitar_cortables()
	if estado != "visto":
		return
	var texto := Copy.t("chiquito.accion_cortar")
	j.facon.cortable(j.perro.area, texto, _cortar)
	j.facon.cortable(_soga, texto, _cortar)
	_soga.collision_layer = 0 if datos().get("chiquito_visto", "") == "escondido" else 2


func _quitar_cortables():
	for a in [j.perro.area, _soga]:
		if a.has_meta("facon"):
			a.remove_meta("facon")
		if a.has_meta("facon_al_cortar"):
			a.remove_meta("facon_al_cortar")
	_soga.collision_layer = 0


func _cortar() -> bool:
	if estado != "visto":
		return false
	if not datos().get("facon_usado", false):
		datos().facon_usado = true
		j.temporizador(1.1).connect(func(): d.aviso(Copy.t("chiquito.facon_del_viejo")))
	_soltar()
	return false


## Suelto: sale disparando hacia la calle del club y, ya lejos, vuelve a la estación por su cuenta.
func _soltar():
	estado = "corre"
	_corre = 0.0
	_quitar_cortables()
	datos().chiquito = "solto"
	datos().chiquito_cantera = true
	j.perro.disparar(SALIDA)
	j.sonido.play_fx("perro_ladrido_juego0", j.perro.cabeza.global_position)
	d.objetivo("traer", false)
	d.aviso(Copy.t("chiquito.sale_disparando"))


func _corriendo(dt: float):
	_corre += dt
	var p = j.perro
	var lejos: float = p.raiz.global_position.distance_to(j.nico.position)
	var visto: bool = j.nico.cam.is_position_in_frustum(p.raiz.global_position + Vector3.UP * .4)
	if (not p.corriendo() and (lejos > 12.0 or not visto)) or (_corre > 6.0 and not visto) or _corre > 16.0:
		estado = "suelto"
		_tanza.hide()
		p.devolver()


func _volvio_solo():
	datos().chiquito = "solo"
	estado = "suelto"
	_tanza.hide()
	_quitar_cortables()
	j.perro.devolver()
	j.celular.timbre()
	d.objetivo("traer", false)
	d.aviso(Copy.t("chiquito.volvio_solo"))


## De vuelta en el playón: Sergio lo recibe y empieza el turno.
func _llegar():
	j.historia.comentar(
		"sergio", Copy.t("chiquito.sergio_recibe") if datos().chiquito == "solto" else Copy.t("chiquito.sergio_solo")
	)
	var pelota: RigidBody3D = j.perro.pelota
	if j.objetos.mano != pelota and pelota.global_position.distance_to(Vector3.ZERO) > 30.0:
		pelota.global_position = j.perro.CUCHA + Vector3(.42, .05, .48)
		pelota.linear_velocity = Vector3.ZERO
	d.ir("turno", "limpiar")


# --- Lo que se mira y se usa -----------------------------------------------------------


func indicacion() -> String:
	var t: float = d.tiempo_paso
	match d.paso:
		"chiquito":
			if estado == "visto":
				return Copy.t("chiquito.objetivo_cortar")
			if t >= PISTA:
				return Copy.t("chiquito.objetivo_fondo")
			if pistas().has("chata") or pistas().has("fondo") or pistas().has("ladridos"):
				return Copy.t("chiquito.objetivo_seguir_rastro")
			if t >= 60.0:
				return Copy.t("chiquito.objetivo_preguntar")
			return Copy.t("chiquito.objetivo_buscar")
		"traer":
			return Copy.t("chiquito.objetivo_volver")
	return ""


func texto(id: String) -> String:
	if id == "mariana" and _mariana_puesta:
		return Copy.t("accion.hablar")
	if not activo():
		return ""
	if id == "sergio" and not datos().get("chiquito_sergio", false):
		return Copy.t("accion.hablar")
	if d.paso == "chiquito" and id in TESTIGOS and not pistas().has(_tema(id)):
		return Copy.t("chiquito.accion_preguntar")
	if id == "perro" and estado == "visto" and not j.facon.disponible():
		return Copy.t("chiquito.accion_cortar")
	return ""


func _tema(id: String) -> String:
	return {"vec_corral": "chata", "vec_pibe": "fondo", "vec_banco": "abuelo", "vec_kiosquera": "ladridos"}.get(id, "")


## Lo que dice cada uno, lo que anota Nico en Conversaciones y lo que queda en Pendientes.
func _dicho(tema: String) -> Array:
	match tema:
		"chata":
			return [Copy.t("chiquito.testigo_chata"), Copy.t("chiquito.nota_chata")]
		"fondo":
			return [Copy.t("chiquito.testigo_fondo"), Copy.t("chiquito.nota_fondo")]
		"abuelo":
			return [Copy.t("chiquito.testigo_abuelo"), Copy.t("chiquito.nota_abuelo")]
	return [Copy.t("chiquito.testigo_ladridos"), Copy.t("chiquito.nota_ladridos")]


func accion(id: String) -> bool:
	if id == "mariana" and _mariana_puesta:
		j.gente.mirar("mariana", j.nico.cam)
		j.historia.hablar(
			"d/mariana_dia",
			Copy.t("mariana_dia.nombre"),
			Copy.t("mariana_dia.saluda"),
			[Copy.t("mariana_dia.nico_ayuda"), Copy.t("mariana_dia.nico_gomero")],
			"mariana"
		)
		return true
	if not activo():
		return false
	if id == "sergio" and not datos().get("chiquito_sergio", false):
		datos().chiquito_sergio = true
		d.hablar(
			"siesta_sergio",
			"sergio",
			Copy.t("chiquito.sergio_pide"),
			[Copy.t("chiquito.nico_voy"), Copy.t("chiquito.nico_pregunta_si_se_fue")]
		)
		return true
	if d.paso == "chiquito" and id in TESTIGOS and not pistas().has(_tema(id)):
		_preguntar(id)
		return true
	if id in ["perro", "siesta_tanza"] and estado == "visto":
		# Sin el facón a mano (arriba de la bici): primero bajarse.
		d.aviso(Copy.t("chiquito.bajar_de_la_bici") if j.paseo.bici.montado else Copy.t("chiquito.empuje_cortar"))
		return true
	return false


func _preguntar(id: String):
	var tema := _tema(id)
	pistas()[tema] = true
	var nombre: String = d.vida.calle.charlas[id][0] if id == "vec_corral" else d.vida.rutinas.nombre(id)
	Charlas.agregar(d, "chiquito.nota_" + tema, nombre)
	d.guardar()
	var a = j.gente._actores.get(id)
	if a:
		var hacia: Vector3 = j.nico.position - a.raiz.position
		a.rumbo = atan2(hacia.x, hacia.z)
	j.historia.hablar("d/siesta_testigo", nombre, _dicho(tema)[0], [Copy.t("chiquito.nico_agradece")], id)


func responder(nodo: String, i: int):
	match nodo:
		"mariana_dia":
			j.sonido.play_fx("compresor", MARIANA + Vector3(.55, .3, .1))
			d.hablar(
				"mariana_dia2",
				"mariana",
				Copy.t("mariana_dia.se_presenta"),
				[Copy.t("mariana_dia.nico_nombre"), Copy.t("mariana_dia.nico_delfin")]
			)
		"mariana_dia2":
			# Desde acá es Mariana: a la noche lo saluda por el nombre y su desaparición es la de alguien conocido.
			datos().mariana_dia = true
			if Copy.t("mariana_dia.nota") != "":
				Charlas.agregar(d, "mariana_dia.nota", "Mariana")
			d.guardar()
			d.hablar(
				"mariana_dia3",
				"mariana",
				Copy.t("mariana_dia.despedida") if i == 0 else Copy.t("mariana_dia.delfin"),
				[Copy.t("mariana_dia.nico_chau")]
			)
		"mariana_dia3":
			_mariana(false)
			d.aviso(d.meta())
		"siesta_sergio":
			if i == 1:
				d.hablar("siesta_sergio2", "sergio", Copy.t("chiquito.sergio_con_quien"), [Copy.t("chiquito.nico_voy")])
			else:
				d.aviso(d.meta())
		"siesta_sergio2", "siesta_testigo":
			d.aviso(d.meta())


## Para la libreta (Pendientes): lo que Nico ya sabe de Chiquito.
func pendientes() -> Array:
	var filas := []
	if d.paso != "chiquito":
		return filas
	if pistas().has("pelota"):
		filas.append(Copy.t("chiquito.libreta_pelota"))
	for tema in ["chata", "fondo", "ladridos", "abuelo"]:
		if pistas().has(tema):
			filas.append(_dicho(tema)[1])
	return filas


# --- Después ---------------------------------------------------------------------


## 03:25. Si Beto agarra a Nico y Chiquito fue rescatado esa siesta, se le tira a las piernas.
## No resuelve nada: le da a Nico el mismo segundo que el facón.
func defensa():
	if datos().get("chiquito_defendio", false) or datos().get("chiquito", "") != "solto":
		return
	if not j.facon.agarrado or not j.perro.visible_en_historia:
		return
	datos().chiquito_defendio = true
	j.perro.ladrar_hacia(j.gente.posicion("hombre"), 4)
	d.aviso(Copy.t("chiquito.se_le_tira"))


## Las tarjetas del epílogo que dependen de la siesta. [hora, texto]
func epilogo() -> Array:
	if datos().get("chiquito_defendio", false):
		return [["10:20", Copy.t("epilogo.chiquito_defendio")]]
	if datos().get("chiquito", "") == "solto":
		return [["10:20", Copy.t("epilogo.chiquito_en_la_cucha")]]
	return []


# --- Mariana de día ---------------------------------------------------------------


## 12:00, frente a la gomería: la única del día que no sabe nada de Nico. Se va cuando termina la charla.
func _mariana(mostrar: bool):
	if mostrar == _mariana_puesta:
		return
	_mariana_puesta = mostrar
	_rueda.visible = mostrar
	if mostrar:
		j.gente.ubicar("mariana", MARIANA, -1.2)
	else:
		j.gente.ocultar("mariana")
