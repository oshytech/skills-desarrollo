# Pack profesional de skills para desarrollo

Versión 1.0.0 · OshyTech · <https://oshy.tech>

Quince skills para Claude Code y Codex que cubren las tareas que se repiten en cualquier proyecto: entender un código, especificar, planificar, implementar con tests, depurar, revisar, hacer commits, abrir una PR y documentar. Cada skill es un procedimiento con pasos, condiciones para avanzar y un formato de entrega, escrito para que el agente lo siga sin que tengas que explicárselo en cada sesión.

Son gratuitas, con licencia MIT.

Las skills están en castellano. Los nombres de ficheros, los comandos y los identificadores van en inglés o sin tildes, como en cualquier repositorio.

## Qué incluye

```text
README.md        este fichero
CATALOGO.md      las quince skills: cuándo se activan, qué entregan, ficheros de apoyo
CHANGELOG.md     cambios de cada versión
LICENSE          licencia MIT
instalar.sh      instalador para Claude Code y Codex
skills/          las quince skills, cada una con SKILL.md, ficheros de apoyo y evals/
guia/            cuatro guías: probar, entender, adaptar y revisar skills
tests/           pruebas del instalador y de los dos scripts de las skills
```

En cifras: 15 skills, 20 ficheros de apoyo (8 referencias, 10 plantillas y 2 scripts), 300 consultas de activación y 45 casos de resultado para probarlas.

## Requisitos

- Claude Code o Codex CLI.
- Bash 3.2 o posterior para el instalador y los scripts: el que trae macOS o el de cualquier distribución de Linux. Las pruebas del pack se han ejecutado con bash 3.2 en macOS. En Windows no está probado; la vía razonable es WSL.
- Git, para las skills que leen el historial o preparan commits.

No hay nada que compilar ni dependencias que instalar.

## Instalación en dos minutos

Descarga el repositorio:

```bash
git clone https://github.com/oshytech/skills-desarrollo.git
```

Y desde la raíz de tu proyecto:

```bash
bash <ruta-al-pack>/instalar.sh --listar            # qué skills hay
bash <ruta-al-pack>/instalar.sh --todas --dry-run   # qué haría, sin cambiar nada
bash <ruta-al-pack>/instalar.sh --todas             # las instala en .claude/skills/
```

`<ruta-al-pack>` es la carpeta donde has clonado el repositorio. El instalador usa como proyecto el directorio desde el que lo ejecutas, y se niega a instalar si ese directorio es la propia carpeta del pack.

Otras formas habituales de usarlo:

```bash
bash <ruta-al-pack>/instalar.sh --skills tdd,revision-codigo,pull-request
bash <ruta-al-pack>/instalar.sh --todas --herramienta codex
bash <ruta-al-pack>/instalar.sh --todas --herramienta ambas --sin-evals
bash <ruta-al-pack>/instalar.sh --todas --destino usuario
```

| Opción | Qué hace |
|---|---|
| `--listar` | Muestra las skills del pack y termina |
| `--todas` | Selecciona las quince |
| `--skills a,b,c` | Selecciona las que indiques, separadas por comas |
| `--destino proyecto\|usuario` | `proyecto` (por defecto) instala en el directorio actual. `usuario`, en tu directorio personal |
| `--herramienta claude\|codex\|ambas` | `claude` (por defecto), `codex` o las dos |
| `--sin-evals` | No copia la carpeta `evals/` de cada skill |
| `--dry-run` | Muestra lo que haría y no cambia nada |
| `--forzar` | Sustituye una skill que ya existe en el destino |
| `--desinstalar` | Borra del destino las skills seleccionadas |

Hay que indicar siempre `--todas` o `--skills`, también al desinstalar.

Dónde quedan las skills:

| | Claude Code | Codex |
|---|---|---|
| `--destino proyecto` | `.claude/skills/<skill>/` | `.agents/skills/<skill>/` |
| `--destino usuario` | `~/.claude/skills/<skill>/` | `~/.agents/skills/<skill>/` |

Lo que el instalador no hace:

- No sustituye una skill que ya existe. La omite y te lo dice. Con `--forzar` la sustituye entera, incluidos los cambios que le hayas hecho.
- No borra al desinstalar una carpeta que no instaló él. Las reconoce por el fichero `.pack-oshytech` que deja en cada skill. Con `--forzar` la borra igualmente.
- No toca nada fuera de esas carpetas de skills y no usa la red.

Si prefieres no usar el instalador, copia a mano la carpeta de cada skill al directorio de la tabla. No hace falta nada más.

## Cómo se usan

Las skills se cargan solas. Describe la tarea como lo harías normalmente y el agente carga la skill cuya descripción encaja:

| Lo que escribes | Skill que debería cargarse |
|---|---|
| «Revisa esta rama antes de que la integre» | `revision-codigo` |
| «Esto falla una de cada veinte veces y no sé por qué» | `depuracion-sistematica` |
| «Haz commit de lo que tengo, separando el arreglo del formateo» | `commits-convencionales` |
| «Hay que renombrar esta columna sin parar el servicio» | `migraciones-bd` |
| «Acabo de heredar este repositorio, explícame cómo está montado» | `analisis-legacy` |

También puedes llamarlas por su nombre: `/revision-codigo` en Claude Code y `$revision-codigo` en Codex.

Tres cosas que conviene saber:

- **Piden lo que les falta.** Si la tarea necesita un dato que no está en el repositorio ni en tu mensaje, la skill manda preguntarlo o marcarlo como supuesto. No lo inventa.
- **No salen del repositorio sin permiso.** Ninguna hace push, crea una PR o ejecuta contra un servicio compartido si no lo has pedido.
- **Rinden más con un fichero de instrucciones en el proyecto.** Detectan los comandos de tests, lint y build en `AGENTS.md`, `CLAUDE.md`, `package.json`, `Makefile` o el fichero de build. Si los tienes escritos, aciertan a la primera.

## Las quince skills

| Skill | Qué hace |
|---|---|
| `analisis-legacy` | Levanta el mapa de un código desconocido antes de modificarlo |
| `spec-funcional` | Convierte una petición en una especificación con criterios de aceptación comprobables |
| `adr` | Registra una decisión de arquitectura con contexto, alternativas y consecuencias |
| `diseno-api-rest` | Diseña o revisa una API REST: recursos, errores, paginación, idempotencia y compatibilidad |
| `plan-implementacion` | Convierte una spec en tareas pequeñas, ordenadas y verificables |
| `estrategia-testing` | Decide qué probar en cada nivel y detecta los huecos que importan |
| `migraciones-bd` | Planifica cambios de esquema sin parada con expandir y contraer |
| `tdd` | Ciclo rojo, verde y refactor, un comportamiento cada vez |
| `refactor-seguro` | Refactoriza con tests de caracterización y pasos reversibles |
| `depuracion-sistematica` | Reproduce, acota y demuestra la causa antes de arreglar |
| `revision-codigo` | Revisa un cambio y entrega hallazgos comprobados, con gravedad y veredicto |
| `revision-seguridad` | Repasa un cambio contra diez clases de fallo de seguridad |
| `commits-convencionales` | Divide los cambios en commits atómicos con mensajes Conventional Commits |
| `pull-request` | Pasa la lista previa y redacta la descripción de la PR |
| `documentacion-tecnica` | Escribe README, guías y guías de operación a partir del código, con los comandos comprobados |

El detalle de cada una, con sus ficheros de apoyo y una tabla para elegir entre las que se parecen, está en [CATALOGO.md](CATALOGO.md).

## Guías

| Guía | Para qué |
|---|---|
| [Anatomía de una skill](guia/anatomia-de-una-skill.md) | Cómo decide el agente cargar una skill y por qué las del pack están escritas así |
| [Probar las skills](guia/probar-las-skills.md) | Qué son los evals de activación y de resultado, cómo ejecutarlos y cómo leerlos |
| [Adaptar una skill a tu equipo](guia/adaptar-una-skill-a-tu-equipo.md) | Qué cambiar primero, cómo añadir vuestras convenciones y cómo versionarlas |
| [Seguridad de skills](guia/seguridad-de-skills.md) | Qué revisar antes de instalar una skill de terceros, también las de este pack |

## Los evals

Cada skill trae en `evals/` un eval de activación (`activacion.json`, 20 consultas) y un eval de resultado (`evals.json`, 3 casos), en los formatos de `skill-creator`, el plugin oficial de Anthropic.

Se entregan diseñados, no ejecutados. El pack no publica tasas de acierto: dependen del modelo, de su versión y de las demás skills que tengas instaladas. La guía [Probar las skills](guia/probar-las-skills.md) explica cómo pasarlos en tu entorno, con `skill-creator` o a mano.

Si no los quieres en tu proyecto, instala con `--sin-evals`. El agente no los usa al trabajar.

## Pruebas

El instalador y los dos scripts que traen las skills tienen pruebas. Se ejecutan sin red, en directorios temporales y con `HOME` redirigido, así que no tocan tu usuario ni tus proyectos:

```bash
bash tests/test_instalar.sh
bash tests/test_nuevo_adr.sh
bash tests/test_zonas_calientes.sh
```

## Desinstalar

```bash
bash <ruta-al-pack>/instalar.sh --desinstalar --todas --dry-run
bash <ruta-al-pack>/instalar.sh --desinstalar --todas
```

Usa las mismas opciones `--destino` y `--herramienta` con las que instalaste. También puedes borrar a mano las carpetas de las skills.

## Versión y actualizaciones

Esta es la versión 1.0.0. Los cambios de cada versión están en [CHANGELOG.md](CHANGELOG.md).

Las versiones nuevas se publican en este repositorio: actualiza tu copia con `git pull`.

Para actualizar las skills que ya tienes instaladas:

- Si no las has modificado, reinstala con `--forzar`.
- Si las has adaptado, compara antes con `diff -r` y sigue el apartado «Cuando llega una versión nueva del pack» de la guía [Adaptar una skill a tu equipo](guia/adaptar-una-skill-a-tu-equipo.md).

El fichero `.pack-oshytech` de cada skill instalada guarda la versión del pack de la que salió.

## Licencia

MIT. El texto está en [LICENSE](LICENSE). Puedes usar, adaptar y compartir las skills, también en proyectos comerciales y en repositorios públicos.
