extends "res://pruebas/prueba_desvio.gd"


# Pendiente con dueño: el paquete la entrega rehecha. Mientras tanto corre contra El Desvío.
func _initialize():
	print(
		"PENDIENTE nokio: rehacer sobre el Nokio de la campaña nueva (apagado al empezar, señal por lugar); por ahora prueba el aparato con El Desvío"
	)
	super()


func probar():
	await escena()
	empezar(false)
	var c = j.celular
	j.hud.tiempo = 0.
	c.aviso_pendiente(8.)
	ver(d.datos.get("aviso_manana", false), "vibra al recibir el primer mensaje")
	tecla(KEY_C)
	ver(j.lectura == "sms" and c.visible and c.actual == 1 and c.mensajes().size() == 2, "mensaje de mamá")
	tecla(KEY_E)
	tecla(KEY_DOWN)
	tecla(KEY_E)
	ver(c.modo == "aviso" and d.leer().datos.get("envio_1", []).front() == 1, "guardar respuesta")
	tecla(KEY_LEFT)
	ver(c.modo == "salida" and c.lineas.size() == 1, "un enviado")
	tecla(KEY_LEFT)
	tecla(KEY_DOWN)
	tecla(KEY_DOWN)
	tecla(KEY_E)
	ver(c.modo == "agenda", "contactos")
	tecla(KEY_E)
	ver(d.leer().datos.get("llamo_mama", false), "llamada guardada")
	tecla(KEY_C)
	ver(not c.visible and j.lectura == "", "volver al turno")
	d.ir("comprobar", "revisar", true)
	tecla(KEY_C)
	ver(c.mensajes().size() == 5, "sin adelantar el amanecer, con el mensaje de mamá de la tarde")
	tecla(KEY_E)
	tecla(KEY_E)
	ver(c.aviso == Copy.t("movi.fallo") and not d.datos.has("envio_4"), "no despachar sin red")
	tecla(KEY_LEFT)
	tecla(KEY_LEFT)
	ver(c.modo == "inicio" and c.lineas.size() == 5, "leer sin señal")
	j.ver("ticket", "Ticket", "1")
	ver(not c.visible and j.lectura == "ticket", "dejar el celular")
	j.cerrar()
	d.datos.patrulla = true
	ver(d.texto("fijo") == Copy.t("movi.marcar_casa"), "llamada después de pedir ayuda")
	usar("fijo")
	resp()
	resp()
	ver(
		d.paso == "revisar" and not d._llamar_a_casa() and d.leer().datos.has("llamada_fijo_casa"),
		"conservar la misión"
	)
	print("Celular · ", fallos, " fallos")
	await j.apagar_audio_de_prueba()
	quit(int(fallos > 0))
