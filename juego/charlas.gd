extends RefCounted
## Conversaciones de la libreta: Nico anota lo importante de cada charla, con la hora y quién.
## episodio.hablar() avisa cada nodo de diálogo; acá se guarda la primera vez que se oyó y la
## libreta decide qué anotar con lo que se eligió. No se transcribe nada: una o dos líneas por charla.
const Copy = preload("res://copy.gd")


## Primera vez que suena un nodo de charla en la partida. [hora, quien lo dijo]
static func anotar(d, accion: String, nombre: String):
	if not d.activo or d.fase.is_empty():
		return
	var nodo := accion.trim_prefix("d/")
	if not d.datos.has("charlas"):
		d.datos.charlas = {}
	if not d.datos.charlas.has(nodo):
		d.datos.charlas[nodo] = [d.j.hud.reloj.text, nombre]


## Para otros sistemas (vecinos, Mariana de día, Chiquito): una anotación propia con su clave de textos.md.
## Se guarda una sola vez por clave, con la hora del reloj y el nombre como lo conoce Nico.
static func agregar(d, clave: String, nombre: String):
	if not d.datos.has("charlas_propias"):
		d.datos.charlas_propias = {}
	if not d.datos.charlas_propias.has(clave):
		d.datos.charlas_propias[clave] = [d.j.hud.reloj.text, nombre]


## Qué anota de cada nodo según lo que pasó. "" si de esa charla no anota nada.
static func _nota(d, nodo: String) -> String:
	var x: Dictionary = d.datos
	match nodo:
		"inicio":
			return Copy.t("charla.sergio_encargo")
		"fotos":
			return Copy.t("charla.elvira_chata") if x.get("pregunto_chata", false) else Copy.t("charla.elvira_revista")
		"remis":
			return Copy.t("charla.remisero")
		"cubiertas":
			return Copy.t("charla.sergio_llave")
		"casa_mentira":
			return Copy.t("charla.mama_rocio")
		"pasado_privado":
			return Copy.t("charla.privado")
		"pasado_rocio":
			match x.get("rocio_dijo", ""):
				"mentira":
					return Copy.t("charla.rocio_mentira")
				"corto":
					return Copy.t("charla.rocio_corto")
			return Copy.t("charla.rocio")
		"pasado_sergio":
			return Copy.t("charla.sergio_osvaldo") if x.get("sergio_historial", "") != "corto" else ""
		"vial":
			return Copy.t("charla.beto_nombre")
		"confirmar":
			if not x.has("solo"):
				return ""
			return Copy.t("charla.beto_solo") if x.solo else Copy.t("charla.beto_dos")
		"relevo":
			return Copy.t("charla.sergio_relevo")
		"pasado_capital":
			return Copy.t("charla.capital_si") if x.get("capital_dijo", "") == "si" else Copy.t("charla.capital_no")
		"familia":
			if not x.has("flecha_familia"):
				return Copy.t("charla.familia")
			return Copy.t("charla.familia_flecha") if x.flecha_familia else Copy.t("charla.familia_kiosco")
		"oscar":
			return Copy.t("charla.oscar")
		"clio":
			return Copy.t("charla.mariana_hermana") if x.get("fijo", false) else Copy.t("charla.mariana_delfin")
		"ruben":
			return Copy.t("charla.ruben_chaleco")
		"bici_beto":
			return Copy.t("charla.ruben_beto")
		"llamada":
			return Copy.t("charla.mariana_porton")
		"rastro_radio":
			return Copy.t("charla.elvira_vales")
		"ultimo":
			if not x.has("testigo"):
				return ""
			return Copy.t("charla.viajero_avisa") if x.testigo else Copy.t("charla.viajero_cartel")
		"amenaza":
			return Copy.t("charla.beto_ventanilla")
		"alba_parte":
			if not x.has("declaro"):
				return ""
			return Copy.t("charla.sergio_declara") if x.declaro else Copy.t("charla.sergio_callo")
	return ""


## [hora, quien, texto], de la más vieja a la más nueva. `quien` vacío trae todas.
static func lista(d, quien := "") -> Array:
	var r := []
	var charlas: Dictionary = d.datos.get("charlas", {})
	for nodo in charlas:
		var texto := _nota(d, nodo)
		var c: Array = charlas[nodo]
		if texto != "" and (quien == "" or c[1] == quien):
			r.append([c[0], c[1], texto])
	var propias: Dictionary = d.datos.get("charlas_propias", {})
	for clave in propias:
		var c: Array = propias[clave]
		if quien == "" or c[1] == quien:
			r.append([c[0], c[1], Copy.t(clave)])
	r.sort_custom(func(a, b): return _minutos(a[0]) < _minutos(b[0]))
	return r


## Los nombres que aparecen en las charlas anotadas, en el orden en que Nico los conoció.
static func gente(d) -> Array:
	var r := []
	for c in lista(d):
		if c[1] not in r:
			r.append(c[1])
	return r


static func _minutos(hora: String) -> int:
	# El turno empieza a las diez y termina a la mañana siguiente.
	return posmod(int(hora.left(2)) - 10, 24) * 60 + int(hora.right(2))
