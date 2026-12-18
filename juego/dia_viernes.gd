extends "res://dia.gd"
## Viernes 17 · escalada. El sobre, las cubiertas, el volante y los mensajes de Cami.
## Esqueleto caminable: cada paso de la tabla de tramos con un objetivo de trabajo, y avanza por la acción
## que dice su fila o por el tope. El guion, las puestas y los textos los trae el paquete del día.
## [paso, zona que lo hace avanzar, decisión que se toma ahí]
const PASOS := {
	"vie_turno": [["sergio", "sergio", ""], ["sms", "", ""], ["irma", "", ""]],
	"vie_sola": [["sergio_se_va", "", ""], ["camionero", "bandeja", ""]],
	"vie_fotos":
	[["sobre", "bandeja", ""], ["cubiertas", "monitor", ""], ["volante", "surtidor2", ""], ["surtidor", "", ""]],
	"vie_mensajes":
	[["lista", "lista", ""], ["nokio", "", "mensajes_cami"], ["hilo", "", ""], ["casilla", "", ""], ["cerrar", "", ""]],
}


func pasos() -> Dictionary:
	return PASOS


## A las 23:00 el Nokio sube solo: la tecla del celular abre la decisión en vez del aparato.
func celular() -> bool:
	if d.fase != "vie_mensajes" or d.paso != "nokio" or d.decision("mensajes_cami") != "":
		return false
	preguntar("mensajes_cami")
	return true
