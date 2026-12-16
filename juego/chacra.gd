extends Node3D
## Camino de El Tala. Los puestos quedan sobre la banquina y el corral
## termina antes del paso que comunica la casilla con el cruce.
const Copy = preload("res://copy.gd")
const MADERA := "#664333"
const CENTRO := Vector3(62, -.09, 7)
var cabezas: Array[Node3D] = []
var reloj := 0.


func montar(af):
	var g = af.g
	_puesto(af, 12., true)
	_puesto(af, 19., false)
	_emisora(af)
	for pieza in find_children("*", "GeometryInstance3D", true, false):
		pieza.visibility_range_end = 32. if pieza is Label3D else 65.
	af._evitar.append(Rect2(55, 2, 14, 10))
	var corral := Node3D.new()
	add_child(corral)
	corral.position = CENTRO
	for lado in [-1., 1.]:
		for i in 7:
			g.box(corral, Vector3(i * 2 - 6, .55, 4.5 * lado), Vector3(.11, 1.15, .11), MADERA)
		for i in 5:
			g.box(corral, Vector3(6 * lado, .55, i * 1.5 - 3), Vector3(.11, 1.15, .11), MADERA)
		for y in [.32, .85]:
			g.box(corral, Vector3(0, y, 4.5 * lado), Vector3(12, .095, .05), "#967257")
			g.box(corral, Vector3(6 * lado, y, 0), Vector3(.05, .095, 9), "#967257")
	af._solido(CENTRO + Vector3.UP * .6, Vector3(12.1, 1.2, 9.1))
	# Techo de chapa, bebedero y separador de los chanchos.
	for x in [2., 5.6]:
		for z in [-4., -1.]:
			g.box(corral, Vector3(x, 1.1, z), Vector3(.14, 2.2, .14), MADERA)
	g.box(corral, Vector3(3.8, 2.21, -2.5), Vector3(4.4, .12, 3.9), "#737571").rotation.x = .065
	g.box(corral, Vector3(-4., .22, -3.7), Vector3(2.3, .44, .74), "#726a5d")
	g.box(corral, Vector3(-4., .45, -3.7), Vector3(2.14, .02, .58), "#344548")
	for x in [-6., -2., 2., 6.]:
		g.box(corral, Vector3(x, .42, 1.8), Vector3(.1, .84, .1), MADERA)
	for y in [.27, .61]:
		g.box(corral, Vector3(0, y, 1.8), Vector3(12, .12, .06), MADERA)
	g.fundir(corral)
	_animal(g, corral, "vaca", Vector3(-3, 0, -.85), -1.1, 1.)
	_animal(g, corral, "vaca", Vector3(3, 0, -2.7), -.65, .89)
	_animal(g, corral, "oveja", Vector3(-4.7, 0, .8), -1.9, .62)
	_animal(g, corral, "oveja", Vector3(-1.2, 0, .8), 1.2, .56)
	_animal(g, corral, "chancho", Vector3(-3.7, 0, 3), -.55, .61)
	_animal(g, corral, "chancho", Vector3(-2., 0, 3.1), -1.25, .46)


func _animal(g, corral, tipo: String, pos: Vector3, giro: float, tam: float):
	var n := Node3D.new()
	corral.add_child(n)
	n.position = pos
	n.rotation.y = giro
	n.scale = Vector3.ONE * tam
	var cerdo := tipo == "chancho"
	var vaca := tipo == "vaca"
	var piel := "#c88873" if cerdo else ("#d5c7ae" if vaca else "#c6b99e")
	var cara := "#d39578" if cerdo else "#382f28"
	var y := .72 if cerdo else 1.02
	g.box(n, Vector3(0, y, 0), Vector3(.77, .78, 1.46), piel)
	g.box(n, Vector3(0, y + .36, 0), Vector3(.59, .16, 1.27), piel)
	for lado in [-1., 1.]:
		if vaca:
			g.box(n, Vector3(.349 * lado, y + .08, -.28), Vector3(.09, .61, .62), cara)
			g.box(n, Vector3(.35 * lado, y - .12, .39), Vector3(.09, .43, .35), cara)
		elif not cerdo:
			for z in [-.45, 0., .45]:
				g.box(n, Vector3(.33 * lado, y, z), Vector3(.26, .64, .42), "#dbd0b2").rotation.x = z * .5
		for z in [-.54, .5]:
			g.box(n, Vector3(.245 * lado, y / 2., z), Vector3(.15, y, .16), piel)
			g.box(n, Vector3(.245 * lado, .085, z), Vector3(.19, .17, .2), cara)
	g.box(n, Vector3(0, y, -.766), Vector3(.06, .72, .07), piel)
	var cabeza := Node3D.new()
	n.add_child(cabeza)
	cabeza.position = Vector3(0, y + .2, .63)
	cabezas.append(cabeza)
	g.box(cabeza, Vector3(0, 0, .27), Vector3(.43, .53, .56), cara)
	g.box(cabeza, Vector3(0, -.13, .58), Vector3(.39, .23, .21), "#b07769" if cerdo or vaca else "#47382f")
	for lado in [-1., 1.]:
		g.box(cabeza, Vector3(.29 * lado, .17, .15), Vector3(.25, .11, .13), cara).rotation.z = lado * .4
		g.box(cabeza, Vector3(.215 * lado, .075, .4), Vector3(.04, .07, .07), "#14100e")
		g.box(cabeza, Vector3(.095 * lado, -.14, .688), Vector3(.05, .055, .01), "#41282a")
	if vaca:
		g.box(cabeza, Vector3(0, .1, .555), Vector3(.12, .3, .012), piel)
	g.fundir(n)
	g.fundir(cabeza)
	for pieza in n.find_children("*", "MeshInstance3D", true, false):
		pieza.visibility_range_end = 55.


func _process(dt: float):
	var j = get_parent().j
	if j.pausa or j.nico.position.distance_squared_to(CENTRO) > 45. * 45.:
		return
	reloj += dt
	for i in cabezas.size():
		var t := reloj * (.58 + i * .053) + i * 2.3
		cabezas[i].rotation.x = .15 + .96 * smoothstep(-.7, .6, sin(t))
		cabezas[i].rotation.y = .26 * sin(t * 1.46)


func _puesto(af, z: float, miel: bool):
	var g = af.g
	var n := Node3D.new()
	add_child(n)
	n.position = Vector3(44.8, -.09, z)
	n.rotation.y = PI / 2
	af._evitar.append(Rect2(43.6, z - 1.9, 3.2, 3.8))
	af._solido(n.position + Vector3.UP, Vector3(1.62, 2., 3.06))
	var color := "#a25826" if miel else "#762f29"
	for x in [-1.44, 1.44]:
		for fondo in [-.72, .72]:
			g.box(n, Vector3(x, 1.15, fondo), Vector3(.12, 2.3, .12), MADERA)
	for i in 12:
		g.box(n, Vector3(-1.375 + .25 * i, 1.05, -.75), Vector3(.243, 2.1, .07), MADERA if i%2 else "#825a42")
		g.box(n, Vector3(-1.375 + .25 * i, .46, .71), Vector3(.24, .92, .06), "#82603f")
	for i in 11:
		var x := (i - 5) * .31
		var tono := color if i%2 else "#dfc796"
		g.box(n, Vector3(x, 2.36, 0), Vector3(.31, .09, 2.42), tono).rotation.x = .15
		g.box(n, Vector3(x, 2.07, 1.19), Vector3(.31, .25, .05), tono)
	g.box(n, Vector3(0, .94, .41), Vector3(3.2, .09, .92), "#b28b5a")
	g.box(n, Vector3(0, 1.65, -.68) if miel else Vector3(-.58, 1.65, -.68), Vector3(2.46 if miel else 1.48, .54, .055), color)
	g.label(n, Copy.t("campo.miel") if miel else Copy.t("campo.picada"), Vector3(0 if miel else -.58, 1.65, -.645), 2.11 if miel else 1.34)
	if miel:
		for i in 8:
			var p := Vector3((i%4)*.235 - .97, .99, .29 + .28 * int(i/4))
			g.cyl(n, p + Vector3.UP * .12, .089, .24, "#b26214" if i%3 else "#834112", 9)
			g.cyl(n, p + Vector3.UP * .25, .103, .03, "#d9b14e", 9)
			g.box(n, p + Vector3(0, .12, .088), Vector3(.116, .09, .006), "#e4d6ae")
	else:
		for i in 3:
			g.box(n, Vector3(-.8, 1.01 + .046 * i, .43), Vector3(.74, .045, .46), "#c19361", false, 0., .06 * i)
			g.box(n, Vector3(-.38, 1.01 + .046 * i, .43), Vector3(.25, .04, .13), "#c19361")
		for i in 4:
			var x := .3 + i * .21
			g.box(n, Vector3(x, 1.73, .19), Vector3(.009, 1.12, .009), "#cfb484")
			g.cyl(n, Vector3(x, 1.43, .19), .068, .49, "#79372b", 8)
			g.cyl(n, Vector3(x, 1.53, .19), .08, .06, "#c4b38d", 8)
	g.box(n, Vector3(.83, 1., .58), Vector3(.44, .018, .28), "#e1d2ad")
	var id := "af_miel" if miel else "af_picada"
	g.action(n, Vector3(0, 1.25, .71), Vector3(2.88, 1.14, .34), id, af.TEXTOS[id][0])
	g.fundir(n)


func _emisora(af):
	var g = af.g
	var base := Vector3(70, 0, 50.1)
	af._p(base + Vector3(.82, 2.36, 0), Vector3(3.16, .5, .1), "#253b42")
	g.label(self, Copy.t("campo.fm"), base + Vector3(.82, 2.36, .06), 2.94, "#f4d99a")
	af._p(base + Vector3(2.87, 1.43, 0), Vector3(.65, .81, .08), "#beae85")
	for i in 3:
		af._p(base + Vector3(2.87, 1.64 - i * .21, .048), Vector3(.49, .15, .01), "#ebdcb7")
	g.action(self, base + Vector3(2.87, 1.43, .1), Vector3(.7, .85, .16), "af_fm", af.TEXTOS.af_fm[0])
	for x in [-.34, .34]:
		var pie := base + Vector3(x, 3.7, -2.6)
		af._t3(pie, pie + Vector3.UP * 7, .06, "#534a42")
		for i in 7:
			af._t3(pie + Vector3.UP * i, pie + Vector3(-2*x, i+1, 0), .03, "#794d3c")
	af._p(base + Vector3(0, 10.8, -2.6), Vector3(1.86, .07, .07), "#969088")
