# MADRUGADA · Documentación

## Jugar en Windows

Abrí [distribucion/](../distribucion/), descargá el ZIP para Windows x64 y elegí **Extraer todo**. Ejecutá **El Desvío.exe** desde la carpeta extraída. Para jugar alcanza con el ZIP.

[Controles](windows/Controles.txt) · [Problemas de arranque y respaldo de partidas](windows/Ayuda.txt)

## Probar una escena en modo desarrollo

Importá [juego/project.godot](../juego/project.godot) en Godot 4.6.3 Standard. Presioná **F5** en el editor y **F1** en la ventana del juego. En **Escenas**, elegí el tramo que querés probar. El EXE de jugador no incluye el panel.

## Editar un diálogo

El guion empieza con `prologo.relato_nico` y sigue el reloj del juego. Buscá la hora o el nombre del personaje. Después de los finales están las charlas opcionales del pueblo, las interacciones de la estación, el entorno y la interfaz.

1. Buscá la frase con **Ctrl + F** en [textos.md](../juego/copy/textos.md). El [índice de textos](../juego/copy/INDICE.md) indica en qué archivos se usa.
2. Cambiá el texto debajo de la clave, sin tocar la clave ni las variables entre llaves. Guardá en UTF-8.
3. Desde la carpeta que contiene `juego`, `docs` y `herramientas`, ejecutá `py -3 herramientas/copy.py` en Windows o `python3 herramientas/copy.py` en macOS y Linux.
4. Detené la partida y volvé a iniciar con **F5**.

## Regenerar el EXE y el ZIP

Seguí la [guía de exportación desde Windows o macOS](windows/Desarrollo.md#regenerar-el-exe-y-el-zip-de-windows). El EXE queda dentro del ZIP en `exportar/<versión>/`. Para actualizar la descarga del repositorio, copiá el ZIP probado a [distribucion/](../distribucion/).

## Código y pruebas

- [Configurar Godot, probar y exportar en Windows](windows/Desarrollo.md)
- [Arranque](../juego/inicio.gd) · [Montaje de la estación](../juego/turno.gd) · [El Desvío](../juego/desvio.gd) · [Menú, diálogos y reloj](../juego/episodio.gd)
- [Rendimiento, carga y diagnóstico en Windows](Rendimiento.md)
- [Pruebas de El Desvío](Pruebas.md) **(spoilers)**

## Sonidos de la 2.8

Los WAV están incluidos. Para rehacer el paisaje y el menú, ejecutá `python3 herramientas/sonidos28.py` desde la raíz. El pregón y la bocina se regeneran con `python3 herramientas/pregon.py` y requieren FFmpeg en el PATH y el paquete de Python `espeakng-loader`. La frase del parlante está en ese generador. Después de regenerar, volvé a importar el proyecto antes de exportarlo.

## Paisaje sonoro de la 3.0

Pájaros (chingolo, hornero, benteveo), cotorras, campana de la capilla, chicos en la plaza, la radio de los vecinos (un cuarteto y una chacarera), camión lejano, hojas, ramas, lechuza, ñacurutú, zorro, perros cimarrones, silbido, aullido, pasos en el ripio, jadeo, respiración y murmullo salen de `python3 herramientas/sonidos30.py` (todo sintetizado, sin grabaciones). [campo_sonoro.gd](../juego/campo_sonoro.gd) decide qué suena según la franja (mañana, tarde, noche, madrugada), el lugar (pueblo, estación, campo), la lluvia, el viento, si Nico está adentro y el tramo de El Desvío (calmo, inquieto, tenso). No arranca nada durante un diálogo o un papel, y lo que suena baja 12 dB.

El aullido suena desde la primera noche y pesa más cuando la noche se carga. En Córdoba no hay lobos: el rótulo no dice qué es y nunca se ve.

## Animales de la 3.0

[animales.gd](../juego/animales.gd) arma por código dos caballos a soga bajo el árbol seco, las cinco vacas del potrero del molino, la bandada de cotorras de los álamos, los conejos que cruzan los caminos, las gallinas sueltas de la chacra y dos gatos (el del contenedor y el negro de la chacra). Los truenos espantan a los caballos, con tormenta las vacas se amontonan con la cola al viento, de noche se echan y las gallinas se guardan. Chiquito los nota (`perro.notar`). Para la historia: `j.animales.vacas_mirar(punto, segundos)` (todas las vacas miran el mismo punto del campo, calladas), `presencia(punto)`, `oir(punto, fuerte)`, `callar(segundos)` y `mostrar(especie, valor)`. El relincho, el resoplido, los cascos, el aleteo y el cacareo salen de `python3 herramientas/sonidos_animales.py` (sintetizados). La prueba es [prueba_animales.gd](../juego/pruebas/prueba_animales.gd) y las capturas de revisión, [capturas_animales.gd](../juego/medicion/capturas_animales.gd).

API para el terror y los acontecimientos, desde cualquier sistema con el turno a mano (`j.sonido.campo`):

| Llamada | Qué hace |
|---|---|
| `silencio(segundos := 8.0, remate := "ripio", donde := Vector3.INF) -> bool` | Todo se calla de golpe (grillos, pájaros, perros, chicharras, autos de la ruta). A los 2,6 s suena una sola cosa: una pisada en el ripio (`"ripio"`), una rama (`"rama"`) o nada (`""`), en `donde` o a unos 10 m a espaldas de Nico. Después el campo vuelve en 7 s. Si ya había un silencio, lo estira y devuelve `false`. |
| `callado() -> bool` | Mientras dura el silencio y la vuelta. Conviene no disparar otro sobresalto encima. |
| `sonar(tipo, donde := Vector3.INF)` | Un sonido del campo a mano: un tipo de `TIPOS` (`"aullido"`, `"pasos"`, `"lechuza"`, `"campana_suelta"`…) o un id de `GAIN`. |
| `forzar(estado)` | `"calmo"`, `"inquieto"` o `"tenso"`; `""` vuelve al que marca el tramo. |
| señal `silencio_termino` | El campo terminó de volver. |

La mezcla (que nada tape los diálogos ni sature, que la respiración quede casi inaudible y el aullido se oiga lejos) se prueba con `prueba_paisaje_sonoro`. `prueba_ambiente` es otra: el reloj y la bici.

## Ambientación

[Nico](diseno/NICO.md) · [Guion de la 3.0](diseno/GUION-3.0.md) **(spoilers)** · [Precios de 2006](diseno/PRECIOS-2006.md) · [Góndolas](diseno/REFERENCIAS-GONDOLA.md) · [Estación YPN](diseno/REFERENCIAS-YPN.md)

[Volver al README principal](../README.md)
