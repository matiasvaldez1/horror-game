# Persecución en gris: probar el sigilo antes de construir nada

Proyecto MADRUGADA (Godot 4.6.3, todo por código, helpers en juego/taller.gd). Repo: /Users/matiasezequielvaldez/.t3/scratch/2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c, rama propia desde `main`. Leé docs/diseno/CINCO-DIAS.md §2 (croquis del fondo) y §10 (reglas de la persecución y tabla de arenas), y CINCO-DIAS-TECNICO.md §3.6, §3.9 y §3.11 (rama t3/4.0-diseno, 5cc522a).

Objetivo: saber, antes de gastar en cinco días de juego, si esconderse de un tipo con linterna funciona como juego. Es un prototipo DESCARTABLE: un solo archivo, `juego/medicion/persecucion_gris.gd`, que se corre con ventana (`./Jugar El Desvío.command --windowed --script res://medicion/persecucion_gris.gd` o el patrón de los otros guiones de medicion/). No toques ningún otro archivo del juego. Sin historia, sin textos, sin arte.

Qué arma: el salón real de la estación tal como está; detrás, un sendero provisorio de cajas grises con las cotas del croquis (tranquerita 0, bifurcación 22, tala caído +8 por la huella vieja, claro +18, troncos 35, bajo 50, paredón 70; coordenadas en TECNICO §3.9) y diez o doce coberturas (cajas con `cast_shadow` y colisión en la capa 64). El actor `hombre` actual de `personas.gd` como perseguidor, caminando sobre un GRAFO escrito a mano por arena (nodos y aristas, 10 a 16 nodos; nunca fuera del grafo). Un SpotLight3D colgado de su muñeca (11 m, 16°) con un cono visible (malla aditiva). Detección por dos rayos (cabeza y pecho de Nico a su altura real; `nico._bajar` es 0,82 agachado), medidor de alerta 0..1 con la tabla PERCEPCION del técnico. Estados recorre / sospecha / persigue / agarra. Agarre = alerta 1 y menos de 3 m sobre el grafo: cámara anclada 2 s, Nico zafa; como mucho dos por arena; el primero apaga la linterna de Nico. Trancas visibles de 6 s (mantener la tecla de usar) en la salida de cada arena; paso de arena con medio segundo de negro y reubicación. Captura en un rectángulo al pie del «paredón» y fin. Para que Nico se mueva con una interfaz abierta o en prueba, usá tu propio bucle: no cambies `turno.gd`.

Después JUGALO CON VENTANA y hacelo jugar, si podés, por alguien que no conozca el diseño. Tres partidas: el que corre, el que se esconde, el que se queda quieto. Guardá cuadros o video de cada una en capturas/4.0/gris/.

Entrega: docs/auditorias/4.0/GRIS.md, una página: cuánto duró cada partida; qué se entendió sin explicación (¿se lee cuándo te ve?, ¿sirve agacharse detrás de la góndola?, ¿las trancas se sienten justas?, ¿se ve algo en el sendero sin linterna?); qué números de PERCEPCION quedaron; y un VEREDICTO explícito: «sistémica» o «plan B por tramos guionados» (TECNICO §3.11). Si es plan B, decí qué arenas. Español rioplatense, tabs. Commits en minúscula, una línea, sin mencionar herramientas ni asistentes.

## Archivos

- juego/medicion/persecucion_gris.gd
- docs/auditorias/4.0/GRIS.md
- capturas/4.0/gris/

## Aceptación

El guion corre con ventana sin errores de Godot y se puede jugar de punta a punta (estación → depósito → sendero → paredón) en 6 a 9 minutos. Tres partidas registradas con capturas. GRIS.md trae duraciones, lo que se entendió y lo que no, los valores de percepción usados y el veredicto «sistémica» o «plan B», con motivo. Ningún archivo del juego fuera de `medicion/persecucion_gris.gd` cambió (`git diff --stat` contra main).
