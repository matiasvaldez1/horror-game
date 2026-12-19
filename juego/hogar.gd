extends Node3D
## Casa baja de chapa frente a la plaza. El frente (+Z local) mira al este.
const Copy = preload("res://copy.gd")
## La planta de la casa en el mundo: lo que queda adentro cuenta como interior (turno, afueras y audio).
const PLANTA := Rect2(37., 71.5, 8., 7.)
const AZUL := "#416964"
const CREMA := "#dfce9d"
const MADERA := "#68422f"
const OCRE := "#b58453"
const NEGRO := "#282329"
var g
var j
var puerta := Node3D.new()
var tope := StaticBody3D.new()
var adentro := Node3D.new()


func montar(af):
	g = af.g
	j = af.j
	af.add_child(self)
	position = Vector3(41, 0, 75)
	rotation.y = PI / 2
	add_child(adentro)
	_fachada()
	g.fundir(self, [], 16.)
	g.fundir(adentro, [], 16.)
	for pieza in find_children("*", "GeometryInstance3D", true, false):
		pieza.visibility_range_end = 23. if pieza is Label3D else (38. if adentro.is_ancestor_of(pieza) else 81.)


func _c(x, y, z, a, h, f, color, solido := false, raiz: Node3D = null):
	return g.box(raiz if raiz else adentro, Vector3(x, y, z), Vector3(a, h, f), color, solido)


func _fachada():
	# El vano y los dos ventanales son huecos reales. El umbral queda al ras.
	for lado in [-1, 1]:
		_c(3.41 * lado, 1.31, 0, .18, 2.82, 7.64, "#d1bd92", true, self)
		_c(1.94 * lado, .4, 3.91, 2.78, 1., .18, "#b69b76", true, self)
		_c(1.94 * lado, 1.5, 3.91, 2.78, 1.2, .06, "#77695c", true, self)
		_c(1.94 * lado, 1.5, 3.98, 1.92, 1.3, .08, AZUL, false, self)
		for a in [-1, 1]:
			_c(1.94 * lado + .45 * a, 1.5, 4.025, .84, 1.17, .022, "#344143", false, self)
			_c(1.94 * lado + .45 * a, 1.5, 3.837, .86, 1.15, .025, "#d9c18b")
		for i in 7:
			_c(1.94 * lado + (i - 3) * .28, 1.5, 4.08, .023, 1.26, .038, NEGRO, false, self)
		for y in [1.06, 1.96]:
			_c(1.94 * lado, y, 4.08, 1.86, .025, .024, NEGRO, false, self)
		_c(1.94 * lado, .855, 4.04, 2.14, .085, .24, "#efe2bd", false, self)
		_c(1.94 * lado, .17, 4., 2.766, .53, .025, AZUL, false, self)
		_c(1.94 * lado, 2.23, 3.76, 2.16, .04, .04, MADERA)
		for a in [-1, 1]:
			for i in 5:
				_c(
					1.94 * lado + (.61 + i * .092) * a,
					1.48,
					3.736 + (i % 2) * .04,
					.091,
					1.47,
					.052,
					"#b78a5e" if i % 2 else "#d7b57e"
				)
		_c(.56 * lado, 1.04, 3.9, .07, 2.27, .24, AZUL, false, self)
	_c(0, 2.42, 3.91, 6.65, .63, .18, "#b69b76", true, self)
	_c(0, 1.31, -3.91, 6.65, 2.82, .18, "#c3ae8a", true, self)
	_c(0, 2.71, 0, 7.38, .13, 8.55, "#625e59", true, self)
	for i in 33:
		_c((i - 16) * .22, 2.79, 0, .046, .046, 8.524, "#857d71", false, self)
	_c(0, 2.7, 4.26, 7.45, .19, .09, AZUL, false, self)
	_c(0, 2.11, 3.9, 1.1, .09, .26, AZUL, false, self)
	_c(0, 2.32, 4.21, 2.25, .095, .75, "#5f7669", false, self).rotation.x = .13
	for i in 10:
		_c((i - 4.5) * .216, 2.22, 4.59, .21, .12, .037, CREMA if i % 2 else AZUL, false, self)
	_c(-.93, 1.54, 4.06, .39, .19, .05, "#23485a", false, self)
	g.label(self, Copy.t("casa.numero"), Vector3(-.93, 1.54, 4.09), .31)
	add_child(puerta)
	puerta.position = Vector3(-.52, 0, 3.88)
	_c(.52, 1., 0, 1.04, 2.16, .07, AZUL, false, puerta)
	for i in 4:
		_c(.52, .25 + .50 * i, .04, .84, .4, .03, "#55796c", false, puerta)
	_c(.88, .97, .092, .15, .049, .08, "#d6b36b", false, puerta)
	add_child(tope)
	tope.position = Vector3(0, 1., 3.88)
	g.shape(tope, Vector3(1.1, 2.2, .073))
	_c(0, -.052, 3.46, 1.04, .018, .54, "#845737")
	# Baldosas calcáreas y dormitorio de piso de pino al fondo.
	for z in 8:
		for x in 14:
			_c((x - 6.5) * .475, -.085, .24 + z * .475, .474, .028, .474, "#9e896f" if (x + z) % 2 else "#c4b393")
	for i in 22:
		_c((i - 10.5) * .302, -.085, -1.91, .301, .028, 3.82, "#966947" if i % 3 else "#825837")
	_c(-1.18, 1.28, 0, 4.3, 2.76, .14, "#a4aa8a", true)
	_c(2.82, 1.28, 0, 1.02, 2.76, .14, "#a4aa8a", true)
	_c(1.64, 2.4, 0, 1.34, .56, .14, "#a4aa8a", true)
	for x in [1., 2.29]:
		_c(x, 1.03, 0, .072, 2.24, .2, MADERA)
	_c(1.64, 2.11, 0, 1.33, .075, .2, MADERA)
