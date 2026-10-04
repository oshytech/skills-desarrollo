# Catálogo de skills

Las quince skills del pack: cuándo se activa cada una, qué entrega y qué ficheros de apoyo trae. La carpeta de cada skill está en `skills/<nombre>/`, y además de lo que figura en la tabla incluye `evals/activacion.json` y `evals/evals.json`.

Todas se pueden llamar por su nombre: `/nombre` en Claude Code y `$nombre` en Codex. Lo habitual es no hacerlo: describes la tarea y el agente carga la que corresponde.

## Las quince

| Skill | Se activa cuando | Entrega | Ficheros de apoyo |
|---|---|---|---|
| [`analisis-legacy`](skills/analisis-legacy/SKILL.md) | Heredas un código que no conoces y tienes que entenderlo antes de tocarlo | Mapa del sistema: puntos de entrada, módulos, flujos, dependencias, zonas calientes, tests, cómo se construye, riesgos y preguntas. Cada dato va marcado como verificado, documentado o inferido | `plantillas/mapa-del-sistema.md`, `scripts/zonas-calientes.sh` |
| [`spec-funcional`](skills/spec-funcional/SKILL.md) | Hay una petición vaga y hace falta concretar qué debe hacer antes de programar | Especificación con problema, alcance y fuera de alcance, ejemplos, criterios de aceptación en Dado, Cuando, Entonces, supuestos marcados y preguntas abiertas | `plantillas/spec.md` |
| [`adr`](skills/adr/SKILL.md) | Se toma una decisión de arquitectura difícil de revertir y hay que dejar constancia | ADR numerado con contexto, decisión, alternativas y consecuencias. Antes valora si la decisión lo merece. Gestiona estados y sustituciones | `plantillas/adr.md`, `scripts/nuevo-adr.sh` |
| [`diseno-api-rest`](skills/diseno-api-rest/SKILL.md) | Diseñas o revisas una API REST, o quieres saber si un cambio rompe a los clientes | Tabla de operaciones con rutas, métodos y códigos, formato de errores con Problem Details, paginación, idempotencia y clasificación de compatibilidad | `referencias/convenciones.md` |
| [`plan-implementacion`](skills/plan-implementacion/SKILL.md) | Ya está claro qué hay que construir y toca dividirlo en tareas | Plan de tareas pequeñas y verticales, cada una con criterios que cubre, ficheros, test, comando de verificación y dependencias, con lo arriesgado al principio | `plantillas/plan.md` |
| [`estrategia-testing`](skills/estrategia-testing/SKILL.md) | Quieres decidir qué probar y en qué nivel, o saber qué huecos de tests importan | Plan de pruebas: qué se prueba en cada nivel, riesgos cubiertos y sin cubrir, tests frágiles o lentos y las tres primeras acciones | `plantillas/plan-de-pruebas.md` |
| [`migraciones-bd`](skills/migraciones-bd/SKILL.md) | Hay que cambiar el esquema de una base de datos con la aplicación en marcha | Plan por fases de expandir y contraer, riesgo de bloqueo de cada sentencia, relleno por lotes, consultas de verificación y vuelta atrás por fase | `referencias/operaciones-peligrosas.md` (PostgreSQL y MySQL) |
| [`tdd`](skills/tdd/SKILL.md) | Implementas un comportamiento nuevo o arreglas un fallo conocido con el test por delante | El código y sus tests, más un registro de ciclos: comportamiento, test, rojo visto, cambio y verde | `referencias/patrones-y-antipatrones.md` |
| [`refactor-seguro`](skills/refactor-seguro/SKILL.md) | Quieres mejorar la estructura de un código sin cambiar lo que hace | Tests de caracterización, plan de movimientos de un solo tipo y el refactor aplicado paso a paso, con los fallos encontrados apuntados aparte | `referencias/movimientos.md` |
| [`depuracion-sistematica`](skills/depuracion-sistematica/SKILL.md) | Algo falla y la causa no es evidente | Informe del fallo: síntoma, reproducción, hipótesis descartadas, causa raíz demostrada, arreglo con test de regresión y código hermano revisado | `referencias/tecnicas.md`, `plantillas/informe-de-fallo.md` |
| [`revision-codigo`](skills/revision-codigo/SKILL.md) | Pides revisar un diff, una rama o una PR antes de integrarla | Informe con hallazgos comprobados, cada uno con gravedad, fichero y línea, escenario de fallo y arreglo propuesto, y un veredicto | `referencias/categorias.md`, `plantillas/informe.md` |
| [`revision-seguridad`](skills/revision-seguridad/SKILL.md) | Pides revisar un cambio desde el punto de vista de la seguridad | Hallazgos por clase de fallo con gravedad, escenario de abuso y mitigación, y el estado de las diez clases revisadas | `referencias/clases-de-fallo.md` |
| [`commits-convencionales`](skills/commits-convencionales/SKILL.md) | Pides hacer commit, dividir cambios mezclados o redactar mensajes | Commits atómicos con mensajes Conventional Commits y el porqué en el cuerpo, propuestos o creados según lo que pidas. No hace push | `referencias/tipos-y-ejemplos.md` |
| [`pull-request`](skills/pull-request/SKILL.md) | Has terminado una rama y vas a pedir revisión | Lista previa (tests, lint, autorrevisión, tamaño) y título y descripción con qué, por qué, cómo probarlo y riesgos. Crea la PR solo si lo pides | `plantillas/descripcion.md` |
| [`documentacion-tecnica`](skills/documentacion-tecnica/SKILL.md) | Hay que escribir o actualizar un README, una guía, una referencia o una guía de operación | El documento, derivado del código, con los comandos comprobados y un registro de lo que se ha verificado y lo que no | `plantillas/readme.md`, `plantillas/guia-de-operacion.md` |

## Cuál usar cuando dudas

Algunas tareas se parecen. Las descripciones de las skills están escritas para separarlas, y esta tabla te sirve a ti para pedir lo que quieres.

| Si lo que quieres es | Usa | Y no |
|---|---|---|
| Saber qué debe hacer una funcionalidad | `spec-funcional` | `plan-implementacion`, que parte de eso ya decidido |
| Dejar escrito por qué se eligió una opción | `adr` | `documentacion-tecnica`, que explica cómo se usa o se opera algo |
| Encontrar fallos en un cambio | `revision-codigo` | `revision-seguridad`, que solo mira clases de fallo de seguridad y lo hace más a fondo |
| Arreglar un fallo cuya causa no conoces | `depuracion-sistematica` | `tdd`, que sirve cuando ya sabes qué comportamiento falta o falla |
| Mejorar un código sin cambiar su comportamiento | `refactor-seguro` | `tdd`, que añade o cambia comportamiento |
| Entender un código antes de decidir nada | `analisis-legacy` | `refactor-seguro`, que necesita saber ya qué estructura se busca |
| Decidir qué tests hacen falta | `estrategia-testing` | `tdd`, que los escribe uno a uno mientras implementa |
| Cambiar el contrato de una API | `diseno-api-rest` | `migraciones-bd`, que se ocupa del esquema de la base de datos |
| Registrar los cambios en git | `commits-convencionales` | `pull-request`, que empieza cuando los commits ya están hechos |

## Cómo se encadenan

Cada skill funciona sola. Cuando una tarea recorre el ciclo entero, este es el orden en que suelen entrar:

1. `analisis-legacy`, si el código es desconocido.
2. `spec-funcional`, para fijar el comportamiento.
3. `adr` y `diseno-api-rest`, si hay una decisión de arquitectura o un contrato que definir.
4. `plan-implementacion`, con `estrategia-testing` y `migraciones-bd` cuando el trabajo lo pide.
5. `tdd` o `refactor-seguro` para cada tarea, y `depuracion-sistematica` cuando algo falla sin causa clara.
6. `revision-codigo` y `revision-seguridad` sobre el resultado.
7. `commits-convencionales`, `pull-request` y `documentacion-tecnica` para entregarlo.

Ninguna skill llama a otra. El paso de una a la siguiente lo decides tú o lo decide el agente por lo que le pidas.

## Lo que comparten

- Detectan los comandos del proyecto en `AGENTS.md`, `CLAUDE.md`, `package.json`, `Makefile` o el fichero de build. No suponen un lenguaje ni un framework.
- No hacen push, no crean PR, no ejecutan contra servicios compartidos y no borran nada salvo que lo pidas.
- Dicen lo que no han podido comprobar en lugar de darlo por bueno.
- Usan el mismo esquema de secciones, explicado en [Anatomía de una skill](guia/anatomia-de-una-skill.md).
