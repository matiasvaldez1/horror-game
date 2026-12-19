extends "res://pruebas/arnes_persecucion.gd"
## La persecución del sábado jugada entera por cinco jugadores automáticos (arnes_persecucion.gd), con las
## invariantes de CINCO-DIAS-TECNICO.md §3.11 en cada paso:
##   · el quieto llega a la captura entre 10 y 12 min (cada máximo lo saca de su arena);
##   · el corredor no llega a la captura del tajamar antes de 7 min y pasa por los agarres;
##   · el sigiloso llega entre 8 y 11 min sin agarres;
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
		await retomar()
		await detalles()
		await rincon()
		await nokio()
	await terminar("PERSECUCION")
