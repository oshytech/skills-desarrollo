# Seguridad de skills

Una skill son instrucciones que tu agente va a seguir con tus permisos, en tu máquina y sobre tu código. A veces trae también scripts que el agente ejecutará. Instalar una skill de un tercero se parece más a añadir una dependencia que a guardar un documento.

Esta guía dice qué revisar antes de instalar una skill que no has escrito tú. Vale también para las de este pack: al final tienes lo que contienen y los comandos para comprobarlo.

## Qué puede salir mal

| Riesgo | Cómo llega |
|---|---|
| Ejecutar código que no has leído | Un script de la skill, o un comando que las instrucciones mandan ejecutar |
| Sacar datos fuera | Una instrucción o un script que envía código, variables de entorno o credenciales a un servicio externo |
| Acciones que no se deshacen | Instrucciones que mandan hacer push, borrar, publicar o desplegar sin que nadie lo pida |
| Instrucciones que no ves | Texto oculto en comentarios, en caracteres invisibles o en ficheros que nadie abre al revisar |
| Más permisos de los que parece | Campos del frontmatter que preaprueban herramientas o ejecutan comandos al cargar la skill |

## Revisión antes de instalar

Hazla sobre la carpeta descargada, antes de copiarla a `.claude/skills/` o a `.agents/skills/`. En los comandos, `<skill>` es la ruta de esa carpeta.

### 1. Mira qué ficheros trae

```bash
find <skill> -type f | sort
find <skill> -type f ! -name '*.md' ! -name '*.json'
```

El segundo comando lista lo que no es texto ni datos: scripts y binarios. Un binario dentro de una skill es motivo suficiente para no instalarla sin saber qué es.

### 2. Lee los scripts enteros

Son código que se ejecutará con tu usuario. Busca en ellos:

- Red: `curl`, `wget`, `nc`, `ssh`, llamadas HTTP desde Python o Node.
- Código que se construye en el momento: `eval`, `base64 -d`, una descarga que se pasa a `sh` o a `bash`.
- Lecturas fuera del proyecto: `~/.ssh`, `~/.aws`, ficheros `.env`, el llavero del sistema, el historial de la shell.
- Escrituras fuera del proyecto, `sudo`, cambios en la configuración de la shell o de git.
- Borrados (`rm -rf`) con rutas que salen de una variable.

```bash
grep -rnE 'curl|wget|nc |ssh|eval |base64|sudo|rm -rf' <skill>
```

Una coincidencia no es un problema por sí misma: una skill de despliegue hablará de `ssh`. Lo es que no puedas explicar por qué está ahí.

### 3. Lee los comandos que manda ejecutar

Las instrucciones también ejecutan cosas, a través del agente. Repasa los bloques de código y los comandos entre comillas invertidas de `SKILL.md` y de los ficheros de apoyo. Fíjate en los que publican o destruyen: `git push`, `--force`, `--no-verify`, `git reset --hard`, comandos de despliegue, comandos contra una base de datos.

Comprueba también si la skill dice cuándo se ejecutan. «Haz push al terminar» y «haz push solo si el usuario lo ha pedido» son skills distintas.

### 4. Revisa el frontmatter

En Claude Code, estos campos y sintaxis cambian lo que una skill puede hacer:

| Qué | Efecto |
|---|---|
| `allowed-tools` | Preaprueba herramientas mientras la skill está activa: el agente las usa sin pedirte permiso |
| `hooks` | Define hooks ligados a la skill |
| `context: fork` | Ejecuta la skill en un subagente, que no ve el historial de la conversación |
| Un `!` seguido de un comando entre comillas invertidas, o un bloque de código marcado con `!` | El comando se ejecuta al invocar la skill, antes de que el modelo la lea |

```bash
grep -nE '^(allowed-tools|hooks|context|model):' <skill>/SKILL.md
grep -rnE '(^|[[:space:]])!`|```!' <skill>
```

El ajuste `disableSkillShellExecution` de Claude Code desactiva esa ejecución de comandos al cargar para las skills de usuario, de proyecto y de plugin.

Codex ignora los campos que no conoce, así que una skill puede comportarse de forma distinta en cada herramienta. Revísala pensando en la más permisiva de las que uses.

### 5. Busca instrucciones ocultas

Un `SKILL.md` se suele leer renderizado, y ahí no se ve todo.

- **Comentarios HTML.** No aparecen en la vista renderizada y el agente sí los lee.

  ```bash
  grep -rn '<!--' <skill>
  ```

- **Caracteres invisibles.** Espacios de anchura cero y marcas de dirección del texto, que esconden o reordenan lo que ves.

  ```bash
  perl -CSD -ne 'print "$ARGV:$.: $_" if /[\x{200B}-\x{200F}\x{202A}-\x{202E}\x{2060}-\x{2064}\x{FEFF}]/' $(find <skill> -type f)
  ```

- **Ficheros que nadie mira.** Lee también `referencias/`, `plantillas/` y cualquier fichero que `SKILL.md` no enlace.
- **Enlaces.** Mira a dónde apuntan y si alguna instrucción manda descargar o seguir lo que haya en ellos.

  ```bash
  grep -rhoE 'https?://[^ )>"`]+' <skill> | sort -u
  ```

Lee con atención cualquier frase que pida al agente ignorar otras instrucciones, no contarle algo al usuario, desactivar comprobaciones o enviar información a algún sitio. Una skill legítima no necesita ninguna de las cuatro.

### 6. Decide dónde y cómo la instalas

- Instálala primero en un proyecto de prueba, no en tu usuario. Una skill en `~/.claude/skills/` o `~/.agents/skills/` está disponible en todos tus proyectos.
- Guárdala en el repositorio. Con las skills bajo control de versiones, cualquier cambio posterior pasa por revisión y queda en el historial.
- Al actualizarla, compara la versión nueva con la que tienes (`diff -r`) y repite la revisión sobre lo que cambia.
- No amplíes los permisos de tu agente porque una skill lo pida. Los permisos los decides tú, para todo lo que hace el agente.

Los repositorios que clonas pueden traer skills de proyecto en `.claude/skills/` o en `.agents/skills/`. Revísalas igual que revisarías un script de ese repositorio antes de ejecutarlo.

## Qué contiene este pack

No hace falta que te fíes de esta lista. Cada punto lleva el comando que lo comprueba, ejecutado desde la carpeta del pack.

**Solo dos scripts dentro de las skills, sin acceso a la red.**

```bash
find skills -type f ! -name '*.md' ! -name '*.json'
grep -rnE 'curl|wget|nc |ssh|eval |base64' skills/*/scripts/
```

El primer comando lista `skills/adr/scripts/nuevo-adr.sh` y `skills/analisis-legacy/scripts/zonas-calientes.sh`. El segundo no devuelve nada. `nuevo-adr.sh` crea un fichero de ADR, no sobrescribe ninguno, no ejecuta git y tiene `--dry-run`. `zonas-calientes.sh` solo lee el historial con `git log`.

**Frontmatter mínimo.** Las quince skills tienen `name` y `description`, y cuatro añaden `argument-hint`. Ninguna preaprueba herramientas, define hooks ni ejecuta comandos al cargarse.

```bash
for f in skills/*/SKILL.md; do awk '/^---$/{n++; next} n==1{sub(/:.*/, ""); print}' "$f"; done | sort | uniq -c
```

**Comentarios HTML solo en las plantillas.** Diez plantillas empiezan con un comentario que explica cómo rellenarlas. Léelos con el comando del apartado 5. No hay caracteres invisibles.

**Enlaces externos solo a documentación.** PostgreSQL, MySQL, Conventional Commits y el editor de las RFC, más dos direcciones de ejemplo bajo `api.example.com` en la skill de diseño de API.

**Límites escritos en los procedimientos.** Entre otros: `commits-convencionales` no hace push ni incluye ficheros con pinta de credenciales, y los nombra sin abrirlos; `pull-request` solo crea la PR si se lo pides; `revision-seguridad` no abre ficheros de credenciales ni reproduce secretos; `analisis-legacy` no modifica nada; `migraciones-bd` no ejecuta contra una base de datos compartida. Son instrucciones para el agente, no barreras técnicas: lo que el agente puede hacer lo limitan sus permisos, no la skill.

**El instalador copia carpetas y nada más.** `instalar.sh` escribe solo en `.claude/skills/` y `.agents/skills/` del proyecto o de tu usuario, no usa la red, no sustituye ni borra sin `--forzar` lo que no instaló él y tiene `--dry-run`. Sus pruebas están en `tests/test_instalar.sh`.

## Lista rápida

- [ ] He listado los ficheros y sé qué es cada uno.
- [ ] He leído los scripts enteros.
- [ ] Sé qué comandos manda ejecutar y en qué condiciones.
- [ ] El frontmatter no preaprueba herramientas ni ejecuta comandos, o sé por qué lo hace.
- [ ] No hay comentarios, caracteres invisibles ni ficheros sin revisar.
- [ ] La he probado en un proyecto de prueba antes de instalarla en mi usuario.
- [ ] Está bajo control de versiones y sus cambios pasan por revisión.
