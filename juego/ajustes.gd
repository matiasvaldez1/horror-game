extends Control
const Copy = preload("res://copy.gd")
## Las preferencias se aplican antes de que empiecen los bucles de ambiente.
const ARCHIVO := "user://ajustes.cfg"
const INICIAL := {
	"Master": 75,
	"Ambiente": 60,
	"Radio": 50,
	"Efectos": 80,
	"Pasos": 65,
	"Alertas": 60,
	"sensibilidad": 23,
	"campo": 65,
	"brillo": 50,
	"calibrado": false,
	"lineas": false,
	"movimiento": "WASD",
	"teclas": [KEY_W, KEY_A, KEY_S, KEY_D],
	"intensidad": 100,
	"balanceo": true,
	"pantalla": false,
	"silencio": false,
	"letra": "Normal",
	"calidad": "Alta"
}
## Calidad gráfica: [multimuestreo, escala de la vista, sombras, lluvia, pasto, distancia]. La escala achica
## la vista de 576x324 (se agranda igual, sin filtrar); lluvia y pasto son la fracción de gotas y matas; la
## distancia multiplica el rango de lo lejano de las afueras. Alta es el juego tal como se diseñó.
const CALIDADES := {
	"Alta": [Viewport.MSAA_4X, 1.0, true, 1.0, 1.0, 1.0],
	"Media": [Viewport.MSAA_2X, 1.0, true, .7, .6, .8],
	"Baja": [Viewport.MSAA_DISABLED, .75, false, .45, .35, .6],
}
var NOMBRES := [
	Copy.t("ajustes.general"),
	Copy.t("ajustes.ambiente"),
	Copy.t("ajustes.radio"),
	Copy.t("ajustes.efectos"),
	Copy.t("ajustes.pasos"),
	Copy.t("ajustes.alertas")
]
const MOVIMIENTOS := ["WASD", "WASD + IJKL", "WASD + ↑↓←→"]
const PERSONAL := "personal"
const FLECHAS := {KEY_UP: "↑", KEY_LEFT: "←", KEY_DOWN: "↓", KEY_RIGHT: "→"}
const RESERVADAS := [KEY_E, KEY_C, KEY_Q, KEY_R, KEY_T, KEY_Z, KEY_X]
var panel_teclas: ColorRect
var teclas_botones: Array[Button] = []
var esquemas: Array[Button] = []
var ayuda_teclas: Label
var capturando := -1
var filtro: ShaderMaterial
const COBRE := Color("#f2ac6c")
const CREMA := Color("#f0e6d1")
const GRIS := Color("#b1bcb7")
var j
var valores := INICIAL.duplicate()
var controles := {}
var cifras := {}
var muestra: AudioStreamPlayer
var estado: Label
var guardar_luego: Timer
var archivo := ARCHIVO
var canal_prueba := "Master"
var probar: Button
## Cuándo se le pidió el modo a la ventana: el paso a pantalla completa tarda y en el medio no se lee.
var _pedido_ms := -100000


func cargar(juego):
	j = juego
	hide()
	if j.prueba:
		return
	# Con Ajustes abierto, entrar o salir de pantalla completa desde el sistema se ve enseguida.
	j.get_window().size_changed.connect(al_cambiar_ventana)
	archivo = j.get_tree().get_meta(&"tn_archivo_ajustes", ARCHIVO)
	var cfg := ConfigFile.new()
	if cfg.load(archivo) == OK:
		for clave in INICIAL:
			var valor = cfg.get_value("ajustes", clave, INICIAL[clave])
			if typeof(valor) != typeof(INICIAL[clave]):
				continue
			if valor is int:
				var rango := limites(clave)
				valor = clampi(valor, rango.x, rango.y)
			if clave == "letra" and valor not in j.hud.ESCALAS:
				continue
			if clave == "teclas" and not teclas_validas(valor):
				continue
			if clave == "movimiento" and valor != PERSONAL and valor not in MOVIMIENTOS:
				continue
			if clave == "calidad" and valor not in CALIDADES:
				continue
			valores[clave] = valor
		# Quien ya tenía ajustes de antes de la calidad arranca con la sugerida para su placa.
		if not cfg.has_section_key("ajustes", "calidad"):
			valores.calidad = sugerida()
	else:
		valores.calidad = sugerida()
	aplicar()


## Alta salvo que la placa parezca integrada (Intel que no es Arc, las APU de AMD) o por software: Baja.
func sugerida() -> String:
	var placa := (
		(RenderingServer.get_video_adapter_name() + " " + RenderingServer.get_video_adapter_vendor()).to_lower()
	)
	if "intel" in placa and not "arc" in placa:
		return "Baja"
	for marca in ["radeon(tm) graphics", "radeon graphics", "vega", "llvmpipe", "swiftshader", "software"]:
		if marca in placa:
			return "Baja"
	return "Alta"


## Los valores de fábrica, con la calidad que corresponde a esta placa.
func iniciales() -> Dictionary:
	var v := INICIAL.duplicate()
	v.calidad = sugerida()
	return v


## Cambia la calidad gráfica sin guardar (la medición de rendimiento la fuerza así).
func calidad(nombre: String):
	if nombre in CALIDADES:
		valores.calidad = nombre
		j.aplicar_calidad(CALIDADES[nombre])


func limites(clave: String) -> Vector2i:
	match clave:
		"sensibilidad":
			return Vector2i(5, 65)
		"campo":
			return Vector2i(50, 90)
		_:
			return Vector2i(0, 100)


func aplicar():
	for canal in j.sonido.CANALES:
		var indice := AudioServer.get_bus_index(canal)
		var v: int = valores[canal]
		AudioServer.set_bus_volume_db(indice, linear_to_db(maxi(v, 1) / 100.0))
		AudioServer.set_bus_mute(indice, v == 0 or (canal == "Master" and valores.silencio))
	j.nico.sensibilidad = valores.sensibilidad / 10000.0
	j.nico.balanceo = valores.balanceo
	j.nico.intensidad_balanceo = valores.intensidad / 100.0
	j.nico.teclas = valores.teclas if valores.movimiento == PERSONAL else INICIAL.teclas
	j.nico.movimiento = nombre_movimiento()
	j.hud.actualizar_controles(j.nico.movimiento)
	aplicar_pantalla()
	j.nico.campo_visual = valores.campo
	j.nico.cam.fov = j.nico.campo_visual
	var escala: float = j.hud.ESCALAS[valores.letra]
	if escala != j.hud.escala:
		j.hud.reescalar(j, escala)
	j.aplicar_calidad(CALIDADES[valores.calidad])
	if DisplayServer.get_name() != "headless":
		var ventana: Window = j.get_window()
		var completa := ventana.mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]
		if completa != valores.pantalla:
			# macOS puede emitir size_changed dentro de la asignación, antes de terminar la transición.
			_pedido_ms = Time.get_ticks_msec()
			ventana.mode = Window.MODE_FULLSCREEN if valores.pantalla else Window.MODE_WINDOWED


## Solo modifica la imagen 3D. La tipografía y los menús conservan su contraste.
func gamma_imagen() -> float:
	return pow(2.0, (50 - valores.brillo) / 95.0)


func aplicar_pantalla():
	# Al cargar el archivo todavía no existe el TextureRect de la vista.
	if not j.pantalla:
		return
	if valores.brillo == 50 and not valores.lineas:
		j.pantalla.material = null
		return
	if filtro == null:
		filtro = ShaderMaterial.new()
		filtro.shader = Shader.new()
		filtro.shader.code = """
shader_type canvas_item;
uniform float exponente;
uniform float trama;
void fragment(){
	vec4 imagen = texture(TEXTURE, UV);
	float bandas = 1.0 - trama * (0.5 + 0.5 * sin(UV.y * 324.0 * 6.2831853));
	COLOR = vec4(pow(max(imagen.rgb, vec3(0.0)), vec3(exponente)) * bandas, imagen.a);
}"""
	filtro.set_shader_parameter("exponente", gamma_imagen())
	filtro.set_shader_parameter("trama", .13 if valores.lineas else 0.0)
	j.pantalla.material = filtro


func guardar():
	guardar_luego.stop()
	var cfg := ConfigFile.new()
	for clave in valores:
		cfg.set_value("ajustes", clave, valores[clave])
	var ok := cfg.save(archivo) == OK
	estado.text = Copy.t("ajustes.cambios_guardados") if ok else Copy.t("ajustes.no_pudo_guardar")
	if not ok:
		push_warning("No se pudo guardar " + archivo)


## La pantalla completa también se entra y se sale desde el sistema (botón verde, Ctrl+Cmd+F): manda
## la ventana. Verdadero si el valor guardado cambió.
func leer_pantalla() -> bool:
	if Time.get_ticks_msec() - _pedido_ms < 1500:
		return false
	var completa: bool = j.get_window().mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]
	if completa == valores.pantalla:
		return false
	valores.pantalla = completa
	return true


func al_cambiar_ventana():
	if visible and leer_pantalla():
		refrescar()
		guardar_luego.start()


func cambiar(clave: String, valor):
	if clave != "pantalla":
		leer_pantalla()
	valores[clave] = valor
	if clave in j.sonido.CANALES:
		canal_prueba = clave
	if clave in ["brillo", "lineas"]:
		aplicar_pantalla()
	else:
		aplicar()
	refrescar()
	estado.text = Copy.t("ajustes.guardando")
	guardar_luego.start()


func alternar_pantalla():
	if j.prueba:
		return
	cambiar("pantalla", j.get_window().mode not in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN])


func cambiar_letra():
	var nombres: Array = j.hud.ESCALAS.keys()
	cambiar("letra", nombres[(nombres.find(valores.letra) + 1) % nombres.size()])


## Los atajos de uso, celular, objetos y radio tienen acciones propias mientras Nico camina.
func permitida(k: int) -> bool:
	return k in FLECHAS or (k >= KEY_A and k <= KEY_Z and k not in RESERVADAS)


func teclas_validas(teclas: Array) -> bool:
	if teclas.size() != 4:
		return false
	for k in teclas:
		if not k is int or not permitida(k) or teclas.count(k) != 1:
			return false
	return true


func nombre_tecla(k: int) -> String:
	return FLECHAS[k] if k in FLECHAS else OS.get_keycode_string(k)


func nombre_movimiento() -> String:
	if valores.movimiento != PERSONAL:
		return valores.movimiento
	return " ".join(valores.teclas.map(nombre_tecla))


func abrir_teclas():
	for control in get_children():
		if control is Control:
			control.visible = control == panel_teclas
	mostrar_teclas()
	teclas_botones[0].grab_focus()


func cerrar_teclas():
	capturando = -1
	for control in get_children():
		if control is Control:
			control.visible = control != panel_teclas
	controles.movimiento.grab_focus()


func mostrar_teclas():
	capturando = -1
	for i in teclas_botones.size():
		teclas_botones[i].text = nombre_tecla(j.nico.teclas[i])
	for i in esquemas.size():
		esquemas[i].text = ("✓  " if valores.movimiento == MOVIMIENTOS[i] else "") + MOVIMIENTOS[i]
	ayuda_teclas.text = Copy.t("ajustes.teclas_ayuda")


func escuchar_tecla(i: int):
	mostrar_teclas()
	capturando = i
	teclas_botones[i].text = "…"
	ayuda_teclas.text = Copy.t("ajustes.teclas_pedir")


func _input(e: InputEvent):
	if capturando < 0 or not is_visible_in_tree() or not e is InputEventKey or not e.pressed:
		return
	get_viewport().set_input_as_handled()
	if e.echo:
		return
	if e.keycode == KEY_ESCAPE:
		mostrar_teclas()
		return
	var k: int = e.physical_keycode if e.physical_keycode != KEY_NONE else e.keycode
	if e.get_modifiers_mask() != 0 or not permitida(k) or e.keycode in RESERVADAS:
		ayuda_teclas.text = Copy.t("ajustes.teclas_reservada")
		return
	var nuevas: Array = j.nico.teclas.duplicate()
	nuevas[capturando] = k
	if not teclas_validas(nuevas):
		ayuda_teclas.text = Copy.t("ajustes.teclas_repetida")
		return
	valores.teclas = nuevas
	cambiar("movimiento", PERSONAL)
	mostrar_teclas()


func montar_teclas():
	panel_teclas = j.hud.rect(self, Vector2.ZERO, Vector2(1152, 648), Color("#060a0ef5"))
	panel_teclas.mouse_filter = MOUSE_FILTER_STOP
	panel_teclas.hide()
	var marca := get_child_count()
	j.hud.a_maquina(texto(Copy.t("ajustes.movimiento"), 330, 92, 530, 26))
	var acciones := [
		Copy.t("ajustes.avanzar"), Copy.t("ajustes.izquierda"), Copy.t("ajustes.retroceder"), Copy.t("ajustes.derecha")
	]
	for i in acciones.size():
		texto(acciones[i], 330, 156 + i * 48, 290, 16)
		teclas_botones.append(boton("", 650, 156 + i * 48, 172, escuchar_tecla.bind(i)))
	ayuda_teclas = texto("", 330, 353, 492, 14, COBRE)
	ayuda_teclas.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto(Copy.t("ajustes.teclas_esquemas"), 330, 402, 492, 13, GRIS)
	for i in MOVIMIENTOS.size():
		var activar := func():
			cambiar("movimiento", MOVIMIENTOS[i])
			mostrar_teclas()
		esquemas.append(boton("", 330 + i * 168, 440, 156, activar))
	boton(Copy.t("ajustes.volver_esc"), 650, 519, 172, cerrar_teclas, true)
	# Reusar tema y escala de Ajustes. El panel vive en la misma capa y el foco queda dentro.
	for control in get_children().slice(marca):
		control.reparent(panel_teclas, false)


func cambiar_calidad():
	var nombres: Array = CALIDADES.keys()
	cambiar("calidad", nombres[(nombres.find(valores.calidad) + 1) % nombres.size()])


func restablecer():
	valores = iniciales()
	canal_prueba = "Master"
	muestra.stop()
	aplicar()
	refrescar()
	guardar()


func abrir():
	if j.dev:
		j.dev.hide()
	# Sobre un cartel o la pantalla final el fondo negro sigue detrás de Ajustes.
	j.ui.visible = j.ui.modo in ["corte", "final"]
	j.hud.menu.hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if leer_pantalla() and guardar_luego:
		guardar_luego.start()
	refrescar()
	show()
	controles.Master.grab_focus()


func cerrar():
	if panel_teclas and panel_teclas.visible:
		cerrar_teclas()
		return
	if j.dev:
		j.dev.show()
	muestra.stop()
	if guardar_luego and not guardar_luego.is_stopped():
		guardar()
	hide()
	j.ui.visible = not j.pausa or j.ui.modo in ["corte", "final"]
	j.hud.menu.visible = j.pausa
	if j.pausa:
		j.hud.boton_ajustes.grab_focus()


func al_salir():
	if muestra:
		muestra.stop()
	if leer_pantalla() and guardar_luego:
		guardar_luego.start()
	if guardar_luego and not guardar_luego.is_stopped():
		guardar()


func refrescar():
	for clave in controles:
		var valor = valores[clave]
		if valor is bool:
			controles[clave].text = Copy.t("ajustes.si") if valor else Copy.t("ajustes.no")
			controles[clave].set_pressed_no_signal(valor)
		elif valor is String:
			controles[clave].text = (
				{
					"Chico": Copy.t("ajustes.chico"),
					"Normal": Copy.t("ajustes.normal"),
					"Grande": Copy.t("ajustes.grande"),
					"Alta": Copy.t("ajustes.alta"),
					"Media": Copy.t("ajustes.media"),
					"Baja": Copy.t("ajustes.baja")
				}
				. get(valor, valor)
			)
		else:
			controles[clave].set_value_no_signal(valor)
			cifras[clave].text = str(valor) + ("°" if clave == "campo" else "" if clave == "sensibilidad" else "%")
	controles.movimiento.text = nombre_movimiento()
	controles.intensidad.editable = valores.balanceo
	controles.intensidad.modulate.a = 1.0 if valores.balanceo else .4
	var nombre: String = NOMBRES[j.sonido.CANALES.find(canal_prueba)]
	probar.text = Copy.t("ajustes.probar", {"canal": nombre})
	probar.disabled = valores.silencio or valores.Master == 0 or valores[canal_prueba] == 0


func escuchar():
	muestra.stop()
	muestra.bus = canal_prueba
	muestra.play()


func texto(t: String, x: int, y: int, w: int, tam := 14, color := CREMA) -> Label:
	var l: Label = j.hud.rotulo(self, t, Vector2(x, y), Vector2(w, 38), tam)
	l.add_theme_constant_override("outline_size", 0)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = MOUSE_FILTER_IGNORE
	return l


func caja(color: Color, borde := Color.TRANSPARENT) -> StyleBoxFlat:
	var e := StyleBoxFlat.new()
	e.bg_color = color
	e.set_corner_radius_all(3)
	e.border_color = borde
	e.set_border_width_all(1)
	return e


func boton(t: String, x: int, y: int, w: int, accion: Callable, principal := false) -> Button:
	var b := Button.new()
	b.text = t
	b.position = Vector2(x, y)
	b.size = Vector2(w, 38)
	b.add_theme_font_override("font", j.hud.letra)
	j.hud.medida(b, 14)
	b.add_theme_stylebox_override("normal", caja(COBRE if principal else Color("#283332")))
	b.add_theme_stylebox_override("hover", caja(Color("#ffca94") if principal else Color("#394745")))
	b.add_theme_stylebox_override("pressed", caja(Color("#553921"), COBRE))
	b.add_theme_stylebox_override("focus", caja(Color.TRANSPARENT, CREMA))
	b.add_theme_color_override("font_color", Color("#181e1a") if principal else CREMA)
	b.add_theme_color_override("font_hover_color", Color("#181e1a") if principal else CREMA)
	b.add_theme_color_override("font_pressed_color", COBRE)
	b.add_theme_color_override("font_focus_color", Color("#181e1a") if principal else CREMA)
	add_child(b)
	b.pressed.connect(accion)
	return b


func barra(clave: String, t: String, x: int, y: int, ancho: int, margen: int):
	texto(t, x, y, margen)
	var numero := texto("", x + ancho - 52, y, 52, 14, COBRE)
	numero.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cifras[clave] = numero
	var b := HSlider.new()
	b.position = Vector2(x + margen, y + 2)
	b.size = Vector2(ancho - margen - 65, 34)
	var rango := limites(clave)
	b.min_value = rango.x
	b.max_value = rango.y
	b.step = 1
	b.scrollable = false
	for tipo in ["slider", "grabber_area", "grabber_area_highlight"]:
		var estilo := caja(Color("#404a49") if tipo == "slider" else COBRE)
		estilo.content_margin_top = 3
		estilo.content_margin_bottom = 3
		b.add_theme_stylebox_override(tipo, estilo)
	add_child(b)
	controles[clave] = b
	b.value_changed.connect(func(v): cambiar(clave, roundi(v)))


func interruptor(clave: String, t: String, x: int, y: int, ancho: int):
	texto(t, x, y, ancho - 90)
	# La pantalla completa se lee de la ventana antes de invertirla: pudo cambiar desde el sistema.
	var alternar := func():
		if clave == "pantalla":
			leer_pantalla()
		cambiar(clave, not valores[clave])
	var b := boton("", x + ancho - 84, y, 84, alternar)
	b.toggle_mode = true
	controles[clave] = b


func montar():
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	z_index = 20
	aplicar_pantalla()
	guardar_luego = Timer.new()
	add_child(guardar_luego)
	guardar_luego.one_shot = true
	guardar_luego.wait_time = .35
	guardar_luego.ignore_time_scale = true
	guardar_luego.timeout.connect(guardar)
	muestra = AudioStreamPlayer.new()
	add_child(muestra)
	muestra.stream = j.sonido._clip("caja")
	muestra.volume_db = -12
	j.hud.rect(self, Vector2.ZERO, Vector2(1152, 648), Color("#040606ab"))
	j.hud.rect(self, Vector2(72, 46), Vector2(1008, 556), Color("#101717fa"))
	j.hud.rect(self, Vector2(72, 46), Vector2(6, 556), COBRE)
	j.hud.a_maquina(texto(Copy.t("ajustes.ajustes"), 116, 78, 360, 28))
	estado = texto(Copy.t("ajustes.guardado_automatico"), 655, 78, 377, 12, GRIS)
	estado.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for y in [135, 519]:
		j.hud.rect(self, Vector2(116, y), Vector2(916, 1), Color("#3a4341"))
	j.hud.rect(self, Vector2(580, 160), Vector2(1, 334), Color("#3a4341"))
	texto(Copy.t("ajustes.sonido"), 116, 148, 320, 12, COBRE)
	for i in NOMBRES.size():
		barra(j.sonido.CANALES[i], NOMBRES[i], 116, 191 + i * 43, 425, 118)
	interruptor("silencio", Copy.t("ajustes.silenciar_todo"), 116, 456, 425)
	texto(Copy.t("ajustes.camara_pantalla"), 619, 148, 410, 12, COBRE)
	barra("sensibilidad", Copy.t("ajustes.sensibilidad"), 619, 181, 413, 173)
	barra("campo", Copy.t("ajustes.campo_vision"), 619, 221, 413, 173)
	interruptor("balanceo", Copy.t("ajustes.balanceo_caminar"), 619, 261, 413)
	barra("intensidad", Copy.t("ajustes.pasos_camara"), 619, 301, 413, 173)
	barra("brillo", Copy.t("ajustes.brillo"), 619, 341, 413, 173)
	interruptor("lineas", Copy.t("ajustes.retro"), 619, 381, 413)
	interruptor("pantalla", Copy.t("ajustes.pantalla_completa"), 619, 421, 413)
	texto(Copy.t("ajustes.tamano_texto"), 619, 461, 172)
	controles["letra"] = boton("", 752, 461, 88, cambiar_letra)
	texto(Copy.t("ajustes.calidad"), 865, 461, 82)
	var calidad_boton := boton("", 948, 461, 84, cambiar_calidad)
	calidad_boton.tooltip_text = Copy.t("ajustes.calidad_ayuda")
	controles["calidad"] = calidad_boton
	texto(Copy.t("ajustes.ajusta_volumen_probalo"), 116, 148, 425, 12, GRIS).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	probar = boton("", 309, 542, 178, escuchar)
	texto(Copy.t("ajustes.movimiento"), 514, 542, 154)
	controles["movimiento"] = boton("", 664, 542, 138, abrir_teclas)
	boton(Copy.t("ajustes.restablecer"), 116, 542, 176, restablecer)
	boton(Copy.t("ajustes.volver_esc"), 822, 542, 210, cerrar, true)
	montar_teclas()
	refrescar()
