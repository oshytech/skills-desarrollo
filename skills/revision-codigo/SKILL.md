---
name: revision-codigo
description: Revisa un diff, una rama o una pull request en busca de fallos de corrección, casos límite, gestión de errores, concurrencia y tests que no prueban nada, y entrega hallazgos comprobados con gravedad, fichero y línea, escenario de fallo y arreglo propuesto. Úsala cuando el usuario pida «revisa este cambio», «revísame la rama», «échale un ojo a mi PR», «code review», «review this diff» o «¿está listo para mergear?», y antes de abrir una pull request. No la uses para cambios de solo formato, para una auditoría centrada en seguridad, para corregir el código revisado ni para auditar un repositorio entero.
argument-hint: "[rama-o-pr]"
---

# Revisión de código

## Cuándo usarla

Cuando hay un cambio delimitado (un diff, una rama, una pull request, un rango de commits) y alguien tiene que decidir si se integra. También como última pasada sobre tu propio trabajo antes de pedir revisión a otra persona.

No la uses en estos casos:

- **Cambios de solo formato.** Eso es trabajo del formateador y del linter del proyecto.
- **Auditoría de seguridad.** Aquí la seguridad es una categoría entre siete. Si el cambio toca autenticación, permisos, entrada externa o secretos, haz la revisión general, dilo en el informe y recomienda una revisión de seguridad específica.
- **Repositorio entero.** Sin un cambio delimitado este método no tiene por dónde empezar.
- **Arreglar lo revisado.** Esta skill informa y no edita. Se corrige después, si el usuario lo pide a la vista del informe.

## Procedimiento

1. **Delimita qué entra en la revisión.**
   Si la invocación trae una rama, un número de PR o un rango de commits, ese es el objeto. Si no, revisa la rama actual contra su base.
   La base es la rama de destino de la PR o, si no hay PR, la rama principal del repositorio. Compara desde el ancestro común (`git diff <base>...HEAD`) para no arrastrar cambios ajenos que hayan entrado en la base.
   Los cambios sin confirmar entran solo si el usuario lo pide. Si hay dos bases posibles y el diff cambia según cuál elijas, pregunta.
   Avanza cuando puedas enumerar los commits y los ficheros que entran.

2. **Entiende la intención antes de leer código.**
   Lee la descripción de la PR, los mensajes de commit, la incidencia enlazada y la spec si la hay. Escribe en dos frases qué pretende el cambio y qué no debería alterar.
   Sin intención no se distingue un fallo de una decisión. Si no consigues averiguarla, pregunta antes de seguir.

3. **Lee el diff entero y el contexto que toca.**
   Todos los ficheros: también los borrados, los tests, las migraciones y la configuración. Un fichero que te saltas es un fichero que das por bueno.
   Por cada función, tipo o contrato modificado abre la definición completa y al menos un llamador. El diff enseña las líneas que cambian, no las que dependían de ellas.
   Apunta lo que no has podido leer (código generado, binarios, dependencias) para declararlo en el informe.
   Avanza cuando puedas explicar qué hace el cambio sin mirar el diff.

4. **Repasa por categorías, una pasada cada una.**
   Corrección, casos límite, errores, concurrencia, seguridad, rendimiento y tests. Las preguntas de cada categoría y las señales que las delatan están en `referencias/categorias.md`.
   Salta una categoría solo si el cambio no tiene superficie para ella (no hay concurrencia en una función pura) y dilo en el informe.
   De aquí salen sospechas. Todavía no son hallazgos.

5. **Comprueba cada sospecha antes de escribirla.**
   - Sigue el camino de código desde una entrada alcanzable hasta el efecto. Si ninguna entrada real llega ahí, descártala.
   - Busca lo que la desmentiría: una validación anterior, una transacción que lo envuelve, un tipo que lo impide, un test que ya cubre el caso.
   - Si se puede ejecutar, ejecútalo: el test existente o una reproducción mínima. Los comandos salen de `AGENTS.md`, `CLAUDE.md`, `package.json`, `Makefile` o el fichero de build del proyecto, nunca de suponer el stack.
   - Si no puedes comprobarla porque falta código o entorno, pásala a «Preguntas» con lo que haría falta para resolverla. No la conviertas en un hallazgo de gravedad baja.

   Avanza cuando cada sospecha esté confirmada, descartada o convertida en pregunta.

6. **Asigna gravedad por el efecto.**

   | Gravedad | Criterio | Consecuencia |
   |---|---|---|
   | Bloqueante | Pérdida o corrupción de datos, acceso indebido, caída, o resultado incorrecto en un camino habitual | No se integra así |
   | Importante | Resultado incorrecto en un caso límite alcanzable, error tragado o mal propagado, test que no falla cuando debería | Se arregla antes de integrar o se acuerda una incidencia |
   | Menor | Coste de mantenimiento concreto: duplicación que ya diverge, nombre que induce a error, complejidad sin motivo | A criterio del autor |

   Lo que no cabe en la tabla no se comenta: formato, estilo que cubre un linter, preferencias sin coste demostrable y código que el cambio no toca.

7. **Escribe el informe y da un veredicto.**
   Usa `plantillas/informe.md`. Un hallazgo por fila, ordenados por gravedad. El arreglo propuesto es el cambio mínimo que impide el fallo, no una reescritura.
   El veredicto es uno de tres: «Listo para integrar», «Listo si se resuelven los importantes» o «No integrar todavía».

## Qué entregas

Un informe con este orden:

1. **Alcance.** Base y punta comparadas, intención del cambio en dos frases, y qué no se ha podido leer o ejecutar.
2. **Veredicto.** Una línea con el motivo.
3. **Hallazgos.** Tabla con gravedad, `fichero:línea`, escenario de fallo (entrada o secuencia concreta y qué ocurre) y arreglo propuesto.
4. **Preguntas.** Sospechas sin comprobar, cada una con la evidencia que falta.
5. **Comprobaciones.** Comandos ejecutados y su resultado, o por qué no se ejecutó nada.

Si no hay hallazgos, escribe «Sin hallazgos comprobados» y mantén el alcance y las comprobaciones. Un informe vacío que no dice qué se miró no sirve para decidir.

Un hallazgo bien escrito tiene esta forma (ejemplo):

```text
Importante · src/billing/quote.py:41
Escenario: carrito con un solo artículo y cupón del 100 %. `total` vale 0 y la división
de la línea 41 lanza ZeroDivisionError. El llamador (checkout.py:88) no la captura y la
petición termina en un 500.
Arreglo: tratar `total == 0` antes de calcular el porcentaje y devolver 0.
```

## Errores frecuentes

- **Señalar una línea sin comprobar que alguna entrada real llega a ella.** Eso es ruido, y con tres falsos positivos el autor deja de leer el informe.
- **Revisar solo las líneas añadidas.** Los fallos de un cambio suelen estar en el código que no cambió y dependía de lo que sí.
- **Esconder una duda como hallazgo «menor».** Una duda es una pregunta y va en su sección.
- **Rellenar con comentarios de estilo cuando no hay nada grave.** Un informe corto es un resultado válido.
- **Proponer una reescritura como arreglo.** Se propone el cambio mínimo. Una mejora mayor, si la hay, es trabajo aparte.
- **Corregir el código durante la revisión.** Cambia el objeto revisado y nadie ha pedido ese cambio.
- **Escribir «los tests pasan» sin haberlos ejecutado en esta sesión.** Si no se ejecutaron, se dice.

## Ficheros de apoyo

- [Categorías de revisión: preguntas, señales y comprobación](referencias/categorias.md)
- [Plantilla del informe de revisión](plantillas/informe.md)
