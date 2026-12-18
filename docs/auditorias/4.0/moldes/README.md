# Moldes de la trama vieja

Copias de los archivos de El Desvío que el corte borró de `juego/` y que sirven de molde a los paquetes de la tanda 1 (técnico §2.1). Están como quedaron en `d56d766`, el último commit con la campaña vieja andando: los números de línea son los de estas copias. No se cargan en el juego (están fuera de `juego/`) y nadie los mantiene: se leen, se copia lo que sirve y se adapta al director nuevo.

Lo que nombran (`j.desvio.fase`, `j.desvio.datos`, `elenco.asedio`, `Copy.t("asedio.…")`, los ids de fase) ya no existe. Las claves de texto que usaban se borraron de `textos.md`.

## Los cinco moldes

| Archivo | Para | Qué mirar |
|---|---|---|
| `desvio_asedio.gd` | `persecucion.gd` (paquete `sigilo`) | `_golpe` (L212), `_percibir` (L231-256), `_encarar` (L260-283), `_continuar` (L284), `volver` (L420). El avance por estados está en `avanzar` (L150) y `_avanzar_adentro` (L335). |
| `desvio_siesta.gd` | `dia_miercoles.gd` (paquete `miercoles`) | Los topes (`PISTA` L27, `SOLO` L28, `CEDE` L30, `ALAMBRADO` L32), los ladridos que se callan (`_ladridos` L250), `indicacion` (L371), `pendientes` (L499) y `epilogo` (L527). |
| `desvio_vigilia.gd` | `acecho.gd` (paquete `elenco`) | El auto que entra, para y se va en punto muerto: `PASOS` (L9), `TOPE` (L13), `_llegar` (L143), `_mover` (L170), `_partir` (L186). |
| `desvio_inquietud.gd` | `llamadas.gd` (paquete `nokio`), `acecho.gd` y `sustos.gd` (paquete `elenco`) | El fijo que suena y nadie habla: `eco_disponible` y `atender_eco` (L316-342). `_banquina` (L232). `_hecho` y `_marcar` (L210-219). |
| `pasado.gd` | `llamadas.gd` (paquete `nokio`) | `LLAMADAS` (L6-12), `avanzar` (L63), `llamar` (L98), `_empezar`, `_sonar` y `_perder` (L107-135), `atender` (L139), `_callar` (L186), `perdidas` (L345). |

## Lo demás que §2.1 manda rescatar

| Archivo | Para | Qué mirar |
|---|---|---|
| `desvio_espontaneos.gd` | `sustos.gd` | `_mira_hacia` (L275), la telemetría de percepción (`_percibir` a `_cerrar_percepcion`, L457-490) y `notas` (L498). El planificador no se porta. |
| `desvio_alba.gd` | `finales.gd` | La puesta del patrullero: `movil` (L7). |
| `desvio_contragolpe.gd` | `linterna.gd` | El haz ajeno bajo la chapa (L54-63). |
| `facon.gd` | `persecucion.gd` | El ancla del agarre: `asedio` (L286-308) y `_physics_process` (L310-314). Es el archivo entero antes de vaciarlo; el que queda en `juego/` es sólo la herramienta. |
| `desvio_dev.gd` | referencia | El patrón de `iniciar`, `indice` y `mover` que ya siguió `medicion/dias_dev.gd`. |

La cámara lateral del monitor (`desvio_terror26._monitor`) y la constante `PLANTA` de `casa_nico.gd` ya se mudaron en el paso anterior a `interior.gd` y `hogar.gd`.

## Arneses de prueba

En `pruebas/`, los tres arneses que heredan las pruebas que todavía no existen:

| Archivo | Para | Qué mirar |
|---|---|---|
| `prueba_desvio_asedio.gd` | `prueba_persecucion` | La simulación a paso fijo de 1/30 (`DT` L4) y `_pisable` en cada paso (L33). |
| `prueba_siesta.gd` | `prueba_miercoles` | El jugador que no encuentra al perro y los topes. |
| `prueba_espontaneos.gd` | `prueba_sustos` | Cómo se fuerza y se comprueba cada evento sin esperar al azar. |

Los otros tres ya tienen heredera en `juego/pruebas/`: `prueba_trabas` → `prueba_despistado`, `prueba_desvio_continuidad` → `prueba_dias_guardado` y `prueba_desvio_dev` → `prueba_dias_dev_<día>`.
