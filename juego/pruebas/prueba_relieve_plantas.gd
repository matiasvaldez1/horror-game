extends "res://pruebas/arnes.gd"
## Lo plantado del relieve (relieve_plantas.gd, docs/diseno/PLANTAS-4.1.md). Lo que se vigila:
## cada especie está y los árboles que pide el plano también (el tala del hito); el costo (pocas mallas, un
## solo material, ninguna luz, sombra sólo de las mallas que no se ven, un tope de triángulos y de cartas);
## las cartas ralean con el perfil y dejan de dibujarse lejos; nada crece en el fondo de la persecución, en
## el pasillo del auto gris ni en el cruce de doña Irma, ni asoma en la cuña de la fuga, ni pasa la regla
## de la vidriera, ni brota adentro de un asiento, de un hallazgo de los paseos o de una piedra del arroyo;
## el viento del clima llega al sombreador; y lo que reverdece de lo que ya estaba (el
## pasto y el monte de enfrente, los álamos de enfrente y del lomo) no toca lo que rodea al fondo.
const Relieve = preload("res://relieve.gd")
const Plantas = preload("res://relieve_plantas.gd")
const Rutinas = preload("res://rutinas.gd")
const Paseos = preload("res://paseos.gd")
const ARBOLES := ["espinillo", "tala", "molle", "algarrobo", "chanar", "sauce", "alamo", "paraiso", "eucalipto"]
const BAJAS := ["pajonal", "pasto alto", "cortadera", "cardo", "junco", "chilca", "yuyo en flor", "piedra"]


func probar():
	await escena()
	await campana(j)
	var r = j.afueras.relieve
	if not Relieve.activo:
		ver(r == null, "sin relieve no hay nada plantado")
		ver(Relieve.verdor(Vector2(0, -60)) == Color.WHITE, "ni reverdece lo de enfrente")
		ver(not Relieve.sin_pasto(Vector2(-50, 0)), "y el pasto de afueras queda donde estaba")
		for copa: MeshInstance3D in get_nodes_in_group("copas"):
			ver(copa.material_override == j.g.material("#243529"), "los álamos de siempre, con su color")
		d.detener()
		await j.apagar_audio_de_prueba()
		borrar_temporales()
		print("PLANTAS | apagado | errores=", fallos)
		quit(1 if fallos else 0)
		return
	var p = r.plantas
	ver(p != null, "lo plantado está armado")
	if p == null:
		quit(1)
		return
	var cuenta: Dictionary = p.cuenta()
	print("  ", cuenta)

	# 1. Las especies: cada una está, y los árboles que pide el plano.
	for especie in ARBOLES:
		ver(cuenta.especies.get(especie, 0) >= 2, "hay %s (%d)" % [especie, cuenta.especies.get(especie, 0)])
	for baja in BAJAS:
		ver(cuenta.especies.get(baja, 0) >= 8, "hay %s (%d)" % [baja, cuenta.especies.get(baja, 0)])
	for especie in cuenta.especies:
		ver(
			especie in ARBOLES or especie in BAJAS or especie in ["pasto", "alamo de antes, vestido"],
			"«%s» es una especie conocida" % especie
		)
	ver(cuenta.manchones.get("hito_tala", 0) == 1, "el tala del hito está plantado")
	ver(cuenta.manchones.get("llegada", 0) == 2, "y los dos paraísos de la llegada")
	ver(cuenta.manchones.get("sauces_barranca", 0) >= 1, "y el sauce de la vega")
	var galeria: int = cuenta.manchones.get("galeria_alamos", 0) + cuenta.manchones.get("galeria_alamos_mas", 0)
	ver(galeria >= 5, "la galería del arroyo tiene %d álamos" % galeria)
	for id in Plantas.MANCHON:
		for especie in Plantas.MANCHON[id]:
			ver(
				Plantas.ESPECIES.has(especie) or especie in ["cortadera", "cardo", "junco", "pajonal", "pasto"],
				"%s: «%s» se sabe armar" % [id, especie]
			)
	# El tronco del hito frena, como los demás que caen donde se camina.
	var espacio: PhysicsDirectSpaceState3D = j.nico.get_world_3d().direct_space_state
	j.nico.position = Vector3(-66, 6, 4.6)
	j.cercania.barrer()
	await physics_frame
	await physics_frame
	var pie := Vector3(-67.9, r.suelo(-67.9, 5.7) + 1.2, 5.7)
	var rayo := PhysicsRayQueryParameters3D.create(pie + Vector3(1.5, 0, -1.5), pie, 1)
	ver(not espacio.intersect_ray(rayo).is_empty(), "el tronco del tala del hito frena")

	# 2. El costo: pocas mallas, un solo material, sin luces, y sombra sólo de las que no se ven.
	ver(p.solidas.size() <= 6, "%d mallas sólidas" % p.solidas.size())
	ver(p.sombras.size() <= 6, "%d mallas de sombra" % p.sombras.size())
	ver(p.mallas.size() <= 48, "%d mallas de cartas" % p.mallas.size())
	ver(cuenta.triangulos < 80000, "%d triángulos" % cuenta.triangulos)
	ver(cuenta.cartas < 15000, "%d cartas" % cuenta.cartas)
	ver(p.find_children("*", "Light3D", true, false).is_empty(), "ninguna luz")
	for n: GeometryInstance3D in p.solidas + p.mallas:
		ver(n.material_override == p.material, "%s lleva el material de lo plantado" % n.name)
		ver(n.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "%s no proyecta sombra" % n.name)
	for n in p.sombras:
		ver(
			n.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY and n.visibility_range_end > 0.0,
			"%s sólo proyecta sombra, y sólo de cerca" % n.name
		)
	for n in p.mallas:
		ver(n.visibility_range_end > 0.0 and n.visibility_range_end <= Plantas.RANGO, "%s se corta lejos" % n.name)
	# Están en el árbol desde la carga (el precalentado las dibuja): nada compila en pleno juego.
	for n: Node in p.solidas + p.mallas + p.sombras:
		ver(n.is_inside_tree(), "%s está en el árbol desde la carga" % n.name)

	# 3. La densidad del perfil: las cartas ralean, las copas conservan la mayoría de sus hojas.
	r.densidad(.35)
	var quedan := 0
	var total := 0
	for n in p.mallas:
		var mm: MultiMesh = n.multimesh
		total += mm.instance_count
		quedan += mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
	print("  en Baja quedan %d cartas de %d" % [quedan, total])
	ver(quedan < total * .62 and quedan > total * .25, "en Baja quedan %d cartas de %d" % [quedan, total])
	r.densidad(.6)
	var en_media := 0
	for n in p.mallas:
		var mm: MultiMesh = n.multimesh
		en_media += mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
	ver(en_media > quedan and en_media < total, "en Media, %d" % en_media)
	r.densidad(1.0)
	for n in p.mallas:
		ver(n.multimesh.visible_instance_count == -1, "en Alta, todas")

	# 4. Dónde no: el fondo, el pasillo del auto gris, el cruce de Irma, la cuña de la fuga y la vidriera.
	var fondo := Relieve.LLANO[3].position.y
	var ojo := Vector3(-.16, 1.6, 3.72)
	var malas := {"fondo": 0, "pasillo": 0, "cruce": 0, "fuga": 0, "vidriera": 0, "claro": 0}
	# Lo de los otros: los asientos y los hallazgos de los paseos, y las piedras grandes del arroyo.
	var claros := []
	if Paseos.pedidos():
		for id in Paseos.ASIENTOS:
			claros.append([Paseos.ASIENTOS[id][0], .9])
		for id in ["mojon", "bebedero", "arado"]:
			claros.append([Paseos.SITIOS[id], .5])
	for roca in r.arroyo.rocas:
		if maxf(roca[1].x, roca[1].z) > 1.0:
			claros.append([Vector2(roca[0].x, roca[0].z), maxf(roca[1].x, roca[1].z) * .4])
	for n in p.mallas:
		var mm: MultiMesh = n.multimesh
		for i in mm.instance_count:
			var t: Transform3D = n.global_transform * mm.get_instance_transform(i)
			var q := Vector2(t.origin.x, t.origin.z)
			var punta: float = t.origin.y + .5 * (absf(t.basis.x.y) + absf(t.basis.y.y))
			# Nada crece del otro lado de la línea del fondo; la copa de un árbol de la llegada puede asomar.
			var plantada: bool = mm.get_instance_custom_data(i).a != 0.0
			if q.y > fondo + (0.0 if plantada else 1.5):
				malas.fondo += 1
			if Relieve.PASILLO_AUTO.has_point(q):
				malas.pasillo += 1
			if Relieve.CRUCE_IRMA.has_point(q):
				malas.cruce += 1
			if plantada and claros.any(func(c): return q.distance_to(c[0]) < c[1]):
				malas.claro += 1
			if punta > Relieve.techo_fuga(q.x, q.y) + .05:
				malas.fuga += 1
			var hacia := Vector2(q.x - ojo.x, q.y - ojo.z)
			var rumbo := rad_to_deg(atan2(hacia.x, -hacia.y))
			if rumbo > -16.0 and rumbo < 34.0 and hacia.length() > 30.0:
				if rad_to_deg(atan((punta - ojo.y) / hacia.length())) > 2.9:
					malas.vidriera += 1
	print("  cartas donde no deben: ", malas, " · matas que no brotaron por caer en un claro: ", p.despejadas)
	for motivo in malas:
		ver(malas[motivo] == 0, "ninguna carta en «%s» (%d)" % [motivo, malas[motivo]])
	for n in p.solidas + p.sombras:
		var caja: AABB = n.global_transform * n.get_aabb()
		ver(caja.end.z < fondo + 1.5, "%s no entra al monte del fondo (llega a z %.1f)" % [n.name, caja.end.z])
	for cruce: Vector3 in Rutinas.IRMA_CRUCE:
		for planta in r.plantados:
			var lejos := Vector2(planta[0].x - cruce.x, planta[0].z - cruce.z).length()
			ver(lejos > 1.5, "nada plantado junto al cruce de Irma (%.1f m)" % lejos)

	# 5. El viento del clima llega al sombreador.
	j.clima.viento = Vector3(7, 0, -3)
	p._process(.016)
	var viento: Vector2 = p.material.get_shader_parameter("viento")
	ver(viento.is_equal_approx(Vector2(7, -3) * .011), "el viento del clima mueve lo plantado: %s" % viento)

	# 6. Lo que reverdece de lo que ya estaba: sólo enfrente, y los álamos de enfrente y del lomo.
	ver(Relieve.verdor(Vector2(0, -60)) != Color.WHITE, "enfrente el pasto y el monte reverdecen")
	ver(Relieve.verdor(Vector2(-40, 30)) == Color.WHITE, "en el fondo, no")
	ver(Relieve.verdor(Vector2(60, 60)) == Color.WHITE, "en el pueblo, tampoco")
	var vestidos := 0
	for copa: MeshInstance3D in get_nodes_in_group("copas"):
		var c: Vector3 = copa.global_position
		var verde: bool = copa.material_override == j.g.material(Plantas.VERDE_ALAMO_VIEJO)
		if verde:
			vestidos += 1
		ver(not verde or c.z < fondo, "ningún álamo del fondo cambió de color (%s)" % c)
		ver(not verde or c.z < Plantas.NORTE_Z or c.x < -18.5, "ni los del este del playón (%s)" % c)
	ver(vestidos == cuenta.especies.get("alamo de antes, vestido", -1), "%d álamos de antes, vestidos" % vestidos)
	ver(Relieve.sin_pasto(Vector2(-50, 0)), "en el campo del oeste el pasto es el de lo plantado")
	ver(not Relieve.sin_pasto(Vector2(-50, 30)), "en el fondo, el de siempre")
	ver(not Relieve.sin_pasto(Vector2(0, -60)), "y en el campo de enfrente, también")
	d.detener()
	await j.apagar_audio_de_prueba()
	borrar_temporales()
	print("PLANTAS | errores=", fallos)
	quit(1 if fallos else 0)
