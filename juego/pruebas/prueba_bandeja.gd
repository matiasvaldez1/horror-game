extends "res://pruebas/arnes.gd"


func probar():
	await escena()
	await campana(j)
	print("BANDEJA humo ", j.celular.prendido(), " ", d.bandeja.visibles(), " ", j.celular.senal())
	j.celular.abrir()
	print(j.celular.modo, " ", j.lectura)
	j.celular._aceptar()
	print(j.celular.modo, " ", d.datos.get("nokio_prendido"))
	j.cerrar()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	quit(1 if fallos else 0)
