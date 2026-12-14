extends Node3D
## Muebles del shop. Coordenadas en metros, con el frente de la tienda en -Z.

var g
var _rng := RandomNumberGenerator.new()
var _batches := {}
var _crt: SubViewport
var visor:Label3D
var papel:Node3D
var ticket:Area3D
var _elapsed := 0.0

func build(geometry) -> void:
	g = geometry
	_rng.seed = 412
	_counter()
	_register()
	_monitor()
	_phone()
	_coffee()
	_radio()
	_drinks()
	_gondolas()
	_freezer()
	_cigarrera()
	_posters()
	_afiches()
	_finish_batches()

func _b(x, y, z, w, h, d, color, solid=false, glow=0.0, yaw=0.0) -> MeshInstance3D:
	return g.box(self, Vector3(x,y,z), Vector3(w,h,d), color, solid, glow, yaw)

func _text(txt, x, y, z, width, color="#fff1cd", yaw=0.0) -> Label3D:
	return g.label(self, txt, Vector3(x,y,z), width, color, yaw)

func _c(x, y, z, radius, height, color, sides=8) -> MeshInstance3D:
	return g.cyl(self, Vector3(x,y,z), radius, height, color, sides)

# Las teclas, botellas y golosinas comparten una llamada de dibujo por forma.
func _item(pos: Vector3, size: Vector3, color: String, bottle=false, yaw=0.0) -> void:
	var id := "bottle" if bottle else "box"
	if not _batches.has(id):
		_batches[id] = []
	var basis := Basis(Vector3.UP, yaw) * Basis.from_scale(size)
	_batches[id].append([Transform3D(basis, pos), Color(color)])

# Las etiquetas impresas también van en lote: un plano o un tubo por producto y la celda
# del atlas en el dato propio de cada instancia.
func _etiqueta(pos: Vector3, tam: Vector2, marca: String, yaw:=0.0, inclinar:=0.0) -> void:
	_lote_etiqueta("etiqueta", Transform3D(Basis.from_euler(Vector3(inclinar,yaw,0)) * Basis.from_scale(Vector3(tam.x,tam.y,1)), pos), marca)

func _etiqueta_tubo(pos: Vector3, radio: float, alto: float, marca: String) -> void:
	_lote_etiqueta("tubo", Transform3D(Basis(Vector3.UP,-PI/2) * Basis.from_scale(Vector3(radio,alto,radio)), pos), marca)

func _lote_etiqueta(id: String, t: Transform3D, marca: String) -> void:
	if not _batches.has(id):
		_batches[id] = []
	var r: Rect2 = g.celda(marca)
	_batches[id].append([t, Color(r.position.x,r.position.y,r.size.x,r.size.y)])

func _finish_batches() -> void:
	for key in _batches:
		var mesh: Mesh
		var impreso: bool = key == "etiqueta" or key == "tubo"
		if key == "bottle":
			var tube := CylinderMesh.new()
			tube.height = 1.0
			tube.radial_segments = 8
			tube.rings = 1
			mesh = tube
		elif key == "etiqueta":
			mesh = QuadMesh.new()
		elif key == "tubo":
			mesh = g.tubo()
		else:
			mesh = BoxMesh.new()
		if not impreso:
			var mat := StandardMaterial3D.new()
			mat.vertex_color_use_as_albedo = true
			mat.vertex_color_is_srgb = true
			mat.roughness = 0.89
			mesh.material = mat
		var mult := MultiMesh.new()
		mult.transform_format = MultiMesh.TRANSFORM_3D
		mult.use_colors = not impreso
		mult.use_custom_data = impreso
		mult.mesh = mesh
		mult.instance_count = _batches[key].size()
		for i in mult.instance_count:
			mult.set_instance_transform(i, _batches[key][i][0])
			if impreso:
				mult.set_instance_custom_data(i, _batches[key][i][1])
			else:
				mult.set_instance_color(i, _batches[key][i][1])
		var node := MultiMeshInstance3D.new()
		node.multimesh = mult
		if impreso:
			node.material_override = g.material_atlas()
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
	_batches.clear()

## Formato de cada producto en el estante: tamaño de un envase, cuántos se apilan y cuántos van de costado.
const FORMATO := {
	"exhibidor":{"tam":Vector3(0.2,0.104,0.11),"pila":2,"lado":1},
	"paquete":{"tam":Vector3(0.2,0.066,0.11),"pila":3,"lado":1},
	"bolsa":{"tam":Vector3(0.19,0.25,0.08),"pila":1,"lado":1},
	"yerba":{"tam":Vector3(0.095,0.2,0.06),"pila":1,"lado":2},
	"botella":{"tam":Vector3(0.102,0.266,0.102),"pila":1,"lado":1},
	"lata":{"tam":Vector3(0.066,0.122,0.066),"pila":2,"lado":2},
}
const FORMATO_MARCA := {
	"jorgelin":"exhibidor","guaymayen":"exhibidor","habana":"exhibidor","fantochin":"exhibidor","terrabuzzi":"exhibidor","capitan":"exhibidor",
	"bueldent":"exhibidor","toplain":"exhibidor","mogol":"exhibidor","roquetas":"exhibidor","sugus":"exhibidor","buter":"exhibidor","jols":"exhibidor","bazuca":"exhibidor",
	"tota":"exhibidor","rodesio":"exhibidor","bon_y_bon":"exhibidor","mantequel":"exhibidor",
	"oreco":"paquete","pepitas":"paquete","rumbita":"paquete","sonrisitas":"paquete","criolladas":"paquete","expres":"paquete","traviatta":"paquete","don_saturno":"paquete",
	"leis":"bolsa","pejuamar":"bolsa","cuatro_d":"bolsa","chitos":"bolsa","palitroques":"bolsa","mani":"bolsa",
	"taragua":"yerba","playerito":"yerba","reunion":"yerba","la_merce":"yerba","mate_cocido":"yerba","elaion":"yerba","termidol":"yerba",
}
## Tapita de cada botella de la heladera.
const TAPA := {"cola_coca":"#c8141c","esprait":"#1f8a46","fanti":"#f07f15","siete_op":"#1b8a3c","toritos":"#e8c53a","manaus":"#c4161c",
	"livite":"#e85a8a","cepita":"#3fae3f","villavicenzo":"#2a5fa8","villa_norte":"#3aa0d8","gatorrey":"#f47a20","kilmes":"#c9a24a","brama":"#c9a24a","fernet":"#1a1a1a"}

## Piezas de un lugar de estante: cajas de color y etiquetas. `base` es el centro del lugar
## apoyado en el estante y `cara` hacia dónde mira el frente (+1 o -1 en Z).
## Lo usan los lotes de la góndola y, pieza por pieza, la reposición de tareas.gd.
func piezas(marca: String, base: Vector3, cara: float, azar: RandomNumberGenerator) -> Array:
	var lista := []
	var esp: Dictionary = FORMATO[FORMATO_MARCA.get(marca,"botella") if not marca.begins_with("lata_") else "lata"]
	var tam: Vector3 = esp.tam
	var color: String = g.marca(marca).color
	var giro := 0.0 if cara > 0 else PI
	for l in esp.lado:
		var dx: float = (l - (esp.lado-1)/2.0) * (tam.x + 0.008)
		var y := base.y
		for k in esp.pila:
			var yaw := azar.randf_range(-0.05,0.05)
			var c := base + Vector3(dx + azar.randf_range(-0.006,0.006), y - base.y + tam.y/2, azar.randf_range(-0.008,0.008))
			var frente := Basis(Vector3.UP,yaw) * Vector3(0,0,cara*(tam.z/2+0.002))
			lista.append(["caja",c,tam,color,yaw])
			lista.append(["etiqueta",c+frente,Vector2(tam.x*0.97,tam.y*0.96),marca,yaw+giro])
			y += tam.y + 0.002
	return lista

## Una botella o lata de la heladera, parada sobre `base`.
func piezas_botella(marca: String, base: Vector3) -> Array:
	var color: String = g.marca(marca).color
	if marca.begins_with("lata_"):
		var lista := []
		for l in 2:
			for k in 2:
				var c := base + Vector3((l-0.5)*0.058, 0.062+k*0.124, 0)
				lista.append(["cilindro",c,0.029,0.122,color])
				lista.append(["tubo",c,0.0295,0.118,marca])
				lista.append(["cilindro",c+Vector3(0,0.062,0),0.026,0.004,"#c9cbc8"])
		return lista
	return [["cilindro",base+Vector3(0,0.149,0),0.051,0.266,color],
		["tubo",base+Vector3(0,0.155,0),0.0525,0.111,marca],
		["cilindro",base+Vector3(0,0.313,0),0.023,0.063,color],
		["cilindro",base+Vector3(0,0.346,0),0.0275,0.025,TAPA.get(marca,"#d8d2c2")]]

func _poner(lista: Array) -> void:
	for p in lista:
		match p[0]:
			"caja": _item(p[1],p[2],p[3],false,p[4])
			"etiqueta": _etiqueta(p[1],p[2],p[3],p[4])
			"cilindro": _item(p[1],Vector3(p[2]*2,p[3],p[2]*2),p[4],true)
			"tubo": _etiqueta_tubo(p[1],p[2],p[3],p[4])

## Las mismas piezas como nodos sueltos dentro de `padre` (para lo que aparece al reponer).
func armar(padre: Node3D, lista: Array) -> void:
	for p in lista:
		match p[0]:
			"caja": g.box(padre,p[1],p[2],p[3],false,0.0,p[4])
			"etiqueta": g.etiqueta(padre,p[1],p[2],p[3],p[4])
			"cilindro": g.cyl(padre,p[1],p[2],p[3],p[4],8)
			"tubo": g.etiqueta_tubo(padre,p[1],p[2],p[3],p[4])

func _laminate() -> StandardMaterial3D:
	# Formica marcada, con aros de café en el lado de la cafetera.
	var image := Image.create(512,96,false,Image.FORMAT_RGB8)
	var rings := [Vector2(54,68),Vector2(76,51),Vector2(340,50)]
	for y in 96:
		var streak := _rng.randf_range(-0.016,0.016)
		for x in 512:
			var grain := streak + _rng.randf_range(-0.048,0.048)
			grain += sin(y*0.54 + sin(x*0.07)) * 0.017
			for center in rings:
				var dist := Vector2(x,y).distance_to(center)
				if absf(dist-7.0)<0.86 and _rng.randf() < 0.78:
					grain -= 0.10
			image.set_pixel(x,y,Color(0.61+grain,0.51+grain,0.41+grain))
	image.generate_mipmaps()
	var material := StandardMaterial3D.new()
	material.albedo_texture = ImageTexture.create_from_image(image)
	material.roughness = 0.82
	return material

func _counter() -> void:
	_b(-1.28,0.49,2.13,5.63,0.98,0.96,"#70412b",true)
	_b(-1.28,0.98,2.13,5.77,0.068,1.0,"#9e8465").material_override = _laminate()
	_b(-1.28,0.939,2.13,5.73,0.036,0.985,"#432c22")
	_b(-1.28,0.078,2.13,5.68,0.145,0.984,"#392925")
	for j in 6:
		var x := -3.65 + j * 0.95
		_b(x,0.55,2.619,0.91,0.72,0.016,"#84523b")
		_b(x,0.82,2.645,0.22,0.026,0.042,"#ac9d84")
		_b(x,0.52,1.639,0.91,0.72,0.018,"#905536")
	# Frente visto por el cliente.
	_b(-0.45,0.62,1.618,1.62,0.32,0.014,"#224858")
	_text("CAJA   •   EFECTIVO",-0.45,0.62,1.605,1.42,"#ffe9a5",PI)
	_b(0.83,1.07,1.774,1.25,0.115,0.252,"#782e20")
	# Exhibidor de golosinas: tiras de pastillas y obleas, con la marca impresa arriba.
	var tiras := ["tira_bueldent","tira_toplain","tira_jols","tira_sugus","tira_buter","tira_tota","tira_rodesio","tira_mogol"]
	for j in 19:
		var x := 0.258 + j * 0.063
		var tira: String = tiras[(j*3)%tiras.size()]
		_item(Vector3(x,1.149,1.77),Vector3(0.051,0.057,0.205),g.marca(tira).color)
		_etiqueta(Vector3(x,1.1785,1.77),Vector2(0.049,0.2),tira,0.0,-PI/2)
	_arbolitos()
	for i in 5:
		_c(0.014+0.044*i,1.017,2.357+_rng.randf_range(-0.075,0.08),0.023,0.009,"#b99455",10)

func _register() -> void:
	_b(-0.53,1.09,2.14,0.82,0.155,0.695,"#bfaf8f")
	_b(-0.53,1.095,2.49,0.777,0.104,0.018,"#453f33")
	_b(-0.53,1.095,2.502,0.753,0.081,0.016,"#928770")
	_b(-0.53,1.226,2.01,0.78,0.182,0.37,"#d7c8a4")
	_b(-0.53,1.359,1.938,0.72,0.223,0.26,"#ccb88e")
	_b(-0.47,1.371,2.073,0.484,0.142,0.023,"#172119")
	visor = _text("30.00",-0.42,1.374,2.089,0.286,"#adfc58")
	_b(-0.441,1.208,2.3,0.535,0.04,0.327,"#544c39").rotation.x = 0.31
	for j in 5:
		for i in 8:
			var col := "#d4c098"
			if i < 3: col = "#3b3731"
			if i == 7: col = "#b73720"
			_item(Vector3(-0.656+i*0.062,1.278-j*0.0177,2.194+j*0.055),Vector3(0.053,0.035,0.047),col)
	_b(-0.83,1.304,2.176,0.163,0.042,0.052,"#483e2b")
	papel = Node3D.new()
	add_child(papel)
	g.box(papel,Vector3(-0.83,1.252,2.352),Vector3(0.168,0.008,0.359),"#fff1d2").rotation.x = 0.36
	g.box(papel,Vector3(-0.83,1.064,2.521),Vector3(0.168,0.258,0.005),"#f2e7c5")
	for i in 6:
		g.box(papel,Vector3(-0.83,1.173-i*0.02,2.526),Vector3(0.1 if i%3 else 0.063,0.006,0.003),"#776756")
	g.box(papel,Vector3(-0.83,0.96,2.526),Vector3(0.126,0.018,0.004),"#96351b")
	g.action(self,Vector3(-0.482,1.266,2.222),Vector3(0.467,0.396,0.56),"caja","Revisar la caja")
	ticket = g.action(self,Vector3(-0.84,1.21,2.42),Vector3(0.258,0.455,0.362),"ticket","Leer el ticket")

func _monitor() -> void:
	_b(-1.51,1.331,1.981,0.724,0.58,0.516,"#302f30")
	_b(-1.51,1.039,1.981,0.611,0.047,0.471,"#19191a")
	_b(-1.51,1.358,2.246,0.632,0.45,0.033,"#171b1b")
	_b(-1.21,1.089,2.249,0.031,0.019,0.013,"#81de47",false,0.7)
	for i in 5:
		_b(-1.444+i*0.041,1.087,2.245,0.027,0.028,0.024,"#57554e")
	_text("TEXVISIÓN",-1.722,1.088,2.248,0.172)
	for i in 8:
		_b(-1.143,1.372,1.876+i*0.029,0.011,0.21,0.014,"#191b1b")
	var screen := _b(-1.51,1.358,2.268,0.562,0.412,0.013,"#678482")
	_connect_feed(screen)
	g.action(self,Vector3(-1.51,1.36,2.24),Vector3(0.725,0.583,0.147),"monitor","Mirar el monitor")

func _phone() -> void:
	_b(1.18,1.06,2.24,0.366,0.09,0.317,"#a59a85")
	_b(1.088,1.168,2.237,0.056,0.045,0.279,"#424037")
	for z in [2.104,2.37]:
		_b(1.088,1.14,z,0.084,0.075,0.093,"#43413c")
	for j in 4:
		for i in 3:
			_item(Vector3(1.182+i*0.045,1.112,2.214+j*0.042),Vector3(0.037,0.017,0.029),"#474641")
	for i in 25:
		_item(Vector3(0.985 + 0.023*sin(i*2.4),1.03,2.107+i*0.009),Vector3(0.031,0.014,0.009),"#393633")
	g.action(self,Vector3(1.18,1.15,2.24),Vector3(0.41,0.274,0.357),"fijo","Levantar el tubo")

func _coffee() -> void:
	_b(-3.53,1.36,2.003,0.67,0.695,0.338,"#753628")
	_b(-3.53,1.607,2.201,0.686,0.219,0.209,"#9d291b")
	_text("CAFÉ AL PASO",-3.53,1.61,2.312,0.573)
	_b(-3.53,1.063,2.291,0.636,0.1,0.332,"#34322e")
	_b(-3.53,1.311,2.186,0.564,0.356,0.044,"#383535")
	for x in [-3.68,-3.39]:
		_c(x,1.459,2.315,0.036,0.09,"#b8b6aa")
		_c(x,1.193,2.315,0.068,0.157,"#e7d8b4")
		_c(x,1.272,2.315,0.064,0.003,"#523325")
	g.action(self,Vector3(-3.53,1.36,2.24),Vector3(0.7,0.689,0.326),"cafe","Preparar café")

func _radio() -> void:
	_b(-2.47,1.172,2.142,0.535,0.314,0.18,"#383434")
	_b(-2.57,1.176,2.238,0.255,0.244,0.026,"#242524")
	for i in 11:
		_b(-2.572,1.069+0.021*i,2.256,0.241,0.005,0.014,"#5c5753")
	_b(-2.328,1.239,2.248,0.185,0.077,0.019,"#c9954c",false,0.36)
	_text("AM  740",-2.328,1.236,2.262,0.148,"#452d13")
	for x in [-2.37,-2.275]:
		_c(x,1.122,2.262,0.03,0.045,"#92836e").rotation.x = PI/2
	_c(-2.715,1.52,2.109,0.005,0.47,"#8d8b80").rotation.z = 0.19
	g.action(self,Vector3(-2.47,1.19,2.24),Vector3(0.54,0.319,0.23),"radio","Usar la radio")

## Heladeras: filas de abajo (j = 0) hacia arriba. Cada fila tiene tres marcas de a tres lugares.
const HELADERAS := [
	[["lata_spid","lata_kilmes","lata_cola"],["gatorrey","cepita","toritos"],["villavicenzo","villa_norte","livite"],["kilmes","brama","kilmes"]],
	[["lata_cola","lata_fanti","lata_esprait"],["toritos","manaus","cola_coca"],["cola_coca","cola_coca","manaus"],["esprait","fanti","siete_op"]],
]

func _drinks() -> void:
	var n := 0
	for x in [-4.24,-3.07]:
		_b(x,1.125,-3.396,1.16,2.25,0.728,"#242b2b",true)
		_b(x,1.074,-3.023,1.077,1.757,0.024,"#142735")
		_b(x,2.069,-2.929,1.093,0.264,0.241,"#b0211c",false,0.34)
		_text("BIEN FRÍA",x,2.071,-2.797,0.876)
		for side in [-1,1]:
			_b(x+0.549*side,1.067,-2.94,0.044,1.76,0.266,"#465356")
			_b(x+0.519*side,1.067,-2.835,0.019,1.686,0.033,"#c3ffff",false,1.4)
		_b(x,0.102,-2.96,1.126,0.20,0.321,"#393e40")
		for j in 4:
			var y := 0.237 + 0.413*j
			_b(x,y,-2.934,1.041,0.035,0.24,"#8b9998")
			for i in 8:
				if i == 3 and j == 2: continue
				# Hueco que la lista del turno manda a reponer (tareas.gd).
				if x > -3.5 and j == 1 and i >= 5 and i <= 7: continue
				var px: float = x - 0.424 + i*0.12
				var marca: String = HELADERAS[n][j][floori(i/3.0)]
				_poner(piezas_botella(marca,Vector3(px,y,-2.921)))
				_item(Vector3(px,y+0.03,-2.808),Vector3(0.067,0.027,0.006),"#f1ebcf")
		g.light(self,Vector3(x,1.289,-2.417),"#a8daff",0.58,1.93)
		n += 1
	g.action(self,Vector3(-3.64,1.11,-2.803),Vector3(2.33,1.921,0.14),"heladera","Revisar la heladera")

## Góndolas: por cada una (z) y cada cara, filas de abajo (j = 0) hacia arriba con cinco marcas
## de a tres lugares. Los huecos de reposición tienen la misma marca que sale de la caja.
const GONDOLAS := {
	# Mira a las heladeras: almacén abajo, galletitas dulces y snacks arriba.
	"-1.401/-1":[["taragua","playerito","reunion","la_merce","mate_cocido"],
		["oreco","pepitas","rumbita","sonrisitas","oreco"],
		["mani","leis","pejuamar","cuatro_d","chitos"],
		["leis","pejuamar","cuatro_d","chitos","palitroques"]],
	# Pasillo del medio, lado galletitas (hueco de Criolladas en la fila 2).
	"-1.401/1":[["playerito","taragua","la_merce","reunion","mate_cocido"],
		["pepitas","sonrisitas","rumbita","oreco","pepitas"],
		["criolladas","expres","traviatta","criolladas","don_saturno"],
		["traviatta","expres","don_saturno","criolladas","traviatta"]],
	# Pasillo del medio, lado alfajores (hueco de Jorgelín en la fila 1).
	"0.392/-1":[["roquetas","mogol","sugus","buter","jols"],
		["guaymayen","fantochin","terrabuzzi","jorgelin","jorgelin"],
		["guaymayen","jorgelin","fantochin","capitan","guaymayen"],
		["habana","terrabuzzi","capitan","fantochin","habana"]],
	# Mira al mostrador: lo del auto abajo, golosinas y chocolates arriba.
	"0.392/1":[["elaion","elaion","termidol","termidol","elaion"],
		["leis","pejuamar","cuatro_d","chitos","mani"],
		["bueldent","toplain","mogol","roquetas","bazuca"],
		["tota","rodesio","bon_y_bon","mantequel","tota"]],
}

func _gondolas() -> void:
	for z in [-1.401,0.392]:
		_b(-3.045,0.677,z,3.38,1.354,0.754,"#473d31",true)
		for j in 4:
			var y := 0.154+j*0.342
			_b(-3.045,y,z,3.45,0.064,0.823,"#af9666")
			for face in [-1,1]:
				var pz: float = z+0.408*face
				var fila: Array = GONDOLAS["%s/%d" % [str(z),face]][j]
				for i in 15:
					var x := -4.61+i*0.224
					if i%3 == 1:
						_item(Vector3(x,y,pz+face*0.034),Vector3(0.121,0.051,0.018),"#ffcc55")
						_item(Vector3(x,y,pz+face*0.045),Vector3(0.076,0.015,0.007),"#362612")
					if i == 4 and j == 3: continue
					# Huecos que la lista del turno manda a reponer (tareas.gd).
					if i >= 10 and i <= 12 and ((z > 0 and face == -1 and j == 1) or (z < 0 and face == 1 and j == 2)): continue
					_poner(piezas(fila[floori(i/3.0)],Vector3(x,y+0.032,pz),face,_rng))
		_b(-1.34,0.71,z,0.041,1.265,0.817,"#966637")
		_b(-1.31,0.82,z,0.021,0.611,0.637,"#b3391a")
		_text("PAPAS\n2 x 1",-1.29,0.835,z,0.495,"#ffecae",PI/2)
	_b(-3.63,2.565,-3.69,2.365,0.423,0.05,"#efb94c")
	_text("ALFAJORES   2 x 1",-3.63,2.57,-3.656,2.115,"#9d2414")

func _freezer() -> void:
	_b(4.286,0.512,-1.997,1.168,1.024,2.452,"#a4aca4",true)
	_b(4.286,0.124,-1.997,1.18,0.195,2.461,"#2e475b")
	_b(4.286,1.052,-1.997,1.211,0.076,2.49,"#304d64")
	for z in [-2.585,-1.403]:
		_b(4.286,1.095,z,1.021,0.029,1.109,"#547984")
		_b(4.289,1.131,z,0.345,0.039,0.069,"#adc2ba")
	_b(3.693,0.663,-1.997,0.031,0.424,2.46,"#275477")
	_etiqueta(Vector3(3.674,0.663,-1.997),Vector2(1.2,0.4),"frigorin",-PI/2)
	_b(4.286,0.663,-0.758,1.161,0.424,0.046,"#275477")
	_etiqueta(Vector3(4.286,0.663,-0.732),Vector2(1.11,0.37),"frigorin")

## Cigarrera colgada en la pared de atrás de la caja, con el fernet arriba.
func _cigarrera() -> void:
	var x0 := -1.33
	var z := 4.83
	_b(x0,1.72,4.905,0.88,0.88,0.024,"#3a2a20")
	for lado in [-1,1]:
		_b(x0+lado*0.43,1.72,z,0.024,0.88,0.17,"#5a4030")
	_b(x0,2.17,z,0.9,0.03,0.18,"#5a4030")
	_b(x0,1.27,z,0.9,0.03,0.18,"#5a4030")
	_b(x0,2.12,4.738,0.88,0.075,0.012,"#b0211c")
	_text("CIGARRILLOS",x0,2.12,4.73,0.4,"#fff1cd",PI)
	var atados := ["marlbro","marlbro","norris","locky","yoqui","derbi","marlbro"]
	for f in 5:
		var y := 1.3+f*0.155
		_b(x0,y,z,0.84,0.012,0.16,"#7a5a40")
		for c in 12:
			var marca: String = atados[floori(c/2.0+f)%atados.size()]
			var px := x0-0.3575+c*0.065
			_item(Vector3(px,y+0.05,z-0.02),Vector3(0.055,0.088,0.023),g.marca(marca).color)
			_etiqueta(Vector3(px,y+0.05,z-0.0325),Vector2(0.054,0.087),marca,PI)
		_b(x0,y+0.012,z-0.078,0.84,0.022,0.006,"#d8cfa8")
	_b(x0,1.215,4.77,0.84,0.07,0.006,"#f2ecd8")
	_text("FUMAR ES PERJUDICIAL PARA LA SALUD",x0,1.215,4.765,0.78,"#2a2018",PI)
	# El fernet va arriba, lejos del alcance del cliente.
	for i in 3:
		_poner(piezas_botella("fernet",Vector3(x0-0.2+i*0.2,2.185,z)))

## Aromatizantes Arbolito colgados de una varilla en la punta del mostrador.
func _arbolitos() -> void:
	_c(1.48,1.32,1.75,0.006,0.6,"#8d8b80")
	_b(1.48,1.6,1.75,0.012,0.012,0.36,"#8d8b80")
	for i in 5:
		var zz := 1.6+i*0.075
		_b(1.48,1.555,zz,0.003,0.07,0.003,"#d8d2c2")
		g.etiqueta(self,Vector3(1.48,1.47,zz),Vector2(0.07,0.12),"arbolito",PI/2+_rng.randf_range(-0.3,0.3))

func _posters() -> void:
	_b(4.913,1.917,-1.833,0.024,1.383,0.978,"#e5d29a")
	_b(4.892,2.39,-1.833,0.021,0.368,0.918,"#a23725")
	_text("PROMO",4.866,2.386,-1.833,0.78,"#fff0ce",-PI/2)
	_text("CAFÉ",4.866,2.035,-1.833,0.599,"#4b2312",-PI/2)
	_b(4.875,1.786,-1.89,0.029,0.182,0.389,"#faf7df")
	_b(4.876,1.792,-1.659,0.025,0.118,0.12,"#fbf4d4")
	_b(4.877,1.667,-1.841,0.027,0.022,0.647,"#6c311d")
	_text("$ 1,50",4.866,1.452,-1.833,0.611,"#972f21",-PI/2)
	# Calendario de la gomería, con el 1 de noviembre de 2006 en miércoles.
	_b(-2.32,1.717,4.913,0.821,1.132,0.027,"#e0d5ae")
	_b(-2.32,2.155,4.887,0.824,0.267,0.036,"#32566b")
	_text("GOMERÍA\nEL CRUCE",-2.32,2.155,4.86,0.587,"#fff1bd",PI)
	_text("NOVIEMBRE  2006",-2.32,1.909,4.863,0.681,"#7b231b",PI)
	_text("L    M    M    J    V    S    D\n            1    2    3    4    5\n6     7    8    9   10  11  12\n13  14   15  16  17  18  19\n20  21   22  23  24  25  26\n27  28   29  30                 ",-2.32,1.535,4.862,0.667,"#493a2e",PI)
	_b(2.41,1.818,4.893,1.661,0.483,0.038,"#12647a")
	_text("PAMPA   •   KM 412",2.41,1.821,4.86,1.454,"#fff5e2",PI)

# Afiches, calcos y volantes de 2006, gastados por el sol. Cada uno es un pivote
# pegado a la pared (+Z local mira al que lo lee), con un poco de giro y alguna esquina rota.
const ESTE = -PI/2
const OESTE = PI/2
const FONDO = PI
const AFUERA = 0.0

func _afiche(x, y, z, yaw, w, h, color, giro=0.0, rotura=-1) -> Node3D:
	var n := Node3D.new()
	n.position = Vector3(x,y,z)
	n.rotation = Vector3(0,yaw,giro)
	add_child(n)
	var puntos := PackedVector2Array()
	var esquinas := [Vector2(-w/2,h/2),Vector2(w/2,h/2),Vector2(w/2,-h/2),Vector2(-w/2,-h/2)]
	for i in 4:
		var e: Vector2 = esquinas[i]
		if i != rotura:
			puntos.append(e)
			continue
		# Esquina arrancada: el borde baja en diagonal con dientes.
		var antes: Vector2 = e.move_toward(esquinas[(i+3)%4],0.075)
		var despues: Vector2 = e.move_toward(esquinas[(i+1)%4],0.06)
		puntos.append(antes)
		for k in [0.3,0.55,0.8]:
			puntos.append(antes.lerp(despues,k) + (e-antes.lerp(despues,k)).normalized()*_rng.randf_range(-0.008,0.012))
		puntos.append(despues)
	_forma(n,puntos,color,0.0)
	return n

func _forma(n:Node3D, puntos:PackedVector2Array, color:String, z:float) -> MeshInstance3D:
	var centro := Vector2.ZERO
	for p in puntos:
		centro += p
	centro /= puntos.size()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.BACK)
	for i in puntos.size():
		for p in [centro,puntos[i],puntos[(i+1)%puntos.size()]]:
			st.set_uv(Vector2(p.x,-p.y))
			st.add_vertex(Vector3(p.x,p.y,z))
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = g.material(color)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(m)
	return m

func _franja(n:Node3D, x, y, w, h, color) -> void:
	_forma(n,PackedVector2Array([Vector2(x-w/2,y+h/2),Vector2(x+w/2,y+h/2),Vector2(x+w/2,y-h/2),Vector2(x-w/2,y-h/2)]),color,0.0015)

func _linea(n:Node3D, txt, x, y, ancho, color) -> Label3D:
	return g.label(n,txt,Vector3(x,y,0.003),ancho,color)

func _cinta(n:Node3D, x, y, giro) -> void:
	var c := g.box(n,Vector3(x,y,0.002),Vector3(0.07,0.024,0.0015),"#d4cdaa") as MeshInstance3D
	c.rotation.z = giro

func _afiches() -> void:
	var n: Node3D
	# Pared este, al lado de la heladera de helados.
	n = _afiche(4.926,1.86,0.45,ESTE,0.74,1.0,"#dcd2b3",0.012,3)
	_franja(n,0,0.36,0.74,0.28,"#4d6880")
	_linea(n,"KILMES",0,0.36,0.56,"#f1e6c4")
	_franja(n,-0.17,-0.08,0.13,0.34,"#8e6230")
	_franja(n,-0.17,-0.03,0.13,0.1,"#d9c99a")
	_franja(n,-0.17,0.14,0.05,0.1,"#8e6230")
	_linea(n,"La cerveza\ndel amigo",0.12,0.06,0.36,"#3f4f63")
	_linea(n,"Retornable 1 L\n$ 2,40",0.12,-0.13,0.3,"#a2463a")
	_linea(n,"BEBER CON MODERACIÓN. PROHIBIDA SU VENTA A MENORES DE 18 AÑOS.",0.03,-0.43,0.58,"#3e382c")
	# Pared este, detrás del mostrador.
	n = _afiche(4.926,1.82,4.25,ESTE,0.56,0.78,"#3b3a33",-0.02)
	_linea(n,"FERNET\nBRANCO",0,0.2,0.42,"#d8cda2")
	_franja(n,0,-0.02,0.4,0.012,"#9c8b55")
	_linea(n,"con Cola Pampa,\ncomo manda Córdoba",0,-0.14,0.4,"#c3b88f")
	_linea(n,"750 cc",0,-0.32,0.12,"#9c8b55")
	_cinta(n,-0.25,0.37,0.5)
	_cinta(n,0.25,0.37,-0.4)
	# Pared oeste, sobre las góndolas.
	n = _afiche(-4.926,1.95,-1.25,OESTE,0.84,0.58,"#d6c9a0",0.015,3)
	_franja(n,0,0.19,0.84,0.2,"#a8473a")
	_linea(n,"MANÁUS",0,0.19,0.44,"#f3e2bc")
	_linea(n,"la gaseosa de la mesa larga",0,0.0,0.62,"#5c3a30")
	_linea(n,"2,25 L  ·  $ 1,60",0,-0.12,0.36,"#a8473a")
	_linea(n,"Cola  ·  Naranja  ·  Lima-limón  ·  Pomelo",0,-0.23,0.6,"#4e3e2c")
	n = _afiche(-4.926,1.9,0.35,OESTE,0.52,0.72,"#ccd0a4",-0.018)
	_linea(n,"Yerba mate",0,0.27,0.24,"#4b5a2d")
	_linea(n,"PLAYADITA",0,0.17,0.44,"#36622f")
	_franja(n,0,0.0,0.3,0.18,"#8ea25f")
	_linea(n,"Suave desde\nel primer mate",0,-0.15,0.32,"#4b5a2d")
	_linea(n,"Ahora con menos palo*",0,-0.27,0.36,"#7a3a2a")
	_linea(n,"*que el año pasado",0.08,-0.32,0.16,"#3e3e26")
	# Pared oeste, detrás del mostrador: donde se venden los cigarrillos.
	n = _afiche(-4.926,1.86,3.4,OESTE,0.58,0.82,"#e1dccb")
	_franja(n,0,0.25,0.58,0.32,"#b4463a")
	_franja(n,0,0.075,0.58,0.025,"#c49a4a")
	_linea(n,"MARLBURRO",0,0.25,0.48,"#efe6cf")
	_linea(n,"El sabor del\ncampo abierto",0,-0.07,0.36,"#86281e")
	_franja(n,0,-0.32,0.52,0.1,"#2a2724")
	_linea(n,"EL FUMAR ES PERJUDICIAL PARA LA SALUD",0,-0.32,0.48,"#e1dccb")
	# Pared del fondo, sobre la caja.
	n = _afiche(-0.55,1.7,4.926,FONDO,0.5,0.3,"#e6dfca",-0.03)
	_linea(n,"HOY NO SE FÍA\nMAÑANA SÍ",0,0.025,0.42,"#a2281e")
	_linea(n,"La Gerencia",0.13,-0.11,0.14,"#3c3a52")
	_cinta(n,0,0.15,0.0)
	n = _afiche(0.32,1.42,4.926,FONDO,0.3,0.13,"#87a6b7",0.08,2)
	_linea(n,"BUSTAMANTE 2007",0,0.02,0.26,"#f2eee0")
	_linea(n,"Intendente  ·  Orden y trabajo",0,-0.037,0.22,"#2e4a5c")
	n = _afiche(1.95,2.62,4.926,FONDO,2.6,0.34,"#e3d6a8",0.006,1)
	_franja(n,0,0.135,2.44,0.04,"#4d7a8a")
	_franja(n,0,-0.135,2.44,0.04,"#4d7a8a")
	_linea(n,"¡ FELIZ DÍA DEL CAMIONERO !",0,0.03,1.7,"#a2463a")
	_linea(n,"15 de diciembre  ·  Pampa saluda a los muchachos de la ruta",0,-0.075,1.6,"#4a4536")
	_cinta(n,-1.27,0.15,0.6)
	_cinta(n,1.27,-0.15,0.6)
	# Depósito: el afiche que alguien se trajo de un recital.
	n = _afiche(8.476,1.65,3.5,ESTE,0.52,0.74,"#2e3944",0.02,2)
	_linea(n,"LAS PULGAS",0,0.24,0.44,"#e6c650")
	_linea(n,"en vivo",0,0.15,0.18,"#d9d2b8")
	_franja(n,0,0.0,0.4,0.16,"#55606a")
	_linea(n,"Polideportivo Municipal\nsábado 2 de diciembre",0,-0.16,0.4,"#d9d2b8")
	_linea(n,"Entradas en Disquería El Surco",0,-0.29,0.36,"#e6c650")
	# Pared de afuera, al lado de la vidriera: la cartelera del pueblo.
	n = _afiche(-4.4,1.86,-4.074,FONDO,0.64,0.9,"#7a4038",-0.01,1)
	_linea(n,"LOS PATRICIOS\nREDONDITOS DE RICOTA",0,0.27,0.56,"#ead9b4")
	_linea(n,"en La Plata",0,0.12,0.3,"#e6b65a")
	_franja(n,0,-0.04,0.5,0.17,"#5b302a")
	_linea(n,"Estadio Único  ·  sábado 25/11",0,-0.04,0.46,"#ead9b4")
	_linea(n,"PROHIBIDO INGRESAR CON PIROTECNIA",0,-0.33,0.5,"#e6b65a")
	n = _afiche(-3.55,1.95,-4.074,FONDO,0.46,0.64,"#c9c3ae",0.025)
	_linea(n,"CALLEJERITOS",0,0.21,0.4,"#2d2d33")
	_linea(n,"Club Social y Deportivo\nKm 412  ·  viernes 10",0,0.07,0.38,"#202026")
	_franja(n,0,-0.17,0.36,0.14,"#88857a")
	var tira := Node3D.new()
	tira.position = Vector3(0,-0.02,0.002)
	tira.rotation.z = 0.42
	n.add_child(tira)
	_franja(tira,0,0,0.48,0.09,"#e9e4d4")
	_linea(tira,"SUSPENDIDO",0,0,0.4,"#b0281e")
	n = _afiche(-2.75,1.5,-4.074,FONDO,0.32,0.42,"#e4e0d2",0.03)
	_linea(n,"SE PERDIÓ\nCHIQUITO",0,0.14,0.24,"#1f1f1f")
	_franja(n,0,-0.01,0.18,0.1,"#5e5c56")
	_linea(n,"Grande, negro. No muerde.\nSe llama Chiquito.\nTel. 15-412-0631",0,-0.14,0.26,"#2f2f2f")
	_cinta(n,0,0.2,0.1)
	# Un volante de búsqueda que quedó tapado a medias por otro.
	n = _afiche(-3.0,2.1,-4.074,FONDO,0.36,0.48,"#d8d4c6",-0.015)
	_linea(n,"SE BUSCA",0,0.18,0.3,"#151515")
	_franja(n,0,0.03,0.16,0.18,"#4c4a46")
	_linea(n,"Romina Soledad A., 19 años.\nVista por última vez el 3/8\nen la parada de la Ruta 3, km 405.",0,-0.14,0.32,"#262626")
	n = _afiche(-2.85,1.96,-4.082,FONDO,0.34,0.42,"#ddd2ae",0.035,2)
	_linea(n,"VENDO\nFALCON 81",0,0.12,0.26,"#283b5a")
	_linea(n,"Motor 3.0 nafta / GNC\nPapeles al día\nAcepto permuta",0,-0.06,0.27,"#3b3a33")
	_linea(n,"15-473-2210",0,-0.17,0.16,"#283b5a")
	_cinta(n,-0.13,0.2,-0.5)
	# Pared de afuera del baño, bajo el farol.
	n = _afiche(9.55,1.62,-0.926,AFUERA,0.5,0.7,"#d79aa8",-0.02,3)
	_linea(n,"GRAN BAILE",0,0.27,0.3,"#4e2a5c")
	_linea(n,"DAMAS\nGRATAROLA",0,0.12,0.42,"#f6e9a0")
	_linea(n,"Club Social y Deportivo Km 412\nsábado 18  ·  23 hs",0,-0.07,0.42,"#4e2a5c")
	_franja(n,0,-0.23,0.42,0.08,"#4e2a5c")
	_linea(n,"Damas gratis hasta la 1",0,-0.23,0.34,"#f6e9a0")
	# El mismo candidato, pegado en la columna del surtidor 2.
	n = _afiche(3.0,1.98,-10.736,AFUERA,0.3,0.13,"#87a6b7",-0.05)
	_linea(n,"BUSTAMANTE 2007",0,0.02,0.26,"#f2eee0")
	_linea(n,"Intendente  ·  Orden y trabajo",0,-0.037,0.22,"#2e4a5c")

func _connect_feed(screen: MeshInstance3D) -> void:
	if DisplayServer.get_name() == "headless":
		set_process(false)
		return
	_crt = SubViewport.new()
	_crt.name = "CamaraPlaya"
	_crt.size = Vector2i(160,120)
	_crt.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_crt)
	var lens := Camera3D.new()
	lens.fov = 59.0
	lens.position = Vector3(-3.77,2.94,-4.72)
	_crt.add_child(lens)
	lens.look_at(Vector3(2.53,0.86,-9.654))
	lens.current = true
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform sampler2D cam : filter_nearest;
void fragment() {
	vec3 c = texture(cam, UV).rgb;
	float y = dot(c,vec3(0.299,0.587,0.114));
	float scan = mod(floor(UV.y*120.0),2.0) * 0.18;
	ALBEDO = (0.066 + y*1.8) * vec3(0.69,0.94,0.91) * (1.0-scan);
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("cam",_crt.get_texture())
	screen.material_override = mat
	_text("CAM 02",-1.726,1.522,2.281,0.102,"#bcddd4")

func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= 1.0/6.0 and _crt:
		_elapsed = 0.0
		_crt.render_target_update_mode = SubViewport.UPDATE_ONCE


func venta(cobrada:bool, entregada:bool):
	visor.text = "30.00" if cobrada else "00.00"
	papel.visible = cobrada
	# Sin vale impreso no hay nada que leer: el área se apaga junto con el papel.
	ticket.collision_layer = 2 if cobrada else 0
	papel.position.y = -.04 if entregada else .0
