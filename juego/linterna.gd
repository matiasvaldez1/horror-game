extends Node3D
## La linterna grande de «Ahora no»: la que Sergio presta el miércoles y la que cuelga Julián el sábado
## (docs/diseno/CINCO-DIAS-TECNICO.md §3.6).
## La de Nico es un objeto más (se agarra, se deja, se revolea) con un foco de 14 m y 20° que NUNCA proyecta
## sombra. Se prende y se apaga con la tecla de tomar con la linterna en la mano (manos.gd). Gasta pilas.
## La de Julián es un foco de 11 m y 16° con un cono a la vista (una malla aditiva, sin luz ni sombra): lo
## arma `colgar()` (con el vidrio que brilla) y lo mueve la persecución. La sombra de ese foco la decide quien lo mueve (afuera sí,
## adentro del salón no: docs/auditorias/4.0/BASE.md).
## Los dos focos están en el árbol, ocultos, desde la carga: prender es mostrar, nada se crea en pleno juego.
## `alumbra()` es la regla que el jugador aprende: si el haz te toca y no hay nada sólido en el medio, te ve.
const Copy = preload("res://copy.gd")
const ALCANCE := 14.0
const GRADOS := 20.0
const ENERGIA := 3.4
const ALCANCE_JULIAN := 11.0
const GRADOS_JULIAN := 16.0
const ENERGIA_JULIAN := 4.2
## Capa de las tapas de vista (las coberturas del fondo): sólo la consultan el haz y la persecución.
const CAPA_TAPA := 64
## Segundos de luz de un juego de pilas. El miércoles se gastan en el monte.
const DURA := 900.0
## Con menos de esto la luz amarillea y titila sola cada tanto.
const POCAS := .12
## Donde queda cuando Nico la tiene y no la lleva: sobre el mostrador, entre la caja y la radio.
const CASA := Vector3(-1.5, 1.014, 2.64)
## En la mano va derecha y adelante: el cabo en el puño y el vidrio hacia donde se mira, apenas hacia abajo.
const EN_MANO := .44
const CUERPO := "#2b2e33"
const CABEZA := "#3a3e45"
const VIDRIO := "#fff1c9"
static var _vidrios := {}
var j
## El objeto (RigidBody3D de objetos.gd) y su foco.
var cuerpo: RigidBody3D
var luz: SpotLight3D
var _lente: MeshInstance3D
var _lente_mat: StandardMaterial3D
## "" (no la tiene) | "tiene" | "perdida" (se la sacaron el sábado: rueda y no prende más).
var estado := ""
var _prendida := false
var _pilas := 1.0
var _falla := 0.0
var _titila := 0.0
var _en_mano := false
var _pose := Basis()


func montar(juego):
	j = juego
	name = "Linterna"
	cuerpo = j.objetos.nuevo(
		"linterna",
		Copy.t("linterna.nombre"),
		CASA,
		"simple",
		Vector3(.021, .2, .021),
		CUERPO,
		.42,
		"plastico",
		false,
		true
	)
	cuerpo.set_meta("linterna", true)
	# Se toma siempre igual: el eje del tubo (Y del objeto) mira hacia adelante y un poco abajo.
	var adelante := Vector3(0, -.07, -1).normalized()
	var costado := Vector3(1, 0, 0)
	_pose = Basis(costado, adelante, costado.cross(adelante))
	cuerpo.set_meta("pose", _pose)
	j.g.cyl(cuerpo, Vector3(0, .095, 0), .031, .05, CABEZA, 10)
	_lente_mat = StandardMaterial3D.new()
	_lente_mat.albedo_color = Color(VIDRIO).darkened(.55)
	_lente_mat.emission_enabled = true
	_lente_mat.emission = Color(VIDRIO)
	_lente_mat.emission_energy_multiplier = 0.0
	_lente = MeshInstance3D.new()
	var disco := CylinderMesh.new()
	disco.top_radius = .027
	disco.bottom_radius = .027
	disco.height = .004
	disco.radial_segments = 10
	disco.rings = 0
	_lente.mesh = disco
	_lente.material_override = _lente_mat
	_lente.position = Vector3(0, .122, 0)
	_lente.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cuerpo.add_child(_lente)
	luz = SpotLight3D.new()
	luz.name = "foco_linterna"
	luz.spot_range = ALCANCE
	luz.spot_angle = GRADOS
	luz.spot_attenuation = .7
	luz.spot_angle_attenuation = .8
	luz.light_energy = ENERGIA
	luz.light_color = Color("#f6efd9")
	luz.light_specular = .2
	# La de Nico no proyecta nunca: turno.aplicar_calidad respeta la meta.
	luz.shadow_enabled = false
	luz.set_meta("sombra", false)
	# El foco mira por su -Z: se lo acuesta sobre el eje del tubo.
	luz.rotation.x = PI / 2
	luz.position = Vector3(0, .125, 0)
	luz.visible = false
	cuerpo.add_child(luz)
	for n in cuerpo.find_children("*", "MeshInstance3D", true, false):
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_guardar_en_ningun_lado()


# --- Lo que llaman los días ---------------------------------------------------


## Nico la recibe (el miércoles, de Sergio): aparece en su mano si la tiene libre; si no, en el mostrador.
func dar():
	if estado == "tiene":
		return
	estado = "tiene"
	_anotar()
	_mostrar()
	if j.objetos.mano == null and j.ui.modo == "" and j.lectura == "":
		cuerpo.global_position = j.nico.cam.global_position - j.nico.cam.global_basis.z * .5 + Vector3.DOWN * .25
		j.objetos.agarrar(cuerpo)
	else:
		_a_casa()


func prender(valor: bool):
	if valor == _prendida:
		return
	if valor and (estado != "tiene" or _pilas <= 0.0):
		_clic("linterna_falla" if estado == "tiene" else "")
		return
	_prendida = valor
	_falla = 0.0
	_clic("linterna_clic")
	_pintar()
	_anotar()


func prendida() -> bool:
	return _prendida


## De 0 a 1.
func pilas() -> float:
	return _pilas


## Pilas nuevas (las de la góndola, el jueves).
func cargar():
	_pilas = 1.0
	_anotar()
	_pintar()


## Titila y se queda sin luz esos segundos; después vuelve sola si seguía prendida.
func fallar(segundos: float):
	if not _prendida or segundos <= 0.0:
		return
	_falla = maxf(_falla, segundos)
	_titila = 0.0
	_clic("linterna_falla")
	_pintar()


## Se la sacan en el primer agarre del sábado: se le va de la mano, rueda y se apaga. No prende más.
func perder():
	if estado != "tiene":
		return
	var tenia: bool = j.objetos.mano == cuerpo
	estado = "perdida"
	_prendida = false
	_falla = 0.0
	if tenia:
		# Sin la meta se suelta como cualquier cosa: no la acomoda ni la devuelve a su lugar como a una escoba.
		cuerpo.remove_meta("pose")
		j.objetos.soltar(false)
		cuerpo.collision_mask = 1 | j.objetos.CAPA
	if cuerpo.visible and cuerpo.is_inside_tree():
		var hacia: Vector3 = -j.nico.global_basis.z
		cuerpo.freeze = false
		cuerpo.sleeping = false
		cuerpo.linear_velocity = hacia * 1.6 + j.nico.global_basis.x * .7 + Vector3.UP * .4
		cuerpo.angular_velocity = Vector3(5.0, 0, 9.0)
		j.sonido.play_fx("linterna_rueda", cuerpo.global_position)
	# Queda tirada: no se vuelve a levantar.
	cuerpo.collision_layer = 0
	_pintar()
	_anotar()


## Cualquier luz encendida por Nico: la linterna en su mano (o tirada a su lado), la del Nokio o su
## pantalla abierta. Es lo que lo delata de lejos.
func luz_propia() -> bool:
	if alumbrando() and (j.objetos.mano == cuerpo or cuerpo.global_position.distance_to(j.nico.global_position) < 2.0):
		return true
	return j.celular != null and (j.celular.foco_prendido() or j.lectura == "sms")


## La linterna está dando luz en este momento.
func alumbrando() -> bool:
	return luz.visible


## El haz con que alumbra Nico: [origen, dirección, alcance, medio ángulo en grados]. Vacío si no tiene luz.
func haz() -> Array:
	if alumbrando():
		return [luz.global_position, -luz.global_basis.z, luz.spot_range, luz.spot_angle]
	if j.celular != null and j.celular.foco_prendido():
		return [j.nico.cam.global_position, -j.nico.cam.global_basis.z, 8.0, 22.0]
	return []


## Deja la linterna como dicen los datos de la partida, y de nada más: el cierre de día, la retoma y el
## salto del panel.
func reponer(datos: Dictionary):
	if j.objetos.mano == cuerpo:
		j.objetos.soltar(false)
	estado = str(datos.get("linterna", ""))
	_pilas = clampf(float(datos.get("linterna_pilas", 1.0)), 0.0, 1.0)
	_prendida = false
	_falla = 0.0
	_en_mano = false
	if estado == "tiene":
		_mostrar()
		_a_casa()
	else:
		# Sin linterna, o perdida: quedó tirada donde se la sacaron y al retomar no está a la vista.
		_guardar_en_ningun_lado()
	_pintar()


# --- En la mano (manos.gd) ----------------------------------------------------


## El texto de la tecla de tomar con la linterna en la mano. Vacío si lo que se lleva no es la linterna.
func uso(b) -> String:
	if b != cuerpo or estado != "tiene":
		return ""
	return Copy.t("linterna.apagar") if _prendida else Copy.t("linterna.prender")


## La tecla de tomar con la linterna en la mano: prende o apaga. Verdadero si era la linterna.
func usar(b) -> bool:
	if b != cuerpo:
		return false
	if not _prendida and estado == "tiene" and _pilas <= 0.0:
		_clic("linterna_falla")
		j.hud.aviso(Copy.t("linterna.sin_pilas"), 3.0)
		return true
	prender(not _prendida)
	return true


# --- Cuadro a cuadro ----------------------------------------------------------


## Sólo hace algo con la linterna prendida: gasta pilas y titila. Apagada, no procesa.
func avanzar(dt: float):
	var en_mano: bool = j.objetos.mano == cuerpo
	if en_mano != _en_mano:
		_en_mano = en_mano
		if en_mano:
			# Las herramientas largas se llevan lejos; ésta va cerca, como se lleva una linterna.
			j.objetos.distancia = EN_MANO
	if not _prendida:
		return
	_pilas = maxf(0.0, _pilas - dt / DURA)
	if _pilas <= 0.0:
		_prendida = false
		_clic("linterna_falla")
		_anotar()
		_pintar()
		return
	if _falla > 0.0:
		_falla -= dt
		_titila += dt
		# Tres parpadeos y a oscuras hasta que pase.
		var ve: bool = _titila < .45 and int(_titila * 13.0) % 2 == 0
		if luz.visible != ve:
			luz.visible = ve
			_lente_mat.emission_energy_multiplier = 2.4 if ve else 0.0
		if _falla <= 0.0:
			_pintar()
	elif _pilas < POCAS and not luz.visible:
		_pintar()


## El prompt de [E] de una zona suya. No tiene zonas: es un objeto.
func texto(_id: String) -> String:
	return ""


func accion(_id: String) -> bool:
	return false


# --- La de Julián y la regla del haz -------------------------------------------

## El haz de la linterna de Julián en el aire: sólo la cara de atrás del cono (de canto atraviesa poco
## aire), más fuerte en la boca y perdiéndose hasta nada en la punta, y sin pared cuando la cámara está
## adentro o pegada. Así se lee como luz y no como un tubo: ni borde duro ni boca abierta.
const HAZ := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_front, shadows_disabled, fog_disabled;
uniform vec4 color : source_color = vec4(1.0, 0.93, 0.7, 1.0);
uniform float fuerza = 0.5;
void fragment() {
	float largo = clamp(UV.y * 2.0, 0.0, 1.0);
	float caida = pow(1.0 - largo, 1.3);
	float espesor = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 1.4);
	float cerca = smoothstep(0.6, 2.6, length(VERTEX));
	ALBEDO = color.rgb * fuerza * caida * espesor * cerca;
}"""


## Arma la linterna de otro (Julián) colgada de `mano`: el foco y su cono a la vista, ocultos. El cono es
## una malla aditiva sin luz ni sombra (una llamada). La sombra del foco queda apagada: la prende quien lo
## mueve donde corresponde, con la meta `sombra` para que la calidad Baja la apague.
static func colgar(mano: Node3D, alcance := ALCANCE_JULIAN, grados := GRADOS_JULIAN) -> SpotLight3D:
	var foco := SpotLight3D.new()
	foco.name = "foco_ajeno"
	foco.spot_range = alcance
	foco.spot_angle = grados
	foco.spot_attenuation = .8
	foco.light_energy = ENERGIA_JULIAN
	foco.light_color = Color("#fff0c8")
	foco.light_specular = .2
	foco.shadow_enabled = false
	foco.set_meta("sombra", false)
	foco.visible = false
	mano.add_child(foco)
	var malla := CylinderMesh.new()
	malla.top_radius = .03
	malla.bottom_radius = tan(deg_to_rad(grados)) * alcance
	malla.height = alcance
	malla.radial_segments = 20
	malla.rings = 1
	malla.cap_top = false
	malla.cap_bottom = false
	var sombreador := Shader.new()
	sombreador.code = HAZ
	var mat := ShaderMaterial.new()
	mat.shader = sombreador
	var cono := MeshInstance3D.new()
	cono.name = "cono"
	cono.mesh = malla
	cono.material_override = mat
	cono.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cono.rotation.x = PI / 2
	cono.position.z = -alcance * .5
	foco.add_child(cono)
	# El vidrio y su resplandor: se ve dónde está la linterna aunque el haz mire a otro lado. Dos mallas
	# sin luz (una llamada cada una); el resplandor suma, como el cono. El resplandor mira a la cámara y lleva
	# una textura blanca: en una bola no cambia nada y comparte sombreador con los halos de los faroles del
	# pueblo (afueras.gd).
	for parte in [["lente", .05, Color(VIDRIO), false], ["halo", .19, Color(1.0, .93, .7, .2), true]]:
		var brillo := StandardMaterial3D.new()
		brillo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		brillo.albedo_color = parte[2]
		brillo.disable_fog = true
		if parte[3]:
			brillo.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			brillo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			brillo.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
			brillo.albedo_texture = _blanca()
		var bola := SphereMesh.new()
		bola.radius = parte[1]
		bola.height = parte[1] * 2.0
		bola.radial_segments = 10
		bola.rings = 5
		var m := MeshInstance3D.new()
		m.name = parte[0]
		m.mesh = bola
		m.material_override = brillo
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		foco.add_child(m)
	return foco


## Una textura blanca y opaca de 4 × 4 con mipmaps: multiplicar por ella no cambia el color.
static func _blanca() -> ImageTexture:
	var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## La sombra de un foco colgado: `valor` la pide (afuera, el depósito) y la calidad decide si se dibuja.
## Cambia la meta que lee turno.aplicar_calidad, así una calidad elegida después la sigue respetando.
static func sombrear(foco: SpotLight3D, valor: bool, permitida := true):
	foco.set_meta("sombra", valor)
	foco.shadow_enabled = valor and permitida


## Dentro del cono de `foco` y sin nada sólido en el medio (el escenario y las tapas de vista; los vidrios
## no tapan). Con el foco apagado no alumbra nada.
static func alumbra(foco: SpotLight3D, punto: Vector3, mascara := 1 | CAPA_TAPA) -> bool:
	if foco == null or not foco.is_inside_tree() or not foco.is_visible_in_tree():
		return false
	return en_haz(foco.global_position, -foco.global_basis.z, foco.spot_range, foco.spot_angle, punto, foco, mascara)


## Lo mismo con el haz dado a mano: origen, dirección, alcance y medio ángulo en grados. `mundo` es
## cualquier nodo del árbol (de ahí sale el espacio físico).
static func en_haz(
	origen: Vector3,
	hacia: Vector3,
	alcance: float,
	grados: float,
	punto: Vector3,
	mundo: Node3D,
	mascara := 1 | CAPA_TAPA
) -> bool:
	var v := punto - origen
	var largo := v.length()
	if largo > alcance or largo < .05:
		return false
	if hacia.angle_to(v) > deg_to_rad(grados):
		return false
	return libre(mundo, origen, punto, mascara)


## Nada sólido entre dos puntos: el escenario (capa 1) y las tapas de vista (capa 64). Los vidrios no tapan.
static func libre(mundo: Node3D, desde: Vector3, hasta: Vector3, mascara := 1 | CAPA_TAPA) -> bool:
	var espacio: PhysicsDirectSpaceState3D = mundo.get_world_3d().direct_space_state
	var excluir: Array[RID] = []
	for i in 5:
		var r := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(desde, hasta, mascara, excluir))
		if r.is_empty():
			return true
		if not _es_vidrio(r.collider):
			return false
		excluir.append(r.rid)
	return false


## Un cuerpo de vidrio: lo dice su meta o la malla transparente que tiene al lado (como personas.gd).
static func _es_vidrio(c: Object) -> bool:
	if not c is Node3D:
		return false
	var clave := c.get_instance_id()
	if _vidrios.has(clave):
		return _vidrios[clave]
	var vidrio := false
	if c.has_meta("vidrio"):
		vidrio = c.get_meta("vidrio")
	elif c.get_parent():
		for n in c.get_parent().get_children():
			if n is MeshInstance3D and n.global_position.distance_to(c.global_position) < .01:
				var m = n.material_override
				if m is BaseMaterial3D and m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
					vidrio = true
	_vidrios[clave] = vidrio
	return vidrio


# --- Adentro ------------------------------------------------------------------


func _anotar():
	if not j.desvio or not j.desvio.activo:
		return
	var d: Dictionary = j.desvio.datos
	d.linterna = estado
	d.linterna_pilas = snappedf(_pilas, .001)


## El foco y el vidrio como corresponde a prendida, a las pilas y a la falla.
func _pintar():
	var ve: bool = _prendida and estado == "tiene" and _pilas > 0.0 and _falla <= 0.0
	luz.visible = ve
	var poca := 1.0 - smoothstep(0.0, POCAS, _pilas)
	luz.light_energy = lerpf(ENERGIA, ENERGIA * .45, poca)
	luz.light_color = Color("#f6efd9").lerp(Color("#f0c27a"), poca)
	_lente_mat.emission_energy_multiplier = 2.4 if ve else 0.0


func _clic(id: String):
	if id == "" or not cuerpo.is_inside_tree():
		return
	j.sonido.play_fx(id, cuerpo.global_position if cuerpo.visible else j.nico.global_position)


func _mostrar():
	cuerpo.set_meta("pose", _pose)
	cuerpo.show()
	cuerpo.freeze = false
	cuerpo.collision_layer = j.objetos.CAPA
	cuerpo.collision_mask = 1 | j.objetos.CAPA


## Antes de que se la den (o después de perderla y retomar): fuera del mundo, sin cuerpo y sin luz.
func _guardar_en_ningun_lado():
	cuerpo.hide()
	cuerpo.freeze = true
	cuerpo.collision_layer = 0
	cuerpo.linear_velocity = Vector3.ZERO
	cuerpo.angular_velocity = Vector3.ZERO
	_prendida = false
	luz.visible = false
	_lente_mat.emission_energy_multiplier = 0.0


## Parada sobre el mostrador: se apoya en lo que haya debajo de CASA.
func _a_casa():
	var alto := CASA.y
	if cuerpo.is_inside_tree():
		var espacio: PhysicsDirectSpaceState3D = cuerpo.get_world_3d().direct_space_state
		var r := espacio.intersect_ray(
			PhysicsRayQueryParameters3D.create(CASA + Vector3.UP * 1.2, CASA + Vector3.DOWN * .3, 1)
		)
		if not r.is_empty():
			alto = r.position.y
	cuerpo.linear_velocity = Vector3.ZERO
	cuerpo.angular_velocity = Vector3.ZERO
	cuerpo.global_transform = Transform3D(Basis(), Vector3(CASA.x, alto + .105, CASA.z))
	cuerpo.sleeping = false
	# Si objetos.gd la devuelve a su lugar (soltada donde la mira no llega), vuelve acá.
	j.objetos._inicio[cuerpo] = cuerpo.transform
