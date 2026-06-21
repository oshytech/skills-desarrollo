# Clases de fallo

Para cada clase: qué buscar en el cambio, qué control debería existir y cómo comprobarlo leyendo código o con los tests del proyecto. Los ejemplos son ilustrativos y usan datos inventados.

## Validación de entrada e inyección

**Qué buscar.** Datos externos (parámetros, cabeceras, cuerpo, nombres de fichero, campos de un mensaje) que llegan a un intérprete: SQL, consultas de otros motores, comandos del sistema, rutas de fichero, plantillas, expresiones regulares, HTML.

- Consultas montadas concatenando o interpolando cadenas.
- Nombres de columna, de tabla o dirección de ordenación tomados de la petición.
- Llamadas al intérprete de comandos con una cadena que incluye entrada externa.
- Rutas construidas con un nombre recibido, sin normalizar ni comprobar que quedan dentro del directorio previsto.
- Salida HTML sin el escapado automático del motor de plantillas, o con ese escapado desactivado.

**Control esperado.** Consultas parametrizadas. Lista cerrada de valores para lo que no se puede parametrizar (columnas, orden). Ejecución de comandos con lista de argumentos y sin intérprete. Validación de tipo, longitud y formato en el borde.

**Comprobación.** Sigue el valor desde la entrada hasta el intérprete y mira si en algún punto se convierte en parte de la sintaxis en lugar de viajar como dato.

## Autenticación

**Qué buscar.** Rutas nuevas que quedan fuera del filtro de autenticación. Comparación de tokens o contraseñas con un operador que no es de tiempo constante. Tokens sin caducidad o que no se invalidan al cerrar sesión o al cambiar la contraseña. Tokens firmados cuya firma, algoritmo o caducidad no se verifican. Recuperación de cuenta que revela si un usuario existe o usa tokens predecibles. Ausencia de límite de intentos.

**Control esperado.** Autenticación aplicada por defecto, con lista explícita de rutas públicas. Fallo cerrado: si falta la identidad, se rechaza.

**Comprobación.** Localiza dónde se registra la ruta nueva y qué filtros la cubren. Compárala con una ruta vecina que sí esté protegida.

## Autorización

Es la clase que más se escapa, porque el código «funciona» en todas las pruebas hechas con un solo usuario.

**Qué buscar.**

- Acceso a un recurso por identificador sin comprobar a quién pertenece.
- Comprobación de permiso al leer y no al modificar o borrar, o al revés.
- Filtro por organización que falta en una consulta nueva: listados, búsquedas, exportaciones.
- Campos que el cliente no debería poder fijar (`role`, `owner_id`, `price`) aceptados al asignar el cuerpo entero a un objeto.
- Comprobación hecha solo en la interfaz, ocultando un botón, y no en el servidor.

**Control esperado.** El permiso se comprueba en el servidor, sobre el objeto concreto y con la identidad de la sesión, nunca con un identificador de usuario que venga en la petición.

**Comprobación.** Formula el caso con dos actores: «A crea el recurso, B pide el recurso de A». Sigue la petición de B y localiza la línea que la rechaza. Si no la encuentras, es un hallazgo o una pregunta.

## Secretos

**Qué buscar.** Claves, tokens o contraseñas en el código, en ficheros de configuración versionados, en tests, en ejemplos o en mensajes de commit. Ficheros de entorno añadidos al repositorio. Secretos que se imprimen en logs o en mensajes de error. Valores por defecto «de desarrollo» que funcionan en producción.

**Control esperado.** Los secretos llegan por el entorno o por un gestor de secretos. El repositorio solo contiene nombres de variables y ejemplos sin valor.

**Comprobación.** Por nombre de fichero y por forma de la cadena. No abras ficheros de credenciales ni copies el valor al informe. Un secreto que ha llegado a un commit se da por comprometido aunque después se borre: hay que rotarlo.

## Exposición de datos

**Qué buscar.** Entidades internas serializadas enteras en una respuesta. Campos nuevos en un modelo que se cuelan en todas las respuestas que lo devuelven. Mensajes de error con trazas, consultas o rutas internas. Diferencias de respuesta que permiten enumerar: «usuario no existe» frente a «contraseña incorrecta». Cachés compartidas que guardan respuestas de un usuario y se las sirven a otro.

**Control esperado.** Proyección explícita de los campos que salen, por tipo de destinatario. Errores genéricos hacia fuera y detalle solo en el log.

**Comprobación.** Compara los campos del modelo con los que el destinatario necesita. Mira también las respuestas de error.

## Dependencias

**Qué buscar.** Paquetes nuevos poco conocidos o con un nombre casi igual al de uno popular. Versiones sin fijar. Fichero de bloqueo que no se actualiza junto al manifiesto. Scripts de instalación que ejecutan código. Imágenes base y acciones de CI referenciadas por una etiqueta mutable.

**Control esperado.** Versiones fijadas con fichero de bloqueo, procedencia conocida y la herramienta de auditoría del ecosistema en la integración continua.

**Comprobación.** Lee la versión resuelta en el fichero de bloqueo, no la declarada. Si el proyecto tiene un comando de auditoría de dependencias, ejecútalo. Un aviso solo cuenta como hallazgo si afecta a la versión resuelta y el código usa la parte afectada. Si no puedes verificarlo, es una pregunta.

## SSRF

**Qué buscar.** El servidor hace una petición a una dirección que viene de fuera, entera o en parte: webhooks configurables, importar desde una URL, previsualizar enlaces, descargar una imagen.

**Control esperado.** Lista de destinos permitidos cuando es posible. Si no lo es: solo esquemas `http` y `https`, y rechazo de direcciones internas (bucle local, rangos privados, enlace local y servicios de metadatos del proveedor de nube), comprobado sobre la dirección ya resuelta y otra vez en cada redirección. Tiempo máximo y tamaño máximo de respuesta.

**Comprobación.** Sigue la URL desde la entrada hasta el cliente HTTP y mira qué se valida, cuándo, y si el cliente sigue redirecciones.

## Deserialización

**Qué buscar.** Formatos que pueden instanciar tipos arbitrarios aplicados a datos externos: la serialización nativa del lenguaje, o cargadores de YAML y XML en modo no seguro. En XML, entidades externas activadas. Tipos elegidos por un campo del propio mensaje.

**Control esperado.** Formatos de datos sin código (JSON con esquema), cargadores en modo seguro y lista cerrada de tipos admitidos.

**Comprobación.** Identifica la función de carga y su modo, y de dónde vienen los bytes.

## Datos personales en logs

**Qué buscar.** Objetos de petición o de usuario volcados enteros. Correos, teléfonos, documentos de identidad, direcciones, tokens o contraseñas en trazas. Parámetros sensibles en la URL, que acaba en logs de acceso. Excepciones que arrastran el cuerpo de la petición.

**Control esperado.** Se registran identificadores internos y los campos necesarios para diagnosticar, elegidos de forma explícita. También en los caminos de error.

**Comprobación.** Mira qué se pasa a cada llamada de log nueva y qué imprime la representación en texto de los objetos que se registran.

## Criptografía

**Qué buscar.**

- Contraseñas guardadas con una función de resumen rápida (MD5, SHA-1, SHA-256 a secas) en lugar de un algoritmo pensado para contraseñas.
- Tokens o identificadores secretos generados con un generador que no es criptográfico.
- Algoritmos o modos obsoletos, vectores de inicialización fijos, claves en el código.
- Verificación de certificados TLS desactivada.
- Algoritmos caseros.

**Control esperado.** Primitivas de una biblioteca mantenida, usadas para su propósito: algoritmo específico para contraseñas (Argon2id, bcrypt o scrypt), generador criptográfico para tokens, cifrado autenticado para datos.

**Comprobación.** Identifica la función de biblioteca y sus parámetros. Si el proyecto tiene una política de criptografía, contrástala. Si no la tiene, señala la elección y pregunta.

## Cómo escribir el escenario

Un escenario útil tiene cuatro partes: actor, precondición, pasos y efecto.

```text
Actor: usuario autenticado de la organización B.
Precondición: conoce o adivina el identificador de una factura de la organización A.
Pasos: pide GET /invoices/1042.
Efecto: recibe la factura completa de A, con importes y datos fiscales.
```

Si no puedes escribir los pasos, no has comprobado el hallazgo.
