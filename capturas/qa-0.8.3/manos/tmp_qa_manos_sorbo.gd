extends "res://tmp_qa_manos_base.gd"

func listo():
	# Mate armado y cebado con el termo, en la mano, mirando al frente sobre el mostrador.
	m.reiniciar()
	await cuadros(3)
	await mirar(Vector3(.37, .02, 3.25), m.mate.global_position)
	o.agarrar(m.mate)
	await cuadros(10)
	m._cebar("termo")
	m.tapada = false
	await cuadros(10)

func estado(t: String):
	print("%s: sorbos=%d cebado=%s cargado=%s puesta=%s fase='%s' sorbo=%.2f mano=%s mate=%s bombilla vis=%s" % [t, m.sorbos, m.cebado, m.cargado, m.puesta, o.fase, o.sorbo, o.mano, m.mate.global_position, m.bombilla.visible])

func prueba():
	# S1: Q antes de tocar los labios.
	await listo()
	estado("S1 antes")
	tecla(KEY_R)
	await cuadros(5)
	estado("S1 subiendo")
	tecla(KEY_Q)
	await segundos(2.0)
	estado("S1 tras Q")
	# S2: Q con la bombilla en la boca.
	await listo()
	tecla(KEY_R)
	await segundos(.5)
	estado("S2 en la boca")
	var avisos_antes: String = j.hud.get("_aviso_texto") if j.hud.get("_aviso_texto") != null else ""
	tecla(KEY_Q)
	var maxv := 0.0
	for i in 60:
		await physics_frame
		maxv = maxf(maxv, m.mate.linear_velocity.length())
	estado("S2 tras Q (vel max %.2f)" % maxv)
	# S3: pausa a mitad y despausa.
	await listo()
	tecla(KEY_R)
	await segundos(.5)
	tecla(KEY_ESCAPE)
	await segundos(.5)
	estado("S3 en pausa")
	tecla(KEY_ESCAPE)
	await segundos(1.0)
	estado("S3 despausado")
	# S4: revolear el mate en la boca.
	await listo()
	tecla(KEY_R)
	await segundos(.5)
	boton(MOUSE_BUTTON_LEFT, true)
	await segundos(.6)
	boton(MOUSE_BUTTON_LEFT, false)
	await segundos(3.0)
	estado("S4 revoleado")
	await segundos(3.0)
	estado("S4 +3s")
	print("   bombilla en ", m.bombilla.global_position, " visible ", m.bombilla.visible, " layer ", m.bombilla.collision_layer)
	# S5: agarrar la yerba con E mirando el paquete a mitad del sorbo.
	await listo()
	tecla(KEY_R)
	await segundos(.5)
	await mirar(j.nico.position, m.yerba.global_position)
	print("   blanco ", j.blanco, " accion ", m.accion(o.mano, j.blanco))
	tecla(KEY_E)
	await segundos(1.5)
	estado("S5 E sobre la yerba")
	# S6: cebar con el termo durante el último sorbo.
	await listo()
	m.sorbos = 1
	tecla(KEY_R)
	await segundos(.55)
	estado("S6 ultimo en la boca")
	await mirar(j.nico.position, m.termo.global_position)
	print("   blanco ", j.blanco, " accion ", m.accion(o.mano, j.blanco))
	tecla(KEY_E)
	await cuadros(2)
	estado("S6 cebado en la boca")
	await segundos(2.0)
	estado("S6 despues")
