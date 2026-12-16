# Desarrollo en Windows · Godot 4.6.3

Si sólo querés jugar, usá el [paquete de Windows](../../README.md). Estas instrucciones corresponden al repositorio y al ZIP de código fuente.

## Abrir el proyecto

1. Extraé el código en una carpeta local, por ejemplo `C:\Juegos\Madrugada`. La raíz contiene `juego`, `docs` y `herramientas`.
2. Descargá [Godot 4.6.3 Standard para Windows x86_64](https://godotengine.org/download/archive/4.6.3-stable/). El juego usa GDScript. La edición Standard alcanza.
3. En el administrador de proyectos elegí **Importar** y seleccioná `juego\project.godot`. Esperá la primera importación de sonidos, texturas y fuentes.
4. Presioná **F5**. La escena principal es `turno.tscn`. El mundo se construye al arrancar desde `turno.gd`, por eso el editor muestra una escena casi vacía.

El editor y la demo usan el mismo directorio de guardado. [Respaldá tu partida](Ayuda.txt) antes de probar otra rama o iniciar una historia nueva.

## Generar un EXE desde el editor

1. En Godot abrí **Editor → Administrar plantillas de exportación** e instalá las de la misma versión del motor.
2. En **Proyecto → Exportar** elegí el preset existente **Windows**. Mantené la arquitectura x86_64 y el PCK integrado.
3. Elegí **Exportar proyecto**, desmarcá la exportación con depuración y guardalo como `El Desvío.exe` en una carpeta vacía. No uses la opción de exportar sólo PCK o ZIP.

## Generar el ZIP para compartir

Con Python 3.9 o superior y las plantillas instaladas, abrí PowerShell en la raíz del proyecto. Ajustá la ruta al ejecutable de consola de Godot.

```powershell
$env:GODOT = "C:\Godot\Godot_v4.6.3-stable_win64_console.exe"
py -3 herramientas\windows.py --exportar
```

El resultado queda en `exportar\2.6.1\MADRUGADA-El-Desvio-2.6.1-Windows.zip`. Compartí ese ZIP. El script usa la versión de `project.godot`, importa los recursos, exporta en modo release y agrega la documentación del jugador.

## Probar antes de distribuir

Con la misma variable de entorno, ejecutá una regresión corta o la batería completa.

```powershell
py -3 herramientas\verificar_demo.py --solo prueba_desvio prueba_desvio_actores prueba_ajustes
py -3 herramientas\verificar_demo.py
```

Probá también el ZIP extraído en otra carpeta. Verificá el arranque, la música y el mouse, iniciá El Desvío, hablá con Sergio, revisá Tab y Esc, y comprobá que podés cerrar y continuar tras el primer guardado. El paquete de jugador excluye las pruebas y el panel de desarrollo.

## Dónde editar

| Cambio | Archivo dentro de juego |
| --- | --- |
| Diálogos y carteles | `copy/textos.md`. Conservá las claves y variables. Regenerá el índice con `py -3 herramientas\copy.py` desde la raíz. |
| Historia y decisiones | `desvio.gd` y módulos `desvio_*.gd` |
| Estación y alrededores | `edificio.gd`, `interior.gd`, `afueras.gd` |
| Movimiento y personajes | `nico.gd`, `personas.gd`, `desvio_actores.gd` |
| Sonido, interfaz y opciones | `audio.gd`, `hud.gd`, `pantallas.gd`, `ajustes.gd` |

[Volver al índice de documentación](../README.md)
