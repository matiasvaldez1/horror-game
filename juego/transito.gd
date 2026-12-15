extends RefCounted
## El eje +X es la trompa para ambos sentidos. Comparte el nodo que mueve el motor.
const GOMA := "#17181d"
const VIDRIO := "#192733"
const CROMO := "#8a9497"


static func montar(g, auto: Node3D, moto: Node3D):
	var chapa := "#6c8586"
	auto.name = "auto"
	g.box(auto, Vector3(0, .56, 0), Vector3(3.77, .5, 1.61), chapa)
	g.box(auto, Vector3(-.09, .86, 0), Vector3(3.52, .13, 1.58), chapa)
	g.box(auto, Vector3(-.2, 1.16, 0), Vector3(1.66, .53, 1.49), VIDRIO)
	g.box(auto, Vector3(-.2, 1.44, 0), Vector3(1.74, .075, 1.53), chapa)
	g.box(auto, Vector3(.8, 1.15, 0), Vector3(.05, .67, 1.47), VIDRIO).rotation.z = .62
	g.box(auto, Vector3(-1.19, 1.15, 0), Vector3(.05, .67, 1.47), VIDRIO).rotation.z = -.62
	for lado in [-1, 1]:
		g.box(auto, Vector3(1.9 * lado, .42, 0), Vector3(.12, .14, 1.63), GOMA)
		g.box(auto, Vector3(1.97 * lado, .44, 0), Vector3(.01, .09, .39), "#c0c3b9")
		g.box(auto, Vector3(-.08, 1.17, .752 * lado), Vector3(.07, .52, .03), chapa)
		g.box(auto, Vector3(.64, 1.04, .87 * lado), Vector3(.13, .09, .18), GOMA)
		g.box(auto, Vector3(0, .63, .811 * lado), Vector3(3.7, .046, .02), GOMA)
		for x in [-1.2, 1.2]:
			g.cyl(auto, Vector3(x, .306, .73 * lado), .325, .23, GOMA, 12).rotation.x = PI / 2
			g.cyl(auto, Vector3(x, .306, .85 * lado), .195, .026, CROMO, 10).rotation.x = PI / 2
		for d in [-1, 1]:
			g.box(auto, Vector3(-.2 + d * .98, 1.16, .744 * lado), Vector3(.085, .67, .06), chapa).rotation.z = d * .62
	g.box(auto, Vector3(1.896, .68, 0), Vector3(.025, .19, .78), "#23272a")
	g.box(auto, Vector3(-1.918, .76, 0), Vector3(.08, .18, 1.58), "#393333")
	# Ciclomotor y piloto con campera de lluvia.
	for lado in [-1, 1]:
		var x: float = lado * .69
		g.cyl(moto, Vector3(x, .29, 0), .31, .13, GOMA, 12).rotation.x = PI / 2
		g.cyl(moto, Vector3(x, .29, 0), .22, .14, "#4c5254", 12).rotation.x = PI / 2
		g.box(moto, Vector3(.6, .66, .1 * lado), Vector3(.05, .83, .04), CROMO).rotation.z = .3
		g.box(moto, Vector3(.07, .71, .21 * lado), Vector3(.47, .16, .16), "#30354b").rotation.z = -.2
		g.box(moto, Vector3(.17, .48, .21 * lado), Vector3(.15, .39, .16), "#30354b").rotation.z = -.25
		g.box(moto, Vector3(.28, 1.12, .21 * lado), Vector3(.52, .14, .14), "#846236").rotation.z = -.38
	g.box(moto, Vector3(-.32, .78, 0), Vector3(1.35, .15, .38), "#611f1b")
	g.box(moto, Vector3(-.35, .88, 0), Vector3(1.0, .08, .36), GOMA)
	g.box(moto, Vector3(-.08, .54, 0), Vector3(.78, .33, .34), "#42474a")
	g.box(moto, Vector3(.75, .93, 0), Vector3(.5, .24, .29), "#a74330")
	g.box(moto, Vector3(.47, 1.04, 0), Vector3(.08, .06, .62), CROMO)
	g.box(moto, Vector3(-.05, 1.11, 0), Vector3(.36, .53, .42), "#846236").rotation.z = -.23
	g.cyl(moto, Vector3(.066, 1.54, 0), .192, .34, "#c9c6ae", 9)
	g.box(moto, Vector3(.21, 1.54, 0), Vector3(.15, .15, .285), VIDRIO)
