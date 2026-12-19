extends Node3D
## El turno se reconstruye en el depósito, el fijo y la ventanilla.
const Copy = preload("res://copy.gd")
const Autos = preload("res://desvio_auto.gd")
var j
var d
var movil: Node3D
var reflejo: OmniLight3D
var reloj := 0.
var entrando := false


func montar(juego):
	j = juego
	d = j.desvio
	hide()


func fase(id: String, paso: String):
	if visible:
		j.sonido.descolgar()
		j.gente.ocultar("sergio")
		hide()
	if movil:
		movil.get_node("Casco").collision_layer = 0
		movil.hide()
	if id != "amanecer":
		return
	show()
	reloj = 0.
	entrando = false
	if d.datos.get("patrulla", false) or d.datos.get("testigo", false):
		if not movil:
			_armar()
		movil.show()
		movil.get_node("Casco").collision_layer = 1
	if paso in ["reencuentro", "firmar"]:
		_sergio(false)
	else:
		j.gente.ubicar("sergio", _espera(), -2.8 if movil and movil.visible else 1.28)
		j.gente._actores.sergio.area.collision_layer = 0
		j.gente.gesto("sergio", "escuchar" if movil and movil.visible else "reloj")
		j.sonido.llamada(d.h.FIJO)


func _armar():
	movil = Autos.armar(j.g, "movil")
	add_child(movil)
	movil.position = Vector3(-6.6, 0, -10.2)
	movil.rotation.y = -1.15
	for lado in [-1, 1]:
		j.g.box(movil, Vector3(.842 * lado, .715, .03), Vector3(.024, .32, 2.85), "#d3d7cf")
		j.g.label(movil, Copy.t("personaje.policia"), Vector3(.86 * lado, .71, .03), 1.13, "#182c4c", lado * PI / 2.)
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
		j.gente.gesto(
			"sergio",
			(
				"buscar_adentro"
				if d.datos.get("robo", false)
				else "retrovisor" if d.datos.get("denuncia", false) else "saludo_corto"
			)
		)
		j.sonido.play_fx("nudillos", d.h.VIDRIO)


func _espera() -> Vector3:
	return Vector3(-5.6, 0, -8.15) if movil and movil.visible else Vector3(-5.6, 0, -5.7)


func _sergio(caminar: bool):
	var fin := Vector3(1.48, 0, -4.68)
	entrando = caminar
	if caminar:
		j.gente.andar("sergio", [Vector3(-2.6, 0, -5.45), fin], 1.64 if d.datos.get("robo", false) else 1.39, 0.)
	else:
		j.gente.ubicar("sergio", fin, 0.)
		j.gente.mirar("sergio", j.nico.cam)


func texto(id: String) -> String:
	if id == "servicio" and not d.datos.get("marco", false):
		return Copy.t("amanecer.accion_revisar")
	if d.paso in ["umbral", "noticias"] and id == "fijo":
		return Copy.t("accion.atender_fijo")
	if d.paso == "reencuentro" and id in ["ventana", "sergio"]:
		return Copy.t("parte_manana.sergio_se_acerca") if entrando else Copy.t("parte_manana.accion_hablar")
	if id == "planilla_relevo" and d.paso != "firmar":
		return Copy.t("accion.consultar_planilla")
	return ""


func accion(id: String) -> bool:
	if id == "servicio" and not d.datos.get("marco", false):
		var marca := Copy.t("amanecer.telarana_intacta")
		if d.datos.get("robo", false):
			marca = Copy.t("amanecer.resto_carbonico")
		elif d.datos.get("cerrojo", false):
			marca = Copy.t("amanecer.pasador_rayado")
		elif d.datos.get("entro", false):
			marca = Copy.t("amanecer.pisada")
		if j.facon.marca_alba() != "":
			marca = j.facon.marca_alba()
		j.sonido.play_fx("chapa", j.edificio.puertas.servicio.area.global_position)
		d.hablar("alba_puerta", "nico", marca, [Copy.t("amanecer.nico_se_limpia")])
	elif d.paso in ["umbral", "noticias"] and id == "fijo":
		j.sonido.descolgar()
		if d.datos.get("casas", false):
			var voz := (
				Copy.t("amanecer.mariana_con_delfin")
				if d.datos.get("entrego", false)
				else Copy.t("amanecer.mariana_con_hermana")
			)
			d.hablar("alba_fijo", "telefono", voz, [Copy.t("amanecer.nico_responde_mariana")])
		elif d.datos.get("patrulla", false):
			d.hablar(
				"alba_fijo",
				"movil",
				Copy.t("amanecer.policia_confirma_hallazgo"),
				[Copy.t("amanecer.nico_informa_a_policia")]
			)
		else:
			d.hablar(
				"alba_fijo",
				"hermana",
				Copy.t("amanecer.hermana_busca_mariana"),
				[Copy.t("amanecer.nico_indica_cantera")]
			)
	elif d.paso == "reencuentro" and id in ["ventana", "sergio"]:
		if entrando and j.gente.en_camino("sergio"):
			d.aviso(Copy.t("parte_manana.sergio_se_acerca"))
			return true
		var frase := (
			Copy.t("parte_manana.sergio_ve_copia")
			if d.datos.get("prueba", false)
			else Copy.t("parte_manana.sergio_busca_planilla")
		)
		var admitir := Copy.t("parte_manana.nico_admite")
		var callar := Copy.t("parte_manana.nico_calla")
		if d.datos.get("firmo_beto", false):
			frase = Copy.t("parte_manana.sergio_pregunta_firma")
			admitir = Copy.t("parte_manana.nico_rectifica")
			callar = Copy.t("parte_manana.nico_posterga")
		elif d.datos.get("robo", false):
			frase = Copy.t("parte_manana.sergio_pregunta_por_robo")
		elif d.datos.get("denuncia", false):
			frase = Copy.t("parte_manana.sergio_menciona_denuncia")
		elif d.datos.get("consulto", false):
			frase = Copy.t("parte_manana.sergio_recuerda_consulta")
			admitir = Copy.t("parte_manana.nico_admite_flecha")
		d.hablar("alba_parte", "sergio", frase, [admitir, callar])
		j.gente.expresion("sergio", .74, .18, true)
	else:
		return false
	return true


func responder(nodo: String, i: int):
	match nodo:
		"alba_puerta":
			d.datos.marco = true
			if d.paso == "umbral":
				d.objetivo("noticias")
			else:
				d.guardar()
		"alba_fijo":
			_sergio(true)
			d.objetivo("reencuentro")
		"alba_parte":
			d.datos.declaro = i == 0
			var frase := Copy.t("parte_manana.sergio_pide_escribir")
			if i != 0:
				frase = (
					Copy.t("parte_manana.sergio_insiste")
					if d.datos.get("consulto", false)
					else Copy.t("parte_manana.sergio_se_desliga")
				)
			elif d.datos.get("firmo_beto", false):
				frase = Copy.t("parte_manana.sergio_pide_otra_hoja")
			elif d.datos.get("consulto", false):
				frase = Copy.t("parte_manana.sergio_asume_responsabilidad")
			elif d.datos.get("robo", false):
				frase = Copy.t("parte_manana.sergio_busca_candado")
			elif d.datos.get("denuncia", false):
				frase = Copy.t("parte_manana.sergio_pide_hora")
			elif d.datos.get("verifico", false):
				frase = Copy.t("parte_manana.sergio_pide_anotar_llamada")
			d.hablar("alba_cierre", "sergio", frase, [Copy.t("parte_manana.nico_pide_tiempo")])
			j.gente.gesto("sergio", "asentir" if i == 0 else "negar")
		"alba_cierre":
			d.objetivo("firmar")
