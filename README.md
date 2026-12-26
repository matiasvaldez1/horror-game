# MADRUGADA · Ahora no

Terror narrativo en primera persona. Cinco días en una estación de servicio de la Ruta 8, en el sur de Córdoba, en noviembre de 2006. Hecho en Godot 4.6.3.

La historia tiene violencia contra una mujer, acoso, amenazas y una muerte violenta. También hay oscuridad, destellos de luz y sonidos repentinos.

La versión actual es la **4.3.1**. [Cambios por versión](docs/CAMBIOS.md)

## Jugar en Windows

1. [Descargá la 4.3.1 para Windows x64 (61 MB)](https://raw.githubusercontent.com/matiasvaldez1/horror-game/main/distribucion/MADRUGADA-Ahora-no-4.3.1-Windows.zip).
2. Hacé clic derecho en el ZIP, elegí **Extraer todo** y abrí **El Desvío.exe**. No hay que instalar nada.

Si venís de una versión anterior, conviene empezar una partida nueva.

| Tecla | Acción |
| --- | --- |
| WASD y mouse | Caminar y mirar |
| E | Usar, hablar y agarrar |
| C | Celular |
| Tab | Libreta con los pendientes |
| M | Mapa |
| Esc | Pausa |

[Todos los controles](docs/windows/Controles.txt) · [Problemas de arranque y guardado](docs/windows/Ayuda.txt)

## Editor de guion

Para cambiar los textos del juego desde el navegador, ejecutá un comando en la raíz del proyecto. Necesita [Python 3.9 o posterior](https://www.python.org/downloads/).

| Sistema | Comando |
| --- | --- |
| Windows | `.\guion.cmd` |
| macOS y Linux | `sh guion.command` |

Los cambios se guardan solos en [juego/copy/textos.md](juego/copy/textos.md).

Para pasárselo a alguien con Windows sin que instale nada, generá el ZIP con `python3 herramientas/editor/paquete.py`. Queda en `exportar/Madrugada-Guion-Windows.zip`. [Guía del editor](docs/Editor-de-guion.md)

## Correr en modo desarrollo

1. Cloná el repositorio e importá [juego/project.godot](juego/project.godot) en [Godot 4.6.3 Standard](https://godotengine.org/download/archive/4.6.3-stable/).
2. Esperá la primera importación y apretá **F5**. El mundo se arma por código al iniciar, así que en el editor la escena se ve casi vacía.
3. En la ventana del juego, **F1** abre el panel para saltar a cualquier día y paso.

El proyecto usa la misma carpeta de guardado que el juego. [Respaldá tu partida](docs/windows/Ayuda.txt) antes de empezar otra.

| Tecla | Función |
| --- | --- |
| F1 o Ctrl + D | Panel de desarrollo |
| F2 o Ctrl + M | Zonas de interacción |
| F3 o Ctrl + I | FPS, posición, etapa y decisiones |
| F4 o Ctrl + P | Captura limpia. Con Shift + F4, incluye la interfaz |

## Probar y exportar

Desde la raíz, con la variable `GODOT` apuntando al ejecutable de Godot. En Windows, usá `py -3` en lugar de `python3`.

```sh
python3 herramientas/copy.py                        # valida los textos
python3 herramientas/verificar_demo.py --paralelo 6 # todas las pruebas
python3 herramientas/windows.py --exportar          # arma el ZIP de Windows
```

El ZIP queda en `exportar/<versión>/`. La [guía de desarrollo](docs/windows/Desarrollo.md) explica cómo instalar las plantillas y publicar una versión.

## Más documentación

- [Índice general](docs/README.md): historia, diseño, sonido y rendimiento
- [Pruebas y recorridos](docs/Pruebas.md) **(spoilers)**
- [Pendientes de la 4.0](docs/auditorias/4.0/PENDIENTES.md) **(spoilers)**
