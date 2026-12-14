extends SceneTree
## El mate que no se traba: bombilla, tapada, préstamo, vuelcos, rescates, giro en la mano y la pava que hierve.
## Desde la 0.7 también se toma de verdad: sorbos, agua que baja, yerba que se lava, armar otro y guardado.
var fallos := 0
var j
var o
var m

func _initialize():
	call_deferred("ejecutar")

func verificar(ok:bool,detalle:String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ",detalle)

func tecla(k:Key,apretada:=true,shift:=false):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = apretada
	e.shift_pressed = shift
	j._input(e)

func rueda(arriba:bool,shift:bool):
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_WHEEL_UP if arriba else MOUSE_BUTTON_WHEEL_DOWN
	e.pressed = true
	e.shift_pressed = shift
	j._input(e)

func boton(b:MouseButton,apretado:bool):
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = apretado
	j._input(e)

func cuadros(n:int):
	for i in n: await physics_frame

func segundos(t:float):
	await create_timer(t).timeout

func mirar(desde:Vector3,hacia:Vector3):
	var n = j.nico
	n.position = desde
	n.velocity = Vector3.ZERO
	var rumbo:Vector3 = hacia-(desde+Vector3.UP*n.altura)
	n.rotation.y = atan2(-rumbo.x,-rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y,Vector2(rumbo.x,rumbo.z).length()),0,0)
	await cuadros(2)
	j.blanco = n.apuntar(o.mano)

func area(id:String) -> Area3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id")==id: return a
	return null

func inclinacion(b:Node3D) -> float:
	return rad_to_deg(b.global_basis.y.angle_to(Vector3.UP))

func rumbo(b:Node3D) -> float:
	return o._yaw(b.global_basis)

func de_nuevo():
	o.reiniciar()
	m.reiniciar()
	await cuadros(4)

func suena(id:String) -> bool:
	for n in j.sonido.get_children():
		if n is AudioStreamPlayer3D and n.playing and n.stream and n.stream.resource_path.ends_with(id+".wav"): return true
	return false

func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	o = j.objetos
	m = j.mate
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await segundos(2.2)

	# Al empezar nada está perdido ni metido en un mueble.
	for b in [m.mate,m.termo,m.yerba,m.pava]: verificar(not m._dentro(b),"%s no arranca dentro de un mueble" % o.nombre(b))

	# Bug: vaciar en el tacho tiraba la bombilla al hueco entre la mesada y el tacho, fuera de alcance.
	await mirar(Vector3(.37,.02,3.25),m.mate.global_position)
	j.usar(m.mate)
	await mirar(Vector3(2.62,.02,3.75),m.TACHO+Vector3.UP*.5)
	tecla(KEY_E)
	verificar(not m.cargado and m.bombilla.visible,"vaciar deja la bombilla suelta")
	await segundos(1.2)
	verificar(m.bombilla.global_position.y>.9,"la bombilla queda sobre la mesada (y %.2f)" % m.bombilla.global_position.y)
	tecla(KEY_Q)
	await cuadros(10)
	await mirar(Vector3(2.3,.02,3.85),m.bombilla.global_position)
	verificar(j.blanco==m.bombilla,"la bombilla se alcanza desde el pasillo, vi "+str(j.blanco))
	# Con el mate en la mano también se puede poner la bombilla y echar yerba mirando el objeto.
	await de_nuevo()
	m._vaciar(m.BOMBILLA_MESADA)
	m.sucio = false
	o.agarrar(m.mate)
	verificar(m.accion(m.mate,m.yerba)=="Echar yerba","con el mate en la mano, mirar la yerba ofrece echarla")
	m.ejecutar(m.mate,m.yerba)
	verificar(m.cargado,"echar yerba con el mate en la mano")
	verificar(m.accion(m.mate,m.bombilla)=="Poner la bombilla","con el mate en la mano, mirar la bombilla ofrece ponerla")
	m.ejecutar(m.mate,m.bombilla)
	verificar(m.puesta and not m.bombilla.visible and o.mano==m.mate,"poner la bombilla con el mate en la mano")
	# Cebar con la pava en el anafe siempre se ofrece; si falta algo, se explica.
	m.puesta = false
	verificar(m.accion(m.mate,m.pava)=="Cebar con la pava","ofrecer cebar aunque falte la bombilla")
	m.puesta = true

	# Bug: destapar la bombilla no reiniciaba el movimiento y se volvía a tapar al primer giro.
	await de_nuevo()
	o.agarrar(m.mate)
	o.mirando = true
	for i in 30: o.rotar(Vector2(0,20))
	verificar(m.tapada,"girar mucho tapa la bombilla")
	tecla(KEY_R)
	verificar(not m.tapada,"R destapa")
	o.rotar(Vector2(0,20))
	verificar(not m.tapada,"un giro más no la vuelve a tapar")
	o.mirando = false

	# Cebar con la pava o el termo vacíos avisa y no ceba.
	m.pava_agua = 0.0
	m._cebar("pava")
	verificar(not m.cebado and j.hud.texto.text.contains("pileta"),"cebar con la pava vacía")
	m.termo_agua = 0.02
	m._cebar("termo")
	verificar(not m.cebado and j.hud.texto.text.contains("termo"),"cebar con el termo vacío")
	m.pava_agua = .05
	m._cebar("pava")
	verificar(m.cebado and m.pava_agua>=0.0,"cebar con lo último de la pava (%.2f)" % m.pava_agua)

	# Bug: el mate prestado volvía sin bombilla pero ofrecía Tomar, y caía al piso.
	await de_nuevo()
	await mirar(Vector3(.37,.02,3.25),m.mate.global_position)
	o.agarrar(m.mate)
	m.cebado = true
	m._prestar()
	verificar(not m.mate.visible and o.mano==null,"prestar el mate")
	await segundos(7.4)
	verificar(m.mate.visible and o.mano==m.mate,"me devuelve el mate en la mano")
	verificar(m.bombilla.visible and m.bombilla.global_position.distance_to(m.LAVABO)<.4,"la bombilla aparece en el baño")
	verificar(m.uso(m.mate)!="Tomar","sin bombilla no ofrece tomar")
	tecla(KEY_R)
	verificar(m.cebado,"R sin bombilla no toma")
	await mirar(Vector3(.37,.02,3.25),Vector3(.37,.98,2.3))
	tecla(KEY_Q)
	await segundos(.8)
	await mirar(Vector3(10.3,.02,-2.3),m.bombilla.global_position)
	verificar(j.blanco==m.bombilla,"la bombilla del baño se alcanza, vi "+str(j.blanco)+" en "+str(m.bombilla.global_position))
	o.agarrar(m.bombilla)
	m.ejecutar(m.bombilla,m.mate)
	verificar(m.puesta and m.cebado,"poner la bombilla al mate devuelto: "+m.resumen()+" "+j.hud.texto.text)
	o.agarrar(m.mate)
	verificar(m.uso(m.mate)=="Tomar","con bombilla vuelve a ofrecer tomar")
	# Bug: reiniciar con el mate prestado lo dejaba sin colisión ni física.
	m._prestar()
	m.reiniciar()
	await cuadros(3)
	verificar(m.mate.visible and m.mate.collision_layer==o.CAPA and not m.mate.freeze and not m.prestado,"reiniciar con el mate prestado")
	await segundos(7.4)
	verificar(o.mano!=m.mate,"el préstamo cortado no devuelve otro mate")

	# Bug: Q después de girarlo dejaba el mate acostado y rodaba del mostrador.
	await de_nuevo()
	await mirar(Vector3(.37,.02,3.25),m.mate.global_position)
	tecla(KEY_E)
	boton(MOUSE_BUTTON_RIGHT,true)
	for i in 12:
		var mov := InputEventMouseMotion.new()
		mov.screen_relative = Vector2(14,22)
		j._input(mov)
		await physics_frame
	boton(MOUSE_BUTTON_RIGHT,false)
	m.tapada = false
	await cuadros(10)
	verificar(inclinacion(m.mate)>20.0,"girado en la mano (%.0f°)" % inclinacion(m.mate))
	await mirar(Vector3(.37,.02,3.25),Vector3(.2,.98,2.2))
	var antes := rumbo(m.mate)
	# Q llega en un cuadro de proceso, como en el juego, no dentro del paso de física.
	await process_frame
	tecla(KEY_Q)
	await segundos(1.0)
	verificar(inclinacion(m.mate)<4.0,"Q deja el mate derecho (%.0f°)" % inclinacion(m.mate))
	verificar(m.mate.global_position.y>.98 and m.mate.global_position.z<2.62,"Q lo apoya en el mostrador que miro (%s)" % str(m.mate.global_position))
	verificar(absf(angle_difference(antes,rumbo(m.mate)))<.15,"Q respeta el rumbo")
	verificar(m.cargado and m.puesta,"dejarlo con cuidado no vuelca")

	# Un mate acostado no queda lleno: se vuelca y la bombilla aparece al lado.
	await de_nuevo()
	m.mate.global_transform = Transform3D(Basis(Vector3.BACK,PI/2),Vector3(.37,1.05,2.3))
	await segundos(1.2)
	verificar(not m.cargado and m.sucio,"el mate acostado se vuelca")
	verificar(m.bombilla.visible and m.bombilla.global_position.distance_to(m.mate.global_position)<.35,"la bombilla queda al lado del mate")

	# La pava dejada con Q sobre el anafe queda puesta.
	await de_nuevo()
	o.agarrar(m.pava)
	await cuadros(3)
	verificar(not m.en_anafe,"levantar la pava")
	await mirar(Vector3(.95,.02,3.6),m.ANAFE)
	m.pava.global_position = m.ANAFE+Vector3.UP*.16
	tecla(KEY_Q)
	await segundos(.8)
	verificar(m.en_anafe,"Q sobre el anafe apoya la pava")

	# Red de seguridad: lo perdido vuelve al mostrador.
	await de_nuevo()
	var inicio:Vector3 = o._inicio[m.mate].origin
	m.mate.global_position = Vector3(.37,-.6,2.9)
	m.mate.linear_velocity = Vector3.ZERO
	await segundos(.8)
	verificar(m.mate.global_position.distance_to(inicio)<.2,"bajo el piso vuelve al mostrador")
	m.mate.global_position = Vector3(-1.0,.5,2.13)
	m.mate.freeze = true
	await cuadros(2)
	m.mate.freeze = false
	verificar(m._dentro(m.mate),"metido en el mostrador cuenta como perdido")
	await segundos(2.4)
	verificar(not m._dentro(m.mate) and m.mate.global_position.y>-.1,"metido en un mueble no queda adentro "+str(m.mate.global_position))
	m.bombilla.show()
	m.puesta = false
	m._soltar_bombilla(Vector3(1.0,-.8,3.2))
	await segundos(.8)
	verificar(m.bombilla.global_position.y>.9,"la bombilla perdida vuelve")
	m.pava.freeze = false
	m.pava.global_position = Vector3(1.0,-.7,3.3)
	await segundos(.8)
	verificar(m.en_anafe,"la pava perdida vuelve al anafe")

	# Bug: trabado detrás del mostrador, el mate se soltaba de golpe. Ahora vuelve a la mano.
	await de_nuevo()
	await mirar(Vector3(.37,.02,3.25),m.mate.global_position)
	tecla(KEY_E)
	await cuadros(10)
	j.nico.rotation.y = 0.0
	j.nico.cam.rotation.x = 0.0
	m.mate.global_position = Vector3(.37,.45,1.45)
	m.mate.linear_velocity = Vector3.ZERO
	await segundos(.8)
	verificar(o.mano==m.mate,"no se suelta trabado")
	verificar(m.mate.global_position.distance_to(j.nico.cam.global_position)<1.0,"vuelve a la mano (%.2f m)" % m.mate.global_position.distance_to(j.nico.cam.global_position))
	verificar(m.cargado,"trabado no vuelca la yerba")

	# Girar sin inspeccionar: Z y X sobre el eje vertical, Shift+Rueda de a quince grados, T endereza.
	await mirar(Vector3(.37,.02,3.25),Vector3(.37,1.0,2.3))
	await cuadros(15)
	verificar(inclinacion(m.mate)<5.0,"el mate se lleva derecho (%.0f°)" % inclinacion(m.mate))
	j.pista()
	verificar(j.hud.prompt.text.contains("Z X  Girar") and j.hud.prompt.text.contains("T  Enderezar"),"la ayuda muestra el giro: "+j.hud.prompt.text)
	antes = rumbo(m.mate)
	tecla(KEY_Z)
	await segundos(.5)
	tecla(KEY_Z,false)
	await cuadros(15)
	var giro := angle_difference(antes,rumbo(m.mate))
	verificar(giro>.6,"Z gira a la izquierda (%.2f rad)" % giro)
	verificar(o.girando==0.0,"soltar Z corta el giro")
	verificar(inclinacion(m.mate)<5.0,"girando sigue derecho")
	antes = rumbo(m.mate)
	tecla(KEY_X)
	await segundos(.3)
	tecla(KEY_X,false)
	await cuadros(15)
	verificar(angle_difference(antes,rumbo(m.mate))< -.3,"X gira a la derecha")
	antes = rumbo(m.mate)
	rueda(true,true)
	await cuadros(15)
	verificar(absf(angle_difference(antes,rumbo(m.mate))-PI/12)<.05,"Shift+Rueda gira quince grados")
	var lejos:float = o.distancia
	rueda(true,false)
	verificar(o.distancia<lejos,"la rueda sola sigue acercando")
	boton(MOUSE_BUTTON_RIGHT,true)
	for i in 10:
		var mov := InputEventMouseMotion.new()
		mov.screen_relative = Vector2(0,25)
		j._input(mov)
		await physics_frame
	boton(MOUSE_BUTTON_RIGHT,false)
	m.tapada = false
	await cuadros(10)
	verificar(inclinacion(m.mate)>20.0,"inclinado con el mouse")
	tecla(KEY_T)
	await cuadros(20)
	verificar(inclinacion(m.mate)<5.0,"T lo endereza (%.0f°)" % inclinacion(m.mate))
	await foto("mate_girando")
	tecla(KEY_Q)
	await cuadros(5)
	# El termo y la pava también conservan el rumbo al dejarlos con Q.
	for b in [m.termo,m.pava]:
		await de_nuevo()
		await mirar(Vector3(b.global_position.x,.02,b.global_position.z+.95),b.global_position)
		o.agarrar(b)
		await cuadros(8)
		tecla(KEY_X)
		await segundos(.4)
		tecla(KEY_X,false)
		await cuadros(10)
		await mirar(j.nico.position,Vector3(b.global_position.x,.95,b.global_position.z-.3))
		await cuadros(8)
		antes = rumbo(b)
		await process_frame
		tecla(KEY_Q)
		await segundos(.8)
		verificar(inclinacion(b)<4.0 and absf(angle_difference(antes,rumbo(b)))<.15,"%s queda derecho y con su rumbo (%.0f°, %.2f rad)" % [o.nombre(b),inclinacion(b),angle_difference(antes,rumbo(b))])
	# Algo que no se para conserva el giro que le di.
	await de_nuevo()
	var atado:RigidBody3D = o.lista.filter(func(b): return b.get_meta("id")=="atado")[0]
	await mirar(Vector3(1.38,.02,2.9),atado.global_position)
	o.agarrar(atado)
	await cuadros(8)
	tecla(KEY_Z)
	await segundos(.6)
	tecla(KEY_Z,false)
	await cuadros(12)
	antes = rumbo(atado)
	tecla(KEY_Q)
	await segundos(1.0)
	verificar(absf(angle_difference(antes,rumbo(atado)))<.3,"el atado conserva el giro (%.2f rad)" % angle_difference(antes,rumbo(atado)))
	# La ayuda de pausa menciona el giro.
	var ayuda := false
	for n in j.hud.menu.get_children():
		if n is Label and n.text.contains("Enderezar") and n.text.contains("Girar"): ayuda = true
	verificar(ayuda,"la pausa explica cómo girar")

	# La pava: hierve con sonido, escupe agua, deja un charco, pierde agua y se seca.
	await de_nuevo()
	verificar(j.sonido.GAIN.has("pava_borbotones") and j.sonido.RADIOS.has("pava_chirrido"),"sonidos de la pava registrados")
	for s in [m._hervor,m._silbido,m._borbotones,m._seca]:
		verificar(s.stream!=null and s.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD,"%s carga y hace bucle" % s.stream.resource_path if s.stream else "falta un bucle de la pava")
	o.agarrar(m.pava)
	await cuadros(2)
	m.ejecutar(m.pava,area("pileta"))
	m.ejecutar(m.pava,area("anafe"))
	m.ejecutar(null,area("anafe"))
	verificar(m.en_anafe and m.anafe and m.pava_agua>.99,"pava llena en el anafe prendido")
	for i in 36: m._physics_process(1.0)
	verificar(m.pava_temp>=99.0,"hierve (%.0f °C)" % m.pava_temp)
	await cuadros(4)
	verificar(m._hervor.playing and m._silbido.playing and m._borbotones.playing,"hervor, silbido y borbotones suenan")
	verificar(m._hervor.volume_db>-15.0 and m._hervor.unit_size>=2.0,"el hervor se oye desde la caja (%.0f dB)" % m._hervor.volume_db)
	verificar(m._gotas.emitting and m._gotas_tapa.emitting and m._vapor_fuerte.emitting,"escupe gotas y más vapor")
	verificar(m._charco!=null,"aparece el charco en la mesada")
	var chico:float = m._charco.scale.x
	var agua:float = m.pava_agua
	for i in 30: m._physics_process(1.0)
	verificar(m._charco.scale.x>chico+.05,"el charco crece (%.2f a %.2f)" % [chico,m._charco.scale.x])
	verificar(m.pava_agua<agua-.1,"baja el agua (%.2f)" % m.pava_agua)
	verificar(absf(m._charco.global_position.y-m.MESADA_Y)<.01,"el charco está sobre la mesada")
	await mirar(Vector3(1.3,.02,3.55),m.ANAFE+Vector3(.3,0,0))
	j.poner_pausa(false)
	await segundos(1.0)
	m._chirrido_t = .01
	await cuadros(3)
	verificar(suena("pava_chirrido"),"chirría el agua en el anafe")
	verificar(m._chirrido_t>1.0,"el chirrido se repite cada un rato")
	await foto("pava_hirviendo")
	# Sacada del fuego se calma en segundos, no en minutos.
	o.agarrar(m.pava)
	await cuadros(3)
	for i in 5: m._physics_process(1.0)
	await cuadros(2)
	verificar(not m._hervor.playing and not m._borbotones.playing and not m._silbido.playing,"fuera del fuego deja de hervir")
	verificar(not m._gotas.emitting,"fuera del fuego no escupe")
	m.ejecutar(m.pava,area("anafe"))
	# Se seca: otro sonido y Nico lo comenta.
	m.pava_agua = .02
	m.pava_temp = 100.0
	for i in 8: m._physics_process(1.0)
	await cuadros(3)
	verificar(m.secada and m.pava_agua==0.0,"la pava se seca")
	verificar(m._seca.playing and not m._hervor.playing and not m._borbotones.playing,"la pava seca suena distinto")
	verificar(j.hud.texto.text.contains("Se secó"),"Nico comenta la pava seca: "+j.hud.texto.text)
	verificar(m.resumen().contains("seca"),"el panel muestra la pava seca")
	m.ejecutar(null,area("anafe"))
	await cuadros(3)
	verificar(not m._seca.playing,"apagar el anafe calla la pava seca")
	m.reiniciar()
	verificar(m._charco==null and not m.secada and m.derramado==0.0,"reiniciar limpia el charco")

	await tomar_y_lavar()

	print("Mate · fallos ",fallos)
	j.sonido.apagar()
	await segundos(.2)
	quit(0 if fallos==0 else 1)

## El mate de punta a punta: se toma de a sorbos, se lava, se tira y se arma otro.
func tomar_y_lavar():
	await de_nuevo()
	verificar(j.sonido.GAIN.has("mate_vacio") and j.sonido.RADIOS.has("mate_sorbo0") and j.sonido.canal_de("mate_sorbo0")=="Efectos","sonidos del mate registrados")
	for id in ["mate_sorbo0","mate_sorbo1","mate_sorbo2","mate_sorbo3","mate_vacio"]:
		verificar(ResourceLoader.exists("res://sonidos/"+id+".wav"),"existe "+id)
	# El mate de Sergio arranca armado, sin tapa: se ve la yerba y se puede tomar apenas se ceba.
	verificar(m.cargado and m.puesta and not m.lavado() and not m.cebado,"el mate arranca listo para cebar: "+m.resumen())
	verificar(m._yerba_vis.visible and m._yerba_vis.mesh.get_surface_count()>0,"la yerba se ve por la boca")
	var cima := -1.0
	for v in m._yerba_vis.mesh.get_faces(): cima = maxf(cima,v.y)
	verificar(cima<.039 and cima>.03,"la montañita no tapa la boca (%.3f)" % cima)
	for c in m.mate.get_children():
		if c is MeshInstance3D and c.mesh is CylinderMesh and c.position.y>.03 and c!=m._agua_vis: verificar(false,"sigue habiendo una tapa sobre la boca")
	# Sin cebar, R explica y la ayuda dice qué falta.
	await mirar(Vector3(.37,.02,3.25),m.mate.global_position)
	tecla(KEY_E)
	await cuadros(3)
	verificar(o.mano==m.mate,"agarrar el mate")
	await mirar(Vector3(.37,.02,3.25),Vector3(.37,.6,1.2))
	j.pista()
	verificar(j.hud.prompt.text.contains("cebalo con el termo"),"la ayuda pide cebar: "+j.hud.prompt.text)
	tecla(KEY_R)
	verificar(j.hud.texto.text.contains("vacío") and not m.cebado,"R sin agua avisa: "+j.hud.texto.text)
	# Cebar con el termo mirándolo, con la tecla de siempre.
	var termo:float = m.termo_agua
	m.termo_temp = 80.0
	await mirar(Vector3(.6,.02,3.0),m.termo.global_position)
	verificar(j.blanco==m.termo and j.hud.prompt.text.contains("[E]  Cebar"),"mirar el termo con el mate ofrece cebar: "+j.hud.prompt.text)
	tecla(KEY_E)
	verificar(m.cebado and m.cebadas==3,"cebar con el termo: "+m.resumen())
	verificar(m.sorbos>=3 and m.sorbos<=5 and m.sorbos==m.sorbos_cebada,"cada cebada da de 3 a 5 sorbos (%d)" % m.sorbos)
	verificar(m.termo_agua<termo,"el termo se gasta (%.2f)" % m.termo_agua)
	verificar(m._agua_vis.visible and m._yerba_vis.mesh.get_surface_count()==2,"se ve el agua y la yerba mojada")
	j.pista()
	verificar(j.hud.prompt.text.contains("[R]  Tomar"),"ofrece tomar: "+j.hud.prompt.text)
	await segundos(1.5)
	var nivel:float = m._agua_y
	verificar(nivel<.033,"la yerba chupa el agua recién cebada (%.3f)" % nivel)
	# Cada sorbo suena y baja el agua, sin avisos en el medio.
	var total:int = m.sorbos
	for i in total-1:
		j.hud.texto.text = "-"
		tecla(KEY_R)
		await cuadros(2)
		verificar(suena("mate_sorbo%d" % i),"suena el sorbo %d" % i)
		verificar(j.hud.texto.text=="-","un sorbo del medio no llena la pantalla de avisos")
		await segundos(1.4)
	verificar(m.cebado and m.sorbos==1,"queda el último sorbo")
	verificar(m._agua_y<nivel-.004,"el agua baja con los sorbos (%.3f a %.3f)" % [nivel,m._agua_y])
	tecla(KEY_R)
	await cuadros(2)
	verificar(suena("mate_vacio"),"el último sorbo suena a mate vacío")
	verificar(not m.cebado and m.sorbos==0 and not m._agua_vis.visible,"el mate quedó vacío")
	verificar(m.uso(m.mate)=="","vacío no ofrece tomar")
	await segundos(1.6)
	# Se lava: cebada tras cebada el verde se apaga y Nico lo dice.
	var verde:Color = m._mat_seca.albedo_color
	m.termo_agua = 1.0
	while m.cebadas<m.LAVADO:
		m.ejecutar(m.mate,m.termo)
		verificar(m.cebado,"cebar la cebada %d" % m.cebadas)
		while m.cebado: m.usar(m.mate)
	verificar(m.lavado() and j.hud.texto.text.contains("Está lavado"),"Nico dice que está lavado: "+j.hud.texto.text)
	var lavada:Color = m._mat_seca.albedo_color
	verificar(lavada.s<verde.s-.2 and lavada.r>verde.r,"la yerba lavada pierde el verde (%s a %s)" % [verde.to_html(false),lavada.to_html(false)])
	verificar(m.termo_agua<1.0-.04*(m.LAVADO-4),"el termo se fue gastando (%.2f)" % m.termo_agua)
	m.ejecutar(m.mate,m.termo)
	verificar(not m.cebado and j.hud.texto.text.contains("tacho"),"lavado no se ceba: "+j.hud.texto.text)
	await mirar(Vector3(.37,.02,3.25),Vector3(.37,.6,1.2))
	verificar(j.hud.prompt.text.contains("Lavado"),"la ayuda pide tirar la yerba: "+j.hud.prompt.text)
	# Vaciar en el tacho, enjuagar y armar otro con yerba nueva.
	await mirar(Vector3(2.62,.02,3.75),m.TACHO+Vector3.UP*.5)
	verificar(j.hud.prompt.text.contains("Vaciar la yerba"),"el tacho ofrece vaciar: "+j.hud.prompt.text)
	tecla(KEY_E)
	verificar(not m.cargado and m.sucio and m.cebadas==0 and not m._yerba_vis.visible,"vaciar el mate lavado")
	await mirar(Vector3(1.95,.02,3.75),m.PILETA+Vector3.UP*.08)
	tecla(KEY_E)
	verificar(not m.sucio,"enjuagarlo")
	m.ejecutar(m.mate,m.yerba)
	verificar(m.cargado and not m.montana,"yerba nueva")
	tecla(KEY_R)
	verificar(m.montana,"tapar y sacudir")
	m.ejecutar(m.mate,m.bombilla)
	verificar(m.puesta,"la bombilla de nuevo")
	m.ejecutar(m.mate,m.termo)
	verificar(m.cebado and m.cebadas==1 and not m.lavado(),"el mate nuevo se ceba: "+m.resumen())
	verificar(m._mat_seca.albedo_color.s>lavada.s+.2,"la yerba nueva vuelve a ser verde")
	tecla(KEY_R)
	# Guardado: el estado vuelve igual y el salto de hora seca el mate cebado.
	var guardado:Dictionary = m.estado()
	m.reiniciar()
	verificar(m.cebadas==2,"reiniciar vuelve al mate de Sergio")
	m.restaurar(guardado)
	verificar(m.cebado and m.cebadas==1 and m.sorbos==guardado.sorbos and m.puesta and m.montana,"restaurar el mate: "+m.resumen())
	verificar(m._agua_vis.visible,"restaurado cebado se ve el agua")
	m.envejecer()
	verificar(not m.cebado and m.sorbos==0 and m.seco and m.cebadas==1,"pasada la hora el mate se secó: "+m.resumen())
	verificar(m._yerba_vis.mesh.get_surface_count()==1,"seca, la yerba ya no brilla")
	m.ejecutar(m.mate,m.termo)
	verificar(m.cebado and not m.seco and m.cebadas==2,"se vuelve a cebar después del salto")
	# Un mate tirado sin bombilla se retoma con la bombilla en la mesada.
	m.reiniciar()
	m._vaciar(Vector3.INF)
	m._bombilla_pendiente = false
	guardado = m.estado()
	m.reiniciar()
	m.restaurar(guardado)
	verificar(not m.cargado and m.sucio and m.bombilla.visible and m.bombilla.global_position.distance_to(m.BOMBILLA_MESADA)<.2,"retomar un mate vacío deja la bombilla en la mesada")
	o.soltar(false)
	m.reiniciar()
	await cuadros(3)

func foto(nombre:String):
	if DisplayServer.get_name()=="headless": return
	j.poner_pausa(false)
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/tn_mate_"+nombre+".png")
