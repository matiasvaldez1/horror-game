extends RefCounted
## Botonera de la música en el panel F1 (dev.gd): cada estado de musica.gd a un clic, con el juego en pausa.
## Al cerrar el panel la música queda como se la dejó, para oírla contra los pasos y la respiración.


static func montar(dev) -> void:
	var m = dev.j.get("musica")
	if m == null:
		return
	var caja: ColorRect = dev.fondo(dev.panel, 24, 196, 434, 206, dev.TINTA)
	dev.fondo(caja, 0, 0, 434, 3, dev.MENTA)
	caja.name = "Musica"
	dev.texto(caja, "Música", 12, 8, 80, 24, 14)
	var pedir := func(hacer: Callable):
		m.escuchar_en_pausa(true)
		hacer.call()
	dev.texto(caja, "Tensión", 12, 38, 80, 24, 13, dev.SUAVE)
	for i in 5:
		var nivel: float = i * .25
		dev.boton(caja, str(nivel), 96 + i * 66, 36, 62, 26, pedir.bind(func(): m.tension(nivel)))
	dev.texto(caja, "Julián", 12, 68, 80, 24, 13, dev.SUAVE)
	var estados := ["", "recorre", "sospecha", "persigue", "agarra"]
	for i in estados.size():
		var estado: String = estados[i]
		dev.boton(
			caja, estado if estado != "" else "—", 96 + i * 66, 66, 62, 26, pedir.bind(func(): m.persecucion(estado))
		)
	dev.texto(caja, "Piezas", 12, 98, 80, 24, 13, dev.SUAVE)
	var piezas: Array = m.PIEZAS.keys()
	for i in piezas.size():
		var id: String = piezas[i]
		dev.boton(caja, id.trim_prefix("final_"), 96 + i * 82, 96, 79, 26, pedir.bind(func(): m.pieza(id)))
	dev.boton(caja, "Callar", 96, 126, 79, 26, pedir.bind(func(): m.callar()))
	dev.boton(caja, "Fundir 3 s", 178, 126, 79, 26, pedir.bind(func(): m.callar(3.0)))
	var veda: Button = dev.boton(caja, "Veda", 260, 126, 79, 26, pedir.bind(func(): m.vedar(not m.vedada)))
	var informe: Label = dev.texto(caja, "", 12, 156, 412, 46, 12, dev.MENTA)
	informe.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var reloj := Timer.new()
	reloj.wait_time = .1
	reloj.autostart = true
	caja.add_child(reloj)
	reloj.timeout.connect(
		func():
			if dev.panel.visible:
				dev.marcar(veda, m.vedada)
				informe.text = resumen(m)
	)
	# Al cerrar el panel la música vuelve a pausarse con el mundo, como en el juego.
	dev.panel.visibility_changed.connect(
		func():
			if not dev.panel.visible:
				m.escuchar_en_pausa(false)
	)


static func resumen(m) -> String:
	var s: Dictionary = m.sonando()
	var capas := PackedStringArray()
	for capa in s.capas:
		capas.append("%s %.2f" % [str(capa).get_slice("_", 1), s.capas[capa]])
	var que: String = s.grupo if s.grupo != "" else "nada"
	if s.grupo == "pieza":
		que = "pieza " + s.pieza
	elif s.grupo == "persecucion":
		que += " (" + s.estado + ")"
	var frenos := PackedStringArray()
	if s.vedada:
		frenos.append("veda")
	if s.silencio:
		frenos.append("silencio del campo")
	if s.respiro > 0.0:
		frenos.append("respiro %.1f s" % s.respiro)
	if s.linea > 0.0:
		frenos.append("corte %.1f s" % s.linea)
	if s.espera > 0.0:
		frenos.append("sube en %.1f s" % s.espera)
	if s.cortada:
		frenos.append("cortada tras el agarre")
	if s.habla > .01:
		frenos.append("bajo la voz %d %%" % roundi(s.habla * 100.0))
	return "%s   %s\n%s" % [que, "  ".join(capas), "  ·  ".join(frenos)]
