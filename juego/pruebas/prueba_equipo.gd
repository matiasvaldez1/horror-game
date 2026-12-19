extends SceneTree
## Ajustes según el equipo (equipo.gd): equipos simulados, persistencia, lo elegido a mano y la
## resolución dinámica con tiempos de cuadro inventados. Sin ventana no se mide de verdad: la medición la
## hace un medidor falso con los milisegundos de cada perfil. La de verdad la corre medicion/medir_equipo.gd.
var fallos := 0
var j
var archivo := "user://prueba_equipo_%s.cfg" % OS.get_process_id()

## Equipos simulados: lo que diría el sistema y lo que tardaría la vista pesada con cada perfil.
const RAPIDO := {
	"placa": "NVIDIA GeForce RTX 3060", "fabricante": "NVIDIA", "procesador": "Ryzen 5 5600", "nucleos": 12
}
const MEDIO := {
	"placa": "Intel(R) Iris(R) Xe Graphics", "fabricante": "Intel", "procesador": "Core i5-1135G7", "nucleos": 8
}
const LENTO := {
	"placa": "Intel(R) HD Graphics 4000", "fabricante": "Intel", "procesador": "Core i3-3217U", "nucleos": 4
}
const SIN_DATOS := {"placa": "", "fabricante": "", "procesador": "", "nucleos": 0, "memoria_mb": 0}


func _initialize():
	set_meta(&"tn_partida", "user://qa_equipo_%d.cfg" % OS.get_process_id())
	set_meta(&"tn_archivo_ajustes", archivo)
	set_meta(&"tn_equipo", LENTO.merged({"memoria_mb": 8192}))
	call_deferred("ejecutar")


func verificar(ok: bool, detalle: String):
	if not ok:
		fallos += 1
		printerr("FALLÓ ", detalle)


func escena():
	change_scene_to_file("res://turno.tscn")
	await scene_changed
	await process_frame
	await physics_frame
	j = current_scene


## Un equipo con sus datos completos, como los devuelve inventario().
func maquina(base: Dictionary, extra := {}) -> Dictionary:
	var m := {"memoria_mb": 16384, "video_mb": -1, "sin_ventana": false}
	m.merge(base, true)
	m.merge(extra, true)
	return m


## Un medidor falso: los milisegundos de cada perfil, y cuáles pidió.
func medidor(ms: Dictionary, pedidos: Array) -> Callable:
	return func(nombre: String) -> float:
		pedidos.append(nombre)
		return ms.get(nombre, -1.0)


## Cuadros de `ms` milisegundos durante `segundos` de juego.
func correr(e, ms: float, segundos: float):
	var n := int(segundos * 1000.0 / ms)
	for i in n:
		e.cuadro(ms)


## Un equipo cuyo cuadro depende de la vista: `fijo` ms de procesador y `pixeles` ms a escala entera. Con
## `piso` el cuadro nunca dura menos (sincronización vertical). Devuelve cuántas veces cambió la escala.
func simular(e, fijo: float, pixeles: float, segundos: float, piso := 0.0) -> int:
	var antes: int = e.cambios
	var t := 0.0
	while t < segundos * 1000.0:
		var f: float = e.ESCALONES[e.escalon]
		var ms := maxf(fijo + pixeles * f * f, piso)
		e.cuadro(ms)
		t += ms
	return e.cambios - antes


func decisiones(e):
	var pedidos := []
	# Rápido: la primera medida pasa y no hay nada más arriba.
	var r: Dictionary = await e.elegir(maquina(RAPIDO), medidor({"Alta": 3.1}, pedidos))
	verificar(r.perfil == "Alta" and r.fps == 0 and pedidos == ["Alta"], "equipo rápido: " + str(r) + str(pedidos))
	# Medio con placa dedicada: Alta no entra, Media sí.
	pedidos.clear()
	r = await e.elegir(maquina(RAPIDO), medidor({"Alta": 15.0, "Media": 10.5}, pedidos))
	verificar(r.perfil == "Media" and r.fps == 60 and pedidos == ["Alta", "Media"], "placa dedicada justa: " + str(r))
	# Medio con integrada: arranca en Baja por el nombre, le sobra y sube a Media; Media no sobra y ahí queda.
	pedidos.clear()
	r = await e.elegir(maquina(MEDIO), medidor({"Baja": 6.0, "Media": 9.5, "Alta": 15.0}, pedidos))
	verificar(r.perfil == "Media" and pedidos == ["Baja", "Media"], "integrada buena: " + str(r) + str(pedidos))
	# Una integrada a la que le sobra en todo llega a Alta.
	pedidos.clear()
	r = await e.elegir(maquina(MEDIO), medidor({"Baja": 3.0, "Media": 4.0, "Alta": 5.5}, pedidos))
	verificar(r.perfil == "Alta" and pedidos == ["Baja", "Media", "Alta"], "integrada rápida: " + str(r))
	# Una integrada que pasa Baja sin que le sobre no prueba nada más caro.
	pedidos.clear()
	r = await e.elegir(maquina(MEDIO), medidor({"Baja": 10.0, "Media": 11.0}, pedidos))
	verificar(r.perfil == "Baja" and pedidos == ["Baja"], "integrada justa: " + str(r) + str(pedidos))
	# Lento: Baja no entra, Mínima sí.
	pedidos.clear()
	r = await e.elegir(maquina(LENTO), medidor({"Baja": 21.0, "Mínima": 11.5}, pedidos))
	verificar(r.perfil == "Mínima" and r.fps == 60 and pedidos == ["Baja", "Mínima"], "equipo lento: " + str(r))
	# Muy lento: ni Mínima llega; treinta cuadros parejos.
	r = await e.elegir(maquina(LENTO), medidor({"Baja": 45.0, "Mínima": 31.0}, []))
	verificar(r.perfil == "Mínima" and r.fps == 30, "equipo muy lento: " + str(r))
	# Cuello en el procesador: Mínima casi no mejora a Baja. Queda Baja, con treinta cuadros si hace falta.
	r = await e.elegir(maquina(LENTO), medidor({"Baja": 30.0, "Mínima": 29.0}, []))
	verificar(r.perfil == "Baja" and r.fps == 30, "achicar no ayuda y va lento: " + str(r))
	r = await e.elegir(maquina(LENTO), medidor({"Baja": 14.0, "Mínima": 13.5}, []))
	verificar(r.perfil == "Baja" and r.fps == 60, "achicar no ayuda: " + str(r))
	# Sin datos del adaptador: arranca en Media y la medición manda para los dos lados.
	verificar(e.clase(maquina(SIN_DATOS)) == "desconocida", "placa sin nombre")
	verificar(e.por_nombre(maquina(SIN_DATOS)) == "Media", "sin datos y sin medir: Media")
	verificar(e.por_nombre(maquina(SIN_DATOS, {"sin_ventana": true})) == "Alta", "sin ventana: el juego como se diseñó")
	pedidos.clear()
	r = await e.elegir(maquina(SIN_DATOS), medidor({"Media": 5.0, "Alta": 8.0}, pedidos))
	verificar(r.perfil == "Alta" and pedidos == ["Media", "Alta"], "sin datos, rápido: " + str(r) + str(pedidos))
	r = await e.elegir(maquina(SIN_DATOS), medidor({"Media": 14.0, "Baja": 10.0}, []))
	verificar(r.perfil == "Baja", "sin datos, lento: " + str(r))
	# Sin datos y sin poder medir (la ventana no dibujó): queda Media y nada medido.
	r = await e.elegir(maquina(SIN_DATOS), medidor({}, []))
	verificar(r.perfil == "Media" and r.ms.is_empty(), "sin datos y medición inválida: " + str(r))
	r = await e.elegir(maquina(SIN_DATOS), Callable())
	verificar(r.perfil == "Media" and r.ms.is_empty(), "sin medidor")
	# Se acabó el tiempo a mitad de camino: el de abajo del último que no pasó, sin medirlo.
	pedidos.clear()
	r = await e.elegir(maquina(RAPIDO), medidor({"Alta": 30.0, "Media": 22.0}, pedidos))
	verificar(pedidos == ["Alta", "Baja"], "Media no puede pasar si Alta tarda 30 ms: no se mide " + str(pedidos))
	verificar(r.perfil == "Baja" and not r.ms.has("Baja"), "sin tiempo para medir el siguiente: " + str(r))
	# Vsync forzado por el controlador: clavado en 60 Hz pasa justo; perder un refresco, no.
	var sesenta := 1000.0 / 60.0
	verificar(
		e.corregir(16.7, sesenta) == e.holgura and e.corregir(16.2, sesenta) == e.holgura, "clavado en 60 Hz pasa"
	)
	verificar(e.corregir(33.4, sesenta) == 33.4 and e.corregir(22.0, sesenta) == 22.0, "perder un refresco no pasa")
	verificar(
		e.corregir(8.3, 1000.0 / 120.0) == 8.3 and e.corregir(5.0, sesenta) == 5.0, "lo que pasa queda como se midió"
	)
	verificar(e.corregir(33.3, 1000.0 / 30.0) == 33.3, "una pantalla de 30 Hz no regala nada")
	verificar(e.corregir(16.7, 0.0) == 16.7, "con el cuadro suelto 16,7 ms son 16,7 ms")
	# Topes que la medición no levanta: render por software, dos núcleos, integrada con poca memoria.
	var soft := maquina({"placa": "llvmpipe (LLVM 15.0.7, 256 bits)", "fabricante": "Mesa", "nucleos": 8})
	verificar(e.clase(soft) == "software" and e.por_nombre(soft) == "Mínima", "render por software")
	r = await e.elegir(soft, medidor({"Mínima": 4.0, "Baja": 5.0, "Media": 5.0, "Alta": 5.0}, []))
	verificar(r.perfil == "Baja", "el software no pasa de Baja: " + str(r))
	r = await e.elegir(maquina(RAPIDO, {"nucleos": 2}), medidor({"Baja": 3.0, "Media": 3.0, "Alta": 3.0}, []))
	verificar(r.perfil == "Baja", "dos núcleos no pasan de Baja: " + str(r))
	verificar(e.tope(maquina(MEDIO, {"memoria_mb": 4096})) == "Baja", "integrada con 4 GB")
	verificar(e.tope(maquina(MEDIO)) == "Alta" and e.tope(maquina(RAPIDO)) == "Alta", "sin tope")
	# Nombres de placas.
	var dedicadas := ["Apple M4 Pro", "AMD Radeon RX 580", "Intel(R) Arc(TM) A750 Graphics", "NVIDIA GeForce GTX 1050"]
	dedicadas.append_array(["AMD Radeon HD 7770", "Intel(R) Arc(TM) B580 Graphics"])
	for nombre in dedicadas:
		verificar(e.clase({"placa": nombre}) == "dedicada", "dedicada: " + nombre)
	var integradas := ["Intel(R) UHD Graphics 620", "AMD Radeon(TM) Graphics", "AMD Radeon Vega 8", "VMware SVGA 3D"]
	integradas.append_array(["Intel(R) Arc(TM) Graphics", "Intel(R) Arc(TM) 140V GPU", "AMD Radeon 780M Graphics"])
	integradas.append_array(["AMD Radeon(TM) 760M", "AMD Radeon HD 7660D"])
	for nombre in integradas:
		verificar(e.clase({"placa": nombre}) == "integrada", "integrada: " + nombre)
	verificar(e.clase({"placa": "ANGLE (Microsoft Basic Render Driver)"}) == "software", "controlador básico")
	# Cada perfil es una fila de CALIDADES con lo suyo encima.
	var alta: Dictionary = e.completo("Alta")
	var minima: Dictionary = e.completo("Mínima")
	verificar(
		alta.msaa == Viewport.MSAA_4X and alta.sombras and alta.escala == 1.0 and not alta.dinamica, "perfil Alta"
	)
	verificar(
		(
			minima.calidad == "Baja"
			and minima.msaa == Viewport.MSAA_DISABLED
			and not minima.sombras
			and minima.escala == .6
			and minima.pasto < e.completo("Baja").pasto
			and minima.dinamica
		),
		"perfil Mínima"
	)
	for nombre in e.PERFILES:
		verificar(j.ajustes.CALIDADES.has(e.PERFILES[nombre].calidad), "calidad de base de " + nombre)


func dinamica(e, a):
	a.cambiar("dinamica", "si")
	a.cambiar("escala", "100")
	a.cambiar("fps", "60")
	var avisos := []
	var anotar := func(t: Vector2i): avisos.append(t)
	e.vista_cambiada.connect(anotar)
	verificar(e.escalon == 0 and j.vista.size == Vector2i(576, 324), "dinámica: arranca entera")
	verificar(is_equal_approx(e.presupuesto(), 1000.0 / 60.0), "presupuesto de 60 cuadros")
	# Un equipo al que le sobra no toca nada.
	verificar(simular(e, 3.0, 5.0, 120.0) == 0 and e.escalon == 0, "con el cuadro holgado no cambia")
	# Dos segundos pasados no alcanzan; un tirón suelto tampoco.
	correr(e, 24.0, 2.0)
	correr(e, 8.0, 2.0)
	e.cuadro(900.0)
	correr(e, 24.0, 2.0)
	correr(e, 8.0, 2.0)
	verificar(e.escalon == 0, "dos segundos lentos o un tirón no bajan la escala")
	# Cuello en la placa: 6 ms fijos y 18 por los píxeles. Entera 24 ms, a .85 19 ms, a .72 15,3 ms.
	var cambios := simular(e, 6.0, 18.0, 3.6)
	verificar(e.escalon == 1 and cambios == 1, "tres segundos pasados bajan un escalón: %d" % e.escalon)
	verificar(j.vista.size == Vector2i(490, 275) and avisos.back() == j.vista.size, "la vista y la señal siguen")
	simular(e, 6.0, 18.0, 8.0)
	verificar(e.escalon == 2 and j.vista.size == Vector2i(415, 233), "sigue pasado: otro escalón")
	# Ahí queda dentro del presupuesto sin que sobre: prueba subir cada vez más espaciado y vuelve.
	var en_diez := simular(e, 6.0, 18.0, 600.0)
	verificar(e.escalon == 2 or e.escalon == 1, "se estabiliza cerca del escalón que cumple")
	verificar(en_diez <= 12, "no oscila: %d cambios en diez minutos" % en_diez)
	var despues := simular(e, 6.0, 18.0, 600.0)
	verificar(
		despues <= 6, "cada prueba fallida espacia la siguiente: %d cambios en los diez minutos que siguen" % despues
	)
	# La escena se alivia (3 ms fijos y 8 de píxeles): sobra y vuelve a la escala entera.
	simular(e, 3.0, 8.0, 240.0)
	verificar(e.escalon == 0 and j.vista.size == Vector2i(576, 324), "cuando sobra vuelve a subir: %d" % e.escalon)
	# Cuello en el procesador: achicar no cambia nada. Baja una vez, ve que no sirvió y vuelve.
	a.cambiar("dinamica", "no")
	a.cambiar("dinamica", "si")
	cambios = simular(e, 25.0, 0.0, 30.0)
	verificar(e.escalon == 0 and cambios == 2, "si achicar no alivia, vuelve: %d cambios" % cambios)
	cambios = simular(e, 25.0, 0.0, 600.0)
	verificar(cambios <= 8 and e.escalon <= 1, "y deja de insistir: %d cambios en diez minutos" % cambios)
	# Con sincronización vertical el cuadro nunca dura menos de 16,7 ms: igual baja, y prueba subir.
	a.cambiar("dinamica", "no")
	a.cambiar("dinamica", "si")
	simular(e, 6.0, 30.0, 30.0, 16.7)
	verificar(e.escalon >= 2, "con vsync también baja: %d" % e.escalon)
	var bajo: int = e.escalon
	simular(e, 3.0, 6.0, 120.0, 16.7)
	verificar(e.escalon < bajo, "con vsync prueba subir cuando deja de pasarse: %d" % e.escalon)
	# Con el tope en 30 el presupuesto es el doble.
	a.cambiar("fps", "30")
	verificar(is_equal_approx(e.presupuesto(), 1000.0 / 30.0), "presupuesto de 30 cuadros")
	a.cambiar("dinamica", "no")
	a.cambiar("dinamica", "si")
	verificar(simular(e, 6.0, 18.0, 60.0) == 0, "24 ms entran en el presupuesto de 30 cuadros")
	# Nunca por debajo de la mitad de la vista, ni con la escala al 50 %.
	a.cambiar("escala", "50")
	simular(e, 20.0, 60.0, 60.0)
	verificar(j.vista.size == Vector2i(288, 162), "la vista no baja de 288x162: " + str(j.vista.size))
	# Apagada vuelve a la escala elegida y no escucha más.
	a.cambiar("escala", "100")
	a.cambiar("dinamica", "no")
	verificar(e.escalon == 0 and j.vista.size == Vector2i(576, 324), "apagada vuelve a la escala entera")
	verificar(simular(e, 6.0, 18.0, 30.0) == 0, "apagada no cambia nada")
	e.vista_cambiada.disconnect(anotar)
	a.cambiar("dinamica", "auto")
	a.cambiar("escala", "auto")
	a.cambiar("fps", "auto")


func ejecutar():
	await escena()
	var a = j.ajustes
	var e = a.equipo
	# Instalación nueva, sin medir (sin ventana no se puede): todo en automático, perfil por el nombre.
	verificar(e.a == a and j.ajustes.equipo.get_parent() == a, "equipo cuelga de ajustes")
	verificar(not e.puede_medir() and not e.medido(), "sin ventana no mide")
	verificar(
		(
			a.valores.automatica
			and a.valores.escala == "auto"
			and a.valores.fps == "auto"
			and a.valores.dinamica == "auto"
		),
		"instalación nueva: todo en automático"
	)
	verificar(e.datos.placa == LENTO.placa and e.datos.nucleos == 4, "el equipo simulado")
	verificar(
		e.datos.perfil == "Baja" and a.valores.calidad == "Baja" and e.perfil() == "Baja",
		"integrada sin medir: Baja por el nombre"
	)
	verificar(j.vista.size == Vector2i(432, 243) and j.luces.nivel == "bajo", "arranca con ese perfil puesto")
	await decisiones(e)
	# La medición decide Mínima con treinta cuadros: se aplica entera desde un solo lugar.
	var lento := maquina(LENTO, {"memoria_mb": 8192, "sin_ventana": true})
	e.decidir(await e.elegir(lento, medidor({"Baja": 45.0, "Mínima": 31.0}, [])), lento)
	var p: Dictionary = e.vigente()
	verificar(e.medido() and e.datos.perfil == "Mínima" and e.datos.fps == 30, "queda asentado: " + str(e.datos))
	verificar(
		a.valores.calidad == "Baja" and a.valores.automatica and p.nombre == "Mínima", "Mínima usa la calidad Baja"
	)
	verificar(
		(
			j.vista.size == Vector2i(346, 194)
			and j.vista.msaa_3d == Viewport.MSAA_DISABLED
			and not j.clima._rayo.shadow_enabled
			and j.luces.nivel == "bajo"
		),
		"Mínima aplicada: vista " + str(j.vista.size)
	)
	verificar(p.fps == 30 and p.dinamica and p.vsync and is_equal_approx(p.distancia, .45), "Mínima: tope y dinámica")
	verificar(is_equal_approx(e.presupuesto(), 1000.0 / 30.0), "la dinámica apunta al tope de 30")
	# Con ventana propia el tope de cuadros llega al motor. Acá se prende y se apaga a mano.
	verificar(Engine.max_fps == 0, "sin ventana propia no toca el tope del motor")
	e.ventana = true
	e.aplicar()
	verificar(Engine.max_fps == 30, "el tope de cuadros llega al motor: %d" % Engine.max_fps)
	a.cambiar("fps", "libre")
	verificar(Engine.max_fps == 0 and e.vigente().fps == 0, "sin tope")
	a.cambiar("fps", "auto")
	e.ventana = false
	Engine.max_fps = 0
	# Otra capa achica la vista por un factor con nombre, sin pasar el piso.
	var avisos := []
	var anotar := func(t: Vector2i): avisos.append(t)
	e.vista_cambiada.connect(anotar)
	e.factor("prueba", 5.0 / 6.0)
	verificar(
		j.vista.size == Vector2i(288, 162) and avisos.back() == j.vista.size, "factor con piso: " + str(j.vista.size)
	)
	# Con piso propio la capa no achica una vista que ya viene más chica que su piso.
	e.factor("prueba", 5.0 / 6.0, 216.0 / 324.0)
	verificar(j.vista.size == Vector2i(346, 194), "factor con piso propio en Mínima: " + str(j.vista.size))
	a.cambiar("escala", "75")
	verificar(j.vista.size == Vector2i(384, 216), "el piso de la capa a 75 %: " + str(j.vista.size))
	a.cambiar("escala", "100")
	verificar(j.vista.size == Vector2i(480, 270), "el factor entero a 100 %: " + str(j.vista.size))
	a.cambiar("escala", "auto")
	e.factor("prueba", 1.0)
	verificar(j.vista.size == Vector2i(346, 194) and e.factores.is_empty(), "el factor en 1 se va")
	e.vista_cambiada.disconnect(anotar)
	# La ficha: textos de las filas en automático, el resumen y el botón.
	a.abrir()
	a.mostrar_ficha("equipo")
	await process_frame
	verificar(a.controles.escala.is_visible_in_tree() and e.boton_detectar.is_visible_in_tree(), "ficha Equipo")
	verificar(a.controles.escala.text == "Automática · 60 %", "escala en automático: " + a.controles.escala.text)
	verificar(a.controles.fps.text == "Automático · 30 FPS", "tope en automático: " + a.controles.fps.text)
	verificar(a.controles.dinamica.text == "Automática · Sí", "dinámica en automático: " + a.controles.dinamica.text)
	verificar(a.controles.calidad.text == "Automática", "calidad en automático: " + a.controles.calidad.text)
	verificar(
		LENTO.placa in e.resumen.text and "4 núcleos" in e.resumen.text and "Mínima (31,0 ms" in e.resumen.text,
		"resumen: " + e.resumen.text
	)
	for escala in j.hud.ESCALAS:
		a.cambiar("letra", escala)
		var b: Button = a.controles.calidad
		var ancho := b.get_theme_font("font").get_string_size(b.text, 0, -1, b.get_theme_font_size("font_size")).x
		verificar(ancho <= b.size.x, "«Automática» entra en el botón de calidad con letra " + escala)
	a.cambiar("letra", "Normal")
	# Persistencia: otra carga con el mismo archivo trae lo medido y no vuelve a medir.
	a.cerrar()
	a.guardar()
	await j.apagar_audio_de_prueba()
	await create_timer(.12).timeout
	await escena()
	a = j.ajustes
	e = a.equipo
	verificar(e.medido() and e.datos.perfil == "Mínima" and e.datos.fps == 30, "persistencia de lo medido")
	verificar(e.datos.ms.get("Mínima", 0.0) == 31.0, "persistencia de los milisegundos")
	verificar(
		a.valores.automatica and a.valores.calidad == "Baja" and j.vista.size == Vector2i(346, 194),
		"arranca con el perfil guardado: " + str(j.vista.size)
	)
	var cfg := ConfigFile.new()
	verificar(
		(
			cfg.load(archivo) == OK
			and cfg.get_value("equipo", "placa", "") == LENTO.placa
			and cfg.get_value("equipo", "perfil", "") == "Mínima"
			and cfg.get_value("ajustes", "automatica", false)
			and cfg.get_value("ajustes", "escala", "") == "auto"
		),
		"ajustes.cfg guarda la sección del equipo"
	)
	# Lo elegido a mano no se pisa: ni la calidad, ni la escala, ni el tope, ni la dinámica.
	for i in 2:
		a.ciclar("calidad", [])
	verificar(a.valores.calidad == "Media" and not a.valores.automatica, "calidad a mano: " + a.valores.calidad)
	a.cambiar("escala", "100")
	a.cambiar("fps", "120")
	a.cambiar("dinamica", "no")
	a.cambiar("vsync", false)
	e.decidir(await e.elegir(lento, medidor({"Baja": 45.0, "Mínima": 31.0}, [])), lento)
	p = e.vigente()
	verificar(
		(
			a.valores.calidad == "Media"
			and not a.valores.automatica
			and a.valores.escala == "100"
			and a.valores.fps == "120"
			and a.valores.dinamica == "no"
			and not a.valores.vsync
		),
		"detectar no pisa lo elegido a mano"
	)
	verificar(
		p.nombre == "Media" and p.escala == 1.0 and p.fps == 120 and not p.dinamica and not p.vsync,
		"rige lo elegido: " + str(p)
	)
	verificar(
		j.vista.size == Vector2i(576, 324) and j.vista.msaa_3d == Viewport.MSAA_2X and j.luces.nivel == "medio",
		"y es lo que se dibuja"
	)
	verificar(e.datos.perfil == "Mínima", "la sugerencia queda anotada")
	a.refrescar()
	verificar("Elegiste Media a mano" in e.resumen.text, "el resumen avisa: " + e.resumen.text)
	verificar(a.controles.escala.text == "100 %" and a.controles.fps.text == "120 FPS", "filas a mano")
	# El botón Detectar sin ventana decide por el nombre; tampoco pisa.
	await e.detectar()
	verificar(a.valores.calidad == "Media" and e.datos.perfil == "Baja" and not e.medido(), "Detectar sin ventana")
	# Y sobrevive a otra carga.
	a.guardar()
	await j.apagar_audio_de_prueba()
	await create_timer(.12).timeout
	await escena()
	a = j.ajustes
	e = a.equipo
	verificar(
		(
			a.valores.calidad == "Media"
			and not a.valores.automatica
			and a.valores.escala == "100"
			and a.valores.fps == "120"
		),
		"persistencia de lo elegido a mano"
	)
	# La vuelta del selector: Media, Baja, Automática (la del equipo), Alta.
	a.ciclar("calidad", [])
	verificar(a.valores.calidad == "Baja" and not a.valores.automatica, "de Media a Baja")
	a.ciclar("calidad", [])
	verificar(a.valores.automatica and a.valores.calidad == "Baja" and e.perfil() == "Baja", "de Baja a Automática")
	a.ciclar("calidad", [])
	verificar(a.valores.calidad == "Alta" and not a.valores.automatica, "de Automática a Alta")
	# Una calidad forzada sin guardar (las mediciones) manda aunque quede en automática.
	a.ciclar("calidad", [])
	a.ciclar("calidad", [])
	a.ciclar("calidad", [])
	verificar(a.valores.automatica, "otra vez en automática")
	a.calidad("Alta")
	a.aplicar()
	verificar(e.perfil() == "Alta" and j.vista.msaa_3d == Viewport.MSAA_4X, "la calidad forzada manda")
	# Restablecer vuelve todo a automático con el perfil del equipo.
	a.restablecer()
	verificar(
		(
			a.valores == a.iniciales()
			and a.valores.automatica
			and a.valores.escala == "auto"
			and a.valores.calidad == "Baja"
			and a.valores.vsync
		),
		"restablecer"
	)
	await dinamica(e, a)
	# Otra placa: lo medido con la anterior no vale y se mide de nuevo.
	e.decidir(await e.elegir(lento, medidor({"Baja": 45.0, "Mínima": 31.0}, [])), lento)
	a.guardar()
	set_meta(&"tn_equipo", RAPIDO.merged({"memoria_mb": 16384}))
	await j.apagar_audio_de_prueba()
	await create_timer(.12).timeout
	await escena()
	a = j.ajustes
	e = a.equipo
	verificar(
		not e.medido() and e.datos.perfil == "Alta" and a.valores.calidad == "Alta", "otra placa: a medir de nuevo"
	)
	verificar(j.vista.size == Vector2i(576, 324) and j.luces.nivel == "alto", "y arranca por el nombre nuevo")
	# Quien ya tenía una calidad elegida (un ajustes.cfg de antes) la conserva, mida lo que mida.
	await j.apagar_audio_de_prueba()
	await create_timer(.12).timeout
	DirAccess.copy_absolute("res://pruebas/datos/ajustes_1_0.cfg", ProjectSettings.globalize_path(archivo))
	set_meta(&"tn_equipo", LENTO.merged({"memoria_mb": 8192}))
	await escena()
	a = j.ajustes
	e = a.equipo
	verificar(a.valores.calidad == "Media" and not a.valores.automatica, "un ajustes.cfg viejo conserva su calidad")
	verificar(e.perfil() == "Media" and j.luces.nivel == "medio", "y es la que se usa")
	e.decidir(await e.elegir(lento, medidor({"Baja": 45.0, "Mínima": 31.0}, [])), lento)
	verificar(a.valores.calidad == "Media" and e.vigente().nombre == "Media", "y la medición no la toca")
	# Valores rotos en el archivo vuelven a automático.
	cfg = ConfigFile.new()
	cfg.set_value("ajustes", "escala", "9000")
	cfg.set_value("ajustes", "fps", "muchos")
	cfg.set_value("ajustes", "dinamica", "tal vez")
	cfg.set_value("equipo", "perfil", "Ultra")
	cfg.set_value("equipo", "ms", "nada")
	cfg.save(archivo)
	await j.apagar_audio_de_prueba()
	await create_timer(.12).timeout
	await escena()
	a = j.ajustes
	e = a.equipo
	verificar(
		a.valores.escala == "auto" and a.valores.fps == "auto" and a.valores.dinamica == "auto",
		"valores rotos: a automático"
	)
	verificar(e.datos.perfil == "Baja" and not e.medido(), "perfil roto: por el nombre")
	await j.apagar_audio_de_prueba()
	await create_timer(.15).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(archivo))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(j.desvio.archivo()))
	print("Equipo · fallos ", fallos)
	quit(1 if fallos else 0)
