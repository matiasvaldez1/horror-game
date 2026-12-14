extends SceneTree
## Milisegundos por cuadro en el shop y en el playón, sin vsync ni tope de cuadros.
## "--windowed --resolution 1152x648 --audio-driver Dummy --script res://medir_cuadro.gd". Solo informa.
var j

func _initialize():
	call_deferred("ejecutar")

func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	print("Motor de física: ",ProjectSettings.get_setting("physics/3d/physics_engine"))
	await medir("shop",Vector3(.37,.02,3.25),Vector3(-.4,1.0,1.9))
	await medir("playón",Vector3(1.0,.02,-3.5),Vector3(0,1.0,-10.0))
	quit()

func medir(lugar:String, desde:Vector3, hacia:Vector3):
	var n = j.nico
	n.position = desde
	n.velocity = Vector3.ZERO
	var rumbo:Vector3 = hacia-(desde+Vector3.UP*n.altura)
	n.rotation.y = atan2(-rumbo.x,-rumbo.z)
	n.cam.rotation = Vector3(atan2(rumbo.y,Vector2(rumbo.x,rumbo.z).length()),0,0)
	await create_timer(3.0).timeout
	var tiempos:Array[float] = []
	var fisica := 0.0
	var activos := 0.0
	var antes := Time.get_ticks_usec()
	for i in 600:
		await process_frame
		var ahora := Time.get_ticks_usec()
		tiempos.append((ahora-antes)/1000.0)
		antes = ahora
		fisica += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000.0
		activos += Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS)
	tiempos.sort()
	var suma := 0.0
	for t in tiempos: suma += t
	print("%-8s %6.2f ms promedio · mediana %6.2f · p95 %6.2f · peor %6.2f · física %5.2f ms · cuerpos activos %.1f" % [lugar,suma/tiempos.size(),tiempos[tiempos.size()/2],tiempos[int(tiempos.size()*.95)],tiempos[-1],fisica/tiempos.size(),activos/tiempos.size()])
