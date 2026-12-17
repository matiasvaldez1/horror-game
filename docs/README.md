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

Pájaros, cotorras, campana, chicos, radio del vecino, camión lejano, hojas, ramas, lechuzas, zorro, silbido, aullido, respiración y murmullo salen de `python3 herramientas/sonidos30.py` (todo sintetizado, sin grabaciones). [campo_sonoro.gd](../juego/campo_sonoro.gd) decide qué suena según la hora, el lugar, la lluvia y el tramo. Para un silencio de golpe, desde cualquier sistema con el turno a mano: `j.sonido.campo.silencio(8.0, "ripio")`. El encabezado del archivo documenta el resto (`callado()`, `sonar()`, `forzar()`, `silencio_termino`). La mezcla se prueba con `prueba_paisaje_sonoro`.

## Ambientación

[Precios de 2006](diseno/PRECIOS-2006.md) · [Góndolas](diseno/REFERENCIAS-GONDOLA.md) · [Estación YPN](diseno/REFERENCIAS-YPN.md)

[Volver al README principal](../README.md)
