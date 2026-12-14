extends Node3D
## El mate de Nico. Se arma, se ceba, se toma y se lava sin depender de la historia.
## La mesada está detrás del mostrador, contra la pared del calendario.

const ANAFE = Vector3(.95,.97,4.68)
const PILETA = Vector3(1.95,.93,4.66)
const TACHO = Vector3(2.62,0,4.68)
## La bombilla del mate prestado aparece en el piso del baño, al pie del lavabo: sobre la pileta la tapaba el área de la canilla.
const LAVABO = Vector3(10.14,.03,-1.9)
## Al vaciar el mate, la bombilla queda sobre la mesada y no en el hueco junto al tacho.
const BOMBILLA_MESADA = Vector3(2.29,.97,4.62)
const MESADA_Y := .9472
## Fracción de pava por segundo que se va mientras hierve a borbotones.
const GASTO_HERVOR := .005
const RICO := ["Rico.","Justo como me gusta.","Mate y ruta 3. No pedía mucho más.","Con este frío era lo único que andaba bien.","Uno más y vuelvo a la caja."]
var j
var g
var o
var mate:RigidBody3D
var pava:RigidBody3D
var termo:RigidBody3D
var yerba:RigidBody3D
var bombilla:RigidBody3D
var _yerba_vis:Node3D
var _bombilla_vis:Node3D
var _agua_vis:MeshInstance3D
var _bobina:MeshInstance3D
var _chorro:MeshInstance3D
var _vapor:CPUParticles3D
var _vapor_fuerte:CPUParticles3D
var _gotas:CPUParticles3D
var _gotas_tapa:CPUParticles3D
var _charco:MeshInstance3D
var _hervor:AudioStreamPlayer3D
var _silbido:AudioStreamPlayer3D
var _borbotones:AudioStreamPlayer3D
var _seca:AudioStreamPlayer3D
var _burbujeo := 0.0
var _chirrido_t := 0.0
var _revisar := 0.0
## La bombilla que se cae con el mate aparece al lado cuando el mate se queda quieto.
var _bombilla_pendiente := false
var _canilla:AudioStreamPlayer3D
var _canilla_t := 0.0
# Estado del mate.
var cargado := true
var montana := true
var puesta := true
var cebado := false
var cebado_temp := 0.0
var sucio := false
var tapada := false
var quemado := false
var cebadas := 15
var movido := 0.0
# Agua.
var pava_agua := 0.0
var pava_temp := 18.0
var termo_agua := .5
var termo_temp := 71.0
var anafe := false
var en_anafe := true
var _vacia_avisada := false
var derramado := 0.0
var secada := false
var diego := false
var prestado := false
var _rico := 0

func build(juego, objetos):
	j = juego
	g = juego.g
	o = objetos
	# Mesada, pileta, anafe y tacho.
	g.box(self,Vector3(1.45,.465,4.68),Vector3(1.8,.93,.5),"#6a4a33",true)
	# La tapa de la mesada también es sólida: lo que se apoya no se hunde en la fórmica.
	g.box(self,Vector3(1.45,.93,4.68),Vector3(1.84,.03,.54),"#c9c0a8",true)
	for x in [.8,1.45,2.1]:
		g.box(self,Vector3(x,.5,4.425),Vector3(.6,.8,.012),"#5a3d2a")
		g.box(self,Vector3(x+.22,.75,4.415),Vector3(.02,.1,.02),"#c8c2b0")
	g.box(self,Vector3(1.95,.947,4.66),Vector3(.5,.012,.38),"#9fa4a6")
	g.box(self,Vector3(1.95,.952,4.66),Vector3(.42,.012,.3),"#4a4e50")
	g.cyl(self,Vector3(1.95,1.03,4.87),.013,.17,"#c8c8c2",6)
	g.box(self,Vector3(1.95,1.11,4.8),Vector3(.022,.022,.16),"#c8c8c2")
	g.box(self,Vector3(2.04,1.03,4.87),Vector3(.05,.02,.02),"#b6362a")
	_chorro = g.cyl(self,Vector3(1.95,1.03,4.73),.007,.16,"#94ccde",5)
	_chorro.hide()
	g.action(self,PILETA+Vector3(0,.08,0),Vector3(.52,.24,.42),"pileta","Abrir la canilla")
	g.box(self,Vector3(.95,.95,4.68),Vector3(.34,.04,.32),"#2b2b2b")
	_bobina = g.cyl(self,Vector3(.95,.972,4.68),.1,.006,"#3a2a22",12)
	g.box(self,Vector3(.95,.95,4.52),Vector3(.05,.03,.02),"#d8d2c2")
	g.action(self,ANAFE+Vector3(0,.02,0),Vector3(.36,.08,.34),"anafe","Prender el anafe")
	var tacho := StaticBody3D.new()
	add_child(tacho)
	tacho.position = TACHO+Vector3.UP*.23
	g.shape(tacho,Vector3(.34,.46,.34))
	g.cyl(self,TACHO+Vector3.UP*.23,.17,.46,"#3d4a3f",10)
	g.cyl(self,TACHO+Vector3.UP*.455,.15,.01,"#151715",10)
	g.action(self,TACHO+Vector3.UP*.5,Vector3(.36,.14,.36),"tacho","Tacho de basura")
	# Mate, termo y yerba quedan sobre el mostrador, donde estaban en la 0.1.
	mate = o.nuevo("mate","mate",Vector3(.37,1.014,2.28),"simple",Vector3(.045,.095,.045),"#71381f",.15,"madera")
	g.cyl(mate,Vector3(0,-.042,0),.033,.016,"#4c2c20",10)
	g.cyl(mate,Vector3(0,.045,0),.047,.012,"#c2ad8b",10)
	_yerba_vis = Node3D.new()
	mate.add_child(_yerba_vis)
	g.cyl(_yerba_vis,Vector3.ZERO,.039,.03,"#5d6b2c",10)
	_agua_vis = g.cyl(mate,Vector3(.012,.047,0),.022,.004,"#2f3a17",8)
	_bombilla_vis = Node3D.new()
	mate.add_child(_bombilla_vis)
	_bombilla_vis.position = Vector3(.016,.075,0)
	_bombilla_vis.rotation.z = -.32
	g.cyl(_bombilla_vis,Vector3.ZERO,.0045,.2,"#d6d2c4",6)
	g.cyl(_bombilla_vis,Vector3(0,.1,0),.006,.012,"#b49a55",6)
	termo = o.nuevo("termo","termo",Vector3(.66,1.014,2.05),"simple",Vector3(.045,.3,.045),"#a19d8d",.8,"plastico")
	g.cyl(termo,Vector3(0,-.13,0),.048,.05,"#292320",12)
	g.cyl(termo,Vector3(0,.12,0),.047,.04,"#c4bda5",12)
	g.cyl(termo,Vector3(0,.16,0),.04,.05,"#252220",12)
	g.box(termo,Vector3(.065,.02,0),Vector3(.022,.24,.035),"#232223")
	yerba = o.nuevo("yerba","paquete de yerba",Vector3(.62,1.014,2.42),"caja",Vector3(.11,.2,.07),"#d8c85a",.5,"carton")
	g.box(yerba,Vector3(0,-.02,.0365),Vector3(.09,.05,.002),"#2d5a2a")
	g.box(yerba,Vector3(0,.08,.0365),Vector3(.1,.025,.002),"#b8262a")
	bombilla = o.nuevo("bombilla","bombilla",Vector3(.2,1.014,2.5),"caja",Vector3(.012,.012,.2),"#d6d2c4",.03,"lata")
	g.box(bombilla,Vector3(0,0,-.09),Vector3(.028,.006,.03),"#c9c4b4")
	pava = o.nuevo("pava","pava",ANAFE,"simple",Vector3(.085,.15,.085),"#9b9d99",.9,"lata")
	g.cyl(pava,Vector3(0,.078,0),.062,.012,"#7d7f7b",12)
	g.cyl(pava,Vector3(0,.094,0),.012,.02,"#222222",6)
	var pico:MeshInstance3D = g.box(pava,Vector3(.1,.025,0),Vector3(.09,.024,.024),"#9b9d99")
	pico.rotation.z = .65
	for x in [-.05,.05]:
		g.box(pava,Vector3(x,.115,0),Vector3(.012,.05,.012),"#1d1d1d")
	g.box(pava,Vector3(0,.142,0),Vector3(.13,.016,.02),"#1d1d1d")
	_vapor = _particulas(pava,Vector3(.14,.06,0),14,1.3,Color(.92,.94,.95,.16),.02,Vector3.UP*.06,Vector3(.3,1,0),14,.18,.32)
	# Hervor fuerte: más vapor por el pico y la tapa, y gotas que saltan.
	_vapor_fuerte = _particulas(pava,Vector3(.07,.1,0),30,1.6,Color(.93,.95,.96,.22),.028,Vector3.UP*.1,Vector3(.2,1,0),28,.25,.5)
	_vapor_fuerte.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_vapor_fuerte.emission_box_extents = Vector3(.07,.01,.04)
	_gotas = _particulas(pava,Vector3(.145,.065,0),10,.45,Color(.75,.86,.92,.75),.0045,Vector3.DOWN*9.8,Vector3(.6,.5,0),30,.5,.95)
	_gotas_tapa = _particulas(pava,Vector3(0,.1,0),6,.4,Color(.75,.86,.92,.75),.004,Vector3.DOWN*9.8,Vector3.UP,60,.45,.8)
	_hervor = j.sonido.bucle("pava_hervor",pava,-40.0,2.2)
	_silbido = j.sonido.bucle("pava_silbido",pava,-14.0,3.5)
	_borbotones = j.sonido.bucle("pava_borbotones",pava,j.sonido.GAIN.pava_borbotones,j.sonido.RADIOS.pava_borbotones)
	_seca = j.sonido.bucle("pava_seca",pava,j.sonido.GAIN.pava_seca,j.sonido.RADIOS.pava_seca)
	for b in [mate,termo,pava,yerba]: b.set_meta("parado",true)
	_canilla = j.sonido.bucle("canilla_chorro",self,-12.0,1.8)
	_canilla.position = PILETA
	reiniciar()

func _particulas(padre:Node3D, pos:Vector3, cantidad:int, vida:float, color:Color, radio:float, gravedad:Vector3, rumbo:Vector3, abre:float, vel_min:float, vel_max:float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	padre.add_child(p)
	p.position = pos
	p.amount = cantidad
	p.lifetime = vida
	p.direction = rumbo
	p.spread = abre
	p.initial_velocity_min = vel_min
	p.initial_velocity_max = vel_max
	p.gravity = gravedad
	p.scale_amount_min = .7
	p.scale_amount_max = 1.6
	var bola := SphereMesh.new()
	bola.radius = radio
	bola.height = radio*2.0
	bola.radial_segments = 6
	bola.rings = 3
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = color
	bola.material = m
	p.mesh = bola
	p.emitting = false
	return p

func reiniciar():
	# Prestado o en la mano, el mate vuelve al mostrador entero y con colisión.
	if o.mano in [mate,pava,termo,yerba,bombilla]: o.soltar(false)
	mate.show()
	mate.freeze = false
	mate.collision_layer = o.CAPA
	mate.collision_mask = 1|o.CAPA
	o.reponer(mate)
	movido = 0.0
	_bombilla_pendiente = false
	derramado = 0.0
	secada = false
	_burbujeo = 0.0
	if _charco:
		_charco.queue_free()
		_charco = null
	cargado = true
	montana = true
	puesta = true
	cebado = false
	sucio = false
	tapada = false
	quemado = false
	prestado = false
	cebadas = 15
	pava_agua = 0.0
	pava_temp = 18.0
	termo_agua = .5
	termo_temp = 71.0
	anafe = false
	_vacia_avisada = false
	diego = false
	mate.show()
	_apoyar_pava()
	_guardar_bombilla()
	_mostrar()

func _apoyar_pava(rumbo:=-.4):
	pava.linear_velocity = Vector3.ZERO
	pava.angular_velocity = Vector3.ZERO
	pava.global_transform = Transform3D(Basis(Vector3.UP,rumbo),ANAFE+Vector3.UP*.079)
	pava.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	pava.freeze = true
	en_anafe = true

func _guardar_bombilla():
	bombilla.hide()
	bombilla.freeze = true
	bombilla.collision_layer = 0
	bombilla.collision_mask = 0

func _soltar_bombilla(pos:Vector3):
	bombilla.show()
	bombilla.collision_layer = o.CAPA
	bombilla.collision_mask = 1|o.CAPA
	bombilla.freeze = false
	bombilla.global_transform = Transform3D(Basis.IDENTITY,pos)
	bombilla.linear_velocity = Vector3.ZERO
	bombilla.angular_velocity = Vector3.ZERO

func _mostrar():
	_yerba_vis.visible = cargado
	_yerba_vis.position = Vector3(-.008 if montana else 0.0,.028,0)
	_yerba_vis.rotation.z = .32 if montana else 0.0
	_bombilla_vis.visible = puesta
	_agua_vis.visible = cebado
	_bobina.material_override = g.material("#d4431b",1.5) if anafe else g.material("#3a2a22")
	var tono := "#5d6b2c"
	if sucio or cebadas>=10: tono = "#4a5426"
	if not montana and cargado: tono = "#6f7c3a"
	_yerba_vis.get_child(0).material_override = g.material(tono)

func _id(n) -> String:
	return str(n.get_meta("id")) if is_instance_valid(n) and n.has_meta("id") else ""

## Texto para [E] según lo que hay en la mano y lo que se mira.
func accion(mano:RigidBody3D, blanco) -> String:
	var id := _id(blanco)
	if mano==null:
		match id:
			"anafe": return "Apagar el anafe" if anafe else "Prender el anafe"
			"pileta": return "Abrir la canilla"
			"tacho": return "Tacho de basura"
		return ""
	var tengo := _id(mano)
	if id=="pava" and en_anafe and tengo=="mate": return "Cebar con la pava"
	match tengo+">"+id:
		"pava>pileta": return "Llenar la pava"
		"pava>anafe": return "Poner la pava en el anafe"
		"pava>termo": return "Pasar el agua al termo"
		"pava>mate","termo>mate","mate>termo","mate>pava": return "Cebar"
		"yerba>mate","mate>yerba": return "Echar yerba"
		"bombilla>mate","mate>bombilla": return "Poner la bombilla"
		"mate>tacho": return "Vaciar la yerba"
		"mate>pileta": return "Enjuagar el mate"
		"mate>ruben","mate>hombre": return "Convidar un mate" if cebado else ""
	return ""

## Texto para [R], lo que se hace con el objeto en la mano.
func uso(mano:RigidBody3D) -> String:
	if mano!=mate: return ""
	if tapada: return "Acomodar la bombilla"
	if cebado and puesta: return "Tomar"
	if cargado and not puesta and not montana: return "Tapar y sacudir"
	return ""

func ejecutar(mano:RigidBody3D, blanco):
	var id := _id(blanco)
	var tengo := _id(mano) if mano else ""
	if mano==null:
		match id:
			"anafe":
				anafe = not anafe
				j.sonido.play_fx("clic",ANAFE)
				_mostrar()
			"pileta":
				_correr_agua(1.6)
				j.hud.aviso("El agua salía helada.")
			"tacho": j.hud.aviso("Puchos, tickets y la yerba de Sergio.")
		return
	if id=="pava" and en_anafe and tengo=="mate":
		_cebar("pava")
		return
	match tengo+">"+id:
		"pava>pileta":
			if pava_agua>.95:
				j.hud.aviso("Ya estaba llena.")
				return
			_correr_agua(2.2)
			pava_agua = 1.0
			pava_temp = minf(pava_temp,16.0)
			_vacia_avisada = false
			secada = false
			j.hud.aviso("Llené la pava." if en_anafe or not anafe else "Llené la pava. Faltaba ponerla en el anafe.")
		"pava>anafe":
			o.soltar(false)
			_apoyar_pava()
			j.sonido.play_fx("soltar",ANAFE)
			if not anafe: j.hud.aviso("Faltaba prender el anafe.")
		"pava>termo":
			if pava_agua<.05:
				j.hud.aviso("La pava estaba vacía.")
				return
			var total := minf(1.0,termo_agua+pava_agua)
			termo_temp = (termo_temp*termo_agua+pava_temp*(total-termo_agua))/maxf(total,.01)
			pava_agua -= total-termo_agua
			termo_agua = total
			j.sonido.play_fx("cebar",termo.global_position)
			j.hud.aviso("Llené el termo." if pava_temp>65 else "Llené el termo. El agua estaba tibia.")
		"pava>mate","mate>pava": _cebar("pava")
		"termo>mate","mate>termo": _cebar("termo")
		"yerba>mate","mate>yerba": _echar_yerba()
		"bombilla>mate","mate>bombilla": _poner_bombilla(tengo=="bombilla")
		"mate>tacho":
			if not cargado:
				j.hud.aviso("Estaba vacío.")
				return
			var con_bombilla := puesta
			_vaciar(BOMBILLA_MESADA)
			j.sonido.play_fx("vaciar",TACHO+Vector3.UP*.4)
			j.hud.aviso("Golpecito contra el tacho. Dejé la bombilla en la mesada." if con_bombilla else "Golpecito contra el tacho. Yerba nueva.")
		"mate>pileta":
			if cargado:
				j.hud.aviso("Primero tiraba la yerba en el tacho.")
				return
			_correr_agua(1.5)
			sucio = false
			j.sonido.play_fx("enjuagar",PILETA)
			j.hud.aviso("Lo enjuagué. Quedó listo.")
		"mate>ruben":
			if not cebado: return
			cebado = false
			cebadas += 1
			j.hud.aviso("—Gracias, pibe. Si golpean la chapa, preguntá quién es antes de abrir.",5.5)
		"mate>hombre":
			if not cebado: return
			_prestar()
	_mostrar()

func _echar_yerba():
	if cargado: j.hud.aviso("Ya tenía yerba. Primero la tiraba en el tacho.")
	elif sucio: j.hud.aviso("Estaba sucio. Lo enjuagaba antes en la pileta.")
	else:
		cargado = true
		montana = false
		cebadas = 0
		quemado = false
		j.sonido.play_fx("yerba",mate.global_position)
		j.hud.aviso("Hasta las tres cuartas partes. Ahora tapar y sacudir.  [R]")

func _poner_bombilla(en_mano:bool):
	if not cargado: j.hud.aviso("Primero la yerba.")
	elif puesta: j.hud.aviso("Ya tenía bombilla.")
	else:
		if en_mano: o.soltar(false)
		_guardar_bombilla()
		puesta = true
		tapada = false
		movido = 0.0
		j.sonido.play_fx("bombilla",mate.global_position)
		if cebado: j.hud.aviso("La bombilla en su lugar. Ahora sí.  [R] Tomar")
		else: j.hud.aviso("La clavé del lado bajo. Sin moverla más." if montana else "Sin sacudir. Se me iba a tapar.")

func usar(mano:RigidBody3D):
	if mano!=mate: return
	if tapada:
		tapada = false
		movido = 0.0
		j.sonido.play_fx("bombilla",mate.global_position)
		j.hud.aviso("La destapé moviéndola un poquito. Mal hecho, pero salía.")
	elif cebado and not puesta: j.hud.aviso("Sin bombilla no se podía tomar.")
	elif cebado: _tomar()
	elif cargado and not puesta and not montana:
		montana = true
		o.sacudir(.8)
		j.sonido.play_fx("sacudir",mate.global_position)
		j.hud.aviso("Tapé con la mano, sacudí y lo incliné. La montañita.")
	_mostrar()

func _cebar(fuente:String):
	if not puesta:
		j.hud.aviso("Le faltaba la bombilla." if cargado else "Le faltaba yerba.")
		return
	if cebado:
		j.hud.aviso("Ya estaba cebado.  [R] Tomar")
		return
	var agua := pava_agua if fuente=="pava" else termo_agua
	var temp := pava_temp if fuente=="pava" else termo_temp
	if agua<.04:
		j.hud.aviso("La pava estaba vacía. La llenaba en la pileta." if fuente=="pava" else "El termo estaba vacío. Lo llenaba con la pava.")
		return
	if fuente=="pava": pava_agua = maxf(0.0,pava_agua-.04)
	else: termo_agua = maxf(0.0,termo_agua-.04)
	cebado = true
	cebado_temp = temp
	j.sonido.play_fx("cebar",mate.global_position)
	if temp>=93.0 and not quemado:
		quemado = true
		j.hud.aviso("Uh. El agua estaba hirviendo. Quemé la yerba.",4.0)
	elif temp<55.0:
		j.hud.aviso("El agua estaba tibia.")
	if not montana and randf()<.4: tapada = true

func _tomar():
	o.sorbo = 1.25
	j.sonido.play_fx("sorbo",mate.global_position)
	if tapada:
		j.hud.aviso("No salía nada. Se había tapado la bombilla.  [R]")
		return
	cebado = false
	cebadas += 1
	get_tree().create_timer(.85).timeout.connect(func(): j.sonido.play_fx("sorbo_fin",mate.global_position))
	var frase:String = RICO[_rico%RICO.size()]
	_rico += 1
	if quemado: frase = "Amargo. La yerba quemada no se arregla."
	elif cebado_temp<55.0: frase = "Tibio. Así no se puede."
	elif cebadas==1: frase = "El primero, amargo. Como siempre."
	elif cebadas>=14: frase = "Lavadísimo. Había que cambiar la yerba."
	elif cebadas>=10: frase = "Ya estaba lavado."
	j.hud.aviso(frase)
	if cebadas==4 and not diego:
		diego = true
		get_tree().create_timer(3.5).timeout.connect(func():
			j.sonido.play_fx("sms",j.nico.cam.global_position)
			j.hud.aviso("SMS  Diego:  ¿estás tomando mate solo a las 3 de la mañana? jaja",5.5))

func _vaciar(salida:Vector3):
	cargado = false
	montana = false
	cebado = false
	tapada = false
	quemado = false
	sucio = true
	cebadas = 0
	if puesta:
		puesta = false
		if salida==Vector3.INF: _bombilla_pendiente = true
		else: _soltar_bombilla(salida)

func _prestar():
	prestado = true
	o.soltar(false)
	mate.hide()
	mate.freeze = true
	mate.collision_layer = 0
	j.hud.aviso("—Gracias, maestro.",3.0)
	await get_tree().create_timer(7.0).timeout
	if not prestado: return
	prestado = false
	var cam:Camera3D = j.nico.cam
	mate.collision_layer = o.CAPA
	mate.collision_mask = 1|o.CAPA
	mate.freeze = false
	mate.show()
	puesta = false
	_soltar_bombilla(LAVABO)
	_mostrar()
	# Me lo pone en la mano. Si la tengo ocupada, lo deja derecho en el mostrador.
	if o.mano==null:
		mate.global_transform = Transform3D(Basis.IDENTITY,cam.global_position-cam.global_basis.z*.6+Vector3.DOWN*.15)
		o.agarrar(mate)
	else:
		o.reponer(mate)
	j.sonido.play_fx("soltar",mate.global_position)
	j.hud.aviso("Me lo devolvió lleno. No había tomado. ¿Y la bombilla?",5.5)

func _correr_agua(segundos:float):
	_canilla_t = segundos
	_chorro.show()
	if not _canilla.playing: _canilla.play()

## Llamado por los objetos cuando el mate se mueve en la mano o choca.
func al_rotar(delta:Vector2):
	if not puesta or not cargado: return
	movido += delta.length()*.0085
	if movido>4.0 and not tapada:
		tapada = true
		j.hud.aviso("Moví la bombilla. Se iba a tapar.")

func al_golpear(fuerza:float):
	if fuerza>2.5 and cargado:
		_vaciar(Vector3.INF)
		j.hud.aviso("Volcó la yerba por todos lados. Había que enjuagarlo.")
		_mostrar()

# Un mate acostado no puede seguir lleno: se vuelca la yerba.
func _volcado():
	if mate==o.mano or mate.freeze or not mate.visible or mate.linear_velocity.length()>.25: return
	if _bombilla_pendiente:
		_bombilla_pendiente = false
		_soltar_bombilla(mate.global_position+Vector3(0,.04,.1))
	if cargado and mate.global_basis.y.y<.34:
		_vaciar(Vector3.INF)
		j.hud.aviso("Se volcó el mate. Yerba por todos lados.")
		_mostrar()

## Lo que se pierde (bajo el piso, metido en un mueble o arriba del techo) vuelve a su lugar.
func _rescatar(paso:float):
	var cosas:Array[RigidBody3D] = [mate,termo,yerba,pava]
	if not puesta: cosas.append(bombilla)
	for b in cosas:
		if b==o.mano or b.freeze or not b.visible: continue
		var y := b.global_position.y
		var lejos := Vector2(b.global_position.x,b.global_position.z).length()>60.0
		if y< -.3 or y>3.3 or lejos or _dentro(b):
			b.set_meta("perdido",float(b.get_meta("perdido",0.0))+paso)
		else:
			b.set_meta("perdido",0.0)
			continue
		if y< -.3 or lejos or float(b.get_meta("perdido"))>=1.5: volver(b)

func _dentro(b:RigidBody3D) -> bool:
	var consulta := PhysicsPointQueryParameters3D.new()
	consulta.position = b.global_position
	consulta.collision_mask = 1
	return not get_world_3d().direct_space_state.intersect_point(consulta,1).is_empty()

func volver(b:RigidBody3D):
	b.set_meta("perdido",0.0)
	if b==pava: _apoyar_pava()
	else: o.reponer(b)
	if j.dev: j.dev.anotar("Mate  /  vuelve "+o.nombre(b))

func _physics_process(dt:float):
	if en_anafe and not pava.freeze: en_anafe = false
	if not en_anafe and pava!=o.mano: _pava_sobre_anafe()
	var hirviendo := en_anafe and anafe
	if hirviendo and pava_agua>0.0:
		pava_temp = minf(100.0,pava_temp+dt*2.4)
	else:
		pava_temp = move_toward(pava_temp,18.0,dt*.12)
	var rebalsa := hirviendo and pava_temp>=99.0 and pava_agua>0.0
	if rebalsa: _rebalsar(dt)
	if hirviendo and pava_agua<=0.0 and not _vacia_avisada:
		_vacia_avisada = true
		if secada:
			j.sonido.play_fx("pava_chirrido",ANAFE+Vector3.UP*.05)
			j.hud.aviso("Se secó la pava. Olía a fierro quemado. Había que apagar el anafe.",4.5)
		else: j.hud.aviso("La pava estaba vacía en el fuego. Había que llenarla en la pileta.")
	termo_temp = move_toward(termo_temp,18.0,dt*.012)
	# El burbujeo depende del fuego: sacada del anafe, la pava se calma en unos segundos.
	var meta := clampf((pava_temp-55.0)/40.0,0.0,1.0) if hirviendo and pava_agua>0.0 else 0.0
	_burbujeo = move_toward(_burbujeo,meta,dt*(.5 if meta>_burbujeo else .3))
	_bucle(_hervor,_burbujeo>.01,lerpf(-34.0,-9.0,_burbujeo))
	_bucle(_borbotones,rebalsa,j.sonido.GAIN.pava_borbotones)
	_bucle(_silbido,hirviendo and pava_temp>=96.0 and pava_agua>0.0,-14.0)
	_bucle(_seca,hirviendo and pava_agua<=0.0,j.sonido.GAIN.pava_seca)
	_vapor.emitting = pava_temp>70.0 and pava_agua>0.0
	_vapor_fuerte.emitting = hirviendo and pava_temp>=96.0 and pava_agua>0.0
	_gotas.emitting = rebalsa
	_gotas_tapa.emitting = rebalsa
	if _canilla_t>0.0:
		_canilla_t -= dt
		if _canilla_t<=0.0:
			_canilla.stop()
			_chorro.hide()
	_volcado()
	_revisar -= dt
	if _revisar<=0.0:
		_revisar = .5
		_rescatar(.5)

func _bucle(sonido:AudioStreamPlayer3D, suena:bool, db:float):
	if suena:
		if not sonido.playing: sonido.play()
		sonido.volume_db = db
	elif sonido.playing: sonido.stop()

# Hierve a borbotones: escupe agua por el pico y la tapa, chirría en el anafe y deja un charco.
func _rebalsar(dt:float):
	var antes := pava_agua
	pava_agua = maxf(0.0,pava_agua-dt*GASTO_HERVOR)
	derramado += antes-pava_agua
	if pava_agua<=0.0: secada = true
	if not _charco:
		var pico := pava.global_position+pava.global_basis.x*.17
		var lugar := Vector3(clampf(pico.x,.62,2.28),MESADA_Y,clampf(pico.z,4.48,4.88))
		_charco = g.mancha(self,lugar,Vector2.ONE,"#4f6670","barro",3,randf()*TAU)
	var r := minf(.36,.07+derramado*1.1)
	_charco.scale = Vector3(r,1.0,r)
	_chirrido_t -= dt
	if _chirrido_t<=0.0:
		_chirrido_t = randf_range(1.1,2.8)
		j.sonido.play_fx("pava_chirrido",ANAFE+Vector3.UP*.03)

# La pava dejada con Q sobre el anafe queda puesta, igual que con E.
func _pava_sobre_anafe():
	if pava.freeze or not pava.visible: return
	var p := pava.global_position
	if Vector2(p.x-ANAFE.x,p.z-ANAFE.z).length()>.17 or p.y<ANAFE.y or p.y>ANAFE.y+.22: return
	if pava.linear_velocity.length()>.4 or pava.global_basis.y.y<.9: return
	_apoyar_pava(o._yaw(pava.global_basis))

func resumen() -> String:
	var estado := "vacío"
	if cargado: estado = "con yerba" + (", montañita" if montana else "") + (", bombilla" if puesta else "")
	if sucio: estado = "sucio"
	if cebado: estado += ", cebado"
	if tapada: estado += ", TAPADO"
	if quemado: estado += ", quemado"
	if not puesta and cargado: estado += ", sin bombilla"
	return "Mate  %s  ·  cebadas %d\nPava  %d %%  %.0f °C%s%s  ·  Anafe %s\nTermo  %d %%  %.0f °C" % [estado,cebadas,roundi(pava_agua*100),pava_temp," en el anafe" if en_anafe else "",", seca" if secada and pava_agua<=0.0 else "","prendido" if anafe else "apagado",roundi(termo_agua*100),termo_temp]

func calentar():
	pava_agua = maxf(pava_agua,1.0)
	secada = false
	_vacia_avisada = false
	pava_temp = 82.0
	termo_agua = 1.0
	termo_temp = 82.0

## Pasó una hora con Nico tomando café atrás del mostrador. El anafe se apagó (lo apagó él,
## medio dormido), la pava quedó tibia y por la mitad, el termo se enfrió y el mate se secó.
## Devuelve true si el anafe estaba prendido, para que Nico lo recuerde.
func envejecer() -> bool:
	var prendido := anafe
	anafe = false
	if prendido and en_anafe:
		pava_agua = minf(pava_agua,.5)
		pava_temp = 41.0
	else: pava_temp = 18.0
	_vacia_avisada = false
	secada = secada and pava_agua<=0.0
	_burbujeo = 0.0
	termo_temp = maxf(18.0,termo_temp-30.0)
	if cebado:
		cebado = false
		cebado_temp = 0.0
	_mostrar()
	return prendido
