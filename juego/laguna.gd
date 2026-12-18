extends Node3D
## La laguna de El Tala (3.0): al sur del pueblo, pasando la tranquera de Los Talas. Agua baja con juncos, un
## muelle de tablas con un cajón en la punta, la casilla de chapa donde los pescadores dejan la caña y el tarro
## de carnada, y del otro lado una reposera vieja. La pesca es opcional y dura dos o tres minutos:
##   caña (casilla) → carnada (el facón la corta, facon.cortable) → sentarse en el cajón (descanso.sumar) →
##   tirar → esperar (se puede fumar o tomar mate) → recoger cuando pica.
## Sale casi siempre una mojarra o algo que se devuelve. Una vez por partida la línea se engancha en algo que no
## es un pez: una llave con llavero. No confirma nada (NICO.md, «La ambigüedad con Beto»): tiene su explicación
## en el mundo y Nico la anota.
## De noche la laguna cambia: el agua se pone negra y quieta, sube una neblina baja, la boya lleva luz química y
## del otro lado hay un farol que se apaga cuando uno se acerca (un pescador que se fue, o no).
##
## Lo quieto va a los lotes de afueras; el agua, los juncos, las paredes y lo que se mueve, en el sector
## "laguna" de j.cercania (docs/Rendimiento.md). Coordenadas del mundo: el norte es -Z.
##
## API: en_agua(q), accion(id), notas() ([hora, texto] para la libreta), hallados() y, para las pruebas, `fase`,
## `cana`, `carnada`, `ultimo_aviso`.
const Copy = preload("res://copy.gd")
const Caserio = preload("res://caserio.gd")
## Centro y radios del agua: una mancha irregular adentro de Caserio.LAGUNA.
const CENTRO := Vector2(84, 162)
const RADIOS := Vector2(22, 14.5)
const LADOS := 44
## Lo caminable de la orilla (el mismo rectángulo que suma afueras.CAMINABLE).
const ORILLA := Rect2(44, 135, 69.5, 49)
const NIVEL := -.04
## Altura de las tablas del muelle.
const PISO := .3
const MUELLE_X := 80.0
## Medio ancho del muelle, contando las paredes de los costados.
const MUELLE_MEDIO := 1.05
const LARGO := 9.6
const CASILLA := Vector3(51.8, 0, 151.5)
const REPOSERA := Vector3(101.8, 0, 173.8)
const ASIENTO := "laguna_cajon"
## Lo raro que puede salir, en orden.
const RAROS := ["llave"]
## Segundos para recoger cuando la boya se hunde.
const VENTANA := 2.8
const TIRO := 1.5
const RECOGE := 1.5
const MUESTRA := 2.2
const AGUA_DIA := Color("#2f3d37")
const AGUA_NOCHE := Color("#0b0f10")
## Lo que el agua devuelve del cielo a ras de la superficie.
const CIELO_DIA := Color("#8ea4b3")
const CIELO_NOCHE := Color("#23222e")
const MADERA := "#6d5a45"
const TABLA := "#7d6a52"
const CHAPA := "#6f7066"
## Lo que dice Nico y lo que se lee, por clave del guion.
var TEXTOS := {
	"laguna.llegar": Copy.t("laguna.llegar"),
	"laguna.pista_casilla": Copy.t("laguna.pista_casilla"),
	"laguna.cana.tomada": Copy.t("laguna.cana.tomada"),
	"laguna.cana.devuelta": Copy.t("laguna.cana.devuelta"),
	"laguna.cana.se_queda": Copy.t("laguna.cana.se_queda"),
	"laguna.carnada.sin_filo": Copy.t("laguna.carnada.sin_filo"),
	"laguna.carnada.cortada": Copy.t("laguna.carnada.cortada"),
	"laguna.carnada.otra": Copy.t("laguna.carnada.otra"),
	"laguna.carnada.ya": Copy.t("laguna.carnada.ya"),
	"laguna.de_pie": Copy.t("laguna.de_pie"),
	"laguna.sin_cana": Copy.t("laguna.sin_cana"),
	"laguna.sin_carnada": Copy.t("laguna.sin_carnada"),
	"laguna.esperar": Copy.t("laguna.esperar"),
	"laguna.temprano": Copy.t("laguna.temprano"),
	"laguna.comida": Copy.t("laguna.comida"),
	"laguna.comida_vacio": Copy.t("laguna.comida_vacio"),
	"laguna.levantado": Copy.t("laguna.levantado"),
	"laguna.enganche": Copy.t("laguna.enganche"),
	"laguna.pez.mojarra": Copy.t("laguna.pez.mojarra"),
	"laguna.pez.dientudo": Copy.t("laguna.pez.dientudo"),
	"laguna.pez.bagre": Copy.t("laguna.pez.bagre"),
	"laguna.pez.rama": Copy.t("laguna.pez.rama"),
	"laguna.pez.bolsa": Copy.t("laguna.pez.bolsa"),
	"laguna.hallazgo.llave.titulo": Copy.t("laguna.hallazgo.llave.titulo"),
	"laguna.hallazgo.llave": Copy.t("laguna.hallazgo.llave"),
	"laguna.nota.llave": Copy.t("laguna.nota.llave"),
	"laguna.reposera.dia": Copy.t("laguna.reposera.dia"),
	"laguna.reposera.noche": Copy.t("laguna.reposera.noche"),
}

var af
var j
var g
var azar := RandomNumberGenerator.new()
var raiz: Node3D
## Contorno del agua (en el plano) y dónde la cruza el muelle.
var contorno := PackedVector2Array()
var costa := 147.3
var fin := 157.0
## Dónde está la caña: "casilla" (colgada), "mano" (Nico la lleva) o "muelle" (en la horquilla, con la línea afuera).
var cana := "casilla"
## Pedazos de carnada cortados y si el anzuelo tiene uno.
var carnada := 0
var encarnado := false
## "" (nada en el agua), "tiro", "espera", "pique", "enganche", "recoge" o "muestra".
var fase := ""
var presa := ""
var _t := 0.0
var _espera := 0.0
var _tironcito := 0.0
var _ocasiones := 0
var _objetivo := Vector3.ZERO
var _sentado := false
var _ultimo := Vector3.ZERO
var _adentro_t := 0.0
var _avisos := {}
## La clave de lo último que dijo Nico acá (para las pruebas).
var ultimo_aviso := ""
var _local := {}
## Agua, neblina, boya y luz química.
var _agua: MeshInstance3D
var _agua_mat: ShaderMaterial
var _niebla: Array[MeshInstance3D] = []
var _niebla_mat: StandardMaterial3D
var _boya: Node3D
var _quimica: MeshInstance3D
var _linea: MeshInstance3D
var _onda: MeshInstance3D
var _onda_t := 9.0
## La caña: un solo modelo que pasa de la pared de la casilla a la mano y a la horquilla.
var _cana: Node3D
var _cana_pared := Transform3D.IDENTITY
var _cana_horquilla := Transform3D.IDENTITY
var _area_cana: Area3D
var _area_carnada: Area3D
var _area_agua: Area3D
var _area_cajon: Area3D
## Lo que sale del agua, colgado del anzuelo delante de la cámara.
var _presa: Node3D
var _presas := {}
## El farol del otro lado.
var _farol: MeshInstance3D
var _farol_on: StandardMaterial3D
var _farol_off: StandardMaterial3D
var _farol_apagado := false
var _farol_mirado := 0.0
var _chapoteo := 40.0


func montar(afueras) -> void:
	af = afueras
	j = af.j
	g = af.g
	name = "laguna"
	azar.seed = 1476
	af.TEXTOS["laguna_orilla"] = Copy.t("laguna.orilla")
	_contorno()
	_orilla()
	_muelle()
	_casilla()
	_reposera()
	_tranqueras()
	raiz = j.cercania.sector("laguna", ORILLA, 70.0)
	_armar_agua()
	_juncos()
	_paredes()
	_armar_cana()
	_armar_boya()
	_armar_presas()
	_areas()
	j.cercania.mirador("laguna", Vector3(76, 1.6, 140.5), Vector3(84, 0, 160))
	j.cercania.mirador("muelle", Vector3(MUELLE_X, PISO + 1.4, fin - 1.2), Vector3(MUELLE_X + 3, 0, fin + 12))


# --- Armado: el agua y la orilla ---


func _radio(a: float) -> float:
	return 1.0 + .05 * sin(3.0 * a + 1.3) + .035 * sin(5.0 * a + .4) + .02 * sin(8.0 * a + 2.0)


func _contorno() -> void:
	for i in LADOS:
		var a := TAU * i / LADOS
		var r := _radio(a)
		contorno.append(CENTRO + Vector2(cos(a) * RADIOS.x * r, sin(a) * RADIOS.y * r))
	# Dónde la orilla norte cruza la línea del muelle.
	for i in LADOS:
		var a: Vector2 = contorno[i]
		var b: Vector2 = contorno[(i + 1) % LADOS]
		if a.y < CENTRO.y and (a.x - MUELLE_X) * (b.x - MUELLE_X) <= 0.0 and a.x != b.x:
			costa = lerpf(a.y, b.y, (MUELLE_X - a.x) / (b.x - a.x))
	fin = costa + LARGO


## Está en el agua (en el plano). Lo usa afueras.dentro(): el agua no es caminable.
func en_agua(q: Vector2) -> bool:
	if not Caserio.LAGUNA.has_point(q):
		return false
	# Las tablas del muelle se pisan.
	if absf(q.x - MUELLE_X) <= .9 and q.y <= fin:
		return false
	return Geometry2D.is_point_in_polygon(q, contorno)


func _orilla() -> void:
	# Barro a lo largo del agua, en tiras que se pisan apenas corridas en altura para que no titilen.
	for i in LADOS:
		var a: Vector2 = contorno[i]
		var b: Vector2 = contorno[(i + 1) % LADOS]
		var medio := (a + b) * .5
		var afuera := (medio - CENTRO).normalized()
		var giro := Basis(Vector3.UP, atan2(b.x - a.x, b.y - a.y))
		var p := medio + afuera * .55
		var tono: String = af.BARRO if i % 3 else "#332b20"
		af._p(Vector3(p.x, -.086 + .003 * (i % 3), p.y), Vector3(2.2, .02, a.distance_to(b) + .5), tono, giro, "suelo")
	# Lo que le faltaba de suelo al este, entre el campo del sur y el monte.
	af._p(Vector3(114, -.2, 165), Vector3(8, .18, 60), af.PASTIZAL, Basis.IDENTITY, "suelo")
	# Sendita de la huella a la casilla.
	for k in 5:
		var p := Vector2(56.5, 142.5).lerp(Vector2(53.6, 150.8), (k + .5) / 5.0)
		af._p(Vector3(p.x, -.087, p.y), Vector3(1.0, .02, 2.0), af.TIERRA, Basis(Vector3.UP, .34), "suelo")
	# Sin pasto en el muelle, la sendita y la casilla.
	af._evitar.append(Rect2(MUELLE_X - 1.6, costa - 3.4, 3.2, 4.0))
	af._evitar.append(Rect2(CASILLA.x - 2.4, CASILLA.z - 9.5, 6.5, 12.0))
	# Los postes del tendido que siguen por el camino: dentro de lo caminable no se atraviesan.
	for z in [140.0, 168.0]:
		af._solido(Vector3(55.2, 1.5, z), Vector3(.3, 3, .3))


func _armar_agua() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in LADOS:
		var a: Vector2 = contorno[i]
		var b: Vector2 = contorno[(i + 1) % LADOS]
		for q in [CENTRO, b, a]:
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(q.x, NIVEL, q.y))
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode cull_disabled;
uniform vec3 color : source_color = vec3(0.18, 0.24, 0.21);
uniform vec3 cielo : source_color = vec3(0.5, 0.6, 0.68);
uniform float quieta = 0.0;
varying vec3 mundo;
void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 p = mundo.xz;
	float t = TIME * (1.0 - 0.7 * quieta);
	float fuerza = 1.0 - 0.6 * quieta;
	vec3 n = vec3(
		(sin(p.x * 1.3 + t * 0.9) * 0.05 + sin(p.y * 2.7 - t * 1.3) * 0.03 + sin((p.x + p.y) * 4.1 + t * 2.1) * 0.015) * fuerza,
		1.0,
		(cos(p.y * 1.6 + t * 0.7) * 0.05 + sin(p.x * 3.3 + t * 1.6) * 0.025) * fuerza);
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(n), 0.0)).xyz);
	// Sin reflejos de verdad: a ras del agua se ve el cielo, y las ondas lo cortan en franjas.
	float rasante = pow(1.0 - clamp(dot(normalize(VIEW), NORMAL), 0.0, 1.0), 3.0);
	ALBEDO = mix(color, cielo, rasante * 0.75);
	ROUGHNESS = 0.07;
	METALLIC = 0.15;
	SPECULAR = 0.6;
}"""
	_agua_mat = ShaderMaterial.new()
	_agua_mat.shader = sh
	_agua = MeshInstance3D.new()
	_agua.name = "agua"
	_agua.mesh = st.commit()
	_agua.material_override = _agua_mat
	_agua.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	raiz.add_child(_agua)
	g.precalentar(_agua_mat)
	# La neblina baja de la noche: planos casi transparentes que se corren despacio.
	_niebla_mat = StandardMaterial3D.new()
	_niebla_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_niebla_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_niebla_mat.albedo_color = Color(.62, .66, .68, 0.0)
	_niebla_mat.roughness = 1.0
	var plano := QuadMesh.new()
	plano.size = Vector2(26, 9)
	g.precalentar(_niebla_mat, plano)
	for k in 4:
		var n := MeshInstance3D.new()
		n.name = "niebla_%d" % k
		n.mesh = plano
		n.material_override = _niebla_mat
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.rotation.x = -PI / 2
		n.position = Vector3(CENTRO.x - 9 + k * 6, .22 + k * .09, CENTRO.y - 6 + (k % 2) * 9)
		n.visible = false
		raiz.add_child(n)
		_niebla.append(n)


## Juncos y totoras en matas a lo largo del agua, menos en el muelle. Una MultiMesh sin sombra.
func _juncos() -> void:
	var lugares: Array[Transform3D] = []
	var tonos: Array[Color] = []
	for i in LADOS:
		var a: Vector2 = contorno[i]
		if azar.randf() < .3 or (absf(a.x - MUELLE_X) < 4.0 and a.y < CENTRO.y):
			continue
		var afuera := (a - CENTRO).normalized()
		var centro_mata := a + afuera * azar.randf_range(-.8, .5)
		for k in azar.randi_range(6, 12):
			var p := centro_mata + Vector2(azar.randf_range(-1.1, 1.1), azar.randf_range(-1.1, 1.1))
			var alto := azar.randf_range(.7, 1.7)
			var giro := Basis(
				Vector3(azar.randf_range(-1, 1), 0, azar.randf_range(-1, 1)).normalized(), .2 * azar.randf()
			)
			var forma := giro.scaled(Vector3(.025, alto, .025))
			lugares.append(Transform3D(forma, Vector3(p.x, NIVEL + alto * .5 - .05, p.y)))
			var seco := azar.randf() < .25
			tonos.append(Color("#8a7d55") if seco else Color("#55613a").lerp(Color("#6d7444"), azar.randf()))
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = .9
	var malla := BoxMesh.new()
	malla.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = malla
	mm.instance_count = lugares.size()
	for i in lugares.size():
		mm.set_instance_transform(i, lugares[i])
		mm.set_instance_color(i, tonos[i])
	var n := MultiMeshInstance3D.new()
	n.name = "juncos"
	n.multimesh = mm
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	raiz.add_child(n)


## Paredes invisibles: el borde del agua (menos donde entra el muelle) y los costados y la punta del muelle.
func _paredes() -> void:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "paredes_laguna"
	raiz.add_child(cuerpo)
	for i in LADOS:
		var a: Vector2 = contorno[i]
		var b: Vector2 = contorno[(i + 1) % LADOS]
		for tramo in _fuera_del_muelle(a, b):
			_pared(cuerpo, tramo[0], tramo[1])
	for lado in [-1.0, 1.0]:
		var x: float = MUELLE_X + lado * MUELLE_MEDIO
		_pared(cuerpo, Vector2(x, costa - .4), Vector2(x, fin + .3))
	_pared(cuerpo, Vector2(MUELLE_X - MUELLE_MEDIO, fin + .3), Vector2(MUELLE_X + MUELLE_MEDIO, fin + .3))
	# La rampa y las tablas del muelle.
	var sube := PISO + .05
	var largo := 2.2
	var rampa := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = Vector3(1.8, .1, sqrt(largo * largo + sube * sube))
	rampa.shape = forma
	var inclinada := Basis(Vector3.RIGHT, -atan2(sube, largo))
	rampa.transform = Transform3D(
		inclinada, Vector3(MUELLE_X, (PISO - .05) * .5, costa - .2 - largo * .5) + inclinada * Vector3(0, -.05, 0)
	)
	cuerpo.add_child(rampa)
	var tablas := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(1.8, .2, fin - costa + .2)
	tablas.shape = caja
	tablas.position = Vector3(MUELLE_X, PISO - .1, (costa - .2 + fin) * .5)
	cuerpo.add_child(tablas)
	# La casilla: la pared del fondo, los costados y los postes del frente.
	for s in [
		[Vector3(CASILLA.x - 1.2, 1.1, CASILLA.z), Vector3(.12, 2.2, 2.8)],
		[Vector3(CASILLA.x - .5, 1.0, CASILLA.z - 1.4), Vector3(1.4, 2.0, .1)],
		[Vector3(CASILLA.x - .5, 1.0, CASILLA.z + 1.4), Vector3(1.4, 2.0, .1)],
		[Vector3(CASILLA.x + 1.3, 1.0, CASILLA.z - 1.3), Vector3(.14, 2.0, .14)],
		[Vector3(CASILLA.x + 1.3, 1.0, CASILLA.z + 1.3), Vector3(.14, 2.0, .14)],
		[Vector3(CASILLA.x - .75, .25, CASILLA.z - .55), Vector3(.5, .5, .9)],
	]:
		var col := CollisionShape3D.new()
		var b := BoxShape3D.new()
		b.size = s[1]
		col.shape = b
		col.position = s[0]
		cuerpo.add_child(col)


## Las partes del segmento que quedan afuera de la franja del muelle (en la orilla norte).
func _fuera_del_muelle(a: Vector2, b: Vector2) -> Array:
	var x0 := MUELLE_X - MUELLE_MEDIO
	var x1 := MUELLE_X + MUELLE_MEDIO
	if (a.y + b.y) * .5 > CENTRO.y or maxf(a.x, b.x) <= x0 or minf(a.x, b.x) >= x1:
		return [[a, b]]
	var izq := a if a.x < b.x else b
	var der := b if a.x < b.x else a
	var partes := []
	if izq.x < x0:
		partes.append([izq, izq.lerp(der, (x0 - izq.x) / (der.x - izq.x))])
	if der.x > x1:
		partes.append([izq.lerp(der, (x1 - izq.x) / (der.x - izq.x)), der])
	return partes


func _pared(cuerpo: StaticBody3D, a: Vector2, b: Vector2) -> void:
	var c := (a + b) * .5
	var d := b - a
	var col := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = Vector3(.4, 4, d.length() + .3)
	col.shape = forma
	col.position = Vector3(c.x, 1.5, c.y)
	col.rotation.y = atan2(d.x, d.y)
	cuerpo.add_child(col)


# --- Armado: lo quieto (lotes de afueras) ---


func _muelle() -> void:
	var x := MUELLE_X
	# Rampa de la orilla a las tablas.
	var sube := PISO + .05
	var largo := 2.2
	var inclinada := Basis(Vector3.RIGHT, -atan2(sube, largo))
	af._p(
		Vector3(x, (PISO - .05) * .5 - .04, costa - .2 - largo * .5),
		Vector3(1.7, .07, sqrt(largo * largo + sube * sube)),
		MADERA,
		inclinada
	)
	# Tablas atravesadas, con alguna que falta cerca de la punta.
	var z := costa - .2
	var k := 0
	while z < fin - .1:
		if k != 27:
			var tono: String = [TABLA, "#6f5c47", "#857059", "#5f4e3c"][azar.randi() % 4]
			var torcida := Basis(Vector3.UP, azar.randf_range(-.025, .025))
			af._p(Vector3(x + azar.randf_range(-.03, .03), PISO - .025, z + .11), Vector3(1.8, .05, .22), tono, torcida)
		z += .26
		k += 1
	# Largueros, pilotes y una baranda baja de cada lado (la punta queda libre para sentarse).
	for lado in [-1.0, 1.0]:
		af._p(Vector3(x + lado * .72, PISO - .12, (costa + fin) * .5), Vector3(.1, .14, fin - costa), "#4a3d30")
		var zp := costa
		while zp <= fin:
			af._p(
				Vector3(x + lado * .86, (PISO + NIVEL) * .5 - .2, zp), Vector3(.14, PISO - NIVEL + .5, .14), "#3f342a"
			)
			if zp < fin - 1.6:
				af._p(Vector3(x + lado * .86, PISO + .45, zp), Vector3(.08, .9, .08), "#5a4a39")
			zp += 2.4
		af._p(
			Vector3(x + lado * .86, PISO + .88, (costa + fin - 1.6) * .5), Vector3(.06, .06, fin - 1.6 - costa), MADERA
		)
	# El cajón de verdura dado vuelta para sentarse y la horquilla para apoyar la caña.
	var cajon := Vector3(x, PISO, fin - .8)
	af._p(cajon + Vector3(0, .17, 0), Vector3(.5, .34, .38), "#8a6a44")
	for y in [.08, .2]:
		af._p(cajon + Vector3(0, y, .195), Vector3(.52, .06, .015), "#a1825a")
	var horquilla := Vector3(x + .55, PISO, fin - .3)
	af._p(horquilla + Vector3(0, .3, 0), Vector3(.035, .6, .035), "#5b4a36")
	for d in [-1.0, 1.0]:
		af._p(horquilla + Vector3(d * .04, .66, 0), Vector3(.025, .14, .025), "#5b4a36", Basis(Vector3.BACK, -d * .4))
	# Una lata de pintura con colillas y la pava de alguien, abollada.
	af._p(Vector3(x - .6, PISO + .08, fin - 1.4), Vector3(.13, .16, .13), "#7b7f7a")


func _casilla() -> void:
	var c := CASILLA
	# Pared del fondo y costados de chapa, techo inclinado y dos postes al frente (mira al agua, +X).
	af._p(c + Vector3(-1.2, 1.1, 0), Vector3(.05, 2.2, 2.8), CHAPA)
	for z in [-1.4, 1.4]:
		af._p(c + Vector3(-.5, 1.0, z), Vector3(1.4, 2.0, .05), "#646559" if z < 0 else CHAPA)
	for z in [-1.3, 1.3]:
		af._p(c + Vector3(1.3, .97, z), Vector3(.12, 1.94, .12), af.QUEBRACHO)
	af._p(c + Vector3(.05, 2.08, 0), Vector3(2.8, .05, 3.0), af.OXIDO, Basis(Vector3.BACK, -.12))
	# Banco de cajones con la tabla y el tarro de las mojarras.
	af._p(c + Vector3(-.75, .25, -.55), Vector3(.5, .5, .9), "#8a6a44")
	af._p(c + Vector3(-.72, .515, -.6), Vector3(.36, .03, .5), "#9b7b55")
	af._p(c + Vector3(-.72, .6, -.2), Vector3(.14, .17, .14), "#a7a596")
	af._p(c + Vector3(-.72, .69, -.2), Vector3(.15, .02, .15), "#2f5c8a")
	# Dos clavos para la caña, una red vieja y un salvavidas naranja desteñido colgados de la pared.
	for z in [-1.0, .9]:
		af._p(c + Vector3(-1.13, 1.48, z), Vector3(.1, .02, .02), "#3a3a36")
	af._p(c + Vector3(-1.14, .95, .75), Vector3(.03, .9, .7), "#6b4a3a")
	af._p(c + Vector3(-.5, 1.15, 1.34), Vector3(.5, .5, .06), "#c0703a")
	af._p(c + Vector3(-.5, 1.15, 1.32), Vector3(.24, .24, .07), "#646559")
	# Un balde y una botella de lavandina cortada para el agua.
	af._p(c + Vector3(.4, .15, 1.0), Vector3(.26, .3, .26), "#3f6b8f")
	af._p(c + Vector3(.75, .12, .95), Vector3(.12, .24, .12), "#d8d5c9")


func _reposera() -> void:
	var r := REPOSERA
	var giro := Basis(Vector3.UP, 2.4)
	af._p(r + giro * Vector3(0, .3, 0), Vector3(.55, .05, .6), "#4f6e8a", giro * Basis(Vector3.RIGHT, -.2))
	af._p(r + giro * Vector3(0, .62, .32), Vector3(.55, .6, .05), "#4f6e8a", giro * Basis(Vector3.RIGHT, .35))
	for d in [-1.0, 1.0]:
		af._p(r + giro * Vector3(d * .28, .2, 0), Vector3(.03, .4, .7), "#9a9a90", giro * Basis(Vector3.RIGHT, .5))
	af._p(r + giro * Vector3(.55, .1, -.25), Vector3(.13, .18, .13), "#7a4a2a")
	af._evitar.append(Rect2(r.x - 1.5, r.z - 1.5, 3, 3))


## La tranquera de Los Talas abierta del todo (la hoja contra el alambrado) y, al fondo, el camino que sigue
## para el sur con la tranquera cerrada y el último alambrado.
func _tranqueras() -> void:
	for x in [46.8, 53.2]:
		af._p(Vector3(x, .85, 135), Vector3(.24, 1.9, .24), af.QUEBRACHO)
	var pivote := Vector3(53.05, 0, 135.15)
	var d := Vector3(.26, 0, .97).normalized()
	for k in 5:
		af._t3(pivote + Vector3.UP * (.3 + k * .26), pivote + d * 3.7 + Vector3.UP * (.3 + k * .26), .05, "#8b8f86")
	af._t3(pivote + d * 3.65 + Vector3.UP * .2, pivote + d * 3.65 + Vector3.UP * 1.45, .07, "#8b8f86")
	af._t3(pivote + d * .1 + Vector3.UP * .3, pivote + d * 3.6 + Vector3.UP * 1.34, .045, "#7c8078")
	af._alambrado(Vector2(44, 184), Vector2(47, 184), .5)
	af._tranquera(Vector3(47, 0, 184), 0.0, 0.0)
	af._alambrado(Vector2(51.2, 184), Vector2(113.5, 184), .55)
	af._muro(Vector2(47, 184), Vector2(51.2, 184))
	af._muro(Vector2(44, 135), Vector2(44, 184))
	af._muro(Vector2(113.5, 135), Vector2(113.5, 184))


# --- Armado: lo que se mueve (sector) ---


func _armar_cana() -> void:
	_cana = Node3D.new()
	_cana.name = "cana"
	raiz.add_child(_cana)
	# A lo largo de -Z desde el talón: mango de corcho, reel, caña de bambú en tres tramos y la línea.
	var tramos := [[0.0, .36, .017, "#8f6b45"], [.36, 1.2, .011, "#b59a62"], [1.2, 2.3, .006, "#a48c58"]]
	for t in tramos:
		var tubo: MeshInstance3D = g.cyl(_cana, Vector3(0, 0, -(t[0] + t[1]) * .5), t[2], t[1] - t[0], t[3], 6)
		tubo.rotation.x = -PI / 2
		tubo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var reel: MeshInstance3D = g.cyl(_cana, Vector3(0, -.045, -.22), .032, .03, "#3b3d3a", 10)
	reel.rotation.z = PI / 2
	g.box(_cana, Vector3(0, -.025, -.22), Vector3(.01, .03, .02), "#2c2e2c")
	for z in [.55, .95, 1.4, 1.85, 2.28]:
		g.box(_cana, Vector3(0, -.012, -z), Vector3(.006, .014, .006), "#c9c7bd")
	for m in _cana.get_children():
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_cana_pared = Transform3D(Basis.looking_at(Vector3(0, 0, -1)), CASILLA + Vector3(-1.08, 1.52, 1.15))
	var talon := Vector3(MUELLE_X + .42, PISO + .1, fin - 1.05)
	var horqueta := Vector3(MUELLE_X + .55, PISO + .68, fin - .3)
	_cana_horquilla = Transform3D(Basis.looking_at((horqueta - talon).normalized()), talon)
	_cana.transform = _cana_pared
	_linea = g.box(raiz, Vector3.ZERO, Vector3(.004, .004, 1), "#d9d7cc")
	_linea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_linea.visible = false


func _armar_boya() -> void:
	_boya = Node3D.new()
	_boya.name = "boya"
	raiz.add_child(_boya)
	g.cyl(_boya, Vector3(0, .02, 0), .028, .05, "#c8342a", 8)
	g.cyl(_boya, Vector3(0, .06, 0), .022, .03, "#e8e4d6", 8)
	g.cyl(_boya, Vector3(0, .1, 0), .004, .06, "#2a2a28", 4)
	var quimica := StandardMaterial3D.new()
	quimica.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	quimica.albedo_color = Color("#8dff6a")
	g.precalentar(quimica)
	_quimica = g.box(_boya, Vector3(0, .14, 0), Vector3(.012, .05, .012), "#8dff6a")
	_quimica.material_override = quimica
	for m in _boya.get_children():
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_boya.visible = false
	# Las ondas donde cae la boya o salta un pez.
	var aro := TorusMesh.new()
	aro.inner_radius = .96
	aro.outer_radius = 1.0
	aro.rings = 24
	aro.ring_segments = 3
	_onda = MeshInstance3D.new()
	_onda.mesh = aro
	_onda.material_override = g.material("#56645f")
	_onda.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_onda.visible = false
	raiz.add_child(_onda)
	g.precalentar(_onda.material_override, aro)
	# El farol del pescador del otro lado: sólo de noche.
	_farol_on = StandardMaterial3D.new()
	_farol_on.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_farol_on.albedo_color = Color("#ffd38a")
	_farol_off = g.material("#2c2a24")
	g.precalentar(_farol_on)
	var farol_pie := REPOSERA + Basis(Vector3.UP, 2.4) * Vector3(-.55, 0, -.2)
	g.box(raiz, farol_pie + Vector3(0, .09, 0), Vector3(.12, .18, .12), "#3b3d3a")
	_farol = g.box(raiz, farol_pie + Vector3(0, .2, 0), Vector3(.08, .06, .08), "#ffd38a")
	_farol.material_override = _farol_off


## Lo que puede salir del agua, a escala real, colgando del anzuelo.
func _armar_presas() -> void:
	_presa = Node3D.new()
	_presa.name = "presa"
	j.nico.cam.add_child(_presa)
	_presa.position = Vector3(.03, -.1, -.62)
	_presa.visible = false
	var formas := {
		"mojarra":
		[
			[Vector3(0, -.05, 0), Vector3(.012, .04, .1), "#b9c2c2"],
			[Vector3(0, -.05, .06), Vector3(.008, .03, .03), "#9aa5a6"]
		],
		"dientudo":
		[
			[Vector3(0, -.06, 0), Vector3(.014, .038, .13), "#a7ab9a"],
			[Vector3(0, -.06, .075), Vector3(.008, .032, .03), "#8c917f"]
		],
		"bagre":
		[
			[Vector3(0, -.07, 0), Vector3(.035, .04, .14), "#5b5546"],
			[Vector3(0, -.07, .085), Vector3(.01, .036, .035), "#4a4538"]
		],
		"rama":
		[
			[Vector3(0, -.12, 0), Vector3(.025, .25, .025), "#4a3a2a"],
			[Vector3(.04, -.15, 0), Vector3(.015, .12, .015), "#3b2e22"]
		],
		"bolsa": [[Vector3(0, -.1, 0), Vector3(.16, .19, .012), "#d9d6cc"]],
		"llave":
		[
			[Vector3(0, -.03, 0), Vector3(.004, .025, .025), "#6b6a4f"],
			[Vector3(0, -.065, 0), Vector3(.004, .05, .011), "#5d7a5a"],
			[Vector3(0, -.03, .03), Vector3(.003, .045, .032), "#c6bf9c"]
		],
	}
	for id in formas:
		var n := Node3D.new()
		n.name = id
		n.visible = false
		_presa.add_child(n)
		for f in formas[id]:
			var m: MeshInstance3D = g.box(n, f[0], f[1], f[2])
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_presas[id] = n
	g.box(_presa, Vector3(0, .02, 0), Vector3(.002, .05, .002), "#d9d7cc")


func _areas() -> void:
	var c := CASILLA
	_area_cana = g.action(
		raiz, c + Vector3(-1.0, 1.5, 0), Vector3(.4, .5, 2.4), "laguna_cana", Copy.t("laguna.cana.accion")
	)
	_area_carnada = g.action(
		raiz, c + Vector3(-.72, .65, -.4), Vector3(.5, .4, .8), "laguna_carnada", Copy.t("laguna.carnada.accion")
	)
	j.facon.cortable(
		_area_carnada,
		Copy.t("laguna.carnada.cortar"),
		func():
			_cortar_carnada()
			return true
	)
	var cajon := Vector3(MUELLE_X, PISO, fin - .8)
	_area_cajon = g.action(raiz, cajon + Vector3(0, .45, 0), Vector3(.7, .9, .6), ASIENTO, Copy.t("laguna.sentarse"))
	j.descanso.sumar(ASIENTO, cajon, PI, 1.12, -.24, _area_cajon)
	_area_agua = g.action(
		raiz,
		Vector3(MUELLE_X, PISO + 1.2, fin + .9),
		Vector3(4.2, 3.6, 1.8),
		"laguna_agua",
		Copy.t("laguna.mirar_agua")
	)
	g.action(
		raiz, REPOSERA + Vector3(0, .5, 0), Vector3(1.2, 1.0, 1.2), "laguna_reposera", Copy.t("laguna.reposera.accion")
	)


# --- Datos de la partida ---


func _datos() -> Dictionary:
	if j.desvio and j.desvio.activo:
		return j.desvio.datos
	return _local


## [id, hora] de lo raro que salió en esta partida, en orden.
func hallados() -> Array:
	return _datos().get("laguna_hallazgos", [])


## Anotaciones personales para la libreta: [hora, texto].
func notas() -> Array:
	var lista := []
	for h in hallados():
		lista.append([h[1], TEXTOS["laguna.nota." + str(h[0])]])
	return lista


func _noche() -> float:
	return af.caserio._noche() if af.caserio else 0.0


func _aviso(clave: String, dura := 4.5, una_vez := false) -> void:
	if una_vez:
		if _avisos.has(clave):
			return
		_avisos[clave] = true
	ultimo_aviso = clave
	j.hud.aviso(TEXTOS[clave], dura)


# --- Lo que se usa ---


func accion(id: String) -> bool:
	match id:
		"laguna_cana":
			_usar_cana()
		"laguna_carnada":
			if carnada > 0 or encarnado:
				_aviso("laguna.carnada.ya")
			else:
				_aviso("laguna.carnada.sin_filo", 5.0)
		"laguna_agua":
			_usar_agua()
		"laguna_reposera":
			_aviso("laguna.reposera.noche" if _noche() > .5 else "laguna.reposera.dia", 5.5)
		_:
			return false
	return true


func _usar_cana() -> void:
	match cana:
		"casilla":
			cana = "mano"
			j.sonido.play_fx("agarrar", _area_cana.global_position)
			_aviso("laguna.cana.tomada", 5.0, true)
			_avisos["laguna.pista_casilla"] = true
		"mano":
			_colgar(false)
			_aviso("laguna.cana.devuelta", 2.5)


func _cortar_carnada() -> void:
	carnada = 3
	_avisos["laguna.pista_casilla"] = true
	if not _datos().get("laguna_carnada", false):
		_datos().laguna_carnada = true
		_aviso("laguna.carnada.cortada", 5.0)
	else:
		_aviso("laguna.carnada.otra", 3.0)


func _usar_agua() -> void:
	if j.descanso.silla != ASIENTO:
		_aviso("laguna.de_pie", 3.0)
		return
	match fase:
		"":
			if cana != "mano":
				_aviso("laguna.sin_cana", 5.0)
			elif not encarnado and carnada <= 0:
				_aviso("laguna.sin_carnada", 4.5)
			else:
				_tirar()
		"espera":
			_recoger("temprano" if encarnado else "comida")
		"pique":
			_recoger(_pez())
		"enganche":
			_recoger(_raro())


## El prompt del agua delante del cajón, según cómo va la pesca.
func _rotulo_agua() -> String:
	if j.descanso.silla != ASIENTO:
		return Copy.t("laguna.mirar_agua")
	match fase:
		"":
			return Copy.t("laguna.tirar") if cana == "mano" else Copy.t("laguna.mirar_agua")
		"espera":
			return Copy.t("laguna.recoger")
		"pique":
			return Copy.t("laguna.recoger_pique")
		"enganche":
			return Copy.t("laguna.recoger_trabado")
	return ""


func _tirar() -> void:
	if not encarnado:
		carnada -= 1
		encarnado = true
	fase = "tiro"
	_t = 0.0
	_objetivo = Vector3(MUELLE_X + azar.randf_range(-1.6, 1.8), NIVEL, fin + azar.randf_range(6.0, 9.0))
	j.sonido.play_fx("agarrar", j.nico.cam.global_position)
	_registrar("tirar")


func _recoger(que: String) -> void:
	presa = que
	fase = "recoge"
	_t = 0.0
	_cana_en_mano()
	j.sonido.play_fx("agarrar", j.nico.cam.global_position)
	if que in ["temprano", "comida"]:
		return
	encarnado = false
	if que in RAROS:
		_ocasiones = 0
	_datos().laguna_sacadas = int(_datos().get("laguna_sacadas", 0)) + 1


## Lo que sale cuando se recoge a tiempo. La primera vez, una mojarra.
func _pez() -> String:
	if int(_datos().get("laguna_sacadas", 0)) == 0:
		return "mojarra"
	var r := azar.randf()
	if r < .45:
		return "mojarra"
	if r < .65:
		return "dientudo"
	if r < .85:
		return "bagre"
	return "rama" if r < .93 else "bolsa"


## Lo raro que toca ahora. Si ya salió todo, una rama.
func _raro() -> String:
	var ya := hallados().map(func(h): return h[0])
	for id in RAROS:
		if not id in ya:
			return id
	return "rama"


## Cuántas ocasiones (piques o esperas vacías) faltan para que la línea se enganche en algo.
func _toca_enganche() -> bool:
	if _raro() == "rama":
		return false
	return _ocasiones >= (2 if hallados().is_empty() else 4)


# --- Cada cuadro ---


func _process(dt: float) -> void:
	if not j or j.pausa:
		return
	var n: Vector3 = j.nico.position
	var cerca := ORILLA.grow(30).has_point(Vector2(n.x, n.z))
	var salto := n.distance_to(_ultimo) > 6.0
	_ultimo = n
	_seguir_cana(n, salto)
	_ambiente(dt, n, cerca)
	if not cerca:
		_farol_apagado = false
		return
	_area_agua.set_meta("prompt", _rotulo_agua())
	_area_cana.set_meta("prompt", Copy.t("laguna.cana.colgar") if cana == "mano" else Copy.t("laguna.cana.accion"))
	_area_cana.collision_layer = 0 if cana == "muelle" else 2
	if j.ui.modo != "" or j.lectura != "":
		return
	_llegada(dt, n)
	_orilla_aviso(n)
	_sentarse()
	_pescar(dt)
	_dibujar_linea()


## La caña sigue a quien la lleva. Si Nico se va (o se sube a la bici), vuelve a la casilla.
func _seguir_cana(n: Vector3, salto: bool) -> void:
	if cana == "mano":
		var lejos := not ORILLA.grow(4).has_point(Vector2(n.x, n.z))
		if lejos or j.paseo.bici.montado:
			_colgar(not salto)
			return
		if j.descanso.silla != ASIENTO or fase in ["", "recoge", "muestra"]:
			var sentado: bool = j.descanso.silla == ASIENTO
			var pose := Transform3D(
				Basis.looking_at(Vector3(.06, .22, -1) if sentado else Vector3(.12, .55, -1)),
				Vector3(.22, -.4, -.24) if sentado else Vector3(.3, -.44, -.22)
			)
			if fase == "tiro":
				pose = _pose_tiro()
			if _cana.get_parent() != j.nico.cam:
				_cana.reparent(j.nico.cam, false)
			_cana.transform = pose
	elif cana == "muelle" and j.descanso.silla != ASIENTO:
		# Se levantó con la línea afuera: la recoge antes.
		_soltar_lance()
		cana = "mano"
		_aviso("laguna.levantado", 3.5)


func _colgar(avisar: bool) -> void:
	_soltar_lance()
	cana = "casilla"
	if _cana.get_parent() != raiz:
		_cana.reparent(raiz, false)
	_cana.transform = _cana_pared
	if avisar:
		_aviso("laguna.cana.se_queda", 4.0)


func _cana_en_mano() -> void:
	cana = "mano"
	if _cana.get_parent() != j.nico.cam:
		_cana.reparent(j.nico.cam, false)


func _soltar_lance() -> void:
	_boya.visible = false
	_linea.visible = false
	_presa.visible = false
	fase = ""


## El tiro: la caña va para atrás y sale para adelante.
func _pose_tiro() -> Transform3D:
	var s := clampf(_t / .7, 0.0, 1.0)
	var atras := smoothstep(0.0, .45, s)
	var adelante := smoothstep(.45, .75, s)
	var dir := Vector3(.06, .22, -1).lerp(Vector3(.04, 1.6, -.25), atras).lerp(Vector3(.05, .05, -1), adelante)
	return Transform3D(Basis.looking_at(dir.normalized()), Vector3(.22, -.4, -.24))


func _sentarse() -> void:
	var ahora: bool = j.descanso.silla == ASIENTO
	if ahora and not _sentado:
		if cana != "mano":
			_aviso("laguna.sin_cana", 5.0, true)
	_sentado = ahora


func _llegada(dt: float, n: Vector3) -> void:
	if n.z < 136.0 or not ORILLA.has_point(Vector2(n.x, n.z)):
		return
	if not _datos().get("laguna_vino", false):
		_datos().laguna_vino = true
		_aviso("laguna.llegar", 6.0)
	if cana == "casilla" and carnada == 0:
		_adentro_t += dt
		if _adentro_t > 25.0 and n.distance_to(CASILLA) > 6.0:
			_aviso("laguna.pista_casilla", 5.0, true)


func _orilla_aviso(n: Vector3) -> void:
	if not Caserio.LAGUNA.grow(2).has_point(Vector2(n.x, n.z)) or j.descanso.silla != "":
		return
	var v: Vector3 = j.nico.velocity
	if Vector2(v.x, v.z).length() < .5:
		return
	var q := Vector2(n.x, n.z)
	for i in LADOS:
		var a: Vector2 = contorno[i]
		var b: Vector2 = contorno[(i + 1) % LADOS]
		var p := Geometry2D.get_closest_point_to_segment(q, a, b)
		if p.distance_to(q) < .85 and (p - q).dot(Vector2(v.x, v.z)) > 0.0:
			af._aviso("laguna_orilla", 25.0, 3.0)
			return


func _pescar(dt: float) -> void:
	if fase == "":
		return
	_t += dt
	match fase:
		"tiro":
			var vuelo := clampf((_t - .55) / (TIRO - .55), 0.0, 1.0)
			if _t >= .55:
				var punta: Vector3 = _punta()
				_boya.visible = true
				_boya.global_position = punta.lerp(_objetivo, vuelo) + Vector3.UP * sin(vuelo * PI) * 2.2
			if _t >= TIRO:
				_boya.global_position = _objetivo
				_onda_en(_objetivo)
				j.sonido.play_fx("paso_charco0", _objetivo)
				cana = "muelle"
				if _cana.get_parent() != raiz:
					_cana.reparent(raiz, false)
				_cana.transform = _cana_horquilla
				_nueva_espera()
				_aviso("laguna.esperar", 5.0, true)
		"espera":
			_espera -= dt
			_tironcito -= dt
			var hundir := 0.0
			if encarnado and _tironcito < .25 and _tironcito > 0.0:
				hundir = .025
			elif _tironcito <= 0.0:
				_tironcito = azar.randf_range(3.0, 7.0) if azar.randf() < .5 else 99.0
			_flotar(hundir)
			if _espera <= 0.0:
				if _toca_enganche():
					_enganchar()
				elif encarnado:
					fase = "pique"
					_t = 0.0
					_ocasiones += 1
					j.sonido.play_fx("paso_charco2", _boya.global_position)
				else:
					_ocasiones += 1
					_nueva_espera()
		"pique":
			# Tres toques y se hunde: VENTANA segundos para recoger.
			var toques := .6
			var hundir := .03 * absf(sin(_t * 15.0)) if _t < toques else .13
			_flotar(hundir)
			if _t > toques + VENTANA:
				_onda_en(_boya.global_position)
				if azar.randf() < .5:
					encarnado = false
					_aviso("laguna.comida", 4.0)
				_nueva_espera()
		"enganche":
			_flotar(.11)
		"recoge":
			var s := clampf(_t / RECOGE, 0.0, 1.0)
			var llega := _presa.global_position if presa in _presas else _punta()
			_boya.global_position = _objetivo.lerp(llega, s * s) + Vector3.UP * (sin(s * PI) * .4 + s * .2)
			if _t >= RECOGE:
				_boya.visible = false
				if presa in _presas:
					fase = "muestra"
					_t = 0.0
					_mostrar(presa)
					j.sonido.play_fx("paso_charco0", _presa.global_position)
				else:
					_terminar()
		"muestra":
			_presa.rotation.z = sin(_t * 6.0) * .35 * exp(-_t * .8)
			_presa.rotation.y = _t * .9
			if _t >= MUESTRA:
				_terminar()


func _nueva_espera() -> void:
	fase = "espera"
	_t = 0.0
	var noche := _noche() > .5
	_espera = azar.randf_range(12.0, 26.0) if noche else azar.randf_range(9.0, 22.0)
	_tironcito = azar.randf_range(2.0, 5.0)


func _enganchar() -> void:
	fase = "enganche"
	_t = 0.0
	j.sonido.play_fx("paso_charco2", _boya.global_position)
	_aviso("laguna.enganche", 4.0)
	_registrar("enganche")
	if _noche() > .5:
		# El campo se calla y el farol de enfrente se apaga.
		_farol_apagado = true
		j.sonido.campo.silencio(12.0, "")


func _flotar(hundir: float) -> void:
	var y := NIVEL + .005 + sin(_t * 2.1) * .006 - hundir
	_boya.global_position = Vector3(_objetivo.x, y, _objetivo.z)


func _onda_en(p: Vector3) -> void:
	_onda.global_position = Vector3(p.x, NIVEL + .006, p.z)
	_onda_t = 0.0


func _punta() -> Vector3:
	return _cana.global_transform * Vector3(0, 0, -2.3)


func _mostrar(id: String) -> void:
	_presa.visible = true
	_presa.rotation = Vector3.ZERO
	for k in _presas:
		_presas[k].visible = k == id


## Cierra el lance: lo que salió se devuelve, se anota o se guarda. Nico sigue sentado con la caña.
func _terminar() -> void:
	fase = ""
	_presa.visible = false
	_linea.visible = false
	_boya.visible = false
	match presa:
		"temprano":
			_aviso("laguna.temprano", 3.0)
		"comida":
			_aviso("laguna.comida_vacio", 3.5)
		"llave":
			var lista: Array = hallados().duplicate()
			lista.append([presa, j.hud.reloj.text])
			_datos().laguna_hallazgos = lista
			j.sonido.play_fx("papel", j.nico.cam.global_position)
			j.ver("laguna_" + presa, TEXTOS["laguna.hallazgo.%s.titulo" % presa], TEXTOS["laguna.hallazgo." + presa])
			_registrar("hallazgo " + presa)
			if j.desvio and j.desvio.activo:
				j.desvio.guardar()
		_:
			_aviso("laguna.pez." + presa, 4.0)
	presa = ""


func _dibujar_linea() -> void:
	var ver := fase in ["tiro", "espera", "pique", "enganche", "recoge", "muestra"] and (fase != "tiro" or _t >= .55)
	_linea.visible = ver
	if not ver:
		return
	var a := _punta()
	var b := (
		_presa.global_position + Vector3.UP * .045 if fase == "muestra" else _boya.global_position + Vector3.UP * .1
	)
	var largo := a.distance_to(b)
	if largo < .01:
		_linea.visible = false
		return
	_linea.global_transform = Transform3D(
		Basis.looking_at((b - a) / largo).scaled(Vector3(.004, .004, largo)), (a + b) * .5
	)


# --- Noche y sonido ---


func _ambiente(dt: float, n: Vector3, cerca: bool) -> void:
	var noche := _noche()
	var activo: bool = j.cercania.activo("laguna")
	if activo:
		_agua_mat.set_shader_parameter("color", AGUA_DIA.lerp(AGUA_NOCHE, noche))
		_agua_mat.set_shader_parameter("quieta", noche)
		_agua_mat.set_shader_parameter("cielo", CIELO_DIA.lerp(CIELO_NOCHE, noche))
		_niebla_mat.albedo_color.a = .13 * noche
		for k in _niebla.size():
			var m := _niebla[k]
			m.visible = noche > .3
			m.position.x = CENTRO.x - 9 + k * 6 + sin(Time.get_ticks_msec() * .00005 + k * 1.7) * 3.0
		_quimica.visible = noche > .5
		_farol.material_override = _farol_on if noche > .5 and not _farol_apagado else _farol_off
		_onda_t += dt
		_onda.visible = _onda_t < 1.6
		if _onda.visible:
			var r := .12 + _onda_t * .6
			_onda.scale = Vector3(r, .01, r)
	# El farol de enfrente se apaga si uno se acerca o se lo queda mirando. A la noche siguiente vuelve.
	if noche < .3:
		_farol_apagado = false
	if noche > .5 and not _farol_apagado and cerca:
		var hacia: Vector3 = _farol.global_position - j.nico.cam.global_position
		var mira: float = -j.nico.cam.global_basis.z.dot(hacia.normalized())
		_farol_mirado = _farol_mirado + dt if mira > .995 and hacia.length() < 70.0 else 0.0
		if hacia.length() < 26.0 or _farol_mirado > 1.4:
			_farol_apagado = true
	# Algo grande que salta en el medio del agua (una carpa).
	if cerca and activo:
		_chapoteo -= dt
		if _chapoteo <= 0.0:
			_chapoteo = azar.randf_range(30.0, 70.0) if noche > .5 else azar.randf_range(60.0, 120.0)
			var a := azar.randf() * TAU
			var p := CENTRO + Vector2(cos(a) * RADIOS.x, sin(a) * RADIOS.y) * azar.randf_range(.3, .7)
			var donde := Vector3(p.x, NIVEL, p.y)
			if donde.distance_to(n) > 8.0:
				j.sonido.play_fx("paso_charco1", donde)
				if fase == "":
					_onda_en(donde)


func _registrar(que: String) -> void:
	if j.dev:
		j.dev.anotar("laguna  /  " + que)
