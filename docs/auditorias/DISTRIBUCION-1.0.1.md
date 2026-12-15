# MADRUGADA · Turno Noche 1.0.1 — Marca, menús y distribución

Quien descarga la demo tiene que sentir que entra a una antología cuidada desde el ícono hasta el último cartel, y que mandar su opinión le cuesta un clic. Esta revisión cubre los frentes 12 (menús e identidad) y 19 (distribución).

## Pendiente de decisión del usuario

| Qué | Dónde | Estado |
|---|---|---|
| Línea de desarrollo de los créditos | `portada.desarrollo` en `juego/copy/textos.md` | **PENDIENTE DE DECISIÓN DEL USUARIO.** Sin cambios. Nombra herramientas de asistencia y choca con la regla de no nombrarlas en lo que se publica. Sale en Créditos (portada y pausa) y en el `LEEME.txt` del jugador. |
| Nombre de autor | `portada.autor` | **PENDIENTE DE DECISIÓN DEL USUARIO.** Sin cambios. Es el usuario de la cuenta; puede quedar, cambiarse por un nombre artístico o por un estudio. |
| Link de opinión | `madrugada/feedback_url` en `juego/project.godot` | Vacío: la demo sale sin bloque de opinión. `empaquetar.sh` avisa. Falta elegir el formulario. |
| Titular de derechos | `application/copyright` y `company_name` de los presets | Quedó `MADRUGADA 2026` / `MADRUGADA`. Cambiar si hay persona o estudio. |
| Identificador del .app | `application/bundle_identifier` | Sigue `ar.pampa.turnonoche`. Cambiarlo rompe permisos guardados por macOS, no el guardado del juego. |
| Nombres de quienes prueban | `creditos.gracias` | El renglón agradece en general. Si se quieren nombres, van en esa clave. |

## Marca y menús

- **Logotipo.** `juego/marca.gd` arma el logo por código: el ícono de `madrugada.svg`, MADRUGADA en Oswald con aire entre letras y la antología en cobre. Sale en la portada (horizontal, arriba a la izquierda), en los créditos, en la pausa (en lugar de «TURNO NOCHE») y en el final de la demo. No sigue el tamaño de letra de Ajustes: es imagen.
- **Arranque.** `juego/arranque.png` es la misma composición, con el texto pasado a trazos y rasterizado por ThorVG (`python3 -m herramientas.marca`, con fontTools y Godot). `boot_splash/stretch_mode=0` la deja a su tamaño sobre el fondo de siempre.
- **Ventana.** `Marca.titular_ventana()` pone «MADRUGADA — Turno Noche» (`portada.ventana`) al arrancar. `config/name` sigue siendo «Turno Noche», así `user://` es la misma carpeta de la 0.9 y la 1.0.
- **Auriculares.** «Te recomendamos jugar con auriculares.» queda fija al pie de la portada, además de la calibración.
- **Créditos.** Una sola página para la portada y la pausa (`Marca.creditos`): autoría y desarrollo sin cambios, tipografías, motor, sonido sintetizado, retratos, afiches y carteles pintados por código, un renglón de gracias para quienes prueban y el bloque de opinión. Licencias y atribuciones abre con lo hecho para el juego (`creditos.hecho_aca`).
- **Pausa.** Título con el logo, subtítulo «Episodio 01 / Turno Noche · Demo 1.0.1» y el botón «Créditos y opinión» entre «Volver al título» y «Salir». «Volver al título» no se movió: el doble clic sigue cayendo en el «Sí» protegido. Esc vuelve de los créditos a la pausa; cerrar la pausa los cierra.
- **Final de la demo.** Debajo del nombre del final y la frase: gracias, la antología y el próximo episodio (`final.antologia`), la lista de siempre (teclado), el bloque de opinión y «Abrir carpeta de datos» con lo que es `ritmo.csv`. Los botones nuevos son de mouse: la E de los carteles no abre nada.
- **Link de opinión.** Botón «Dejar mi opinión» (`OS.shell_open`), el link en un campo de solo lectura que se puede seleccionar y «Copiar» (portapapeles). Vacío o con espacios solos, no se arma nada. En la pausa los botones toman foco y andan con W, S y E.

### Cambiar el link sin exportar de nuevo

Godot lee un `override.cfg` al lado del ejecutable:

```
[madrugada]

feedback_url="https://…"
```

En Windows va junto a `Turno Noche.exe`. En macOS va en `Turno Noche.app/Contents/MacOS/` y después hay que volver a firmar (`codesign --force --deep -s -`). Para una tanda grande conviene cambiar `project.godot` y exportar: `empaquetar.sh` se niega a empaquetar con un `override.cfg` olvidado.

## Ícono de Windows

`python3 -m herramientas.marca` genera `juego/madrugada.ico` (16, 24, 32, 48, 64, 128 y 256 px, PNG adentro) desde `madrugada.svg`. El preset de Windows tiene `application/icon`, `modify_resources=true`, `file_version` y `product_version` 1.0.1.0, `company_name`, `product_name`, `file_description` y `copyright`. `config/windows_native_icon` usa el mismo .ico para la ventana.

Godot 4.6 edita los recursos del .exe por su cuenta: el editor ya no usa rcedit (no hay ajuste ni referencia a rcedit en el binario 4.6.3). Verificado en el export: el .exe trae las siete imágenes del .ico y los textos de versión (`MADRUGADA - Turno Noche`, `1.0.1.0`, `CompanyName`, `FileDescription`). Con una versión vieja de Godot que todavía pida rcedit: es un .exe de Windows, en macOS hace falta wine (`brew install --cask wine-stable`) y apuntar Configuración del editor › Exportar › Windows › rcedit y wine. Límite conocido: el Explorador guarda los íconos en caché; si se ve el de Godot después de actualizar, es la caché, no el .exe.

## Export limpio

- `exclude_filter` en los dos presets: `pruebas/*, medicion/*, dev.gd, escenas_dev.gd, areas_dev.gd`. `include_filter` suma `madrugada.ico`.
- `turno.gd` carga el panel con `load("res://dev.gd")` detrás de `OS.is_debug_build()` y el ensayo con `load`: sin `preload` no hay dependencia que arrastre los archivos excluidos. `pantallas.gd` y `hud.gd` ya mostraban «Explorar la estación» y F1 solo en debug.
- `--prueba` y `--historia` pasan por `turno.depurar()`: en release no existen y el juego arranca siempre por la portada.
- `python3 herramientas/listar_pck.py <.exe|.app|.pck> [--prohibidos]` lista el paquete (formato PCK v2 y v3, suelto o pegado al ejecutable). En la 1.0.1: 477 archivos en cada preset, ninguno de `pruebas/`, `medicion/` ni del panel. Están `copy/textos.md`, los cinco `fuentes/*.txt`, `arranque.png` y `madrugada.ico`.

## Release verificado

Export release de los dos presets sin errores. El .app se probó con un `override.cfg` que manda `user://` a una carpeta aparte (`config/use_custom_user_dir`), con un `turno02.cfg` de una partida de la 1.0 (QA de ramas, lista completa, mate a medio tomar) y el `ajustes.cfg` de la 1.0:

- la ventana se titula «MADRUGADA — Turno Noche»;
- la portada muestra el logo, la línea de auriculares y «Retomar a las 03:12» (lee el guardado de la 1.0);
- no aparecen «Explorar la estación» ni la ayuda de F1;
- el mismo `override.cfg` que movió la carpeta de datos traía el link: se lee en release.

La pantalla de créditos y la del final en release no se capturaron (las teclas enviadas al proceso no llegaron a la ventana); el mismo código lo cubre `prueba_marca.gd` con ventana. La migración del guardado es del paquete de QA: acá solo se comprobó que el release arranca y ofrece retomar.

## Empaquetado

```
herramientas/empaquetar.sh --exportar            # exporta a exportar/ y empaqueta
herramientas/empaquetar.sh /otra/carpeta          # empaqueta lo ya exportado ahí
```

1. Comprueba que `config/version` y el `short_version` del preset de macOS coinciden.
2. Con `--exportar`, exporta Windows y macOS en release.
3. Revisa los dos paquetes con `listar_pck.py --prohibidos` y que no haya `override.cfg`.
4. Avisa si el link de opinión está vacío.
5. Limpia atributos y firma el .app ad hoc (`codesign --force --deep -s -`) y lo verifica.
6. Arma `LEEME.txt` desde `herramientas/LEEME-jugador.txt` (versión, cómo abrir con Gatekeeper y SmartScreen, controles, dónde quedan `turno02.cfg`, `ajustes.cfg` y `ritmo.csv` en macOS y Windows, créditos y link), en UTF-8 con BOM y CRLF para el Bloc de notas.
7. Comprime `MADRUGADA-Turno-Noche-<versión>-macOS.zip` con `ditto` (conserva la firma) y `…-Windows.zip` con `zip`, cada uno con una carpeta y el LEEME adentro. Los .zip quedan en la carpeta de export, fuera del repo.

En la 1.0.1: macOS 81 MB, Windows 45 MB.

## Licencias

| Material | Origen | Licencia y estado |
|---|---|---|
| Barlow Semi Condensed, Oswald, Caveat, DSEG7 | `juego/fuentes/*.ttf` sin modificar | SIL OFL 1.1. Texto completo en `OFL-*.txt`, exportado y visible en Licencias y atribuciones. Las letras pasadas a trazos en afiches, carteles y el logo son documentos hechos con la fuente: la OFL no los restringe. |
| Special Elite | `SpecialElite-Regular.ttf` | Apache 2.0, `LICENSE-SpecialElite.txt` exportado. |
| Godot Engine y componentes | `Engine.get_license_text()`, `get_copyright_info()`, `get_license_info()` | MIT y las licencias de terceros del motor (FreeType, ThorVG, Jolt, etc.), mostradas completas en Licencias y atribuciones. |
| Sonidos (88 WAV) | `herramientas/sonidos.mjs`, síntesis desde cero | Propios. El script no usa muestras, paquetes ni red. |
| Retratos | `herramientas/pintar_caras.py` | Pintados por código, sin fotos de nadie. `caras.py` podría alinear una foto: si se usa, hace falta permiso de la persona. |
| Afiches, carteles, etiquetas, texturas | `afiches.py`, `carteles.py`, `etiquetas.py` | Propios. Siluetas y tramas sin personas identificables. |
| Logo, ícono, arranque | `madrugada.svg`, `herramientas/marca.py` | Propios. |

### Revisión legal pendiente: marcas parodiadas

Antes de cualquier publicación comercial (o en tiendas) hace falta una revisión de marcas. Hoy son parodias por cambio de letras, colores y logos cercanos a los originales:

- Combustible: **YPN** (YPF), con su paleta azul y blanca (`docs/diseno/REFERENCIAS-YPN.md`).
- Bebidas: **Cola-Coca**, **Fanti naranja**, **Esprait**, **Siete Op**, **Gatorrey**, **Manáus cola**, **Paso de los Toritos**, **Livité**, **Fernet Branco**, **Kilmes**.
- Golosinas y almacén: **Sugús** (casi igual a la original), **Mogol**, **Jols**, **Bueldent**, **Topláin**, **Rodesio**, **Roquetas**, **Chitos**, **Buter Tofis**, **Tota**, **Palitroques**, **Mantequel**, **Frigorín**, **Playadita** (yerba).
- Cigarrillos: **Derbi** (igual de nombre a una marca real) y **Marlburro**.
- Afiches de bandas: **Pulgas**, **Patricios** y **Callejeritos**. Ojo con este último: remite a una banda ligada a la tragedia de Cromañón (diciembre de 2004), dos años antes de la noche del juego. Conviene revisarlo también por sensibilidad, no solo por marca.

Los nombres de producto salen de `juego/marcas.gd` (generado por `herramientas/etiquetas.py`) y de los afiches. Las de riesgo más alto son las que conservan nombre o logotipo casi idénticos (YPN, Sugús, Derbi, Cola-Coca).

## Guardados y versión

- `config/name` no cambió: la 1.0.1 encuentra la carpeta de datos de la 0.9 y la 1.0.
- `config/version` (1.0.1) sigue igual al `short_version` y `version` del preset de macOS; `prueba_marca.gd` y `empaquetar.sh` lo comprueban. La versión del .exe es 1.0.1.0.
- Las herramientas de desarrollo no viajan en el release (ver Export limpio). La compatibilidad del guardado es del paquete de QA.

## Pruebas

- `"./Jugar Turno Noche.command" --headless --script res://pruebas/prueba_marca.gd`: título de la ventana, logo en portada, créditos, pausa y final, link vacío oculto, link presente con botón, campo copiable y Copiar, Esc en los créditos de la pausa, carpeta de datos con la explicación de `ritmo.csv`, arranque, ícono y presets. Con ventana guarda `/tmp/turno_marca_<pantalla>.png`.
- `python3 herramientas/listar_pck.py "<export>/Turno Noche.exe" --prohibidos` y lo mismo con el .app, después de exportar.
