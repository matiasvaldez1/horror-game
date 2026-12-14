extends SceneTree
## Chiquito: paseo dentro del alambrado, pies que no patinan, la pelota ida y vuelta,
## dejarla en el piso, pelota perdida y la API de la historia.
## Ejecutar con --headless --script res://prueba_perro.gd
var fallos := 0
var j
var p
var o

func _initialize():
	call_deferred("ejecutar")

func verificar(bien:bool, detalle:String):
	if not bien:
		fallos += 1
		print("FALLÓ  ",detalle)

func dentro(pos:Vector3) -> bool:
	return absf(pos.x)<17.6 and pos.z>-16.7 and pos.z<9.8 and not j.interior(pos)

func pararse(pos:Vector3, mira:Vector3):
	j.nico.position = pos+Vector3.UP*.002
	j.nico.velocity = Vector3.ZERO
	var rumbo:Vector3 = mira-(pos+Vector3.UP*j.nico.altura)
	j.nico.rotation.y = atan2(-rumbo.x,-rumbo.z)
	j.nico.cam.rotation = Vector3(atan2(rumbo.y,Vector2(rumbo.x,rumbo.z).length()),0,0)

## Simula a mano, sin esperar cuadros: el paseo largo y la medición de los pies.
func simular(segundos:float, revisar:=true) -> Dictionary:
	var dt := 1.0/60.0
	var r := {"fuera":0,"recorrido":0.0,"deriva":0.0,"forzados":0}
	var antes:Vector3 = p.raiz.position
	var apoyos := {}
	var forzados0:int = p.forzados
	for i in int(segundos/dt):
		p.simular(dt)
		var pos:Vector3 = p.raiz.position
		r.recorrido += pos.distance_to(antes)
		antes = pos
		if revisar and not dentro(pos):
			r.fuera += 1
			if r.fuera==1: printerr("  fuera en ",pos," estado ",p.estado)
		# Pie apoyado: la almohadilla no se mueve mientras su apoyo no cambie.
		for k in 4:
			var pata = p.patas[k]
			if pata.vuela or not p._quieto_pose():
				apoyos.erase(k)
				continue
			var ahora:Vector3 = pata.pata.global_position
			if apoyos.has(k) and apoyos[k][0]==pata.pie:
				r.deriva = maxf(r.deriva,ahora.distance_to(apoyos[k][1]))
			else: apoyos[k] = [pata.pie,ahora]
	r.forzados = p.forzados-forzados0
	return r

func cuadros(n:int):
	for i in n: await physics_frame

## Espera en tiempo de juego real hasta que se cumpla la condición.
func hasta(cond:Callable, segundos:float) -> bool:
	var limite := Time.get_ticks_msec()+int(segundos*1000.0/Engine.time_scale)+500
	while Time.get_ticks_msec()<limite:
		if cond.call(): return true
		await physics_frame
	return cond.call()

func tirar(direccion:Vector3, fuerza:float):
	var desde:Vector3 = j.nico.position
	pararse(desde,desde+Vector3.UP*1.9+direccion.normalized()*5.0)
	await cuadros(2)
	o.carga = fuerza*.8
	o.tirar()

func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	p = j.perro
	o = j.objetos
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await create_timer(1.0).timeout
	j.poner_pausa(false)
	await cuadros(2)
	verificar(p._grilla,"la grilla no se armó")
	verificar(p.libre(p.CUCHA),"la cucha quedó en una celda ocupada")
	for e in p.ESCONDITES+p.PUERTAS+p.BAJO_TECHO:
		verificar(p._cerca_libre(e,3).x>=0,"punto sin celda libre cerca: "+str(e))
	var ids := 0
	for a in get_nodes_in_group("interactivos"):
		if a.get_meta("id")=="perro": ids += 1
	verificar(ids==1,"un solo uso del perro, hay "+str(ids))

	# 1. Paseo libre de 120 s con Nico adentro del shop: dentro del alambrado y sin patinar.
	p.set_physics_process(false)
	pararse(Vector3(-.2,0,3.6),Vector3(-.2,1.6,0))
	p._ganas = 999.0
	var r := simular(120.0)
	print("  paseo: recorrió %.1f m, deriva %.4f m, forzados %d, aterrizajes %d" % [r.recorrido,r.deriva,r.forzados,p.aterrizajes])
	verificar(r.fuera==0,"salió del área caminable %d cuadros" % r.fuera)
	verificar(r.recorrido>25.0,"casi no se movió en dos minutos (%.1f m)" % r.recorrido)
	verificar(r.deriva<.012,"un pie apoyado se corrió %.3f m" % r.deriva)
	verificar(p.deriva_max<.012,"la IK no llegó al pie apoyado (%.3f m)" % p.deriva_max)
	verificar(r.forzados<=p.aterrizajes*.05+2,"demasiados pasos de emergencia: %d" % r.forzados)
	# Trote y galope también sin patinar: ir y volver de punta a punta.
	p._cambiar("quieto")
	p._modo = "quieto"
	for meta in [[Vector3(-12,0,-14),6.0],[Vector3(12,0,-14),2.2],[Vector3(12.5,0,-3),1.1]]:
		p._ir(meta[0],meta[1])
		r = simular(14.0)
		verificar(r.deriva<.015,"rapidez %.1f: un pie apoyado se corrió %.3f m" % [meta[1],r.deriva])
		verificar(p.raiz.position.distance_to(meta[0])<1.0,"no llegó a "+str(meta[0])+", quedó en "+str(p.raiz.position))
	p.set_physics_process(true)
	p.modo("libre")

	# 2. La pelota: la trae, la deja, Nico la tira y vuelve. Tres vueltas.
	Engine.time_scale = 2.0
	o.reponer(p.pelota)
	p.raiz.position = Vector3(-3,0,-6.5)
	p._antes = p.raiz.position
	p._poner("parado",.01)
	pararse(Vector3(-.5,0,-6.2),Vector3(-6,1.2,-6.2))
	p._afuera_t = 10.0
	p._ganas = 0.0
	verificar(await hasta(func(): return p.estado=="ofrecer" and p._sub>=1,40.0),"no trajo la pelota (estado "+p.estado+")")
	verificar(p.pelota.global_position.distance_to(j.nico.position)<1.7,"dejó la pelota lejos de Nico: "+str(p.pelota.global_position))
	var direcciones := [Vector3(-1,0,.15),Vector3(1,0,.35),Vector3(-1,0,-.6),Vector3(.2,0,1)]
	for vuelta in 3:
		await hasta(func(): return o.mano==null and p.pelota.linear_velocity.length()<.3,3.0)
		o.agarrar(p.pelota)
		verificar(await hasta(func(): return p.estado=="espera_tiro",2.0),"no espera el tiro con la pelota en la mano (estado "+p.estado+")")
		await cuadros(20)
		var antes:int = p.ciclos
		await tirar(direcciones[vuelta],.55)
		verificar(await hasta(func(): return p.estado=="perseguir",1.0),"no salió a buscarla (estado "+p.estado+")")
		var volvio:bool = await hasta(func(): return p.ciclos>antes,35.0)
		verificar(volvio,"vuelta %d: no la devolvió (estado %s, pelota en %s)" % [vuelta,p.estado,str(p.pelota.global_position)])
		if volvio: verificar(p.pelota.global_position.distance_to(j.nico.position)<1.8,"vuelta %d: la dejó lejos" % vuelta)
		print("  vuelta %d: devuelta (%s)" % [vuelta,str(p.pelota.global_position)])
	verificar(p.ciclos>=4,"menos de tres vueltas completas")

	# 3. Dejarla en el piso con Q corta el juego: se echa al lado.
	await hasta(func(): return o.mano==null and p.pelota.linear_velocity.length()<.3,3.0)
	o.agarrar(p.pelota)
	await cuadros(30)
	o.soltar()
	verificar(await hasta(func(): return p.estado=="echado_pelota",1.0),"soltarla no lo echa (estado "+p.estado+")")
	verificar(await hasta(func(): return p._pose=="echado" or p._pose=="dormido",12.0),"no se echó (sub %d, en %s, pelota %s, camino %s)" % [p._sub,str(p.raiz.position),str(p.pelota.global_position),str(p._camino)])
	verificar(p.raiz.position.distance_to(p._plano(p.pelota.global_position))<1.3,"no se echó al lado de la pelota")
	var ciclos:int = p.ciclos
	await create_timer(4.0).timeout
	verificar(p.ciclos==ciclos and p.estado=="echado_pelota","siguió jugando después de dejarla")

	# 4. Pelota perdida: contra el alambrado de la ruta se rinde, gime y la pelota vuelve a la cucha.
	o.agarrar(p.pelota)
	await cuadros(5)
	pararse(Vector3(1,0,-15.4),Vector3(1,1,-20))
	await cuadros(5)
	await tirar(Vector3(0,0,-1),1.0)
	verificar(await hasta(func(): return p.estado=="perseguir",1.0),"no la persigue hacia la ruta")
	verificar(await hasta(func(): return p.estado=="rendido",20.0),"no se rinde con la pelota en la ruta (estado %s, pelota %s)" % [p.estado,str(p.pelota.global_position)])
	verificar(dentro(p.raiz.position),"salió a la ruta: "+str(p.raiz.position))
	# Con la ruta abierta la pelota cae en el asfalto, lejos: camina hasta el borde y recién ahí gime.
	verificar(await hasta(func(): return p.estado=="pasear",20.0),"no vuelve a pasear después de rendirse")
	pararse(Vector3(8,0,6),Vector3(8,1.6,0))
	p._reponer = .1
	await cuadros(10)
	verificar(p.pelota.global_position.distance_to(p.CUCHA)<1.2,"la pelota no volvió a la cucha: "+str(p.pelota.global_position))
	verificar(p._alcanzable(p.pelota.global_position)=="si","la pelota repuesta no se alcanza")
	# En el techo no se alcanza; adentro del shop lo espera en la puerta.
	verificar(p._alcanzable(Vector3(0,3.6,0))=="no","el techo cuenta como alcanzable")
	verificar(p._alcanzable(Vector3(0,.04,-20))=="no","la ruta cuenta como alcanzable")
	p.pelota.global_position = Vector3(1.5,.1,1.0)
	p.pelota.linear_velocity = Vector3.ZERO
	p._cambiar("perseguir")
	verificar(await hasta(func(): return p.estado=="puerta",3.0),"con la pelota adentro no va a la puerta (estado "+p.estado+")")
	verificar(await hasta(func(): return p._pose=="sentado" and p._sub==2,25.0),"no se sienta en la puerta")
	verificar(p.raiz.position.distance_to(p.PUERTAS[0])<1.5,"no espera en la puerta del frente: "+str(p.raiz.position))
	o.reponer(p.pelota)

	# 5. API de la historia.
	p.ladrar_hacia(Vector3(-1,1.6,-4.2),3)
	verificar(p.estado=="ladrar","ladrar_hacia no ladra")
	verificar(await hasta(func(): return p.estado!="ladrar",15.0),"no termina de ladrar")
	verificar(p._ladridos==0,"le quedaron ladridos")
	p.ladrar_hacia(Vector3(5,1,-4),0)
	verificar(await hasta(func(): return p.estado!="ladrar",8.0),"no termina de gruñir")
	p.modo("inquieto")
	await create_timer(3.0).timeout
	verificar(p.estado=="inquieto" and p.animo=="alerta","modo inquieto")
	p.ladrar_hacia(Vector3(0,1,-8),2)
	await create_timer(.6).timeout
	p.esconderse()
	verificar(p.estado=="oculto" and p._voces.is_empty(),"esconderse no corta los ladridos")
	verificar(await hasta(func(): return p._pose=="echado" and p._llego(),25.0),"no se echó en el escondite")
	var escondido := false
	for e in p.ESCONDITES: escondido = escondido or p.raiz.position.distance_to(e)<1.2
	verificar(escondido,"no está en un escondite: "+str(p.raiz.position))
	verificar(p.animo=="miedo","escondido sin miedo")
	p.modo("quieto")
	p.ir_a(Vector3(-4,0,-6))
	verificar(await hasta(func(): return p._llego() and p.raiz.position.distance_to(Vector3(-4,0,-6))<.8,25.0),"ir_a no llega: "+str(p.raiz.position))
	await create_timer(3.0).timeout
	verificar(p.raiz.position.distance_to(Vector3(-4,0,-6))<.8 and p.estado=="quieto","no se quedó donde lo mandaron")
	p.visible_en_historia = false
	await cuadros(10)
	verificar(not p.raiz.visible and p.area.collision_layer==0,"visible_en_historia=false no lo saca")
	p.visible_en_historia = true
	verificar(p.raiz.visible and p.area.collision_layer==2,"visible_en_historia=true no lo devuelve")
	p.modo("libre")
	# Caricia: la primera vez aparece la chapita.
	pararse(p.raiz.position+Vector3(1.0,0,0),p.raiz.position+Vector3.UP*.4)
	j.usar(p.area)
	verificar("CHIQUITO" in j.hud.texto.text,"la primera caricia no muestra la chapita")
	verificar(p.area.get_meta("prompt")=="Acariciar a Chiquito","el prompt no cambia al nombre")
	Engine.time_scale = 1.0
	print("PERRO | fallos ",fallos)
	j.sonido.apagar()
	await create_timer(.2).timeout
	quit(0 if fallos==0 else 1)
