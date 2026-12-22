# MADRUGADA · Documentación

La campaña de la 4.0 es **«Ahora no»**: cinco días en la estación de El Tala, del martes 14 al sábado 18 de noviembre de 2006. Reemplaza a El Desvío. El ejecutable y la carpeta de guardado conservan sus nombres de siempre.

## Jugar en Windows

Abrí [distribucion/](../distribucion/), descargá el ZIP para Windows x64 y elegí **Extraer todo**. Ejecutá **El Desvío.exe** desde la carpeta extraída. Para jugar alcanza con el ZIP.

[Controles](windows/Controles.txt) · [Problemas de arranque y respaldo de partidas](windows/Ayuda.txt)

## Probar una escena en modo desarrollo

Importá [juego/project.godot](../juego/project.godot) en Godot 4.6.3 Standard. Presioná **F5** en el editor y **F1** en la ventana del juego. En **Escenas**, elegí el día y el paso que querés probar, con un perfil de decisiones ya tomadas. La pestaña **Trama** muestra las seis decisiones y deja forzar un susto, cortar la luz o mover la persecución del sábado. El EXE de jugador no incluye el panel.

## Editar un diálogo

Al principio de [textos.md](../juego/copy/textos.md) está la guía de estilo: voz de Nico, tonada del pueblo, tratamientos y pausas. `prueba_estilo` vigila lo que se puede medir y el [informe editorial de la 3.0](auditorias/3.0/EDITORIAL.md) explica los criterios. El guion empieza con `prologo.relato_nico` y sigue los cinco días, de martes a sábado, con el reloj del juego; después vienen la persecución, los finales, los cierres de día y el celular. Buscá el día, la hora o el nombre del personaje. Más abajo están las charlas opcionales del pueblo, las interacciones de la estación, el entorno y la interfaz.

Lo que dice, piensa o anota Nico tiene reglas propias (no le miente a quien juega): antes de tocarlo, leé la [revisión de juego limpio](auditorias/4.0/JUEGO-LIMPIO.md).

1. Buscá la frase con **Ctrl + F** en [textos.md](../juego/copy/textos.md). El [índice de textos](../juego/copy/INDICE.md) indica en qué archivos se usa.
2. Cambiá el texto debajo de la clave, sin tocar la clave ni las variables entre llaves. Guardá en UTF-8.
3. Desde la carpeta que contiene `juego`, `docs` y `herramientas`, ejecutá `py -3 herramientas/copy.py` en Windows o `python3 herramientas/copy.py` en macOS y Linux. Falla si queda una clave sin definir o sin uso.
4. Detené la partida y volvé a iniciar con **F5**.

## Regenerar el EXE y el ZIP

Seguí la [guía de exportación desde Windows o macOS](windows/Desarrollo.md#regenerar-el-exe-y-el-zip-de-windows). El EXE queda dentro del ZIP en `exportar/<versión>/`. Para actualizar la descarga del repositorio, copiá el ZIP probado a [distribucion/](../distribucion/).

## Código y pruebas

- [Configurar Godot, probar y exportar en Windows](windows/Desarrollo.md)
- [Arranque](../juego/inicio.gd) · [Montaje de la estación](../juego/turno.gd) · [Director de «Ahora no»](../juego/dias.gd) y sus cinco días ([martes](../juego/dia_martes.gd), [miércoles](../juego/dia_miercoles.gd), [jueves](../juego/dia_jueves.gd), [viernes](../juego/dia_viernes.gd), [sábado](../juego/dia_sabado.gd)) · [Finales](../juego/finales.gd) · [Menú, diálogos y reloj](../juego/episodio.gd)
- [Rendimiento, carga y diagnóstico en Windows](Rendimiento.md)
- [Pruebas de «Ahora no»](Pruebas.md) **(spoilers)**
- 4.0: [guion](diseno/CINCO-DIAS.md) y [plan técnico](diseno/CINCO-DIAS-TECNICO.md) **(spoilers)** · [juego limpio, clave por clave](auditorias/4.0/JUEGO-LIMPIO.md) **(spoilers)** · [línea de base de rendimiento y costo de las linternas](auditorias/4.0/BASE.md) · [optimización: dónde se va el cuadro, antes y después](auditorias/4.0/RENDIMIENTO.md) · [persecución en gris, prototipo y veredicto](auditorias/4.0/GRIS.md) **(spoilers)** · [pendientes y correcciones de la revisión](auditorias/4.0/PENDIENTES.md) **(spoilers)** · mediciones del cierre: [Alta](auditorias/4.0/cierre_alta.csv), [Baja](auditorias/4.0/cierre_baja.csv), tirones en [Alta](auditorias/4.0/cierre_tirones_alta.csv) y en [Baja](auditorias/4.0/cierre_tirones_baja.csv); después de las correcciones: [Alta](auditorias/4.0/correcciones_alta.csv), [Baja](auditorias/4.0/correcciones_baja.csv)
- [Capa de aspecto: looks, costo y ganchos](diseno/ASPECTO-4.0.md)
- 4.1: [el paisaje: la forma del relieve y cómo quedó integrado con lo plantado, el arroyo, los paseos y la vida del playón](diseno/RELIEVE-4.1.md) **(spoilers)** · [las críticas a la maqueta en gris](diseno/RELIEVE-4.1-CRITICAS.md); sus cuentas salen de `python3 herramientas/relieve_croquis.py` · [lo plantado: la vegetación por especie, su costo y sus controles](diseno/PLANTAS-4.1.md) **(spoilers)**

## Sonidos de la 2.8

Los WAV están incluidos. Para rehacer el paisaje, ejecutá `python3 herramientas/sonidos28.py` desde la raíz (los sonidos de la portada y de los menús se rehacen con `python3 herramientas/sonidos_menu.py`). El pregón y la bocina se regeneran con `python3 herramientas/pregon.py` y requieren FFmpeg en el PATH y el paquete de Python `espeakng-loader`. La frase del parlante está en ese generador. Después de regenerar, volvé a importar el proyecto antes de exportarlo.

Los 35 sonidos de la 4.0 (generador, linterna, tele, teléfono, tranqueras, forcejeo, viento norte) salen de `python3 herramientas/sonidos40.py [id ...]`; cada uno tiene su semilla, así que rehacer uno no mueve los demás.

## Menús de la 3.0

La portada, la pausa, Ajustes, los créditos, la carga y la presentación del episodio comparten un estilo: texto sobre el fondo, una serif (EB Garamond) y un solo color, sin cajas. Las reglas, las referencias miradas y los sonidos nuevos están en [Menús, presentación e identidad sonora](diseno/UI-3.0.md); el código, en [menu_estilo.gd](../juego/menu_estilo.gd). Pruebas: `python3 herramientas/verificar_demo.py --solo prueba_menu prueba_marca prueba_ajustes`. Capturas de antes y después en [capturas/3.0/menu/](../capturas/3.0/menu/).

## Paisaje sonoro de la 3.0

Pájaros (chingolo, hornero, benteveo), cotorras, campana de la capilla, chicos en la plaza, la radio de los vecinos (un cuarteto y una chacarera), camión lejano, hojas, ramas, lechuza, ñacurutú, zorro, perros cimarrones, silbido, pasos en el ripio, jadeo, respiración y murmullo salen de `python3 herramientas/sonidos30.py` (todo sintetizado, sin grabaciones). [campo_sonoro.gd](../juego/campo_sonoro.gd) decide qué suena según la franja (mañana, tarde, noche, madrugada), el lugar (pueblo, estación, campo), la lluvia, el viento, si Nico está adentro y el tramo de la campaña (calmo, inquieto, tenso: la columna `sonido` de `tramos.gd`). No arranca nada durante un diálogo o un papel, y lo que suena baja 12 dB.


## Animales de la 3.0

[animales.gd](../juego/animales.gd) arma por código dos caballos a soga bajo el árbol seco, las cinco vacas del potrero del molino, la bandada de cotorras de los álamos, los conejos que cruzan los caminos, las gallinas sueltas de la chacra y dos gatos (el del contenedor y el negro de la chacra). Los truenos espantan a los caballos, con tormenta las vacas se amontonan con la cola al viento, de noche se echan y las gallinas se guardan. Chiquito los nota (`perro.notar`). Para la historia: `j.animales.vacas_mirar(punto, segundos)` (todas las vacas miran el mismo punto del campo, calladas), `presencia(punto)`, `oir(punto, fuerte)`, `callar(segundos)` y `mostrar(especie, valor)`. El relincho, el resoplido, los cascos, el aleteo y el cacareo salen de `python3 herramientas/sonidos_animales.py` (sintetizados). La prueba es [prueba_animales.gd](../juego/pruebas/prueba_animales.gd) y las capturas de revisión, [capturas_animales.gd](../juego/medicion/capturas_animales.gd).

API para el terror y los acontecimientos, desde cualquier sistema con el turno a mano (`j.sonido.campo`):

| Llamada | Qué hace |
|---|---|
| `silencio(segundos := 8.0, remate := "ripio", donde := Vector3.INF) -> bool` | Todo se calla de golpe (grillos, pájaros, perros, chicharras, autos de la ruta). A los 2,6 s suena una sola cosa: una pisada en el ripio (`"ripio"`), una rama (`"rama"`) o nada (`""`), en `donde` o a unos 10 m a espaldas de Nico. Después el campo vuelve en 7 s. Si ya había un silencio, lo estira y devuelve `false`. |
| `callado() -> bool` | Mientras dura el silencio y la vuelta. Conviene no disparar otro sobresalto encima. |
| `sonar(tipo, donde := Vector3.INF)` | Un sonido del campo a mano: un tipo de `TIPOS` (`"pasos"`, `"lechuza"`, `"campana_suelta"`…) o un id de `GAIN`. |
| `forzar(estado)` | `"calmo"`, `"inquieto"` o `"tenso"`; `""` vuelve al que marca el tramo. |
| señal `silencio_termino` | El campo terminó de volver. |

La mezcla (que nada tape los diálogos ni sature, que la respiración quede casi inaudible) se prueba con `prueba_paisaje_sonoro`. `prueba_ambiente` es otra: el reloj y la bici.

## Gente de El Tala en la 3.0

[rutinas.gd](../juego/rutinas.gd) suma la agenda, los corrillos y lo que sabe cada vecino. Cacho, el borracho, está a la mañana en la plaza junto al banco del abuelo, a la tarde en la garita y a la noche en la puerta del club con Tito. De madrugada no anda. Dice cosas ciertas que nadie le cree.

Cuando dos vecinos coinciden, charlan entre ellos y Nico los oye abajo con el nombre de quien habla: Elvira discute el precio con Aníbal cuando la chata para en el kiosco, la vecina le cuenta a Elvira lo que se dice de Nico, el abuelo reta a Cacho en la plaza y Tito discute con Cacho si es un zorro. Si Nico se arrima a menos de cinco metros, cambian de tema y lo saludan. Cada corrillo se oye una vez por partida.

Lo que Nico oye o pregunta habilita temas en otros: Elvira, el cuñado de Elvira (reservado, sólo después de la cantera) y Aníbal tienen una charla propia cuando tienen algo nuevo; el abuelo, el pibe y la vecina suman una pregunta al final de la suya. Las respuestas importantes quedan en la libreta. El controlador se registra en `j.cercania` y se apaga lejos del pueblo; Cacho se arma la primera vez que Nico se acerca a menos de 46 m de su lugar y se oculta al alejarse. La prueba es `prueba_rutinas.gd`, con un jugador que no sabe qué hacer y le habla a cualquiera.

## El pueblo de la 3.0

`juego/caserio.gd` arma lo que rodea a la estación: las casas de enfrente con gente detrás de las cortinas, el poste de tablas frente al playón, la granja, las tablas de algarrobo, el campanario, la baliza de la FM, los caminos de tierra y el monte del perímetro. Las sierras están pintadas en el cielo de `desvio_luz.gd`. El mapa, con el lugar reservado para la laguna, está en el [guion de la 3.0](diseno/GUION-3.0.md#mapa-de-el-tala-30). Los carteles nuevos usan el estilo `tabla` de `herramientas/carteles.py`.

| Llamada | Qué hace |
|---|---|
| `j.afueras.caserio.campana()` | La campana del campanario se hamaca unos segundos (la llama `campo_sonoro` cuando toca la capilla). |
| `j.afueras.caserio.golpear(casa)` | Golpea una puerta de enfrente (0 y 1 las casas nuevas, 2 y 3 los ranchos). |
| `j.afueras.caserio.baliza_apagada` | En `true` apaga la luz roja de la antena de la FM (para un silencio en el pueblo). |
| `caserio.LAGUNA`, `caserio.MUELLE` | Lugar reservado para la laguna y el muelle de la tanda C. |

Prueba: `python3 herramientas/verificar_demo.py --solo prueba_caserio` (con ventana guarda capturas en `capturas/3.0/pueblo/`).

## Ambientación

[Guion de «Ahora no»](diseno/CINCO-DIAS.md) **(spoilers)** · [Música de la 4.0](diseno/MUSICA-4.0.md) · [El Nokio](diseno/NOKIO-ASPECTO.md) · [Nico](diseno/NICO.md) · [Guion de la 3.0](diseno/GUION-3.0.md) **(spoilers, campaña anterior)** · [Menús](diseno/UI-3.0.md) · [Precios de 2006](diseno/PRECIOS-2006.md) · [Góndolas](diseno/REFERENCIAS-GONDOLA.md) · [Estación YPN](diseno/REFERENCIAS-YPN.md)

[Volver al README principal](../README.md)

### Fotografías del viernes · 4.3

Las cinco copias ya están en [juego/afiches](../juego/afiches). Para cambiar un encuadre o una pose, editá [fotos_viernes.gd](../juego/medicion/fotos_viernes.gd). Desde la raíz, usá Godot 4.6.3 con ventana para sacar las fotos y después importá las texturas nuevas. Reemplazá `godot` por la ruta del ejecutable si hace falta.

```sh
godot --path juego --windowed --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --script res://medicion/fotos_viernes.gd -- --sin-aspecto
godot --headless --path juego --import
```

Para ensayar sin cambiar los originales, añadí `--salida` y la ruta absoluta de una carpeta al final del primer comando. El juego carga las copias WebP ya reveladas. Los reversos siguen en el guion.
