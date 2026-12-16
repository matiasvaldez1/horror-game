extends Node3D
## A un costado del corral. El maíz cae dentro del alambrado.
const Copy = preload("res://copy.gd")
const CENTRO := Vector3(58.4, -.09, 18.8)
const TABLA := "#8c5938"
const PAJA := "#c59646"
var aves: Array[Node3D] = []
var cabezas: Array[Node3D] = []
var maiz := Node3D.new()
var t := 0.
var comiendo := 0.


func montar(af):
	position = CENTRO
	var g = af.g
	af._evitar.append(Rect2(55., 16.5, 6., 4.8))
	af._solido(position + Vector3.UP * .48, Vector3(4.88, .98, 4.02))
	for lado in [-1., 1.]:
		for i in 4:
			g.box(self, Vector3(2.4 * lado, .45, -1.89 + i * 1.285), Vector3(.09, .93, .09), TABLA)
		for i in 3:
			g.box(self, Vector3(-1.2 + i * 1.2, .45, lado * 1.96), Vector3(.09, .93, .09), TABLA)
		for y in [.16, .4, .77]:
			g.box(
				self,
				Vector3(2.4 * lado, y, 0),
				Vector3(.04, .08 if y > .7 else .023, 4.),
				TABLA if y > .7 else "#868071"
			)
			g.box(
				self,
				Vector3(0, y, 1.96 * lado),
				Vector3(4.81, .08 if y > .7 else .023, .04),
				TABLA if y > .7 else "#868071"
			)
	# Gallinero de tablas desparejas y caballete de chapa con nidal bajo el alero.
	for x in [.68, 2.1]:
		for z in [-1.626, .02]:
			g.box(self, Vector3(x, .68, z), Vector3(.116, 1.38, .116), "#653723")
	for i in 9:
		g.box(self, Vector3(1.38, .91, -1.575 + i * .19), Vector3(1.42, .89, .183), "#a85130" if i % 2 else "#894629")
	for lado in [-1., 1.]:
		g.box(self, Vector3(1.35, 1.47, -.825 + lado * .56), Vector3(1.96, .09, 1.25), "#7e847b").rotation.x = (
			lado * .33
		)
		for i in 12:
			g.box(self, Vector3(.438 + .166 * i, 1.516, -.825 + lado * .56), Vector3(.022, .036, 1.25), "#686e68").rotation.x = (
				lado * .33
			)
	g.box(self, Vector3(.652, .786, -.825), Vector3(.06, .58, .484), "#261c17")
	g.box(self, Vector3(.619, 1.11, -.825), Vector3(.06, .07, .6), TABLA)
	for i in 6:
		g.box(self, Vector3(.612 - i * .168, .489 - .084 * i, -.825), Vector3(.172, .056, .427), "#bf9660")
		g.box(self, Vector3(.582 - i * .168, .531 - .084 * i, -.825), Vector3(.044, .045, .432), TABLA)
	# Lata con granos, de este lado del alambrado y alcanzable desde la banquina.
	g.box(self, Vector3(-2.56, .74, 0), Vector3(.38, .066, .68), TABLA)
	g.cyl(self, Vector3(-2.6, .904, 0), .157, .264, "#884136", 10)
	g.cyl(self, Vector3(-2.6, 1.03, 0), .167, .029, "#a79374", 10)
	g.cyl(self, Vector3(-2.6, 1.049, 0), .149, .018, PAJA, 10)
	g.action(self, Vector3(-2.6, .92, 0), Vector3(.48, .43, .58), "campo_maiz", Copy.t("campo.maiz"))
	add_child(maiz)
	for i in 31:
		var x := cos(i * 2.4)
		var z := sin(i * 2.4)
		g.box(maiz, Vector3(-1.72 + x * .27, .015, z * .68), Vector3(.032, .024, .024), PAJA)
		g.box(
			self,
			Vector3(-2.6 + x * (.05 + i * .002), 1.068, z * (.05 + i * .002)),
			Vector3(.021, .015, .018),
			"#ffc848" if i % 2 else "#9f773b"
		)
		g.box(
			self,
			Vector3(1.32 + x * .58, .016 + .012 * (i % 2), .59 + z * .26),
			Vector3(.27, .042, .081),
			PAJA if i % 2 else "#8c642e",
			false,
			0.,
			x
		)
	g.fundir(maiz)
	maiz.hide()
	g.fundir(self)
	for i in 3:
		_gallina(g, i, ["#bd5326", "#efe1bf", "#4f4443"][i])
	for pieza in find_children("*", "MeshInstance3D", true, false):
		pieza.visibility_range_end = 34. if pieza.get_parent() != self else 52.


func _gallina(g, i: int, tono: String):
	var a := Node3D.new()
	add_child(a)
	a.position = Vector3(-.83 + i * .74, 0., .18 + i * .64)
	aves.append(a)
	g.box(a, Vector3(0, .273, 0), Vector3(.234, .25, .356), tono)
	for lado in [-1., 1.]:
		g.box(a, Vector3(.116 * lado, .296, -.032), Vector3(.064, .146, .276), tono).rotation.x = -.27
		g.box(a, Vector3(.06 * lado, .081, 0), Vector3(.024, .159, .026), PAJA)
		g.box(a, Vector3(.05 * lado, .015, .037), Vector3(.043, .024, .09), PAJA)
		g.box(a, Vector3(.054 * lado, .384, -.17), Vector3(.092, .091, .247), "#433934").rotation.x = .92
	var h := Node3D.new()
	a.add_child(h)
	h.position = Vector3(0, .26, .142)
	cabezas.append(h)
	g.box(h, Vector3(0, .117, 0), Vector3(.124, .22, .126), tono)
	g.box(h, Vector3(0, .25, .01), Vector3(.034, .058, .111), "#b92d1a")
	g.box(h, Vector3(0, .125, .079), Vector3(.04, .077, .039), "#b92d1a")
	g.box(h, Vector3(0, .177, .091), Vector3(.065, .043, .067), PAJA)
	g.box(h, Vector3(0, .194, .027), Vector3(.132, .021, .024), "#170f0c")
	g.fundir(a)
	g.fundir(h)


func alimentar(j):
	if comiendo > 0:
		j.hud.aviso(Copy.t("campo.sin_hambre"))
		return
	comiendo = 12.
	maiz.show()
	maiz.position = Vector3(-.84, 1., 0)
	j.hud.aviso(Copy.t("campo.gallinas"))


func mover(dt: float):
	t += dt
	comiendo = maxf(comiendo - dt, 0.)
	if maiz.visible:
		var caida := clampf((12. - comiendo) * 2., 0., 1.)
		maiz.position = Vector3(-.84 * (1. - caida), 1. + caida - 2. * caida * caida, 0.)
		if comiendo <= 0.:
			maiz.hide()
	for i in aves.size():
		var a := aves[i]
		var p := t * .51 + i * 2.8
		var meta := Vector3(-.58 + sin(p) * .55, 0., .32 + i * .46 + cos(p) * .31)
		if comiendo > 0:
			meta = Vector3(-1.53, 0., (i - 1) * .57)
		var rumbo: Vector3 = meta - Vector3(a.position.x, 0, a.position.z)
		var anda := rumbo.length_squared() > .048
		if anda:
			a.rotation.y = lerp_angle(a.rotation.y, atan2(rumbo.x, rumbo.z), minf(dt * 9., 1.))
			a.position = a.position.move_toward(meta, dt * (1.24 if i == 0 else .91))
		a.position.y = absf(sin(p * 22.)) * .033 if anda else 0.
		a.rotation.z = sin(p * 22.) * .14 if anda else 0.
		cabezas[i].rotation.x = .39 + sin(17. * p) * .16 if anda else 2.39 * smoothstep(-.42, .45, cos(p * 11.))
