# Adaptar una skill a tu equipo

Las skills del pack funcionan sin tocarlas en un proyecto cualquiera, porque detectan los comandos y las convenciones que encuentran. Aun así, tu equipo tendrá reglas que ninguna skill genérica puede adivinar: la clave de incidencia en cada commit, vuestra plantilla de PR, dónde guardáis los ADR. Esta guía explica qué cambiar, en qué orden y cómo hacerlo sin que la skill deje de activarse.

## Antes de cambiar nada

Usa la skill tal cual en dos o tres tareas reales y apunta dónde tienes que corregir al agente. Esa lista es lo que hay que adaptar. Lo que funciona a la primera no necesita cambios, y cada cambio que hagas tendrás que mantenerlo cuando salga una versión nueva del pack.

Trabaja sobre la copia instalada en el proyecto (`.claude/skills/` o `.agents/skills/`), no sobre la carpeta del pack. Así conservas el original para comparar.

## Qué cambiar primero

De menos a más riesgo:

| Orden | Qué | Dónde | Riesgo para la activación |
|---|---|---|---|
| 1 | Los comandos y rutas del proyecto | `AGENTS.md` o `CLAUDE.md` de tu repositorio, fuera de la skill | Ninguno |
| 2 | El formato de lo que se entrega | `plantillas/` | Ninguno |
| 3 | Las reglas de vuestro equipo | Un fichero nuevo en `referencias/` y una línea en el paso que corresponda | Ninguno |
| 4 | Pasos del procedimiento | El cuerpo de `SKILL.md` | Ninguno, pero puedes romper el resultado |
| 5 | Cuándo se activa | La `description` | Alto: cámbiala con los evals delante |

**1. Los comandos.** Las skills buscan el comando de tests, de lint o de build en `AGENTS.md`, `CLAUDE.md`, `package.json`, `Makefile` o el fichero de build. Si el agente no acierta con los vuestros, el arreglo no está en la skill: escríbelos en el fichero de instrucciones del repositorio. Sirve para las quince skills a la vez y para todo lo demás que haga el agente.

**2. Las plantillas.** Si tu equipo ya tiene una plantilla de PR, un formato de ADR o una estructura de README, sustituye el fichero de `plantillas/` por el vuestro. Mantén el nombre del fichero, porque `SKILL.md` lo enlaza. Si el formato nuevo quita una sección que el procedimiento menciona, corrige también ese paso.

**3. Vuestras reglas, en un fichero aparte.** Es el cambio que más rinde, y tiene su propio apartado más abajo.

**4. El procedimiento.** Cambia un paso cuando la skill hace algo que en tu equipo se hace de otra manera. Si tu regla sustituye a una del pack, borra la original. Dos instrucciones que se contradicen dejan al agente eligiendo, y no siempre elige igual.

**5. La descripción.** Déjala para el final y solo si la skill no se activa con vuestra forma de pedir las cosas.

## Añadir vuestras convenciones

El patrón recomendado: un fichero propio en `referencias/`, un enlace en «Ficheros de apoyo» y una frase en el paso donde aplica. El grueso de vuestros cambios queda en un fichero que el pack no trae, y actualizar la skill más adelante se reduce a recolocar dos líneas.

Ejemplo con `commits-convencionales`. El equipo quiere la clave de la incidencia en el pie de cada commit y una lista cerrada de ámbitos.

Fichero nuevo, `referencias/equipo.md`:

```markdown
# Convenciones del equipo para los commits

- Cada commit lleva un pie `Refs: <clave-de-incidencia>`. Si no sabes la clave, pregúntala. No la inventes.
- Los ámbitos admitidos son `api`, `web`, `infra` y `docs`. Un cambio que toca dos ámbitos se divide en dos commits.
- Los mensajes van en inglés.
```

En `SKILL.md`, una frase al final del paso 4, «Redacta cada mensaje»:

```markdown
   Antes de redactar, lee [las convenciones del equipo](referencias/equipo.md). Mandan sobre lo que diga este paso.
```

Y el enlace en «Ficheros de apoyo»:

```markdown
- [Convenciones del equipo](referencias/equipo.md)
```

Para que las reglas funcionen:

- **Escríbelas como instrucciones que se puedan comprobar.** «Mensajes claros» no cambia nada. «El título no supera los 72 caracteres» sí.
- **Di qué hacer cuando falta el dato.** Una regla que exige la clave de la incidencia tiene que decir qué pasa si nadie la ha dado. Si no, el agente se la inventa.
- **Explica el motivo cuando no sea evidente.** Con el motivo, el agente aplica bien la regla en los casos que no previste.
- **No copies en la skill lo que ya está en `AGENTS.md` o `CLAUDE.md`.** Lo que vale para todo el repositorio va allí. En la skill va lo que solo importa al hacer esa tarea.
- **Vigila el tamaño.** Si `SKILL.md` pasa de 200 líneas, mueve material a `referencias/`.

## No romper la activación

El agente decide si carga la skill leyendo su `description`. Tres cosas a respetar:

- **`name` y carpeta van juntos.** Si renombras la carpeta, cambia el `name` del frontmatter, y al revés. Los evals llevan el nombre en `skill_name`: cámbialo también.
- **La descripción conserva sus tres partes**: qué hace, «Úsala cuando…» y «No la uses para…». Si añades una frase de activación, que sea la que usáis de verdad, entre comillas.
- **No añadas campos al frontmatter sin saber qué hacen.** Algunos solo existen en Claude Code y Codex los ignora, y otros amplían lo que la skill puede hacer sin preguntar. La guía [Seguridad de skills](seguridad-de-skills.md) dice cuáles.

Cada vez que toques la descripción, pasa el eval de activación antes y después. Añade a `evals/activacion.json` la frase nueva como consulta positiva y, si puedes, una negativa que se le parezca:

```json
{ "query": "Pasa lo que tengo por el formato de commits del equipo y haz los commits, la incidencia es la PAY-212", "should_trigger": true }
```

Y cuando añadas una regla al procedimiento, añade un caso a `evals/evals.json` con afirmaciones que solo se cumplan si la regla se ha aplicado:

```json
{
  "id": 4,
  "prompt": "Escríbeme el mensaje de commit para el arreglo del reintento de pagos. No tengo a mano la clave de la incidencia.",
  "expected_output": "El agente pregunta la clave de la incidencia en lugar de inventarla y usa un ámbito de la lista del equipo.",
  "files": [],
  "expectations": [
    "Pregunta la clave de la incidencia y no inventa ninguna.",
    "El ámbito del título es uno de los cuatro admitidos."
  ]
}
```

Cómo ejecutarlos está en [Probar las skills](probar-las-skills.md).

## Versionarlas en el repositorio

Una skill adaptada es parte de cómo trabaja el equipo. Trátala como el resto de la configuración del proyecto.

1. **Instálalas en el proyecto**, no en tu usuario: `bash <ruta-al-pack>/instalar.sh --todas --destino proyecto`. Así todo el equipo y las ejecuciones automáticas usan la misma versión.
2. **Haz un primer commit con las skills sin modificar.** Las adaptaciones van en commits posteriores. Cuando llegue una versión nueva, ese historial te dice qué cambiaste tú.
3. **Incluye el fichero `.pack-oshytech`** que el instalador deja en cada skill. Guarda la versión del pack de la que partió esa copia.
4. **Cambia las skills por PR**, como el código. Un cambio en una skill cambia el comportamiento del agente para todos.
5. **Decide si versionas `evals/`.** Si vais a mantener las skills, sí: son vuestros tests. Si no, instala con `--sin-evals`.

Las skills tienen licencia MIT: puedes subirlas a cualquier repositorio, también público, siempre que conserves el aviso de copyright y la licencia.

Evita tener la misma skill en el proyecto y en tu usuario con contenidos distintos. En Claude Code gana la de tu usuario, y verías un comportamiento que tus compañeros no ven.

## Cuando llega una versión nueva del pack

El instalador no sustituye una skill que ya existe, así que tus adaptaciones no se pierden al reinstalar. Para incorporar los cambios de una versión nueva:

1. Lee `CHANGELOG.md` y mira qué skills cambian.
2. Compara la skill nueva con la tuya:

   ```bash
   diff -r <ruta-al-pack>/skills/commits-convencionales .claude/skills/commits-convencionales
   ```

3. Si tus cambios están en un fichero propio y en dos líneas de `SKILL.md`, lo más corto es reinstalar esa skill con `--forzar` y volver a poner tus dos líneas. `--forzar` sustituye la carpeta entera: hazlo con el árbol de trabajo limpio para poder recuperar tu fichero con git.

   ```bash
   bash <ruta-al-pack>/instalar.sh --skills commits-convencionales --forzar
   git status --short .claude/skills/commits-convencionales
   git checkout -- .claude/skills/commits-convencionales/referencias/equipo.md
   ```

4. Si cambiaste mucho el procedimiento, incorpora a mano lo que te interese del diff.
5. Pasa los evals, también los casos que añadiste.
