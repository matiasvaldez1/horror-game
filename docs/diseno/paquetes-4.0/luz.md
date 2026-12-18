# Corriente, apagón, generador, pilar y luz por aspecto

Proyecto MADRUGADA (Godot 4.6.3, Compatibility, todo por código con los helpers de juego/taller.gd). Repo: /Users/matiasezequielvaldez/.t3/scratch/2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c, rama propia desde `t3/4.0` (ya pasó el corte). Leé CLAUDE.md, docs/Rendimiento.md, docs/auditorias/4.0/BASE.md y de docs/diseno/CINCO-DIAS-TECNICO.md §3.4, §3.5, §4 y §5.2; del guion (CINCO-DIAS.md) §6 (tormenta y parpadeo), §8 (corte, generador, pilar) y §10 (apagón).

Sos el ÚNICO dueño de la corriente. Archivos tuyos: `corriente.gd`, `generador.gd`, `desvio_luz.gd`, `clima.gd`, `cercania.gd` y la sección «Corriente y generador» de `textos.md`. No toques `playa.gd`, `edificio.gd`, `utileria.gd`, `luces.gd`, `caserio.gd`, `radio.gd`, `gomeria.gd`, `tareas.gd` ni `afueras.gd`: el corte ya dejó sus luces registradas con `j.corriente.registrar(lugar, callback)` y `afueras.alumbrado(f)`; vos decidís cuándo se llaman.

1) `corriente.gd` completo: estados `red`, `corte`, `generador`, `apagon` con la tabla de §3.5 (qué hay en shop, depósito y baño, playón y tótem, heladeras/radio/tele/CRT, pueblo); `cortar(alcance, parpadeo)`, `volver()`, `generar(valor)`, `parpadear(lugar, segundos)` (deja el hecho en `datos.sustos` por `j.desvio.sustos.anotar(id, "mundo")`), `hay(lugar)`, `reponer(datos)`, señal `cambio`. Regla: fuera de un callback nadie cambia `visible` ni `light_energy` de una luz del grupo `red`; las apagadas se ocultan. En `corte`, la luz de emergencia de la caja es el foco de la caja a menor energía, no una luz nueva.
2) `desvio_luz.gd`: de 20 filas por fase a OCHO aspectos con nombre (`tarde`, `atardecer`, `noche`, `noche_cerrada`, `tormenta`, `niebla`, `corte`, `apagon`), `aspecto(nombre, segundos)` y `apagon(valor)` como estado propio (hoy `_luces(0.0)` significa «es de día» y prende sombras de lotes, L381-386: en el apagón nada proyecta). `apagon` tiene niebla en el fondo, algo de luna y DESTELLOS DE CIELO cada 20 a 40 s como un uniforme del sombreador `CIELO` de `clima.gd` (L31-76): no es una Light3D, no ilumina el suelo, no proyecta. No hay nieve ni relámpagos el sábado.
3) `generador.gd`: la casilla de chapa detrás del depósito (posición `Fondo.GENERADOR`, (10.6, 0, 8.2)) con candado que puede colgar abierto, y EL PILAR DE LUZ en el borde del playón del lado de la ruta (caja con tapa y llave de cuchilla). Acciones `generador_canilla`, `generador_cebador`, `generador_piola` (tres tirones: falla, falla, arranca; sin nafta abierta se ahoga 8 s), `generador_apagar`, `pilar_llave`; `pilar(baja)`, `romper()` (sin capuchón de bujía), `reponer(datos)`. Al arrancar llama a `corriente.generar(true)`: no hay tablero ni bidón. Con el pilar bajo, apagar el generador no devuelve la red.
4) `cercania.gd`: `ANIMOS` (L49-54) con seis columnas y ánimos por mirador según lo que midió `base`; los del apagón se recorren en la carga del sábado (`carga_dia`).
5) Pruebas: `prueba_corriente` (en `apagon`, 120 s de `j.tick` con parpadeos, eventos de inquietud, teclas y cambio de aspecto: cero luces del grupo `red` visibles; al volver, cada lugar como estaba), `prueba_generador` (orden bueno, orden malo, el que no hace nada, el pilar) y `prueba_desvio_luz` adaptada.

Medí con ventana, enchufado, en Alta y en Baja (`medir_tirones.gd` y `medir_rendimiento.gd --presupuesto`) y guardá los CSV en docs/auditorias/4.0/. Los sonidos ya existen (`generador_*`, `llave_cuchilla`); si falta uno, pedilo: no toques `audio.gd`. Textos: cada clave que agregues va con su uso en el mismo commit, en tu sección. Tabs, nombres cortos en castellano. Commits en minúscula, una línea, sin mencionar herramientas ni asistentes.

## Archivos

- juego/corriente.gd
- juego/generador.gd
- juego/desvio_luz.gd
- juego/clima.gd
- juego/cercania.gd
- juego/copy/textos.md (sección «Corriente y generador»)
- juego/pruebas/prueba_corriente.gd
- juego/pruebas/prueba_generador.gd
- juego/pruebas/prueba_desvio_luz.gd
- docs/auditorias/4.0/ (CSV propios)

## Aceptación

Los ocho aspectos existen y `prueba_tramos` los reconoce para los 24 tramos. Los cuatro estados dan exactamente la tabla de §3.5. En `apagon`, después de 120 s de `tick`, cero luces del grupo `red` visibles y ningún lote proyecta sombra. Los destellos del cielo no crean ninguna Light3D. El generador arranca en el orden bueno en menos de 25 s de juego; `romper()` lo deja sin arranque; el pilar bajo impide volver a la red. La carga de Empezar crece menos de 1,0 s respecto de la base y no hay tirones nuevos sobre 60 ms en Alta ni en Baja (CSV guardados). `verificar_demo.py --solo prueba_corriente prueba_generador prueba_desvio_luz prueba_tramos prueba_luces prueba_clima` verde; `gdformat --check` y `copy.py` limpios.
