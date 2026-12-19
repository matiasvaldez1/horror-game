# Desarrollo en Windows · Godot 4.6.3

Si sólo querés jugar, usá el [paquete de Windows](../../README.md). Estas instrucciones corresponden al repositorio y al ZIP de código fuente.

## Abrir el proyecto

1. Extraé el código en una carpeta local, por ejemplo `C:\Juegos\Madrugada`. La raíz contiene `juego`, `docs` y `herramientas`.
2. Descargá [Godot 4.6.3 Standard para Windows x86_64](https://godotengine.org/download/archive/4.6.3-stable/). El juego usa GDScript. La edición Standard alcanza.
3. En el administrador de proyectos elegí **Importar** y seleccioná `juego\project.godot`. Esperá la primera importación de sonidos, texturas y fuentes.
4. Presioná **F5**. La escena inicial es `inicio.tscn` y desde ahí se carga `turno.tscn`. El mundo se construye al arrancar desde `turno.gd`, por eso el editor muestra una escena casi vacía.

El editor y la demo usan el mismo directorio de guardado. [Respaldá tu partida](Ayuda.txt) antes de probar otra rama o iniciar una historia nueva.

## Usar el panel de desarrollo

Con el juego en primer plano, cerrá Ajustes y presioná **F1** o **Ctrl + D**. En **Escenas**, elegí **Elvira → Ir a** para probar el diálogo del kiosco. El salto reemplaza el turno en curso sin guardar. **F2** muestra las zonas de interacción y **F3** muestra la etapa, la posición y los FPS.

[Cómo editar un diálogo y probarlo](../README.md#editar-un-diálogo) · [Todos los atajos de desarrollo](../../README.md#correr-en-modo-desarrollo)

## Regenerar el EXE y el ZIP de Windows

Usá este procedimiento después de cambiar diálogos, código o recursos. **Para probar en Godot alcanza con reiniciar la partida con F5.** Para que otra persona vea los cambios en el EXE, necesitás exportar de nuevo.

### Preparación inicial

1. Abrí el proyecto con Godot 4.6.3 Standard. En **Editor → Administrar plantillas de exportación**, instalá las plantillas de la misma versión.
2. Instalá Python 3.9 o superior. En Windows comprobá que `py -3 --version` muestre la versión instalada.
3. Abrí la terminal en la raíz del repositorio, donde ves `juego`, `docs` y `herramientas`. Guardá los cambios antes de exportar.

### Desde Windows con PowerShell

Reemplazá la ruta de ejemplo por la del ejecutable de consola de Godot en tu PC. Conservá las comillas si la ruta tiene espacios.

```powershell
$env:GODOT = "C:\Godot\Godot_v4.6.3-stable_win64_console.exe"
& $env:GODOT --version
py -3 herramientas\copy.py
if ($LASTEXITCODE -eq 0) { py -3 herramientas\windows.py --exportar }
```

Si abrís otra ventana de PowerShell, volvé a definir `$env:GODOT`.

### Desde macOS para Windows

Si instalaste Godot en Aplicaciones, usá estos comandos en Terminal.

```sh
export GODOT="/Applications/Godot.app/Contents/MacOS/Godot"
python3 herramientas/copy.py && python3 herramientas/windows.py --exportar
```

### Dónde queda el resultado

`copy.py` valida los textos y regenera el índice. Si marca un error, corregí la clave o variable indicada y repetí los comandos. `windows.py` importa los recursos, genera el EXE, verifica su contenido y comprueba la integridad del ZIP. La última línea muestra la ruta del paquete.

- Para la versión 4.0.2 queda en `exportar/4.0.2/MADRUGADA-Ahora-no-4.0.2-Windows.zip`. La versión sale de `config/version` en [project.godot](../../juego/project.godot).
- **El EXE está dentro del ZIP.** Extraé todo en una carpeta nueva y abrí **El Desvío.exe** en Windows. Comprobá el cambio en la escena correspondiente.
- Repetir la exportación reemplaza el ZIP de esa versión en `exportar/`. Para compartirlo por GitHub, copiá el ZIP probado a [distribucion/](../../distribucion/). Si cambió el nombre, actualizá el enlace del [README](../../README.md) y la excepción en [.gitignore](../../.gitignore) antes del commit.

### Generar solo el EXE desde el editor

En **Proyecto → Exportar**, elegí el preset **Windows** con arquitectura x86_64 y PCK integrado. Elegí **Exportar proyecto**, desmarcá la depuración y guardá `El Desvío.exe` en una carpeta vacía. Si faltan plantillas, revisá que coincidan con la versión que muestra Godot.

## Probar antes de distribuir

Con la misma variable de entorno, ejecutá una regresión corta o la batería completa.

```powershell
py -3 herramientas\verificar_demo.py --solo prueba_copy prueba_martes prueba_finales prueba_ajustes
py -3 herramientas\verificar_demo.py
```

Probá también el ZIP extraído en otra carpeta. Verificá el arranque, la música y el mouse, empezá Ahora no, hablá con Sergio, revisá Tab y Esc, y comprobá que podés cerrar y continuar tras el primer guardado. El paquete de jugador excluye las pruebas y el panel de desarrollo.

## Dónde editar

| Cambio | Archivo dentro de juego |
| --- | --- |
| Diálogos y carteles | `copy/textos.md`. Conservá las claves y variables. Regenerá el índice con `py -3 herramientas\copy.py` desde la raíz. |
| Historia y decisiones | `dias.gd`, un `dia_*.gd` por día y `finales.gd` |
| Estación y alrededores | `edificio.gd`, `interior.gd`, `afueras.gd` |
| Casa de Nico y almuerzo | `hogar.gd` arma la casa. `casa_nico.gd` maneja el diálogo, la mesa y la salida. |
| Libreta, croquis y celular | `libreta.gd`, `desvio_mapa.gd`, `celular.gd`. La partida persiste los mensajes y decisiones en `desvio.gd`. |
| Vecinos, verdulero y granja | `calle.gd`, `verdulero.gd`, `gallinero.gd`, `afueras.gd` |
| Iluminación por hora y monitor | `desvio_luz.gd`, `luces.gd`, `cinta.gd`, `interior.gd` |
| Limpieza, tanques y bandeja | `tareas.gd`, `mostrador.gd` |
| Movimiento y personajes | `nico.gd`, `personas.gd`, `desvio_actores.gd` |
| Sonido, interfaz y opciones | `audio.gd`, `paisaje.gd`, `radio.gd`, `hud.gd`, `pantallas.gd`, `ajustes.gd` |

## Regenerar las imágenes del monitor

Las dos tomas de la mañana ya están en `juego/texturas/`. Si cambiás la bicicleta o el modelo de Beto, podés volver a filmarlas desde la raíz. Usá la misma variable `$env:GODOT` de la exportación para Windows. El primer comando requiere una ventana con renderizado y reemplaza los dos PNG. El segundo actualiza la importación antes de exportar.

```powershell
& $env:GODOT --path juego --fixed-fps 30 --audio-driver Dummy --script ../herramientas/cinta_bici.gd
& $env:GODOT --headless --path juego --import
```

La toma de la tarde se registra durante la partida y se conserva en el guardado.

[Volver al índice de documentación](../README.md)
