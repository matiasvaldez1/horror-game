extends RefCounted
## Las claves de texto del jueves que viajan por nombre: el director las traduce recién al mostrarlas
## (el pensamiento de cierre, la hoja Personal de la libreta). Van enteras y literales, como en todo
## archivo *_datos.gd: así las cuenta herramientas/copy.py.

## El pensamiento de cierre, por lo que hizo quien juega. Las cuatro primeras son cómo arrancó el
## generador (datos.jue_generador); las tres de la noticia llevan el nombre de su resultado.
const CIERRE := {
	"tercer": "cierre.jueves",
	"varios": "cierre.jueves_generador",
	"tarde": "cierre.jueves_tarde",
	"sin": "cierre.jueves_pilar_antes",
	"policia": "cierre.jueves_policia",
	"escucho": "cierre.jueves_noticia_oyo",
	"cambio": "cierre.jueves_noticia_cambio",
	"mudo": "cierre.jueves_noticia_mudo",
	"guardo": "cierre.jueves_guardo",
	"guardo_sin_bajar": "cierre.jueves_guardo_sin_bajar",
	"tiro": "cierre.jueves_tiro",
	"sin_mirar": "cierre.jueves_sin_mirar",
	"pregunta": "cierre.jueves_pregunta",
	"fin": "cierre.jueves_fin",
}
## Lo que Nico anota en la hoja Personal.
const LIBRETA := {"generador": "jueves.libreta_generador", "telefono": "jueves.libreta_telefono"}
