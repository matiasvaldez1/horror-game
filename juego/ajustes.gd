extends Control
const Copy = preload("res://copy.gd")
const Nico = preload("res://nico.gd")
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
	"acciones": Nico.ACCIONES,
	"invertir_y": false,
	"suavizado": 0,
	"intensidad": 100,
	"balanceo": true,
	"destellos": false,
	"estetica": "PS2",
	"pantalla": false,
	"silencio": false,
	"salida": "parlantes",
	"letra": "Normal",
	"subtitulos": true,
	"fondo": 0,
	"velocidad": "normal",
	"rotulos": false,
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
## Efectos retro: PS2 es la vista chica agrandada sin filtrar (el juego como se diseñó); Suave la filtra y
## Nítida la dibuja al doble. Si el paquete de arte trae su propia estética (estetica(nivel)), manda esa.
const ESTETICAS := {"PS2": [1.0, false], "Suave": [1.0, true], "Nítida": [2.0, true]}
## Velocidad del texto letra por letra (diálogos y relato). Cero lo muestra entero.
const VELOCIDADES := {"lenta": .6, "normal": 1.0, "rapida": 1.8, "instante": 0.0}
const SALIDAS := ["parlantes", "auriculares"]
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
## Las fichas de Ajustes, en orden. Cada control pertenece a una.
const FICHAS := ["sonido", "imagen", "controles", "texto"]
var ficha := "sonido"
var pestanas := {}
var de_ficha := {}
var panel_teclas: ColorRect
var teclas_botones: Array[Button] = []
## Botones de las acciones reasignables, por nombre de acción.
var acciones_botones := {}
var esquemas: Array[Button] = []
var ayuda_teclas: Label
var capturando := -1
## La acción que espera tecla, o "".
var capturando_accion := ""
var filtro: ShaderMaterial
const COBRE := Color("#f2ac6c")
const CREMA := Color("#f0e6d1")
const GRIS := Color("#b1bcb7")
var j
var valores := INICIAL.duplicate()
## Veces que se usó cada acción: la ayuda deja de nombrar lo que ya se aprendió (hud.conoce).
var uso := {}
## Falso en las pruebas con --script que no piden un archivo propio: no tocan las ayudas de quien juega.
var persistir := true
var controles := {}
var cifras := {}
var muestra: AudioStreamPlayer
var estado: Label
var guardar_luego: Timer
var archivo := ARCHIVO
var canal_prueba := "Master"
var probar: Button
## En la ficha Controles: cómo se camina y qué hace cada tecla, en una línea.
var resumen_teclas: Label
## Cuándo se le pidió el modo a la ventana: el paso a pantalla completa tarda y en el medio no se lee.
var _pedido_ms := -100000


func cargar(juego):
	j = juego
	hide()
	if j.prueba:
		persistir = false
		return
	# Con Ajustes abierto, entrar o salir de pantalla completa desde el sistema se ve enseguida.
	j.get_window().size_changed.connect(al_cambiar_ventana)
	archivo = j.get_tree().get_meta(&"tn_archivo_ajustes", ARCHIVO)
	persistir = j.get_tree().get_script() == null or j.get_tree().has_meta(&"tn_archivo_ajustes")
	leer(archivo)
	aplicar()


## Lee un ajustes.cfg de cualquier versión: lo que falta (la 1.0 no tenía teclas ni acciones) o no vale
## queda de fábrica y lo demás se conserva.
func leer(ruta: String):
	var cfg := ConfigFile.new()
	if cfg.load(ruta) != OK:
		valores.calidad = sugerida()
		return
	for clave in INICIAL:
		var valor = cfg.get_value("ajustes", clave, INICIAL[clave])
		if typeof(valor) != typeof(INICIAL[clave]):
			continue
		if valor is int:
			var rango := limites(clave)
			valor = clampi(valor, rango.x, rango.y)
		if clave == "letra" and valor not in j.hud.ESCALAS:
			continue
		if clave == "teclas" and not teclas_validas(valor, INICIAL.acciones):
			continue
		if clave == "acciones":
			valor = acciones_validas(valor)
		if clave == "movimiento" and valor != PERSONAL and valor not in MOVIMIENTOS:
			continue
		if clave == "calidad" and valor not in CALIDADES:
			continue
		if clave == "estetica" and valor not in ESTETICAS:
			continue
		if clave == "velocidad" and valor not in VELOCIDADES:
			continue
		if clave == "salida" and valor not in SALIDAS:
			continue
		valores[clave] = valor
	# Una acción que choca con las teclas de caminar elegidas vuelve a la de fábrica (o caminar a WASD).
	var caminar: Array = valores.teclas if valores.movimiento == PERSONAL else INICIAL.teclas
	if not teclas_validas(caminar, valores.acciones):
		valores.acciones = INICIAL.acciones
		if not teclas_validas(caminar, valores.acciones):
			valores.movimiento = "WASD"
	# Quien ya tenía ajustes de antes de la calidad arranca con la sugerida para su placa.
	if not cfg.has_section_key("ajustes", "calidad"):
		valores.calidad = sugerida()
	# Una prueba que corre sobre las preferencias de quien juega ve las ayudas completas.
	if persistir and cfg.has_section("uso"):
		for accion in cfg.get_section_keys("uso"):
			var veces = cfg.get_value("uso", accion, 0)
			if veces is int:
				uso[accion] = clampi(veces, 0, 99)


## Las acciones guardadas que valen; cada una que falta, no se puede asignar o se repite queda de fábrica.
func acciones_validas(guardadas: Dictionary) -> Dictionary:
	var salida := {}
	for accion in Nico.ACCIONES:
		var k = guardadas.get(accion, Nico.ACCIONES[accion])
		salida[accion] = k if k is int and Nico.asignable(k) else Nico.ACCIONES[accion]
	for accion in salida:
		var repetidas: Array = salida.values().filter(func(otra): return otra == salida[accion])
		if repetidas.size() > 1:
			return Nico.ACCIONES.duplicate()
	return salida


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
		aplicar_estetica()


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
	recortar_alertas()
	if j.sonido.has_method("salida"):
		j.sonido.salida(valores.salida)
	var n = j.nico
	n.sensibilidad = valores.sensibilidad / 10000.0
	n.balanceo = valores.balanceo
	n.intensidad_balanceo = valores.intensidad / 100.0
	n.invertir_y = valores.invertir_y
	n.suavizado = valores.suavizado / 100.0
	# El sorbo de mate cabecea menos con menos destellos o sin balanceo.
	n.cabeceo = .35 if valores.destellos or not valores.balanceo else 1.0
	n.lupa = 27.0 if valores.letra == "Muy grande" else 37.0
	n.acciones = valores.acciones.duplicate()
	n.esquema = valores.movimiento
	n.teclas = valores.teclas if valores.movimiento == PERSONAL else INICIAL.teclas
	n.movimiento = nombre_movimiento()
	n.publicar()
	if j.clima:
		j.clima.tenue = .3 if valores.destellos else 1.0
	var hud = j.hud
	hud.subtitulos = valores.subtitulos
	hud.opacidad = valores.fondo / 100.0
	hud.velocidad_texto = VELOCIDADES[valores.velocidad]
	hud.rotulos_sonido = valores.rotulos
	hud.actualizar_controles(n.movimiento)
	aplicar_pantalla()
	n.campo_visual = valores.campo
	n.cam.fov = n.campo_visual
	var escala: float = hud.ESCALAS[valores.letra]
	if escala != hud.escala:
		hud.reescalar(j, escala)
	j.aplicar_calidad(CALIDADES[valores.calidad])
	aplicar_estetica()
	if DisplayServer.get_name() != "headless":
		var ventana: Window = j.get_window()
		var completa := ventana.mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]
		if completa != valores.pantalla:
			# macOS puede emitir size_changed dentro de la asignación, antes de terminar la transición.
			_pedido_ms = Time.get_ticks_msec()
			ventana.mode = Window.MODE_FULLSCREEN if valores.pantalla else Window.MODE_WINDOWED


## «Menos destellos» también aplana los picos del canal de Alertas (despertador, teléfono): un limitador
## propio que se pone y se saca sin tocar el resto de la mezcla.
func recortar_alertas():
	var indice := AudioServer.get_bus_index("Alertas")
	if indice < 0:
		return
	var puesto := -1
	for i in AudioServer.get_bus_effect_count(indice):
		if AudioServer.get_bus_effect(indice, i).has_meta(&"ajustes"):
			puesto = i
	if valores.destellos and puesto < 0:
		var tope := AudioEffectCompressor.new()
		tope.threshold = -18.0
		tope.ratio = 6.0
		tope.attack_us = 200.0
		tope.release_ms = 250.0
		tope.set_meta(&"ajustes", true)
		AudioServer.add_bus_effect(indice, tope)
	elif not valores.destellos and puesto >= 0:
		AudioServer.remove_bus_effect(indice, puesto)


## Efectos retro: la estética del paquete de arte si existe; si no, la escala de la vista y su filtro.
func aplicar_estetica():
	var nivel: String = valores.estetica
	for quien in [j.luces, j]:
		if quien and quien.has_method("estetica"):
			quien.estetica(nivel)
			return
	if not j.pantalla:
		return
	var e: Array = ESTETICAS[nivel]
	var c: Array = CALIDADES[valores.calidad]
	j.vista.size = Vector2i((Vector2(576, 324) * float(c[1]) * float(e[0])).round())
	j.pantalla.texture_filter = (CanvasItem.TEXTURE_FILTER_LINEAR if e[1] else CanvasItem.TEXTURE_FILTER_NEAREST)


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
	if guardar_luego:
		guardar_luego.stop()
	var cfg := ConfigFile.new()
	for clave in valores:
		cfg.set_value("ajustes", clave, valores[clave])
	for accion in uso:
		cfg.set_value("uso", accion, uso[accion])
	var ok := cfg.save(archivo) == OK
	if estado:
		estado.text = Copy.t("ajustes.cambios_guardados") if ok else Copy.t("ajustes.no_pudo_guardar")
	if not ok:
		push_warning("No se pudo guardar " + archivo)


## Una acción más que se usó. Se guarda solo mientras la ayuda todavía la nombra.
func contar(accion: String):
	var veces: int = uso.get(accion, 0)
	if veces >= 99:
		return
	uso[accion] = veces + 1
	if persistir and veces < j.hud.APRENDIDO and guardar_luego:
		guardar_luego.start()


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
	if estado:
		estado.text = Copy.t("ajustes.guardando")
	if guardar_luego:
		guardar_luego.start()


func alternar_pantalla():
	if j.prueba:
		return
	cambiar("pantalla", j.get_window().mode not in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN])


## El siguiente de una lista de opciones (tamaño de letra, calidad, estética, velocidad, salida).
func ciclar(clave: String, opciones: Array):
	cambiar(clave, opciones[(opciones.find(valores[clave]) + 1) % opciones.size()])


func cambiar_letra():
	ciclar("letra", j.hud.ESCALAS.keys())


func cambiar_calidad():
	ciclar("calidad", CALIDADES.keys())


## Una tecla que puede caminar: una letra o una flecha que no use ninguna acción.
func permitida(k: int, acciones: Dictionary = valores.acciones) -> bool:
	return (k in FLECHAS or (k >= KEY_A and k <= KEY_Z)) and k not in acciones.values()


func teclas_validas(teclas: Array, acciones: Dictionary = valores.acciones) -> bool:
	if teclas.size() != 4:
		return false
	for k in teclas:
		if not k is int or not permitida(k, acciones) or teclas.count(k) != 1:
			return false
	return true


func nombre_tecla(k: int) -> String:
	return Nico.nombre(k)


func nombre_movimiento() -> String:
	if valores.movimiento != PERSONAL:
		return j.nico.rotular_esquema(valores.movimiento)
	return " ".join(valores.teclas.map(nombre_tecla))


func abrir_teclas():
	for control in get_children():
		if control is Control:
			control.visible = control == panel_teclas
	mostrar_teclas()
	teclas_botones[0].grab_focus()


func cerrar_teclas():
	capturando = -1
	capturando_accion = ""
	for control in get_children():
		if control is Control:
			control.visible = control != panel_teclas
	mostrar_ficha(ficha)
	controles.movimiento.grab_focus()


func mostrar_teclas():
	capturando = -1
	capturando_accion = ""
	for i in teclas_botones.size():
		teclas_botones[i].text = nombre_tecla(j.nico.teclas[i])
	for accion in acciones_botones:
		acciones_botones[accion].text = nombre_tecla(valores.acciones[accion])
	for i in esquemas.size():
		var nombre: String = j.nico.rotular_esquema(MOVIMIENTOS[i])
		esquemas[i].text = ("✓  " if valores.movimiento == MOVIMIENTOS[i] else "") + nombre
	ayuda_teclas.text = Copy.t("ajustes.teclas_ayuda")


func escuchar_tecla(i: int):
	mostrar_teclas()
	capturando = i
	teclas_botones[i].text = "…"
	ayuda_teclas.text = Copy.t("ajustes.teclas_pedir")


func escuchar_accion(accion: String):
	mostrar_teclas()
	capturando_accion = accion
	acciones_botones[accion].text = "…"
	ayuda_teclas.text = Copy.t("ajustes.acciones_pedir")


func _input(e: InputEvent):
	if (capturando < 0 and capturando_accion == "") or not is_visible_in_tree():
		return
	var boton_mouse: bool = e is InputEventMouseButton and e.pressed and capturando_accion != ""
	if boton_mouse and Nico.codigo(e) != 0:
		get_viewport().set_input_as_handled()
		asignar_accion(Nico.codigo(e))
		return
	if not e is InputEventKey or not e.pressed:
		return
	get_viewport().set_input_as_handled()
	if e.echo:
		return
	if e.keycode == KEY_ESCAPE:
		mostrar_teclas()
		return
	var k: int = Nico.codigo(e)
	if capturando_accion != "":
		if e.get_modifiers_mask() != 0 and k not in Nico.SUELTAS:
			ayuda_teclas.text = Copy.t("ajustes.acciones_no")
			return
		asignar_accion(k)
		return
	if e.get_modifiers_mask() != 0 or not (k in FLECHAS or (k >= KEY_A and k <= KEY_Z)):
		ayuda_teclas.text = Copy.t("ajustes.teclas_reservada")
		return
	if k in valores.acciones.values():
		ayuda_teclas.text = Copy.t("ajustes.teclas_de_accion", {"accion": nombre_accion(k)})
		return
	var nuevas: Array = j.nico.teclas.duplicate()
	nuevas[capturando] = k
	if not teclas_validas(nuevas):
		ayuda_teclas.text = Copy.t("ajustes.teclas_repetida")
		return
	valores.teclas = nuevas
	cambiar("movimiento", PERSONAL)
	mostrar_teclas()


## Una acción toma la tecla o el botón `k` si nadie más lo usa (ni para caminar ni para otra acción).
func asignar_accion(k: int):
	if not Nico.asignable(k):
		ayuda_teclas.text = Copy.t("ajustes.acciones_no")
		return
	if k in j.nico.teclas or (valores.movimiento == "WASD + ↑↓←→" and k in FLECHAS):
		ayuda_teclas.text = Copy.t("ajustes.acciones_camina")
		return
	for otra in valores.acciones:
		if otra != capturando_accion and valores.acciones[otra] == k:
			ayuda_teclas.text = Copy.t("ajustes.teclas_de_accion", {"accion": nombre_de(otra)})
			return
	var nuevas: Dictionary = valores.acciones.duplicate()
	nuevas[capturando_accion] = k
	cambiar("acciones", nuevas)
	mostrar_teclas()


## Cómo se llama una acción en Ajustes.
func nombre_de(accion: String) -> String:
	match accion:
		"usar":
			return Copy.t("ajustes.accion.usar")
		"tomar":
			return Copy.t("ajustes.accion.tomar")
		"dejar":
			return Copy.t("ajustes.accion.dejar")
		"inspeccionar":
			return Copy.t("ajustes.accion.inspeccionar")
		"girar":
			return Copy.t("ajustes.accion.girar")
		"girar_otro":
			return Copy.t("ajustes.accion.girar_otro")
		"enderezar":
			return Copy.t("ajustes.accion.enderezar")
		"correr":
			return Copy.t("ajustes.accion.correr")
		"celular":
			return Copy.t("ajustes.accion.celular")
		"ronda":
			return Copy.t("ajustes.accion.ronda")
	return accion


func nombre_accion(k: int) -> String:
	for accion in valores.acciones:
		if valores.acciones[accion] == k:
			return nombre_de(accion)
	return ""


func montar_teclas():
	panel_teclas = j.hud.rect(self, Vector2.ZERO, Vector2(1152, 648), Color("#060a0ef5"))
	panel_teclas.mouse_filter = MOUSE_FILTER_STOP
	panel_teclas.hide()
	var marca := get_child_count()
	j.hud.a_maquina(texto(Copy.t("ajustes.teclas_titulo"), 116, 60, 600, 26))
	texto(Copy.t("ajustes.caminar"), 116, 110, 400, 13, COBRE)
	var direcciones := [
		Copy.t("ajustes.avanzar"), Copy.t("ajustes.izquierda"), Copy.t("ajustes.retroceder"), Copy.t("ajustes.derecha")
	]
	for i in direcciones.size():
		texto(direcciones[i], 116, 146 + i * 42, 250, 15)
		teclas_botones.append(boton("", 372, 146 + i * 42, 150, escuchar_tecla.bind(i)))
	texto(Copy.t("ajustes.teclas_esquemas"), 116, 324, 406, 13, GRIS)
	for i in MOVIMIENTOS.size():
		var activar := func():
			cambiar("movimiento", MOVIMIENTOS[i])
			mostrar_teclas()
		esquemas.append(boton("", 116 + i * 138, 360, 130, activar))
	texto(Copy.t("ajustes.acciones"), 600, 110, 432, 13, COBRE)
	var orden := Nico.ACCIONES.keys()
	for i in orden.size():
		var accion: String = orden[i]
		texto(nombre_de(accion), 600, 146 + i * 38, 270, 15)
		acciones_botones[accion] = boton("", 882, 146 + i * 38, 150, escuchar_accion.bind(accion))
		acciones_botones[accion].size.y = 34
	ayuda_teclas = texto("", 116, 420, 406, 14, COBRE)
	ayuda_teclas.size.y = 80
	ayuda_teclas.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ayuda_teclas.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	boton(Copy.t("ajustes.volver_esc"), 822, 542, 210, cerrar_teclas, true)
	# Reusar tema y escala de Ajustes. El panel vive en la misma capa y el foco queda dentro.
	for control in get_children().slice(marca):
		control.reparent(panel_teclas, false)


func restablecer():
	valores = iniciales()
	# Las ayudas vuelven a nombrar cada tecla.
	uso.clear()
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
	mostrar_ficha(ficha)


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


## Muestra una ficha (Sonido, Imagen, Controles o Texto) y deja el foco en su pestaña.
func mostrar_ficha(nombre: String):
	ficha = nombre
	for f in de_ficha:
		for c in de_ficha[f]:
			c.visible = f == nombre
	for f in pestanas:
		var activa: bool = f == nombre
		pestanas[f].set_pressed_no_signal(activa)
		pestanas[f].add_theme_color_override("font_color", COBRE if activa else CREMA)
	if is_visible_in_tree():
		pestanas[nombre].grab_focus()


func refrescar():
	var etiquetas := {
		"Chico": Copy.t("ajustes.chico"),
		"Normal": Copy.t("ajustes.normal"),
		"Grande": Copy.t("ajustes.grande"),
		"Muy grande": Copy.t("ajustes.muy_grande"),
		"Alta": Copy.t("ajustes.alta"),
		"Media": Copy.t("ajustes.media"),
		"Baja": Copy.t("ajustes.baja"),
		"PS2": Copy.t("ajustes.estetica.ps2"),
		"Suave": Copy.t("ajustes.estetica.suave"),
		"Nítida": Copy.t("ajustes.estetica.nitida"),
		"lenta": Copy.t("ajustes.velocidad.lenta"),
		"normal": Copy.t("ajustes.velocidad.normal"),
		"rapida": Copy.t("ajustes.velocidad.rapida"),
		"instante": Copy.t("ajustes.velocidad.instante"),
		"parlantes": Copy.t("ajustes.salida.parlantes"),
		"auriculares": Copy.t("ajustes.salida.auriculares"),
	}
	for clave in controles:
		if clave == "movimiento":
			continue
		var valor = valores[clave]
		if valor is bool:
			controles[clave].text = Copy.t("ajustes.si") if valor else Copy.t("ajustes.no")
			controles[clave].set_pressed_no_signal(valor)
		elif valor is String:
			controles[clave].text = etiquetas.get(valor, valor)
		else:
			controles[clave].set_value_no_signal(valor)
			var unidad := "°" if clave == "campo" else "" if clave == "sensibilidad" else "%"
			cifras[clave].text = str(valor) + unidad
	controles.movimiento.text = Copy.t("ajustes.editar_teclas")
	if resumen_teclas:
		resumen_teclas.text = Copy.t("ajustes.teclas_resumen", {"movimiento": nombre_movimiento()})
	controles.intensidad.editable = valores.balanceo
	controles.intensidad.modulate.a = 1.0 if valores.balanceo else .4
	controles.fondo.editable = valores.subtitulos
	controles.fondo.modulate.a = 1.0 if valores.subtitulos else .4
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
	b.clip_text = true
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


## Un botón que recorre opciones (letra, calidad, estética, velocidad, salida).
func selector(clave: String, t: String, x: int, y: int, ancho: int, opciones: Array, w := 120):
	texto(t, x, y, ancho - w - 6)
	controles[clave] = boton("", x + ancho - w, y, w, ciclar.bind(clave, opciones))


## Una nota gris debajo de un control.
func nota(t: String, x: int, y: int, w: int):
	var l := texto(t, x, y, w, 12, GRIS)
	l.size.y = 44
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP


## Lo que se agrega entre dos llamadas queda en la ficha.
func _a_ficha(nombre: String, desde: int):
	var lista: Array = de_ficha.get(nombre, [])
	for c in get_children().slice(desde):
		if c is Control:
			lista.append(c)
	de_ficha[nombre] = lista


func montar():
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	z_index = 20
	aplicar_pantalla()
	aplicar_estetica()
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
	j.hud.a_maquina(texto(Copy.t("ajustes.ajustes"), 116, 66, 360, 28))
	estado = texto(Copy.t("ajustes.guardado_automatico"), 655, 66, 377, 12, GRIS)
	estado.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	# Pestañas: una ficha por tema, para que cada pantalla tenga pocas cosas.
	for i in FICHAS.size():
		var nombre: String = FICHAS[i]
		var rotulos := [
			Copy.t("ajustes.ficha.sonido"),
			Copy.t("ajustes.ficha.imagen"),
			Copy.t("ajustes.ficha.controles"),
			Copy.t("ajustes.ficha.texto")
		]
		var p := boton(rotulos[i], 116 + i * 184, 112, 176, mostrar_ficha.bind(nombre))
		p.toggle_mode = true
		pestanas[nombre] = p
	for y in [160, 519]:
		j.hud.rect(self, Vector2(116, y), Vector2(916, 1), Color("#3a4341"))
	var marca := get_child_count()
	j.hud.rect(self, Vector2(580, 178), Vector2(1, 320), Color("#3a4341"))
	texto(Copy.t("ajustes.sonido"), 116, 172, 320, 12, COBRE)
	for i in NOMBRES.size():
		barra(j.sonido.CANALES[i], NOMBRES[i], 116, 206 + i * 42, 425, 118)
	interruptor("silencio", Copy.t("ajustes.silenciar_todo"), 116, 462, 425)
	texto(Copy.t("ajustes.escucha"), 619, 172, 410, 12, COBRE)
	selector("salida", Copy.t("ajustes.salida"), 619, 206, 413, SALIDAS, 150)
	nota(Copy.t("ajustes.salida_ayuda"), 619, 248, 413)
	nota(Copy.t("ajustes.ajusta_volumen_probalo"), 619, 312, 413)
	probar = boton("", 619, 360, 220, escuchar)
	_a_ficha("sonido", marca)
	marca = get_child_count()
	j.hud.rect(self, Vector2(580, 178), Vector2(1, 320), Color("#3a4341"))
	texto(Copy.t("ajustes.pantalla"), 116, 172, 320, 12, COBRE)
	barra("brillo", Copy.t("ajustes.brillo"), 116, 206, 425, 173)
	barra("campo", Copy.t("ajustes.campo_vision"), 116, 248, 425, 173)
	selector("calidad", Copy.t("ajustes.calidad"), 116, 290, 425, CALIDADES.keys())
	controles.calidad.tooltip_text = Copy.t("ajustes.calidad_ayuda")
	selector("estetica", Copy.t("ajustes.retro"), 116, 332, 425, ESTETICAS.keys())
	interruptor("lineas", Copy.t("ajustes.lineas"), 116, 374, 425)
	interruptor("pantalla", Copy.t("ajustes.pantalla_completa"), 116, 416, 425)
	texto(Copy.t("ajustes.movimiento_camara"), 619, 172, 410, 12, COBRE)
	interruptor("balanceo", Copy.t("ajustes.balanceo_caminar"), 619, 206, 413)
	barra("intensidad", Copy.t("ajustes.pasos_camara"), 619, 248, 413, 173)
	interruptor("destellos", Copy.t("ajustes.menos_destellos"), 619, 290, 413)
	nota(Copy.t("ajustes.menos_destellos_ayuda"), 619, 332, 413)
	_a_ficha("imagen", marca)
	marca = get_child_count()
	j.hud.rect(self, Vector2(580, 178), Vector2(1, 320), Color("#3a4341"))
	texto(Copy.t("ajustes.mouse"), 116, 172, 320, 12, COBRE)
	barra("sensibilidad", Copy.t("ajustes.sensibilidad"), 116, 206, 425, 173)
	interruptor("invertir_y", Copy.t("ajustes.invertir_y"), 116, 248, 425)
	barra("suavizado", Copy.t("ajustes.suavizado"), 116, 290, 425, 173)
	texto(Copy.t("ajustes.teclado"), 619, 172, 410, 12, COBRE)
	resumen_teclas = texto("", 619, 206, 413, 14)
	resumen_teclas.size.y = 120
	resumen_teclas.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	resumen_teclas.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	controles["movimiento"] = boton("", 619, 340, 220, abrir_teclas)
	_a_ficha("controles", marca)
	marca = get_child_count()
	j.hud.rect(self, Vector2(580, 178), Vector2(1, 320), Color("#3a4341"))
	texto(Copy.t("ajustes.lectura"), 116, 172, 320, 12, COBRE)
	selector("letra", Copy.t("ajustes.tamano_texto"), 116, 206, 425, j.hud.ESCALAS.keys())
	selector("velocidad", Copy.t("ajustes.velocidad"), 116, 248, 425, VELOCIDADES.keys())
	interruptor("subtitulos", Copy.t("ajustes.subtitulos"), 116, 290, 425)
	barra("fondo", Copy.t("ajustes.fondo"), 116, 332, 425, 173)
	nota(Copy.t("ajustes.subtitulos_ayuda"), 116, 374, 425)
	texto(Copy.t("ajustes.oido"), 619, 172, 410, 12, COBRE)
	interruptor("rotulos", Copy.t("ajustes.rotulos"), 619, 206, 413)
	nota(Copy.t("ajustes.rotulos_ayuda"), 619, 248, 413)
	_a_ficha("texto", marca)
	boton(Copy.t("ajustes.restablecer"), 116, 542, 176, restablecer)
	boton(Copy.t("ajustes.volver_esc"), 822, 542, 210, cerrar, true)
	montar_teclas()
	refrescar()
	mostrar_ficha("sonido")
