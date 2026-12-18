extends Node3D
## La linterna grande de «Ahora no»: la que Sergio presta el miércoles y la que cuelga Julián el sábado.
## Mínimo del corte: está montado en turno.gd, corre en el reloj único y el director ya le pasa las
## acciones, los prompts y reponer(). Lo llena el paquete «sigilo» (docs/diseno/CINCO-DIAS-TECNICO.md §3.6).
var j


func montar(juego):
	j = juego


## Deja su parte del mundo como dicen los datos de la partida, y de nada más: lo usan el cierre de día,
## la retoma y el salto del panel.
func reponer(_datos: Dictionary):
	pass


func avanzar(_dt: float):
	pass


## El prompt de [E] de una zona suya. "" si no es suya.
func texto(_id: String) -> String:
	return ""


## true si se quedó con la acción.
func accion(_id: String) -> bool:
	return false
