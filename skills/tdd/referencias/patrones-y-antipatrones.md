# Patrones y antipatrones de TDD

Material de consulta para el ciclo. Los ejemplos son ilustrativos y no dependen de ningún lenguaje.

## En qué orden escribir los tests

El orden decide cuánto código obliga a escribir cada test. Un buen orden hace crecer la implementación a pasos pequeños.

1. **Caso degenerado.** Entrada vacía, cero, nada que hacer. Obliga a crear la interfaz y poco más.
2. **Un caso normal.** El ejemplo más simple de la regla principal.
3. **Un segundo caso normal distinto.** Obliga a generalizar lo que el primero resolvió con una constante.
4. **Límites.** El valor exacto del corte, el máximo, el duplicado.
5. **Errores.** Entrada no válida, dependencia que falla.

Si un test te obliga a escribir más de unas pocas líneas de producción, el paso era demasiado grande. Aparca ese test y busca uno intermedio.

## Un test que discrimina

- **Tres partes visibles:** preparar, actuar, comprobar. Una sola acción por test.
- **Una razón para fallar.** Si un test puede romperse por dos reglas distintas, son dos tests.
- **Esperado literal.** `assert total == 42`, no `assert total == price * qty`. Repetir el cálculo en el test repite también el fallo.
- **Nombre con el comportamiento,** no con el método: «un cupón caducado no descuenta» dice más que «test_apply_2».
- **Datos mínimos.** Solo los campos que influyen en el resultado. El resto, valores por defecto de un constructor de datos de prueba.

Prueba rápida de que discrimina: imagina que la función devuelve siempre lo mismo. ¿El test lo notaría?

## Costuras según la dependencia

| El código depende de | Costura | Qué prueba el test |
|---|---|---|
| El reloj del sistema | Recibe el instante como parámetro o un reloj inyectado | La decisión en instantes fijos: justo antes, justo en el límite y justo después |
| Valores aleatorios o identificadores generados | Generador inyectado, o comprobar propiedades en lugar de valores | Que el resultado cumple la regla sea cual sea el valor |
| Un servicio remoto | Interfaz propia delante del cliente y un doble en el test | La decisión local ante cada respuesta: éxito, error, tiempo agotado |
| La base de datos | Repositorio con doble en memoria para la lógica, y test de integración aparte para las consultas | La regla de negocio sin arrancar la base de datos |
| El sistema de ficheros | Directorio temporal del propio test | El contenido leído y escrito de verdad, en un sitio desechable |
| Variables de entorno o estado global | Leerlas una vez en el borde y pasar el valor hacia dentro | La lógica con valores explícitos |
| Un método sin valor de retorno | Observar el efecto: estado guardado, mensaje emitido, llamada al colaborador | Que el efecto ocurre con los datos correctos |

Abrir la costura es un cambio de estructura. Se hace con los tests existentes en verde y antes de escribir el test nuevo, no mezclado con él.

## Qué doble usar

| Doble | Sirve para | Riesgo |
|---|---|---|
| Valor fijo (stub) | Dar una respuesta preparada a la unidad que se prueba | Ninguno especial. Es la opción por defecto |
| Implementación en memoria (fake) | Colaboradores con estado, como un repositorio | Que se desvíe del real. Conviene un test de contrato que pasen los dos |
| Espía o mock con verificación de llamadas | Efectos que solo se ven como llamada: enviar un correo, publicar un evento | Acoplar el test a la implementación. Verifica el qué, no el cómo ni el cuántas veces salvo que importe |

Regla práctica: se sustituye lo que no es tuyo o es lento, y se usa de verdad lo que es tuyo y rápido.

## Corregir un fallo conocido

1. Escribe el test que reproduce el fallo con la entrada exacta que lo provoca.
2. Míralo fallar con el mismo síntoma que se reportó. Si falla de otra forma, no es ese fallo.
3. Corrige. El test pasa.
4. Pregúntate qué otro valor cercano tendría el mismo problema y añádelo a la lista.

## Antipatrones

| Señal | Por qué es un problema | Qué hacer |
|---|---|---|
| El test pasó a la primera y se dio por bueno | No se sabe si puede fallar | Comprobar que falla con una implementación equivocada |
| El test replica la implementación paso a paso | Cualquier refactor lo rompe sin que haya fallo | Comprobar el resultado observable |
| Varios `assert` de reglas distintas en un test | El primer fallo oculta los demás | Un test por regla |
| Test con `if`, bucles o cálculos | La lógica del test también puede fallar | Datos literales y casos separados |
| Preparación de cuarenta líneas | El diseño tiene demasiadas dependencias | Constructor de datos de prueba, o extraer la decisión a una función sin efectos |
| Esperas con `sleep` | Lento e intermitente | Reloj inyectado o esperar por condición |
| Tests que dependen del orden | Fallan al ejecutarlos aislados o en paralelo | Cada test prepara y limpia su estado |
| Se cambió el esperado para que pasara | El test ya no protege la regla | Revertir el esperado y arreglar la producción |
| Código de producción solo para tests | La interfaz pública se ensucia | Probar por el punto público o inyectar la dependencia |
