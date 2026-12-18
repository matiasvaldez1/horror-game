# El fondo, el tajamar, el cerco y el perro

Proyecto MADRUGADA (Godot 4.6.3, Compatibility, mundo construido por código). Repo: /Users/matiasezequielvaldez/.t3/scratch/2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c, rama propia desde `t3/4.0`. Leé CLAUDE.md, docs/Rendimiento.md, docs/auditorias/4.0/BASE.md y de docs/diseno/CINCO-DIAS-TECNICO.md §3.9, §3.10 y §4.3; del guion (CINCO-DIAS.md) §2 (CROQUIS ÚNICO del fondo: es la ley), §7 (la misión del perro) y §10 (arenas C y D).

Sos dueño de `fondo.gd`, `tajamar.gd`, `afueras.gd`, `playa.gd`, `desvio_mapa.gd`, `perro.gd`, `calle.gd`, `rutinas.gd`, `vecinos.gd`, `caserio.gd`, `laguna.gd` y la sección «El fondo y el tajamar» de `textos.md`. Es la pieza de mundo más grande de la 4.0 y la usan tres días.

1) EL FONDO (`fondo.gd`, constantes en §3.9: BOCA (6, 0, 10.1), SENDERO de 70 m hasta PAREDON (-48, 0, 52), BIFURCACION (-8, 0, 26), HUELLA_VIEJA hasta CLARO (-6, 0, 44) pasando TALA_CAIDO (-7, 0, 34), ZONAS). En `playa.gd`: partir en dos el tope sur (L157, hoy una caja de 36 m) y abrir el alambrado (L604-607) en la boca, con una tranquerita con pasador y alambre (acción sostenida de 3 s); mover o sacar los dos grupos de álamos de `_campo()` (L609-611) que caen en (6, 0, 23) y (-25, 0, 12). En `afueras.gd`: sumar `Fondo.ZONAS` a `CAMINABLE` (L87; el piso sale de `_topes` L2288-2307), `BORDES` propios, y completar `cerco(zonas)` (el corte dejó el gancho): Nico no sale de la unión de rectángulos y nunca queda afuera al activarlo. El mundo es plano: no hay barranca ni zanja. Huella con `caserio.huella()`, monte nuevo en franjas MultiMesh sin sombra ni cuerpos, todo en `j.cercania.sector("fondo", …, 60)`, miradores `fondo_boca` y `fondo_claro`. COBERTURAS: entre 10 y 15 mallas reales con `cast_shadow` y una caja de colisión en la capa 64 (el tala caído, que se pasa agachado; troncos gruesos en la cota 35; matas de la bifurcación; matas del bajo). Desde ningún punto del sendero principal tiene que verse el claro. El claro: tres mallas de tierra (`removida`, `escarbada`, `tapada`) en el árbol desde la carga, `escarbar()`, `tapar()` (tres paladas con la pala en la mano), `reponer(datos)`.
2) EL TAJAMAR (`tajamar.gd`, §3.10): paredón de piedra de 14 m con compuerta y pasarela con cadena y candado (6 s, no abre), agua 30 × 18 m con centro (-58, 50) reusando el sombreador y la neblina de `laguna.gd` (L44, L268), orilla de barro, pajonal, `CAPTURA := Rect2(-52, 46, 8, 10)`, `tirar_celular()`, `celular_visible()`, `en_agua()`, `chapoteo()`; el agua frena y hace ruido (`j.desvio.persecucion.ruido`). Con la última luz del miércoles tiene que leerse como «el paredón de la foto». Sector y mirador propios. La laguna de la 3.0 queda cerrada con su tranquera (`laguna.gd`: fuera de la campaña).
3) EL PERRO (`perro.gd`): `seguir_rastro(puntos, velocidad)`, `escarbar(valor)` (no obedece), `del_collar(valor)`, `correr_junto(destino)`, `pegado(a)` (martes: no se despega de la mochila), `atado(punto)` (viernes y sábado, en lo de doña Irma); huellas de perro como forma nueva de `g.ensuciar` que sólo levantan con una luz propia encima. Doña Irma es `vec_peaton`, vive en la casa de enfrente que ya existe (la de la tele prendida, `caserio.gd`) y cruza la ruta; rutinas iguales los cinco días leyendo `Tramos.rasgo(id, "dormido")`.
4) `desvio_mapa.gd`: el croquis con el fondo y el tajamar.
5) Pruebas: `prueba_fondo`, `prueba_tajamar`; `prueba_afueras`, `prueba_perro_entorno`, `prueba_rutinas`, `prueba_caserio`, `prueba_laguna` adaptadas. Y `medicion/buscar_huecos.gd` sobre las zonas nuevas.

MIRALO CON VENTANA desde `fondo_boca` (que el pasto de afueras y el borde del sector no dejen un hueco) y medí las vistas `sendero`, `claro` y `tajamar` CON las sombras de las coberturas, en Alta y Baja; CSV a docs/auditorias/4.0/. Nada se instancia en pleno juego. No toques `personas.gd`, `corriente.gd` ni `culpa.gd`. Tabs, nombres cortos. Commits en minúscula, una línea, sin mencionar herramientas ni asistentes.

## Archivos

- juego/fondo.gd
- juego/tajamar.gd
- juego/afueras.gd
- juego/playa.gd
- juego/desvio_mapa.gd
- juego/perro.gd
- juego/calle.gd
- juego/rutinas.gd
- juego/vecinos.gd
- juego/caserio.gd
- juego/laguna.gd
- juego/copy/textos.md (sección «El fondo y el tajamar»)
- juego/pruebas/prueba_fondo.gd
- juego/pruebas/prueba_tajamar.gd
- juego/pruebas/prueba_afueras.gd
- juego/pruebas/prueba_perro_entorno.gd
- juego/pruebas/prueba_rutinas.gd
- juego/pruebas/prueba_caserio.gd
- juego/pruebas/prueba_laguna.gd
- docs/auditorias/4.0/ (CSV y capturas propias)

## Aceptación

Todo `Fondo.ZONAS` tiene piso y `buscar_huecos.gd` no encuentra huecos. De la boca al paredón, entre 68 y 72 m caminados; la huella vieja, 18 m; sendero y huella pisables punto a punto (`gente._pisable`). Desde ningún punto del sendero principal hay línea de vista al claro. Entre 10 y 15 coberturas, cada una corta `Linterna.alumbra()` (capa 64) y proyecta sombra. `cerco()` no deja salir a Nico ni lo deja afuera al activarlo. El claro guarda y retoma sus tres estados; tirar y guardar el celular funcionan y sobreviven a guardar y retomar. El perro sigue el rastro, escarba, va del collar y corre junto sin atravesar el alambrado. Vistas `sendero`, `claro` y `tajamar` bajo 600 llamadas con las sombras, y entrar al sector no deja un cuadro sobre 50 ms (CSV). `verificar_demo.py --solo prueba_fondo prueba_tajamar prueba_afueras prueba_perro_entorno prueba_perro prueba_rutinas prueba_caserio prueba_laguna prueba_tramos` verde; `gdformat --check` y `copy.py` limpios.
