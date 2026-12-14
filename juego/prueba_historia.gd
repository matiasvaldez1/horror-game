extends RefCounted
var j
var h
var a := {}
var errores := 0
var grafica := false
var arbol:SceneTree

func revisar(ok:bool,detalle:String):
	if not ok:
		printerr("FALLÓ  ",detalle, "  etapa=",h.etapa,"  menú=",j.ui.modo)
		errores += 1

func paso(esperada:String):
	print("ETAPA ",h.etapa)
	revisar(h.etapa==esperada, "se esperaba "+esperada)

func tecla(k):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	j._input(e)

func mostrar(n:String):
	if not grafica: return
	await arbol.process_frame
	await RenderingServer.frame_post_draw
	j.get_viewport().get_texture().get_image().save_png("/tmp/tn02_"+n+".png")

func usar(id:String,x:float,z:float):
	j.nico.position = Vector3(x,0,z)
	j.nico.cam.look_at(a[id].global_position)
	var blanco = j.nico.apuntar()
	revisar(blanco==a[id],"al mirar "+id+" vi "+str(blanco))
	if blanco!=null:
		j.blanco = blanco
		tecla(KEY_E)

func reloj(segundos:float):
	h.avanzar(segundos)
	await arbol.physics_frame

func animar():
	for i in 1600:
		h.avanzar(1.0/30.0)
		await arbol.process_frame
		if not j.playa.moviendo and not j.gente.en_camino("mariana") and not j.gente.en_camino("hombre") and not j.gente.en_camino("ruben"):
			h.avanzar(.02)
			if not j.playa.moviendo and not j.gente.en_camino("mariana") and not j.gente.en_camino("hombre"):
				break
	await arbol.physics_frame
	await arbol.physics_frame

func esperar_puerta():
	await arbol.create_timer(.63).timeout
	await arbol.physics_frame

func ejecutar(juego) -> bool:
	j=juego
	h=j.historia
	arbol=j.get_tree()
	grafica=DisplayServer.get_name()!="headless"
	Engine.time_scale=3.0
	for zona in arbol.get_nodes_in_group("interactivos"):
		a[zona.get_meta("id")]=zona
	h.partida = "user://prueba_"+str(OS.get_process_id())+".cfg"
	h.portada()
	await mostrar("portada")
	tecla(KEY_1)
	for k in 5: await reloj(6.1)
	paso("turno")
	await reloj(30.0)
	revisar(h.etapa=="turno" and not j.playa.moviendo,"tiempo libre antes de Mariana")
	for t in ["trapear","reponer"]: j.tareas.resolver(t)
	await reloj(41.0)
	await animar()
	paso("saludo")
	usar("frente",0,-2.8)
	await esperar_puerta()
	usar("mariana",3.63,-5.66)
	await mostrar("mariana")
	tecla(KEY_E)
	tecla(KEY_E)
	paso("importe")
	usar("surtidor2",3.18,-8.29)
	tecla(KEY_1)
	paso("importe")
	usar("surtidor2",3.18,-8.29)
	tecla(KEY_2)
	await reloj(2.3)
	await mostrar("carga")
	await reloj(2)
	paso("pico")
	usar("surtidor2",3.18,-8.29)
	await animar()
	usar("auto",4.95,-6.27)
	paso("caja")
	usar("caja",-.16,3.45)
	tecla(KEY_2)
	paso("caja")
	usar("caja",-.16,3.45)
	tecla(KEY_3)
	paso("ticket")
	usar("ticket",-.16,3.45)
	
	await mostrar("favor")
	tecla(KEY_E)
	tecla(KEY_E)
	paso("favor")
	tecla(KEY_C)
	tecla(KEY_1)
	tecla(KEY_ENTER)
	revisar(not h.programada,"rechazar hora inválida")
	for k in [KEY_0,KEY_3,KEY_3,KEY_0]: tecla(k)
	await mostrar("celu")
	tecla(KEY_ENTER)
	revisar(h.programada,"alarma activa")
	tecla(KEY_E)
	await animar()
	await reloj(26.0)
	paso("ruben")
	usar("servicio",7.3,2.13)
	await esperar_puerta()
	usar("ruben",7.79,1.93)
	await mostrar("ruben")
	tecla(KEY_E)
	paso("tareas")
	tecla(KEY_TAB)
	revisar(j.lectura=="lista","Tab abre la lista de Sergio")
	tecla(KEY_E)
	for t in ["basura","trapear","reponer"]: j.tareas.resolver(t)
	await reloj(21.0)
	await reloj(21.0)
	paso("cierre")
	usar("servicio",7.62,1.96)
	await esperar_puerta()
	usar("frente",.03,-2.61)
	await esperar_puerta()
	usar("cafe",-3.2,3.65)
	paso("salto")
	revisar(FileAccess.file_exists(h.partida),"guardar punto de control")
	h.programada = false
	if "--alternativa" in OS.get_cmdline_user_args():
		h.portada()
		revisar(j.ui.opciones.has("Retomar a las 03:12"), "botón de reanudación")
		tecla(KEY_2)
	else:
		await reloj(7.0)
	paso("partida")
	revisar(h.programada, "restaurar alarma")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(h.partida))
	await reloj(3)
	await animar()
	paso("monitor")
	var alternativa := "--alternativa" in OS.get_cmdline_user_args()
	if alternativa:
		tecla(KEY_C)
		tecla(KEY_E)
		revisar(not h.programada,"cancelación")
	usar("monitor",-1.1,3.72)
	if j.lectura!="": tecla(KEY_E)
	await animar()
	paso("visita")
	usar("ventana",-1.44,-2.46)
	await mostrar("hombre")
	tecla(KEY_1 if alternativa else KEY_2)
	tecla(KEY_E)
	revisar(h.conto!=alternativa,"conocimiento del visitante")
	usar("cafe",-3.2,3.65)
	usar("ventana",-1.44,-2.46)
	tecla(KEY_E)
	paso("llamada")
	if alternativa:
		await reloj(25)
		paso("perdida")
		usar("servicio",7.3,2.13)
		tecla(KEY_E)
	else:
		usar("fijo",1.11,3.7)
		for i in 3: tecla(KEY_E)
	paso("duda")
	usar("ventana",-1.44,-2.46)
	tecla(KEY_E)
	await reloj(3.2)
	revisar(h.tocando!=alternativa,"sonido del despertador")
	await animar()
	await reloj(4.0)
	paso("golpes")
	if not alternativa: tecla(KEY_C)
	usar("servicio",7.3,2.13)
	if alternativa:
		tecla(KEY_2)
		usar("servicio",7.3,2.13)
		tecla(KEY_2)
		tecla(KEY_2)
	else:
		tecla(KEY_1)
		await esperar_puerta()
		await animar()
		usar("servicio",7.19,1.97)
		await esperar_puerta()
		await reloj(.1)
		paso("refugio")
		usar("mariana",7.92,2.68)
		await mostrar("refugio")
		tecla(KEY_E)
	paso("fin")
	tecla(KEY_1)
	revisar(j.ui.modo=="","salir del diálogo")
	Engine.time_scale=1.0
	print("HISTORIA | alternativa=",alternativa," | errores=",errores)
	return errores==0
