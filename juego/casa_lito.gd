extends RefCounted
## Comedor de la casa de la radio. Reutiliza la malla por celda y el suelo de El Tala.
const Copy = preload("res://copy.gd")
const PLANTA := Rect2(39., 85.5, 6., 7.)
const LITO := Vector3(41.65, -.055, 89.17)
const LIBRETA := Vector3(42.92, .85, 88.34)
const FIJO := Vector3(42.24, .88, 88.)
var af


func caja(x: float, y: float, z: float, a: float, h: float, p: float, color: String, solida := false):
	var centro := Vector3(x, y, z)
	var tam := Vector3(a, h, p)
	af._p(centro, tam, color)
	if solida:
		af._solido(centro, tam)


func armar(barrio):
	af = barrio
	# Abertura de 1, 24 m hacia la vereda. La hoja está abierta contra la pared.
	for muro in [[39.08, 89., .16, 7.], [42., 85.58, 6., .16], [42., 92.42, 6., .16],
			[44.92, 87.99, .16, 4.98], [44.92, 92.11, .16, .78]]:
		caja(muro[0], 1.31, muro[1], muro[2], 2.78, muro[3], "#97977e", true)
		caja(muro[0], .26, muro[1], muro[2] + .018, .68, muro[3] + .018, "#4d6459")
	caja(44.92, 2.4, 91.1, .16, .60, 1.25, "#969781", true)
	caja(42, 2.68, 89, 5.96, .11, 6.98, "#9d967d")
	for z in [90.46, 91.74]:
		caja(44.91, 1., z, .23, 2.2, .075, "#4b3328")
	caja(44.91, 2.1, 91.1, .23, .09, 1.34, "#4b3328")
	caja(44.25, 1., 91.77, 1.18, 2.11, .064, "#643e2b", true)
	for y in [.5, 1.5]:
		caja(44.25, y, 91.73, .97, .73, .026, "#734d33")
	caja(43.83, .98, 91.67, .13, .04, .12, "#b09455")
	# Mosaicos, alfombra y zócalo. Todo al ras del piso caminable.
	for x in 10:
		for z in 12:
			caja(39.435 + x * .57, -.088, 85.94 + z * .557, .569, .035, .556,
				"#887359" if (x + z) % 2 else "#665848")
	caja(44.15, -.061, 91.06, 1.24, .016, 1.13, "#593127")
	for x in [43.63, 43.7, 44.58, 44.65]:
		caja(x, -.05, 91.06, .034, .008, 1.11, "#ba945b")
	# Mesa de fórmica, fijo de disco y el cuaderno de viajes.
	caja(42.55, .74, 88, 1.86, .09, 1.08, "#32675e")
	af._solido(Vector3(42.55, .36, 88), Vector3(1.86, .84, 1.08))
	for x in [41.76, 43.34]:
		for z in [87.58, 88.42]:
			caja(x, .32, z, .057, .76, .057, "#99978a")
	caja(42.24, .85, 88, .29, .13, .23, "#1b201f")
	af.g.cyl(af, Vector3(42.24, .923, 88.04), .076, .015, "#d5c5a5", 12)
	for i in 10:
		var a := i * TAU / 11.
		caja(42.24 + .053 * cos(a), .934, 88.04 + .053 * sin(a), .017, .01, .017, "#25272a")
	caja(42.24, .979, 87.92, .37, .048, .06, "#222527")
	for x in [42.09, 42.39]:
		caja(x, .945, 87.92, .077, .079, .09, "#272827")
	caja(42.92, .8, 88.34, .43, .029, .31, "#492629")
	caja(42.92, .82, 88.34, .41, .015, .29, "#d3c4a3")
	for i in 8:
		caja(42.9, .83, 88.23 + i * .03, .32 if i != 6 else .16, .003, .003, "#475579")
	caja(43.18, .793, 88.3, .011, .012, .15, "#273f82")
	af.g.action(af, LIBRETA, Vector3(.48, .18, .35), "af_viajes", Copy.t("lito.leer"))
	af.g.action(af, FIJO, Vector3(.42, .25, .31), "af_tubo", Copy.t("lito.probar"))
	# Silla corrida, aparador con vajilla, heladera con dos imanes y hornalla.
	caja(42.72, .397, 87., .46, .065, .48, "#714738", true)
	for x in [42.54, 42.9]:
		for z in [86.8, 87.2]:
			caja(x, .16, z, .038, .48, .038, "#65442e")
		caja(x, .68, 86.8, .038, .62, .038, "#65442e")
	caja(42.72, .91, 86.8, .42, .14, .04, "#784e33")
	caja(39.46, .82, 87.22, .6, 1.8, 2.52, "#553424", true)
	for z in [86.65, 87.8]:
		caja(39.77, .43, z, .04, .77, 1.07, "#784a30")
		caja(39.8, .66, z, .06, .047, .045, "#b39c6b")
	for y in [.85, 1.26, 1.67]:
		caja(39.81, y, 87.22, .32, .052, 2.52, "#8c5c40")
		if y < 1.6:
			for i in 7:
				af.g.cyl(af, Vector3(39.84, y+.092, 86.24 + i*.32), .065, .13, "#b2b9b5" if i % 3 else "#708469")
	caja(39.62, .8, 91.6, .79, 1.74, .78, "#d0c8a8", true)
	caja(40.02, 1.23, 91.6, .023, .035, .78, "#594f47")
	caja(40.05, .94, 91.28, .06, .35, .045, "#888a81")
	caja(40.04, 1.42, 91.51, .031, .11, .14, "#a32d28")
	caja(40.04, 1.31, 91.8, .033, .07, .1, "#275086")
	caja(39.56, .36, 90.01, .76, .87, 2.21, "#706954", true)
	caja(39.56, .82, 90.01, .8, .08, 2.23, "#bab4a2")
	for z in [89.42, 89.86]:
		af.g.cyl(af, Vector3(39.59, .874, z), .16, .022, "#282c2e")
	# Tulipa de vidrio lechoso sobre la mesa.
	caja(42.55, 2.42, 88, .018, .51, .018, "#493d34")
	af.g.cyl(af, Vector3(42.55, 2.14, 88), .245, .125, "#e5ca9b", 12)
	var luz = af.g.light(af._cuerpo, Vector3(42.55, 2., 88), "#ffcd95", 1.42, 4.45)
	luz.distance_fade_enabled = true
	luz.distance_fade_begin = 13.
	luz.distance_fade_length = 5.
