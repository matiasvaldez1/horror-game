extends RefCounted
const Copy = preload("res://copy.gd")
## Puntos de entrada estables en un turno recién instanciado. Los diálogos
## y los eventos transitorios se disparan mediante las acciones del episodio.
const ESCENAS = [
	["intro", "00:48", "Inicio"],
	["relevo", "00:48", "Relevo"],
	["saludo", "01:17", "Mariana"],
	["importe", "01:17", "Surtidor"],
	["caja", "01:17", "Cobro"],
	["favor", "01:21", "Despertador"],
	["ruben", "01:45", "Rubén"],
	["tareas", "01:52", "Lista"],
	["cierre", "02:05", "Cierre"],
	["partida", "03:12", "Portazo"],
	["monitor", "03:12", "Monitor"],
	["visita", "03:17", "Ventanilla"],
	["llamada", "03:23", "Llamada"],
	["perdida", "03:27", "Sin atender"],
	["duda", "03:27", "Respuesta"],
	["espera", "03:29", "Alarma"],
	["golpes", "03:30", "Dos golpes"],
	["refugio", "03:30", "Refugio"],
	["ayuda", "03:33", "Pedir ayuda"],
	["planilla", "03:41", "Amanecer"],
	["arqueo", "03:33", "Seguí trabajando"]
]

# Coordenadas de pie y punto de mira. Evitan las hojas móviles y las góndolas.
const SITIOS = {
	"Caja": [Vector3(-.16, .02, 3.72), Vector3(-.5, 1.27, 2.2)],
	"Monitor": [Vector3(-1.12, .02, 3.74), Vector3(-1.51, 1.36, 2.24)],
	"Ventanilla": [Vector3(-1.44, .02, -2.46), Vector3(-1.46, 1.46, -4.61)],
	"Surtidor 2": [Vector3(3.18, .02, -8.29), Vector3(3, 1.21, -10)],
	"Renault": [Vector3(3.63, .02, -5.66), Vector3(4.01, 1.34, -7.08)],
	"Depósito": [Vector3(7.28, .02, 2.12), Vector3(8.55, 1.24, 2.05)],
	"Baño": [Vector3(11.26, .02, -2.36), Vector3(9.55, .96, -1.43)],
	"Servicio": [Vector3(10.03, .02, 2.05), Vector3(8.55, 1.24, 2.05)],
	"Teléfono": [Vector3(1.11, .02, 3.70), Vector3(1.18, 1.15, 2.24)],
	"Cafetera": [Vector3(-3.2, .02, 3.65), Vector3(-3.53, 1.36, 2.24)],
	"Gomería": [Vector3(-14.34, .02, 1.9), Vector3(-13.6, 1.2, 7.6)]
}


static func mover(j, sitio: String):
	if j.desvio.activo:
		j.desvio.detener()
	j.dejar_asiento()
	var destino: Array = SITIOS[sitio]
	var n = j.nico
	n.position = destino[0]
	n.velocity = Vector3.ZERO
	n.enfocar = false
	var rumbo: Vector3 = destino[1] - n.cam.global_position
	n.rotation.y = atan2(-rumbo.x, -rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y, Vector2(rumbo.x, rumbo.z).length()), 0, 0)
	j.blanco = null
	j.hud.foco(null)
	j.adentro = j.interior(n.position)
	j.sonido.set_inside(j.adentro)


static func abrir(j, puerta: String):
	var d: Dictionary = j.edificio.puertas[puerta]
	d.hoja.position.x = d.destino
	d.abierta = true
	d.area.set_meta("prompt", Copy.t("mundo.puerta.cerrar", {"puerta": d.titulo}))


static func iniciar(j, indice: int, alarma: bool, revelo: bool):
	j.dejar_asiento()
	var h = j.historia
	j.conversacion.cortar()
	# Si sonaba el fijo, se corta: con «llama» armado el camionero no llega y el timbre no para.
	h.llama = ""
	j.sonido.descolgar()
	j.objetos.reiniciar()
	j.mate.reiniciar()
	j.tareas.reiniciar()
	j.gomeria.reiniciar()
	var id: String = ESCENAS[indice][0]
	var hora: String = ESCENAS[indice][1]
	# La historia no avanza sin la lista: desde Mariana ya están la basura y el piso, y desde el
	# cierre (y a las 03:12, que se retoma de ahí) la lista entera.
	if id not in ["intro", "relevo"]:
		j.tareas.dar_por_hechas(["basura", "trapear", "reponer"] if hora < "02:05" else j.tareas.TAREAS.map(func(t): return t[0]))
		if hora >= "03:00":
			h.tareas_ensayo = j.tareas.estado()
	# El camionero llega en la hora muerta: en el cierre ya pasó, antes todavía no.
	j.gente.ocultar("cliente")
	h.cliente = "listo" if id == "cierre" else ""
	h.cliente_t = 0.0
	h.ensayo = true
	h.elegir_modo("Empezar la historia")
	if id == "intro":
		return
	h.jugar()
	if id == "relevo":
		h.relevo()
		return
	if hora < "03:00":
		abrir(j, "frente")
		var descanso: bool = id in ["ruben", "tareas", "cierre"]
		j.playa.estacionar("descanso" if descanso else "dos")
		j.playa.carga(0 if id in ["saludo", "importe"] else 1)
		if not descanso:
			if id in ["saludo", "importe"]:
				j.gente.ubicar("mariana", Vector3(4.01, 0, -7.08), -.42)
			else:
				j.gente.ubicar("mariana", h.MOSTRADOR, 0)
		else:
			h.programada = alarma
			h.caja_envases.show()
		j.local.venta(descanso or id == "favor", descanso)
	else:
		h.alarma_ensayo = alarma
		h.tarde()
		if id != "partida":
			j.playa.estacionar("ruta" if id == "monitor" else "dos")
			if id != "monitor":
				j.playa.campera(true)
				j.gente.ubicar("hombre", h.VIDRIO, 0)
		if id != "visita":
			h.conto = revelo
		if id == "planilla":
			# El hombre ya se fue: el Renault salió hacia la ruta.
			j.gente.ocultar("hombre")
			j.playa.estacionar("ruta")
			h.pidio = "comisaria"
		if id in ["ayuda", "planilla"]:
			h.abrio = true
	var sitio := "Caja"
	match id:
		"saludo":
			sitio = "Renault"
		"importe":
			sitio = "Surtidor 2"
		"ruben":
			sitio = "Depósito"
			j.gente.ubicar("ruben", h.CHAPA, -PI / 2)
			j.sonido.play_fx("golpes", h.CHAPA + Vector3.UP)
		"tareas":
			h.caja_envases.position = Vector3(7.52, 0, 3.61)
			j.tareas.camioneta.show()
		"cierre":
			abrir(j, "servicio")
			sitio = "Depósito"
			h.caja_envases.position = Vector3(7.52, 0, 3.61)
		"monitor":
			sitio = "Monitor"
		"visita", "duda":
			sitio = "Ventanilla"
		"llamada":
			sitio = "Teléfono"
			j.sonido.llamada(h.FIJO)
		"perdida":
			sitio = "Depósito"
		"arqueo":
			j.sonido.compresor.stop()
			j.gente.quitar_campera()
			h.sono = alarma
			h.programada = false
			j.gente.acercarse_vidrio("hombre", h.PANO)
		"espera", "golpes", "refugio", "ayuda", "planilla":
			j.sonido.compresor.stop()
			j.gente.quitar_campera()
			if id == "espera":
				sitio = "Ventanilla"
				j.gente.ubicar("mariana", Vector3(11.31, 0, -.54), 0)
				h.caminar("mariana", [Vector3(11.28, 0, .38), Vector3(9.43, 0, 1.36), h.CHAPA], -PI / 2)
			else:
				h.sono = alarma
				h.programada = false
				sitio = "Depósito"
				if id == "golpes":
					j.gente.ubicar("mariana", h.CHAPA, -PI / 2)
					j.sonido.play_fx("golpes", h.CHAPA + Vector3.UP)
				else:
					j.gente.ubicar("mariana", Vector3(6.77, 0, 1.34), .94)
				if id == "planilla":
					sitio = "Caja"
	mover(j, sitio)
	if id == "refugio":
		j.nico.position = Vector3(7.92, .02, 2.68)
		j.nico.rotation.y = .71
	h.cambio(id, hora, h.OBJETIVOS[id])
