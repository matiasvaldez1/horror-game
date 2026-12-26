# Editar el guion

Todo lo que se lee en el juego sale de [juego/copy/textos.md](../juego/copy/textos.md). Podés cambiarlo desde el editor web o a mano. Para editar no hace falta Godot; para ver el resultado en el juego, sí.

## Abrir el editor

Desde la raíz del proyecto ejecutá el comando de tu sistema, o hacé doble clic en el archivo. Se abre en el navegador.

| Sistema | Comando |
| --- | --- |
| Windows (PowerShell o CMD) | `.\guion.cmd` |
| macOS y Linux | `sh guion.command` |

Necesitás [Python 3.9 o posterior](https://www.python.org/downloads/). Dejá la terminal abierta mientras trabajás. Si el navegador no se abre, copiá el enlace que aparece en la terminal. El editor sólo escucha en tu PC y busca un puerto libre a partir de 18423.

Con `--puerto 18440` elegís el puerto y con `--sin-abrir` no se abre el navegador.

## Usarlo

1. **Elegí una escena** a la izquierda, o buscá con **Ctrl/⌘ + K** por frase, personaje, clave o nota. **Mostrar indicaciones** suma los objetivos y las acciones.
2. **Hacé clic en una frase** para escribir. **Tab** pasa a la siguiente. Conservá las variables entre llaves, como `{hora}`.
3. **Ampliar** muestra el diálogo sobre una captura, para ver si entra. El encuadre y los tiempos definitivos se prueban en Godot.
4. **El guardado es automático.** Si aparece **Sin guardar**, hacé clic en **Revisar** antes de salir. Para volver atrás, **Ver historial** guarda hasta 30 versiones de cada texto.
5. **Verificar guion** valida el archivo y regenera el índice. Esperá a ver **✓ Guardado**, cerrá la pestaña y detené el editor con **Ctrl + C** en la terminal.

Las notas, los estados de revisión y el historial quedan en `.editor-guion/revision.json`, fuera del juego y de Git. **Para quitar** sólo marca una propuesta de corte: borrar una clave requiere cambiar también el código que la usa.

Si editaste el archivo por fuera del navegador, recargá la página.

## Compartirlo con alguien en Windows

```sh
python3 herramientas/editor/paquete.py
```

En Windows es `py -3 herramientas/editor/paquete.py`. Necesita internet, porque descarga Python portátil y verifica la descarga. Arma `exportar/Madrugada-Guion-Windows.zip` con el guion de ese momento, así que generalo de nuevo cada vez que lo compartas.

Quien lo recibe:

1. Extrae el ZIP en una carpeta nueva y abre **guion.cmd**. No instala nada.
2. Edita. Los cambios quedan en su copia.
3. Devuelve `juego/copy/textos.md`.

Antes de reemplazar tu archivo por el suyo, compará los dos si también editaste el tuyo.

## Editar a mano

Al principio de [textos.md](../juego/copy/textos.md) está la guía de estilo. El guion sigue los cinco días en orden; después vienen la persecución, los finales, los cierres de día y el celular, y más abajo las charlas del pueblo, el entorno y la interfaz. El [índice](../juego/copy/INDICE.md) muestra dónde se usa cada clave.

Lo que dice, piensa o anota Nico tiene reglas propias. Antes de tocarlo, leé la [revisión de juego limpio](auditorias/4.0/JUEGO-LIMPIO.md) **(spoilers)**.

1. Buscá la frase con **Ctrl + F** y cambiá sólo el texto debajo de la clave.

   ```text
   `martes.casa_cama`
   No desarmé el bolso. Tampoco armé la cama.
   ```

   Dejá como están la clave, con sus comillas invertidas, y las variables entre llaves. Los saltos de línea se ven en el juego. Las líneas que empiezan con `>` son notas internas.

2. Guardá en UTF-8 y validá desde la raíz con `python3 herramientas/copy.py` (en Windows, `py -3 herramientas/copy.py`). Falla si queda una clave sin definir o sin uso.

## Ver los cambios en el juego

Detené la partida en Godot y volvé a iniciarla con **F5**. Para saltar a una escena usá el [panel de desarrollo](../README.md#correr-en-modo-desarrollo). El ejecutable no cambia hasta que lo [exportes de nuevo](windows/Desarrollo.md#regenerar-el-exe-y-el-zip-de-windows).

Al hacer el commit, incluí `textos.md` y el índice regenerado.

[Volver al README](../README.md)
