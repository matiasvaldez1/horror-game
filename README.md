# MADRUGADA · El Desvío

Terror narrativo en primera persona. Ruta 3, provincia de Buenos Aires, noviembre de 2006.

## Jugar en Windows

1. [Descargá la demo 2.9.0 para Windows x64 (47 MB)](https://raw.githubusercontent.com/matiasvaldez1/horror-game/main/distribucion/MADRUGADA-El-Desvio-2.9.0-Windows.zip). Si ya clonaste el repo, tenés el mismo ZIP en [distribucion/](distribucion/).
2. Hacé clic derecho en el ZIP y elegí **Extraer todo**. Abrí la carpeta extraída y ejecutá **El Desvío.exe**.
3. Elegí **Empezar** para una partida nueva o **Continuar El desvío** para retomar. Empezar de nuevo reemplaza la partida anterior.

Pensado para Windows 10 u 11 x64, teclado y mouse. El ejecutable incluye los recursos y funciona sin conexión. No hace falta instalar Godot. Hay destellos de luz y sonidos repentinos.

**WASD** para caminar, **E** para interactuar, **C** para leer y contestar mensajes, **Tab** para abrir la libreta, **M** para el mapa y **Esc** para pausar. [Problemas de arranque y guardado](docs/windows/Ayuda.txt).

## Correr en modo desarrollo

El panel de desarrollo se activa al ejecutar el **proyecto desde Godot**. El EXE del ZIP es la versión de jugador y no incluye ese panel.

1. Cloná el repositorio o usá **Code → Download ZIP** en GitHub y extraé el código. La carpeta raíz contiene `juego`, `docs` y `herramientas`.
2. Descargá [Godot 4.6.3 Standard](https://godotengine.org/download/archive/4.6.3-stable/). En el administrador de proyectos elegí **Importar** y seleccioná [juego/project.godot](juego/project.godot).
3. Esperá a que termine la primera importación y apretá **F5** en el editor. El mundo se construye al iniciar, así que es normal ver la escena casi vacía en el editor.
4. Con el foco en la ventana del juego, cerrá Ajustes si está abierto y presioná **F1**. En **Control de turno**, elegí el tramo que quieras revisar. Volvé con **Esc** o **F1**.

El editor y la demo usan la misma carpeta de guardado. [Respaldá tus partidas](docs/windows/Ayuda.txt) si querés conservarlas antes de empezar una nueva.

| Tecla en el juego | Función |
| --- | --- |
| F1 o Ctrl + D | Abrir o cerrar el panel de desarrollo |
| F2 o Ctrl + M | Ver las zonas de interacción |
| F3 o Ctrl + I | Ver FPS, posición, etapa y decisiones en vivo |
| F4 o Ctrl + P | Guardar una captura limpia en `Descargas/MADRUGADA - Capturas` |
| Shift + F4 | Guardar una captura con la interfaz |

## Editar el copy y probarlo

El guion empieza con `prologo.relato_nico` y sigue el reloj del juego. Buscá la hora o el nombre del personaje. Después de los finales están las charlas opcionales del pueblo, las interacciones de la estación, el entorno y la interfaz.

1. Abrí [juego/copy/textos.md](juego/copy/textos.md) en un editor de texto como VS Code. Usá **Ctrl + F** para buscar una frase del juego o su clave. El [índice](juego/copy/INDICE.md) muestra dónde se usa cada una.
2. Modificá sólo el texto debajo de la clave. Por ejemplo, para cambiar lo que dice Elvira al recibir las fotos, buscá `kiosco.elvira_recibe_fotos`. Podés dejar el bloque así.

   ```text
   `kiosco.elvira_recibe_fotos`
   ¡Mirá la boca que le quedó al nene! Se comió todas las cerezas antes de que cortáramos la torta.
   ```

   Conservá la clave con sus comillas invertidas y las variables entre llaves, como `{hora}` o `{tecla_usar}`. Los saltos de línea se ven en el juego. Las líneas que empiezan con `>` son notas internas.

3. Guardá en UTF-8. Desde la raíz del repo, validá los textos y regenerá el índice con Python.

   ```powershell
   # Windows
   py -3 herramientas/copy.py
   ```

   ```sh
   # macOS o Linux
   python3 herramientas/copy.py
   ```

4. Detené la partida en el editor y volvé a ejecutar con **F5** para leer el archivo actualizado. Para este ejemplo, elegí **F1 → Escenas → Elvira → Ir a** y hablá con Elvira en el kiosco. El ensayo reemplaza el turno en curso sin guardar.
5. Si vas a compartir los cambios, incluí `textos.md` y el índice regenerado en el commit.

## Regenerar el EXE y el ZIP de Windows

Guardá los cambios y seguí la [guía paso a paso para Windows y macOS](docs/windows/Desarrollo.md#regenerar-el-exe-y-el-zip-de-windows). Con Godot y las plantillas configuradas, ejecutá `py -3 herramientas/windows.py --exportar` en PowerShell desde la raíz del repositorio.

El EXE queda dentro del ZIP en `exportar/<versión>/`. Extraelo y probalo en Windows antes de reemplazar el ZIP de [distribucion/](distribucion/).

## Más documentación

- [Desarrollo, pruebas y exportación en Windows](docs/windows/Desarrollo.md)
- [Índice de documentación](docs/README.md)
- [Textos y diálogos](juego/copy/textos.md) · [Índice de textos](juego/copy/INDICE.md)
