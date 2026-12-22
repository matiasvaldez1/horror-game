extends Node3D
const Copy = preload("res://copy.gd")
## Atender con las manos: lo que se saca de la cigarrera y de las heladeras, la bandeja
## de la ventanilla, la caja que marca el importe y el cajón de la plata.
## Acá está lo físico. Qué quiere el cliente y qué dice lo decide episodio.gd.

## Bandeja pasaplatos de la ventanilla: centro de la chapa y alto de su piso.
const BANDEJA := Vector3(1.48, .962, -3.82)
const BANDEJA_TAM := Vector2(.56, .3)
## Dónde se apoya lo que Nico deja y dónde queda lo que el cliente devuelve.
const LUGARES_BANDEJA := [
	Vector3(1.30, 0, -3.85),
	Vector3(1.48, 0, -3.85),
	Vector3(1.66, 0, -3.85),
	Vector3(1.39, 0, -3.75),
	Vector3(1.57, 0, -3.75)
]
## Cajón de la caja registradora: cerrado y cuánto sale.
const CAJON := Vector3(-.42, 1.095, 2.8)
const CAJON_SALE := .24
## Heladeras: centro del frente. Cada una lleva dos hojas de vidrio que corren, cada una por su riel.
const HELADERAS := [{"x": -4.24}, {"x": -3.07}]
const PUERTA_Z := -2.77
## Riel de atrás (la hoja izquierda) y de adelante (la derecha): al correrse pasan sin tocarse.
const HOJA_Z := [-2.782, -2.752]
const HOJA_TAM := Vector3(.545, 1.71, .02)
## Cuánto corre la hoja: de su mitad a la otra. Destapa la mitad del estante que se mira.
const HOJA_CORRE := .535
## Resorte de las puertas: cuánto aguantan abiertas (segundos) después de sacar algo, con Nico mirando
## para otro lado y con Nico lejos (más de RESORTE_CERCA metros del frente).
const RESORTE_SACA := .8
const RESORTE_MIRA := 1.8
const RESORTE_LEJOS := .45
const RESORTE_CERCA := 2.1
## Plano de los envases para saber cuál se mira.
const FRENTE := {"cigarrera": 4.81, "heladera": -2.87}
## Las gaseosas grandes de la heladera son de litro y medio.
const GRANDES := ["cola_coca", "esprait", "fanti", "siete_op", "toritos", "manaus"]
var j
var g
var o
var local
## Cuerpo suelto de cada lugar que alguna vez se sacó, por índice de interior.lugares.
var cuerpos := {}
var vendidos: Array[int] = []
var puertas: Array = []
var _vidrio: StandardMaterial3D
var cajon: Node3D
var cajon_area: Area3D
var cajon_abierto := false
var _cajon_meta := 0.0
var _plata_guardada: Node3D
var bandeja_area: Area3D
var cigarrera_area: Area3D
## Venta en centavos enteros: importe a marcar, plata del cliente y vuelto. Cero es que no hay venta.
var importe := 0
var marcado := false
var pago := 0
var guardado := false
var vuelto := 0
var vuelto_sacado := false
var vuelto_dado := false
var billete: RigidBody3D
var cambio: RigidBody3D
## La plata del mostrador se cobra de una vez, a diferencia de la bandeja.
var pago_en_caja := false
## Visor: lo que falta escribir tecla por tecla.
var _teclas := ""
var _tecla_t := 0.0
var _sobre: Array[RigidBody3D] = []
var _revisar := 0.0
## Segundos que cada heladera lleva sin que nadie la sostenga, y si ya se sacó algo con ella abierta.
var _lejos := [0.0, 0.0]
var _saco := [false, false]


func build(juego):
	j = juego
	g = juego.g
	o = juego.objetos
	local = juego.local
	_bandeja()
	_cajon()
	for n in HELADERAS.size():
		_puerta(n)
	cigarrera_area = g.action(
		self, Vector3(-1.33, 1.66, 4.76), Vector3(.86, .8, .1), "cigarrera", Copy.t("mostrador.accion.cigarrera")
	)
	g.fundir(self)


func _bandeja():
	# Chapa de acero sobre el antepecho, que pasa por debajo del vidrio de la ventanilla.
	var b := BANDEJA
	g.box(self, b + Vector3(0, -.004, .02), Vector3(BANDEJA_TAM.x, .008, BANDEJA_TAM.y + .04), "#8d979b", true)
	for lado in [-1, 1]:
		g.box(
			self,
			b + Vector3(lado * BANDEJA_TAM.x * .5, .012, .02),
			Vector3(.012, .03, BANDEJA_TAM.y + .04),
			"#a5aeb1",
			true
		)
	g.box(self, b + Vector3(0, .012, BANDEJA_TAM.y * .5 + .035), Vector3(BANDEJA_TAM.x, .03, .012), "#a5aeb1", true)
	g.box(self, Vector3(b.x, b.y - .035, -3.69), Vector3(.5, .055, .1), "#3b4245")
	# Del lado de afuera asoma la otra mitad, con la boca recortada en el vidrio.
	g.box(self, Vector3(b.x, b.y - .004, -4.12), Vector3(BANDEJA_TAM.x, .008, .18), "#7f888c")
	g.box(self, Vector3(b.x, b.y + .075, -4.0), Vector3(BANDEJA_TAM.x + .04, .02, .05), "#3b4245")
	for lado in [-1, 1]:
		g.box(
			self, Vector3(b.x + lado * (BANDEJA_TAM.x * .5 + .01), b.y + .035, -4.0), Vector3(.02, .08, .05), "#3b4245"
		)
	# El área es la chapa misma: lo que está apoyado encima se mira (y se agarra) antes.
	bandeja_area = g.action(
		self,
		b + Vector3(0, -.004, .02),
		Vector3(BANDEJA_TAM.x, .009, BANDEJA_TAM.y + .04),
		"bandeja",
		Copy.t("mostrador.accion.bandeja_ventanilla")
	)
	# Con un producto, apuntar al borde o a lo que ya está apoyado también es entregar.
	# La cara trasera queda dentro del local y la superior debajo de la cara del cliente.
	var entrega := Area3D.new()
	entrega.name = "EntregaBandeja"
	entrega.position = b + Vector3(0, .14, .055)
	entrega.collision_layer = j.nico.CAPA_ENTREGA
	entrega.collision_mask = 0
	entrega.monitoring = false
	entrega.set_meta("id", "bandeja")
	add_child(entrega)
	g.shape(entrega, Vector3(BANDEJA_TAM.x + .16, .44, BANDEJA_TAM.y + .16))


func _cajon():
	cajon = Node3D.new()
	add_child(cajon)
	cajon.position = CAJON
	g.box(cajon, Vector3(0, 0, .012), Vector3(.5, .084, .016), "#3f392e")
	g.box(cajon, Vector3(0, .018, .024), Vector3(.12, .012, .01), "#8c8270")
	g.box(cajon, Vector3(0, -.03, -.17), Vector3(.48, .012, .34), "#24211d")
	for x in [-.235, .235]:
		g.box(cajon, Vector3(x, 0, -.17), Vector3.ONE * .01 + Vector3(0, .05, .33), "#2f2b26")
	# Compartimentos: billetes atrás, monedas adelante.
	for i in 4:
		g.box(cajon, Vector3(-.18 + i * .12, -.005, -.24), Vector3(.006, .04, .2), "#4a443a")
	g.box(cajon, Vector3(0, -.005, -.13), Vector3(.48, .04, .006), "#4a443a")
	for i in 4:
		g.box(
			cajon,
			Vector3(-.21 + i * .12, -.018, -.24),
			Vector3(.1, .006, .14),
			["#b98a5a", "#8b6fa8", "#aa754e", "#c58f5b"][i]
		)
	for i in 5:
		g.cyl(cajon, Vector3(-.2 + i * .1, -.016, -.07), .012, .008, "#c9b26a", 8)
	_plata_guardada = Node3D.new()
	cajon.add_child(_plata_guardada)
	g.box(_plata_guardada, Vector3(.03, -.01, -.24), Vector3(.1, .008, .14), "#aa754e")
	g.box(_plata_guardada, Vector3(.03, -.005, -.24), Vector3(.04, .002, .1), "#e3c79e")
	_plata_guardada.hide()
	# El área cubre el frente y la bandeja del cajón: abierto, se apunta adentro, donde va la plata.
	cajon_area = g.action(
		cajon, Vector3(0, .01, -.14), Vector3(.5, .12, .4), "cajon", Copy.t("mostrador.accion.cajon_caja")
	)


func _puerta(n: int):
	var h: Dictionary = HELADERAS[n]
	if _vidrio == null:
		_vidrio = StandardMaterial3D.new()
		_vidrio.albedo_color = Color(.72, .86, .95, .13)
		_vidrio.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_vidrio.roughness = .08
		_vidrio.metallic = .3
	# Los rieles, arriba y abajo, van de punta a punta del frente.
	for y in [.192, 1.947]:
		g.box(self, Vector3(h.x, y, -2.7675), Vector3(1.142, .04, .065), "#20282a")
	var t := HOJA_TAM
	var hojas: Array[Node3D] = []
	for k in 2:
		var hoja := Node3D.new()
		add_child(hoja)
		hoja.position = Vector3(_hoja_x(n, k, false), 1.07, HOJA_Z[k])
		var v: MeshInstance3D = g.box(hoja, Vector3.ZERO, Vector3(t.x - .068, t.y - .068, .006), "#c8e4f0")
		v.material_override = _vidrio
		v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for lado in [-1, 1]:
			g.box(hoja, Vector3(lado * (t.x - .035) * .5, 0, 0), Vector3(.035, t.y, t.z), "#2c3436")
			g.box(hoja, Vector3(0, lado * (t.y - .035) * .5, 0), Vector3(t.x - .07, .035, t.z), "#2c3436")
		# Uñero embutido en el parante de afuera: una manija saliente se llevaría puesta la otra hoja.
		var afuera := -1.0 if k == 0 else 1.0
		g.box(hoja, Vector3(afuera * (t.x - .035) * .5, .03, t.z * .5), Vector3(.018, .34, .004), "#b9c2c4")
		hojas.append(hoja)
	puertas.append({"hojas": hojas, "abierta": false, "mitad": 1})
	# Los estantes, detrás del vidrio: con la puerta cerrada se abre, con la puerta abierta se saca.
	g.action(
		self,
		Vector3(h.x, 1.11, -2.84),
		Vector3(1.1, 1.92, .08),
		"heladera" + str(n),
		Copy.t("mostrador.accion.heladera")
	)


func es_heladera(id: String) -> bool:
	return id.begins_with("heladera")


## Índice de heladera de un área, o -1.
func heladera_de(id: String) -> int:
	return int(id.trim_prefix("heladera")) if es_heladera(id) else -1


func abierta(n: int) -> bool:
	return puertas[n].abierta


## Centro de la hoja `k` (0 la izquierda, 1 la derecha), en su lugar o corrida sobre la otra mitad.
func _hoja_x(n: int, k: int, corrida: bool) -> float:
	var lado := -1.0 if k == 0 else 1.0
	return HELADERAS[n].x + lado * (HOJA_CORRE * .5 - (HOJA_CORRE if corrida else 0.0))


## La mitad (0 izquierda, 1 derecha) quedó sin vidrio adelante: se puede sacar y devolver.
func destapada(n: int, mitad: int) -> bool:
	return puertas[n].abierta and puertas[n].mitad == mitad


func _mitad_de(n: int, x: float) -> int:
	return 0 if x < HELADERAS[n].x else 1


## La mitad que le interesa a Nico: la del envase que tiene en la mano, la del que mira o la de la mirada.
func _mitad_mirada(n: int) -> int:
	var id := "heladera" + str(n)
	if en_mano_de(id):
		return _mitad_de(n, local.lugares[o.mano.get_meta("lugar")].pos.x)
	var i := apuntado(id)
	if i >= 0:
		return _mitad_de(n, local.lugares[i].pos.x)
	var punto := _punto_mirado(FRENTE.heladera)
	return _mitad_de(n, punto.x) if punto != Vector3.INF else puertas[n].mitad


## Corre el vidrio para destapar una mitad. Si estaba destapada la otra, las dos hojas se cruzan.
func abrir_mitad(n: int, mitad: int):
	if destapada(n, mitad):
		return
	puertas[n].abierta = true
	puertas[n].mitad = mitad
	_corrio(n)


func alternar(n: int):
	if puertas[n].abierta:
		puertas[n].abierta = false
		_corrio(n)
	else:
		abrir_mitad(n, _mitad_mirada(n))


func _corrio(n: int):
	_saco[n] = false
	_lejos[n] = 0.0
	j.sonido.play_fx(
		"mostrador_heladera_abre" if puertas[n].abierta else "mostrador_heladera_cierra",
		Vector3(HELADERAS[n].x, 1.1, PUERTA_Z)
	)


## Dónde corta la mirada el plano de los envases, o Vector3.INF si no llega.
func _punto_mirado(z: float) -> Vector3:
	var cam: Camera3D = j.nico.cam
	var dir := -cam.global_basis.z
	if absf(dir.z) < .05:
		return Vector3.INF
	var t := (z - cam.global_position.z) / dir.z
	if t < 0.0 or t > 2.6:
		return Vector3.INF
	return cam.global_position + dir * t


## Lugar lleno que se mira en la cigarrera o la heladera, o -1.
func apuntado(id: String) -> int:
	var zona := "cigarrera" if id == "cigarrera" else id
	var punto := _punto_mirado(FRENTE["cigarrera" if id == "cigarrera" else "heladera"])
	if punto == Vector3.INF:
		return -1
	var mejor := -1
	var cerca := 1e9
	for i in local.lugares.size():
		var l: Dictionary = local.lugares[i]
		if l.zona != zona or not l.lleno:
			continue
		var ancho := .036 if zona == "cigarrera" else (.032 if str(l.marca).begins_with("lata_") else .062)
		var alto := .07 if zona == "cigarrera" else (.068 if str(l.marca).begins_with("lata_") else .19)
		var d: Vector3 = punto - l.pos
		if absf(d.x) > ancho or absf(d.y) > alto:
			continue
		var q := d.x * d.x + d.y * d.y
		if q < cerca:
			cerca = q
			mejor = i
	if mejor >= 0 and str(local.lugares[mejor].marca).begins_with("lata_"):
		# De una pila de latas sale la de arriba.
		var base: Vector3 = local.lugares[mejor].pos
		for i in local.lugares.size():
			var l: Dictionary = local.lugares[i]
			if (
				l.zona == zona
				and l.lleno
				and absf(l.pos.x - base.x) < .01
				and absf(l.pos.z - base.z) < .01
				and l.pos.y > local.lugares[mejor].pos.y + .05
			):
				mejor = i
	return mejor


func nombre_marca(m: String) -> String:
	var n: String = g.marca(m).nombre
	return Copy.t("mostrador.marca_grande", {"marca": n}) if m in GRANDES else n


## El cuerpo suelto de un lugar. Se arma la primera vez que se saca.
func cuerpo(i: int) -> RigidBody3D:
	if cuerpos.has(i):
		return cuerpos[i]
	var l: Dictionary = local.lugares[i]
	var m: String = l.marca
	var color: String = g.marca(m).color
	var b: RigidBody3D
	if l.zona == "cigarrera":
		b = o.nuevo(
			"lugar" + str(i),
			nombre_marca(m),
			l.pos - Vector3(0, .044, 0),
			"caja",
			Vector3(.056, .088, .023),
			color,
			.03,
			"carton"
		)
	elif m.begins_with("lata_"):
		b = o.nuevo(
			"lugar" + str(i),
			nombre_marca(m),
			l.pos - Vector3(0, .061, 0),
			"lata",
			Vector3(.033, .122, .033),
			color,
			.36,
			"lata"
		)
	else:
		var vidrio: bool = m in ["kilmes", "brama"]
		b = o.nuevo(
			"lugar" + str(i),
			nombre_marca(m),
			l.pos - Vector3(0, .149, 0),
			"botella",
			Vector3(.051, .34, .051),
			color,
			1.6,
			"vidrio" if vidrio else "plastico",
			vidrio
		)
		b.set_meta("parado", true)
	o._impreso(b, m)
	b.set_meta("lugar", i)
	b.set_meta("marca", m)
	b.set_meta("mostrador", true)
	cuerpos[i] = b
	return b


func _guardar(b: RigidBody3D):
	if o.mano == b:
		o.soltar(false)
	b.hide()
	b.freeze = true
	b.collision_layer = 0
	b.collision_mask = 0
	b.linear_velocity = Vector3.ZERO
	b.angular_velocity = Vector3.ZERO


func _mostrar(b: RigidBody3D):
	b.show()
	b.freeze = false
	b.collision_layer = o.CAPA
	b.collision_mask = 1 | o.CAPA
	b.linear_velocity = Vector3.ZERO
	b.angular_velocity = Vector3.ZERO
	b.sleeping = false


## Saca el envase del lugar a la mano: el hueco queda vacío.
func sacar(i: int):
	if i < 0:
		return
	var b := cuerpo(i)
	local.ver_lugar(i, false)
	b.transform = o._inicio[b]
	_mostrar(b)
	o.agarrar(b)
	# Con la botella en la mano, el resorte cierra la puerta de la heladera.
	var n := heladera_de(str(local.lugares[i].zona))
	if n >= 0:
		_saco[n] = true
		_lejos[n] = 0.0


## Lo vuelve a su lugar en el estante o la heladera.
func devolver(b: RigidBody3D):
	var i: int = b.get_meta("lugar", -1)
	if i < 0:
		return
	_guardar(b)
	local.ver_lugar(i, true)
	j.sonido.play_fx("soltar", local.lugares[i].pos)


func en_mano_de(zona: String) -> bool:
	var b: RigidBody3D = o.mano
	if b == null or not b.has_meta("lugar"):
		return false
	return str(local.lugares[b.get_meta("lugar")].zona).begins_with(zona)


## --- Bandeja ---------------------------------------------------------------


func _en_bandeja(p: Vector3) -> bool:
	return (
		absf(p.x - BANDEJA.x) < BANDEJA_TAM.x * .5 + .02
		and absf(p.z - BANDEJA.z) < BANDEJA_TAM.y * .5 + .04
		and p.y > BANDEJA.y - .03
		and p.y < BANDEJA.y + .3
	)


## Lo que está apoyado en la bandeja, quieto y fuera de la mano.
func en_bandeja() -> Array[RigidBody3D]:
	return _sobre.duplicate()


func _libre_en_bandeja() -> Vector3:
	for p in LUGARES_BANDEJA:
		var ocupado := false
		for b in _sobre:
			if Vector2(b.global_position.x - p.x, b.global_position.z - p.z).length() < .1:
				ocupado = true
		if not ocupado:
			return p
	return LUGARES_BANDEJA[1]


func apoyar(b: RigidBody3D, p: Vector3):
	var yaw: float = o._yaw(b.global_basis)
	b.global_transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, BANDEJA.y + o._alto(b) * .5 + .004, p.z))
	b.linear_velocity = Vector3.ZERO
	b.angular_velocity = Vector3.ZERO
	b.sleeping = false
	if not _sobre.has(b):
		_sobre.append(b)


## Nico deja lo que tiene en la mano en la bandeja, derecho y en un lugar libre.
func dejar(b: RigidBody3D):
	if b == null:
		return
	o.soltar(false)
	apoyar(b, _libre_en_bandeja())
	j.sonido.play_fx("papel" if b.has_meta("plata") else "soltar", b.global_position)


## El cliente lo empuja de vuelta para el lado de Nico, a un lugar libre del borde.
func empujar(b: RigidBody3D):
	var z := BANDEJA.z + BANDEJA_TAM.y * .5 - .04
	var x := b.global_position.x
	var libres: Array[float] = []
	for k in 5:
		var cx: float = BANDEJA.x + (k - 2) * .1
		var ocupado := false
		for otro in _sobre:
			if otro != b and Vector2(otro.global_position.x - cx, otro.global_position.z - z).length() < .09:
				ocupado = true
		if not ocupado:
			libres.append(cx)
	if not libres.is_empty():
		libres.sort_custom(func(a, c): return absf(a - x) < absf(c - x))
		x = libres[0]
	apoyar(b, Vector3(x, 0, z))
	j.sonido.play_fx("soltar", b.global_position)


## El cliente se lleva lo que está en la bandeja.
func llevar(b: RigidBody3D):
	_sobre.erase(b)
	_guardar(b)
	if b.has_meta("lugar") and not vendidos.has(b.get_meta("lugar")):
		vendidos.append(b.get_meta("lugar"))
	if b == cambio:
		vuelto_dado = true


## --- Caja y cajón -----------------------------------------------------------


## Abre una venta: a partir de ahora la caja ofrece marcar el importe.
func abrir_venta(centavos: int):
	importe = centavos
	marcado = false
	pago = 0
	guardado = false
	vuelto = 0
	vuelto_sacado = false
	vuelto_dado = false


func cerrar_venta():
	if pago_en_caja:
		_guardar(billete)
		if marcado:
			local.visor.text = pesos_texto(importe)
		pago_en_caja = false
		_teclas = ""
		if cajon_abierto:
			cerrar_cajon()
	importe = 0
	marcado = false
	# Si se fue sin esperar el vuelto, el cajón ya no lo ofrece. Su billete igual va al cajón.
	vuelto = 0
	vuelto_sacado = false


func cobrado() -> bool:
	return importe > 0 and guardado and (vuelto <= 0 or vuelto_dado)


## El billete se deja donde está el cliente. En el mostrador forma parte de la venta.
func pagar(centavos: int, en_caja := false):
	pago_en_caja = en_caja
	pago = centavos
	vuelto = maxi(0, pago - importe)
	if billete == null:
		billete = o.nuevo(
			"billete",
			Copy.t("objeto.billete", {"pesos": pesos_texto(pago).trim_suffix(",00")}),
			LUGARES_BANDEJA[1],
			"caja",
			Vector3(.15, .004, .066),
			"#9bb4a3" if en_caja else "#aa754e",
			.01,
			"carton"
		)
		g.box(billete, Vector3(-.035, .0025, 0), Vector3(.05, .001, .05), "#e3c79e")
		g.box(billete, Vector3(.05, .0025, .018), Vector3(.03, .001, .012), "#5f3a28")
		g.label(billete, "10", Vector3(.05, .0035, -.012), .025, "#4a2f25").rotation.x = -PI / 2
		billete.set_meta("plata", "pago")
		billete.set_meta("mostrador", true)
	_mostrar(billete)
	for n in billete.get_children():
		if n is Label3D:
			n.text = str(pago / 100)
	var nombre := Copy.t("objeto.billete", {"pesos": pesos_texto(pago).trim_suffix(",00")})
	billete.set_meta("nombre", nombre)
	billete.set_meta("prompt", Copy.t("objeto.agarrar", {"cosa": nombre}))
	if en_caja:
		billete.freeze = true
		# Capa de interacción, fuera de los objetos que se levantan.
		billete.collision_layer = 2
		billete.collision_mask = 0
		billete.set_meta("prompt", Copy.t("martes.accion.cobrar"))
		billete.global_transform = Transform3D(Basis(Vector3.UP, .13), Vector3(-1.2, 1.017, 2.28))
	else:
		apoyar(billete, LUGARES_BANDEJA[1])
	j.sonido.play_fx("papel", billete.global_position)


func cobrar_en_caja():
	if not pago_en_caja or marcado:
		return
	marcar()
	guardar_plata(billete)
	vuelto_dado = true


func marcar():
	marcado = true
	_teclas = str(importe).pad_zeros(3)
	_tecla_t = 0.0
	local.visor.text = ""


func abrir_cajon():
	cajon_abierto = true
	_cajon_meta = CAJON_SALE


func cerrar_cajon():
	cajon_abierto = false
	_cajon_meta = 0.0
	j.sonido.play_fx("mostrador_cajon", CAJON)


func guardar_plata(b: RigidBody3D):
	_sobre.erase(b)
	_guardar(b)
	guardado = true
	_plata_guardada.show()
	j.sonido.play_fx("papel", cajon.global_position)


func sacar_vuelto():
	if cambio == null:
		cambio = o.nuevo(
			"vuelto",
			Copy.t("objeto.vuelto", {"pesos": pesos_texto(vuelto).trim_suffix(",00")}),
			cajon.global_position,
			"caja",
			Vector3(.14, .01, .064),
			"#87a2be",
			.02,
			"carton"
		)
		# Dos pesos en papel, un peso bimetálico y monedas de 25 y 5 centavos.
		g.label(cambio, "2", Vector3(-.05, .006, 0), .015, "#25384f").rotation.x = -PI / 2
		g.cyl(cambio, Vector3(.045, .006, -.012), .012, .002, "#bdc2c9", 12)
		g.cyl(cambio, Vector3(.045, .007, -.012), .008, .001, "#c9b26a", 12)
		g.cyl(cambio, Vector3(.018, .006, .008), .011, .002, "#c9b26a", 10)
		g.cyl(cambio, Vector3(-.008, .006, -.005), .0085, .002, "#c9b26a", 10)
		cambio.set_meta("plata", "vuelto")
		cambio.set_meta("mostrador", true)
	cambio.global_position = cajon.global_position + Vector3(0, .05, -.1)
	_mostrar(cambio)
	vuelto_sacado = true
	o.agarrar(cambio)
	j.sonido.play_fx("papel", cajon.global_position)


static func pesos_texto(centavos: int) -> String:
	return "%d,%02d" % [centavos / 100, centavos % 100]


## --- Lo que ofrece cada cosa del mostrador ---------------------------------


func _clima() -> bool:
	var h = j.historia
	return h.activo and h.sin_aviso()


func _id(blanco) -> String:
	if pago_en_caja and blanco == billete:
		return "caja"
	if blanco == null or not (blanco is Area3D):
		return ""
	var id := str(blanco.get_meta("id", ""))
	# Con el cajón afuera, mirar la caja es mirar el cajón: si no, [E] soltaba la plata sobre la máquina.
	if id == "caja" and cajon_abierto:
		return "cajon"
	return id


## Texto de [E] para lo que se mira con lo que hay en la mano. Vacío si no le toca al mostrador.
func accion(mano: RigidBody3D, blanco) -> String:
	var id := _id(blanco)
	if pago_en_caja and id in ["caja", "cajon"]:
		return Copy.t("martes.accion.cobrar") if not marcado else ""
	if id == "cigarrera":
		if mano:
			return Copy.t("mostrador.accion.devolver_cigarrera") if en_mano_de("cigarrera") else ""
		var i := apuntado(id)
		return Copy.t("objeto.agarrar", {"cosa": nombre_marca(local.lugares[i].marca)}) if i >= 0 else ""
	if es_heladera(id):
		var n := heladera_de(id)
		if not destapada(n, _mitad_mirada(n)):
			return Copy.t("mostrador.accion.abrir_heladera")
		if mano:
			return Copy.t("mostrador.accion.devolver_heladera") if en_mano_de(id) else ""
		var i := apuntado(id)
		return (
			Copy.t("objeto.agarrar", {"cosa": nombre_marca(local.lugares[i].marca)})
			if i >= 0
			else Copy.t("mostrador.accion.cerrar_heladera")
		)
	if id in ["bandeja", "ventana"]:
		return Copy.t("mostrador.accion.dejar_bandeja") if mano and not mano.has_meta("pose") and not _clima() else ""
	if id == "cajon":
		if cajon_abierto:
			if mano and mano.get_meta("plata", "") == "pago":
				return Copy.t("mostrador.accion.guardar_plata_cajon")
			if mano == null and vuelto > 0 and not vuelto_sacado and pago > 0:
				return Copy.t("mostrador.accion.sacar_vuelto", {"pesos": pesos_texto(vuelto).trim_suffix(",00")})
			return Copy.t("mostrador.accion.cerrar_cajon")
		if importe > 0 and not marcado:
			return marcar_texto()
		if importe > 0 or _plata_suelta(mano):
			return Copy.t("mostrador.accion.abrir_cajon")
		return ""
	if id == "caja" and importe > 0 and not marcado:
		return marcar_texto()
	if id == "caja" and importe <= 0 and _plata_suelta(mano):
		return Copy.t("mostrador.accion.abrir_cajon")
	return ""


## El billete de una venta ya cerrada que quedó sin guardar, en la mano.
func _plata_suelta(mano: RigidBody3D) -> bool:
	return mano != null and mano == billete and not guardado


func marcar_texto() -> String:
	return Copy.t("mostrador.accion.marcar", {"pesos": pesos_texto(importe).trim_suffix(",00")})


## Con algo en la mano, lo del mostrador que no hace nada con [E] no lo ofrece.
func bloquea(mano: RigidBody3D, blanco) -> bool:
	var id := _id(blanco)
	if mano == null or accion(mano, blanco) != "":
		return false
	return id in ["cigarrera", "bandeja", "cajon"] or es_heladera(id)


## Ayuda sin [E]: qué es lo que se mira cuando no hay nada para hacer.
func indicio(mano: RigidBody3D, blanco) -> String:
	var id := _id(blanco)
	if id == "" or accion(mano, blanco) != "":
		return ""
	if id == "cigarrera":
		return "" if mano else Copy.t("mostrador.accion.cigarrera")
	if es_heladera(id):
		return "" if mano else Copy.t("mostrador.accion.heladera")
	if id == "bandeja":
		return "" if mano else Copy.t("mostrador.accion.bandeja_ventanilla")
	if id == "cajon":
		return "" if mano else Copy.t("mostrador.ayuda.cajon")
	return ""


func ejecutar(mano: RigidBody3D, blanco):
	var id := _id(blanco)
	if pago_en_caja and id in ["caja", "cajon"]:
		cobrar_en_caja()
		return
	if id == "cigarrera" or es_heladera(id):
		var n := heladera_de(id)
		if n >= 0 and not destapada(n, _mitad_mirada(n)):
			abrir_mitad(n, _mitad_mirada(n))
		elif mano:
			if en_mano_de(id):
				devolver(mano)
		else:
			var i := apuntado(id)
			if i >= 0:
				sacar(i)
			elif es_heladera(id):
				alternar(heladera_de(id))
	elif id in ["bandeja", "ventana"]:
		dejar(mano)
	elif id == "cajon":
		if cajon_abierto:
			if mano and mano.get_meta("plata", "") == "pago":
				guardar_plata(mano)
			elif mano == null and vuelto > 0 and not vuelto_sacado and pago > 0:
				sacar_vuelto()
			else:
				cerrar_cajon()
		elif importe <= 0:
			if _plata_suelta(mano):
				abrir_cajon()
				j.sonido.play_fx("caja", CAJON)
		elif not marcado:
			marcar()
		else:
			abrir_cajon()
			j.sonido.play_fx("caja", CAJON)
	elif id == "caja":
		if importe <= 0:
			if _plata_suelta(mano):
				abrir_cajon()
				j.sonido.play_fx("caja", CAJON)
		else:
			marcar()


## --- Cada cuadro -----------------------------------------------------------


func _physics_process(dt: float):
	# La plata del pago que cae adentro del cajón abierto queda guardada, aunque no se haya usado [E].
	if cajon_abierto and not guardado and billete and billete.visible and billete != o.mano:
		if _adentro_del_cajon(billete):
			guardar_plata(billete)
	# El vuelto soltado adentro del cajón abierto vuelve al cajón: no tiene piso donde apoyarse.
	if cajon_abierto and cambio and cambio.visible and cambio != o.mano and _adentro_del_cajon(cambio):
		_guardar(cambio)
		vuelto_sacado = false
		j.sonido.play_fx("papel", cajon.global_position)
	# Cajón: sale y entra con un tirón corto.
	var z := cajon.position.z - CAJON.z
	if absf(z - _cajon_meta) > .001:
		cajon.position.z = CAJON.z + move_toward(z, _cajon_meta, dt * (1.6 if cajon_abierto else 2.2))
	# Visor: el importe aparece tecla por tecla y al final abre el cajón.
	if _teclas != "":
		_tecla_t -= dt
		if _tecla_t <= 0.0:
			_tecla_t = .13
			if _teclas.length() == 2:
				local.visor.text += ","
			local.visor.text += _teclas[0]
			_teclas = _teclas.substr(1)
			j.sonido.play_fx("tecla", Vector3(-.48, 1.27, 2.55))
			if _teclas == "":
				local.visor.text = pesos_texto(importe)
				abrir_cajon()
				j.sonido.play_fx("caja", CAJON)
	# Puertas de las heladeras: corren suave y el resorte las cierra solas, como las de verdad. Aguantan
	# abiertas mientras Nico la mira de cerca; después de sacar algo, al soltarla o al alejarse se cierran.
	var apunta := heladera_de(_id(j.blanco)) if is_instance_valid(j.blanco) else -1
	for n in puertas.size():
		var p: Dictionary = puertas[n]
		for k in 2:
			var hoja: Node3D = p.hojas[k]
			hoja.position.x = move_toward(hoja.position.x, _hoja_x(n, k, destapada(n, k)), dt * 1.7)
		if not p.abierta:
			continue
		# Reponer la heladera la sostiene abierta: el hueco está adentro.
		if n == 1 and j.tareas._reponiendo == "hueco_gaseosas":
			_lejos[n] = 0.0
			continue
		var cerca: bool = j.nico.position.distance_to(Vector3(HELADERAS[n].x, 0, PUERTA_Z)) < RESORTE_CERCA
		var sostiene: bool = cerca and apunta == n and not _saco[n]
		_lejos[n] = 0.0 if sostiene else _lejos[n] + dt
		var aguanta := RESORTE_LEJOS if not cerca else (RESORTE_SACA if _saco[n] else RESORTE_MIRA)
		if _lejos[n] > aguanta:
			alternar(n)
	# Reponer la heladera abre la puerta: el hueco está adentro.
	if j.tareas._reponiendo == "hueco_gaseosas":
		abrir_mitad(1, _mitad_de(1, j.tareas.HUECOS.hueco_gaseosas.area.x))
	_revisar -= dt
	if _revisar > 0.0:
		return
	_revisar = .15
	var antes := _sobre.duplicate()
	_sobre.clear()
	for b in o.lista:
		if b == o.mano or not b.visible or b.freeze:
			continue
		if _en_bandeja(b.global_position) and b.linear_velocity.length() < .25:
			_sobre.append(b)
	# Lo que salió de la bandeja vuelve a ser nuevo para el cliente.
	for b in antes:
		if not _sobre.has(b):
			for clave in ["visto", "aceptado", "devuelto"]:
				b.remove_meta(clave)


func _adentro_del_cajon(b: RigidBody3D) -> bool:
	var adentro := cajon.to_local(b.global_position)
	return absf(adentro.x) < .26 and adentro.z > -.36 and adentro.z < .04 and absf(adentro.y) < .12


## Lo que se cayó del mapa vuelve a su lugar, y la plata, a la bandeja.
func rescatar(b: RigidBody3D):
	if b.has_meta("lugar"):
		devolver(b)
	else:
		apoyar(b, _libre_en_bandeja())


## Al empezar una escena del panel o reiniciar objetos: todo lleno, cerrado y sin venta.
func reiniciar(vender: Array = []):
	if o.mano and o.mano.has_meta("mostrador"):
		o.soltar(false)
	vendidos.clear()
	for i in cuerpos:
		_guardar(cuerpos[i])
	for i in local.lugares.size():
		var vendido: bool = vender.has(i)
		if vendido:
			vendidos.append(i)
		if local.lugares[i].lleno == vendido:
			local.ver_lugar(i, not vendido)
	for b in [billete, cambio]:
		if b:
			_guardar(b)
	_sobre.clear()
	pago_en_caja = false
	importe = 0
	marcado = false
	pago = 0
	guardado = false
	vuelto = 0
	vuelto_sacado = false
	vuelto_dado = false
	_teclas = ""
	cajon_abierto = false
	_cajon_meta = 0.0
	cajon.position = CAJON
	_plata_guardada.hide()
	for n in puertas.size():
		puertas[n].abierta = false
		for k in 2:
			puertas[n].hojas[k].position.x = _hoja_x(n, k, false)
	_lejos = [0.0, 0.0]
	_saco = [false, false]


## Lo que guarda el punto de reanudación: qué se vendió.
func estado() -> Dictionary:
	return {"vendidos": vendidos.duplicate()}


func restaurar(d: Dictionary):
	var vender: Array = []
	for i in d.get("vendidos", []):
		if int(i) >= 0 and int(i) < local.lugares.size():
			vender.append(int(i))
	reiniciar(vender)
