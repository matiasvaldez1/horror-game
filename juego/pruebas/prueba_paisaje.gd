extends SceneTree
## Con ventana también prueba los mandos del título y que el CRT espere la carga.
const Arnes = preload("res://pruebas/arnes.gd")
var fallos := 0


func _initialize():
	for k in [&"tn_archivo_ajustes", &"tn_partida", &"tn_ritmo"]:
		set_meta(k, "user://pampa_%d_%s.tmp" % [OS.get_process_id(), k])
	call_deferred("probar")


func ver(b: bool, motivo: String):
	if not b:
		printerr("FALLÓ ", motivo)
		fallos += 1


func probar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	var j = current_scene
	while j.carga:
		if j.titulo.sintonia:
			ver(not j.titulo.sintonia.playing, "silencio durante la carga")
		await process_frame
	await physics_frame
	var t = j.titulo
	if t.listo:
		t._mando(.1)
		ver(t.sintonia.playing and t._tubo.playing, "entrada de CRT y cortina")
		j.ui.apuntar(1)
		t._mando(.1)
		ver(t._perilla.playing, "cambio de opción")
		t._aceptar(1)
		ver(t._aceptar_fx.playing, "botón de confirmación")
	j.prueba = true
	j.poner_pausa(false)
	j.ui.instantaneo = true
	var d = j.desvio
	await Arnes.campana(j)
	ver(not t.listo or not t.sintonia.playing, "silencio al entrar")
	Arnes.momento(j, "dia")
	j.ui.limpiar()
	j.hud.aviso("")
	var s = j.sonido
	s.set_inside(false)
	var p = s.paisaje
	var casa = j.afueras.hogar
	casa.gira = true
	casa.tv.show()
	# El ventilador y el partido de la casa son de El Desvío: en «Ahora no» la casa es un decorado cerrado.
	if j.heredada:
		p.avanzar(s, j, Vector3(42., 0., 74.), .4)
		ver(p._partido != null and p._partido.playing and p._ventilador.playing, "aparatos de casa")
		casa.gira = false
		p.avanzar(s, j, Vector3(42., 0., 74.), .4)
		ver(not p._ventilador.playing and p._partido.playing, "el interruptor controla el motor")
	p.avanzar(s, j, Vector3(61., 0., 8.), 2.)
	ver((p._partido == null or not p._partido.playing) and p._ultimo != "", "del partido al corral")
	var animal = p._ultimo
	p.avanzar(s, j, Vector3(61., 0., 8.), 25.)
	ver(p._ultimo != animal, "sin repeticiones seguidas")
	var r = s.radio
	var notas := {}
	for minutos in [375., 650., 720., 980., 1081., 1215.]:
		notas[r._programa(minutos)] = true
	ver(notas.size() == 6 and r._programa(180.) == "", "seis franjas y madrugada en silencio")
	j.nico.position = Vector3(70., 0., 51.)
	d.vida._process(.25)
	r._process(1.5)
	ver(r._parte != null and r._parte.playing and r._parlante, "avisos en la vereda")
	j.nico.position = r.global_position
	d.vida._process(.25)
	r._process(.1)
	ver(r._parte != null and not r._parte.playing, "el aviso no sigue al jugador")
	j.historia.fijar_hora("16:20")
	j.hud.aviso("")
	r.prendida(true)
	r.estacion(r.PAMPA)
	s.tapado_radio = 0.  # Acabamos de teletransportar al oyente al mostrador.
	r._process(1.6)
	ver(r._parte != null and r._parte.playing and not r._parlante, "programa de la tarde")
	r.cortar(true)
	r._process(.4)
	ver(r._parte != null and not r._parte.playing, "obedece al corte de señal")
	s._noche(.1, 637.)
	ver(r.trasnoche == 0. and s.espera_trafico(637.) < s.espera_trafico(189.), "mañana sin trasnoche")
	d.detener()
	await j.apagar_audio_de_prueba()
	print("PAISAJE | fallos ", fallos)
	quit(int(fallos > 0))
