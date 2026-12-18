extends "res://dia.gd"
## Martes 14 · nada raro. Sergio enseña el surtidor, la caja y la ventanilla; llama la madre; suena el fijo.
## Esqueleto caminable: cada paso de la tabla de tramos con un objetivo de trabajo, y avanza por la acción
## que dice su fila o por el tope. El guion, las puestas y los textos los trae el paquete del día.
## [paso, zona que lo hace avanzar, decisión que se toma ahí]
const PASOS := {
	"mar_surtidor": [["llegada", "", ""], ["armario", "", ""], ["cargar", "surtidor2", ""]],
	"mar_caja": [["cobrar", "caja", ""], ["vuelto", "caja", ""], ["parabrisas", "", ""], ["numero", "sergio", ""]],
	"mar_tormenta": [["lista", "lista", ""], ["parpadeo", "", ""], ["mate", "anafe", ""]],
	"mar_ventanilla": [["bandeja", "bandeja", ""], ["sergio_se_va", "", ""], ["madre", "fijo", "madre"]],
	"mar_fijo": [["suena", "fijo", ""], ["cerrar", "", ""]],
}


func pasos() -> Dictionary:
	return PASOS
