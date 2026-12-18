extends Node
## El registro de sustos de «Ahora no» (datos.sustos): qué pasó en esta partida y cómo lo percibió Nico.
## No planifica nada: todos los sustos son de guion y los dispara cada día en su paso.
## Tres capas: "real" (Julián: deja un rastro que otro puede confirmar), "culpa" (Camila: percepción de
## Nico, no toca el mundo) y "mundo" (lo que tiene dueño mundano, como un tubo viejo que parpadea).
const CAPAS := ["real", "culpa", "mundo"]
var j
var d


func montar(juego, director = null):
	j = juego
	d = director


func _director():
	return d if d else j.desvio


func _anotados() -> Dictionary:
	var datos: Dictionary = _director().datos
	if not datos.has("sustos"):
		datos.sustos = {}
	return datos.sustos


## Uno por partida: el segundo con el mismo id no cambia nada. Guarda día, minutos y la capa.
func anotar(id: String, capa: String):
	if not capa in CAPAS:
		push_error("Sustos: no hay capa " + capa)
		return
	var hechos := _anotados()
	if hechos.has(id):
		return
	var director = _director()
	hechos[id] = [director.dia, int(director.h.minutos) if director.h else 0, capa]
	if director.h:
		director.h.medir("susto:" + capa)
	director.guardar()


func hecho(id: String) -> bool:
	return _anotados().has(id)


## Para la hoja Personal: sólo lo que pasó en esta partida. [minutos absolutos, clave]. Las claves las
## trae cada día en su sección del guion: mientras no estén, no hay renglones.
func notas() -> Array:
	return []


func reponer(_datos: Dictionary):
	pass


func avanzar(_dt: float):
	pass


func texto(_id: String) -> String:
	return ""


func accion(_id: String) -> bool:
	return false
