extends "res://pruebas/arnes.gd"
## Arnés de las pruebas de la campaña: trae lo que comparten los saltos por día, el guardado y el jugador
## despistado. No es una prueba.
const DiasDev = preload("res://medicion/dias_dev.gd")
const Tramos = preload("res://tramos.gd")
const Escenas = preload("res://escenas_dev.gd")
## Paso del reloj de las simulaciones largas.
const PASO := 1.0 / 10.0


## El reloj del juego (turno.tick) a paso largo: lo registrado corre igual que en una partida.
func correr(s: float):
	for n in ceili(s / PASO):
		j.tick(PASO)


## La simulación espera cinco minutos ante la primera acción que exige al jugador.
func tiempo_del_tramo(tramo: String) -> float:
	var dia = d._dias[Tramos.dia(tramo)]
	var total := 5.0
	for f in dia.pasos()[tramo]:
		var limite: float = dia.tope(f[0])[1]
		if is_inf(limite):
			return total + 300.0
		total += limite
	return total


## Para los recorridos de los cinco días. Hace solo las acciones indispensables del martes a través
## de las zonas reales, sin contestar llamadas, elegir por Nico ni adelantar el director.
func atender_primer_turno():
	if d.dia != 0:
		return
	if j.ui.modo == "dialogo" and h.pendiente in ["d/sergio_inicio", "d/anibal_saluda"]:
		resp()
		return
	if j.ui.modo != "" or j.lectura != "":
		return
	match d.paso:
		"llegada":
			usar("sergio")
		"cargar":
			if d.texto("surtidor2") != "":
				usar("surtidor2")
		"cobrar":
			if d.texto("caja") != "":
				usar("caja")
		"cerrar":
			usar("auto_nico" if j.tareas.cierre_listo() else "caja")


## Lo que haría alguien sin idea: baja los papeles, elige lo primero en un diálogo y pasa las placas.
func soltar_pantallas():
	if j.lectura != "":
		j.cerrar()
	for i in 6:
		if j.ui.modo != "dialogo":
			break
		j.ui.aceptada.emit(0)
	if j.ui.modo == "corte":
		d.seguir()


## Salta a una fila del panel como lo hace el botón: lo hecho en otro salto no cuenta para este.
func saltar(i: int, perfil := "mixto"):
	soltar_pantallas()
	j.objetos.reiniciar()
	j.mate.reiniciar()
	j.tareas.reiniciar()
	DiasDev.iniciar(j, i, perfil)
	soltar_pantallas()


## Nico tiene piso debajo y no quedó metido en una pared.
func sobre_piso() -> bool:
	var espacio: PhysicsDirectSpaceState3D = j.nico.get_world_3d().direct_space_state
	var p: Vector3 = j.nico.global_position
	var piso := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * .8, p + Vector3.DOWN * .6, 1))
	if piso.is_empty():
		return false
	var bola := SphereShape3D.new()
	bola.radius = .2
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = bola
	consulta.collision_mask = 1
	consulta.transform = Transform3D(Basis(), p + Vector3.UP * 1.0)
	return espacio.intersect_shape(consulta, 1).is_empty()


## Juega solo, sin esperar los topes: decide lo que pide el perfil y resuelve cada paso, hasta que se
## cumpla «hasta» (o se acaben los pasos). Así una prueba llega a cualquier punto de la campaña en poco.
func jugar_hasta(hasta: Callable, perfil: Dictionary, tope := 400) -> bool:
	for n in tope:
		if hasta.call() or d.final != "":
			return hasta.call()
		soltar_pantallas()
		# Pasar el pensamiento de cierre abre el día siguiente: si era lo que se esperaba, no se toca más.
		if hasta.call() or d.final != "":
			return hasta.call()
		var f: Array = d._dia.actual()
		if not f.is_empty() and f[2] != "" and d.decision(f[2]) == "":
			d.decidir(f[2], perfil[f[2]])
		if d.fase == "sab_final" and d.paso == "eleccion":
			return hasta.call()
		d._dia.resolver()
		correr(.3)
	return hasta.call()


## Las filas del panel de un día: [índice, fila].
func filas_del_dia(n: int) -> Array:
	var lista := []
	for i in DiasDev.ESCENAS.size():
		if Tramos.dia(DiasDev.ESCENAS[i][0]) == n:
			lista.append([i, DiasDev.ESCENAS[i]])
	return lista


## Prueba de los saltos de un día: cada fila del panel sin errores, con objetivo y con Nico sobre piso.
## Los tres perfiles sólo en la primera fila del día; «mixto» en el resto.
func probar_saltos(n: int):
	await escena()
	var filas := filas_del_dia(n)
	ver(not filas.is_empty(), "el %s tiene filas en el panel" % Tramos.DIAS[n])
	var saltos := 0
	for k in filas.size():
		var i: int = filas[k][0]
		var fila: Array = filas[k][1]
		for perfil in DiasDev.PERFILES.keys() if k == 0 else ["mixto"]:
			saltar(i, perfil)
			await physics_frame
			saltos += 1
			var rotulo: String = "%s con el perfil %s" % [fila[2], perfil]
			ver(d.activo and d.fase == fila[0] and d.paso == fila[1], "salto a " + rotulo)
			ver(d.dia == n and h.etapa == fila[0], "día y etapa de " + rotulo)
			ver(j.hud.reloj.text == Tramos.rasgo(fila[0], "hora"), "la hora de " + rotulo)
			ver(d.meta() != "" and d._dia.indicacion() != "" and d._dia.pista() != "", "objetivo de " + rotulo)
			ver(sobre_piso(), "Nico sobre piso en %s (%s)" % [rotulo, j.nico.position])
			ver(j.ui.modo == "" and j.lectura == "", "control de Nico en " + rotulo)
			ver(DiasDev.indice(d) == i, "el panel reconoce la fila de " + rotulo)
			# Las decisiones de los días anteriores ya están tomadas como dice el perfil; las de después, no.
			for f in d.conciencia.DECISIONES:
				var esperada: String = DiasDev.PERFILES[perfil][f[0]] if f[1] < n else ""
				if f[1] == n:
					continue
				ver(d.decision(f[0]) == esperada, "%s en %s: %s" % [f[0], rotulo, d.decision(f[0])])
			ver(d.luz.etapa == fila[0], "la luz entró al tramo en " + rotulo)
			ver(j.sonido.campo.estado(j) == Tramos.rasgo(fila[0], "sonido"), "estado sonoro de " + rotulo)
			var sergio: bool = j.gente._actores.sergio.raiz.visible
			ver(sergio == (Tramos.rasgo(fila[0], "caja") == "sergio"), "Sergio en la caja en " + rotulo)
			# Un rato de reloj: nada se rompe y el objetivo sigue ahí.
			correr(3)
			ver(d.meta() != "", "objetivo tras unos segundos en " + rotulo)
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("DIAS DEV | día=", Tramos.DIAS[n], " filas=", filas.size(), " saltos=", saltos, " errores=", fallos)
	quit(1 if fallos else 0)
