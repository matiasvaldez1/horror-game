extends Node3D
## El facón de Osvaldo, lo único del padre que Nico trajo. Es una herramienta y nada más: corta un precinto,
## una soga, la cinta de una caja. No se saca libremente ni se apunta, no amenaza ni hiere a nadie.
## Va en el cinto siempre. Aparece como una opción concreta con su animación de manos (manos.gd).
## API para otros sistemas: `cortable(area, texto, al_cortar)`, `cortar_en(punto, al_cortar, linea)` y
## `disponible()`.
const Copy = preload("res://copy.gd")
const CINTA := "#8b653c"
var j
var _sergio_dijo := false


func montar(juego):
	j = juego
	name = "Facon"


func datos() -> Dictionary:
	return j.desvio.datos


## Lo lleva en el cinto: siempre, salvo arriba de la bici.
func disponible() -> bool:
	return j.desvio.activo and not j.paseo.bici.montado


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


## Lo que suma a la ayuda de pantalla. Hoy, nada: lo que corta se ofrece con [E] (rotulo).
func pista(texto: String, _blanco) -> String:
	return texto


## Verdadero si se encargó de la tecla: mientras las manos terminan un tajo no se hace otra cosa.
func entrada(event: InputEvent) -> bool:
	var tecla: bool = event is InputEventKey and event.pressed and not event.echo
	var clic: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	return j.manos.ocupado() and (clic or (tecla and event.keycode in [KEY_E, KEY_R, KEY_Q]))


func reiniciar():
	_sergio_dijo = false
	j.manos.reiniciar()
	_cinta(true)
