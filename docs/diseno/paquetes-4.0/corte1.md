# El corte, paso 1: red de pruebas, tabla de tramos, reloj único y biblia

Proyecto MADRUGADA (Godot 4.6.3, todo por código). Repo: /Users/matiasezequielvaldez/.t3/scratch/2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c. Creá la rama de integración `t3/4.0` desde `main` (0916e09), traé los dos documentos de la rama `t3/4.0-diseno` (5cc522a: docs/diseno/CINCO-DIAS.md y CINCO-DIAS-TECNICO.md) y trabajá ahí. Leé CLAUDE.md entero y del técnico §0, §1.1 a §1.3, §1.8, §2 y §5.2 a §5.3. Sos el primero de tres pasos en serie (C1, C2, C3); cada uno deja `python3 herramientas/verificar_demo.py` verde. EN ESTE PASO LA CAMPAÑA VIEJA SIGUE ANDANDO: no borres trama.

Qué hacés:
1) Separar pruebas. De las 77 `juego/pruebas/prueba_*.gd`, las 51 que prueban sistemas del mundo (lista en técnico §2.3) tienen que pasar sin depender de la trama de El Desvío: sacales las referencias a fases, a `j.desvio.<miembro interno>` y a personajes de la trama, armando el mundo por su cuenta. Las 26 de trama no se tocan todavía.
2) `juego/tramos.gd`: `RefCounted` sin estado con `TRAMOS` (las 24 filas de técnico §1.2, columnas id, día, hora, hasta, luz, sonido, caja, dormido, espera), `COLUMNAS`, `DIAS`, `FECHAS` y las funciones estáticas `fila`, `rasgo(id, columna)`, `existe`, `orden`, `dia`, `siguiente`, `primero`, `ultimo`, `minutos`, `absoluto`. Nadie lo usa todavía.
3) Reloj único en `juego/turno.gd`: `registrar(sistema, orden := 0)`, `tick(dt)` y `var sin_congelar := false`. `_physics_process` (L467-473) pasa a `if pausa or prueba: return` y `tick(dt)`, con el mismo orden de hoy (historia, corte por lectura/interfaz salvo `sin_congelar`, nico.caminar, paseo.paso…). Registrá ahí lo que hoy avanza a mano. Cambiá el arnés de `prueba_trabas.gd` (`tiempo()`, L38-48) para que use `j.tick(DT)`.
4) Versión 4.0.0 en `juego/project.godot` L7 y en el preset de macOS de `juego/export_presets.cfg` (L30-31, L58-59).
5) `herramientas/verificar_demo.py`: imprimir la duración de cada prueba, avisar desde 300 s, y listar al final las pruebas que se declaren «pendientes».
6) Biblia: reemplazá `docs/diseno/NICO.md` por la sección «Quién es quién» del guion (§3) más la lista de nombres vedados (Rocío, Vero, el Ruso, el Gallego, Beto, Mariana como personaje). Poné una línea arriba de `GUION-3.0.md` que diga que es histórico.
7) La lista cerrada de consumidores: hacé `grep -rn 'j\.desvio\.' juego --include='*.gd'` (hoy 255 usos en 41 archivos) y `grep -rn 'historia\.etapa\|h\.etapa'`, y entregá en la descripción del PR la lista archivo por archivo de: miembros de `j.desvio` usados que `dias.gd` no va a tener (ya detectados: `ruta.casilla` en bicicleta.gd L374 y desvio_vida.gd L242, `vida.picadito` en calle.gd L210 y L256, `pasado.billetera` en descanso.gd L168, `elenco.asedio` en facon.gd L260 y L354) y de cada tabla por nombre de fase o etapa (técnico §2.1). Esa lista es la entrada de C2 y la aceptación de C3.

Estilo: tabs, tipos explícitos donde la inferencia falla, nombres cortos en castellano. `.venv_gd/bin/gdformat --check juego/` y `python3 herramientas/copy.py` limpios. Commits en minúscula, una línea, sin mencionar herramientas ni asistentes. CLAUDE.md del repo: escribí el cambio que haga falta pero NO lo commitees; avisalo en la entrega.

## Archivos

- juego/tramos.gd
- juego/turno.gd
- juego/pruebas/prueba_tramos.gd
- juego/pruebas/prueba_trabas.gd
- juego/pruebas/ (las 51 de mundo)
- juego/project.godot
- juego/export_presets.cfg
- herramientas/verificar_demo.py
- docs/diseno/NICO.md
- docs/diseno/GUION-3.0.md

## Aceptación

`python3 herramientas/verificar_demo.py` verde con El Desvío todavía jugable de punta a punta. `prueba_tramos` verde: 24 filas, horas que no retroceden dentro de un día, ningún «hasta» pasa de 23:50, `rasgo()` devuelve cada columna. Un sistema sacado del registro de `tick` deja de avanzar en el juego y en la prueba (comprobado en la prueba). `config/version` = 4.0.0 en los dos lugares. `gdformat --check` y `copy.py` sin errores. El PR trae la lista cerrada de consumidores, archivo por archivo.
