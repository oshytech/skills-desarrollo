# Anatomía de una skill

Una skill es una carpeta con un fichero `SKILL.md` y, si hace falta, ficheros de apoyo. Esta guía explica cómo decide el agente cargarla y por qué las del pack están escritas como están. Te servirá para leerlas con criterio y para escribir las tuyas.

Los datos de formato de esta guía se comprobaron en diciembre de 2026 contra la documentación de Claude Code y contra Codex CLI 0.169.0. Cuando un comportamiento es de una sola herramienta, se dice.

## Las piezas

```text
adr/
├── SKILL.md              # frontmatter y procedimiento
├── plantillas/adr.md     # el esqueleto de lo que entrega
├── scripts/nuevo-adr.sh  # lo que es mejor ejecutar que improvisar
└── evals/                # casos para probarla; el agente no los usa al trabajar
```

`SKILL.md` empieza con un bloque de frontmatter entre dos líneas `---`. La primera tiene que ser la primera línea del fichero.

```markdown
---
name: adr
description: Registra una decisión de arquitectura en un ADR numerado… Úsala cuando… No la uses para…
argument-hint: "[titulo-de-la-decision]"
---

# Registro de decisiones de arquitectura
```

## Cómo decide el agente cargar una skill

El agente no lee todas las skills instaladas al empezar. Lo que tiene delante es un listado con el nombre y la descripción de cada una. Con eso decide.

1. **Al empezar la sesión** ve el listado. En Codex incluye también la ruta del fichero, y el listado completo tiene un tope: el 2 % de la ventana de contexto. En Claude Code, la descripción de cada skill se recorta a 1.536 caracteres.
2. **Cuando la tarea encaja con una descripción**, carga el cuerpo de ese `SKILL.md` y sigue su procedimiento.
3. **Cuando el procedimiento le manda a un fichero de apoyo**, lo abre. Hasta entonces, ese fichero no ocupa contexto.

También puedes llamarla tú por su nombre:

| | Claude Code | Codex |
|---|---|---|
| Llamada explícita | `/adr` | `$adr`, o elegirla en `/skills` |
| Carga automática | Sí, según la descripción | Sí, según la descripción |

La consecuencia práctica: el cuerpo de la skill puede ser excelente y no usarse nunca. Si el agente no la carga, el problema está en la descripción.

## La descripción

Es el único texto de la skill que compite por la atención del agente antes de cargarla. Las del pack tienen tres partes:

| Parte | Para qué | En `adr` |
|---|---|---|
| Qué hace y qué entrega | Que el agente sepa qué obtendrá | «Registra una decisión de arquitectura en un ADR numerado con contexto, decisión, alternativas consideradas y consecuencias» |
| «Úsala cuando…» | Que reconozca la petición, con las palabras de quien la hace, en castellano y en inglés, y la situación aunque nadie nombre la técnica | «escribe un ADR», «record this decision», «al elegir entre tecnologías, patrones o estructuras difíciles de revertir» |
| «No la uses para…» | Que no se active en las tareas vecinas | «para especificar el comportamiento de una funcionalidad, para planificar tareas» |

Reglas que siguen todas:

- Tercera persona. La descripción habla de la skill, no del usuario.
- Las exclusiones describen la tarea, no nombran a otra skill. Así cada skill funciona igual instalada sola o con las demás.
- Entre 500 y 700 caracteres. Codex no carga una skill sin descripción, y la especificación de Agent Skills pone el máximo en 1.024 caracteres.
- Una sola línea, sin saltos.

## El frontmatter

Las skills del pack usan `name` y `description`. Cuatro de ellas añaden `argument-hint`: `adr`, `analisis-legacy`, `revision-codigo` y `revision-seguridad`.

| Campo | Qué hace | Dónde |
|---|---|---|
| `name` | Nombre de la skill. Igual que el de su carpeta, en minúsculas y con guiones | Las dos herramientas |
| `description` | Lo que lee el agente para decidir | Las dos herramientas |
| `argument-hint` | Pista de autocompletado al escribir `/adr` | Claude Code. Codex lo ignora |

Claude Code admite más campos: preaprobar herramientas, elegir modelo, ejecutar la skill en un subagente o limitarla a ciertas rutas. El pack no usa ninguno por dos motivos. Codex ignora en silencio los campos que son solo de Claude Code, así que una skill que dependiera de ellos se comportaría distinto en cada herramienta. Y una skill con solo `name` y `description` se carga en las dos.

Si subes una skill a claude.ai o a la API de Skills, solo se admiten `name`, `description`, `license`, `compatibility`, `metadata` y `allowed-tools`. Cualquier otra clave da error al subirla: quita antes la línea `argument-hint` de esas cuatro skills.

Por la misma razón, el cuerpo de las skills no usa sustitución de argumentos (`$ARGUMENTS`) ni ejecución de comandos al cargar la skill. Son funciones de Claude Code que la documentación de Codex no describe. Cuando una skill necesita un dato, el procedimiento dice de dónde sacarlo o manda preguntarlo.

## El cuerpo

Todas las skills del pack tienen las mismas cinco secciones, en este orden:

| Sección | Qué contiene |
|---|---|
| Cuándo usarla | Los casos en que aplica y los que no, con más detalle que la descripción |
| Procedimiento | Pasos numerados. Cada uno dice cuándo se puede pasar al siguiente |
| Qué entregas | El formato exacto de la salida: secciones, tablas, veredictos |
| Errores frecuentes | Lo que suele salir mal al hacer esa tarea y cómo evitarlo |
| Ficheros de apoyo | Enlaces relativos a referencias, plantillas y scripts |

Lo que cambia de una a otra es el procedimiento, porque las tareas no se parecen: una revisión termina en un veredicto, una depuración se detiene si no hay reproducción, una migración se parte en fases.

Tres decisiones de escritura que verás repetidas:

- **Los comandos se detectan, no se suponen.** La skill manda buscar el comando de tests o de lint en `AGENTS.md`, `CLAUDE.md`, `package.json`, `Makefile` o el fichero de build del proyecto. Ninguna da por hecho un lenguaje.
- **Las acciones que salen del repositorio o no se pueden deshacer necesitan que las pidas.** Hacer push, crear una PR, ejecutar contra una base de datos compartida.
- **Cada paso tiene una condición para avanzar.** Sin ella, el agente tiende a recorrer la lista entera aunque el segundo paso haya fallado.

## El tamaño

La documentación de Claude Code recomienda mantener `SKILL.md` por debajo de 500 líneas y sacar el material de consulta a ficheros aparte. Las skills del pack tienen entre 90 y 120.

El motivo es el contexto. El cuerpo entero entra en la conversación cada vez que la skill se carga. Lo que el agente necesita siempre va en `SKILL.md`. Lo que necesita a veces va en un fichero de apoyo, y el paso correspondiente dice cuándo abrirlo.

## Los ficheros de apoyo

| Carpeta | Qué va | Ejemplo |
|---|---|---|
| `referencias/` | Material de consulta: tablas, catálogos, casos | `migraciones-bd/referencias/operaciones-peligrosas.md` |
| `plantillas/` | El esqueleto de lo que la skill entrega | `pull-request/plantillas/descripcion.md` |
| `scripts/` | Operaciones mecánicas que conviene ejecutar igual todas las veces | `adr/scripts/nuevo-adr.sh` |
| `evals/` | Casos de prueba de la skill. No intervienen cuando el agente trabaja | `adr/evals/activacion.json` |

Se enlazan desde `SKILL.md` con enlaces Markdown de ruta relativa. Un fichero que no está enlazado ni mencionado en ningún paso es un fichero que el agente no abrirá.

Las plantillas del pack empiezan con un comentario HTML que explica cómo rellenarlas. Es para quien rellena la plantilla y no forma parte de lo que se entrega.

## Dónde viven

| | Claude Code | Codex |
|---|---|---|
| En el proyecto | `.claude/skills/<skill>/` | `.agents/skills/<skill>/` |
| En tu usuario | `~/.claude/skills/<skill>/` | `~/.agents/skills/<skill>/` |

- Claude Code no lee nada de `.agents/`, y Codex busca las skills en `.agents/skills/`. Si trabajas con las dos, instala en las dos carpetas con `--herramienta ambas`. Las dos herramientas siguen los enlaces simbólicos a carpetas de skills, por si prefieres mantener una sola copia.
- En Claude Code, si hay una skill con el mismo nombre en tu usuario y en el proyecto, gana la de tu usuario. En Codex aparecen las dos. Evita tener la misma skill en los dos niveles con contenidos distintos.
- En Codex, la carpeta `.agents` es de solo lectura dentro del sandbox `workspace-write`: el agente no puede modificar las skills del repositorio sin que lo apruebes.

Para probar si una skill se carga cuando debe, sigue con [Probar las skills](probar-las-skills.md). Para cambiarla, con [Adaptar una skill a tu equipo](adaptar-una-skill-a-tu-equipo.md).
