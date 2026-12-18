extends Node3D
const Copy = preload("res://copy.gd")
## Las manos de Nico en primera persona. Cuelgan de la cámara y se acomodan después de objetos.gd (prioridad
## de proceso más alta): toman lo que se lleva donde se lo ve (la vista de objetos.gd, así no tiemblan), se
## estiran hacia lo que se usa con las manos libres (puertas, heladeras, la caja, teclas), sostienen el pucho
## del descanso y sacan el facón del padre (facon.gd). Sin nada que hacer bajan fuera del cuadro y se apagan:
## no suman dibujo. Todo en coordenadas de la cámara: +X derecha, +Y arriba, -Z adelante.
## Cada mano mira con los dedos hacia su -Z, el dorso hacia su +Y y el pulgar hacia adentro (la derecha
## lo tiene en su -X, la izquierda en su +X).

const PIEL := "#b98669"
const NUDILLOS := "#a8765c"
## La campera de abrigo de Nico y el puño elastizado.
const MANGA := "#28303b"
const PUNO := "#1d232b"
## Dónde queda la palma respecto de la muñeca (su centro y su cara de adentro).
const PALMA := Vector3(0, -.014, -.05)
## Hasta dónde llega el brazo desde la cámara.
const BRAZO := .56
## Cuánto tarda en abrir la mano y volver después de dejar algo.
const DEJAR := .5
## El facón en el puño, con la muñeca quebrada: el cabo en la palma y la hoja casi en la línea de los dedos
## (un poco hacia el pulgar). Así las poses del facón se piensan como «hacia dónde apuntan los dedos».
const FACON_EN_MANO := Vector3(-.006, -.026, -.07)
const FACON_GIRO := -1.2
const ACERO := "#a7abab"
const FILO := "#cfd2cf"
const ASTA := "#4b3a2d"
const VIROLA := "#9c8452"
var j
var g
var derecha: Node3D
var izquierda: Node3D
var facon_vista: Node3D
var _hoja_facon: MeshInstance3D
## Por mano: las falanges y el pulgar que se cierran, lo que se ve ahora y hacia dónde iba la última pose.
var _dedos := {}
var _puntas := {}
var _pulgar := {}
var _peso := {}
var _cierre := {}
var _ultima := {}
## Gesto en curso: "tocar", "teclas", "correr", "sacar", "mostrar", "cortar", "clavar", "zafar", "guardar".
var gesto := ""
var _t := 0.0
var _dur := 0.0
var _punto := Vector3.ZERO
var _cual: Node3D
var _al_medio := Callable()
var _al_final := Callable()
## Lo que se acaba de dejar: la mano lo acompaña hasta que se apoya y se abre.
var _soltado: RigidBody3D
var _soltado_t := 0.0
## El facón queda en la mano mientras dure la amenaza (facon.gd lo guarda).
var facon_afuera := false
var _medidas := {}


func montar(juego):
	j = juego
	g = juego.g
	name = "Manos"
	process_priority = 20
	j.nico.cam.add_child(self)
	derecha = _armar(1.0)
	izquierda = _armar(-1.0)
	facon_vista = Node3D.new()
	facon_vista.name = "Facon"
	add_child(facon_vista)
	armar_facon(facon_vista)
	for m in [derecha, izquierda]:
		_peso[m] = 0.0
		_cierre[m] = .3
		_ultima[m] = _descanso(m)
		m.transform = _descanso(m)
		m.hide()
	_hoja_facon = facon_vista.get_child(0)
	facon_vista.hide()


## Una mano con su manga. `lado` 1 es la derecha y -1 la izquierda (el pulgar del lado de adentro).
func _armar(lado: float) -> Node3D:
	var m := Node3D.new()
	m.name = "Derecha" if lado > 0 else "Izquierda"
	add_child(m)
	var manga: MeshInstance3D = g.cyl(m, Vector3(0, -.004, .2), .043, .3, MANGA, 8)
	manga.rotation.x = PI / 2
	var puno: MeshInstance3D = g.cyl(m, Vector3(0, -.004, .045), .047, .034, PUNO, 8)
	puno.rotation.x = PI / 2
	g.cyl(m, Vector3(0, -.002, .014), .03, .05, PIEL, 8).rotation.x = PI / 2
	g.box(m, Vector3(0, 0, -.048), Vector3(.08, .027, .086), PIEL)
	g.box(m, Vector3(0, .012, -.086), Vector3(.077, .01, .014), NUDILLOS)
	# Cuatro dedos en dos falanges: se cierran juntos, la segunda un poco más.
	var dedos := Node3D.new()
	dedos.position = Vector3(0, 0, -.09)
	m.add_child(dedos)
	g.box(dedos, Vector3(0, 0, -.021), Vector3(.076, .022, .042), PIEL)
	var puntas := Node3D.new()
	puntas.position = Vector3(0, 0, -.042)
	dedos.add_child(puntas)
	g.box(puntas, Vector3(0, -.001, -.017), Vector3(.072, .019, .036), PIEL)
	var pulgar := Node3D.new()
	pulgar.position = Vector3(-.038 * lado, -.006, -.026)
	pulgar.rotation.y = .55 * lado
	m.add_child(pulgar)
	g.box(pulgar, Vector3(0, 0, -.026), Vector3(.023, .021, .054), PIEL)
	for n in m.find_children("*", "MeshInstance3D", true, false):
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_dedos[m] = dedos
	_puntas[m] = puntas
	_pulgar[m] = pulgar
	return m


## El facón de Osvaldo: hoja gastada de veinte centímetros, gavilán de bronce y cabo de asta. La hoja va
## hacia -X del nodo. También lo usa facon.gd para el que queda clavado en el marco.
func armar_facon(raiz: Node3D) -> Node3D:
	var hoja: MeshInstance3D = g.box(raiz, Vector3(-.152, .002, 0), Vector3(.2, .024, .0045), ACERO)
	g.box(raiz, Vector3(-.152, -.0105, 0), Vector3(.19, .004, .005), FILO)
	g.box(raiz, Vector3(-.255, -.004, 0), Vector3(.012, .014, .0045), FILO).rotation.z = -.5
	g.box(raiz, Vector3(-.048, 0, 0), Vector3(.009, .05, .013), VIROLA)
	var cabo: MeshInstance3D = g.cyl(raiz, Vector3(.012, 0, 0), .012, .11, ASTA, 8)
	cabo.rotation.z = PI / 2
	g.cyl(raiz, Vector3(-.04, 0, 0), .0135, .012, VIROLA, 8).rotation.z = PI / 2
	g.cyl(raiz, Vector3(.068, 0, 0), .0135, .01, VIROLA, 8).rotation.z = PI / 2
	for n in raiz.find_children("*", "MeshInstance3D", true, false):
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return hoja


## Fuera del cuadro, a la altura de la cadera: de acá salen y acá vuelven.
func _descanso(m: Node3D) -> Transform3D:
	var lado := 1.0 if m == derecha else -1.0
	return Transform3D(_base(Vector3(-.2 * lado, .5, -1), Vector3(.3 * lado, 1, .3)), Vector3(.24 * lado, -.52, -.2))


## Base de una mano a partir de hacia dónde apuntan los dedos y hacia dónde mira el dorso.
static func _base(dedos: Vector3, dorso: Vector3) -> Basis:
	var z := -dedos.normalized()
	var y := (dorso - z * dorso.dot(z)).normalized()
	return Basis(y.cross(z), y, z)


func ocupado() -> bool:
	return gesto in ["sacar", "cortar", "clavar", "zafar", "guardar"]


## Medio tamaño de un objeto en sus ejes, sacado de su colisión.
func medidas(b: RigidBody3D) -> Vector3:
	if _medidas.has(b):
		return _medidas[b]
	var e := Vector3(.04, .06, .04)
	for c in b.get_children():
		if c is CollisionShape3D:
			if c.shape is BoxShape3D:
				e = c.shape.size * .5
			elif c.shape is CylinderShape3D:
				e = Vector3(c.shape.radius, c.shape.height * .5, c.shape.radius)
			elif c.shape is SphereShape3D:
				e = Vector3.ONE * c.shape.radius
			break
	_medidas[b] = e
	return e


## Cuánto pesa en la mano, de 0 a 1: el mate y una lata nada, el bidón la mitad, la caja de reposición todo.
func peso(b: RigidBody3D) -> float:
	if not is_instance_valid(b) or (j.mate and b == j.mate.mate):
		return 0.0
	return clampf((b.mass - .7) / 1.5, 0.0, 1.0)


## Las dos manos para lo pesado, lo grande y las herramientas largas.
func dos_manos(b: RigidBody3D) -> bool:
	var e := medidas(b)
	return b.has_meta("pose") or b.has_meta("reposicion") or peso(b) > .45 or maxf(e.x, maxf(e.y, e.z)) > .17


# --- Gestos -------------------------------------------------------------------


## La mano libre se estira hacia `punto` (en el mundo) y vuelve. `tipo`: "tocar", "teclas" o "correr".
func alcanzar(punto: Vector3, tipo := "tocar"):
	if ocupado():
		return
	_empezar(tipo, {"tocar": .62, "teclas": .95, "correr": .8}.get(tipo, .62), _libre(), punto)


## Lo que se usa con E y las manos libres. Las personas, los animales y la bici no se tocan.
func al_usar(a: CollisionObject3D):
	if not a is Area3D or not a.is_inside_tree() or not is_instance_valid(j.nico):
		return
	for dueno in [j.gente, j.vecinos, j.perro, j.paseo]:
		if dueno and is_instance_valid(dueno) and dueno.is_ancestor_of(a):
			return
	var id := str(a.get_meta("id", ""))
	if id in ["sergio", "hombre", "mariana", "ruben", "cliente", "viajero", "ventana", "bandeja"]:
		return
	if j.nico.cam.global_position.distance_to(a.global_position) > 3.0:
		return
	var tipo := "tocar"
	if j.edificio.puertas.has(id):
		tipo = "correr"
	elif id in ["caja", "cajon", "calculadora"] or id.begins_with("radio"):
		tipo = "teclas"
	alcanzar(a.global_position, tipo)


## La mano que no lleva nada. Con algo en la derecha, la izquierda.
func _libre() -> Node3D:
	if j.objetos.mano or facon_afuera:
		return izquierda
	return derecha


func _empezar(id: String, dur: float, mano: Node3D, punto: Vector3, medio := Callable(), final := Callable()):
	# Lo que quedaba del gesto anterior se cumple igual: un corte a medias no se pierde.
	if gesto != "":
		terminar()
	gesto = id
	_t = 0.0
	_dur = dur
	_cual = mano
	_punto = punto
	_al_medio = medio
	_al_final = final


## Saca el facón de la funda en el cinto. `mostrar` lo deja en alto, a la vista, hasta que se guarde.
func sacar_facon(mostrar := false, al_final := Callable()):
	_empezar("mostrar" if mostrar else "sacar", .55, derecha, Vector3.ZERO, Callable(), al_final)
	facon_afuera = mostrar
	j.sonido.play_fx("facon_sacar", j.nico.cam.global_position)


func guardar_facon(al_final := Callable()):
	facon_afuera = false
	_empezar("guardar", .5, derecha, Vector3.ZERO, Callable(), al_final)


## Un tajo con el facón hacia `punto` (en el mundo). `al_cortar` corre cuando la hoja pasa; `al_final`, con
## el facón de nuevo en la funda.
func cortar(punto: Vector3, al_cortar := Callable(), al_final := Callable()):
	_empezar("cortar", 1.25, derecha, punto, al_cortar, al_final)
	j.sonido.play_fx("facon_sacar", j.nico.cam.global_position)


## Clava la hoja en `punto` y la suelta: el facón queda ahí (facon.gd muestra el clavado).
func clavar(punto: Vector3, al_clavar := Callable(), al_final := Callable()):
	_empezar("clavar", .95, derecha, punto, al_clavar, al_final)
	j.sonido.play_fx("facon_sacar", j.nico.cam.global_position)


## Lo agarraron de la manga izquierda: con el facón, un tajo corto sobre la tela; sin él, un tirón.
func zafar(con_facon: bool, al_medio := Callable(), al_final := Callable()):
	_empezar("zafar" if con_facon else "tiron", 1.0 if con_facon else .7, derecha, Vector3.ZERO, al_medio, al_final)
	if con_facon:
		j.sonido.play_fx("facon_sacar", j.nico.cam.global_position)


## La manga izquierda tironeada hacia adelante mientras dura el agarre (facon.gd).
var agarrada := false

# --- Tragos ------------------------------------------------------------------

## Lo que se toma de la botella o la lata, por la marca impresa (marcas.gd).
const BEBIDAS := {
	"kilmes": "birra",
	"brama": "birra",
	"lata_kilmes": "birra",
	"villa_norte": "agua",
	"villavicenzo": "agua",
	"siete_op": "gaseosa",
	"lata_cola": "gaseosa",
	"lata_spid": "gaseosa",
	"lata_esprait": "gaseosa",
	"lata_fanti": "gaseosa"
}
var _tomado := {}


func _bebida(b) -> String:
	if not is_instance_valid(b) or b.has_meta("mostrador") or b.get_meta("estante", false):
		return ""
	return BEBIDAS.get(str(b.get_meta("marca", "")), "")


func _dice(tipo: String) -> String:
	match tipo:
		"birra":
			return Copy.t("manos.trago.birra")
		"agua":
			return Copy.t("manos.trago.agua")
	return Copy.t("manos.trago.gaseosa")


## El texto de [R] con una bebida en la mano. Vacío si no se toma.
func trago(b) -> String:
	if _bebida(b) == "" or j.objetos.sorbiendo():
		return ""
	return Copy.t("manos.accion.trago")


## [R]: la botella a la boca y un trago. La primera vez de cada cosa, Nico dice algo.
func tomar(b) -> bool:
	var tipo := _bebida(b)
	if tipo == "":
		return false
	j.objetos.tomar_sorbo(
		b,
		.75,
		true,
		func(): j.sonido.play_fx("sorbo", b.global_position),
		func():
			if not _tomado.get(tipo, false):
				_tomado[tipo] = true
				j.hud.aviso(_dice(tipo), 3.2)
	)
	return true


# --- Cuadro a cuadro ----------------------------------------------------------


func _process(dt: float):
	if not j or not is_instance_valid(j.nico) or not j.nico.cam.is_inside_tree():
		return
	var cam: Camera3D = j.nico.cam
	var metas := {derecha: null, izquierda: null}
	var cierres := {derecha: .25, izquierda: .25}
	# Lo que se lleva, tomado donde se ve.
	var b = j.objetos.mano
	if b and is_instance_valid(b):
		_soltado = null
		var v: Node3D = b
		if j.objetos._vista_de == b and is_instance_valid(j.objetos._vista):
			v = j.objetos._vista
		for agarre in _agarres(b, cam.global_transform.affine_inverse() * v.global_transform):
			metas[agarre[0]] = agarre[1]
			cierres[agarre[0]] = agarre[2]
	elif _soltado and is_instance_valid(_soltado) and _soltado_t < DEJAR:
		# Acompaña lo que dejó hasta que se apoya, abre los dedos y recién ahí se va.
		_soltado_t += dt
		if _soltado.visible and _soltado.is_inside_tree():
			var abre := smoothstep(.05, .3, _soltado_t)
			for agarre in _agarres(_soltado, cam.global_transform.affine_inverse() * _soltado.global_transform):
				if _soltado_t < DEJAR * .62:
					metas[agarre[0]] = agarre[1].translated_local(Vector3(0, .03 * abre, .01 * abre))
				cierres[agarre[0]] = lerpf(agarre[2], .05, abre)
	elif j.descanso and is_instance_valid(j.descanso._pucho) and j.descanso._pucho.visible:
		# El pucho entre el índice y el mayor: la mano va debajo del filtro.
		var p: Node3D = j.descanso._pucho
		var base := _base(Vector3(-.75, .35, -1), Vector3(.25, 1, .55))
		var muneca := p.position + Vector3(.034, -.05, .052)
		if muneca.z < -.13:
			metas[derecha] = Transform3D(base, muneca)
			cierres[derecha] = .62
	if agarrada:
		var tiron := sin(Time.get_ticks_msec() * .021) * .012
		metas[izquierda] = Transform3D(
			_base(Vector3(.35, .15, -1), Vector3(-.4, 1, .2)), Vector3(-.12 + tiron, -.18, -.45 + tiron)
		)
		cierres[izquierda] = .8
	if gesto != "":
		_gestionar(dt, cam, metas, cierres)
	elif facon_afuera:
		metas[derecha] = _pose_amenaza(0.0)
		cierres[derecha] = 1.0
	for m in [derecha, izquierda]:
		var quiere: bool = metas[m] != null
		if quiere:
			_ultima[m] = metas[m]
		# Entra rápido (la mano ya está en camino) y sale un poco más lento.
		_peso[m] = move_toward(_peso[m], 1.0 if quiere else 0.0, dt * (6.5 if quiere else 3.6))
		var t := smoothstep(0.0, 1.0, _peso[m])
		m.transform = _descanso(m).interpolate_with(_ultima[m], t) if t < 1.0 else _ultima[m]
		_cierre[m] = move_toward(_cierre[m], cierres[m], dt * 5.0)
		_curvar(m, _cierre[m])
		m.visible = _peso[m] > .002
	var con_facon := facon_afuera or gesto in ["sacar", "mostrar", "cortar", "clavar", "zafar"]
	if gesto == "clavar" and _t / _dur > .5:
		con_facon = false
	if gesto == "guardar" and _t / _dur > .55:
		con_facon = false
	facon_vista.visible = con_facon and derecha.visible
	if facon_vista.visible:
		facon_vista.transform = derecha.transform * Transform3D(Basis(Vector3.UP, FACON_GIRO), FACON_EN_MANO)


func _curvar(m: Node3D, cierre: float):
	_dedos[m].rotation.x = -1.15 * cierre
	_puntas[m].rotation.x = -1.35 * cierre
	_pulgar[m].rotation.x = -.5 * cierre


## Dónde van las manos sobre lo que se lleva, con el objeto ya en coordenadas de la cámara: la palma
## contra el costado que da hacia afuera, los dedos envolviendo el frente. Devuelve [mano, pose, cierre].
func _agarres(b: RigidBody3D, ov: Transform3D) -> Array:
	var e := medidas(b)
	var lista := []
	if b.has_meta("pose"):
		# Escoba y secador: la derecha arriba en el palo, la izquierda más abajo.
		for i in 2:
			var en: Vector3 = ov * Vector3(.4 if i == 0 else .1, 0, 0)
			var lado := 1.0 if i == 0 else -1.0
			var base := _base(Vector3(-.5 * lado, .2, -1), Vector3(lado, .4, .3))
			lista.append([derecha if i == 0 else izquierda, Transform3D(base, en - base * (PALMA * 1.4)), .9])
		return lista
	var chico := maxf(e.x, e.z) < .05
	for lado in [1.0, -1.0] if dos_manos(b) else [1.0]:
		var hacia := Vector3(lado, 0, 0)
		var borde := (
			absf(ov.basis.x.dot(hacia)) * e.x + absf(ov.basis.y.dot(hacia)) * e.y + absf(ov.basis.z.dot(hacia)) * e.z
		)
		var alto := absf(ov.basis.x.y) * e.x + absf(ov.basis.y.y) * e.y + absf(ov.basis.z.y) * e.z
		# Lo grande se sostiene más abajo, casi desde la base.
		var abajo := alto * (.55 if dos_manos(b) else .15)
		var contacto := ov.origin + hacia * (borde + .008) - Vector3(0, abajo, 0)
		var base := _base(Vector3(-.42 * lado, .28, -1), Vector3(lado, .22, .05))
		var pose := Transform3D(base, contacto - base * PALMA)
		lista.append([derecha if lado > 0 else izquierda, pose, .78 if chico else (.4 if dos_manos(b) else .55)])
	return lista


## El facón en alto, con la hoja para arriba y el filo hacia afuera: que se vea por el vidrio.
func _pose_amenaza(tiembla: float) -> Transform3D:
	var pulso := sin(Time.get_ticks_msec() * .013) * .003 * (1.0 + tiembla)
	return Transform3D(_base(Vector3(-.1, 1, -.55), Vector3(.55, 0, .8)), Vector3(.17 + pulso, -.22 + pulso * .5, -.44))


## La mano a la vista, baja a la derecha, con el facón apuntando adelante.
func _pose_lista() -> Transform3D:
	return Transform3D(_base(Vector3(-.05, .2, -1), Vector3(.35, 1, .1)), Vector3(.17, -.26, -.36))


## Lo que el gesto pide en este momento.
func _gestionar(dt: float, cam: Camera3D, metas: Dictionary, cierres: Dictionary):
	_t += dt
	var u := clampf(_t / maxf(_dur, .001), 0.0, 1.0)
	var mano := _cual
	var objetivo := Vector3.ZERO
	if _punto != Vector3.ZERO:
		objetivo = cam.global_transform.affine_inverse() * _punto
		if objetivo.length() > BRAZO:
			objetivo = objetivo.normalized() * BRAZO
		objetivo.z = minf(objetivo.z, -.24)
	var lado := 1.0 if mano == derecha else -1.0
	match gesto:
		"tocar", "teclas", "correr":
			# Va (40 %), se queda (25 %) y vuelve. La palma hacia adelante, los dedos arriba.
			var ida := smoothstep(0.0, .4, u) * (1.0 - smoothstep(.65, 1.0, u))
			var base := _base(Vector3(-.15 * lado, .6, -1), Vector3(.1 * lado, .1, 1))
			var cierre := .25
			if gesto == "teclas":
				base = _base(Vector3(-.1 * lado, -.45, -1), Vector3(.1 * lado, 1, .1))
				var dedo := clampf((u - .4) / .25, 0.0, 1.0)
				objetivo.y -= absf(sin(dedo * TAU)) * .018
				cierre = .55
			elif gesto == "correr":
				objetivo.x += (smoothstep(.38, .65, u) - .5) * .1 * lado
				cierre = .4
			var muneca := objetivo - base * Vector3(0, -.014, -.11)
			metas[mano] = _descanso(mano).interpolate_with(Transform3D(base, muneca), ida)
			cierres[mano] = cierre
		"sacar", "mostrar":
			var desde := _descanso(derecha)
			var hasta := _pose_amenaza(0.0) if gesto == "mostrar" else _pose_lista()
			metas[derecha] = desde.interpolate_with(hasta, smoothstep(0.0, 1.0, u))
			cierres[derecha] = 1.0
		"guardar":
			metas[derecha] = _pose_lista().interpolate_with(_descanso(derecha), smoothstep(.1, .9, u))
			cierres[derecha] = 1.0
		"cortar":
			# Sale (25 %), pasa la hoja de derecha a izquierda sobre el punto (25 %) y vuelve a la funda.
			var arriba := objetivo + Vector3(.12, .05, .04)
			var abajo := objetivo + Vector3(-.1, -.03, .05)
			var hoja := _base(Vector3(-1, -.2, -.55), Vector3(.1, 1, .1))
			var pose := _pose_lista()
			if u < .25:
				pose = _descanso(derecha).interpolate_with(
					_pose_lista().interpolate_with(Transform3D(hoja, arriba), .6), smoothstep(0.0, .25, u)
				)
			elif u < .55:
				var pasa := smoothstep(.25, .55, u)
				pose = Transform3D(hoja, arriba.lerp(abajo, pasa))
				_medio(.4)
			else:
				var vuelve := smoothstep(.55, 1.0, u)
				pose = Transform3D(hoja, abajo).interpolate_with(_descanso(derecha), vuelve)
			metas[derecha] = pose
			cierres[derecha] = 1.0
			if j.objetos.mano:
				metas[izquierda] = null
		"clavar":
			# Hacia el marco de un empujón; la hoja queda y la mano vuelve vacía.
			var punta := _base(Vector3(-.45, -.05, -1), Vector3(.2, 1, 0))
			var cerca := objetivo + Vector3(.06, -.03, .12)
			var pose: Transform3D
			if u < .45:
				pose = _descanso(derecha).interpolate_with(Transform3D(punta, cerca), smoothstep(0.0, .45, u))
			elif u < .6:
				pose = Transform3D(punta, cerca.lerp(objetivo + Vector3(.06, -.03, .02), smoothstep(.45, .52, u)))
				_medio(.5)
			else:
				pose = Transform3D(punta, objetivo + Vector3(.06, -.03, .05)).interpolate_with(
					_descanso(derecha), smoothstep(.6, 1.0, u)
				)
			metas[derecha] = pose
			cierres[derecha] = 1.0 if u < .55 else .2
		"zafar", "tiron":
			# La izquierda tironeada; la derecha cruza por encima de la manga (con el facón) o tira para atrás.
			var manga := Vector3(-.12, -.18, -.45)
			if gesto == "zafar":
				var hoja := _base(Vector3(-1, -.2, -.35), Vector3(.1, 1, .25))
				var pose: Transform3D
				if u < .35:
					pose = _descanso(derecha).interpolate_with(
						Transform3D(hoja, manga + Vector3(.2, .06, .02)), smoothstep(0.0, .35, u)
					)
				elif u < .55:
					pose = Transform3D(
						hoja,
						(manga + Vector3(.2, .06, .02)).lerp(manga + Vector3(-.02, -.02, .02), smoothstep(.35, .55, u))
					)
					_medio(.45)
				else:
					pose = Transform3D(hoja, manga + Vector3(-.02, -.02, .02)).interpolate_with(
						_descanso(derecha), smoothstep(.55, 1.0, u)
					)
				metas[derecha] = pose
				cierres[derecha] = 1.0
			else:
				_medio(.5)
			var suelta := smoothstep(.45, 1.0, u)
			metas[izquierda] = Transform3D(
				_base(Vector3(.35, .15, -1), Vector3(-.4, 1, .2)), manga + Vector3(-.05, -.1, .12) * suelta
			)
			cierres[izquierda] = .8 * (1.0 - suelta)
	if u >= 1.0:
		var final := _al_final
		_medio(0.0)
		gesto = ""
		_al_final = Callable()
		if final.is_valid():
			final.call()


## Corre lo que el gesto tenía para la mitad (una sola vez) cuando la animación llega a `en`.
func _medio(en: float):
	if _al_medio.is_valid() and _t / maxf(_dur, .001) >= en:
		var medio := _al_medio
		_al_medio = Callable()
		medio.call()


## objetos.gd avisa: lo que se agarró y lo que se deja (con cuidado o no).
func al_agarrar(_b: RigidBody3D):
	_soltado = null


func al_soltar(b: RigidBody3D, con_cuidado: bool):
	_soltado = b if con_cuidado else null
	_soltado_t = 0.0


## De golpe, sin animación (pruebas, panel de desarrollo, reiniciar).
func terminar():
	_t = _dur
	if gesto != "":
		_medio(0.0)
		var final := _al_final
		gesto = ""
		_al_final = Callable()
		if final.is_valid():
			final.call()


func reiniciar():
	terminar()
	facon_afuera = false
	agarrada = false
	_soltado = null
	for m in [derecha, izquierda]:
		_peso[m] = 0.0
		m.hide()
	facon_vista.hide()
