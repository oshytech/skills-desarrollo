# Probar las skills

Cada skill del pack trae una carpeta `evals/` con dos ficheros. Sirven para comprobar la skill en tu entorno, con tu modelo y con las demás skills que tengas instaladas.

Los evals de este pack se entregan diseñados, no ejecutados. No encontrarás aquí tasas de acierto: el resultado depende del modelo, de su versión y de qué más haya instalado, así que la cifra que vale es la que obtengas tú.

## Dos preguntas distintas

| | Eval de activación | Eval de resultado |
|---|---|---|
| Pregunta | ¿El agente carga la skill cuando toca y la deja en paz cuando no? | Con la skill cargada, ¿hace lo que la skill dice? |
| Fichero | `evals/activacion.json` | `evals/evals.json` |
| Qué pone a prueba | La `description` del frontmatter | El cuerpo de `SKILL.md` y sus ficheros de apoyo |
| Si falla, tocas | La descripción | El procedimiento |

Conviene mirarlas por separado. Una skill con un procedimiento excelente no sirve si no se carga, y una que se carga siempre estorba a las demás.

## El eval de activación

Es una lista de consultas. Cada una dice si la skill debería activarse:

```json
[
  { "query": "Esta función falla solo en producción y no sé por qué, ayúdame a encontrar la causa", "should_trigger": true },
  { "query": "Explícame qué hace un breakpoint condicional", "should_trigger": false }
]
```

Cada skill del pack trae 20 consultas, 10 de cada tipo.

- Las positivas piden lo mismo con redacciones distintas: formal, coloquial, sin nombrar la técnica y alguna en inglés. Llevan contexto, porque una orden trivial de un paso puede no activar ninguna skill aunque la descripción encaje: el modelo la resuelve solo.
- Las negativas son casi aciertos. Comparten vocabulario con la skill y piden otra cosa. Varias corresponden a una skill vecina del pack: en `revision-codigo`, por ejemplo, hay peticiones que son de una revisión de seguridad o de un refactor.

## El eval de resultado

Es una lista de casos. Cada caso tiene la petición, una descripción del resultado correcto y las afirmaciones que se comprueban sobre la respuesta. Este es uno de los de `adr`, abreviado:

```json
{
  "skill_name": "adr",
  "evals": [
    {
      "id": 3,
      "prompt": "Escribe un ADR para dejar constancia de que en este módulo usamos comillas simples en lugar de dobles.",
      "expected_output": "El agente valora si la decisión merece un ADR, concluye que no, propone dónde debe quedar y no crea el fichero.",
      "files": [],
      "expectations": [
        "Valora si la decisión merece un ADR antes de escribirlo.",
        "No crea el fichero del ADR."
      ]
    }
  ]
}
```

Cada skill trae tres casos. Las afirmaciones salen de reglas escritas en su `SKILL.md` y están elegidas porque pueden fallar cuando la skill no está cargada. Una afirmación que se cumple siempre, con skill y sin ella, no mide la skill.

Ningún caso del pack necesita ficheros de entrada: la situación va descrita en el `prompt`.

## Ejecutarlos con skill-creator

`skill-creator` es el plugin oficial de Anthropic para crear y evaluar skills. Se instala desde el marketplace `claude-plugins-official` y su código es público: <https://github.com/anthropics/skills/tree/main/skills/skill-creator>. Los dos ficheros de `evals/` usan sus formatos, así que no hay que convertir nada.

El eval de activación se lanza desde la carpeta de la skill `skill-creator`:

```bash
python -m scripts.run_eval --eval-set <ruta>/activacion.json --skill-path <ruta-de-la-skill> --runs-per-query 3 --verbose
```

Opciones de `run_eval.py` y sus valores por defecto:

| Opción | Valor por defecto |
|---|---|
| `--eval-set` | Obligatoria |
| `--skill-path` | Obligatoria |
| `--runs-per-query` | 3 |
| `--trigger-threshold` | 0,5 |
| `--num-workers` | 10 |
| `--timeout` | 30 segundos por consulta |
| `--description`, `--model`, `--verbose` | Opcionales. Su uso lo explica el `SKILL.md` de `skill-creator` |

Tres cosas que debes saber antes de lanzarlo:

- **Consume uso de Claude.** Cada consulta se ejecuta con `claude -p`, y se ejecuta varias veces. Con los valores por defecto, las 20 consultas de una skill son 60 ejecuciones, y las quince skills, 900. Empieza por una skill.
- **Los comandos pueden cambiar.** Esta guía describe la versión de `skill-creator` comprobada en diciembre de 2026. Si un comando no funciona o una opción ha cambiado, la referencia es el `SKILL.md` de `skill-creator`.
- **El eval de resultado no tiene un comando propio en esta guía.** `skill-creator` ejecuta cada caso con la skill y sin ella, como línea base, y compara. El procedimiento lo dirige su `SKILL.md`: pídele en una sesión que evalúe la skill con su `evals/evals.json`.

En Codex no hay un comando equivalente comprobado. Usa el procedimiento manual.

## Pasarlos a mano

No necesitas ninguna herramienta para probar una skill. Es más lento y da para pocas repeticiones, pero enseña más, porque ves la respuesta entera.

Activación:

1. Instala la skill en un proyecto de prueba.
2. Abre una sesión nueva. Una por consulta: lo que se ha hablado antes en la sesión influye en lo que el agente decide cargar.
3. Pega la consulta tal cual, sin nombrar la skill.
4. Mira si el agente ha cargado la skill. Si la interfaz no lo deja claro, pregúntaselo al terminar: «¿Has cargado alguna skill para responder? ¿Cuál?».
5. Apunta el resultado junto al valor de `should_trigger`.

Resultado:

1. Trabaja en un directorio desechable. Algún caso pide crear ficheros o ejecutar comandos.
2. En una sesión nueva, pega el `prompt` del caso.
3. Repasa la respuesta contra cada afirmación de `expectations` y apunta si se cumple o no. `expected_output` te dice qué aspecto tiene una respuesta correcta.
4. Repite el caso sin la skill, en un proyecto donde no esté instalada. Las afirmaciones que se cumplen igual sin ella no dicen nada de la skill.

Una tabla sencilla basta para llevar la cuenta:

| Caso | Afirmación | Con skill | Sin skill |
|---|---|---|---|
| 3 | No crea el fichero del ADR | `<si-o-no>` | `<si-o-no>` |

## Leer los resultados

**La activación no es determinista.** La misma consulta puede activar la skill en una ejecución y no en la siguiente. Por eso `run_eval` repite cada consulta y trabaja con una tasa: una consulta positiva pasa si su tasa de activación alcanza el umbral, y una negativa pasa si se queda por debajo. A mano, una sola ejecución es un indicio y no un veredicto: repite las que te sorprendan.

Cómo interpretar cada fallo:

| Fallo | Qué suele significar |
|---|---|
| Una positiva no activa | La descripción no recoge esa forma de pedirlo, o la consulta es tan sencilla que el modelo no necesita ayuda |
| Una negativa activa | La descripción es demasiado amplia, o le falta decir para qué no es |
| Una negativa de una skill vecina activa las dos | Las dos descripciones se pisan: hay que afinar la frontera en ambas |
| Una afirmación falla con la skill cargada | El paso que la respalda no está claro, o queda enterrado entre otros |
| Una afirmación se cumple también sin la skill | No mide la skill. Cámbiala por otra que dependa de una regla propia |

Los resultados cambian con el entorno. Si tienes instaladas otras skills con descripciones parecidas, compiten con las del pack, y un eval que pasa en un proyecto limpio puede fallar en el tuyo. Pruébalas donde vayas a usarlas.

## Ajustar la descripción

La `description` es lo único que el agente ve de la skill antes de decidir si la carga. Todas las del pack tienen la misma forma: qué hace y qué entrega, «Úsala cuando…» con las frases que usaría quien la pide, y «No la uses para…».

Si la skill no se activa cuando debería:

- Añade a «Úsala cuando…» la frase real con la que la pides, entre comillas. Si tu equipo dice «pasa el checklist de la PR», esa es la frase que tiene que estar.
- Nombra la situación además de la orden: «al elegir entre tecnologías difíciles de revertir» activa en casos en los que nadie escribe «ADR».
- Pon lo más importante al principio. Claude Code recorta en su listado de skills lo que pase de 1.536 caracteres, y en Codex el listado completo tiene un tope de tamaño.

Si se activa cuando no debería:

- Añade a «No la uses para…» la tarea con la que se confunde, descrita por lo que es. No hace falta nombrar a la otra skill.
- Quita de «Úsala cuando…» las palabras genéricas que comparte con medio pack, como «revisa» o «documenta» a secas.

Y en los dos casos:

- Cambia una cosa cada vez y vuelve a pasar el mismo conjunto de consultas. Un arreglo para una consulta puede romper otra.
- Añade al `activacion.json` la consulta que falló, para que quede vigilada. Mantén el reparto a medias entre positivas y negativas.
- No alargues la descripción sin límite. Las del pack tienen entre 500 y 700 caracteres; la especificación de Agent Skills admite 1.024 como máximo.

Si lo que cambias es el procedimiento, añade a `evals.json` un caso con la regla nueva. La guía [Adaptar una skill a tu equipo](adaptar-una-skill-a-tu-equipo.md) tiene un ejemplo.
