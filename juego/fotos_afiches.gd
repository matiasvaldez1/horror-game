extends SceneTree
const OUT = "/tmp/afiche_"
var tomas := [
	["este", Vector3(1.5,0.02,0.2), Vector3(5,1.6,0.2)],
	["este_frente", Vector3(2.5,0.02,-0.3), Vector3(5,1.6,-2.8)],
	["oeste", Vector3(-1.5,0.02,3.4), Vector3(-5,1.6,3.6)],
	["oeste2", Vector3(-1.2,0.02,-0.5), Vector3(-5,1.6,-0.4)],
	["fondo", Vector3(0,0.02,0.6), Vector3(0,1.6,5)],
	["fondo_izq", Vector3(-2.5,0.02,3.0), Vector3(-3.0,1.6,5)],
	["frente_int", Vector3(-3.5,0.02,0.9), Vector3(-3.6,1.6,-4)],
	["deposito", Vector3(6.8,0.02,2.5), Vector3(8.55,1.5,3.9)],
	["deposito2", Vector3(7.6,0.02,2.6), Vector3(5,1.5,3.9)],
	["bano_ext", Vector3(10.5,0.02,1.6), Vector3(10.5,1.5,-1)],
	["afuera", Vector3(2.0,0.02,-7.5), Vector3(-3.6,1.5,-4)],
	["playa", Vector3(6.0,0.02,-5.5), Vector3(9,1.5,-4.1)],
]
func _initialize():
	call_deferred("ejecutar")
func ejecutar():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	var j = current_scene
	j.ui.aceptada.emit(j.ui.opciones.find("Explorar la estación"))
	await create_timer(1.0).timeout
	j.hud.visible = false
	for t in tomas:
		j.nico.position = t[1]
		await process_frame
		var hacia:Vector3 = t[2]-j.nico.cam.global_position
		j.nico.rotation.y = atan2(-hacia.x,-hacia.z)
		j.nico.cam.rotation = Vector3(atan2(hacia.y,Vector2(hacia.x,hacia.z).length()),0,0)
		await create_timer(.4).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OUT+t[0]+".png")
	j.sonido.apagar()
	quit(0)
