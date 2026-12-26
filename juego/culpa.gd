extends Node3D
## Las apariciones de culpa: Camila como la percibe Nico. No es un fantasma: es lo que él no puede dejar
## de ver. Por eso no toca el mundo (sin cuerpo, sin zonas de uso, sin luces, sin puertas) y sólo la
## dibujan las cámaras de Nico (turno.camaras_de_nico()): vive en una capa de dibujo propia que las
## cámaras ajenas (el monitor, el espejo de los charcos, los planos fijos) no tienen.
##
## No decide cuándo: cada evento lo dispara el día en su paso.
##   puede(punto)                              nadie más la vería ahí (de martes a viernes)
##   aparecer(id, punto, mirando, variante)    true si apareció. El sábado no consulta puede().
##   desaparecer(id := "")                     se va en cuanto Nico no la tenga en cuadro
##   activa()                                  el evento en curso, "" si no hay
##   decir(clave)                              sólo las dos frases de FRASES
##   pisadas(camino), secar()                  mojadas, en la capa de culpa; no son suciedad
##   señal se_fue(id, motivo)                  "cuadro" | "cerca" | "testigo" | "repuesto"
## Lo que el guion pone cerca de ella con dueño mundano (el tubo que parpadea el viernes) lo hace el día.
const Copy = preload("res://copy.gd")
const Tramos = preload("res://tramos.gd")
## Capa de dibujo propia (se usan la 1, la 11, de la 13 a la 17 para las caras, la 18, la 19 y la 20).
const CAPA := 9
## Camila usa ese id: no entra ningún id nuevo con relleno de cara.
const ACTOR := "mariana"
## [tramo, intensidad 1-3]. Todos de guion.
const EVENTOS := {
	"clienta_bano": ["mie_noche", 3],
	"entre_arboles": ["mie_perro", 3],
	"surtidor_empapada": ["vie_fotos", 3],
	"claro_espaldas": ["sab_sendero", 2],
	"pasarela_espaldas": ["sab_tajamar", 2],
	"claro_ultima": ["sab_final", 2],
}
## Cómo se va cada una sin que nadie la saque. «cuadro»: cuando Nico deja de tenerla en cuadro después
## de haberla visto. «cerca»: si se le acerca a menos de CERCA. «testigo»: si aparece alguien que la
## podría ver. La clienta habla por la ventanilla, a dos pasos: no se va por cercanía. El viernes no se va
## al mirarla ni al dejar de mirarla: se queda mientras Nico se quede lejos. El sábado está con Julián a
## metros y se queda hasta que el día la saca.
const SE_VA := {
	"clienta_bano": ["cuadro", "testigo"],
	"entre_arboles": ["cuadro", "cerca", "testigo"],
	"surtidor_empapada": ["cerca", "testigo"],
	"claro_espaldas": [],
	"pasarela_espaldas": [],
	"claro_ultima": [],
}
## Lo único que dice en toda la campaña. Son frases que Nico ya le leyó o le oyó.
const FRASES := ["miercoles.clienta_pide", "viernes.camila_puerta"]
## No cuentan como testigos: ella misma, Julián (no la ve) y el Nico de la portada. El perro no es de la
## gente: no la mira nunca.
const NO_TESTIGOS := ["mariana", "hombre", "nico"]
## Un testigo cuenta a menos de TESTIGO_CERCA siempre, y hasta TESTIGO_LEJOS si tiene línea de vista.
const TESTIGO_CERCA := 20.0
const TESTIGO_LEJOS := 30.0
const CERCA := 6.0
## La estación: el shop y el playón. Con Sergio en la caja o una visita en curso, ahí no aparece. En el
## monte sí: el miércoles Sergio se queda en la caja mientras Nico está en el claro, a cincuenta metros.
const ESTACION := Vector3(2.0, 0, -4.0)
const ESTACION_RADIO := 42.0
## Cada cuánto se vuelve a preguntar por testigos mientras está (son rayos: no en cada cuadro).
const RONDA := .5
## Pisadas mojadas: cuántas hay armadas, cada cuánto va una, y cuánto duran sin que Nico las mire.
const PISADAS := 28
const ZANCADA := .62
const PISADAS_SIN_MIRAR := 2.0
const PISADAS_TOPE := 90.0
const PISADAS_TESTIGO := 12.0
signal se_fue(id: String, motivo: String)
var j
var _activa := ""
## Nico ya la tuvo en cuadro.
var _vista := false
## Le pidieron que se fuera y Nico la está mirando: se va cuando salga de cuadro.
var _pedido := false
var _ronda := 0.0
var _charco: MeshInstance3D
var _huellas: MultiMeshInstance3D
var _huellas_t := 0.0
var _huellas_sin_mirar := 0.0
var _huellas_vistas := false
var _huellas_puntos: Array[Vector3] = []
var _silabas := 0
var _silaba_t := 0.0


func montar(juego):
	j = juego
	var bit := 1 << (CAPA - 1)
	# El charco a los pies de la empapada: un disco oscuro que brilla. No es agua del mundo.
	var agua := StandardMaterial3D.new()
	agua.albedo_color = Color(.035, .04, .05, .78)
	agua.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	agua.roughness = .08
	agua.metallic_specular = .9
	var disco := CylinderMesh.new()
	disco.top_radius = .46
	disco.bottom_radius = .5
	disco.height = .004
	disco.radial_segments = 14
	disco.rings = 1
	_charco = MeshInstance3D.new()
	_charco.name = "Charco"
	_charco.mesh = disco
	_charco.material_override = agua
	_charco.scale = Vector3(1.0, 1.0, .78)
	_charco.layers = bit
	_charco.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_charco.hide()
	add_child(_charco)
	# Las pisadas: una sola malla repetida (una llamada de dibujo), oculta hasta que el día las pide.
	var suela: ArrayMesh = j.g.suela(Vector2(.095, .25))
	# Sobre la vereda clara el agua oscurece, no tapa.
	var mojado: StandardMaterial3D = agua.duplicate()
	mojado.albedo_color.a = .42
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = suela
	mm.instance_count = PISADAS
	mm.visible_instance_count = 0
	_huellas = MultiMeshInstance3D.new()
	_huellas.name = "Pisadas"
	_huellas.multimesh = mm
	_huellas.material_override = mojado
	_huellas.layers = bit
	_huellas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_huellas.hide()
	add_child(_huellas)
	j.g.precalentar(mojado, suela)


## Deja su parte del mundo como dicen los datos de la partida, y de nada más: lo usan el cierre de día,
## la retoma y el salto del panel. Una aparición no se guarda: al retomar no hay nadie.
func reponer(_datos: Dictionary):
	_enmascarar()
	_retirar("repuesto")
	secar()
	_silabas = 0


## El bit de la capa de culpa, sólo en las cámaras de Nico. Las cámaras se crean en momentos distintos
## (las luces, los planos fijos): se repasa al reponer y antes de cada aparición, no en cada cuadro.
func _enmascarar():
	for cam: Camera3D in j.camaras_ajenas():
		cam.set_cull_mask_value(CAPA, false)
	for cam: Camera3D in j.camaras_de_nico():
		cam.set_cull_mask_value(CAPA, true)


func _actor():
	return j.gente._actores.get(ACTOR)


## Nadie más la vería en ese punto: ni un testigo cerca o con línea de vista, ni (en la estación) una
## visita en el playón o Sergio en la caja. Un diálogo con ella misma no la bloquea.
func puede(punto: Vector3) -> bool:
	var puesta = j.desvio.get("elenco") if j.desvio else null
	if puesta and Vector2(punto.x - ESTACION.x, punto.z - ESTACION.z).length() < ESTACION_RADIO:
		if puesta.auto_actual != null or puesta.interlocutor() != "":
			return false
	return _testigo(punto, TESTIGO_CERCA, TESTIGO_LEJOS) == ""


## El primero de la gente que la podría ver: a menos de «cerca» siempre, y hasta «lejos» con línea de vista.
func _testigo(punto: Vector3, cerca: float, lejos: float) -> String:
	var gente = j.gente
	var cabeza := punto + Vector3.UP * 1.45
	for id in gente._actores:
		if id in NO_TESTIGOS:
			continue
		var a = gente._actores[id]
		if not a.raiz.is_visible_in_tree():
			continue
		var ojos: Vector3 = a.ojos.global_position
		var metros := ojos.distance_to(cabeza)
		if metros < cerca or (metros < lejos and gente.ve(ojos, cabeza)):
			return id
	return ""


## Camila en «punto», de cara a «mirando» (lo que mira: la tierra, el papel; nunca a Nico). False si el
## evento no existe, si no está el actor o si, de martes a viernes, alguien más la vería.
func aparecer(id: String, punto: Vector3, mirando: Vector3, variante := "seca") -> bool:
	if not EVENTOS.has(id) or _actor() == null:
		return false
	var sabado: bool = Tramos.dia(EVENTOS[id][0]) == Tramos.DIAS.size() - 1
	if not sabado and not puede(punto):
		return false
	if _activa != "":
		_retirar("repuesto")
	_enmascarar()
	var gente = j.gente
	# Primero la capa y después mostrarla: ni un cuadro en la capa que ve todo el mundo.
	gente.solo_capa(ACTOR, CAPA)
	gente.variante(ACTOR, variante)
	gente.ubicar(ACTOR, punto, atan2(mirando.x - punto.x, mirando.z - punto.z))
	gente.reposo(ACTOR, "nada")
	gente.mirar(ACTOR, mirando)
	_charco.visible = variante == "empapada"
	_charco.global_position = punto + Vector3.UP * .012
	_activa = id
	_vista = false
	_pedido = false
	_ronda = RONDA
	# Sin golpe de música: lo que hay es silencio.
	if j.get("musica"):
		j.musica.vedar(true)
	if j.sonido and j.sonido.get("campo"):
		j.sonido.campo.silencio(6.0, "")
	if j.sustos and j.desvio and j.desvio.activo:
		j.sustos.anotar(id, "culpa")
	return true


## Se va. Nunca a la vista: si Nico la tiene en cuadro, espera a que deje de mirarla. Sin id, la que esté.
func desaparecer(id := ""):
	if _activa == "" or (id != "" and id != _activa):
		return
	if _en_cuadro():
		_pedido = true
	else:
		_retirar("cuadro")


func activa() -> String:
	return _activa


## Nico la tuvo en cuadro al menos una vez desde que apareció.
func vista() -> bool:
	return _vista


func _en_cuadro() -> bool:
	var a = _actor()
	return a != null and j.inquietud.a_la_vista(a.raiz.global_position + Vector3.UP * 1.4, 90.0, .6)


func _retirar(motivo: String):
	var id := _activa
	_activa = ""
	_pedido = false
	_charco.hide()
	if _actor() != null:
		j.gente.mirar(ACTOR, null)
		j.gente.ocultar(ACTOR)
	_soltar_veda()
	if id != "":
		se_fue.emit(id, motivo)


## La música vuelve a poder sonar cuando no queda nada de ella: ni la figura ni las pisadas.
func _soltar_veda():
	if _activa == "" and not _huellas.visible and j.get("musica"):
		j.musica.vedar(false)


## Una de las dos frases, en voz baja y sin abrir un diálogo: el renglón de abajo y su voz. Cualquier otra
## clave se rechaza: no dice nada nuevo.
func decir(clave: String) -> bool:
	if not clave in FRASES or _activa == "":
		return false
	var frase := Copy.t(clave)
	j.hud.aviso(frase, 3.2, 2)
	j.gente.murmurar(ACTOR, frase)
	_silabas = ceili(frase.length() / 3.0)
	_silaba_t = 0.0
	return true


## Pisadas mojadas a lo largo de un camino (puntos del piso). Van en la capa de culpa: no son suciedad, no
## se trapean y no las ve nadie más. Se van solas cuando Nico deja de mirarlas o si entra alguien.
func pisadas(camino: Array):
	_huellas_puntos.clear()
	var mm := _huellas.multimesh
	var n := 0
	var resto := ZANCADA * .5
	for i in range(1, camino.size()):
		var desde: Vector3 = camino[i - 1]
		var hasta: Vector3 = camino[i]
		var tramo := hasta - desde
		var largo := tramo.length()
		if largo < .01:
			continue
		var rumbo := tramo / largo
		var giro := Basis(Vector3.UP, atan2(rumbo.x, rumbo.z))
		var costado := Vector3(rumbo.z, 0, -rumbo.x)
		var d := resto
		while d < largo and n < PISADAS:
			var lado := -1.0 if n % 2 == 0 else 1.0
			var pie := desde + rumbo * d + costado * .085 * lado + Vector3.UP * .026
			mm.set_instance_transform(n, Transform3D(giro, _huellas.to_local(pie)))
			_huellas_puntos.append(pie)
			n += 1
			d += ZANCADA
		resto = d - largo
	mm.visible_instance_count = n
	_huellas.visible = n > 0
	_huellas_t = 0.0
	_huellas_sin_mirar = 0.0
	_huellas_vistas = false
	_enmascarar()
	if n > 0 and j.get("musica"):
		j.musica.vedar(true)


## Quedan pisadas a la vista de Nico.
func hay_pisadas() -> bool:
	return _huellas.visible


## El piso seco: las pisadas dejan de estar (solas, o porque el día terminó el paso).
func secar():
	if not _huellas.visible:
		return
	_huellas.hide()
	_huellas.multimesh.visible_instance_count = 0
	_huellas_puntos.clear()
	_soltar_veda()


func avanzar(dt: float):
	if _activa == "" and not _huellas.visible and _silabas <= 0:
		return
	if j.pausa:
		return
	if _silabas > 0:
		_silaba_t -= dt
		if _silaba_t <= 0.0:
			_silaba_t = .0625 * 3
			_silabas -= 1
			j.sonido.voz(ACTOR)
	_ronda -= dt
	var ronda := _ronda <= 0.0
	if ronda:
		_ronda = RONDA
	if _activa != "":
		_seguir(ronda)
	if _huellas.visible:
		_seguir_pisadas(dt, ronda)


func _seguir(ronda: bool):
	var reglas: Array = SE_VA[_activa]
	var pie: Vector3 = _actor().raiz.global_position
	if "cerca" in reglas and j.nico.global_position.distance_to(pie) < CERCA:
		_retirar("cerca")
		return
	if ronda and "testigo" in reglas and not puede(pie):
		_retirar("testigo")
		return
	var en_cuadro := _en_cuadro()
	if en_cuadro:
		_vista = true
	elif _pedido or (_vista and "cuadro" in reglas):
		_retirar("cuadro")


func _seguir_pisadas(dt: float, ronda: bool):
	_huellas_t += dt
	_huellas_sin_mirar += dt
	if ronda:
		var cuales := [0, _huellas_puntos.size() / 2, _huellas_puntos.size() - 1]
		for i in cuales:
			if j.inquietud.a_la_vista(_huellas_puntos[i] + Vector3.UP * .05, 25.0, .4):
				_huellas_vistas = true
				_huellas_sin_mirar = 0.0
				break
		if _testigo(_huellas_puntos[cuales[1]], PISADAS_TESTIGO, PISADAS_TESTIGO) != "":
			secar()
			return
	if (_huellas_vistas and _huellas_sin_mirar > PISADAS_SIN_MIRAR) or _huellas_t > PISADAS_TOPE:
		secar()


## El prompt de [E] de una zona suya. No tiene ninguna: con Camila no se hace nada.
func texto(_id: String) -> String:
	return ""


## true si se quedó con la acción. Nunca.
func accion(_id: String) -> bool:
	return false
