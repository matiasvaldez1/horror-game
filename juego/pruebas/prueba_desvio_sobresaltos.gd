extends "res://pruebas/arnes.gd"
## Los sobresaltos según lo que hace Nico (desvio_sobresaltos.gd), con RNG fijo y reloj manual: pasa uno
## cuando Nico está en la situación y esperó lo suyo, no dos en el mismo tramo, nunca en un tramo tenso, y
## la sacudida de la puerta vuelve a su lugar.
const Sobresaltos = preload("res://desvio_sobresaltos.gd")
const Tramos = preload("res://tramos.gd")
var s


func correr_hasta(segundos: float) -> String:
	for i in ceili(segundos * 30.):
		var tipo: String = s.avanzar(j, DT)
		s.animar(j, DT)
		if tipo != "":
			return tipo
	return ""


func probar():
	await escena()
	await campana(j, false, true)
	s = Sobresaltos.new()
	s._azar.seed = 24
	momento(j, "tarde")
	ver(Tramos.rasgo(d.fase, "sonido") != "tenso", "un tramo calmo")
	# Parado en el salón, sin hacer nada: no hay situación.
	j.nico.position = Vector3(-2.9, 0, 1)
	ver(correr_hasta(30.) == "", "sin situación no pasa nada")
	# Adentro del baño con la puerta cerrada: el tirador.
	var puerta: Dictionary = j.edificio.puertas.bano
	var origen: float = puerta.hoja.position.z
	j.nico.position = Vector3(10.2, 0, -1.2)
	ver(j.inquietud._en_bano(j.nico.position) and not puerta.abierta, "Nico en el baño con la puerta cerrada")
	ver(correr_hasta(6.) == "tirador", "tiran del tirador")
	ver(s.hechos(j).cuantos == 1 and s.hechos(j).tramo == d.fase, "queda anotado en la partida")
	for i in 30:
		s.animar(j, DT)
	ver(is_equal_approx(puerta.hoja.position.z, origen), "la hoja vuelve a su lugar")
	ver(correr_hasta(120.) == "", "no hay dos en el mismo tramo")
	# En otro tramo calmo la misma situación no se repite.
	momento(j, "atardecer")
	j.nico.position = Vector3(10.2, 0, -1.2)
	ver(correr_hasta(120.) == "", "la misma situación no se repite")
	# En un tramo tenso, nunca.
	momento(j, "climax")
	ver(Tramos.rasgo(d.fase, "sonido") == "tenso", "un tramo tenso")
	s.hechos(j).usados.clear()
	s.reiniciar()
	j.nico.position = Vector3(10.2, 0, -1.2)
	ver(correr_hasta(60.) == "", "en lo tenso no hay sobresaltos sueltos")
	d.detener()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("SOBRESALTOS | errores=", fallos)
	quit(1 if fallos else 0)
