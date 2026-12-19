extends "res://pruebas/arnes.gd"
## El patrón del plano de apertura (desvio_entrada.gd): cámara propia con fundido, corte a la vista de Nico
## y el control de vuelta, parado en la vereda. El plano de cada día lo prueba su paquete.
const Entrada = preload("res://desvio_entrada.gd")


func probar():
	await escena()
	await campana(j, false, true)
	var n = j.nico
	var e := Entrada.new()
	e.empezar(j)
	ver(j.ui.modo == "plano" and e.campo.current and not n.cam.current, "plano desde el campo")
	ver(not j.hud.reloj.visible, "sin reloj durante el plano")
	var antes: Vector3 = e.campo.position
	var fin := false
	for i in ceili(Entrada.CORTE * 30.) - 2:
		fin = e.avanzar(DT)
	ver(not fin and e.campo.position != antes and not n.cam.current, "la cámara se mueve hasta el corte")
	for i in 4:
		fin = e.avanzar(DT)
	ver(not fin and n.cam.current, "al cortar, la vista es la de Nico")
	for i in ceili((Entrada.FIN - Entrada.CORTE) * 30.):
		fin = e.avanzar(DT)
	ver(fin, "el plano termina solo")
	e.cerrar()
	await process_frame
	ver(n.cam.current and j.ui.modo == "" and j.hud.reloj.visible, "el control vuelve a Nico")
	ver(not j.adentro and n.position.z < -5., "arranca en la vereda")
	d.detener()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("ENTRADA | errores=", fallos)
	quit(1 if fallos else 0)
