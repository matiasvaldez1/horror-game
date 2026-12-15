extends Node3D
## El turno se reconstruye en el depósito, el fijo y la ventanilla.
const Copy = preload("res://copy.gd")
const Autos = preload("res://desvio_auto.gd")
var j
var d
var movil: Node3D
var reflejo: OmniLight3D
var reloj := 0.
var aviso := false
var entrando := false


func montar(juego):
	j = juego
	d = j.desvio
	hide()


func fase(id: String, paso: String):
	if visible:
		j.gente.ocultar("sergio")
		hide()
	if movil:
		movil.get_node("Casco").collision_layer = 0
		movil.hide()
	if id != "amanecer":
		return
	show()
	reloj = 0.
	aviso = false
	entrando = false
	if d.datos.get("patrulla", false) or d.datos.get("testigo", false):
		if not movil:
			_armar()
		movil.show()
		movil.get_node("Casco").collision_layer = 1
	if paso in ["reencuentro", "firmar"]:
		_sergio(false)
	elif paso == "noticias":
		j.sonido.llamada(d.h.FIJO)


func _armar():
	movil = Autos.armar(j.g, "movil")
	add_child(movil)
	movil.position = Vector3(-6.6, 0, -10.2)
	movil.rotation.y = -1.15
	for lado in [-1, 1]:
		j.g.box(movil, Vector3(.842 * lado, .715, .03), Vector3(.024, .32, 2.85), "#d3d7cf")
		j.g.label(movil, Copy.t("alba.policia"), Vector3(.86 * lado, .71, .03), 1.13, "#182c4c", lado * PI / 2.)
	j.g.box(movil, Vector3(0, 1.493, -.09), Vector3(1.16, .065, .265), "#252938")
	for lado in [-1, 1]:
		j.g.box(movil, Vector3(.36 * lado, 1.58, -.09), Vector3(.41, .118, .24), "#2662ae", false, .86)
	reflejo = j.g.light(movil, Vector3(0, 1.82, -.09), "#547ddc", .4, 5.6)


func avanzar(dt: float):
	reloj += dt
	if movil and movil.visible:
		reflejo.light_energy = .12 + .85 * pow(maxf(0., sin(reloj * 4.1)), 5.)
	if entrando and not j.gente.en_camino("sergio"):
		entrando = false
		j.gente.mirar("sergio", j.nico.cam)
		j.gente.gesto("sergio", "saludo_corto")
		j.sonido.play_fx("nudillos", d.h.VIDRIO)
	if d.paso == "noticias" and not aviso and d.tiempo_paso > 2.:
		aviso = true
		j.sonido.llamada(d.h.FIJO)


func _sergio(caminar: bool):
	var fin := Vector3(-1.48, 0, -4.68)
	entrando = caminar
	j.gente.ubicar("sergio", Vector3(-5.6, 0, -5.7) if caminar else fin, 0.)
	if caminar:
		j.gente.andar("sergio", [Vector3(-2.6, 0, -5.45), fin], 1.39, 0.)
	else:
		j.gente.mirar("sergio", j.nico.cam)


func texto(id: String) -> String:
	if d.paso == "umbral" and id == "servicio":
		return Copy.t("alba.mirar")
	if d.paso == "noticias" and id == "fijo":
		return Copy.t("ruta2.atender")
	if d.paso == "reencuentro" and id in ["ventana", "sergio"]:
		return Copy.t("alba.llega") if entrando else Copy.t("alba.hablar")
	if id == "planilla_relevo" and d.paso != "firmar":
		return Copy.t("ruta2.parte")
	return ""


func accion(id: String) -> bool:
	if d.paso == "umbral" and id == "servicio":
		var marca := Copy.t("alba.quieta")
		if d.datos.get("robo", false):
			marca = Copy.t("alba.carbon")
		elif d.datos.get("cerrojo", false):
			marca = Copy.t("alba.rayada")
		elif d.datos.get("entro", false):
			marca = Copy.t("alba.barro")
		j.sonido.play_fx("chapa", j.edificio.puertas.servicio.area.global_position)
		d.hablar("alba_puerta", "nico", marca, [Copy.t("alba.volver")])
	elif d.paso == "noticias" and id == "fijo":
		j.sonido.descolgar()
		if d.datos.get("casas", false):
			var voz := Copy.t("alba.delfin") if d.datos.get("entrego", false) else Copy.t("alba.hermana")
			d.hablar("alba_fijo", "telefono", voz, [Copy.t("alba.contesta")])
		elif d.datos.get("patrulla", false):
			d.hablar("alba_fijo", "movil", Copy.t("alba.hallada"), [Copy.t("alba.datos")])
		else:
			d.hablar("alba_fijo", "hermana", Copy.t("alba.busca"), [Copy.t("alba.clio")])
	elif d.paso == "reencuentro" and id in ["ventana", "sergio"]:
		if entrando and j.gente.en_camino("sergio"):
			d.aviso(Copy.t("alba.llega"))
			return true
		var frase := Copy.t("alba.duplicado") if d.datos.get("prueba", false) else Copy.t("alba.falta")
		d.hablar("alba_parte", "sergio", frase, [Copy.t("alba.admitir"), Copy.t("alba.callar")])
	else:
		return false
	return true


func responder(nodo: String, i: int):
	match nodo:
		"alba_puerta":
			d.objetivo("noticias")
		"alba_fijo":
			_sergio(true)
			d.objetivo("reencuentro")
		"alba_parte":
			d.datos.declaro = i == 0
			var frase := Copy.t("alba.juntos") if d.datos.get("consulto", false) else Copy.t("alba.firma")
			d.hablar("alba_cierre", "sergio", frase if i == 0 else Copy.t("alba.omitir"), [Copy.t("alba.dale")])
		"alba_cierre":
			d.objetivo("firmar")
