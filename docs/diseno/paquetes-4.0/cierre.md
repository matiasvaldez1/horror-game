# Integración, juego limpio, rendimiento, documentos y export

Proyecto MADRUGADA (Godot 4.6.3). Repo: /Users/matiasezequielvaldez/.t3/scratch/2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c, rama `t3/4.0`. Vas ÚLTIMO y en serie: cuando los cinco días ya entregaron. Leé CLAUDE.md entero, docs/Rendimiento.md, docs/diseno/CINCO-DIAS.md §3 (las tres reglas de redacción), §4 y §12 («Lo que Nico nunca dice») y del técnico §1.8, §2.2, §4, §5.5 y §7.

1) INTEGRAR. Uní las ramas de los cinco días. `juego/copy/INDICE.md` nunca se resuelve a mano: se regenera con `python3 herramientas/copy.py`. Revisá las funciones que los días agregaron al final de archivos de sistemas (lo anotaron) y acomodalas. Completá el panel F1 (pestaña Trama).
2) PRUEBAS. `python3 herramientas/verificar_demo.py` verde entero, sin errores de Godot en los registros, ninguna prueba «pendiente», ninguna sobre 300 s sin partir. `prueba_despistado` sobre los 24 tramos reales SIN lista de excepciones (la única espera es la columna `espera` de `sab_final`). Prendé en `prueba_sonido` el chequeo del marcador: si quedó algún pip, sintetizá el sonido que falta (ahora sos el dueño de `herramientas/sonidos.mjs` y de `GAIN`/`RADIOS`).
3) CON VENTANA. Corré los cinco `medicion/recorrido_<día>.gd` y jugá a mano una partida entera por cada final, en Alta y en Baja. Mirá en particular: que la figura y los pasos del miércoles se lean como dos cosas; que el sendero se vea con la sola pantalla del Nokio; que la línea «¡DECIME DÓNDE LA DEJASTE!» se oiga de cerca; que en el monitor nunca salga Camila.
4) JUEGO LIMPIO, clave por clave y a mano (no hay prueba automática): todo `nico.*`, `cierre.*`, `libreta.*` y lo que Nico dice o piensa en `martes.*` a `sabado.*`. Buscá y corregí: que afirme algo falso sobre Camila (que no sabe dónde está, que espera que aparezca, que no hizo nada); «un tipo» o «alguien» para Julián desde el miércoles 18:12; un cierre que niegue algo que estuvo en pantalla; «una mujer» o «una clienta» en su voz; «Ahora no» fuera de la fila de Cami y de la casilla; más de dos cortes a mitad de palabra en toda la campaña; «Es un minuto» fuera de sus cuatro lugares. Dejá la lista de lo revisado en docs/auditorias/4.0/JUEGO-LIMPIO.md.
5) COPY. Activá en `herramientas/copy.py` el error por claves sin uso (con lista blanca mínima y explícita) y dejalo en cero.
6) RENDIMIENTO. `PRESUPUESTO` nuevo en `medicion/medir_rendimiento.gd` con las vistas de técnico §4.1; `medir_tirones.gd` y `medir_rendimiento.gd --presupuesto` en Alta y en Baja, enchufado, con `caffeinate -d` y la ventana a la vista; ajustá miradores y ánimos (`cercania.ANIMOS`) hasta salir con 0; CSV a docs/auditorias/4.0/. `carga_dia` bajo 1,5 s.
7) DOCUMENTOS Y EXPORT. `docs/README.md`, `docs/Pruebas.md` (recorridos de la campaña nueva, con spoilers), `docs/windows/Ayuda.txt`; `config/version` y el preset de macOS sincronizados; export de Windows y de macOS con los comandos de CLAUDE.md; el ZIP a `distribucion/`. CLAUDE.md del repo (mapa del código y el principio «sin nada sobrenatural» con la regla de Camila): escribí el texto nuevo pero NO lo commitees; dejalo para que lo decida el dueño. Renombrar `j.desvio` no es parte de este paquete.

Commits en minúscula, una línea, sin mencionar herramientas ni asistentes.

## Archivos

- juego/ (integración)
- juego/copy/textos.md
- juego/copy/INDICE.md (regenerado)
- herramientas/copy.py
- herramientas/sonidos.mjs
- juego/audio.gd (GAIN, RADIOS)
- juego/dev.gd
- juego/medicion/medir_rendimiento.gd
- juego/cercania.gd
- juego/pruebas/prueba_despistado.gd
- juego/pruebas/prueba_sonido.gd
- docs/auditorias/4.0/JUEGO-LIMPIO.md
- docs/auditorias/4.0/ (CSV finales)
- docs/README.md
- docs/Pruebas.md
- docs/windows/Ayuda.txt
- juego/project.godot
- juego/export_presets.cfg
- distribucion/

## Aceptación

`python3 herramientas/verificar_demo.py` verde entero y sin errores de Godot; ninguna prueba pendiente ni sonido marcador. `prueba_despistado` sin excepciones sobre los 24 tramos: ninguno mudo más de 100 s y todos terminan solos salvo `sab_final`. `python3 herramientas/copy.py` sin claves faltantes NI sin uso. Los cinco recorridos con ventana y una partida entera por cada final, en Alta y en Baja, sin errores. JUEGO-LIMPIO.md lista cada clave revisada y ninguna nota afirma algo falso sobre Camila ni finge no conocer a Julián. `medir_rendimiento.gd --presupuesto` sale con 0 en las dos calidades, cero entradas de tramo sobre 50 ms, cero tirones sobre 60 ms, `carga_dia` bajo 1,5 s, CSV guardados. Los dos export arrancan y llegan al martes; el EXE no trae el panel F1; `config/version` 4.0.0 coincide con el preset de macOS. `gdformat --check juego/` limpio.
