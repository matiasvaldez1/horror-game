# Movimiento en la demo 1.0

En **Ajustes → Teclas para caminar** se puede elegir una letra o una flecha para cada dirección. Esc cancela la asignación y otro Esc vuelve a Ajustes. Los tres esquemas rápidos se conservan. La configuración personalizada reemplaza WASD y cada flecha reasignada deja de mover la cámara.

Se rechazan teclas repetidas, combinaciones con modificadores y acciones reservadas de juego. El esquema queda en `user://ajustes.cfg` y se refleja en la pausa, el relevo y el modo de exploración. «Restablecer» vuelve a WASD.

**1.0.1.** También se reasignan usar, tomar, dejar, inspeccionar, girar, enderezar, apurar, celular y ronda (letras, Tab, Shift, Ctrl, Alt, Bloq Mayús o un botón del mouse que no sea el izquierdo). Se guardan como teclas físicas y se muestran con la letra del teclado de quien juega (en AZERTY, «ZQSD»). `nico.traducir()` devuelve cada acción a su tecla de fábrica antes de que llegue a `turno.gd`, a la pausa y a las pantallas: los menús se recorren con las teclas de caminar elegidas y se confirman con la de usar. Las ayudas leen la tecla asignada (`{tecla_usar}`…).

**Verificación.** La prueba de ajustes usa un archivo temporal aislado. Reasigna ↑ J K L, simula las cuatro pulsaciones físicas, verifica que W deje de mover al jugador y que ↑ no incline la cámara, recarga la escena y restablece los valores. También cubre cancelación, conflictos y datos inválidos. La prueba de copy comprueba el aviso de exploración y las variables de las ayudas.

Pasaron `prueba_ajustes.gd` en modo headless y con ventana de Godot, y `prueba_copy.gd` en modo headless. [Captura del editor](../../../capturas/1.0/producto/teclas.png).
