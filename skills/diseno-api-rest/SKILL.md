---
name: diseno-api-rest
description: Diseña o revisa el contrato de una API REST, con recursos y nombres, métodos y códigos de estado, errores con Problem Details (RFC 9457), paginación, filtros, idempotencia, versionado y compatibilidad con clientes existentes. Entrega la tabla de operaciones con ejemplos y las decisiones abiertas. Úsala cuando el usuario pida «diseña los endpoints», «¿cómo modelo esta API?», «revisa el diseño de esta API», «¿este cambio rompe a los clientes?», «design this REST API» o «review these endpoints». No la uses para documentar una API que ya existe tal cual, para implementar controladores ni para auditar su seguridad.
---

# Diseño de API REST

## Cuándo usarla

Cuando hay que decidir el contrato HTTP de una API antes de implementarla o de cambiarla: un recurso nuevo, unos endpoints nuevos, la revisión de un diseño propuesto o la duda de si un cambio rompe a los clientes que ya existen.

No la uses en estos casos:

- **Describir una API que ya existe** sin cambiarla. Eso es documentación de referencia.
- **Implementar** los controladores o los clientes.
- **Auditar la seguridad.** Aquí se decide qué código devuelve la falta de permiso, no si el control está bien hecho.
- **Interfaces que no son REST,** como GraphQL, gRPC o eventos. Tienen otras convenciones.

## Procedimiento

1. **Reúne el contexto y las convenciones que ya hay.**
   Quién consume la API (interfaz propia, terceros, otros servicios) y qué necesita hacer con ella, como lista de casos de uso.
   Si el proyecto ya tiene API, lee sus rutas, su formato de error, su paginación, su estilo de nombres y su versionado. Busca una especificación OpenAPI y una guía de estilo. La coherencia con lo existente manda sobre las preferencias de esta skill. Si lo existente tiene un problema, se propone aparte como recomendación.
   Avanza cuando tengas los casos de uso y las convenciones detectadas.

2. **Modela recursos, no acciones.**
   Sustantivos en plural e identificadores estables y opacos. Anida solo cuando el hijo no existe sin el padre, y un nivel como mucho.
   Lo que no encaja en crear, leer, modificar y borrar se modela como un recurso que representa el hecho (`POST /orders/{id}/cancellation`) o como un cambio de estado. Un verbo en la ruta es el último recurso y se documenta como excepción.
   El modelo de la API no es el de la base de datos. No expongas columnas internas, ni identificadores correlativos si enumerarlos es un problema.

3. **Asigna métodos y códigos, también los de error.**

   | Método | Uso | Éxito habitual |
   |---|---|---|
   | `GET` | Leer. No cambia nada | 200 |
   | `POST` | Crear, o una acción que no es idempotente | 201 con `Location`, o 202 si se procesa después |
   | `PUT` | Reemplazar entero. Idempotente | 200 o 204 |
   | `PATCH` | Modificar una parte | 200 o 204 |
   | `DELETE` | Borrar. Idempotente | 204 |

   Para cada operación define qué devuelve cuando falta la autenticación (401), falta el permiso (403), el recurso no existe o no es visible para ese actor (404), la entrada no es válida (400 o 422, según lo que ya use el proyecto) y el estado no lo permite (409). Un diseño que solo describe el caso feliz está a medias.
   La tabla completa de códigos está en `referencias/convenciones.md`.

4. **Define el formato de error.**
   Problem Details (RFC 9457): tipo de contenido `application/problem+json` y los campos `type`, `title`, `status`, `detail` e `instance`. Un `type` estable por clase de problema, porque el cliente decide por el `type` y no por el texto. Los errores de validación llevan una extensión con el detalle por campo.
   Nada de trazas, consultas ni mensajes internos en la respuesta.
   Si el proyecto ya tiene otro formato de error en uso, se mantiene el suyo y la migración se propone aparte.

5. **Diseña las colecciones.**
   Toda colección que pueda crecer se pagina desde el primer día, con un tamaño por defecto y un máximo.
   - **Paginación:** por cursor salvo motivo en contra, porque no se descoloca cuando entran o salen filas. Por desplazamiento solo en conjuntos pequeños y estables, o si la interfaz necesita saltar a una página concreta.
   - **Orden:** uno por defecto, declarado, y con un desempate único (el identificador) para que dos filas con el mismo valor no bailen entre páginas.
   - **Filtros:** parámetros de consulta con el nombre del campo, de una lista cerrada. Un filtro desconocido se rechaza con 400 en lugar de ignorarse.

6. **Decide la repetición y la concurrencia.**
   Una creación con efectos que no se pueden repetir (pagos, pedidos, envíos) admite una clave de idempotencia que manda el cliente. Define su ámbito, cuánto se conserva, qué se responde a una repetición (la respuesta original) y qué a la misma clave con otro contenido (un error).
   Si perder una escritura concurrente importa, usa `ETag` con `If-Match` y responde 412 cuando la versión no coincide.

7. **Fija el versionado y comprueba la compatibilidad.**
   La regla es no romper. Añadir un campo opcional a una respuesta, un endpoint o un parámetro opcional es compatible. Quitar o renombrar un campo, cambiar un tipo, hacer obligatorio lo opcional, cambiar un valor por defecto, el orden por defecto o un código de estado es incompatible. Añadir un valor a un enumerado depende de cómo lo trate el cliente, y hay que mirarlo.
   Si hay ruptura, hace falta una versión nueva con la estrategia que ya use el proyecto (si no hay ninguna, un prefijo `/v1` en la ruta), un periodo de convivencia y una fecha de retirada anunciada.
   Cuando revises un cambio sobre una API existente, lista cada diferencia y clasifícala como compatible, incompatible o dependiente del cliente, con el motivo.

8. **Contrasta el contrato con los casos de uso.**
   Recorre cada caso de uso del paso 1 con las operaciones definidas. Cuenta las llamadas que necesita y busca el dato que falta en alguna respuesta.
   Avanza cuando cada caso de uso se resuelva con las operaciones de la tabla.

## Qué entregas

1. **Recursos y consumidores,** en unas líneas.
2. **Tabla de operaciones:**

   | Método y ruta | Qué hace | Entrada | Éxito | Errores | Se puede repetir |
   |---|---|---|---|---|---|
   | `POST /orders` | Crea un pedido | Cuerpo con líneas y dirección. Cabecera `Idempotency-Key` | 201, `Location` y el pedido | 400 validación, 401, 403, 409 sin existencias | Sí, con la misma clave |

   La fila es un ejemplo.
3. **Ejemplos:** una petición con su respuesta de éxito y una respuesta de error en `application/problem+json`.
4. **Decisiones transversales:** errores, paginación, filtros y orden, idempotencia, concurrencia y versionado. Cada una con lo elegido y el motivo, o «no aplica» con el motivo.
5. **Compatibilidad,** si se cambia una API existente: la tabla de diferencias clasificadas.
6. **Decisiones abiertas,** con quién puede cerrarlas.

Si el proyecto mantiene una especificación OpenAPI, ofrece actualizarla. No la edites sin que te lo pidan.

## Errores frecuentes

- **Verbos en las rutas:** `/getUser`, `/createOrder`. El método ya dice la acción.
- **Devolver 200 con un campo `error` en el cuerpo.** Los clientes, los proxys y la monitorización se guían por el código de estado.
- **Paginar «cuando haga falta».** Añadir paginación después es un cambio incompatible.
- **Ordenar por fecha sin desempate.** Dos filas del mismo instante aparecen repetidas o desaparecen entre páginas.
- **Dar por compatible un cambio de valor por defecto** porque el esquema no cambia.
- **Copiar el modelo de la base de datos** a la API, con sus nombres de columna y sus claves internas.
- **Mensajes de error con detalles internos** o con datos de otros usuarios.
- **Imponer las convenciones de esta skill** a un proyecto que ya tiene las suyas.

## Ficheros de apoyo

- [Convenciones de diseño: códigos, errores, paginación, idempotencia y versionado](referencias/convenciones.md)
