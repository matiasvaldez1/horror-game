extends "res://tmp_qa_mostrador_lib.gd"

func caso():
	Escenas.iniciar(j, escena("tareas"), true, false)
	await cuadros(2)
	h.llamar("equivocado")
	await cuadros(5)
	qlog("suena: llama=" + h.llama + " timbre.playing=" + str(j.sonido._timbre.playing))
	# salto del panel F1 a otro tramo y otra vez a Lista
	for id in ["tareas", "cierre", "caja"]:
		Escenas.iniciar(j, escena(id), true, false)
		await cuadros(5)
		qlog("tras saltar a " + id + ": etapa=" + h.etapa + " llama=" + h.llama + " timbre.playing=" + str(j.sonido._timbre.playing) + " cliente=" + h.cliente)
	Escenas.iniciar(j, escena("tareas"), true, false)
	await cuadros(2)
	for t in ["basura", "trapear", "reponer", "tanques"]:
		j.tareas.resolver(t)
	h.calma = 0.0
	h.reloj = h.CLIENTE_DESDE + 1.0
	h.avanzar(.1)
	qlog("Lista con reloj>=75: cliente=" + h.cliente + " llama=" + h.llama)
