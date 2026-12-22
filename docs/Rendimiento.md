# Rendimiento y diagnóstico de MADRUGADA

## Cómo medir la PC donde se trabó

Extraé el ZIP. En el Explorador, abrí la carpeta donde se ve el EXE, escribí `powershell` en la barra de direcciones y apretá Enter. Ejecutá lo siguiente.

```powershell
& ".\El Desvío.exe" -- --rendimiento
```

1. Medí cuánto pasa desde el doble clic hasta ver la barra y cuánto falta después para el menú. Durante la carga, mové la ventana y comprobá que Windows la repinte. Registrá si aparece «No responde» y en qué porcentaje.
2. Iniciá el turno, subí y bajá de la bici dos veces, prendé y apagá el faro, levantá y soltá el mate y la pava. De noche, repetí la bici y mirá el playón desde la caja durante un relámpago. Probá también Continuar y volver al título.
3. Cerrá el juego y abrí con Win + R la carpeta `%APPDATA%\Godot\app_userdata\Turno Noche`. Conservá una copia de `rendimiento.csv` con el nombre de la PC y la calidad. Repetí con el mismo ajuste y después en Baja. Cada inicio con el parámetro reemplaza el registro anterior.

El CSV es local y optativo. Cada fila agrupa unos dos segundos o termina antes si hay una pausa de 250 ms. `peor_ms` es el mayor intervalo entre cuadros, `desde_50ms` cuenta los que duraron al menos 50 ms y `situacion_del_pico` describe el estado al terminar el intervalo. Incluye versión, sistema y GPU. Cambiar de ventana o suspender el equipo también afecta esos tiempos. El registro empieza cuando entra la primera escena. Si la demora ocurre antes, hace falta medir por separado el inicio del proceso en Windows.

## Qué encontramos

El síntoma informado en Windows es compatible con un bloqueo del hilo principal. [Microsoft explica cómo detecta una ventana sin respuesta](https://learn.microsoft.com/en-us/windows/win32/win7appqual/preventing-hangs-in-windows-applications) cuando deja de atender mensajes durante varios segundos. Falta la captura de esa PC para confirmar la causa. El perfil de CPU local mostró compilación en `ShaderGLES3::_compile_specialization` durante los tirones. Las interacciones repetidas solían costar mucho menos que la primera.

- **Inicio.** [inicio.gd](../juego/inicio.gd) muestra la barra y pide la escena en segundo plano. [turno.gd](../juego/turno.gd) monta por partes la estación, el pueblo y los objetos en el hilo principal. El presupuesto de 12 ms decide cuándo ceder entre bloques. Un bloque o una compilación individual pueden tardar más. El progreso refleja el trabajo completado y su porcentaje no indica segundos restantes. [Carga en segundo plano en Godot](https://docs.godotengine.org/en/4.6/tutorials/io/background_loading.html).
- **Luces y cámaras.** Se pospone el render del monitor y los reflejos hasta tener el mundo completo. Se dibujan grupos de materiales y vistas representativas detrás de la carga. [El renderizador Compatibility no usa Shader Baker](https://docs.godotengine.org/en/4.6/tutorials/performance/pipeline_compilations.html). Empezar y Continuar también preparan su cámara antes de soltar el control.
- **Tormenta.** Una pasada de sombra cubre 26 m para el rayo y 32 m para el sol. Antes eran cuatro cascadas a 45 m y dos a 42 m respectivamente. Se pierde detalle lejano. En la comparación del relámpago desde caja, con 90 cuadros por configuración, las llamadas de dibujo bajaron de 1.956 a 1.152 y el p95 de 6,45 a 6,08 ms. [Costos de render 3D en Godot](https://docs.godotengine.org/en/4.6/tutorials/performance/optimizing_3d_performance.html).
- **Sonido.** [audio.gd](../juego/audio.gd) lee los WAV en lotes de hasta 24, con un máximo de tres trabajos simultáneos. Se reservan reproductores de pasos, efectos y trueno. El ensayo gráfico usa audio Dummy y deja pendiente comprobar la salida física con el dispositivo de la PC.
- **Bici y objetos.** La bicicleta conserva 2.600 triángulos y pasó de 53 a 10 mallas. El faro automático sigue el alumbrado durante la historia. Espacio mantiene la elección manual hasta bajarse. Las piezas de cada objeto se agrupan una vez. En 200 ciclos sin render, la mediana del cambio de vista del mate pasó de 242 a 3 µs, la pava de 367 a 3 µs y la caja de 334 a 3 µs. Eso mide únicamente el costo de mover las piezas.
- **Calidad.** Windows sugiere Baja en el primer inicio si Godot identifica una GPU integrada o render por CPU. Se respetan los ajustes guardados. Baja reduce resolución, sombras, lluvia y vegetación.
- **Lluvia y bici de noche (3.0).** El informe de Sofía coincide con lo que mide `medir_tirones.gd`: después de Empezar, la primera vez que el faro alumbra la cabina, el cruce o la plaza, y el primer relámpago lejos de la estación, el cuadro se iba a 50-93 ms en la Mac, siempre en el dibujo (compilación de variantes de luz), nunca en los scripts. Las muestras sueltas del precalentado no alcanzan: con ocho combinaciones de luces sobre las muestras la carga pasó de 5,3 a 9,7 s y los tirones quedaron iguales. Lo que funciona es dibujar los lugares reales: [cercania.gd](../juego/cercania.gd) recorre 18 miradores con cuatro ánimos de luz (sol; alumbrado y faro; alumbrado solo; alumbrado, faro y rayo) detrás de la carga de Empezar y Continuar. El primer mirador (playón y tienda) compila casi todo junto con cada ánimo y se abre por distancias (`ESCALONES`, 4, 12 y 30 m): su peor cuadro bajó de 478 a 242 ms en la Mac, para que en una placa lenta la ventana no llegue a «No responde» durante la carga.

## Repetir las mediciones desde el proyecto

Con Godot 4.6.3 Standard en el PATH, desde la raíz del repositorio. Usá la versión de consola del motor en Windows para ver los resultados.

```sh
godot --path juego --windowed --resolution 1152x648 --audio-driver Dummy --script res://medicion/medir_fluidez.gd -- --sin-presentar
godot --path juego --windowed --resolution 1152x648 --audio-driver Dummy --script res://medicion/medir_tormenta.gd -- --comparar
godot --path juego --windowed --resolution 1152x648 --audio-driver Dummy --script res://medicion/medir_rendimiento.gd -- --sin-presentar --calidad Alta --presupuesto --csv alta.csv
godot --path juego --windowed --resolution 1152x648 --audio-driver Dummy --script res://medicion/medir_tirones.gd -- --sin-presentar --calidad Alta --csv tirones_alta.csv
godot --path juego --headless --fixed-fps 30 --script res://medicion/medir_rendimiento.gd -- --larga --minutos 45 --velocidad 4
python3 herramientas/verificar_demo.py
```

Corré un comando por vez, con el equipo enchufado. Repetí rendimiento y tirones con `--calidad Baja` y otros nombres de CSV. En ambas pruebas `--sin-presentar` dibuja en la GPU y cuenta los cuadros terminados aunque la ventana esté tapada. Para medir también lo que cuesta presentar cada cuadro, quitá esa opción y mantené visible la ventana.

El primer recorrido admite `--media` o `--baja`. Conservá la primera corrida y las siguientes por separado. La caché del controlador, el uso simultáneo de la GPU y el límite de refresco pueden cambiar el resultado. La prueba larga mide memoria del motor y nodos con tiempo simulado. No mide VRAM ni la velocidad de la GPU.

`medir_tirones.gd` pasa por Empezar y la apertura del martes, recorre dos veces los tramos de [dias_dev.gd](../juego/medicion/dias_dev.gd) y prueba la tormenta, los relámpagos y la bici con el faro. La segunda pasada ayuda a distinguir el costo de la primera aparición. Cada fila separa el peor cuadro en lógica, dibujo y resto. En dibujo se incluyen la compilación de sombreadores y la subida de mallas y texturas. Un pico en esa columna por sí solo no identifica la causa.

La prueba falla si un pico supera los 60 ms, si no se dibujan suficientes cuadros, si la cámara no vuelve a Nico o si no llega a subirse a la bici. `medir_rendimiento.gd` abre cada día desde la historia y mide por separado la preparación detrás de la placa. En la 4.2 se prepara la vista de la tranquera el miércoles con sombras y la del apagón el sábado. El tope de entrada a un tramo es de 50 ms.

Desde la 3.0, `medir_rendimiento.gd` también pasa por Empezar antes de las etapas y antes del salto de las 03:12. Hasta la 2.9.0 saltaba desde la portada o desde Explorar y medía el armado del desvío y su precalentado, que en el juego quedan detrás de la pantalla de carga. La carga de Empezar se anota aparte (`empezar`), fuera del presupuesto.

## Reglas para sumar contenido sin romper el presupuesto

El pueblo crece en cada tanda. Estas reglas mantienen el presupuesto (ningún cuadro de más de 50 ms al entrar a una etapa ni de más de 60 ms en un tirón medido) en una PC modesta con Windows, donde compilar un sombreador cuesta varias veces lo que en la Mac. Todo pasa por `j.cercania` ([cercania.gd](../juego/cercania.gd)), que mira la cámara que dibuja cinco veces por segundo. La prueba es [prueba_cercania.gd](../juego/pruebas/prueba_cercania.gd).

1. **Un lugar nuevo tiene mirador.** `j.cercania.mirador("granja", desde, hacia)` con `desde` en lo caminable, a la altura de los ojos (1,6 m), mirando lo nuevo. El recorrido de Empezar y Continuar lo dibuja de día, de noche a pie, de noche con el faro y con el relámpago, y con el giro opuesto. Si lo nuevo ya entra en un mirador de `MIRADORES`, alcanza. Cada mirador suma ocho cuadros a la carga de Empezar (unos 120 ms en la Mac).
2. **Lo que se arma en una zona va en un sector.** `var raiz: Node3D = j.cercania.sector("granja", Rect2(x, z, ancho, largo), margen)` y se arma adentro de `raiz`, en coordenadas del mundo. Lejos de la zona (más que `margen`, 40 m por defecto, más 10 de histéresis) el sector queda oculto, sin proceso y sin cuerpos en el espacio físico. El margen tiene que cubrir la distancia desde la que se ve lo que tiene: si una casa se ve a 60 m, margen 60. La cercanía nunca toca la visibilidad de lo que va adentro, sólo la de la raíz. Ojo: `desvio_luz.gd` busca los faroles, las ventanas y los lotes que siguen al alumbrado entre los hijos directos de `afueras`; un farol que vive en un sector hay que sumarlo a `_faroles` a mano.
3. **Lo que no hace falta al llegar al título se difiere.** `j.cercania.diferir("granja", zona, func(raiz): ...)` arma recién cuando la cámara se acerca a `margen + 30 m` o en el recorrido de Empezar y Continuar, lo que pase primero. La función no puede depender del orden de `afueras.build` (por ejemplo, los rectángulos de `_evitar` del pasto se registran antes, aparte). Un material que nace ahí lleva `g.precalentar(material)` si no aparece en ningún mirador.
4. **NPC y animales: proceso por cercanía.** `j.cercania.actor(nodo, radio, al_cambiar)` deja `nodo` sin proceso (y sus cuerpos fuera de la física) a más de `radio` metros; vuelve con su `process_mode` de antes. No oculta nada: si el script quiere desaparecerlo lejos, lo hace en `al_cambiar(cerca)`. Lo que tiene horario o la historia lo necesita lejos (Chiquito, las visitas del playón, los paseos de calle.gd) no se registra o se suelta con `j.cercania.soltar(nodo)`; su rutina calcula dónde está con el reloj al volver. Los actores de personas.gd no se registran: ya caminan en cada cuadro y se animan a 10 Hz a más de 45 m de la cámara (`ANIMAR_LEJOS`).
5. **Niveles de detalle por distancia.** `Cercania.detalle(raiz, metros)` corta el dibujo de lo que no traiga rango (no pisa el de afueras ni el de los carteles). `Cercania.niveles(cerca, lejos, metros)` alterna una versión completa y un bulto de una malla. Sin fundido: el fundido pasa la malla al dibujo transparente. Orientativo: letras y papeles 25-30 m, utilería y muebles de vereda 40 m, animales 60 m con bulto, fachadas con el `RANGO` de afueras.
6. **Sombras.** Sólo el sol, el rayo y el foco de la caja proyectan. Una luz nueva va con `shadow_enabled = false` y alcance corto; cada luz con sombra que toca una malla, a partir de la segunda, es otra pasada de esa malla (las luces sin sombra van en la pasada base; ver [la línea de base de la 4.0](auditorias/4.0/BASE.md)). Una luz apagada se oculta: en energía cero sigue contando. Lo chico (menos de 30 cm) va con `cast_shadow` apagado. Las casas del pueblo proyectan sólo de día (`desvio_luz._luces`).
7. **Física.** Lo que se agarra pasa por `objetos.nuevo` (RigidBody3D en la capa 4, se duerme solo a los 0,8 s quieto). Nada queda con `can_sleep = false` fuera de la mano. Las colisiones fijas de un lugar van en su sector, así salen del espacio cuando Nico está lejos.
8. **Partículas.** `CPUParticles3D` se simula en el hilo principal: va adentro de un sector (como la lluvia del playón, `lluvia_estacion`) y su `amount` sigue la densidad de la calidad (`clima.densidad` guarda la cantidad de Alta en la meta `gotas`).
9. **Sierras y fondos lejanos.** Las sierras de Comechingones están pintadas en el cielo (`CIELO` de `desvio_luz.gd`): cero llamadas de dibujo, nada que compilar aparte del cielo y nunca tapan lo cercano ni se cortan con el `far` de la cámara (135 m en el playón). Debajo del horizonte el mismo cielo pinta campo lejano. Cualquier otro fondo a más de 150 m va así o en una sola malla de franja con material sin luz, `cast_shadow` apagado y dentro del `far`. Nada de colisiones ni de `Label3D` a esa distancia.
10. **El monte del perímetro** ([caserio.gd](../juego/caserio.gd)) son dos MultiMesh por franja (copas con color por instancia y troncos), sin sombra ni cuerpos: más de mil árboles y matas en 20 llamadas de dibujo. Si se agrega monte, que sea otra franja de `MONTE`, no nodos por árbol.
11. **Medir antes y después.** `medir_tirones.gd` en Alta y en Baja, y `medir_rendimiento.gd --presupuesto`. Un tirón nuevo que sólo aparece la primera vez es una variante sin precalentar: falta un mirador o un `g.precalentar`. Antes de tocar nada, `perfil_cpu.gd` y `perfil_dibujo.gd` dicen dónde se va el tiempo (ver «Dónde mirar»).
12. **Lo quieto se funde solo; lo que se va a tocar se guarda.** Cada malla es una llamada de dibujo, otra en el mapa de sombras y otra más por la segunda luz con sombra que la toque. Con el mundo armado, `turno._fundir_quietos()` junta las piezas lisas hermanas de cada contenedor en una malla (`taller.fundir_todo`). Para que una pieza quede suelta alcanza con guardarla en una variable del script (o en un Array o un Dictionary de una variable), darle nombre, un meta o un grupo; lo que se hace sobre un contenedor (moverlo, ocultarlo, liberarlo) sigue valiendo, porque la malla fundida queda adentro. Una variable local capturada por una lambda no protege nada. Las piezas fundidas no se liberan: quedan ocultas en `Retirados`; con `TN_FUNDIR_ESTRICTO=1` se liberan, para que la batería delate al que las siga usando.
13. **Lo que nadie ve se anima menos, nunca decide menos.** `j.a_la_vista(p)` dice si alguien puede estar viendo lo que hay en `p` (a menos de 12 m, adentro del cono de la cámara con 15° de margen, o con el monitor de la caja en pantalla). Con eso la gente se anima a 10 Hz y al perro no se le resuelven las patas, las orejas ni la cola. La posición, la marcha, los sonidos y todo lo que la historia lee siguen en cada cuadro. Sin ventana todo cuenta como visto, así las pruebas miden la animación entera.
14. **Una luz con sombra a la vez, salvo en Alta.** Con dos luces con sombra, cada objeto al que le llegan las dos se dibuja dos veces y el mapa de la lámpara se vuelve a dibujar en cada cuadro en que algo se mueve adentro de su alcance. El sol y el foco de la caja coinciden toda la tarde: en Alta proyectan los dos (así se diseñó); de Media para abajo, mientras el sol proyecta la lámpara no (`una_sombra` en `equipo.PERFILES`). Una luz nueva con sombra tiene que decir con cuál otra convive.

## Dónde mirar antes de optimizar

```sh
godot --path juego --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --script res://medicion/perfil_cpu.gd -- --csv /tmp/perfil_cpu.csv [--calidad Baja] [--solo mar_caja]
godot --path juego --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --script res://medicion/perfil_dibujo.gd -- --csv /tmp/perfil_dibujo.csv [--calidad Baja] [--solo tarde_shop,noche_shop] [--detalle] [--sombras] [--fotos /tmp/fotos]
```

`perfil_cpu.gd` les saca al motor los `_process` y los `_physics_process` de todos los nodos con script durante dos segundos por situación (los 24 tramos, la portada, el pueblo de tarde y de noche, la lluvia, la bici de noche y el Nokio abierto) y los llama él con el reloj puesto; hace lo mismo con cada `avanzar()` del reloj único y con lo que `turno.tick()` hace después (caminar, apuntar, la ayuda). Da microsegundos por sistema, cuántos nodos lo llevan y, aparte, lo que el motor mueve solo: animaciones, partículas, reproductores sonando, cuerpos despiertos, luces con sombra. `perfil_dibujo.gd` dice de qué sistema y de qué clase (suelta en un cuerpo, lisa, que emite, con textura, letras, ya fundida) son las superficies de cada vista; con `--detalle` lista las repetidas, con `--sombras` apaga de a una cada luz con sombra y dice cuántas llamadas ponía, y con `--fotos` guarda un cuadro de la vista del juego por vista, para comparar dos corridas píxel a píxel (con `-- --sin-fundir-quietos --sin-aspecto` en una de las dos se ve que el fundido no cambia la imagen).

## Resultados locales de la 4.2.0

Godot 4.6.3, Compatibility, Mac M4 Pro enchufada, 1152 × 648 y audio simulado. Se dibujó en la GPU sin presentar al escritorio. Los tiempos excluyen la presentación de la ventana. Falta medir el ejecutable en Windows.

| Medición | Alta | Baja |
| --- | ---: | ---: |
| Armado inicial de la escena | 10,0 s | 10,7 s |
| Primera vez que se elige Empezar | 6,5 s | 5,8 s |
| Peor cuadro durante esa carga | 283 ms | 441 ms |
| Portada, llamadas de dibujo | 747 | 645 |
| Tranquera del miércoles | 18,5 ms | 8,5 ms |
| Tele del jueves | 44,6 ms | 8,5 ms |
| Peor entrada entre 73 tramos | 44,6 ms | 23,0 ms |
| Peor intervalo en la prueba de tirones | 55,0 ms | 21,0 ms |
| Primer relámpago | 11,9 ms | 7,3 ms |
| Subir a la bici de noche | 8,4 ms | 7,2 ms |

Pasaron las 23 vistas y los 73 tramos en ambas calidades. Para la tranquera se preparó la vista con el ángulo de Nico y la iluminación que encuentra al llegar. En Alta la tele quedó a unos 5 ms del límite. Conviene repetir esa transición con la caché fría al cambiar los materiales. El mayor corte durante Empezar quedó en Baja, fuera del límite de los tramos jugables. Hay que medirlo aparte si se toca la pantalla de carga.

## Resultados locales de la 4.0 (optimización)

Mac M4 Pro, enchufada y sin bajo consumo, con `caffeinate -d` y la ventana a la vista, el 19/12/2026. El informe completo, con el antes y el después por vista, por tramo y por sistema, está en [auditorias/4.0/RENDIMIENTO.md](auditorias/4.0/RENDIMIENTO.md) y sus CSV en [auditorias/4.0/rendimiento/](auditorias/4.0/rendimiento/). Las tres calidades salieron con código 0 contra los topes nuevos. No se midió en Windows ni en un equipo modesto.

- **Lo que pesaba era el dibujo de la tarde.** Con el sol y el foco de la caja proyectando a la vez, el salón costaba 1.700 llamadas y la llegada 2.126, contra 721 del salón de noche.
- **Fundido de piezas quietas** (regla 12): 454 piezas en 113 mallas, sin cambiar la imagen. En Alta, `portada` 1.101 → 788, `shop` 721 → 592, `tarde_shop` 1.700 → 1.307, `tarde_llegada` 2.126 → 1.594.
- **Media proyecta una sombra a la vez** (regla 14): `tarde_shop` 1.695 → 922 llamadas y 6,3 → 4,2 ms de cuadro medio; `tarde_llegada` 2.121 → 1.195 y 8,3 → 5,0 ms.
- **Baja y Mínima cortan lo chico de adentro a 15 y 13,5 m**: `portada` en Baja, 1.090 → 617 llamadas y 3,6 → 2,6 ms.
- **Los scripts** son 65 funciones por cuadro y unos 550 µs a 60 cuadros por segundo; casi no cambiaron (−3 %). Pesan la animación de la gente y la del perro.
- **El precalentado** ahora dibuja lo de adentro del shop aunque la carga agarre a Nico lejos, y cada ánimo con las sombras del perfil. El salto de la tarde a la noche en Baja pasó de 36 a 9 ms.

Topes vigentes (`PRESUPUESTO`: p95 en ms · llamadas · peor cuadro en ms) y lo medido en Alta:

| Vista | Tope | Alta: p95 · llamadas |
|---|---|---:|
| `portada` | 12 · 900 · 40 | 4,5 · 788 |
| `shop` | 10 · 700 · 40 | 4,9 · 592 |
| `gondolas` | 10 · 450 · 40 | 3,6 · 344 |
| `bano` | 10 · 650 · 40 | 4,8 · 531 |
| `monitor` | 10 · 800 · 40 | 4,5 · 518 |
| `tarde_shop` | 12 · 1.500 · 40 | 8,3 · 1.307 |
| `tarde_llegada` | 12 · 1.800 · 40 | 9,2 · 1.594 |
| `corte_shop`, `apagon_shop` | 10 · 650 · 40 | 4,7 · 518 y 555 |
| `claro` | 10 · 600 · 40 | 4,9 · 512 |
| `apagon_playon`, `apagon_deposito` | 10 · 500 y 450 · 40 | 4,1 y 3,5 · 389 y 336 |
| `playon`, `deposito`, `niebla_playon` | 10 · 400 · 40 | 3,1 · 216, 272 y 219 |
| `gomeria`, `campo`, `pueblo`, `generador`, `sendero`, `tajamar` | 10 · 300 · 40 | 3,3 · 150 o menos |

## Resultados locales de la 4.0 con los extras (aspecto, equipo y música)

Mac M4 Pro, con `caffeinate -d` y la ventana a la vista, el 19/12/2026, con otros procesos corriendo (carga entre 1,3 y 3,5): [extras_alta.csv](auditorias/4.0/extras_alta.csv) y [extras_baja.csv](auditorias/4.0/extras_baja.csv), con un cuadro de cada vista de la campaña en [auditorias/4.0/extras_vistas/](auditorias/4.0/extras_vistas/). Baja salió con código 0. Alta, con un solo exceso: `portada`, 1.101 llamadas de dibujo contra 1.100; el tope pasó a 1.105 (la capa de aspecto son dos llamadas en toda vista y la portada ya estaba en 1.099). No se corrió `medir_tirones.gd` ni se midió en Windows o en un equipo modesto.

- **La capa de aspecto** suma entre 0 y 1 ms de p95 en Alta (casi 3 en `tarde_shop`, que sigue sin tope) y nada medible en Baja, donde no lleva velo ni conos. Tabla completa, por vista, en [ASPECTO-4.0.md](diseno/ASPECTO-4.0.md#costo-medido).
- **Entradas de tramo.** La peor sigue siendo `sab_apagon/cruza` (41,8 ms en Alta, 43,8 en Baja; tope 50). Recién unida, la capa hacía pasar el tope a cuatro entradas (`mar_surtidor/armario`, 102,6 ms): el velo compilaba una variante por cada combinación de tipos de luz prendidos, porque en Compatibility hasta un material sin luz compila según qué luces tocan su malla, y al velo, que no se recorta, lo tocaban todas. Ahora sus mallas van en capas de dibujo que ninguna luz alumbra y quedó en 19,5 ms.
- **Los ajustes según el equipo** no cuestan nada medible: deciden una vez y, con la resolución dinámica, miran un promedio por segundo.
- **La música** no dibuja nada. Carga 11 MB de bucles al armar el mundo; la carga hasta el título pasó de 6,0 a 6,5 s entre la capa de aspecto y la música, sin separar cuánto es de cada una.

## Resultados locales de la 4.0 (cierre de «Ahora no»)

Mac M4 Pro, enchufada, con `caffeinate -d`, la ventana a la vista y ningún otro Godot corriendo. Las cuatro corridas salieron con código 0: [cierre_alta.csv](auditorias/4.0/cierre_alta.csv), [cierre_baja.csv](auditorias/4.0/cierre_baja.csv), [cierre_tirones_alta.csv](auditorias/4.0/cierre_tirones_alta.csv) y [cierre_tirones_baja.csv](auditorias/4.0/cierre_tirones_baja.csv). Un cuadro de cada vista de la campaña, tal como se midió, está en [auditorias/4.0/cierre_vistas/](auditorias/4.0/cierre_vistas/). No se midió en Windows ni en un equipo modesto.

**Lo que se encontró midiendo, y cambia cómo leer las mediciones anteriores de la 4.0.**

- **Las etapas se estaban midiendo a ciegas.** La medición entra por Empezar, como quien juega, y desde que el martes tiene su apertura (el relato y el plano fijo de la casa) el primer salto del barrido caía en medio del plano: la cámara de la casa quedaba como la que dibuja y las 81 filas medían un decorado de treinta llamadas. Daban 2 o 3 ms todas. Ahora la apertura se pasa con la tecla y una corrida sin la cámara de Nico sale inválida. Los «peores cuadros de entrada» anotados por los paquetes con `medir_rendimiento.gd` antes de este cierre no valen.
- **El monitor compilaba con el piso espejado.** En Alta, la primera vez que una cámara de seguridad pedía un cuadro con el reflejo de los charcos puesto congelaba 58 a 61 ms: el viernes, cuando el monitor vuelve de la Cámara 2 al playón. `luces.preparar_vistas()` ahora hace ese cuadro detrás de la carga: quedó en 9 ms.
- **El primer relámpago de Explorar.** Ese modo no pasa por el director ni por sus ánimos de luz: el primer rayo compilaba en pleno paseo, 150 a 230 ms en la vista que tocara (es el cuadro suelto en `pueblo`, `gomeria` o `campo` que varias corridas anotaron). Explorar ahora lo precalienta detrás de su carga (`cercania.recorrer_rayo`): 2 a 6 ms.
- **Desde el fondo se dibujaba la estación entera.** Parado en el claro y mirando hacia la estación, 1.218 llamadas de dibujo de cosas que tapa una pared. Con la cámara 24 m al sur, lo que está bajo techo y lo suelto lejano dejan de dibujarse (capas de dibujo, sin tocar `visible`): 566.

**Vistas** (p95 en ms · llamadas de dibujo · peor cuadro en ms). Las de arriba son de Explorar, de noche; las de abajo, de la campaña, cada una sobre su tramo y con las linternas que le tocan.

| Vista | Alta p95 | Alta llamadas | Alta peor | Baja p95 | Baja llamadas | Baja peor | Tope |
|---|---:|---:|---:|---:|---:|---:|---|
| `portada` | 4,8 | 1.099 | 5,9 | 4,4 | 1.090 | 5,8 | 12 · 1.100 · 40 |
| `shop` | 4,5 | 717 | 6,1 | 3,5 | 697 | 5,1 | 10 · 900 · 40 |
| `gondolas` | 3,7 | 384 | 4,3 | 2,9 | 375 | 3,4 | 10 · 900 · 40 |
| `playon` | 3,2 | 225 | 3,8 | 2,2 | 146 | 2,7 | 10 · 600 · 40 |
| `deposito` | 3,3 | 294 | 4,1 | 2,3 | 182 | 2,9 | 10 · 600 · 40 |
| `bano` | 4,5 | 701 | 5,5 | 3,5 | 693 | 4,3 | 10 · 900 · 40 |
| `gomeria` | 2,6 | 179 | 3,3 | 2,1 | 168 | 2,6 | 10 · 600 · 40 |
| `campo` | 2,4 | 63 | 3,5 | 1,8 | 54 | 2,6 | 10 · 600 · 40 |
| `pueblo` | 2,7 | 147 | 3,5 | 2,0 | 113 | 3,1 | 10 · 600 · 40 |
| `monitor` | 4,2 | 594 | 17,2 | 3,4 | 545 | 18,6 | 10 · 900 · 40 |
| `niebla_playon` | 3,3 | 228 | 4,2 | 2,3 | 160 | 3,4 | 10 · 600 · 40 |
| `corte_shop` | 4,1 | 634 | 4,8 | 3,5 | 618 | 4,4 | 10 · 900 · 40 |
| `generador` | 2,4 | 75 | 3,4 | 1,8 | 74 | 2,8 | 10 · 600 · 40 |
| `sendero` | 2,5 | 102 | 3,2 | 2,0 | 96 | 2,5 | 10 · 600 · 40 |
| `claro` | 4,1 | 566 | 5,6 | 3,1 | 449 | 3,7 | 10 · 600 · 40 |
| `apagon_shop` | 4,3 | 673 | 5,0 | 3,6 | 657 | 4,1 | 10 · 800 · 40 |
| `apagon_playon` | 3,3 | 410 | 4,0 | 2,9 | 401 | 3,4 | 10 · 600 · 40 |
| `apagon_deposito` | 3,5 | 359 | 4,2 | 2,5 | 243 | 3,0 | 10 · 600 · 40 |
| `tajamar` | 2,5 | 71 | 3,2 | 2,0 | 58 | 2,4 | 10 · 600 · 40 |
| `tarde_shop` | 6,4 | 1.671 | 9,7 | 3,9 | 702 | 4,9 | sin tope |
| `tarde_llegada` | 8,5 | 2.118 | 9,7 | 4,9 | 984 | 5,8 | sin tope |

`claro` queda a 34 llamadas del tope en Alta. Las dos de la tarde son nuevas y no tienen tope: todos los días empiezan a las 18:00 con el sol y sus sombras, y en Alta eso es más del doble de llamadas que la misma caja de noche. Es lo más caro de la campaña y nunca se había medido: hay que ponerle tope y bajarlo en la versión que sigue.

**Entradas de tramo y cargas.** Peor cuadro del segundo que sigue a entrar a cada una de las 81 filas del panel, con cada día abierto por el director.

| | Alta | Baja | Tope |
|---|---:|---:|---:|
| Peor entrada de tramo | 40,4 ms (`sab_apagon/cruza`) | 41,6 ms (`sab_apagon/cruza`) | 50 |
| Siguientes | 32,3 (`mie_noche/tapar`), 28,2 (`sab_final/huida`), 23,2 (`mie_perro/tranquera`), 22,6 (`jue_noticia/tele`) | 33,5 (`mie_noche/tapar`), 20,9 (`mar_ventanilla/bandeja`) | 50 |
| Carga de día, miércoles a viernes | 4 ms | 4 ms | 1.500 |
| Carga de día, sábado (con sus ánimos del apagón) | 492 ms, peor cuadro 137 | 4 ms, peor cuadro 47 | 1.500 |
| Peor tirón de `medir_tirones.gd` (dos pasadas) | 40,3 ms | 42,9 ms | 60 |
| Primer relámpago en Explorar | 4,2 ms | 3,1 ms | 60 |
| Salto de la tarde a la noche | 11,2 ms | 39,0 ms | 60 |
| Empezar | 4,9 s, peor cuadro 251 ms | 4,4 s, peor cuadro 278 ms | — |

Los cinco peores son todos dibujo, en el primer cuadro en que aparece algo (la linterna de Julián cruzando la ruta, la pala, el plano de HUIR, la tele): compilación que el recorrido de Empezar no alcanza a ver. En una placa de Windows que compile más lento pueden pasar los 50 ms. `medir_tirones.gd` salta de fila en fila sin pasar por la placa de cada día, así que antes de las del sábado recorre sus ánimos como lo haría la placa (sin eso, `sab_deposito/puerta` da 175 ms y `sab_tajamar/arena`, 77).

## Resultados locales de la 3.0 (cierre)

Al cerrar la integración, `climax_caja` y `climax_espera` pasaban el tope de 900 llamadas de dibujo (901 y 902). La mercadería repuesta pasó a una malla por lugar del estante y quedaron en 855 y 858. La medición de ese cierre ([cierre_alta_bateria.csv](auditorias/3.0/cierre_alta_bateria.csv)) se hizo con la Mac a batería y en bajo consumo: los tiempos salen entre 1,3 y 1,7 veces más largos que en [integracion_c_alta.csv](auditorias/3.0/integracion_c_alta.csv) y dos topes de tiempo se pasan (`regreso`, 60,7 ms; salto a las 03:12, 82 ms). No sirve para comparar tiempos. Lo que falta medir está en [PENDIENTES.md](auditorias/3.0/PENDIENTES.md).

Para que una medición valga: la Mac enchufada, la pantalla despierta (`caffeinate -d` mientras corre) y la ventana a la vista. Si la ventana queda tapada o la pantalla se apaga, el juego deja de dibujar y la corrida se cuelga hasta que la corta el `alarm`.

## Resultados locales de la 3.0 (pueblo)

Con el caserío (casas de enfrente, carteles, campanario, caminos, monte y sierras en el cielo), Mac M4 Pro, mismas condiciones que abajo, `medir_rendimiento.gd --presupuesto`. CSV en [auditorias/3.0](auditorias/3.0/) (`pueblo_alta`, `pueblo_baja`).

| | Integración Alta | Pueblo Alta | Pueblo Baja |
| --- | ---: | ---: | ---: |
| Vista `campo` (p95 · peor) | — | 3,28 · 6,6 ms | 2,54 · 5,4 ms |
| Vista `pueblo` (p95 · peor) | 6,65 · 10,4 ms | 3,91 · 8,0 ms | 3,02 · 6,3 ms |
| Peor cuadro al entrar a una etapa | — | 37,2 ms | 21,5 ms |
| Empezar (total · peor cuadro de la carga) | — | 4,09 s · 227 ms | 4,04 s · 181 ms |

Una primera corrida en Alta, con otros Godot en paralelo, dio un cuadro de 167 ms en la vista `pueblo` (proceso, no dibujo) y no se repitió en la segunda ni en Baja. Conviene mirarlo en la PC de Windows.

## Resultados locales de la 3.0 (rendimiento)

Mac M4 Pro, Godot 4.6.3, OpenGL Compatibility, 1152 × 648, sin vsync, audio simulado, con otros procesos de Godot en paralelo. Los CSV están en [auditorias/3.0](auditorias/3.0/): `antes_*` y `tirones_antes_*` son la 2.9.0; `antes_con_empezar_alta` es la 2.9.0 medida ya con Empezar; `despues_*` y `tirones_despues_*`, esta rama. Falta Windows nativo.

| Momento (peor cuadro) | 2.9.0 Alta | 3.0 Alta | 2.9.0 Baja | 3.0 Baja |
| --- | ---: | ---: | ---: | ---: |
| Saltos de etapa sobre 50 ms (con Empezar) | 1 de 21 | 0 de 21 | — | 0 de 21 |
| Saltos de etapa sobre 50 ms (desde la portada, como la 2.9.0) | 8 de 21 | — | 11 de 21 | — |
| Subir a la bici de noche | 21 ms | 9 ms | 151 ms | 6 ms |
| Peor tramo en bici de noche (playón → cabina → remís) | 93 ms | 22 ms | 288 ms | 35 ms |
| Primer relámpago en la estación | 22 ms | 21 ms | 18 ms | 16 ms |
| Primer relámpago en el pueblo | 54 ms | 7 ms | 167 ms | 20 ms |
| Salto a las 03:12 | 270 ms (57 con Empezar) | 43 ms | 301 ms | 44 ms |
| Empezar (total · peor cuadro de la carga) | 2,19 s · 219 ms | 4,27 s · 245 ms | — | 3,85 s · 166 ms |

Lo que cambió: el recorrido de miradores de `cercania.gd` detrás de la carga (el arreglo de la lluvia y la bici), la lluvia del playón como sector (no se simula ni se dibuja desde el pueblo), los actores de `personas.gd` animados a 10 Hz a más de 45 m y `medir_rendimiento.gd` midiendo como juega el jugador. El precio es la carga de Empezar y Continuar: unos dos segundos más.

## Resultados locales de la 2.9.0

Pasaron las 62 pruebas funcionales. En los 45 minutos simulados, la memoria estática marcó 210,9 MB tanto al minuto 3 como al 45. El árbol sumó nueve nodos y terminó sin huérfanos.

Godot 4.6.3 en Mac M4 Pro, 1152 × 648, OpenGL Compatibility, audio simulado, GPU sin presentar al escritorio. Una corrida en Alta desde el proyecto y otra en Baja leyendo los recursos del EXE con Godot de macOS. Falta probar Windows nativo. Las corridas tienen distinta caché y origen de recursos, por lo que no permiten atribuir diferencias sólo a la calidad.

| Medición | Alta | Baja |
| --- | ---: | ---: |
| Hasta el título | 8,09 s | 8,55 s |
| Empezar | 3,23 s | 3,11 s |
| Peor cuadro hasta el título | 259 ms | 445 ms |
| Peor cuadro de Empezar | 321 ms | 210 ms |
| Peor cuadro durante el primer relámpago | 12 ms | 33 ms |
| Peor cuadro al subir a la bici de noche | 27 ms | 33 ms |

En el recorrido de fluidez desde Empezar, todos los cuadros de más de 50 ms se concentraron en la carga hasta el título y la preparación de la partida. El ensayo de estrés devolvió código 1. Pasaron las 13 vistas estables, pero 13 de 21 saltos de desarrollo sin preparación superaron los 50 ms. El peor cuadro al saltar a la mañana fue de 799 ms. La transición directa a las 03:12 tardó 573 ms y el rayo cercano de ese ensayo, 286 ms.

## Resultados locales de la 2.8.1

Pasaron las 60 pruebas funcionales y los recorridos gráficos en Alta y Baja. La carga agrupa materiales equivalentes y prepara detrás de la pantalla de carga las combinaciones de iluminación del playón, el auto, la cara de Mariana y la cámara de seguridad. El recorrido comprueba que el sol vuelva y que Mariana y el relámpago queden ocultos al empezar.

Una corrida por configuración con Godot 4.6.3 en Mac M4 Pro, OpenGL Compatibility, 1152 × 648, audio simulado y render sin presentar. Se leyeron los recursos empaquetados en el EXE. La referencia 2.8.0 se repitió en el mismo equipo con registro de rendimiento activo. La caché y el registro pueden afectar los tiempos. Falta medir el ejecutable en Windows.

| Medición | 2.8.0 Alta | 2.8.1 Alta | 2.8.1 Baja |
| --- | ---: | ---: | ---: |
| Hasta el título | 9,42 s | 7,85 s | 8,67 s |
| Peor cuadro hasta el título | 409 ms | 271 ms | 438 ms |
| Empezar | 2,87 s | 3,23 s | 2,91 s |
| Peor cuadro de Empezar | 396 ms | 336 ms | 237 ms |
| Peor cuadro al saltar al Clio | 185 ms | 45 ms | 34 ms |
| Peor cuadro del primer relámpago | 61 ms | 12 ms | 32 ms |
| Peor cuadro al subir a la bici de noche | 54 ms | 28 ms | 31 ms |

**Estrés por atajos de desarrollo.** Las 13 vistas estables quedaron dentro del presupuesto. El ensayo completo devolvió código 1. Al omitir la preparación de Empezar, 14 de 21 saltos superaron 50 ms, con picos de 787 ms en la mañana y 524 ms en el pueblo. El salto a las 03:12 llegó a 552 ms y el relámpago cercano a 281 ms. Hay que medir también las partidas retomadas, que omiten la preparación específica de tormenta.

## Resultados locales de la 2.8

Las 60 pruebas funcionales pasaron, con cuatro recorridos y tres finales. Se detectaron y corrigieron superficies superpuestas, luces fuera de presupuesto y piezas diminutas en los reflejos. La prueba larga de 45 minutos simulados terminó sin huérfanos. Entre los minutos 3 y 45, la memoria estática pasó de 208,5 a 208,7 MB.

Para evaluar el paquete, Godot 4.6.3 de macOS leyó los recursos del EXE de Windows en una Mac M4 Pro. Se usó OpenGL Compatibility a 1152 × 648, con GPU y sin presentar al escritorio. Es una corrida por calidad. La caché y la carga del equipo pueden variar. Falta repetir en Windows nativo.

| Momento | Alta | Baja |
| --- | ---: | ---: |
| Tiempo total al título | 9,34 s | 10,29 s |
| Peor cuadro durante esa carga | 415 ms | 671 ms |
| Tiempo total de Empezar | 3,09 s | 2,88 s |
| Peor cuadro de la cinemática inicial | 123 ms | 116 ms |
| Primera subida a la bici de día | 27 ms | 30 ms |
| Agarrar y soltar el mate dos veces | 24 ms | 13 ms |
| Salto directo al Clio | 256 ms | 125 ms |
| Primer relámpago desde la caja | 145 ms | 30 ms |
| Segundo relámpago desde la caja | 15 ms | 10 ms |
| Primera subida nocturna con el faro | 57 ms | 57 ms |

Los tiempos de arranque y del primer rayo en Alta crecieron frente a la última medición de la 2.7. La siguiente prueba en la PC afectada debe separar el primer uso de cada efecto de los siguientes y conservar el CSV de ambos. La prueba funcional pasa aunque un cuadro demore más del presupuesto.

**Ensayo de estrés en el proyecto.** Las 13 vistas estables pasaron. El comando con `--presupuesto` devolvió código 1. En 13 de los 21 saltos directos de desarrollo se superaron los 50 ms en al menos un cuadro. Los máximos fueron 742 ms al iniciar y 520 ms al entrar al pueblo. También se excedieron los 60 ms en la prueba de pasar de la tarde a las 03:12 de golpe (694 ms) y en el primer rayo cercano de ese ensayo (288 ms). Estos saltos omiten la carga normal de Empezar.

## Resultados locales de la 2.7

Mac M4 Pro con Godot 4.6.3, OpenGL Compatibility, ventana de 1152 × 648, calidad Alta y render sin presentación. Una corrida de la revisión `287f098` y otra con los recursos finales del EXE leídos por Godot para macOS. Los números describen esas corridas. El estado de la caché de shaders no se controló y los resultados pueden cambiar entre equipos o ejecuciones.

| Momento | Peor intervalo anterior | Peor intervalo con los cambios |
|---|---:|---:|
| Carga hasta el título | 1.549 ms | 272 ms |
| Primer segundo del menú | 632 ms | 15 ms |
| Carga al elegir Empezar | 798 ms | 292 ms |
| Primer segundo de la cinemática | 135 ms | 22 ms |
| Primera subida a la bici de día | 106 ms | 19 ms |
| Segunda subida de día | 5,5 ms | 4,6 ms |
| Agarrar y soltar el mate dos veces | 11,2 ms | 12,6 ms |
| Salto directo de la mañana a la visita del Clio | 363 ms | 113 ms |
| Primer relámpago desde la caja | 335 ms | 22 ms |
| Segundo relámpago | 11 ms | 9 ms |
| Primera subida de noche con faro | Sin medición inicial | 51 ms |

**Costo de la preparación.** La espera total hasta el menú pasó de 5,36 a 6,35 s. Empezar pasó de 1,07 a 2,11 s. La ventana recibió más oportunidades de procesar eventos durante la construcción. La lectura del paquete y la presentación real de Windows todavía requieren una prueba nativa. El mate no mostró una mejora medible de tiempo de cuadro pese a la reducción del trabajo de CPU.

**Calidad Baja.** Con el mismo paquete, el primer montaje de día alcanzó 18 ms, el nocturno 52 ms y el primer rayo 20 ms. El pico durante el arranque fue de 424 ms. Bajar la calidad alivió el dibujo sostenido, pero el primer encendido nocturno del faro sigue justo por encima del umbral de 50 ms en ambas calidades.

**Regresión y memoria.** Pasaron los 52 casos de `verificar_demo.py`. En 45 minutos simulados, entre el minuto 3 y el 45 la memoria estática marcó 203,1 MB en ambos puntos, con cero nodos huérfanos. Hubo 16 nodos más y el número de reproductores pasó de 63 a 79. Conviene volver a medir al ampliar el repertorio de sonidos.

**Límites pendientes.** Las 13 vistas estables quedaron dentro del presupuesto local. El ensayo de estrés que entra por el atajo de desarrollo, sin la preparación normal de Empezar, devolvió código 1. Nueve de los 21 saltos superaron 50 ms, con máximos de 493 ms al iniciar y 464 ms en el pueblo. También se pasaron de 60 ms el salto directo a las 03:12 (457 ms) y un rayo desde el playón (209 ms). El ensayo de rendimiento coincidió parcialmente con otras pruebas, por lo que conviene repetirlo en una PC desocupada. El atajo de desarrollo omite desplazamientos, fundidos y tiempo de preparación. El recorrido normal medido tampoco cubre una partida completa.

### Prioridades de la próxima validación

1. **Windows real.** Comparar primer arranque y reapertura, con y sin guardado. Registrar el hardware, el porcentaje donde se frena y si la ventana acepta moverla o cerrarla. Si el tiempo se acumula antes de la primera fila del CSV, perfilar el inicio del proceso y la creación del contexto gráfico.
2. **Noche y pueblo.** Repetir el recorrido normal por el kiosco, la llegada de la tormenta, el faro y los charcos. Perfilar cualquier cuadro por encima de 50 ms antes de sumar más trabajo a la carga. El objetivo de 60 FPS permite 16,7 ms por cuadro.
3. **Imagen y sonido.** Revisar los límites de las sombras en el campo, la legibilidad de los reflejos y la primera reproducción de los truenos con el dispositivo real. Comparar Alta y Baja en la misma PC.
