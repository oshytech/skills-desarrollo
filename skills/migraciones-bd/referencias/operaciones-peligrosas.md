# Operaciones peligrosas y su alternativa

Describe el comportamiento de PostgreSQL 12 o posterior y de MySQL 8.0 y 8.4 con InnoDB. El comportamiento de bloqueo cambia entre versiones: antes de fiarte de una fila, compruébala en la documentación de la versión exacta que usa el proyecto y ensáyala en una copia con volumen parecido.

Documentación oficial:

- PostgreSQL: <https://www.postgresql.org/docs/current/sql-altertable.html>, <https://www.postgresql.org/docs/current/sql-createindex.html> y <https://www.postgresql.org/docs/current/explicit-locking.html>
- MySQL: <https://dev.mysql.com/doc/refman/8.4/en/innodb-online-ddl-operations.html> y <https://dev.mysql.com/doc/refman/8.4/en/metadata-locking.html>

## Lo que vale para los dos motores

- **La cola de bloqueos.** Una sentencia de esquema necesita un bloqueo exclusivo, aunque sea un instante. Si hay una transacción abierta que ha tocado la tabla, la sentencia espera. Mientras espera, las consultas nuevas sobre esa tabla esperan detrás de ella. Una operación «instantánea» puede así detener el tráfico durante todo lo que dure la transacción larga.
- **Tiempo máximo de espera.** Ejecuta cada cambio de esquema con un límite de espera corto y reintenta si no entra. Es preferible un fallo rápido a una cola.
- **Réplicas.** Una operación larga se repite en cada réplica y la retrasa.
- **Renombrar es rápido y aun así rompe.** El motor lo hace en un instante. Lo que falla es la aplicación que sigue usando el nombre antiguo.

## PostgreSQL

Límite de espera para la sesión:

```sql
SET lock_timeout = '5s';
```

| Operación | Qué ocurre | Alternativa |
|---|---|---|
| `ADD COLUMN` que admite nulos, sin valor por defecto | Solo metadatos. Bloqueo exclusivo breve | Directa, con límite de espera |
| `ADD COLUMN ... DEFAULT <constante>` | Desde la versión 11 no reescribe la tabla | Directa, con límite de espera |
| `ADD COLUMN ... DEFAULT <expresion-volatil>` (por ejemplo, un UUID aleatorio o la hora de cada fila) | Reescribe la tabla entera con bloqueo exclusivo | Añadir sin valor por defecto, rellenar por lotes y fijar el valor por defecto después |
| `ALTER COLUMN ... SET NOT NULL` | Recorre la tabla con bloqueo exclusivo | Añadir `CHECK (col IS NOT NULL) NOT VALID`, validarla y entonces `SET NOT NULL`: desde la versión 12 aprovecha la restricción ya validada y no recorre la tabla |
| `ADD CONSTRAINT ... CHECK` o `FOREIGN KEY` | Valida todas las filas mientras bloquea | Crear con `NOT VALID` y ejecutar después `VALIDATE CONSTRAINT`, que usa un bloqueo que permite leer y escribir |
| `ADD CONSTRAINT ... UNIQUE` o clave primaria | Construye el índice con la tabla bloqueada | `CREATE UNIQUE INDEX CONCURRENTLY` y después `ADD CONSTRAINT ... USING INDEX` |
| `CREATE INDEX` | Bloquea las escrituras mientras se construye | `CREATE INDEX CONCURRENTLY` |
| `ALTER COLUMN ... TYPE` | En general reescribe tabla e índices con bloqueo exclusivo. Algunas ampliaciones, como aumentar la longitud de un `varchar`, no | Columna nueva, escritura doble, relleno y cambio de lectura |
| `DROP COLUMN` | Rápida: marca la columna como eliminada. El espacio no se recupera al momento | Directa, cuando ya nadie la usa |
| `RENAME COLUMN` o `RENAME TO` | Rápida. Rompe a la aplicación desplegada | Expandir y contraer |
| `VACUUM FULL`, `CLUSTER` | Reescriben la tabla con bloqueo exclusivo | Evitarlas en una tabla en uso |

Sobre `CREATE INDEX CONCURRENTLY`:

- No puede ejecutarse dentro de un bloque de transacción. Si la herramienta de migraciones envuelve cada migración en una transacción, hay que desactivarlo para esa migración con el mecanismo que ofrezca la herramienta.
- Si falla, deja un índice marcado como no válido. Hay que borrarlo antes de reintentar.
- Tarda más que la versión normal y espera a que terminen las transacciones abiertas.

Secuencia para una clave foránea sin bloqueo largo:

```sql
ALTER TABLE orders
  ADD CONSTRAINT orders_customer_fk
  FOREIGN KEY (customer_id) REFERENCES customers (id) NOT VALID;

ALTER TABLE orders VALIDATE CONSTRAINT orders_customer_fk;
```

Son dos migraciones separadas. La primera protege las filas nuevas desde ese momento. La segunda comprueba las antiguas.

## MySQL con InnoDB

Límite de espera para la sesión, en segundos (el valor por defecto es de un año):

```sql
SET SESSION lock_wait_timeout = 5;
```

Pide siempre el algoritmo de forma explícita. Si el motor no puede hacerlo así, la sentencia falla al momento en lugar de pasar en silencio a una copia completa de la tabla:

```sql
ALTER TABLE users ADD COLUMN display_name VARCHAR(200) NULL, ALGORITHM=INSTANT;
ALTER TABLE users ADD INDEX idx_users_display_name (display_name), ALGORITHM=INPLACE, LOCK=NONE;
```

| Operación | Qué ocurre | Alternativa |
|---|---|---|
| Añadir una columna | `INSTANT` en 8.0.12 o posterior (en cualquier posición desde 8.0.29). Hay un límite de cambios instantáneos acumulados por tabla | Directa, con `ALGORITHM=INSTANT` |
| Quitar una columna | `INSTANT` desde 8.0.29. Antes reconstruía la tabla | Directa, cuando nadie la usa |
| Renombrar una columna | Solo metadatos. Rompe a la aplicación desplegada | Expandir y contraer |
| Añadir un índice secundario | `INPLACE`, permite lecturas y escrituras | Directa, con `ALGORITHM=INPLACE, LOCK=NONE` |
| Cambiar el tipo de una columna | Solo `COPY`: copia la tabla y bloquea las escrituras | Columna nueva, escritura doble, relleno y cambio de lectura |
| Ampliar un `VARCHAR` | `INPLACE` si no cambia el número de bytes que guardan la longitud (hasta 255 bytes, o de 256 en adelante). Cruzar ese límite exige `COPY` | Comprobar el tamaño en bytes según el juego de caracteres |
| Pasar una columna a `NOT NULL` | `INPLACE`, pero reconstruye la tabla | Planificarla como operación larga, o una herramienta de cambio de esquema en línea |
| Añadir una clave foránea | `INPLACE` solo con `foreign_key_checks` desactivado. Si no, `COPY` | Valorar el riesgo de desactivar la comprobación y verificar los datos antes |
| Añadir o cambiar la clave primaria | Reconstruye la tabla | Operación larga planificada |

Además:

- Las sentencias de esquema no son transaccionales: cada una hace un commit implícito. Una migración con tres sentencias que falla en la segunda deja la primera aplicada. Una sentencia por migración.
- En tablas muy grandes, las operaciones que copian o reconstruyen la tabla se suelen hacer con una herramienta de cambio de esquema en línea, que crea una copia, la mantiene sincronizada y la intercambia al final. Si el proyecto ya usa una, sigue su procedimiento.

## Ejemplo completo: renombrar una columna

Se quiere que `users.fullname` pase a llamarse `display_name`. Datos y nombres inventados.

| Fase | Entrega | Contenido |
|---|---|---|
| 1 | Migración | Añadir `display_name`, que admite nulos |
| 2 | Aplicación | Escribir en las dos columnas. Leer de `fullname` |
| 3 | Tarea | Rellenar `display_name` por lotes |
| 4 | Verificación | Consulta de divergencias a cero |
| 5 | Aplicación | Leer de `display_name`. Seguir escribiendo en las dos |
| 6 | Aplicación | Dejar de escribir `fullname` |
| 7 | Migración | Borrar `fullname`, tras el periodo de observación |

La escritura doble se puede hacer en la aplicación o con un disparador en la base de datos. En la aplicación es más visible y se retira con un despliegue. El disparador cubre también a otros escritores, y hay que acordarse de borrarlo.

Relleno, un lote:

```sql
UPDATE users
SET display_name = fullname
WHERE id > :ultimo_id AND id <= :ultimo_id + 5000
  AND display_name IS NULL
  AND fullname IS NOT NULL;
```

La condición `display_name IS NULL` lo hace idempotente y evita pisar lo que la escritura doble ya ha puesto. El tamaño del lote es un punto de partida y se ajusta midiendo.

Verificación antes de la fase 5. El resultado esperado es 0 en los dos casos:

```sql
-- PostgreSQL
SELECT COUNT(*) FROM users WHERE display_name IS DISTINCT FROM fullname;

-- MySQL
SELECT COUNT(*) FROM users WHERE NOT (display_name <=> fullname);
```

Los dos operadores tratan dos nulos como iguales y un nulo frente a un valor como distintos. Con `<>` a secas, las filas con un nulo no aparecerían en el recuento.

## Antes de contraer

- [ ] Ninguna versión desplegada de la aplicación lee ni escribe lo viejo.
- [ ] Se ha buscado el nombre en el código, en las consultas de informes, en los trabajos programados y en otros servicios.
- [ ] Ha pasado el periodo de observación acordado.
- [ ] Existe una copia de seguridad y se ha probado a restaurarla.
- [ ] Quien opera el servicio sabe que este paso no tiene vuelta atrás.
