extends Node3D
## 00:13. Después del cruce, un auto oscuro entra al playón y para en el surtidor dos.
## Nico vuelve, entra a buscar la planilla roja y al salir el auto ya no está. Nadie oyó el
## motor. La cámara muestra algo al fondo. Todo tiene explicación: el auto se fue en
## punto muerto con las luces apagadas y lo del monitor puede ser el poste.
## Cada paso tiene una pista que escala y una salida por tiempo.
const Copy = preload("res://copy.gd")
const Autos = preload("res://desvio_auto.gd")
const PASOS := ["luces", "planilla_noche", "afuera", "monitor_noche", "calma"]
const PLAYON := Vector3(3.2, 0, -6.2)
const FIGURA := Vector3(8.4, 0, -12.3)
# Segundos de cada paso antes de que la noche siga sola.
const TOPE := {
	"revisar": 200., "luces": 170., "planilla_noche": 100., "afuera": 70., "monitor_noche": 90., "calma": 75.
}
const ARRANQUE := 4.0
var j
var d
var auto: Node3D
var figura := Node3D.new()
var estado := ""
var calma := ""
var _motor: AudioStreamPlayer3D
var _curva: Curve3D
var _largo := 0.
var _avance := 0.
var _velocidad := 0.
var _espera := 0.
var _irse := false
var _visto := 0.
var _rodar: Tween
var _vio_monitor := false
var _pidio_calma := false
var _respiro := 0.


func montar(juego):
	j = juego
	d = j.desvio
	name = "Vigilia"
	auto = Autos.armar(j.g, "noche", j.playa._cristal())
	add_child(auto)
	auto.get_node("Pasajeros").hide()
	auto.get_node("Conductor").hide()
	_motor = j.sonido.motor_visita(auto, false)
	_colision(false)
	auto.hide()
	# Una silueta de campera oscura, quieta al borde de la luz del playón.
	add_child(figura)
	figura.position = FIGURA
	var g = j.g
	for lado in [-1, 1]:
		g.box(figura, Vector3(.1 * lado, .43, 0), Vector3(.13, .86, .15), "#16171a")
	g.box(figura, Vector3(0, 1.17, 0), Vector3(.46, .66, .26), "#1d1f22")
	g.box(figura, Vector3(0, 1.5, 0), Vector3(.17, .08, .17), "#17181a")
	g.box(figura, Vector3(0, 1.66, 0), Vector3(.2, .25, .22), "#111214")
	for lado in [-1, 1]:
		g.box(figura, Vector3(.28 * lado, 1.1, 0), Vector3(.1, .62, .12), "#1b1d20")
	figura.rotation.y = -2.6
	figura.hide()
	set_process(false)


func activo() -> bool:
	return d.fase == "comprobar" and d.paso in PASOS


## El director avisa cada cambio de fase. Fuera de la madrugada no queda nada en el playón.
func fase(id: String):
	if id != "comprobar":
		limpiar()


func limpiar():
	if _rodar and _rodar.is_valid():
		_rodar.kill()
	_motor.stop()
	auto.hide()
	_colision(false)
	figura.hide()
	estado = ""
	calma = ""
	_irse = false
	_vio_monitor = false
	_pidio_calma = false
	set_process(false)


## Se llama con cada objetivo de la madrugada. Repetirlo (al retomar) no rearma lo que ya pasó.
func preparar(paso: String):
	if not paso in PASOS:
		return
	set_process(true)
	match paso:
		"luces":
			if estado == "":
				estado = "lejos"
				_espera = ARRANQUE
		"planilla_noche":
			if estado in ["", "lejos", "llega"]:
				_estacionar()
		"afuera":
			if estado in ["", "lejos", "llega", "espera"]:
				if estado != "espera":
					_estacionar()
				_irse = true
				_visto = 0.
		_:
			_desaparecer()
	figura.visible = paso == "monitor_noche" and not d.datos.get("figura", false)


func _colision(activar: bool):
	auto.get_node("Casco").collision_layer = 1 if activar else 0


func _estacionar():
	_motor.stop()
	auto.position = j.playa.POS_DOS
	auto.rotation.y = j.playa.ANG_DOS
	auto.show()
	auto.get_node("Faros").show()
	estado = "espera"
	_colision(not _estorba())


func _estorba() -> bool:
	var n: Vector3 = auto.transform.affine_inverse() * j.nico.position
	return absf(n.x) < 1.3 and absf(n.z) < 2.5


func _desaparecer():
	if _rodar and _rodar.is_valid():
		_rodar.kill()
	_motor.stop()
	auto.hide()
	_colision(false)
	estado = "fuera"
	_irse = false


# Viene por la ruta desde el este, como volvía Rubén, y dobla hacia el surtidor dos.
func _llegar():
	estado = "llega"
	var puntos := [
		Vector4(150, -24.4, PI / 2, 20),
		Vector4(65, -24.4, PI / 2, 9),
		Vector4(18, -24.4, PI / 2, 5),
		Vector4(11.3, -11.4, 2.84, 2.8),
		Vector4(8, -6.52, PI / 2, 1.65),
		Vector4(5.6, -9, j.playa.ANG_DOS, 1.56)
	]
	_curva = Curve3D.new()
	_curva.bake_interval = .08
	for p in puntos:
		var dir: Vector3 = Vector3(-sin(p.z), 0, -cos(p.z)) * p.w
		_curva.add_point(Vector3(p.x, 0, p.y), -dir, dir)
	_largo = _curva.get_baked_length()
	_avance = 0.
	_velocidad = 14.
	auto.transform = _curva.sample_baked_with_rotation(0)
	auto.show()
	auto.get_node("Faros").show()
	_colision(false)
	j.sonido.acelerar_visita(_motor, _velocidad, false)
	_motor.play()
	d.aviso(Copy.t("vigilia.luces"))


func _mover(dt: float):
	var resta := _largo - _avance
	var meta := minf(sqrt(4.6 * resta), 3.05 + 11. * smoothstep(10., 46., resta))
	_velocidad = move_toward(_velocidad, meta, dt * 4.)
	_avance = minf(_largo, _avance + dt * maxf(_velocidad, .6))
	auto.transform = _curva.sample_baked_with_rotation(_avance, true)
	j.sonido.acelerar_visita(_motor, _velocidad, false)
	if _avance >= _largo:
		_estacionar()
		# El silencio de golpe: el motor se corta, las luces quedan prendidas y hasta el viento para.
		j.sonido.play_fx("freno", auto.position)
		j.clima.silencio(9.)


# Sin que nadie lo vea, el auto ya no está. Si Nico no le saca los ojos de encima,
# se le apagan las luces y rueda para atrás en punto muerto hasta la ruta.
func _partir(dt: float):
	var mira: bool = j.nico.cam.is_position_in_frustum(auto.global_position + Vector3.UP * .8)
	if not mira or not auto.is_visible_in_tree():
		_desaparecer()
		j.clima.silencio(7.)
		return
	_visto += dt
	if _visto >= 20. and not (_rodar and _rodar.is_valid()):
		auto.get_node("Faros").hide()
		_colision(false)
		d.aviso(Copy.t("vigilia.auto_rueda"))
		_rodar = create_tween()
		_rodar.set_trans(Tween.TRANS_SINE)
		_rodar.tween_interval(2.5)
		_rodar.tween_property(auto, "position", Vector3(7.9, 0, -16.8), 6.).set_ease(Tween.EASE_IN)
		_rodar.tween_property(auto, "position", Vector3(30, 0, -21.5), 9.)
		_rodar.tween_callback(_desaparecer)


func _process(dt: float):
	if j.pausa or not activo():
		return
	match estado:
		"lejos":
			_espera -= dt
			if _espera <= 0:
				_llegar()
		"llega":
			_mover(dt)
		"espera":
			if _irse:
				_partir(dt)
	# La figura se va en cuanto Nico mira el lugar con sus propios ojos.
	if figura.visible and j.lectura == "" and j.nico.cam.is_position_in_frustum(FIGURA + Vector3.UP):
		if _vio_monitor:
			d.datos.figura = true
			figura.hide()
			d.aviso(Copy.t("vigilia.levanto_vista"))
		elif j.nico.position.distance_to(FIGURA) < 30.:
			figura.hide()


func cerca() -> bool:
	var p: Vector3 = j.nico.position
	return Vector2(p.x - PLAYON.x, p.z - PLAYON.z).length() < 15.


## Llamado desde desvio.avanzar() en la fase "comprobar". Devuelve true si cambió de paso.
func avanzar(dt: float) -> bool:
	var t: float = d.tiempo_paso
	match d.paso:
		"revisar":
			if t >= TOPE.revisar:
				d.objetivo("luces", false)
				return true
		"luces":
			if estado == "espera" and cerca():
				d.aviso(Copy.t("vigilia.nadie_baja"))
				d.datos.auto_noche = true
				d.objetivo("planilla_noche", false)
				return true
			if t >= TOPE.luces and not cerca():
				d.datos.auto_noche = true
				_desaparecer()
				d.ir("llamada", "atender")
				return true
		"planilla_noche":
			if t >= TOPE.planilla_noche:
				d.objetivo("afuera", false)
				return true
		"afuera":
			if estado == "fuera":
				var vista: bool = j.nico.cam.is_position_in_frustum(j.playa.POS_DOS + Vector3.UP)
				if (not d._en_shop() and cerca()) or (vista and j.nico.position.distance_to(j.playa.POS_DOS) < 16.):
					d.aviso(Copy.t("vigilia.auto_no_esta"))
					d.objetivo("monitor_noche", false)
					return true
			if t >= TOPE.afuera:
				_desaparecer()
				d.aviso(Copy.t("vigilia.desde_adentro"))
				d.objetivo("monitor_noche", false)
				return true
		"monitor_noche":
			if t >= TOPE.monitor_noche:
				d.ir("llamada", "atender")
				return true
		"calma":
			if not _pidio_calma and j.lectura == "":
				_pidio_calma = true
				d.aviso(Copy.t("vigilia.calma"))
			if calma == "":
				calma = _calmante()
				if calma != "":
					d.datos.calma = calma
					d.aviso(_alivio(calma))
					_respiro = 7.
			else:
				_respiro -= dt
			if (calma != "" and _respiro <= 0) or t >= TOPE.calma:
				d.ir("llamada", "atender")
				return true
	return false


func _alivio(tipo: String) -> String:
	match tipo:
		"mate":
			return Copy.t("vigilia.calma_mate")
		"cafe":
			return Copy.t("vigilia.calma_cafe")
		"birra":
			return Copy.t("vigilia.calma_birra")
		"agua":
			return Copy.t("vigilia.calma_agua")
	return Copy.t("vigilia.calma_pucho")


## Lo que Nico eligió para bajar el pulso. Basta con tenerlo en la mano o en la boca.
func _calmante() -> String:
	var mano = j.objetos.mano
	if j.descanso.pitadas > 0:
		return "pucho"
	if mano == null:
		return ""
	if mano == j.mate.mate and j.objetos.sorbo > .5:
		return "mate"
	if mano == j.utileria.vaso:
		return "cafe"
	var marca := str(mano.get_meta("marca", ""))
	if marca in ["kilmes", "brama", "lata_kilmes"]:
		return "birra"
	if marca in ["villa_norte", "villavicenzo"]:
		return "agua"
	return ""


func indicacion() -> String:
	var largo: bool = d.tiempo_paso >= 60.
	match d.paso:
		"luces":
			return Copy.t("vigilia.objetivo_volver_detalle") if largo else Copy.t("vigilia.objetivo_volver")
		"planilla_noche":
			return Copy.t("vigilia.objetivo_planilla_detalle") if largo else Copy.t("vigilia.objetivo_planilla")
		"afuera":
			return Copy.t("vigilia.objetivo_salir")
		"monitor_noche":
			return Copy.t("vigilia.objetivo_camara_detalle") if largo else Copy.t("vigilia.objetivo_camara")
		"calma":
			return Copy.t("vigilia.objetivo_calma")
	return ""


func texto(id: String) -> String:
	if d.paso == "planilla_noche" and id == "planilla_relevo":
		return Copy.t("vigilia.accion_planilla")
	if d.paso == "monitor_noche" and id == "monitor":
		return Copy.t("camara.accion_revisar")
	return ""


func accion(id: String) -> bool:
	if d.paso == "planilla_noche" and id == "planilla_relevo":
		j.sonido.play_fx("papel", j.nico.position)
		d.aviso(Copy.t("vigilia.descuelga_planilla"))
		d.objetivo("afuera", false)
		return true
	if d.paso == "monitor_noche" and id == "monitor":
		_monitor()
		return true
	return false


func _monitor():
	_vio_monitor = true
	var titulo := Copy.t("vigilia.titulo_camara", {"hora": j.hud.reloj.text})
	var nota := Copy.t("vigilia.camara_figura") if figura.visible else Copy.t("vigilia.camara_salto")
	var video = j.local._crt.get_texture() if j.local._crt else null
	j.ver("monitor", titulo, "" if video else nota, video)
	j.hud.nota_cinta.text = nota if video else ""
	j.sonido.play_fx("clic", d.h.MONITOR)
	d.datos.camara_noche = true
	d.objetivo("calma", false)
