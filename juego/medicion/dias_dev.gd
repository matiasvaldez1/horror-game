extends RefCounted
## Saltos del panel F1 y de las pruebas de «Ahora no». Cada fila es tramo, paso, rótulo y sitio de entrada.
## El corte deja una fila por tramo (su primer paso); cada día agrega las de sus pasos en su bloque.
const Escenas = preload("res://escenas_dev.gd")
const Tramos = preload("res://tramos.gd")
## [tramo, paso, rótulo, sitio]
const ESCENAS := [
	# Martes
	["mar_surtidor", "llegada", "Mar · Surtidor", "Auto"],
	["mar_caja", "cobrar", "Mar · Caja", "Caja"],
	["mar_tormenta", "lista", "Mar · Tormenta", "Caja"],
	["mar_ventanilla", "bandeja", "Mar · Ventanilla", "Ventanilla"],
	["mar_fijo", "suena", "Mar · El fijo", "Teléfono"],
	# Miércoles
	["mie_turno", "sms", "Mié · Turno", "Auto"],
	["mie_perro", "irma", "Mié · El perro", "Servicio"],
	["mie_vuelta", "irma", "Mié · La vuelta", "Servicio"],
	["mie_noche", "auto", "Mié · Noche", "Ventanilla"],
	# Jueves
	["jue_turno", "sms", "Jue · Turno", "Auto"],
	["jue_corte", "corte", "Jue · El corte", "Caja"],
	["jue_noticia", "tele", "Jue · La noticia", "Monitor"],
	["jue_mochila", "alarma", "Jue · La mochila", "Depósito"],
	# Viernes
	["vie_turno", "sergio", "Vie · Turno", "Auto"],
	["vie_sola", "sergio_se_va", "Vie · Solo", "Caja"],
	["vie_fotos", "sobre", "Vie · Las fotos", "Ventanilla"],
	["vie_mensajes", "lista", "Vie · Los mensajes", "Caja"],
	# Sábado
	["sab_turno", "tito", "Sáb · Turno", "Banquina"],
	["sab_turno", "nota", "Sáb · La nota de Sergio", "Caja"],
	["sab_turno", "sms", "Sáb · El pasaje", "Caja"],
	["sab_turno", "familia", "Sáb · La familia", "Caja"],
	["sab_turno", "calla", "Sáb · Chiquito se calla", "Caja"],
	["sab_apagon", "apagon", "Sáb · El apagón", "Caja"],
	["sab_apagon", "irma", "Sáb · Doña Irma", "Ventanilla"],
	["sab_apagon", "generador", "Sáb · El generador", "Servicio"],
	["sab_apagon", "fijo", "Sáb · El fijo", "Teléfono"],
	["sab_apagon", "cruza", "Sáb · Cruza la ruta", "Ventanilla"],
	["sab_estacion", "arena", "Sáb · Estación", "Caja"],
	["sab_deposito", "puerta", "Sáb · Depósito", "Depósito"],
	["sab_sendero", "arena", "Sáb · Sendero", "Sendero"],
	["sab_tajamar", "arena", "Sáb · Tajamar", "Bajo"],
	["sab_tajamar", "captura", "Sáb · La captura", "Paredón"],
	["sab_final", "eleccion", "Sáb · La elección", "Paredón"],
	["sab_final", "entrega", "Sáb · Entregarse", "Paredón"],
	["sab_final", "huida", "Sáb · Huir", "Paredón"],
	["sab_final", "epilogo", "Sáb · Epílogo", "Paredón"],
]
## Sitios que no están en escenas_dev.gd: pie y punto al que mira Nico.
const PUNTOS := {
	"Auto": [Vector3(10.6, .02, 6.4), Vector3(8.6, 1.2, 2.7)],
	"Banquina": [Vector3(-14.0, .02, -16.5), Vector3(0, 1.5, -4)],
	# Sábado: la entrada del sendero y la del tajamar (las de sus arenas) y el pie del paredón.
	"Sendero": [Vector3(4.6, .08, 13.3), Vector3(2.0, 1.2, 18.0)],
	"Bajo": [Vector3(-39.6, .08, 50.4), Vector3(-47.0, 1.0, 51.5)],
	"Paredón": [Vector3(-46.75, .08, 49.6), Vector3(-47.55, 1.5, 50.3)],
}
## Perfiles: las decisiones ya tomadas al llegar al salto.
const PERFILES := {
	"enfrenta":
	{
		"madre": "medias",
		"sergio": "mujer",
		"tapar": "miro",
		"noticia": "escucho",
		"celular_cami": "guardo",
		"mensajes_cami": "abrio"
	},
	"evade":
	{
		"madre": "ignoro",
		"sergio": "chiste",
		"tapar": "volvio",
		"noticia": "cambio",
		"celular_cami": "tiro",
		"mensajes_cami": "borro"
	},
	"mixto":
	{
		"madre": "mentira",
		"sergio": "mujer",
		"tapar": "no_miro",
		"noticia": "escucho",
		"celular_cami": "sin_mirar",
		"mensajes_cami": "abrio"
	},
}
const ROTULOS := ["Martes 14", "Miércoles 15", "Jueves 16", "Viernes 17", "Sábado 18"]


## La fila del punto donde está el director: la del paso o, si no tiene, la primera del tramo.
static func indice(d) -> int:
	var primero := -1
	for i in ESCENAS.size():
		if ESCENAS[i][0] == d.fase:
			if ESCENAS[i][1] == d.paso:
				return i
			if primero < 0:
				primero = i
	return maxi(primero, 0)


## La primera fila de un tramo. -1 si no tiene.
static func fila(tramo: String) -> int:
	for i in ESCENAS.size():
		if ESCENAS[i][0] == tramo:
			return i
	return -1


## Empieza un ensayo en la fila i con las decisiones del perfil ya tomadas. Reconstruye sólo «datos»: lo
## que cada día anterior habría dejado y lo del día del salto hasta ese paso. El mundo se arma una sola
## vez, al entrar al tramo, con dias.reponer().
static func iniciar(j, i: int, perfil := "mixto"):
	var d = j.desvio
	d.empezar(false, true)
	d.seguir()
	var escena: Array = ESCENAS[i]
	var dia: int = Tramos.dia(escena[0])
	d.datos = {}
	for anterior in dia:
		d._dias[anterior].saltar("", "", PERFILES[perfil])
	d._dias[dia].saltar(escena[0], escena[1], PERFILES[perfil])
	d.dia = dia
	d.ir(escena[0], true, {"paso": escena[1]})
	mover(j, escena[3])
	j.hud.aviso(d.meta(), 6)


static func mover(j, sitio: String):
	j.dejar_asiento()
	j.paseo.bici.bajar()
	var destino: Array = PUNTOS.get(sitio, Escenas.SITIOS.get(sitio))
	var n = j.nico
	n.position = destino[0]
	if j.vecinos:
		j.vecinos._alrededor(n.position)
	n.velocity = Vector3.ZERO
	n.enfocar = false
	var rumbo: Vector3 = destino[1] - n.cam.global_position
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	j.blanco = null
	j.hud.foco(null)
	j.adentro = j.interior(n.position)
	j.sonido.set_inside(j.adentro)


## [[rótulo del día, primera fila, última fila]]
static func dias() -> Array:
	var lista := []
	for n in ROTULOS.size():
		var desde := -1
		var hasta := -1
		for i in ESCENAS.size():
			if Tramos.dia(ESCENAS[i][0]) == n:
				if desde < 0:
					desde = i
				hasta = i
		lista.append([ROTULOS[n], desde, hasta])
	return lista
