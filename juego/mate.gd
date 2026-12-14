extends Node3D
## El mate de Nico. Se arma, se ceba, se toma y se lava sin depender de la historia.
## La mesada está detrás del mostrador, contra la pared del calendario.

const ANAFE = Vector3(.95,.97,4.68)
const PILETA = Vector3(1.95,.93,4.66)
const TACHO = Vector3(2.62,0,4.68)
const LAVABO = Vector3(9.66,.86,-1.82)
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
var _hervor:AudioStreamPlayer3D
var _silbido:AudioStreamPlayer3D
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
var diego := false
var prestado := false
var _rico := 0

func build(juego, objetos):
	j = juego
	g = juego.g
	o = objetos
	# Mesada, pileta, anafe y tacho.
	g.box(self,Vector3(1.45,.465,4.68),Vector3(1.8,.93,.5),"#6a4a33",true)
	g.box(self,Vector3(1.45,.93,4.68),Vector3(1.84,.03,.54),"#c9c0a8")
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
	_vapor = CPUParticles3D.new()
	pava.add_child(_vapor)
	_vapor.position = Vector3(.14,.06,0)
	_vapor.amount = 14
	_vapor.lifetime = 1.3
	_vapor.direction = Vector3(.3,1,0)
	_vapor.spread = 14
	_vapor.initial_velocity_min = .18
	_vapor.initial_velocity_max = .32
	_vapor.gravity = Vector3.UP*.06
	_vapor.scale_amount_min = .7
	_vapor.scale_amount_max = 1.6
	var nube := SphereMesh.new()
	nube.radius = .02
	nube.height = .04
	nube.radial_segments = 6
	nube.rings = 3
	var blanco := StandardMaterial3D.new()
	blanco.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	blanco.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	blanco.albedo_color = Color(.92,.94,.95,.16)
	nube.material = blanco
	_vapor.mesh = nube
	_vapor.emitting = false
	_hervor = j.sonido.bucle("pava_hervor",pava,-40.0,1.6)
	_silbido = j.sonido.bucle("pava_silbido",pava,-14.0,3.0)
	_canilla = j.sonido.bucle("canilla_chorro",self,-12.0,1.8)
	_canilla.position = PILETA
	reiniciar()

func reiniciar():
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

func _apoyar_pava():
	pava.linear_velocity = Vector3.ZERO
	pava.angular_velocity = Vector3.ZERO
	pava.global_transform = Transform3D(Basis(Vector3.UP,-.4),ANAFE+Vector3.UP*.079)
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
	bombilla.global_position = pos
	bombilla.linear_velocity = Vector3.ZERO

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
	if id=="pava" and en_anafe and tengo=="mate": return "Cebar con la pava" if puesta else ""
	match tengo+">"+id:
		"pava>pileta": return "Llenar la pava"
		"pava>anafe": return "Poner la pava en el anafe"
		"pava>termo": return "Pasar el agua al termo"
		"pava>mate","termo>mate","mate>termo","mate>pava": return "Cebar"
		"yerba>mate": return "Echar yerba"
		"bombilla>mate": return "Poner la bombilla"
		"mate>tacho": return "Vaciar la yerba"
		"mate>pileta": return "Enjuagar el mate"
		"mate>ruben","mate>hombre": return "Convidar un mate" if cebado else ""
	return ""

## Texto para [R], lo que se hace con el objeto en la mano.
func uso(mano:RigidBody3D) -> String:
	if mano!=mate: return ""
	if tapada: return "Acomodar la bombilla"
	if cebado: return "Tomar"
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
			j.hud.aviso("Llené la pava.")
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
		"yerba>mate":
			if cargado: j.hud.aviso("Ya tenía yerba. Primero la tiraba en el tacho.")
			elif sucio: j.hud.aviso("Estaba sucio. Lo enjuagaba antes.")
			else:
				cargado = true
				montana = false
				cebadas = 0
				quemado = false
				j.sonido.play_fx("yerba",mate.global_position)
				j.hud.aviso("Hasta las tres cuartas partes. Ahora tapar y sacudir.  [R]")
		"bombilla>mate":
			if not cargado: j.hud.aviso("Primero la yerba.")
			elif puesta: j.hud.aviso("Ya tenía bombilla.")
			else:
				o.soltar(false)
				_guardar_bombilla()
				puesta = true
				tapada = false
				movido = 0.0
				j.sonido.play_fx("bombilla",mate.global_position)
				j.hud.aviso("La clavé del lado bajo. Sin moverla más." if montana else "Sin sacudir. Se me iba a tapar.")
		"mate>tacho":
			if not cargado:
				j.hud.aviso("Estaba vacío.")
				return
			_vaciar(TACHO+Vector3(-.2,1.0,-.05))
			j.sonido.play_fx("vaciar",TACHO+Vector3.UP*.4)
			j.hud.aviso("Golpecito contra el tacho. Yerba nueva.")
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

func usar(mano:RigidBody3D):
	if mano!=mate: return
	if tapada:
		tapada = false
		j.sonido.play_fx("bombilla",mate.global_position)
		j.hud.aviso("La destapé moviéndola un poquito. Mal hecho, pero salía.")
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
		j.hud.aviso("La pava estaba vacía." if fuente=="pava" else "El termo estaba vacío.")
		return
	if fuente=="pava": pava_agua -= .04
	else: termo_agua -= .04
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
		_soltar_bombilla(salida)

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
	mate.global_position = cam.global_position-cam.global_basis.z*.45+Vector3.DOWN*.15
	mate.collision_layer = o.CAPA
	mate.freeze = false
	mate.show()
	puesta = false
	_soltar_bombilla(LAVABO)
	_mostrar()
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
		_vaciar(mate.global_position+Vector3.UP*.08)
		j.hud.aviso("Volcó la yerba por todos lados.")
		_mostrar()

func _physics_process(dt:float):
	if en_anafe and not pava.freeze: en_anafe = false
	var hirviendo := en_anafe and anafe
	if hirviendo and pava_agua>0.0:
		pava_temp = minf(100.0,pava_temp+dt*2.4)
	else:
		pava_temp = move_toward(pava_temp,18.0,dt*.12)
	if hirviendo and pava_agua<=0.0 and not _vacia_avisada:
		_vacia_avisada = true
		j.hud.aviso("La pava estaba vacía en el fuego. Había que llenarla en la pileta.")
	termo_temp = move_toward(termo_temp,18.0,dt*.012)
	var calor := clampf((pava_temp-55.0)/40.0,0.0,1.0) if pava_agua>0 else 0.0
	if calor>0.0:
		if not _hervor.playing: _hervor.play()
		_hervor.volume_db = lerpf(-34.0,-11.0,calor)
	elif _hervor.playing: _hervor.stop()
	var silba := hirviendo and pava_temp>=96.0 and pava_agua>0
	if silba and not _silbido.playing: _silbido.play()
	elif not silba and _silbido.playing: _silbido.stop()
	_vapor.emitting = pava_temp>70.0 and pava_agua>0
	if _canilla_t>0.0:
		_canilla_t -= dt
		if _canilla_t<=0.0:
			_canilla.stop()
			_chorro.hide()

func resumen() -> String:
	var estado := "vacío"
	if cargado: estado = "con yerba" + (", montañita" if montana else "") + (", bombilla" if puesta else "")
	if sucio: estado = "sucio"
	if cebado: estado += ", cebado"
	if tapada: estado += ", TAPADO"
	if quemado: estado += ", quemado"
	return "Mate  %s  ·  cebadas %d\nPava  %d %%  %.0f °C%s  ·  Anafe %s\nTermo  %d %%  %.0f °C" % [estado,cebadas,roundi(pava_agua*100),pava_temp," en el anafe" if en_anafe else "","prendido" if anafe else "apagado",roundi(termo_agua*100),termo_temp]

func calentar():
	pava_agua = maxf(pava_agua,1.0)
	pava_temp = 82.0
	termo_agua = 1.0
	termo_temp = 82.0
