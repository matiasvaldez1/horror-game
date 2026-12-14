extends SceneTree
## Capturas para revisar el piso sucio y el titileo, y una medida de rendimiento por vista.
## Con ventana: --windowed --resolution 1152x648 --audio-driver Dummy --script res://capturas_piso.gd -- --salida <carpeta> [--etiqueta antes]
## Cada vista de titileo guarda cuatro cuadros seguidos con la cámara subiendo de a 4 mm, como el balanceo al caminar.
var j
var t
var o
var salida := "/tmp"
var etiqueta := ""
var msaa := -1
var solo_medir := false

func _initialize():
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i]=="--salida" and i+1<args.size(): salida = args[i+1]
		if args[i]=="--etiqueta" and i+1<args.size(): etiqueta = args[i+1]+"_"
		if args[i]=="--msaa" and i+1<args.size(): msaa = int(args[i+1])
	solo_medir = "--solo-medir" in args
	DirAccess.make_dir_recursive_absolute(salida)
	call_deferred("ejecutar")

func cuadros(n:int):
	for i in n:
		await process_frame
	await RenderingServer.frame_post_draw

func camara(desde:Vector3, hacia:Vector3):
	var n = j.nico
	n.position = Vector3(desde.x,0,desde.z)
	n.velocity = Vector3.ZERO
	n.cam.position = Vector3.UP*desde.y
	var rumbo:Vector3 = hacia-desde
	n.rotation.y = atan2(-rumbo.x,-rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y,Vector2(rumbo.x,rumbo.z).length()),0,0)

func imagen(doble:=true) -> Image:
	var img:Image = j.vista.get_texture().get_image()
	if doble: img.resize(img.get_width()*2,img.get_height()*2,Image.INTERPOLATE_NEAREST)
	return img

func foto(nombre:String, desde:Vector3, hacia:Vector3):
	camara(desde,hacia)
	await cuadros(4)
	var ruta := salida.path_join(etiqueta+nombre+".png")
	imagen().save_png(ruta)
	print("  captura ",ruta)

## Cuatro cuadros con la cámara subiendo 4 mm por vez, en una grilla de 2x2 a la resolución de la vista.
func titileo(nombre:String, desde:Vector3, hacia:Vector3):
	var grilla:Image
	for k in 4:
		camara(desde+Vector3.UP*.004*k,hacia+Vector3.UP*.004*k)
		await cuadros(3)
		var img := imagen(false)
		if not grilla: grilla = Image.create(img.get_width()*2,img.get_height()*2,false,img.get_format())
		grilla.blit_rect(img,Rect2i(Vector2i.ZERO,img.get_size()),Vector2i(k%2,k/2)*img.get_size())
	var ruta := salida.path_join(etiqueta+"titileo_"+nombre+".png")
	grilla.save_png(ruta)
	print("  titileo ",ruta)

func medir(nombre:String, desde:Vector3, hacia:Vector3):
	camara(desde,hacia)
	await cuadros(30)
	var llamadas := 0.0
	var inicio := Time.get_ticks_usec()
	for i in 120:
		await process_frame
		llamadas += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	var ms := (Time.get_ticks_usec()-inicio)/120000.0
	print("  rendimiento %-10s %.2f ms/cuadro (%.0f fps)  ·  %.0f llamadas de dibujo  ·  %.0f objetos" % [nombre,ms,1000.0/ms,llamadas/120.0,Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)])

func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	t = j.tareas
	o = j.objetos
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await create_timer(1.0).timeout
	j.prueba = true
	j.poner_pausa(false)
	j.hud.hide()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	if msaa>=0: j.vista.msaa_3d = {0:Viewport.MSAA_DISABLED,2:Viewport.MSAA_2X,4:Viewport.MSAA_4X,8:Viewport.MSAA_8X}[msaa]
	print("  msaa ",j.vista.msaa_3d)
	await medir("shop",Vector3(-.2,1.7,4.2),Vector3(0,1.0,-4))
	await medir("playon",Vector3(.3,1.7,-5.6),Vector3(2.0,1.0,-12))
	if solo_medir:
		j.sonido.apagar()
		quit(0)
		return
	# Titileo: vanos con zócalo, vidriera, cenefa, marquesina y punta de góndola.
	await titileo("vano_bano",Vector3(9.3,1.7,1.2),Vector3(10.4,.5,-1.0))
	await titileo("vano_deposito",Vector3(3.4,1.7,3.4),Vector3(5.0,.6,1.0))
	await titileo("vidriera",Vector3(1.6,1.7,-1.6),Vector3(2.2,.4,-4.0))
	await titileo("cenefa",Vector3(-2.0,.6,-8.0),Vector3(-2.2,2.8,-4.0))
	await titileo("marquesina",Vector3(-2.0,1.7,-3.0),Vector3(-1.0,3.8,-13.3))
	await titileo("gondola",Vector3(-.2,1.7,-.4),Vector3(-1.32,.6,-.6))
	# Barro del shop: a ras del piso y a la altura de Nico.
	var m:Vector3 = t.MANCHAS[0]
	await foto("shop_barro_ras",m+Vector3(.4,.12,1.2),m)
	await foto("shop_barro_nico",m+Vector3(.3,1.7,1.6),m)
	# Trapear: el trapeador mojado frota la primera mancha en tres pasos.
	o.agarrar(_objeto("trapeador"))
	t.humedo = 3
	var a:Area3D = t.manchas[0]
	for paso in 3:
		await foto("trapeo_%d" % paso,m+Vector3(.3,1.7,1.6),m+Vector3(.12,0,.7))
		for i in 6: t.frotar(a,.1)
	await foto("trapeo_3",m+Vector3(.3,1.7,1.6),m+Vector3(.12,0,.7))
	o.soltar()
	# 03:12: barro del playón hacia el vidrio y huellas.
	t.de_madrugada()
	await foto("playon_barro_ras",Vector3(1.2,.15,-6.4),Vector3(2.3,0,-4.6))
	await foto("playon_barro_nico",Vector3(.2,1.7,-8.0),Vector3(2.0,0,-5.0))
	await foto("huellas_vidrio",Vector3(2.3,1.7,-2.4),Vector3(2.4,.1,-4.6))
	await foto("huellas_bano",Vector3(7.6,1.7,-5.2),Vector3(9.4,0,-.8))
	j.sonido.apagar()
	quit(0)

func _objeto(id:String) -> RigidBody3D:
	for b in o.lista:
		if b.get_meta("id")==id: return b
	return null
