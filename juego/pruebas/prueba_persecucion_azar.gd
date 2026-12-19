extends "res://pruebas/arnes_persecucion.gd"
## La persecución del sábado contra el azar: veinte semillas por arena, con órdenes al azar cada medio
## segundo (caminar a cualquier lado, correr, agacharse, mantener la tecla de usar sobre lo que haya,
## pararse a trabajar la tranca), hasta que la arena termina. Ninguna rompe una invariante de
## CINCO-DIAS-TECNICO.md §3.11: Nico dentro del cerco y sobre piso, Julián sobre su grafo, como mucho dos
## agarres por arena, la revelación una vez y de cerca, la captura una vez y al pie del paredón.


func probar():
	await montar_mundo()
	await azar()
	await terminar("PERSECUCION AZAR")
