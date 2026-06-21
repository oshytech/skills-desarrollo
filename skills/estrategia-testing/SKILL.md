---
name: estrategia-testing
description: Decide qué se prueba en cada nivel (unitario, integración, extremo a extremo) en un proyecto concreto, localiza los huecos de cobertura que importan según el riesgo y señala los tests frágiles. Entrega un plan de pruebas en tabla, priorizado; no escribe los tests. Úsala cuando el usuario pida «¿qué deberíamos testear?», «revisa nuestra cobertura», «los tests no nos dan confianza», «plan de pruebas», «test strategy» o «what should we test?». No la uses para escribir un test concreto, para implementar una funcionalidad test a test ni para averiguar por qué falla un test.
---

# Estrategia de testing

## Cuándo usarla

Cuando la pregunta es qué probar y dónde, no cómo escribir un test. Un proyecto con pocos tests, o con muchos que no dan confianza. Una suite lenta o intermitente. Un módulo crítico antes de un cambio grande. El alcance puede ser el proyecto entero, un módulo o un flujo.

No la uses en estos casos:

- **Escribir un test concreto** o implementar algo test a test. Ahí ya se sabe qué probar.
- **Un test que falla** y no se sabe por qué. Eso es investigar un fallo.
- **Subir el porcentaje de cobertura** como objetivo. Explica por qué ese número no mide protección y ofrece el enfoque por riesgo.

Esta skill entrega un plan. No escribe tests ni instala herramientas.

## Procedimiento

1. **Acota y averigua qué duele.**
   Fija el alcance. Después, el motivo de la petición: fallos que llegan a producción, miedo a tocar una zona, suite lenta, tests intermitentes. El motivo decide qué va primero en el plan. Si no está claro, pregunta.

2. **Inventaría lo que hay.**
   Localiza cómo se ejecutan los tests en `AGENTS.md`, `CLAUDE.md`, `package.json`, `Makefile`, el fichero de build y la configuración de integración continua.
   Clasifica los tests por lo que atraviesan, no por el nombre de su carpeta, y define cada nivel para este proyecto en una frase:

   | Nivel | Qué atraviesa | A concretar en este proyecto |
   |---|---|---|
   | Unitario | Lógica sin entrada ni salida | Qué se sustituye y cuánto tarda |
   | Integración | Tu código con algo real: base de datos, cola, ficheros, un cliente HTTP | Qué se arranca de verdad y qué se sustituye |
   | Extremo a extremo | El sistema arrancado, desde su interfaz externa | Qué entorno necesita y qué flujos recorre |

   Recoge los datos que el proyecto ya da: tests por nivel, duración de la suite, tests desactivados, cobertura si ya se mide.
   Lee una muestra de tests de cada nivel. Fíjate en si las aserciones comprueban el efecto y en cuánto se sustituye con dobles.
   Avanza cuando puedas decir qué arranca cada nivel y cuánto tarda.

3. **Lista los riesgos.**
   Qué puede fallar y qué costaría. Fuentes:
   - Flujos que mueven dinero, datos personales o permisos.
   - Zonas que cambian mucho o que acumulan arreglos, según el historial de git.
   - Integraciones con sistemas externos.
   - Lógica con muchas reglas y casos.
   - Código que nadie se atreve a tocar.

   A cada riesgo, impacto y probabilidad en alto, medio o bajo, con el motivo en una frase. No inventes cifras.

4. **Cruza riesgos con tests.**
   Para cada riesgo, la pregunta es qué test se pondría rojo si esto se rompiera.

   | Estado | Significa |
   |---|---|
   | Cubierto | Hay un test con una aserción sobre el efecto |
   | Parcial | El código se ejecuta en algún test, pero no se comprueba el efecto, solo se recorre el camino feliz, o un doble sustituye justo la frontera que había que probar |
   | Sin cubrir | Ningún test fallaría |

   La cobertura de líneas sirve para encontrar código que nunca se ejecuta. No dice que lo ejecutado esté comprobado.

5. **Asigna cada hueco al nivel más barato que lo detecta.**
   - Reglas de negocio, cálculos y validaciones: unitario.
   - Consultas, mapeos, transacciones, serialización y contratos con terceros: integración contra lo real. Un doble no demuestra que la consulta funcione.
   - Que las piezas estén bien conectadas en los flujos críticos: unos pocos tests de extremo a extremo, solo por los caminos principales.
   - Lo que un nivel barato ya prueba no se repite en uno caro.
   - Lo que no merece un test automático se dice, con la alternativa: comprobación manual documentada o vigilancia en producción.

6. **Localiza los tests frágiles y los lentos.**
   Señales: dependen del reloj, del orden de ejecución, de la red o de datos compartidos; usan esperas fijas; la integración continua los reintenta; llevan tiempo desactivados.
   Separa lo observado (historial de integración continua, ejecuciones repetidas) de lo que sospechas por lectura.
   Para cada uno, la causa probable y qué hacer: fijar el reloj, dar a cada test sus datos, esperar por condición o borrarlo si no protege nada.

7. **Prioriza y entrega.**
   Ordena por impacto y probabilidad, y a igualdad por coste. Señala las tres primeras acciones.
   Di qué se deja sin cubrir a propósito y por qué. Un plan que lo cubre todo no se ejecuta.

## Qué entregas

Un plan con la estructura de `plantillas/plan-de-pruebas.md`:

1. **Alcance y motivo.**
2. **Niveles en este proyecto.** La tabla del paso 2, concretada.
3. **Plan por riesgo:**

   | Prioridad | Riesgo | Impacto y probabilidad | Estado actual | Nivel | Test propuesto | Coste |
   |---|---|---|---|---|---|---|
   | 1 | Un reembolso parcial devuelve más de lo cobrado | Alto, media: la lógica cambió tres veces este trimestre | Parcial: solo se prueba el reembolso total (`tests/refunds/test_full.py`) | Unitario | Reembolso parcial de un pedido con descuento, y dos reembolsos parciales seguidos | Bajo |

   La fila es un ejemplo.
4. **Tests frágiles o lentos,** con causa, evidencia y propuesta.
5. **Primeras tres acciones.**
6. **Sin cubrir a propósito.**

Marca como «no verificado» todo lo que no hayas podido comprobar leyendo o ejecutando: duraciones, intermitencias, cobertura.

## Errores frecuentes

- **Proponer un porcentaje de cobertura como meta.** Se puede llegar al número sin proteger nada.
- **Recomendar «más tests» en general,** sin riesgo, nivel ni caso.
- **Clasificar por carpeta.** Un test en `unit/` que arranca la base de datos es de integración y tarda como tal.
- **Dar por cubierta una integración** porque el test unitario llama a un doble.
- **Poner en extremo a extremo lo que cabe en un unitario.** La suite se vuelve lenta y frágil y se deja de ejecutar.
- **Llamar frágil a un test lento,** o al revés. Son problemas distintos con arreglos distintos.
- **Empezar a escribir tests** cuando lo pedido era el plan.

## Ficheros de apoyo

- [Plantilla de plan de pruebas](plantillas/plan-de-pruebas.md)
