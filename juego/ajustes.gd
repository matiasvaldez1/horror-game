extends Control
const Copy = preload("res://copy.gd")
const Nico = preload("res://nico.gd")
const Aspecto = preload("res://aspecto.gd")  # gancho de aspecto.gd: los looks del selector
## Las preferencias se aplican antes de que empiecen los bucles de ambiente.
const ARCHIVO := "user://ajustes.cfg"
const INICIAL := {
	"Master": 75,
	"Ambiente": 60,
	"Radio": 50,
	"Efectos": 80,
	"Pasos": 65,
	"Alertas": 60,
	"Musica": 70,
	"sensibilidad": 23,
	"campo": 65,
	"brillo": 50,
	"calibrado": false,
	# La versión del aviso de contenido que ya se vio: con una menor que la actual vuelve a aparecer.
	"aviso_version": 0,
	"lineas": false,
	"movimiento": "WASD",
	"teclas": [KEY_W, KEY_A, KEY_S, KEY_D],
	"acciones": Nico.ACCIONES,
	"invertir_y": false,
	"guias": true,
	"suavizado": 0,
	"intensidad": 100,
	"balanceo": true,
	"destellos": false,
	"estetica": "PS2",
	"aspecto": Aspecto.POR_DEFECTO,  # gancho de aspecto.gd: el look elegido
	"filtro": Aspecto.INTENSIDAD,  # gancho de aspecto.gd: intensidad del filtro final
	"aspecto_serie": Aspecto.SERIE,  # gancho de aspecto.gd: con qué look de fábrica se guardó
	"pantalla": false,
	"silencio": false,
	"salida": "parlantes",
	"letra": "Normal",
	"subtitulos": true,
	"fondo": 0,
	"velocidad": "normal",
	"rotulos": false,
	"calidad": "Alta",
	# gancho de equipo.gd: la calidad automática y las filas de la ficha Equipo
	"automatica": true,
	"escala": "auto",
	"fps": "auto",
	"vsync": true,
	"dinamica": "auto"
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
	Copy.t("ajustes.alertas"),
	Copy.t("ajustes.musica")
]
const MOVIMIENTOS := ["WASD", "WASD + IJKL", "WASD + ↑↓←→"]
const PERSONAL := "personal"
const FLECHAS := {KEY_UP: "↑", KEY_LEFT: "←", KEY_DOWN: "↓", KEY_RIGHT: "→"}
## Las fichas de Ajustes, en orden. Cada control pertenece a una. La de equipo es un gancho de equipo.gd.
const FICHAS := ["sonido", "imagen", "equipo", "controles", "texto"]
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
const Estilo = preload("res://menu_estilo.gd")
## Lo que se puede tocar, lo elegido y las notas: el hueso de la portada en tres intensidades.
const MEDIO := Color(0.902, 0.875, 0.824, .74)
const BLANCO := Estilo.HUESO
const GRIS := Estilo.TENUE
var fondo_velo: Control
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
## gancho de equipo.gd: mide el equipo y decide calidad, escala, suavizado, sombras y tope de cuadros.
var equipo = preload("res://equipo.gd").new()


func cargar(juego):
	j = juego
	equipo.montar(self)  # gancho de equipo.gd
	hide()
	if j.prueba:
		persistir = false
		return
	# Con Ajustes abierto, entrar o salir de pantalla completa desde el sistema se ve enseguida.
	j.get_window().size_changed.connect(al_cambiar_ventana)
	archivo = j.get_tree().get_meta(&"tn_archivo_ajustes", ARCHIVO)
	persistir = j.get_tree().get_script() == null or j.get_tree().has_meta(&"tn_archivo_ajustes")
	leer(archivo)
	equipo.leer(archivo)  # gancho de equipo.gd: la sección [equipo] y lo que quedó en automático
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
	# gancho de aspecto.gd: un archivo guardado con el look de fábrica anterior pasa al nuevo, una vez.
	if int(cfg.get_value("ajustes", "aspecto_serie", 1)) < Aspecto.SERIE:
		valores.aspecto = Aspecto.POR_DEFECTO
	valores.aspecto_serie = Aspecto.SERIE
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
	# Los nombres de las integradas nuevas varían entre controladores.
	if (
		OS.get_name() == "Windows"
		and (
			RenderingServer.get_video_adapter_type()
			in [RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU, RenderingDevice.DEVICE_TYPE_CPU]
		)
	):
		return "Baja"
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
	equipo.inicial(v)  # gancho de equipo.gd: la calidad del perfil de este equipo
	return v


## Cambia la calidad gráfica sin guardar (la medición de rendimiento la fuerza así).
func calidad(nombre: String):
	if nombre in CALIDADES:
		valores.calidad = nombre
		equipo.aplicar()  # gancho de equipo.gd: antes, j.aplicar_calidad(CALIDADES[nombre])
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
	hud.refrescar_atajo()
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
	equipo.aplicar()  # gancho de equipo.gd: el único lugar donde se decide la calidad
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
	equipo.guardar(cfg)  # gancho de equipo.gd: la sección [equipo]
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
	if clave == "calidad":  # gancho de equipo.gd: «Automática» entra en la vuelta
		equipo.ciclar_calidad()
		return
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
			control.visible = control == panel_teclas or control == fondo_velo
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
	if not is_visible_in_tree():
		return
	if capturando < 0 and capturando_accion == "":
		# En las pestañas las flechas eligen ficha. Dentro, cada barra usa sus propias flechas.
		if e is InputEventKey and e.pressed and e.keycode in [KEY_LEFT, KEY_RIGHT]:
			var indice := pestanas.values().find(get_viewport().gui_get_focus_owner())
			if indice >= 0:
				var salto := 1 if e.keycode == KEY_RIGHT else -1
				mostrar_ficha(FICHAS[posmod(indice + salto, FICHAS.size())])
				get_viewport().set_input_as_handled()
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
	panel_teclas = j.hud.rect(self, Vector2.ZERO, Vector2(1152, 648), Color.TRANSPARENT)
	panel_teclas.mouse_filter = MOUSE_FILTER_STOP
	panel_teclas.hide()
	var marca := get_child_count()
	texto(Copy.t("ajustes.teclas_titulo"), 80, 72, 600, 32, BLANCO, Estilo.serif(480, 2))
	texto(Copy.t("ajustes.caminar"), 80, 121, 400, 13, MEDIO)
	var direcciones := [
		Copy.t("ajustes.avanzar"), Copy.t("ajustes.izquierda"), Copy.t("ajustes.retroceder"), Copy.t("ajustes.derecha")
	]
	for i in direcciones.size():
		texto(direcciones[i], 80, 160 + i * 42, 250, 15)
		teclas_botones.append(boton("", 365, 160 + i * 42, 150, escuchar_tecla.bind(i)))
	texto(Copy.t("ajustes.teclas_esquemas"), 80, 337, 465, 13, GRIS)
	for i in MOVIMIENTOS.size():
		var activar := func():
			cambiar("movimiento", MOVIMIENTOS[i])
			mostrar_teclas()
		var esquema := boton("", 80 + i * 160, 377, 150, activar)
		j.hud.medida(esquema, 12)
		esquemas.append(esquema)
	texto(Copy.t("ajustes.acciones"), 555, 121, 490, 13, MEDIO)
	var orden := Nico.ACCIONES.keys()
	for i in orden.size():
		var accion: String = orden[i]
		texto(nombre_de(accion), 555, 160 + i * 37, 338, 14)
		acciones_botones[accion] = boton("", 922, 160 + i * 37, 155, escuchar_accion.bind(accion))
		acciones_botones[accion].size.y = 34
	ayuda_teclas = texto("", 80, 436, 465, 14, MEDIO)
	ayuda_teclas.size.y = 100
	ayuda_teclas.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ayuda_teclas.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	boton(Copy.t("ajustes.volver_esc"), 893, 542, 175, cerrar_teclas, true)
	# Reusar tema y escala de Ajustes. El panel vive en la misma capa y el foco queda dentro.
	for control in get_children().slice(marca):
		control.reparent(panel_teclas, false)


func restablecer():
	# El aviso de contenido ya visto no es una preferencia: restablecer no lo trae de vuelta.
	var aviso_visto: int = valores.aviso_version
	valores = iniciales()
	valores.aviso_version = aviso_visto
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
	# La misma cámara cubre las fichas y el editor. Tomar la hora al entrar en pausa.
	for anterior in fondo_velo.get_children():
		anterior.queue_free()
	Estilo.fondo(fondo_velo, true)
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
		pestanas[f].add_theme_color_override("font_color", BLANCO if activa else GRIS)
	for control in de_ficha[nombre]:
		if control.focus_mode == FOCUS_ALL:
			for p in pestanas.values():
				p.focus_neighbor_bottom = p.get_path_to(control)
			control.focus_neighbor_top = control.get_path_to(pestanas[nombre])
			break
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
	etiquetas.merge(Aspecto.etiquetas())  # gancho de aspecto.gd: los nombres de los looks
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
	equipo.refrescar()  # gancho de equipo.gd: las filas con «Automática» y el resumen del equipo


func escuchar():
	muestra.stop()
	muestra.bus = canal_prueba
	muestra.play()


func texto(t: String, x: int, y: int, w: int, tam := 15, color := BLANCO, letra: Font = Estilo.LETRA) -> Label:
	var l: Label = j.hud.rotulo(self, t, Vector2(x, y), Vector2(w, 38), tam)
	l.add_theme_font_override("font", letra)
	l.add_theme_constant_override("outline_size", 0)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = MOUSE_FILTER_IGNORE
	return l


func boton(t: String, x: int, y: int, w: int, accion: Callable, principal := false) -> Button:
	var b := Button.new()
	b.text = t
	b.position = Vector2(x, y)
	b.size = Vector2(w, 38)
	b.clip_text = true
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	Estilo.plano(b, Estilo.serif(500) if principal else Estilo.LETRA)
	j.hud.medida(b, 18 if principal else 15)
	b.add_theme_color_override("font_color", MEDIO)
	add_child(b)
	b.focus_entered.connect(func(): j.hud.sonar_menu("menu_mover"))
	b.pressed.connect(func(): j.hud.sonar_menu("menu_elegir"))
	b.pressed.connect(accion)
	return b


func barra(clave: String, t: String, x: int, y: int, ancho: int, margen: int):
	texto(t, x, y, margen)
	var numero := texto("", x + ancho - 52, y, 52, 14, GRIS)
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
	Estilo.barra(b)
	b.focus_entered.connect(func(): j.hud.sonar_menu("menu_mover"))
	add_child(b)
	controles[clave] = b
	b.value_changed.connect(func(v): cambiar(clave, roundi(v)))


func interruptor(clave: String, t: String, x: int, y: int, ancho: int):
	texto(t, x, y, ancho - 170)
	# La pantalla completa se lee de la ventana antes de invertirla: pudo cambiar desde el sistema.
	var alternar := func():
		if clave == "pantalla":
			leer_pantalla()
		cambiar(clave, not valores[clave])
	var b := boton("", x + ancho - 150, y, 150, alternar)
	b.toggle_mode = true
	controles[clave] = b


## Un botón que recorre opciones (letra, calidad, estética, velocidad, salida).
func selector(clave: String, t: String, x: int, y: int, ancho: int, opciones: Array, w := 150):
	texto(t, x, y, ancho - w - 6)
	controles[clave] = boton("", x + ancho - w, y, w, ciclar.bind(clave, opciones))


## Una nota gris debajo de un control.
func nota(t: String, x: int, y: int, w: int):
	var l := texto("", x, y, w, 12, GRIS)
	l.size.y = 84
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.text = t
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
	fondo_velo = Control.new()
	add_child(fondo_velo)
	fondo_velo.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	fondo_velo.mouse_filter = MOUSE_FILTER_IGNORE
	texto(Copy.t("ajustes.ajustes"), 80, 72, 480, 32, BLANCO, Estilo.serif(480, 2))
	estado = texto(Copy.t("ajustes.guardado_automatico"), 655, 80, 413, 12, GRIS)
	estado.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	# Pestañas: una ficha por tema, para que cada pantalla tenga pocas cosas.
	for i in FICHAS.size():
		var nombre: String = FICHAS[i]
		var rotulos := [
			Copy.t("ajustes.ficha.sonido"),
			Copy.t("ajustes.ficha.imagen"),
			Copy.t("ajustes.ficha.equipo"),  # gancho de equipo.gd
			Copy.t("ajustes.ficha.controles"),
			Copy.t("ajustes.ficha.texto")
		]
		var p := boton(rotulos[i], 80 + i * 150, 124, 132, mostrar_ficha.bind(nombre))
		p.toggle_mode = true
		p.add_theme_font_override("font", Estilo.serif(500))
		j.hud.medida(p, 19)
		var marca_activa := StyleBoxFlat.new()
		marca_activa.draw_center = false
		marca_activa.border_width_bottom = 1
		marca_activa.border_color = Color(BLANCO, .7)
		p.add_theme_stylebox_override("pressed", marca_activa)
		p.add_theme_stylebox_override("hover_pressed", marca_activa)
		pestanas[nombre] = p
	var marca := get_child_count()
	pestanas.sonido.accessibility_name = Copy.t("ajustes.sonido")
	for i in NOMBRES.size():
		barra(j.sonido.CANALES[i], NOMBRES[i], 80, 206 + i * 36, 460, 135)
	interruptor("silencio", Copy.t("ajustes.silenciar_todo"), 80, 462, 460)
	texto(Copy.t("ajustes.escucha"), 619, 172, 410, 12, GRIS)
	selector("salida", Copy.t("ajustes.salida"), 619, 206, 449, SALIDAS, 150)
	nota(Copy.t("ajustes.salida_ayuda"), 619, 248, 449)
	nota(Copy.t("ajustes.ajusta_volumen_probalo"), 619, 320, 449)
	probar = boton("", 619, 382, 260, escuchar)
	_a_ficha("sonido", marca)
	marca = get_child_count()
	texto(Copy.t("ajustes.pantalla"), 80, 172, 320, 12, GRIS)
	barra("brillo", Copy.t("ajustes.brillo"), 80, 206, 460, 195)
	barra("campo", Copy.t("ajustes.campo_vision"), 80, 248, 460, 195)
	selector("calidad", Copy.t("ajustes.calidad"), 80, 290, 460, CALIDADES.keys())
	controles.calidad.tooltip_text = Copy.t("ajustes.calidad_ayuda")
	selector("estetica", Copy.t("ajustes.retro"), 80, 332, 460, ESTETICAS.keys())
	interruptor("lineas", Copy.t("ajustes.lineas"), 80, 374, 460)
	interruptor("pantalla", Copy.t("ajustes.pantalla_completa"), 80, 416, 460)
	selector("aspecto", Copy.t("ajustes.aspecto"), 80, 458, 460, Aspecto.LOOKS.keys())  # gancho de aspecto.gd
	barra("filtro", Copy.t("ajustes.aspecto_intensidad"), 80, 500, 460, 195)  # gancho de aspecto.gd
	texto(Copy.t("ajustes.movimiento_camara"), 619, 172, 410, 12, GRIS)
	interruptor("balanceo", Copy.t("ajustes.balanceo_caminar"), 619, 206, 449)
	barra("intensidad", Copy.t("ajustes.pasos_camara"), 619, 248, 449, 267)
	interruptor("destellos", Copy.t("ajustes.menos_destellos"), 619, 290, 449)
	nota(Copy.t("ajustes.menos_destellos_ayuda"), 619, 332, 449)
	_a_ficha("imagen", marca)
	marca = get_child_count()
	equipo.montar_ficha()  # gancho de equipo.gd: escala, tope de cuadros, vsync, resolución dinámica y Detectar
	_a_ficha("equipo", marca)
	marca = get_child_count()
	texto(Copy.t("ajustes.mouse"), 80, 172, 320, 12, GRIS)
	barra("sensibilidad", Copy.t("ajustes.sensibilidad"), 80, 206, 460, 195)
	interruptor("invertir_y", Copy.t("ajustes.invertir_y"), 80, 248, 460)
	barra("suavizado", Copy.t("ajustes.suavizado"), 80, 290, 460, 195)
	interruptor("guias", Copy.t("ajustes.guias"), 80, 365, 460)
	nota(Copy.t("ajustes.guias_ayuda"), 80, 407, 460)
	texto(Copy.t("ajustes.teclado"), 619, 172, 410, 12, GRIS)
	resumen_teclas = texto("", 619, 206, 449, 13)
	resumen_teclas.size.y = 155
	resumen_teclas.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	resumen_teclas.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	controles["movimiento"] = boton("", 619, 405, 240, abrir_teclas)
	_a_ficha("controles", marca)
	marca = get_child_count()
	texto(Copy.t("ajustes.lectura"), 80, 172, 320, 12, GRIS)
	selector("letra", Copy.t("ajustes.tamano_texto"), 80, 206, 460, j.hud.ESCALAS.keys())
	selector("velocidad", Copy.t("ajustes.velocidad"), 80, 248, 460, VELOCIDADES.keys())
	interruptor("subtitulos", Copy.t("ajustes.subtitulos"), 80, 290, 460)
	barra("fondo", Copy.t("ajustes.fondo"), 80, 332, 460, 195)
	nota(Copy.t("ajustes.subtitulos_ayuda"), 80, 374, 460)
	texto(Copy.t("ajustes.oido"), 619, 172, 410, 12, GRIS)
	interruptor("rotulos", Copy.t("ajustes.rotulos"), 619, 206, 449)
	nota(Copy.t("ajustes.rotulos_ayuda"), 619, 248, 449)
	_a_ficha("texto", marca)
	boton(Copy.t("ajustes.restablecer"), 80, 542, 176, restablecer)
	boton(Copy.t("ajustes.volver_esc"), 893, 542, 175, cerrar, true)
	montar_teclas()
	refrescar()
	mostrar_ficha("sonido")
