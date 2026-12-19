# MADRUGADA — contexto para agentes

Juego corto de terror narrativo en primera persona, al estilo Fears to Fathom. Pasa en una estación de servicio de la Ruta Nacional 8, km 662, en El Tala (Córdoba), del martes 14 al sábado 18 de noviembre de 2006. La única campaña es «Ahora no» (4.0): cinco días, seis decisiones y dos finales. El guion es `docs/diseno/CINCO-DIAS.md` y el plan técnico, `docs/diseno/CINCO-DIAS-TECNICO.md`; los dos cuentan toda la historia. Hecho en **Godot 4.6.3** (renderer Compatibility). El flujo de trabajo parte de indicaciones en lenguaje natural. El agente implementa y verifica los cambios.

## Cómo trabajar

- Hablar con el usuario en **español rioplatense**. Identificadores, comentarios y textos del juego también en español.
- **Todo se construye por código**, sin escenas armadas en el editor. Los helpers están en `juego/taller.gd`: `g.box`, `g.cyl`, `g.label`, `g.light`, `g.action` (un Area3D en la capa 2 y el grupo `interactivos`, con meta `id` y `prompt`).
- Estilo GDScript del repo: indentar con tabs, tipos explícitos cuando la inferencia falla (`var x:MeshInstance3D = g.box(...)`) y nombres cortos en castellano.
- **Una pieza que se va a tocar después se guarda.** Con el mundo armado, `turno._fundir_quietos()` (`g.fundir_todo`) junta en una malla las piezas lisas hermanas (`g.box`, `g.cyl` y cualquier malla con un material de `g.material`) de la estación, el playón, los muebles, lo que se agarra y el perro. Si una pieza se va a mover, ocultar, recolorear o liberar por separado, guardala en una variable del script (sola o adentro de un Array o un Dictionary), dale nombre propio, un meta o un grupo, o colgala de un contenedor guardado y operá sobre el contenedor. Una variable local capturada por una lambda no la protege. `TN_FUNDIR_ESTRICTO=1 python3 herramientas/verificar_demo.py --paralelo 6` libera las piezas fundidas en vez de retirarlas: el que las siga usando falla a la vista.
- Respetar el estilo existente antes de escribir algo nuevo.
- Sonidos: se sintetizan en `herramientas/sonidos.mjs` con `node herramientas/sonidos.mjs` y se registran en `GAIN` y `RADIOS` de `juego/audio.gd`. Los de la 4.0 salen de `python3 herramientas/sonidos40.py [id ...]`. Un sonido que todavía no existe se pide con `j.sonido.marcador(id)` y suena como un pip hasta que llegue el WAV: `prueba_sonido` falla si queda alguno.
- Caras: `herramientas/pintar_caras.py` pinta los retratos y `herramientas/caras.py` los alinea a `juego/caras/<id>.png`. Los ids son los de `personas.gd`: `mariana` es Camila (y `mariana_empapada`, la misma cara mojada), `hombre` es Julián y `vec_peaton` es doña Irma. Para verlas: `medicion/capturas_caras.gd` (con ventana).
- Mensajes de commit: en minúscula, en una sola línea.

## Mapa del código (`juego/`)

| Archivo | Qué hace |
|---|---|
| `turno.gd` | Raíz: arma el mundo, las entradas, el rayo de la vista (`blanco`) y la ayuda de pantalla (`pista`). También `a_la_vista(p)` (si alguien puede estar viendo lo que hay en `p`: para bajarle el ritmo a una animación, nunca para decidir algo de la historia), `_fundir_quietos()` y lo que cada perfil apaga además de la calidad (`repartir_sombras`, `_detallar`). |
| `dias.gd`, `dia.gd`, `tramos.gd` | El director de «Ahora no» (queda en `j.desvio`, el nombre que ya usaban los sistemas): los 24 tramos de `tramos.gd`, el paso en curso, el reloj, los cierres de día, el guardado (`.dias`) y `reponer()`, que arma el mundo desde `datos`. `dia.gd` es lo común a los cinco días: pasos con tope, pista, empujón y `saltar()`. |
| `dia_martes.gd` … `dia_sabado.gd` | Un día cada uno: sus pasos, sus charlas, sus prompts, su cierre y su hoja de la libreta. Las claves que viajan por nombre van en `dia_<día>_datos.gd`. Todo paso termina solo (pista a los 100 s, empujón, resolución); lo único que espera es la elección del final. |
| `conciencia.gd` | Las seis decisiones (`DECISIONES`, con su omisión) y `enfrenta()`: no es un contador, se deriva de `datos.decisiones`. Gradúa qué puede decir Nico al entregarse. |
| `finales.gd`, `plano_final.gd` | La captura en el paredón, la elección (nunca tachada), ENTREGARSE con su confesión y HUIR con sus tres golpes, los planos fijos, las tarjetas y la pantalla de cierre. El final borra la partida. |
| `sustos.gd` | El registro `datos.sustos` (`anotar(id, capa)`): `real`, `culpa` o `mundo`. Las dos primeras nunca caen en el mismo minuto (`prueba_sustos`). |
| `corriente.gd`, `generador.gd` | El dueño único de la corriente (`red`, `corte`, `apagon`, `generador`; `cortar`, `volver`, `parpadear`, `vestir`) y el generador de la casilla con el pilar. |
| `tele.gd`, `cosas_nico.gd` | La tele del shop con sus placas y el boletín; lo de Nico: la mochila, el armario, el auto con el baúl y la pala, el teléfono de ella. |
| `episodio.gd` | Portada, reloj, diálogos y telemetría compartidos con la exploración. |
| `tareas.gd` | Lista del turno de Sergio: basura, trapear, reponer, playón, baño y tanques, la de la tormenta del martes y la de cierre de cada noche. |
| `objetos.gd` | Unos 50 objetos que se agarran, se inspeccionan y se revolean (RigidBody3D, capa 4). Las herramientas usan la meta `pose`. |
| `linterna.gd` | La linterna grande de Nico (un objeto con meta `pose` y `trama`, foco de 14 m sin sombra, pilas; se prende con la tecla de tomar) y la de Julián (`Linterna.colgar`, con cono a la vista). `Linterna.alumbra(foco, punto)` es la regla del haz: en el cono y sin nada sólido en el medio (capa 1 y capa 64, las «tapas de vista» del fondo). |
| `persecucion.gd`, `persecucion_arenas.gd` | La persecución del sábado por tramos guionados: un grafo chico por arena (estación, depósito, sendero, tajamar), la línea de tiempo de Julián, percepción (`PERCEPCION`), agarres, trancas y captura. La arranca el día con `j.persecucion.empezar(datos.sab_arena)`. Pruebas: `prueba_persecucion` (cinco jugadores automáticos) y `prueba_persecucion_azar`. Medición con ventana: `medicion/medir_linterna.gd`. |
| `mate.gd` | El ritual completo del mate: pava, anafe, termo, yerba y bombilla. |
| `personas.gd` | Sergio, Julián (`hombre`), Camila (`mariana`, con `variante()` seca o empapada), el camionero y la gente del pueblo (doña Irma es `vec_peaton`): rigs, caminata, mirada, gestos y caras de foto. |
| `culpa.gd` | Camila como la percibe Nico: sólo en la capa de dibujo 9, que tienen las cámaras de Nico y ninguna otra. No toca el mundo (`prueba_culpa`). La dispara el día: `aparecer`, `desaparecer`, `decir`, `pisadas`. |
| `acecho.gd` | Lo real de Julián: el auto gris (`banquina`, `guinada`), el `flash` (con `preparar_flash` antes) y los rastros (`dejar`, `rastro`, `retirar`), que van al guardado en `datos.acecho`. |
| `conversacion.gd` | Cámara de las charlas, con barras de cine y encuadre. |
| `titulo.gd` | Seis planos de portada, cámara independiente y transición al jugador. Requiere prueba con ventana. |
| `pantallas.gd` | Portada, aviso de contenido en dos niveles, diálogos con texto letra por letra, respuestas tachadas y la elección del final (`dialogo(…, tachadas, final)`, `tachar`, `decisivo`), relato con placa de día y pantalla de cierre de cada final. |
| `hud.gd` | Avisos en cola con prioridad (`aviso`, `libre`), ayuda que calla lo aprendido (`ayuda`, `conoce`, `usado`), atajo, pausa, papeles (`leer`) y rótulos de sonido (`rotular`). |
| `celular.gd`, `bandeja.gd`, `bandeja_datos.gd`, `llamadas.gd` | El Nokio. El aparato arranca apagado (`prender`, `agendar`, `ensenar`, `presentar(fila, modo)`, `animar_borrador`, `llamar`). `celular.gd` lleva el modo y las teclas y no dibuja: pinta el cristal con `pintar()` sólo cuando algo cambia. `bandeja.gd` es el modelo de los mensajes con id estable (`llegar`, `marcar`, `responder`, `sin_leer`, `cami_estado`) y queda en `j.desvio.bandeja`. `llamadas.gd` hace sonar el Nokio y el fijo (`llamar`, `atender`, `colgar`, `callar`) y queda en `j.desvio.llamadas`. Cada día agrega sus filas a las tablas de `bandeja_datos.gd` (`SMS`, `LLAMADAS`) y hace entrar sus mensajes con `bandeja.llegar(id)`. |
| `nokio_carcasa.gd`, `nokio_lcd.gd`, `nokio_pantallas.gd`, `nokio_fuente.gd` | El aspecto del Nokio: el cuerpo con su teclado (`apretar(id)`, `tecla_en(p)`), el cristal de 96 × 65 puntos con su sombreador, una función por pantalla (`Pant.reposo`, `menu`, `lista`, `leer`, `escribir`, `borrador`, `aviso`, `llamada`, `vibora`) y la letra de puntos. Una pantalla nueva se agrega en `nokio_pantallas.gd` y se llama desde `celular.pintar()`. Una etiqueta que no entra en el renglón de las teclas lleva su forma corta en `textos.md` (`movi.*_corta`). Guía: `docs/diseno/NOKIO-ASPECTO.md`. Capturas: `medicion/capturas_telefono.gd`; costo: `medicion/medir_telefono.gd`. |
| `lectura.gd` | La hoja de lectura del Nokio, a pantalla completa y con la letra de Ajustes: el hilo de Cami con su marca de avance y el mensaje de voz letra por letra. La abre `hud.leer(título, texto, null, opciones)`. |
| `ajustes.gd`, `nico.gd` | Ajustes en cinco fichas (Sonido, Imagen, Equipo, Controles y Texto) guardados en `ajustes.cfg` (con el conteo de ayudas en `[uso]`). `nico.traducir()` convierte las teclas reasignadas en las de fábrica antes de que las lea `turno.gd`. |
| `equipo.gd` | Ajustes según el hardware (`j.ajustes.equipo`): mira qué máquina es, la mide detrás de la primera carga y elige calidad (Automática), escala de la vista, tope de cuadros y resolución dinámica. `aplicar()` es el único lugar donde se decide cómo se dibuja; `PERFILES` (Alta, Media, Baja, Mínima) dice qué lleva cada uno, también de la capa de aspecto (clave `aspecto`), si proyecta una sola luz con sombra a la vez (`una_sombra`: de Media para abajo) y a cuántos metros deja de dibujarse lo chico de adentro (`detalle`: Baja y Mínima). Otra capa lee `vigente()` y achica la vista con `factor()`, nunca escribiendo `j.vista.size`. Prueba: `prueba_equipo`; medición con ventana: `medicion/medir_equipo.gd`. |
| `audio.gd` | Buses, sonidos con posición y voces. |
| `musica.gd` | La música adaptativa (`j.musica`, bus Musica): `tension(nivel, segundos)`, `persecucion(estado)`, `pieza(id)`, `callar(segundos)`, `vedar(bool)` y `sonando()`. Sube después de lo que pasó, nunca antes; la veda de una aparición de culpa y el silencio del campo ganan sobre todo; se llama por evento, protegida con `if j.get("musica")`. Qué pide cada momento del guion y cómo quedó conectada: `docs/diseno/MUSICA-4.0.md`. La sintetiza `node herramientas/musica.mjs`. Pruebas: `prueba_musica`, `prueba_musica_persecucion` y `prueba_musica_dias`. |
| `edificio.gd`, `interior.gd`, `playa.gd` | Shop, depósito, baño, playón y ruta. |
| `pruebas/`, `medicion/` | Pruebas, mediciones y capturas de revisión. |
| `dev.gd`, `escenas_dev.gd` | Panel de desarrollo (F1). Escenas muestra de a un día las filas de `dias_dev.gd`; Trama, las decisiones, lo tachado en la confesión y los botones para forzar un susto, la corriente o la persecución. Además Mundo, Registro, Mate, Tareas e Inquietud. |
| `medicion/dias_dev.gd` | Las filas del panel (una por paso, `ESCENAS`), sus sitios (`PUNTOS`), los perfiles de decisiones y `iniciar()`, que salta llenando `datos` con `saltar()` de cada día. |
| `cercania.gd` | Sectores y actores por distancia, el precalentado de luces de Empezar (`MIRADORES`, `ANIMOS`), el de cada día detrás de su placa (`recorrer_dia`), el del relámpago en Explorar y el interior de la estación, que no se dibuja desde el fondo. |
| `registro.gd` | Contadores locales para ritmo.csv. Resumen con `python3 herramientas/ritmo.py`. |
| `inquietud.gd` | Microeventos de la hora muerta (la F-100 que pasa dos veces, la radio, la luz del baño, el reflejo…), una vez por partida y fuera de la vista. |
| `utileria.gd` | Lo que parece usable y no es de ningún sistema: teclas de luz, cajones, inodoro, café, puertas del paraje. |
| `fondo.gd`, `tajamar.gd` | El fondo de «Ahora no»: la tranquerita, el sendero, la huella vieja, el tala caído, el claro (tres tierras) y las coberturas con sombra y capa 64; el tajamar con su paredón, el agua que frena y el celular al pie. El piso, los bordes y `cerco()` son de `afueras.gd`; el rastro, el collar y la soga de Chiquito, de `perro.gd`; doña Irma, de `rutinas.gd`. |
| `luces.gd` | Glow, curva de tono, neón de la vidriera, charcos con reflejo plano y brillo de vidrios; sigue la calidad de Ajustes. |
| `aspecto.gd`, `aspecto_aire.gd`, `aspecto_filtro.gd`, `aspecto_superficies.gd` | La capa de aspecto: el velo (oclusión, mugre y bruma por profundidad), los conos de luz y las motas, el recorte de lo que se tiene en la mano, el contraluz de quien está enfrente y el revelado final, uno por look (Retro de fábrica: una cámara de cinta; Sobrio, Cinta y Consola; Ajustes → Imagen, con su barra de intensidad). Qué se prende lo dice el perfil de `equipo.gd`. No suma luces ni usa capas ajenas: sus mallas van en capas de dibujo propias que ninguna luz toca, para que no compilen variantes en pleno juego. Guía, costo y ganchos: `docs/diseno/ASPECTO-4.0.md`. Prueba: `prueba_aspecto`; capturas: `medicion/capturas_aspecto.gd`. Con `-- --sin-aspecto` queda inerte. |
| `copy.gd`, `copy/textos.md` | Todo el texto que ve el jugador (ver **Copy**). |

Capas de colisión: 1 escenario, 2 áreas de uso, 4 objetos sueltos, 16 Nico, 32 vidrios rotos, 64 tapas de vista (las coberturas del fondo: cortan el haz de una linterna, no frenan).

Capas de dibujo: 1 todo, 6 a 8 y 10 la capa de aspecto (el velo, los conos, las motas y sus muestras de carga: ninguna luz del mundo las alumbra, `aspecto_aire.gd` se las saca de la máscara a cada luz que entra al árbol), 9 la culpa (Camila: sólo `turno.camaras_de_nico()`), 11 el espejo de los charcos, 13 a 17 las caras con relleno, 18 a 20 depósito, baño y gomería.

## Pruebas (desde la raíz, en macOS)

Ejecutar `python3 herramientas/verificar_demo.py`. Para un día, `--solo prueba_martes` (o `prueba_miercoles`, `prueba_jueves`, `prueba_viernes`, `prueba_sabado`); para los finales y los saltos de F1, `--solo prueba_finales prueba_dias_dev_sabado`; para el que no sabe qué hacer, `prueba_despistado`; para el fundido de piezas, la regla de «a la vista» y lo que apaga cada perfil, `prueba_rendimiento`. Revisar también los registros por errores de Godot. Ninguna prueba queda «pendiente».

**En paralelo.** `python3 herramientas/verificar_demo.py --paralelo 6` corre seis pruebas a la vez, las largas primero, con el mismo código de salida y los mismos `<nombre>.log` (en la Mac de 12 núcleos, a batería y con otros Godot corriendo: 73 s contra 354 s la batería de la 3.0, sin inestables). Cada proceso lleva un `HOME` temporal, así que `user://` (guardados, `ajustes.cfg`, `ritmo.csv`) es propio y arranca vacío. Si a `juego/.godot/imported` le falta algo o una fuente cambió, importa una sola vez antes de repartir (también de a una). La que falla acompañada se repite sola al final: si pasa queda aparte como «inestable bajo carga» (primer registro en `<nombre>.paralelo.log`) y no cuenta como fallo. La que no tolera compañía o necesita ventana se anota con su motivo en `SOLAS`, al principio del script. Sin la opción corre de a una sobre la carpeta de datos de siempre. Mediciones en [docs/Pruebas.md](docs/Pruebas.md).

**Rendimiento (presupuesto vigilado, en cada versión).** Con ventana, sin vsync y sin tapar la ventana:

```
caffeinate -d perl -e 'alarm shift; exec @ARGV' 900 "./Jugar El Desvío.command" --windowed --always-on-top --resolution 1152x648 --audio-driver Dummy --script res://medicion/medir_rendimiento.gd -- --presupuesto --csv /tmp/rendimiento.csv
```

Sale con código 1 si una vista pasa sus topes (`PRESUPUESTO`: p95, llamadas de dibujo y peor cuadro), si un tirón pasa `TIRON_MAX` o si el peor cuadro del segundo que sigue a la entrada a una fila del panel pasa `ETAPA_MAX`. La carga de un día (la marca `carga_dia` del árbol, que pone `dias._abrir_dia()`) se mide aparte contra `CARGA_DIA_MAX`. Pasa la apertura del martes con la tecla, abre cada día por el director (`_abrir_dia`, con sus ánimos de luz detrás de la placa) y barre sus filas desde una carga limpia: lo que compila un sombreador en pleno juego aparece ahí, con el cuadro partido en juego y dibujo. Después mide las vistas de Explorar sobre un turno recargado y las de la campaña (`vistas_de_la_campana`) sobre sus tramos. Si la cámara que dibuja no es la de Nico, la medición se declara inválida. `medicion/medir_tirones.gd` hace el mismo barrido en dos pasadas y sale con 1 sobre 60 ms. Para saber dónde se va el tiempo antes de tocar nada: `medicion/perfil_cpu.gd` (qué `_process`, `_physics_process` y `avanzar()` corren en cada cuadro y cuánto tarda cada uno, tramo por tramo) y `medicion/perfil_dibujo.gd` (de qué sistema y de qué clase son las llamadas de dibujo de cada vista; `--sombras` dice cuánto pone cada luz con sombra y `--fotos <carpeta>` guarda un cuadro por vista para comparar dos corridas). La auditoría de la 4.0, con el antes y el después: [docs/auditorias/4.0/RENDIMIENTO.md](docs/auditorias/4.0/RENDIMIENTO.md). `--calidad Baja` (o `--msaa 0 --escala .75`) simula un equipo modesto. Usa un `ajustes.cfg` propio. Guardá el CSV de cada versión para comparar.

Un material que aparece recién en pleno juego (no está en el árbol al cargar, ni siquiera oculto) se anota al crearlo con `g.precalentar(material)` (y la malla si es una MultiMesh): `turno.precalentar()` lo dibuja durante la carga junto con todo lo demás. En Compatibility un material compila una variante por cada combinación de tipos de luz (lámpara, foco) que tocan la malla donde se dibuja, aunque no reciba luz: algo que se dibuja encima de mallas ajenas (`material_overlay`) o que nunca se recorta tiene que compilar sus combinaciones en la carga, como hace `aspecto_aire.gd`.

La versión que usan el HUD y el panel sale de `config/version` en `project.godot`. Mantenela sincronizada con el preset de macOS.

## Copy

Diálogos, avisos, pensamientos de Nico, prompts de [E], lista de Sergio, relato, pantallas, carteles 3D, papeles, ajustes y pausa salen de `juego/copy/textos.md`. La introducción está en la clave prologo.relato_nico. El índice se genera automáticamente.

- Formato: la clave va entre comillas invertidas, sola en una línea (`` `prologo.relato_nico` ``). El texto sigue abajo hasta la próxima clave o el próximo título `#`. Las líneas que empiezan con `>` son notas (quién habla) y no se muestran. Los saltos de línea se respetan.
- En el código: `Copy.t("clave")` o, con variables, `Copy.t("lista.titulo",{"hora":hora})`, y en el texto `{hora}`. Cada script que lo usa lleva `const Copy = preload("res://copy.gd")` debajo del `extends`. Un `const` que arma textos pasa a `var`, porque `Copy.t` no es una expresión constante.
- Teclas: ningún texto escribe una letra de control. Se usan las variables globales `{tecla_usar}`, `{tecla_tomar}`, `{tecla_dejar}`, `{tecla_inspeccionar}`, `{tecla_girar}`, `{tecla_enderezar}`, `{tecla_correr}`, `{tecla_celular}`, `{tecla_ronda}` y `{tecla_caminar}`: las completa `Copy.t` solo con lo que eligió quien juega (las publica `nico.publicar()`), así que la llamada no las pasa. El formato de una ayuda es `[tecla]  Verbo`; en el código, `hud.tecla("usar") + texto`.
- Usá claves descriptivas como `miercoles.irma_pide`. Ordená el guion según las horas de `tramos.gd`. Agrupá cada pregunta con su respuesta y explicá las variantes con notas. Evitá números de versión o de paso en las claves.
- Un texto nuevo se agrega en su sección de `textos.md` y se usa con `Copy.t`. Si el código compara con un texto visible (`junto==Copy.t("tareas.accion.reponer")`), las dos puntas usan la misma clave.
- Validar: `python3 herramientas/copy.py` falla con claves usadas sin definir, claves sin uso (salvo las de `SIN_USO_PERMITIDAS`, que hoy está vacía), variables que no cierran y literales visibles que quedaron en el código (`--sueltos` lista todos los sospechosos), y regenera `juego/copy/INDICE.md` con cada clave → `juego/copy/textos.md:línea` y los `juego/archivo.gd:línea` donde se usa. `prueba_copy.gd` hace lo mismo dentro de Godot y arranca el juego para ver que no falte ninguna clave.
- Quedan en el código a propósito: los nombres de productos de `marcas.gd` (los genera `herramientas/etiquetas.py`), los ids que también se ven (`alfajores`, `galletitas` y `gaseosas` en las cajas, `Chico`, `Normal`, `Grande` y `Muy grande` como valor guardado de la letra), las teclas `OK` y `Borrar` del celular como señal, y el formato fijo de pantalla (`"[%s]  "` con la tecla asignada, que arma `hud.tecla()`, casillas `[ x ]`, separadores `  ·  `, `--:--`, `LMMJVSD` del almanaque). El panel F1 y las pruebas no pasan por el guion.
- El export lleva el archivo por `include_filter` en `juego/export_presets.cfg`.

## Exportar

Las plantillas de Godot 4.6.3 van en `~/Library/Application Support/Godot/export_templates/4.6.3.stable/`. Los presets están en `juego/export_presets.cfg`.

```
/Applications/Godot.app/Contents/MacOS/Godot --headless --path juego --export-release "Windows" "../exportar/El Desvío.exe"
/Applications/Godot.app/Contents/MacOS/Godot --headless --path juego --export-release "macOS" "../exportar/El Desvío.app"
```

El ZIP para Windows se publica en `distribucion/`. Ver `docs/windows/Desarrollo.md`.

## Formato

`.gdformatrc` (gdtoolkit 4.5, tabs, 120 columnas) y `.editorconfig` en la raíz. Para reformatear y verificar:

```
python3 -m venv .venv_gd && .venv_gd/bin/pip install "gdtoolkit==4.5.0"
.venv_gd/bin/gdformat juego/
.venv_gd/bin/gdformat --check juego/
python3 herramientas/copy.py
```

`copy.py` regenera `juego/copy/INDICE.md`, que guarda números de línea. Una lambda de una línea con `if`/`for` adentro (`func(): if x: y`) no la parsea gdtoolkit: escribirla en varias líneas. Una lambda con `;` dentro de una llamada, sacarla a una `var` antes.

## Diseño

Consultá el [índice de documentación](docs/README.md) para las referencias de ambientación y las [pruebas de «Ahora no»](docs/Pruebas.md) para los recorridos con spoilers.

Principios del juego: horror de lo cotidiano y **sin nada sobrenatural**, pistas que se pueden perder y nada de marcadores de objetivo en el clímax. La lista de Sergio es un papel dentro del mundo, no un HUD.

La historia es cruda (un femicidio; Nico es el culpable) y se cuenta sin suavizarla ni volverla morbosa. Tres reglas que no se negocian:

- **Camila es percepción de culpa, no un fantasma.** Lo que ve Nico no es ella. No toca el mundo, no deja rastro que otro confirme, ninguna cámara ajena la dibuja (capa 9, `culpa.gd`) y sólo dice dos frases que Nico ya le leyó o le oyó. Si algo del mundo cambia cerca de ella, tiene dueño mundano y lo dispara el día.
- **Lo real es Julián** y deja rastro: `acecho.gd`. Las dos capas no comparten minuto.
- **Nico no le miente a quien juega: omite, corta o tacha.** No afirma nada falso sobre Camila, no dice «un tipo» ni «alguien» por Julián desde el miércoles a las 18:12, ningún cierre niega lo que estuvo en pantalla y «Ahora no.» sólo contesta la fila de Cami y la casilla. Las mentiras a otros personajes son opciones que elige quien juega. Antes de tocar un texto en su voz, leé `docs/auditorias/4.0/JUEGO-LIMPIO.md`.
