extends RefCounted
## Una sola incidencia de cobro por partida: el billete de cincuenta ("vuelto") o la impresora atascada
## ("rollo"). La pide el día en su paso de cobrar y se guarda antes de preguntar, para que recargar no
## cambie lo que pasó.
const Copy = preload("res://copy.gd")
const CAJA := Vector3(-.53, 1.25, 2.44)
const INCIDENCIAS := ["vuelto", "rollo"]


## Devuelve si interrumpió el cobro con la incidencia pedida.
func intervenir(d, cual: String) -> bool:
	if cual not in INCIDENCIAS or d.datos.has("cobro_resuelto"):
		return false
	if not d.datos.has("incidencia"):
		d.datos.incidencia = cual
		d.guardar()
	if d.datos.incidencia != cual:
		return false
	if cual == "vuelto":
		d.j.local.visor.text = "50,00"
		d.j.sonido.play_fx("caja", CAJA)
		d.hablar(
			"vuelto",
			"nico",
			Copy.t("venta.billete_cincuenta"),
			[Copy.t("venta.dar_dos_billetes"), Copy.t("venta.dar_un_billete")]
		)
	else:
		d.j.local.visor.text = "E-02"
		d.j.sonido.play_fx("clic", CAJA)
		d.hablar(
			"rollo",
			"nico",
			Copy.t("venta.impresora_atascada"),
			[Copy.t("venta.abrir_tapa"), Copy.t("venta.apretar_avance")]
		)
	return true


func responder(d, nodo: String, i: int):
	if d.datos.get("incidencia", "") != nodo or d.datos.has("cobro_resuelto"):
		return
	if i == 1:
		d.j.sonido.play_fx("clic", CAJA)
		if nodo == "rollo":
			d.hablar("rollo", "nico", Copy.t("venta.rollo_trabado"), [Copy.t("venta.abrir_tapa")])
		else:
			d.hablar("vuelto", "nico", Copy.t("venta.falta_vuelto"), [Copy.t("venta.completar_vuelto")])
		return
	d.datos.cobro_resuelto = nodo
	if nodo == "rollo":
		d.j.sonido.play_fx("papel", CAJA)
	d.accion("caja")
	# El papel sube por la ranura y cae hacia el mostrador. El área conserva
	# su sitio para que se pueda retirar incluso antes de que termine de salir.
	var tira: Node3D = d.j.local.papel
	tira.position.y = .085
	tira.create_tween().tween_property(tira, "position:y", 0., .32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
