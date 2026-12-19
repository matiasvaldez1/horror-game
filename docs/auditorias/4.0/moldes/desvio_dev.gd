extends RefCounted
## Ensayos de El desvío. Cada fila indica fase, paso, rótulo y posición de entrada.
const Escenas = preload("res://escenas_dev.gd")
const ESCENAS = [
	["manana", "sergio", "Sergio", "Sergio"],
	["pueblo", "elvira", "Elvira", "Kiosco"],
	["pueblo", "cantera", "Cantera", "Cabina"],
	["regreso", "libro", "Libro", "Gomería"],
	["siesta", "chiquito", "Chiquito", "Sergio"],
	["turno", "limpiar", "Tareas", "Caja"],
	["vial", "vial", "El vial", "Playa"],
	["cartel", "buscar_flecha", "Cartel", "Cruce"],
	["relevo", "tanques", "Tanques", "Depósito"],
	["familia", "cliente", "Familia", "Playa"],
	["matrimonio", "cliente", "Matrimonio", "Ventanilla"],
	["clio", "cliente", "Mariana", "Playa"],
	["ruben", "cliente", "Rubén", "Ventanilla"],
	["comprobar", "revisar", "Desvío", "Cruce"],
	["comprobar", "luces", "Luces", "Cruce"],
	["llamada", "atender", "Llamada", "Teléfono"],
	["buscar", "salir", "La huella", "Entrada"],
	["buscar", "auxilio", "Auxilio", "Cabina"],
	["aviso", "cliente", "Testigo", "Ventanilla"],
	["amenaza", "cliente", "Regreso", "Ventanilla"],
	["decision", "resolver", "Decisión", "Teléfono"],
	["salida", "amanece", "Retirada", "Ventanilla"],
	["amanecer", "firmar", "Firma", "Planilla"]
]
const PUNTOS = {
	"Playa": [Vector3(3.63, .02, -5.66), Vector3(4.4, 1.25, -7.05)],
	"Sergio": [Vector3(.3, .02, -.47), Vector3(.3, 1.44, 1.15)],
	"Kiosco": [Vector3(46.5, .02, 60.8), Vector3(44.85, 1.44, 60.8), Vector3(48.5, 0, 60.8)],
	"Cabina": [Vector3(112.7, .02, 34.1), Vector3(113.9, 1.25, 35.4), Vector3(112, 0, 31)],
	"Cruce": [Vector3(52, .02, 29.9), Vector3(53, 1.06, 31.4), Vector3(49, 0, 31)],
	"Entrada": [Vector3(56, .02, 33), Vector3(111, 1, 33), Vector3(54, 0, 33)],
	"Planilla": [Vector3(1.2, .02, 3.8), Vector3(1.25, 1.5, 4.91)]
}


static func indice(d) -> int:
	var primero := -1
	for i in ESCENAS.size():
		if ESCENAS[i][0] == d.fase:
			if ESCENAS[i][1] == d.paso:
				return i
			if primero < 0:
				primero = i
	return maxi(primero, 0)


static func iniciar(j, i: int, corregida: bool, patrulla: bool):
	var d = j.desvio
	d.empezar(false, true)
	d.seguir()
	# Reconstruir sólo lo vivido antes del punto elegido, sin disparar las despedidas.
	for anterior in i:
		match ESCENAS[anterior][1]:
			"sergio":
				j.paseo.estado = "llevando"
			"elvira":
				j.paseo.estado = "dado"
			"cantera":
				d.datos.cabina = true
			"libro":
				d.datos.libro = true
			"chiquito":
				d.datos.chiquito = "solto"
				d.datos.facon_tiene = true
			"limpiar":
				j.tareas.dar_por_hechas(j.tareas.faltan("turno"))
			"vial":
				d.datos.desconfio = false
			"buscar_flecha":
				d.datos.solo = true
			"tanques":
				j.tareas.dar_por_hechas(["tanques"])
			"cliente":
				match ESCENAS[anterior][0]:
					"familia":
						d.datos.familia = true
					"matrimonio":
						d.datos.matrimonio = false
					"clio":
						d.datos.nombre = true
						d.datos.fijo = true
						d.datos.clio = true
					"aviso":
						d.datos.testigo = true
						d.datos.aviso = false
			"revisar":
				d.datos.huella = true
				d.ruta.corregido = corregida
			"atender":
				d.datos.casas = false
			"auxilio":
				if patrulla:
					d.datos.patrulla = true
			"resolver":
				d.datos.prueba = true
	j.paseo._actualizar()
	var fila: Array = ESCENAS[i]
	d.ir(fila[0], fila[1], true)
	mover(j, fila[3])
	j.hud.aviso(d.meta(), 6)


static func mover(j, sitio: String):
	j.dejar_asiento()
	j.paseo.bici.bajar()
	var destino: Array = PUNTOS.get(sitio, Escenas.SITIOS.get(sitio))
	if destino.size() > 2:
		j.paseo.bici.position = destino[2]
	var n = j.nico
	n.position = destino[0]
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
