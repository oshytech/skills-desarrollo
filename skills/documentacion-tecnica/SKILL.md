---
name: documentacion-tecnica
description: Escribe o actualiza documentación técnica derivada del código. Elige el tipo de documento (README, guía, referencia, guía de operación), saca los datos del código y de la configuración y comprueba cada comando ejecutándolo. Entrega el documento y el registro de lo verificado. Úsala cuando el usuario pida «escribe el README», «documenta este módulo», «documenta cómo se despliega», «hazme un runbook», «write the docs» o «document this API». No la uses para registrar una decisión de arquitectura, para especificar una funcionalidad que aún no existe ni para diseñar una API nueva.
---

# Documentación técnica

## Cuándo usarla

Cuando existe código, configuración o una operación y alguien necesita un documento para usarlo: un README, una guía paso a paso, una referencia de API, de línea de comandos o de configuración, o una guía de operación para desplegar, recuperar o hacer una tarea recurrente.

No la uses en estos casos:

- **Explicar por qué se eligió una opción frente a otras.** Eso es el registro de una decisión, con sus alternativas.
- **Describir algo que todavía no existe.** Eso es una especificación o un diseño, y no hay código del que derivarlo.
- **Comentar el código línea a línea.** Esta skill produce documentos, no comentarios.

## Procedimiento

1. **Identifica al lector y su pregunta.**

   | El lector quiere | Documento | Contiene | No contiene |
   |---|---|---|---|
   | Saber qué es esto y ponerlo en marcha | README | Qué es en dos frases, requisitos, instalación, primer uso y dónde seguir | La referencia completa, la historia del proyecto |
   | Conseguir un resultado concreto | Guía | Objetivo, requisitos, pasos numerados con su resultado esperado y comprobación final | Todas las opciones posibles |
   | Consultar un dato exacto | Referencia | Todas las opciones, parámetros, tipos, valores por defecto y errores, en un orden estable | Tutoriales, opiniones |
   | Operar el sistema, quizá con prisa | Guía de operación | Cuándo aplicarla, pasos con verificación, cuándo parar, vuelta atrás y a quién escalar | Explicaciones largas |

   Un documento es de un solo tipo. Si la petición mezcla dos, como un README con toda la referencia dentro, sepáralos y enlázalos.
   Si ya hay documentación, sigue su estructura, su idioma y su tono, y actualiza el documento que existe en lugar de crear otro paralelo.
   Avanza cuando puedas decir quién lo va a leer y qué podrá hacer al terminar.

2. **Saca los datos del código, no de la memoria.**
   Fuentes, de más a menos fiables: el código que se ejecuta (punto de entrada, analizador de argumentos, rutas, esquema de configuración), los tests, los ficheros de build y de integración continua y, en último lugar y siempre contrastada, la documentación anterior.
   De cada afirmación del documento tienes que poder señalar el fichero del que sale. Si la documentación y el código discrepan, manda el código y la discrepancia se anota.
   Lo que no esté en ningún sitio (motivos, límites, contactos, entornos) se pregunta o se deja marcado como pendiente. No se rellena con suposiciones.

3. **Escribe primero el camino mínimo.**
   De cero a funcionando con los menos pasos posibles. Cada paso lleva un comando en un bloque de código, el directorio desde el que se ejecuta y qué se ve cuando ha ido bien.
   Los requisitos llevan la versión que declara el proyecto. Los comandos son los del proyecto: búscalos en `AGENTS.md`, `CLAUDE.md`, `package.json`, `Makefile` o el fichero de build.
   Los datos de ejemplo son ficticios. Ningún secreto, ningún nombre de máquina interna, ningún dato real.

4. **Comprueba cada comando ejecutándolo.**
   En un directorio limpio o un entorno desechable, en el orden del documento y copiando el comando del documento, no de tu historial.
   No ejecutes para verificar nada que actúe contra producción, que necesite credenciales reales, que despliegue o que destruya datos fuera de un entorno desechable. Esos comandos quedan como «Sin verificar» con el motivo.
   Las salidas de ejemplo son las reales, recortadas y saneadas. No inventes una salida.
   Avanza cuando cada comando del documento esté en el registro como verificado o como sin verificar con su motivo.

5. **Si es una guía de operación, completa lo que la distingue.**
   - **Señal de entrada:** la alerta o el síntoma que indica que toca aplicarla.
   - **Precondiciones:** permisos, accesos y estado de partida comprobable.
   - **Verificación tras cada paso:** qué mirar para saber que ha funcionado antes de dar el siguiente.
   - **Cuándo parar:** la condición concreta que obliga a detenerse.
   - **Vuelta atrás:** cómo deshacer cada paso, y cuál es el punto de no retorno.
   - **A quién escalar:** un rol o un canal, no un nombre propio.

   Si nadie sabe decirte la vuelta atrás, la guía lo dice de forma visible. Una guía que calla eso es peor que no tener guía.

6. **Relee como el lector.**
   Sigue el documento de arriba abajo usando solo lo que está escrito. Busca el paso que tú dabas por sabido.
   Comprueba rutas y enlaces. Quita lo que no responda a la pregunta del lector: historia, justificaciones, planes de futuro.

## Qué entregas

1. **El documento,** en la ubicación que use el proyecto para su tipo, o como texto si pidieron un borrador. Sin commit salvo que te lo pidan.
2. **El registro de verificación:**

   | Comando | Dónde se ejecutó | Resultado |
   |---|---|---|
   | `make test` | Copia limpia del repositorio | Verificado: 212 tests pasan |
   | `make deploy ENV=prod` | No ejecutado | Sin verificar: actúa sobre producción |

   Las filas son ejemplos.
3. **Pendientes y discrepancias.** Datos que faltan, con a quién preguntar, y los puntos donde la documentación anterior contradecía al código.

Las plantillas `plantillas/readme.md` y `plantillas/guia-de-operacion.md` dan la estructura de los dos tipos más habituales.

## Errores frecuentes

- **Documentar lo que el código debería hacer** en lugar de lo que hace.
- **Copiar del README antiguo** una opción que el programa ya no admite.
- **Presentar una salida inventada como si fuera real.**
- **Comandos que solo funcionan en tu directorio o con tu entorno,** sin decir desde dónde se lanzan ni qué necesitan.
- **Tres párrafos de presentación antes del primer comando útil.**
- **Mezclar tipos.** Un tutorial que quiere ser también referencia no sirve para ninguna de las dos cosas.
- **Ejecutar contra un entorno real «solo para comprobar el comando».**
- **Dar por verificado lo que no se ha ejecutado.**

## Ficheros de apoyo

- [Plantilla de README](plantillas/readme.md)
- [Plantilla de guía de operación](plantillas/guia-de-operacion.md)
