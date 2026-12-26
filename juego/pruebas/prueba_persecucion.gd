extends "res://pruebas/arnes_persecucion.gd"
## La persecución del sábado jugada entera por cinco jugadores automáticos (arnes_persecucion.gd), con las
## invariantes de CINCO-DIAS-TECNICO.md §3.11 en cada paso:
##   · el quieto llega a la captura en menos de ocho minutos (cada máximo lo saca de su arena);
##   · el corredor gana tiempo en el sendero y pasa por los agarres;
##   · el sigiloso llega entre 5 y 6 min sin agarres;
##   · al que vuelve lo devuelve el cerco y Julián lo encuentra;
##   · el plantado (el quieto de después de la revelación) llega con sab_quieto.
## Además: cada arista se pisa con cada estado de las puertas, retomar reproduce la entrada de cada arena y
## abrir el Nokio no detiene nada y, con los agarres gastados, un rincón lejos del grafo no lo deja parado.
## Las veinte semillas por arena están en prueba_persecucion_azar.gd.


## Con `-- --perfil sigiloso` (uno o varios) juega sólo esas partidas: para afinar una arena.
func probar():
	var perfiles := ["quieto", "corredor", "sigiloso", "vuelve", "plantado"]
	var pedidos := []
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--perfil":
			for perfil in args.slice(i + 1):
				if perfil in perfiles:
					pedidos.append(perfil)
	await montar_mundo()
	aristas()
	for perfil in perfiles:
		if pedidos.is_empty() or perfil in pedidos:
			await partida(perfil)
	if pedidos.is_empty():
		voz_en_el_monte()
		await retomar()
		await detalles()
		await rincon()
		await nokio()
	await terminar("PERSECUCION")


## Misma hora, dos posiciones. El disparador es llegar a la bifurcación, incluso si Julián va atrás.
func voz_en_el_monte():
	preparar(2, false)
	p._aparecer("boca")
	j.nico.position = p.nodos.s7
	ver(p._voz_monte() == "", "a solas en la boca del sendero no llega el recuerdo todavía")
	j.nico.position = p.nodos.s9
	ver(p._voz_monte() == "c_acompanar", "el recuerdo empieza al avanzar")
	d.datos.erase("sab_oyo_minuto")
	ver(p._decir("c_acompanar", true), "Julián dice la primera mitad")
	ver(not d.datos.get("sab_oyo_minuto", false), "una sola línea no acorta la confesión")
	ver(p._voz_monte() == "", "la segunda parte espera el cruce")
	j.nico.position = p.nodos.bif
	ver(p._voz_monte() == "c_minuto", "al llegar al cruce vuelve la frase del miércoles")
	ver(p._decir("c_minuto", true), "Julián termina el recuerdo")
	ver(d.datos.get("sab_oyo_minuto", false), "el final recuerda que ya se oyeron las dos partes")
	p._abierta = true
	j.nico.position = p.nodos.s9
	d.datos.vie_vio_julian = true
	ver(p._voz_monte() != "c_gomas", "si vio la cámara, Julián no explica las cubiertas")
	d.datos.erase("vie_vio_julian")
	ver(p._voz_monte() == "c_gomas", "si se perdió la cámara puede escucharlo de Julián")
	var antes: Dictionary = d.datos.decisiones.duplicate()
	for variante in ["miro", "no_miro", "volvio"]:
		d.datos.decisiones.tapar = variante
		ver(p._vale("c_pala") == (variante == "volvio"), "Julián sólo vio la pala si Nico volvió al claro")
	d.datos.decisiones = antes
	p.limpiar()
