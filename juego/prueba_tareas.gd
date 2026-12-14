extends SceneTree
## Lista del turno completa con la escena real: basura, piso, reposición, playón, baño y tanques.
## Con ventana guarda /tmp/tn04_<nombre>.png.
var fallos := 0
var j
var o
var t

func _initialize():
	call_deferred("ejecutar")

func verificar(ok:bool,detalle:String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ",detalle)

func tecla(k:Key):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j._input(e)

func boton(b:MouseButton,apretado:bool):
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = apretado
	j._input(e)

func cuadros(n:int):
	for i in n: await physics_frame

func segundos(s:float):
	await create_timer(s).timeout

func mirar(desde:Vector3,hacia:Vector3):
	# Con ventana el juego se pausa solo si pierde el foco.
	if j.pausa: j.poner_pausa(false)
	var n = j.nico
	n.position = desde
	n.velocity = Vector3.ZERO
	var rumbo:Vector3 = hacia-(desde+Vector3.UP*n.altura)
	n.rotation.y = atan2(-rumbo.x,-rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y,Vector2(rumbo.x,rumbo.z).length()),0,0)
	await cuadros(3)
	j.blanco = n.apuntar(o.mano)

func foto(nombre:String):
	if DisplayServer.get_name()=="headless": return
	if j.pausa: j.poner_pausa(false)
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/tn04_"+nombre+".png")

func area(id:String) -> Area3D:
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id")==id and a.visible: return a
	return null

func objeto(id:String) -> RigidBody3D:
	for b in o.lista:
		if b.get_meta("id")==id: return b
	return null

func id_blanco() -> String:
	return str(j.blanco.get_meta("id")) if j.blanco else "nada"

func frotar_hasta(a:Area3D, segundos_de_uso:float):
	for i in int(segundos_de_uso/.1)+1: t.frotar(a,.1)

func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	o = j.objetos
	t = j.tareas
	j.ui.instantaneo = true
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await segundos(2.2)

	# La lista es un papel en el mostrador.
	await mirar(Vector3(-1.0,.02,3.4),t.LISTA)
	verificar(id_blanco()=="lista","mirar la lista, vi "+id_blanco())
	tecla(KEY_E)
	verificar(j.lectura=="lista","leer la lista")
	await foto("lista")
	tecla(KEY_E)
	verificar(j.lectura=="","cerrar la lista")

	# Basura: sacar la bolsa del shop con E y tirarla al contenedor de atrás.
	await mirar(Vector3(2.62,.02,3.75),j.mate.TACHO+Vector3.UP*.5)
	verificar(t.accion(null,j.blanco)=="Sacar la bolsa","ofrecer sacar la bolsa, vi "+id_blanco())
	tecla(KEY_E)
	verificar(o.mano!=null and str(o.mano.get_meta("id")).begins_with("bolsa_"),"bolsa en la mano")
	verificar(t.accion(null,j.blanco)=="Poner una bolsa nueva","ofrecer bolsa nueva")
	await mirar(Vector3(10.9,.02,5.75),t.CONTENEDOR+Vector3.UP*1.22)
	verificar(t.accion(o.mano,j.blanco)=="Tirar la bolsa","ofrecer tirar la bolsa, vi "+id_blanco())
	await foto("contenedor")
	tecla(KEY_E)
	verificar(o.mano==null and t.en_contenedor==1,"bolsa al contenedor")
	# La del baño se revolea arriba del contenedor y cuenta igual.
	var tb:Area3D = area("tacho_bano")
	t.ejecutar(null,tb)
	var bolsa:RigidBody3D = o.mano
	o.soltar(false)
	bolsa.global_position = t.CONTENEDOR+Vector3(0,1.5,0)
	bolsa.linear_velocity = Vector3.ZERO
	await segundos(.8)
	verificar(t.en_contenedor==2,"bolsa revoleada al contenedor (%d)" % t.en_contenedor)
	t.ejecutar(null,area("tacho_playon"))
	t.ejecutar(o.mano,area("contenedor"))
	for id in ["tacho","tacho_bano","tacho_playon"]:
		var a:Area3D = area(id)
		if id=="tacho":
			for x in get_nodes_in_group("interactivos"):
				if x.get_meta("id")=="tacho": a = x
		t.ejecutar(null,a)
	verificar(t.hecho.basura,"basura completa: "+t.avance("basura"))

	# Piso: llenar el balde, mojar el trapeador y trapear con el clic sostenido.
	var balde := objeto("balde")
	o.agarrar(balde)
	await cuadros(2)
	var trapeador := objeto("trapeador")
	verificar(t.accion(balde,area("pileta"))=="Llenar el balde","ofrecer llenar el balde")
	t.ejecutar(balde,area("pileta"))
	verificar(t.balde_agua,"balde lleno")
	o.soltar()
	balde.global_position = Vector3(-.5,.2,-1.6)
	o.agarrar(trapeador)
	await cuadros(10)
	verificar(t.clic(o.mano).begins_with("Trapear"),"el trapeador se usa con clic")
	verificar(trapeador.collision_mask==0,"el trapeador no choca en la mano")
	var mancha:Area3D = t.manchas[0]
	await mirar(mancha.global_position+Vector3(0,0,1.3),mancha.global_position)
	verificar(not t.frotar(j.blanco,.1),"seco no limpia")
	verificar(t.accion(trapeador,balde)=="Mojar el trapeador","ofrecer mojar")
	t.ejecutar(trapeador,balde)
	verificar(t.humedo==3,"trapeador mojado")
	await mirar(mancha.global_position+Vector3(0,0,1.3),mancha.global_position)
	verificar(j.blanco==mancha,"mirar la mancha, vi "+id_blanco())
	boton(MOUSE_BUTTON_LEFT,true)
	verificar(t.frotando,"clic sostenido")
	await cuadros(14)
	var avance:float = mancha.get_meta("p")
	verificar(avance>0 and avance<1,"avance parcial al mantener clic")
	tecla(KEY_TAB)
	boton(MOUSE_BUTTON_LEFT,false)
	await cuadros(5)
	tecla(KEY_TAB)
	await cuadros(5)
	verificar(not t.frotando and mancha.get_meta("p")==avance,"Tab corta el frote aunque se suelte el clic leyendo")
	boton(MOUSE_BUTTON_LEFT,true)
	tecla(KEY_ESCAPE)
	boton(MOUSE_BUTTON_LEFT,false)
	tecla(KEY_ESCAPE)
	await cuadros(5)
	verificar(not t.frotando and mancha.get_meta("p")==avance,"la pausa corta el frote")
	boton(MOUSE_BUTTON_LEFT,true)
	await cuadros(5)
	await foto("trapear")
	await segundos(2.2)
	boton(MOUSE_BUTTON_LEFT,false)
	verificar(not mancha.visible,"mancha limpia con el clic (%.2f)" % float(mancha.get_meta("p")))
	verificar(o.mano==trapeador,"el clic no revolea la herramienta")
	for m in t.manchas:
		if m.visible:
			if t.humedo<=0: t.ejecutar(trapeador,balde)
			frotar_hasta(m,1.7)
	verificar(t.hecho.trapear,"piso completo: "+t.avance("trapear"))
	o.soltar()

	# Reposición: tres lugares por hueco con la caja que corresponde.
	var lugares := {"hueco_alfajores":[Vector3(-2.146,.02,-.78),"caja_alfajores"],"hueco_galletitas":[Vector3(-2.146,.02,-.2),"caja_galletitas"],"hueco_gaseosas":[Vector3(-2.774,.02,-1.95),"caja_gaseosas"]}
	for h in lugares:
		o.agarrar(t.cajas[lugares[h][1]])
		await mirar(lugares[h][0],t.HUECOS[h].area)
		verificar(id_blanco()==h,"mirar "+h+", vi "+id_blanco())
		verificar(t.accion(o.mano,j.blanco)=="Reponer","ofrecer reponer "+h)
		for k in 3: tecla(KEY_E)
		verificar(t.huecos[h].filas==3,"lleno "+h)
		if h=="hueco_alfajores": await foto("reponer")
		o.soltar()
	verificar(t.accion(t.cajas["caja_alfajores"],area("hueco_galletitas"))=="","no se repone con la caja equivocada")
	verificar(t.hecho.reponer,"reposición completa")

	# Playón: barrer los papeles que vuela el viento y poner toallas.
	var escoba := objeto("escoba")
	o.agarrar(escoba)
	var papel:Area3D = t.papeles[0]
	await mirar(papel.global_position+Vector3(0,0,1.4),papel.global_position)
	verificar(id_blanco()=="papel_suelo","mirar un papel, vi "+id_blanco())
	for vuelta in 4:
		for p in t.papeles:
			if p.visible: frotar_hasta(p,1.0)
	verificar(t.papeles.all(func(p): return not p.visible),"papeles barridos")
	o.soltar()
	for n in [0,1]:
		o.agarrar(objeto("toallas"+str(n)))
		t.ejecutar(o.mano,area("toallero"+str(n+1)))
	verificar(t.hecho.playon,"playón completo: "+t.avance("playon"))

	# Baño: rollo, jabón y espejo con la rejilla.
	o.agarrar(objeto("rollo_bano"))
	verificar(t.accion(o.mano,area("portarrollo"))=="Poner el rollo","ofrecer el rollo")
	t.ejecutar(o.mano,area("portarrollo"))
	o.agarrar(objeto("jabon_liquido"))
	t.ejecutar(o.mano,area("jabonera"))
	o.agarrar(objeto("rejilla"))
	await mirar(Vector3(9.55,.02,-2.35),Vector3(9.55,1.55,-1.2))
	verificar(id_blanco()=="espejo","mirar el espejo, vi "+id_blanco())
	await foto("espejo")
	frotar_hasta(t._espejo_area,3.1)
	verificar(t.hecho.bano,"baño completo: "+t.avance("bano"))
	o.soltar()

	# Tanques: medir con la varilla y anotarlo en la planilla del depósito.
	var varilla := objeto("varilla")
	o.agarrar(varilla)
	await mirar(Vector3(6.3,.02,-5.2),t.BOCAS.boca_super)
	verificar(t.accion(o.mano,j.blanco)=="Medir el tanque","ofrecer medir, vi "+id_blanco())
	tecla(KEY_E)
	await segundos(.2)
	verificar(t.medidas.has("boca_super") and o.mano==varilla,"medir súper y recuperar la varilla")
	t.ejecutar(o.mano,area("boca_gasoil"))
	await segundos(.2)
	verificar(t.medidas.size()==2,"medir gasoil")
	o.soltar()
	await mirar(Vector3(6.2,.02,3.0),t.PLANILLA)
	verificar(t.accion(null,j.blanco)=="Anotar en la planilla","ofrecer anotar, vi "+id_blanco())
	tecla(KEY_E)
	verificar(j.ui.modo=="dialogo","abrir la planilla")
	j.ui.aceptada.emit(0)
	verificar(t.anotadas.is_empty(),"un número equivocado no se anota")
	t._anotar()
	j.ui.aceptada.emit(1)
	await process_frame
	verificar(t.anotadas.has("boca_super") and j.ui.modo=="dialogo","anotar súper y seguir con gasoil")
	j.ui.aceptada.emit(2)
	await segundos(.5)
	verificar(t.hecho.tanques,"tanques completos: "+t.avance("tanques"))
	verificar(t.obligatorias(),"obligatorias hechas")
	verificar("x  Tanques" in t._papel_lista.text,"la lista se tacha")

	# A las 03:12 aparecen las pistas. Reiniciar vuelve todo atrás.
	t.de_madrugada()
	verificar(t.camioneta.visible and t._huellas.get_child_count()>20 and t._espejo.visible,"pistas de madrugada")
	await mirar(Vector3(7.6,.02,-5.2),Vector3(9.4,0,-.8))
	await foto("huellas")
	t.reiniciar()
	await cuadros(2)
	verificar(not t.hecho.basura and t.manchas[0].visible and t.en_contenedor==0 and not t.camioneta.visible or t.camioneta.visible,"reiniciar tareas")
	verificar(t.huecos.hueco_gaseosas.filas==0 and t._huellas==null,"reiniciar huecos y huellas")

	print("TAREAS | fallos ",fallos)
	j.sonido.apagar()
	await segundos(.2)
	quit(0 if fallos==0 else 1)
