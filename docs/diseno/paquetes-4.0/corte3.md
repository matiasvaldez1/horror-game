# El corte, paso 3: borrar la trama vieja

Proyecto MADRUGADA (Godot 4.6.3). Repo: /Users/matiasezequielvaldez/.t3/scratch/2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c, rama `t3/4.0`, después de `corte2` (el director nuevo ya anda detrás de una bandera y todos los consumidores están migrados). Leé docs/diseno/CINCO-DIAS-TECNICO.md §2 entero (qué se borra, qué se vacía, qué se conserva) y §5.3, y de CINCO-DIAS.md §3 («Quién se queda, quién cambia, quién se va») y §16.

Qué hacés, en este orden, con `verificar_demo.py` verde al final:
1) Sacá la bandera de `turno.gd` L35: queda sólo `dias.gd`.
2) Borrá los archivos de la tabla «Se borra» de §2.1 (`desvio.gd`, `desvio_ruta.gd`, `desvio_casilla.gd`, `desvio_auxilio.gd`, `desvio_alba.gd`, `desvio_retiro.gd`, `desvio_micro.gd`, `desvio_terror26.gd`, `desvio_contragolpe.gd`, `desvio_asedio.gd`, `desvio_siesta.gd`, `desvio_vigilia.gd`, `desvio_inquietud.gd`, `desvio_espontaneos.gd`, `pasado.gd`, `casa_nico.gd`, `verdulero.gd`, `medicion/desvio_dev.gd`). ANTES de borrar, dejá en `docs/auditorias/4.0/moldes/` una copia de los cinco que sirven de molde (`desvio_asedio.gd`, `desvio_siesta.gd`, `desvio_vigilia.gd`, `desvio_inquietud.gd`, `pasado.gd`) con las líneas que cita §2.1, para los paquetes de la tanda 1.
3) Vaciá lo de la tabla «Se vacía»: sale el contenido de trama y queda el motor (`episodio.gd`, `desvio_actores.gd`, `desvio_luz.gd`, `desvio_vida.gd`, `desvio_pueblo.gd`, `desvio_sobresaltos.gd`, `desvio_mapa.gd`, `desvio_entrada.gd`, `facon.gd`, `plano_final.gd`, `celular.gd`, `charlas.gd`, `libreta.gd`, `inquietud.gd`, `hogar.gd`, `laguna.gd`, `afueras.gd`, `dev.gd`). Borrá las tablas heredadas (`historia.etapa` y lo que colgaba, §1.2).
4) Pruebas: borrá las 26 de trama (§2.3).
5) `juego/copy/textos.md`: mové las claves de mecánica a `## Estación` sin cambiarles la clave; borrá las de trama (unas 740) y lo atado a ella; reescribí la cabecera (voz de Nico: omite, no miente; las dos capas; la madre sin tildes); creá vacías las secciones de §2.2. NO vuelques los textos del guion.
6) `herramientas/copy.py` y `prueba_copy.gd`: contar como uso cualquier literal que coincida exactamente con una clave definida dentro de archivos `*_datos.gd`. El error por claves sin uso NO se activa todavía. `prueba_estilo.gd`: `PAPELES` y `VEDADO` nuevos (§2.2), piso de cantidad de textos ajustado.
7) `docs/windows/Ayuda.txt` (L38, L44): el nombre del archivo de guardado.

No cambies el nombre de `j.desvio` ni de los `desvio_*.gd` que quedan. Commits en minúscula, una línea, sin mencionar herramientas ni asistentes. No commitees CLAUDE.md.

## Archivos

- juego/turno.gd
- los archivos de las tablas «Se borra» y «Se vacía» de técnico §2.1
- juego/pruebas/ (las 26 de trama)
- juego/copy/textos.md
- juego/copy/INDICE.md (regenerado)
- herramientas/copy.py
- juego/pruebas/prueba_copy.gd
- juego/pruebas/prueba_estilo.gd
- docs/windows/Ayuda.txt
- docs/auditorias/4.0/moldes/

## Aceptación

`python3 herramientas/verificar_demo.py` verde y sin errores de Godot en los registros. `python3 herramientas/copy.py` sin claves faltantes. `grep -rni 'rocío\|rocio\|vero\b\|ruso\|gallego\|beto' juego/` da cero fuera de `marcas.gd`. Ninguno de los archivos de la lista cerrada de `corte1` contiene un id de fase o de etapa viejo (la lista y el grep van en el PR). El esqueleto de martes a sábado sigue terminando solo. `medir_rendimiento.gd --presupuesto` barre las 24 filas y sale con 0. `gdformat --check juego/` limpio.
