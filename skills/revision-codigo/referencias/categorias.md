# Categorías de revisión

Una pasada por categoría. En cada una encontrarás qué preguntar, qué señales del diff suelen esconder el fallo y cómo comprobar la sospecha antes de escribirla. Los ejemplos son ilustrativos.

## Corrección

¿El código hace lo que dice la intención, en el camino normal?

- Condiciones invertidas o incompletas: `<` por `<=`, `and` por `or`, una negación de más tras reordenar un `if`.
- Valores por defecto que cambian: un parámetro nuevo cuyo defecto no reproduce el comportamiento anterior.
- Contratos rotos: la función devuelve ahora `null`, una lista vacía o lanza donde antes no lo hacía. Abre los llamadores.
- Renombrados a medias: el campo cambia en el código y no en la serialización, la consulta, la plantilla o la configuración.
- Código borrado que alguien seguía usando. Busca referencias por nombre también en texto: reflexión, rutas, nombres de eventos.

**Comprobación.** Elige una entrada concreta y recórrela línea a línea por la versión nueva. Compárala con la intención del cambio, no con tu idea de lo que el código debería hacer.

## Casos límite

¿Qué pasa en los bordes de cada entrada que toca el cambio?

| Borde | Valores que probar |
|---|---|
| Vacío | Colección sin elementos, cadena vacía, cero, `null` u opcional ausente |
| Uno y muchos | Un solo elemento, el último de una página, el tamaño máximo admitido |
| Fronteras | El valor exacto del corte, cambio de día, de mes, de horario de verano y de zona horaria |
| Repetición | La misma clave dos veces, entradas desordenadas, la misma petición enviada dos veces |
| Texto | Unicode, espacios al principio o al final, mayúsculas y minúsculas, longitud máxima |
| Números | Negativos, desbordamiento, redondeo de decimales cuando es dinero |

**Comprobación.** Para cada borde que aplique, localiza la rama que lo trata. Si no hay rama ni test, sigue qué ocurre de verdad con ese valor hasta un efecto visible.

## Errores

¿Qué ocurre cuando algo de lo que el cambio depende falla?

- Excepciones tragadas: un `catch` vacío, o que registra y deja continuar el flujo con un estado a medias.
- Errores convertidos en éxito: devolver un valor por defecto cuando la lectura ha fallado.
- Trabajo parcial: tres escrituras y falla la segunda. ¿Qué queda aplicado? ¿Hay transacción o compensación?
- Recursos que no se liberan en el camino de error: ficheros, conexiones, bloqueos.
- Reintentos: ¿la operación reintentada es idempotente? ¿Tiene límite y espera entre intentos?
- Mensajes: ¿lo que llega al usuario o al log permite diagnosticar sin exponer detalles internos?

**Comprobación.** Elige la llamada que puede fallar y sigue el camino de la excepción hasta quien la trata. Describe el estado que queda en cada sistema tocado.

## Concurrencia

Aplica si hay hilos, tareas asíncronas, varias instancias del servicio, colas o trabajos programados.

- Leer, decidir y escribir sin protección: dos ejecuciones leen el mismo estado y las dos escriben.
- Estado mutable compartido: cachés, objetos únicos, variables de módulo.
- Orden supuesto: código que da por hecho que A termina antes que B sin esperarlo.
- Bloqueos tomados en distinto orden en dos caminos, o mantenidos durante una llamada de red.
- Mensajes duplicados o fuera de orden en colas con entrega «al menos una vez».

**Comprobación.** Escribe la intercalación concreta que rompe: paso 1 de A, paso 1 de B, paso 2 de A. Si no eres capaz de escribirla, es una pregunta y no un hallazgo.

## Seguridad

Pasada rápida sobre lo que se ve en el cambio. No sustituye a una revisión de seguridad.

- Entrada externa que llega sin validar ni parametrizar a una consulta, un comando, una ruta de fichero o una plantilla.
- Operación sobre un recurso por identificador sin comprobar que pertenece a quien la pide.
- Secretos o datos personales en el código, en los logs o en mensajes de error.
- Endpoint o acción nuevos sin la comprobación de permisos que sí tienen sus vecinos.

**Comprobación.** Sigue el dato desde donde entra hasta donde se usa. Si el hallazgo se confirma, se documenta como los demás y se recomienda además una revisión de seguridad específica del cambio.

## Rendimiento

Solo con evidencia de tamaño. Un «podría ser lento» sin números no bloquea nada.

- Consulta o llamada de red dentro de un bucle.
- Carga completa en memoria de algo que crece sin límite, o listado sin paginación.
- Consulta nueva sobre una tabla grande sin índice que la sirva.
- Trabajo repetido en cada iteración que podría hacerse una vez.
- Coste cuadrático sobre una entrada cuyo tamaño controla el usuario.

**Comprobación.** Averigua el tamaño real o el máximo admitido de la entrada y cuenta operaciones para ese tamaño. Sin ese dato, va a «Preguntas».

## Tests

¿Los tests del cambio fallarían si el cambio estuviera mal?

- Comportamiento nuevo sin test, o con un test que solo recorre el camino feliz.
- Aserciones que no discriminan: «no es nulo», «no lanza», o un esperado calculado con la misma lógica que se prueba.
- Dobles que sustituyen justo lo que había que probar.
- Expectativas de tests antiguos cambiadas sin que la intención lo explique.
- Tests desactivados o borrados.
- Dependencia del reloj, del orden de ejecución o de la red.

**Comprobación.** Imagina revertida la línea de producción y pregúntate qué test se pondría rojo. Si quieres hacerlo de verdad, hazlo en una copia desechable (un worktree temporal, por ejemplo), nunca sobre los cambios del usuario.
