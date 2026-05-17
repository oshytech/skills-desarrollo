---
name: spec-funcional
description: Convierte una petición vaga en una especificación funcional. Detecta lo que falta, pregunta lo imprescindible y redacta problema, alcance y fuera de alcance, comportamiento con ejemplos, criterios de aceptación comprobables, casos límite y preguntas abiertas. Úsala cuando el usuario pida «escribe la spec», «define los requisitos», «¿qué debería hacer exactamente esta funcionalidad?», «criterios de aceptación», «write a spec» o «turn this request into requirements», y antes de implementar algo cuyo comportamiento no está acordado. No la uses para desglosar en tareas un comportamiento ya decidido, para elegir la arquitectura ni para escribir el código.
---

# Especificación funcional

## Cuándo usarla

Cuando alguien pide una funcionalidad o un cambio y todavía no está claro qué tiene que pasar exactamente: una frase en una incidencia, una idea en la conversación, un «quiero que los usuarios puedan…». El resultado es un documento contra el que se puede implementar y decidir si algo está terminado.

No la uses en estos casos:

- **El comportamiento ya está acordado** y falta organizar el trabajo. Eso es planificar tareas.
- **La duda es técnica:** qué base de datos, qué patrón, qué librería. La especificación dice qué debe pasar y evita el cómo.
- **El cambio es trivial y sin ambigüedad,** como corregir un texto. La especificación costaría más que el cambio.

Esta skill termina con el documento. No implementa.

## Procedimiento

1. **Entiende el problema antes que la solución.**
   Quién lo tiene, en qué situación, qué hace hoy y qué quiere conseguir. Si la petición llega formulada como solución («añade un botón de exportar»), busca el problema que hay detrás («contabilidad necesita los pedidos del mes en su hoja de cálculo»).
   Lee lo que ya existe: el código de la zona, especificaciones anteriores, tests. El comportamiento actual forma parte del contexto.
   Avanza cuando puedas enunciar el problema en dos frases sin nombrar la solución.

2. **Detecta lo que falta.**
   Repasa la petición contra esta lista y marca cada fila como resuelta por la petición, deducible del sistema actual (di de dónde) o desconocida.

   | Hueco | Pregunta |
   |---|---|
   | Actores y permisos | ¿Quién puede hacerlo y quién no? |
   | Entradas | ¿Qué datos, en qué formato, con qué límites, cuáles obligatorios? |
   | Reglas | ¿Qué condiciones cambian el resultado? |
   | Estados | ¿Desde qué estados se puede? ¿Qué pasa si se interrumpe a medias? |
   | Errores | ¿Qué ve el usuario cuando falla cada cosa? |
   | Repetición y concurrencia | ¿Qué pasa si se hace dos veces, o dos personas a la vez? |
   | Datos existentes | ¿Qué ocurre con lo que ya hay guardado? |
   | Volumen | ¿Cuántos, de qué tamaño, cada cuánto? |
   | Efectos externos | ¿Correos, notificaciones, integraciones, auditoría? |
   | Compatibilidad | ¿Cambia algo que otros usan hoy? |

3. **Pregunta lo imprescindible.**
   De lo desconocido, pregunta solo lo que cambia el alcance, los datos que se guardan, los permisos o los criterios de aceptación.
   Cinco preguntas como mucho en una tanda, ordenadas por impacto. Cada una con opciones concretas y la que recomiendas: «¿El enlace caduca? Propongo 24 horas. Alternativas: una hora, o nunca».
   Para el resto, decide un supuesto razonable y márcalo como supuesto en el documento.
   Si el usuario no puede responder ahora, no te bloquees: sigue con supuestos marcados y deja las preguntas en su sección.
   Avanza cuando cada incógnita tenga respuesta, pregunta hecha o supuesto escrito.

4. **Fija el alcance y lo que queda fuera.**
   Lo que entra, en viñetas de comportamiento. Lo que no entra, dicho de forma explícita, sobre todo aquello que alguien podría dar por incluido.

5. **Describe el comportamiento con ejemplos.**
   Las reglas, en prosa breve. Debajo, ejemplos concretos con datos ficticios: situación de partida, acción y resultado. Un ejemplo por regla y otro por cada límite que cambie el resultado.
   Los ejemplos destapan contradicciones. Si dos chocan, pregunta antes de fijar la regla.

6. **Escribe criterios de aceptación comprobables.**
   Cada criterio lleva un identificador (`CA-1`), la forma Dado, Cuando, Entonces, y un único resultado observable. La prueba de calidad es que dos personas distintas lleguen al mismo veredicto.

   | Criterio flojo | Criterio comprobable |
   |---|---|
   | «El usuario puede exportar» | «Dado un usuario con rol contable, cuando pide la exportación de marzo, entonces descarga un CSV con una fila por pedido de marzo y las columnas fecha, cliente e importe» |
   | «Gestiona bien los errores» | «Dado un fichero sin la columna `email`, cuando se importa, entonces no se crea ningún registro y se muestra "Falta la columna email"» |
   | «La exportación es rápida» | «Dado un mes con 10 000 pedidos, cuando se pide la exportación, entonces el fichero está disponible en menos de 30 segundos» |

   Las cifras de rendimiento, de volumen o de plazo se acuerdan con el usuario. Si no hay cifra, es una pregunta abierta. No la inventes.

7. **Recoge casos límite y preguntas abiertas.**
   Cada caso límite con la decisión tomada, o con la pregunta si no la hay. Cada pregunta abierta con quién puede responderla y qué criterio bloquea.

8. **Revisa el documento.**
   - ¿Cada criterio sale de una regla o de un ejemplo?
   - ¿Se ha colado algún «cómo» (tablas, clases, librerías) que no sea una restricción real?
   - ¿Queda algún adjetivo sin medida, como «rápido», «fácil», «seguro» o «intuitivo»?

   El estado es «Borrador» si alguna pregunta abierta afecta a un criterio, y «Lista para planificar» si no.

## Qué entregas

El documento, con la estructura de `plantillas/spec.md`:

1. **Problema.** Quién, situación y qué quiere conseguir.
2. **Alcance** y **Fuera de alcance.**
3. **Comportamiento,** con reglas y ejemplos numerados (`E-1`, `E-2`).
4. **Criterios de aceptación,** numerados (`CA-1`, `CA-2`), cada uno enlazado a su ejemplo.
5. **Casos límite.**
6. **Supuestos** y **Preguntas abiertas.**

Si el proyecto tiene un sitio para las especificaciones (`docs/specs`, `specs` o el que indiquen sus instrucciones), guárdala ahí con su convención de nombres. Si no lo tiene, entrégala en la conversación y propón una ruta. No crees directorios sin preguntar.

## Errores frecuentes

- **Hacer veinte preguntas antes de escribir una línea.** Se pregunta lo que bloquea y el resto se resuelve con supuestos marcados.
- **No preguntar nada y rellenar los huecos en silencio.** Un supuesto sin marcar pasa por requisito.
- **Especificar la solución:** tablas, endpoints, nombres de clases. Ata a quien implementa y no aclara qué debe pasar.
- **Criterios que nadie puede comprobar:** «funciona correctamente», «es fácil de usar».
- **Describir solo el camino feliz.** Los errores, los permisos y los duplicados son donde luego se discute.
- **Omitir «Fuera de alcance».** Lo que no se excluye por escrito, alguien lo dará por incluido.
- **Inventar cifras** de volumen o de rendimiento para que el criterio parezca concreto.

## Ficheros de apoyo

- [Plantilla de especificación funcional](plantillas/spec.md)
