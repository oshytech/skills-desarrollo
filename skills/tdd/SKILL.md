---
name: tdd
description: Implementa un comportamiento nuevo o una corrección ya entendida con el ciclo rojo, verde y refactor, un test cada vez, visto fallar por el motivo correcto antes de escribir el mínimo código que lo pasa. Entrega el código, sus tests y el registro de cada ciclo. Úsala cuando el usuario pida «hazlo con TDD», «test primero», «empieza por el test», «test-driven» o «write the failing test first», y al implementar lógica con reglas y casos límite. No la uses para decidir qué probar en un proyecto entero, para cubrir con tests un código que no se va a cambiar ni para investigar un fallo cuya causa se desconoce.
---

# Desarrollo guiado por tests

## Cuándo usarla

Cuando hay que escribir comportamiento nuevo, o corregir un fallo cuya causa ya se conoce, y ese comportamiento se puede observar desde fuera: un valor devuelto, un estado guardado, un mensaje emitido, una respuesta. Rinde más cuantas más reglas y casos límite tenga la lógica.

No la uses en estos casos:

- **Decidir qué merece pruebas en un proyecto o en un módulo.** Eso es planificar la estrategia de pruebas y no se escribe código.
- **Cubrir con tests un código que no va a cambiar.** Ahí no hay ciclo: los tests nacen verdes.
- **Un fallo de causa desconocida.** Primero se investiga. El test de regresión llega cuando la causa está demostrada.
- **Un requisito ambiguo.** Si no puedes escribir un ejemplo con entrada y resultado esperado, falta acordar el comportamiento. Pregunta antes de escribir el primer test.

## Procedimiento

1. **Prepara el terreno.**
   Localiza el comando de tests y la forma de ejecutar un solo test en `AGENTS.md`, `CLAUDE.md`, `package.json`, `Makefile` o el fichero de build. No supongas el framework.
   Abre dos o tres tests vecinos y sigue sus convenciones: ubicación, nombres, estilo de aserción, dobles.
   Ejecuta los tests de la zona antes de tocar nada. Si ya hay alguno rojo, apúntalo como fallo de partida y no lo arregles de paso.
   Avanza cuando hayas visto pasar un test existente con el comando del proyecto.

2. **Escribe la lista de comportamientos.**
   Desglosa el encargo en comportamientos observables, uno por línea, cada uno con entrada y resultado esperado. Ordénalos del más simple al más complejo: el caso que obliga a crear la interfaz, la regla principal, los límites y, al final, los errores.
   La lista es de trabajo. Se le añaden líneas cuando aparecen casos nuevos, y no se implementa nada que no esté en ella.
   Avanza cuando el usuario reconocería en la lista su encargo. Si una línea es dudosa, pregunta por esa línea.

3. **Rojo: un test para el primer comportamiento pendiente.**
   Un solo test, por la interfaz pública más pequeña que vea el efecto. El nombre dice el comportamiento. El valor esperado se escribe a mano, no se calcula con la lógica que se va a probar.
   Ejecútalo y lee el fallo. Tiene que fallar por el motivo correcto:

   | Lo que ves | Qué es | Qué haces |
   |---|---|---|
   | Falla la aserción y muestra el valor actual frente al esperado | Rojo válido | Pasa al verde |
   | No compila o no importa porque la función aún no existe | Rojo a medias | Crea el esqueleto vacío y ejecuta otra vez hasta ver fallar la aserción |
   | Falla el montaje: ejecutor ausente, fixture rota, conexión caída | No es rojo | Arregla el montaje. Nada de código de producción todavía |
   | Pasa a la primera | El comportamiento ya existía o el test no discrimina | Comprueba si el test fallaría con una implementación equivocada. Si no, reescribe la aserción. Si ya existía, táchalo de la lista |

   No escribas producción hasta haber visto el rojo válido.

4. **Verde: el mínimo código que pasa ese test.**
   Mínimo quiere decir sin ramas, parámetros ni generalizaciones que ningún test exija todavía. Si basta con devolver una constante, se devuelve. El siguiente test obligará a generalizar.
   Ejecuta el test nuevo y después los vecinos (el fichero o el módulo). Si se rompe uno que pasaba, la regresión es tuya y se arregla antes de seguir.
   La aserción no se debilita para llegar al verde. La expectativa de un test antiguo solo se cambia si el encargo cambia ese comportamiento, y entonces se dice.

5. **Refactor: en verde y solo sobre lo que acabas de tocar.**
   Quita duplicación, mejora nombres, extrae. Un movimiento cada vez y tests después de cada uno. Si aparece un rojo, deshaz ese movimiento.
   Los tests también se refactorizan: datos legibles y ninguna lógica dentro.
   Limpiar el resto del módulo no forma parte del ciclo.

6. **Repite desde el paso 3** con el siguiente comportamiento hasta vaciar la lista.
   Cierra con la suite completa del proyecto. Si es inviable por tiempo o por entorno, ejecuta la del módulo y dilo.

### Cuando el código no se deja probar

No abandones el ciclo ni escribas un test que dependa de la red o del reloj real. Abre antes una costura, en un cambio separado y con los tests existentes en verde:

- **Dependencia creada dentro** (reloj, aleatorio, cliente HTTP, base de datos): pásala por parámetro o por constructor, con el valor real por defecto.
- **Decisión enterrada** en un método enorme o en un controlador: extráela a una función sin efectos y prueba esa función.
- **Zona sin tests** que da miedo tocar: escribe primero un test de caracterización del comportamiento actual por el punto público más cercano.
- **Sin salida razonable** (código generado, entorno ausente, framework que lo impide): para y dilo. Propón la alternativa, sea un test de integración o una comprobación manual documentada, y deja decidir al usuario.

Las costuras por tipo de dependencia y los dobles adecuados están en `referencias/patrones-y-antipatrones.md`.

## Qué entregas

El código y sus tests, sin commit salvo que te lo pidan, y este registro:

| N.º | Comportamiento | Test | Rojo visto | Cambio de producción | Verde |
|---|---|---|---|---|---|
| 1 | Carrito vacío cuesta 0 | `test_empty_cart_costs_zero` | `AssertionError: 4 != 0` | Devolver 0 si no hay artículos | Sí, y 12 vecinos |

La fila es un ejemplo. «Rojo visto» lleva el mensaje literal del fallo, recortado.

Debajo del registro:

- **Estado final.** Comando ejecutado y resultado: cuántos tests, cuántos fallan.
- **Fallos de partida.** Tests que ya estaban rojos antes de empezar.
- **Pendiente.** Líneas de la lista sin hacer y por qué.
- **Costuras abiertas.** Cambios hechos para poder probar, si los hubo.

Si el ciclo se bloqueó (no hay ejecutor, el entorno no arranca), dilo en la primera línea y señala en qué paso quedó.

## Errores frecuentes

- **Escribir varios tests y luego toda la implementación.** Se pierde la señal de qué código exige cada test.
- **Aceptar cualquier rojo.** Un error de import no demuestra que el test compruebe el comportamiento.
- **Escribir el test después y contarlo como ciclo.** De un test que nunca has visto fallar no sabes si puede fallar.
- **Implementar de más «ya que estoy».** Código sin un test que lo exija es código sin probar.
- **Probar detalles internos**, como qué método privado se llama y cuántas veces. Esos tests se rompen con cada refactor y no detectan fallos reales.
- **Poner dobles en todo.** Si el test solo verifica que se llamó al doble, no prueba nada.
- **Refactorizar en rojo, o saltarse el refactor porque ya está verde.**
- **Decir «todo pasa» tras ejecutar solo el test nuevo.**

## Ficheros de apoyo

- [Patrones y antipatrones: orden de los tests, costuras, dobles](referencias/patrones-y-antipatrones.md)
