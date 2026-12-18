extends "res://dia.gd"
## Miércoles 15 · algo no cierra. La misión del perro, el auto de enfrente, la clienta y el baúl.
## Esqueleto caminable: cada paso de la tabla de tramos con un objetivo de trabajo, y avanza por la acción
## que dice su fila o por el tope. El guion, las puestas y los textos los trae el paquete del día.
## [paso, zona que lo hace avanzar, decisión que se toma ahí]
const PASOS := {
	"mie_turno": [["sms", "", ""], ["tareas", "lista", ""], ["mate", "sergio", "sergio"]],
	"mie_perro":
	[
		["irma", "", ""],
		["tranquera", "", ""],
		["huellas", "", ""],
		["paredon", "", ""],
		["huella_vieja", "", ""],
		["tala", "", ""],
		["claro", "", ""],
		["figura", "", ""],
		["pasos", "", ""],
		["luces", "", ""]
	],
	"mie_vuelta": [["irma", "", ""], ["sergio", "sergio", ""], ["sergio_se_va", "", ""]],
	"mie_noche":
	[["auto", "", ""], ["clienta", "", ""], ["cerrar", "caja", ""], ["baul", "", "tapar"], ["tapar", "", ""]],
}


func pasos() -> Dictionary:
	return PASOS
