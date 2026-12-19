extends "res://pruebas/arnes.gd"
## El plano de apertura del martes (desvio_entrada.gd): la casa de los abuelos con cámara propia y fija,
## los dos textos, la mano que se lleva la mochila, el fundido, el corte a la vista de Nico y el control de
## vuelta, parado junto al auto. Y que se pueda pasar.
const Entrada = preload("res://desvio_entrada.gd")


func probar():
	await escena()
	await campana(j, false, true)
	var n = j.nico
	var e: RefCounted = d._dias[0].casa
	ver(e.campo != null and not e._casa.visible, "el decorado existe desde la carga y está oculto")
	ver(not e.campo.get_cull_mask_value(j.culpa.CAPA), "la cámara del plano no dibuja la capa de la culpa")
	var sol: bool = d.luz.sol.visible
	e.empezar(j)
	ver(j.ui.modo == "plano" and e.campo.current and not n.cam.current, "plano con cámara propia")
	ver(e._casa.visible and not d.luz.sol.visible, "la casa a la vista y sin el sol de afuera")
	ver(not j.hud.reloj.visible and j.hud.texto.visible, "sin reloj durante el plano, y con lugar para los textos")
	ver(e._casa.global_position.distance_to(n.global_position) > 100.0, "el decorado está lejos de la estación")
	var antes: Transform3D = e.campo.global_transform
	var mochila: Vector3 = e._mochila.position
	var fin := false
	var textos := []
	var t := 0.0
	while t < Entrada.MANO - .1:
		fin = e.avanzar(DT)
		t += DT
		if j.hud.texto.text != "" and not j.hud.texto.text in textos:
			textos.append(j.hud.texto.text)
	ver(
		textos == [Copy.t("martes.casa_cama"), Copy.t("martes.casa_mochila")], "los dos textos, en orden: %s" % [textos]
	)
	ver(not fin and e._mochila.position == mochila and not e._brazo.visible, "la mochila sigue en la silla")
	while t < Entrada.FUNDE - .1:
		fin = e.avanzar(DT)
		t += DT
	ver(e._brazo.visible and e._mochila.position.y > mochila.y + .5, "la mano levanta la mochila")
	ver(not fin and e.campo.global_transform == antes and not n.cam.current, "el plano es fijo hasta el corte")
	while t < Entrada.CORTE + .1:
		fin = e.avanzar(DT)
		t += DT
	ver(not fin and n.cam.current and not e._casa.visible, "al cortar, la vista es la de Nico y la casa se oculta")
	ver(d.luz.sol.visible == sol, "el sol vuelve a estar como estaba")
	while t < Entrada.FIN + .1:
		fin = e.avanzar(DT)
		t += DT
	ver(fin, "el plano termina solo")
	e.cerrar()
	await process_frame
	ver(n.cam.current and j.ui.modo == "" and j.hud.reloj.visible, "el control vuelve a Nico")
	ver(n.position.distance_to(Entrada.PIE) < .1 and not j.adentro, "arranca junto al auto, afuera")
	# Pasarlo: va derecho al fundido.
	e.empezar(j)
	e.avanzar(1.0)
	e.saltar()
	e.avanzar(DT)
	ver(e.t >= Entrada.FUNDE and e.t < Entrada.CORTE, "pasar el plano lleva al fundido: %.1f" % e.t)
	while not e.avanzar(DT):
		pass
	e.cerrar()
	ver(j.ui.modo == "" and n.cam.current and not e._casa.visible, "y termina igual")
	d.detener()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("ENTRADA | errores=", fallos)
	quit(1 if fallos else 0)
