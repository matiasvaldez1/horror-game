# Julián, Camila, doña Irma, la capa de culpa y la utilería del acecho

Proyecto MADRUGADA (Godot 4.6.3). Repo: /Users/matiasezequielvaldez/.t3/scratch/2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c, rama propia desde `t3/4.0`. Leé CLAUDE.md (línea de Caras) y de docs/diseno/CINCO-DIAS-TECNICO.md §3.7, §3.8 y §4.2; del guion (CINCO-DIAS.md) §3 (Camila, Julián, doña Irma), §4 ENTERO (las dos capas y sus reglas: es la ley de este paquete), §7 (figura, clienta, auto enfrente, flash), §9 (surtidor) y §10–§11 (apariciones del sábado). El tono es crudo por decisión del dueño: no suavices a Camila empapada.

Sos dueño de `personas.gd`, `desvio_actores.gd`, `desvio_auto.gd`, `culpa.gd`, `acecho.gd`, `inquietud.gd`, `desvio_sobresaltos.gd`, `juego/caras/`, `herramientas/pintar_caras.py` y `herramientas/caras.py`. Los textos de los sustos van en la sección de cada día: vos no escribís en `textos.md`.

1) ELENCO. Julián usa el id `hombre` con cara y ropa nuevas (28 años, campera de nailon azul, jean, zapatillas, sin gorra; torpe, llora). Camila usa el id `mariana` con cara nueva (24 años) y dos variantes: `seca` (campera de jean, pañuelo al cuello) y `empapada` (material más oscuro y brillante, pelo pegado, sin pañuelo, las marcas en el cuello pintadas en una `Personas.Pieza`). Doña Irma es `vec_peaton` con cara (70 y pico) y relleno de cara: `RELLENO` ya quedó en cinco. Sacá de `desvio_actores.gd` el vestuario de Beto y lo que quede de visitas viejas; quedan los clientes sin trama (Aníbal, don Oscar, la familia, el camionero, Cacho, Tito). Todo oculto en el árbol desde la carga; precalentar con el elenco nuevo.
2) `culpa.gd` (API y EVENTOS en §3.7). Camila es alucinación de culpa, no fantasma. La ÚNICA vía para dibujarla es `gente.solo_capa("mariana", 9)` (personas.gd L1241-1252: pasa el actor a una sola capa y le apaga la sombra). `puede(punto)`: testigo es todo actor de `gente` que no sea `hombre` ni el perro, visible a menos de 30 m con línea de vista; un diálogo con ella misma no la bloquea; los tres eventos del sábado no consultan `puede()`. `aparecer`, `desaparecer` (nunca con fundido a la vista: cuando sale de cuadro por `inquietud.a_la_vista()`, a menos de 6 m, o si aparece un testigo; el viernes se queda mientras Nico esté lejos), `decir(clave)` que sólo acepta `miercoles.clienta_pide` y `viernes.camila_puerta`, `pisadas(camino)` mojadas en la capa de culpa (no `g.ensuciar`). `culpa.gd` NO puede tener referencias a `j.objetos`, `j.edificio`, `j.tareas`, `j.utileria`, `j.corriente`, `j.perro` ni `j.animales`: sin cuerpo, sin acciones, sin luces.
3) `acecho.gd` (API en §3.8): el auto gris (`Autos.armar(g, "noche")`, sin patente) con `banquina(valor)` (enfrente, en (-9, -26.78), con la brasa de un cigarrillo; arranca sin luces si Nico cruza a 25 m y las prende a 200 m), `guinada()` (las ópticas dos veces como material emisivo, sin SpotLight3D), `dejar(id)` y `rastro(id)` para colilla, huellas de cubiertas, pisadas de zapatilla en el sendero, el sobre en la bandeja de la ventanilla y el volante; `flash(punto)` como un OmniLight3D precalentado de 0,1 s; `reponer(datos)`. No decide cuándo: lo llaman los días.
4) `inquietud.gd` sin planificador (los eventos quedan como funciones públicas: la F-100 es la base del auto lento).
5) Pruebas: `prueba_culpa` con las seis comprobaciones de §3.7 (incluye: ninguna cámara de `j.camaras_ajenas()` tiene el bit 9, todas las de `j.camaras_de_nico()` sí; con Julián a 30 m `entre_arboles` aparece igual; foto del estado del mundo idéntica antes y después; grep del archivo), `prueba_acecho`, `prueba_sustos`; `prueba_personas`, `prueba_caras` y `prueba_desvio_actores` adaptadas. Capturas de las caras con `medicion/capturas_caras.gd`.

No toques `interior.gd`, `luces.gd` ni `turno.gd` (las listas de cámaras ya están). Tabs, nombres cortos. Commits en minúscula, una línea, sin mencionar herramientas ni asistentes.

## Archivos

- juego/personas.gd
- juego/desvio_actores.gd
- juego/desvio_auto.gd
- juego/culpa.gd
- juego/acecho.gd
- juego/inquietud.gd
- juego/desvio_sobresaltos.gd
- juego/caras/
- herramientas/pintar_caras.py
- herramientas/caras.py
- juego/pruebas/prueba_culpa.gd
- juego/pruebas/prueba_acecho.gd
- juego/pruebas/prueba_sustos.gd
- juego/pruebas/prueba_personas.gd
- juego/pruebas/prueba_caras.gd
- juego/pruebas/prueba_desvio_actores.gd

## Aceptación

Julián, Camila (seca y empapada) y doña Irma tienen rig y cara, y están ocultos en el árbol desde la carga. Las seis comprobaciones de `prueba_culpa` pasan sin ventana: con un testigo `aparecer()` da false; con Julián a 30 m da true; ninguna cámara ajena dibuja la capa 9 y todas las de Nico sí; ninguna malla de Camila activa está en la capa 1 ni proyecta sombra; el estado de puertas, objetos, tareas, teclas y corriente es idéntico antes y después de cada evento; el perro no cambia de estado; `decir()` rechaza cualquier otra clave. Cada evento de `acecho` cumple `rastro(id)` después de `dejar(id)` y sobrevive a guardar y retomar. `guinada()` y `flash()` no dejan un tirón sobre 60 ms con ventana. Ningún actor nuevo suma más de 12 llamadas a la vista del playón. `verificar_demo.py --solo prueba_culpa prueba_acecho prueba_sustos prueba_personas prueba_caras prueba_desvio_actores` verde; `gdformat --check` limpio.
