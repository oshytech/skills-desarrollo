---
name: revision-seguridad
description: Revisa un cambio de código con mirada defensiva, clase por clase (inyección, autenticación y autorización, secretos, exposición de datos, dependencias, SSRF, deserialización, datos personales en logs, criptografía), y entrega hallazgos con escenario de abuso, gravedad y mitigación. Úsala cuando el usuario pida «revisa la seguridad de este cambio», «¿esto tiene algún agujero?», «¿puede un usuario ver datos de otro?», «security review» o «is this endpoint safe?», y cuando un cambio toque autenticación, permisos, entrada externa o secretos. No la uses para una revisión general de corrección y mantenibilidad, para pruebas de intrusión contra sistemas en ejecución ni para escribir exploits.
argument-hint: "[rama-o-pr]"
---

# Revisión de seguridad de un cambio

## Cuándo usarla

Cuando hay un cambio delimitado y la pregunta es si abre una vía de abuso. También, aunque nadie lo pida con esas palabras, cuando el cambio toca inicio de sesión, permisos, entrada que viene de fuera, consultas construidas a mano, secretos, peticiones salientes a direcciones que elige el usuario, deserialización, logs con datos de usuarios o criptografía.

Es una revisión estática y defensiva: se lee código, configuración y dependencias. No la uses en estos casos:

- **Revisión general** de corrección, casos límite o mantenibilidad. Es otro trabajo con otras categorías.
- **Pruebas contra sistemas en ejecución:** escanear, lanzar peticiones a un servicio desplegado o probar credenciales. Esta skill no envía tráfico a ningún sistema.
- **Escribir exploits** o cargas de ataque que funcionen. El escenario de abuso se describe, no se convierte en herramienta.
- **Auditoría completa** de un sistema o de su cumplimiento normativo.

## Procedimiento

1. **Delimita el cambio y lo que protege.**
   Si la invocación trae una rama o un número de PR, ese es el objeto. Si no, la rama actual contra su base, desde el ancestro común.
   Antes de abrir nada, mira los nombres de los ficheros del diff. Si hay ficheros de credenciales (`.env`, claves, certificados), no los abras: que estén en el cambio ya es un hallazgo.
   Identifica los activos que toca el cambio (datos personales, dinero, credenciales, acciones de administración) y los actores: anónimo, usuario autenticado, usuario de otra organización, administrador, servicio interno.
   Para cada operación del cambio, averigua quién debería poder hacerla. Si esa política no está en el código vecino ni en la documentación, pregunta. No la inventes.
   Avanza cuando puedas decir, por operación, qué actor está autorizado.

2. **Traza las fronteras de confianza.**
   Por cada entrada que el cambio añade o modifica, sigue el dato desde donde entra hasta donde se usa: consulta, comando, ruta de fichero, plantilla, petición saliente, log o respuesta.
   Anota dónde se valida y dónde se comprueba el permiso. Abre el código que aplica cada control (filtro, middleware, decorador, política) en lugar de fiarte de su nombre.
   Avanza cuando sepas, para cada entrada, de quién viene, qué control atraviesa y dónde termina.

3. **Decide qué clases de fallo aplican.**

   | Clase | Aplica si el cambio… |
   |---|---|
   | Validación de entrada e inyección | Lleva datos externos a una consulta, un comando, una ruta, una plantilla o una expresión |
   | Autenticación | Toca inicio de sesión, sesiones, tokens o recuperación de cuenta |
   | Autorización | Lee o modifica recursos que pertenecen a alguien, o añade un endpoint o una acción |
   | Secretos | Añade configuración, credenciales, claves o ficheros de entorno |
   | Exposición de datos | Cambia lo que se devuelve, se serializa o se muestra en errores |
   | Dependencias | Añade o actualiza paquetes, imágenes o acciones de CI |
   | SSRF | Hace peticiones a una dirección que viene, entera o en parte, de fuera |
   | Deserialización | Convierte bytes o texto externos en objetos |
   | Datos personales en logs | Añade o cambia trazas, métricas o auditoría |
   | Criptografía | Cifra, firma, genera tokens o guarda contraseñas |

   Las que no aplican se anotan como «sin superficie» con el motivo en una línea. No se omiten en silencio.

4. **Repasa cada clase que aplica.**
   Usa `referencias/clases-de-fallo.md`: qué buscar, qué control debería existir y cómo comprobarlo. De aquí salen sospechas.

5. **Comprueba cada sospecha.**
   Sigue el camino desde un actor concreto hasta el efecto. Busca el control que lo impediría, incluidos los compartidos: un middleware global, una política de la capa de datos, la validación del framework.
   Si el control decisivo está fuera de lo que puedes leer, la sospecha pasa a «Preguntas» con el fichero que haría falta ver.
   Si el proyecto tiene tests de acceso denegado, ejecútalos con sus datos de prueba. Los comandos salen de `AGENTS.md`, `CLAUDE.md`, `package.json`, `Makefile` o el fichero de build. No lances nada contra servicios reales.
   Con los secretos: indica fichero, línea y tipo (token, clave privada, contraseña), nunca el valor, ni entero ni recortado. Recomienda rotarlo. Borrarlo del código no lo invalida, porque sigue en el historial.

6. **Asigna gravedad por impacto y por quién puede explotarlo.**

   | Gravedad | Criterio |
   |---|---|
   | Crítica | Un anónimo o cualquier usuario obtiene datos ajenos, ejecuta código o toma el control de cuentas |
   | Alta | Un usuario autenticado supera sus permisos sobre datos u operaciones sensibles, o hay un secreto válido expuesto |
   | Media | Exige condiciones poco habituales, o expone datos de sensibilidad limitada |
   | Baja | Endurecimiento: falta una defensa adicional y otra capa cubre hoy el caso |

   Todo hallazgo lleva un escenario con actor, pasos y efecto. Sin escenario es una pregunta o una recomendación de gravedad baja, nunca una alta.

7. **Propón la mitigación y el test que la fija.**
   La mitigación va en el punto donde se aplica la política, no repetida en cada llamador. El test es el caso denegado: un actor sin permiso intenta la operación y recibe el rechazo esperado.
   No apliques la mitigación salvo que te lo pidan. Entrega el informe.

## Qué entregas

1. **Alcance.** Cambio revisado, activos y actores considerados.
2. **Hallazgos,** de mayor a menor gravedad:

   | Gravedad | Clase | Fichero y línea | Escenario de abuso | Mitigación y test |
   |---|---|---|---|---|
   | Alta | Autorización | `api/invoices.py:57` | Un usuario autenticado pide `/invoices/{id}` con el identificador de otra organización y recibe la factura, porque la consulta filtra por `id` y no por organización | Filtrar por la organización de la sesión en el repositorio. Test: usuario de la organización B pide una factura de A y recibe 404 |

   La fila es un ejemplo.
3. **Clases revisadas.** Las diez, cada una como «con hallazgos», «sin hallazgos» o «sin superficie», con el motivo.
4. **Preguntas.** Controles que no se han podido leer y qué haría falta.
5. **Límites.** Qué se ha leído y qué no. Una revisión estática de un diff no demuestra que no haya fallos.

El informe no reproduce secretos ni datos personales. Si no hay hallazgos, la conclusión es «sin hallazgos en lo revisado», no «es seguro».

## Errores frecuentes

- **Dar por autorizado a quien está autenticado.** Saber quién es no dice qué puede hacer sobre este objeto concreto.
- **Fiarse del nombre de un control** (`@secured`, `validate()`) sin abrirlo para ver qué comprueba.
- **Contar con la validación del cliente.** Lo que valida el navegador o la aplicación móvil no protege al servidor.
- **Avisar de una dependencia vulnerable** sin mirar la versión que se resuelve de verdad ni si el código usa la parte afectada.
- **Pegar en el informe el secreto o el dato personal encontrado.**
- **Marcarlo todo como crítico.** Quien lo lee deja de distinguir lo urgente.
- **Entregar una lista genérica de buenas prácticas** sin fichero, línea ni escenario.
- **Lanzar peticiones a un servicio «para confirmar».**

## Ficheros de apoyo

- [Clases de fallo: qué buscar, control esperado y comprobación](referencias/clases-de-fallo.md)
