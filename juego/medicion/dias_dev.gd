extends RefCounted
## Saltos del panel F1 y de las pruebas de «Ahora no». Cada fila es tramo, paso, rótulo y sitio de entrada.
## El corte deja una fila por tramo (su primer paso); cada día agrega las de sus pasos en su bloque.
const Escenas = preload("res://escenas_dev.gd")
const Tramos = preload("res://tramos.gd")
## [tramo, paso, rótulo, sitio]
const ESCENAS := [
	# Martes
	["mar_surtidor", "llegada", "Mar · Surtidor", "Auto"],
	["mar_surtidor", "armario", "Mar · El armario", "Caja"],
	["mar_surtidor", "cargar", "Mar · Aníbal", "Surtidor 2"],
	["mar_caja", "cobrar", "Mar · Caja", "Caja"],
	["mar_caja", "vuelto", "Mar · El vuelto", "Caja"],
	["mar_caja", "parabrisas", "Mar · Parabrisas", "Surtidor 2"],
	["mar_caja", "numero", "Mar · El número", "Caja"],
	["mar_tormenta", "lista", "Mar · Tormenta", "Caja"],
	["mar_tormenta", "parpadeo", "Mar · El parpadeo", "Servicio"],
	["mar_tormenta", "mate", "Mar · Mate", "Caja"],
	["mar_ventanilla", "bandeja", "Mar · Ventanilla", "Ventanilla"],
	["mar_ventanilla", "sergio_se_va", "Mar · Sergio se va", "Ventanilla"],
	["mar_ventanilla", "madre", "Mar · La madre", "Caja"],
	["mar_fijo", "suena", "Mar · El fijo", "Teléfono"],
	["mar_fijo", "cerrar", "Mar · Cierre", "Caja"],
	# Miércoles
	["mie_turno", "sms", "Mié · Turno", "Auto"],
	["mie_turno", "tareas", "Mié · Tareas", "Caja"],
	["mie_turno", "mate", "Mié · El mate", "Caja"],
	["mie_perro", "irma", "Mié · El perro", "Caja"],
	["mie_perro", "tranquera", "Mié · La tranquerita", "Tranquera"],
	["mie_perro", "huellas", "Mié · Las huellas", "Sendero"],
	["mie_perro", "paredon", "Mié · El paredón", "Bajo"],
	["mie_perro", "huella_vieja", "Mié · La huella vieja", "Bifurcación"],
	["mie_perro", "tala", "Mié · El tala caído", "Tala"],
	["mie_perro", "claro", "Mié · El claro", "Claro"],
	["mie_perro", "figura", "Mié · La figura", "Agarre"],
	["mie_perro", "pasos", "Mié · Los pasos", "Hoyo"],
	["mie_perro", "luces", "Mié · Las luces", "Bifurcación"],
	["mie_vuelta", "irma", "Mié · La vuelta", "Marquesina"],
	["mie_vuelta", "sergio", "Mié · Estás blanco", "Marquesina"],
	["mie_vuelta", "sergio_se_va", "Mié · Sergio se va", "Marquesina"],
	["mie_noche", "auto", "Mié · Noche", "Ventanilla"],
	["mie_noche", "clienta", "Mié · El baño", "Ventanilla"],
	["mie_noche", "cerrar", "Mié · Cierre", "Caja"],
	["mie_noche", "baul", "Mié · El baúl", "Servicio"],
	["mie_noche", "tapar", "Mié · La pala", "Servicio"],
	# Jueves
	["jue_turno", "sms", "Jue · Turno", "Auto"],
	["jue_turno", "irma", "Jue · Doña Irma", "Caja"],
	["jue_turno", "sergio_se_va", "Jue · Sergio se va", "Caja"],
	["jue_corte", "corte", "Jue · El corte", "Caja"],
	["jue_corte", "borrador", "Jue · El borrador", "Caja"],
	["jue_corte", "pilas", "Jue · Las pilas", "Caja"],
	["jue_corte", "casilla", "Jue · La casilla", "Servicio"],
	["jue_corte", "arrancar", "Jue · El generador", "Casilla"],
	["jue_noticia", "tele", "Jue · La noticia", "Monitor"],
	["jue_noticia", "sms_foto", "Jue · La foto", "Caja"],
	["jue_mochila", "alarma", "Jue · La alarma", "Depósito"],
	["jue_mochila", "mochila", "Jue · La mochila", "Depósito"],
	["jue_mochila", "paredon", "Jue · La bajada", "Servicio"],
	["jue_mochila", "cerrar", "Jue · Cierre", "Caja"],
	# Viernes
	["vie_turno", "sergio", "Vie · Turno", "Auto"],
	["vie_turno", "sms", "Vie · Los tres mensajes", "Caja"],
	["vie_turno", "irma", "Vie · Doña Irma", "Caja"],
	["vie_sola", "sergio_se_va", "Vie · Solo", "Caja"],
	["vie_sola", "camionero", "Vie · El camionero", "Caja"],
	["vie_fotos", "sobre", "Vie · El sobre", "Ventanilla"],
	["vie_fotos", "cubiertas", "Vie · Las cubiertas", "Caja"],
	["vie_fotos", "volante", "Vie · El volante", "Surtidor 2"],
	["vie_fotos", "surtidor", "Vie · Junto al surtidor", "Caja"],
	["vie_mensajes", "lista", "Vie · La lista de cierre", "Caja"],
	["vie_mensajes", "nokio", "Vie · Los mensajes", "Caja"],
	["vie_mensajes", "cerrar", "Vie · Cierre", "Caja"],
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
	["sab_sendero", "arena", "Sáb · Sendero", "Entrada del sendero"],
	["sab_tajamar", "arena", "Sáb · Tajamar", "Entrada del bajo"],
	["sab_tajamar", "captura", "Sáb · La captura", "Pie del paredón"],
	["sab_final", "eleccion", "Sáb · La elección", "Pie del paredón"],
	["sab_final", "entrega", "Sáb · Entregarse", "Pie del paredón"],
	["sab_final", "huida", "Sáb · Huir", "Pie del paredón"],
	["sab_final", "epilogo", "Sáb · Epílogo", "Pie del paredón"],
]
## Sitios que no están en escenas_dev.gd: pie y punto al que mira Nico.
const PUNTOS := {
	"Auto": [Vector3(10.6, .02, 6.4), Vector3(8.6, 1.2, 2.7)],
	"Banquina": [Vector3(-14.0, .02, -16.5), Vector3(0, 1.5, -4)],
	# Miércoles: la marquesina y el fondo (la tranquerita, el sendero, el bajo, la huella vieja y el claro).
	"Marquesina": [Vector3(4.6, .02, -9.4), Vector3(-.4, 1.4, -7.2)],
	"Tranquera": [Vector3(6.2, .02, 8.4), Vector3(6.0, .9, 10.1)],
	"Sendero": [Vector3(2.6, .02, 16.8), Vector3(-8, .2, 26)],
	"Bajo": [Vector3(-38.0, .02, 49.4), Vector3(-48.2, .3, 52.6)],
	"Bifurcación": [Vector3(-9.6, .02, 24.6), Vector3(-7, .8, 34)],
	"Tala": [Vector3(-7.4, .02, 31.2), Vector3(-7, .7, 34)],
	"Claro": [Vector3(-6.6, .02, 37.6), Vector3(-4.5, .3, 44.8)],
	"Hoyo": [Vector3(-5.4, .02, 43.2), Vector3(-4.5, .3, 44.8)],
	"Agarre": [Vector3(-3.35, .02, 45.55), Vector3(-4.5, .35, 44.8)],
	# Jueves: frente a la casilla del generador y en el borde del paredón del tajamar (el paredón queda
	# fuera de la estación: lo usan las pruebas y el recorrido, no una fila del panel).
	"Casilla": [Vector3(9.2, .02, 8.75), Vector3(10.6, .6, 8.75)],
	"Paredón": [Vector3(-47.6, .02, 52.6), Vector3(-47.4, .2, 49.2)],
	# Sábado: la entrada del sendero y la del tajamar (las de sus arenas) y el pie del paredón.
	"Entrada del sendero": [Vector3(4.6, .08, 13.3), Vector3(2.0, 1.2, 18.0)],
	"Entrada del bajo": [Vector3(-39.6, .08, 50.4), Vector3(-47.0, 1.0, 51.5)],
	"Pie del paredón": [Vector3(-46.75, .08, 49.6), Vector3(-47.55, 1.5, 50.3)],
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
	# Lo que quedó abierto del salto anterior (el Nokio que subió solo, un papel) no pasa al día siguiente.
	if j.lectura != "":
		j.cerrar()
	if j.celular and j.celular.abierto:
		j.celular.cerrar()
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
