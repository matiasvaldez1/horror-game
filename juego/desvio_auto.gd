extends RefCounted
## Vehículos del turno y los mismos coches en el camino. La trompa apunta a -Z.
## El largo, el techo y la carga hacen reconocible cada silueta aun sin ver la patente.
const Copy = preload("res://copy.gd")
const DATOS := {
	"feria": ["SDT 562", "#377675", .87, 2.04, 1.67, .34],
	"movil": ["FBD 264", "#233853", .83, 2.05, 1.42, 1.31],
	# Dominio, chapa, semiancho, semilargo, techo, final del habitáculo.
	"vial": ["VDL 731", "#e26922", .87, 2.04, 1.67, .34],
	"familia": ["CTP 219", "#39745a", .81, 2.0, 1.51, 1.72],
	"matrimonio": ["RNV 058", "#782e3c", .83, 2.05, 1.42, 1.31],
	"clio": ["BXR 406", "#e4e2d3", .795, 1.84, 1.405, 1.65],
	"ruben": ["BFA 745", "#8b4938", .98, 2.66, 2.52, .31],
	"aviso": ["DQB 318", "#254979", .84, 1.96, 1.48, 1.46],
	# El auto de Nico: un sedán blanco viejo, con chapa de Buenos Aires.
	"nico": ["CQM 482", "#dcdacb", .83, 2.0, 1.45, 1.38],
	# 00:13. Un sedán oscuro con la chapa tapada de barro.
	"noche": ["", "#2c3034", .83, 2.0, 1.45, 1.38],
}
const GOMA := "#1d2024"
const CROMO := "#a5a699"
const SOMBRA := "#27292c"


static func _nodo(padre: Node3D, nombre: String, pos := Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.name = nombre
	n.position = pos
	padre.add_child(n)
	return n


static func armar(g, tipo: String, cristal: Material = null) -> Node3D:
	var abandonado := tipo == "clio_abandonado"
	if abandonado:
		tipo = "clio"
	var datos: Array = DATOS[tipo]
	var chapa: String = datos[1]
	var ancho: float = datos[2]
	var largo: float = datos[3]
	var techo: float = datos[4]
	var cola: float = datos[5]
	var camion := tipo == "ruben"
	var piso := 1.27 if camion else .93
	var frente := -1.93 if camion else -1.05
	var base := -.6 if not camion else -1.72
	var fin := cola - (.37 if tipo in ["matrimonio", "aviso", "clio"] else .12)
	var alto := techo - piso
	var radio := .434 if camion else .313
	var carro := Node3D.new()
	carro.name = "Coche_" + tipo
	carro.set_meta("patente", datos[0])
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "Casco"
	cuerpo.position.y = (piso + .095) * .5
	carro.add_child(cuerpo)
	g.shape(cuerpo, Vector3(ancho * 2, piso - .095, 2 * largo))
	# La caja del techo no debe tapar con una pared invisible el vidrio inclinado.
	g.shape(cuerpo, Vector3(ancho * 1.85, alto, fin - base))
	cuerpo.get_child(1).position = Vector3(0, piso + alto * .5 - cuerpo.position.y, (fin + base) * .5)
	var faros := _nodo(carro, "Faros")
	var balizas := _nodo(carro, "Balizas")
	var piloto := _nodo(carro, "Conductor")
	var pasajeros := _nodo(carro, "Pasajeros")
	var puerta := _nodo(carro, "Puerta", Vector3(-ancho, 0, frente))
	var ruedas := _nodo(carro, "Ruedas")
	var caja := _nodo(carro, "Chapa")
	if cristal == null:
		var vidrio := StandardMaterial3D.new()
		vidrio.albedo_color = Color(.11, .19, .25, .52)
		vidrio.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		vidrio.cull_mode = BaseMaterial3D.CULL_DISABLED
		vidrio.roughness = .13
		cristal = vidrio
	# Piso, guardabarros, capot, zócalos, tablero. La puerta es una pieza aparte.
	g.box(caja, Vector3(0, .374, 0), Vector3(ancho * 1.93, .18, 2 * largo), GOMA)
	g.box(
		caja, Vector3(0, (piso + .43) / 2, (-largo + frente) / 2), Vector3(2 * ancho, piso - .43, largo + frente), chapa
	)
	g.box(caja, Vector3(0, (piso + .43) / 2, (largo + .09) / 2), Vector3(2 * ancho, piso - .43, largo - .09), chapa)
	g.box(caja, Vector3(0, piso, frente + .1), Vector3(ancho * 1.89, .115, .31), SOMBRA)
	g.box(caja, Vector3(0, techo, (fin + base) / 2), Vector3(ancho * 1.88, .07, fin - base + .08), chapa)
	var borde := ancho - .046
	for lado in [-1, 1]:
		var x: float = lado * borde
		var hoja := puerta if lado < 0 else caja
		var eje := Vector3.ZERO if lado > 0 else puerta.position
		g.box(
			hoja, Vector3(x, (piso + .43) / 2, (frente + .09) / 2) - eje, Vector3(.091, piso - .43, .09 - frente), chapa
		)
		g.box(hoja, Vector3((ancho + .016) * lado, piso - .105, -.06) - eje, Vector3(.045, .036, .16), GOMA)
		g.box(hoja, Vector3((ancho + .073) * lado, piso + .07, frente + .12) - eje, Vector3(.205, .104, .138), SOMBRA)
		g.box(hoja, Vector3((ancho + .073) * lado, piso + .07, frente + .194) - eje, Vector3(.165, .079, .014), CROMO)
		g.box(hoja, Vector3(x, piso + alto / 2, .063) - eje, Vector3(.059, alto, .061), GOMA)
		if tipo == "vial":
			# El nombre va en la hoja móvil. La cinta deja al descubierto la línea de abajo.
			var placa := Vector3((ancho + .005) * lado, .667, -.53) - eje
			g.box(hoja, placa, Vector3(.009, .255, .77), "#dfd4ae")
			g.box(hoja, placa + Vector3(.009 * lado, .084, 0), Vector3(.006, .081, .79), "#de551b").rotation.x = (
				.039 * lado
			)
			g.label(
				hoja, Copy.t("carteles.cantera"), placa + Vector3(.014 * lado, -.038, 0), .67, "#372c20", lado * PI / 2
			)
		# Tapizado, apoyabrazos, pestillo y manivela del levantavidrios.
		var cara := Vector3((ancho - .103) * lado, piso - .25, frente + .55) - eje
		g.box(hoja, cara, Vector3(.026, .448, 1.034), "#373837")
		g.box(hoja, cara + Vector3(-.017 * lado, .052, .05), Vector3(.019, .233, .794), "#5a5552")
		g.box(hoja, cara + Vector3(-.06 * lado, .011, .048), Vector3(.082, .064, .409), "#222224")
		g.box(hoja, cara + Vector3(-.041 * lado, .135, -.19), Vector3(.023, .059, .154), "#242426")
		g.box(hoja, cara + Vector3(-.063 * lado, .14, -.196), Vector3(.018, .018, .092), CROMO)
		g.box(hoja, cara + Vector3(-.044 * lado, -.091, -.287), Vector3(.034, .023, .127), "#17171a").rotation.x = -.62
		g.cyl(hoja, cara + Vector3(-.081 * lado, -.118, -.334), .029, .061, GOMA).rotation.z = PI / 2
		# Cristal trapezoidal y parante, solidarios con la bisagra al abrirse.
		_vidrio(
			hoja,
			cristal,
			Vector3(x, piso, frente) - eje,
			Vector3(x, techo, base) - eje,
			Vector3(x, techo, .049) - eje,
			Vector3(x, piso, .049) - eje
		)
		_varilla(g, hoja, Vector3(x, piso, frente) - eje, Vector3(x, techo, base) - eje, .062, chapa)
		_vidrio(
			caja, cristal, Vector3(x, piso, .09), Vector3(x, techo, .09), Vector3(x, techo, fin), Vector3(x, piso, cola)
		)
		_varilla(g, caja, Vector3(x, piso, cola), Vector3(x, techo, fin), .135, chapa)
		# Butacas y pasajeros. Sólo desaparece el conductor al bajarse.
		g.box(caja, Vector3(.39 * lado, piso - .16, -.23), Vector3(.55, .16, .73), SOMBRA)
		g.box(caja, Vector3(.39 * lado, piso, .015), Vector3(.49, .44, .14), "#37393a").rotation.x = .14
		g.box(caja, Vector3(.39 * lado, piso + .25, .05), Vector3(.31, .145, .12), SOMBRA)
		if lado < 0 or tipo in ["familia", "matrimonio"]:
			var donde := piloto if lado < 0 else pasajeros
			var pelo := "#795938" if lado > 0 else "#29251d"
			var traje := "#d86e22" if tipo == "vial" else ("#714135" if lado > 0 else "#34435b")
			g.box(donde, Vector3(.39 * lado, piso + .015, -.19), Vector3(.417, .32, .238), traje)
			g.cyl(donde, Vector3(.39 * lado, piso + .267, -.21), .106, .208, "#a17555", 9)
			g.cyl(donde, Vector3(.39 * lado, piso + .35, -.202), .115, .104, pelo, 9)
			g.box(donde, Vector3(.39 * lado, piso + .279, -.309), Vector3(.141, .023, .016), "#523d34")
		if tipo in ["familia", "clio", "matrimonio", "aviso"]:
			g.box(caja, Vector3(.37 * lado, .978, 1.017), Vector3(.57, .29, .151), SOMBRA)
			if lado > 0 and tipo == "familia":
				var nene := _nodo(pasajeros, "Nene", Vector3(.32, 1.177, .768))
				g.cyl(nene, Vector3.ZERO, .093, .148, "#b68a67", 9)
				g.cyl(nene, Vector3(0, .062, .012), .102, .084, "#513d2c", 9)
				for ojo in [-.035, .035]:
					g.box(nene, Vector3(ojo, .007, -.086), Vector3(.016, .013, .013), GOMA)
				g.box(pasajeros, Vector3(.32, .991, .79), Vector3(.316, .231, .19), "#d7ac55")
		# Ruedas con una cruceta de metal que deja ver la velocidad de giro.
		for eje_z in [-largo + .63, largo - .64]:
			var r := _nodo(ruedas, "Rueda", Vector3(x, radio - .009, eje_z))
			g.cyl(r, Vector3.ZERO, radio, .21, GOMA, 14).rotation.z = PI / 2
			g.cyl(r, Vector3(lado * .108, 0, 0), radio * .63, .022, CROMO, 10).rotation.z = PI / 2
			for giro in [0, PI / 2]:
				g.box(r, Vector3(lado * .124, 0, 0), Vector3(.02, .044, radio * .98), "#636769").rotation.x = giro
		# Frente y cola con chapa negra y caracteres claros, previos al Mercosur.
		g.box(caja, Vector3(0, .47, largo * lado), Vector3(2 * ancho + .05, .157, .117), SOMBRA)
		g.box(caja, Vector3(0, .514, (largo + .072) * lado), Vector3(.45, .132, .033), "#12161d")
		g.label(caja, datos[0], Vector3(0, .514, (largo + .094) * lado), .39, "#fcfbec", PI if lado < 0 else 0)
		for z in [-largo, largo]:
			var color := "#ede6c6" if z < 0 else "#da3824"
			var signo := signf(z)
			g.box(caja, Vector3((ancho - .24) * lado, .739, z), Vector3(.312, .144, .042), color)
			g.box(
				faros,
				Vector3((ancho - .24) * lado, .739, z + .026 * signo),
				Vector3(.306, .14, .016),
				color,
				false,
				1.65
			)
			g.box(caja, Vector3((ancho - .053) * lado, .74, z), Vector3(.08, .14, .042), "#9a5424")
			g.box(
				balizas,
				Vector3((ancho - .053) * lado, .74, z + .026 * signo),
				Vector3(.08, .14, .018),
				"#ff9e2a",
				false,
				3.2
			)
	if tipo != "ruben":
		for k in 12:
			var a := k * TAU / 12
			var b := (k + 1) * TAU / 12
			var izq := Vector3(-.382, .968, -.56) + Vector3(cos(a) * .168, sin(a) * .151, -sin(a) * .073)
			var der := Vector3(-.382, .968, -.56) + Vector3(cos(b) * .168, sin(b) * .151, -sin(b) * .073)
			var l: MeshInstance3D = g.box(
				caja, (izq + der) * .5, Vector3(.023, .024, izq.distance_to(der) + .005), GOMA
			)
			l.basis = Basis.looking_at(der - izq, Vector3.BACK).scaled_local(l.scale)
		g.box(caja, Vector3(-.382, .968, -.56), Vector3(.32, .053, .04), GOMA)
		g.box(caja, Vector3(-.382, .919, -.667), Vector3(.06, .063, .224), GOMA).rotation.x = -.4
	g.box(caja, Vector3(0, .741, -largo - .009), Vector3(2 * ancho - .815, .197, .05), GOMA)
	g.box(caja, Vector3(0, .815, largo + .011), Vector3(.233, .048, .026), GOMA)
	g.box(caja, Vector3(-ancho + .234, .864, largo + .012), Vector3(.221, .023, .016), CROMO)
	for y in [.68, .74, .8]:
		g.box(caja, Vector3(0, y, -largo - .04), Vector3(2 * ancho - .867, .015, .009), CROMO)
	g.box(caja, Vector3(-ancho - .004, .85, 1.094), Vector3(.014, .114, .14), GOMA)
	_vidrio(
		caja,
		cristal,
		Vector3(-borde, piso, frente),
		Vector3(-borde, techo, base),
		Vector3(borde, techo, base),
		Vector3(borde, piso, frente)
	)
	_vidrio(
		caja,
		cristal,
		Vector3(-borde, piso, cola),
		Vector3(-borde, techo, fin),
		Vector3(borde, techo, fin),
		Vector3(borde, piso, cola)
	)
	if tipo == "vial":
		# Caja abierta, conos anidados y baliza ámbar sobre la cabina.
		for d in [-1, 1]:
			g.box(caja, Vector3(d * .815, 1.064, 1.175), Vector3(.11, .27, 1.73), chapa)
			g.box(caja, Vector3(.878 * d, 1.05, 1.19), Vector3(.015, .08, 1.53), "#ee7529")
		g.box(caja, Vector3(0, 1.061, 1.986), Vector3(1.55, .264, .105), chapa)
		g.box(caja, Vector3(0, .947, 1.19), Vector3(1.49, .038, 1.5), "#464747")
		# Los pelones en la caja se reconocen desde el surtidor.
		for lado in [-1, 1]:
			for i in 3:
				var marca: MeshInstance3D = g.box(
					caja,
					Vector3(.874 * lado, 1.032 + .019 * i, 1.5 + .062 * i),
					Vector3(.012, .016, .43 - .068 * i),
					"#79462e"
				)
				marca.rotation.x = -.18
		for x in [-.4, .35]:
			g.box(caja, Vector3(x, .993, 1.28), Vector3(.425, .065, .425), GOMA)
			for k in 8:
				g.cyl(
					caja,
					Vector3(x, 1.05 + .063 * k, 1.28),
					.19 - .021 * k,
					.068,
					"#dedbba" if k in [3, 4] else "#e06224"
				)
		g.box(caja, Vector3(0, 1.759, -.14), Vector3(.964, .067, .182), GOMA)
		g.box(caja, Vector3(0, 1.848, -.14), Vector3(.892, .122, .17), "#b86129")
		g.box(balizas, Vector3(0, 1.848, -.14), Vector3(.905, .125, .184), "#ff9620", false, 2.25)
	elif tipo == "familia":
		for x in [-.56, .56]:
			g.box(caja, Vector3(x, 1.59, .33), Vector3(.044, .1, 1.83), GOMA)
		# Atado de playa con dos reposeras plegadas, encima del portaequipajes.
		for z in [-.24, .91]:
			g.box(caja, Vector3(0, 1.624, z), Vector3(1.24, .04, .042), CROMO)
		for n in 2:
			var y := 1.684 + .082 * n
			g.box(caja, Vector3(0, y, .32), Vector3(1.252, .045, .63), "#397aab" if n else "#ccb975")
			for z in [.01, .63]:
				g.box(caja, Vector3(0, y, z), Vector3(1.307, .063, .056), CROMO)
			for x in [-.62, .62]:
				g.box(caja, Vector3(x, y, .32), Vector3(.058, .062, .61), CROMO)
		g.box(caja, Vector3(0, 1.93, .367), Vector3(1.01, .28, 1.23), "#856644")
		for z in [.066, .589]:
			g.box(caja, Vector3(0, 1.853, z), Vector3(1.022, .444, .058), "#3a3a31")
	elif tipo == "clio":
		# Portón inclinado y limpia luneta, también cuando se lo encuentra vacío en el camino.
		g.box(caja, Vector3(0, techo, fin + .064), Vector3(1.46, .051, .135), SOMBRA)
		g.box(caja, Vector3(0, techo - .023, fin + .131), Vector3(.42, .034, .014), "#92261b")
		g.box(caja, Vector3(-.168, .995, cola - .022), Vector3(.51, .028, .032), GOMA).rotation.z = -.052
		g.box(caja, Vector3(0, .964, cola + .015), Vector3(.072, .051, .073), SOMBRA)
		for lado in [-1, 1]:
			g.box(caja, Vector3(lado * .798, .671, .937), Vector3(.024, .068, 1.614), SOMBRA)
			var moldura := Vector3(lado * .798, .671, -.481)
			if lado < 0:
				moldura -= puerta.position
			g.box(puerta if lado < 0 else caja, moldura, Vector3(.024, .068, 1.119), SOMBRA)
	elif camion:
		g.box(caja, Vector3(0, 1.776, 1.495), Vector3(2.124, 2.061, 2.364), "#b49b79")
		for i in 9:
			g.box(caja, Vector3(0, 1.025 + i * .198, 2.681), Vector3(2.01, .037, .028), "#635d51")
		for d in [-1, 1]:
			g.box(caja, Vector3(1.072 * d, 1.732, 1.492), Vector3(.032, .262, 2.29), "#7e3830")
	if tipo == "clio" and not abandonado:
		# El delfín de esta clienta aparece más tarde, sin su aro, en el camino.
		var eje_delfin := _nodo(carro, "Delfin", Vector3(0, 1.366, -.545))
		g.box(caja, eje_delfin.position, Vector3(.213, .054, .048), GOMA)
		var recuerdo := _nodo(eje_delfin, "Medalla", Vector3(0, -.175, 0))
		g.box(recuerdo, Vector3(0, .108, 0), Vector3(.005, .128, .005), "#dbcba7")
		var fondo: MeshInstance3D = g.cyl(recuerdo, Vector3.ZERO, .065, .012, "#f2dd95", 16)
		fondo.scale.z = .043
		fondo.rotation.x = PI / 2
		fondo.material_override = g.material("#f2dd95", .38)
		var azul := "#145483"
		for lado in [-1, 1]:
			var z: float = .0075 * lado
			g.box(recuerdo, Vector3(.004, .005, z), Vector3(.055, .017, .002), azul)
			g.box(recuerdo, Vector3(-.024, .001, z), Vector3(.021, .013, .002), azul).rotation.z = .4
			g.box(recuerdo, Vector3(-.04, -.006, z), Vector3(.018, .007, .002), azul)
			g.box(recuerdo, Vector3(.005, .016, z), Vector3(.014, .015, .002), azul).rotation.z = -.61
			g.box(recuerdo, Vector3(.032, -.004, z), Vector3(.013, .031, .002), azul).rotation.z = .86
			g.box(recuerdo, Vector3(.042, -.01, z), Vector3(.023, .013, .002), azul).rotation.z = -.55
		recuerdo.scale = Vector3(1.22, 1.0, 1.)
		g.fundir(recuerdo)
	if abandonado:
		puerta.rotation.y = -1.06
		g.light(caja, Vector3(-.24, 1.25, -.18), "#ffcb86", 1.84, 2.43)
	var haz := SpotLight3D.new()
	haz.position = Vector3(0, .744, -largo - .12)
	haz.rotation.x = -.175
	haz.spot_range = 12.3
	haz.spot_angle = 29
	haz.light_energy = 2.7
	haz.light_color = Color("#ffe7b4")
	faros.add_child(haz)
	faros.hide()
	balizas.hide()
	piloto.hide()
	pasajeros.hide()
	g.fundir(caja)
	g.fundir(puerta)
	return carro


static func _varilla(g, n: Node3D, a: Vector3, b: Vector3, grosor: float, color: String):
	var v := b - a
	g.box(n, (a + b) * .5, Vector3(grosor, v.length(), grosor), color).rotation.x = atan2(v.z, v.y)


static func _vidrio(n: Node3D, cristal: Material, a: Vector3, b: Vector3, c: Vector3, d: Vector3):
	var m := MeshInstance3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var puntos := [a, b, c, d]
	var uv := [Vector2.ZERO, Vector2.UP, Vector2(1, -1), Vector2.RIGHT]
	for i in [0, 1, 2, 0, 2, 3]:
		st.set_uv(uv[i])
		st.add_vertex(puntos[i])
	st.generate_normals()
	m.mesh = st.commit()
	m.material_override = cristal
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(m)
