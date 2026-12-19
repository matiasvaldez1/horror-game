extends RefCounted
## Los puntos invisibles de «Ahora no»: cuánto mira Nico lo que hizo y cuánto lo tapa. No son un contador:
## salen de las seis decisiones guardadas en datos.decisiones, así se guardan solos y un salto del panel
## los fija con el perfil. No hacer nada es evadir, en las seis. Nunca van al HUD ni a la libreta; a la
## telemetría de ritmo salen con ids neutros (d1 a d6).
## Lo que gradúan es qué puede decir Nico cuando se entrega. HUIR y ENTREGARSE no se tachan nunca.
## [id, día, valores que cuentan como enfrentar, valores que cuentan como evadir, valor por omisión]
const DECISIONES := [
	["madre", 0, ["medias"], ["mentira", "ignoro"], "ignoro"],
	["sergio", 1, ["mujer"], ["plata", "chiste", "nada"], "nada"],
	["tapar", 1, ["miro"], ["volvio", "no_miro"], "no_miro"],
	["noticia", 2, ["escucho"], ["cambio", "mudo"], "mudo"],
	["celular_cami", 2, ["guardo"], ["tiro", "sin_mirar"], "sin_mirar"],
	["mensajes_cami", 3, ["abrio"], ["borro", "cerrados"], "cerrados"],
]
## Con cuánto se destacha cada frase de la confesión. «Perdoname» no está: no se destacha nunca.
const CONFESION := {"callar": 0, "irse": 2, "mate": 4}
## Las frases de la confesión, en el orden en que se ofrecen, con su clave del guion.
const FRASES := [
	["mate", "final.e_op_mate"],
	["irse", "final.e_op_irse"],
	["perdon", "final.e_op_perdon"],
	["callar", "final.e_op_callar"],
]
var d


func montar(director):
	d = director


func _fila(id: String) -> Array:
	for f in DECISIONES:
		if f[0] == id:
			return f
	push_error("Conciencia: no hay decisión " + id)
	return []


func _guardadas() -> Dictionary:
	if not d.datos.has("decisiones"):
		d.datos.decisiones = {}
	return d.datos.decisiones


## Los valores que admite una decisión: primero los que enfrentan, después los que evaden.
func valores(id: String) -> Array:
	var f := _fila(id)
	return [] if f.is_empty() else f[2] + f[3]


## Una sola vez por id: la segunda no cambia nada. Devuelve si quedó anotada.
func decidir(id: String, valor: String) -> bool:
	var f := _fila(id)
	if f.is_empty():
		return false
	if not valor in valores(id):
		push_error("Conciencia: %s no admite %s" % [id, valor])
		return false
	var hechas := _guardadas()
	if hechas.has(id):
		return false
	hechas[id] = valor
	if d.h:
		d.h.medir("d%d:%d" % [DECISIONES.find(f) + 1, valores(id).find(valor) + 1])
	return true


## Lo decidido. "" si todavía no se decidió.
func decision(id: String) -> String:
	return str(_guardadas().get(id, ""))


## Aplica la omisión a lo que quedó sin decidir ese día. Lo llama el cierre del día, siempre.
func vencer(dia: int):
	for f in DECISIONES:
		if f[1] == dia and decision(f[0]) == "":
			decidir(f[0], f[4])


## Cuántas de las seis enfrentó, de 0 a 6.
func enfrenta() -> int:
	var n := 0
	for f in DECISIONES:
		if decision(f[0]) in f[2]:
			n += 1
	return n


## "callar" | "irse" | "mate" | "perdon" (siempre false).
func puede_decir(frase: String) -> bool:
	return CONFESION.has(frase) and enfrenta() >= CONFESION[frase]


## La elección del tajamar: [[id, clave, habilitada]]. Entregarse y huir están siempre; negar se gasta.
func opciones_final() -> Array:
	return [
		["entrega", "sabado.op_entregarse", true],
		["negar", "sabado.op_negar", not d.datos.get("sab_nego", false)],
		["huida", "sabado.op_huir", true],
	]


## Lo que Nico puede contestar al entregarse: [[frase, clave, habilitada]].
func opciones_confesion() -> Array:
	var lista := []
	for f in FRASES:
		lista.append([f[0], f[1], puede_decir(f[0])])
	return lista
