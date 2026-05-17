# Convenciones de diseño de API REST

Valores por defecto razonados para cuando el proyecto no tiene los suyos. Si los tiene, mandan los del proyecto. Los ejemplos usan datos inventados.

Normas citadas: semántica de HTTP en RFC 9110, `PATCH` en RFC 5789, Problem Details en RFC 9457, enlaces web en RFC 8288, cabecera `Sunset` en RFC 8594 y códigos adicionales (428, 429) en RFC 6585. Los textos están en <https://www.rfc-editor.org/>.

## Rutas y nombres

- Recursos en plural y en minúsculas: `/orders`, `/orders/{id}`. Varias palabras, con guiones: `/shipping-addresses`.
- Un estilo para los campos (`snake_case` o `camelCase`) en toda la API. El que ya exista.
- Anidamiento de un nivel como mucho: `/orders/{id}/lines`. Si el hijo tiene identidad propia, también vive arriba: `/lines/{id}`.
- Sin barra final, sin extensión de formato y sin verbos.
- Identificadores opacos para el cliente. No se le pide que los construya ni que los interprete.

## Métodos

| Método | Seguro | Idempotente | Notas |
|---|---|---|---|
| `GET` | Sí | Sí | Nunca modifica estado. Sin cuerpo en la petición |
| `POST` | No | No | Crea bajo una colección o ejecuta una acción. Idempotente solo con clave de idempotencia |
| `PUT` | No | Sí | Reemplaza el recurso entero. Lo que no se envía se pierde |
| `PATCH` | No | Depende | Modifica una parte. Define qué significa enviar `null` frente a omitir el campo |
| `DELETE` | No | Sí | Decide y documenta qué devuelve la segunda llamada: 404 o 204 |

«Seguro» quiere decir que no cambia estado. «Idempotente», que repetir la llamada deja el servidor igual que hacerla una vez, aunque la respuesta pueda variar.

## Códigos de estado

| Código | Cuándo | Error habitual |
|---|---|---|
| 200 | Éxito con cuerpo | Usarlo también para errores |
| 201 | Recurso creado. Lleva `Location` | Devolver 200 al crear |
| 202 | Aceptado, se procesa después. Devuelve dónde consultar el estado | No dar forma de saber cómo acabó |
| 204 | Éxito sin cuerpo | Enviar cuerpo |
| 400 | Petición mal formada: JSON no válido, tipo incorrecto, parámetro desconocido | Usarlo para todo |
| 401 | Falta la autenticación o no es válida | Confundirlo con 403 |
| 403 | Autenticado, pero sin permiso | Revelar con él la existencia de recursos ajenos |
| 404 | No existe, o no es visible para este actor | |
| 409 | El estado actual impide la operación: duplicado, transición no permitida | Usar 400 |
| 412 | No se cumple la precondición (`If-Match`) | |
| 422 | Bien formada, pero no cumple las reglas de validación | Mezclarlo con 400 sin criterio. Elige uno y sé coherente |
| 429 | Demasiadas peticiones. Lleva `Retry-After` | |
| 500 | Fallo del servidor | Devolver detalles internos |
| 503 | No disponible temporalmente. Puede llevar `Retry-After` | |

Para un recurso ajeno, elige entre 403 y 404 con un criterio único. Si la mera existencia es información sensible, 404.

## Errores con Problem Details

Tipo de contenido `application/problem+json`. Campos estándar:

| Campo | Contenido |
|---|---|
| `type` | URI que identifica la clase de problema. Estable: es lo que el cliente compara |
| `title` | Resumen corto, igual para todas las ocurrencias del mismo `type` |
| `status` | El código HTTP, repetido |
| `detail` | Explicación de esta ocurrencia, pensada para quien la recibe |
| `instance` | URI de esta ocurrencia concreta, útil para dar soporte |

Se pueden añadir campos propios. Ejemplo de validación con el detalle por campo:

```json
{
  "type": "https://api.example.com/problems/validation-error",
  "title": "La petición no es válida",
  "status": 422,
  "detail": "Hay 2 campos con errores.",
  "instance": "/orders/requests/7f3a",
  "errors": [
    { "pointer": "/lines/0/quantity", "detail": "Debe ser mayor que 0." },
    { "pointer": "/shipping_address/postal_code", "detail": "Formato no válido." }
  ]
}
```

Ejemplo de conflicto de estado:

```json
{
  "type": "https://api.example.com/problems/order-already-shipped",
  "title": "El pedido ya se ha enviado",
  "status": 409,
  "detail": "El pedido 1042 salió el 3 de marzo y ya no se puede cancelar."
}
```

Documenta la lista de `type` que puede devolver cada operación. Forma parte del contrato.

## Paginación

| | Por cursor | Por desplazamiento |
|---|---|---|
| Petición | `?limit=50&cursor=<valor-opaco>` | `?limit=50&offset=100` |
| Si entran o salen filas | No se repiten ni se saltan | Se repiten o se saltan |
| Saltar a la página N | No | Sí |
| Coste en páginas lejanas | Constante | Crece con el desplazamiento |
| Recuento total | No lo da | Fácil, aunque caro en tablas grandes |

Respuesta habitual con cursor:

```json
{
  "data": [ { "id": "ord_1042" }, { "id": "ord_1041" } ],
  "next_cursor": "b3JkXzEwNDE"
}
```

- El cursor es opaco y codifica el orden y la posición. Sin `next_cursor`, o con valor nulo, no hay más páginas.
- Un cursor no válido o caducado devuelve 400 con su propio `type`.
- `limit` tiene un valor por defecto y un máximo. Por encima del máximo se recorta o se rechaza. Decide cuál y documéntalo.
- Otra opción es devolver los enlaces a las páginas en la cabecera `Link`. Usa la que ya emplee el proyecto.

## Filtros y orden

- Filtro simple: `?status=shipped`. Rangos con sufijo o con operador explícito: `?created_after=2026-01-01`.
- Orden: `?sort=-created_at,id`, con un signo menos para descendente. Siempre termina en un campo único.
- Lista cerrada de campos filtrables y ordenables. Un campo fuera de la lista devuelve 400.
- Las búsquedas complejas que no caben en parámetros se modelan como un recurso de búsqueda con `POST`.

## Idempotencia

La cabecera `Idempotency-Key` es una convención de uso extendido, no un estándar cerrado. Lo que hay que definir:

| Decisión | Opción razonable |
|---|---|
| Quién genera la clave | El cliente, un identificador único por intento lógico |
| Ámbito | Por cliente autenticado y por operación |
| Conservación | Un plazo declarado. Pasado ese plazo, la clave se trata como nueva |
| Misma clave, mismo contenido | Se devuelve la respuesta original, sin repetir el efecto |
| Misma clave, otro contenido | Error con su propio `type` |
| Dos peticiones simultáneas con la misma clave | Una gana. La otra espera o recibe 409 |

## Concurrencia optimista

1. El `GET` devuelve la cabecera `ETag` con la versión del recurso.
2. El cliente envía `If-Match` con ese valor al modificar.
3. Si la versión ya no coincide, el servidor responde 412 y no aplica el cambio.
4. Si la precondición es obligatoria y falta, 428.

## Versionado y compatibilidad

| Cambio | Compatible |
|---|---|
| Añadir un endpoint | Sí |
| Añadir un campo opcional a una respuesta | Sí, si los clientes ignoran lo desconocido |
| Añadir un parámetro opcional a una petición | Sí, si el comportamiento por defecto no cambia |
| Añadir un valor a un enumerado | Depende: rompe a quien lo trata de forma exhaustiva |
| Quitar o renombrar un campo, un parámetro o un endpoint | No |
| Cambiar el tipo o el formato de un campo | No |
| Hacer obligatorio un campo opcional | No |
| Cambiar un valor por defecto, el orden por defecto o un límite | No |
| Cambiar un código de estado o un `type` de error | No |
| Endurecer una validación | No |

Ante una ruptura: versión nueva, las dos conviviendo, uso de la antigua medido, retirada anunciada con fecha (la cabecera `Sunset` sirve para eso) y retirada cuando el uso llegue a cero o venza el plazo.

## Formatos de datos

- Fechas e instantes en ISO 8601 con zona: `2026-03-03T10:15:00Z`. Instantes en UTC.
- Dinero como entero en la unidad menor (`"amount": 1999, "currency": "EUR"`) o como cadena decimal. Nunca en coma flotante.
- Enumerados como cadenas, no como números.
- Ausente y `null` significan lo mismo, o se documenta la diferencia.

## Operaciones largas

`POST` devuelve 202 con `Location` apuntando a un recurso de estado (`/exports/{id}`). Ese recurso expone el estado (`pending`, `running`, `done`, `failed`), el resultado o su enlace, y el error en formato Problem Details si falló.
