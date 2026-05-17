---
name: plan-implementacion
description: Convierte una especificación o un comportamiento ya acordado en un plan de implementación con tareas pequeñas, cada una con sus ficheros, su test, su comando de verificación y sus dependencias, ordenadas con lo arriesgado primero. Entrega el plan en tabla; no implementa. Úsala cuando el usuario pida «planifica la implementación», «divide esto en tareas», «¿por dónde empiezo?», «plan de trabajo», «implementation plan» o «break this down into tasks». No la uses mientras no esté claro qué debe hacer el producto, para ejecutar las tareas ni para estimar plazos o repartir trabajo entre personas.
---

# Plan de implementación

## Cuándo usarla

Cuando el qué está decidido (hay una especificación, una incidencia con criterios o un acuerdo claro en la conversación) y el trabajo no cabe en una sola tarea: toca varios módulos, tiene riesgo o lo van a ejecutar varias personas o agentes.

No la uses en estos casos:

- **Aún no está claro qué debe pasar.** Primero se especifica. Si al planificar aparece una ambigüedad que cambia el comportamiento, para esa parte y pregunta.
- **El cambio es una sola tarea.** Se hace, no se planifica.
- **Estimar horas o repartir entre personas.** Este plan ordena el trabajo, no el calendario.

Esta skill entrega el plan y espera. No empieza a implementar.

## Procedimiento

1. **Extrae los criterios que hay que cubrir.**
   Lista los criterios de aceptación con su identificador. Si la fuente no los numera, asígnales uno (`CA-1`, `CA-2`). Lista también lo que queda fuera.
   Lo que no responda a un criterio no entra en el plan.

2. **Explora el código antes de proponer nada.**
   Para cada criterio, localiza dónde se implementa hoy lo más parecido, qué ficheros habría que tocar y qué forma tienen aquí un endpoint, un test o una migración.
   Busca los comandos reales de tests, lint y build en `AGENTS.md`, `CLAUDE.md`, `package.json`, `Makefile` o el fichero de build.
   Distingue las rutas que existen, porque las has visto, de los ficheros nuevos que propones siguiendo la convención de los vecinos. No escribas una ruta que no hayas comprobado.
   Avanza cuando sepas, por criterio, por dónde entra el cambio y dónde irían sus tests.

3. **Identifica lo que puede tumbar el plan.**
   Busca el supuesto que, si resulta falso, obliga a rehacerlo: una librería que quizá no soporte algo, una migración sobre una tabla grande, una integración sin entorno de pruebas, un requisito de rendimiento.
   Para cada uno, define una comprobación pequeña con resultado de sí o no, y di qué decisión depende de ella.

4. **Corta en tareas.**
   - **Verificable.** Cada tarea termina con un test que pasa o un comando con un resultado esperado. «Se comprueba a ojo» no vale.
   - **Vertical cuando se pueda.** Una tarea atraviesa las capas para un comportamiento pequeño. «Todo el modelo» y después «toda la API» deja sin nada comprobable hasta el final.
   - **Pequeña.** Cabe en un commit que se revisa de una sentada y toca pocos ficheros. Si su descripción necesita una «y», son dos.
   - **En verde.** El proyecto compila y los tests pasan al acabar cada tarea. Lo incompleto queda sin punto de entrada o detrás de una bandera.
   - **Autónoma.** Quien la ejecute no ha leído esta conversación. La tarea dice qué hacer, dónde y cómo se sabe que está hecha.

   Cada tarea lleva estos campos: identificador, resultado, criterios que cubre, ficheros (marcando los nuevos), test, comando de verificación con su resultado esperado y dependencias.

5. **Ordena.**
   1. Las comprobaciones de riesgo del paso 3.
   2. El esqueleto de extremo a extremo: el camino más simple que cruza todas las capas.
   3. Las reglas y los casos límite.
   4. El pulido: mensajes, documentación.

   Las dependencias se escriben. Marca las tareas que pueden ir en paralelo porque no comparten ficheros ni dependen entre sí.
   Las migraciones de datos y los cambios de contrato van antes que el código que los usa y tienen que ser compatibles con el código anterior.

6. **Comprueba el plan antes de entregarlo.**
   - Cada criterio está cubierto por alguna tarea, y ninguna tarea se queda sin criterio (salvo las comprobaciones de riesgo).
   - Ninguna tarea usa algo que crea una tarea posterior.
   - Los comandos existen en el proyecto. Lo que no hayas podido confirmar se marca «por confirmar».

   Entrega el plan y espera a que lo aprueben.

## Qué entregas

El plan, con la estructura de `plantillas/plan.md`:

1. **Objetivo** en una frase, y la fuente de los criterios.
2. **Riesgos,** cada uno con su comprobación y la decisión que depende de ella.
3. **Tareas,** en orden:

   | ID | Resultado | Criterios | Ficheros | Test | Verificación | Depende de |
   |---|---|---|---|---|---|---|
   | T-3 | El endpoint `GET /orders/export` devuelve el CSV de un mes | CA-1 | `src/orders/routes.py`, `src/orders/export.py` (nuevo), `tests/orders/test_export.py` (nuevo) | Mes con dos pedidos devuelve dos filas con las columnas acordadas | `make test` pasa y el test nuevo está en la salida | T-2 |

   La fila es un ejemplo.
4. **Cobertura.** Cada criterio con las tareas que lo cubren.
5. **Por confirmar.** Rutas, comandos o supuestos sin verificar, y las preguntas que han salido.

Si el proyecto guarda los planes en algún sitio (`docs/planes`, `docs/plans` o el que digan sus instrucciones), guárdalo ahí. Si no, entrégalo en la conversación.

## Errores frecuentes

- **Planificar sin abrir el código.** Salen rutas inventadas y tareas que no encajan con cómo está hecho el proyecto.
- **Tareas por capa:** «backend», «frontend», «tests». Ninguna se puede verificar sola y los tests quedan para el final.
- **Dejar lo incierto para el final,** cuando ya está construido todo lo que dependía de ello.
- **El mismo comando genérico en todas las tareas,** sin decir qué resultado distingue que esa tarea está hecha.
- **Tareas que dan por sabido el contexto:** «implementar lo hablado».
- **Meter trabajo que ningún criterio pide,** como refactors de paso o mejoras.
- **Empezar a implementar** la primera tarea sin que nadie haya aprobado el plan.

## Ficheros de apoyo

- [Plantilla de plan de implementación](plantillas/plan.md)
