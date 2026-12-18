# El corte, paso 2: director nuevo conviviendo, migración y ganchos

Proyecto MADRUGADA (Godot 4.6.3). Repo: /Users/matiasezequielvaldez/.t3/scratch/2026-12-12-me-gustaria-hacer-un-jueguito-0aa6ae4c, rama `t3/4.0`, después de `corte1` y con `sonido` ya integrado. Leé docs/diseno/CINCO-DIAS-TECNICO.md §1 entero, §2.1, §3.1, §3.2 y §5.2, y de CINCO-DIAS.md §5 («Tramos y pasos») y §13. Tu entrada es la lista cerrada de consumidores que dejó `corte1`. Sos el paso más grande del proyecto: un solo dueño, sin paralelo.

Qué hacés:
1) `juego/dias.gd` (queda en `j.desvio`, técnico §1.3): del `desvio.gd` actual copiás SÓLO el esqueleto (guardado L85-143 con escritura atómica, montaje con barra de carga L146-258, armazón de `ir()` L419-529, `objetivo()` L532-546, `placa`, `seguir`, `detener`, reloj L654-662, recordatorio y empujón, `meta()`, `aviso()`). Guardado nuevo `…cfg.dias`, sección `campana`, `version: 3` (§1.6); el `.cfg.desvio` viejo no se lee ni se borra. `cerrar_dia()` con la secuencia de §3.1, `reponer()`, `decidir/decision`, `fecha`, `nombre_dia`, `ahora`, `de_noche`, `tramo`. `ir()` emite `h.cambio_etapa` con el id tal cual.
2) `dia_martes.gd` … `dia_sabado.gd` con la interfaz de §1.4, como ESQUELETO CAMINABLE: cada paso de la tabla de tramos tiene un objetivo provisorio (texto de trabajo, no del guion) y avanza por una acción o por su tope; todos terminan solos. `sab_final` es el único con espera.
3) `conciencia.gd` (§3.2) completo, `sustos.gd` (registro, §3.8) y `medicion/dias_dev.gd` (§1.7) con una fila por tramo y los tres perfiles; pestaña Trama en `dev.gd`.
4) CONVIVENCIA: una bandera en `turno.gd` L35 elige `desvio.gd` o `dias.gd`. Migrá los consumidores DE A UN ARCHIVO (la lista de C1), cada uno preguntando `Tramos.rasgo()` o `j.desvio`, con `prueba_tramos` corriendo contra los dos directores después de cada archivo. Las tablas heredadas (`historia.etapa` y lo que cuelga: `afueras.CLIMAX`, `audio.CONTIENE`/`HUECOS`, `inquietud.ETAPAS`, `direccion.TRAMOS`, el tercer campo de `tareas.TAREAS`) quedan sin uso con la bandera nueva; se borran en C3.
5) LOS GANCHOS de técnico §5.2, todos, con cuerpo mínimo y ya llamados: `corriente.gd` con `registrar/hay/cortar/volver/generar/parpadear` (mínimo: guarda y reenvía a los callbacks que hoy existen en playa, edificio, utileria, luces, gomeria, caserio, radio, audio, interior e inquietud; `tareas._parpadeo` pasa a llamar `corriente.parpadear`; las luces de red entran al grupo `red` y se OCULTAN en vez de ir a energía 0); `afueras.alumbrado(f)` con el uniforme en los sombreadores (L454-460, L2170-2188) y `afueras.cerco(zonas)`; `j.camaras_de_nico()` y `j.camaras_ajenas()` en turno.gd, las cámaras secundarias creadas también sin ventana (interior.gd L975: saltear sólo el dibujo) y la Cámara 2 del monitor rescatada de `desvio_terror26._monitor` (L171-181) a `interior.gd`; `RELLENO` de personas.gd L17-26 bajado a cinco (`mariana`, `hombre`, `sergio`, `cliente`, `vec_peaton`) con una prueba de que ningún bit de cara pisa las capas 18, 19 y 20; `objetos.impacto(pos, fuerza)` como señal general y la meta `trama` respetada por `objetos.reiniciar()`; `audio.contener(valor)`; la fila `"nico"` (sedán blanco) en `desvio_auto.DATOS`; privados hechos públicos (`llamadas`… todavía no existe: dejá `inquietud.a_la_vista`, `interior.afiche`, `libreta.renglones`, `Pantallas.pausa`, `caserio.huella`, `celular.foco_prendido`); `casa_nico.PLANTA` mudada a `hogar.gd`; y los nodos mínimos montados en turno.gd y registrados en `tick` (`corriente`, `linterna`, `tele`, `fondo`, `tajamar`, `cosas_nico`, `generador`, `culpa`, `acecho`, `sustos`, `persecucion`, `finales`), cada uno un archivo de pocas líneas con `montar()` y `reponer(datos)`.
6) Pruebas: `prueba_dias_guardado`, `prueba_dias_dev_martes`…`_sabado`, `prueba_conciencia` (64 combinaciones) y `prueba_despistado` sobre el esqueleto (reemplaza a `prueba_trabas`: tick, tope completo por fila, alcanzabilidad, sin lista de excepciones). Marcá `prueba_celular`, `prueba_nokio`, `prueba_libreta` y `prueba_manos` como pendientes con dueño (§2.3).
7) Enchufá `carga_dia` de `medir_rendimiento.gd` en `cerrar_dia()`.

No vuelques los textos del guion a `textos.md`: los objetivos provisorios van como claves `dia.*` mínimas. Estilo: tabs, nombres cortos en castellano, ningún `match` del director de más de unas decenas de líneas. Commits chicos (uno por consumidor migrado), en minúscula, una línea, sin mencionar herramientas ni asistentes.

## Archivos

- juego/dias.gd
- juego/dia_martes.gd
- juego/dia_miercoles.gd
- juego/dia_jueves.gd
- juego/dia_viernes.gd
- juego/dia_sabado.gd
- juego/conciencia.gd
- juego/sustos.gd
- juego/corriente.gd (mínimo)
- juego/medicion/dias_dev.gd
- juego/dev.gd
- juego/escenas_dev.gd
- juego/episodio.gd
- juego/turno.gd
- juego/afueras.gd
- juego/personas.gd
- juego/objetos.gd
- juego/interior.gd
- juego/audio.gd
- juego/desvio_auto.gd
- juego/hogar.gd
- todos los consumidores de la lista de corte1
- juego/pruebas/prueba_despistado.gd
- juego/pruebas/prueba_dias_guardado.gd
- juego/pruebas/prueba_dias_dev_*.gd
- juego/pruebas/prueba_conciencia.gd

## Aceptación

`verificar_demo.py` verde con la bandera en los dos valores. Con la bandera nueva, un jugador automático recorre de martes a sábado en el esqueleto y la partida termina sola; guardar y retomar en cada cambio de día funciona; guardar, retomar y saltar al mismo punto dan el mismo volcado de nodos de trama. `prueba_despistado`: los 24 tramos terminan solos antes de su tope, ninguno queda más de 100 s sin pista, `sab_final` nunca más de 40 s mudo. `prueba_conciencia`: 7 / 35 / 22 y las dos salidas del final siempre disponibles. Cada gancho de §5.2 existe y es llamado desde su lugar (una prueba por gancho o una línea en `prueba_tramos`). `gdformat --check` y `copy.py` sin errores; ningún error de Godot en los registros.
