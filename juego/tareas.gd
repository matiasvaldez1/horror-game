extends Node3D
const Copy = preload("res://copy.gd")
signal hecha(id:String)
## Lista del turno que dejó Sergio: basura, piso, reposición, playón, baño y tanques.
## Igual que el mate: accion() arma el texto de [E], ejecutar() lo hace y clic() es el clic sostenido de las herramientas.
## instruccion() e indicio() arman la ayuda de pantalla cuando [E] no hace nada.
## Cada tarea deja una pista que se puede pasar por alto y un sobresalto elegido al azar entre dos.
## estado() y restaurar() guardan y reconstruyen la lista sin sustos, avisos ni minutos de más.

const CONTENEDOR = Vector3(10.9,0,7.3)
const LISTA = Vector3(-1.0,1.016,1.86)
const PLANILLA = Vector3(5.09,1.5,3.75)
const TACHO_BANO = Vector3(11.6,0,-1.38)
const TACHO_PLAYON = Vector3(-1.9,0,-8.55)
const CAMIONETA = Vector3(-26,0,-17.9)
const BOCAS := {"boca_super":Vector3(6.3,0,-6.45),"boca_gasoil":Vector3(7.25,0,-6.45)}
const NIVELES := {"boca_super":"1,38","boca_gasoil":"0,92"}
var NOMBRE_BOCA := {"boca_super":Copy.t("tareas.tanque.super"),"boca_gasoil":"gasoil"}
const MANCHAS := [Vector3(-.35,0,-3.35),Vector3(.3,0,-2.75),Vector3(-.15,0,-2.15),Vector3(-2.85,0,1.5),Vector3(-2.6,0,-.45),Vector3(3.0,0,-1.55)]
## Etiqueta impresa en cada caja del depósito (marcas.gd).
const CAJA_MARCA := {"alfajores":"caja_jorgelin","galletitas":"caja_criolladas","gaseosas":"caja_cola"}
## Dos estantes enteros de la góndola (quince lugares, las marcas de interior.gd GONDOLAS)
## y tres botellas en la heladera. La caja del depósito trae lo que va en cada uno.
const HUECOS := {
	"hueco_alfajores":{"estante":true,"gondola":"0.392/-1","fila":1,"y":.496,"z":-.016,"cara":-1.0,"area":Vector3(-3.045,.66,-.1),"marca":"jorgelin"},
	"hueco_galletitas":{"estante":true,"gondola":"-1.401/1","fila":2,"y":.838,"z":-.993,"cara":1.0,"area":Vector3(-3.045,1.0,-.91),"marca":"criolladas"},
	"hueco_gaseosas":{"x":[-2.894,-2.774,-2.654],"y":.65,"z":-2.921,"area":Vector3(-2.774,.8,-2.7),"marca":"cola_coca"},
}
var TAREAS := [
	["basura",Copy.t("lista.basura"),true],
	["trapear",Copy.t("lista.trapear"),true],
	["reponer",Copy.t("lista.reponer"),true],
	["playon",Copy.t("lista.playon"),false],
	["bano",Copy.t("lista.bano"),false],
	["tanques",Copy.t("lista.tanques"),false],
]
var LISTO := {
	"basura":Copy.t("tareas.listo.basura"),
	"trapear":Copy.t("tareas.listo.trapear"),
	"reponer":Copy.t("tareas.listo.reponer"),
	"playon":Copy.t("tareas.listo.playon"),
	"bano":Copy.t("tareas.listo.bano"),
	"tanques":Copy.t("tareas.listo.tanques"),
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
## Reponer con E sostenida: hueco en curso y tiempo hasta el próximo producto.
const REPONER_CADA := .35
var _reponiendo := ""
var _intervalo := 0.0
var _tapa_abierta := false
var _tapa_anim:Tween
var _medicion:Tween
## Cada reinicio invalida los avisos de sustos que todavía estaban por salir.
var _revision := 0
## Mientras restaura no hay sustos, avisos, sonidos ni minutos de más.
var _silencioso := false
## Insumos que se usaron y desaparecieron (toallas, rollo).
var _gastados:Array[String] = []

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
var _portarrollo:Area3D
var _jabonera:Area3D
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
## Pisadas y barro de las 03:12 pintados en el piso (g.ensuciar). Las manos del vidrio van en _huellas.
var _rastro:Array = []
## Lo de las 03:12 que es caro de armar se prepara al cargar: pintar el vaho y las manos con set_pixel
## lleva unos 50 ms y el primer cuadro con el material de doble cara compilaba su sombreador (~110 ms).
var _vaho:ImageTexture
var _calentador:MeshInstance3D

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
	_calentar()
	if j.historia.has_signal("cambio_etapa"):
		j.historia.cambio_etapa.connect(func(e): if e=="tareas": camioneta.show())
	reiniciar()

# --- Armado ---------------------------------------------------------------

## Deja listo lo que usa de_madrugada(): las texturas y un plano invisible con el mismo material que
## las manos del vidrio, en el mismo lugar. Mientras viva, el sombreador queda compilado y no se pierde.
func _calentar():
	_vaho = _textura_vaho()
	for k in 3: g._textura_mancha("mano" if k<2 else "barro",k)
	_calentador = g.mancha(self,Vector3(2.66,1.5,-4.026),Vector2(.05,.05),"#c7ae86","mano",0)
	_calentador.rotation = Vector3(PI/2,0,0)
	_calentador.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
	_calentador.material_override.albedo_color.a = 0.0

func _lista():
	g.box(self,LISTA,Vector3(.21,.003,.29),"#f1ead4")
	g.box(self,LISTA+Vector3(0,.002,-.13),Vector3(.08,.002,.03),"#c9c27a")
	_papel_lista = g.label(self,"",LISTA+Vector3(0,.004,0),.19,"#2a2620")
	_papel_lista.rotation = Vector3(-PI/2,PI,0)
	_papel_lista.font_size = 10
	g.action(self,LISTA+Vector3.UP*.03,Vector3(.3,.08,.36),"lista",Copy.t("tareas.prompt.lista_sergio"))
	# Tablita de fibrofácil con la planilla impresa y el broche.
	g.box(self,PLANILLA,Vector3(.02,.32,.23),"#7a5a3a")
	g.letrero(self,"planilla_tanques",PLANILLA+Vector3(.0115,-.01,0),PI/2)
	g.box(self,PLANILLA+Vector3(.014,.15,0),Vector3(.012,.04,.08),"#6b6b66")
	g.action(self,PLANILLA+Vector3(.05,0,0),Vector3(.1,.36,.3),"planilla",Copy.t("tareas.prompt.planilla_tanques"))

func _tacho(id:String,pos:Vector3,propio:bool):
	if propio:
		# Sin cuerpo, una bolsa que se suelta arriba caía adentro del tacho y no se podía volver a agarrar.
		# Va en la capa de los objetos: los frena a ellos y no a Nico. La mira lo toma como el tacho.
		var cuerpo := StaticBody3D.new()
		add_child(cuerpo)
		cuerpo.position = pos+Vector3.UP*.23
		cuerpo.collision_layer = o.CAPA
		cuerpo.collision_mask = 0
		cuerpo.set_meta("id",id)
		cuerpo.set_meta("prompt",Copy.t("tareas.prompt.tacho_basura"))
		g.shape(cuerpo,Vector3(.34,.46,.34))
		g.cyl(self,pos+Vector3.UP*.23,.17,.46,"#3d4a3f",10)
		g.cyl(self,pos+Vector3.UP*.455,.15,.01,"#151715",10)
		g.action(self,pos+Vector3.UP*.5,Vector3(.36,.14,.36),id,Copy.t("tareas.prompt.tacho_basura"))
	var lleno:MeshInstance3D = g.cyl(self,pos+Vector3.UP*.49,.16,.08,"#18191b",10)
	var nueva:MeshInstance3D = g.cyl(self,pos+Vector3.UP*.462,.172,.02,"#2c2f33",10)
	# La bolsa llena asoma sobre el tacho: lo que cae encima se apoya en la bolsa y no queda escondido adentro.
	var bulto := StaticBody3D.new()
	add_child(bulto)
	bulto.position = pos+Vector3.UP*.49
	bulto.collision_layer = o.CAPA
	bulto.collision_mask = 0
	g.shape(bulto,Vector3(.3,.08,.3))
	var b:RigidBody3D = o.nuevo("bolsa_"+id,Copy.t("objeto.bolsa_basura"),pos+Vector3.UP*.3,"bolsa",Vector3(.28,.36,.24),"#18191b",1.4,"plastico")
	# La bolsa no vuelve con el resto de los objetos: la maneja esta lista.
	o.lista.erase(b)
	o._inicio.erase(b)
	bolsas.append(b)
	tachos[id] = {"pos":pos,"estado":"lleno","lleno":lleno,"nueva":nueva,"bolsa":b,"bulto":bulto}

func _basura():
	_tacho("tacho",j.mate.TACHO,false)
	_tacho("tacho_bano",TACHO_BANO,true)
	_tacho("tacho_playon",TACHO_PLAYON,true)
	# Contenedor verde atrás del depósito, con un foco que apenas alcanza.
	var c := CONTENEDOR
	g.box(self,c+Vector3(0,.58,0),Vector3(1.7,1.04,1.05),"#2f5a3a",true)
	g.box(self,c+Vector3(0,.09,0),Vector3(1.74,.12,1.09),"#203826")
	g.letrero(self,"contenedor",c+Vector3(0,.64,-.529),PI)
	for x in [-.7,.7]:
		for z in [-.4,.4]: g.cyl(self,c+Vector3(x,.06,z),.06,.05,"#151515",8)
	_tapa = Node3D.new()
	add_child(_tapa)
	_tapa.position = c+Vector3(0,1.11,.52)
	g.box(_tapa,Vector3(0,.02,-.52),Vector3(1.74,.04,1.07),"#264b31")
	# La tapa frena lo que se le revolea encima y gira con ella. Solo a los objetos: abierta no empuja a Nico.
	var cierre := StaticBody3D.new()
	_tapa.add_child(cierre)
	cierre.position = Vector3(0,.02,-.52)
	cierre.collision_layer = o.CAPA
	cierre.collision_mask = 0
	g.shape(cierre,Vector3(1.74,.04,1.07))
	g.action(self,c+Vector3(0,1.22,0),Vector3(1.7,.3,1.05),"contenedor",Copy.t("tareas.prompt.contenedor"))
	g.box(self,c+Vector3(1.4,1.4,.7),Vector3(.09,2.8,.09),"#424849",true)
	g.box(self,c+Vector3(1.2,2.72,.7),Vector3(.4,.06,.06),"#424849")
	g.box(self,c+Vector3(1.03,2.66,.7),Vector3(.12,.07,.12),"#ffd29a",false,1.2)
	_foco_contenedor = g.light(self,c+Vector3(1.03,2.55,.7),"#ffb873",.55,4.6)

func _piso():
	for i in MANCHAS.size():
		var p:Vector3 = MANCHAS[i]
		var radio := .22+.08*((i*37)%5)/4.0
		var m = g.ensuciar(p,Vector2(radio*2.3,radio*2.3*(.7+.2*(i%2))),"#4a3a26" if i<3 else "#3b2a1c","barro",i,i*1.3,self)
		var a:Area3D = g.action(self,p+Vector3.UP*.03,Vector3(.6,.06,.5),"mancha",Copy.t("tareas.prompt.mancha_barro") if i<3 else Copy.t("tareas.prompt.mancha"))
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
		var a:Area3D = g.action(self,h.area,Vector3(3.4,.3,.1) if h.get("estante",false) else Vector3(.42,.34,.08),id,Copy.t("tareas.prompt.estante_vacio") if h.get("estante",false) else Copy.t("tareas.prompt.hueco_vacio"))
		var cartel:Label3D = g.label(self,Copy.t("cartel.falta"),h.area+Vector3(0,-.14 if id!="hueco_gaseosas" else -.17,.06 if id!="hueco_alfajores" else -.06),.18,"#b3241c",0.0 if id!="hueco_alfajores" else PI,g.mano)
		huecos[id] = {"filas":0,"nodos":[],"area":a,"cartel":cartel}
	var i := 0
	for nombre in ["alfajores","galletitas","gaseosas"]:
		var b:RigidBody3D = o.nuevo("caja_"+nombre,Copy.t("objeto.caja",{"cosa":nombre}),Vector3(6.6+i*.5,0,3.92),"caja",Vector3(.34,.2,.26),"#b48c5b",2.2,"carton")
		# Cartón impreso con la marca de lo que trae, de los dos lados largos.
		for lado in [1,-1]:
			g.etiqueta(b,Vector3(0,0,lado*.1315),Vector2(.32,.13),CAJA_MARCA[nombre],0.0 if lado>0 else PI)
		cajas["caja_"+nombre] = b
		i += 1

func _playon():
	for k in 6:
		var p := Vector3(-5.5+k*2.2+azar.randf_range(-.5,.5),0,-5.6-azar.randf_range(0,2.2)-(1.6 if k in [1,4] else 0.0))
		var a:Area3D = g.action(self,p+Vector3.UP*.06,Vector3(.4,.14,.4),"papel_suelo",Copy.t("tareas.prompt.papel"))
		var hoja:MeshInstance3D = g.box(a,Vector3(0,-.0575,0),Vector3(.13,.002,.1),["#ece6d2","#d8c9a3","#e8e0c8"][k%3])
		hoja.rotation.y = azar.randf()*TAU
		a.set_meta("p",0.0)
		# El viento mueve el área entera: el origen es el del área, no el del piso.
		a.set_meta("origen",a.position)
		a.set_meta("fase",azar.randf()*TAU)
		papeles.append(a)
	for n in [1,2]:
		var x := -3.0 if n==1 else 3.0
		var pos := Vector3(x+.47,1.25,-10)
		g.box(self,pos,Vector3(.07,.32,.26),"#5d6a6c")
		var rollo:MeshInstance3D = g.box(self,pos+Vector3(.045,-.12,0),Vector3(.02,.12,.2),"#f2eee2")
		var area:Area3D = g.action(self,pos+Vector3(.03,0,0),Vector3(.12,.38,.32),"toallero"+str(n),Copy.t("tareas.prompt.toallero_vacio"))
		toalleros["toallero"+str(n)] = {"puesto":false,"vis":rollo,"area":area}
	for k in 2:
		var t:RigidBody3D = o.nuevo("toallas"+str(k),Copy.t("objeto.rollo_toallas"),Vector3(7.2+k*.2,0,1.12),"rollo",Vector3(.07,.2,.07),"#f4f0e4",.3,"carton")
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
	_espejo_area = g.action(self,Vector3(9.55,1.56,-1.22),Vector3(.66,.6,.06),"espejo",Copy.t("tareas.prompt.espejo_sucio"))
	_espejo_area.set_meta("p",0.0)
	_portarrollo = g.action(self,Vector3(10.31,1.2,-3.76),Vector3(.24,.24,.16),"portarrollo",Copy.t("tareas.prompt.portarrollos_vacio"))
	_rollo_puesto = g.cyl(self,Vector3(10.31,1.13,-3.74),.055,.11,"#efece2",8)
	_rollo_puesto.rotation.z = PI/2
	g.box(self,Vector3(10.05,1.3,-1.06),Vector3(.12,.2,.08),"#d7dad3")
	_jabon_lleno = g.box(self,Vector3(10.05,1.27,-1.1),Vector3(.08,.1,.005),"#e7a7bd")
	_jabonera = g.action(self,Vector3(10.05,1.3,-1.12),Vector3(.18,.26,.1),"jabonera",Copy.t("tareas.prompt.jabonera_vacia"))
	o.nuevo("jabon_liquido",Copy.t("objeto.jabon_liquido"),Vector3(6.95,0,1.12),"botella",Vector3(.045,.26,.045),"#e7a7bd",.6,"plastico")
	var r:RigidBody3D = o.nuevo("rejilla","rejilla",Vector3(9.94,1.12,-3.59),"caja",Vector3(.2,.012,.16),"#d8c35a",.05,"carton")
	r.set_meta("herramienta","limpiar")

func _tanques():
	for id in BOCAS:
		var p:Vector3 = BOCAS[id]
		g.cyl(self,p+Vector3.UP*.002,.27,.006,"#2f3335",12)
		g.cyl(self,p+Vector3.UP*.006,.2,.004,"#1b8a3a" if id=="boca_super" else "#d6a52a",12)
		# Esténcil en el piso con la flecha hacia la boca, gastado por las ruedas.
		g.letrero(self,id,p+Vector3(0,.004,.43),0.0,-PI/2)
		var a:Area3D = g.action(self,p+Vector3.UP*.06,Vector3(.5,.1,.5),id,Copy.t("tareas.prompt.boca_tanque",{"tanque":NOMBRE_BOCA[id]}))
		var vara:MeshInstance3D = g.cyl(self,p+Vector3.UP*.55,.009,1.1,"#9b6b3b",6)
		vara.hide()
		_bocas_vis[id] = vara
		a.set_meta("x",0)
	var v:RigidBody3D = o.nuevo("varilla",Copy.t("objeto.varilla_medicion"),Vector3(6.8,.02,-5.75),"varilla",Vector3(.02,1.6,.02),"#9b6b3b",.7,"madera")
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

## Las herramientas largas se toman con la cabeza hacia abajo y adelante, y el mango
## sube hacia la derecha para no cruzar la mira (objetos.gd además las corre a un costado).
func _herramienta(b:RigidBody3D):
	var x := Vector3(.3,.75,.55).normalized()
	var z := Vector3(x.z,0,-x.x).normalized()
	b.set_meta("pose",Basis(x,z.cross(x),z))

# --- Estado ---------------------------------------------------------------

func reiniciar():
	_revision += 1
	_reponiendo = ""
	if _tapa_anim: _tapa_anim.kill()
	if _medicion: _medicion.kill()
	_medicion = null
	_tapa_abierta = false
	frotando = false
	avance_frote = -1.0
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
		t.bolsa.set_meta("tirada",false)
		t.bolsa.global_position = t.pos+Vector3.UP*.3
	_tapa.rotation.x = 0.0
	for a in manchas:
		a.set_meta("p",0.0)
		a.get_meta("vis").fuerza = 1.0
		a.show()
		a.collision_layer = 2
	for id in huecos:
		var h:Dictionary = huecos[id]
		h.filas = 0
		for n in h.nodos: n.queue_free()
		h.nodos.clear()
		h.cartel.show()
		h.area.collision_layer = 2
	for id in cajas: _rotular(cajas[id],Copy.t("objeto.caja",{"cosa":str(id).trim_prefix("caja_")}))
	for p in papeles:
		p.set_meta("p",0.0)
		p.show()
		p.collision_layer = 2
	for id in toalleros: toalleros[id].puesto = false
	bano.rollo = false
	bano.jabon = false
	_espejo_area.set_meta("p",0.0)
	_espejo_area.set_meta("prompt",Copy.t("tareas.prompt.espejo_sucio"))
	_espejo_area.collision_layer = 2
	_espejo.material_override.albedo_color = Color("#7d7462",.72)
	_espejo.material_override.albedo_texture = null
	_espejo.show()
	medidas.clear()
	anotadas.clear()
	for id in _bocas_vis: _bocas_vis[id].hide()
	# Los insumos gastados y la varilla que estaba midiendo vuelven a su lugar.
	for id in _gastados:
		var b := _objeto(id)
		_sacar(b)
		if b: o.reponer(b)
	_gastados.clear()
	var varilla := _objeto("varilla")
	if varilla and not varilla.visible:
		_sacar(varilla)
		o.reponer(varilla)
	if _huellas: _huellas.queue_free()
	_huellas = null
	for m in _rastro: g.limpiar(m)
	_rastro.clear()
	for f in _faros: f.hide()
	_mostrar()

func _guardar(b:RigidBody3D):
	if o.mano==b: o.soltar(false)
	o.despertar(b.global_position,.6)
	b.hide()
	b.freeze = true
	b.collision_layer = 0
	b.collision_mask = 0

## Lo contrario de _guardar: el cuerpo vuelve a verse y a chocar.
func _sacar(b:RigidBody3D):
	if b==null: return
	b.show()
	b.freeze = false
	b.collision_layer = o.CAPA
	b.collision_mask = 1|o.CAPA
	b.linear_velocity = Vector3.ZERO
	b.angular_velocity = Vector3.ZERO
	b.sleeping = false

func _rotular(caja:RigidBody3D, nombre:String):
	caja.set_meta("nombre",nombre)
	caja.set_meta("prompt",Copy.t("objeto.agarrar",{"cosa":nombre}))

func _mostrar():
	_agua_balde.visible = balde_agua
	_rollo_puesto.visible = bano.rollo
	_jabon_lleno.visible = bano.jabon
	# Lo que ya está hecho no ofrece nada: el área se apaga para que la mira no la tome.
	_portarrollo.collision_layer = 0 if bano.rollo else 2
	_jabonera.collision_layer = 0 if bano.jabon else 2
	for r in toalleros.values():
		r.vis.visible = r.puesto
		r.area.collision_layer = 0 if r.puesto else 2
	for id in tachos:
		var t:Dictionary = tachos[id]
		t.lleno.visible = t.estado=="lleno"
		# Llena asoma la bolsa; nueva, el borde doblado sobre el tacho.
		t.bulto.collision_layer = 0 if t.estado=="vacio" else o.CAPA
		t.bulto.position = t.pos+Vector3.UP*(.49 if t.estado=="lleno" else .432)
		t.nueva.visible = t.estado=="nuevo"
	var texto := Copy.t("lista.papel.nico")+"\n"
	for t in TAREAS:
		texto += ("x  " if hecho[t[0]] else "□  ")+_corto(t[0])+"\n"
	_papel_lista.text = texto+Copy.t("lista.papel.firma")
	g.ancho(_papel_lista,.095)

func _corto(id:String) -> String:
	return {"basura":Copy.t("lista.corto.basura"),"trapear":Copy.t("lista.corto.trapear"),"reponer":Copy.t("tareas.prompt.reponer"),"playon":Copy.t("lista.corto.playon"),"bano":Copy.t("lista.corto.bano"),"tanques":Copy.t("lista.corto.tanques")}[id]

func cuantas() -> int:
	return hecho.values().filter(func(v): return v).size()

func obligatorias() -> bool:
	for t in TAREAS:
		if t[2] and not hecho[t[0]]: return false
	return true

func _sucias() -> int:
	return manchas.filter(func(a): return a.get_meta("p")<1.0).size()

func _sueltos() -> int:
	return papeles.filter(func(a): return a.get_meta("p")<1.0).size()

func avance(id:String) -> String:
	match id:
		"basura":
			var nuevas := 0
			for t in tachos.values(): if t.estado=="nuevo": nuevas += 1
			return Copy.t("lista.avance.basura",{"bolsas":en_contenedor,"nuevas":nuevas})
		"trapear":
			return Copy.t("lista.avance.trapear",{"limpias":manchas.size()-_sucias(),"total":manchas.size()})
		"reponer":
			var filas := 0
			var total := 0
			for h in huecos:
				filas += huecos[h].filas
				total += cupos(h)
			return "%d/%d" % [filas,total]
		"playon":
			return Copy.t("lista.avance.playon",{"barridos":papeles.size()-_sueltos(),"total":papeles.size(),"toallas":toalleros.values().filter(func(t): return t.puesto).size()})
		"bano":
			var si := Copy.t("lista.avance.si")
			var no := Copy.t("lista.avance.no")
			return Copy.t("lista.avance.bano",{"papel":si if bano.rollo else no,"jabon":si if bano.jabon else no,"espejo":si if _espejo_area.get_meta("p")>=1.0 else no})
		"tanques":
			return Copy.t("lista.avance.tanques",{"medidos":medidas.size(),"anotados":anotadas.size()})
	return ""

## La lista en papel. Es lo mismo que abre Tab durante las tareas.
func leer():
	var texto := ""
	for t in TAREAS:
		if t[0]=="playon": texto += Copy.t("lista.si_te_da_tiempo")+"\n"
		texto += ("[ x ]  " if hecho[t[0]] else "[    ]  ")+t[1]
		if not hecho[t[0]]: texto += "   ("+avance(t[0])+")"
		texto += "\n"
	# Notas de Sergio al pie: dónde está lo que no se ve desde la caja.
	texto += Copy.t("lista.nota_ojo")+"\n"
	texto += Copy.t("lista.nota_cierre")
	if not medidas.is_empty():
		var notas:Array[String] = []
		for id in medidas: notas.append(Copy.t("lista.anotado_tanque",{"tanque":NOMBRE_BOCA[id],"nivel":NIVELES[id]}))
		texto += "\n"+Copy.t("lista.anotado_mano",{"notas":"   ·   ".join(notas)})
	j.ver("lista",Copy.t("lista.titulo",{"hora":j.hud.reloj.text}),texto)

func completar(id:String):
	if hecho[id]: return
	hecho[id] = true
	_mostrar()
	if _silencioso: return
	hecha.emit(id)
	j.sonido.play_fx("papel",j.nico.cam.global_position)
	j.hud.aviso(LISTO[id],4.0)
	# La hora la lleva el episodio: cada tarea hecha acerca la próxima visita y el reloj apura el paso, sin saltos.

## Para el panel y las pruebas: deja hecha una tarea como si se hubiera jugado.
func resolver(id:String):
	# El atajo no asusta: la ráfaga del playón devolvía dos papeles a mitad de camino.
	_asustado[id] = true
	match id:
		"basura":
			for t in tachos.values():
				_guardar(t.bolsa)
				t.bolsa.set_meta("tirada",true)
				t.estado = "nuevo"
			en_contenedor = 3
		"trapear":
			for a in manchas: _limpiar(a)
		"reponer":
			for h in huecos: while huecos[h].filas<cupos(h): _reponer(h)
		"playon":
			for p in papeles: _barrer(p)
			for t in toalleros: _toallas(t)
			for k in 2: _gastar(_objeto("toallas"+str(k)))
		"bano":
			bano.rollo = true
			bano.jabon = true
			_gastar(_objeto("rollo_bano"))
			_espejo_listo()
		"tanques":
			for b in BOCAS:
				medidas[b] = true
				anotadas[b] = true
	_revisar()

# --- Guardar y retomar ----------------------------------------------------

## Foto de la lista para el punto de reanudación. Sólo tipos básicos (ConfigFile).
## Guarda tareas hechas, avance parcial, sustos ya ocurridos y si ya eran las 03:12.
func estado() -> Dictionary:
	var d := {}
	d["hecho"] = hecho.duplicate()
	d["sustos"] = sustos.duplicate()
	d["asustado"] = _asustado.keys()
	var estados := {}
	var tiradas := {}
	for id in tachos:
		estados[id] = tachos[id].estado
		tiradas[id] = bool(tachos[id].bolsa.get_meta("tirada",false))
	d["tachos"] = estados
	d["tiradas"] = tiradas
	d["en_contenedor"] = en_contenedor
	d["tapa"] = _tapa_abierta
	d["manchas"] = manchas.map(func(a): return float(a.get_meta("p")))
	d["balde_agua"] = balde_agua
	d["humedo"] = humedo
	var filas := {}
	for id in huecos: filas[id] = huecos[id].filas
	d["huecos"] = filas
	d["papeles"] = papeles.map(func(a): return float(a.get_meta("p")))
	var puestos := {}
	for id in toalleros: puestos[id] = toalleros[id].puesto
	d["toalleros"] = puestos
	d["bano"] = {"rollo":bano.rollo,"jabon":bano.jabon,"espejo":float(_espejo_area.get_meta("p"))}
	d["medidas"] = medidas.keys()
	d["anotadas"] = anotadas.keys()
	d["gastados"] = Array(_gastados)
	d["camioneta"] = camioneta.visible
	d["madrugada"] = _huellas!=null
	return d

## Rearma el mundo desde estado(): tachos, bolsas, manchas, góndolas, papeles, toallas,
## baño, tanques y tildes. No dispara sustos, avisos, sonidos ni la señal `hecha`,
## y no toca el reloj. Un diccionario vacío (guardado viejo) deja la lista como al empezar.
func restaurar(d:Dictionary):
	reiniciar()
	if d.is_empty(): return
	_silencioso = true
	var variantes:Dictionary = d.get("sustos",{})
	for id in variantes: if sustos.has(id): sustos[id] = int(variantes[id])
	for id in d.get("asustado",[]): _asustado[str(id)] = true
	# Basura: las bolsas tiradas quedan guardadas; las sueltas, arriba de su tacho.
	var estados:Dictionary = d.get("tachos",{})
	var tiradas:Dictionary = d.get("tiradas",{})
	for id in tachos:
		var t:Dictionary = tachos[id]
		t.estado = str(estados.get(id,"lleno"))
		if t.estado=="lleno": continue
		if bool(tiradas.get(id,false)): t.bolsa.set_meta("tirada",true)
		else:
			_sacar(t.bolsa)
			t.bolsa.global_position = t.pos+Vector3.UP*.75
	en_contenedor = int(d.get("en_contenedor",0))
	if bool(d.get("tapa",false)):
		_tapa_abierta = true
		_tapa.rotation.x = 1.9
	# Piso.
	var pisos:Array = d.get("manchas",[])
	for i in mini(pisos.size(),manchas.size()):
		var p := float(pisos[i])
		if p>=1.0: _limpiar(manchas[i])
		else:
			manchas[i].set_meta("p",p)
			manchas[i].get_meta("vis").fuerza = _resto_barro(p)
	balde_agua = bool(d.get("balde_agua",false))
	humedo = int(d.get("humedo",0))
	# Góndolas.
	var filas:Dictionary = d.get("huecos",{})
	for id in huecos:
		for k in clampi(int(filas.get(id,0)),0,cupos(id)): _reponer(id)
	# Playón.
	var hojas:Array = d.get("papeles",[])
	for i in mini(hojas.size(),papeles.size()):
		var p := float(hojas[i])
		if p>=1.0: _barrer(papeles[i])
		else: papeles[i].set_meta("p",p)
	var puestos:Dictionary = d.get("toalleros",{})
	for id in toalleros: if bool(puestos.get(id,false)): _toallas(id)
	for id in d.get("gastados",[]): _gastar(_objeto(str(id)))
	# Baño.
	var b:Dictionary = d.get("bano",{})
	bano.rollo = bool(b.get("rollo",false))
	bano.jabon = bool(b.get("jabon",false))
	var limpio := float(b.get("espejo",0.0))
	if limpio>=1.0: _espejo_listo()
	else:
		_espejo_area.set_meta("p",limpio)
		_espejo.material_override.albedo_color.a = .72*(1.0-limpio)
	# Tanques.
	for id in d.get("medidas",[]): if BOCAS.has(id): medidas[str(id)] = true
	for id in d.get("anotadas",[]): if BOCAS.has(id): anotadas[str(id)] = true
	# Los tildes guardados mandan, aunque el avance diga otra cosa.
	var tildes:Dictionary = d.get("hecho",{})
	for id in hecho: hecho[id] = bool(tildes.get(id,hecho[id]))
	_silencioso = false
	camioneta.visible = bool(d.get("camioneta",false))
	if bool(d.get("madrugada",false)): de_madrugada()
	_mostrar()

# --- Interacción ----------------------------------------------------------

func _id(n) -> String:
	if n==null or not is_instance_valid(n): return ""
	return str(n.get_meta("id",""))

func accion(mano:RigidBody3D, blanco) -> String:
	var id := _id(blanco)
	if mano==null:
		if tachos.has(id):
			match tachos[id].estado:
				"lleno": return Copy.t("tareas.prompt.sacar_bolsa")
				"vacio": return Copy.t("tareas.prompt.poner_bolsa_nueva")
			return ""
		match id:
			"lista": return Copy.t("tareas.prompt.leer_lista_sergio")
			"contenedor": return Copy.t("tareas.prompt.cerrar_tapa") if _tapa_abierta else Copy.t("tareas.prompt.abrir_tapa")
			"planilla":
				for b in medidas: if not anotadas.has(b): return Copy.t("tareas.prompt.anotar_planilla")
		return ""
	var tengo := _id(mano)
	if tengo.begins_with("bolsa_") and id=="contenedor": return Copy.t("tareas.prompt.tirar_bolsa")
	# Con la bolsa vieja en la mano igual se puede poner la nueva.
	if tengo.begins_with("bolsa_") and tachos.has(id) and tachos[id].estado=="vacio": return Copy.t("tareas.prompt.poner_bolsa_nueva")
	if tengo=="balde" and id=="pileta" and not balde_agua: return Copy.t("tareas.prompt.llenar_balde")
	if tengo=="trapeador" and id=="balde": return Copy.t("tareas.prompt.mojar_trapeador") if balde_agua else ""
	if tengo.begins_with("caja_") and huecos.has(id) and "hueco_"+tengo.trim_prefix("caja_")==id and huecos[id].filas<cupos(id): return Copy.t("tareas.prompt.reponer")
	if mano.has_meta("toallas") and toalleros.has(id) and not toalleros[id].puesto: return Copy.t("tareas.prompt.poner_toallas")
	if tengo in ["rollo","rollo_bano"] and id=="portarrollo" and not bano.rollo: return Copy.t("tareas.prompt.poner_rollo")
	if tengo=="jabon_liquido" and id=="jabonera" and not bano.jabon: return Copy.t("tareas.prompt.cargar_jabonera")
	if tengo=="varilla" and BOCAS.has(id) and _medicion==null: return Copy.t("tareas.prompt.medir_tanque")
	return ""

## Áreas de la lista que con algo en la mano no hacen nada con [E]: o son blancos
## del clic sostenido o esperan otro objeto. turno.gd no las usa ni muestra su [E].
func bloquea(mano:RigidBody3D, blanco) -> bool:
	if mano==null or accion(mano,blanco)!="": return false
	var id := _id(blanco)
	return tachos.has(id) or id in ["mancha","papel_suelo","espejo","portarrollo","jabonera"] or huecos.has(id) or toalleros.has(id) or BOCAS.has(id)

## Ayuda sin [E] para lo que se mira y todavía no se puede usar. Vacío si no corresponde.
func indicio(mano:RigidBody3D, blanco) -> String:
	var id := _id(blanco)
	if id=="" or accion(mano,blanco)!="": return ""
	var herramienta := str(mano.get_meta("herramienta","")) if mano else ""
	var prompt := str(blanco.get_meta("prompt",""))
	match id:
		"mancha":
			return "" if herramienta=="trapear" else prompt+"  ·  "+Copy.t("tareas.ayuda.trapeador_deposito")
		"papel_suelo":
			return "" if herramienta=="barrer" else Copy.t("tareas.ayuda.papel_escoba_deposito")
		"espejo":
			if _espejo_area.get_meta("p")>=1.0 or _huellas: return prompt
			return "" if herramienta=="limpiar" else prompt+"  ·  "+Copy.t("tareas.ayuda.rejilla_bano")
		"portarrollo": return prompt+"  ·  "+Copy.t("tareas.ayuda.hay_rollos_deposito")
		"jabonera": return prompt+"  ·  "+Copy.t("tareas.ayuda.jabon_liquido_esta")
	if huecos.has(id):
		var falta := id.trim_prefix("hueco_")
		var tengo := _id(mano)
		if tengo.begins_with("caja_") and tengo!="caja_"+falta: return Copy.t("tareas.ayuda.aca_van_no",{"falta":falta,"otra":tengo.trim_prefix("caja_")})
		return prompt+"  ·  "+Copy.t("tareas.ayuda.caja_en_deposito",{"falta":falta})
	if toalleros.has(id): return prompt+"  ·  "+Copy.t("tareas.ayuda.rollos_toallas_deposito")
	if BOCAS.has(id):
		if _medicion: return Copy.t("tareas.ayuda.midiendo")
		return prompt+"  ·  "+Copy.t("tareas.ayuda.varilla_esta_playon")
	if tachos.has(id) and mano:
		return Copy.t("tareas.ayuda.tacho_basura_primero") if _id(mano).begins_with("bolsa_") else ""
	return ""

## Verbo del clic sostenido con una herramienta en la mano. Vacío si no es herramienta.
func clic(mano:RigidBody3D) -> String:
	if mano==null: return ""
	match str(mano.get_meta("herramienta","")):
		"trapear": return Copy.t("tareas.prompt.trapear")
		"barrer": return Copy.t("tareas.prompt.barrer")
		"limpiar": return Copy.t("tareas.prompt.limpiar")
	return ""

## Una sola instrucción para la herramienta en la mano según lo que se mira.
func instruccion(mano:RigidBody3D, blanco) -> String:
	if mano==null: return ""
	var id := _id(blanco)
	match str(mano.get_meta("herramienta","")):
		"trapear":
			var quedan := _sucias()
			if quedan==0: return Copy.t("tareas.ayuda.piso_limpio")
			if humedo<=0:
				if id=="balde" and balde_agua: return ""
				return Copy.t("tareas.ayuda.seco_mojalo_balde") if balde_agua else Copy.t("tareas.ayuda.balde_vacio_llenalo")
			var resto := Copy.t("tareas.ayuda.queda_1_mancha") if quedan==1 else Copy.t("tareas.ayuda.quedan_manchas",{"n":quedan})
			if id=="mancha": return (_barra(Copy.t("tareas.ayuda.trapeando")) if avance_frote>=0.0 else Copy.t("tareas.ayuda.mantene_trapear"))+"  ·  "+resto
			return Copy.t("tareas.ayuda.trapeador_mojado")+"  ·  "+resto
		"barrer":
			var quedan := _sueltos()
			if quedan==0: return Copy.t("tareas.ayuda.playon_barrido")
			var resto := Copy.t("tareas.ayuda.queda_1_papel") if quedan==1 else Copy.t("tareas.ayuda.quedan_papeles",{"n":quedan})
			if id=="papel_suelo": return (_barra(Copy.t("tareas.ayuda.barriendo")) if avance_frote>=0.0 else Copy.t("tareas.ayuda.mantene_barrer"))+"  ·  "+resto
			return Copy.t("tareas.ayuda.escoba_playon",{"resto":resto})
		"limpiar":
			if _espejo_area.get_meta("p")>=1.0: return Copy.t("tareas.ayuda.rejilla")
			if _huellas: return Copy.t("tareas.ayuda.vaho_volvia_apenas") if id=="espejo" else Copy.t("tareas.ayuda.rejilla")
			if id=="espejo": return _barra(Copy.t("tareas.ayuda.limpiando")) if avance_frote>=0.0 else Copy.t("tareas.ayuda.mantene_espejo")
			return Copy.t("tareas.ayuda.rejilla_espejo_bano")
	return ""

func _barra(verbo:String) -> String:
	var n := clampi(roundi(avance_frote*8),0,8)
	return verbo+"  "+"▮".repeat(n)+"▯".repeat(8-n)

func ejecutar(mano:RigidBody3D, blanco):
	var id := _id(blanco)
	if mano==null or (_id(mano).begins_with("bolsa_") and tachos.has(id)):
		if tachos.has(id):
			var t:Dictionary = tachos[id]
			if t.estado=="lleno" and mano==null:
				var b:RigidBody3D = t.bolsa
				_sacar(b)
				b.global_position = t.pos+Vector3.UP*.7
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
			"contenedor": _abrir(not _tapa_abierta)
			"planilla": _anotar()
		return
	var tengo := _id(mano)
	if tengo.begins_with("bolsa_") and id=="contenedor":
		_abrir(true)
		_tirar_bolsa(mano)
	elif tengo=="balde" and id=="pileta":
		if balde_agua: return
		balde_agua = true
		j.sonido.play_fx("enjuagar",j.mate.PILETA)
		j.mate._correr_agua(1.4)
		_mostrar()
	elif tengo=="trapeador" and id=="balde":
		if not balde_agua: return
		humedo = 3
		_seco_avisado = 0.0
		j.sonido.play_fx("enjuagar",blanco.global_position)
		o.sacudir(.4)
	elif tengo.begins_with("caja_") and huecos.has(id):
		if accion(mano,blanco)!=Copy.t("tareas.prompt.reponer"): return
		_reponer(id)
		# Si se mantiene E, sigue reponiendo de a uno (turno.gd avisa cuando se suelta).
		_reponiendo = id if huecos[id].filas<cupos(id) else ""
		_intervalo = REPONER_CADA
	elif mano.has_meta("toallas") and toalleros.has(id):
		if toalleros[id].puesto: return
		_toallas(id)
		_gastar(mano)
	elif tengo in ["rollo","rollo_bano"] and id=="portarrollo":
		if bano.rollo: return
		bano.rollo = true
		_gastar(mano)
		j.sonido.play_fx("papel",_rollo_puesto.global_position)
		_revisar()
	elif tengo=="jabon_liquido" and id=="jabonera":
		if bano.jabon: return
		bano.jabon = true
		j.sonido.play_fx("vaciar",blanco.global_position)
		_revisar()
	elif tengo=="varilla" and BOCAS.has(id):
		if _medicion==null: _medir(id)

## Se soltó la E: corta la reposición sostenida.
func soltar_e():
	_reponiendo = ""

func _gastar(b:RigidBody3D):
	if b==null: return
	_guardar(b)
	var id := _id(b)
	if not _gastados.has(id): _gastados.append(id)

func _abrir(abrir:bool):
	if _tapa_abierta==abrir: return
	_tapa_abierta = abrir
	if _tapa_anim: _tapa_anim.kill()
	_tapa_anim = create_tween()
	_tapa_anim.tween_property(_tapa,"rotation:x",1.9 if abrir else 0.0,.35).set_trans(Tween.TRANS_QUAD)
	if not abrir and not _silencioso: j.sonido.play_fx("tapa",CONTENEDOR+Vector3.UP)

func _tirar_bolsa(b:RigidBody3D):
	if b.get_meta("tirada",false): return
	_guardar(b)
	b.set_meta("tirada",true)
	en_contenedor += 1
	j.sonido.play_fx("bolsa",CONTENEDOR+Vector3.UP)
	j.sonido.golpe("plastico",CONTENEDOR+Vector3.UP*.8,5.0)
	if en_contenedor==1: _susto("basura")
	_revisar()

## Lugares de cada hueco: un estante de góndola tiene quince, la heladera tres.
func cupos(id:String) -> int:
	return 15 if HUECOS[id].get("estante",false) else 3

func _llenos() -> int:
	var n := 0
	for id in huecos: if huecos[id].filas>=cupos(id): n += 1
	return n

func _reponer(id:String):
	var h:Dictionary = huecos[id]
	var d:Dictionary = HUECOS[id]
	var i:int = h.filas
	if i>=cupos(id): return
	var nodo := Node3D.new()
	add_child(nodo)
	# Lo que sale de la caja es igual a lo que ya hay en la góndola (interior.gd).
	if d.get("estante",false):
		# De izquierda a derecha, con la marca que le toca a cada lugar del estante.
		var marca:String = j.local.GONDOLAS[d.gondola][d.fila][floori(i/3.0)]
		var azar := RandomNumberGenerator.new()
		azar.seed = i+7
		j.local.armar(nodo,j.local.piezas(marca,Vector3(-4.61+i*.224,d.y+.032,d.z),d.cara,azar))
	elif id=="hueco_gaseosas":
		var x:float = d.x[i]
		j.local.armar(nodo,j.local.piezas_botella(d.marca,Vector3(x,d.y,d.z)))
	h.nodos.append(nodo)
	h.filas += 1
	if h.filas>=cupos(id):
		h.cartel.hide()
		# Hueco completo: el área se apaga y la caja queda vacía.
		h.area.collision_layer = 0
		_rotular(cajas[id.replace("hueco_","caja_")],Copy.t("objeto.caja_vacia"))
	if _silencioso: return
	j.sonido.play_fx("estante",h.area.global_position)
	if _llenos()==2 and h.filas>=cupos(id): _susto("reponer")
	_revisar()

func _toallas(id:String):
	toalleros[id].puesto = true
	toalleros[id].vis.show()
	if not _silencioso: j.sonido.play_fx("papel",toalleros[id].vis.global_position)
	_revisar()

func _medir(id:String):
	var v:RigidBody3D = o.mano
	# Mientras mide, la varilla no existe para la mira: antes se podía agarrar invisible.
	_guardar(v)
	var vara:MeshInstance3D = _bocas_vis[id]
	vara.show()
	vara.position.y = .9
	j.sonido.play_fx("varilla",BOCAS[id])
	var t := create_tween()
	_medicion = t
	t.tween_property(vara,"position:y",.1,.7).set_trans(Tween.TRANS_SINE)
	t.tween_interval(.4)
	t.tween_property(vara,"position:y",.9,.6).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func():
		_medicion = null
		vara.hide()
		_sacar(v)
		# Si mientras tanto agarró otra cosa o está leyendo, la varilla queda al lado de la boca.
		if o.mano==null and j.ui.modo=="" and j.lectura=="":
			v.global_position = j.nico.cam.global_position-j.nico.cam.global_basis.z*.8
			o.agarrar(v)
		else:
			v.global_transform = Transform3D(Basis.IDENTITY,BOCAS[id]+Vector3(0,.06,.45))
		var primera := medidas.is_empty()
		medidas[id] = true
		j.hud.aviso(Copy.t("tareas.varilla_salio_mojada",{"nivel":NIVELES[id],"tanque":NOMBRE_BOCA[id]}),4.5)
		if primera: _susto("tanques"))
	if j.prueba or j.ui.instantaneo: t.custom_step(3.0)

func _anotar():
	for b in BOCAS:
		if medidas.has(b) and not anotadas.has(b):
			var opciones := [Copy.t("tareas.planilla_tanques.r1"),Copy.t("tareas.planilla_tanques.r2"),Copy.t("tareas.planilla_tanques.r3")]
			j.historia.hablar("planilla/"+b,Copy.t("quien.planilla_tanques",{"tanque":NOMBRE_BOCA[b].capitalize()}),Copy.t("tareas.planilla_tanques",{"tanque":NOMBRE_BOCA[b]}),opciones)
			return

## Respuestas de diálogos propios. Devuelve true si eran de la lista.
func responder(turno:String, i:int) -> bool:
	if not turno.begins_with("planilla/"): return false
	var b := turno.trim_prefix("planilla/")
	var opciones := ["1,83","1,38","0,92"]
	if opciones[i]!=NIVELES[b]:
		j.hud.aviso(Copy.t("tareas.tache_numero_no"),4.0)
		return true
	anotadas[b] = true
	j.sonido.play_fx("papel",PLANILLA)
	_revisar()
	if anotadas.size()<medidas.size(): _anotar()
	return true

# --- Herramientas ---------------------------------------------------------

func _notification(what:int):
	# La pausa deshabilita el mundo: nada de lo sostenido sigue andando al volver.
	if what==NOTIFICATION_DISABLED:
		frotando = false
		_reponiendo = ""

func _physics_process(dt:float):
	avance_frote = -1.0
	var libre:bool = not j.pausa and j.ui.modo=="" and j.lectura==""
	if _reponiendo!="":
		if not libre or _id(j.blanco)!=_reponiendo or accion(o.mano,j.blanco)!=Copy.t("tareas.prompt.reponer"):
			_reponiendo = ""
		else:
			_intervalo -= dt
			if _intervalo<=0.0:
				_intervalo = REPONER_CADA
				_reponer(_reponiendo)
				if huecos[_reponiendo].filas>=cupos(_reponiendo): _reponiendo = ""
	if frotando and o.mano and libre:
		frotar(j.blanco,dt)
	# Papeles que el viento arrastra despacio por el playón. Las ráfagas de clima.gd los empujan más.
	var t := Time.get_ticks_msec()/1000.0
	var soplo:float = 1.0+j.clima.rafaga*.6
	var corrido:Vector3 = j.clima.viento*.02
	for p in papeles:
		if not p.visible: continue
		var f:float = p.get_meta("fase")
		var origen:Vector3 = p.get_meta("origen")
		p.global_position = origen+Vector3(sin(t*.23+f)*.45,0,cos(t*.17+f*1.7)*.3)*soplo+corrido
		p.rotation.y = sin(t*.4+f)*.6
	for id in tachos:
		var b:RigidBody3D = tachos[id].bolsa
		if not b.visible or b==o.mano or b.get_meta("tirada",false): continue
		# Una bolsa que se cayó del mapa vuelve arriba de su tacho.
		if b.global_position.y< -2.0:
			_sacar(b)
			b.global_position = tachos[id].pos+Vector3.UP*.75
			continue
		# Las bolsas tiradas a mano también cuentan si caen en el contenedor abierto.
		# Con la tapa cerrada quedan arriba hasta que se abre.
		var r:Vector3 = b.global_position-CONTENEDOR
		if _tapa_abierta and absf(r.x)<.9 and absf(r.z)<.58 and r.y>.9 and r.y<1.6:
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
					j.hud.aviso(Copy.t("tareas.trapeador_estaba_seco") if balde_agua else Copy.t("tareas.primero_tenia_llenar"),3.5)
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
	# Lo ya limpio (o el espejo que se volvió a empañar) no se sigue frotando.
	if float(blanco.get_meta("p",0.0))>=1.0 or (id=="espejo" and _huellas): return false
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
			# El trapeador va borrando el barro del mismo piso.
			blanco.get_meta("vis").fuerza = _resto_barro(p)
			if p>=1.0: _limpiar(blanco)
		"papel_suelo":
			if p>=1.0: _barrer(blanco)
		"espejo":
			var c:Color = _espejo.material_override.albedo_color
			c.a = .72*(1.0-p)
			_espejo.material_override.albedo_color = c
			if p>=1.0:
				_espejo_listo()
				_susto("bano")
				_revisar()
	return true

func _espejo_listo():
	_espejo_area.set_meta("p",1.0)
	_espejo_area.set_meta("prompt",Copy.t("tareas.prompt.espejo"))
	_espejo.hide()

## Cuánto barro se ve a medio trapear. Lineal, a dos tercios ya no se distinguía del piso a oscuras y
## la lista seguía diciendo que faltaba una: queda a la vista hasta la última pasada.
func _resto_barro(p:float) -> float:
	return 1.0-.6*p*p

func _limpiar(a:Area3D):
	if not a.visible: return
	a.set_meta("p",1.0)
	a.get_meta("vis").fuerza = 0.0
	a.hide()
	a.collision_layer = 0
	humedo = maxi(0,humedo-1)
	if manchas.size()-_sucias()==3: _susto("trapear")
	_revisar()

func _barrer(a:Area3D):
	if not a.visible: return
	a.set_meta("p",1.0)
	a.hide()
	a.collision_layer = 0
	if papeles.size()-_sueltos()==3: _susto("playon")
	_revisar()

func _revisar():
	_mostrar()
	if not hecho.basura and en_contenedor>=3 and tachos.values().all(func(t): return t.estado=="nuevo"): completar("basura")
	if not hecho.trapear and _sucias()==0: completar("trapear")
	if not hecho.reponer and _llenos()==huecos.size(): completar("reponer")
	if not hecho.playon and _sueltos()==0 and toalleros.values().all(func(t): return t.puesto): completar("playon")
	if not hecho.bano and bano.rollo and bano.jabon and _espejo_area.get_meta("p")>=1.0: completar("bano")
	if not hecho.tanques and anotadas.size()>=2: completar("tanques")

# --- Sobresaltos y pistas -------------------------------------------------

## Un sobresalto chico por tarea, elegido al azar entre dos al empezar la partida.
func _susto(id:String):
	if _silencioso or _asustado.has(id): return
	_asustado[id] = true
	var s = j.sonido
	var aviso := ""
	match id+str(sustos[id]):
		"basura0":
			s.play_fx("gato",CONTENEDOR+Vector3.UP)
			aviso = Copy.t("tareas.susto.gato")
		"basura1":
			_abrir(false)
			aviso = Copy.t("tareas.susto.tapa")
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
			aviso = Copy.t("tareas.susto.rafaga")
		"playon1":
			if camioneta.visible:
				_faros_camioneta()
			else:
				s.play_fx("perro",Vector3(-20,1,-35))
		"bano0":
			s.play_fx("rafaga",Vector3(11.13,2.23,-3.75))
			aviso = Copy.t("tareas.susto.rejilla")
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
		# Si en el medio se reinició o se restauró la lista, el aviso ya no corresponde.
		var revision := _revision
		get_tree().create_timer(1.3).timeout.connect(func(): if revision==_revision: j.hud.aviso(aviso,3.2))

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
	# Puede llamarse de nuevo al retomar: las huellas no se duplican.
	if _huellas: return
	# Huellas de barro desde abajo de la marquesina hasta el vidrio de enfrente de la caja: alguien se
	# paró ahí, apoyó la mano para mirar adentro y siguió por el frente hasta la puerta del baño lateral.
	# Desde la caja se ven las del playón iluminado y la mano; las del umbral, desde la ventanilla.
	_huellas = Node3D.new()
	add_child(_huellas)
	_pisadas([Vector3(-.3,0,-11.4),Vector3(1.5,0,-7.2),Vector3(2.3,0,-4.62)])
	for k in 2:
		var pie := Vector3(2.25+k*.27,0,-4.3-k*.04)
		_rastro.append(g.ensuciar(pie,Vector2(.12,.28),"#3a2c1d","pisada",k,PI+.08-k*.16,_huellas))
	_rastro.append(g.ensuciar(Vector3(2.39,0,-4.24),Vector2(.5,.2),"#3a2c1d","barro",3,0.0,_huellas))
	# Las dos manos haciéndose pantalla contra el vidrio, a la altura de la cara. La derecha bajó
	# arrastrando el barro: esa raya es lo que se alcanza a ver desde la caja.
	for k in 3:
		var forma := "mano" if k<2 else "barro"
		var pos := Vector3(2.24+k*.4,1.5-k*.03,-4.024) if k<2 else Vector3(2.66,1.2,-4.025)
		var tam := Vector2(.17,.21) if k<2 else Vector2(.15,.6)
		var marca:MeshInstance3D = g.mancha(_huellas,pos,tam,"#c7ae86",forma,k)
		marca.rotation = Vector3(PI/2,0,[.2,-.2,.03][k])
		marca.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
	_pisadas([Vector3(2.7,0,-4.5),Vector3(5.4,0,-4.7),Vector3(7.3,0,-3.6),Vector3(8.3,0,-1.7),Vector3(9.1,0,-.45),Vector3(10.0,0,-.55)])
	# Alguien usó el baño: el espejo se volvió a empañar y le pasaron la mano para mirarse.
	# Ya no se limpia: el vaho vuelve apenas lo frota la rejilla.
	_espejo.show()
	_espejo.material_override.albedo_texture = _vaho
	_espejo.material_override.albedo_color = Color("#dde4e2",.94)
	_espejo_area.set_meta("prompt",Copy.t("tareas.prompt.espejo_empanado"))

func _pisadas(camino:Array):
	var lado := 1.0
	for i in camino.size()-1:
		var a:Vector3 = camino[i]
		var b:Vector3 = camino[i+1]
		var dir := (b-a).normalized()
		var normal := Vector3(-dir.z,0,dir.x)
		var pasos := int(a.distance_to(b)/.36)
		for k in pasos:
			var p := a+dir*(k*.36)+normal*.08*lado
			_rastro.append(g.ensuciar(p,Vector2(.12,.28),"#3a2c1d","pisada",k,atan2(dir.x,dir.z),_huellas))
			lado = -lado

## Vaho del espejo: más espeso en los bordes, con la pasada de una mano a la altura de la cara
## y el agua que bajó desde ahí.
func _textura_vaho() -> ImageTexture:
	var lado := 128
	var img := Image.create(lado,lado,false,Image.FORMAT_RGBA8)
	var ruido := FastNoiseLite.new()
	ruido.seed = 312
	ruido.frequency = .045
	var gotas := []
	var azar := RandomNumberGenerator.new()
	azar.seed = 1203
	for k in 7: gotas.append([azar.randf_range(.3,.72),azar.randf_range(.012,.022),azar.randf_range(.55,.95)])
	for y in lado:
		for x in lado:
			var u := (x+.5)/lado
			var v := (y+.5)/lado
			var borde := minf(minf(u,1.0-u),minf(v,1.0-v))
			var a := .62+.2*ruido.get_noise_2d(x,y)+.18*clampf(1.0-borde*8.0,0.0,1.0)
			# La pasada: una banda curva y despareja, más limpia en el medio que en las puntas.
			var curva := .4+.07*sin(u*3.1+.4)
			var ancho := .085+.02*ruido.get_noise_2d(x*2.0+90,0)
			var pasada := clampf(1.0-absf(v-curva)/ancho,0.0,1.0)*clampf((u-.14)*7.0,0.0,1.0)*clampf((.88-u)*7.0,0.0,1.0)
			a *= 1.0-.86*smoothstep(0.0,.45,pasada)
			for gota in gotas:
				var dx:float = absf(u-gota[0])
				if dx<gota[1] and v>curva and v<gota[2]: a *= .35+.65*dx/gota[1]
			img.set_pixel(x,y,Color(1,1,1,clampf(a,0.0,1.0)))
	return ImageTexture.create_from_image(img)
