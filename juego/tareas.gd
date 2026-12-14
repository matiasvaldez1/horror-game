extends Node3D
signal hecha(id:String)
## Lista del turno que dejó Sergio: basura, piso, reposición, playón, baño y tanques.
## Igual que el mate: accion() arma el texto de [E], ejecutar() lo hace y clic() es el clic sostenido de las herramientas.
## Cada tarea deja una pista que se puede pasar por alto y un sobresalto elegido al azar entre dos.

const CONTENEDOR = Vector3(10.9,0,7.3)
const LISTA = Vector3(-1.0,1.016,1.86)
const PLANILLA = Vector3(5.09,1.5,3.75)
const TACHO_BANO = Vector3(11.6,0,-1.38)
const TACHO_PLAYON = Vector3(-1.9,0,-8.55)
const CAMIONETA = Vector3(-26,0,-17.9)
const BOCAS := {"boca_super":Vector3(6.3,0,-6.45),"boca_gasoil":Vector3(7.25,0,-6.45)}
const NIVELES := {"boca_super":"1,38","boca_gasoil":"0,92"}
const NOMBRE_BOCA := {"boca_super":"súper","boca_gasoil":"gasoil"}
const MANCHAS := [Vector3(-.35,0,-3.35),Vector3(.3,0,-2.75),Vector3(-.15,0,-2.15),Vector3(-2.85,0,1.5),Vector3(-2.6,0,-.45),Vector3(3.0,0,-1.55)]
## Tres lugares por hueco, con la altura del estante y hacia dónde mira.
const HUECOS := {
	"hueco_alfajores":{"x":[-2.37,-2.146,-1.922],"y":.496,"z":-.016,"area":Vector3(-2.146,.66,-.1),"colores":["#b83320","#d99220","#593847"]},
	"hueco_galletitas":{"x":[-2.37,-2.146,-1.922],"y":.838,"z":-.993,"area":Vector3(-2.146,1.0,-.91),"colores":["#236a79","#38623e","#d99220"]},
	"hueco_gaseosas":{"x":[-2.894,-2.774,-2.654],"y":.65,"z":-2.921,"area":Vector3(-2.774,.8,-2.7),"colores":["#682818","#446941","#326274"]},
}
const TAREAS := [
	["basura","Basura de shop, baño y playón al contenedor. Bolsa nueva.",true],
	["trapear","Trapear el shop. Balde y trapeador en el depósito.",true],
	["reponer","Reponer góndola y heladera. Cajas en el depósito.",true],
	["playon","Barrer el playón y poner toallas en los surtidores.",false],
	["bano","Baño: papel, jabón líquido y el espejo.",false],
	["tanques","Medir los tanques con la varilla. Anotar en la planilla.",false],
]
const LISTO := {
	"basura":"Basura lista. Me quedó olor a contenedor en las manos.",
	"trapear":"El piso quedó brillando. Por un rato, por lo menos.",
	"reponer":"Góndola y heladera completas. Sergio iba a estar contento.",
	"playon":"Playón barrido. El viento iba a traer más papeles, seguro.",
	"bano":"El baño quedó presentable. Para lo que era.",
	"tanques":"Planilla de tanques completa.",
}
var j
var g
var o
var azar := RandomNumberGenerator.new()
var hecho := {}
var sustos := {}
var _asustado := {}
var frotando := false
var _ruido := 0.0
var _seco_avisado := 0.0
var avance_frote := -1.0
var _papel_lista:Label3D

var tachos := {}
var bolsas:Array[RigidBody3D] = []
var en_contenedor := 0
var _tapa:Node3D
var _foco_contenedor:OmniLight3D
var manchas:Array[Area3D] = []
var balde_agua := false
var humedo := 0
var _agua_balde:MeshInstance3D
var huecos := {}
var cajas := {}
var papeles:Array[Area3D] = []
var toalleros := {}
var bano := {"rollo":false,"jabon":false}
var _espejo:MeshInstance3D
var _espejo_area:Area3D
var _rollo_puesto:MeshInstance3D
var _jabon_lleno:MeshInstance3D
var medidas := {}
var anotadas := {}
var _bocas_vis := {}
var camioneta:Node3D
var _faros:Array[MeshInstance3D] = []
var _huellas:Node3D

func build(juego, objetos):
	j = juego
	g = juego.g
	o = objetos
	azar.randomize()
	for t in TAREAS:
		hecho[t[0]] = false
		sustos[t[0]] = azar.randi_range(0,1)
	_lista()
	_basura()
	_piso()
	_reposicion()
	_playon()
	_bano()
	_tanques()
	_camioneta()
	if j.historia.has_signal("cambio_etapa"):
		j.historia.cambio_etapa.connect(func(e): if e=="tareas": camioneta.show())
	reiniciar()

# --- Armado ---------------------------------------------------------------

func _lista():
	g.box(self,LISTA,Vector3(.21,.003,.29),"#f1ead4")
	g.box(self,LISTA+Vector3(0,.002,-.13),Vector3(.08,.002,.03),"#c9c27a")
	_papel_lista = g.label(self,"",LISTA+Vector3(0,.004,0),.19,"#2a2620")
	_papel_lista.rotation = Vector3(-PI/2,PI,0)
	_papel_lista.font_size = 10
	g.action(self,LISTA+Vector3.UP*.03,Vector3(.3,.08,.36),"lista","Lista de Sergio")
	g.box(self,PLANILLA,Vector3(.02,.32,.23),"#efe7cf")
	g.box(self,PLANILLA+Vector3(.012,.15,0),Vector3(.02,.04,.08),"#6b6b66")
	g.label(self,"TANQUES",PLANILLA+Vector3(.015,.1,0),.18,"#2a2620",PI/2)
	g.action(self,PLANILLA+Vector3(.05,0,0),Vector3(.1,.36,.3),"planilla","Planilla de tanques")

func _tacho(id:String,pos:Vector3,propio:bool):
	if propio:
		g.cyl(self,pos+Vector3.UP*.23,.17,.46,"#3d4a3f",10)
		g.cyl(self,pos+Vector3.UP*.455,.15,.01,"#151715",10)
		g.action(self,pos+Vector3.UP*.5,Vector3(.36,.14,.36),id,"Tacho de basura")
	var lleno:MeshInstance3D = g.cyl(self,pos+Vector3.UP*.49,.16,.08,"#18191b",10)
	var nueva:MeshInstance3D = g.cyl(self,pos+Vector3.UP*.462,.172,.02,"#2c2f33",10)
	var b:RigidBody3D = o.nuevo("bolsa_"+id,"bolsa de basura",pos+Vector3.UP*.3,"bolsa",Vector3(.28,.36,.24),"#18191b",1.4,"plastico")
	# La bolsa no vuelve con el resto de los objetos: la maneja esta lista.
	o.lista.erase(b)
	o._inicio.erase(b)
	bolsas.append(b)
	tachos[id] = {"pos":pos,"estado":"lleno","lleno":lleno,"nueva":nueva,"bolsa":b}

func _basura():
	_tacho("tacho",j.mate.TACHO,false)
	_tacho("tacho_bano",TACHO_BANO,true)
	_tacho("tacho_playon",TACHO_PLAYON,true)
	# Contenedor verde atrás del depósito, con un foco que apenas alcanza.
	var c := CONTENEDOR
	g.box(self,c+Vector3(0,.58,0),Vector3(1.7,1.04,1.05),"#2f5a3a",true)
	g.box(self,c+Vector3(0,.09,0),Vector3(1.74,.12,1.09),"#203826")
	g.label(self,"MUNICIPALIDAD",c+Vector3(0,.72,-.548),.8,"#d9d1b0",PI)
	for x in [-.7,.7]:
		for z in [-.4,.4]: g.cyl(self,c+Vector3(x,.06,z),.06,.05,"#151515",8)
	_tapa = Node3D.new()
	add_child(_tapa)
	_tapa.position = c+Vector3(0,1.11,.52)
	g.box(_tapa,Vector3(0,.02,-.52),Vector3(1.74,.04,1.07),"#264b31")
	g.action(self,c+Vector3(0,1.22,0),Vector3(1.7,.3,1.05),"contenedor","Contenedor")
	g.box(self,c+Vector3(1.4,1.4,.7),Vector3(.09,2.8,.09),"#424849",true)
	g.box(self,c+Vector3(1.2,2.72,.7),Vector3(.4,.06,.06),"#424849")
	g.box(self,c+Vector3(1.03,2.66,.7),Vector3(.12,.07,.12),"#ffd29a",false,1.2)
	_foco_contenedor = g.light(self,c+Vector3(1.03,2.55,.7),"#ffb873",.55,4.6)

func _piso():
	for i in MANCHAS.size():
		var p:Vector3 = MANCHAS[i]
		var m := MeshInstance3D.new()
		var disco := CylinderMesh.new()
		disco.top_radius = .22+.08*((i*37)%5)/4.0
		disco.bottom_radius = disco.top_radius
		disco.height = .002
		disco.radial_segments = 9
		disco.rings = 0
		m.mesh = disco
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#4a3a26") if i<3 else Color("#3b2a1c")
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.roughness = .3
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.position = p+Vector3.UP*.004
		m.scale = Vector3(1.0,1,.7+.2*(i%2))
		add_child(m)
		var a:Area3D = g.action(self,p+Vector3.UP*.03,Vector3(.6,.06,.5),"mancha","Mancha de barro" if i<3 else "Mancha")
		a.set_meta("p",0.0)
		a.set_meta("vis",m)
		manchas.append(a)
	var tr:RigidBody3D = o.nuevo("trapeador","trapeador",Vector3(6.4,.03,1.48),"trapeador",Vector3(.03,1.2,.03),"#7b8a8f",.9,"madera")
	tr.set_meta("herramienta","trapear")
	_herramienta(tr)
	var balde:RigidBody3D = _objeto("balde")
	_agua_balde = g.cyl(balde,Vector3(0,.1,0),.125,.012,"#6f8484",10)

func _reposicion():
	for id in HUECOS:
		var h:Dictionary = HUECOS[id]
		var a:Area3D = g.action(self,h.area,Vector3(.7,.3,.1) if id!="hueco_gaseosas" else Vector3(.42,.34,.08),id,"Hueco vacío")
		var cartel:Label3D = g.label(self,"FALTA",h.area+Vector3(0,-.14 if id!="hueco_gaseosas" else -.17,.06 if id!="hueco_alfajores" else -.06),.18,"#b3241c",0.0 if id!="hueco_alfajores" else PI)
		huecos[id] = {"filas":0,"nodos":[],"area":a,"cartel":cartel}
	var i := 0
	for nombre in ["alfajores","galletitas","gaseosas"]:
		var b:RigidBody3D = o.nuevo("caja_"+nombre,"caja de "+nombre,Vector3(6.6+i*.5,0,3.92),"caja",Vector3(.34,.2,.26),"#b48c5b",2.2,"carton")
		var rotulo:Label3D = g.label(b,nombre.to_upper(),Vector3(0,.02,.131),.3,"#3a2a1a")
		rotulo.font_size = 22
		cajas["caja_"+nombre] = b
		i += 1

func _playon():
	for k in 6:
		var p := Vector3(-5.5+k*2.2+azar.randf_range(-.5,.5),0,-5.6-azar.randf_range(0,2.2)-(1.6 if k in [1,4] else 0.0))
		var a:Area3D = g.action(self,p+Vector3.UP*.06,Vector3(.4,.14,.4),"papel_suelo","Papel")
		var hoja:MeshInstance3D = g.box(a,Vector3(0,-.054,0),Vector3(.13,.004,.1),["#ece6d2","#d8c9a3","#e8e0c8"][k%3])
		hoja.rotation.y = azar.randf()*TAU
		a.set_meta("p",0.0)
		a.set_meta("origen",p)
		a.set_meta("fase",azar.randf()*TAU)
		papeles.append(a)
	for n in [1,2]:
		var x := -3.0 if n==1 else 3.0
		var pos := Vector3(x+.47,1.25,-10)
		g.box(self,pos,Vector3(.07,.32,.26),"#5d6a6c")
		var rollo:MeshInstance3D = g.box(self,pos+Vector3(.045,-.12,0),Vector3(.02,.12,.2),"#f2eee2")
		g.action(self,pos+Vector3(.03,0,0),Vector3(.12,.38,.32),"toallero"+str(n),"Toallero vacío")
		toalleros["toallero"+str(n)] = {"puesto":false,"vis":rollo}
	for k in 2:
		var t:RigidBody3D = o.nuevo("toallas"+str(k),"rollo de toallas",Vector3(7.2+k*.2,0,1.12),"rollo",Vector3(.07,.2,.07),"#f4f0e4",.3,"carton")
		t.set_meta("toallas",true)
	var e:RigidBody3D = _objeto("escoba")
	e.set_meta("herramienta","barrer")
	_herramienta(e)

func _bano():
	_espejo = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(.62,.68)
	_espejo.mesh = q
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color("#7d7462",.72)
	mat.roughness = 1.0
	_espejo.material_override = mat
	_espejo.position = Vector3(9.55,1.54,-1.185)
	_espejo.rotation.y = PI
	_espejo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_espejo)
	_espejo_area = g.action(self,Vector3(9.55,1.56,-1.22),Vector3(.66,.6,.06),"espejo","Espejo sucio")
	_espejo_area.set_meta("p",0.0)
	g.action(self,Vector3(10.31,1.2,-3.76),Vector3(.24,.24,.16),"portarrollo","Portarrollos vacío")
	_rollo_puesto = g.cyl(self,Vector3(10.31,1.13,-3.74),.055,.11,"#efece2",8)
	_rollo_puesto.rotation.z = PI/2
	g.box(self,Vector3(10.05,1.3,-1.06),Vector3(.12,.2,.08),"#d7dad3")
	_jabon_lleno = g.box(self,Vector3(10.05,1.27,-1.1),Vector3(.08,.1,.005),"#e7a7bd")
	g.action(self,Vector3(10.05,1.3,-1.12),Vector3(.18,.26,.1),"jabonera","Jabonera vacía")
	o.nuevo("jabon_liquido","jabón líquido",Vector3(6.95,0,1.12),"botella",Vector3(.045,.26,.045),"#e7a7bd",.6,"plastico")
	var r:RigidBody3D = o.nuevo("rejilla","rejilla",Vector3(9.94,1.12,-3.59),"caja",Vector3(.2,.012,.16),"#d8c35a",.05,"carton")
	r.set_meta("herramienta","limpiar")

func _tanques():
	for id in BOCAS:
		var p:Vector3 = BOCAS[id]
		g.cyl(self,p+Vector3.UP*.008,.27,.016,"#2f3335",12)
		g.cyl(self,p+Vector3.UP*.018,.2,.01,"#1b8a3a" if id=="boca_super" else "#d6a52a",12)
		var rotulo:Label3D = g.label(self,NOMBRE_BOCA[id].to_upper(),p+Vector3(0,.026,.34),.4,"#d9d1b0")
		rotulo.rotation.x = -PI/2
		var a:Area3D = g.action(self,p+Vector3.UP*.06,Vector3(.5,.1,.5),id,"Boca del tanque de "+NOMBRE_BOCA[id])
		var vara:MeshInstance3D = g.cyl(self,p+Vector3.UP*.55,.009,1.1,"#9b6b3b",6)
		vara.hide()
		_bocas_vis[id] = vara
		a.set_meta("x",0)
	var v:RigidBody3D = o.nuevo("varilla","varilla de medición",Vector3(6.8,.02,-5.75),"varilla",Vector3(.02,1.6,.02),"#9b6b3b",.7,"madera")
	_herramienta(v)

func _camioneta():
	camioneta = Node3D.new()
	add_child(camioneta)
	camioneta.position = CAMIONETA
	g.box(camioneta,Vector3(0,.62,0),Vector3(4.9,.62,1.75),"#23282a")
	g.box(camioneta,Vector3(.55,1.22,0),Vector3(1.8,.62,1.66),"#1e2224")
	g.box(camioneta,Vector3(.55,1.24,0),Vector3(1.6,.42,1.68),"#0d1114")
	g.box(camioneta,Vector3(-1.45,.98,0),Vector3(1.9,.12,1.75),"#23282a")
	for x in [-1.6,1.6]:
		for z in [-.82,.82]:
			var r:MeshInstance3D = g.cyl(camioneta,Vector3(x,.36,z),.36,.24,"#0e0f10",10)
			r.rotation.x = PI/2
	for z in [-.6,.6]:
		_faros.append(g.box(camioneta,Vector3(2.46,.72,z),Vector3(.03,.14,.3),"#fff1c4",false,3.0))
	for f in _faros: f.hide()
	camioneta.hide()

func _objeto(id:String) -> RigidBody3D:
	for b in o.lista:
		if b.get_meta("id")==id: return b
	return null

## Las herramientas largas se toman con la cabeza hacia abajo y adelante.
func _herramienta(b:RigidBody3D):
	var x := Vector3(0,.8,.6).normalized()
	var z := Vector3(1,0,0)
	b.set_meta("pose",Basis(x,z.cross(x),z))

# --- Estado ---------------------------------------------------------------

func reiniciar():
	frotando = false
	en_contenedor = 0
	balde_agua = false
	humedo = 0
	_seco_avisado = 0.0
	_asustado.clear()
	for id in hecho: hecho[id] = false
	for id in tachos:
		var t:Dictionary = tachos[id]
		t.estado = "lleno"
		_guardar(t.bolsa)
		t.bolsa.global_position = t.pos+Vector3.UP*.3
	_tapa.rotation.x = 0.0
	for a in manchas:
		a.set_meta("p",0.0)
		a.show()
		a.collision_layer = 2
	for id in huecos:
		var h:Dictionary = huecos[id]
		h.filas = 0
		for n in h.nodos: n.queue_free()
		h.nodos.clear()
		h.cartel.show()
	for id in cajas: cajas[id].set_meta("nombre","caja de "+id.trim_prefix("caja_"))
	for p in papeles:
		p.set_meta("p",0.0)
		p.show()
		p.collision_layer = 2
	for id in toalleros:
		toalleros[id].puesto = false
		toalleros[id].vis.hide()
	bano.rollo = false
	bano.jabon = false
	_rollo_puesto.hide()
	_jabon_lleno.hide()
	_espejo_area.set_meta("p",0.0)
	_espejo.material_override.albedo_color = Color("#7d7462",.72)
	_espejo.show()
	medidas.clear()
	anotadas.clear()
	for id in _bocas_vis: _bocas_vis[id].hide()
	if _huellas: _huellas.queue_free()
	_huellas = null
	for f in _faros: f.hide()
	_mostrar()

func _guardar(b:RigidBody3D):
	if o.mano==b: o.soltar(false)
	b.hide()
	b.freeze = true
	b.collision_layer = 0
	b.collision_mask = 0

func _mostrar():
	_agua_balde.visible = balde_agua
	for id in tachos:
		var t:Dictionary = tachos[id]
		t.lleno.visible = t.estado=="lleno"
		t.nueva.visible = t.estado=="nuevo"
	var texto := "Nico:\n"
	for t in TAREAS:
		texto += ("x  " if hecho[t[0]] else "□  ")+_corto(t[0])+"\n"
	_papel_lista.text = texto+"—S."

func _corto(id:String) -> String:
	return {"basura":"Basura","trapear":"Trapear","reponer":"Reponer","playon":"Playón","bano":"Baño","tanques":"Tanques"}[id]

func cuantas() -> int:
	return hecho.values().filter(func(v): return v).size()

func obligatorias() -> bool:
	for t in TAREAS:
		if t[2] and not hecho[t[0]]: return false
	return true

func avance(id:String) -> String:
	match id:
		"basura":
			var nuevas := 0
			for t in tachos.values(): if t.estado=="nuevo": nuevas += 1
			return "bolsas %d/3, nuevas %d/3" % [en_contenedor,nuevas]
		"trapear":
			return "%d/%d manchas" % [manchas.filter(func(a): return a.get_meta("p")>=1.0).size(),manchas.size()]
		"reponer":
			var filas := 0
			for h in huecos.values(): filas += h.filas
			return "%d/9" % filas
		"playon":
			return "papeles %d/%d, toallas %d/2" % [papeles.filter(func(a): return a.get_meta("p")>=1.0).size(),papeles.size(),toalleros.values().filter(func(t): return t.puesto).size()]
		"bano":
			return "papel %s, jabón %s, espejo %s" % ["sí" if bano.rollo else "no","sí" if bano.jabon else "no","sí" if _espejo_area.get_meta("p")>=1.0 else "no"]
		"tanques":
			return "medidos %d/2, anotados %d/2" % [medidas.size(),anotadas.size()]
	return ""

## La lista en papel. Es lo mismo que abre Tab durante las tareas.
func leer():
	var texto := ""
	for t in TAREAS:
		if t[0]=="playon": texto += "Si te da el tiempo:\n"
		texto += ("[ x ]  " if hecho[t[0]] else "[    ]  ")+t[1]
		if not hecho[t[0]]: texto += "   ("+avance(t[0])+")"
		texto += "\n"
	texto += "A las dos cerrá todo y atendé por ventanilla.  —S."
	if not medidas.is_empty():
		var notas:Array[String] = []
		for id in medidas: notas.append(NOMBRE_BOCA[id]+" "+NIVELES[id]+" m")
		texto += "\nAnotado en la mano:  "+"   ·   ".join(notas)
	j.ver("lista","Lista de Sergio   /   "+j.hud.reloj.text,texto)

func completar(id:String):
	if hecho[id]: return
	hecho[id] = true
	hecha.emit(id)
	j.sonido.play_fx("papel",j.nico.cam.global_position)
	j.hud.aviso(LISTO[id],4.0)
	_mostrar()
	# Cada tarea se come unos minutos del reloj.
	if j.historia.etapa=="turno": j.historia.reloj += 60.0
	if j.historia.etapa=="tareas":
		var partes:PackedStringArray = j.hud.reloj.text.split(":")
		if partes.size()==2:
			# Nunca pasa de las 02:04: el cierre de las dos lo marca la historia.
			var minutos := mini(int(partes[0])*60+int(partes[1])+4,124)
			j.hud.reloj.text = "%02d:%02d" % [minutos/60,minutos%60]

## Para el panel y las pruebas: deja hecha una tarea como si se hubiera jugado.
func resolver(id:String):
	match id:
		"basura":
			for t in tachos.values():
				_guardar(t.bolsa)
				t.estado = "nuevo"
			en_contenedor = 3
		"trapear":
			for a in manchas: _limpiar(a)
		"reponer":
			for h in huecos: while huecos[h].filas<3: _reponer(h)
		"playon":
			for p in papeles: _barrer(p)
			for t in toalleros: _toallas(t)
		"bano":
			bano.rollo = true
			bano.jabon = true
			_rollo_puesto.show()
			_jabon_lleno.show()
			_espejo_area.set_meta("p",1.0)
			_espejo.hide()
		"tanques":
			for b in BOCAS:
				medidas[b] = true
				anotadas[b] = true
	_revisar()

# --- Interacción ----------------------------------------------------------

func _id(n) -> String:
	if n==null or not is_instance_valid(n): return ""
	return str(n.get_meta("id",""))

func accion(mano:RigidBody3D, blanco) -> String:
	var id := _id(blanco)
	if mano==null:
		if tachos.has(id):
			match tachos[id].estado:
				"lleno": return "Sacar la bolsa"
				"vacio": return "Poner una bolsa nueva"
			return ""
		match id:
			"lista": return "Leer la lista de Sergio"
			"contenedor": return "Cerrar la tapa" if _tapa.rotation.x>.1 else "Abrir la tapa"
			"planilla":
				for b in medidas: if not anotadas.has(b): return "Anotar en la planilla"
		return ""
	var tengo := _id(mano)
	if tengo.begins_with("bolsa_") and id=="contenedor": return "Tirar la bolsa"
	if tengo=="balde" and id=="pileta" and not balde_agua: return "Llenar el balde"
	if tengo=="trapeador" and id=="balde": return "Mojar el trapeador" if balde_agua else ""
	if tengo.begins_with("caja_") and huecos.has(id) and "hueco_"+tengo.trim_prefix("caja_")==id and huecos[id].filas<3: return "Reponer"
	if mano.has_meta("toallas") and toalleros.has(id) and not toalleros[id].puesto: return "Poner toallas"
	if tengo in ["rollo","rollo_bano"] and id=="portarrollo" and not bano.rollo: return "Poner el rollo"
	if tengo=="jabon_liquido" and id=="jabonera" and not bano.jabon: return "Cargar la jabonera"
	if tengo=="varilla" and BOCAS.has(id): return "Medir el tanque"
	return ""

## Texto del clic sostenido con una herramienta en la mano.
func clic(mano:RigidBody3D) -> String:
	if mano==null: return ""
	match str(mano.get_meta("herramienta","")):
		"trapear":
			if humedo>0: return "Trapear   (mojado)"
			return "Trapear   (seco: mojalo en el balde)" if balde_agua else "Trapear   (seco: llená el balde en la pileta)"
		"barrer": return "Barrer"
		"limpiar": return "Limpiar"
	return ""

func ejecutar(mano:RigidBody3D, blanco):
	var id := _id(blanco)
	if mano==null:
		if tachos.has(id):
			var t:Dictionary = tachos[id]
			if t.estado=="lleno":
				var b:RigidBody3D = t.bolsa
				b.global_position = t.pos+Vector3.UP*.7
				b.show()
				b.freeze = false
				b.collision_layer = o.CAPA
				b.collision_mask = 1|o.CAPA
				o.agarrar(b)
				t.estado = "vacio"
				j.sonido.play_fx("bolsa",t.pos+Vector3.UP*.5)
			elif t.estado=="vacio":
				t.estado = "nuevo"
				j.sonido.play_fx("bolsa",t.pos+Vector3.UP*.5)
				_revisar()
			_mostrar()
			return
		match id:
			"lista": leer()
			"contenedor": _abrir(_tapa.rotation.x<.1)
			"planilla": _anotar()
		return
	var tengo := _id(mano)
	if tengo.begins_with("bolsa_") and id=="contenedor":
		_abrir(true)
		_tirar_bolsa(mano)
	elif tengo=="balde" and id=="pileta":
		balde_agua = true
		j.sonido.play_fx("enjuagar",j.mate.PILETA)
		j.mate._correr_agua(1.4)
		_mostrar()
	elif tengo=="trapeador" and id=="balde":
		humedo = 3
		_seco_avisado = 0.0
		j.sonido.play_fx("enjuagar",blanco.global_position)
		o.sacudir(.4)
	elif tengo.begins_with("caja_") and huecos.has(id):
		_reponer(id)
		if huecos[id].filas>=3: mano.set_meta("nombre","caja vacía")
	elif mano.has_meta("toallas") and toalleros.has(id):
		_toallas(id)
		_gastar(mano)
	elif tengo in ["rollo","rollo_bano"] and id=="portarrollo":
		bano.rollo = true
		_rollo_puesto.show()
		_gastar(mano)
		j.sonido.play_fx("papel",_rollo_puesto.global_position)
		_revisar()
	elif tengo=="jabon_liquido" and id=="jabonera":
		bano.jabon = true
		_jabon_lleno.show()
		j.sonido.play_fx("vaciar",blanco.global_position)
		_revisar()
	elif tengo=="varilla" and BOCAS.has(id):
		_medir(id)

func _gastar(b:RigidBody3D):
	if o.mano==b: o.soltar(false)
	b.hide()
	b.freeze = true
	b.collision_layer = 0
	b.collision_mask = 0

func _abrir(abrir:bool):
	var t := create_tween()
	t.tween_property(_tapa,"rotation:x",1.9 if abrir else 0.0,.35).set_trans(Tween.TRANS_QUAD)
	if not abrir: j.sonido.play_fx("tapa",CONTENEDOR+Vector3.UP)

func _tirar_bolsa(b:RigidBody3D):
	_guardar(b)
	b.set_meta("tirada",true)
	en_contenedor += 1
	j.sonido.play_fx("bolsa",CONTENEDOR+Vector3.UP)
	j.sonido.golpe("plastico",CONTENEDOR+Vector3.UP*.8,5.0)
	if en_contenedor==1: _susto("basura")
	_revisar()

func _reponer(id:String):
	var h:Dictionary = huecos[id]
	var d:Dictionary = HUECOS[id]
	var i:int = h.filas
	var x:float = d.x[i]
	var color:String = d.colores[i]
	var nodo := Node3D.new()
	add_child(nodo)
	if id=="hueco_gaseosas":
		g.cyl(nodo,Vector3(x,d.y+.149,d.z),.051,.266,color,8)
		g.cyl(nodo,Vector3(x,d.y+.155,d.z),.0525,.111,"#ead293",8)
		g.cyl(nodo,Vector3(x,d.y+.313,d.z),.023,.063,color,6)
	else:
		var cara := -1.0 if id=="hueco_alfajores" else 1.0
		g.box(nodo,Vector3(x,d.y+.152,d.z),Vector3(.201,.24,.113),color)
		g.box(nodo,Vector3(x,d.y+.2,d.z+cara*.062),Vector3(.184,.058,.01),"#fae3af")
	h.nodos.append(nodo)
	h.filas += 1
	j.sonido.play_fx("estante",h.area.global_position)
	if h.filas>=3: h.cartel.hide()
	var completos := huecos.values().filter(func(x): return x.filas>=3).size()
	if completos==2 and h.filas>=3: _susto("reponer")
	_revisar()

func _toallas(id:String):
	toalleros[id].puesto = true
	toalleros[id].vis.show()
	j.sonido.play_fx("papel",toalleros[id].vis.global_position)
	_revisar()

func _medir(id:String):
	var v:RigidBody3D = o.mano
	o.soltar(false)
	v.hide()
	v.freeze = true
	var vara:MeshInstance3D = _bocas_vis[id]
	vara.show()
	vara.position.y = .9
	j.sonido.play_fx("varilla",BOCAS[id])
	var t := create_tween()
	t.tween_property(vara,"position:y",.1,.7).set_trans(Tween.TRANS_SINE)
	t.tween_interval(.4)
	t.tween_property(vara,"position:y",.9,.6).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func():
		vara.hide()
		v.show()
		v.freeze = false
		v.global_position = j.nico.cam.global_position-j.nico.cam.global_basis.z*.8
		o.agarrar(v)
		var primera := medidas.is_empty()
		medidas[id] = true
		j.hud.aviso("La varilla salió mojada hasta "+NIVELES[id]+" m. Tanque de "+NOMBRE_BOCA[id]+".",4.5)
		if primera: _susto("tanques"))
	if j.prueba or j.ui.instantaneo: t.custom_step(3.0)

func _anotar():
	for b in BOCAS:
		if medidas.has(b) and not anotadas.has(b):
			var opciones := ["1,83 m","1,38 m","0,92 m"]
			j.historia.hablar("planilla/"+b,"Planilla de tanques  /  "+NOMBRE_BOCA[b].capitalize(),"¿Cuánto marcaba la varilla en el tanque de "+NOMBRE_BOCA[b]+"?",opciones)
			return

## Respuestas de diálogos propios. Devuelve true si eran de la lista.
func responder(turno:String, i:int) -> bool:
	if not turno.begins_with("planilla/"): return false
	var b := turno.trim_prefix("planilla/")
	var opciones := ["1,83","1,38","0,92"]
	if opciones[i]!=NIVELES[b]:
		j.hud.aviso("Taché el número. No era eso. Lo tenía anotado en la mano. [Tab]",4.0)
		return true
	anotadas[b] = true
	j.sonido.play_fx("papel",PLANILLA)
	_revisar()
	if anotadas.size()<medidas.size(): _anotar()
	return true

# --- Herramientas ---------------------------------------------------------

func _physics_process(dt:float):
	avance_frote = -1.0
	if frotando and o.mano and not j.pausa and j.ui.modo=="" and j.lectura=="":
		frotar(j.blanco,dt)
	# Papeles que el viento arrastra despacio por el playón.
	var t := Time.get_ticks_msec()/1000.0
	for p in papeles:
		if not p.visible: continue
		var f:float = p.get_meta("fase")
		var origen:Vector3 = p.get_meta("origen")
		p.global_position = origen+Vector3(sin(t*.23+f)*.45,0,cos(t*.17+f*1.7)*.3)
		p.rotation.y = sin(t*.4+f)*.6
	# Las bolsas tiradas a mano también cuentan si caen sobre el contenedor.
	for b in bolsas:
		if not b.visible or b==o.mano or b.get_meta("tirada",false): continue
		var r:Vector3 = b.global_position-CONTENEDOR
		if absf(r.x)<.9 and absf(r.z)<.58 and r.y>.9 and r.y<1.6:
			_abrir(true)
			_tirar_bolsa(b)

## Clic sostenido sobre lo que se mira. Devuelve true si hubo avance.
func frotar(blanco, dt:float) -> bool:
	if not o.mano or blanco==null or not is_instance_valid(blanco): return false
	var tipo := str(o.mano.get_meta("herramienta",""))
	var id := _id(blanco)
	var dura := 0.0
	var fx := ""
	match tipo+">"+id:
		"trapear>mancha":
			if humedo<=0:
				if Time.get_ticks_msec()/1000.0>_seco_avisado:
					_seco_avisado = Time.get_ticks_msec()/1000.0+3.0
					j.hud.aviso("El trapeador estaba seco. Tenía que mojarlo en el balde." if balde_agua else "Primero tenía que llenar el balde en la pileta de atrás del mostrador.",3.5)
				return false
			dura = 1.6
			fx = "trapear"
		"barrer>papel_suelo":
			dura = .9
			fx = "barrer"
		"limpiar>espejo":
			dura = 3.0
			fx = "frotar"
		_: return false
	var p:float = minf(1.0,float(blanco.get_meta("p",0.0))+dt/dura)
	blanco.set_meta("p",p)
	avance_frote = p
	o.sacudir(.12)
	_ruido -= dt
	if _ruido<=0.0:
		_ruido = .5
		j.sonido.play_fx(fx,blanco.global_position)
	match id:
		"mancha":
			blanco.get_meta("vis").material_override.albedo_color.a = 1.0-p
			if p>=1.0: _limpiar(blanco)
		"papel_suelo":
			if p>=1.0: _barrer(blanco)
		"espejo":
			var c:Color = _espejo.material_override.albedo_color
			c.a = .72*(1.0-p)
			_espejo.material_override.albedo_color = c
			if p>=1.0:
				_espejo.hide()
				_susto("bano")
				_revisar()
	return true

func _limpiar(a:Area3D):
	if not a.visible: return
	a.set_meta("p",1.0)
	a.get_meta("vis").material_override.albedo_color.a = 0.0
	a.hide()
	a.collision_layer = 0
	humedo -= 1
	var limpias := manchas.filter(func(m): return m.get_meta("p")>=1.0).size()
	if limpias==3: _susto("trapear")
	_revisar()

func _barrer(a:Area3D):
	if not a.visible: return
	a.set_meta("p",1.0)
	a.hide()
	a.collision_layer = 0
	if papeles.filter(func(p): return p.get_meta("p")>=1.0).size()==3: _susto("playon")
	_revisar()

func _revisar():
	_mostrar()
	if not hecho.basura and en_contenedor>=3 and tachos.values().all(func(t): return t.estado=="nuevo"): completar("basura")
	if not hecho.trapear and manchas.all(func(a): return a.get_meta("p")>=1.0): completar("trapear")
	if not hecho.reponer and huecos.values().all(func(h): return h.filas>=3): completar("reponer")
	if not hecho.playon and papeles.all(func(a): return a.get_meta("p")>=1.0) and toalleros.values().all(func(t): return t.puesto): completar("playon")
	if not hecho.bano and bano.rollo and bano.jabon and _espejo_area.get_meta("p")>=1.0: completar("bano")
	if not hecho.tanques and anotadas.size()>=2: completar("tanques")

# --- Sobresaltos y pistas -------------------------------------------------

## Un sobresalto chico por tarea, elegido al azar entre dos al empezar la partida.
func _susto(id:String):
	if _asustado.has(id): return
	_asustado[id] = true
	var s = j.sonido
	var aviso := ""
	match id+str(sustos[id]):
		"basura0":
			s.play_fx("gato",CONTENEDOR+Vector3.UP)
			aviso = "Un gato. Casi me muero del susto."
		"basura1":
			_abrir(false)
			aviso = "El viento me cerró la tapa en la cara."
		"trapear0":
			_parpadeo(j.edificio.luces_shop,1.1)
			s.play_fx("clic",Vector3(0,3,0))
		"trapear1":
			s.play_fx("bocina",Vector3(-30,1.5,-22))
		"reponer0":
			s.golpe("carton",Vector3(6.8,1.4,4.5),7.0)
		"reponer1":
			s.golpe("lata",Vector3(3.3,.5,1.3),5.0)
		"playon0":
			s.play_fx("rafaga",j.nico.position+Vector3.UP)
			for p in papeles.slice(0,2):
				p.set_meta("p",0.0)
				p.show()
				p.collision_layer = 2
			aviso = "Una ráfaga me trajo dos papeles de vuelta."
		"playon1":
			if camioneta.visible:
				_faros_camioneta()
			else:
				s.play_fx("perro",Vector3(-20,1,-35))
		"bano0":
			s.play_fx("rafaga",Vector3(11.13,2.23,-3.75))
			aviso = "Algo silbó por la rejilla. El viento, nada más."
		"bano1":
			if j.edificio.puertas.has("bano") and j.edificio.puertas.bano.abierta:
				var fx:String = j.edificio.mover("bano",j.nico.position)
				if fx!="" and fx.length()<=10: s.play_fx(fx,j.edificio.puertas.bano.area.global_position)
			else:
				s.play_fx("rafaga",Vector3(11.13,2.23,-3.75))
		"tanques0":
			s.play_fx("perro",Vector3(-20,1,-35))
		"tanques1":
			s.play_fx("portazo",camioneta.global_position if camioneta.visible else Vector3(-30,1,-22))
	if aviso!="":
		get_tree().create_timer(1.3).timeout.connect(func(): j.hud.aviso(aviso,3.2))

func _parpadeo(luces:Array, segundos:float):
	var energias := luces.map(func(l): return l.light_energy)
	var t := create_tween()
	for k in 5:
		t.tween_callback(func(): for l in luces: l.light_energy = .05)
		t.tween_interval(segundos/10.0*(1.0+.6*(k%2)))
		t.tween_callback(func(): for i in luces.size(): luces[i].light_energy = energias[i])
		t.tween_interval(segundos/12.0)

func _faros_camioneta():
	var t := create_tween()
	for k in 2:
		t.tween_callback(func(): for f in _faros: f.show())
		t.tween_interval(.35)
		t.tween_callback(func(): for f in _faros: f.hide())
		t.tween_interval(.3)

## Lo que cambió cuando el reloj salta a las 03:12. Nada se anuncia: está para quien lo mire.
func de_madrugada():
	camioneta.show()
	# Huellas de barro desde el playón hasta la puerta del baño lateral.
	_huellas = Node3D.new()
	add_child(_huellas)
	var camino := [Vector3(5.6,0,-6.9),Vector3(7.3,0,-3.6),Vector3(8.3,0,-1.7),Vector3(9.1,0,-.45),Vector3(10.0,0,-.55)]
	var lado := 1.0
	for i in camino.size()-1:
		var a:Vector3 = camino[i]
		var b:Vector3 = camino[i+1]
		var dir := (b-a).normalized()
		var normal := Vector3(-dir.z,0,dir.x)
		var pasos := int(a.distance_to(b)/.36)
		for k in pasos:
			var p := a+dir*(k*.36)+normal*.08*lado+Vector3.UP*.006
			var h:MeshInstance3D = g.box(_huellas,p,Vector3(.1,.003,.24),"#3a2c1d")
			h.rotation.y = atan2(dir.x,dir.z)
			h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			lado = -lado
	# Alguien usó el baño: el espejo se volvió a empañar.
	_espejo.show()
	_espejo.material_override.albedo_color = Color("#c3cdca",.5)
	_espejo_area.set_meta("prompt","Espejo empañado")
