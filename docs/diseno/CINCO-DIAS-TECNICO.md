# Cinco días · arquitectura técnica de la campaña nueva

Cómo se arma en el código la campaña de cinco días que reemplaza a El Desvío: qué se borra, qué se conserva, qué sistemas nuevos hacen falta, con qué API, cuánto pueden costar y cómo se reparte el trabajo. **Spoilers completos.**

Este documento no escribe la historia. Quién es Nico, qué dice cada personaje, los textos de los SMS y la geografía con nombre propio salen de `CINCO-DIAS.md` (el guion). Acá se fijan **nombres de archivos, ids de tramo, claves de `datos`, firmas de funciones y dueños por archivo**: son el contrato entre paquetes. Si el guion necesita cambiar un id, se cambia acá en el mismo commit.

**Los dos documentos describen el mismo juego.** Las contradicciones que tenían están resueltas en la tabla de conciliación del guion (§0), que está firmada: ningún paquete la reabre. Este documento ya está escrito con esas decisiones.

Punto de partida: `main` en `0916e09` (la 3.0 integrada, sin publicar). Los números de línea son de ese commit. Los que este documento no verificó salen del relevamiento previo de director, mundo, celular y sigilo; el paquete que toque cada archivo los confirma al abrirlo.

## 0. Decisiones técnicas

| # | Decisión | Por qué |
|---|---|---|
| D1 | **Director nuevo `juego/dias.gd`**, un archivo por día (`dia_martes.gd` … `dia_sabado.gd`) y la tabla estática `juego/tramos.gd`. `desvio.gd` no se reescribe en el lugar: se borra. | El 75 % de `desvio.gd` (2.582 líneas) es trama metida en `match`; `avanzar()` (L614-738) mezcla el reloj con la máquina de visitas y con umbrales del clímax viejo. Copiar por pedazos arrastra condiciones muertas. |
| D2 | El miembro de `turno.gd` **sigue llamándose `j.desvio`** (turno.gd L35 pasa a precargar `res://dias.gd`) hasta el cierre. | Hay 255 referencias `j.desvio.*` en 41 archivos (206 en 32, sin contar pruebas y medición). Renombrar en medio de la obra es pedir conflictos. El cambio de nombre es un paso mecánico del final, opcional. |
| D3 | Los archivos `desvio_*.gd` que sobreviven **no se renombran** hasta ese mismo paso. Todo archivo nuevo nace sin el prefijo. | Igual que D2. |
| D4 | **Ids de tramo planos y ordenados con prefijo de día** (`mar_`, `mie_`, `jue_`, `vie_`, `sab_`), en una sola tabla. Ningún otro archivo vuelve a tener una lista de ids de tramo: le pregunta a la tabla con `Tramos.rasgo(id, columna)`. | Hoy unas 15 tablas en otros archivos comparan cadenas de fase y fallan en silencio (`desvio_luz.fase()` sólo deja un `push_warning`, L239-241). |
| D5 | **Ningún día cruza la medianoche.** Todos los turnos terminan antes de las 23:50. | Saca de raíz el reloj que retrocede, la fecha de la pausa partida en dos (hud.gd L207-211) y el orden de Conversaciones. El reloj absoluto es `dia * 1440 + minutos`. |
| D6 | **Guardado nuevo**: archivo `…cfg.dias`, sección `campana`, `version: 3`. El archivo viejo `…cfg.desvio` no se lee, no se migra y no se borra. | Fases y `datos` no tienen equivalente. Reusar el archivo con ids repetidos (`turno`, `amanecer`) dejaría entrar una partida 2.9 con `datos` ajenos (`leer()` L89-103). |
| D7 | **Los puntos invisibles son una función de las decisiones guardadas**, no un contador. | Se guardan solos, los saltos F1 los fijan con banderas y no se desvían al retomar. |
| D8 | **El tajamar es un lugar nuevo y chico** detrás de la estación, al final del sendero. La laguna de la 3.0 (`laguna.gd` L21, centro en 84,162, a unos 180 m pasando el pueblo) no es el tajamar: queda cerrada con su tranquera. | Agachado a 0,95 m/s, 180 m son más de tres minutos de traslado por el medio del pueblo. El clímax pide estación → depósito → sendero → tajamar en una sola línea y en un solo sector. |
| D9 | **Un dueño único de la corriente** (`juego/corriente.gd`). Nadie más prende ni apaga una luz de red. | Hoy `desvio_luz._luces`, `utileria.luz`, `inquietud._prender`, `tareas._parpadeo`, `caserio._vivir` y `playa.corriente` deciden cada uno por su cuenta: en un apagón quedan luces zombis. |
| D10 | **La persecución es un director por arenas sobre un grafo chico por arena**, no navegación libre ni listas de puntos. Que lo vean nunca termina la partida. La arena del depósito es una escena guionada. | No existe navegación de personas fuera del shop: `gente.andar()` (personas.gd L1184) es una lista de puntos suavizada, sin evasión. Con listas, Julián atraviesa la góndola o nunca alcanza a un Nico parado a 2 m del camino (§3.11). |
| D11 | **Camila vive en una capa de render propia** (la 9), puesta con `gente.solo_capa()`, que sólo dibujan las cámaras de Nico; y `culpa.gd` no tiene referencias a nada que pueda cambiar el mundo. | La regla «alucinación, no fantasma» tiene que ser comprobable por una prueba, no una intención. |
| D12 | **El borrado de la trama vieja se hace en tres commits verdes y en serie** (el corte: C1, C2, C3), antes de abrir el trabajo en paralelo. | Como un solo paquete era irreal: director nuevo, 255 referencias, 740 claves, 26 pruebas borradas y 27 adaptadas a la vez. En tres pasos, cada uno deja `verificar_demo.py` verde. |
| D13 | **El corte siembra los ganchos** que después necesitan varios paquetes a la vez (§5.2), para que en la tanda 1 nadie toque un archivo ajeno. | Sin eso, corriente, luz, culpa, persecución y linterna se pisan en `playa.gd`, `edificio.gd`, `personas.gd`, `turno.gd` y `objetos.gd`. |
| D14 | **`turno.gd` expone `tick(dt)` con un registro de sistemas**, y lo usan tanto `_physics_process` como el arnés de pruebas. Sistema que no se registra, no corre en el juego. | Hoy `prueba_trabas.tiempo()` (L38-48) lista a mano qué sistemas avanzan: uno nuevo que nadie agregue pasa la prueba en vacío. |
| D15 | **En la 4.0 todos los sustos son de guion.** No se porta el planificador de `desvio_espontaneos.gd`; `sustos.gd` es sólo el registro en `datos.sustos`. | Ahorra un sistema entero y saca la regla «nunca dos capas en el mismo minuto» de un planificador que el guion mismo tenía que saltear. |
| D16 | **Un dueño único del sonido** (`herramientas/sonidos.mjs`, `GAIN` y `RADIOS` de `audio.gd`), con una lista cerrada de ids (§5.2). Un id sin terminar suena a **pip**, no a silencio. | Un WAV en silencio pasa las pruebas de nivel y nadie nota que falta. |
| D17 | **Antes de construir los cinco días se juega una «persecución en gris»** con ventana (paquete `gris`, §5). | El riesgo mayor del proyecto es si el sigilo funciona como juego. Hay que saberlo cuando cambiar el diseño todavía es barato. |

Supuestos de mundo, ya confirmados por la conciliación del guion:

| # | Supuesto | Qué habilita |
|---|---|---|
| S1 | **Nico no duerme en la estación.** La casa frente a la plaza es un plano fijo de apertura y no se juega. Cada día cierra cuando Nico sube al auto (el viernes, cuando sale caminando del playón). No hay catre. | El paso de un día al otro sin construir un lugar. La mochila va y viene con él y de 18:00 al cierre está en su armario del depósito. |
| S2 | Nico llegó en **un auto propio**, estacionado al costado del depósito desde el martes. El baúl no se muestra hasta el cierre del miércoles. | Trajo el cuerpo; la pala; las cubiertas tajeadas del viernes; en HUIR se va en el auto de Julián porque el suyo no anda. |
| S3 | **Doña Irma vive cruzando la ruta, en la casa que ya existe** (`caserio.gd`). No hay casa nueva al borde del fondo. | Cero mundo nuevo. Chiquito, atado enfrente, ladra hacia la banquina donde está el auto gris. |
| S4 | El sábado **no hay tormenta eléctrica**: niebla en el bajo y destellos de cielo pintados por el sombreador `CIELO`, sin `Light3D`, sin sombras y sin efecto en la detección. | Ninguna combinación de luces nueva por el cielo (§4). |
| S5 | **El fondo no tiene señal**; la estación tiene dos rayitas a toda hora. | Los SMS de noche que sostienen cada día; nadie pide ayuda desde el tajamar. |

Queda una sola pregunta abierta, que no bloquea nada: si se graba una voz real para el mensaje de voz (hoy todo el habla es síntesis, `audio.voz()` L1154). La decide el dueño.

## 1. La campaña en el código

### 1.1 Archivos

| Archivo | Qué es | Tamaño esperado |
|---|---|---|
| `juego/tramos.gd` | `RefCounted` sin estado. La tabla `TRAMOS` y las ayudas estáticas. Lo precargan el director, la luz, el sonido, el celular, las pruebas y la medición. | 150 |
| `juego/dias.gd` | Director (`extends Node`, queda en `j.desvio`). Guardado, día y tramo, reloj, despacho a cada día, cierre de día, final. Sin trama. | 600 a 700 |
| `juego/dia_martes.gd` … `dia_sabado.gd` | Un `RefCounted` por día con la interfaz de §1.4. Dueño de sus pasos, sus `match` de `responder` y sus prompts. | 400 a 700 cada uno |
| `juego/conciencia.gd` | Puntos invisibles (§3.2). | 90 |
| `juego/sustos.gd` | El registro de sustos (`datos.sustos`): qué pasó en esta partida y cómo lo percibió Nico. Sin planificador (D15). | 60 |
| `juego/medicion/dias_dev.gd` | Saltos del panel F1 (§1.7). Reemplaza a `medicion/desvio_dev.gd`. | 180 |

Regla de tamaño: ningún `match` del director pasa de unas decenas de líneas. Si un día necesita un `match` de más de 150 líneas en `responder`, se parte por tramo dentro de su archivo.

### 1.2 La tabla de tramos (contrato)

`juego/tramos.gd`, una fila por tramo, en orden de juego:

```gdscript
extends RefCounted
## [id, día, hora, hasta, luz, sonido, quién está en la caja, pueblo dormido, espera]
const TRAMOS := [
	["mar_surtidor", 0, "18:00", "18:40", "tarde", "calmo", "sergio", false, false],
	...
]
const COLUMNAS := ["id", "dia", "hora", "hasta", "luz", "sonido", "caja", "dormido", "espera"]
const DIAS := ["martes", "miercoles", "jueves", "viernes", "sabado"]
const FECHAS := ["14/11/06", "15/11/06", "16/11/06", "17/11/06", "18/11/06"]


static func fila(id: String) -> Array
static func rasgo(id: String, columna: String)   # la única forma de preguntar algo por tramo
static func existe(id: String) -> bool
static func orden(id: String) -> int          # posición en TRAMOS, -1 si no existe
static func dia(id: String) -> int
static func siguiente(id: String) -> String   # "" si es el último de su día
static func primero(dia: int) -> String
static func ultimo(dia: int) -> String
static func minutos(id: String) -> int        # la hora de entrada, en minutos del día
static func absoluto(dia: int, minutos: int) -> int
```

El almanaque ya coincide: el juego corre el 14/11/06 (hud.gd L210, libreta.gd L443) y el 14 fue martes. No se toca el almanaque pintado.

**Los ids son el contrato.** Las horas y los pasos son los del guion (§5 «Tramos y pasos»). «Hasta» es el tope del reloj dentro del tramo (hoy el tope es «la hora del tramo siguiente», desvio.gd L654-662; el último tramo de un día necesita el suyo). Ninguno pasa de las 23:50.

| Id | Día | Hora | Hasta | Luz | Sonido | Caja | Qué pasa | Pasos |
|---|---|---|---|---|---|---|---|---|
| `mar_surtidor` | mar | 18:00 | 18:40 | `tarde` | calmo | sergio | Plano de la casa. Chiquito y la mochila. Sergio enseña el surtidor. | `llegada`, `armario`, `cargar` |
| `mar_caja` | mar | 18:40 | 19:45 | `atardecer` | calmo | sergio | La caja y el vuelto. Sergio pide el número: el Nokio se prende. | `cobrar`, `vuelto`, `parabrisas`, `numero` |
| `mar_tormenta` | mar | 19:45 | 21:15 | `tormenta` | inquieto | sergio | La lista de la tormenta, el parpadeo de luz, el mate. | `lista`, `parpadeo`, `mate` |
| `mar_ventanilla` | mar | 21:15 | 22:50 | `noche` | calmo | nico | La ventanilla nocturna. Sergio se va. Llama la madre: decisión `madre`. | `bandeja`, `sergio_se_va`, `madre` |
| `mar_fijo` | mar | 22:50 | 23:40 | `noche_cerrada` | inquieto | nico | Suena el fijo. «¿Hola?». Cortan. Cierre. | `suena`, `cerrar` |
| `mie_turno` | mie | 18:00 | 19:40 | `tarde` | calmo | sergio | SMS de la madre sobre Julián. Mate: decisión `sergio`. | `sms`, `tareas`, `mate` |
| `mie_perro` | mie | 19:40 | 20:30 | `noche` | inquieto | sergio | La misión: huellas, paredón, huella vieja, tala, claro, la figura, los pasos, la corrida. | `irma`, `tranquera`, `huellas`, `paredon`, `huella_vieja`, `tala`, `claro`, `figura`, `pasos`, `luces` |
| `mie_vuelta` | mie | 20:30 | 21:30 | `noche` | tenso | sergio | «Nunca se mete ahí». Sergio se va. | `irma`, `sergio`, `sergio_se_va` |
| `mie_noche` | mie | 21:30 | 23:45 | `noche_cerrada` | inquieto | nico | El auto enfrente (real). La clienta del baño (culpa). Cierre. El baúl: decisión `tapar`. | `auto`, `clienta`, `cerrar`, `baul`, `tapar` |
| `jue_turno` | jue | 18:00 | 20:50 | `atardecer` | inquieto | sergio | SMS de la policía. Doña Irma: «preguntó por el chico nuevo». Sergio se va. | `sms`, `irma`, `sergio_se_va` |
| `jue_corte` | jue | 20:50 | 21:50 | `corte` | tenso | nico | Corte de luz. El borrador (culpa). Pilas, casilla, generador. | `corte`, `borrador`, `pilas`, `casilla`, `arrancar` |
| `jue_noticia` | jue | 21:50 | 22:50 | `niebla` | inquieto | nico | La tele: decisión `noticia`. SMS de la foto. | `tele`, `sms_foto` |
| `jue_mochila` | jue | 22:50 | 23:50 | `niebla` | inquieto | nico | La alarma, la mochila, el paredón: decisión `celular_cami`. Cierre con el pilar. | `alarma`, `mochila`, `paredon`, `cerrar` |
| `vie_turno` | vie | 18:00 | 20:15 | `atardecer` | inquieto | sergio | Sergio no lo mira. SMS de la sangre («Fui yo.», tachada). Doña Irma. | `sergio`, `sms`, `irma` |
| `vie_sola` | vie | 20:15 | 21:40 | `noche` | tenso | nico | Sergio se va. Un cliente. | `sergio_se_va`, `camionero` |
| `vie_fotos` | vie | 21:40 | 23:00 | `noche` | tenso | nico | El sobre, las cubiertas, el volante (reales). Camila junto al surtidor (culpa). | `sobre`, `cubiertas`, `volante`, `surtidor` |
| `vie_mensajes` | vie | 23:00 | 23:50 | `noche_cerrada` | tenso | nico | El Nokio sube solo: decisión `mensajes_cami`. La casilla. Cierre. | `lista`, `nokio`, `hilo`, `casilla`, `cerrar` |
| `sab_turno` | sab | 19:30 | 21:15 | `atardecer` | inquieto | nico | Tito, la nota de Sergio, el SMS del pasaje, un cliente. Chiquito se calla. | `tito`, `nota`, `sms`, `familia`, `calla` |
| `sab_apagon` | sab | 21:15 | 21:30 | `apagon` | tenso | nico | Apagón en todo el pueblo. El fijo: Julián. Cruza. | `apagon`, `irma`, `generador`, `fijo`, `cruza` |
| `sab_estacion` | sab | 21:30 | 21:33 | `apagon` | tenso | nadie | Arena A (sistémica). | `arena` |
| `sab_deposito` | sab | 21:33 | 21:35 | `apagon` | tenso | nadie | Arena B (guionada). **La revelación.** | `puerta`, `revelacion`, `salida` |
| `sab_sendero` | sab | 21:35 | 21:39 | `apagon` | tenso | nadie | Arena C (sistémica). | `arena` |
| `sab_tajamar` | sab | 21:39 | 21:42 | `apagon` | tenso | nadie | Arena D (sistémica). La captura. | `arena`, `captura` |
| `sab_final` | sab | 21:42 | 21:50 | `apagon` | tenso | nadie | La elección y el epílogo. **Único tramo con `espera`.** | `eleccion`, `entrega`, `huida`, `epilogo` |

Son **24 tramos** (uno más que las 23 etapas que barre hoy la medición: el presupuesto por etapa no cambia de escala). Duración objetivo: martes 18 a 20 min, miércoles 18 a 20, jueves 16 a 18, viernes 14 a 16, sábado 14. Entre 80 y 90 minutos.

En el reloj de la persecución las horas del sábado son nominales: adentro de una arena manda el tiempo de la arena, no el reloj del tramo.

Qué reemplaza cada columna:

| Columna | Reemplaza a | Quién la lee |
|---|---|---|
| hora, hasta | `desvio.HORAS`, el tope de `avanzar()` | `dias.gd`, `hud.gd`, `libreta.gd`, `charlas.gd` |
| luz | las 20 filas por fase de `desvio_luz.HORAS` (L8-29) y los casos por id de `fase()` (L250-266) | `desvio_luz.gd` |
| sonido | `campo_sonoro.INQUIETOS` / `TENSOS` (L195-196) | `campo_sonoro.gd` |
| caja | `desvio_actores.CAJA` (L35) | `desvio_actores.gd`, cada día |
| dormido | `caserio.DORMIDOS` (L51) | `caserio.gd`, `rutinas.gd` |
| espera | la lista de excepciones de `prueba_trabas.gd` (L123: `amenaza`, `decision`, `salida`) | `prueba_despistado`. Es `true` sólo en `sab_final`. |

Lo que hoy dependía de `NOCHE` se resuelve sin tabla: `dias.de_noche()` es `luz != "tarde" and luz != "atardecer"`; la señal del Nokio pasa a ser por lugar (§3.3); el facón deja de tener una lista de fases (`facon.CON_FACON`, L14-31): va en el cinto siempre.

**Las tablas heredadas se borran, no se migran.** Además de las de arriba hay un segundo espacio de nombres que la campaña actual ya no fija: `historia.etapa` (26 usos fuera de las pruebas), con valores de la campaña anterior a El Desvío (`turno`, `tareas`, `salto`, `refugio`, `golpes`, `espera`, `alarma`…) que hoy nunca coinciden porque `desvio.ir()` pone `"desvio_" + id` (desvio.gd L431). Se borran en el corte, con lo que colgaba de ellas: `afueras.CLIMAX` (L65) y `forzar_climax` (L135), `audio.CONTIENE`, `HUECOS` y `HUECO_ETAPAS` (L411-414), `inquietud.ETAPAS` (L36, L301-306), `direccion.TRAMOS` (L10-16) y el tercer campo de `tareas.TAREAS` (L52-56, que ata la lista a `turno`/`tareas` y a Mariana). `h.etapa` pasa a valer el id de tramo tal cual. Lo que cada sistema necesite saber lo pregunta con `Tramos.rasgo()` o lo recibe del día.

### 1.3 El director (`juego/dias.gd`)

Mantiene el contrato público que ya consumen los demás sistemas, para que el corte no obligue a reescribir a los consumidores:

```gdscript
var activo: bool
var fase: String            # id de tramo (se conserva el nombre «fase»: lo leen 32 archivos)
var paso: String
var datos: Dictionary
var final: String           # "" | "entrega" | "huida"
var dia: int                # 0 martes … 4 sábado
var luz, elenco, vida, mapa  # los satélites que sobreviven, con el mismo nombre
var conciencia, bandeja, llamadas, sustos, persecucion, finales   # los nuevos

func empezar(continuar: bool, ensayo := false)
func detener()
func preparar_entrada()
func avanzar(dt: float)
func ir(id: String, retoma := false, guardado := {})   # cambia de tramo
func objetivo(paso: String)                             # cambia el paso y guarda
func cerrar_dia()                                       # §3.1
func meta() -> String
func texto(id: String) -> String
func accion(id: String) -> bool
func hablar(nodo, actor, linea, opciones := [], tachadas := [])
func responder(nodo: String, i: int)
func aviso(txt: String, segundos := 6.0)
func celular()
func ronda()            # hoja Pendientes
func diario()           # hoja Personal
func croquis()          # mapa
func terminar(cual: String)
func seguir()
func guardar()
func guardada() -> bool
func leer()

# Ayudas nuevas: lo que antes cada sistema sacaba de HORAS y NOCHE por su cuenta.
func tramo() -> Array                 # la fila de Tramos de la fase actual
func de_noche() -> bool
func fecha() -> String                # "15/11/06"
func nombre_dia() -> String           # Copy.t("dia.miercoles")
func ahora() -> int                   # minutos absolutos: dia * 1440 + h.minutos
func decision(id: String) -> String   # atajo a datos.decisiones
func decidir(id: String, valor: String)
func reponer()                        # deja los objetos de trama como dicen los datos (§1.5)
```

**El reloj de los sistemas no es del director: es de `turno.gd`** (D14). El corte agrega:

```gdscript
# turno.gd
func registrar(sistema, orden := 0)   # sistema con avanzar(dt) o _process(dt): director, gente, elenco, corriente, llamadas, tele, persecucion, culpa…
func tick(dt: float)                  # avanza todo lo registrado, en orden; lo llaman _physics_process y el arnés de pruebas
var sin_congelar := false             # con true, una interfaz abierta (el Nokio) no frena tick ni a Nico (hoy L468-472 corta)
```

`_physics_process` (L467-473) pasa a ser `if pausa or prueba: return` y `tick(dt)`. Las pruebas llaman a `j.tick(DT)`: si un sistema nuevo no se registró, no corre ni en la prueba ni en el juego, y se nota.

De `desvio.gd` se copia sólo el esqueleto (unas 500 a 600 líneas): guardado (`archivo` L85, `leer` L89-103, `guardar` L110-143, con la escritura atómica y el aviso `guardado.sin_espacio`), el montaje con barra de carga (`empezar` L146-258, los `j.carga.paso` de L165-199), el armazón de `ir()` (L419-529: hora, `h.cambio_etapa`, `h.medir`, reparto de `fase()`), `objetivo()` (L532-546), `placa()` (L549), `seguir()` (L554-575), `detener()` (L368-395), el reloj (L654-662), el recordatorio y el empujón (L732-738, `_empujon()` L948-960), `meta()` con pista breve y después detallada (L747-775) y `aviso()` con prioridad (L1207-1212).

`ir()` emite `h.cambio_etapa` con el id tal cual (`"mar_caja"`), sin el prefijo `"desvio_"` que agrega hoy.

Despacho, igual que hoy con la siesta y la vigilia (desvio.gd L676-679, L783-786, L1094-1105, L1350-1357, L1982-1987), pero para todo:

```gdscript
func accion(id: String) -> bool:
	if _comun.accion(id):       # lo que vale todos los días: caja, surtidor, celular, linterna, generador
		return true
	return _dia.accion(id)
```

### 1.4 La interfaz de un día

```gdscript
extends RefCounted
const Copy = preload("res://copy.gd")
const Tramos = preload("res://tramos.gd")
var j
var d                        # el director

func montar(juego, director)
func fase(id: String, retoma: bool)      # entra a un tramo; con retoma reconstruye la puesta sin repetir lo vivido
func avanzar(dt: float) -> bool          # true si el día se hizo cargo del cuadro
func indicacion() -> String              # el objetivo, detallado
func pista() -> String                   # el objetivo, breve
func empujon() -> String                 # lo que dice el mundo cuando el jugador se queda quieto
func texto(id: String) -> String         # prompt de [E] propio del día, "" si no es suyo
func accion(id: String) -> bool
func responder(nodo: String, i: int) -> bool
func pendientes() -> Array               # renglones de la hoja Pendientes
func notas() -> Array                    # [minutos absolutos, clave] para la hoja Personal
func cierre() -> Array                   # claves del pensamiento de cierre, según lo decidido
func saltar(id: String, paso: String, banderas: Dictionary)   # F1 y pruebas: sólo llena datos; el mundo lo arma reponer() (§1.5)
func limpiar()
```

Reglas que valen para los cinco:

- **Ningún tramo espera para siempre.** Cada paso declara un tope en una tabla del día (`TOPES := {"huellas": [90.0, 240.0]}`: a los 90 s la pista se precisa, a los 240 el mundo resuelve). El molde es `desvio_siesta.gd` (`PISTA` 360 s, `SOLO` 600 s, `CEDE` 120 s, L27-30).
- **Toda decisión tiene valor por omisión** (§3.2) y la dispara un hecho del mundo, no un diálogo que bloquea: ninguna impide cerrar el día.
- **Toda acción obligatoria es alcanzable**: desde el punto de entrada del paso hay camino pisable hasta menos de 1,6 m del área, y un rayo desde los ojos la toca sin un cuerpo en el medio. Lo comprueba `prueba_despistado` (§1.8).
- Un día no toca `datos` de otro día salvo para leer. Sus banderas propias llevan el prefijo del día (`mie_vio_aparicion`).
- Un día no instancia nada en pleno juego: lo arma oculto en `montar()` o lo anota con `g.precalentar()` (§4).

### 1.5 Estado persistente

`datos` sigue siendo un diccionario libre que `guardar()` escribe entero. Claves reservadas (nadie las usa para otra cosa):

| Clave | Tipo | Dueño | Contenido |
|---|---|---|---|
| `decisiones` | `{id: valor}` | `conciencia.gd` | Ver §3.2. |
| `sms` | `{id: "nuevo" \| "leido" \| "borrado"}` | `bandeja.gd` | Estado por mensaje, por id estable. |
| `sms_envio` | `{id: [opción, día, minutos]}` | `bandeja.gd` | Lo que Nico contestó. |
| `llamadas` | `{id: "atendida" \| "perdida"}` | `llamadas.gd` | |
| `nokio_prendido` | `bool` | `celular.gd` | Arranca en `false`. |
| `nokio_gasto`, `nokio_tono`, `nokio_luz`, `viborita_record` | como hoy | `celular.gd` | |
| `sustos` | `{id: [día, minutos, cómo lo percibió]}` | `sustos.gd` | Uno por partida. Los efectos «con dueño mundano» (el tubo viejo del viernes) también quedan acá, como hechos reales. |
| `corriente` | `String` | `corriente.gd` | `red`, `corte`, `generador`, `apagon`. |
| `generador` | `String` | `generador.gd` | `apagado`, `andando`, `ahogado`, `roto`. |
| `linterna` | `{tiene, prendida, pilas}` | `linterna.gd` | |
| `fondo_tierra` | `String` | `fondo.gd` | `removida`, `escarbada`, `tapada`. |
| `celular_cami_donde` | `String` | `cosas_nico.gd` | `mochila`, `encima` (sólo durante la bajada del jueves), `tajamar`. |
| `pala` | `String` | `cosas_nico.gd` | `baul`, `encima`, `usada` (de vuelta en el baúl, con tierra fresca). |
| `volante` | `String` | `dia_viernes.gd` | `pegado`, `arrancado`. |
| `auto_nico` | `String` | `cosas_nico.gd` | `sano`, `tajeado`. |
| `charlas`, `charlas_propias` | como hoy | `charlas.gd` | Con minutos absolutos. |
| `sab_arena`, `sab_vistas`, `sab_agarres`, `sab_revelada`, `sab_quieto` | `int`, `int`, `int`, `bool`, `bool` | `persecucion.gd` | Punto de control y variantes de línea. |
| `mar_*`, `mie_*`, `jue_*`, `vie_*`, `sab_*` | libre | cada día | Banderas propias. |

Entre un día y otro `cerrar_dia()` reinicia lo que hoy sólo reinician los saltos (prueba_trabas.gd L95-99): `j.tareas.reiniciar()` (tareas.gd L604), los objetos sueltos a su lugar, el mate, las puertas, la bici y la batería del Nokio.

**Lo que no se reinicia.** La historia vive de objetos que persisten entre días: el celular de ella, la pala, la linterna y sus pilas, el sobre con las fotos, el volante, la tierra del claro y el auto tajeado. Dos reglas:

1. `objetos.nuevo()` acepta la meta `trama`; `objetos.reiniciar()` no toca lo que la lleva.
2. **El estado de esos objetos se deriva sólo de `datos`.** Cada sistema dueño (`cosas_nico`, `fondo`, `acecho`, `linterna`, `corriente`) tiene `reponer(datos)`, que deja su parte del mundo como dicen los datos. `dias.reponer()` las llama a todas, y es lo único que usan el cierre de día, la retoma y el salto F1. Prueba (`prueba_dias_guardado`): guardar, retomar y saltar al mismo punto con el mismo perfil dan el mismo volcado de nodos de trama.

### 1.6 Guardado y partidas viejas

- Archivo: `str(j.historia.partida) + ".dias"` → `user://turno02.cfg.dias`. Sección `campana`, clave `partida`.
- `version: 3`. `leer()` exige `version == 3`, `Tramos.existe(fase)`, `datos is Dictionary`, `paso is String`, `tareas is Dictionary`.
- Campos: `version`, `fase`, `paso`, `dia`, `datos`, `tareas` (`j.tareas.estado()`), `paseo`, `bici`, `rumbo`, `servicio`, `frente`, `corriente`, `posicion` (dónde estaba Nico) y `cuadro` (la miniatura, si se conserva).
- Cuándo se guarda: en cada `objetivo()`, en cada `ir()` y en `cerrar_dia()`. **Dentro de una arena del sábado no se guarda** (§3.11): el punto de control es la entrada a la arena.
- Al retomar a mitad de un tramo, `fase(id, true)` reconstruye la puesta. El precedente a copiar es `amenaza`, que al retomar reproduce la entrada (desvio.gd L448-449).

Qué pasa con un guardado viejo (`…cfg.desvio`, `version: 2`):

1. No se lee nunca. «Continuar» (pantallas.gd L365, `juego.desvio.guardada()`) aparece sólo si existe un `.dias` válido.
2. No se borra ni se pisa: queda de respaldo para quien vuelva a la 2.9.
3. Si existe el viejo y no hay uno nuevo, la portada muestra una vez un renglón (`menu.partida_anterior`) que dice que la partida de la versión anterior no sigue en esta. Se anota en `ajustes.cfg` (`[uso] partida_anterior_vista`).
4. `docs/windows/Ayuda.txt` (L38, L44) nombra el archivo: se actualiza.

La 3.0 no se publicó: los únicos guardados que existen afuera son de la 2.9.

El aviso de contenido tampoco puede quedar en lo viejo: `calibrar()` sólo aparece si `ajustes.valores.calibrado` es falso (pantallas.gd L250). Se suma `ajustes.valores.aviso_version` y se vuelve a mostrar a quien tenga una versión menor que 4. Depende de `config/version`, que hoy dice 2.9.0 (project.godot L7 y el preset de macOS, export_presets.cfg L30-31 y L58-59): **el corte la fija en 4.0.0** en los dos lugares. El aviso tiene dos niveles (guion §1): `portada.aviso` general y un botón `portada.aviso_detalle` que despliega `portada.aviso_detalle_texto`.

### 1.7 Saltos F1 por día y por beat

`juego/medicion/dias_dev.gd` reemplaza a `desvio_dev.gd`. Una fila por paso de la columna «Pasos para F1» de §1.2 (unas 55 filas):

```gdscript
## [tramo, paso, rótulo, sitio]
const ESCENAS := [
	["mar_surtidor", "sergio", "Mar · Sergio", "Sergio"],
	["mie_perro", "claro", "Mié · El claro", "Claro"],
	["sab_sendero", "arena", "Sáb · Sendero", "Boca"],
	...
]
const PUNTOS := {"Claro": [Vector3(...), Vector3(...)], ...}
## Perfiles: las decisiones ya tomadas al llegar al salto.
const PERFILES := {
	"enfrenta": {"madre": "medias", "sergio": "mujer", "tapar": "miro", "noticia": "escucho", "celular_cami": "guardo", "mensajes_cami": "abrio"},
	"evade": {"madre": "ignoro", "sergio": "chiste", "tapar": "volvio", "noticia": "cambio", "celular_cami": "tiro", "mensajes_cami": "borro"},
	"mixto": {"madre": "mentira", "sergio": "mujer", "tapar": "no_miro", "noticia": "escucho", "celular_cami": "sin_mirar", "mensajes_cami": "abrio"},
}

static func indice(d) -> int
static func iniciar(d, i: int, perfil := "mixto")   # reconstruye datos: lo vivido antes del salto
static func mover(d, i: int)
static func dias() -> Array                         # [[rótulo del día, primera fila, última fila]]
```

`iniciar()` aplica las decisiones del perfil **sólo de los días anteriores al salto** y llama a `dia.saltar()` de cada día previo, que **sólo llena `datos`** (lo que ese día habría dejado: la tierra, el auto, el celular de ella, la bandeja). Después, una sola llamada a `dias.reponer()` arma el mundo. No hay cinco reconstrucciones encadenadas: es donde hoy más se rompe (por eso existe `prueba_desvio_dev`). El panel (`dev.gd`) pasa a tener:

- **Escenas**: plegado por día, con el perfil elegido arriba.
- **Trama** (nueva, reemplaza los botones «flecha» y «patrulla», dev.gd L79 y L224-226): día, tramo, paso, las seis decisiones editables, `enfrenta()` y las frases de la confesión que quedarían tachadas; «forzar susto» por id (reales y de culpa); «cortar la luz», «apagón», «arrancar el generador»; «arena siguiente», «alerta a 1» y «captura».
- **Mundo, Registro, Mate, Tareas**: como hoy.

`medicion/medir_rendimiento.gd` (L444, L529) y `medir_tirones.gd` pasan a barrer `dias_dev.ESCENAS`. Como son más de 24, la medición barre **una fila por tramo** (la primera) para `ETAPA_MAX` y todas las del sábado.

### 1.8 Pruebas por día y la del jugador despistado

Todas son `juego/pruebas/prueba_*.gd`: `herramientas/verificar_demo.py` las toma solas.

| Prueba | Qué comprueba |
|---|---|
| `prueba_tramos` | Coherencia de la tabla: horas que no retroceden dentro de un día, ningún día cruza las 00:00, cada tramo tiene aspecto de luz conocido por `desvio_luz`, estado sonoro válido, al menos una fila en `dias_dev.ESCENAS` y una sección en `textos.md`. **Recorre los 24 tramos preguntándole a cada sistema** (luz, campo sonoro, caserío, rutinas, actores, celular, libreta, hud) y falla si alguno no reconoce el id. Es la red contra las fallas silenciosas. Durante el paso C2 del corte corre contra los dos directores. |
| `prueba_martes` … `prueba_sabado` | Recorrido feliz del día de punta a punta y **las ramas de cada decisión del día, con su omisión,** hasta el cierre; lo que el día deja en `datos`; que el cierre guarde. |
| `prueba_despistado` | Reemplaza a `prueba_trabas`. Para cada tramo de `Tramos.TRAMOS`, tres jugadores: el que no hace nada, el que se va lo más lejos que puede y el que toca todo lo que tiene cerca. Falla si un objetivo queda vacío, si pasan más de **100 s sin pista** (`SIN_PISTA`) o si el tramo no termina solo antes de su tope. **No lleva ninguna lista de excepciones**: los 24 tramos tienen que terminar solos, las seis decisiones incluidas y las arenas del sábado incluidas. La única espera es la que la tabla declara (`espera` en `sab_final`), y ahí se exige que el paso no quede mudo más de 40 s. Cambios al arnés heredado: (1) el tiempo corre con `j.tick(DT)`, no con una lista a mano; (2) **cada fila se simula hasta su tope completo** (240 o 420 s), no 140 s; (3) **alcanzabilidad**: para cada acción obligatoria de cada paso, `gente._pisable` desde el punto de entrada del salto hasta un punto a menos de 1,6 m del área, y un rayo con máscara 1 \| 2 desde los ojos de Nico que pegue en esa área y no en un cuerpo (un prompt tapado por la tranquerita o por el tala caído falla acá). |
| `prueba_dias_guardado` | Guardar y retomar en cada cambio de día y a mitad de un tramo de cada día; un `…cfg.desvio` con `version: 2` y fase `turno` no habilita «Continuar» y sigue en el disco después de guardar; retomar dentro del sábado vuelve a la entrada de la arena; **guardar, retomar y saltar al mismo punto dan el mismo volcado de nodos de trama** (§1.5). Conserva el guardado centinela de `prueba_desvio_dev.gd` (L14-18). |
| `prueba_dias_dev_martes` … `_sabado` | Una prueba por día, para no pasar el tope de 600 s por prueba de `verificar_demo.py` (L38). Cada fila de `ESCENAS` del día: sin errores, objetivo no vacío, Nico sobre piso. **Los tres perfiles sólo en la primera fila de cada día; `mixto` en el resto.** |
| `prueba_conciencia` | Las 64 combinaciones de enfrentar o evadir (§3.2): HUIR y ENTREGARSE siempre disponibles; las tachadas de la confesión dan lo que dice la tabla; «Perdoname» nunca se habilita; una decisión cuenta una sola vez; `vencer()` aplica la omisión a las seis. |

`herramientas/verificar_demo.py` imprime la duración de cada prueba y avisa a partir de 300 s: una prueba que se acerca al tope se parte, no se recorta.

**Lo que una prueba sin ventana no ve** (todo corre con `--headless`): el CRT no se crea (`interior._connect_feed` vuelve en L975), `turno.precalentar()` vuelve sin hacer nada (L322-324), «cero luces visibles» mide banderas y no la imagen, y un cuadro de 30 ms no se puede medir. Tres consecuencias:

1. **Las cámaras secundarias se crean también sin ventana** (se saltea sólo el dibujo), y existe `j.camaras_ajenas()`: la lista explícita de cámaras que no son de Nico. La regla de Camila se prueba sobre esa lista (§3.7).
2. **Un recorrido con ventana por día** (`juego/medicion/recorrido_<día>.gd`, con entrada real por `Input.parse_input_event`, capturas en los beats) es entrega obligatoria de cada paquete de día y paso obligatorio del cierre.
3. Lo que es de imagen o de tiempo de cuadro se mide con `medir_rendimiento.gd` y `medir_tirones.gd`, no en `prueba_*`.

Las pruebas de cada sistema nuevo están en §3 y en la tabla de paquetes (§5).

## 2. Qué se borra, qué se vacía y qué se conserva

### 2.1 Código

**Se borra** (archivo entero, con sus pruebas, en el corte):

| Archivo | Líneas | Antes de borrar se rescata |
|---|---:|---|
| `desvio.gd` | 2.582 | El esqueleto de §1.3 pasa a `dias.gd`. Nada más: las fotos del sobre son arte fijo, no cuadros de la partida. |
| `desvio_ruta.gd` | 608 | Nada. |
| `desvio_casilla.gd` | 350 | Nada. |
| `desvio_auxilio.gd` | 218 | Nada. |
| `desvio_alba.gd` | 202 | La puesta del patrullero (`movil`, L7) pasa a `finales.gd`. |
| `desvio_retiro.gd`, `desvio_micro.gd` | 133, 132 | Nada (los usa `plano_final.gd`: se rehace junto). |
| `desvio_terror26.gd`, `desvio_contragolpe.gd` | 182, 67 | **La cámara lateral del monitor** (`desvio_terror26._monitor`, L171-181, lente en (11,2, 3,3, 3,6), mira el costado del depósito) pasa a `interior.gd` como segunda vista del CRT, «Cámara 2 · costado»: es la que muestra a Julián junto al auto de Nico el viernes. El haz ajeno bajo la chapa (contragolpe L54-63) es referencia para `linterna.gd`. |
| `desvio_asedio.gd` | 446 | **Molde de la persecución**: `_percibir` (L231-256), `_golpe` (L212), `_encarar` (L260-283), `_continuar` (L284), `volver` (L420). Se copia a `persecucion.gd` antes de borrar. |
| `desvio_siesta.gd` | 547 | **Molde del miércoles**: topes, ladridos que se callan, `indicacion`/`pendientes`/`epilogo`. Se copia a `dia_miercoles.gd`. |
| `desvio_vigilia.gd` | 367 | El auto que entra, para y se va en punto muerto (`PASOS`, `TOPE`) pasa a `acecho.gd`. |
| `desvio_inquietud.gd` | 590 | El fijo que suena y nadie habla (`eco_disponible`/`atender_eco`, L316-342) pasa a `llamadas.gd`; `_banquina` (L232), a `acecho.gd`; `_marcar`/`_hecho` (L210-219), a `sustos.gd`. |
| `desvio_espontaneos.gd` | 524 | **El planificador no se porta** (D15). A `sustos.gd` pasan sólo `_mira_hacia` (L275), la telemetría de percepción (`_percibir` L457-490) y `notas`. |
| `pasado.gd` | 434 | El motor de llamadas (`LLAMADAS` L6-12, `avanzar` L63, `llamar` L98, `_empezar`/`_sonar`/`_perder` L107-135, `atender` L139, `perdidas` L345, `_callar` L186) pasa a `llamadas.gd`. |
| `casa_nico.gd` | 221 | Sólo la constante `PLANTA` (L5), que usan `turno.gd` L462, `afueras.gd` L2122 y `audio.gd` L1231 para saber si un punto está adentro de la casa: se muda a `hogar.gd` antes de borrar. |
| `verdulero.gd` | 196 | Nada de la feria. Aníbal queda como primer cliente del martes (un actor de `desvio_actores`, sin archivo propio). |
| `medicion/desvio_dev.gd` | 124 | El patrón de `iniciar`/`indice`/`mover` (L41-124). |

**Se vacía** (queda el archivo y el motor; se saca el contenido de la trama):

| Archivo | Qué se saca | Qué queda |
|---|---|---|
| `episodio.gd` (444) | La planilla con birome de `preparar()` (L79-108); `GESTOS`, `GESTOS_LUGAR`, `EXPRESIONES` por nodo viejo (L283-332); `SIN_AVISO` (L49); el mapa de voces por actor (L204-250). | Señales, `hablar`, `responder`, `medir`, `fijar_hora`, `elegir_modo`, `corte_shop`, `VIDRIO`/`FIJO`/`MONITOR`/`MOSTRADOR`. |
| `desvio_actores.gd` (822) | `VISITAS`, `SITIOS`, `VIALES` (L26-48), el vestuario de Beto (`_reparto` L99-190), `presionar`/`rodear`/`_desde_lateral` (L490-528). | La puesta del playón: `_entrar`, `_recorrido`, `_mover`, `_camino`, `_esperar`, `despedir`, `listo`, `interlocutor`, Sergio en la caja. |
| `desvio_luz.gd` (400) | `HORAS` por fase (L8-29) y los casos por id (L250-256, L266). | El cielo, la mezcla entre presets y `_luces`. Pasa a aspectos con nombre (§3.4). |
| `desvio_vida.gd` (435), `desvio_pueblo.gd` (179), `desvio_sobresaltos.gd` (210) | Las listas por fase (vida L54-85, sobresaltos L4). | La vida del pueblo y los sustos según lo que hace Nico, indexados por la tabla de tramos. |
| `desvio_mapa.gd` (241) | El croquis viejo. | El visor; se redibuja con el fondo. |
| `desvio_entrada.gd` (95) | El plano de apertura viejo. | El patrón. |
| `facon.gd` (395) | Toda la defensa contra Beto (`responder` L223-242, `amenazar` L228, `trabar` L264, `asedio` L285-355, `zafar` L318, `ropero`, `epilogo` L372) y `CON_FACON` (L14-31). | El facón como herramienta. El ancla del agarre (L310-314) se muda a `persecucion.gd`. La muerte de HUIR **no** se hace acá: es una escena armada de `finales.gd`. |
| `plano_final.gd` (239) | Los planos `colectivo`, `amanecer`, `renault`, `planilla` y la `variante`. | `rodar()` y la cámara; dos planos nuevos (§3.12). |
| `celular.gd` (648) | `mensajes()` (L82-104), `contactos()` (L72-73), `aviso_pendiente()` (L155-179), `senal()` (L108-117), `bateria()` (L122-124), el salto automático de `abrir()` (L182-193). | El aparato entero: dibujo, navegación, menú, linterna, tonos, viborita. |
| `charlas.gd` (121) | `_nota()` (L30-90). | `agregar`, `anotar`, `lista`, `gente`. La tabla nueva sale del guion. |
| `libreta.gd` (536) | `apuntes()` (L207-283), `_minutos_turno()` (L286-288), la fecha fija (L443). | El objeto: atril, pestañas, paginado, tachado. |
| `inquietud.gd` (1.233) | El planificador (`ETAPAS` L36, el corte de L301-306) y los comentarios de Nico que explican (`decir` L1137). | Los eventos como funciones públicas que llama el día: la F-100 (base del auto lento), la sombra del vidrio, el ripio. `_a_la_vista()` (L608) pasa a `a_la_vista()`. |
| `hogar.gd` (394) | Las notas y los objetos de la trama (bolso, carta documento, tele con la cancha). | La casa como decorado cerrado: se ve en el plano fijo de apertura del martes (S1) y la puerta no abre. |
| `laguna.gd` (1.157) | `TEXTOS` (L51-80) y el hallazgo de la llave (`RAROS` L37). | La laguna queda **cerrada con la tranquera**, fuera de la campaña (D8). El sombreador del agua y la neblina (`_niebla_mat` L268) los reusa `tajamar.gd`. |
| `afueras.gd` | `CLIMAX` y `climax()` (L65, L2337, L2352-2375); `TEXTOS`/`HALLAZGOS` de la trama (L17-63). | Todo lo demás. `climax()` se borra y nace `cerco()` (§3.9). Ojo: hoy `climax()` no encierra a nadie (`forzar_climax` no lo fija nadie y `CLIMAX` son etapas heredadas que ya no ocurren): `cerco()` parte de código sin ejercitar y por eso nace con su prueba. |
| `turno.gd` | Las ramas por fase y por cinta (L710-732, L930-935), `mundo.tablero.sergio_habia_marcado` (L1084). | El montaje. |
| `dev.gd`, `escenas_dev.gd` | Lo de `DesvioDev` (dev.gd L79, L224-226, L297). | El panel. |

Tablas por nombre de fase o de etapa en archivos que por lo demás no cambian de función; pasan a leer `Tramos.rasgo()` o `j.desvio`, o se borran (§1.2): `campo_sonoro.gd` (L195-196, L259-261), `caserio.gd` (L51), `rutinas.gd` (L12-25, L573), `paisaje.gd` (L40-62), `calle.gd` (L285-331, y `j.desvio.vida.picadito` en L210 y L256), `perro.gd` (L2364-2383), `mostrador.gd` (L580-584), `hud.gd` (L207-210), `direccion.gd` (`TRAMOS` L10-16), **`audio.gd`** (L411-414, L1503, L1560-1566, L1591, L1650-1660), **`paseo.gd`** (L42, L65, L98, L105), **`tareas.gd`** (`TAREAS` L52-56 y la conexión a `cambio_etapa` de L143), **`inquietud.gd`** (L36, L301-306), **`afueras.gd`** (L65-85), **`personas.gd`** y **`objetos.gd`** (`_reaccion`, L1251-1258, nombra a `ruben` y `hombre`), `carteles.gd` y `conversacion.gd`.

Miembros internos de `j.desvio` que hoy se usan desde afuera y que el director nuevo no tiene: `ruta.casilla` (bicicleta.gd L374, desvio_vida.gd L242), `vida.picadito` (calle.gd L210, L256), `pasado.billetera` (descanso.gd L168), `elenco.asedio` (facon.gd L260, L354). GDScript recién falla al pasar por la línea: el paso C1 del corte hace el `grep` de `j\.desvio\.` contra los miembros que expone `dias.gd` (§1.3), y otro de `historia\.etapa` y `h\.etapa`.

**Se conservan**, con los agregados que les toquen por paquete (§5): `taller.gd`, `edificio.gd`, `interior.gd`, `playa.gd`, `mostrador.gd`, `tareas.gd`, `objetos.gd`, `mate.gd`, `descanso.gd`, `personas.gd`, `conversacion.gd`, `titulo.gd`, `pantallas.gd`, `hud.gd`, `ajustes.gd`, `nico.gd`, `audio.gd`, `campo_sonoro.gd`, `clima.gd`, `luces.gd`, `utileria.gd`, `cercania.gd`, `caserio.gd`, `calle.gd`, `rutinas.gd`, `vecinos.gd`, `animales.gd`, `perro.gd`, `manos.gd`, `radio.gd`, `gomeria.gd`, `bicicleta.gd`, `paseo.gd`, `bolsillos.gd`, `registro.gd`, `copy.gd`, `menu_estilo.gd`, `direccion.gd`, `desvio_auto.gd`, `desvio_parabrisas.gd`, `desvio_cobro.gd`, `desvio_foto.gd`.

### 2.2 `juego/copy/textos.md`

Hoy: 7.509 líneas y 2.221 claves. Las secciones Mañana a Finales (L28-3243) son el guion de El Desvío: 931 claves, de las que unas 190 son de mecánica (tareas, carga y cobro, ventanilla, monitor) y siguen sirviendo.

En el corte:

1. Se **mueven** fuera de la trama las claves de mecánica (las secciones «Preparar el shop» L1008, «Carga y cobro» L1711, «El pasajero pide cambio en la ventanilla» L1354 y lo que quede vivo de «Monitor de la caja» L1968) a `## Estación`, **sin cambiarles la clave**.
2. Se **borran** las demás claves de Mañana a Finales (unas 740), `prologo.relato_nico` incluido, las 35 `movi.*` de mensajes y llamadas, las 67 `pasado.*`, las 68 `casa.*`, y fuera de la trama lo atado a ella: «Apuntes personales» (L6377-6473), «Conversaciones» (L6474), «Apuntes · el pasado de Nico» (L6575), lo que corresponda de «Anotaciones de turno» (L6619), «Nombres de personajes» (L6780), «Lo que el pueblo sabe» (L4070) y «Corrillos» (L3983).
3. Se **reescribe** la cabecera (L7-23): hoy describe a Nico «separado de Rocío, con deudas» y la regla de ambigüedad con Beto. La nueva lleva las dos capas de sustos y la regla de evasión visible.
4. Se **crean vacías** las secciones nuevas, una por dueño, para que los paquetes en paralelo no escriban en el mismo lugar:

```
## Martes        ## Miércoles      ## Jueves        ## Viernes       ## Sábado
## La persecución                  ## Finales       ## Cierres de día
## El celular de Nico              ## Corriente y generador           ## Linterna
## Estación      ## Tele           ## El fondo y el tajamar
```

Prefijos de clave (los del guion, §16): `martes.*`, `miercoles.*`, `jueves.*`, `viernes.*`, `sabado.*`, `julian.*`, `final.*`, `cierre.*`, `sms.*` (mensajes), `hilo.*` (el hilo de Cami, la casilla y el borrador), `movi.*` (la interfaz del aparato: es el prefijo que ya usa `celular.gd`), `nico.*`, `libreta.*`, `corriente.*`, `generador.*`, `linterna.*`, `tele.*`, `fondo.*`, `tajamar.*`, `dia.*`. No existen `buzon.*`, `cami.*`, `acecho.*` ni `culpa.*`: los sustos son de guion y sus textos van en la sección del día.

**Los textos del guion no se vuelcan a `textos.md` en el corte.** Cada paquete agrega la clave y su uso en el mismo commit. El guion trae unas 600 claves escritas: volcadas de una vez quedarían sin uso durante toda la obra y la validación estaría en rojo, o con una lista blanca enorme que taparía las huérfanas de verdad.

Cambios en los validadores, en el mismo corte:

- `herramientas/copy.py` sólo sale con error por claves faltantes, variables, repetidas o plata (L187); las «sin uso» son un listado. Así queda durante la obra. **El error por claves sin uso se activa recién en el paquete `cierre`** (tanda 2), con el guion ya volcado por los paquetes: si no, 740 claves huérfanas viajarían en el export (`include_filter` lleva `textos.md` entero).
- **Una sola convención para las claves que viven en datos.** `bandeja_datos.gd` (y cualquier otro `*_datos.gd`) guarda la clave completa como literal entre comillas. La regex `USO` (L33) sólo ve `Copy.t("…")`: se suma una regla que cuenta como uso **cualquier literal que coincida exactamente con una clave definida**, dentro de los archivos `*_datos.gd`. Lo mismo en `prueba_copy.gd`. No hay regex por prefijo.
- `prueba_estilo.gd`: sumar a `PAPELES` (L9-20) los prefijos `sms.`, `hilo.`, `cierre.`, `final.`, `julian.`, `tele.` y `viernes.volante` (un SMS de 160 caracteres o un cierre de día chocan contra el tope de 150 con tres oraciones, L100-103); cambiar `VEDADO` (L22-25) por la lista de nombres que la biblia nueva retira; sacar la regla sobre `"pasado.rocio"` (L98); bajar el piso de `textos.size() > 1500` (L86) a lo que quede después del corte y volver a subirlo al cerrar.
- `juego/copy/INDICE.md` guarda números de línea y se regenera. **Ningún paquete lo resuelve a mano**: en un conflicto se regenera con `python3 herramientas/copy.py`.

### 2.3 Pruebas existentes

Son 77 `prueba_*.gd` más la general. Clasificadas por nombre y por cuánto nombran la trama (conteo de `desvio`, ids de fase y nombres propios por archivo); el corte confirma cada una al abrirla.

**Se borran con la trama (26):** `prueba_desvio`, `prueba_desvio_agendas`, `_alba`, `_alcance`, `_asedio`, `_auxilio`, `_barrio`, `_casa`, `_casilla`, `_conocimiento`, `_continuidad`, `_dev`, `_firma`, `_indicios`, `_inquietud`, `_lectura`, `_retiro`, `_ruta`, `_tension`, `_terror26`, `prueba_pasado`, `prueba_siesta`, `prueba_espontaneos`, `prueba_feria`, `prueba_memoria_barrio`, `prueba_trabas`. Seis de ellas dejan su arnés a la que las reemplaza: `_asedio` → `prueba_persecucion` (simulación a paso fijo de 1/30 y `_pisable` en cada paso), `prueba_siesta` → `prueba_miercoles`, `prueba_trabas` → `prueba_despistado`, `_continuidad` → `prueba_dias_guardado`, `_dev` → `prueba_dias_dev` y `prueba_espontaneos` → `prueba_sustos`.

**Se adaptan (siguen probando un sistema que queda, pero nombran fases o personajes viejos) (27):** `prueba_desvio_actores` (38 ids de fase), `prueba_desvio_luz` (pasa a aspectos), `prueba_desvio_mapa`, `_parabrisas`, `_cobro`, `_sobresaltos`, `_vida`, `_pueblo` y `_entrada` (su archivo se vacía pero queda, §2.1), `prueba_personas` (34 ids de fase y 109 nombres de la trama: la más cara), `prueba_caserio` (16), `prueba_rutinas`, `prueba_convivencia`, `prueba_celular`, `prueba_nokio`, `prueba_libreta`, `prueba_manos` (la defensa con el facón), `prueba_estilo`, `prueba_menu`, `prueba_ajustes`, `prueba_ventanilla`, `prueba_interior`, `prueba_tareas`, `prueba_paisaje_sonoro`, `prueba_perro_entorno`, `prueba_laguna`, `prueba_caras`.

**Quedan como están (24):** `prueba_afueras`, `prueba_ambiente`, `prueba_animales`, `prueba_cercania`, `prueba_clima`, `prueba_coplanares`, `prueba_copy`, `prueba_descanso`, `prueba_dev`, `prueba_gomeria`, `prueba_hud`, `prueba_interacciones`, `prueba_luces`, `prueba_marca`, `prueba_mate`, `prueba_objetos`, `prueba_paisaje`, `prueba_paseo`, `prueba_perro`, `prueba_pisadas`, `prueba_radio`, `prueba_registro`, `prueba_sonido`, `prueba_vecinos`.

**Cuatro de las adaptadas no se adaptan en el corte**: `prueba_celular`, `prueba_nokio`, `prueba_libreta` y `prueba_manos` prueban sistemas que la tanda 1 rehace. Adaptarlas dos veces es tirar trabajo: el corte las deja **pendientes con dueño** (un `push_warning` al empezar y salida 0, con el nombre del paquete que las debe: `nokio` las tres primeras, `sigilo` la última), y el dueño las entrega rehechas. `verificar_demo.py` lista las pendientes al final para que no se pierdan.

Regla del corte: **primero se separan las pruebas de sistemas del mundo de las de trama** (que cada una de las 51 que quedan pase sin `desvio.gd`), y recién después se borra. Si no, al borrar el director se pierde también la red que hoy protege mostrador, tareas, perro, laguna, clima y luces.

### 2.4 Documentos

`docs/diseno/NICO.md` manda lo contrario de la historia nueva («Nunca tuvo causa penal. Nunca le pegó a nadie», «Nadie muere ni queda herido de gravedad», «Lo que hay que evitar: … voces en la cabeza», «Que Nico sea culpable», «Que el pasado se resuelva») y su línea 3 ordena corregir el texto y no el documento. **Se reemplaza en el paso C1 del corte, antes de que nadie programe**: quien lo lea va a suavizar la historia. La biblia nueva es la sección «Quién es quién» del guion; `NICO.md` pasa a ser esa sección más la lista de nombres vedados (Rocío, Vero, el Ruso, el Gallego, Beto, Mariana como personaje). `GUION-3.0.md` queda como histórico con una línea arriba que lo diga. `CLAUDE.md` del repo: el mapa del código y el principio «sin nada sobrenatural» se reescriben con la regla de Camila (§3.7). `docs/Pruebas.md` y `docs/README.md` se rehacen al cierre.

## 3. Sistemas nuevos

### 3.1 Paso de día

Hoy no existe: una sola jornada, sin dormir ni fecha. Vive en `dias.gd`.

```gdscript
func cerrar_dia()            # lo llama el último paso de cada día
func _abrir_dia(n: int)
signal dia_cerrado(n: int)
signal dia_abierto(n: int)
```

Secuencia de `cerrar_dia()`:

1. Vencen las decisiones del día (`conciencia.vencer(dia)`): las seis tienen omisión.
2. `j.direccion.fundir(1.0, 1.6)` y `sonar(-60, 1.6)` (direccion.gd L93, L107).
3. El pensamiento de cierre: `ui.relato()` con las claves de `dia.cierre()` (una por variante de lo decidido, `cierre.martes_madre_mentira`). La placa de `relato()` está clavada a `menu.episodio` y `prologo.lugar` (pantallas.gd L623-627): se le agregan dos parámetros.
4. Reinicio: `j.tareas.reiniciar()`, objetos sueltos a su lugar **salvo los de meta `trama`** (§1.5), mate, puertas, bici, `corriente.volver()`, batería del Nokio a 1,0.
5. `dia += 1`, `guardar()`, `reponer()`, Nico al punto de entrada del día (el auto, al costado del depósito; el sábado, la banquina: llega caminando).
6. `ir(Tramos.primero(dia))`, `ui.corte(nombre_dia() + "  ·  " + fecha(), frase)` (pantallas.gd L701) y `j.direccion.despertar()` (L137).

No hay acción de dormir ni lugar donde dormir (S1): el día se cierra cuando Nico sube al auto, o el viernes cuando sale caminando del playón.

**La entrada a un día no es una entrada de tramo.** Detrás de la placa del día se pueden recorrer miradores y ánimos (§4.2): `medir_rendimiento.gd` la mide aparte, como `carga_dia`, con tope propio de **1,5 s**; el tope de 50 ms (`ETAPA_MAX`) rige desde que la placa se va.

Prueba: `prueba_dias_guardado` y cada `prueba_<día>`.

### 3.2 Puntos invisibles (`juego/conciencia.gd`)

Miden enfrentar contra evadir, no «ser bueno». Son una función de `datos.decisiones`. La tabla es la del guion (§13).

```gdscript
extends RefCounted
## [id, día, valores que cuentan como enfrentar, valores que cuentan como evadir, valor por omisión]
const DECISIONES := [
	["madre", 0, ["medias"], ["mentira", "ignoro"], "ignoro"],
	["sergio", 1, ["mujer"], ["plata", "chiste", "nada"], "nada"],
	["tapar", 1, ["miro"], ["volvio", "no_miro"], "no_miro"],
	["noticia", 2, ["escucho"], ["cambio", "mudo"], "mudo"],
	["celular_cami", 2, ["guardo"], ["tiro", "sin_mirar"], "sin_mirar"],
	["mensajes_cami", 3, ["abrio"], ["borro", "cerrados"], "cerrados"],
]
## Con cuánto se destacha cada frase de la confesión. «Perdoname» no está: no se destacha nunca.
const CONFESION := {"callar": 0, "irse": 2, "mate": 4}

func montar(director)
func decidir(id: String, valor: String)      # una sola vez por id; la segunda no cambia nada
func decision(id: String) -> String
func vencer(dia: int)                        # aplica la omisión a lo que quedó sin decidir ese día
func enfrenta() -> int                       # de 0 a 6
func puede_decir(frase: String) -> bool      # "callar" | "irse" | "mate" | "perdon" (siempre false)
func opciones_final() -> Array               # [["entrega", clave, true], ["negar", clave, bool], ["huida", clave, true]]
func opciones_confesion() -> Array           # [[frase, clave, habilitada]]
```

- **HUIR y ENTREGARSE no se tachan nunca.** Los puntos gradúan qué puede decir Nico cuando se entrega: con 0 o 1, sólo «…»; desde 2, «No la dejé irse.»; desde 4, «La maté yo.». «Perdoname.» está siempre tachada.
- **Las seis tienen omisión y la omisión siempre es evadir.** Ningún punto se gana sin hacer nada, y ninguna decisión bloquea el cierre del día. Cada omisión la dispara un hecho del mundo, no un diálogo que espera: `tapar` vence al subir al auto o a los 240 s junto al baúl; `celular_cami`, cuando la alarma deja de sonar (la cuarta vez); `mensajes_cami`, cuando el Nokio se cierra (Atrás, o 120 s). `conciencia.vencer(dia)` las aplica siempre, en el cierre.
- `tapar` = `"miro"` exige un acto: apuntar al baúl (se ve la pala) y cerrarlo, o agarrar la pala y dejarla en la tranquerita.
- `noticia`: el contador de 40 s no arranca hasta que la tele entra en la vista de Nico (§3.13).
- `mensajes_cami` = `"abrio"` recién al pasar el SMS del 6/11 en la hoja de lectura; salir antes deja `"cerrados"`.
- **Nunca al HUD ni a la libreta.** A `h.medir()` van con ids neutros (`d1` a `d6`), no con el nombre de la decisión: `ritmo.csv` es un archivo que la pantalla final invita a mandar. La pestaña Trama del panel F1 sí los muestra (el EXE de jugador no trae el panel).

Prueba: `prueba_conciencia` (las 64 combinaciones de enfrentar o evadir: 7 dejan sólo «…», 35 abren «No la dejé irse.», 22 abren además «La maté yo.»; con cada valor de evasión el resultado es el mismo que con cualquier otro).

### 3.3 El Nokio: bandeja, hilo de Cami y llamadas

Tres archivos, para separar datos de dibujo antes de sumar modos (`celular.gd` es un solo `Control` de 648 líneas con un `match` de modos):

**`juego/bandeja_datos.gd`**: la tabla, una fila por mensaje, con id estable. **La clave de copy va completa y literal** (§2.2).

```gdscript
## [id, día, minutos (-1 = ya estaba), remitente, clave del texto, respuestas [[clave, valor, tachada]], carpeta]
const SMS := [
	["red_buscaron", -1, -1, "aviso", "sms.red_buscaron", [], ""],
	["red_casilla", -1, -1, "casilla", "sms.red_casilla", [], ""],
	["mama_domingo12", -1, -1, "mama", "sms.mama_domingo12", [], ""],
	["mama_martes", 0, 1324, "mama", "sms.mama_martes", [["sms.mama_martes_r_medias", "medias", false], ["sms.mama_martes_r_mentira", "mentira", false]], ""],
	["mama_miercoles", 1, 1092, "mama", "sms.mama_miercoles", [...], ""],
	["mama_viernes_tres", 3, 1101, "mama", "sms.mama_viernes_tres", [["sms.mama_viernes_r_no_fui", "mintio", false], ["sms.mama_viernes_r_hijo", "hijo", false], ["sms.mama_viernes_r_fui", "", true]], ""],
	...
]
## El hilo de Cami no son filas: son dos textos largos (hilo.cami, hilo.casilla) y un borrador (hilo.borrador).
const CAMI := {"recibidos": 10, "enviados": 17, "hilo": "hilo.cami", "casilla": "hilo.casilla", "borrador": "hilo.borrador"}
```

**`juego/bandeja.gd`**: el modelo.

```gdscript
func montar(director)
func visibles() -> Array                    # filas ya llegadas y no borradas, la más nueva arriba; «Cami (3)» es una fila
func estado(id: String) -> String           # "nuevo" | "leido" | "borrado"
func marcar(id: String, estado: String)
func responder(id: String, opcion: int)     # guarda sms_envio y avisa al día (d.responder("sms:" + id, opcion)); una tachada no se puede elegir
func sin_leer() -> int
func llegar(id: String)                     # el día o el reloj lo hacen entrar; suena si hay señal y está prendido
func pendientes_de_entrar() -> Array        # lo que llegó con el teléfono apagado o sin señal
func cami_estado() -> String                # "cerrados" | "abrio" | "borro"
func cami_abrir()                           # abre la hoja de lectura (hud.leer)
func cami_borrar()
func reponer(datos: Dictionary)
```

**`juego/llamadas.gd`**: el motor de `pasado.gd` con otra tabla (`[id, tramo, segundos, quién, línea ("nokio" | "fijo")]`). Sirve para las perdidas de la madre, la llamada muda del martes por el fijo (`j.sonido.llamada(h.FIJO)` y `descolgar()`, audio.gd L1722-1730), los empujones de Sergio el jueves (al Nokio: el fijo no se oye desde la casilla) y Julián el sábado. `_callar` pasa a `callar()`, público.

Cambios en `celular.gd`:

| Qué | Cómo |
|---|---|
| Apagado al empezar | `datos.nokio_prendido`. Pantalla negra con `movi.prender`; al prender entran de golpe los avisos y los SMS acumulados, un `timbre()` cada 1,2 s. `hud.refrescar_atajo()` (hud.gd L510) no enseña la tecla hasta que Sergio o el guion lo traigan. |
| No lee solo | `abrir()` deja de saltar al último mensaje y de marcarlo (L186-189, L258). Abre siempre en el menú. |
| El aviso de la compañía | `sms.red_buscaron` trae números; el aparato muestra debajo de cada uno «Usar número → Mamá» si está en la agenda. |
| La fila de Cami | En la bandeja, una fila «Cami (3)». De martes a jueves, aceptar sobre ella no entra: cierra con el pensamiento de Nico por `j.hud.aviso(Copy.t("nico.ahora_no"))`. Es, con «Llamar *555», el único uso de esa clave. |
| Subir solo | `celular.presentar(fila, modo)`: el día lo abre con una fila marcada y un modo ya puesto. Lo usa `vie_mensajes` (la fila de Cami con `opciones` abierto). |
| Modo `opciones` | Abrir / Borrar todos / Atrás. |
| Modo `confirmar` | Calcado del modo `aviso` (L281, L587-588): «¿Borrar 10 recibidos y 17 enviados?». |
| **El hilo y la casilla** | **No son modos del aparato.** «Abrir» llama a `j.hud.leer()` (hud.gd L917): hoja a pantalla completa con la letra de Ajustes, el marco del Nokio arriba, cada mensaje con su fecha y los de ella partidos con «1/2», «2/2». `hud.leer` suma: una marca de avance (para saber cuándo pasó el SMS del 6/11), «mantener Atrás para salir» y, para la casilla, texto letra por letra con las pausas de `Pantallas._pausa()` (L596, que pasa a `pausa()`), un pip por letra y el ambiente bajo (`llamadas.callar(true)`). El texto se muestra siempre: no depende del ajuste de subtítulos. |
| Modo `borradores` | Entrada del menú. Un solo mensaje (`hilo.borrador`), con su fecha. El jueves el día lo abre con `presentar()` y anima el cursor una vez (`hilo.borrador_sigue`); después queda quieto para siempre. «Borrar» no hace nada. |
| Respuestas tachadas | La lista de respuestas de un SMS admite una tachada (la raya de `pantallas._marcar`): «Fui yo.», el viernes. |
| Señal por lugar | `senal()`: 2 en la estación y la ruta, 4 en el pueblo, 0 en el fondo (`Fondo.ZONAS`). Deja de depender de la hora (L109) y lo mismo en el motor de llamadas (pasado.gd L71, L101). |
| Batería | `bateria()` desde el arranque del día (`h.minutos - Tramos.minutos(Tramos.primero(dia))`), no desde las 10:37 (L123). |
| Llamar a Cami | Desde la agenda: `movi.llamar_cami` (modo `aviso`). Pista justa. |
| Llamar a Julián | De martes a jueves cierra sin texto; el viernes, `movi.llamar_julian`; el sábado después del fijo, **suena en el mundo** (`persecucion.ruido()` en la posición de Julián, con el tono polifónico). |
| Sin respuesta | Un mensaje sin respuestas deja vacía la tecla izquierda (L260-261): es el último SMS de la madre en ENTREGARSE, sin tocar nada. |
| Luz mínima | La pantalla abierta es una luz chica que **no se pierde nunca** (§3.6): `Linterna.luz_propia()` la cuenta. |

Pruebas: `prueba_bandeja` (ids estables: insertar un mensaje no corre el estado de los demás; el que no abre nunca el celular; el que borra todo; el que no contesta: vence como `ignoro`; la fila de Cami no abre hasta `vie_mensajes`; `presentar()` deja el submenú abierto; salir antes del 6/11 deja `cerrados`; borrar pide confirmación; una respuesta tachada no se elige), y `prueba_nokio` y `prueba_celular` rehechas (quedaron pendientes en el corte, §2.3).

### 3.4 Luz y clima por aspecto

`desvio_luz.gd` pasa de 20 filas por fase a **ocho aspectos con nombre** que cada tramo elige en su columna:

| Aspecto | Base (fila vieja) | Qué cambia |
|---|---|---|
| `tarde`, `atardecer`, `noche`, `noche_cerrada`, `tormenta` | Las filas actuales que correspondan (`turno`, `relevo`, `matrimonio`, `comprobar`, la de la tormenta) | Nada: se renombran. |
| `niebla` | `noche_cerrada` | `fog_density` alta desde `_bruma()` (L311). Gratis: es del entorno. Cuidar el tope de `RANGO` 125 m (afueras.gd L106). |
| `corte` | `niebla` | Sin corriente en la estación; el pueblo con luz. |
| `apagon` | `noche_cerrada` | Sin alumbrado en ningún lado, niebla en el fondo, cielo con algo de luna para que se lea la silueta del monte, y **destellos de cielo** cada 20 a 40 s (un uniforme del sombreador `CIELO`, clima.gd L31-76: no es una luz, no proyecta, no ilumina el suelo). |

```gdscript
func aspecto(nombre: String, segundos := 12.0)   # reemplaza a fase(id)
func apagon(valor: bool)                         # estado propio, separado de _luces(0.0)
```

`apagon()` existe porque hoy `_luces(0.0)` quiere decir «es de día»: activa `cast_shadow` en los lotes de casas (L381-386) y llama a `playa.corriente` (L380-389). En el apagón no se prende nada **y no proyecta nada**.

El alumbrado de calle está horneado en una textura fija (`afueras._alumbrado`, afueras.gd L236) que los sombreadores usan como emisión (L454-460) y como tinte del pasto (L2170, L2188), sin intensidad: con los faroles apagados quedarían manchas de luz en el suelo. El corte le suma un uniforme `alumbrado` (0 a 1) y la función `afueras.alumbrado(factor)` (gancho, §5.2); quien la llama es `corriente.gd`. Compila en la carga.

**No hay nieve** (es noviembre; guion §2). `clima.gd` no suma estados.

Prueba: `prueba_desvio_luz` adaptada (cada aspecto de la tabla existe; en `apagon` ninguna luz del grupo `red` tiene energía; ningún lote proyecta sombra).

### 3.5 Corriente, apagón y generador

**`juego/corriente.gd`** (nodo en `j.corriente`): el único dueño.

```gdscript
signal cambio(estado: String)
var estado := "red"                    # "red" | "corte" | "generador" | "apagon"
func cortar(alcance := "estacion", parpadeo := 0.0)   # "estacion" → corte; "pueblo" → apagon
func volver()
func generar(valor: bool)              # lo llama generador.gd: corte ↔ generador
func parpadear(lugar: String, segundos: float)   # un tubo viejo, la tormenta: con dueño y con registro en datos.sustos
func hay(lugar: String) -> bool        # "shop" "deposito" "bano" "playon" "totem" "gomeria" "pueblo"
func registrar(lugar: String, al_cambiar: Callable)   # quien tenga luces de red se anota y deja de decidir solo
func reponer(datos: Dictionary)
```

| Estado | Shop | Depósito y baño | Playón y tótem | Heladeras, radio, tele, CRT | Pueblo |
|---|---|---|---|---|---|
| `red` | sí | sí | sí | sí | sí |
| `corte` | emergencia | no | no | no | sí |
| `generador` | tubos al 60 % | sí | no | sí | sí |
| `apagon` | no (ni emergencia: batería agotada) | no | no | no | no |

**Los registros los siembra el corte** (C2, §5.2), cada uno con el callback que ya existe en su archivo, para que el paquete de la corriente no tenga que tocar archivos ajenos: los tubos (`edificio.corte_shop`, L466), la marquesina y las columnas (`playa.corriente`, L194; columnas L514-518), las teclas (`utileria.luz`, L224), el neón (`luces._pintar_neon`, L710), la gomería (`gomeria._interruptor`, L429), las heladeras (`audio._cortar_heladera`, L1542), la radio (`radio.cortar`, L206), el CRT y la tele (`interior.gd`), los faroles y las ventanas del pueblo (`caserio._vivir`, L643-651), la baliza (`caserio.baliza_apagada`), los eventos de `inquietud.gd` (`_prender`) y el alumbrado (`desvio_luz.apagon`, `afueras.alumbrado`). Toda luz de red entra al grupo `red`.

Regla: fuera de su callback, nadie cambia `visible` ni `light_energy` de una luz de red. `tareas._parpadeo` (L1501) deja de guardar y restaurar energías por su cuenta: llama a `corriente.parpadear()`. `edificio.corte_shop()` hoy pone la energía en cero (L470-473) y `playa.corriente()` oculta: **todas pasan a ocultar** (una luz en cero puede seguir costando; ver §4).

`episodio.corte_shop()` multiplica toda la vista 3D por un color oscuro si Nico está adentro durante el corte (L362-366). Con linterna también apaga el haz: se saca ese multiplicador y se deja que la oscuridad la den las luces.

**`juego/generador.gd`**: una casilla de chapa detrás del depósito, sobre el ripio del fondo, a la vista de la boca del sendero (el jueves lleva al jugador hasta ahí), **y el pilar de luz** en el borde del playón del lado de la ruta (una caja con tapa y una llave de cuchilla: un prop y una acción).

```gdscript
var estado := "apagado"       # "apagado" | "cebado" | "andando" | "ahogado" | "roto"
func montar(juego)
func accion(id: String) -> bool     # generador_canilla, generador_cebador, generador_piola, generador_apagar, pilar_llave
func pilar(baja: bool)              # el jueves la baja Julián; Nico la sube en el cierre
func romper()                       # el sábado: sin capuchón de bujía. Rastro real: lo hizo Julián
func reponer(datos: Dictionary)
```

Arranque: abrir la nafta, cebar, tres tirones de la piola (el tercero arranca; sin nafta abierta, se ahoga y hay que esperar 8 s). Al arrancar llama a `corriente.generar(true)`: no hay tablero de transferencia ni bidón. Sonidos: `generador_tiron`, `generador_marcha`, `generador_ahogo`, `llave_cuchilla`.

Pruebas: `prueba_corriente` (en `apagon`, 120 s con `j.tick` andando, `corriente.parpadear`, los eventos de `inquietud`, las teclas y un cambio de aspecto: cero luces del grupo `red` visibles; al volver, cada lugar queda como estaba) y `prueba_generador` (orden bueno, orden malo, el que no hace nada: a los 100 s piensa Nico, a los 240 llama Sergio y a los 420 se resuelve solo; el pilar bajo no devuelve la red hasta subirlo).

### 3.6 Linterna (`juego/linterna.gd`)

Hoy sólo existe la del Nokio: un `SpotLight3D` sin sombra de 8 m colgado de la cámara (celular.gd L57-69). Sigue existiendo y es la **luz mínima garantizada**: no se pierde en ningún agarre.

```gdscript
func montar(juego)
func dar()                              # Nico la recibe: el miércoles, de Sergio, para el monte
func prender(valor: bool)
func prendida() -> bool
func pilas() -> float                   # 0 a 1; el jueves arranca en 0 hasta cargarle pilas de la góndola
func cargar()
func fallar(segundos: float)            # titila y se apaga: susto y recurso del clímax
func perder()                           # se la sacan en el primer agarre del sábado: rueda y se apaga
func luz_propia() -> bool               # cualquier luz encendida por Nico: la linterna o la pantalla del Nokio abierta
func haz() -> Array                     # [origen, dirección, alcance, medio ángulo]
func reponer(datos: Dictionary)
static func colgar(mano: Node3D, alcance := 11.0, grados := 16.0) -> SpotLight3D   # la de Julián
static func alumbra(luz: SpotLight3D, punto: Vector3, mascara := 1 | 64) -> bool   # dentro del cono y sin nada sólido en el medio
```

- La de Nico: objeto de `objetos.nuevo` con meta `pose` y meta `trama`, luz de 14 m y 20°, **sin sombra, nunca**. `luz_propia()` lee el foco del Nokio por una función pública de `celular.gd` (`celular.foco_prendido()`), no por sus nodos.
- La de Julián: `SpotLight3D` en `actor.munecas[1]` (como `_objeto` en desvio_asedio.gd L58-66), con **un cono visible** (malla aditiva sin luz, sin sombra) para que el jugador lea hacia dónde alumbra. Regla de juego que el jugador aprende: si el haz te toca y no hay nada sólido en el medio, te está viendo.
- **La sombra de la de Julián** (`set_meta("sombra", true)`, que `turno.aplicar_calidad()` L395-402 registra): **afuera siempre**; adentro del salón, sólo si la medición de `base` da menos de 800 llamadas con el foco barriendo (§4). Si no, adentro va sin sombra: la góndola de 1,25 m ya tapa por geometría con el foco a la altura de la mano, y la detección nunca depende de la sombra.
- Los dos focos existen ocultos desde la carga (§4).

Prueba: `prueba_linterna` (dar, prender, gastar, cargar, fallar, perder; `alumbra()` contra una pared, una góndola y una tapa de vista; `luz_propia()` con el Nokio abierto y con todo perdido menos el Nokio).

### 3.7 Apariciones de culpa (`juego/culpa.gd`)

Camila es alucinación de culpa: nada sobrenatural. La regla se cumple por construcción y se comprueba. Las reglas son las nueve del guion (§4); acá, cómo se prueban.

```gdscript
const CAPA := 9                         # capa de render propia (se usan la 1, la 11, de la 13 a la 17 para las caras, la 18, la 19 y la 20)
const ACTOR := "mariana"                # Camila usa ese id: no entra ningún id nuevo con relleno de cara
## [id, tramo, intensidad 1-3]. Todos de guion: los dispara el día.
const EVENTOS := {
	"clienta_bano": ["mie_noche", 3],
	"entre_arboles": ["mie_perro", 3],
	"surtidor_empapada": ["vie_fotos", 3],
	"claro_espaldas": ["sab_sendero", 2],
	"pasarela_espaldas": ["sab_tajamar", 2],
	"claro_ultima": ["sab_final", 2],
}
func montar(juego)
func puede(punto: Vector3) -> bool      # nadie más mira (abajo)
func aparecer(id: String, punto: Vector3, mirando: Vector3, variante := "seca") -> bool
func decir(clave: String)               # las dos únicas frases; con voz, sin abrir un diálogo de opciones propio
func desaparecer(id := "")
func activa() -> String
func pisadas(camino: Array)             # mojadas, en la capa de culpa
func avanzar(dt: float)
```

**El actor y la capa.** `personas._capas()` (L481-484) pone todas las mallas de un actor con relleno de cara en `1 | bit propio`: quedan en la capa 1 y las ve cualquier cámara. Por eso culpa no arma mallas a mano: llama a **`gente.solo_capa("mariana", 9)`** (personas.gd L1241-1252), que pasa todo el actor a una sola capa y **le apaga la sombra** (hace falta: la sombra no depende del `cull_mask` de la cámara y saldría igual en la cinta). Es la única vía, y la regla 2 se prueba sobre ella.

**Las cámaras se clasifican en una lista**, que el corte deja en `turno.gd`:

- `j.camaras_de_nico()`: la principal y las de reflejo que él ve (los charcos, `luces.gd` L535 y L551; el espejo, L456, cuando el que mira es Nico). **Incluyen la capa 9**: Camila empapada, con un charco a los pies, se refleja.
- `j.camaras_ajenas()`: el CRT (`interior.gd` L979-988), la Cámara 2 del costado y cualquier cámara de fotos. **No la incluyen nunca.**

**Choque heredado que se corrige en el corte.** `RELLENO` (personas.gd L17-26) tiene 8 actores y `CAPA_CARA` es 12: ocupan los bits 12 a 19, o sea las capas 13 a 20, y los tres últimos (`vec_kiosquera`, `don_oscar`, `viajero`) pisan `CAPA_DEPOSITO` 18, `CAPA_BANO` 19 y `CAPA_GOMERIA` 20 (turno.gd L9-11). `RELLENO` baja a cinco: `mariana` (Camila), `hombre` (Julián), `sergio`, `cliente` y `vec_peaton` (doña Irma, que ahora tiene primeros planos y ocupa el lugar de `ruben`). Salen `ruben`, `vec_kiosquera`, `don_oscar` y `viajero`. Una prueba comprueba que ningún bit de cara coincide con una capa de habitación.

Las reglas, cada una con su comprobación en `prueba_culpa`:

1. **Sólo si nadie más mira, de martes a viernes.** Testigo es todo actor de `gente` **que no sea Julián (`hombre`) ni el perro**: Julián no la ve (regla 6 del guion) y el perro no la mira. `puede(punto)` es falso si hay un testigo visible a menos de 30 m con línea de vista al punto, si hay un cliente o una visita en curso en el playón, o si Sergio está en el shop. **Un diálogo con ella misma no la bloquea**: la clienta es un diálogo con el actor de culpa, permitido cuando no hay nadie más en el shop ni en el playón. El sábado `puede()` no se consulta: los tres eventos `sab_*` son con Julián presente. *Prueba: con un testigo puesto, `aparecer()` devuelve `false` para los eventos de miércoles y viernes; con Julián ya ubicado a 30 m en el monte, `entre_arboles` devuelve `true` (el orden en que se ubica a Julián no cambia el resultado).*
2. **Sólo la ve Nico.** *Prueba: ninguna cámara de `j.camaras_ajenas()` tiene el bit 9 en su `cull_mask`; todas las de `j.camaras_de_nico()` lo tienen; con Camila activa, ninguna malla suya tiene la capa 1 ni proyecta sombra. La prueba corre sin ventana porque las cámaras secundarias se crean igual (§1.8).*
3. **Nunca toca el mundo.** Sin cuerpo de colisión, sin `g.action`, sin abrir puertas, sin luces, sin canillas. `culpa.gd` no tiene referencias a `j.objetos`, `j.edificio`, `j.tareas`, `j.utileria`, `j.corriente`, `j.perro` ni `j.animales`. **Los efectos con dueño mundano que el guion pone cerca de ella** (el tubo viejo del surtidor, el viernes) **no los hace `culpa.gd`**: los dispara `dia_viernes.gd` con `corriente.parpadear()`, y quedan en `datos.sustos` como hechos reales. *Prueba: foto del estado de puertas, objetos, tareas, teclas y corriente antes y después de cada evento de culpa: idénticas. Y un `grep` del archivo.*
4. **No deja rastro que otro confirme.** Lo único que deja son las pisadas mojadas del miércoles: van en la capa de culpa (no por `g.ensuciar`, que crea suciedad trapeable, taller.gd L372), no entran en `tareas`, y se van cuando Nico deja de mirarlas más de 2 s o cuando entra otro actor. Ningún personaje las nombra. *Prueba: después del evento, `tareas.estado()` no cambió y no queda ningún nodo de culpa visible con un testigo a menos de 12 m.*
5. **El perro no reacciona.** A Julián le gruñe (`perro.notar`); a Camila, nunca. En el claro el perro sigue escarbando, de espaldas, mientras ella está entre los árboles. *Prueba: durante un evento de culpa el estado del perro no cambia.*
6. **Sólo dice dos frases** (`miercoles.clienta_pide`, `viernes.camila_puerta`). *Prueba: `decir()` rechaza cualquier otra clave.*

Cómo desaparece: nunca con un fundido a la vista. Se va cuando Nico deja de tenerla en cuadro (`inquietud.a_la_vista()`), cuando se acerca a menos de 6 m, o cuando la regla 1 deja de cumplirse. El viernes no se va al mirarla: se queda mientras Nico se quede lejos. Base: `inquietud._armar_sombra()` / `_seguir_sombra()` (L236, L1026).

Actor: el rig de `mariana` (personas.gd L332) con cara nueva; variante `empapada` (material más oscuro y brillante, el pelo pegado) con las marcas en el cuello pintadas en una `Personas.Pieza`. Se ve de cerca: el tono es crudo por decisión.

### 3.8 Acecho real (`juego/acecho.gd`) y el registro (`juego/sustos.gd`)

Julián es real: todo lo suyo deja un rastro que otro puede confirmar. **Todos los sustos son de guion** (D15): los dispara cada día en su paso. `acecho.gd` no decide cuándo: tiene **el auto gris y la utilería de Julián**, y sabe decir si el rastro está.

```gdscript
## [id, tramo, rastro]
const EVENTOS := {
	"fijo_corta": ["mar_fijo", "llamada"],          # queda en el historial del fijo (lo dispara dia_martes por llamadas.gd)
	"pasos_atras": ["mie_perro", "perro"],          # el perro gruñe hacia ahí (lo dispara dia_miercoles por perro.notar)
	"auto_enfrente": ["mie_noche", "objeto"],       # huellas y colilla en la banquina; Cacho lo vio
	"flash": ["mie_noche", "objeto"],               # la foto 3 del sobre
	"pregunto": ["jue_turno", "tercero"],           # lo cuenta doña Irma
	"pilar": ["jue_corte", "objeto"],               # la llave baja
	"pisadas_sendero": ["jue_mochila", "objeto"],
	"sobre_fotos": ["vie_fotos", "objeto"],
	"cubiertas": ["vie_fotos", "cinta"],            # la Cámara 2 lo muestra
	"volante": ["vie_fotos", "objeto"],
	"generador_roto": ["sab_apagon", "objeto"],
}
func montar(juego)
func auto() -> Node3D                    # el sedán «noche» sin patente (Autos.armar(g, "noche"), desvio_auto.gd L16)
func banquina(valor: bool)               # el auto enfrente, con la brasa; arranca sin luces si Nico cruza
func guinada()                           # sábado: las ópticas se encienden dos veces como material emisivo (sin SpotLight3D)
func dejar(id: String)                   # pone el rastro en el mundo: colilla, huellas, sobre, volante, tajos
func rastro(id: String) -> bool          # el rastro existe en el mundo en este momento
func flash(punto: Vector3)               # un OmniLight3D precalentado, 0,1 s
func reponer(datos: Dictionary)
```

| Evento | Con qué se arma |
|---|---|
| El fijo que corta | `atender_eco()` de `desvio_inquietud.gd` (L316-342) llevado a `llamadas.gd` con línea `fijo`. Nico dice «¿Hola?»; respiración; cortan. |
| El auto enfrente | `_banquina` (desvio_inquietud.gd L232): del otro lado de la ruta, en (-9, -26.78), con alguien adentro. **No sale en el monitor**: el lente del CRT está en (-3,77, 2,94, -6,2) mirando a (2,53, 0,86, -7,07), hacia los surtidores; la banquina queda a unos 96° del eje. El rastro es `objeto` (huellas y colilla) y `tercero` (Cacho). |
| Alguien preguntó | Un diálogo de doña Irma en el shop (`dia_jueves.gd`). |
| Cubiertas tajeadas | Variante del auto de Nico (`cosas_nico.tajear()`): las cuatro ruedas bajas, el tajo visible. Mientras pasa, la Cámara 2 del monitor muestra a Julián agachado (el actor en su capa normal: las cámaras del mundo lo ven). |
| Sobre con fotos | Sobre de laboratorio en la bandeja de la ventanilla (el de paseo.gd L26-36); adentro, cinco copias que se miran con `desvio_foto.gd` (acercar con {tecla_inspeccionar}, dar vuelta con {tecla_girar}). **Arte fijo** en `juego/afiches/`; la foto 3 entra sólo si `tapar == "volvio"`. |
| El volante | `interior._afiche()` (L897, pasa a `afiche()`), que ya pega un afiche en la columna del surtidor 2 (L970). Se lee con `hud.leer` e imagen. |

**`sustos.gd`** es el registro, nada más:

```gdscript
func montar(juego, director)
func anotar(id: String, capa: String)    # "real" | "culpa" | "mundo"; guarda día, minutos y cómo lo percibió Nico
func hecho(id: String) -> bool
func notas() -> Array                    # para la hoja Personal: sólo lo que pasó en esta partida
```

Pruebas: `prueba_acecho` (cada evento, después de `dejar()`, cumple `rastro(id)`; el rastro sobrevive a guardar y retomar; el auto arranca sin luces) y `prueba_sustos` (uno por partida; **la regla del minuto se comprueba sobre los datos de un recorrido de cada día**: dos sustos de capas distintas nunca a menos de 60 s, y en `mie_perro` la figura y los pasos a más de 60 s y en lugares distintos).

### 3.9 El fondo: sendero y lugar del entierro (`juego/fondo.gd`)

Hoy no existe. Detrás del playón hay pasto dibujado que no se camina: un solo tope sur de 36 m (playa.gd L157), alambrado continuo con postes cada 3 m (L604-607), fuera de `afueras.CAMINABLE` (L87) y sin piso.

El lugar: al sur y al oeste del playón queda un bolsón de unos 100 × 56 m (X -102 a 2, Z 10 a 66) cerrado por tres franjas de `caserio.MONTE` (L36-47): al oeste `Rect2(-116, -13, 14, 95)`, al sur `Rect2(-102, 66, 104, 14)` y al este `Rect2(2, 30, 13, 182)`. No hay que tocar el monte existente. El trazado es **el croquis único del guion (§2)**, en coordenadas, a validar con ventana:

```gdscript
extends RefCounted
const BOCA := Vector3(6.0, 0, 10.1)            # tranquerita en el alambrado sur, detrás del depósito (cota 0)
const GENERADOR := Vector3(10.6, 0, 8.2)
## El sendero principal, de la boca al paredón: 70 m.
const SENDERO := [Vector3(6, 0, 10.1), Vector3(2, 0, 18), Vector3(-8, 0, 26), Vector3(-18, 0, 34), Vector3(-30, 0, 44), Vector3(-42, 0, 52), Vector3(-48, 0, 52)]
const BIFURCACION := Vector3(-8.0, 0, 26.0)    # cota 22
## La huella vieja de la leña: a la izquierda bajando. 18 m.
const HUELLA_VIEJA := [Vector3(-8, 0, 26), Vector3(-7, 0, 34), Vector3(-6, 0, 44)]
const TALA_CAIDO := Vector3(-7.0, 0, 34.0)     # +8: se pasa agachado
const CLARO := Vector3(-6.0, 0, 44.0)          # +18: no se ve desde el sendero
const PAREDON := Vector3(-48.0, 0, 52.0)       # cota 70: el tajamar empieza acá
const ZONAS := [Rect2(-4, 10.1, 14, 12), Rect2(-36, 18, 38, 30), Rect2(-70, 36, 40, 26)]
```

De la boca al paredón son 70 m: 19 s corriendo, 34 caminando, 74 agachado. El claro queda a 34 m al sur del alambrado: entre los troncos se ven las luces de la estación. No hay casa de vecina (S3).

**El mundo es plano.** Todo el suelo es una caja a y = -0,15 (`afueras._topes`, L2296-2307): «el bajo» es un nombre. No hay barranca ni zanja; el agua del tajamar es un plano con una zona que frena.

Qué hay que hacer en el mundo:

- **Partir el tope sur en dos** (playa.gd L157: hoy es una sola caja de 36 m) y abrir el alambrado (L604-607) en la boca; tranquerita con pasador y alambre (la tranca de la arena B, §3.11).
- **Mover o sacar dos grupos de álamos** de `playa._campo()` (L609-611): el de (6, 0, 23), que con su dispersión de ±6 m cae encima de la boca y del segundo punto del sendero, y el de (-25, 0, 12).
- Sumar `Fondo.ZONAS` a `afueras.CAMINABLE` (el piso físico sale de ahí, `_topes` L2288-2307), corregir `BORDES` (L90-103) con textos de borde propios.
- La huella con `caserio._huella` (L298, pasa a `huella()`); monte cerrado propio a los costados, como franjas MultiMesh sin sombra ni cuerpos (regla 10), todo dentro de `j.cercania.sector("fondo", …, 60)`.
- **Coberturas de verdad.** Los árboles de MultiMesh no tienen cuerpos ni sombra: un tronco tapa en pantalla pero no para la detección ni para el haz. Con «tapas de vista» sólo de colisión, el haz de Julián (la única luz con sombra) iluminaría a Nico detrás del tronco sin dejar sombra, mientras la detección dice que no lo ve: lo contrario de la regla «si el haz te toca, te está viendo». Por eso **las 10 a 15 coberturas declaradas** (el tala caído, los troncos gruesos de la cota 35, las matas de la bifurcación, las matas del bajo, el pajonal) son **mallas reales con `cast_shadow` prendido y una caja de colisión en la capa 64** («tapas de vista», libre hoy: se usan 1, 2, 4, 8, 16 y 32), dentro del sector `fondo`. La capa 64 sólo la consultan `Linterna.alumbra()` y la persecución; no frena a Nico ni a los objetos. El resto del monte sigue en MultiMesh. **La vista `sendero` se mide con esas sombras antes de fijar los escondites.**
- Confirmar con ventana, desde `fondo_boca`, que el pasto de `afueras` y el borde del sector no dejan un hueco a la vista.
- Dos miradores (`fondo_boca`, `fondo_claro`).

El claro:

```gdscript
func montar(juego)
func tierra() -> String                  # "removida" | "escarbada" | "tapada"
func escarbar()                          # lo hace el perro el miércoles
func tapar()                             # tres paladas con la pala (herramienta nueva con meta pose, como la escoba, objetos.gd L236)
func en_fondo(punto: Vector3) -> bool
func reponer(datos: Dictionary)
```

Los tres estados de la tierra son tres mallas en el árbol desde la carga. Nunca se ve nada debajo: tierra.

`afueras.gd` gana dos funciones, que el corte deja como ganchos mínimos (§5.2) y este paquete completa:

```gdscript
func cerco(zonas: Array)                 # con zonas, Nico no sale de esa unión de rectángulos; [] lo suelta
func alumbrado(factor: float)            # 0 a 1, el uniforme de los sombreadores
```

`cerco()` es el embudo del sábado: la ruta y el pueblo quedan cerrados (el pueblo a oscuras, el auto gris en la banquina) y cada arena abre la siguiente. **Nace con su prueba** (el jugador «que vuelve») antes de que nadie dependa de él: no hereda nada probado.

El perro: la grilla de `perro.gd` cubre sólo el playón (L574-617, `BORDE_Z` hasta 9,4) y afuera va en línea recta. Se le suma un modo por puntos, sin tocar la grilla:

```gdscript
func seguir_rastro(puntos: Array, velocidad := 2.2)    # olfatea de punto en punto, espera a Nico si se aleja más de 9 m
func escarbar(valor: bool)                             # pose y sonido nuevos; no obedece el llamado
func del_collar(valor: bool)                           # Nico lo lleva agarrado: una acción sobre el perro
func correr_junto(destino: Vector3)                    # al lado de Nico hasta las luces
func pegado(a: Node3D)                                 # martes: no se despega de la mochila
func atado(punto: Vector3)                             # viernes y sábado: enfrente, en lo de doña Irma
```

Las huellas del perro son una forma nueva de `g.ensuciar` (la «pisada» actual es humana) con un material que sólo levanta con una luz propia encima.

Pruebas: `prueba_fondo` (todo `ZONAS` tiene piso; el sendero y la huella vieja son pisables punto a punto; el claro guarda y retoma sus tres estados; tapar con y sin pala; **el cerco no deja salir ni queda Nico afuera al activarlo**; cada cobertura corta `alumbra()` y proyecta sombra; desde ningún punto del sendero principal hay línea de vista al claro), y `prueba_perro_entorno` adaptada (rastro, escarbar, del collar, correr junto sin atravesar el alambrado).

### 3.10 Tajamar (`juego/tajamar.gd`)

Dique chico al final del sendero: paredón de piedra de unos 14 m sobre el lado este, con compuerta y pasarela (cadena y candado), espejo de agua de 30 × 18 m con centro en (-58, 50), orilla de barro y pajonal. Reusa el sombreador del agua y la neblina baja de `laguna.gd` (`AGUA_NOCHE` L44, `_niebla_mat` L268); sin pesca. **Todos los jugadores lo ven el miércoles** con la última luz (guion §7): tiene que leerse como «el paredón de la foto» al día siguiente.

```gdscript
const CENTRO := Vector2(-58.0, 50.0)
const CAPTURA := Rect2(-52, 46, 8, 10)     # el pie del paredón: donde termina todo
func montar(juego)
func en_agua(punto: Vector3) -> bool
func tirar_celular() -> bool               # acción al borde, con el celular de ella en la mano
func celular_visible() -> bool             # quedó al pie del paredón, en dos palmos de agua, a la vista con una luz encima
func chapoteo(punto: Vector3)
func reponer(datos: Dictionary)
```

- Jueves: con el celular de ella en la mano, al borde aparecen dos acciones: tirarlo o guardárselo. No se tira «revoleando» (`laguna._paredes`, L331, no deja pasar nada al agua y acá vale igual): es una acción, para que la decisión no dependa de la física.
- El celular no se hunde del todo: queda al pie del paredón. Eso sostiene las variantes del final (lo encuentra Julián después de «negar», o Nico dice dónde está).
- El agua baja frena a Nico y hace ruido (`persecucion.ruido`): no es una salida.
- Sector propio (`tajamar`, margen 60) y un mirador.

Prueba: `prueba_tajamar` (tirar y guardar; guardar y retomar; el celular queda visible; el que se mete al agua vuelve; nada se cae del mundo).

### 3.11 Sigilo del clímax (`juego/persecucion.gd` y `juego/persecucion_arenas.gd`)

Unos diez minutos. Julián recorre con linterna; Nico se esconde. La captura es un lugar, no un fallo. Las reglas de juego son las del guion (§10); acá, cómo se construyen.

**Por qué no alcanza con listas de puntos.** `gente.andar()` (personas.gd L1184-1194) es una lista de puntos suavizada, sin evasión. Con «rondas» fijas, los estados `persigue` y `agarra` piden llegar a 1,5 m de Nico en un punto cualquiera: o Julián atraviesa la góndola, o nunca alcanza a un Nico parado a 2 m del camino. `gente._pisable()` (L1635) valida contra el estado inicial de puertas y objetos; en el juego el jugador cierra puertas y deja el balde en el pasillo. Y el depósito mide 3,3 × 4,7 m (`DEPOSITO`, turno.gd L15): con cualquier radio de detección razonable toda la arena está en rango y no hay recorrido ni escondite posible.

**Los datos (`persecucion_arenas.gd`)**: un **grafo chico por arena**.

```gdscript
const ARENAS := [
	{
		"id": "estacion", "tramo": "sab_estacion", "tipo": "sistemica",
		"zonas": [Rect2(...)],                         # el cerco de esta arena
		"nodos": {"puerta": Vector3(...), "pasillo1_a": Vector3(...), "caja": Vector3(...), ...},   # 10 a 16 por arena
		"aristas": [["puerta", "pasillo1_a"], ["pasillo1_a", "caja"], ...],
		"recorrido": ["puerta", "pasillo1_a", "caja", "pasillo2_a", "heladeras"],   # el orden base; Julián lo acorta con el tiempo
		"escondites": [[Rect2(...), "agachado"]],      # zona y postura que pide
		"tranca": {"accion": "deposito_cerradura", "segundos": 6.0},   # visible, lenta, con ruido
		"salida": Rect2(...),
		"minimo": 110.0, "maximo": 210.0,
		"lineas": ["julian.a_abrime", ...],
	},
	{"id": "deposito", "tramo": "sab_deposito", "tipo": "guionada", "duracion": 90.0, "tranca": {"accion": "servicio_pasador", "segundos": 8.0}, ...},
	{"id": "sendero", "tramo": "sab_sendero", "tipo": "sistemica", "minimo": 150.0, "maximo": 210.0, ...},
	{"id": "tajamar", "tramo": "sab_tajamar", "tipo": "sistemica", "minimo": 80.0, "maximo": 120.0, ...},
]
```

Suma de mínimos, con los 90 s de la B: 7 min 10 s. De máximos: 10 min 30 s. Con la llamada y la captura, el objetivo de diez.

Reglas del grafo:

- **Julián siempre está sobre el grafo.** Camina de nodo a nodo por aristas. Nunca va a un punto libre.
- **Cada arista se valida con `gente._pisable()` y con cada estado posible de las puertas de esa arena** (una prueba, no el juego). Durante la persecución **las puertas no cambian de estado** salvo las que abre el guion (el vidrio bajo, la puerta del depósito, la de servicio): por reglas del mundo, en el apagón el frente está con llave y nada más se abre ni se cierra. Los objetos sueltos que el jugador haya dejado sobre una arista se apartan al entrar a la arena (un empujón de física antes del fundido de entrada).
- **Perseguir** es ir al nodo más cercano a Nico por el camino más corto del grafo (Dijkstra sobre 16 nodos, sin costo).
- **El agarre no es contacto físico.** Se resuelve con `alerta == 1` y distancia **sobre el grafo** menor a 3 m: una embestida guionada de un segundo hasta Nico (fuera del grafo, es una animación) con la cámara anclada (el ancla de facon.gd L310-314, que se muda acá) y forcejeo de 2 a 3 s.
- **El traslado entre arenas** es `j.direccion.fundir()` de medio segundo y reubicación de Nico en la entrada de la arena siguiente. No hay carrera automática: mover un `CharacterBody3D` solo por dos puertas con tranca desde cualquier lugar no tiene camino.

**El comportamiento (`persecucion.gd`)**:

```gdscript
var arena := 0
var estado := ""              # "recorre" | "sospecha" | "persigue" | "agarra" | "vuelve" | "guion"
var alerta := 0.0             # 0 a 1
func montar(juego, director)
func empezar(desde := 0)                    # desde el punto de control
func avanzar(dt: float) -> String           # "" | "arena" | "captura"; lo llama turno.tick
func ruido(punto: Vector3, fuerza := 1.0)   # cualquiera avisa: objetos, agua, puertas, el teléfono de Julián
func oculto() -> bool
func forzar(que: String)                    # F1 y pruebas: "alerta" | "arena" | "captura"
func limpiar()
```

Percepción, generalizando `desvio_asedio._percibir()` (L231-256). Todo en una tabla `PERCEPCION` para afinar sin tocar el código:

| Estímulo | Efecto sobre `alerta` |
|---|---|
| Nico dentro del cono de la linterna, medido con **dos rayos** (`Linterna.alumbra` a la cabeza y al pecho, a la **altura real**: `nico._bajar` es 0,82 agachado, nico.gd L320). Vale el que llegue. | +0,55 por segundo |
| Nico a menos de 1,6 m con línea de vista, en cualquier dirección | +1,2 por segundo |
| Corriendo (más de 1,8 m/s) | × 1,6; y a menos de 8 m, `ruido()` aunque no lo vea |
| `linterna.luz_propia()` con línea de vista hasta 25 m | +0,25 por segundo, fuera del cono también |
| Dentro de un escondite, en la postura que pide | 0, salvo a menos de 1,6 m o con el haz encima más de 1,5 s |
| Sin estímulo | −0,2 por segundo |
| Un objeto que cae (la señal `objetos.impacto(pos, fuerza)`, que el corte generaliza desde `impacto_en_el_shop`, objetos.gd L7 y L1255) | Julián va al nodo más cercano al ruido: distracción, una vez por arena |

No hay multiplicador por agacharse: agacharse sirve porque baja la cabeza detrás de la góndola de 1,25 m (interior.gd L650) y el rayo no llega. Lo que tapa en pantalla tapa en la detección.

Estados: `recorre` (camina el recorrido a 1,3 m/s barriendo con el haz) → `sospecha` (alerta sobre 0,4: se para, alumbra hacia el último estímulo; con un ruido, va al nodo más cercano y vuelve) → `persigue` (alerta en 1: corre por el grafo a 3,2 m/s, menos que los 3,65 de Nico) → `agarra` → `vuelve`. `guion` es la arena B.

**Reglas del diseño:**

- **Que lo vean no es perder.** Un agarre nunca termina la partida. Antes del `minimo` de la arena, Nico zafa y sigue ahí: Julián lo pierde diez segundos y vuelve al recorrido. Después del `minimo`, o al llegar al `maximo`, el agarre termina con Nico **del otro lado** (fundido y reubicación). **Como mucho dos agarres por arena.** El primero de la noche le cuesta la linterna (`linterna.perder()`); el segundo, el tobillo (no corre más); los siguientes, unos segundos. Queda en `datos.sab_agarres` y cambia líneas, no el desenlace.
- **Tiempo mínimo: trancas visibles y lentas, nunca una salida muda.** La salida de una arena siempre responde: lo que frena es una acción de 6 a 8 s que hace ruido y que el jugador ve (la cerradura dura del depósito, el pasador y el candado de servicio, el alambre de la tranquerita; el molde es `desvio._montar_pasador()`, L2347). Soltarla a la mitad la deja a medio hacer. El que llega corriendo a los 20 s no espera frente a una puerta que no contesta: trabaja la tranca con Julián cerca.
- **Tiempo máximo.** Si Nico se queda escondido, Julián acorta el recorrido cada 30 s y a `maximo` lo encuentra (agarre). El molde es `desvio_siesta` (`PISTA`/`SOLO`).
- **La arena B es una escena guionada con un solo verbo** (guion §10). `estado = "guion"`: Julián no percibe; sigue una línea de tiempo (golpea adentro → da la vuelta: su luz bajo la puerta de servicio → vuelve → la puerta de adentro cede con un golpe y medio segundo de negro → armarios). La acción `servicio_pasador` **sólo existe cuando Julián ya está en los armarios**. Sus 8 s se superponen con la revelación; la salida habilita `julian.b_donde`, que se dispara cuando Nico toca el alambre de la tranquerita. Al que no trabajó la puerta lo desaloja el grito. No hay percepción, recorrido ni escondite que afinar en 3,3 × 4,7 m.
- **La revelación** es ese evento fijo de la arena B. Las líneas salen por `historia.comentar()` y `hud.rotular()`, sin abrir un diálogo, para no frenar el tiempo. Pone `datos.sab_revelada` y a partir de ahí cambian las líneas de Julián y vale la regla del quieto.
- **El quieto, después de la revelación.** Si Nico está a la vista de Julián, sin moverse ni agacharse, 4 s seguidos: no zafa. Julián lo agarra de la campera, fundido, y aparecen los dos en el paredón (`julian.d_quieto`). `datos.sab_quieto = true`. Sin puntos.
- **La captura** es `Tajamar.CAPTURA`: entrar a la zona con Julián en la arena, o llegar a `maximo` de la arena D, llama a `finales.capturar()`. Todos los caminos convergen.
- **Puntos de control.** `datos.sab_arena` se guarda al entrar a cada arena; adentro, `guardar()` no hace nada. Retomar reproduce la entrada a la arena (el precedente de `amenaza`). Así cerrar y abrir no sirve para zafar ni deja un estado imposible.
- **Nada congela a Julián.** Durante las arenas `turno.sin_congelar` es `true` (el gancho de §1.3): la libreta no se abre (un aviso lo dice) y **el Nokio sí se abre, pero el tiempo corre y su pantalla cuenta como luz propia**. La pausa pausa.
- **El generador no arranca** (`generador.romper()`), para que el apagón no tenga salida.
- **Luz mínima.** En apagón, con niebla y sin linterna, el sendero se dibuja a 576 × 324 casi en negro. Nico nunca queda sin luz: la pantalla del Nokio no se pierde. La calibración de brillo (`calibrar()`) suma una muestra del sendero.
- **Legibilidad.** El jugador tiene que poder leer el estado sin HUD: el cono visible, el paso que cambia de ritmo, lo que grita Julián y la respiración de Nico. `audio.CONTIENE` (L411) está muerto (depende de etapas heredadas, del depósito y de la `CHAPA`): el corte lo reemplaza por `audio.contener(valor: bool)`, que llama la persecución.

**Plan B, si la persecución en gris no convence** (paquete `gris`, §5): una persecución por tramos guionados, con esconderse en puntos fijos. Reusa el mismo grafo y las mismas líneas; cada arena pasa a ser una línea de tiempo como la B, con dos o tres ventanas en las que el jugador elige escondite. Respeta lo que pidió el dueño (esconderse mientras patrulla, e igual lo atrapan).

Pruebas: `prueba_persecucion`, sin ventana y a paso fijo con `j.tick`, con cinco jugadores: **el quieto** (no toca nada: cada `maximo` lo saca de su arena y llega igual a la captura, entre 10 y 12 min), **el corredor** (corre de frente: no llega al tajamar antes de 7 min, porque las trancas lo frenan, y pasa por los agarres), **el sigiloso** (recorrido leído, sin agarres, entre 8 y 11 min), **el que vuelve** (camina hacia la ruta: el cerco lo devuelve y Julián lo encuentra) y **el azar** (20 semillas por arena: entradas al azar cada medio segundo). **Invariantes en todos:** Nico siempre dentro del cerco y sobre piso; Julián a menos de 0,5 m de un nodo o de una arista; la revelación ocurre exactamente una vez y siempre con Nico a menos de 5 m de Julián; la captura ocurre exactamente una vez, dentro de `CAPTURA` y antes de los 12 min; como mucho dos agarres por arena. Más: cada arista pisable con cada estado de puertas; retomar en cada arena; abrir el Nokio no detiene nada; el quieto después de la revelación llega a la captura con `sab_quieto`. Y el recorrido con ventana `medicion/recorrido_sabado.gd`, que es donde se ve si se ve.

### 3.12 Los dos finales (`juego/finales.gd` y `juego/plano_final.gd`)

```gdscript
func montar(juego, director)
func capturar()                        # ancla a Nico, encuadra con conversacion.gd, Julián encima; la linterna cae a dos palmos de la mano
func opciones() -> Array               # conciencia.opciones_final(): entregarse, negar (una vez), la linterna
func elegir(id: String)
func confesar(frase: String)           # "callar" | "irse" | "mate"; más las extras del celular de ella
func golpe()                           # HUIR: una pulsación; a la tercera, termina
func rodar(cual: String)               # "entrega" | "huida"
```

La elección la ejecuta el jugador: `ui.dialogo(…, tachadas)`. El final ya no lo calcula el director (hoy `terminar()`, desvio.gd L2513-2582, deriva uno de tres).

| | ENTREGARSE | HUIR |
|---|---|---|
| Se habilita | **Siempre.** | **Siempre.** |
| Qué pasa | Nico dice el lugar. «¿Está viva?» «No.» «¿Qué le hiciste?»: `conciencia.opciones_confesion()` con sus tachadas. Julián lo suelta. | La mano de Nico se cierra sobre **la linterna de Julián**, caída al lado. **Tres pulsaciones** de `final.h_prompt_pegar`. No se ve el golpe: la cámara es la de Nico y lo que se mueve es el haz. **Sin fundido.** Se oye. |
| Variante `celular_cami` | `guardo`: opción extra, `final.e_telefono`. `tiro` sin que Julián lo haya visto: opción extra, `final.e_telefono_agua`. | Ninguna. |
| «Negar» (una vez) | Con `tiro`: el haz de la linterna caída alumbra el teléfono en el agua; Julián lo levanta. | — |
| Después | Tres planos fijos (`plano_final.rodar`): el sendero, el tala caído, el claro con un solo prompt (`final.e_prompt_ayudar`). Camila de espaldas en el borde (culpa, `claro_ultima`). Resplandor azul entre los troncos: material emisivo, sin luz nueva. | Dos planos fijos: el claro vacío; el auto gris con la puerta abierta, con dos objetos adentro (los volantes, la foto en el parasol) y un solo prompt (`final.h_prompt_arrancar`). |
| Plano final | `entrega`: la estación al amanecer desde el asiento de atrás del patrullero (`movil`, desvio_auto.gd L7). No se muestra el cuerpo. | `huida`: la ruta de noche desde adentro del auto de Julián; el Nokio sobre los volantes, vibrando (`nokio_vibra`, audio.gd L43), la pantalla dice «Mamá». Nadie atiende. |
| Cierre | El Nokio abierto en el último SMS de la madre, con la tecla de responder vacía. Epílogo de una sola condena, con la variante de quién cargó con la prueba. | Tarjetas de víctimas y ausencia. Ninguna cuenta un plan que salió bien. |
| `ui.final()` | `final.e_nombre`, `final.e_frase` | `final.h_nombre`, `final.h_frase` |

HUIR no usa `manos.gd` ni el facón: es una secuencia de `finales.gd` con la cámara anclada. No hay barra de vida ni golpe libre en ningún otro momento del juego.

**La espera.** `sab_final` es el único tramo con `espera`: sin entrada, `finales.gd` repite `sabado.julian_espera*` cada 40 s y no elige por el jugador; entre golpe y golpe, lo mismo (a los 40 s, la mano de Julián en el tobillo y su respiración). `prueba_despistado` comprueba que nunca pasa más de 40 s mudo.

`plano_final.gd`: `PLANOS` pasa a tener `sendero_arriba`, `tala`, `claro`, `claro_vacio`, `auto_gris`, `entrega` y `huida`; se van los cuatro viejos. `rodar()` acepta un prompt opcional sobre un plano.

Cambios en `pantallas.gd`:

- `dialogo()` (L401) recibe `tachadas: Array`. Cuatro lugares: el botón deja de emitir directo (`aceptada.emit(i)`, L428), `apuntar()` (L174) saltea las tachadas, `_marcar()` (L192) dibuja la raya y apaga el color, `entrada()` (L849-857) ignora número, {tecla_usar} y clic sobre ellas. Las tachadas quedan en el arreglo: el índice que llega a `responder()` no se corre.
- **Gracia de 2 s y ninguna opción apuntada de entrada en el diálogo del final** (hoy la gracia sólo existe en `final` e `inicio`, L840-845): quien viene pasando texto con la tecla de usar no puede elegir sin leer.

Prueba: `prueba_finales` (cada final con cada valor de `celular_cami` y con y sin «negar»; las tachadas de la confesión con `enfrenta()` de 0 a 6; la tachada no se puede elegir con número, tecla ni clic; un toque en los primeros dos segundos no elige; HUIR pide exactamente tres pulsaciones y no hay vuelta después de la primera; sin entrada no hay final y hay una línea cada 40 s; el guardado se borra al terminar; las tarjetas salen en orden).

### 3.13 Tele con noticiero (`juego/tele.gd`)

Hoy no hay tele en la estación (hay un CRT de cámaras, interior.gd L458, y una tele de tubo en la casa, hogar.gd L165-188).

```gdscript
signal termino(id: String, resultado: String)   # "escucho" | "cambio" | "mudo"
func montar(juego)
func prender(valor: bool)
var canal := 0
func cambiar()
func volumen(valor: bool)
func placa(id: String)                 # una placa fija por arriba de la programación (el martes, el pronóstico; el viernes, dos segundos)
func boletin(id: String)               # la nota entera, con sus dos prompts
func a_la_vista() -> bool              # la tele está en el rayo de la vista de Nico (j.blanco) o Nico está en el salón
```

Aparato de 14 pulgadas en una repisa alta del shop, sobre las heladeras, a la vista desde la caja. La pantalla es un plano con el sombreador del CRT y un atlas de placas (SVG en `juego/afiches/`: la placa del canal, el pronóstico, «Buscan a una joven», la foto del paredón, el portarretrato de los dos hermanos, la placa del viernes). El audio: cortina, voz por pips y el texto por el rótulo de sonido. Se registra en `corriente`.

**El boletín no corre sin el jugador adelante.** Al volver la luz la tele queda en la tanda. `boletin()` espera a `a_la_vista()`; recién entonces entra la placa y arrancan los 40 s de los dos prompts (`jueves.prompt_volumen`, `jueves.prompt_canal`). Si a los 240 s de vuelta la luz Nico no entró al salón, el audio bajo se oye desde el depósito y el playón como empujón y la placa entra igual. Resultado: `escucho` (subió el volumen), `cambio` (cambió de canal o la apagó), `mudo` (no tocó nada con la placa adelante).

Prueba: `prueba_tele` (los tres resultados; el contador no arranca con Nico en el depósito; a los 240 s arranca igual; sin corriente no prende; el boletín no arranca sobre un diálogo).

### 3.14 Lo de Nico (`juego/cosas_nico.gd`)

El armario de Nico en el depósito (el tercero: cinta RUBÉN, tachada), la mochila bordó, el celular de ella y el auto.

```gdscript
func montar(juego)
func mochila_en(lugar: String)         # "armario" | "hombro" (llegada y cierre de cada día)
func abrir_mochila()                   # jueves: el teléfono arriba de un pañuelo. Nada más a la vista
func celular_cami() -> String          # "mochila" | "encima" | "tajamar"
func alarma(valor: bool)               # jueves 22:50: suena aunque esté apagado; sonido del mundo, con posición
func auto() -> Node3D                  # el sedán blanco (la fila "nico" de desvio_auto.DATOS, que agrega el corte)
func baul(estado: String)              # "cerrado" | "entreabierto" (cierre del miércoles) | "abierto"
func pala() -> String                  # "baul" | "encima" | "usada"
func tajear()                          # viernes: las cuatro ruedas bajas
func reponer(datos: Dictionary)
```

- El celular de ella es un objeto de `objetos.nuevo` con meta `trama`: se inspecciona (tapa cerrada, pantalla externa con la alarma), no prende.
- La billetera y el llavero existen como mallas dentro de la mochila, ocultas hasta la revelación del sábado.
- El baúl no se abre ni se nombra hasta el paso `baul` del miércoles.
- No hay catre (S1).

Prueba: `prueba_cosas_nico` (la mochila va y viene; la alarma suena cuatro veces y calla; las tres salidas del baúl; el auto tajeado sobrevive a guardar y retomar).

## 4. Presupuesto de rendimiento y reglas

Valen todas las reglas de `docs/Rendimiento.md` (1 a 11). Los topes no se mueven: **`ETAPA_MAX` 50 ms** en el segundo que sigue a entrar a un tramo, **`TIRON_MAX` 60 ms** por tirón, y por vista `[p95 ms, llamadas de dibujo, peor cuadro ms]`.

Se parte sin línea de base confiable: el cierre de la 3.0 se midió a batería y dos topes de tiempo se pasaron (`regreso` 60,7 ms; el salto a las 03:12, 82 ms), y falta Windows nativo (`docs/auditorias/3.0/PENDIENTES.md`). **Lo primero es repetir `medir_rendimiento.gd --presupuesto` enchufado y guardarlo en `docs/auditorias/4.0/base_alta.csv` y `base_baja.csv`**, para separar las regresiones propias de las heredadas. **No se abre la tanda 1 sin esos CSV** (paquete `base`).

### 4.1 Vistas nuevas en `PRESUPUESTO`

Reemplazan a `climax_caja`, `climax_playon` y `climax_espera` (que hoy están en 855 y 858 llamadas contra 900):

| Vista | p95 | Llamadas | Peor | Qué mira |
|---|---:|---:|---:|---|
| `corte_shop` | 10 | 900 | 40 | La caja durante el corte del jueves, con la linterna de Nico. |
| `generador` | 10 | 600 | 40 | El fondo del depósito con la linterna, hacia la boca. |
| `sendero` | 10 | 600 | 40 | El sendero de noche con linterna y el perro, **con las coberturas que proyectan sombra**. |
| `claro` | 10 | 600 | 40 | El claro con la aparición. |
| `tajamar` | 10 | 600 | 40 | El paredón y el agua con niebla y dos linternas. |
| `apagon_shop` | 10 | **800** | 40 | La caja en el apagón, las dos linternas adentro, la de Julián barriendo. |
| `apagon_playon` | 10 | 600 | 40 | El playón sin una luz, la linterna de Julián barriendo. |
| `apagon_deposito` | 10 | 600 | 40 | |
| `niebla_playon` | 10 | 600 | 40 | El viernes, con Camila junto al surtidor. |

El apagón tiene que **restar** llamadas respecto del salón iluminado (por eso 800): si no las resta, alguna luz de red sigue costando.

**Lo que ese tope no contaba.** Hoy proyectan sombra el foco de la caja (fijo) y el rayo. La linterna de Julián es un foco con sombra **que se mueve en cada cuadro** dentro de un salón de unas 855 llamadas: redibuja el mapa de sombra con todo lo que entra en el cono. Ese costo sostenido no lo mide una prueba de compilación. El paquete `base` lo mide antes de que nadie construya nada (tres mediciones con ventana, en Alta y en Baja):

1. Un foco con sombra barriendo el salón 20 s: llamadas y p95.
2. El mismo foco sin alumbrado y sin luces de red (el apagón simulado ocultándolas).
3. Lo mismo en el playón con niebla.

**Regla de decisión, escrita de antemano:** si el salón pasa de 800 llamadas con el foco barriendo, la linterna de Julián va **sin sombra adentro** y con sombra sólo afuera (§3.6). La góndola de 1,25 m tapa por geometría y la detección no depende de la sombra.

### 4.2 Las combinaciones de luz nuevas

`cercania.ANIMOS` (L49-54) recorre cuatro: sol; alumbrado y faro; alumbrado solo; alumbrado, faro y rayo. Compatibility compila por material y por combinación de luces la primera vez que se dibuja (50 a 280 ms medidos en la Mac, más en Windows). Faltan, como mínimo:

| Ánimo nuevo | Dónde aparece |
|---|---|
| Sin alumbrado, un foco de mano | El fondo de noche (miércoles), el corte (jueves), el apagón. |
| Sin alumbrado, dos focos de mano (uno con sombra) | El sábado entero. |
| Alumbrado y un foco de mano | Volver del fondo al playón; la linterna del Nokio en cualquier noche (ya figuraba sin medir en los pendientes de la 3.0). |
| Alumbrado, foco de mano y rayo | El martes, si el jugador prende la linterna del Nokio en la tormenta. |

**Combinaciones que se evitan por diseño**, para no sumar ánimos:

- **Los faros del auto gris nunca están prendidos como luz en el apagón.** El sábado las ópticas hacen dos guiñadas como **material emisivo** (`acecho.guinada()`), sin `SpotLight3D`. En HUIR el auto está a oscuras, con la puerta abierta. Los faros reales de los autos (que sí son `SpotLight3D`) sólo existen con alumbrado, como hoy.
- **Sin relámpagos el sábado** (S4): los destellos son del sombreador del cielo.
- **El flash de la cámara** (miércoles, sólo si tapó) es un `OmniLight3D` precalentado, en el árbol desde la carga, que se prende 0,1 s.
- **Las balizas del patrullero** en ENTREGARSE son material emisivo que gira, sin luz.
- **La luz de emergencia de la caja** en el corte es el foco de la caja a menor energía, no una luz nueva. No hay vela.

Cada ánimo suma 36 cuadros a la carga de Empezar y Continuar (unos 0,5 s en la Mac; la carga ya creció 2 s en la 3.0, y cuatro ánimos más con tres miradores nuevos la llevarían de unos 144 cuadros a más de 330). Para no pagarlos todos en los 18 miradores:

1. **Primero se mide** (paquete `base`). Una corrida de `medir_tirones.gd` con sólo los dos focos colgados (ocultos hasta el momento) en el playón, el shop y el depósito, con y sin alumbrado. Hipótesis a confirmar: el foco de mano es un `SpotLight3D` como el faro de la bici, así que «alumbrado y foco» puede estar ya compilado por el ánimo del faro; lo nuevo sería «sin alumbrado» y «foco con sombra». Si se confirma, alcanzan dos ánimos nuevos.
2. **Ánimos por mirador.** `ANIMOS` pasa a tener seis columnas (`[sol, alumbrado, faro, rayo, foco, foco con sombra]`) y cada mirador declara en cuáles entra: los del pueblo no recorren el apagón con dos focos (el sábado Nico no sale del cerco).
3. **Carga por día.** Los ánimos del apagón se recorren en la carga del sábado, detrás de la placa del día. **Eso no es una entrada de tramo**: `medir_rendimiento.gd` distingue `carga_dia` (tope propio de 1,5 s, detrás de la placa) de la entrada de tramo (50 ms desde que la placa se va). Sin esa distinción, la medición marcaría excedida cada entrada de día.

### 4.3 Reglas para la noche, las linternas y el apagón

1. **Focos de mano: dos como máximo en todo el juego**, el de Nico y el de Julián (más el foco chico del Nokio, que ya existe). Existen ocultos desde la carga; nunca se crean ni se liberan en pleno juego.
2. **Una sola sombra de foco.** La regla 6 deja proyectar al sol, al rayo y al foco de la caja. En el apagón el foco de la caja está apagado: **su sombra pasa a la linterna de Julián** (marcada con `set_meta("sombra", true)`, porque `turno.aplicar_calidad()` L395-402 la registra al aplicar). La de Nico nunca proyecta. Adentro del salón, según la medición (§4.1).
3. **En Baja no hay sombras.** Se resuelve por diseño y no por render: haz de 11 m y 16°, coberturas que tapan por geometría, y la detección va siempre por rayo (`Linterna.alumbra`), nunca por «está iluminado».
4. **Una luz de red apagada se oculta, no se pone en cero** (§3.5). Hay que medir si una luz en cero sigue costando pasada; hasta saberlo, se oculta.
5. **En el apagón nada proyecta** salvo la linterna de Julián: ni los lotes de casas (`desvio_luz._luces`, L381-386) ni el cielo.
6. **Nada se instancia en un tramo.** Julián, Camila (las dos variantes), las linternas, el cono, las tres tierras del claro, el celular de ella, el auto tajeado, el flash, la tele y las coberturas están en el árbol, ocultos, desde la carga, o anotados con `g.precalentar(material)` (taller.gd L868) y dibujados por `turno.precalentar()`. `_preparar_tormenta()` (desvio.gd L306-359) y `preparar_entrada()` (L263-300), que hoy precalientan con Mariana y el Clio, se rehacen con el elenco nuevo.
7. **El fondo y el tajamar son sectores** (`j.cercania.sector`, margen 60 m: se ven desde el depósito) con sus miradores (`fondo_boca`, `fondo_claro`, `tajamar`). Sus colisiones salen del espacio físico cuando Nico está lejos.
8. **El monte nuevo son franjas MultiMesh** sin sombra ni cuerpos (regla 10). **Las 10 a 15 coberturas declaradas son mallas reales con sombra** y caja en la capa 64, dentro del sector (§3.9). Son las únicas que proyectan en el fondo.
9. **La niebla es del entorno** (`fog_density`), no planos. La neblina del tajamar son planos transparentes (como laguna.gd L267-270): con dos linternas encima es sobre-dibujo más pasada de luz; como mucho cuatro planos y fuera del alcance del haz de Julián en su recorrido.
10. **La capa de culpa no suma cámaras**: es un bit del `cull_mask` de cámaras que ya existen.
11. **El cono visible de la linterna** es una malla aditiva sin luz y sin sombra: una llamada.
12. **Entradas de tramo.** Cada cambio de tramo y cada cambio de arena es una entrada de etapa: 50 ms. El salto viejo a las 03:12 ya estaba al borde (43 ms enchufada). El cambio de arena no rearma nada: sólo cambia el grafo y el cerco, detrás de medio segundo de negro.
13. **Mirarlo con ventana en Alta y en Baja.** La persecución puede no verse en una pantalla mal calibrada; `luces.estetica` y la calidad Baja cambian el resultado. La pantalla de brillo de `calibrar()` suma una muestra de la escena más oscura (el sendero).
14. **Medir en cada paquete que toque luces**: `medir_tirones.gd` en Alta y en Baja, y `medir_rendimiento.gd --presupuesto`, con la Mac enchufada, la pantalla despierta (`caffeinate -d`) y la ventana a la vista. CSV a `docs/auditorias/4.0/`.

## 5. Paquetes de trabajo

Rama de integración `t3/4.0`. **Tres tandas, seis paquetes por tanda.** Cada paquete trabaja en su rama y **sólo toca los archivos de su columna «Dueño de»**. Si necesita algo de un archivo ajeno, usa el gancho que el corte dejó sembrado (§5.2); si el gancho no existe, lo pide al integrador y mientras tanto lo envuelve en su propio archivo.

### 5.1 Matriz beat → paquete → archivo

Cada beat del guion que pide algo que hoy no existe tiene dueño. Lo que no tiene fila está tachado en la conciliación del guion (§0).

| Día | Beat | Paquete | Archivo |
|---|---|---|---|
| Mar | Plano fijo de la casa de los abuelos | `martes` | `desvio_entrada.gd`, `hogar.gd` (sólo lectura) |
| Mar | Chiquito pegado a la mochila; echado en la puerta de servicio | `fondo` (`perro.pegado`) / `martes` | `perro.gd`, `dia_martes.gd` |
| Mar | Armario con la cinta RUBÉN; la mochila va y viene | `estacion` | `cosas_nico.gd`, `interior.gd` |
| Mar | Enseñar surtidor, caja, vuelto, ventanilla | `martes` | `dia_martes.gd` sobre `desvio_cobro.gd` y `mostrador.gd` |
| Mar | Lista de la tormenta: cartel caballete, balde bajo la gotera, lona de la leña | `estacion` | `tareas.gd`, `utileria.gd` |
| Mar | Parpadeo de luz con el rayo | `luz` | `corriente.parpadear` |
| Mar | La tele con el pronóstico | `estacion` | `tele.gd` |
| Mar | La madre llama; SMS; el fijo que corta | `nokio` (motor) / `martes` (guion) | `llamadas.gd`, `bandeja_datos.gd`, `dia_martes.gd` |
| Todos | **La lista de cierre** de cinco renglones (más uno de Sergio el jueves y uno de Nico el viernes) | `estacion` | `tareas.gd` |
| Todos | El auto de Nico; subir para cerrar el día | `estacion` | `cosas_nico.gd` |
| Mié | La linterna grande, prestada | `sigilo` | `linterna.gd` |
| Mié | Tranquerita, sendero, huella vieja, tala caído, claro, tierra | `fondo` | `fondo.gd`, `playa.gd`, `afueras.gd` |
| Mié | El paredón con la última luz | `fondo` | `tajamar.gd` |
| Mié | Huellas de perro, escarbar, del collar, correr junto | `fondo` | `perro.gd` |
| Mié | La figura entre los árboles; la clienta; las pisadas mojadas | `elenco` (motor) / `miercoles` (guion) | `culpa.gd`, `dia_miercoles.gd` |
| Mié | Los pasos atrás; la silueta a treinta metros | `miercoles` | `dia_miercoles.gd` con `perro.notar` y el actor `hombre` |
| Mié | El auto enfrente, la brasa, la colilla, las huellas | `elenco` | `acecho.gd` |
| Mié | El baúl entreabierto, la pala, tres paladas | `estacion` (baúl y pala) / `fondo` (`tapar`) | `cosas_nico.gd`, `fondo.gd` |
| Mié | El flash | `elenco` | `acecho.flash` |
| Jue | El corte; la luz de emergencia | `luz` | `corriente.gd` |
| Jue | El borrador; el Nokio que aparece ahí | `nokio` | `celular.gd` (`presentar`, modo `borradores`) |
| Jue | Sergio llama al Nokio (empujones) | `nokio` / `jueves` | `llamadas.gd`, `dia_jueves.gd` |
| Jue | Pilas de la góndola | `estacion` (el lugar) / `sigilo` (`cargar`) | `interior.gd`, `linterna.gd` |
| Jue | La casilla, el candado colgando, canilla, cebador, piola; apagar; **el pilar** | `luz` | `generador.gd` |
| Jue | La tele: placa, foto, portarretrato, dos prompts | `estacion` | `tele.gd`, `juego/afiches/` |
| Jue | La alarma del celular rojo; la mochila con el pañuelo | `estacion` | `cosas_nico.gd` |
| Jue | Tirar o guardar en el paredón | `fondo` | `tajamar.gd` |
| Jue | Pisadas de zapatilla en el sendero | `elenco` | `acecho.dejar("pisadas_sendero")` |
| Vie | Sergio no lo mira; apaga la tele | `viernes` | `dia_viernes.gd` (`gente.mirar(id, null)`) |
| Vie | «Fui yo.», tachada, en las respuestas de un SMS | `nokio` | `celular.gd`, `bandeja.gd` |
| Vie | Chiquito atado enfrente | `fondo` | `perro.atado` |
| Vie | El sobre y las cinco fotos (arte fijo) | `estacion` (arte) / `elenco` (`dejar`) | `juego/afiches/`, `acecho.gd`, `desvio_foto.gd` |
| Vie | El hombre agachado en la Cámara 2 | `corte2` (la cámara) / `viernes` | `interior.gd`, `dia_viernes.gd` |
| Vie | Las cubiertas tajeadas | `estacion` | `cosas_nico.tajear` |
| Vie | El volante en el surtidor | `estacion` (arte, `afiche()`) / `viernes` | `interior.gd`, `dia_viernes.gd` |
| Vie | Camila empapada; el tubo viejo que parpadea | `elenco` (figura) / `viernes` (tubo, por `corriente.parpadear`) | `culpa.gd`, `dia_viernes.gd` |
| Vie | El Nokio sube solo; hoja de lectura; casilla | `nokio` | `celular.gd`, `hud.gd` |
| Sáb | Tito junto al auto; la nota de Sergio | `sabado` | `dia_sabado.gd` |
| Sáb | Apagón de todo el pueblo; destellos del cielo | `luz` | `corriente.gd`, `desvio_luz.gd`, `clima.gd` |
| Sáb | Generador sin capuchón | `luz` | `generador.romper` |
| Sáb | El fijo con opciones; las guiñadas; el teléfono de Julián que suena | `nokio` (motor) / `elenco` (`guinada`) / `sabado` | `llamadas.gd`, `acecho.gd`, `dia_sabado.gd` |
| Sáb | Vidrio bajo de la puerta; cerradura dura del depósito; pasador y candado de servicio; armarios que se abren | `estacion` | `edificio.gd`, `interior.gd` |
| Sáb | Alambre de la tranquerita; cadena y candado de la pasarela; pajonal | `fondo` | `fondo.gd`, `tajamar.gd` |
| Sáb | Julián, su linterna, el grafo, las cuatro arenas | `sigilo` | `persecucion.gd`, `persecucion_arenas.gd` |
| Sáb | Billetera y llavero que salen de la mochila | `estacion` | `cosas_nico.gd` |
| Sáb | Camila de espaldas (claro, pasarela) | `elenco` | `culpa.gd` |
| Sáb | El sollozo; la respiración contenida | `sonido` / `corte2` (`audio.contener`) | `sonidos.mjs`, `audio.gd` |
| Fin | Captura, elección con tachadas, confesión, tres pulsaciones | `sabado` (sobre `nokio`: `dialogo` con tachadas) | `finales.gd`, `pantallas.gd` |
| Fin | Planos fijos de los dos finales; patrullero; resplandor azul; interior del auto gris con dos objetos | `sabado` | `plano_final.gd` |
| Fin | Último SMS con la tecla vacía; tarjetas; epílogo | `sabado` | `finales.gd` |

### 5.2 Lo que siembra el corte (ganchos)

Para que en la tanda 1 nadie toque un archivo ajeno, el paso C2 deja escrito, con cuerpo mínimo y ya llamado desde donde corresponde:

| Gancho | Dónde | Para quién |
|---|---|---|
| `j.corriente.registrar(lugar, callback)`, ya llamado desde `playa.gd`, `edificio.gd`, `utileria.gd`, `luces.gd`, `gomeria.gd`, `caserio.gd`, `radio.gd`, `audio.gd`, `interior.gd` e `inquietud.gd`, cada uno con el callback que hoy tiene | `corriente.gd` (mínimo: guarda y reenvía) | `luz` |
| `tareas._parpadeo` llama a `j.corriente.parpadear()` | `tareas.gd` | `luz` |
| `afueras.alumbrado(f)` y el uniforme en los sombreadores; `afueras.cerco(zonas)` | `afueras.gd` | `luz`, `fondo`, `sigilo` |
| `turno.registrar()`, `turno.tick(dt)`, `turno.sin_congelar` | `turno.gd` | todos; `sigilo` |
| `j.camaras_de_nico()`, `j.camaras_ajenas()`; las cámaras secundarias se crean sin ventana; la Cámara 2 del monitor | `turno.gd`, `interior.gd`, `luces.gd` | `elenco`, `viernes` |
| `RELLENO` de cinco actores y la prueba del choque de capas | `personas.gd` | `elenco` |
| `objetos.impacto(pos, fuerza)` como señal general (queda `impacto_en_el_shop` como alias); meta `trama` en `nuevo()` y `reiniciar()` | `objetos.gd` | `sigilo`, `estacion` |
| `audio.contener(valor)` | `audio.gd` | `sigilo` |
| La fila `"nico"` en `desvio_auto.DATOS` | `desvio_auto.gd` | `estacion` |
| Privados que usan otros, públicos y sin guion bajo: `llamadas.callar`, `interior.afiche`, `inquietud.a_la_vista`, `libreta.renglones`, `Pantallas.pausa`, `caserio.huella`, `celular.foco_prendido` | cada archivo | varios |
| Nodos mínimos montados en `turno.gd`: `corriente`, `linterna`, `tele`, `fondo`, `tajamar`, `cosas_nico`, `generador`, `culpa`, `acecho`, `sustos`, `persecucion`, `finales`; cada uno con `montar()`, `reponer()` y registrado en `tick` | `turno.gd` y un archivo mínimo por nodo | los llena su dueño |
| Secciones vacías de `textos.md` (§2.2), una por dueño | `textos.md` | todos |

**Sonido** (D16): el paquete `sonido` es dueño de `herramientas/sonidos.mjs` y de `GAIN` y `RADIOS` en `audio.gd`, y entrega en la tanda 0 la lista cerrada, que sale de la matriz: `generador_tiron`, `generador_marcha`, `generador_ahogo`, `llave_cuchilla`, `linterna_clic`, `linterna_falla`, `linterna_rueda`, `tele_prende`, `tele_estatica`, `tele_cortina`, `casilla_beep`, `linea_muerta`, `portero`, `chicharra`, `respiracion_telefono`, `alarma_cami`, `tono_julian`, `chapoteo`, `pala_tierra`, `escarbar`, `sobre_papel`, `golpe_ventanilla`, `tranquera_pasador`, `alambre`, `candado`, `cadena`, `cerradura_dura`, `vidrio_bajo`, `puerta_cede`, `forcejeo`, `golpe_seco`, `cubiertas_siseo`, `flash_camara`, `sollozo`, `viento_norte`. Un id pedido después se registra con el **pip marcador** hasta que el paquete `cierre` lo reemplace, y `prueba_sonido` falla al cierre si queda algún marcador.

Archivos compartidos, con regla fija:

| Archivo | Regla |
|---|---|
| `juego/tramos.gd`, `juego/dias.gd`, `juego/turno.gd` | Sólo el corte. Después, cambios por pedido al integrador. |
| `juego/copy/textos.md` | Cada paquete escribe **sólo en su sección**, y agrega clave y uso en el mismo commit. |
| `juego/copy/INDICE.md` | Generado. En conflicto, se regenera con `python3 herramientas/copy.py`. Nadie lo resuelve a mano. |
| `juego/audio.gd`, `herramientas/sonidos.mjs` | `sonido` en la tanda 0; `cierre` después. Los demás piden. |
| `juego/medicion/dias_dev.gd` | El corte deja una fila por tramo; cada día agrega las de sus pasos en su bloque. |
| `juego/medicion/medir_rendimiento.gd` (`PRESUPUESTO`) | `base` y `cierre`. |
| Archivos de sistemas, en la tanda 2 | Un día no reescribe un sistema. Si le falta una función, la agrega **al final** del archivo del sistema, en un commit aparte, y lo anota para `cierre`. |

### 5.3 Tanda 0 · cimientos

`base`, `gris` y `sonido` corren en paralelo desde el primer momento, sobre `main`, sin tocar nada que toque el corte. `corte1` → `corte2` → `corte3` van en serie, con un solo dueño cada uno, y cada uno deja `verificar_demo.py` verde.

| Paquete | Dueño de | Qué hace | Aceptación (medible) | Entrega |
|---|---|---|---|---|
| **`base`** | `docs/auditorias/4.0/`, `medicion/medir_rendimiento.gd`, `medicion/medir_tirones.gd` | Mide `main` enchufado, en Alta y Baja. Las tres mediciones del foco con sombra (§4.1) y la de los dos focos en gris (§4.2). Separa `carga_dia` de la entrada de tramo en `medir_rendimiento.gd`. | Dos CSV de presupuesto y dos de tirones guardados; una tabla con las combinaciones de luz que compilan de nuevo; **la decisión «sombra adentro: sí o no» escrita con su número**. | CSV y `docs/auditorias/4.0/BASE.md` |
| **`gris`** | `medicion/persecucion_gris.gd` (descartable) | **La persecución en gris**: el salón real más un sendero provisorio de cajas con las cotas del croquis, el actor `hombre` actual sobre un grafo escrito a mano, un foco colgado con cono visible, detección por dos rayos, trancas de 6 s y la captura en un rectángulo. Sin historia, sin arte. Se juega **con ventana** y lo juega alguien que no conozca el diseño. | Tres partidas grabadas (correr, esconderse, quedarse quieto) de 6 a 9 min; una página con qué se entendió sin explicación y qué no; **veredicto: sistémica, o plan B por tramos guionados** (§3.11). | El guion de prueba, tres capturas de video o de cuadros y `docs/auditorias/4.0/GRIS.md` |
| **`sonido`** | `herramientas/sonidos.mjs`, los WAV, `GAIN` y `RADIOS` de `audio.gd` | Sintetiza y registra la lista cerrada de §5.2. Deja el pip marcador como función. | Los 35 ids existen, suenan y tienen nivel y radio; `prueba_sonido` verde; ninguno es un WAV en silencio. | Los WAV y la tabla de niveles |
| **`corte1`** | `tramos.gd`, `turno.gd` (`tick`, `registrar`), `pruebas/` (separación), `project.godot` y `export_presets.cfg` (versión), `docs/diseno/NICO.md`, `CLAUDE.md`, `herramientas/verificar_demo.py` | **C1.** Separa las pruebas de mundo de las de trama (las 51 que quedan pasan sin depender de la trama). Crea `tramos.gd` con `rasgo()`. `turno.tick(dt)` con el registro, usado por `_physics_process` y por el arnés. Versión 4.0.0. Reemplaza `NICO.md` por la biblia nueva y la lista de nombres vedados. Hace los dos `grep` (`j\.desvio\.` y `historia\.etapa`) y deja la lista cerrada de consumidores. `verificar_demo.py` imprime duraciones. | `verificar_demo.py` verde con la campaña vieja todavía andando; `prueba_tramos` verde contra la tabla; la lista de consumidores, archivo por archivo, en el PR. | `prueba_tramos` |
| **`corte2`** | `dias.gd`, `dia_*.gd` (esqueleto), `conciencia.gd`, `sustos.gd`, `medicion/dias_dev.gd`, `dev.gd`, `episodio.gd`, todos los consumidores de la lista de C1, los ganchos de §5.2 | **C2.** `dias.gd` con los cinco días como **esqueleto caminable** (cada paso avanza por una acción o por tiempo), cierre de día, guardado v3 y `reponer()`, **conviviendo con `desvio.gd` detrás de una bandera** en turno.gd L35. Migra los consumidores **de a un archivo**, con `prueba_tramos` corriendo contra los dos directores. Siembra todos los ganchos. Marca pendientes las cuatro pruebas de §2.3. | `verificar_demo.py` verde con la bandera en los dos valores. Una partida de martes a sábado en el esqueleto termina sola con un jugador automático. `prueba_despistado` sobre el esqueleto: los 24 tramos terminan solos. | `prueba_dias_guardado`, `prueba_dias_dev_*`, `prueba_conciencia`, `prueba_despistado` |
| **`corte3`** | Los borrados y vaciados de §2, `textos.md` (poda y secciones), `herramientas/copy.py`, `pruebas/` (las 26 que se borran) | **C3.** Borra `desvio.gd` y sus satélites, la trama, sus pruebas y sus claves; saca la bandera; crea las secciones vacías; la regla de `*_datos.gd` en `copy.py`. | `verificar_demo.py` verde. `copy.py` sin claves faltantes. `grep` de los nombres vedados en `juego/` da cero. `medir_rendimiento.gd --presupuesto` barre las 24 filas y sale con 0. **Lista cerrada**: ninguno de los archivos de la lista de C1 contiene un id de fase o de etapa viejo (la lista de archivos va en el PR; no «ningún archivo»). | — |

### 5.4 Tanda 1 · sistemas (en paralelo, después de `corte3`)

Ninguno depende de otro de la misma tanda: lo que necesitan de un archivo ajeno está sembrado.

| Paquete | Dueño de | Depende de | Aceptación (medible) | Prueba que entrega |
|---|---|---|---|---|
| **`luz`** | `corriente.gd`, `generador.gd` (con el pilar), `desvio_luz.gd`, `clima.gd`, `cercania.gd`; sección «Corriente y generador» | `corte3`, `base` | Los ocho aspectos existen; los cuatro estados dan la tabla de §3.5; cero luces del grupo `red` visibles en `apagon` después de 120 s de `tick`; ningún lote proyecta en el apagón; destellos del cielo sin `Light3D`; el generador arranca en el orden bueno en menos de 25 s de juego y se resuelve solo a los 420; `ANIMOS` por mirador; la carga de Empezar crece menos de 1,0 s respecto de la base; ningún tirón nuevo sobre 60 ms en Alta ni en Baja. | `prueba_corriente`, `prueba_generador`, `prueba_desvio_luz` |
| **`estacion`** | `edificio.gd`, `interior.gd`, `tele.gd`, `tareas.gd`, `mostrador.gd`, `utileria.gd`, `cosas_nico.gd`, `juego/afiches/`, `herramientas/afiches.py`; secciones «Estación» y «Tele» | `corte3` | La lista de cierre de cinco renglones, con renglón extra por día; la lista de la tormenta; armario, mochila (va y viene), celular de ella con alarma, billetera y llavero ocultos; auto de Nico, baúl con sus tres estados, pala, cubiertas; vidrio bajo, cerradura dura, pasador y candado, armarios que abren; la tele con los tres resultados y el contador atado a la vista; placas, foto del paredón, volante y las cinco fotos del sobre; la vista `shop` no pasa de 900 llamadas con la tele prendida. | `prueba_tele`, `prueba_cosas_nico`; `prueba_interior`, `prueba_tareas` y `prueba_ventanilla` adaptadas |
| **`nokio`** | `celular.gd`, `bandeja.gd`, `bandeja_datos.gd`, `llamadas.gd`, `pantallas.gd`, `hud.gd`, `libreta.gd`, `charlas.gd`, `ajustes.gd`, `menu_estilo.gd`, `medicion/capturas_nokio.gd`, `prueba_estilo`; secciones «El celular de Nico» e interfaz | `corte3` | Estados por id; apagado al empezar; señal por lugar; ningún mensaje se marca leído sin abrirlo; `presentar()`; modos `opciones`, `confirmar` y `borradores`; la hoja de lectura del hilo y de la casilla con marca de avance; respuestas tachadas; llamadas por `nokio` y por `fijo`; `dialogo()` con tachadas imposibles de elegir por los tres caminos, gracia de 2 s y sin opción apuntada; placa de día y relato de cierre con variantes; la fecha sale de `j.desvio.fecha()`; el aviso en dos niveles reaparece con `aviso_version` menor que 4; renglón tachado en la libreta; Conversaciones ordena por (día, hora). | `prueba_bandeja`; `prueba_nokio`, `prueba_celular`, `prueba_libreta` rehechas; `prueba_menu`, `prueba_hud`, `prueba_ajustes`, `prueba_estilo` adaptadas |
| **`fondo`** | `fondo.gd`, `tajamar.gd`, `afueras.gd`, `playa.gd`, `desvio_mapa.gd`, `perro.gd`, `calle.gd`, `rutinas.gd`, `vecinos.gd`, `caserio.gd`, `laguna.gd`; sección «El fondo y el tajamar» | `corte3`, `base` | Todo `Fondo.ZONAS` con piso y sin huecos (`buscar_huecos.gd`); de la boca al paredón, entre 68 y 72 m; la huella vieja, 18 m; el claro no se ve desde el sendero; el tope sur partido y los dos grupos de álamos fuera; 10 a 15 coberturas con sombra y capa 64; `cerco()` no deja salir ni deja a Nico afuera; tres estados del claro; tirar y guardar en el paredón; el perro: rastro, escarbar, del collar, correr junto, pegado, atado; doña Irma (`vec_peaton`) con su casa de enfrente y su agenda; la laguna cerrada; vistas `sendero`, `claro` y `tajamar` bajo 600 llamadas **con las sombras**; entrar al sector no deja un cuadro sobre 50 ms. | `prueba_fondo`, `prueba_tajamar`; `prueba_afueras`, `prueba_perro_entorno`, `prueba_rutinas`, `prueba_caserio`, `prueba_laguna` adaptadas |
| **`elenco`** | `personas.gd`, `desvio_actores.gd`, `desvio_auto.gd`, `culpa.gd`, `acecho.gd`, `inquietud.gd`, `desvio_sobresaltos.gd`, `juego/caras/`, `herramientas/pintar_caras.py`, `herramientas/caras.py` | `corte3` | Julián (id `hombre`: campera azul, sin gorra), Camila (id `mariana`: seca y empapada) y doña Irma (`vec_peaton`) con cara; todo oculto en el árbol desde la carga; las seis comprobaciones de culpa de §3.7; cada evento real cumple `rastro()` y sobrevive a guardar y retomar; guiñadas y flash sin combinación de luz nueva; ningún actor nuevo suma más de 12 llamadas de dibujo a la vista del playón. | `prueba_culpa`, `prueba_acecho`, `prueba_sustos`; `prueba_personas`, `prueba_caras` y `prueba_desvio_actores` adaptadas |
| **`sigilo`** | `linterna.gd`, `persecucion.gd`, `persecucion_arenas.gd`, `manos.gd`, `facon.gd`; sección «La persecución» | `corte3`, `gris` (veredicto), `base` (sombra adentro) | API de §3.6 completa; `alumbra()` exacta contra pared, góndola y cobertura; los dos focos en el árbol desde la carga; prender y apagar no deja un cuadro sobre 30 ms (con ventana). Las cuatro arenas sobre el grafo, con las coordenadas de §3.9 y un fondo de cajas propio para probar; los cinco jugadores automáticos dentro de mínimo y máximo, con todas las invariantes de §3.11; la arena B guionada con la revelación siempre a menos de 5 m; el quieto. | `prueba_linterna`, `prueba_persecucion`; `prueba_manos` rehecha |

### 5.5 Tanda 2 · los días y el cierre

Los cinco días van en paralelo. Cada uno es dueño de su `dia_<día>.gd`, su sección de `textos.md`, su bloque de `dias_dev.ESCENAS`, su prueba y su recorrido con ventana. `cierre` va al final, en serie.

| Paquete | Depende de | Aceptación (medible) | Entrega |
|---|---|---|---|
| **`martes`** | `nokio`, `estacion`, `luz`, `fondo` (perro), `elenco` | Plano de la casa; surtidor, caja y ventanilla enseñados con Sergio y jugables por quien no sabe; **ningún baúl**; las tres salidas de `madre` y la omisión; el fijo suena y corta; el cierre arma el relato con lo hecho; de 18 a 20 min en el recorrido directo. | `prueba_martes`, `medicion/recorrido_martes.gd` |
| **`miercoles`** | `fondo`, `elenco`, `sigilo` (linterna), `nokio`, `estacion` | La misión entera, con el paredón; el perdido recibe pista a los 100 s y el perro lo guía a los 360; la figura y los pasos a más de 60 s y en lugares distintos; la clienta con el baño con llave y sin tocar nada del mundo; las cuatro salidas de `tapar`; `sergio` con sus cuatro salidas. | `prueba_miercoles` (con Julián ya ubicado antes de la aparición), `recorrido_miercoles.gd` |
| **`jueves`** | `luz`, `sigilo` (linterna), `estacion`, `fondo`, `nokio`, `elenco` | Corte, borrador, pilas, casilla y generador con sus empujones al Nokio; los tres resultados de `noticia` con el contador atado a la vista; la alarma, el paredón y las tres salidas de `celular_cami`; el pilar en el cierre. | `prueba_jueves`, `recorrido_jueves.gd` |
| **`viernes`** | `nokio`, `elenco`, `estacion`, `luz`, `fondo` (perro atado) | «Fui yo.» tachada; sobre, cubiertas por la Cámara 2 y volante con su rastro; Camila empapada sólo sin testigos, y el tubo por `corriente`; el Nokio sube solo; las tres salidas de `mensajes_cami`, con el corte en el 6/11; la casilla una sola vez. | `prueba_viernes`, `recorrido_viernes.gd` |
| **`sabado`** | `sigilo`, `fondo`, `luz`, `estacion`, `elenco`, `nokio` | `dia_sabado.gd`, `finales.gd`, `plano_final.gd`; las arenas ajustadas sobre el mundo real; los cinco jugadores automáticos llegan a la captura entre 7 y 12 min; la revelación y la captura ocurren una vez; las 64 combinaciones dan las tachadas de la tabla; los dos finales con cada valor de `celular_cami`; sin entrada no hay final; el guardado se borra; vistas `apagon_*` dentro del presupuesto en Alta y en Baja. | `prueba_sabado`, `prueba_finales`, `prueba_persecucion` completa, `recorrido_sabado.gd` |
| **`cierre`** | los cinco días | Une las ramas; `prueba_despistado` sobre los 24 tramos reales, sin excepciones; los cinco recorridos con ventana; revisión de juego limpio clave por clave (guion §12); `copy.py` con error por claves sin uso; ningún sonido marcador; `PRESUPUESTO` nuevo y medición en Alta y Baja; `CLAUDE.md`, `docs/README.md`, `docs/Pruebas.md`, `docs/windows/Ayuda.txt`; export. | `verificar_demo.py` verde; una partida entera por cada final, jugada con ventana; ninguna nota afirma algo falso sobre Camila ni finge no conocer a Julián; código de salida 0 de `medir_rendimiento.gd --presupuesto` en las dos calidades, cero entradas de tramo sobre 50 ms, cero tirones sobre 60 ms, CSV guardados; los dos export arrancan y llegan al martes; el EXE no trae el panel. |

Renombrar `j.desvio` y los `desvio_*.gd` que quedan es opcional, mecánico y posterior: no es un paquete de la 4.0.

### Dependencias

```
base ───────────────┬──────────────► luz, fondo, sigilo (sombra adentro)
gris ───────────────┼──────────────► sigilo (veredicto: sistémica o plan B)
sonido ─► corte2    │
corte1 ─► corte2 ─► corte3 ─┬─► luz ──────┐
                            ├─► estacion ─┤
                            ├─► nokio ────┼─► martes, miercoles, jueves, viernes, sabado ─► cierre
                            ├─► fondo ────┤
                            ├─► elenco ───┤
                            └─► sigilo ───┘
```

## 6. Camino crítico y recorte mínimo jugable

### Camino crítico

**`corte1` → `corte2` → `corte3` → `sigilo` y `fondo` → `sabado` → `cierre`**, con **`gris`** corriendo al lado desde el primer día.

- **El corte** es el cuello de botella: hasta que termina, nadie de la tanda 1 puede empezar sin pisarse. Por eso va partido en tres pasos verdes y sin cambios de nombre (D2, D3).
- **La persecución** es la pieza sin antecedente y el riesgo mayor. Por eso `gris` no espera al corte: se juega con ventana mientras el corte avanza, y su veredicto llega antes de que `sigilo` escriba una línea. Si no convence, se pasa al plan B cuando todavía es barato.
- **La geografía del fondo** fija tiempos, escondites y lo que hay que precalentar: está fijada en §3.9 con el croquis del guion. Si cambia después de `fondo`, se rehacen las arenas C y D.
- Segundo camino, más corto: **`corte3` → `nokio` → `viernes`**. El hilo de Cami es el corazón del giro.
- El rendimiento no es un paso final: `base` mide antes, cada paquete de luces mide el suyo y `cierre` sólo confirma.

### Orden de recorte

Primero lo que no cuesta historia.

1. **Ya recortado** (lo agregaba el guion y el dueño no lo pidió): casa jugable, ramas, góndolas volteadas y puerta rota, epílogos caminables, interior del auto con objetos, tablero de transferencia y bidón, Sergio en la chata, barranca y zanja, fotos sacadas de la partida, nieve, planificador de sustos sueltos, modos `hilo` y `buzon` del Nokio, casa de la vecina, hitos con nombre construidos (el reloj y el puesto quedan en un cartel y en lo que dice la gente).
2. **Se puede sacar sin tocar la historia:**

| Se posterga | Reemplazo en el mínimo | Ahorra |
|---|---|---|
| Tele con noticiero (`tele.gd`) | El boletín por la radio: `radio._programa` (L307) y cambiar con `siguiente()` (L168). La decisión `noticia` queda igual. **Cuesta**: la cara de Camila deja de verse el jueves; pasa al volante del viernes. | Un tercio de `estacion` |
| Linterna-objeto con pilas | La linterna del Nokio para Nico; `Linterna.colgar()` sólo para Julián. El paso `pilas` del jueves desaparece. | Medio `sigilo` (linterna) |
| Generador con tres pasos | Una sola acción con sonido, más el pilar. | Parte de `luz` |
| Cursor que escribe solo en el borrador | El borrador abierto y quieto. | Una animación |
| Camila empapada de cerca | La misma figura a doce metros; las marcas, en la textura de la cara cuando esté. | Parte de `elenco` |
| Rutinas de vecinos por día | La agenda actual por franja del día, igual los cinco días. | Parte de `fondo` |
| Distracción con un objeto | Julián sólo gira y alumbra hacia el ruido desde su nodo. | Parte de `sigilo` |
| Diez minutos de persecución | Siete u ocho: tres arenas sistémicas con mínimos de 80, 110 y 70 s y máximos de 120, 160 y 100 s. | Afinado |
| Foto 3 y flash | El sobre con cuatro fotos. | Una rama de `tapar` |

3. **Lo que no se recorta**: la conciliación del guion (§0); el corte en tres pasos con `tick` y los ganchos; el dueño único de la corriente; la bandeja con ids y el hilo de Cami (cerrado, abierto, borrado); la capa de culpa con su prueba; las seis decisiones con omisión y las tachadas; `prueba_despistado` sin excepciones; la persecución en gris adelantada; el fijo del martes; la misión del perro con el paredón y el claro; el corte del jueves; el celular de ella y el tajamar; un susto real con rastro y uno de culpa por día desde el miércoles; la revelación en el depósito; la captura fija; los dos finales.

Con el recorte del punto 2 entero, la tanda 1 sigue siendo de seis paquetes, pero `estacion`, `sigilo` y `luz` bajan a la mitad.

## 7. Riesgos que quedan abiertos

| Riesgo | Señal temprana | Qué hacer |
|---|---|---|
| El sigilo no funciona como juego | En `gris`, quien juega no entiende cuándo lo ven, o deja de esconderse al segundo agarre. | Plan B por tramos guionados (§3.11), decidido antes de la tanda 1. |
| El corte se alarga y bloquea todo | La lista de consumidores de C1 pasa de 45 archivos, o C2 no logra tener verde la bandera en los dos valores. | Migrar de a un archivo, con `prueba_tramos` contra los dos directores; no borrar nada hasta C3. |
| La captura fija se siente trampa | En los recorridos con ventana, el jugador deja de esconderse. | Que los agarres cuesten (la luz, el paso) y que las líneas de Julián cambien; la regla del quieto; revisar con alguien que no conozca el final. |
| El sigilo afuera es injusto | El jugador automático sigiloso no pasa el sendero sin agarre. | Más coberturas declaradas; recorrido más largo. |
| La sombra de la linterna pasa el presupuesto | `base` mide el salón sobre 800 llamadas con el foco barriendo. | Sin sombra adentro (regla ya escrita, §4.1); en Windows, sin sombra también afuera en Baja. |
| Luces zombis en el apagón | `prueba_corriente` falla después de sumar un sistema. | Todo lo que prende una luz de red se registra en `corriente`; la prueba cuenta el grupo `red`. |
| El giro queda tramposo | Una nota afirma algo sobre Camila, dice «un tipo» por Julián o niega algo que se vio. | Las tres reglas de redacción del guion (§3) y la revisión clave por clave de `cierre`. No hay prueba automática que lo mida. |
| Un toque de más elige el final | — | La gracia de 2 s, ninguna opción apuntada y `prueba_finales`. |
| Las pruebas pasan en vacío | Un sistema nuevo no avanza en la prueba. | `turno.tick` con registro (D14): lo que no se registra tampoco corre en el juego. |
| La voz del mensaje de voz arruina el momento | Suena a pips. | Decisión del dueño: grabar una voz real para esa sola pieza, o confiar en el texto, el ritmo y la respiración. |
| Windows sin medir | — | Sigue pendiente desde la 3.0: una PC real antes de publicar. |
