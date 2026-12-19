# Linterna y persecución sobre grafo (las cuatro arenas)

Proyecto MADRUGADA (Godot 4.6.3). Repo: /Users/matiasezequielvaldez/.t3/scratch/2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c, rama propia desde `t3/4.0`. ANTES de escribir una línea leé docs/auditorias/4.0/GRIS.md (veredicto del prototipo: si dice «plan B», construís la variante por tramos guionados de técnico §3.11 con el mismo grafo y las mismas pruebas) y docs/auditorias/4.0/BASE.md (sombra adentro: sí o no). Después: docs/diseno/CINCO-DIAS-TECNICO.md §3.6, §3.9 (coordenadas), §3.11 ENTERO y §4.3; del guion (CINCO-DIAS.md) §2 (croquis) y §10 (reglas, tabla de arenas, lo que dice Julián). Moldes en docs/auditorias/4.0/moldes/ (`desvio_asedio.gd`: `_percibir`, `_golpe`, `_encarar`).

Sos dueño de `linterna.gd`, `persecucion.gd`, `persecucion_arenas.gd`, `manos.gd`, `facon.gd` y la sección «La persecución» de `textos.md`.

1) `linterna.gd` (API en §3.6): la de Nico es un objeto de `j.objetos.nuevo` con metas `pose` y `trama`, luz de 14 m y 20°, SIN sombra nunca; `dar()` (el miércoles), `prender`, `pilas()`, `cargar()`, `fallar(segundos)`, `perder()` (rueda y se apaga, sonido `linterna_rueda`), `luz_propia()` (la linterna o la pantalla del Nokio abierta, leída por `celular.foco_prendido()`), `haz()`, `reponer(datos)`. La de Julián: `Linterna.colgar(mano)` en la muñeca del actor `hombre`, con cono visible (malla aditiva sin luz ni sombra) y meta `sombra` true afuera; adentro del salón según BASE.md. `Linterna.alumbra(luz, punto, mascara := 1 | 64)`: dentro del cono y sin nada sólido en el medio. Los dos focos en el árbol, ocultos, desde la carga.
2) `persecucion_arenas.gd`: UN GRAFO CHICO POR ARENA (nodos con nombre, aristas, recorrido base, escondites con postura, tranca con acción y segundos, salida, mínimo, máximo, líneas `julian.*`). Arenas: `estacion` (sistémica, 110–210 s, tranca `deposito_cerradura` 6 s), `deposito` (GUIONADA, 90 s, un solo verbo: `servicio_pasador` 8 s, que sólo existe cuando Julián ya está en los armarios), `sendero` (sistémica, 150–210 s, sobre el croquis) y `tajamar` (sistémica, 80–120 s, termina en `Tajamar.CAPTURA`). Usá las acciones que ya dejó `estacion` y las coordenadas de `fondo.gd`; para probar sin depender de ese mundo, armá en la prueba un fondo propio de cajas con las mismas cotas.
3) `persecucion.gd`: Julián SIEMPRE sobre el grafo (Dijkstra sobre 16 nodos); estados `recorre`, `sospecha`, `persigue`, `agarra`, `vuelve`, `guion`; tabla `PERCEPCION` (dos rayos, cabeza y pecho, a la altura real: `nico._bajar` es 0,82; sin multiplicador por agacharse); `ruido(punto, fuerza)` (objetos por la señal `j.objetos.impacto`, agua, puertas, el teléfono de Julián); agarre = alerta 1 y menos de 3 m sobre el grafo, embestida guionada de 1 s con la cámara anclada (mudá acá el ancla de facon.gd L310-314) y forcejeo de 2 a 3 s; como mucho dos por arena; el primero de la noche llama a `linterna.perder()`, el segundo deja a Nico sin correr; paso de arena con `j.direccion.fundir` de medio segundo y reubicación (nunca carrera automática); mínimo por trancas visibles, máximo porque Julián acorta el recorrido cada 30 s; la REVELACIÓN como línea de tiempo de la arena B (`julian.b_mochila_uno` … `julian.b_donde`, por `historia.comentar` y `hud.rotular`, sin abrir diálogo; el grito se dispara cuando Nico toca el alambre de la tranquerita; al que no trabajó la puerta lo desaloja el grito); la regla del QUIETO después de la revelación (4 s a la vista sin moverse ni agacharse: Julián lo baja al paredón, `datos.sab_quieto`); puntos de control por arena (`datos.sab_arena`; adentro no se guarda; retomar reproduce la entrada); `j.sin_congelar = true` durante las arenas; `audio.contener()`; `forzar()` para F1.
4) `manos.gd` y `facon.gd`: la linterna en la mano; el facón queda como herramienta sin defensa. `prueba_manos` rehecha.
5) Pruebas: `prueba_linterna` y `prueba_persecucion` a paso fijo con `j.tick`, con cinco jugadores (quieto, corredor, sigiloso, el que vuelve, y azar con 20 semillas por arena) y las invariantes de §3.11.

Las líneas de Julián van en tu sección de `textos.md` (guion §10, «Lo que dice Julián»), cada clave con su uso. No toques `personas.gd`, `fondo.gd`, `edificio.gd` ni `turno.gd`. Tabs, nombres cortos. Commits en minúscula, una línea, sin mencionar herramientas ni asistentes.

## Archivos

- juego/linterna.gd
- juego/persecucion.gd
- juego/persecucion_arenas.gd
- juego/manos.gd
- juego/facon.gd
- juego/copy/textos.md (sección «La persecución»)
- juego/pruebas/prueba_linterna.gd
- juego/pruebas/prueba_persecucion.gd
- juego/pruebas/prueba_manos.gd

## Aceptación

`alumbra()` da exacto contra una pared, una góndola de 1,25 m con Nico agachado y parado, y una cobertura de capa 64. Los dos focos están en el árbol desde la carga y prender o apagar no deja un cuadro sobre 30 ms (medido con ventana). En `prueba_persecucion`, los cinco jugadores automáticos cumplen: quieto llega a la captura entre 10 y 12 min; corredor no llega al tajamar antes de 7 min; sigiloso entre 8 y 11 min sin agarres; el que vuelve es devuelto por el cerco; azar (20 semillas por arena) nunca rompe una invariante. Invariantes: Nico siempre dentro del cerco y sobre piso; Julián a menos de 0,5 m de un nodo o arista; cada arista pisable con cada estado de puertas; revelación exactamente una vez y con Nico a menos de 5 m; captura exactamente una vez, dentro de `CAPTURA`, antes de 12 min; como mucho dos agarres por arena y ninguno termina la partida; retomar reproduce la entrada de la arena; abrir el Nokio no detiene nada; el quieto después de la revelación llega con `sab_quieto`. `verificar_demo.py --solo prueba_linterna prueba_persecucion prueba_manos` verde; `gdformat --check` y `copy.py` limpios.
