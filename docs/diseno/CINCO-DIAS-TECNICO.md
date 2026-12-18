# Cinco días · arquitectura técnica de la campaña nueva

Cómo se arma en el código la campaña de cinco días que reemplaza a El Desvío: qué se borra, qué se conserva, qué sistemas nuevos hacen falta, con qué API, cuánto pueden costar y cómo se reparte el trabajo. **Spoilers completos.**

Este documento no escribe la historia. Quién es Nico, qué dice cada personaje, los textos de los SMS y la geografía con nombre propio salen de la biblia y del guion por día (documentos hermanos de esta carpeta). Acá se fijan **nombres de archivos, ids de tramo, claves de `datos`, firmas de funciones y dueños por archivo**: son el contrato entre paquetes. Si el guion necesita cambiar un id, se cambia acá en el mismo commit.

Punto de partida: `main` en `0916e09` (la 3.0 integrada, sin publicar). Los números de línea son de ese commit. Los que este documento no verificó salen del relevamiento previo de director, mundo, celular y sigilo; el paquete que toque cada archivo los confirma al abrirlo.

## 0. Decisiones técnicas y supuestos

Decisiones que este documento toma (cada una se puede discutir, pero hay que discutirla antes de la tanda 0):

| # | Decisión | Por qué |
|---|---|---|
| D1 | **Director nuevo `juego/dias.gd`**, un archivo por día (`dia_martes.gd` … `dia_sabado.gd`) y la tabla estática `juego/tramos.gd`. `desvio.gd` no se reescribe en el lugar: se borra. | El 75 % de `desvio.gd` (2.582 líneas) es trama metida en `match`; `avanzar()` (L614-738) mezcla el reloj con la máquina de visitas y con umbrales del clímax viejo. Copiar por pedazos arrastra condiciones muertas. |
| D2 | El miembro de `turno.gd` **sigue llamándose `j.desvio`** (turno.gd L35 pasa a precargar `res://dias.gd`) hasta el cierre. | Hay unas 170 referencias `j.desvio.*` en 26 archivos. Renombrar en medio de quince paquetes en paralelo es pedir conflictos. El cambio de nombre es un paquete mecánico del final, fuera del camino crítico. |
| D3 | Los archivos `desvio_*.gd` que sobreviven **no se renombran** hasta ese mismo paquete final. Todo archivo nuevo nace sin el prefijo. | Igual que D2. |
| D4 | **Ids de tramo planos y ordenados con prefijo de día** (`mar_`, `mie_`, `jue_`, `vie_`, `sab_`), en una sola tabla. Ningún otro archivo vuelve a tener una lista de ids de tramo: le pregunta a la tabla. | Hoy unas 15 tablas en otros archivos comparan cadenas de fase y fallan en silencio (`desvio_luz.fase()` sólo deja un `push_warning`, L239-241). |
| D5 | **Ningún día cruza la medianoche.** Todos los turnos terminan antes de las 00:00. | Saca de raíz el reloj que retrocede, la fecha de la pausa partida en dos (hud.gd L207-211) y el orden de Conversaciones. El reloj absoluto es `dia * 1440 + minutos`. |
| D6 | **Guardado nuevo**: archivo `…cfg.dias`, sección `campana`, `version: 3`. El archivo viejo `…cfg.desvio` no se lee, no se migra y no se borra. | Fases y `datos` no tienen equivalente. Reusar el archivo con ids repetidos (`turno`, `amanecer`) dejaría entrar una partida 2.9 con `datos` ajenos (`leer()` L89-103). |
| D7 | **Los puntos invisibles son una función de las decisiones guardadas**, no un contador. | Se guardan solos, los saltos F1 los fijan con banderas y no se desvían al retomar. |
| D8 | **El tajamar es un lugar nuevo y chico** detrás de la estación, al final del sendero. La laguna de la 3.0 (centro en 84,162, a unos 180 m pasando el pueblo) no es el tajamar. | Agachado a 0,95 m/s, 180 m son más de tres minutos de traslado por el medio del pueblo. El clímax pide estación → depósito → sendero → tajamar en una sola línea. |
| D9 | **Un dueño único de la corriente** (`juego/corriente.gd`). Nadie más prende ni apaga una luz de red. | Hoy `desvio_luz._luces`, `utileria.luz`, `inquietud._prender`, `tareas._parpadeo`, `caserio._vivir` y `playa.corriente` deciden cada uno por su cuenta: en un apagón quedan luces zombis. |
| D10 | **La persecución es un director por arenas con rondas fijas**, no navegación libre. Que lo vean nunca termina la partida. | No existe navegación de personas fuera del shop (`gente.andar` sigue listas de puntos); el único antecedente (`desvio_asedio.gd`) funciona porque los caminos están escritos a mano. |
| D11 | **Camila vive en una capa de render propia** que sólo dibuja la cámara de Nico, y su sistema no tiene referencias a nada que pueda cambiar el mundo. | La regla «alucinación, no fantasma» tiene que ser comprobable por una prueba, no una intención. |
| D12 | **El borrado de la trama vieja es un solo paquete en serie** (el corte), antes de abrir el trabajo en paralelo. | `verificar_demo.py` corre todo `prueba_*.gd` y unas 50 de las 77 pruebas tocan la trama; sin el corte hecho de una vez, cada paso intermedio queda sin red. |

Supuestos de mundo que la historia necesita y que hoy no tienen soporte físico. Los tomo por defecto para que haya dónde colgar los sistemas; **los confirma el dueño del juego o el guion**:

| # | Supuesto | Qué habilita |
|---|---|---|
| S1 | Nico duerme en **un catre al fondo del depósito** (Sergio se lo presta). La casa frente a la plaza queda cerrada. | El paso de un día al otro sin salir de la estación; un lugar para la mochila. |
| S2 | Nico llegó en **un auto propio**, estacionado al costado del depósito desde el martes. | Trajo el cuerpo; las cubiertas tajeadas del viernes; en HUIR se va en el auto de Julián porque el suyo no anda. |
| S3 | La **vecina del perro** vive en una casa nueva al borde del fondo, a la vista de la boca del sendero. | La misión del miércoles; «el perro nunca se mete ahí»; quién preguntó por el chico nuevo. |
| S4 | El sábado **no hay tormenta eléctrica**: niebla y, si entra, nieve. | El apagón con relámpagos sumaría una combinación de luces más y sombras de las casas en cada rayo (ver §4). |
| S5 | **El fondo no tiene señal**; la estación tiene dos rayitas a toda hora. | Los SMS de noche que sostienen cada día; nadie pide ayuda desde el tajamar. |

Preguntas abiertas que no bloquean la tanda 0: los umbrales de los puntos (§3.2), si el hilo de Cami se lee en el aparato o en una vista de lectura (§3.3), y si se graba una voz real para el mensaje de voz (hoy todo el habla es síntesis, `audio.voz()` L1154).

## 1. La campaña en el código

### 1.1 Archivos

| Archivo | Qué es | Tamaño esperado |
|---|---|---|
| `juego/tramos.gd` | `RefCounted` sin estado. La tabla `TRAMOS` y las ayudas estáticas. Lo precargan el director, la luz, el sonido, el celular, las pruebas y la medición. | 150 |
| `juego/dias.gd` | Director (`extends Node`, queda en `j.desvio`). Guardado, día y tramo, reloj, despacho a cada día, cierre de día, final. Sin trama. | 600 a 700 |
| `juego/dia_martes.gd` … `dia_sabado.gd` | Un `RefCounted` por día con la interfaz de §1.4. Dueño de sus pasos, sus `match` de `responder` y sus prompts. | 400 a 700 cada uno |
| `juego/conciencia.gd` | Puntos invisibles (§3.2). | 90 |
| `juego/medicion/dias_dev.gd` | Saltos del panel F1 (§1.7). Reemplaza a `medicion/desvio_dev.gd`. | 180 |

Regla de tamaño: ningún `match` del director pasa de unas decenas de líneas. Si un día necesita un `match` de más de 150 líneas en `responder`, se parte por tramo dentro de su archivo.

### 1.2 La tabla de tramos (contrato)

`juego/tramos.gd`, una fila por tramo, en orden de juego:

```gdscript
extends RefCounted
## [id, día, hora, hasta, luz, sonido, quién está en la caja, tope de sustos, pueblo dormido]
const TRAMOS := [
	["mar_surtidor", 0, "17:40", "18:30", "tarde", "calmo", "sergio", 0, false],
	...
]
const DIAS := ["martes", "miercoles", "jueves", "viernes", "sabado"]
const FECHAS := ["14/11/06", "15/11/06", "16/11/06", "17/11/06", "18/11/06"]


static func fila(id: String) -> Array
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

Los tramos. Las horas y los nombres de los pasos los puede afinar el guion; **los ids son el contrato**. «Hasta» es el tope del reloj dentro del tramo (hoy el tope es «la hora del tramo siguiente», desvio.gd L654-662; el último tramo de un día necesita el suyo).

| Id | Día | Hora | Luz | Sonido | Caja | Tope | Qué pasa | Pasos para F1 |
|---|---|---|---|---|---|---|---|---|
| `mar_surtidor` | mar | 17:40 | `tarde` | calmo | sergio | 0 | Sergio enseña el surtidor: una carga completa. | `sergio`, `cargar`, `cobrar` |
| `mar_caja` | mar | 18:30 | `atardecer` | calmo | sergio | 0 | La caja y el vuelto. | `venta`, `vuelto` |
| `mar_ventanilla` | mar | 20:10 | `noche` | calmo | sergio | 1 | La ventanilla nocturna. Entra la tormenta. | `cerrar_frente`, `bandeja` |
| `mar_tormenta` | mar | 21:30 | `tormenta` | inquieto | nico | 1 | Se queda tarde. El Nokio apagado, las perdidas de la madre, la fila de Cami («Ahora no.»). Decisión `madre`. | `solo`, `nokio`, `madre` |
| `mar_fijo` | mar | 22:40 | `tormenta` | inquieto | nico | 2 | Suena el fijo. «¿Hola?». Cortan. Cierre del día. | `suena`, `cerrar` |
| `mie_turno` | mie | 18:00 | `tarde` | calmo | sergio | 1 | SMS de la madre sobre Julián. La clienta del baño (culpa). Decisión `sergio`. | `sms`, `clienta`, `bano`, `sergio` |
| `mie_perro` | mie | 20:30 | `noche_cerrada` | inquieto | sergio | 3 | La vecina pide ayuda. Huellas, sendero, el perro escarba, la aparición, los pasos, la corrida. | `vecina`, `huellas`, `claro`, `aparicion`, `correr` |
| `mie_vuelta` | mie | 21:40 | `noche` | tenso | sergio | 2 | «Nunca se mete ahí». El auto con las luces apagadas enfrente. | `vecina`, `auto` |
| `mie_noche` | mie | 23:10 | `noche_cerrada` | inquieto | nico | 1 | Decisión `tapar`: volver con la pala o irse a dormir. Cierre. | `elegir`, `tapar`, `cerrar` |
| `jue_turno` | jue | 18:30 | `atardecer` | inquieto | sergio | 1 | SMS de la madre sobre la policía. La tele: decisión `noticia`. | `sms`, `tele` |
| `jue_corte` | jue | 20:45 | `corte` | tenso | sergio | 2 | Corte de luz en la estación. Linterna, generador. | `corte`, `linterna`, `generador` |
| `jue_vecina` | jue | 21:40 | `noche` | inquieto | sergio | 2 | «Alguien preguntó por el chico nuevo». El mensaje de Cami a medio escribir. | `vecina`, `borrador` |
| `jue_mochila` | jue | 23:00 | `noche_cerrada` | inquieto | nico | 1 | El celular de ella en la mochila. Decisión `celular_cami`. Cierre. | `mochila`, `tajamar`, `cerrar` |
| `vie_turno` | vie | 18:00 | `niebla` | inquieto | sergio | 1 | SMS de la sangre. Sergio no lo mira. El perro se volvió a escapar. | `sms`, `sergio`, `vecina` |
| `vie_fotos` | vie | 20:30 | `niebla` | tenso | sergio | 3 | Cubiertas tajeadas, el sobre con fotos, la foto pegada en el surtidor. | `cubiertas`, `sobre`, `surtidor` |
| `vie_sola` | vie | 22:20 | `niebla` | tenso | nico | 3 | Sergio se va; cerrar solo. Camila junto al surtidor. | `cerrar`, `camila` |
| `vie_mensajes` | vie | 23:20 | `noche_cerrada` | tenso | nico | 0 | Decisión `mensajes_cami`: abrir el hilo o borrarlo. Cierre. | `elegir`, `hilo`, `voz`, `cerrar` |
| `sab_apagon` | sab | 20:50 | `apagon` | tenso | nadie | 0 | Apagón en todo el pueblo. Sergio no está. Llega Julián. | `solo`, `llega` |
| `sab_estacion` | sab | 21:00 | `apagon` | tenso | nadie | 0 | Arena 1. | `arena` |
| `sab_deposito` | sab | 21:03 | `apagon` | tenso | nadie | 0 | Arena 2. | `arena` |
| `sab_sendero` | sab | 21:05 | `apagon` | tenso | nadie | 0 | La revelación al entrar. Arena 3. | `revelacion`, `arena` |
| `sab_tajamar` | sab | 21:08 | `apagon` | tenso | nadie | 0 | Arena 4. La captura. | `arena`, `captura` |
| `sab_final` | sab | 21:10 | `apagon` | tenso | nadie | 0 | La elección y el epílogo. | `eleccion`, `entrega`, `huida` |

Son 23 tramos, los mismos que barre hoy la medición: el presupuesto por etapa no cambia de escala. Duración objetivo: martes 14 a 18 min, miércoles 15 a 20, jueves 12 a 16, viernes 12 a 16, sábado 12 a 14. Entre 65 y 85 minutos directo.

Qué reemplaza cada columna:

| Columna | Reemplaza a | Quién la lee |
|---|---|---|
| hora, hasta | `desvio.HORAS`, el tope de `avanzar()` | `dias.gd`, `hud.gd`, `libreta.gd`, `charlas.gd` |
| luz | las 20 filas por fase de `desvio_luz.HORAS` (L8-29) y los casos por id de `fase()` (L250-266) | `desvio_luz.gd` |
| sonido | `campo_sonoro.INQUIETOS` / `TENSOS` (L195-196) | `campo_sonoro.gd` |
| caja | `desvio_actores.CAJA` (L35) | `desvio_actores.gd`, cada día |
| tope | `desvio_espontaneos.TOPE` / `ORDEN` (L30-33) | `sustos.gd` |
| pueblo dormido | `caserio.DORMIDOS` (L51) | `caserio.gd`, `rutinas.gd` |

Lo que hoy dependía de `NOCHE` se resuelve sin tabla: `dias.de_noche()` es `luz != "tarde" and luz != "atardecer"`; la señal del Nokio pasa a ser por lugar (§3.3); el facón deja de tener una lista de fases (`facon.CON_FACON`, L14-31): va en el cinto desde el miércoles.

### 1.3 El director (`juego/dias.gd`)

Mantiene el contrato público que ya consumen los demás sistemas, para que el corte no obligue a reescribir a los consumidores:

```gdscript
var activo: bool
var fase: String            # id de tramo (se conserva el nombre «fase»: lo leen 26 archivos)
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
```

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
func saltar(id: String, paso: String, banderas: Dictionary)   # reconstrucción para F1 y para las pruebas
func limpiar()
```

Reglas que valen para los cinco:

- **Ningún tramo espera para siempre.** Cada paso declara un tope en una tabla del día (`TOPES := {"huellas": [90.0, 240.0]}`: a los 90 s la pista se precisa, a los 240 el mundo resuelve). El molde es `desvio_siesta.gd` (`PISTA` 360 s, `SOLO` 600 s, `CEDE` 120 s, L27-30).
- **Toda decisión tiene valor por omisión o no deja cerrar el día** (§3.2).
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
| `sustos` | `{id: [día, minutos, cómo lo percibió]}` | `sustos.gd` | Uno por partida. |
| `corriente` | `String` | `corriente.gd` | `red`, `corte`, `generador`, `apagon`. |
| `generador` | `String` | `generador.gd` | `apagado`, `andando`, `ahogado`, `roto`. |
| `linterna` | `{tiene, prendida, pilas}` | `linterna.gd` | |
| `fondo_tierra` | `String` | `fondo.gd` | `removida`, `escarbada`, `tapada`. |
| `celular_cami_donde` | `String` | `cosas_nico.gd` | `mochila`, `encima`, `tajamar`. |
| `auto_nico` | `String` | `cosas_nico.gd` | `sano`, `tajeado`. |
| `charlas`, `charlas_propias` | como hoy | `charlas.gd` | Con minutos absolutos. |
| `sab_arena`, `sab_vistas`, `sab_agarres`, `sab_revelada` | `int`, `int`, `int`, `bool` | `persecucion.gd` | Punto de control y variantes de línea. |
| `mar_*`, `mie_*`, `jue_*`, `vie_*`, `sab_*` | libre | cada día | Banderas propias. |

Entre un día y otro `cerrar_dia()` reinicia lo que hoy sólo reinician los saltos (prueba_trabas.gd L95-99): `j.tareas.reiniciar()` (tareas.gd L604), los objetos sueltos a su lugar, el mate, las puertas, la bici y la batería del Nokio.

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

El aviso de contenido tampoco puede quedar en lo viejo: `calibrar()` sólo aparece si `ajustes.valores.calibrado` es falso (pantallas.gd L250). Se suma `ajustes.valores.aviso_version` y se vuelve a mostrar a quien tenga una versión menor que 4. El texto (`portada.aviso`) lo reescribe el guion sin revelar el giro.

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
	"enfrenta": {"madre": "medias", "sergio": "algo", "tapar": "no", "noticia": "escucho", "celular_cami": "guardo", "mensajes_cami": "abrio"},
	"evade": {"madre": "ignoro", "sergio": "chiste", "tapar": "volvio", "noticia": "cambio", "celular_cami": "tiro", "mensajes_cami": "borro"},
	"mixto": {...},
}

static func indice(d) -> int
static func iniciar(d, i: int, perfil := "mixto")   # reconstruye datos: lo vivido antes del salto
static func mover(d, i: int)
static func dias() -> Array                         # [[rótulo del día, primera fila, última fila]]
```

`iniciar()` aplica las decisiones del perfil **sólo de los días anteriores al salto** y llama a `dia.saltar()` de cada día previo para que deje el mundo como quedaría (la tierra, el auto, el celular de ella, la bandeja). El panel (`dev.gd`) pasa a tener:

- **Escenas**: plegado por día, con el perfil elegido arriba.
- **Trama** (nueva, reemplaza los botones «flecha» y «patrulla», dev.gd L79 y L224-226): día, tramo, paso, las seis decisiones editables, el saldo y las opciones del final que quedarían; «forzar susto» por id (reales y de culpa); «cortar la luz», «apagón», «arrancar el generador»; «arena siguiente», «alerta a 1» y «captura».
- **Mundo, Registro, Mate, Tareas**: como hoy.

`medicion/medir_rendimiento.gd` (L444, L529) y `medir_tirones.gd` pasan a barrer `dias_dev.ESCENAS`. Como son más de 23, la medición barre **una fila por tramo** (la primera) para `ETAPA_MAX` y todas las del sábado.

### 1.8 Pruebas por día y la del jugador despistado

Todas son `juego/pruebas/prueba_*.gd`: `herramientas/verificar_demo.py` las toma solas.

| Prueba | Qué comprueba |
|---|---|
| `prueba_tramos` | Coherencia de la tabla: horas que no retroceden dentro de un día, ningún día cruza las 00:00, cada tramo tiene aspecto de luz conocido por `desvio_luz`, estado sonoro válido, al menos una fila en `dias_dev.ESCENAS` y una sección en `textos.md`. **Recorre los 23 tramos preguntándole a cada sistema** (luz, campo sonoro, caserío, rutinas, actores, celular, libreta, hud) y falla si alguno no reconoce el id. Es la red contra las fallas silenciosas. |
| `prueba_martes` … `prueba_sabado` | Recorrido feliz del día de punta a punta y **las dos ramas de cada decisión del día** hasta el cierre; lo que el día deja en `datos`; que el cierre guarde. |
| `prueba_despistado` | Reemplaza a `prueba_trabas`. Para cada tramo de `Tramos.TRAMOS`, tres jugadores: el que no hace nada, el que se va lo más lejos que puede y el que toca todo lo que tiene cerca. Falla si un objetivo queda vacío, si pasan más de **100 s sin pista** (`SIN_PISTA`) o si el tramo no termina solo antes de su tope. Conserva el arnés (`tiempo`, `mirar_aviso`, `despistado`). |
| `prueba_dias_guardado` | Guardar y retomar en cada cambio de día y a mitad de un tramo de cada día; un `…cfg.desvio` con `version: 2` y fase `turno` no habilita «Continuar» y sigue en el disco después de guardar; retomar dentro del sábado vuelve a la entrada de la arena. Conserva el guardado centinela de `prueba_desvio_dev.gd` (L14-18). |
| `prueba_dias_dev` | Cada fila de `ESCENAS` con cada perfil: sin errores, objetivo no vacío, Nico sobre piso. |
| `prueba_conciencia` | Las 144 combinaciones de decisiones (§3.2): siempre queda al menos una opción del final; los umbrales dan lo que dice la tabla; una decisión cuenta una sola vez. |

Las pruebas de cada sistema nuevo están en §3 y en la tabla de paquetes (§5).

## 2. Qué se borra, qué se vacía y qué se conserva

### 2.1 Código

**Se borra** (archivo entero, con sus pruebas, en el corte):

| Archivo | Líneas | Antes de borrar se rescata |
|---|---:|---|
| `desvio.gd` | 2.582 | El esqueleto de §1.3 pasa a `dias.gd`. La captura de un cuadro de cámara a PNG (`_grabar_playon` L1258, `_guardar_cuadro` L1269) pasa a `acecho.gd` si se hacen las fotos de la partida. |
| `desvio_ruta.gd` | 608 | Nada. |
| `desvio_casilla.gd` | 350 | Nada. |
| `desvio_auxilio.gd` | 218 | Nada. |
| `desvio_alba.gd` | 202 | La puesta del patrullero (`movil`, L7) pasa a `finales.gd`. |
| `desvio_retiro.gd`, `desvio_micro.gd` | 133, 132 | Nada (los usa `plano_final.gd`: se rehace junto). |
| `desvio_terror26.gd`, `desvio_contragolpe.gd` | 182, 67 | El haz ajeno bajo la chapa (contragolpe L54-63) es referencia para `linterna.gd`. |
| `desvio_asedio.gd` | 446 | **Molde de la persecución**: `_percibir` (L231-256), `_golpe` (L212), `_encarar` (L260-283), `_continuar` (L284), `volver` (L420). Se copia a `persecucion.gd` antes de borrar. |
| `desvio_siesta.gd` | 547 | **Molde del miércoles**: topes, ladridos que se callan, `indicacion`/`pendientes`/`epilogo`. Se copia a `dia_miercoles.gd`. |
| `desvio_vigilia.gd` | 367 | El auto que entra, para y se va en punto muerto (`PASOS`, `TOPE`) pasa a `acecho.gd`. |
| `desvio_inquietud.gd` | 590 | El fijo que suena y nadie habla (`eco_disponible`/`atender_eco`, L316-342), `_banquina` (L232) y `_marcar`/`_hecho` (L210-219) pasan a `acecho.gd` y `sustos.gd`. |
| `desvio_espontaneos.gd` | 524 | Se convierte en `sustos.gd` (el planificador: `plan`, `_hay_lugar`, `_elegir`, `_mira_hacia` L275, `_percibir` L457-490, `notas`). |
| `pasado.gd` | 434 | El motor de llamadas (`LLAMADAS` L6-12, `avanzar` L63, `llamar` L98, `_empezar`/`_sonar`/`_perder` L107-135, `atender` L139, `perdidas` L345, `_callar` L186) pasa a `llamadas.gd`. |
| `casa_nico.gd` | 221 | Nada (la madre almorzando). |
| `verdulero.gd` | 196 | Nada de la feria. Si el verdulero queda como vecino, lo decide el guion. |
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
| `inquietud.gd` (1.233) | El planificador (`ETAPAS` L36, el corte de L304) y los comentarios de Nico que explican (`decir` L1137). | Los eventos como funciones que llama `sustos.gd`: la F-100, la sombra del vidrio, la puerta y la luz del baño, la canilla, el ripio. |
| `hogar.gd` (394) | Las notas y los objetos de la trama (bolso, carta documento, tele con la cancha). | La casa como decorado cerrado (S1). |
| `laguna.gd` (1.157) | `TEXTOS` (L51-80) y el hallazgo de la llave (`RAROS` L37). | La laguna y la pesca como lugar opcional de día, o cerrada con la tranquera: lo decide el guion. El sombreador del agua y la neblina (`_niebla_mat` L268) los reusa `tajamar.gd`. |
| `afueras.gd` | `CLIMAX` y `climax()` (L65, L2337, L2352-2375); `TEXTOS`/`HALLAZGOS` de la trama (L17-63). | Todo lo demás. `climax()` pasa a `cerco()` (§3.9). |
| `turno.gd` | Las ramas por fase y por cinta (L710-732, L930-935), `mundo.tablero.sergio_habia_marcado` (L1084). | El montaje. |
| `dev.gd`, `escenas_dev.gd` | Lo de `DesvioDev` (dev.gd L79, L224-226, L297). | El panel. |

Tablas por nombre de fase en archivos que por lo demás no se tocan; pasan a leer `Tramos` o `j.desvio`: `campo_sonoro.gd` (L195-196, L259-261), `caserio.gd` (L51), `rutinas.gd` (L12-25, L573), `casa_nico.gd`, `paisaje.gd` (L40-62), `calle.gd` (L285-331), `perro.gd` (L2364-2383), `mostrador.gd` (L580-584), `hud.gd` (L207-210), `direccion.gd` (`TRAMOS` L10-16).

**Se conserva sin cambios de fondo**: `taller.gd`, `edificio.gd`, `interior.gd`, `playa.gd`, `mostrador.gd`, `tareas.gd`, `objetos.gd`, `mate.gd`, `descanso.gd`, `personas.gd`, `conversacion.gd`, `titulo.gd`, `pantallas.gd`, `hud.gd`, `ajustes.gd`, `nico.gd`, `audio.gd`, `campo_sonoro.gd`, `clima.gd`, `luces.gd`, `utileria.gd`, `cercania.gd`, `caserio.gd`, `calle.gd`, `rutinas.gd`, `vecinos.gd`, `animales.gd`, `perro.gd`, `manos.gd`, `radio.gd`, `gomeria.gd`, `bicicleta.gd`, `paseo.gd`, `bolsillos.gd`, `registro.gd`, `copy.gd`, `menu_estilo.gd`, `direccion.gd`, `desvio_auto.gd`, `desvio_parabrisas.gd`, `desvio_cobro.gd`, `desvio_foto.gd`. Varios reciben agregados de los paquetes de §5, con dueño.

### 2.2 `juego/copy/textos.md`

Hoy: 7.509 líneas y 2.221 claves. Las secciones Mañana a Finales (L28-3243) son el guion de El Desvío: 931 claves, de las que unas 190 son de mecánica (tareas, carga y cobro, ventanilla, monitor) y siguen sirviendo.

En el corte:

1. Se **mueven** fuera de la trama las claves de mecánica (las secciones «Preparar el shop» L1008, «Carga y cobro» L1711, «El pasajero pide cambio en la ventanilla» L1354 y lo que quede vivo de «Monitor de la caja» L1968) a `## Estación`, **sin cambiarles la clave**.
2. Se **borran** las demás claves de Mañana a Finales (unas 740), `prologo.relato_nico` incluido, las 35 `movi.*` de mensajes y llamadas, las 67 `pasado.*`, las 68 `casa.*`, y fuera de la trama lo atado a ella: «Apuntes personales» (L6377-6473), «Conversaciones» (L6474), «Apuntes · el pasado de Nico» (L6575), lo que corresponda de «Anotaciones de turno» (L6619), «Nombres de personajes» (L6780), «Lo que el pueblo sabe» (L4070) y «Corrillos» (L3983).
3. Se **reescribe** la cabecera (L7-23): hoy describe a Nico «separado de Rocío, con deudas» y la regla de ambigüedad con Beto. La nueva lleva las dos capas de sustos y la regla de evasión visible.
4. Se **crean vacías** las secciones nuevas, una por dueño, para que los paquetes en paralelo no escriban en el mismo lugar:

```
## Martes        ## Miércoles      ## Jueves        ## Viernes       ## Sábado
## Finales       ## Cierres de día ## Celular · bandeja y hilo        ## Sustos · lo real
## Sustos · la culpa               ## Corriente y generador           ## Linterna
## Tele          ## El fondo y el tajamar           ## La persecución
```

Prefijos de clave: `martes.*`, `miercoles.*`, `jueves.*`, `viernes.*`, `sabado.*`, `final.*`, `cierre.*`, `sms.*`, `hilo.*`, `buzon.*`, `acecho.*`, `culpa.*`, `corriente.*`, `generador.*`, `linterna.*`, `tele.*`, `fondo.*`, `tajamar.*`, `persecucion.*`, `dia.*`.

Cambios en los validadores, en el mismo corte:

- `herramientas/copy.py` sólo sale con error por claves faltantes, variables, repetidas o plata (L187); las «sin uso» son un listado. **Pasa a salir con error si hay claves sin uso**, con una lista blanca explícita. Si no, 740 claves huérfanas viajan en el export (`include_filter` lleva `textos.md` entero).
- La bandeja y el hilo guardan sus claves como datos, no como `Copy.t("…")` literal, y la regex `USO` (L33) no las ve. Se suma una segunda regla: cualquier literal `"(sms|hilo|buzon|cierre)\.[a-z0-9_.]+"` en un `.gd` cuenta como uso. Lo mismo en `prueba_copy.gd`.
- `prueba_estilo.gd`: sumar a `PAPELES` (L9-20) los prefijos `sms.`, `hilo.`, `buzon.`, `cierre.` y `tele.` (un SMS de 160 caracteres o un cierre de día chocan contra el tope de 150 con tres oraciones, L100-103); cambiar `VEDADO` (L22-25) por la lista de nombres que la biblia nueva retira; sacar la regla sobre `"pasado.rocio"` (L98); bajar el piso de `textos.size() > 1500` (L86) a lo que quede después del corte y volver a subirlo al cerrar.
- `juego/copy/INDICE.md` guarda números de línea y se regenera. **Ningún paquete lo resuelve a mano**: en un conflicto se regenera con `python3 herramientas/copy.py`.

### 2.3 Pruebas existentes

Son 77 `prueba_*.gd` más la general. Clasificadas por nombre y por cuánto nombran la trama (conteo de `desvio`, ids de fase y nombres propios por archivo); el corte confirma cada una al abrirla.

**Se borran con la trama (26):** `prueba_desvio`, `prueba_desvio_agendas`, `_alba`, `_alcance`, `_asedio`, `_auxilio`, `_barrio`, `_casa`, `_casilla`, `_conocimiento`, `_continuidad`, `_dev`, `_firma`, `_indicios`, `_inquietud`, `_lectura`, `_retiro`, `_ruta`, `_tension`, `_terror26`, `prueba_pasado`, `prueba_siesta`, `prueba_espontaneos`, `prueba_feria`, `prueba_memoria_barrio`, `prueba_trabas`. Seis de ellas dejan su arnés a la que las reemplaza: `_asedio` → `prueba_persecucion` (simulación a paso fijo de 1/30 y `_pisable` en cada paso), `prueba_siesta` → `prueba_miercoles`, `prueba_trabas` → `prueba_despistado`, `_continuidad` → `prueba_dias_guardado`, `_dev` → `prueba_dias_dev` y `prueba_espontaneos` → `prueba_sustos`.

**Se adaptan (siguen probando un sistema que queda, pero nombran fases o personajes viejos) (27):** `prueba_desvio_actores` (38 ids de fase), `prueba_desvio_luz` (pasa a aspectos), `prueba_desvio_mapa`, `_parabrisas`, `_cobro`, `_sobresaltos`, `_vida`, `_pueblo` y `_entrada` (su archivo se vacía pero queda, §2.1), `prueba_personas` (34 ids de fase y 109 nombres de la trama: la más cara), `prueba_caserio` (16), `prueba_rutinas`, `prueba_convivencia`, `prueba_celular`, `prueba_nokio`, `prueba_libreta`, `prueba_manos` (la defensa con el facón), `prueba_estilo`, `prueba_menu`, `prueba_ajustes`, `prueba_ventanilla`, `prueba_interior`, `prueba_tareas`, `prueba_paisaje_sonoro`, `prueba_perro_entorno`, `prueba_laguna`, `prueba_caras`.

**Quedan como están (24):** `prueba_afueras`, `prueba_ambiente`, `prueba_animales`, `prueba_cercania`, `prueba_clima`, `prueba_coplanares`, `prueba_copy`, `prueba_descanso`, `prueba_dev`, `prueba_gomeria`, `prueba_hud`, `prueba_interacciones`, `prueba_luces`, `prueba_marca`, `prueba_mate`, `prueba_objetos`, `prueba_paisaje`, `prueba_paseo`, `prueba_perro`, `prueba_pisadas`, `prueba_radio`, `prueba_registro`, `prueba_sonido`, `prueba_vecinos`.

Regla del corte: **primero se separan las pruebas de sistemas del mundo de las de trama** (que cada una de las 51 que quedan pase sin `desvio.gd`), y recién después se borra. Si no, al borrar el director se pierde también la red que hoy protege mostrador, tareas, perro, laguna, clima y luces.

### 2.4 Documentos

`docs/diseno/NICO.md` manda lo contrario de la historia nueva («Nunca tuvo causa penal. Nunca le pegó a nadie», «Nadie muere ni queda herido de gravedad», «Lo que hay que evitar: … voces en la cabeza», «Que Nico sea culpable», «Que el pasado se resuelva») y su línea 3 ordena corregir el texto y no el documento. **Se reemplaza antes de que nadie programe**: quien lo lea va a suavizar la historia. `GUION-3.0.md` queda como histórico con una línea arriba que lo diga. `CLAUDE.md` del repo: el mapa del código y el principio «sin nada sobrenatural» se reescriben con la regla de Camila (§3.7). `docs/Pruebas.md` y `docs/README.md` se rehacen al cierre.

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

1. Vencen las decisiones del día que tengan omisión (`conciencia.vencer(dia)`).
2. `j.direccion.fundir(1.0, 1.6)` y `sonar(-60, 1.6)` (direccion.gd L93, L107).
3. El pensamiento de cierre: `ui.relato()` con las claves de `dia.cierre()` (una por variante de lo decidido, `cierre.martes_mintio`). La placa de `relato()` está clavada a `menu.episodio` y `prologo.lugar` (pantallas.gd L623-627): se le agregan dos parámetros.
4. Reinicio: `j.tareas.reiniciar()`, objetos sueltos a su lugar, mate, puertas, bici, `corriente.volver()`, batería del Nokio a 1,0 (el sábado arranca en 0,35: la luz se cortó a la tarde).
5. `dia += 1`, `guardar()`, Nico al punto de entrada del día.
6. `ir(Tramos.primero(dia))`, `ui.corte(nombre_dia() + "  ·  " + fecha(), frase)` (pantallas.gd L701) y `j.direccion.despertar()` (L137).

No hay acción de dormir: el día se cierra al cerrar la estación (S1). El costo de la entrada a un día cuenta como entrada de etapa (§4).

Prueba: `prueba_dias_guardado` y cada `prueba_<día>`.

### 3.2 Puntos invisibles (`juego/conciencia.gd`)

Miden enfrentar contra evadir, no «ser bueno». Son una función de `datos.decisiones`.

```gdscript
extends RefCounted
## [id, día, valores {respuesta: puntos}, valor por omisión ("" = el día no cierra sin elegir)]
const DECISIONES := [
	["madre", 0, {"medias": 1, "mentira": 0, "ignoro": -1}, "ignoro"],
	["sergio", 1, {"algo": 1, "callo": 0, "chiste": -1}, "callo"],
	["tapar", 1, {"no": 1, "volvio": -1}, ""],
	["noticia", 2, {"escucho": 1, "cambio": -1}, "cambio"],
	["celular_cami", 2, {"guardo": 1, "tiro": -1}, ""],
	["mensajes_cami", 3, {"abrio": 1, "borro": -1}, ""],
]
const SOLO_ENTREGA := 2      # con este saldo o más, HUIR queda tachada
const SOLO_HUIDA := -2       # con este saldo o menos, ENTREGARSE queda tachada

func montar(director)
func decidir(id: String, valor: String)      # una sola vez por id; la segunda no cambia nada
func decision(id: String) -> String
func vencer(dia: int)                        # aplica la omisión a lo que quedó sin decidir
func saldo() -> int                          # de -6 a 6
func habilita(opcion: String) -> bool        # "entrega" | "huida"
func opciones_final() -> Array               # [[id, clave, habilitada]]: nunca queda todo tachado
```

- Por construcción siempre queda al menos una opción (los dos umbrales no se pueden cumplir a la vez). Los valores de la tabla y los umbrales son la propuesta: los afina el guion sin tocar el código.
- `tapar`, `celular_cami` y `mensajes_cami` no tienen omisión: el paso de cierre de ese día presenta la elección y no avanza sin ella. `tapar` es el caso que lo obliga: no volver es enfrentar, así que «no hacer nada» no puede valer como evadir.
- `noticia`: la tele interrumpe con el boletín mientras Nico está en la caja. Vale `escucho` si se queda al alcance hasta el final; `cambio` si cambia de canal, la apaga o sale del shop.
- **Nunca al HUD ni a la libreta.** A `h.medir()` van con ids neutros (`d:1:a`), no con el nombre de la decisión: `ritmo.csv` es un archivo que la pantalla final invita a mandar. La pestaña Trama del panel F1 sí los muestra (el EXE de jugador no trae el panel).

Prueba: `prueba_conciencia` (las 144 combinaciones: 3 × 3 × 2 × 2 × 2 × 2).

### 3.3 El Nokio: bandeja, hilo de Cami y llamadas

Tres archivos, para separar datos de dibujo antes de sumar modos (`celular.gd` es un solo `Control` de 648 líneas con un `match` de modos):

**`juego/bandeja_datos.gd`**: la tabla, una fila por mensaje, con id estable.

```gdscript
## [id, día, minutos (-1 = ya estaba), remitente, clave del texto, respuestas [[clave, valor]], hilo]
const SMS := [
	["cami_01", -1, -1, "cami", "hilo.cami_01", [], "cami"],
	["mar_madre_1", 0, 1295, "mama", "sms.mar_madre_1", [["sms.mar_resp_medias", "medias"], ["sms.mar_resp_mentira", "mentira"]], ""],
	["mie_madre_julian", 1, 1085, "mama", "sms.mie_madre_julian", [], ""],
	["jue_madre_policia", 2, 1115, "mama", "sms.jue_madre_policia", [], ""],
	["vie_madre_sangre", 3, 1085, "mama", "sms.vie_madre_sangre", [], ""],
	["sab_madre_ultimo", 4, -1, "mama", "sms.sab_madre_ultimo", [], ""],
]
## Los enviados por Nico dentro del hilo llevan remitente "yo".
```

**`juego/bandeja.gd`**: el modelo.

```gdscript
func montar(director)
func visibles() -> Array                    # filas ya llegadas y no borradas, la más nueva arriba; el hilo agrupado en una fila
func estado(id: String) -> String           # "nuevo" | "leido" | "borrado"
func marcar(id: String, estado: String)
func responder(id: String, opcion: int)     # guarda sms_envio y avisa al día (d.responder("sms:" + id, opcion))
func sin_leer() -> int
func llegar(id: String)                     # el día o el reloj lo hacen entrar; suena si hay señal y está prendido
func pendientes_de_entrar() -> Array        # lo que llegó con el teléfono apagado o sin señal
func hilo(nombre: String) -> Array          # [[remitente, fecha, hora, texto]] en orden
func hilo_estado(nombre: String) -> String  # "cerrado" | "abierto" | "borrado"
func abrir_hilo(nombre: String)
func borrar_hilo(nombre: String)
func borrador() -> Array                    # el mensaje a medio escribir (capa de culpa), [] si no hay
```

**`juego/llamadas.gd`**: el motor de `pasado.gd` con otra tabla (`[id, tramo, segundos, quién, línea ("nokio" | "fijo")]`). Sirve para las perdidas de la madre y para la llamada muda del martes por el fijo (`j.sonido.llamada(h.FIJO)` y `descolgar()`, audio.gd L1722-1730).

Cambios en `celular.gd`:

| Qué | Cómo |
|---|---|
| Apagado al empezar | `datos.nokio_prendido`. Pantalla negra con «mantener para prender»; al prender entran de golpe las perdidas y los SMS acumulados, un `timbre()` cada 1,2 s. `hud.refrescar_atajo()` (hud.gd L510) no enseña la tecla hasta que Sergio o el guion lo traigan. |
| No lee solo | `abrir()` deja de saltar al último mensaje y de marcarlo (L186-189, L258). Abre siempre en el menú. |
| La fila de Cami | En la bandeja, una fila agrupada «Cami (n)». De martes a jueves, aceptar sobre ella no entra: cierra con el pensamiento de Nico por `j.hud.aviso(Copy.t("celular.cami_ahora_no"))`. El viernes, en `vie_mensajes`, la misma fila abre el modo `opciones`. |
| Modo `opciones` | Abrir / Borrar todos / Atrás. |
| Modo `confirmar` | Calcado del modo `aviso` (L281, L587-588): «¿Borrar 23 mensajes?». |
| Modo `hilo` | Lectura por pantallas: parte el texto en páginas (la idea de `libreta._renglones` L334), ↑ ↓ pasan de pantalla, encabezado «Cami 02/11 23:14» / «Yo 02/11 23:15», marca de fin. Cada SMS de hasta 160 caracteres. No se sale del hilo hasta el final (Atrás vuelve una pantalla). |
| Modo `buzon` | El mensaje de voz, última entrada del hilo: baja el ambiente (`llamadas._callar(true)`), beep, el texto letra por letra en el LCD con las pausas de `Pantallas._pausa()` (L596) y un pip por letra con una voz propia; respiración. El LCD lo muestra siempre, no depende del ajuste de subtítulos. |
| Modo `borradores` | Entrada del menú. El jueves aparece un mensaje a Cami a medio escribir; al volver a mirar, la carpeta está vacía. |
| Señal por lugar | `senal()`: 2 en la estación y la ruta, 4 en el pueblo, 0 en el fondo (`Fondo.ZONAS`). Deja de depender de la hora (L109) y lo mismo en el motor de llamadas (pasado.gd L71, L101). |
| Batería | `bateria()` desde el arranque del día (`h.minutos - Tramos.minutos(Tramos.primero(dia))`), no desde las 10:37 (L123). |
| Llamar a Cami | Desde la agenda: «El celular al que llama se encuentra apagado o fuera del área de cobertura» (modo `aviso`). Pista justa. |
| Sin respuesta | Un mensaje sin respuestas deja vacía la tecla izquierda (L260-261): es el último SMS de la madre en ENTREGARSE, sin tocar nada. |

Decisión abierta: el hilo en el aparato usa letra fija de 15 a 17 px en 242 px útiles y no sigue el tamaño de letra de Ajustes. Propuesta: leerlo en el aparato (es el objeto del mundo) y que el ajuste «Letra muy grande» agrande el Nokio entero en ese modo.

«Escribiendo…» en 2006: el borrador sin enviar (arriba). Alternativa equivalente y más barata: un SMS «1/2» de Cami que llega cortado y cuya segunda parte no llega nunca.

Pruebas: `prueba_bandeja` (ids estables: insertar un mensaje no corre el estado de los demás; el que no abre nunca el celular; el que borra todo; el que no contesta: vence como `ignoro`; la fila de Cami no abre hasta el viernes; el hilo se lee entero; borrar pide confirmación), `prueba_nokio` y `prueba_celular` adaptadas.

### 3.4 Luz y clima por aspecto

`desvio_luz.gd` pasa de 20 filas por fase a **aspectos con nombre** que cada tramo elige en su columna:

| Aspecto | Base (fila vieja) | Qué cambia |
|---|---|---|
| `tarde`, `atardecer`, `noche`, `noche_cerrada`, `tormenta` | Las filas actuales que correspondan (`turno`, `relevo`, `matrimonio`, `comprobar`, la de la tormenta) | Nada: se renombran. |
| `corte` | `noche` | Sin corriente en la estación; el pueblo con luz. |
| `niebla` | `noche` | `fog_density` alta desde `_bruma()` (L311). Gratis: es del entorno. Cuidar el tope de `RANGO` 125 m (afueras.gd L106). |
| `apagon` | `noche_cerrada` | Sin alumbrado en ningún lado, cielo con algo de luna para que se lea la silueta del monte. |

```gdscript
func aspecto(nombre: String, segundos := 12.0)   # reemplaza a fase(id)
func apagon(valor: bool)                         # estado propio, separado de _luces(0.0)
```

`apagon()` existe porque hoy `_luces(0.0)` quiere decir «es de día»: activa `cast_shadow` en los lotes de casas (L381-386) y llama a `playa.corriente` (L380-389). En el apagón no se prende nada **y no proyecta nada**.

El alumbrado de calle está horneado en una textura fija (`afueras._alumbrado`, afueras.gd L236) que los sombreadores usan como emisión (L454-455) y como tinte del pasto (L2170), sin intensidad: con los faroles apagados quedarían manchas de luz en el suelo. Se le suma un uniforme `alumbrado` (0 a 1) y `afueras.alumbrado(factor)`. Compila en la carga.

`clima.gd` suma el estado `nieve` (partículas de CPU dentro de un sector, cantidad según la calidad, regla 8 de `docs/Rendimiento.md`) y nieve pintada en las sierras del sombreador `CIELO` (L31-76). **La nieve es recortable** (§6).

Prueba: `prueba_desvio_luz` adaptada (cada aspecto de la tabla existe; en `apagon` ninguna luz del grupo `red` tiene energía; ningún lote proyecta sombra).

### 3.5 Corriente, apagón y generador

**`juego/corriente.gd`** (nodo en `j.corriente`): el único dueño.

```gdscript
signal cambio(estado: String)
var estado := "red"                    # "red" | "corte" | "generador" | "apagon"
func cortar(alcance := "estacion", parpadeo := 0.0)   # "estacion" → corte; "pueblo" → apagon
func volver()
func generar(valor: bool)              # lo llama generador.gd: corte ↔ generador
func hay(lugar: String) -> bool        # "shop" "deposito" "bano" "playon" "totem" "gomeria" "pueblo"
func registrar(lugar: String, al_cambiar: Callable)   # quien tenga luces de red se anota y deja de decidir solo
```

| Estado | Shop | Depósito y baño | Playón y tótem | Heladeras, radio, tele, CRT | Pueblo |
|---|---|---|---|---|---|
| `red` | sí | sí | sí | sí | sí |
| `corte` | emergencia | no | no | no | sí |
| `generador` | tubos al 60 % | sí | no | sí | sí |
| `apagon` | no (ni emergencia: batería agotada) | no | no | no | no |

Se registran, cada uno con su callback: los tubos (`edificio.corte_shop`, L466), la marquesina y las columnas (`playa.corriente`, L194; columnas L514-518), las teclas (`utileria.luz`, L224), el neón (`luces._pintar_neon`, L710), la gomería (`gomeria._interruptor`, L429), las heladeras (`audio._cortar_heladera`, L1542), la radio (`radio.cortar`, L206), el CRT, la tele, los faroles y las ventanas del pueblo (`caserio._vivir`, L643-651), la baliza (`caserio.baliza_apagada`) y el alumbrado (`desvio_luz.apagon`, `afueras.alumbrado`). Toda luz de red entra al grupo `red`.

Regla: fuera de su callback, nadie cambia `visible` ni `light_energy` de una luz de red. `tareas._parpadeo` (L1501) guarda y restaura energías: pregunta `j.corriente.hay()` antes de restaurar. `edificio.corte_shop()` hoy pone la energía en cero (L470-473) y `playa.corriente()` oculta: **todas pasan a ocultar** (una luz en cero puede seguir costando; ver §4).

`episodio.corte_shop()` multiplica toda la vista 3D por un color oscuro si Nico está adentro durante el corte (L362-366). Con linterna también apaga el haz: se saca ese multiplicador y se deja que la oscuridad la den las luces.

**`juego/generador.gd`**: una casilla de chapa detrás del depósito, sobre el ripio del fondo, a la vista de la boca del sendero (el jueves lleva al jugador hasta ahí).

```gdscript
var estado := "apagado"       # "apagado" | "cebado" | "andando" | "ahogado" | "roto"
func montar(juego)
func accion(id: String) -> bool     # generador_canilla, generador_cebador, generador_piola
func romper()                       # el sábado: sin bujía. Rastro real: lo hizo Julián
```

Arranque: abrir la nafta, cebar, tres tirones de la piola (el tercero arranca; sin nafta abierta, se ahoga y hay que esperar 8 s). Tres `g.action` en la capa 2. Sonidos nuevos en `herramientas/sonidos.mjs`: `generador_tiron`, `generador_marcha`, `generador_ahogo`, `termica`.

Pruebas: `prueba_corriente` (en `apagon`, 120 s con `tareas._parpadeo`, los eventos de `inquietud`, las teclas y un cambio de aspecto: cero luces del grupo `red` visibles; al volver, cada lugar queda como estaba) y `prueba_generador` (orden bueno, orden malo, el que no hace nada: a los 100 s Sergio dice qué falta y a los 240 lo arranca él).

### 3.6 Linterna (`juego/linterna.gd`)

Hoy sólo existe la del Nokio: un `SpotLight3D` sin sombra de 8 m colgado de la cámara (celular.gd L57-69). Sigue existiendo.

```gdscript
func montar(juego)
func dar()                              # Nico la recibe (jueves, el cajón de la caja)
func prender(valor: bool)
func prendida() -> bool
func pilas() -> float                   # 0 a 1
func fallar(segundos: float)            # titila y se apaga: susto y recurso del clímax
func perder()                           # se la sacan en el primer agarre del sábado
func luz_propia() -> bool               # cualquier luz encendida por Nico: linterna, Nokio abierto o su linterna chica
func haz() -> Array                     # [origen, dirección, alcance, medio ángulo]
static func colgar(mano: Node3D, alcance := 11.0, grados := 16.0) -> SpotLight3D   # la de Julián
static func alumbra(luz: SpotLight3D, punto: Vector3, mascara := 1 | 64) -> bool   # dentro del cono y sin nada sólido en el medio
```

- La de Nico: objeto de `objetos.nuevo` con meta `pose`, luz de 14 m y 20°, sin sombra.
- La de Julián: `SpotLight3D` en `actor.munecas[1]` (como `_objeto` en desvio_asedio.gd L58-66), con **un cono visible** (malla aditiva sin luz, sin sombra) para que el jugador lea hacia dónde alumbra. Regla de juego que el jugador aprende: si el haz te toca y no hay nada sólido en el medio, te está viendo.
- Los dos focos existen ocultos desde la carga (§4).

Prueba: `prueba_linterna` (dar, prender, gastar, fallar, perder; `alumbra()` contra una pared, una góndola y una tapa de vista; `luz_propia()` con el Nokio abierto).

### 3.7 Apariciones de culpa (`juego/culpa.gd`)

Camila es alucinación de culpa: nada sobrenatural. La regla se cumple por construcción y se comprueba.

```gdscript
const CAPA := 9                         # capa de render propia (hoy se usan la 1, la 11, de la 13 en adelante para las caras, la 18, la 19 y la 20)
## [id, tramos donde puede pasar, intensidad 1-3, tipo]
const EVENTOS := {
	"clienta_bano": [["mie_turno"], 3, "guion"],
	"entre_arboles": [["mie_perro"], 3, "guion"],
	"borrador": [["jue_vecina"], 2, "guion"],
	"surtidor_empapada": [["vie_sola"], 3, "guion"],
	"reflejo_vidrio": [["mie_vuelta", "jue_turno", "vie_turno"], 1, "suelto"],
	"silueta_fondo": [["jue_mochila", "vie_fotos"], 2, "suelto"],
}
func montar(juego)
func puede(punto: Vector3) -> bool      # nadie más mira (abajo)
func aparecer(id: String, punto: Vector3, mirando: Vector3, variante := "seca") -> bool
func desaparecer(id := "")
func activa() -> String
func pisadas(camino: Array)             # mojadas, en la capa de culpa
func avanzar(dt: float)
```

Las cinco reglas, cada una con su comprobación en `prueba_culpa`:

1. **Sólo si nadie más mira.** `puede(punto)` es falso si hay un actor de `gente` visible a menos de 30 m con línea de vista al punto (`gente.ve()`, personas.gd L1256), si hay un diálogo o una visita en curso, o si Sergio está en el shop y el punto se ve desde la caja. *Prueba: con un testigo puesto, `aparecer()` devuelve `false` para todos los eventos.*
2. **Sólo la ve Nico.** Todas las mallas van en la capa de render `CAPA`; la cámara de Nico la incluye en su `cull_mask` y la cámara del playón, el espejo (`luces.cam_espejo`, L456) y el `SubViewport` del monitor (interior.gd L979) no. Camila junto al surtidor no sale en la cinta. *Prueba: ninguna cámara que no sea la de Nico tiene el bit; ninguna malla de `culpa` tiene la capa 1.*
3. **Nunca toca el mundo.** Sin cuerpo de colisión, sin `g.action`, sin abrir puertas ni mover objetos. `culpa.gd` no tiene referencias a `j.objetos`, `j.edificio.puertas`, `j.tareas`, `j.utileria`, `j.perro` ni `j.animales`. La clienta entra al baño por la puerta ya entornada; la llave del baño sigue en su gancho. *Prueba: foto del estado de puertas, objetos, tareas y teclas antes y después de cada evento: idénticas. Y un `grep` del archivo.*
4. **No deja rastro que otro confirme.** Las pisadas mojadas que entran y no salen son el caso límite: van en la capa de culpa (no por `g.ensuciar`, que crea suciedad trapeable, taller.gd L372), no entran en `tareas`, y se van cuando Nico deja de mirarlas más de 2 s o cuando entra otro actor. Ningún personaje las nombra. *Prueba: después del evento, `tareas.estado()` no cambió y no queda ningún nodo de culpa visible con un actor a menos de 12 m.*
5. **El perro no reacciona.** A Julián le gruñe (`perro.notar`); a Camila, nunca. En el claro el perro sigue escarbando mientras ella está entre los árboles y recién levanta la cabeza con los pasos de atrás. *Prueba: durante un evento de culpa el estado del perro no cambia.*

Cómo desaparece: nunca con un fundido a la vista. Se va cuando Nico deja de tenerla en cuadro (`inquietud._a_la_vista()`, L608), cuando se acerca a menos de 6 m, o cuando la regla 1 deja de cumplirse. Base: `inquietud._armar_sombra()` / `_seguir_sombra()` (L236, L1026).

Actor: el rig de `mariana` (personas.gd L332) con cara nueva; variante `empapada` (material más oscuro y brillante, el pelo pegado) con las marcas en el cuello pintadas en una `Personas.Pieza`. Se ve de cerca: el tono es crudo por decisión.

### 3.8 Acecho real (`juego/acecho.gd`) y el planificador (`juego/sustos.gd`)

Julián es real: todo lo suyo deja un rastro que otro puede confirmar.

```gdscript
## [id, tramos, intensidad, rastro]
const EVENTOS := {
	"fijo_corta": [["mar_fijo"], 2, "llamada"],            # queda en el historial del fijo
	"auto_lento": [["mie_turno", "jue_turno", "vie_turno"], 1, "cinta"],
	"auto_enfrente": [["mie_vuelta"], 3, "cinta"],
	"pasos_atras": [["mie_perro"], 3, "perro"],            # el perro gruñe hacia ahí
	"pregunto": [["jue_vecina"], 2, "tercero"],            # lo cuenta la vecina
	"cubiertas": [["vie_fotos"], 3, "objeto"],
	"sobre_fotos": [["vie_fotos"], 3, "objeto"],
	"foto_surtidor": [["vie_fotos"], 3, "objeto"],
	"generador_roto": [["sab_apagon"], 2, "objeto"],
}
func montar(juego)
func disparar(id: String) -> bool
func rastro(id: String) -> bool          # el rastro existe en el mundo en este momento
func auto() -> Node3D                    # el sedán «noche» sin patente (Autos.armar(g, "noche"), desvio_auto.gd L16)
```

| Evento | Con qué se arma |
|---|---|
| El fijo que corta | `atender_eco()` de `desvio_inquietud.gd` (L316-342) llevado a `llamadas.gd` con línea `fijo`. Nico dice «¿Hola?»; respiración; cortan. |
| El auto lento | La F-100 de `inquietud.gd` (`_armar_f100` L176, `_seguir_f100` L884) con el sedán. |
| El auto enfrente | `_banquina` (desvio_inquietud.gd L232): del otro lado de la ruta, en (-9, -26.78), con alguien adentro, y arranca cuando dejás de mirarlo. La cámara del playón lo graba. |
| Alguien preguntó | Un tema de la vecina con el formato de `temas` (rutinas.gd L60). |
| Cubiertas tajeadas | Variante del auto de Nico (`cosas_nico.gd`): las cuatro ruedas bajas, el tajo visible; acción de mirar. |
| Sobre con fotos | Sobre de laboratorio en la bandeja de la ventanilla (el de paseo.gd L26-36); adentro, copias que se miran con `desvio_foto.gd` (acercar con {tecla_inspeccionar}, dar vuelta con {tecla_girar}). Arte fijo en `juego/afiches/`. Versión completa: fotos sacadas de la partida con una cámara en la banquina (el mecanismo de `_guardar_cuadro`). |
| Foto en el surtidor | `interior._afiche()` (L897), que ya pega un afiche en la columna del surtidor 2 (L970). |

**`sustos.gd`** planifica las dos capas a partir de `desvio_espontaneos.gd`: cupo por tramo (la columna «tope»), separación `ENTRE`, nunca sobre un diálogo, nunca dos de capas distintas en el mismo minuto, uno por partida (`datos.sustos`), y la telemetría de percepción (`_percibir`, L457-490). Los de tipo `guion` los dispara el día; los `suelto` los elige el planificador.

```gdscript
func montar(juego, director)
func fase(id: String)
func avanzar(dt: float)
func forzar(id: String)                  # F1 y pruebas
func hecho(id: String) -> bool
func notas() -> Array                    # para la hoja Personal: sólo lo que pasó en esta partida
```

Pruebas: `prueba_acecho` (cada evento, después de dispararse, cumple `rastro(id)`; el perro reacciona a los que lo declaran) y `prueba_sustos` (cupo por tramo, separación, intensidad que no baja de un día al siguiente, nada sobre un diálogo, las dos capas nunca en el mismo minuto).

### 3.9 El fondo: sendero y lugar del entierro (`juego/fondo.gd`)

Hoy no existe. Detrás del playón hay pasto dibujado que no se camina: tope sur en playa.gd L157, alambrado en L605-608, fuera de `afueras.CAMINABLE` (L87) y sin piso.

El lugar: al sur y al oeste del playón queda un bolsón de unos 100 × 56 m (X -102 a 2, Z 10 a 66) cerrado por tres franjas de `caserio.MONTE` (L36-47): al oeste `Rect2(-116, -13, 14, 95)`, al sur `Rect2(-102, 66, 104, 14)` y al este `Rect2(2, 30, 13, 182)`. No hay que tocar el monte existente. Propuesta de trazado, a validar con ventana:

```gdscript
extends RefCounted
const BOCA := Vector3(6.0, 0, 10.1)            # tranquerita en el alambrado sur, detrás del depósito
const GENERADOR := Vector3(10.6, 0, 8.2)
const CASA_VECINA := Vector3(-22.0, 0, 14.0)   # S3: a la vista de la boca
const SENDERO := [Vector3(6, 0, 10.1), Vector3(2, 0, 18), Vector3(-8, 0, 26), Vector3(-18, 0, 34), Vector3(-30, 0, 44), Vector3(-42, 0, 52)]
const CLARO := Vector3(-27.0, 0, 29.0)         # el lugar: ocho metros al costado del sendero, detrás de una mata
const PAREDON := Vector3(-48.0, 0, 52.0)       # el tajamar empieza acá
const ZONAS := [Rect2(-4, 10.1, 14, 12), Rect2(-36, 18, 40, 22), Rect2(-70, 36, 40, 26)]
```

De la boca al paredón son unos 70 m: 19 s corriendo, 34 caminando, 74 agachado.

Qué hay que hacer en el mundo:

- Abrir el tope sur (playa.gd L157) y el alambrado (L605-608) en la boca; tranquerita con pasador (la tranca de la arena 2, §3.11).
- Sumar `Fondo.ZONAS` a `afueras.CAMINABLE` (el piso físico sale de ahí, `_topes` L2288-2307), corregir `BORDES` (L90-103) con textos de borde propios.
- La huella con `caserio._huella` (L298); monte cerrado propio a los costados, como franjas MultiMesh sin sombra ni cuerpos (regla 10), todo dentro de `j.cercania.sector("fondo", …, 60)`.
- **Tapas de vista**: los árboles no tienen cuerpos y `gente.ve()` tira rayos contra la capa 1: un tronco tapa en pantalla pero no para la detección. Cada mata o tronco grande que se use de cobertura lleva una caja de colisión en una **capa nueva, la 64 («tapas de vista»)**, que sólo consultan `Linterna.alumbra()` y la persecución. No frena a Nico ni a los objetos.
- Dos miradores (`fondo_boca`, `fondo_claro`).

El claro:

```gdscript
func montar(juego)
func tierra() -> String                  # "removida" | "escarbada" | "tapada"
func escarbar()                          # lo hace el perro el miércoles
func tapar()                             # acción con la pala (herramienta nueva con meta pose, como la escoba, objetos.gd L236)
func en_fondo(punto: Vector3) -> bool
```

Los tres estados de la tierra son tres mallas en el árbol desde la carga. Nunca se ve nada debajo: tierra.

`afueras.climax()` y `CLIMAX` (L65, L2337, L2352-2375), que hoy encierran a Nico en el playón, pasan a:

```gdscript
func cerco(zonas: Array)                 # con zonas, Nico no sale de esa unión de rectángulos; [] lo suelta
```

Es el embudo del sábado: la ruta y el pueblo quedan cerrados (el auto de Julián cruzado en la salida, el pueblo a oscuras) y cada arena abre la siguiente.

El perro: la grilla de `perro.gd` cubre sólo el playón (L574-617, `BORDE_Z` hasta 9,4) y afuera va en línea recta. Se le suma un modo por puntos, sin tocar la grilla:

```gdscript
func seguir_rastro(puntos: Array, velocidad := 2.2)    # olfatea de punto en punto, espera a Nico si se aleja más de 9 m
func escarbar(valor: bool)                             # pose y sonido nuevos; no obedece el llamado
func correr_junto(destino: Vector3)                    # al lado de Nico hasta las luces
```

Las huellas del perro son una forma nueva de `g.ensuciar` (la «pisada» actual es humana) con un material que sólo levanta con una luz propia encima.

Pruebas: `prueba_fondo` (todo `ZONAS` tiene piso; el sendero es pisable punto a punto; el claro guarda y retoma sus tres estados; tapar con y sin pala; el cerco no deja salir ni queda Nico afuera al activarlo; cada tapa de vista corta `alumbra()`), y `prueba_perro_entorno` adaptada (rastro, escarbar, correr junto sin atravesar el alambrado).

### 3.10 Tajamar (`juego/tajamar.gd`)

Dique chico al final del sendero: paredón de piedra de unos 14 m sobre el lado este, espejo de agua de 30 × 18 m con centro en (-58, 50), orilla de barro. Reusa el sombreador del agua y la neblina baja de `laguna.gd` (`AGUA_NOCHE` L44, `_niebla_mat` L268); sin pesca.

```gdscript
const CENTRO := Vector2(-58.0, 50.0)
const CAPTURA := Rect2(-52, 46, 8, 10)     # el pie del paredón: donde termina todo
func montar(juego)
func en_agua(punto: Vector3) -> bool
func tirar_celular() -> bool               # acción al borde, con el celular de ella en la mano
func celular_visible() -> bool             # quedó en el barro de la orilla, a la vista con una luz encima
func chapoteo(punto: Vector3)
```

- Jueves: con el celular de ella en la mano, al borde aparece la acción de tirarlo. No se tira «revoleando» (`laguna._paredes`, L331, no deja pasar nada al agua y acá vale igual): es una acción, para que la decisión no dependa de la física.
- El celular no se hunde del todo: queda en la orilla baja. Eso sostiene las dos variantes del final (lo encuentra Julián con la linterna, o Nico dice dónde está).
- El agua baja (30 cm) frena a Nico y hace ruido (`persecucion.ruido`): no es una salida.
- Sector propio (`tajamar`, margen 60) y un mirador.

Prueba: `prueba_tajamar` (tirar, guardar y retomar; el celular queda visible; el que se mete al agua vuelve; nada se cae del mundo).

### 3.11 Sigilo del clímax (`juego/persecucion.gd` y `juego/persecucion_arenas.gd`)

Unos diez minutos. Julián patrulla con linterna por caminos fijos; Nico se esconde. La captura es un lugar, no un fallo.

**Los datos (`persecucion_arenas.gd`)**, separados del comportamiento para que mundo y comportamiento no se pisen:

```gdscript
const ARENAS := [
	{
		"id": "estacion", "tramo": "sab_estacion",
		"zonas": [Rect2(...)],                         # el cerco de esta arena
		"rondas": [[Vector3(...), ...], [...]],        # caminos fijos; rota entre ellos
		"escondites": [[Rect2(...), "agachado"]],      # zona y postura que pide
		"interes": [Vector3(...)],                     # adónde puede ir a mirar un ruido
		"tranca": "frente_llave",                      # la acción lenta que abre la salida
		"salida": Rect2(...),
		"minimo": 110.0, "maximo": 170.0,
		"lineas": ["persecucion.estacion_1", ...],
	},
	{"id": "deposito", "tramo": "sab_deposito", "tranca": "tranquera_pasador", "minimo": 80.0, "maximo": 130.0, ...},
	{"id": "sendero", "tramo": "sab_sendero", "tranca": "", "minimo": 150.0, "maximo": 220.0, ...},
	{"id": "tajamar", "tramo": "sab_tajamar", "tranca": "", "minimo": 90.0, "maximo": 140.0, ...},
]
```

Suma de mínimos: 7 min 10 s; de máximos: 11 min. Con la revelación y la captura, el objetivo de diez.

**El comportamiento (`persecucion.gd`)**:

```gdscript
var arena := 0
var estado := ""              # "ronda" | "sospecha" | "busca" | "persigue" | "agarra" | "vuelve"
var alerta := 0.0             # 0 a 1
func montar(juego, director)
func empezar(desde := 0)                    # desde el punto de control
func avanzar(dt: float) -> String           # "" | "arena" | "captura"
func ruido(punto: Vector3, fuerza := 1.0)   # cualquiera avisa: objetos, agua, perro, puertas
func oculto() -> bool
func forzar(que: String)                    # F1 y pruebas: "alerta" | "arena" | "captura"
func limpiar()
```

Percepción, generalizando `desvio_asedio._percibir()` (L231-256). Todo en una tabla `PERCEPCION` para afinar sin tocar el código:

| Estímulo | Efecto sobre `alerta` |
|---|---|
| Nico dentro del cono de la linterna (`Linterna.alumbra`, 11 m, 16°) | +0,55 por segundo |
| Nico a menos de 2,2 m con línea de vista, en cualquier dirección | +1,2 por segundo |
| Agachado | × 0,5 |
| Corriendo (más de 1,8 m/s) | × 1,6; y a menos de 8 m, `ruido()` aunque no lo vea |
| `linterna.luz_propia()` con línea de vista hasta 25 m | +0,25 por segundo, fuera del cono también |
| Dentro de un escondite, en la postura que pide | 0, salvo a menos de 2 m o con el haz encima más de 1,5 s |
| Sin estímulo | −0,2 por segundo |
| Un objeto que cae (`objetos.impacto_en_el_shop`, objetos.gd L1255, generalizado a cualquier lugar) | Va al punto de interés más cercano: distracción, una vez por arena |

Estados: `ronda` (camina la ronda a 1,3 m/s barriendo con el haz) → `sospecha` (alerta sobre 0,4: se para, alumbra hacia el último estímulo) → `busca` (va al punto de interés más cercano y vuelve; `_encarar` L260-283, `_continuar` L284) → `persigue` (alerta en 1: corre a 3,2 m/s, menos que los 3,65 de Nico) → `agarra` (a 1,5 m: el ancla de facon.gd L310-314, forcejeo de 2 a 3 s, Nico zafa y pierde algo) → `vuelve`.

Sin navegación libre: Julián sólo camina por `rondas` e `interes`. Los tramos entre puntos los valida una prueba con `gente._pisable()` (personas.gd L1635), no el juego.

**Reglas del diseño:**

- **Que lo vean no es perder.** Un agarre nunca termina la partida. Antes del `minimo` de la arena, Nico zafa y sigue ahí: Julián lo pierde diez segundos y vuelve a la ronda. Después del `minimo`, o al llegar al `maximo`, Nico zafa y **sale del otro lado**: tres segundos sin control, corriendo solo hasta la entrada de la arena siguiente (el forcejeo rompe la tranca). Como mucho dos agarres por arena. El primero de la noche le cuesta la linterna; los siguientes, unos segundos rengueando. Queda en `datos.sab_agarres` y cambia líneas, no el desenlace.
- **Tiempo mínimo.** Nico corriendo hace los 70 m del sendero en 19 s. Lo frenan las trancas (una acción lenta, de 6 a 10 s, que hace ruido si se apura: la llave del frente, el pasador de la tranquera; el molde es `desvio._montar_pasador()`, L2347) y que la salida de una arena no se habilita antes de su `minimo`.
- **Tiempo máximo.** Si Nico se queda escondido, Julián acorta la ronda cada 30 s y a `maximo` lo encuentra (agarre). El molde es `desvio_siesta` (`PISTA`/`SOLO`) y `desvio._impacientar`.
- **La revelación** es un evento fijo: al entrar a `sab_sendero` (o a los cinco minutos, lo que pase primero). «¡Decime dónde la dejaste!» sale por `historia.comentar()` y `hud.rotular()`, sin abrir un diálogo, para no frenar `avanzar()`. A partir de ahí cambian las líneas de Julián.
- **La captura** es `Tajamar.CAPTURA`: entrar a la zona, o llegar a `maximo` de la arena 4, llama a `finales.capturar()`. Todos los caminos convergen.
- **Puntos de control.** `datos.sab_arena` se guarda al entrar a cada arena; adentro, `guardar()` no hace nada. Retomar reproduce la entrada a la arena (el precedente de `amenaza`). Así cerrar y abrir no sirve para zafar ni deja un estado imposible.
- **Nada congela a Julián.** Hoy `avanzar()` corta si hay una interfaz o una lectura abierta (desvio.gd L630-634) y `turno._physics_process` no mueve a Nico (turno.gd L468-473). Durante las arenas la libreta no se abre (un aviso lo dice) y **el Nokio sí se abre, pero el tiempo corre y su pantalla cuenta como luz propia**. La pausa pausa.
- **El generador no arranca** (`generador.romper()`), para que el apagón no tenga salida.
- **Legibilidad.** El jugador tiene que poder leer el estado sin HUD: el cono visible, el paso que cambia de ritmo, la respiración de Nico (`audio`, `CONTIENE` L411) y lo que grita Julián.

Pruebas: `prueba_persecucion`, sin ventana y a paso fijo, con cuatro jugadores: **el quieto** (no toca nada: cada `maximo` lo saca de su arena y llega igual a la captura, entre 10 y 12 min), **el corredor** (corre de frente: no llega al tajamar antes de 7 min y pasa por los agarres), **el sigiloso** (ronda leída, sin agarres, entre 8 y 11 min) y **el que vuelve** (camina hacia la ruta: el cerco lo devuelve y Julián lo encuentra). En todos, cada paso de Julián es `_pisable`, la revelación ocurre exactamente una vez y la captura ocurre exactamente una vez dentro de `CAPTURA`. Más: retomar en cada arena; abrir el Nokio no detiene nada.

### 3.12 Los dos finales (`juego/finales.gd` y `juego/plano_final.gd`)

```gdscript
func montar(juego, director)
func capturar()                        # ancla a Nico, encuadra con conversacion.gd, Julián encima con la linterna en la cara
func opciones() -> Array               # conciencia.opciones_final() más las variantes del celular de ella
func elegir(id: String)
func rodar(cual: String)               # "entrega" | "huida"
```

La elección la ejecuta el jugador: `ui.dialogo(…, tachadas)` con ENTREGARSE y HUIR, tachadas según `conciencia.habilita()`. El final ya no lo calcula el director (hoy `terminar()`, desvio.gd L2513-2582, deriva uno de tres).

| | ENTREGARSE | HUIR |
|---|---|---|
| Se habilita | saldo > `SOLO_HUIDA` | saldo < `SOLO_ENTREGA` |
| Qué pasa | Nico dice dónde está. Julián lo suelta. | Escena armada: forcejeo, golpe con lo que tenga a mano (el facón si lo lleva, una piedra del paredón, la linterna). **Fundido a negro en el impacto**; se oye. |
| Variante `celular_cami` | `guardo`: opción extra, dárselo. `tiro`: Nico dice que está ahí abajo; Julián alumbra la orilla y lo ve. | `tiro`: Julián lo había visto en el barro antes del golpe (una línea). |
| Plano | La estación al amanecer, el patrullero (`movil`, desvio_auto.gd L7), gente en la boca del sendero. No se muestra el cuerpo. | La ruta de noche desde adentro del auto de Julián (el de Nico tiene las cubiertas tajeadas); el Nokio en el asiento, vibrando (`nokio_vibra`, audio.gd L43), la pantalla dice «Mamá». Nadie atiende. |
| Cierre | El Nokio abierto en el último SMS de la madre, con la tecla de responder vacía. | Tarjeta: Camila no aparece nunca. |
| `ui.final()` | `final.entrega_nombre`, `final.entrega_frase` | `final.huida_nombre`, `final.huida_frase` |

La muerte de Julián es una secuencia de `finales.gd` con las manos (`manos.sacar_facon` L230, `clavar` L249), no un sistema de combate: no hay barra de vida ni golpe libre en ningún otro momento del juego.

`plano_final.gd`: dos planos nuevos en `PLANOS` (`entrega`, `huida`); se van los cuatro viejos.

Cambios en `pantallas.gd`:

- `dialogo()` (L401) recibe `tachadas: Array`. Cuatro lugares: el botón deja de emitir directo (`aceptada.emit(i)`, L428), `apuntar()` (L174) saltea las tachadas, `_marcar()` (L192) dibuja la raya y apaga el color, `entrada()` (L849-857) ignora número, {tecla_usar} y clic sobre ellas. Las tachadas quedan en el arreglo: el índice que llega a `responder()` no se corre.
- **Gracia de 1,5 s en el diálogo del final** (hoy sólo en `final` e `inicio`, L840-845): quien viene pasando texto con la tecla de usar no puede elegir sin leer.

Prueba: `prueba_finales` (cada final con cada valor de `celular_cami`; con cada combinación de tachadas, la tachada no se puede elegir con número, tecla ni clic; un toque en el primer segundo y medio no elige; el guardado se borra al terminar; las tarjetas salen en orden).

### 3.13 Tele con noticiero (`juego/tele.gd`)

Hoy no hay tele en la estación (hay un CRT de cámaras, interior.gd L458, y una tele de tubo en la casa, hogar.gd L165-188).

```gdscript
signal termino(id: String, completo: bool)
func montar(juego)
func prender(valor: bool)
var canal := 0
func cambiar()
func boletin(id: String)               # corta la programación con la placa
func al_alcance() -> bool              # Nico adentro, a menos de 6 m, con la tele prendida en ese canal
```

Aparato de 14 pulgadas en una repisa alta del shop, a la vista desde la caja. La pantalla es un plano con el sombreador del CRT y un atlas de placas (SVG en `juego/afiches/`: la placa del canal, «Búsqueda de paradero», la foto borrosa). El audio: cortina, voz por pips y el texto por el rótulo de sonido. La acción sobre el aparato es cambiar de canal o apagar. Se registra en `corriente`.

Prueba: `prueba_tele` (quedarse da `escucho`; cambiar, apagar o salir da `cambio`; sin corriente no prende; el boletín no arranca sobre un diálogo).

### 3.14 Lo de Nico (`juego/cosas_nico.gd`)

El catre y la mochila al fondo del depósito (S1), el celular de ella (objeto de `objetos.nuevo`: se inspecciona, no prende; entra en `paseo.bolsillos`) y el auto (S2, un modelo nuevo en `desvio_auto.DATOS`, con la variante tajeada).

```gdscript
func montar(juego)
func abrir_mochila()
func celular_cami() -> String          # "mochila" | "encima" | "tajamar"
func auto() -> Node3D
func tajear()
```

Prueba: `prueba_cosas_nico`.

## 4. Presupuesto de rendimiento y reglas

Valen todas las reglas de `docs/Rendimiento.md` (1 a 11). Los topes no se mueven: **`ETAPA_MAX` 50 ms** en el segundo que sigue a entrar a un tramo, **`TIRON_MAX` 60 ms** por tirón, y por vista `[p95 ms, llamadas de dibujo, peor cuadro ms]`.

Se parte sin línea de base confiable: el cierre de la 3.0 se midió a batería y dos topes de tiempo se pasaron (`regreso` 60,7 ms; el salto a las 03:12, 82 ms), y falta Windows nativo (`docs/auditorias/3.0/PENDIENTES.md`). **Lo primero es repetir `medir_rendimiento.gd --presupuesto` enchufado y guardarlo en `docs/auditorias/4.0/base_alta.csv` y `base_baja.csv`**, para separar las regresiones propias de las heredadas.

### 4.1 Vistas nuevas en `PRESUPUESTO`

Reemplazan a `climax_caja`, `climax_playon` y `climax_espera` (que hoy están en 855 y 858 llamadas contra 900):

| Vista | p95 | Llamadas | Peor | Qué mira |
|---|---:|---:|---:|---|
| `corte_shop` | 10 | 900 | 40 | La caja durante el corte del jueves, con la linterna de Nico. |
| `generador` | 10 | 600 | 40 | El fondo del depósito con la linterna, hacia la boca. |
| `sendero` | 10 | 600 | 40 | El sendero de noche con linterna y el perro. |
| `claro` | 10 | 600 | 40 | El claro con la aparición. |
| `tajamar` | 10 | 600 | 40 | El paredón y el agua con niebla y dos linternas. |
| `apagon_shop` | 10 | **800** | 40 | La caja en el apagón, las dos linternas adentro. |
| `apagon_playon` | 10 | 600 | 40 | El playón sin una luz, la linterna de Julián barriendo. |
| `apagon_deposito` | 10 | 600 | 40 | |
| `niebla_playon` | 10 | 600 | 40 | El viernes, con Camila junto al surtidor. |

El apagón tiene que **restar** llamadas respecto del salón iluminado (por eso 800): si no las resta, alguna luz de red sigue costando.

### 4.2 Las combinaciones de luz nuevas

`cercania.ANIMOS` (L49-54) recorre cuatro: sol; alumbrado y faro; alumbrado solo; alumbrado, faro y rayo. Compatibility compila por material y por combinación de luces la primera vez que se dibuja (50 a 280 ms medidos en la Mac, más en Windows). Faltan, como mínimo:

| Ánimo nuevo | Dónde aparece |
|---|---|
| Sin alumbrado, un foco de mano | El fondo de noche (miércoles), el corte (jueves), el apagón. |
| Sin alumbrado, dos focos de mano (uno con sombra) | El sábado entero. |
| Alumbrado y un foco de mano | Volver del fondo al playón; la linterna del Nokio en cualquier noche (ya figuraba sin medir en los pendientes de la 3.0). |
| Alumbrado, foco de mano y rayo | El martes, si el jugador prende la linterna del Nokio en la tormenta. |

Cada ánimo suma 36 cuadros a la carga de Empezar y Continuar (unos 0,5 s en la Mac; la carga ya creció 2 s en la 3.0). Para no pagarlos todos en los 18 miradores:

1. **Primero se mide.** Antes de armar contenido, una corrida de `medir_tirones.gd` con sólo los dos focos colgados (ocultos hasta el momento) en el playón, el shop y el depósito, con y sin alumbrado. Hipótesis a confirmar: el foco de mano es un `SpotLight3D` como el faro de la bici, así que «alumbrado y foco» puede estar ya compilado por el ánimo del faro; lo nuevo sería «sin alumbrado» y «foco con sombra». Si se confirma, alcanzan dos ánimos nuevos.
2. **Ánimos por mirador.** `ANIMOS` pasa a tener seis columnas (`[sol, alumbrado, faro, rayo, foco, foco con sombra]`) y cada mirador declara en cuáles entra: los del pueblo no recorren el apagón con dos focos (el sábado Nico no sale del cerco).
3. **Carga por día.** Los ánimos del apagón se recorren en la carga del sábado (detrás de la placa del día), no en Empezar.

### 4.3 Reglas para la noche, las linternas y el apagón

1. **Focos de mano: dos como máximo en todo el juego**, el de Nico y el de Julián. Existen ocultos desde la carga; nunca se crean ni se liberan en pleno juego.
2. **Una sola sombra de foco.** La regla 6 deja proyectar al sol, al rayo y al foco de la caja. En el apagón el foco de la caja está apagado: **su sombra pasa a la linterna de Julián** (marcada con `set_meta("sombra", true)`, porque `turno.aplicar_calidad()` L395-401 la registra al aplicar). La de Nico nunca proyecta. Sin esa sombra, el haz de Julián atraviesa la góndola y alumbra a Nico escondido «sin verlo».
3. **En Baja no hay sombras**: el problema anterior queda. Se resuelve por diseño y no por render: haz de 11 m y 16°, y la detección va siempre por rayo (`Linterna.alumbra`), nunca por «está iluminado».
4. **Una luz de red apagada se oculta, no se pone en cero** (§3.5). Hay que medir si una luz en cero sigue costando pasada; hasta saberlo, se oculta.
5. **En el apagón nada proyecta**: ni los lotes de casas (`desvio_luz._luces`, L381-386) ni el rayo (S4: el sábado no hay tormenta eléctrica).
6. **Nada se instancia en un tramo.** Julián, Camila (las dos variantes), la clienta, las linternas, el cono, las tres tierras del claro, el celular de ella, el auto tajeado, la nieve y la tele están en el árbol, ocultos, desde la carga, o anotados con `g.precalentar(material)` (taller.gd L868) y dibujados por `turno.precalentar()`. `_preparar_tormenta()` (desvio.gd L306-359) y `preparar_entrada()` (L263-300), que hoy precalientan con Mariana y el Clio, se rehacen con el elenco nuevo.
7. **El fondo y el tajamar son sectores** (`j.cercania.sector`, margen 60 m: se ven desde el depósito) con sus miradores (`fondo_boca`, `fondo_claro`, `tajamar`). Sus colisiones salen del espacio físico cuando Nico está lejos.
8. **El monte nuevo son franjas MultiMesh** sin sombra ni cuerpos (regla 10). Las tapas de vista son cajas en la capa 64, dentro del sector.
9. **La niebla es del entorno** (`fog_density`), no planos. La neblina del tajamar son planos transparentes (como laguna.gd L267-270): con dos linternas encima es sobre-dibujo más pasada de luz; como mucho cuatro planos y fuera del alcance del haz de Julián en su ronda.
10. **La nieve es `CPUParticles3D`** en un sector, con `amount` según la calidad (regla 8), y nunca junto con la lluvia.
11. **La capa de culpa no suma cámaras**: es un bit del `cull_mask` de cámaras que ya existen.
12. **El cono visible de la linterna** es una malla aditiva sin luz y sin sombra: una llamada.
13. **Entradas de tramo.** Cada inicio de día y cada cambio de arena es una entrada de etapa: 50 ms. El salto viejo a las 03:12 ya estaba al borde (43 ms enchufada). El cambio de arena no rearma nada: sólo cambia rondas y cerco.
14. **Mirarlo con ventana en Alta y en Baja.** La persecución puede no verse en una pantalla mal calibrada; `luces.estetica` y la calidad Baja cambian el resultado. La pantalla de brillo de `calibrar()` suma una muestra de la escena más oscura (el sendero).
15. **Medir en cada paquete que toque luces**: `medir_tirones.gd` en Alta y en Baja, y `medir_rendimiento.gd --presupuesto`, con la Mac enchufada, la pantalla despierta (`caffeinate -d`) y la ventana a la vista. CSV a `docs/auditorias/4.0/`.

## 5. Paquetes de trabajo

Rama de integración `t3/4.0`. Cada paquete trabaja en su rama y **sólo toca los archivos de su columna «Dueño de»**. Si necesita un cambio en un archivo ajeno, lo pide al dueño (o lo deja para la integración) y mientras tanto lo envuelve en su propio archivo.

Archivos compartidos, con regla fija:

| Archivo | Regla |
|---|---|
| `juego/tramos.gd`, `juego/dias.gd` | Sólo el corte (P0-C). Después, cambios por pedido al integrador. |
| `juego/copy/textos.md` | Cada paquete escribe **sólo en su sección** (§2.2), creada vacía en el corte. |
| `juego/copy/INDICE.md` | Generado. En conflicto, se regenera. |
| `juego/audio.gd` (`GAIN`, `RADIOS`) | El corte registra de entrada todos los ids de sonido nuevos con un WAV de silencio. Cada paquete reemplaza su WAV y ajusta su línea. |
| `juego/turno.gd` | El corte deja montados todos los nodos nuevos como archivos mínimos (`corriente`, `linterna`, `tele`, `fondo`, `tajamar`, `cosas_nico`, `generador`). Los paquetes llenan su archivo, no `turno.gd`. |
| `juego/medicion/dias_dev.gd`, `medir_rendimiento.gd` | El corte deja las 23 filas; cada día agrega las de sus pasos en su bloque. Las vistas de `PRESUPUESTO`, sólo P3-R. |

Ids de sonido que el corte registra: `generador_tiron`, `generador_marcha`, `generador_ahogo`, `termica`, `linterna_clic`, `linterna_falla`, `tele_prende`, `tele_estatica`, `tele_cortina`, `casilla_beep`, `linea_muerta`, `chapoteo`, `pala_tierra`, `escarbar`, `sobre_papel`, `tranquera_pasador`, `forcejeo`, `golpe_seco`.

### Tanda 0 · en serie (bloquea todo lo demás)

| Paquete | Dueño de | Qué hace | Aceptación (medible) | Prueba que entrega |
|---|---|---|---|---|
| **P0-A · Biblia y guion** | `docs/diseno/` (la biblia nueva, el guion por día, la regla de juego limpio), `CLAUDE.md` | Reemplaza `NICO.md`; guion por día con todos los SMS, el hilo, las notas de la libreta y los cierres; la lista de nombres vedados; la regla de escritura (Nico omite, corta o tacha: nunca afirma algo falso). | Cada id de tramo de §1.2 tiene su beat escrito; cada decisión de §3.2 tiene sus opciones; cada evento de §3.7 y §3.8 tiene su texto. | — |
| **P0-B · Línea de base** | `docs/auditorias/4.0/` | Mide `main` enchufado, en Alta y Baja. Mide los dos focos de mano en gris (§4.2, punto 1). | Dos CSV de presupuesto y dos de tirones guardados; una tabla con las combinaciones de luz que compilan de nuevo. | — |
| **P0-C · El corte** | `tramos.gd`, `dias.gd`, `conciencia.gd`, `medicion/dias_dev.gd`, `turno.gd`, `episodio.gd`, `dev.gd`, todos los borrados y vaciados de §2, `textos.md` (poda y secciones), `herramientas/copy.py` | En este orden: (1) separar las pruebas del mundo de las de trama; (2) `tramos.gd` y `dias.gd` con los cinco días como **esqueleto caminable** (cada tramo con un objetivo provisorio que avanza por una acción o por tiempo), cierre de día y guardado v3; (3) migrar las tablas por nombre de fase a la tabla de tramos; (4) borrar trama, pruebas y copy viejos; (5) archivos mínimos de los nodos nuevos y sonidos registrados. | `verificar_demo.py` verde. `copy.py` sin claves faltantes ni sin uso. `grep` de los nombres vedados en `juego/` da cero. Una partida de martes a sábado en el esqueleto termina sola con un jugador automático. `medir_rendimiento.gd --presupuesto` barre las 23 filas y sale con 0. Ningún archivo fuera de `tramos.gd` contiene un id de tramo viejo. | `prueba_tramos`, `prueba_dias_guardado`, `prueba_dias_dev`, `prueba_conciencia`, `prueba_despistado` (sobre el esqueleto) |

P0-A y P0-B corren en paralelo con P0-C. P0-C lo hace un solo dueño, sin paralelo: es el único momento en que se tocan a la vez el director, 26 consumidores, `textos.md` y las pruebas.

### Tanda 1 · sistemas (en paralelo, después de P0-C)

| Paquete | Dueño de | Depende de | Aceptación (medible) | Prueba que entrega |
|---|---|---|---|---|
| **P1-LUZ** | `desvio_luz.gd`, `clima.gd`, `cercania.gd` | P0-B | Los ocho aspectos existen; `apagon(true)` deja cero luces y cero sombras; `ANIMOS` por mirador; la carga de Empezar crece menos de 1,0 s respecto de la base; ningún tirón nuevo sobre 60 ms en Alta ni en Baja. | `prueba_desvio_luz` adaptada |
| **P1-CORR** | `corriente.gd`, `generador.gd`, `edificio.gd`, `utileria.gd`, `luces.gd`, `radio.gd`, `caserio.gd`, `gomeria.gd`, `tareas.gd` (sólo `_parpadeo`) | P0-C | Los cuatro estados dan la tabla de §3.5; cero luces del grupo `red` visibles en `apagon` después de 120 s de sistemas andando; el generador arranca en el orden bueno en menos de 25 s de juego; ningún tramo mudo más de 100 s. | `prueba_corriente`, `prueba_generador` |
| **P1-LINT** | `linterna.gd`, `objetos.gd`, `manos.gd` | P0-C | API de §3.6 completa; `alumbra()` exacta contra pared, góndola y tapa; los dos focos en el árbol desde la carga; prender y apagar no deja un cuadro sobre 30 ms. | `prueba_linterna` |
| **P1-NOKIO** | `celular.gd`, `bandeja.gd`, `bandeja_datos.gd`, `llamadas.gd`, `medicion/capturas_nokio.gd`, sección «Celular» | P0-A, P0-C | Estados por id; la fila de Cami no abre antes de `vie_mensajes`; el hilo entero se lee con ↑ ↓ sin recorte en ninguna pantalla; borrar pide confirmación; apagado al empezar; señal por lugar; ningún mensaje se marca leído sin que el jugador lo abra. | `prueba_bandeja`; `prueba_nokio` y `prueba_celular` adaptadas |
| **P1-FONDO** | `fondo.gd`, `tajamar.gd`, `afueras.gd`, `playa.gd`, `desvio_mapa.gd`, sección «El fondo y el tajamar» | P0-C | Todo `Fondo.ZONAS` con piso y sin huecos (`buscar_huecos.gd`); de la boca al paredón, entre 65 y 80 m; `cerco()` no deja salir; tres estados del claro guardados; vistas `sendero`, `claro` y `tajamar` bajo 600 llamadas; entrar al sector no deja un cuadro sobre 50 ms. | `prueba_fondo`, `prueba_tajamar`; `prueba_afueras` sigue verde |
| **P1-ELENCO** | `personas.gd`, `desvio_actores.gd`, `desvio_auto.gd`, `cosas_nico.gd`, `juego/caras/`, `herramientas/pintar_caras.py`, `herramientas/caras.py` | P0-A, P0-C | Julián, Camila (seca y empapada), la clienta y la vecina con rig y cara; el auto de Nico y el sedán; todo oculto en el árbol desde la carga; ningún actor nuevo suma más de 12 llamadas de dibujo a la vista del playón. | `prueba_cosas_nico`; `prueba_personas`, `prueba_caras` y `prueba_desvio_actores` adaptadas |
| **P1-PERRO** | `perro.gd`, `calle.gd`, `rutinas.gd`, `vecinos.gd` | P1-FONDO (coordenadas de §3.9, ya fijas) | `seguir_rastro`, `escarbar` y `correr_junto` sin atravesar alambrado ni salir de `ZONAS`; la vecina tiene casa, agenda y el tema «preguntó»; las rutinas leen `Tramos`. | `prueba_perro_entorno` y `prueba_rutinas` adaptadas |
| **P1-TELE** | `tele.gd`, `interior.gd`, `juego/afiches/` (placas, foto, afiche), `herramientas/afiches.py`, sección «Tele» | P0-A, P0-C | Las tres salidas de la decisión dan el valor de §3.2; sin corriente no prende; la vista `shop` no pasa de 900 llamadas con la tele prendida. | `prueba_tele`; `prueba_interior` adaptada |
| **P1-SUSTOS** | `sustos.gd`, `acecho.gd`, `culpa.gd`, `inquietud.gd`, `desvio_sobresaltos.gd`, secciones «Sustos» | P0-A, P0-C; usa P1-ELENCO si está, si no una silueta | Las cinco reglas de culpa de §3.7 pasan; cada evento real cumple `rastro()`; cupo, separación e intensidad creciente. | `prueba_culpa`, `prueba_acecho`, `prueba_sustos` |
| **P1-UI** | `pantallas.gd`, `hud.gd`, `libreta.gd`, `charlas.gd`, `ajustes.gd`, `menu_estilo.gd`, `herramientas/` de estilo, `prueba_estilo`, secciones de interfaz | P0-A, P0-C | Opciones tachadas imposibles de elegir por los tres caminos; gracia de 1,5 s; placa de día y cierre con variantes; la fecha sale de `j.desvio.fecha()` en pausa y libreta; el aviso de contenido reaparece con `aviso_version` menor que 4; Conversaciones ordena por (día, hora). | `prueba_menu`, `prueba_hud`, `prueba_libreta`, `prueba_ajustes`, `prueba_estilo` adaptadas |
| **P1-PERSEC** | `persecucion.gd`, `persecucion_arenas.gd` (arenas 1 y 2), sección «La persecución» | P0-C; API de `Linterna` (fija en §3.6) | Las dos arenas interiores con los cuatro jugadores automáticos dentro de mínimo y máximo; cada paso de Julián pisable; dos agarres como mucho por arena y ninguno termina la partida; retomar reproduce la entrada. | `prueba_persecucion` (arenas 1 y 2) |

### Tanda 2 · los días (en paralelo)

Cada día es dueño de su `dia_<día>.gd`, su sección de `textos.md`, su bloque de `dias_dev.ESCENAS` y su prueba.

| Paquete | Depende de | Aceptación (medible) | Prueba |
|---|---|---|---|
| **P2-MAR** | P1-NOKIO, P1-SUSTOS, P1-UI | Surtidor, caja y ventanilla enseñados con Sergio y jugables por quien no sabe; las tres salidas de `madre` (y la omisión); el fijo suena una vez y corta; de 14 a 18 min en el recorrido directo. | `prueba_martes` |
| **P2-MIE** | P1-FONDO, P1-PERRO, P1-ELENCO, P1-SUSTOS, P1-LINT | La misión del perro de punta a punta; el perdido recibe pista a los 90 s y el perro lo lleva solo a los 240; la aparición sólo sin testigos; las dos ramas de `tapar`; `sergio` con sus tres salidas. | `prueba_miercoles` |
| **P2-JUE** | P1-CORR, P1-LINT, P1-TELE, P1-FONDO, P1-NOKIO | Corte, linterna y generador; las dos ramas de `noticia` y de `celular_cami`; el borrador aparece y desaparece. | `prueba_jueves` |
| **P2-VIE** | P1-NOKIO, P1-SUSTOS, P1-ELENCO, P1-UI | Cubiertas, sobre y foto del surtidor con su rastro; Camila empapada sólo sin testigos; las dos ramas de `mensajes_cami`; el hilo y el mensaje de voz completos. | `prueba_viernes` |
| **P2-SAB** | P1-PERSEC, P1-FONDO, P1-CORR, P1-LUZ, P1-LINT | `dia_sabado.gd` y las arenas 3 y 4; los cuatro jugadores automáticos llegan a la captura entre 7 y 12 min; la revelación y la captura ocurren una vez; vistas `apagon_*` dentro del presupuesto en Alta y en Baja. | `prueba_sabado`, `prueba_persecucion` completa |
| **P2-FIN** | P1-UI, P1-ELENCO, P1-FONDO; se enchufa a P2-SAB | `finales.gd`, `plano_final.gd`; los dos finales con las tres situaciones del celular de ella; las 144 combinaciones dan opciones válidas; el guardado se borra. | `prueba_finales` |

### Tanda 3 · cierre (en serie)

| Paquete | Qué hace | Aceptación |
|---|---|---|
| **P3-INT · Integración** | Une las ramas; completa `prueba_despistado` sobre los 23 tramos reales; revisión de juego limpio clave por clave (`cierre.*`, las notas de la libreta, los pensamientos); panel F1 completo. | `verificar_demo.py` verde; ningún tramo mudo más de 100 s; una partida entera por cada final, jugada con ventana; ninguna nota afirma algo falso sobre Camila. |
| **P3-R · Rendimiento** | `PRESUPUESTO` nuevo, `medir_tirones` y `medir_rendimiento` en Alta y Baja; ajusta miradores y ánimos. | Código de salida 0 en las dos calidades; cero entradas de tramo sobre 50 ms; cero tirones sobre 60 ms; CSV guardados. |
| **P3-DOC · Documentos y export** | `CLAUDE.md` (mapa del código), `docs/README.md`, `docs/Pruebas.md`, `docs/windows/Ayuda.txt`; `config/version` y el preset de macOS; export. | Los dos export arrancan y llegan al martes; el EXE no trae el panel. |
| **P3-N · Nombres** (opcional) | `j.desvio` y los `desvio_*.gd` que quedan pasan a nombres sin el prefijo. Mecánico. | `verificar_demo.py` verde antes y después. |

### Dependencias

```
P0-A ──────────────┬───────────────────────────────────────────────┐
P0-B ──► P1-LUZ ───┼──────────────────────────────┐                │
P0-C ─┬► P1-CORR ──┼──────────────► P2-JUE        │                │
      ├► P1-LINT ──┼──► P2-MIE, P2-JUE            ├──► P2-SAB ──┐  │
      ├► P1-FONDO ─┼──► P1-PERRO ─► P2-MIE        │             ├──► P3-INT ─► P3-R ─► P3-DOC
      ├► P1-PERSEC ┴──────────────────────────────┘             │
      ├► P1-NOKIO ────► P2-MAR, P2-JUE, P2-VIE                  │
      ├► P1-ELENCO ───► P2-MIE, P2-VIE, P2-FIN ─────────────────┘
      ├► P1-TELE ─────► P2-JUE
      ├► P1-SUSTOS ───► P2-MAR, P2-MIE, P2-VIE
      └► P1-UI ───────► P2-MAR, P2-VIE, P2-FIN
```

## 6. Camino crítico y recorte mínimo jugable

### Camino crítico

**P0-C (el corte) → P1-FONDO → P1-PERSEC → P2-SAB → P2-FIN → P3-INT → P3-R.**

- **El corte** es el cuello de botella: hasta que termina, nadie más puede empezar sin pisarse. Conviene que sea lo primero que se arranca y lo más chico posible (por eso D2 y D3: sin cambios de nombre).
- **La persecución** es la pieza sin antecedente y la que más pruebas de jugador perdido necesita. `P1-PERSEC` arranca en la tanda 1 sobre las arenas interiores, sin esperar al mundo, porque las coordenadas del fondo ya están fijadas en §3.9.
- **La geografía del fondo** fija tiempos, escondites y lo que hay que precalentar: si cambia después de P1-FONDO, se rehacen las arenas 3 y 4.
- Segundo camino, más corto: **P0-A → P1-NOKIO → P2-VIE**. El hilo de Cami es el corazón del giro y depende del guion escrito.
- El rendimiento no es un paso final: P0-B mide antes, cada paquete de luces mide el suyo y P3-R sólo confirma.

### Recorte mínimo jugable

Lo que **no se puede sacar** sin romper la historia: los cinco días con su cierre; la bandeja con ids y el hilo de Cami (sin abrir, abrir, borrar); las seis decisiones y las opciones tachadas; el fijo del martes; la misión del perro con el claro; el corte del jueves; el celular de ella y el tajamar; al menos un susto real con rastro y uno de culpa por día desde el miércoles; la persecución con captura fija y revelación; los dos finales.

Lo que **se puede dejar para después**, con el reemplazo que no rompe nada:

| Se posterga | Reemplazo en el mínimo | Ahorra |
|---|---|---|
| Tele con noticiero (`tele.gd`) | El boletín por la radio: `radio._programa` (L307) y cambiar con `siguiente()` (L168). La decisión `noticia` queda igual. | P1-TELE casi entero |
| Linterna-objeto con pilas | La linterna del Nokio (ya existe) para Nico; `Linterna.colgar()` sólo para Julián. En el primer agarre Nico pierde el teléfono unos segundos en vez de la linterna. | Medio P1-LINT |
| Generador con tres pasos y manos | Una sola acción con sonido. | Medio P1-CORR |
| Nieve y nieve en las sierras | Niebla del entorno. | Parte de P1-LUZ |
| Hitos con nombre (reloj, estancia, autovía) | Carteles y lo que diga la gente; las sierras ya están en el cielo. | Mundo nuevo |
| Fotos sacadas de la partida | Tres fotos fijas en el sobre. | Parte de P1-SUSTOS |
| Buzón de voz con voz y filtro propios | El mensaje de voz como última pantalla del hilo: transcripción letra por letra y respiración. | Parte de P1-NOKIO |
| Borradores | El SMS «1/2» que llega cortado. | Un modo del Nokio |
| Camila empapada de cerca | La misma figura a doce metros; las marcas, en la textura de la cara cuando esté. | Parte de P1-ELENCO |
| Rutinas de vecinos por día | La agenda actual por franja del día, igual los cinco días. | Parte de P1-PERRO |
| Ir a investigar un ruido | Julián sólo gira y alumbra hacia el ruido desde su ronda. | Parte de P1-PERSEC |
| Diez minutos de persecución | Siete: mínimos de 80, 60, 110 y 70 s y máximos de 120, 90, 160 y 100 s. | Afinado |
| Laguna, pesca y casa de la plaza | Cerradas con una tranquera y una puerta que no abre. | Adaptar `prueba_laguna` |
| Renombrar `j.desvio` | Nada. | P3-N |

Con el recorte, la tanda 1 baja de once paquetes a nueve (P1-TELE desaparece; P1-LINT se funde en P1-PERSEC; P1-PERRO queda en el perro y la vecina) y el camino crítico no cambia.

## 7. Riesgos que quedan abiertos

| Riesgo | Señal temprana | Qué hacer |
|---|---|---|
| El corte se alarga y bloquea todo | Más de 26 consumidores con referencias a miembros internos (`j.desvio.ruta.casilla`, `j.desvio.feria.chata`, `j.desvio.elenco.asedio`, `j.desvio.pasado`, `j.desvio.vida.picadito`, `j.desvio.luz._alumbrado`): GDScript recién falla al pasar por la línea. | `prueba_tramos` recorre los 23 tramos con todos los sistemas; un `grep` de `j.desvio\.` contra la lista de miembros que `dias.gd` expone, como paso del corte. |
| La captura fija se siente trampa | En las partidas con ventana, el jugador deja de esconderse al segundo agarre. | Que los agarres cuesten (la luz, el paso) y que las líneas de Julián cambien; revisar con alguien que no conozca el final. |
| El sigilo afuera es injusto | El jugador automático sigiloso no pasa el sendero sin agarre. | Más tapas de vista y escondites declarados; ronda más larga. |
| Dos linternas pasan el presupuesto en Windows | P0-B muestra compilaciones nuevas de más de 60 ms en la Mac. | Ánimos por mirador y carga por día (§4.2); si no alcanza, la linterna de Julián sin sombra también en Alta. |
| Luces zombis en el apagón | `prueba_corriente` falla después de sumar un sistema. | Todo lo que prende una luz de red se registra en `corriente`; la prueba cuenta el grupo `red`. |
| El giro queda tramposo | Una nota de la libreta afirma algo sobre Camila. | La regla de escritura de P0-A y la revisión clave por clave de P3-INT. No hay prueba automática que lo mida. |
| Un toque de más elige el final | — | La gracia de 1,5 s y `prueba_finales`. |
| La voz del mensaje de voz arruina el momento | Suena a pips. | Decisión del dueño: grabar una voz real para esa sola pieza, o confiar en el texto, el ritmo y la respiración. |
| Windows sin medir | — | Sigue pendiente desde la 3.0: una PC real antes de publicar. |
