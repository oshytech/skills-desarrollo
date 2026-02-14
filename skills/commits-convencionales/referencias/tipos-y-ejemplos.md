# Tipos, pies y ejemplos de mensajes

Referencia para redactar mensajes según Conventional Commits 1.0.0. La especificación completa está en <https://www.conventionalcommits.org/en/v1.0.0/>. Si el repositorio tiene su propia lista de tipos o de ámbitos, manda la suya.

## Estructura

```text
<tipo>[(ambito)][!]: <descripcion>

[cuerpo]

[pies]
```

El título es obligatorio. El cuerpo y los pies van separados de lo anterior por una línea en blanco.

## Qué tipo usar

La especificación solo define `feat` y `fix`. Los demás son de uso extendido y la especificación los admite.

| Tipo | Úsalo cuando | No lo uses cuando |
|---|---|---|
| `feat` | Quien usa el software puede hacer algo que antes no podía | El cambio es interno y nadie de fuera lo nota |
| `fix` | Se corrige un comportamiento incorrecto que alguien podía observar | Se corrige una errata en un comentario o en la documentación |
| `docs` | Solo cambia documentación | Cambia también el comportamiento que se documenta: entonces es `feat` o `fix` |
| `refactor` | Cambia la estructura del código y el comportamiento se conserva | Se aprovecha para arreglar algo: eso es un `fix` aparte |
| `perf` | Mejora el rendimiento sin cambiar resultados | No se ha medido |
| `test` | Solo se añaden o corrigen tests | El test acompaña a un arreglo o a una funcionalidad: va en ese commit |
| `build` | Sistema de build, empaquetado o dependencias | |
| `ci` | Configuración de integración continua | |
| `chore` | Mantenimiento que no encaja en lo anterior | Como cajón para no pensar el tipo |
| `style` | Formato que no cambia el significado del código | Hay cualquier cambio de lógica |
| `revert` | Se revierte un commit anterior. La especificación no fija su forma; indica en el cuerpo qué commit se revierte y por qué | |

Para decidir entre dos tipos, pregunta qué notaría quien usa el software. Si nota algo nuevo, `feat`. Si deja de sufrir un fallo, `fix`. Si no nota nada, uno de los demás.

En proyectos con versionado semántico, `fix` corresponde a una versión de parche, `feat` a una menor y un cambio incompatible a una mayor. Por eso el tipo importa más que la estética: hay herramientas que calculan la versión a partir de él.

## Ámbito

Un sustantivo corto entre paréntesis que dice qué parte cambia: `fix(parser):`, `feat(billing):`. Usa los ámbitos que ya aparezcan en el historial. No inventes uno nuevo para un solo commit, y omítelo si el cambio es transversal.

## Cambios incompatibles

Se marcan de dos formas, que pueden ir juntas:

- Un `!` justo antes de los dos puntos: `feat(api)!: ...`
- Un pie `BREAKING CHANGE: <descripcion>`, en mayúsculas.

El pie dice qué se rompe y qué tiene que hacer quien actualiza. «Incompatible» se mide desde fuera: un cliente, un fichero de configuración o un formato de datos que deja de funcionar. Cambiar la firma de una función privada no lo es.

## Pies

Cada pie ocupa una línea con la forma `Token: valor`. El token usa guiones en lugar de espacios, con la excepción de `BREAKING CHANGE`.

| Pie | Uso |
|---|---|
| `Refs: #123` | Incidencia relacionada |
| `Closes: #123` | Incidencia que el cambio resuelve. Solo si es verdad y la plataforma del repositorio lo interpreta |
| `BREAKING CHANGE: ...` | Cambio incompatible |
| `Co-authored-by: ...` | Coautoría, cuando el repositorio la usa |

## Ejemplos

Arreglo con su motivo:

```text
fix(cache): keep the original expiry on retry

A retry computed a fresh expiry, so entries that were read
repeatedly never expired. Reuse the deadline of the first attempt.

Refs: #214
```

Funcionalidad con cambio incompatible:

```text
feat(export)!: paginate results with a cursor

Offset pagination skipped rows when earlier rows were deleted
between two requests.

BREAKING CHANGE: the `offset` parameter is removed. Clients must
send the `cursor` returned by the previous page.
```

Título que se basta solo:

```text
docs(readme): fix the install command
```

## Antes y después

| Mensaje flojo | Qué le falta | Mejor |
|---|---|---|
| `fix: bug` | Qué fallo y dónde | `fix(login): accept emails with uppercase letters` |
| `update user service` | Tipo y efecto | `refactor(users): extract password policy from UserService` |
| `feat: add tests` | El tipo no corresponde | `test(orders): cover refunds of partially shipped orders` |
| `fix: changes after review` | No dice qué se corrigió | Un commit por corrección, cada uno con su efecto |
| `chore: misc` | Todo | Dividir en commits con una intención cada uno |

## Ejemplo de reparto

Árbol de trabajo con cuatro cambios: un arreglo en `src/cart/add.ts`, su test en `test/cart/add.test.ts`, un formateo automático de `src/legacy/report.ts` y una frase corregida en `README.md`.

1. `style(report): apply formatter`. Aparte, porque es ruido para quien revise el arreglo.
2. `fix(cart): reject negative quantities`. Con su test, porque uno sin el otro no se sostiene.
3. `docs(readme): correct the cache section`. Aparte, porque no depende de los anteriores.

Si el formateo y el arreglo cayeran en el mismo fichero, se separarían por fragmentos. Si no se pudieran separar con seguridad, irían juntos en el `fix` y el cuerpo diría que incluye formato.
