extends SceneTree
## Ensayo de los personajes. Se ejecuta con --script res://prueba_personas.gd
var fallos := 0
var gente
var imagen := false
var cam: Camera3D

class Falso:
	func action(padre:Node3D,pos:Vector3,tam:Vector3,id:String,texto:String) -> Area3D:
		var area := Area3D.new()
		padre.add_child(area)
		area.position = pos
		area.set_meta("id",id)
		return area

func _initialize():
	imagen = DisplayServer.get_name()!="headless"
	call_deferred("ejecutar")

func validar(b:bool,mensaje:String):
	if not b:
		fallos+=1
		printerr("FALLÓ ",mensaje)

func sano(n:Node3D) -> bool:
	var t := n.global_transform
	for v in [t.origin,t.basis.x,t.basis.y,t.basis.z]:
		if not v.is_finite(): return false
	return true

func revisar(id:String) -> bool:
	for n in gente.find_child(id.capitalize(),false,false).find_children("*","Node3D",true,false):
		if not sano(n): return false
	return true

func cuadros(n:int,dt:float=1.0/30.0):
	for i in n:
		gente._process(dt)
		await process_frame

func llegar(id:String,limite:float=30.0) -> bool:
	var t := 0.0
	while gente.en_camino(id) and t<limite:
		gente._process(1.0/30.0)
		t += 1.0/30.0
		validar(revisar(id),"transformadas finitas de "+id)
		if fallos>20: return false
	return not gente.en_camino(id)

func foto(nombre:String):
	if not imagen: return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/turno_personas_"+nombre+".png")

func ejecutar():
	var mundo := Node3D.new()
	root.add_child(mundo)
	gente = preload("res://personas.gd").new()
	gente.set_process(false)
	mundo.add_child(gente)
	gente.build(Falso.new())
	if imagen:
		var luz := DirectionalLight3D.new()
		mundo.add_child(luz)
		luz.rotation = Vector3(-.9,.5,0)
		cam = Camera3D.new()
		mundo.add_child(cam)
		cam.position = Vector3(.4,1.3,4.2)
		cam.look_at(Vector3(0,1.0,0))
	# Ubicar es instantáneo.
	gente.ubicar("mariana",Vector3(1,0,2),.7)
	validar(gente.posicion("mariana")==Vector3(1,0,2),"ubicar posición")
	validar(is_equal_approx(gente.find_child("Mariana",false,false).rotation.y,.7),"ubicar yaw")
	validar(not gente.en_camino("mariana"),"ubicar sin camino")
	# Recorrido con esquinas cerradas y una vuelta en U.
	var destino := Vector3(-2.3,0,4.1)
	gente.andar("mariana",[Vector3(1,0,4),Vector3(3,0,4),Vector3(3,0,6),Vector3(-1,0,5.2),destino],1.58,-PI/2)
	validar(gente.en_camino("mariana"),"andar inicia camino")
	validar(await llegar("mariana"),"mariana llega")
	validar(gente.posicion("mariana")==destino,"punto final exacto "+str(gente.posicion("mariana")))
	await cuadros(60)
	var yaw:float = gente.find_child("Mariana",false,false).rotation.y
	validar(absf(wrapf(yaw+PI/2,-PI,PI))<.05,"giro final "+str(yaw))
	# Giro en el lugar: debe quedarse quieto un rato antes de avanzar.
	gente.ubicar("ruben",Vector3.ZERO,0.0)
	gente.andar("ruben",[Vector3(0,0,-3)],1.4,PI)
	gente._process(.2)
	validar(gente.posicion("ruben").length()<.05,"gira antes de caminar")
	validar(await llegar("ruben"),"ruben llega")
	validar(gente.posicion("ruben")==Vector3(0,0,-3),"ruben exacto")
	# Cuadros largos como con time_scale alto.
	gente.ubicar("hombre",Vector3(0,0,0),0.0)
	gente.andar("hombre",[Vector3(2,0,1),Vector3(2,0,3),Vector3(0,0,3)],1.58,1.0)
	var t := 0.0
	while gente.en_camino("hombre") and t<30.0:
		gente._process(.1)
		t += .1
	validar(gente.posicion("hombre")==Vector3(0,0,3) and revisar("hombre"),"hombre con cuadros de .1")
	# Puntos repetidos o iguales al origen.
	gente.andar("hombre",[Vector3(0,0,3)],1.4)
	validar(await llegar("hombre",2.0),"camino nulo")
	gente.andar("hombre",[Vector3(0,0,3.005),Vector3(0,0,3.005)],1.4)
	validar(await llegar("hombre",2.0) and gente.posicion("hombre")==Vector3(0,0,3.005),"camino mínimo")
	# Mirar a un punto, a un nodo y dejar de mirar.
	gente.ocultar("hombre")
	gente.ocultar("ruben")
	gente.ubicar("mariana",Vector3.ZERO,0.0)
	var marca := Node3D.new()
	mundo.add_child(marca)
	marca.position = Vector3(2,1.6,1)
	gente.mirar("mariana",marca)
	await cuadros(45)
	var ojos:Vector3 = gente.cabeza_global("mariana")
	validar(ojos.y>1.3 and ojos.y<1.7,"altura de los ojos "+str(ojos))
	var a = gente._actores["mariana"]
	var total:float = a.cabeza.rotation.y+a.cuerpo.rotation.y
	validar(total>.6 and a.cabeza.rotation.y<=1.25,"mira al nodo "+str(total))
	marca.position = Vector3(-2,1.6,1)
	await cuadros(45)
	validar(a.cabeza.rotation.y+a.cuerpo.rotation.y<-.6,"sigue al nodo")
	marca.queue_free()
	await cuadros(10)
	validar(revisar("mariana"),"nodo liberado")
	gente.mirar("mariana",Vector3(0,3,-5))
	await cuadros(45)
	validar(absf(a.cabeza.rotation.y)<=1.3 and absf(a.cuerpo.rotation.y)<.6,"punto detrás con límite")
	validar(a.cabeza.rotation.x>=-.75,"límite de pitch "+str(a.cabeza.rotation.x))
	gente.mirar("mariana",null)
	await cuadros(30)
	await foto("mirar")
	# Gestos.
	for g in ["hombros","senalar","negar","asentir","manos"]:
		gente.gesto("mariana",g,Vector3(-3,1,2) if g=="senalar" else null)
		await cuadros(12)
		validar(revisar("mariana"),"gesto "+g)
		await foto("gesto_"+g)
		await cuadros(60)
		validar(a.gesto=="","gesto "+g+" termina")
	gente.gesto("ruben","senalar",gente.find_child("Mariana",false,false))
	gente.gesto("ruben","inexistente")
	await cuadros(70)
	# Reposo largo: deben aparecer variaciones y nada se rompe.
	var vistos := {}
	for id in ["mariana","hombre","ruben"]:
		gente.ubicar(id,Vector3(float(["mariana","hombre","ruben"].find(id))-1.0,0,0),0.0)
	for i in 900:
		gente._process(1.0/30.0)
		for id in ["mariana","hombre","ruben"]:
			var q:String = gente._actores[id].quieto
			if q!="": vistos[id+":"+q] = true
		if i%300==150: await foto("reposo_%d"%i)
	for id in ["mariana","hombre","ruben"]:
		validar(revisar(id),"reposo "+id)
		var alguno := false
		for k in vistos:
			if k.begins_with(id): alguno = true
		validar(alguno,"variaciones de "+id)
	# Hablar corta el reposo.
	gente.hablando("ruben",true)
	await cuadros(30)
	validar(gente._actores["ruben"].quieto=="","hablar corta el reposo")
	gente.hablando("ruben",false)
	gente.ocultar("ruben")
	print("Personas · reposos ",vistos.keys())
	print("PERSONAS | errores=",fallos)
	quit(1 if fallos else 0)
