extends Node3D
## El facón de Osvaldo, lo único del padre que Nico trajo (docs/diseno/NICO.md, «El facón del padre»).
## Es herramienta siempre y defensa en dos momentos armados del clímax. No es un arma de juego: no se saca
## libremente ni se apunta, no hay golpes ni heridas graves; aparece como una opción concreta con su
## animación de manos (manos.gd) y deja su huella en `desvio.datos`:
##   facon_tiene    Nico lo lleva en el cinto (lo da `dar()`; desde las 16:20 lo tiene igual).
##   facon          "mostro" (03:12, por el vidrio), "corto" (zafó de un agarre) o "trabo" (quedó en el marco).
##   facon_perdido  quedó clavado: ya no está en el cinto.
## API para otros sistemas (Chiquito, pesca, picada): `dar(linea)`, `cortable(area, texto, al_cortar)`,
## `cortar_en(punto, al_cortar, linea)`, `disponible()`.
const Copy = preload("res://copy.gd")
## Desde la siesta el facón queda en el cinto (lo da la búsqueda de Chiquito). Hasta que ese tramo exista,
## o si se salta con el panel, cualquier hora desde el turno lo trae puesto.
const CON_FACON := [
	"turno",
	"vial",
	"cartel",
	"relevo",
	"familia",
	"matrimonio",
	"clio",
	"ruben",
	"comprobar",
	"llamada",
	"buscar",
	"aviso",
	"amenaza",
	"decision",
	"salida",
	"amanecer"
]
## Cuánto aguanta Beto agarrado de la manga si Nico no hace nada.
const AGARRE := 2.4
## A esta distancia (en el piso) Beto alcanza la manga cuando encara.
const ALCANCE := 1.5
const CINTA := "#8b653c"
var j
## El facón clavado en el marco de la puerta del depósito.
var clavado: Node3D
var agarrado := false
var _agarre_t := 0.0
var _ancla := Vector3.ZERO
var _soltado := false
var _sergio_dijo := false


func montar(juego):
	j = juego
	name = "Facon"
	clavado = Node3D.new()
	clavado.name = "Clavado"
	var hoja: Node3D = j.edificio.puertas.servicio.hoja
	hoja.add_child(clavado)
	# Metido de costado entre la hoja y la jamba, del lado de adentro y a la altura del pecho: la hoja entra en
	# la rendija y el cabo de asta queda afuera, separado de la chapa.
	clavado.position = Vector3(.13, .8, -.078)
	clavado.rotation = Vector3(0, .38, -.1)
	j.manos.armar_facon(clavado)
	clavado.hide()


func datos() -> Dictionary:
	return j.desvio.datos


## Lo lleva en el cinto y no lo perdió.
func disponible() -> bool:
	return (
		j.desvio.activo
		and datos().get("facon_tiene", false)
		and not datos().get("facon_perdido", false)
		and not j.paseo.bici.montado
	)


## Desde acá queda en el cinto. `linea`, lo que piensa Nico la primera vez (la del padre).
func dar(linea := ""):
	if datos().get("facon_tiene", false):
		return
	datos().facon_tiene = true
	if linea != "":
		j.hud.aviso(linea, 4.5)
	j.desvio.guardar()


## El director avisa cada hora (desvio.ir). Repone lo que se ve según lo guardado.
func fase(id: String):
	if id in CON_FACON and not datos().get("facon_tiene", false):
		datos().facon_tiene = true
	clavado.visible = datos().get("facon", "") == "trabo" and id in ["decision", "salida", "amanecer"]
	_cinta(not datos().get("facon_caja", false))
	_soltar_agarre(false)


## Un área que se corta con el facón (soga, precinto, salamín, carnada). `al_cortar` corre cuando la hoja
## pasa; el área deja de ofrecerlo si `al_cortar` devuelve false o si se saca la meta.
func cortable(area: Area3D, texto: String, al_cortar: Callable):
	area.set_meta("facon", texto)
	area.set_meta("facon_al_cortar", al_cortar)


## Un tajo con animación hacia `punto`. Para lo armado por guion (Chiquito, la carnada).
func cortar_en(punto: Vector3, al_cortar := Callable(), linea := "") -> bool:
	if not disponible() or j.manos.ocupado():
		return false
	_testigos()
	j.manos.cortar(
		punto,
		func():
			j.sonido.play_fx("facon_corte", punto)
			if al_cortar.is_valid():
				al_cortar.call()
			if linea != "":
				j.hud.aviso(linea, 4.0)
	)
	return true


# --- Lo que se mira y se usa ----------------------------------------------------


## El texto de [E] cuando el facón cambia lo que hace un blanco. Vacío si no.
func rotulo(b) -> String:
	if not disponible() or not is_instance_valid(b) or j.objetos.mano:
		return ""
	if b == j.tareas.caja and not datos().get("facon_caja", false) and not j.tareas.hecho.reponer:
		return Copy.t("facon.accion.abrir_caja")
	if b is Area3D and b.has_meta("facon"):
		return str(b.get_meta("facon"))
	return ""


## E sobre algo que se abre o se corta con el facón. Verdadero si se encargó.
func usar(a: CollisionObject3D) -> bool:
	if j.manos.ocupado():
		return true
	if rotulo(a) == "":
		return false
	if a == j.tareas.caja:
		_abrir_caja(a)
		return true
	var al_cortar: Callable = a.get_meta("facon_al_cortar", Callable())
	cortar_en(
		a.global_position,
		func():
			if al_cortar.is_valid() and al_cortar.call() == false:
				a.remove_meta("facon")
	)
	return true


## La caja de reposición viene con cinta de embalar: el facón la abre de un tajo y después se levanta.
func _abrir_caja(caja: RigidBody3D):
	_testigos()
	var arriba := caja.global_position + Vector3.UP * .13
	j.manos.cortar(
		arriba,
		func():
			j.sonido.play_fx("facon_corte", arriba)
			_cinta(false)
			datos().facon_caja = true
			if not datos().get("facon_caja_dijo", false):
				datos().facon_caja_dijo = true
				j.hud.aviso(Copy.t("facon.caja_abierta"), 3.2),
		func():
			# Si Nico se alejó durante el tajo, la caja queda abierta en el piso.
			if j.objetos.mano == null and j.nico.cam.global_position.distance_to(caja.global_position) < 2.4:
				j.objetos.agarrar(caja)
	)


## La cinta de arriba y la de los costados de la caja de reposición.
func _cinta(entera: bool):
	var caja: RigidBody3D = j.tareas.caja
	if not is_instance_valid(caja):
		return
	var material: Material = j.g.material(CINTA)
	for n in caja.find_children("*", "MeshInstance3D", true, false):
		if n.material_override == material:
			n.visible = entera


## Con Sergio cerca, sacar el facón en el shop no le gusta (una vez).
func _testigos():
	if _sergio_dijo or not j.gente._actores.has("sergio"):
		return
	var sergio = j.gente._actores.sergio
	if not sergio.raiz.visible or sergio.raiz.global_position.distance_to(j.nico.global_position) > 5.0:
		return
	_sergio_dijo = true
	j.historia.comentar("sergio", Copy.t("facon.sergio_guarda_eso"))


## Lo que suma a la ayuda: [R] para trabar con el facón, o lo que se puede hacer agarrado.
func pista(texto: String, blanco) -> String:
	if agarrado:
		var verbo := Copy.t("asedio.agarre_cortar") if disponible() else Copy.t("asedio.agarre_tirar")
		return j.hud.tecla("usar") + verbo
	if _puede_trabar(blanco):
		var trabar: String = j.hud.tecla("tomar") + Copy.t("asedio.facon_accion_trabar")
		return trabar if texto == "" else texto + "    " + trabar
	return texto


## Verdadero si se encargó de la tecla.
func entrada(event: InputEvent) -> bool:
	var tecla: bool = event is InputEventKey and event.pressed and not event.echo
	var clic: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if agarrado and (clic or (tecla and event.keycode == KEY_E)):
		zafar()
		return true
	if j.manos.ocupado() and (clic or (tecla and event.keycode in [KEY_E, KEY_R, KEY_Q])):
		return true
	if tecla and event.keycode == KEY_R and _puede_trabar(j.blanco):
		trabar()
		return true
	return false


# --- 03:12 · Por el vidrio ----------------------------------------------------------


## La tercera respuesta a Beto en la ventanilla (desvio.gd, nodo "amenaza").
func opcion_amenaza() -> String:
	return Copy.t("regreso_beto.nico_saca_facon") if disponible() else ""


func amenazar():
	datos().facon = "mostro"
	j.desvio.guardar()
	j.manos.sacar_facon(true)
	j.gente.gesto("hombre", "desestimar")
	j.desvio.hablar(
		"facon_beto", "hombre", Copy.t("regreso_beto.beto_ve_facon"), [Copy.t("regreso_beto.nico_guarda_facon")]
	)


func responder(nodo: String, _i: int):
	if nodo == "facon_beto":
		j.manos.guardar_facon()
		# Beto no se va: sigue con la hoja, como si nada.
		j.desvio.hablar(
			"exige",
			"hombre",
			Copy.t("regreso_beto.beto_dicta_parte"),
			[Copy.t("regreso_beto.nico_pregunta_por_registro")]
		)


# --- 03:16 en adelante · La puerta del depósito y el agarre ---------------------------


func _puede_trabar(blanco) -> bool:
	var d = j.desvio
	if not disponible() or j.objetos.mano or not is_instance_valid(blanco):
		return false
	if str(blanco.get_meta("id", "")) != "servicio" or d.paso not in ["presion", "respiro"] or d.cerrojo:
		return false
	var puerta: Dictionary = j.edificio.puertas.servicio
	return j.nico.position.x <= 8.55 and not puerta.moviendo and not d.elenco.asedio.dentro


## Clava la hoja entre la puerta y el marco. Aguanta como el pasador, pero el facón queda ahí.
func trabar():
	var d = j.desvio
	var puerta: Dictionary = j.edificio.puertas.servicio
	if puerta.abierta:
		j.accion_puerta("servicio")
	var punto: Vector3 = clavado.global_position
	d.cerrojo = true
	d.datos.cerrojo = true
	datos().facon = "trabo"
	datos().facon_perdido = true
	d.guardar()
	j.manos.clavar(
		punto,
		func():
			clavado.show()
			j.sonido.play_fx("facon_clavar", punto)
			j.sonido.play_fx("chapa", puerta.area.global_position)
	)
	d.aviso(Copy.t("asedio.facon_trabado"))


## desvio._forcejeo lo llama con el asedio en marcha: si Beto encara a Nico de cerca, lo agarra de la manga.
func asedio(a, dt: float):
	if agarrado:
		_agarre_t += dt
		if _agarre_t >= AGARRE or a.estado != "encara" or a.resultado != "":
			_soltar_agarre(true)
		return
	if _soltado or a.estado != "encara" or j.ui.modo != "":
		return
	var beto: Vector3 = j.gente.posicion("hombre")
	var pie: Vector3 = j.nico.global_position
	if Vector2(beto.x - pie.x, beto.z - pie.z).length() > ALCANCE:
		return
	agarrado = true
	_soltado = true
	_agarre_t = 0.0
	_ancla = pie
	a.sujeta = true
	datos().agarre = true
	j.manos.agarrada = true
	j.gente.mirar("hombre", j.nico.cam)
	j.sonido.cuerpo("golpe_tension")
	j.desvio.aviso(Copy.t("asedio.agarre"))


func _physics_process(_dt: float):
	if agarrado:
		# Agarrado de la campera: Nico no se mueve hasta zafar.
		j.nico.velocity = Vector3.ZERO
		j.nico.global_position = Vector3(_ancla.x, j.nico.global_position.y, _ancla.z)


## E agarrado: con el facón, un tajo a la manga; sin él, un tirón.
func zafar():
	if not agarrado:
		return
	var con := disponible()
	agarrado = false
	j.manos.agarrada = false
	_liberar_asedio()
	if con:
		datos().facon = "corto"
		datos().perdio = "campera"
	else:
		datos().agarre = "tiron"
	j.desvio.guardar()
	j.manos.zafar(
		con,
		func():
			j.sonido.play_fx("facon_corte" if con else "agarrar", j.nico.cam.global_position)
			j.gente.gesto("hombre", "negar")
			j.desvio.aviso(Copy.t("asedio.facon_corta") if con else Copy.t("asedio.agarre_tiron"))
	)


## Sin hacer nada, Beto suelta solo: busca la planilla, no a Nico.
func _soltar_agarre(avisar: bool):
	if not agarrado:
		if not avisar:
			_soltado = false
		return
	agarrado = false
	j.manos.agarrada = false
	_liberar_asedio()
	if avisar:
		j.desvio.aviso(Copy.t("asedio.agarre_suelta"))


func _liberar_asedio():
	if j.desvio.elenco and j.desvio.elenco.asedio:
		j.desvio.elenco.asedio.sujeta = false


# --- Amanecer y finales -------------------------------------------------------------


## Lo que se ve en la puerta del depósito al amanecer, si el facón pasó por ahí. Vacío si no.
func marca_alba() -> String:
	match datos().get("facon", ""):
		"trabo":
			return Copy.t("amanecer.facon_en_el_marco")
		"corto":
			return Copy.t("amanecer.mancha_en_la_chapa")
	return ""


## La tarjeta del epílogo según lo que pasó con el facón. Vacía si nunca salió de la funda.
func epilogo() -> String:
	match datos().get("facon", ""):
		"mostro":
			return Copy.t("epilogo.facon_mostro")
		"corto":
			return Copy.t("epilogo.facon_corto")
		"trabo":
			return Copy.t("epilogo.facon_trabo")
	return ""


## Si lo trajo de vuelta sin usarlo, la madre lo guarda (se suma a la tarjeta de la casa).
func ropero() -> String:
	if datos().get("facon_tiene", false) and datos().get("facon", "") == "":
		return Copy.t("epilogo.facon_ropero")
	return ""


func reiniciar():
	agarrado = false
	_soltado = false
	j.manos.reiniciar()
	clavado.hide()
	_cinta(true)
