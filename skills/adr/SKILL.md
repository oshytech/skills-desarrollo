---
name: adr
description: Registra una decisión de arquitectura en un ADR numerado con contexto, decisión, alternativas consideradas y consecuencias, y gestiona estados y sustituciones. Antes valora si la decisión merece un ADR. Úsala cuando el usuario pida «escribe un ADR», «documenta esta decisión», «deja constancia de por qué elegimos X», «architecture decision record» o «record this decision», y al elegir entre tecnologías, patrones o estructuras difíciles de revertir. No la uses para especificar el comportamiento de una funcionalidad, para planificar tareas ni para documentar cómo se usa o se opera un sistema.
argument-hint: "[titulo-de-la-decision]"
---

# Registro de decisiones de arquitectura

## Cuándo usarla

Cuando se toma, o se acaba de tomar, una decisión técnica que alguien tendrá que entender más adelante sin poder preguntar a quien la tomó.

Antes de escribir nada, decide si la decisión merece un ADR. Lo merece si cumple al menos dos de estos criterios:

| Criterio | Pregunta |
|---|---|
| Cuesta revertirla | ¿Deshacerla obligaría a migrar datos, cambiar contratos o reescribir más de un módulo? |
| Había alternativas reales | ¿Se descartó alguna opción que alguien del equipo habría defendido? |
| Condiciona código ajeno | ¿Obliga a escribir de cierta manera fuera del sitio donde se aplica? |
| Sorprenderá | ¿Quien llegue nuevo preguntará por qué está hecho así? |

No lo merecen las elecciones locales y baratas de cambiar, las reglas de estilo (van en el linter o en las instrucciones del repositorio) ni lo que no es una decisión: cómo funciona algo es documentación, qué debe hacer una funcionalidad es una especificación y qué hay que hacer es un plan.

Si no lo merece, dilo y propón dónde debe quedar esa información: el mensaje del commit, un comentario o la documentación. No escribas un ADR por cumplir.

## Procedimiento

1. **Formula la decisión como una pregunta que tiene respuesta.**
   «¿Dónde guardamos las sesiones?» y no «Sesiones». Una decisión por ADR. Si la invocación trae un título, parte de él.
   Averigua si la decisión está tomada o solo propuesta: quién decide y si ya lo ha hecho. Sin ese dato, el estado es «Propuesto».

2. **Localiza el registro del proyecto.**
   Busca ADR existentes en `docs/adr`, `docs/decisiones`, `doc/adr`, `adr` o `docs/architecture/decisions`, y menciones en `AGENTS.md`, `CLAUDE.md` o el README. Si existen, su formato, su idioma, su numeración y sus estados mandan sobre la plantilla de esta skill.
   Si no hay registro, propón `docs/adr/` y confírmalo con el usuario antes de crear el directorio.
   Lee los títulos de los ADR vigentes. Si alguno responde ya a la misma pregunta, lo que toca es una sustitución (paso 6) o nada.
   Avanza cuando sepas el directorio, el formato y el siguiente número.

3. **Reúne el contexto con hechos.**
   Las fuerzas que empujan la decisión: requisitos, restricciones de plazo, de equipo, de coste o de compatibilidad, y el estado actual del sistema. Sácalas del código, de la conversación y de los documentos del proyecto.
   Lo que no puedas respaldar, pregúntalo o márcalo como supuesto. No inventes cifras, pruebas de rendimiento ni fechas.

4. **Describe las alternativas con justicia.**
   Las que de verdad se consideraron. «Seguir como estamos» cuenta si era viable. De cada una: en qué consiste, qué tiene a favor en este contexto y por qué se descarta.
   Una alternativa que nadie defendería es relleno y se quita. Si solo te han dado la opción elegida, pregunta qué otras se barajaron. Si no se barajó ninguna, el ADR lo dice tal cual.
   Avanza cuando el motivo del descarte de cada alternativa se apoye en algo del contexto.

5. **Escribe el ADR.**
   El número es el siguiente al mayor que exista, con los mismos dígitos (de `0007` a `0008`). Los huecos no se rellenan y los números no se reutilizan. El fichero se llama `NNNN-titulo-en-minusculas-con-guiones.md`.
   El script `scripts/nuevo-adr.sh` de esta skill calcula el número, genera el nombre y copia la plantilla. Ejecútalo primero con `--dry-run` para ver qué crearía:

   ```bash
   bash <carpeta-de-esta-skill>/scripts/nuevo-adr.sh --dry-run "Guardar las sesiones en Redis"
   ```

   Al redactar:
   - **Contexto:** la situación y las fuerzas, sin adelantar la solución.
   - **Decisión:** una frase en voz activa («Guardaremos las sesiones en…») y lo imprescindible para aplicarla.
   - **Consecuencias:** lo que se gana, lo que se pierde y las obligaciones nuevas, es decir, qué habrá que mantener, aprender o vigilar. Un ADR sin consecuencias negativas está incompleto.
   - **Cuándo revisarla:** la señal observable que la pondría en duda.

   Una o dos pantallas. Si necesita más, lleva dentro un documento de diseño que debería vivir aparte y enlazarse.

6. **Gestiona el estado.**

   | Estado | Significa | Qué se puede editar |
   |---|---|---|
   | Propuesto | En discusión | Todo |
   | Aceptado | Decisión vigente | Solo la línea de estado |
   | Rechazado | Se discutió y no se adoptó. Se conserva | Solo la línea de estado |
   | Sustituido por NNNN | Otra decisión la reemplaza | Nada más |
   | Obsoleto | Ya no aplica y nada la reemplaza | Nada más |

   Un ADR aceptado no se reescribe. Para cambiar de decisión se crea uno nuevo que diga «Sustituye a NNNN», y en el antiguo se cambia el estado a «Sustituido por MMMM» con el enlace. Las dos ediciones van juntas.
   No marques «Aceptado» por tu cuenta. Lo decide quien tiene la autoridad, y crear el fichero no es aceptar la decisión.

7. **Actualiza el índice y enseña el resultado.**
   Si el registro tiene un índice (un README con la lista), añade la línea. Comprueba que los enlaces entre ADR funcionan. No hagas commit salvo que te lo pidan.

## Qué entregas

La ruta del fichero creado, o el texto si solo pidieron un borrador, con estas secciones:

1. **Título** con el número: `# 0008. Guardar las sesiones en Redis`.
2. **Estado** y fecha. Si sustituye a otro, el enlace.
3. **Contexto.**
4. **Decisión.**
5. **Alternativas consideradas.**
6. **Consecuencias,** con la señal para revisarla.

Después del ADR, fuera del fichero: los supuestos sin confirmar, las preguntas abiertas y, si hubo sustitución, el ADR antiguo que se ha modificado.

## Errores frecuentes

- **Escribir un ADR para algo que no es una decisión,** como describir un módulo o listar tareas.
- **Contexto que ya contiene la solución.** Quien lo lea no podrá juzgar si la decisión se sigue sosteniendo.
- **Alternativas de paja,** puestas para que la elegida gane.
- **Solo consecuencias positivas.** Toda decisión cuesta algo, y eso es lo que más le sirve al siguiente.
- **Editar un ADR aceptado para que diga lo que ahora se piensa.** Se pierde el motivo original. Se sustituye.
- **Reutilizar un número o rellenar un hueco.** Rompe los enlaces y las referencias en commits.
- **Marcar «Aceptado» al crear el fichero.**
- **Inventar datos** para justificar la decisión.

## Ficheros de apoyo

- [Plantilla de ADR](plantillas/adr.md)
- [Script que numera y crea el fichero del ADR](scripts/nuevo-adr.sh)
