---
name: migraciones-bd
description: Planifica un cambio de esquema de base de datos sin parada con expandir y contraer. Define pasos compatibles hacia atrás, el riesgo de bloqueo de cada operación, el relleno por lotes, las consultas de verificación y el plan de vuelta atrás. Entrega el plan por fases; no ejecuta nada contra producción. Úsala cuando el usuario pida «añade esta columna sin parar el servicio», «renombra esta tabla», «planifica esta migración», «¿esta migración bloquea la tabla?», «zero-downtime migration» o «plan this schema change». No la uses para optimizar una consulta, para diseñar un modelo de datos desde cero ni para migrar de framework o de lenguaje.
---

# Migraciones de base de datos sin parada

## Cuándo usarla

Cuando hay que cambiar el esquema o los datos de una base de datos que está en uso y no se puede parar: añadir, quitar o renombrar columnas y tablas, cambiar tipos, añadir restricciones o índices, partir una tabla, rellenar datos. Sobre todo si durante el despliegue conviven dos versiones de la aplicación.

Esta skill entrega un plan y, si se piden, los ficheros de migración. No ejecuta nada contra producción ni contra una base de datos compartida.

No la uses en estos casos:

- **Optimizar una consulta lenta.** Es otro análisis.
- **Diseñar un modelo de datos nuevo.** Sin datos ni tráfico no hay nada que proteger.
- **Cambiar de framework, de lenguaje o de motor.**
- **Una base de datos local de desarrollo** sin datos que conservar. Ahí el cambio se aplica directamente.

## Procedimiento

1. **Reúne los datos que deciden el plan.**
   - **Motor y versión exacta.** El comportamiento de bloqueo cambia entre versiones.
   - **Tablas afectadas y tamaño aproximado,** y si reciben escrituras constantes.
   - **Herramienta de migraciones del proyecto** y cómo se ejecuta. Búscala en `AGENTS.md`, `CLAUDE.md`, `package.json`, `Makefile` o el fichero de build. Averigua si envuelve cada migración en una transacción.
   - **Cómo se despliega:** si conviven la versión vieja y la nueva, y cuánto tiempo.
   - **Quién más usa la tabla:** trabajos en cola, réplicas, informes, otros servicios.

   Si falta el motor, la versión o el tamaño, pregunta. Mientras tanto, lo que digas sobre bloqueos va marcado «por confirmar».
   Avanza cuando sepas qué versiones de la aplicación van a convivir con cada estado del esquema.

2. **Clasifica el cambio.**

   | Tipo | Ejemplos | Patrón |
   |---|---|---|
   | Aditivo | Columna que admite nulos, tabla nueva, índice | Una fase, con la variante segura del motor |
   | Restrictivo | `NOT NULL`, `UNIQUE`, clave foránea, `CHECK` | Crear sin validar, limpiar los datos y validar después |
   | Transformación | Renombrar, cambiar un tipo, partir una columna, mover datos a otra tabla | Expandir y contraer completo |
   | Destructivo | Quitar una columna o una tabla | Contraer, en una entrega aparte, cuando ya nadie lo usa |

3. **Diseña las fases.**
   Para una transformación, la secuencia completa es esta:

   | Fase | Esquema | Aplicación | Vuelta atrás |
   |---|---|---|---|
   | 1. Expandir | Se añade lo nuevo junto a lo viejo | Sin cambios | Borrar lo nuevo |
   | 2. Escritura doble | | Escribe en lo viejo y en lo nuevo. Lee de lo viejo | Desplegar la versión anterior |
   | 3. Relleno | Se copian los datos antiguos, por lotes | | Detener el relleno |
   | 4. Verificación | Consultas de paridad, solo lectura | | |
   | 5. Cambio de lectura | | Lee de lo nuevo. Sigue escribiendo en ambos | Volver a leer de lo viejo |
   | 6. Fin de la escritura doble | | Solo lo nuevo | Limitada: lo viejo empieza a quedarse atrás |
   | 7. Contraer | Se borra lo viejo | | Ninguna. Punto de no retorno |

   La regla que sostiene todo: cada fase es un despliegue independiente y, en cada momento, la versión anterior de la aplicación funciona con el esquema actual. Eso cubre la convivencia durante el despliegue y es lo que permite volver atrás.
   Tres cosas no se hacen nunca en una sola migración sobre una tabla en uso: renombrar, cambiar un tipo y añadir `NOT NULL` sin valor por defecto.
   Avanza cuando puedas decir, fase por fase, qué lee y qué escribe cada versión de la aplicación.

4. **Evalúa el bloqueo de cada operación.**
   Para cada sentencia de esquema: qué bloqueo toma, si reescribe la tabla, si la recorre entera y cuánto puede durar con ese tamaño. Consulta `referencias/operaciones-peligrosas.md` y la documentación de la versión exacta.
   - Un bloqueo corto también hace cola. Si hay una transacción larga abierta, la sentencia espera, y todo lo que llega después espera detrás de ella. Fija un tiempo máximo de espera de bloqueo y reintenta.
   - Los índices se crean con la variante concurrente o en línea del motor.
   - Las restricciones se crean en dos pasos: primero sin validar y después la validación.
   - El cambio de esquema y el relleno de datos no van en la misma migración.

   Lo que no puedas confirmar se dice, con la propuesta de ensayarlo en una copia con volumen representativo. No prometas que una operación no bloquea.

5. **Diseña el relleno por lotes.**
   - Por rangos de clave primaria, no con desplazamiento.
   - Lotes acotados y una transacción por lote. Se empieza con lotes pequeños y se ajusta midiendo.
   - Pausa entre lotes, vigilando la carga y el retraso de las réplicas.
   - Idempotente: la condición del `UPDATE` excluye lo ya rellenado, y así se puede reanudar tras un corte.
   - No pisa lo que la escritura doble ya dejó más reciente.
   - Vive fuera de la migración de esquema, como un script o una tarea que se puede parar y reanudar.

6. **Escribe las consultas de verificación.**
   Antes de cambiar la lectura: filas pendientes de rellenar, divergencias entre lo viejo y lo nuevo (con comparación segura para nulos) y recuentos. Todas de solo lectura.
   Cada consulta lleva su resultado esperado y qué hacer si no coincide.
   Avanza a la fase de cambio de lectura solo con las divergencias a cero.

7. **Define la vuelta atrás de cada fase.**
   Cómo se revierte, qué datos se perderían (las escrituras hechas solo en lo nuevo) y cuál es el punto de no retorno.
   Antes de contraer hace falta evidencia de que nadie lee ni escribe lo viejo (búsqueda en el código, otros consumidores, un tiempo de observación acordado) y una copia de seguridad cuya restauración se haya probado.
   Un `DROP` no se deshace con otra migración. La estructura vuelve; los datos no.

8. **Entrega el plan.**
   Si te piden los ficheros de migración, créalos con la herramienta del proyecto y su convención de nombres. Puedes ejecutarlos contra una base de datos local desechable para comprobar la sintaxis. Contra cualquier otra, no.

## Qué entregas

1. **Datos de partida:** motor y versión, tablas, tamaño, forma de despliegue y lo que queda por confirmar.
2. **Tipo de cambio** y patrón elegido.
3. **Plan por fases:**

   | Fase | Cambio de esquema | Cambio de aplicación | Riesgo de bloqueo | Verificación | Vuelta atrás |
   |---|---|---|---|---|---|
   | 1 | `ALTER TABLE users ADD COLUMN display_name text` | Ninguno | Bloqueo breve. Con tiempo máximo de espera | La columna existe y la aplicación sigue respondiendo | `DROP COLUMN display_name` |

   La fila es un ejemplo.
4. **Relleno:** clave, tamaño de lote, condición de idempotencia y cómo se reanuda.
5. **Consultas de verificación,** en SQL, con su resultado esperado.
6. **Punto de no retorno** y condiciones para contraer.

El plan distingue lo propuesto de lo ejecutado. No autoriza a nadie a actuar en producción.

## Errores frecuentes

- **Renombrar una columna en una migración.** La versión de la aplicación que sigue desplegada deja de encontrarla.
- **Cambio de esquema y despliegue de código «a la vez».** No existe ese instante: siempre hay un intervalo en que conviven.
- **Dar por inocuo un bloqueo corto** sin contar con la transacción larga que lo hace esperar.
- **Rellenar millones de filas en un solo `UPDATE`.** Una transacción enorme, con bloqueos largos y retraso en las réplicas.
- **Verificar solo con recuentos.** Los totales coinciden aunque los valores difieran.
- **Contraer en la misma entrega que el cambio de lectura.** Se pierde la vuelta atrás justo cuando más falta puede hacer.
- **Presentar la migración inversa de un borrado como vuelta atrás.** Recupera la columna vacía.
- **Afirmar el comportamiento de bloqueo de memoria,** sin mirar la versión del motor.

## Ficheros de apoyo

- [Operaciones peligrosas en PostgreSQL y MySQL, con su alternativa](referencias/operaciones-peligrosas.md)
