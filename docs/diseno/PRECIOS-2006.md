# Precios de noviembre de 2006

Toda la plata del juego está en pesos de noviembre de 2006. Este documento registra cada monto visible, su referencia y si es dato o estimación. Sirve para que nadie agregue plata de otra época.

## Referencias de la época

- **Dólar:** alrededor de $ 3,07 a $ 3,10 durante todo 2006. El tipo de cambio estuvo administrado.
- **Salario mínimo:** $ 760 desde agosto de 2006 y $ 800 desde noviembre de 2006.
- **Nafta súper:** precio de pizarra en provincia de Buenos Aires alrededor de $ 1,85 a $ 1,99 por litro, con valores contenidos por acuerdos de precios. **Gasoil:** alrededor de $ 1,40 a $ 1,55.
- Con un sueldo de playero cercano al mínimo, **cualquier monto de cuatro cifras es mucha plata**: un auto usado, una deuda grande. Por eso `herramientas/copy.py` y `pruebas/prueba_copy.gd` rechazan montos en miles («$ 1.200», «20 mil», «mil pesos», «lucas») salvo la lista blanca `MILES_PERMITIDOS`.

Las cifras de referencia vienen de la memoria de la época y de la cobertura periodística que se recuerda. En esta revisión **no se pudo confirmar con una fuente en línea** el precio exacto de la nafta ni el de las entradas de noviembre de 2006: las búsquedas devolvieron solo precios actuales. Cada fila indica si es dato o estimación. Si aparece una fuente concreta, como un diario de la época o el histórico de la Secretaría de Energía, conviene anotarla acá.

## Montos en el juego

| Monto | Dónde | Cuenta | Veredicto |
|---|---|---|---|
| Súper $ 1,889/L, gasoil $ 1,439/L | `playa.gd` (`PRECIO_SUPER`, `PRECIO_GASOIL`), `cartel.surtidor_precio` | Dentro del rango de pizarra de 2006 | Estimación verosímil. Se mantiene. |
| Treinta de súper: 15,88 L, $ 30,00 | `mundo.ticket.cuerpo`, `mariana.chapa`, `mundo.surtidor1.carga_super` | 30 / 1,889 = 15,88 | Cierra. |
| Derbi y Cola-Coca 1,5 L: $ 6,70; paga con $ 10 y recibe $ 3,30 | `episodio.gd` (`PRECIO`), `camionero.*` | Atado barato alrededor de $ 2,70 a $ 3,00 más gaseosa de 1,5 L en shop de ruta alrededor de $ 3,70 a $ 4,00 | Estimación verosímil, con el recargo de estación. Se mantiene. |
| Gomería: parche $ 8, cámara $ 25, balanceo $ 6 | `cartel.pizarra_gomeria`, `carteles.py` | Gomería rural de 2006: parche de auto entre $ 5 y $ 10, balanceo por rueda entre $ 5 y $ 8, cámara entre $ 20 y $ 35 | Estimación verosímil. Se mantiene. |
| Pizarra vieja: cubierta 13 a $ 45 | `carteles.py` (lo borrado) | Cubierta usada de rodado 13. Una nueva costaba alrededor de $ 90 a $ 120 | Verosímil como usada. Se mantiene. |
| Libro de Tito: «Debe $ 40», «parche … $ 8» | `gomeria.sabado_11_mendez` | Saldo adeudado de dos recapadas y el mismo precio de parche que la pizarra | Cierra con la pizarra. |
| Falcon 81 a $ 4.500 | `afiches.py` (falcon) | Unos US$ 1.460. Falcon de 25 años, con GNC, en clasificado rural y «o permuto». En buen estado se pedían entre $ 6.000 y $ 9.000 | Estimación. Es barato, lo que es coherente con un aviso apurado del interior. **Único monto en miles permitido.** |
| Los Patricios en La Plata: campo $ 58, platea $ 85 | `afiches.py` (patricios) | Estadios de rock nacional en 2006: campo entre $ 40 y $ 60, platea entre $ 70 y $ 100 | Estimación. Está en el borde alto, que es coherente con un estadio grande. Se mantiene. El sábado 25/11/2006 cae sábado. |
| Las Pulgas: anticipada $ 12, en puerta $ 15 | `afiches.py` (pulgas) | Banda local en un polideportivo | Verosímil. |
| Callejeritos: $ 8; baile de Damas Gratarola: caballeros $ 6 | `afiches.py` | Club de pueblo | Verosímil. |
| Cerveza Kilmes 1 L retornable $ 2,80 | `afiches.py` (kilmes) | Litro retornable en 2006: alrededor de $ 2,50 a $ 3,00 | Verosímil. |
| Fernet Branco 750 cc $ 14,50 | `afiches.py` (fernet) | Alrededor de $ 14 a $ 17 | Verosímil. |
| Manáus 2,25 L retornable $ 1,90 | `afiches.py` (manaus) | Segunda marca: alrededor de $ 1,80 a $ 2,20 | Verosímil. |
| Yerba Playadita 1 kg $ 5,20 | `afiches.py` (playadita) | Alrededor de $ 5 a $ 6 | Verosímil. |
| Promo café y 2 medialunas $ 2,50 | `afiches.py` (promo_cafe) | Café chico de estación: alrededor de $ 2 a $ 2,50. Con medialunas, en bar: $ 3,50 a $ 5 | Barato pero aceptable para una promo. Se mantiene. |
| Helados $ 1,50 | `etiquetas.py` | Palito de agua | Verosímil. |
| Vuelto y billetes del cajón | `objeto.billete`, `mostrador.*` | Montos chicos que calcula el código | Sin montos en miles. |

No hubo que corregir ningún monto, así que no se regeneraron los SVG.

## Cómo agregar plata nueva

1. Usar valores de 2006 (tomar como guía la tabla de arriba) y escribirlos con coma decimal (`$ 6,70`).
2. Correr `python3 herramientas/copy.py`. Si el monto pasa de mil, el chequeo falla.
3. Si el monto en miles es legítimo, como un auto o una deuda, agregarlo a `MILES_PERMITIDOS` en `herramientas/copy.py` **y** en `juego/pruebas/prueba_copy.gd`, y sumar una fila acá con su cuenta.
