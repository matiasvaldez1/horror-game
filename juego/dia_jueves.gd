extends "res://dia.gd"
## Jueves 16 · siluetas. El corte de luz y el generador, la noticia, el teléfono de ella.
## Esqueleto caminable: cada paso de la tabla de tramos con un objetivo de trabajo, y avanza por la acción
## que dice su fila o por el tope. El guion, las puestas y los textos los trae el paquete del día.
## [paso, zona que lo hace avanzar, decisión que se toma ahí]
const PASOS := {
	"jue_turno": [["sms", "", ""], ["irma", "", ""], ["sergio_se_va", "", ""]],
	"jue_corte":
	[["corte", "", ""], ["borrador", "", ""], ["pilas", "", ""], ["casilla", "", ""], ["arrancar", "", ""]],
	"jue_noticia": [["tele", "monitor", "noticia"], ["sms_foto", "", ""]],
	"jue_mochila": [["alarma", "", ""], ["mochila", "", ""], ["paredon", "", "celular_cami"], ["cerrar", "", ""]],
}


func pasos() -> Dictionary:
	return PASOS


## El corte de las 21:00 deja la estación sin red; el generador la devuelve a medias y el pilar, entera.
func paso(id: String):
	if d.fase == "jue_corte" and id == "corte":
		j.corriente.cortar("estacion")


func resolver():
	var en := [d.fase, d.paso]
	super()
	if en == ["jue_corte", "arrancar"]:
		j.corriente.generar(true)
	elif en == ["jue_mochila", "cerrar"]:
		j.corriente.volver()


func saltar(id: String, hasta: String, banderas: Dictionary):
	super(id, hasta, banderas)
	var orden := PASOS.keys().find(id)
	if id == "jue_corte":
		d.datos.corriente = "corte"
	elif id == "" or orden < 0:
		d.datos.corriente = "red"
	elif orden > PASOS.keys().find("jue_corte"):
		d.datos.corriente = "generador"
