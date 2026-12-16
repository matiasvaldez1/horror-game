extends SceneTree
## Mide la mezcla con audio real: el RMS del bus Master por zona en dos momentos del clímax, «duda» (03:27,
## la radio sucia, el pulso y la lluvia) y «espera» (03:29, el pozo antes de la alarma). La historia queda
## quieta en cada etapa (prueba = true) y Nico se para en la caja, el depósito, el baño y el playón.
## Sin --audio-driver Dummy y con ventana (headless no mezcla audio). Corta: unos 50 segundos.
##   "./Jugar Turno Noche.command" --windowed --always-on-top --resolution 1152x648 --script res://medicion/medir_mezcla.gd
## Compará los niveles por zona con el mismo volumen general.
const Escenas = preload("res://escenas_dev.gd")
const AJUSTES := "user://ajustes_mezcla.cfg"
const ZONAS := ["Caja", "Depósito", "Baño", "Surtidor 2"]
const ETAPAS := ["duda", "espera"]
var j
var captura := AudioEffectCapture.new()


func _initialize():
	call_deferred("ejecutar")


func _escena(id: String) -> int:
	for i in Escenas.ESCENAS.size():
		if Escenas.ESCENAS[i][0] == id:
			return i
	return -1


## RMS en dB de lo que sale por el Master durante `segundos`.
func rms(segundos: float) -> float:
	captura.clear_buffer()
	var suma := 0.0
	var n := 0
	var fin := Time.get_ticks_msec() + int(segundos * 1000.0)
	while Time.get_ticks_msec() < fin:
		await process_frame
		var hay := captura.get_frames_available()
		if hay > 0:
			for f in captura.get_buffer(hay):
				suma += (f.x * f.x + f.y * f.y) * .5
				n += 1
	return linear_to_db(sqrt(suma / maxi(n, 1))) if suma > 0.0 else -120.0


func ejecutar():
	DirAccess.remove_absolute(ProjectSettings.globalize_path(AJUSTES))
	set_meta(&"tn_archivo_ajustes", AJUSTES)
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	j = current_scene
	print("MEZCLA | driver ", AudioServer.get_driver_name() if AudioServer.has_method("get_driver_name") else "?")
	captura.buffer_length = 1.0
	AudioServer.add_bus_effect(0, captura)
	for canal in j.sonido.CANALES:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(canal), 0.0)
	var filas := []
	for etapa in ETAPAS:
		Escenas.iniciar(j, _escena(etapa), true, false)
		await process_frame
		j.prueba = true
		# El recorte de la espera tarda unos tres segundos en llegar al fondo.
		await create_timer(4.0).timeout
		for zona in ZONAS:
			Escenas.mover(j, zona)
			await create_timer(1.6).timeout
			var db := await rms(2.5)
			filas.append([etapa, zona, db])
			print("MEZCLA | %-7s %-11s %6.1f dB RMS  (sala %s)" % [etapa, zona, db, j.sonido.sala])
	AudioServer.remove_bus_effect(0, AudioServer.get_bus_effect_count(0) - 1)
	for zona in ZONAS:
		var a: float = filas.filter(func(f): return f[0] == "duda" and f[1] == zona)[0][2]
		var b: float = filas.filter(func(f): return f[0] == "espera" and f[1] == zona)[0][2]
		print("MEZCLA | %-11s espera − duda %+5.1f dB" % [zona, b - a])
	await j.apagar_audio_de_prueba()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(AJUSTES))
	quit(0)
