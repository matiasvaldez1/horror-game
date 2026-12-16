# El desvío 2.6 · Pruebas con spoilers

Desde la raíz, `python3 herramientas/verificar_demo.py` corre la regresión completa con Godot en modo headless. Para repetir sólo las incorporaciones de esta versión usá

```sh
python3 herramientas/verificar_demo.py --solo prueba_desvio_conocimiento prueba_desvio_agendas prueba_desvio_cobro prueba_desvio_terror26 prueba_desvio_retiro
```

## Dos vueltas para contrastar decisiones

| Momento | Primera vuelta | Segunda vuelta |
| --- | --- | --- |
| Kiosco | Acercar la foto con F hasta leer VDL 731. Darla vuelta con X y volver a verla. | Seguir la charla sin tocar la foto. |
| El Tala | Preguntar por la cantera a Lito. Volver a hablar con los vecinos y probar otro tema. | Ir directo al mecánico. Nico todavía desconoce quién vive en la casa de la radio. |
| Beto | Preguntar por la patente y comprobar el corte llamando a Elvira desde el fijo. | Nico no debería preguntar por una patente que nunca leyó. |
| Caja | Elegir mal a propósito. Salir y volver a la partida antes de resolver. Se conserva la complicación. | Resolver a la primera. Entre la familia y el Clio sólo debe haber una incidencia por turno. |
| Cantera | Dejar la bici cerca de la cabina, con espacio a los costados. Si cae, levantarla y subir. | Llegar a pie. La bici que quedó en la estación debe seguir en su lugar. |
| Asedio | Mirar la cámara lateral. Esconder la planilla antes de que entre Beto y dejarlo pasar. Busca el papel y se va sin él. | Dejar la planilla a la vista y la puerta sin trabar. Comprobar el robo. |
| Amanecer | Desviar un solo auto de los dos primeros y no advertirle a Mariana. El auto de la grúa debe coincidir con el parte y estar sin ruedas. | Encaminarlos a ambos por la ruta. En el primer plano queda Sergio junto a la ventanilla. |

## Antes de distribuir

- Revisar la foto en una exportación. El archivo `afiches/cumple.svg` se lee como texto y requiere que el importador quede en `keep`.
- Probar el salto durante la grúa y durante el colectivo. Revisar que se apague el motor y que aparezcan las tarjetas del final.
- Guardar en la 2.5.4 durante la carga del Clio. Retomar en la 2.6, terminar la carga, cobrar y comprobar que el registro siga teniendo las dos indicaciones anteriores.
- Jugar en Windows real para evaluar audio, movimiento y rendimiento. Leer el paquete incrustado desde macOS sólo verifica su contenido y la lógica.
