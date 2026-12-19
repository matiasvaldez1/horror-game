# Línea de base de rendimiento y medición de los focos

Proyecto MADRUGADA (Godot 4.6.3, renderer Compatibility, todo por código). Repo: /Users/matiasezequielvaldez/.t3/scratch/2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c. Trabajás sobre `main` (0916e09) en una rama propia que sale de ahí; no toques nada de trama ni de sistemas. Leé CLAUDE.md (sección Rendimiento), docs/Rendimiento.md, docs/auditorias/3.0/PENDIENTES.md y docs/diseno/CINCO-DIAS-TECNICO.md §3.6 y §4 (rama t3/4.0-diseno, commit 5cc522a).

Objetivo: que nadie construya luces a ciegas. Tres cosas.
1) Línea de base. Con la Mac enchufada, `caffeinate -d`, ventana a la vista y sin vsync, corré el comando de presupuesto de CLAUDE.md (`medir_rendimiento.gd -- --presupuesto --csv …`) en Alta y con `--calidad Baja`, y `medicion/medir_tirones.gd` en las dos calidades. Guardá en docs/auditorias/4.0/: base_alta.csv, base_baja.csv, tirones_alta.csv, tirones_baja.csv.
2) El costo de una linterna con sombra que se mueve. Escribí un guion descartable `juego/medicion/medir_focos.gd` que cuelgue un SpotLight3D (11 m, 16°, shadow_enabled, meta `sombra` true para que `turno.aplicar_calidad` L395-402 lo respete) de un nodo que barre el salón durante 20 s, y mida llamadas de dibujo y p95: (a) salón iluminado; (b) con todas las luces de red ocultas (apagón simulado: `visible = false`, no energía 0); (c) en el playón con `fog_density` alta. Después, con dos focos ocultos (uno sin sombra) que se hacen visibles en playón, shop y depósito, con y sin alumbrado, anotá qué combinaciones de luz compilan de nuevo (cuadro de más de 50 ms la primera vez). Hipótesis a confirmar: «alumbrado y foco» ya está compilado por el ánimo del faro de la bici (`cercania.ANIMOS` L49-54).
3) En `medicion/medir_rendimiento.gd`, separá `carga_dia` de la entrada de tramo: una constante `CARGA_DIA_MAX := 1.5` y el camino para marcar una entrada como carga de día (detrás de la placa) en vez de medirla contra `ETAPA_MAX` 50 ms. Hoy no la usa nadie: la enchufa el corte.

Escribí docs/auditorias/4.0/BASE.md con: los números, la tabla de combinaciones que compilan, cuántos ánimos nuevos hacen falta de verdad, y LA DECISIÓN con su número: «linterna de Julián con sombra adentro del salón: sí o no» (regla ya escrita: si el salón pasa de 800 llamadas con el foco barriendo, adentro va sin sombra). Español rioplatense, tabs, nombres cortos en castellano. Commits en minúscula, una línea, sin mencionar herramientas ni asistentes. No commitees CLAUDE.md ni archivos .md de agente.

## Archivos

- docs/auditorias/4.0/base_alta.csv
- docs/auditorias/4.0/base_baja.csv
- docs/auditorias/4.0/tirones_alta.csv
- docs/auditorias/4.0/tirones_baja.csv
- docs/auditorias/4.0/BASE.md
- juego/medicion/medir_focos.gd
- juego/medicion/medir_rendimiento.gd
- juego/medicion/medir_tirones.gd

## Aceptación

Cuatro CSV guardados, medidos enchufado y con ventana. BASE.md trae llamadas y p95 del foco con sombra en los tres casos, en Alta y en Baja, la lista de combinaciones que compilan, y la decisión «sombra adentro: sí/no» justificada con el número contra 800. `medir_rendimiento.gd --presupuesto` sigue saliendo igual que antes sobre main (la distinción `carga_dia` no cambia ninguna medición actual). `python3 herramientas/verificar_demo.py --solo prueba_luces prueba_dev` verde.
